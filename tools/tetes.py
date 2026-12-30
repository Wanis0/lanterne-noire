"""Personnages en pixels fins (128 de côté) : tête, coiffe et queue dessinées ici, sur un corps art/generes/corps_<nom>.png
dans la pose du héros. Chaque fonction rend trois calques : dos, corps, tête. tools/heros.py les anime."""
import math, os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

GEN = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art", "generes") + "/"
ENCRE = (14, 11, 20); yy, xx = np.mgrid[0:128, 0:128]
h = lambda c: tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))
gam = lambda s: [h(c) for c in s.split()]
vide = lambda: np.zeros((128, 128, 4), np.uint8)


def forme(*polys, ronds=()):
    i = Image.new("1", (128, 128)); d = ImageDraw.Draw(i)
    for p in polys: d.polygon(p, fill=1)
    for x, y, rx, ry in ronds: d.ellipse((x - rx, y - ry, x + rx, y + ry), fill=1)
    return np.array(i)


def pose(o, m, tons, t, trait=True):
    """Pose une forme sur l'image : tons selon t (0 à 1), contour d'encre d'un pixel."""
    if trait: b = nd.binary_dilation(m) & ~m; o[b] = (*ENCRE, 255)
    k = np.clip((t * len(tons)).astype(int), 0, len(tons) - 1); o[m, :3] = np.array(tons, np.uint8)[k][m]; o[m, 3] = 255; return o


def volume(m, dx=.6, dy=-.8, r=5.):
    """Lumière en haut à droite, ombre au bord opposé."""
    d = nd.distance_transform_edt(np.pad(m, 1))[1:-1, 1:-1]; gy, gx = np.gradient(nd.gaussian_filter(np.minimum(d, r), 1.2)); return np.clip(.62 - (gx * dx + gy * dy) * .42, 0, .99)


def cheveux(o, m, tons, cx=66, cy=19, n=26, bas=52):
    """Mèches qui partent de l'épi (cx, cy), reflet en couronne, nuque dans l'ombre."""
    a = np.arctan2(yy - cy, xx - cx); r = np.hypot(xx - cx, (yy - cy) * 1.1); m1 = np.sin(a * n / 2 + .8 * np.sin(a * 5)); t = np.full(m.shape, .52)
    t[(m1 > .72) & (r > 8)] = .3; t[(r > 14) & (r < 20 + 3 * m1) & (m1 < .1) & (xx > cx - 4)] = .8; t[(r > 15.5) & (r < 17.5 + 2 * m1) & (m1 < -.45) & (xx > cx + 1)] = .97
    d = nd.distance_transform_edt(m); t[(xx < cx - 8) & (d < 5) | (yy > bas) & (m1 > -.2)] = .3; t[(xx < cx - 12) & (d < 2.6)] = .05; return pose(o, m, tons, t)


PEAU = gam("a8604c d8937a f6c8a4 ffe4c8")
def visage(o, peau, iris, cil="1a1220", oreille=True):
    """Profil de trois quarts tourné à droite : un œil, l'oreille, la joue."""
    m = forme([(60, 34), (81, 34), (81, 44), (83, 47), (82, 49), (82, 52), (79, 55), (74, 57), (66, 57), (60, 53)]); t = np.full(m.shape, .6); t[(yy > 54) | (xx < 65)] = .3; t[(yy > 45) & (yy < 53) & (xx > 72)] = .85; pose(o, m, peau, t)
    P = lambda c, *pts: [o.__setitem__((y, slice(x0, x1 + 1)), (*(h(c) if isinstance(c, str) else c), 255)) for y, x0, x1 in pts]; i = gam(iris)
    P(cil, (40, 71, 78), (41, 70, 79), (42, 69, 71), (43, 69, 69)); P("ffffff", (42, 72, 78), (43, 71, 78), (44, 71, 78), (45, 71, 78), (46, 72, 77), (47, 73, 76))
    P(i[0], (42, 74, 77), (43, 74, 77)); P(i[1], (44, 74, 77), (45, 74, 77)); P(i[2], (46, 74, 76), (47, 74, 76)); P("ffffff", (43, 76, 77)); P(cil, (44, 75, 76), (45, 75, 75)); P(peau[1], (48, 73, 76), (51, 71, 73), (47, 82, 82), (53, 79, 81))
    if oreille: e = forme(ronds=[(63, 47, 3, 4)]); pose(o, e, peau, np.where(xx > 62, .35, .7)); P(peau[0], (46, 63, 64), (47, 63, 63), (48, 63, 64))
    return P


def meches(o, tons, *l):
    """Mèches du front, chacune avec son bord sombre."""
    for p in l:
        m = forme(p); gauche = m & ~np.roll(m, 1, 1); t = np.full(m.shape, .55); t[gauche | np.roll(gauche, 1, 1)] = .3; t[(yy < 32) & ~gauche] = .8; pose(o, m, tons, t)


def ruban(pts, l0, l1, n=60):
    """Bande souple le long d'une courbe, de largeur l0 à l1 : [(x, y), ...]."""
    p = np.array(pts, float); u = np.linspace(0, 1, n); B = [math.comb(len(p) - 1, i) for i in range(len(p))]; q = sum((b * u ** i * (1 - u) ** (len(p) - 1 - i))[:, None] * p[i] for i, b in enumerate(B)); r = [(l0 + (l1 - l0) * k) if not callable(l1) else l1(k) for k in u]
    return forme(ronds=[(x, y, w, w) for (x, y), w in zip(q, r)])


def teint(q, sombre=None, galon=None, rouge=None):
    """Reteint le corps : étoffe sombre, galons clairs ou dorés, écharpe et ceinture."""
    q = q.copy(); c = q[..., :3].astype(int); R, V, B = c[..., 0], c[..., 1], c[..., 2]; v = c.max(2); m = (q[..., 3] > 0) & ~((xx > 94) & (yy < 80)); sat = v - c.min(2)
    chaud = m & (sat > 45) & (R >= V) & (v > 60); som = m & ~chaud & (v < 95); cl = m & ~chaud & ~som; gros = nd.binary_opening(cl, np.ones((4, 4))); gros = nd.binary_dilation(gros, iterations=2) & cl; som |= gros; cl &= ~gros
    for z, g, pts in ((som, sombre, (8, 26, 40, 62)), (cl, galon, (95, 140, 190, 235)), (chaud, rouge, (70, 120, 170, 230))):
        if g: g = gam(g); q[..., :3][z] = np.rint(np.stack([np.interp(v[z], pts, [k[i] for k in g]) for i in range(3)], -1))
    return q


def corps(nom, echarpe=True, **k):
    q = np.array(Image.open(f"{GEN}corps_{nom}.png").convert("RGBA")); q[(yy < 55) | ((xx >= 72) & (yy < 60)) | (yy < 63) & (xx < 54)] = 0
    if not echarpe: q[(xx < 50) & (yy < 76) | (xx < 33) & (yy < 95)] = 0; q[(yy < 62) & (xx < 60)] = 0
    l, _ = nd.label(q[..., 3] > 0, np.ones((3, 3))); q[np.bincount(l.ravel())[l] < 30] = 0
    q = teint(q, **k); m = q[..., 3] > 0; bord = m & ~nd.binary_erosion(m); q[bord, :3] = ENCRE; return q


class Calques(list):
    """Dos, corps, tête, du fond vers l'avant."""


def sur(o, q):
    """Fin du dos : garde ce calque et le corps ; la suite se dessine sur le calque de la tête."""
    global C; C = Calques([o.copy(), q]); o[:] = 0


# ---------- personnages ----------
def voyageur(genre="jian"):
    """Héros de départ : l'étoffe suit l'arme (encre, brune, verte)."""
    o = vide(); b = gam("100e1a 222036 3a3a58 6c74a0"); m = ruban([(60, 6), (44, 0), (40, 18), (26, 26)], 2.2, 1.2); pose(o, m, gam("6a0e12 a81c1e e03a30"), volume(m, r=2.)); m = forme([(50, 30), (62, 30), (60, 56), (50, 58), (52, 50), (44, 50)]); cheveux(o, m, b)
    sur(o, corps("voyage", sombre={"jian": "12142a 262c4a 3e4a72 6476a4", "baton": "2c160e 5a3420 8a5430 be7c48", "guandao": "08201e 144840 247064 48a48c"}[genre], galon="8a5c18 d09830 f4c858 fff0a8", rouge="5a0c10 9c181c d43028 ff6a50"))
    visage(o, PEAU, "4a1408 a8481c f0a050"); m = forme([(50, 26), (90, 24), (89, 36), (84, 36), (70, 32), (62, 38), (58, 50), (52, 46), (49, 36)]); cheveux(o, m, b); meches(o, b, [(57, 32), (65, 30), (63, 45), (59, 52)], [(64, 28), (74, 27), (68, 40)], [(73, 27), (83, 26), (79, 38)], [(82, 26), (90, 26), (88, 44), (84, 38)])
    m = forme([(64, 2), (68, 2), (84, 13), (103, 24), (102, 27), (84, 30), (60, 32), (36, 32), (35, 29), (52, 15)]); a = np.arctan2(yy + 4, xx - 66.); t = .5 + .25 * np.sin(a * 34) - (a - 1.2) * .28; t[(np.hypot(xx - 66, yy + 4) % 9) < 1.2] -= .25; pose(o, m, gam("1a1826 2c2a3e 444460 6a6e94"), np.clip(t, 0, .99))
    z = m & ~np.roll(m, -2, 0) & (yy > 20); o[z, :3] = np.where((yy + xx)[z][:, None] % 7 < 5, h("f4c858"), h("a87020")); z = forme([(55, 13), (76, 9), (78, 12), (54, 16)]) & m; pose(o, z, gam("8c1418 d43028 ff6a50"), (xx - 52) / 28., False); return C + [o]


CRANE = [(58, 17), (70, 13), (82, 16), (90, 24), (91, 34), (86, 36), (62, 38), (58, 52), (50, 46), (47, 34), (50, 24)]
def renarde():
    o = vide(); b = gam("8d86a8 c4bed6 ece8f4 ffffff")
    for pts in ([(58, 84), (34, 84), (28, 58), (10, 44)], [(58, 88), (30, 94), (22, 76), (3, 70)], [(56, 92), (34, 104), (18, 100), (5, 92)]):
        m = ruban(pts, 0, lambda k: 2.5 + 7.5 * math.sin(min(1, k * 1.12) * math.pi) ** .8); t = volume(m); pose(o, m, b, t); z = m & (xx < pts[-1][0] + 11); p = gam("b8481c e87028 ffa040 ffc870"); o[z, :3] = np.array(p, np.uint8)[np.clip((t * 4).astype(int), 0, 3)][z]
    dos = forme([(50, 30), (62, 30), (62, 66), (56, 84), (47, 92), (50, 80), (43, 86), (45, 70), (40, 72), (45, 54)]); cheveux(o, dos, b, bas=60)
    sur(o, corps("renard", False, sombre="8a84a0 cac4d8 efeaf4 ffffff", galon="7a1420 b01c2c e03040 ff6a60", rouge="7a1420 b01c2c e03040 ff6a60"))
    for p, q in (([(53, 24), (48, 2), (66, 15)], [(55, 20), (51, 7), (61, 15)]), ([(76, 15), (88, 1), (89, 24)], [(80, 15), (86, 7), (87, 19)])): m = forme(p); pose(o, m, b, np.where(xx > p[1][0], .9, .5)); z = forme(q); pose(o, z, gam("c8481c f07a30 ffa860"), np.where(yy < 12, .3, .6), False)
    P = visage(o, PEAU, "7a1018 d02430 ff7a60", oreille=False); P("d02430", (39, 72, 79), (43, 79, 80), (42, 80, 80), (49, 74, 76))
    cheveux(o, forme(CRANE, [(50, 40), (60, 36), (64, 52), (62, 64), (55, 62), (50, 56)]), b); meches(o, b, [(58, 30), (68, 28), (66, 46), (62, 52)], [(66, 28), (76, 27), (71, 39)], [(74, 27), (84, 26), (79, 38)], [(82, 26), (91, 28), (87, 46), (84, 38)]); return C + [o]


def assassine():
    o = vide(); b = gam("1c1434 33245c 5a3f96 9a78dc"); m = ruban([(54, 24), (36, 12), (30, 34), (20, 48)], 0, lambda k: 6.5 * (1 - k) ** .5 + .6); cheveux(o, m, b, 58, 18)
    sur(o, corps("nuit")); P = visage(o, PEAU, "4a1080 a838e8 e8a0ff", oreille=False)
    m = forme([(58, 47), (70, 49), (82, 48), (83, 51), (80, 57), (73, 60), (62, 59)]); pose(o, m, gam("2a1c48 443070 6a4ca4"), volume(m)); cheveux(o, forme(CRANE), b)
    m = forme([(49, 32), (90, 27), (91, 31), (49, 37)]); pose(o, m, gam("5a1890 9a34d8 c870ff"), np.where(yy < 31, .9, .5)); m = forme([(76, 27), (87, 26), (87, 32), (76, 33)]); pose(o, m, gam("70708c b4b8cc f0f4ff"), (xx + yy - 100) / 22.)
    meches(o, b, [(56, 36), (64, 35), (63, 52), (58, 58)], [(68, 34), (74, 34), (70, 41)], [(82, 33), (90, 32), (87, 48), (84, 42)]); m = forme([(53, 20), (58, 18), (59, 28), (54, 30)]); pose(o, m, gam("5a1890 9a34d8 c870ff"), np.where(xx > 56, .9, .4)); return C + [o]


def oni():
    o = vide(); b = gam("8c8494 c0b8c0 ece6e4 ffffff"); r = gam("7a1c18 b83426 e4553a ff8a64")
    dos = forme([(50, 26), (40, 24), (47, 34), (36, 38), (46, 44), (36, 54), (48, 54), (42, 66), (58, 60), (64, 40)]); cheveux(o, dos, b, bas=48)
    sur(o, corps("braise", sombre="2a0e12 4a1818 742420 a83c2c", galon="8a5a14 c88c28 f0c050 ffe890")); P = visage(o, r, "8a5a00 ffc820 fff4a0"); P("1a1220", (38, 71, 80), (39, 72, 80)); P("ffffff", (52, 78, 79), (53, 78, 79), (51, 78, 78)); P("4a0c10", (54, 73, 81))
    cr = [(56, 18), (52, 8), (62, 14), (68, 6), (74, 13), (84, 10), (83, 18), (94, 22), (88, 26), (95, 34), (88, 36), (62, 38), (58, 50), (48, 44), (46, 30)]; cheveux(o, forme(cr), b); meches(o, b, [(58, 32), (66, 29), (64, 44), (60, 50)], [(66, 28), (75, 27), (69, 39)], [(76, 27), (84, 26), (81, 36)], [(84, 26), (93, 30), (87, 43)])
    for pts in ([(58, 26), (51, 16), (53, 7), (62, 3)], [(82, 24), (91, 16), (91, 7), (84, 3)]): m = ruban(pts, 4.4, .7); t = volume(m); t[(yy % 5 == 0) & (yy > 8)] = .1; pose(o, m, gam("a8641c e0a03c ffd870 fff8d0"), t)
    return C + [o]


def lune():
    o = vide(); b = gam("6a78ac a4b2dc d8e2fa ffffff"); m = forme(ronds=[(60, 32, 31, 31)]) & ~forme(ronds=[(67, 29, 27, 27)]); pose(o, m, gam("c89838 f0cc60 fff0a0 ffffff"), np.clip((60 - yy) / 60., .1, .95))
    dos = forme([(50, 28), (62, 30), (62, 68), (58, 86), (50, 102), (50, 90), (42, 98), (43, 82), (35, 86), (43, 60)]); cheveux(o, dos, b, bas=70)
    sur(o, corps("lune", False, sombre="34508c 5a80c0 90b8ec c8e4ff", galon="a87c28 e0b850 ffe890 ffffff", rouge="8c9cc8 c0d0f0 e8f0ff ffffff")); P = visage(o, gam("b07870 e0a898 fcdccc fff0e4"), "18308c 3c70e0 90d0ff"); P("e88890", (50, 72, 74), (53, 80, 81))
    cheveux(o, forme(CRANE), b); meches(o, b, [(55, 34), (64, 32), (65, 56), (61, 74), (57, 60)], [(64, 28), (74, 27), (68, 39)], [(73, 27), (84, 26), (80, 37)], [(82, 26), (91, 29), (88, 52), (85, 42)])
    m = forme([(63, 25), (91, 21), (91, 23), (63, 27)]); pose(o, m, gam("c89838 fff0a0"), np.where(yy < 24, .9, .3)); m = forme(ronds=[(79, 18, 6, 6)]) & ~forme(ronds=[(80, 15, 5, 5)]); pose(o, m, gam("e0b040 ffe890 ffffff"), np.where(xx > 79, .9, .5)); o[24:27, 78:81] = (*h("60c8ff"), 255); return C + [o]


def dragon():
    o = vide(); b = gam("0c2c34 14505a 20868a 62d0c0"); g = gam("9a6010 d89a28 ffd458 fff4b0"); m = ruban([(56, 90), (30, 100), (12, 84), (18, 62)], 0, lambda k: 8 * (1 - k) ** .7 + .8); t = volume(m)
    for x, y in ((40, 88), (30, 89), (21, 84), (13, 76), (13, 66)): pose(o, forme([(x - 4, y + 5), (x - 6, y - 7), (x + 5, y + 2)]), g, np.where(yy < y, .9, .5))
    t[((xx + yy) % 5 == 0) & ((xx - yy) % 5 < 3)] -= .22; pose(o, m, b, np.clip(t, 0, .99)); dos = forme([(50, 26), (62, 30), (62, 62), (50, 76), (51, 66), (42, 68), (46, 52)]); cheveux(o, dos, b, bas=54)
    sur(o, corps("dragon", False, sombre="7a4a0c b87c1c eab038 ffe070", galon="ffe890 fff4b0 ffffff ffffff", rouge="7a1018 b81c24 e83c34 ff7a58")); P = visage(o, PEAU, "8a4a00 f0a020 fff080"); P("14505a", (38, 71, 80), (39, 73, 80))
    for pts, l in (([(58, 25), (54, 16), (46, 11), (47, 4)], 2.6), ([(53, 15), (58, 12), (58, 6)], 1.6), ([(48, 12), (42, 12), (38, 8)], 1.6), ([(80, 22), (86, 15), (94, 12), (94, 4)], 2.6), ([(87, 14), (83, 11), (84, 5)], 1.6), ([(93, 12), (99, 12), (103, 8)], 1.6)): m = ruban(pts, l, 1.); pose(o, m, g, volume(m))
    cheveux(o, forme(CRANE), b); meches(o, b, [(56, 34), (65, 31), (64, 48), (60, 58)], [(65, 28), (76, 27), (69, 40)], [(75, 27), (85, 26), (81, 37)], [(83, 26), (91, 28), (88, 47), (85, 40)]); m = forme([(61, 24), (90, 20), (90, 24), (61, 28)]); pose(o, m, g, np.where(yy < 23, .9, .5)); m = forme([(78, 17), (83, 21), (79, 27), (75, 22)]); pose(o, m, gam("8c1018 e83034 ff9a80"), (xx - 72) / 12.); return C + [o]


def panda():
    o = vide(); b = gam("b0a49c d8cec0 f4eee0 ffffff"); n = gam("0e0c16 1e1a28 34303f 565060")
    sur(o, corps("bambou", sombre="24341c 3c5428 64803c 94b058", rouge="7a4a14 b07828 e0b050 ffe090")); 
    for x, y in ((55, 20), (83, 17)): m = forme(ronds=[(x, y, 7, 7)]); pose(o, m, n, volume(m)); z = forme(ronds=[(x + 1, y + 1, 3, 3)]); pose(o, z, n, np.full(z.shape, .8), False)
    m = forme(ronds=[(69, 38, 22, 20), (64, 45, 17, 14), (76, 46, 14, 12)]); t = volume(m, r=9.); poil = (np.sin(xx * 1.9 + yy * .7) > .85) & (nd.distance_transform_edt(m) < 7); t[poil] -= .2; pose(o, m, b, np.clip(t, 0, .99))
    m = forme(ronds=[(81, 48, 8, 6)]); pose(o, m, b, np.where(yy > 51, .3, .9), False); m = forme([(64, 36), (70, 33), (76, 37), (77, 44), (71, 49), (64, 47), (61, 42)]); pose(o, m, n, np.where(yy < 38, .6, .35), False); m = forme([(85, 34), (89, 36), (89, 43), (85, 44)]); pose(o, m, n, np.full(m.shape, .4), False)
    P = lambda c, *pts: [o.__setitem__((y, slice(x0, x1 + 1)), (*h(c), 255)) for y, x0, x1 in pts]
    P("ffffff", (39, 69, 73), (40, 68, 74), (41, 68, 74), (42, 69, 74), (43, 70, 73)); P("5a3010", (39, 71, 73), (40, 71, 74), (41, 71, 74), (42, 71, 73)); P("0e0c16", (40, 72, 73), (41, 72, 73)); P("ffffff", (40, 73, 73)); P("0e0c16", (43, 84, 89), (44, 84, 89), (45, 85, 88), (46, 86, 86), (47, 86, 86), (48, 81, 85), (49, 80, 81)); P("8a8494", (43, 87, 88)); P("f0a8a0", (50, 72, 75), (51, 73, 74))
    m = forme([(46, 53), (62, 58), (80, 58), (86, 55), (84, 62), (62, 64), (48, 59)]); pose(o, m, gam("8a3414 c8541c f08430 ffb860"), volume(m)); return C + [o]


PERSOS = {"voyage": voyageur, "bambou": panda, "renard": renarde, "nuit": assassine, "braise": oni, "lune": lune, "dragon": dragon}

"""Héros en pixels fins : anime chaque personnage (repos, course, coup, technique), et chaque arme à part, dans chacune de ses formes.
Le jeu les assemble (scripts/allure.gd) : corps_<nom>_<geste>.png a deux rangées, le corps puis ce qui repasse devant l'arme ;
lame_<arme><forme>_<geste>.png aussi, l'arme puis son contour. Places des mains et des poignées : scripts/poses.gd, écrit ici.
Un pixel du dessin vaut une unité de jeu. Un personnage = un dessin complet de 128 pixels, art/generes/perso_<nom>.png,
découpé puis bougé, jamais redessiné, sauf la main avant qui devient un poing. Une autre pose que celle du voyageur se règle dans R.
Usage : python3 tools/heros.py          python3 tools/heros.py --image nom IMAGE_1024.png (convertit un dessin)"""
import glob, math, os, sys
from multiprocessing import Pool
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
import chibi as c, generation as g

CW, CH, OX, SOL, E = 270, 214, 100, 192, 3.                     # cadre ; pieds en (OX, SOL)
ramp = c.ramp
c.ARMES = {k: (p, a, m, d / .36, r / .36, s / .42) for k, (p, a, m, d, r, s) in c.ARMES.items()}
FOND = {"voyage": (62, 44, 48), "bambou": (74, 92, 58), "renard": (120, 66, 40), "jade": (28, 90, 74), "nuit": (96, 72, 130), "braise": (110, 40, 36), "lune": (92, 116, 168), "dragon": (120, 84, 32),
        "pretresse": (112, 44, 40), "kunoichi": (92, 78, 128), "oni": (60, 72, 92), "selene": (52, 70, 124), "long": (96, 48, 44), "duelliste": (120, 110, 116), "solitaire": (110, 82, 60),
        "marchand": (74, 40, 96), "boxeur": (52, 84, 110), "garde": (84, 64, 120), "general": (84, 88, 104), "espionne": (92, 36, 48), "bretteuse": (136, 104, 60),
        "moine": (72, 88, 112), "samourai": (128, 92, 84), "flamme": (64, 82, 104), "archere": (116, 84, 66), "opera": (52, 84, 88), "forgeron": (104, 52, 36)}
yy, xx = np.mgrid[0:128, 0:128]


def convertit(nom, f):
    """Image agrandie 8 fois sur fond uni : retrouve les pixels et retire le fond, même dans les trous fermés."""
    a = g.grille(f); k = a.astype(int); fond = np.median(np.concatenate([k[0], k[-1], k[:, 0], k[:, -1]]), 0); d = np.sqrt(((k - fond) ** 2).sum(2))
    l, _ = nd.label(d < 30); vide = np.isin(l, np.setdiff1d(np.concatenate([l[0], l[-1], l[:, 0], l[:, -1]]), 0)); l, _ = nd.label(d < 16); vide |= (l > 0) & (np.bincount(l.ravel())[l] >= 3)
    l, _ = nd.label(~vide, np.ones((3, 3))); m = ~vide & (np.bincount(l.ravel())[l] >= 40)
    # restes du fond : la frange devient encre, les points isolés prennent la couleur voisine
    n = np.maximum(np.linalg.norm(k, axis=2), 1); reste = m & ((k @ fond) / n / np.linalg.norm(fond) > .985) & (n > 25) & (np.ptp(k, 2) > 14); l, _ = nd.label(reste); reste &= np.bincount(l.ravel())[l] < 9
    bord = reste & nd.binary_dilation(~m); a = a.copy(); q = nd.distance_transform_edt(reste | ~m, return_distances=False, return_indices=True); a[reste] = a[q[0], q[1]][reste]; a[bord] = c.ENCRE
    o = np.zeros((128, 128, 4), np.uint8); o[m, :3] = a[m]; o[m, 3] = 255; Image.fromarray(o).save(f"{c.GEN}perso_{nom}.png")


# Réglages des dessins qui ne sont pas dans la pose du voyageur. pied : milieu des pieds et sol ; cou : au-dessus, la tête reste rigide ;
# bras : contour du bras avant ; ep, main : épaule et centre du poing ; poignet : la main ouverte commence là ; devant : le bras passe devant le buste ;
# serre : ampleur des jambes (robe : peu) ; onde : ce qui flotte, à gauche de x0, entre y0 et y1 ; face : centre du portrait
R = {
    "pretresse": dict(pied=(71, 110), cou=62, bras=[(80, 63), (110, 62), (110, 75), (100, 75), (100, 87), (90, 86), (80, 81)], ep=(76, 68), main=(104, 69), poignet=98, devant=1, serre=.3, onde=[(58, 30, 112, 1.1)], face=(81, 45)),
    "kunoichi": dict(pied=(65, 111), cou=61, bras=[(83, 58), (118, 58), (118, 75), (92, 75), (83, 69)], ep=(79, 66), main=(110, 68), poignet=105, onde=[(48, 62, 92, 1.3), (58, 16, 62, .6)], face=(78, 44)),
    "oni": dict(pied=(62, 116), cou=58, bras=[(81, 70), (90, 64), (106, 63), (106, 82), (85, 82), (82, 78)], ep=(76, 68), main=(97, 74), poignet=91, onde=[(50, 24, 54, .7)], face=(86, 44)),
    "selene": dict(pied=(68, 120), cou=60, bras=[(82, 67), (100, 66), (118, 63), (118, 79), (106, 81), (105, 99), (99, 99), (92, 88), (82, 84)], ep=(79, 72), main=(106, 72), poignet=100, serre=.3, onde=[(46, 66, 116, .7)], face=(76, 44)),
    "long": dict(pied=(67, 113), cou=62, bras=[(90, 66), (95, 60), (106, 62), (125, 70), (125, 85), (108, 83), (90, 75)], ep=(88, 66), main=(114, 77), poignet=109, serre=.6, onde=[(34, 48, 108, 1.2)], face=(92, 48)),
    "duelliste": dict(pied=(65, 114), cou=55, bras=[(76, 56), (104, 56), (119, 48), (119, 67), (103, 73), (92, 73), (76, 70)], ep=(68, 62), main=(108, 60), poignet=103, devant=1, serre=.6, onde=[(50, 42, 84, 1.3)], face=(76, 38)),
    "solitaire": dict(pied=(63, 112), cou=62, bras=[(79, 66), (86, 66), (109, 67), (109, 81), (90, 80), (79, 78)], ep=(75, 70), main=(101, 75), poignet=96, face=(82, 43)),
    "marchand": dict(pied=(68, 111), cou=62, bras=[(81, 68), (98, 68), (114, 64), (114, 80), (100, 80), (100, 91), (94, 88), (81, 80)], ep=(78, 73), main=(105, 74), poignet=99, serre=.3, face=(75, 43)),
    "boxeur": dict(pied=(66, 112), cou=62, bras=[(80, 63), (101, 62), (101, 77), (88, 77), (80, 73)], ep=(77, 68), main=(95, 69), poignet=90, face=(80, 42)),
    "garde": dict(pied=(68, 113), cou=59, bras=[(85, 59), (95, 62), (113, 65), (113, 80), (90, 80), (85, 72)], ep=(82, 66), main=(104, 74), poignet=98, serre=.8, onde=[(44, 66, 110, .9)], face=(82, 41)),
    "general": dict(pied=(66, 110), cou=52, bras=[(88, 53), (118, 53), (118, 70), (96, 69), (88, 65)], ep=(84, 60), main=(110, 60), poignet=105, serre=.8, onde=[(34, 60, 112, 1.)], face=(83, 40)),
    "espionne": dict(pied=(63, 108), cou=58, bras=[(81, 62), (88, 62), (88, 67), (104, 66), (104, 78), (84, 78), (81, 73)], ep=(80, 65), main=(98, 72), poignet=92, face=(78, 40)),
    "moine": dict(pied=(63, 115), cou=76, bras=[(87, 74), (100, 71), (117, 71), (117, 89), (99, 89), (87, 82)], ep=(83, 74), main=(106, 79), poignet=98, serre=.8, face=(81, 42)),
    "samourai": dict(pied=(66, 118), cou=61, bras=[(82, 70), (93, 70), (103, 71), (112, 67), (119, 67), (119, 85), (104, 85), (92, 82), (82, 79)], ep=(80, 71), main=(109, 76), poignet=103, serre=.5, onde=[(50, 58, 82, 1.), (22, 40, 58, .8)], face=(80, 42)),
    "flamme": dict(pied=(57, 108), cou=61, bras=[(86, 62), (93, 66), (102, 72), (115, 79), (115, 89), (100, 89), (92, 82), (86, 76)], ep=(84, 67), main=(104, 81), poignet=99, serre=.4, onde=[(42, 80, 112, .9), (52, 46, 60, .8)], face=(82, 45)),
    "archere": dict(pied=(69, 108), cou=60, bras=[(94, 62), (104, 62), (125, 67), (125, 78), (108, 76), (94, 71)], ep=(89, 65), main=(114, 71), poignet=109, onde=[(27, 58, 106, 1.2)], face=(83, 50)),
    "opera": dict(pied=(68, 108), cou=61, bras=[(77, 49), (98, 49), (110, 52), (110, 69), (100, 74), (90, 73), (78, 63)], ep=(72, 56), main=(101, 60), poignet=95, devant=1, onde=[(36, 18, 58, .8)], face=(50, 48)),
    "forgeron": dict(pied=(65, 114), cou=55, bras=[(82, 65), (92, 62), (107, 62), (107, 82), (90, 82), (82, 77)], ep=(79, 67), main=(98, 72), poignet=91, serre=.8, face=(85, 40)),
    "bretteuse": dict(pied=(61, 110), cou=60, bras=[(93, 51), (116, 43), (116, 61), (94, 61)], ep=(87, 58), main=(108, 53), poignet=103, face=(74, 40)),
}


def zone(pts): i = Image.new("1", (128, 128)); ImageDraw.Draw(i).polygon([(x, y) for x, y in pts], fill=1); return np.array(i)


def regle(nom):
    """Corps sans le bras avant (bord recousu à l'encre), bras au poing fermé, couleurs du poing."""
    q = c.lit(f"{c.GEN}perso_{nom}.png"); r = R[nom]; vis = q[..., 3] > 0; z = zone(r["bras"]) & vis; corps = c.coupe(q, ~z); l, _ = nd.label(corps[..., 3] > 0, np.ones((3, 3))); corps[np.bincount(l.ravel())[l] < 40] = 0; b = nd.binary_dilation(z) & (corps[..., 3] > 0); corps[b, :3] = c.ENCRE
    marge = zone([(r["ep"][0] - 3, 0), (r["bras"][0][0] + 1, 0), (r["bras"][0][0] + 1, 127), (r["ep"][0] - 3, 127)]) & (abs(yy - r["ep"][1]) < 8) & vis if r.get("devant") else z; bras = c.coupe(q, z | marge); h = z & (xx >= r["poignet"])
    t = q[h][:, :3].astype(int); t = t[t.max(1) > 90]; t = t[np.argsort(t.sum(1))]; tons = np.array([c.ENCRE, *(t[int((len(t) - 1) * f)] for f in (.08, .5, .92))], np.uint8)
    bras[h] = 0; po = c.lit(c.GEN + "poing.png"); m = po[..., 3] > 0; po[..., :3] = tons[np.digitize(po[..., :3].max(2), (70, 170, 225))]; x, y = r["main"]; bras[y - 4:y + 4, x - 5:x + 5][m] = po[m]; return corps, bras, [tuple(int(v) for v in k) for k in tons[1:]]


def calques(nom):
    """Buste, tête et bras ; la main ouverte devient un poing."""
    q = c.lit(f"{c.GEN}perso_{nom}.png"); haut = (yy < 55) | ((xx >= 72) & (yy < 60)); corps = c.coupe(q, ~haut & ~((xx >= 97) & (yy < 80)))
    zb = (xx >= 67) & (yy >= 60) & (yy <= 79) & ~((yy > 75) & (xx < 84)); bras = c.coupe(corps, zb); po = c.lit(c.GEN + "poing.png"); z = po[..., 3] > 0; bras[67:75, 96:106][z] = po[z]
    return c.coupe(corps, ~(zb & (xx >= 79))), c.coupe(q, haut), bras, q


def anime(nom):
    r = R.get(nom); px, py = r["pied"] if r else (63, 112); ox, oy = OX - px, SOL - py
    def cadre(p): o = np.zeros((CH, CW, 4), np.uint8); o[oy:oy + 128, ox:ox + 128] = p[:CH - oy]; return o
    X, Y = (lambda u: u + OX - 63), (lambda w: w + SOL - 112)              # repères du voyageur, pieds confondus
    if r: buste, bras, doigts = regle(nom); tete = np.zeros_like(buste); entier = c.lit(f"{c.GEN}perso_{nom}.png"); ep, mn0 = ((a[0] + ox, a[1] + oy) for a in (r["ep"], r["main"])); cou = r["cou"] + oy
    else: buste, tete, bras, entier = calques(nom); doigts = None; ep, mn0, cou = (X(74), Y(66)), (X(101), Y(71)), 0
    buste, tete, bras = map(cadre, (buste, tete, bras)); r = r or {}; ondes = r.get("onde", [] if r else [(54, -99, 999, 1.1)]); serre = r.get("serre", 1.); gb = c.agrandi(c.agrandi(bras)); y, x = np.mgrid[0:CH, 0:CW]
    ecart = math.degrees(math.atan2(5, 27) - math.atan2(mn0[1] - ep[1], mn0[0] - ep[0]))   # l'épaule de chaque dessin a son angle de repos
    def pose(p=0., br=0., k=1., bob=0., pen=0., dx=0., leve=(0, 0), bas=0., repos=False):
        """Corps, ce qui repasse devant l'arme, centre de la main. k : écart des jambes ; pen : buste penché ; dx : tout le haut avance ; bas : flexion."""
        k = 1 - (1 - k) * serre; br = br if repos else br + ecart; kk = 1 - (1 - k) * ramp(y, Y(78), Y(104)); up = np.where(x < OX, leve[0], leve[1]) * serre * .6 * E * ramp(y, Y(88), Y(100)); bd = np.rint((bob + bas) * .5 * E * (1 - ramp(y, Y(84), Y(108))))
        av = lambda w: pen * .5 * E * ramp(Y(100) - np.maximum(w, cou), 0, 66) + dx * .5 * E * ramp(Y(106) - np.maximum(w, cou), 0, 21); on = 0. * x
        for x0, y0, y1, n in ondes: x0 += ox; on = on + np.rint(n * E * ramp(x0 - x, 0, 30) * (np.sin(p + (x0 - x) * .11) - np.sin((x0 - x) * .11)) * ramp(y - y0 - oy, 0, 8) * ramp(y1 + oy - y, 0, 8)) * (1 if r else y < Y(92))
        def bouge(a, sx, sy): sx, sy = np.rint(sx).astype(int), np.rint(sy).astype(int); ok = (sx >= 0) & (sx < CW) & (sy >= 0) & (sy < CH); o = np.zeros_like(a); o[ok] = a[sy[ok], sx[ok]]; return o
        o = bouge(buste, OX + (x - np.rint(av(y)) - OX) / kk, y - bd + up - on); bb = round((bob + bas) * .5 * E); t = (round(float(av(ep[1]))), bb); av0 = round(float(av(Y(50))))
        h = np.roll(tete, (bb, av0), (0, 1)); b = np.roll(c.tourne(bras, br, ep, gb), (t[1], t[0]), (0, 1)); q = math.radians(br); ux, uy = mn0[0] - ep[0], mn0[1] - ep[1]
        m = (ep[0] + t[0] + ux * math.cos(q) - uy * math.sin(q) + .5, ep[1] + t[1] + ux * math.sin(q) + uy * math.cos(q) + .5)
        avant = not r or r.get("devant"); q = c.pile(h, o, b) if avant else b; k3 = q[..., :3].astype(int); main = [math.floor(v) for v in m]   # l'arme se pose au pixel près
        peau = (k3[..., 0] > 190) & (k3[..., 1] > 110) if doigts is None else np.any([(k3 == d).all(-1) for d in doigts], 0)
        poing = c.coupe(q, (q[..., 3] > 0) & peau & (np.hypot(x - main[0], y - main[1]) < 2.6)); return (q, poing, main) if avant else (c.pile(b, o), c.pile(poing, o), main)
    places = {}
    for n, L in gestes(lambda p=0., lame=0., **k: pose(p, **k)).items():
        Image.fromarray(np.concatenate([np.concatenate([f[i] for f in L], 1) for i in (0, 1)], 0)).save(f"{c.SPR}corps_{nom}_{n}.png"); importe(f"{c.SPR}corps_{nom}_{n}.png"); places[n] = [f[2] for f in L]
    p = Image.new("RGBA", (42, 42), (*FOND.get(nom, (60, 60, 90)), 255)); p.alpha_composite(Image.fromarray(entier).crop((*(v - 21 for v in r.get("face", (71, 43))), *(v + 21 for v in r.get("face", (71, 43)))))); p.save(os.path.join(c.ICI, "assets", "ui", f"portrait_{nom}.png"))
    return nom, places


LONGUES = ("baton", "guandao", "lance")


def gestes(P, genre="jian"):
    """Chaque geste, image par image : br, l'angle du bras ; lame, celui de l'arme."""
    T = c.T; g0 = -38 if genre in LONGUES else -52
    return {"idle": [P(p, repos=True, br=2 * math.sin(p), lame=g0 + 2 * math.sin(p), bob=.7 * (1 - math.cos(p))) for p in c.PH],
            "run": [P(p, br=22, lame=10 if genre in LONGUES else 18, k=(1.1, .72, .36, .7)[i % 4], bob=(1, 0, -2, -1)[i % 4], pen=6, leve=((0, 0), (2, 0), (3, 0), (0, 2), (0, 0), (0, 2), (0, 3), (2, 0))[i]) for i, p in enumerate(c.PH)],
            "attack": [P(.5, br=-105, lame=-150, pen=-3, dx=-2, k=.85), P(1.4, br=-70, lame=-70, pen=2, dx=3), P(2.4, br=-4, lame=4, pen=7, dx=6, k=1.15, bas=2), P(3.2, br=16, lame=30, pen=7, dx=6, k=1.15, bas=3), P(4.2, br=34, lame=50, pen=4, dx=4, k=1.1, bas=2), P(5.2, br=10, lame=-20, pen=1, dx=1)],
            "cast": [P(T * i / 6, br=-60 - 6 * min(i, 3), lame=-88, bob=-min(i, 2), pen=-2, k=.8) for i in range(6)]}


def importe(f):
    """Ces planches ne vont pas à la carte graphique telles quelles : Godot les garde comme images, prêtes à être assemblées."""
    n = f + ".import"
    if not os.path.exists(n) or 'importer="image"' not in open(n).read(): open(n, "w").write('[remap]\n\nimporter="image"\ntype="Image"\n')


# Formes d'une arme améliorée. AURA : contour lumineux des deux dernières
FORMES = 5
AURA = {4: (255, 138, 46, 200), 5: (255, 226, 120, 230)}


def forme(genre, n):
    """Dessin de l'arme à cette forme : 1, 3 et 5 sont dessinées ; 2 est la première dorée, 4 la troisième embrasée."""
    f = f"{c.GEN}tenue_{genre}{n if n in (3, 5) else 3 if n == 4 else ''}.png"
    a = c.tenue(genre, f) if os.path.exists(f) else c.tenue(genre)
    if n in (2, 4, 5):
        m = a[..., 3] > 0; k = a[..., :3].astype(float) / 255; l = k @ (.35, .5, .15); s = k.max(2) - k.min(2)
        ton = np.array([(.16, .09, .05), (.62, .36, .10), (.98, .78, .30), (1., .97, .78)] if n != 4 else [(.14, .03, .06), (.66, .10, .08), (1., .42, .10), (1., .84, .42)]); g = np.stack([np.interp(l, (0, .33, .68, 1), ton[:, i]) for i in range(3)], -1)
        q = ((s < .22) * (.6 if n == 2 else .5))[..., None] if n != 4 else (.82 * (l > .12))[..., None]; a[m, :3] = (np.clip(k * (1 - q) + g * q, 0, 1) * 255)[m]
    return a


def lame(genre, n):
    """Une arme seule dans tous ses gestes, rognée ; rend la poignée dans chaque planche."""
    src = forme(genre, n); M = 130; res = {}
    for g, L in gestes(lambda p=0., lame=0., **k: lame, genre).items():
        im = [c.arme(np.zeros((2 * M, 2 * M, 4), np.uint8), (M + .5, M + .5), a, genre, src) for a in L]; bords = []
        for a in im: l, _ = nd.label(a[..., 3] > 0, np.ones((3, 3))); a[np.bincount(l.ravel())[l] < 6] = 0          # miettes laissées par la rotation
        for a in im: m = a[..., 3] > 0; b = nd.binary_dilation(m) & ~m; o = np.zeros_like(a); o[b] = AURA.get(n, (*c.ENCRE, 255)); bords.append(o)
        v = np.any([b[..., 3] > 0 for b in bords], 0); ys, xs = np.nonzero(v); y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1; f = f"{c.SPR}lame_{genre}{n}_{g}.png"
        Image.fromarray(np.concatenate([np.concatenate([a[y0:y1, x0:x1] for a in l], 1) for l in (im, bords)], 0)).save(f); importe(f); res[g] = (int(M - x0), int(M - y0))
    return f"{genre}{n}", res


def icone(genre, n=1):
    """Le bout de l'arme, ou sa garde, en gros plan, pour l'écran des armes."""
    g = c.arme(np.zeros((400, 400, 4), np.uint8), (200.5, 200.5), -45 if genre != "eventail" else -90, genre, forme(genre, n)); y, x = np.nonzero(g[..., 3]); w = np.ptp(x) + 1; h = np.ptp(y) + 1
    x0, y0 = (x.min() - (42 - w) // 2 if w <= 42 else x.max() - 39), (y.min() - (42 - h) // 2 if h <= 42 else y.min() - 2)
    if genre in ("jian", "sabre"): x0, y0 = 194, 163          # une épée se reconnaît à sa garde
    p = Image.new("RGBA", (42, 42), ((52, 44, 74, 255), (70, 58, 50, 255), (34, 58, 92, 255), (92, 38, 34, 255), (104, 78, 30, 255))[n - 1]); p.alpha_composite(Image.fromarray(g[y0:y0 + 42, x0:x0 + 42])); p.save(os.path.join(c.ICI, "assets", "ui", f"arme_{genre}{n}.png"))


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["--image"]: convertit(*a[1:3]); a = a[1:2]
    noms = sorted(os.path.basename(f)[6:-4] for f in glob.glob(c.GEN + "perso_*.png")); armes = [(w, n) for w in c.ARMES for n in range(1, FORMES + 1)]
    with Pool() as p: p.starmap(icone, armes); mains = dict(p.map(anime, noms)); poignees = dict(p.starmap(lame, armes))
    v = lambda l: "[" + ", ".join(f"Vector2i({x}, {y})" for x, y in l) + "]"
    open(os.path.join(c.ICI, "scripts", "poses.gd"), "w").write("class_name Poses\n## Écrit par tools/heros.py. MAINS : centre de la main, image par image ; POIGNEES : poignée dans la planche de l'arme.\n\nconst MAINS := {\n"
        + "".join(f'\t"{k}": {{' + ", ".join(f'"{g}": {v(l)}' for g, l in d.items()) + "},\n" for k, d in sorted(mains.items())) + "}\n\nconst POIGNEES := {\n"
        + "".join(f'\t"{k}": {{' + ", ".join(f'"{g}": Vector2i({x}, {y})' for g, (x, y) in d.items()) + "},\n" for k, d in sorted(poignees.items())) + "}\n")

"""Monstres chibi en gros pixels : réduit les dessins de art/generes/ (grosse tête, corps court), puis les anime.
Un pixel dessiné vaut deux unités de jeu. La réduction garde des couleurs du dessin d'origine ; les mouvements sont calculés
à la taille finale, puis chaque image reçoit un contour extérieur. Les géants (suffixe _g) sont réduits deux fois moins.
Écrit assets/sprites/, les portraits, et affiche les pieds pour scripts/data.gd.
Usage : python3 tools/chibi.py [lanterne|originaux|nom de monstre...]"""
import colorsys, math, os, sys
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

ICI = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
GEN, SOU, SPR = (os.path.join(ICI, *p.split("/")) + "/" for p in ("art/generes", "art/source", "assets/sprites"))
ENCRE, T, M = (18, 12, 22), 2 * math.pi, 14                   # M : marge autour du personnage
ramp = lambda v, a, b: np.clip((v - a) / (b - a), 0, 1)
lit = lambda f: np.array(Image.open(f).convert("RGBA"))
coupe = lambda a, m: np.where(m[..., None], a, 0).astype(np.uint8)


# ---------- réduction ----------
class Carte:
    """Réduction par zones le long d'un axe : [(début, échelle), ...]."""
    def __init__(s, n, zones):
        s.u = np.array([z[0] for z in zones] + [n], float); s.v = np.concatenate([[0], np.cumsum(np.diff(s.u) * [z[1] for z in zones])]); s.n = int(np.ceil(s.v[-1]))
    def petit(s, u): return np.interp(u, s.u, s.v)
    def grand(s, v): return np.interp(v, s.v, s.u)


def centre(p, seuil=.42):
    """p : h x w x échantillons x 4. Garde la couleur la plus centrale : jamais de mélange."""
    p = p.astype(np.int32); op = p[..., 3] > 0; m = op.mean(-1) >= seuil; o = np.zeros((*p.shape[:2], 4), np.uint8); q = p[m][..., :3]; v = op[m]
    if len(q): d = np.sqrt(((q[:, :, None] - q[:, None]) ** 2 * (2, 4, 3)).sum(-1)); c = (d * v[:, None]).sum(-1) + 1e9 * ~v; o[m, :3] = q[np.arange(len(q)), c.argmin(1)]; o[m, 3] = 255
    return o


def reduit(a, cx, cy, k=7):
    if (cy.n, cx.n) == a.shape[:2]: return a.copy()                 # taille réelle : le dessin tel quel
    t = (np.arange(k) + .5) / k; h, w = cy.n, cx.n
    X = np.minimum(cx.grand((np.arange(w)[:, None] + t).ravel()).astype(int), a.shape[1] - 1); Y = np.minimum(cy.grand((np.arange(h)[:, None] + t).ravel()).astype(int), a.shape[0] - 1)
    return centre(a[Y][:, X].reshape(h, k, w, k, 4).transpose(0, 2, 1, 3, 4).reshape(h, w, k * k, 4))


def cerne(o):
    """Contour sombre d'un pixel, à l'extérieur de la silhouette."""
    m = o[..., 3] > 0; b = nd.binary_dilation(m) & ~m; o = o.copy(); o[b] = (*ENCRE, 255); return o


def agrandi(q):
    """Double la taille en gardant les diagonales nettes."""
    p = np.pad(q, ((1, 1), (1, 1), (0, 0))); e = lambda u, v: (u == v).all(-1); B, D, F, H = p[:-2, 1:-1], p[1:-1, :-2], p[1:-1, 2:], p[2:, 1:-1]
    k = ~e(B, H) & ~e(D, F); o = np.repeat(np.repeat(q, 2, 0), 2, 1)
    for (i, j), m, n in (((0, 0), D, B), ((0, 1), B, F), ((1, 0), D, H), ((1, 1), H, F)): z = k & e(m, n); o[i::2, j::2][z] = m[z]
    return o


# ---------- mouvement ----------
def glisse(a, dx, dy):
    """Déplace chaque pixel de dx, dy sans en mélanger deux."""
    h, w = a.shape[:2]; y, x = np.mgrid[0:h, 0:w]; sx, sy = np.rint(x - np.rint(dx)).astype(int), np.rint(y - np.rint(dy)).astype(int)
    ok = (sx >= 0) & (sx < w) & (sy >= 0) & (sy < h); o = np.zeros_like(a); o[ok] = a[sy[ok], sx[ok]]; return o


def tourne(a, ang, piv, grand=None):
    b = agrandi(agrandi(a)) if grand is None else grand; h, w = a.shape[:2]; y, x = np.mgrid[0:h, 0:w]; k = math.radians(ang); X, Y = x - piv[0], y - piv[1]
    u = np.floor((X * math.cos(k) + Y * math.sin(k) + piv[0] + .5) * 4).astype(int); v = np.floor((-X * math.sin(k) + Y * math.cos(k) + piv[1] + .5) * 4).astype(int)
    ok = (u >= 0) & (u < 4 * w) & (v >= 0) & (v < 4 * h); o = np.zeros_like(a); o[ok] = b[v[ok], u[ok]]; return o


def pile(*l):
    o = l[0].copy()
    for q in l[1:]: m = q[..., 3] > 0; o[m] = q[m]
    return o


def bouche(o, base, E=1):
    """Bouche les fentes d'un ou deux pixels (fois E) ouvertes entre deux calques."""
    for _ in range(int(2 * E)):
        m = o[..., 3] > 0; pres = lambda ax, s: np.any([np.roll(m, s * i, ax) for i in range(1, int(2 * E) + 1)], 0)
        trou = ~m & (base[..., 3] > 0) & ((pres(0, 1) & pres(0, -1)) | (pres(1, 1) & pres(1, -1)))
        for ax, s in ((0, 1), (1, -1), (1, 1), (0, -1)): q = trou & (o[..., 3] == 0) & np.roll(m, s, ax); o[q] = np.roll(o, s, ax)[q]
    return o


def net(q):
    l, _ = nd.label(q[..., 3] > 0, np.ones((3, 3))); t = np.bincount(l.ravel()); o = q.copy(); o[t[l] < 5] = 0; return cerne(o)


FIN = [(0, 1 / 3)]                                             # avec E = 3 : un pixel du dessin reste un pixel


class Perso:
    """Dessin réduit et ses repères : X, Y = position de chaque petit pixel dans le grand dessin ; E : 1, ou 2 et plus pour les géants et les rois."""
    def __init__(s, a, zx, zy, E):
        f = lambda z: [(u, v * E) for u, v in z]; s.E = E; s.M = int(M * E); s.fin = zx == FIN; s.cx, s.cy = Carte(a.shape[1], f(zx)), Carte(a.shape[0], f(zy)); s.a = np.pad(reduit(a, s.cx, s.cy), ((s.M, int(4 * E)), (s.M, s.M), (0, 0)))
        s.y, s.x = np.mgrid[0:s.a.shape[0], 0:s.a.shape[1]]; s.X = s.cx.grand(s.x - s.M + .5); s.Y = s.cy.grand(s.y - s.M + .5)
        s.X = np.where(s.x < s.M, -1, s.X); l = np.nonzero(s.a[..., 3].any(1))[0]; s.sol = l.max() + 1; s.haut = s.sol - l.min()
    def fx(s, u): return s.cx.petit(u) + s.M
    def fy(s, v): return s.cy.petit(v) + s.M


def marche(P, p, pattes, pas, bob, tete=None, queue=None, mou=None, ailes=()):
    """pattes : (zone, hanche, sol, phase, devant). La patte glisse au sol puis se lève pour revenir."""
    E = P.E; vis = P.a[..., 3] > 0; m = np.zeros_like(vis); arr, dev = [], []; b = round(bob * E * math.sin(2 * p) - .2)
    for z, (ex, ey), s, amp in ailes: z = z(P.X, P.Y) & vis & ~m; m |= z; arr.append(glisse(tourne(coupe(P.a, z), amp * s * math.sin(p), (P.fx(ex), P.fy(ey))), 0. * P.x, 0. * P.x + b))
    for z, hy, sol, q, d in pattes:
        z = z(P.X, P.Y) & vis & ~m; m |= z; s, up = math.sin(p + q), max(0., math.cos(p + q)); r = ramp(P.y, P.fy(hy), P.fy(sol))
        (dev if d else arr).append(glisse(coupe(P.a, z), pas * E * s * r, b * (1 - r) - round(up * pas * E * .8) * ramp(P.y, P.fy(hy), P.fy(sol) - 2 * E)))
    dy = 0. * P.x + b
    if tete: dy = dy + tete[2] * E * ramp(P.x, P.fx(tete[0]), P.fx(tete[1])) * math.sin(2 * p + 1)
    if queue: dy = dy + queue[1] * E * ramp(P.fx(queue[0]) - P.x, 0, 9 * E) * math.sin(p)
    return bouche(pile(*arr, glisse(coupe(P.a, ~m), 0. * P.x if mou is None else mou(P, p), dy), *dev), P.a, E if P.fin else 1)


def bond(P, p, haut):
    t = (p / T) % 1; air = math.sin(math.pi * (t - .25) / .6) if .25 < t < .85 else 0.; sq = .1 if t < .2 or t > .88 else (-.04 if air > 0 else 0.)
    return glisse(P.a, 0. * P.x, (P.sol - P.y) * sq - air * haut * P.E)


def flotte(P, p):
    """Lévitation : la robe ondule de plus en plus vers le bas."""
    y0 = P.sol - P.haut * .6; return glisse(P.a, 1.7 * P.E * ramp(P.y, y0, P.sol) ** 1.5 * np.sin(p - (P.y - y0) * .22 / P.E), 0. * P.x - P.E - .9 * P.E * math.sin(p))


def vole(P, p, ailes, bob=4):
    """Battement : chaque aile (zone, épaule, sens, degrés) tourne autour de son épaule, le corps monte quand elles descendent."""
    vis = P.a[..., 3] > 0; m = np.zeros_like(vis); l = []; b = round(-bob * P.E * math.sin(p + .6) * (1 if P.fin else .4) / (3 if P.fin else 1))
    for z, (ex, ey), s, amp in ailes: z = z(P.X, P.Y) & vis & ~m; m |= z; l.append(tourne(coupe(P.a, z), amp * s * math.sin(p), (P.fx(ex), P.fy(ey))))
    o = bouche(pile(*l, coupe(P.a, ~m)), P.a, 1); return glisse(o, 0. * P.x, 0. * P.x + b)


def frappe(P, genre, s=1.):
    """Cinq images : deux d'élan, le choc, deux de retour."""
    s *= P.E; e, o, H = ramp(P.sol - P.y, 0, P.haut), [], P.sol - P.y
    if genre == "bete":
        for tx, up in ((-2, 2), (-3, 5), (6, -2), (5, -1), (1, 0)): o.append(glisse(P.a, 0. * P.x + tx * s, -up * s * ramp(P.x, P.M + 6 * s, P.a.shape[1] - P.M) * ramp(H, 0, 4 * P.E)))
    elif genre == "saut":
        for tx, ty, sh, sq in ((-1, 0, -1, .12), (1, -4, -2, -.05), (6, -1, 3, 0), (5, 0, 2, .1), (2, 0, 0, 0)): o.append(glisse(P.a, tx * s + sh * s * e, ty * s + H * sq))
    else:
        for tx, sh, sq in ((-1, -2, 0), (-1, -4, -.04), (4, 5, .1), (4, 4, .07), (1, 1, 0)): o.append(glisse(P.a, tx * s + sh * s * e ** 1.3, H * sq))
    return o


# ---------- couleurs ----------
def teinte(a, f):
    o = a.copy(); m = a[..., 3] > 0; cols, inv = np.unique(a[m][:, :3], axis=0, return_inverse=True)
    new = np.array([[round(255 * min(1, max(0, c))) for c in colorsys.hsv_to_rgb(*f(*colorsys.rgb_to_hsv(*(q / 255.))))] for q in cols], np.uint8); o[m, :3] = new[inv.reshape(-1)]; return o

def spectre(h, s, v): return (.47, .30 + .35 * (1 - v), v * .95 + .10) if v > .14 and not (h < .1 and s > .4 and v > .7) else (.48, .5, v)
def braise(h, s, v):
    if s < .35 and v > .45: return (.09, .45, v)
    return (.02 + .10 * v, .95, min(1, v * 1.9)) if v > .28 else (.98, .35, v * .8)
def braise_y(h, s, v): return (.01, min(1, s * 2.), min(1, v * 1.2)) if .6 < h < .95 and v > .12 else (h, s, v)
def ivoire(h, s, v):
    if (h > .9 or h < .03) and s > .5: return (.45, .65, v * .95)
    return (.10, .16, min(1, v * 1.7 + .12)) if .5 < h < .75 and v > .12 else (h, s, v)
def jade(h, s, v):
    if (h > .85 or h < .02) and s > .45: return (.43, .75, min(1, v * 1.15))
    return (.48, .55, v) if h < .105 and s > .6 else (h, s, v)
VARIANTES = {"loup": ("loup_spectre", spectre), "buffle": ("buffle_braise", braise), "yaksha": ("yaksha_braise", braise_y), "taureau": ("taureau_os", ivoire), "dragon": ("dragon_jade", jade)}


# ---------- monstres ----------
def poly(*pts):
    def f(X, Y):
        im = Image.new("L", (1200, 1200)); ImageDraw.Draw(im).polygon([(x * 4 + 40, y * 4 + 40) for x, y in pts], fill=1); g = np.array(im) > 0
        return g[np.clip((Y * 4 + 40).astype(int), 0, 1199), np.clip((X * 4 + 40).astype(int), 0, 1199)]
    return f


B, PH = math.pi, [T * i / 8 for i in range(8)]
boite = lambda x0, y0, x1, y1: (lambda X, Y: (X >= x0) & (X < x1) & (Y >= y0) & (Y < y1))
# réduction : (largeur, [(début, échelle) de haut en bas]) ; la tête d'une bête est aussi élargie
TAILLE = {
    "singe": (.29, [(0, .38), (47, .26), (82, .23)]), "leopard": ([(0, .24), (88, .34)], [(0, .36), (56, .27)]), "renarde": ([(0, .27), (80, .37)], [(0, .36), (66, .27)]),
    "loup": ([(0, .24), (66, .31)], [(0, .32), (72, .25)]), "buffle": ([(0, .26), (74, .33)], [(0, .32), (72, .26)]), "crapaud": (.30, [(0, .34), (64, .27)]), "goule": (.31, [(0, .32), (64, .26)]),
    "jiangshi": (.29, [(0, .42), (46, .27), (72, .22)]), "mariee": (.31, [(0, .41), (44, .25), (70, .22)]), "terracotta": (.29, [(0, .38), (56, .27), (80, .23)]), "yaksha": (.32, [(0, .42), (66, .31), (106, .24)]),
    "taureau": (.29, [(0, .34), (48, .27), (82, .24)]), "dragon": (.28, [(0, .33), (50, .28), (80, .25)]),
}
PATTES = {   # (zone, hanche, sol, phase, devant), pas, tête (de, à, amplitude), queue (avant x, amplitude)
    "loup": ([(poly((48, 74), (66, 74), (72, 99), (49, 99)), 76, 98, B, 0), (poly((27, 78), (41, 86), (41, 103), (27, 103)), 80, 100, 0, 1), (poly((66, 80), (84, 78), (92, 90), (104, 93), (104, 103), (84, 103), (76, 92)), 80, 100, B * .9, 1)], 2.4, (78, 112, .8), (34, 1.4)),
    "buffle": ([(poly((30, 81), (45, 81), (54, 105), (32, 105)), 82, 103, B, 0), (poly((78, 82), (86, 82), (86, 94), (94, 94), (94, 82), (108, 105), (94, 105), (94, 97), (86, 97)), 82, 103, .3, 0), (poly((3, 80), (24, 86), (24, 105), (3, 105)), 82, 103, 0, 1), (poly((52, 92), (60, 80), (79, 80), (78, 99), (54, 102)), 82, 99, B + .3, 1)], 2, (78, 112, .8), (28, 1.2)),
    "leopard": ([(poly((62, 82), (76, 84), (78, 102), (66, 102)), 84, 100, B, 0), (poly((102, 78), (114, 78), (120, 102), (108, 102)), 80, 100, 0, 0), (poly((47, 76), (64, 84), (68, 102), (46, 102)), 82, 100, 0, 1), (poly((86, 78), (102, 80), (108, 102), (92, 102)), 80, 100, B, 1)], 2.4, (86, 118, .7), (46, 1.4)),
    "renarde": ([(poly((60, 80), (72, 80), (78, 97), (62, 97)), 82, 96, B, 0), (poly((94, 82), (104, 80), (114, 98), (100, 98)), 84, 98, 0, 0), (poly((35, 84), (48, 83), (47, 95), (34, 95)), 84, 95, 0, 1), (poly((80, 82), (94, 84), (104, 102), (90, 102)), 84, 100, B, 1)], 2.4, (80, 114, .7), (46, 1.2)),
    "dragon": ([(boite(57, 80, 73, 114), 82, 110, 0, 0), (boite(92, 84, 112, 114), 86, 110, B, 0), (boite(28, 84, 48, 114), 86, 110, B, 1), (boite(74, 84, 92, 114), 86, 110, 0, 1)], 2, (92, 140, 1), (22, .8)),
    "singe": ([(boite(33, 84, 66, 118), 84, 112, 0, 0), (boite(81, 84, 105, 118), 84, 112, B, 0)], 2, None, (32, 1.2)), "goule": ([(boite(18, 82, 43, 118), 80, 112, 0, 0), (boite(70, 84, 96, 118), 80, 112, B, 0)], 2, None, None),
    "terracotta": ([(boite(10, 84, 50, 118), 82, 112, 0, 0), (boite(76, 88, 98, 118), 84, 112, B, 0)], 2, None, None), "taureau": ([(boite(28, 88, 58, 118), 86, 110, 0, 0), (boite(82, 88, 104, 118), 86, 110, B, 0)], 2, None, None),
}
# monstres et gardiens ajoutés : mêmes tables, en un seul endroit. roi : gardien ; saut, bete ou arme : sa façon de frapper
NEUFS = {
    "sanglier": dict(pattes=([(poly((38, 84), (50, 84), (57, 106), (40, 106)), 84, 104, B, 0), (poly((82, 84), (98, 88), (108, 108), (92, 108)), 86, 104, 0, 0), (poly((8, 82), (38, 84), (24, 94), (22, 108), (6, 108)), 84, 104, 0, 1), (poly((52, 78), (67, 84), (70, 110), (55, 110)), 82, 106, B, 1)], 2.6, (84, 118, .8), (20, 1.)), frappe="bete"),
    "faucon": dict(pied=72, ailes=[(poly((-9, -2), (30, 10), (52, 22), (70, 50), (58, 77), (40, 70), (-9, 44)), (62, 60), 1, 15), (poly((136, 2), (136, 36), (98, 64), (84, 53), (86, 46), (112, 4)), (90, 55), -1, 15)], frappe="bete"),
    "araignee": dict(pattes=([(boite(23, 79, 36, 116), 80, 108, B, 0), (boite(61, 84, 74, 116), 84, 108, 0, 0), (boite(83, 84, 96, 116), 84, 110, B, 0), (poly((0, 78), (20, 76), (12, 116), (0, 116)), 80, 108, 0, 1), (poly((37, 88), (51, 84), (46, 116), (36, 116)), 86, 110, B, 1), (poly((93, 76), (112, 82), (113, 117), (102, 117)), 80, 110, 0, 1)], 2.8, (80, 112, 1.), (36, 1.2)), frappe="bete"),
    "bambou": dict(pattes=([(poly((20, 84), (54, 82), (62, 98), (30, 114), (14, 114)), 84, 110, 0, 0), (poly((66, 86), (78, 86), (94, 90), (103, 114), (84, 114), (80, 100), (64, 96)), 86, 110, B, 0)], 2.2, None, None), frappe="arme"),
    "poupee": dict(pattes=([(poly((16, 92), (39, 92), (39, 104), (30, 114), (16, 114)), 92, 110, 0, 0), (poly((72, 92), (86, 96), (89, 106), (98, 108), (98, 114), (84, 114), (72, 104)), 92, 110, B, 0)], 2., None, None), frappe="saut"),
    "corbeau": dict(pattes=([(poly((30, 103), (47, 99), (47, 114), (30, 114)), 99, 110, 0, 0), (poly((88, 102), (96, 98), (103, 114), (88, 114)), 99, 110, B, 0)], 1.8, None, None), ailes=[(poly((-2, 4), (40, 26), (54, 48), (50, 64), (30, 62), (-2, 34)), (54, 52), 1, 11), (poly((130, 8), (130, 30), (104, 64), (88, 56), (90, 42)), (88, 58), -1, 11)], frappe="arme"),
    "juge": dict(pattes=([(poly((24, 86), (36, 88), (36, 114), (14, 114)), 88, 110, 0, 0), (poly((94, 86), (106, 86), (121, 114), (97, 114)), 88, 110, B, 0)], 1.6, None, None), frappe="arme", roi=1),
    "scorpion": dict(miroir=1, pattes=([(poly((4, 84), (16, 82), (16, 104), (4, 104)), 84, 100, B, 0), (poly((16, 80), (31, 78), (31, 106), (14, 106)), 82, 102, 0, 0), (poly((32, 84), (46, 82), (43, 110), (31, 110)), 84, 106, B, 1), (poly((57, 94), (78, 90), (102, 103), (102, 110), (54, 110)), 90, 106, .6, 1)], 1.8, None, None), frappe="bete"),
    "lion": dict(pattes=([(poly((46, 88), (66, 90), (70, 109), (50, 109)), 88, 106, B, 0), (poly((26, 86), (46, 86), (40, 96), (34, 111), (12, 111), (18, 96)), 86, 107, 0, 1), (poly((84, 86), (99, 84), (118, 98), (118, 111), (95, 111), (84, 103)), 86, 107, B, 1)], 2.2, (70, 106, .7), (22, 1.4)), frappe="bete"),
    "golem": dict(pattes=([(poly((62, 88), (82, 78), (88, 98), (90, 110), (62, 110)), 84, 106, B, 0), (poly((88, 70), (102, 70), (118, 92), (118, 107), (94, 107), (89, 92)), 72, 103, 0, 0), (poly((40, 76), (58, 80), (58, 96), (48, 102), (46, 111), (16, 111), (30, 98), (30, 88)), 80, 107, 0, 1), (poly((8, 62), (44, 62), (38, 92), (8, 92)), 62, 88, B, 1)], 2., (76, 100, .6), None), frappe="bete"),
    "cendres": dict(pied=60, pattes=([(poly((28, 96), (48, 96), (40, 108), (26, 121), (12, 121), (18, 106)), 92, 116, 0, 0), (poly((78, 96), (92, 94), (94, 106), (103, 121), (86, 121), (78, 106)), 92, 115, B, 0)], 1.6, None, None), frappe="arme", roi=1,
        mou=lambda P, p: 1.5 * P.E * (ramp(P.fx(34) - P.x, 0, 20 * P.E) + ramp(P.x - P.fx(92), 0, 16 * P.E)) * ramp(P.y, P.fy(72), P.fy(112)) * np.sin(p - P.y * .1 / P.E)),
    "ours": dict(pied=58, pattes=([(poly((54, 92), (82, 92), (86, 114), (54, 114)), 90, 109, 0, 0), (poly((92, 74), (112, 74), (112, 104), (92, 104)), 76, 99, B, 0), (poly((8, 84), (46, 88), (34, 100), (32, 114), (6, 114)), 86, 109, B, 1), (poly((66, 74), (86, 72), (90, 97), (66, 97)), 74, 94, 0, 1)], 2.2, (82, 116, .8), None), frappe="bete", roi=1),
    "mante": dict(pattes=([(poly((12, 84), (48, 82), (60, 93), (40, 98), (32, 115), (12, 115)), 84, 110, 0, 0), (poly((76, 82), (94, 78), (107, 104), (107, 113), (86, 113), (76, 92)), 82, 107, B, 0)], 2., None, None), ailes=[(poly((6, 5), (62, 5), (62, 28), (50, 50), (35, 54), (24, 64), (18, 106), (6, 106)), (44, 54), 1, 5), (poly((97, 18), (124, 18), (124, 106), (107, 106), (107, 80), (97, 76)), (98, 72), -1, 5)], frappe="arme", roi=1),
    "salamandre": dict(pattes=([(poly((96, 77), (107, 77), (107, 92), (97, 92)), 78, 90, B, 0), (poly((78, 90), (97, 86), (105, 104), (80, 104)), 88, 101, 0, 0), (poly((34, 96), (48, 94), (52, 106), (31, 106)), 95, 104, B, 1)], 2.4, (88, 116, 1.), (34, 1.8)), frappe="bete"),
    "empereur": dict(pattes=([(poly((34, 76), (62, 78), (62, 94), (46, 104), (28, 119), (10, 119), (22, 100)), 78, 114, 0, 0), (poly((79, 74), (100, 78), (113, 100), (127, 119), (106, 119), (92, 98), (79, 94)), 78, 114, B, 0)], 2., None, None), frappe="arme", roi=1),
}
for k in NEUFS: TAILLE[k] = NEUFS[k].get("taille") or ((.28, [(0, .33), (50, .28), (80, .25)]) if "roi" in NEUFS[k] else (.30, [(0, .33), (60, .27)]))


def dessin(k, brut=False):
    a = lit(GEN + k + ".png")
    if k == "jiangshi": a[113:, 10:96][a[113:, 10:96, 1] > 110] = 0          # trait de sol
    if k in NEUFS and "miroir" in NEUFS[k]: a = a[:, ::-1].copy()
    if k == "corbeau": a[74:94, :19] = 0                      # plume perdue
    if k == "dragon":                                         # la tête regardait en arrière : retournée vers l'avant
        a = np.pad(a, ((0, 0), (0, 24), (0, 0))); y, x = np.mgrid[0:128, 0:152]; z = y < 51; t = coupe(a, z & (x >= 62)); a[z & (x >= 58)] = 0; a[(x > 107) & (y >= 48) & (y < 84)] = 0
        t = np.roll(t[:, ::-1], 56, 1); t[:, :80] = 0; a = pile(a, t)
    if brut: return a
    n = (a[..., 3] > 0) & (a[..., :3].max(-1) < 44); a[n, :3] += np.array((34, 28, 40) if k == "singe" else (16, 13, 24), np.uint8)       # les noirs se détachent du contour
    return a


def yaksha(zx, zy, E):
    big = np.pad(lit(GEN + "yaksha.png")[:, ::-1], ((26, 0), (10, 10), (0, 0))); P = Perso(big, zx, zy, E)
    X, Y = P.X - 10, P.Y - 26; vis = P.a[..., 3] > 0; c = P.a[..., :3].astype(int); gris = vis & (np.ptp(c, 2) < 26) & (X > 80) & (Y > 80) & (Y < 113) & ~((X < 91) & (Y > 92))
    bras = vis & (((X >= 70) & (Y >= 44) & (Y < 88) & ~((X < 76) & (Y > 66))) | gris) & ~((X < 84) & (Y > 88) & ~gris); ep = (P.fx(10 + 72), P.fy(26 + 52)); gb = agrandi(agrandi(coupe(P.a, bras)))
    Aj, Bj = vis & (X < 45) & (Y >= 97), vis & (X >= 62) & (Y >= 97) & ~bras; hy, sol = P.fy(26 + 90), P.fy(26 + 112); corps = coupe(P.a, ~(Aj | Bj | (bras & (X >= 74))))
    def pose(p=0., pas=0, ang=0, pen=0, dx=0, bas=0):
        l = []; pas *= E; pen *= E; dx *= E; bas *= E
        for z, q in ((Aj, p), (Bj, p + B)): l.append(glisse(coupe(P.a, z), pas * math.sin(q) * ramp(P.y, hy, sol), -round(max(0., math.cos(q)) * pas * .8) * ramp(P.y, hy, sol - 2 * E)))
        h = lambda q: glisse(q, pen * ramp(sol - P.y, 3 * E, P.haut) + dx * ramp(sol + 1 - P.y, 0, 6 * E), bas * ramp(sol + 1 - P.y, 0, 6 * E) + 0. * P.x)
        return pile(bouche(pile(l[0], l[1], h(corps)), coupe(P.a, ~bras), E if P.fin else 1), h(tourne(P.a, ang, ep, gb)))
    return P, [pose(p, 2, 4 * math.sin(p), .5, 0, -round(abs(math.sin(p)))) for p in PH], [pose(ang=-60, pen=-2, dx=-1), pose(ang=-125, pen=-3, dx=-1.5), pose(ang=8, pen=5, dx=3, bas=2), pose(ang=14, pen=4, dx=3, bas=1), pose(ang=5, pen=1.5, dx=1)]


def balaie(a):
    """Retire les miettes détachées du dessin par les découpes."""
    l, n = nd.label(a[..., 3] > 0, np.ones((3, 3))); o = a.copy()
    if n > 1: o[np.isin(l, 1 + np.nonzero(np.bincount(l.ravel())[1:] < 14)[0])] = 0
    return o


def monstre(k, fin=False):
    """fin : dessin d'origine à sa taille réelle, sans réduction ni contour ajouté (préfixe fin_)."""
    zx, zy = TAILLE[k]; zx = zx if isinstance(zx, list) else [(0, zx)]; neuf = NEUFS.get(k, {}); roi = k in ("taureau", "dragon") or "roi" in neuf
    for E, suf in (((3, ""),) if fin else ((2.5, ""),) if roi else ((1, ""), (2, "_g"))):
        if fin: zx = zy = FIN
        if k == "yaksha": P, w, a = yaksha(zx, zy, E)
        else:
            P = Perso(dessin(k, fin), zx, zy, E)
            if neuf: w = [vole(P, p, neuf["ailes"]) for p in PH] if "pattes" not in neuf else [marche(P, p, neuf["pattes"][0], neuf["pattes"][1], .7, *neuf["pattes"][2:], mou=neuf.get("mou"), ailes=neuf.get("ailes", ())) for p in PH]
            elif k in PATTES:
                pattes, pas, tete, queue = PATTES[k]; cape = (lambda P, p: 1.8 * P.E * ramp(P.fx(48) - P.x, 0, 12 * P.E) * ramp(P.y, P.fy(55), P.fy(110)) * np.sin(p - P.y * .1 / P.E)) if k == "taureau" else None
                w = [marche(P, p, pattes, pas, .7, tete, queue, cape) for p in PH]
            else: w = [flotte(P, p) if k == "mariee" else bond(P, p, 5) for p in PH]
            a = frappe(P, neuf["frappe"] if neuf else "bete" if k in ("loup", "buffle", "leopard", "renarde", "dragon") else "saut" if k in ("crapaud", "jiangshi") else "arme")
        if neuf: w, a = [balaie(i) for i in w], [balaie(i) for i in a]
        w, a = (w, a) if fin else ([net(i) for i in w], [net(i) for i in a])
        for n, f in ((k, None), VARIANTES.get(k, (None, None))):
            if n:
                for t, l in (("walk", w), ("attack", a)): Image.fromarray(np.concatenate([teinte(i, f) if f else i for i in l], 1)).save(f"{SPR}{'fin_' * fin}{n}{suf}_{t}.png")
        xs = np.nonzero(P.a[P.sol - int(2 * E):P.sol, :, 3].any(0))[0]
        if "pied" in neuf: xs = np.array([round(P.fx(neuf["pied"]))] * 2)
        if fin: return k, (int(xs.min() + xs.max()) // 2, int(P.sol) + 1), int(P.haut)
        print(f'"{k}{suf}": origin Vector2({(xs.min() + xs.max()) // 2}, {P.sol + 1}) haut {P.haut} large {np.ptp(np.nonzero(P.a[..., 3].any(0))[0])}')


# ---------- arme et lanterne ----------
CW, CH, OX, SOL = 92, 76, 36, 66                               # cadre du héros ; pieds en (36, 66)
# arme : (poignée dans le dessin, angle du dessin, miroir, échelles le long de l'axe devant / derrière, échelle en travers)
ARMES = {"jian": ((25, 96), -41.3, 1, .20, .20, .27), "baton": ((64, 62), -37.3, 1, .29, .29, .34), "guandao": ((90, 61), 180, -1, .30, .52, .38),
         "lance": ((38, 85), -43.1, 1, .26, .26, .31), "hache": ((31, 86), -45.4, 1, .235, .235, .30), "eventail": ((65, 91), -90, 1, .25, .25, .25), "croissant": ((85, 33), 129.4, 1, .24, .24, .28), "sabre": ((29, 93), -43.2, 1, .205, .205, .27)}
def arme(img, main, ang, genre, src, k=6, doigts=None):
    """Pose l'arme dessinée sous l'angle voulu, réduite d'un coup depuis le grand dessin. doigts : couleurs du poing, qui repassent devant le manche."""
    (gx, gy), a0, mir, ed, er, es = ARMES[genre]; h, w = img.shape[:2]; f = (np.arange(k) + .5) / k; q, q0 = math.radians(ang), math.radians(a0)
    y = (np.arange(h)[:, None] + f).ravel()[:, None] - main[1]; x = (np.arange(w)[:, None] + f).ravel()[None] - main[0]; t, s = x * math.cos(q) + y * math.sin(q), -x * math.sin(q) + y * math.cos(q); t = t / np.where(t > 0, ed, er); s = s / es * mir
    u, v = np.floor(gx + .5 + t * math.cos(q0) - s * math.sin(q0)).astype(int), np.floor(gy + .5 + t * math.sin(q0) + s * math.cos(q0)).astype(int); ok = (u >= 0) & (u < 128) & (v >= 0) & (v < 128)
    p = np.zeros((*u.shape, 4), np.uint8); p[ok] = src[v[ok], u[ok]]; o = centre(p.reshape(h, k, w, k, 4).transpose(0, 2, 1, 3, 4).reshape(h, w, k * k, 4), .38)
    m = o[..., 3] > 0; b = nd.binary_dilation(m) & ~m & (img[..., 3] > 0); o[b] = (*ENCRE, 255); c = img[..., :3].astype(int); yy, xx = np.mgrid[0:h, 0:w]
    peau = (c[..., 0] > 190) & (c[..., 1] > 110) if doigts is None else np.any([(c == d).all(-1) for d in doigts], 0)
    o[(img[..., 3] > 0) & peau & (np.hypot(xx + .5 - main[0], yy + .5 - main[1]) < 2.6)] = 0
    return pile(img, o)


def tenue(genre, f=None):
    a = lit(f or f"{GEN}tenue_{genre}.png"); y, x = np.mgrid[0:128, 0:128]
    if genre == "guandao": a[(y > 63) & (x < 19) | (y > 66) & (x > 108)] = 0     # sans les pompons
    if genre == "jian": a[(y > 113)] = 0
    if genre == "lance": a[(y > 92) & (x > 30)] = 0
    if genre == "eventail": a[(y > 59) & (x < 17)] = 0
    if genre == "croissant": a[(y > 29) & (x > 90)] = 0
    if genre == "sabre": a[(y > 88) & (x > 33)] = 0
    m = a[..., 3] > 0; a[m, :3] = np.clip(a[m, :3].astype(float) * 1.12 + 8, 0, 255); return a


def lanterne():
    s = lit(SOU + "lanterne_idle.png"); L = s.shape[1] // 8; Image.fromarray(np.concatenate([cerne(np.pad(reduit(s[:, i * L:i * L + L], Carte(L, [(0, .40)]), Carte(s.shape[0], [(0, .40)])), ((1, 1), (1, 1), (0, 0)))) for i in range(8)], 1)).save(SPR + "lanterne_idle.png")
    i = Image.open(SPR + "lanterne_idle.png"); i.resize((i.width * 2, i.height * 2), 0).save(SPR + "lanterne_bulle_idle.png"); print("lanterne", i.width // 8, i.height)


def originaux():
    """Tous les monstres en pixels fins ; pieds et hauteurs dans scripts/fins.gd."""
    from multiprocessing import Pool
    with Pool() as p: l = p.starmap(monstre, [(k, True) for k in TAILLE])
    t = [(n, o, h) for k, o, h in l for n in (k, VARIANTES.get(k, (None,))[0]) if n]
    open(os.path.join(ICI, "scripts", "fins.gd"), "w").write("class_name Fins\n## Monstres d'origine en pixels fins : [pieds dans l'image, hauteur]. Écrit par tools/chibi.py originaux.\n\nconst T := {\n" + "".join(f'\t"{n}": [Vector2({o[0]}, {o[1]}), {h}.0],\n' for n, o, h in t) + "}\n")


if __name__ == "__main__":
    for k in sys.argv[1:] or ["lanterne", "originaux", *TAILLE]: {"lanterne": lanterne, "originaux": originaux}.get(k, lambda: monstre(k))()

"""Personnages chibi en gros pixels : réduit les dessins de art/generes/ (grosse tête, corps court), puis les anime.
Un pixel dessiné vaut deux unités de jeu. La réduction garde des couleurs du dessin d'origine ; les mouvements sont calculés
à la taille finale, puis chaque image reçoit un contour extérieur. Les géants (suffixe _g) sont réduits deux fois moins.
Écrit assets/sprites/, les portraits, et affiche les pieds pour scripts/data.gd.
Usage : python3 tools/chibi.py [heros|nom de monstre...]"""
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


def bouche(o, base):
    """Bouche les fentes d'un ou deux pixels ouvertes entre deux calques."""
    for _ in range(2):
        m = o[..., 3] > 0; pres = lambda ax, s: np.any([np.roll(m, s * i, ax) for i in (1, 2)], 0)
        trou = ~m & (base[..., 3] > 0) & ((pres(0, 1) & pres(0, -1)) | (pres(1, 1) & pres(1, -1)))
        for ax, s in ((0, 1), (1, -1), (1, 1), (0, -1)): q = trou & (o[..., 3] == 0) & np.roll(m, s, ax); o[q] = np.roll(o, s, ax)[q]
    return o


def net(q):
    l, _ = nd.label(q[..., 3] > 0, np.ones((3, 3))); t = np.bincount(l.ravel()); o = q.copy(); o[t[l] < 5] = 0; return cerne(o)


class Perso:
    """Dessin réduit et ses repères : X, Y = position de chaque petit pixel dans le grand dessin ; E : 1, ou 2 et plus pour les géants et les rois."""
    def __init__(s, a, zx, zy, E):
        f = lambda z: [(u, v * E) for u, v in z]; s.E = E; s.M = int(M * E); s.cx, s.cy = Carte(a.shape[1], f(zx)), Carte(a.shape[0], f(zy)); s.a = np.pad(reduit(a, s.cx, s.cy), ((s.M, int(4 * E)), (s.M, s.M), (0, 0)))
        s.y, s.x = np.mgrid[0:s.a.shape[0], 0:s.a.shape[1]]; s.X = s.cx.grand(s.x - s.M + .5); s.Y = s.cy.grand(s.y - s.M + .5)
        s.X = np.where(s.x < s.M, -1, s.X); l = np.nonzero(s.a[..., 3].any(1))[0]; s.sol = l.max() + 1; s.haut = s.sol - l.min()
    def fx(s, u): return s.cx.petit(u) + s.M
    def fy(s, v): return s.cy.petit(v) + s.M


def marche(P, p, pattes, pas, bob, tete=None, queue=None, mou=None):
    """pattes : (zone, hanche, sol, phase, devant). La patte glisse au sol puis se lève pour revenir."""
    E = P.E; vis = P.a[..., 3] > 0; m = np.zeros_like(vis); arr, dev = [], []; b = round(bob * E * math.sin(2 * p) - .2)
    for z, hy, sol, q, d in pattes:
        z = z(P.X, P.Y) & vis & ~m; m |= z; s, up = math.sin(p + q), max(0., math.cos(p + q)); r = ramp(P.y, P.fy(hy), P.fy(sol))
        (dev if d else arr).append(glisse(coupe(P.a, z), pas * E * s * r, b * (1 - r) - round(up * pas * E * .8) * ramp(P.y, P.fy(hy), P.fy(sol) - 2 * E)))
    dy = 0. * P.x + b
    if tete: dy = dy + tete[2] * E * ramp(P.x, P.fx(tete[0]), P.fx(tete[1])) * math.sin(2 * p + 1)
    if queue: dy = dy + queue[1] * E * ramp(P.fx(queue[0]) - P.x, 0, 9 * E) * math.sin(p)
    return bouche(pile(*arr, glisse(coupe(P.a, ~m), 0. * P.x if mou is None else mou(P, p), dy), *dev), P.a)


def bond(P, p, haut):
    t = (p / T) % 1; air = math.sin(math.pi * (t - .25) / .6) if .25 < t < .85 else 0.; sq = .1 if t < .2 or t > .88 else (-.04 if air > 0 else 0.)
    return glisse(P.a, 0. * P.x, (P.sol - P.y) * sq - air * haut * P.E)


def flotte(P, p):
    """Lévitation : la robe ondule de plus en plus vers le bas."""
    y0 = P.sol - P.haut * .6; return glisse(P.a, 1.7 * P.E * ramp(P.y, y0, P.sol) ** 1.5 * np.sin(p - (P.y - y0) * .22 / P.E), 0. * P.x - P.E - .9 * P.E * math.sin(p))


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


def dessin(k):
    a = lit(GEN + k + ".png")
    if k == "jiangshi": a[113:, 10:96][a[113:, 10:96, 1] > 110] = 0          # trait de sol
    if k == "dragon":                                         # la tête regardait en arrière : retournée vers l'avant
        a = np.pad(a, ((0, 0), (0, 24), (0, 0))); y, x = np.mgrid[0:128, 0:152]; z = y < 51; t = coupe(a, z & (x >= 62)); a[z & (x >= 58)] = 0; a[(x > 107) & (y >= 48) & (y < 84)] = 0
        t = np.roll(t[:, ::-1], 56, 1); t[:, :80] = 0; a = pile(a, t)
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
        return pile(bouche(pile(l[0], l[1], h(corps)), coupe(P.a, ~bras)), h(tourne(P.a, ang, ep, gb)))
    return P, [pose(p, 2, 4 * math.sin(p), .5, 0, -round(abs(math.sin(p)))) for p in PH], [pose(ang=-60, pen=-2, dx=-1), pose(ang=-125, pen=-3, dx=-1.5), pose(ang=8, pen=5, dx=3, bas=2), pose(ang=14, pen=4, dx=3, bas=1), pose(ang=5, pen=1.5, dx=1)]


def monstre(k):
    zx, zy = TAILLE[k]; zx = zx if isinstance(zx, list) else [(0, zx)]; roi = k in ("taureau", "dragon")
    for E, suf in (((2.5, ""),) if roi else ((1, ""), (2, "_g"))):
        if k == "yaksha": P, w, a = yaksha(zx, zy, E)
        else:
            P = Perso(dessin(k), zx, zy, E)
            if k in PATTES:
                pattes, pas, tete, queue = PATTES[k]; cape = (lambda P, p: 1.8 * P.E * ramp(P.fx(48) - P.x, 0, 12 * P.E) * ramp(P.y, P.fy(55), P.fy(110)) * np.sin(p - P.y * .1 / P.E)) if k == "taureau" else None
                w = [marche(P, p, pattes, pas, .7, tete, queue, cape) for p in PH]
            else: w = [flotte(P, p) if k == "mariee" else bond(P, p, 5) for p in PH]
            a = frappe(P, "bete" if k in ("loup", "buffle", "leopard", "renarde", "dragon") else "saut" if k in ("crapaud", "jiangshi") else "arme")
        w, a = [net(i) for i in w], [net(i) for i in a]
        for n, f in ((k, None), VARIANTES.get(k, (None, None))):
            if n:
                for t, l in (("walk", w), ("attack", a)): Image.fromarray(np.concatenate([teinte(i, f) if f else i for i in l], 1)).save(f"{SPR}{n}{suf}_{t}.png")
        xs = np.nonzero(P.a[P.sol - int(2 * E):P.sol, :, 3].any(0))[0]; print(f'"{k}{suf}": origin Vector2({(xs.min() + xs.max()) // 2}, {P.sol + 1}) haut {P.haut} large {np.ptp(np.nonzero(P.a[..., 3].any(0))[0])}')


# ---------- héros ----------
CW, CH, OX, SOL = 92, 76, 36, 66                               # cadre du héros ; pieds en (36, 66)
# arme : (poignée dans le dessin, angle du dessin, miroir, échelles le long de l'axe devant / derrière, échelle en travers)
ARMES = {"jian": ((25, 96), -41.3, 1, .20, .20, .27), "baton": ((64, 62), -37.3, 1, .29, .29, .34), "guandao": ((90, 61), 180, -1, .30, .52, .38)}
def arme(img, main, ang, genre, src, k=6):
    """Pose l'arme dessinée sous l'angle voulu, réduite d'un coup depuis le grand dessin."""
    (gx, gy), a0, mir, ed, er, es = ARMES[genre]; h, w = img.shape[:2]; f = (np.arange(k) + .5) / k; q, q0 = math.radians(ang), math.radians(a0)
    y = (np.arange(h)[:, None] + f).ravel()[:, None] - main[1]; x = (np.arange(w)[:, None] + f).ravel()[None] - main[0]; t, s = x * math.cos(q) + y * math.sin(q), -x * math.sin(q) + y * math.cos(q); t = t / np.where(t > 0, ed, er); s = s / es * mir
    u, v = np.floor(gx + .5 + t * math.cos(q0) - s * math.sin(q0)).astype(int), np.floor(gy + .5 + t * math.sin(q0) + s * math.cos(q0)).astype(int); ok = (u >= 0) & (u < 128) & (v >= 0) & (v < 128)
    p = np.zeros((*u.shape, 4), np.uint8); p[ok] = src[v[ok], u[ok]]; o = centre(p.reshape(h, k, w, k, 4).transpose(0, 2, 1, 3, 4).reshape(h, w, k * k, 4), .38)
    m = o[..., 3] > 0; b = nd.binary_dilation(m) & ~m & (img[..., 3] > 0); o[b] = (*ENCRE, 255); c = img[..., :3].astype(int); yy, xx = np.mgrid[0:h, 0:w]
    o[(img[..., 3] > 0) & (c[..., 0] > 190) & (c[..., 1] > 110) & (np.hypot(xx + .5 - main[0], yy + .5 - main[1]) < 2.6)] = 0
    return pile(img, o)


def tenue(genre):
    a = lit(f"{GEN}tenue_{genre}.png"); y, x = np.mgrid[0:128, 0:128]
    if genre == "guandao": a[(y > 63) & (x < 19) | (y > 66) & (x > 108)] = 0     # sans les pompons
    if genre == "jian": a[(y > 113)] = 0
    m = a[..., 3] > 0; a[m, :3] = np.clip(a[m, :3].astype(float) * 1.12 + 8, 0, 255); return a


# ---------- tenues : étoffe, écharpe et galon en trois tons (ombre, milieu, clair), puis une coiffe dessinée point par point ----------
TETE = "....nnnnnnn....|..nnNNNNNNnnn..|.nnNNNNNNNNnnn.|.nNNnnNNNnnNnn.|nnnnnnnnnnnnnnn|nnnnnsnnnssnnnn|nnnnssssssssssn|nnnssskssssksn.|nnnssskssssks..|nnnSsssssssss..|.nn.Sssssssss..|..n..SsssssS..."
RENARD = "..w........w...|.wow......wow..|.woow....woow..|.wwwwwwwwwwwww.|nwwwwwwwwwwwwww|nwwwwwoowwwwwww|nnwwwwwowwwwwww|nnwrrwwwwwrrwww|nnwwkkwwwkkwwww|nnwwwkwwwwkwwww|nnWrrwwwwwwrrw.|nn.Wwwwwwwkkw..|.n..WWwwwwww...|..n...WWWW....."
CAPUCHE = ".....vvvvvv......|...vvVVVVVVvv....|..vVVVVVVVVVVv...|.vVVVVVVVVVVVVv..|.vVVVvvvvvvvVVv..|vvVVvkkkkkkkkvVv.|vvVvkkkkkkkkkkvv.|vvVvkkeekkkeekvv.|vvVvkkkeekkkeekv.|vvVVvkkkkkkkkkvv.|.vvVVvkkkkkkkvv..|..vvVVvvvvvvvv...|....vvvvvvvv....."
CROISSANT = "h........h|hh......hh|.hh....hh.|.HhhhhhhH.|...HHHH..."
CORNES = "h..........h|hh........hh|Hh........hH|HHh......hHH|.HHh....hHH.|..HH....HH.."
BOIS = "h..h......h..h|.h.h......h.h.|.hhh......hhh.|..hh......hh..|..Hh......hH..|...HH....HH...|...HHrHHrHH..."
CHIGNON = "...hh...|..hjjh..|..njjn..|.HhhhhH."
TENUES = {
    "bambou": {"etoffe": ("1f3a1c", "3c6a2c", "86b04a"), "echarpe": ("6a4a1a", "a87a2c", "e0b858"), "galon": ("6a3a14", "9a5a20", "c8842e"), "chapeau": ("8a5a24", "c08a3c", "f0d080")},
    "renard": {"etoffe": ("8c8494", "cfc6cc", "fffaf0"), "echarpe": ("a83a10", "e8641c", "ff9a3c"), "galon": ("a83a10", "e8641c", "ffb050"), "tons": {"n": "3a2430", "o": "f07a24", "w": "fff6ea", "W": "cfc0c4", "r": "e03a28"}, "coiffe": ((33, 34, RENARD),)},
    "jade": {"etoffe": ("0c4a3e", "1c8a6a", "7ae0b0"), "echarpe": ("b8c8b8", "e4f0dc", "ffffff"), "galon": ("a87a2c", "f0c050", "fff0a0"), "tons": {"n": "1c1a28", "N": "3c3a54", "h": "f0c050", "H": "b07a28", "j": "5af0b0"}, "coiffe": ((33, 37, TETE), (37, 34, CHIGNON))},
    "nuit": {"etoffe": ("20123c", "3c2468", "7a50b8"), "echarpe": ("5a1a8c", "9a30d8", "d880ff"), "galon": ("7a50b8", "b080f0", "e8c8ff"), "tons": {"v": "2c1a50", "V": "4c3084", "e": "f0a0ff"}, "coiffe": ((32, 35, CAPUCHE),)},
    "braise": {"etoffe": ("4a0c10", "8c1a14", "e0481c"), "echarpe": ("c04a08", "ff8a1c", "ffd050"), "galon": ("ff8a1c", "ffc040", "fff0a0"), "tons": {"n": "2a0c14", "N": "6a1c1c", "k": "d02a08", "h": "ffc850", "H": "e06818"}, "coiffe": ((33, 37, TETE), (34, 32, CORNES))},
    "lune": {"etoffe": ("2c3c78", "5a78c0", "c0dcff"), "echarpe": ("8090c8", "c8d8f8", "ffffff"), "galon": ("d0b060", "ffe890", "ffffff"), "tons": {"n": "98a4cc", "N": "e4ecff", "k": "2c3c78", "h": "fff4b0", "H": "e0b850"}, "coiffe": ((33, 37, TETE), (35, 33, CROISSANT))},
    "dragon": {"etoffe": ("8a4a08", "d89020", "ffe070"), "echarpe": ("8c1014", "d82820", "ff6a40"), "galon": ("ffd050", "fff0a0", "ffffff"), "tons": {"n": "24141c", "N": "4c2c34", "h": "ffe070", "H": "c88018", "r": "e8302c"}, "coiffe": ((33, 37, TETE), (33, 31, BOIS))},
}
hexa = lambda h: [int(h[i:i + 2], 16) for i in (0, 2, 4)]


def habille(t, tete, *corps):
    """Reteint la tête et le corps à la taille finale, puis remplace le chapeau par la coiffe de la tenue."""
    def degrade(q, z, v, pts, tons): q[..., :3][z] = np.rint(np.stack([np.interp(v, pts, [hexa(u)[i] for u in tons]) for i in range(3)], -1))[z]
    def teint(q, etoffe):
        q = q.copy(); c = q[..., :3].astype(int); R, G, B_ = c[..., 0], c[..., 1], c[..., 2]; v = c.max(2); m = q[..., 3] > 0
        rouge = m & (R > 50) & (R > 1.9 * G) & (G < 72); galon = m & ~rouge & (R > 110) & (R - B_ > 60) & (G > 80) & (G < 225) & (B_ < 150); sombre = m & ~rouge & ~galon & (v < 112) & (np.ptp(c, 2) < 34)
        degrade(q, sombre, v, (0, 40, 84), etoffe); degrade(q, rouge, v, (80, 150, 225), t["echarpe"]); degrade(q, galon, v, (150, 215, 250), t["galon"]); return q
    if "coiffe" in t:
        tons = {"s": "f8dcc0", "S": "d8947c", "k": "181018", **t["tons"]}; tete = np.zeros_like(tete)
        for x0, y0, plan in t["coiffe"]:
            for j, l in enumerate(plan.split("|")):
                for i, k in enumerate(l):
                    if k != ".": tete[y0 + j, x0 + i] = (*hexa(tons[k]), 255)
    else: tete = teint(tete, t["chapeau"])
    return tete, *(teint(q, t["etoffe"]) for q in corps)


def heros():
    a, tete = lit(GEN + "hero_corps.png"), lit(GEN + "hero_tete.png"); y, x = np.mgrid[0:128, 0:128]; C = lambda q: [q[..., i].astype(int) for i in range(3)]
    rouge = lambda q: (lambda r, g, b: (q[..., 3] > 0) & (r > 55) & (r > 1.9 * g) & (g < 60))(*C(q)); r, g, b = C(a); peau = (r > 190) & (g > 120)
    corps = coupe(a, ~((y < 55) | (peau & (y < 60)) | ((x < 54) & (y < 58)))); z = rouge(corps); v = corps[..., 0].astype(float)
    for i in range(3): corps[..., i][z] = np.interp(v, (60, 90, 140), [q[i] for q in ((120, 16, 20), (164, 24, 24), (224, 48, 34))])[z]
    r, g, b = C(corps); gal = (corps[..., 3] > 0) & (abs(r - g) < 16) & (g > 66) & (g < 150) & ((y > 80) | (x > 84)) & (y < 109); corps[gal, :3] = (240, 184, 70)
    noir = (corps[..., 3] > 0) & (np.maximum(np.maximum(r, g), b) < 80) & (np.maximum(np.maximum(r, g), b) > 24) & (abs(r - b) < 20) & ~gal; corps[noir, :3] = np.minimum(corps[noir, :3].astype(int) + (12, 12, 24), 255)
    corps = coupe(corps, ~((x >= 97) & (y < 80))); poing = tete[80:88, 51:61]; tete = coupe(tete, (y <= 48) & ~((y >= 45) & rouge(tete) & (x < 85)))
    zb = (x >= 67) & (y >= 60) & (y <= 79) & ~((y > 75) & (x < 84)) & ~rouge(corps); bras = coupe(corps, zb); f0 = poing[..., 3] > 0; bras[68:76, 96:106][f0] = poing[f0]; buste = coupe(corps, ~(zb & (x >= 79)))
    cx, cy = Carte(128, [(0, .34)]), Carte(128, [(0, .32), (80, .29)]); ox, oy = OX - round(float(cx.petit(63))), SOL - round(float(cy.petit(112)))
    def cadre(q, px, py): o = Image.new("RGBA", (CW, CH)); o.paste(Image.fromarray(q), (px, py)); return np.array(o)
    X = lambda u: ox + float(cx.petit(u)); Y = lambda w: oy + float(cy.petit(w))
    buste, bras = cadre(reduit(buste, cx, cy), ox, oy), cadre(reduit(bras, cx, cy), ox, oy); hx, hy = Carte(128, [(0, .42)]), Carte(128, [(0, .46)]); t = reduit(tete, hx, hy)
    tete = cadre(t, round(X(77) - float(hx.petit(68))), round(Y(58) - float(hy.petit(49)))); ep, main = (X(72), Y(66)), (X(101), Y(72)); nu = V = (tete, buste, bras, agrandi(agrandi(bras))); y, x = np.mgrid[0:CH, 0:CW]
    def dessin_perso(f):
        """Personnage complet dessiné dans la pose du héros : mêmes coupes, sa propre tête, agrandie."""
        q = lit(f); m = nd.binary_fill_holes(q[..., 3] > 0) & (q[..., 3] == 0) & (nd.uniform_filter((q[..., 3] > 0).astype(float), 5) > .6); i = nd.distance_transform_edt(q[..., 3] == 0, return_distances=False, return_indices=True); q[m] = q[i[0], i[1]][m]
        v = q[..., :3].max(2); n = (q[..., 3] > 0) & (v < 80) & (v > 24) & (np.ptp(q[..., :3].astype(int), 2) < 24); q[n, :3] = np.minimum(q[n, :3].astype(int) + (14, 14, 22), 255)
        yy, xx = np.mgrid[0:128, 0:128]; haut = (yy < 55) | ((xx >= 72) & (yy < 62)); t = cadre(reduit(coupe(q, haut), hx, hy), round(X(77) - float(hx.petit(76))), round(Y(60) - float(hy.petit(60))))
        c = coupe(q, ~((yy < 55) | ((xx >= 72) & (yy < 60)) | ((xx >= 97) & (yy < 80)))); zb = (xx >= 67) & (yy >= 60) & (yy <= 79) & ~((yy > 75) & (xx < 84)); b = coupe(c, zb); b[68:76, 96:106][f0] = poing[f0]
        return t, cadre(reduit(coupe(c, ~(zb & (xx >= 79))), cx, cy), ox, oy), cadre(reduit(b, cx, cy), ox, oy)
    def pose(p=0., br=0., lame=-50., k=1., bob=0., pen=0., dx=0., leve=(0, 0), bas=0., genre="jian"):
        """k : écart des jambes ; pen : buste penché ; dx : tout le haut avance ; bas : flexion."""
        tete, buste, bras, gb = V; kk = 1 - (1 - k) * ramp(y, Y(78), Y(104)); up = np.where(x < OX, leve[0], leve[1]) * .6 * ramp(y, Y(88), Y(100)); bd = np.rint((bob + bas) * .6 * (1 - ramp(y, Y(84), Y(108))))
        onde = np.rint(1.3 * ramp(X(54) - x, 0, 10) * np.sin(p + (X(54) - x) * .32) * (y < Y(92))); av = lambda w: pen * .5 * ramp(Y(100) - w, 0, 22) + dx * .5 * ramp(Y(106) - w, 0, 7)
        sx = np.rint(OX + (x - np.rint(av(y)) - OX) / kk).astype(int); sy = np.rint(y - bd + up - onde).astype(int); ok = (sx >= 0) & (sx < CW) & (sy >= 0) & (sy < CH); c = np.zeros_like(buste); c[ok] = buste[sy[ok], sx[ok]]
        bb = round((bob + bas) * .6); tr = (round(float(av(ep[1]))), bb); h = np.roll(tete, (bb, round(float(av(Y(45))))), (0, 1)); b = np.roll(tourne(bras, br, ep, gb), (tr[1], tr[0]), (0, 1)); q = math.radians(br); ux, uy = main[0] - ep[0], main[1] - ep[1]
        mn = (ep[0] + tr[0] + ux * math.cos(q) - uy * math.sin(q), ep[1] + tr[1] + ux * math.sin(q) + uy * math.cos(q)); return arme(pile(h, c, b), (mn[0] + .5, mn[1] + .5), lame, genre, src[genre])
    src = {g: tenue(g) for g in ARMES}
    for nom, genre in ((n, g) for n in ("", *TENUES) for g in ARMES):
        V = nu
        f = f"{GEN}perso_{nom}.png"; vrai = os.path.exists(f)
        if nom: q = dessin_perso(f) if vrai else habille(TENUES[nom], *nu[:3]); V = (*q, agrandi(agrandi(q[2])))
        g0 = -52 if genre == "jian" else -38; P = lambda *u, **v: pose(*u, genre=genre, **v)
        out = {"idle": [P(p, br=2 * math.sin(p), lame=g0 + 2 * math.sin(p), bob=1 if 2 <= i <= 5 else 0) for i, p in enumerate(PH)],
               "run": [P(p, br=22, lame=18 if genre == "jian" else 10, k=(1.1, .72, .36, .7)[i % 4], bob=(1, 0, -2, -1)[i % 4], pen=6, leve=((0, 0), (2, 0), (3, 0), (0, 2), (0, 0), (0, 2), (0, 3), (2, 0))[i]) for i, p in enumerate(PH)],
               "attack": [P(.5, br=-105, lame=-150, pen=-3, dx=-2, k=.85), P(1.4, br=-70, lame=-70, pen=2, dx=3), P(2.4, br=-4, lame=4, pen=7, dx=6, k=1.15, bas=2), P(3.2, br=16, lame=30, pen=7, dx=6, k=1.15, bas=3), P(4.2, br=34, lame=50, pen=4, dx=4, k=1.1, bas=2), P(5.2, br=10, lame=-20, pen=1, dx=1)],
               "cast": [P(T * i / 6, br=-60 - 6 * min(i, 3), lame=-88, bob=-min(i, 2), pen=-2, k=.8) for i in range(6)]}
        if genre != "jian" and not nom:                                    # tenue brune du moine, verte du guerrier
            d, l = {"baton": ((44, 22, 14), (190, 116, 56)), "guandao": ((8, 32, 34), (58, 148, 124))}[genre]
            for q in (q for L in out.values() for q in L):
                c = q[..., :3].astype(int); v = c.max(2); z = (q[..., 3] > 0) & (v < 100) & (v > 20) & (np.ptp(c, 2) < 32) & (c[..., 0] <= c[..., 2] + 6); k = np.clip((v - 20) / 72., 0, 1)[..., None]; q[..., :3][z] = np.rint(np.array(d) * (1 - k) + np.array(l) * k)[z]
        for n, L in out.items(): Image.fromarray(np.concatenate([net(q) for q in L], 1)).save(f"{SPR}hero_{genre}{nom and '_' + nom}_{n}.png")
        i = Image.fromarray(net(out["idle"][0])); cxp = round(X(77)); top = round(Y(58) - float(hy.petit(49)) + float(hy.petit(21))); f = Image.new("RGBA", (21, 21), (*hexa(TENUES[nom]["etoffe"][0]), 255) if nom else {"jian": (52, 66, 96, 255), "baton": (104, 68, 40, 255), "guandao": (46, 78, 68, 255)}[genre])
        f.alpha_composite(i.crop((30, 31, 51, 52) if vrai or "coiffe" in TENUES.get(nom, {}) else (cxp - 11, top - 1, cxp + 10, top + 20))); f.resize((42, 42), 0).save(os.path.join(ICI, "assets", "ui", f"portrait_{genre}{nom and '_' + nom}.png"))
    print(f"héros: origin Vector2({OX}, {SOL}) h {SOL - round(Y(58) - float(hy.petit(49)) + float(hy.petit(21)))}")


def lanterne():
    s = lit(SOU + "lanterne_idle.png"); L = s.shape[1] // 8; Image.fromarray(np.concatenate([cerne(np.pad(reduit(s[:, i * L:i * L + L], Carte(L, [(0, .40)]), Carte(s.shape[0], [(0, .40)])), ((1, 1), (1, 1), (0, 0)))) for i in range(8)], 1)).save(SPR + "lanterne_idle.png")
    i = Image.open(SPR + "lanterne_idle.png"); i.resize((i.width * 2, i.height * 2), 0).save(SPR + "lanterne_bulle_idle.png"); print("lanterne", i.width // 8, i.height)


if __name__ == "__main__":
    for k in sys.argv[1:] or ["heros", "lanterne", *TAILLE]: {"heros": heros, "lanterne": lanterne}.get(k, lambda: monstre(k))()

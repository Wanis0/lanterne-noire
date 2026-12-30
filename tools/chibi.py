"""Personnages chibi : réduit les dessins de art/generes/ et art/source/ (grosse tête, corps court), puis les anime.
La réduction garde des couleurs du dessin d'origine et refait un contour net ; tous les mouvements sont calculés à la
taille finale, un pixel par unité de jeu. Écrit assets/sprites/, les portraits, et affiche les pieds pour scripts/data.gd.
Usage : python3 tools/chibi.py [heros|nom de monstre...]"""
import colorsys, math, os, sys
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

ICI = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
GEN, SOU, SPR = (os.path.join(ICI, *p.split("/")) + "/" for p in ("art/generes", "art/source", "assets/sprites"))
ENCRE, T, M = (14, 10, 18), 2 * math.pi, 30                   # M : marge autour du personnage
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


def reduit(a, cx, cy, contour=True, seuil=.45, k=5):
    """Chaque petit pixel prend la couleur la plus centrale de la zone qu'il couvre : jamais de mélange."""
    t = (np.arange(k) + .5) / k; h, w = cy.n, cx.n
    X = np.minimum(cx.grand((np.arange(w)[:, None] + t).ravel()).astype(int), a.shape[1] - 1); Y = np.minimum(cy.grand((np.arange(h)[:, None] + t).ravel()).astype(int), a.shape[0] - 1)
    p = a[Y][:, X].reshape(h, k, w, k, 4).transpose(0, 2, 1, 3, 4).reshape(h, w, k * k, 4).astype(np.int32); op = p[..., 3] > 0
    m = op.mean(-1) >= seuil; o = np.zeros((h, w, 4), np.uint8); q = p[m][..., :3]; v = op[m]
    if not len(q): return o
    d = np.sqrt(((q[:, :, None] - q[:, None]) ** 2 * (2, 4, 3)).sum(-1)); c = (d * v[:, None]).sum(-1) + 1e9 * ~v; o[m, :3] = q[np.arange(len(q)), c.argmin(1)]; o[m, 3] = 255
    return cerne(o) if contour else o


def cerne(o):
    """Contour sombre d'un pixel, pris dans la silhouette ; les parties fines gardent leur couleur."""
    m = o[..., 3] > 0; plein = nd.binary_erosion(m); bord = m & ~plein & nd.binary_dilation(plein, np.ones((3, 3)))
    c = o[bord, :3].astype(float); o[bord, :3] = np.minimum(c, c * .22 + np.array(ENCRE) * .6); return o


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
    l, _ = nd.label(q[..., 3] > 0, np.ones((3, 3))); t = np.bincount(l.ravel()); o = q.copy(); o[t[l] < 9] = 0; return o


class Perso:
    """Dessin réduit et ses repères : X, Y = position de chaque petit pixel dans le grand dessin."""
    def __init__(s, a, zx, zy):
        s.cx, s.cy = Carte(a.shape[1], zx), Carte(a.shape[0], zy); s.a = np.pad(reduit(a, s.cx, s.cy), ((M, 8), (M, M), (0, 0)))
        s.y, s.x = np.mgrid[0:s.a.shape[0], 0:s.a.shape[1]]; s.X = s.cx.grand(s.x - M + .5); s.Y = s.cy.grand(s.y - M + .5)
        s.X = np.where(s.x < M, -1, s.X); s.sol = np.nonzero(s.a[..., 3].any(1))[0].max() + 1; s.haut = s.sol - np.nonzero(s.a[..., 3].any(1))[0].min()
    def fx(s, u): return s.cx.petit(u) + M
    def fy(s, v): return s.cy.petit(v) + M


def marche(P, p, pattes, pas, bob, tete=None, queue=None, mou=None):
    """pattes : (zone, hanche, sol, phase, devant). La patte glisse au sol puis se lève pour revenir."""
    vis = P.a[..., 3] > 0; m = np.zeros_like(vis); arr, dev = [], []; b = round(bob * math.sin(2 * p))
    for z, hy, sol, q, d in pattes:
        z = z(P.X, P.Y) & vis & ~m; m |= z; s, up = math.sin(p + q), max(0., math.cos(p + q)); r = ramp(P.y, P.fy(hy), P.fy(sol))
        (dev if d else arr).append(glisse(coupe(P.a, z), pas * s * r, b * (1 - r) - round(up * pas * .7) * ramp(P.y, P.fy(hy), P.fy(sol) - 3)))
    dy = 0. * P.x + b
    if tete: dy = dy + tete[2] * ramp(P.x, P.fx(tete[0]), P.fx(tete[1])) * math.sin(2 * p + 1)
    if queue: dy = dy + queue[1] * ramp(P.fx(queue[0]) - P.x, 0, 18) * math.sin(p)
    return bouche(pile(*arr, glisse(coupe(P.a, ~m), 0. * P.x if mou is None else mou(P, p), dy), *dev), P.a)


def bond(P, p, haut):
    t = (p / T) % 1; air = math.sin(math.pi * (t - .25) / .6) if .25 < t < .85 else 0.; sq = .08 if t < .2 or t > .88 else (-.03 if air > 0 else 0.)
    return glisse(P.a, 0. * P.x, (P.sol - P.y) * sq - air * haut)


def flotte(P, p):
    """Lévitation : la robe ondule de plus en plus vers le bas."""
    y0 = P.sol - P.haut * .6; return glisse(P.a, 3 * ramp(P.y, y0, P.sol) ** 1.5 * np.sin(p - (P.y - y0) * .11), 0. * P.x - 2 - 1.6 * math.sin(p))


def frappe(P, genre, s=1.):
    """Cinq images : deux d'élan, le choc, deux de retour."""
    e, o, H = ramp(P.sol - P.y, 0, P.haut), [], P.sol - P.y
    if genre == "bete":
        for tx, up in ((-3, 4), (-6, 8), (11, -3), (9, -2), (2, 0)): o.append(glisse(P.a, 0. * P.x + tx * s, -up * s * ramp(P.x, M + 16, P.a.shape[1] - M) * ramp(H, 0, 9)))
    elif genre == "saut":
        for tx, ty, sh, sq in ((-1, 0, -2, .1), (1, -7, -3, -.04), (10, -2, 6, 0), (9, 0, 4, .08), (3, 0, 1, 0)): o.append(glisse(P.a, tx + sh * e, ty + H * sq))
    else:
        for tx, sh, sq in ((-1, -5, 0), (-2, -8, -.03), (6, 10, .09), (6, 7, .06), (2, 2, 0)): o.append(glisse(P.a, tx * s + sh * s * e ** 1.3, H * sq))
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

B = math.pi
BETES = {   # zones de réduction (x, y), pattes, pas, tête, queue
    "loup": (GEN + "loup.png", [(0, .56), (60, .72)], [(0, .70), (78, .54)], [(poly((48, 74), (66, 74), (72, 99), (49, 99)), 76, 98, B, 0), (poly((27, 78), (41, 86), (41, 103), (27, 103)), 80, 100, 0, 1),
        (poly((66, 80), (84, 78), (92, 90), (104, 93), (104, 103), (84, 103), (76, 92)), 80, 100, B * .9, 1)], 4.5, (78, 112, 1.4), (34, 2.6)),
    "buffle": (GEN + "buffle.png", [(0, .60), (74, .74)], [(0, .72), (80, .56)], [(poly((30, 81), (45, 81), (54, 105), (32, 105)), 82, 103, B, 0), (poly((78, 82), (86, 82), (86, 94), (94, 94), (94, 82), (108, 105), (94, 105), (94, 97), (86, 97)), 82, 103, .3, 0),
        (poly((3, 80), (24, 86), (24, 105), (3, 105)), 82, 103, 0, 1), (poly((52, 92), (60, 80), (79, 80), (78, 99), (54, 102)), 82, 99, B + .3, 1)], 4, (78, 112, 1.2), (28, 2)),
}
JAMBES = {  # deux jambes : (arrière, avant), hanche, sol, pas
    "goule": (lambda x, y: (x < 41) & ((y >= 66) | ((x >= 26) & (y >= 57))), lambda x, y: ((x >= 51) & (y >= 57) | (x >= 45) & (y >= 80)) & ~((x >= 63) & (y < 66)), 58, 94, 4),
    "terracotta": (lambda x, y: (x >= 20) & (x < 51) & (y >= 93), lambda x, y: (x >= 51) & (y >= 93), 90, 114, 4),
    "taureau": (lambda x, y: (x >= 60) & (x < 93) & (y >= 188), lambda x, y: x < -5, 176, 220, 5),
}
ZONES = {   # (largeur, [tête jusqu'à, buste jusqu'à], échelles tête, buste, jambes)
    "singe": (.70, (34, 72), (.82, .60, .50)), "goule": (.72, (30, 62), (.84, .60, .52)), "jiangshi": (.70, (36, 74), (.84, .56, .50)), "mariee": (.70, (34, 72), (.84, .56, .50)),
    "terracotta": (.70, (40, 84), (.80, .60, .50)), "taureau": (.66, (66, 150), (.76, .58, .48)), "crapaud": (.70, (46, 74), (.76, .62, .60)),
}


def yaksha():
    big = np.pad(lit(GEN + "yaksha.png")[:, ::-1], ((26, 0), (10, 10), (0, 0))); P = Perso(big, [(0, .72)], [(0, .84), (26 + 44, .66), (26 + 84, .54)])
    X, Y = P.X - 10, P.Y - 26; vis = P.a[..., 3] > 0; c = P.a[..., :3].astype(int); gris = vis & (np.ptp(c, 2) < 26) & (X > 80) & (Y > 80) & (Y < 113) & ~((X < 91) & (Y > 92))
    bras = vis & (((X >= 70) & (Y >= 44) & (Y < 88) & ~((X < 76) & (Y > 66))) | gris) & ~((X < 84) & (Y > 88) & ~gris); ep = (P.fx(10 + 72), P.fy(26 + 52)); gb = agrandi(agrandi(coupe(P.a, bras)))
    Aj, Bj = vis & (X < 45) & (Y >= 97), vis & (X >= 62) & (Y >= 97) & ~bras; hy, sol = P.fy(26 + 90), P.fy(26 + 112)
    corps = coupe(P.a, ~(Aj | Bj | (bras & (X >= 74)))); m = corps[..., 3] > 0; b = nd.binary_dilation(m) & ~m & bras; corps[b] = (*ENCRE, 255)
    def pose(p=0., pas=0, ang=0, pen=0, dx=0, bas=0):
        l = []
        for z, q in ((Aj, p), (Bj, p + B)): l.append(glisse(coupe(P.a, z), pas * math.sin(q) * ramp(P.y, hy, sol), -round(max(0., math.cos(q)) * pas * .7) * ramp(P.y, hy, sol - 3)))
        h = lambda q: glisse(q, pen * ramp(sol - P.y, 6, P.haut) + dx * ramp(sol + 2 - P.y, 0, 12), bas * ramp(sol + 2 - P.y, 0, 12) + 0. * P.x); r = tourne(P.a, ang, ep, gb)
        if abs(ang) > 20: n = r[..., 3] > 0; k = nd.binary_dilation(n) & ~n & (P.x > ep[0] + 3); r[k] = (*ENCRE, 255)
        return pile(bouche(pile(l[0], l[1], h(corps)), coupe(P.a, ~bras)), h(r))
    return P, [pose(p, 4, 4 * math.sin(p), 1, 0, -round(2 * abs(math.sin(p)))) for p in PH], [pose(ang=-60, pen=-4, dx=-2), pose(ang=-125, pen=-6, dx=-3), pose(ang=8, pen=10, dx=6, bas=4), pose(ang=14, pen=9, dx=6, bas=3), pose(ang=5, pen=3, dx=2)]


PH = [T * i / 8 for i in range(8)]
def monstre(k):
    fort = 1.7 if k in ("taureau", "dragon") else 1.
    if k in BETES:
        f, zx, zy, pattes, pas, tete, queue = BETES[k]; P = Perso(lit(f), zx, zy); w = [marche(P, p, pattes, pas, 1.2, tete, queue) for p in PH]; a = frappe(P, "bete")
    elif k == "yaksha": P, w, a = yaksha()
    elif k in ("singe", "leopard", "renarde"):               # marche déjà dessinée image par image
        s = lit(f"{SOU}{k}_walk.png"); L = s.shape[1] // 7; zx = [(0, ZONES[k][0])] if k in ZONES else [(0, .60), (L * .55, .72)]
        zy = [(0, ZONES[k][2][0]), (ZONES[k][1][0], ZONES[k][2][1]), (ZONES[k][1][1], ZONES[k][2][2])] if k in ZONES else [(0, .72), (s.shape[0] * .62, .56)]
        Q = [Perso(s[:, i * L:i * L + L], zx, zy) for i in range(7)]; P = Q[0]; w = [q.a for q in Q]; a = frappe(P, "arme" if k == "singe" else "bete")
    elif k == "dragon":
        s = lit(SOU + "dragon.png"); g = s[..., :3].astype(int); s[(np.ptp(g, 2) < 9) & (abs(g.sum(2) - 210) < 45) & (np.mgrid[0:s.shape[0], 0:s.shape[1]][0] > 175)] = 0
        P = Perso(s, [(0, .52), (140, .70)], [(0, .70), (115, .56)]); R = lambda x0, x1, y0: (lambda x, y: (x >= x0) & (x < x1) & (y >= y0)); J = [(R(76, 128, 166), 0., 0), (R(174, 999, 160), B, 0), (R(46, 76, 164), B, 1), (R(134, 174, 164), 0., 1)]
        w = [marche(P, p, [(z, 150, 198, q, d) for z, q, d in J], 4, 1, (120, 220, 2), None, lambda P, p: 4 * ramp(P.fy(95) - P.y, 0, 50) * ramp(P.fx(75) - P.x, 0, 18) * math.sin(p)) for p in PH]; a = frappe(P, "bete", fort)
    else:
        s = lit(f"{SOU}{k}.png"); l, (t, b), (e0, e1, e2) = ZONES[k]; P = Perso(s, [(0, l)], [(0, e0), (t, e1), (b, e2)])
        if k in JAMBES:
            A, C, hy, sol, pas = JAMBES[k]; cape = (lambda P, p: 3.5 * ramp(P.fx(62) - P.x, 0, 30) * ramp(P.y, P.fy(60), P.fy(200)) * np.sin(p - P.y * .05)) if k == "taureau" else None
            w = [marche(P, p, [(A, hy, sol, 0, 0), (C, hy, sol, B, 0)], pas, 1.2, None, None, cape) for p in PH]
        else: w = [bond(P, p, 9) if k != "mariee" else flotte(P, p) for p in PH]
        a = frappe(P, "saut" if k in ("crapaud", "jiangshi") else "arme", fort)
    w, a = [net(i) for i in w], [net(i) for i in a]
    for n, f in ((k, None), VARIANTES.get(k, (None, None))):
        if n:
            for t, l in (("walk", w), ("attack", a)): Image.fromarray(np.concatenate([teinte(i, f) if f else i for i in l], 1)).save(f"{SPR}{n}_{t}.png")
    xs = np.nonzero(P.a[P.sol - 4:P.sol, :, 3].any(0))[0]; print(f"{k}: origin Vector2({(xs.min() + xs.max()) // 2}, {P.sol}) h {P.haut} largeur {np.ptp(np.nonzero(P.a[..., 3].any(0))[0])} images {len(w)}")


# ---------- héros ----------
CW, CH, OX, SOL = 168, 142, 66, 124                            # cadre du héros ; pieds en (66, 124)
def arme(img, main, ang, genre):
    """Dessine l'arme pixel par pixel dans son propre repère : t le long du manche, s en travers."""
    y, x = np.mgrid[0:CH, 0:CW]; k = math.radians(ang); dx, dy = x - main[0], y - main[1]; t, s = dx * math.cos(k) + dy * math.sin(k), -dx * math.sin(k) + dy * math.cos(k); o = np.zeros_like(img)
    def pose(m, c): o[m, :3] = c; o[m, 3] = 255
    if genre == "jian":
        pose((t > -13) & (t < -7) & (abs(s) < 1), (206, 34, 28)); pose((t > -8) & (t < 4) & (abs(s) < 1.6), (96, 34, 26)); pose((t > -8.5) & (t < -6) & (abs(s) < 1.7), (240, 186, 70))
        w = 2.1 * np.clip((40 - t) / 7, 0, 1); z = (t >= 5) & (abs(s) < w); pose(z, (176, 190, 206)); pose(z & (s < .2), (244, 250, 255)); pose((t >= 3) & (t < 5.6) & (abs(s) < 4.2), (240, 186, 70))
    elif genre == "baton":
        z = (t > -27) & (t < 36) & (abs(s) < 1.7); pose(z, (142, 82, 38)); pose(z & (s < -.4), (214, 144, 74)); pose(z & ((t < -23) | (t > 32) | (abs(t + 17) < 1) | (abs(t - 26) < 1)), (244, 190, 72))
    else:
        z = (t > -29) & (t < 29) & (abs(s) < 1.6); pose(z, (120, 38, 34)); pose(z & (s < -.4), (188, 74, 56)); q = (t - 28) / 24; hi, lo = -(3 + 6 * np.sin(np.pi * np.clip(q * .95, 0, 1)) - 2 * q), 3.4 * (1 - q) - 1.5 * q
        z = (q > 0) & (q < 1) & (s > hi) & (s < lo); pose(z, (150, 166, 180)); pose(z & (s < hi + 2.2), (244, 250, 255)); pose((t > 26) & (t < 30) & (abs(s) < 3), (244, 190, 72)); pose((t > 20) & (t < 27) & (s > 1.5) & (s < 6 - (27 - t) * .3), (214, 32, 28)); pose((t > -30) & (t < -26) & (abs(s) < 2), (244, 190, 72))
    m = o[..., 3] > 0; b = nd.binary_dilation(m) & ~m; o[b] = (*ENCRE, 255); c = img[..., :3].astype(int)
    doigts = (img[..., 3] > 0) & (c[..., 0] > 190) & (c[..., 1] > 110) & (np.hypot(dx, dy) < 4.6); o[doigts] = 0
    return pile(img, o)


def heros():
    a, tete = lit(GEN + "hero_corps.png"), lit(GEN + "hero_tete.png"); y, x = np.mgrid[0:128, 0:128]; C = lambda q: [q[..., i].astype(int) for i in range(3)]
    rouge = lambda q: (lambda r, g, b: (q[..., 3] > 0) & (r > 55) & (r > 1.9 * g) & (g < 60))(*C(q)); r, g, b = C(a); peau = (r > 190) & (g > 120)
    corps = coupe(a, ~((y < 55) | (peau & (y < 60)) | ((x < 54) & (y < 58)))); z = rouge(corps); v = corps[..., 0].astype(float)
    for i in range(3): corps[..., i][z] = np.interp(v, (60, 90, 140), [q[i] for q in ((120, 16, 20), (164, 24, 24), (224, 48, 34))])[z]
    r, g, b = C(corps); gal = (corps[..., 3] > 0) & (abs(r - g) < 16) & (g > 66) & (g < 150) & ((y > 80) | (x > 84)) & (y < 109); corps[gal, :3] = (240, 184, 70)
    noir = (corps[..., 3] > 0) & (np.maximum(np.maximum(r, g), b) < 80) & (np.maximum(np.maximum(r, g), b) > 24) & (abs(r - b) < 20) & ~gal; corps[noir, :3] = np.minimum(corps[noir, :3].astype(int) + (12, 12, 24), 255)
    corps = coupe(corps, ~((x >= 97) & (y < 80))); poing = tete[80:88, 51:61]; tete = coupe(tete, (y <= 48) & ~((y >= 45) & rouge(tete) & (x < 85)))
    zb = (x >= 67) & (y >= 60) & (y <= 79) & ~((y > 75) & (x < 84)) & ~rouge(corps); bras = coupe(corps, zb); f = poing[..., 3] > 0; bras[68:76, 96:106][f] = poing[f]; buste = coupe(corps, ~(zb & (x >= 79)))
    cx, cy = Carte(128, [(0, .66)]), Carte(128, [(0, .66), (80, .62)]); ox, oy = OX - round(float(cx.petit(63))), SOL - round(float(cy.petit(112)))
    def cadre(q, px, py): o = Image.new("RGBA", (CW, CH)); o.paste(Image.fromarray(q), (px, py)); return np.array(o)
    X = lambda u: ox + float(cx.petit(u)); Y = lambda w: oy + float(cy.petit(w))
    buste, bras = cadre(reduit(buste, cx, cy), ox, oy), cadre(reduit(bras, cx, cy), ox, oy); hx, hy = Carte(128, [(0, .74)]), Carte(128, [(0, .80)]); t = reduit(tete, hx, hy)
    tete = cadre(t, round(X(77) - float(hx.petit(68))), round(Y(58) - float(hy.petit(49)))); ep, main = (X(72), Y(66)), (X(101), Y(72)); gb = agrandi(agrandi(bras)); y, x = np.mgrid[0:CH, 0:CW]
    def pose(p=0., br=0., lame=-50., k=1., bob=0., pen=0., dx=0., leve=(0, 0), bas=0., genre="jian"):
        """k : écart des jambes ; pen : buste penché ; dx : tout le haut avance ; bas : flexion."""
        kk = 1 - (1 - k) * ramp(y, Y(78), Y(104)); up = np.where(x < OX, leve[0], leve[1]) * ramp(y, Y(88), Y(100)); bd = np.rint((bob + bas) * (1 - ramp(y, Y(84), Y(108))))
        onde = np.rint(2.2 * ramp(X(54) - x, 0, 24) * np.sin(p + (X(54) - x) * .17) * (y < Y(92))); av = lambda w: pen * ramp(Y(100) - w, 0, 44) + dx * ramp(Y(106) - w, 0, 15)
        sx = np.rint(OX + (x - np.rint(av(y)) - OX) / kk).astype(int); sy = np.rint(y - bd + up - onde).astype(int); ok = (sx >= 0) & (sx < CW) & (sy >= 0) & (sy < CH); c = np.zeros_like(buste); c[ok] = buste[sy[ok], sx[ok]]
        bb = round(bob + bas); tr = (round(float(av(ep[1]))), bb); h = np.roll(tete, (bb, round(float(av(Y(45))))), (0, 1)); b = np.roll(tourne(bras, br, ep, gb), (tr[1], tr[0]), (0, 1)); q = math.radians(br); ux, uy = main[0] - ep[0], main[1] - ep[1]
        mn = (ep[0] + tr[0] + ux * math.cos(q) - uy * math.sin(q), ep[1] + tr[1] + ux * math.sin(q) + uy * math.cos(q)); return arme(pile(h, c, b), mn, lame, genre)
    for genre in ("jian", "baton", "guandao"):
        g0 = -52 if genre == "jian" else -38; P = lambda *u, **v: pose(*u, genre=genre, **v)
        out = {"idle": [P(p, br=2 * math.sin(p), lame=g0 + 2 * math.sin(p), bob=1 if 2 <= i <= 5 else 0) for i, p in enumerate(PH)],
               "run": [P(p, br=22, lame=18 if genre == "jian" else 10, k=(1.1, .72, .36, .7)[i % 4], bob=(1, 0, -2, -1)[i % 4], pen=6, leve=((0, 0), (2, 0), (3, 0), (0, 2), (0, 0), (0, 2), (0, 3), (2, 0))[i]) for i, p in enumerate(PH)],
               "attack": [P(.5, br=-105, lame=-150, pen=-3, dx=-2, k=.85), P(1.4, br=-70, lame=-70, pen=2, dx=3), P(2.4, br=-4, lame=4, pen=7, dx=6, k=1.15, bas=2), P(3.2, br=16, lame=30, pen=7, dx=6, k=1.15, bas=3), P(4.2, br=34, lame=50, pen=4, dx=4, k=1.1, bas=2), P(5.2, br=10, lame=-20, pen=1, dx=1)],
               "cast": [P(T * i / 6, br=-60 - 6 * min(i, 3), lame=-88, bob=-min(i, 2), pen=-2, k=.8) for i in range(6)]}
        if genre != "jian":                                    # tenue brune du moine, verte du guerrier
            d, l = {"baton": ((44, 22, 14), (190, 116, 56)), "guandao": ((8, 32, 34), (58, 148, 124))}[genre]
            for q in (q for L in out.values() for q in L):
                c = q[..., :3].astype(int); v = c.max(2); z = (q[..., 3] > 0) & (v < 100) & (v > 20) & (np.ptp(c, 2) < 32) & (c[..., 0] <= c[..., 2] + 6); k = np.clip((v - 20) / 72., 0, 1)[..., None]; q[..., :3][z] = np.rint(np.array(d) * (1 - k) + np.array(l) * k)[z]
        for n, L in out.items(): Image.fromarray(np.concatenate(L, 1)).save(f"{SPR}hero_{genre}_{n}.png")
        i = Image.fromarray(out["idle"][0]); bb = i.crop((0, 0, CW, SOL - 24)).getbbox(); cxp = round(X(77)); top = round(Y(58) - 24); f = Image.new("RGBA", (42, 42), {"jian": (52, 66, 96, 255), "baton": (104, 68, 40, 255), "guandao": (46, 78, 68, 255)}[genre])
        f.alpha_composite(i.crop((cxp - 22, top - 5, cxp + 20, top + 37))); f.save(os.path.join(ICI, "assets", "ui", f"portrait_{genre}.png"))
    print(f"héros: origin Vector2({OX}, {SOL}) h {SOL - round(Y(58) - float(hy.petit(49)) + float(hy.petit(21)))}")


def lanterne():
    s = lit(SOU + "lanterne_idle.png"); L = s.shape[1] // 8; Image.fromarray(np.concatenate([reduit(s[:, i * L:i * L + L], Carte(L, [(0, .70)]), Carte(s.shape[0], [(0, .70)])) for i in range(8)], 1)).save(SPR + "lanterne_idle.png")


if __name__ == "__main__":
    for k in sys.argv[1:] or ["heros", "lanterne", "loup", "buffle", "yaksha", "singe", "leopard", "renarde", "crapaud", "goule", "jiangshi", "mariee", "terracotta", "taureau", "dragon"]: {"heros": heros, "lanterne": lanterne}.get(k, lambda: monstre(k))()

"""Héros en pixels fins : anime chaque personnage (repos, course, coup, technique) avec les trois armes.
Un pixel du dessin vaut une unité de jeu. Un personnage = un dessin complet de 128 pixels, art/generes/perso_<nom>.png,
dans la pose du héros ; il est découpé (tête, buste, bras), jamais redessiné, sauf la main ouverte qui devient un poing.
Usage : python3 tools/heros.py [nom...]          python3 tools/heros.py --image nom IMAGE_1024.png (convertit un dessin)"""
import glob, math, os, sys
from multiprocessing import Pool
import numpy as np
from PIL import Image
from scipy import ndimage as nd
import chibi as c, generation as g

CW, CH, OX, SOL, E = 270, 214, 100, 192, 3.                     # cadre ; pieds en (OX, SOL)
ox, oy = OX - 63, SOL - 112; X, Y = (lambda u: u + ox), (lambda w: w + oy); ramp = c.ramp
c.ARMES = {k: (p, a, m, d / .36, r / .36, s / .42) for k, (p, a, m, d, r, s) in c.ARMES.items()}
FOND = {"voyage": (62, 44, 48), "bambou": (74, 92, 58), "renard": (120, 66, 40), "jade": (28, 90, 74), "nuit": (96, 72, 130), "braise": (110, 40, 36), "lune": (92, 116, 168), "dragon": (120, 84, 32)}
yy, xx = np.mgrid[0:128, 0:128]


def convertit(nom, f):
    """Image agrandie 8 fois sur fond uni : retrouve les pixels et retire le fond."""
    a = g.grille(f); d = np.sqrt(((a.astype(int) - np.median(a[0], 0)) ** 2).sum(2)); m = nd.binary_fill_holes(g.detoure(a)) & (d > 34)
    m |= nd.binary_closing(m, np.ones((3, 3))) & (d > 60); R, V, B = (a[..., i].astype(float) for i in range(3)); vert = np.median(a[0], 0)[1] > np.median(a[0], 0)[2]; m &= ~(vert & (V > 60) & (V > 1.4 * R) & (V > 1.4 * B) & (xx < 44)); o = np.zeros((128, 128, 4), np.uint8); o[m, :3] = a[m]; o[m, 3] = 255; Image.fromarray(o).save(f"{c.GEN}perso_{nom}.png")


def calques(nom):
    """Buste, tête et bras ; la main ouverte devient un poing."""
    q = c.lit(f"{c.GEN}perso_{nom}.png"); haut = (yy < 55) | ((xx >= 72) & (yy < 60)); corps = c.coupe(q, ~haut & ~((xx >= 97) & (yy < 80)))
    zb = (xx >= 67) & (yy >= 60) & (yy <= 79) & ~((yy > 75) & (xx < 84)); bras = c.coupe(corps, zb); po = c.lit(c.GEN + "poing.png"); z = po[..., 3] > 0; bras[67:75, 96:106][z] = po[z]
    return c.coupe(corps, ~(zb & (xx >= 79))), c.coupe(q, haut), bras, q


def cadre(p): o = np.zeros((CH, CW, 4), np.uint8); o[oy:oy + 128, ox:ox + 128] = p[:CH - oy]; return o


def anime(nom, genre):
    *q, entier = calques(nom); buste, tete, bras = map(cadre, q); gb = c.agrandi(c.agrandi(bras)); ep, mn0 = (X(74), Y(66)), (X(101), Y(71)); y, x = np.mgrid[0:CH, 0:CW]; src = c.tenue(genre)
    def pose(p=0., br=0., lame=-50., k=1., bob=0., pen=0., dx=0., leve=(0, 0), bas=0.):
        """k : écart des jambes ; pen : buste penché ; dx : tout le haut avance ; bas : flexion."""
        kk = 1 - (1 - k) * ramp(y, Y(78), Y(104)); up = np.where(x < OX, leve[0], leve[1]) * .6 * E * ramp(y, Y(88), Y(100)); bd = np.rint((bob + bas) * .5 * E * (1 - ramp(y, Y(84), Y(108))))
        vague = lambda x0, n, l: np.rint(n * ramp(x0 - x, 0, 30) * (np.sin(p + (x0 - x) * l) - np.sin((x0 - x) * l))); av = lambda w: pen * .5 * E * ramp(Y(100) - w, 0, 66) + dx * .5 * E * ramp(Y(106) - w, 0, 21)
        def bouge(a, sx, sy): sx, sy = np.rint(sx).astype(int), np.rint(sy).astype(int); ok = (sx >= 0) & (sx < CW) & (sy >= 0) & (sy < CH); o = np.zeros_like(a); o[ok] = a[sy[ok], sx[ok]]; return o
        o = bouge(buste, OX + (x - np.rint(av(y)) - OX) / kk, y - bd + up - vague(X(54), 1.1 * E, .11) * (y < Y(92))); bb = round((bob + bas) * .5 * E); t = (round(float(av(ep[1]))), bb); av0 = round(float(av(Y(50))))
        h = np.roll(tete, (bb, av0), (0, 1)); b = np.roll(c.tourne(bras, br, ep, gb), (t[1], t[0]), (0, 1)); r = math.radians(br); ux, uy = mn0[0] - ep[0], mn0[1] - ep[1]
        m = (ep[0] + t[0] + ux * math.cos(r) - uy * math.sin(r), ep[1] + t[1] + ux * math.sin(r) + uy * math.cos(r)); return c.arme(c.pile(h, o, b), (m[0] + .5, m[1] + .5), lame, genre, src)
    P, T = pose, c.T; g0 = -52 if genre == "jian" else -38
    out = {"idle": [P(p, br=2 * math.sin(p), lame=g0 + 2 * math.sin(p), bob=.7 * (1 - math.cos(p))) for p in c.PH],
           "run": [P(p, br=22, lame=18 if genre == "jian" else 10, k=(1.1, .72, .36, .7)[i % 4], bob=(1, 0, -2, -1)[i % 4], pen=6, leve=((0, 0), (2, 0), (3, 0), (0, 2), (0, 0), (0, 2), (0, 3), (2, 0))[i]) for i, p in enumerate(c.PH)],
           "attack": [P(.5, br=-105, lame=-150, pen=-3, dx=-2, k=.85), P(1.4, br=-70, lame=-70, pen=2, dx=3), P(2.4, br=-4, lame=4, pen=7, dx=6, k=1.15, bas=2), P(3.2, br=16, lame=30, pen=7, dx=6, k=1.15, bas=3), P(4.2, br=34, lame=50, pen=4, dx=4, k=1.1, bas=2), P(5.2, br=10, lame=-20, pen=1, dx=1)],
           "cast": [P(T * i / 6, br=-60 - 6 * min(i, 3), lame=-88, bob=-min(i, 2), pen=-2, k=.8) for i in range(6)]}
    s = genre + ("" if nom == "voyage" else "_" + nom)
    for n, L in out.items(): Image.fromarray(np.concatenate(L, 1)).save(f"{c.SPR}hero_{s}_{n}.png")
    p = Image.new("RGBA", (42, 42), (*FOND.get(nom, (60, 60, 90)), 255)); p.alpha_composite(Image.fromarray(entier).crop((50, 22, 92, 64))); p.save(os.path.join(c.ICI, "assets", "ui", f"portrait_{s}.png"))


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["--image"]: convertit(*a[1:3]); a = a[1:2]
    noms = a or sorted(os.path.basename(f)[6:-4] for f in glob.glob(c.GEN + "perso_*.png"))
    with Pool() as p: p.starmap(anime, [(n, w) for n in noms for w in c.ARMES])

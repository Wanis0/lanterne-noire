"""Essai « détail » : anime un personnage de 128 pixels sans le réduire (un pixel du dessin = une unité de jeu).
Usage : python3 tools/fin.py jade IMAGE_1024.png"""
import math, os, sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd
import chibi as c, generation as g

CW, CH, OX, SOL, E = 270, 214, 100, 192, 3.
ox, oy = OX - 63, SOL - 112; X, Y = (lambda u: u + ox), (lambda w: w + oy); ramp = c.ramp
c.ARMES = {k: (p, a, m, d / .36, r / .36, s / .42) for k, (p, a, m, d, r, s) in c.ARMES.items()}


def dessin(f):
    a = g.grille(f); d = np.sqrt(((a.astype(int) - np.median(a[0], 0)) ** 2).sum(2)); m = nd.binary_fill_holes(g.detoure(a)) & (d > 34)
    m |= nd.binary_closing(m, np.ones((3, 3))) & (d > 60); R, V, B = (a[..., i].astype(float) for i in range(3)); m &= ~((V > 60) & (V > 1.4 * R) & (V > 1.4 * B) & (np.mgrid[0:128, 0:128][1] < 44)); o = np.zeros((128, 128, 4), np.uint8); o[m, :3] = a[m]; o[m, 3] = 255; return o


def main(nom, f):
    q = dessin(f); yy, xx = np.mgrid[0:128, 0:128]; Image.fromarray(q).save(os.path.join(c.ICI, "apercu", f"fin_{nom}.png"))
    def cadre(p): o = np.zeros((CH, CW, 4), np.uint8); o[oy:oy + 128, ox:ox + 128] = p[:CH - oy]; return o
    haut = (yy < 55) | ((xx >= 72) & (yy < 60)); main_ = (xx >= 97) & (yy < 80); corps = c.coupe(q, ~haut & ~main_)
    zb = (xx >= 67) & (yy >= 60) & (yy <= 79) & ~((yy > 75) & (xx < 84)); bras = c.coupe(corps, zb); po = c.lit(c.GEN + "hero_tete.png")[80:88, 51:61]; z = po[..., 3] > 0; bras[67:75, 96:106][z] = po[z]
    tete, buste, bras = cadre(c.coupe(q, haut)), cadre(c.coupe(corps, ~(zb & (xx >= 79)))), cadre(bras); gb = c.agrandi(c.agrandi(bras)); ep, mn0 = (X(74), Y(66)), (X(101), Y(71)); y, x = np.mgrid[0:CH, 0:CW]
    def pose(p=0., br=0., lame=-50., k=1., bob=0., pen=0., dx=0., leve=(0, 0), bas=0., genre="jian"):
        kk = 1 - (1 - k) * ramp(y, Y(78), Y(104)); up = np.where(x < OX, leve[0], leve[1]) * .6 * E * ramp(y, Y(88), Y(100)); bd = np.rint((bob + bas) * .5 * E * (1 - ramp(y, Y(84), Y(108))))
        onde = np.rint(1.1 * E * ramp(X(54) - x, 0, 30) * (np.sin(p + (X(54) - x) * .11) - np.sin((X(54) - x) * .11)) * (y < Y(92))); av = lambda w: pen * .5 * E * ramp(Y(100) - w, 0, 66) + dx * .5 * E * ramp(Y(106) - w, 0, 21)
        sx = np.rint(OX + (x - np.rint(av(y)) - OX) / kk).astype(int); sy = np.rint(y - bd + up - onde).astype(int); ok = (sx >= 0) & (sx < CW) & (sy >= 0) & (sy < CH); o = np.zeros_like(buste); o[ok] = buste[sy[ok], sx[ok]]
        bb = round((bob + bas) * .5 * E); t = (round(float(av(ep[1]))), bb); h = np.roll(tete, (bb, round(float(av(Y(50))))), (0, 1)); b = np.roll(c.tourne(bras, br, ep, gb), (t[1], t[0]), (0, 1)); r = math.radians(br); ux, uy = mn0[0] - ep[0], mn0[1] - ep[1]
        m = (ep[0] + t[0] + ux * math.cos(r) - uy * math.sin(r), ep[1] + t[1] + ux * math.sin(r) + uy * math.cos(r)); return c.arme(c.pile(h, o, b), (m[0] + .5, m[1] + .5), lame, genre, src[genre])
    src = {k: c.tenue(k) for k in c.ARMES}; T, PH = c.T, c.PH
    for genre in c.ARMES:
        g0 = -52 if genre == "jian" else -38; P = lambda *u, **v: pose(*u, genre=genre, **v)
        out = {"idle": [P(p, br=2 * math.sin(p), lame=g0 + 2 * math.sin(p), bob=.7 * (1 - math.cos(p))) for p in PH],
               "run": [P(p, br=22, lame=18 if genre == "jian" else 10, k=(1.1, .72, .36, .7)[i % 4], bob=(1, 0, -2, -1)[i % 4], pen=6, leve=((0, 0), (2, 0), (3, 0), (0, 2), (0, 0), (0, 2), (0, 3), (2, 0))[i]) for i, p in enumerate(PH)],
               "attack": [P(.5, br=-105, lame=-150, pen=-3, dx=-2, k=.85), P(1.4, br=-70, lame=-70, pen=2, dx=3), P(2.4, br=-4, lame=4, pen=7, dx=6, k=1.15, bas=2), P(3.2, br=16, lame=30, pen=7, dx=6, k=1.15, bas=3), P(4.2, br=34, lame=50, pen=4, dx=4, k=1.1, bas=2), P(5.2, br=10, lame=-20, pen=1, dx=1)],
               "cast": [P(T * i / 6, br=-60 - 6 * min(i, 3), lame=-88, bob=-min(i, 2), pen=-2, k=.8) for i in range(6)]}
        for n, L in out.items(): Image.fromarray(np.concatenate(L, 1)).save(f"{c.SPR}fin_{genre}_{nom}_{n}.png")


main(*sys.argv[1:3])

"""Coups au pinceau : tourbillon d'encre par arme, éclat blanc, griffes, touffes d'herbe. Usage : python3 tools/coups.py"""
import os
import numpy as np
from PIL import Image
from scipy import ndimage as nd

A = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art", "lisse", "fx")
hx = lambda s: np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], float)
pli = lambda t: np.clip(t, 0, 1)


def ligne(n, cell, rng):                     # bruit 1D doux
    k = rng.random(int(n / cell) + 3); return np.interp(np.arange(n) / cell, np.arange(len(k)), k)


def sauve(fr, nom, z=2): im = Image.fromarray(np.concatenate(fr, 1).astype(np.uint8), "RGBA"); im.resize((im.width * z, im.height * z), Image.NEAREST).save(f"{A}/{nom}.png")


def tourbillon(nom, cols, seed, W=132, H=92, plat=.62, epais=.46):
    """Six images. Chaque image a deux étages : la moitié arrière (dessinée sous le héros) puis la moitié avant (dessus)."""
    rng = np.random.default_rng(seed); yy, xx = np.mgrid[0:H, 0:W]; x = (xx - W / 2 + .5) / (W / 2 - 3); y = (yy - H / 2 + .5) / (W / 2 - 3) / plat; r = np.hypot(x, y); a = np.arctan2(y, x)
    fils = ligne(400, 14, rng) * .6 + ligne(400, 30, rng) * .4; fins = ligne(400, 9, rng); out = []
    for f in range(6):
        k = (f + 1) / 6; tete = -2.6 + 6.6 * (1 - (1 - k) ** 1.9); long_ = [2.4, 4.3, 5.6, 5.4, 4.2, 2.6][f]; v = np.zeros((H, W)); ton = v.copy()
        q = (tete - a) % (2 * np.pi); u = pli(q / long_); vit = (q < long_)
        ext = .97 - .05 * u; larg = epais * np.sin(np.pi * pli(.12 + u * .86)) ** .55 * (1 - .35 * u) * [.7, 1, 1, .9, .7, .5][f]; d = (ext - r) / np.maximum(larg, .01)
        i = np.clip((r * 330 + 8 * np.sin(a * 2 + seed)).astype(int), 0, 399); s = fils[i]; g = fins[i]
        trame = s + .26 - .55 * u ** 2 - .52 * pli(d) ** 2.2 - .10 * (f > 2) - .10 * (f > 3) - .10 * (f > 4); plein = vit & (d > 0) & (d < 1) & (trame > 0)
        al = np.where(plein, 225 - 50 * u - 22 * (f > 3), 0); c = np.zeros((H, W, 3)); c[:] = hx(cols[1])
        c[(g > .58) & plein] = hx(cols[2]); c[(g < .28) & plein] = hx(cols[0]); c[plein & (d < .09) & (u < .5)] = hx(cols[3]); c[plein & (d < .22) & (d > .09) & (g > .5) & (u < .4)] = hx(cols[2]) * .5 + hx(cols[3]) * .5
        # gouttes projetées
        for _ in range(9):
            t = tete - rng.uniform(0, 1.3); R = rng.uniform(.98, 1.05); px, py = W / 2 + np.cos(t) * R * (W / 2 - 3), H / 2 + np.sin(t) * R * (W / 2 - 3) * plat; m = (abs(xx - px) < rng.choice([1, 1.6])) & (abs(yy - py) < 1); al[m] = 190; c[m] = hx(cols[1])
        im = np.dstack([c, al]); haut = im.copy(); haut[yy >= H // 2] = 0; bas = im.copy(); bas[yy < H // 2] = 0; out.append(np.concatenate([haut, bas], 0))
    sauve(out, nom)


def eclat(nom, coeur, halo, seed, S=72, n=6, branches=9):
    """Impact : étoile aux pointes inégales, cœur plein, halo doux, éclisses qui s'écartent."""
    rng = np.random.default_rng(seed); yy, xx = np.mgrid[0:S, 0:S] - S / 2 + .5; r = np.hypot(xx, yy); a = np.arctan2(yy, xx); ang = np.sort(rng.random(branches) * .5 + np.arange(branches)) * 2 * np.pi / branches; lon = rng.uniform(.5, 1, branches); out = []
    for f in range(n):
        R = [12, 24, 31, 33, 34, 34][f]; trou = [0, 0, 0, .34, .62, .8][f]; m = np.zeros((S, S)); 
        for t, l in zip(ang, lon): d = abs((a - t + np.pi) % (2 * np.pi) - np.pi); L = R * l; m = np.maximum(m, ((d * r < 4.4 * (1 - r / L) * [1, 1.15, .9, .62, .42, .25][f]) & (r < L) & (r > trou * L)).astype(float))
        if f < 3: m = np.maximum(m, r < [7, 10, 7][f])
        h = pli(nd.gaussian_filter(m, 3.4) * 1.9) * [.8, .9, .7, .5, .3, .15][f]; h = np.round(h * 4) / 4; al = np.maximum(m * 255, h * 170); c = hx(halo) * (1 - m[..., None]) + hx(coeur) * m[..., None]
        for t in ang: 
            R2 = R * (.72 + .3 * f / n) + 3; px, py = np.cos(t + .3) * R2, np.sin(t + .3) * R2; g = (abs(xx - px) < 1.3 - .15 * f) & (abs(yy - py) < 1.3 - .15 * f); al[g] = 255; c[g] = hx(coeur)
        out.append(np.dstack([c, al]))
    sauve(out, nom)


def griffes(S=84, n=6):
    """Deux grands croissants blancs, bordés de rouge sombre, tracés du haut vers le bas."""
    yy, xx = np.mgrid[0:S, 0:S].astype(float); out = []
    for f in range(n):
        a0 = np.zeros((S, S)); c = np.zeros((S, S, 3)); c[:] = hx("ffffff")
        for j, (cx, R, e) in enumerate(((-22, 60, 8.0), (4, 62, 10.5))):
            X, Y = xx - cx, yy - S / 2; r = np.hypot(X, Y); t = (np.arctan2(Y, X) + .82) / 1.64; fin = [.42, 1.02, 1.05, 1.05, 1.05, 1.05][f]; deb = [0, 0, .05, .25, .5, .74][f]; u = pli((t - deb) / max(fin - deb, .01)); e2 = e * np.sin(np.pi * u) ** .8 * [1, 1.1, 1, .75, .5, .3][f]; d = R - r
            bord = (d > -1.6) & (d < e2 + 1.6) & (e2 > .5) & (t > deb) & (t < fin); m = (d > 0) & (d < e2) & (t > deb) & (t < fin); neuf = bord & ~m & (a0 < 255); a0[neuf] = 170; c[neuf] = hx("8c1420"); a0[m] = 255; c[m] = hx("ffffff"); g = m & (d > e2 * .62); c[g] = hx("ffd2cc")
        out.append(np.dstack([c, a0]))
    sauve(out, "griffes")


def touffe(S=20):
    rng = np.random.default_rng(3); yy, xx = np.mgrid[0:S, 0:S]; out = []
    for f in range(4):
        im = np.zeros((S, S, 4))
        for _ in range(6):
            x0 = rng.uniform(6, 14); l = rng.uniform(-6, 6); h = rng.uniform(7, 15)
            for k in np.linspace(0, 1, 24): x = int(round(x0 + l * k * k)); y = int(round(S - 2 - h * k)); im[y, np.clip([x, x + (k < .5)], 0, S - 1)] = [*(np.array([255, 255, 255]) * rng.uniform(.72, 1)), 255]
        out.append(im)
    sauve(out, "touffe")




tourbillon("coup_jian", ["2a0e12", "5a2420", "8c4a34", "f0c8a0"], 1)
tourbillon("coup_baton", ["3a1e08", "7a4a14", "c88a2c", "fff0b0"], 4, epais=.52)
tourbillon("coup_guandao", ["1a060c", "5c0e18", "a82028", "ffb8a0"], 9, epais=.60)
eclat("impact", "ffffff", "c8f0ff", 2); eclat("critique", "fff0ff", "b43cf0", 7, S=96, branches=13); griffes(); touffe()

"""Paysages peints : un sol qui se répète et un horizon par chapitre. Usage : python3 tools/decor.py [nom...]"""
import os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd

A = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art", "lisse", "decor")
hx = lambda s: np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], float)
N = 1024


def bruit(w, h, cx, cy, rng, oct=3, k=.5):
    """Bruit qui se raccorde, étiré à volonté (le sol est vu de biais : les taches sont plates)."""
    out = np.zeros((h, w)); amp = 1; tot = 0
    for _ in range(oct):
        gx, gy = max(1, round(w / cx)), max(1, round(h / cy)); t = rng.random((gy, gx))
        out += amp * nd.map_coordinates(t, np.meshgrid(np.arange(h) / h * gy, np.arange(w) / w * gx, indexing="ij"), order=3, mode="grid-wrap")
        tot += amp; amp *= k; cx = max(3, cx / 2); cy = max(2, cy / 2)
    return out / tot


def net(v, s, l=.006): t = np.clip((v - s) / l + .5, 0, 1); return t * t * (3 - 2 * t)
def mix(a, c, t): return a * (1 - t[..., None]) + (hx(c) if isinstance(c, str) else c) * t[..., None]


def fissures(rng, n, etire=1.8):
    """Dalles irrégulières : distance au joint."""
    pts = rng.random((n, 2)); yy, xx = np.mgrid[0:N, 0:N] / N
    xx = xx + (bruit(N, N, 90, 60, rng) - .5) * .05; yy = yy + (bruit(N, N, 90, 60, rng) - .5) * .04
    d1 = np.full((N, N), 9.); d2 = d1.copy(); idx = np.zeros((N, N), int)
    for k, (px, py) in enumerate(pts):
        d = np.hypot((xx - px + .5) % 1 - .5, ((yy - py + .5) % 1 - .5) * etire); m = d < d1
        d2 = np.where(m, d1, np.minimum(d2, d)); d1 = np.where(m, d, d1); idx = np.where(m, k, idx)
    return (d2 - d1) * N, rng.random(n)[idx]


def sol(nom, herbe, chemin, seed, large=.034, fleurs=(), cailloux=None, touffes=None, lave=None, dalles=70, couvert=1.):
    """herbe : [très sombre, sombre, base, clair, très clair] ; chemin : [trait, sombre, base, clair]."""
    rng = np.random.default_rng(seed); im = np.ones((N, N, 3)) * hx(herbe[2])
    ras = (bruit(N, N, 70, 8, rng, 2) - .5) * .17 + (bruit(N, N, 22, 4, rng, 1) - .5) * .05          # bords en brins couchés
    g = bruit(N, N, 420, 230, rng, 3, .55); h = bruit(N, N, 340, 150, rng, 3, .55); f = bruit(N, N, 200, 80, rng, 3)
    im = mix(im, herbe[3], net(g + ras, .57)); im = mix(im, herbe[4], net(g + ras * 1.3, .66) * .8)
    im = mix(im, herbe[1], net(h + ras, .575)); im = mix(im, herbe[0], net(h + ras * 1.2, .66) * .75)
    im = mix(im, herbe[1], net(f + ras * 1.6, .70) * .8); im = mix(im, herbe[3], net(1 - f + ras * 1.6, .70) * .7)
    im = mix(im, im * .93, net(bruit(N, N, 120, 16, rng, 2) + ras, .60) * .7)
    # sentier : une ligne de niveau d'un relief très doux, bordée d'un trait
    bord_ = (bruit(N, N, 90, 40, rng, 3) - .5) * .075; c = bruit(N, N, 512, 340, rng, 2, .34) + bord_; m = c - np.median(c)
    w = large * (.75 + 1.1 * bruit(N, N, 260, 200, rng, 2)) * couvert; d = w - abs(m)
    c = bruit(N, N, 512, 512, rng, 2, .4) + bord_ * .8; d = np.maximum(d, large * 2.6 * (bruit(N, N, 512, 400, rng, 1) - .46) * couvert - abs(c - np.median(c)))      # embranchements qui se perdent
    bord = net(d, 0, .004); im = mix(im, chemin[0], net(d, -.0035, .003)); P = np.ones((N, N, 3)) * hx(chemin[2]); e, ton = fissures(rng, dalles)
    P = mix(P, chemin[3], net(bruit(N, N, 150, 60, rng, 3) + (ton - .5) * .25, .53)); P = mix(P, chemin[1], net(bruit(N, N, 170, 50, rng, 3) + ras, .60)); P = mix(P, chemin[1], net(.012 - d, 0, .006) * .75)
    P = mix(P, chemin[0], net(3.0 - e, 0, 1.6) * net(bruit(N, N, 110, 80, rng, 2), .44, .05) * .85)
    P = mix(P, chemin[3], net(6.0 - e, 0, 1.5) * net(e, 3.2, 1.) * net(bruit(N, N, 110, 80, rng, 2), .5, .05) * .5)
    if lave is not None:
        q = np.clip(d / (w + .001), 0, 1); P = np.ones((N, N, 3)) * hx(lave[0])
        for s, col in zip((.18, .36, .58, .8), lave[1:]): P = mix(P, col, net(q + (bruit(N, N, 80, 30, rng, 3) - .5) * .9, s, .04))
        im += np.exp(-np.clip(-d, 0, 1) / .02)[..., None] * hx("ff5a1c") * .28 * (1 - bord)[..., None]
    im = im * (1 - bord[..., None]) + P * bord[..., None]
    # détails posés un par un
    S = 2; K = Image.new("RGBA", (N * S, N * S), (0, 0, 0, 0)); dr = ImageDraw.Draw(K); libre = lambda x, y: d[int(y) % N, int(x) % N] < -.012
    def pose(fn, x, y):
        for a in (-N, 0, N):
            for b in (-N, 0, N):
                if -60 < x + a < N + 60 and -60 < y + b < N + 60: fn(x + a, y + b)
    def ell(x, y, a, b, col): dr.ellipse([(x - a) * S, (y - b) * S, (x + a) * S, (y + b) * S], fill=tuple(int(v) for v in hx(col)) + (255,))
    def poly(pts, col): dr.polygon([(x * S, y * S) for x, y in pts], fill=tuple(int(v) for v in hx(col)) + (255,))
    for _ in range(150 if touffes else 0):
        x, y = rng.random(2) * N
        if not libre(x, y): continue
        col = touffes[int(rng.integers(len(touffes)))]; br = [(rng.uniform(-9, 9), rng.uniform(6, 13), rng.uniform(-3, 3)) for _ in range(rng.integers(3, 7))]
        pose(lambda X, Y: [poly([(X + a - 1.7, Y), (X + a + 1.7, Y), (X + a + t, Y - h)], col) for a, h, t in br], x, y)
    if cailloux:
        for _ in range(46):
            x, y = rng.random(2) * N; gr = [(rng.uniform(-30, 30), rng.uniform(-9, 9), rng.uniform(2.5, 8)) for _ in range(rng.integers(2, 6))]
            def tas(X, Y):
                for a, b, r in sorted(gr, key=lambda q: q[1]):
                    ell(X + a - 1, Y + b + r * .35, r * 1.25, r * .62, cailloux[0]); ell(X + a, Y + b, r * 1.1, r * .66, cailloux[1]); ell(X + a + r * .22, Y + b - r * .2, r * .68, r * .36, cailloux[2])
            pose(tas, x, y)
    for _ in range(15 if fleurs else 0):
        x, y = rng.random(2) * N
        if not libre(x, y): continue
        pt = [(rng.normal(0, 17), rng.normal(0, 6), rng.uniform(2.2, 3.8)) for _ in range(rng.integers(7, 15))]; fl = fleurs[int(rng.integers(len(fleurs)))]
        def bouquet(X, Y):
            for a, b, r in pt: ell(X + a, Y + b + 3, r * 1.3, r * .7, herbe[0])
            for a, b, r in sorted(pt, key=lambda q: q[1]):
                for k in range(5): t = k * 1.257 + a; ell(X + a + np.cos(t) * r * .7, Y + b + np.sin(t) * r * .5, r * .62, r * .5, fl[0])
                ell(X + a, Y + b, r * .42, r * .34, fl[1])
        pose(bouquet, x, y)
    k = np.asarray(K.resize((N, N), Image.LANCZOS)).astype(float); im = mix(im, k[..., :3], k[..., 3] / 255)
    im *= (1 + (bruit(N, N, 260, 60, rng, 2) - .5) * .10 + (bruit(N, N, 46, 5, rng, 1) - .5) * .05)[..., None]
    Image.fromarray(np.clip(im, 0, 255).astype(np.uint8)).save(f"{A}/sol_{nom}.png")


# ------------------------------------------------------------------ horizons (1024 x 420, se raccordent en largeur ; les 60 px du bas recouvrent le sol)
W, H, S = 1024, 420, 2


class Toile:
    def __init__(self): self.im = Image.new("RGBA", (W * S, H * S), (0, 0, 0, 0))
    def poly(self, pts, col, a=255):
        if max(p[0] for p in pts) - min(p[0] for p in pts) > 0:
            for o in (-W, 0, W):
                q = [((x + o) * S, y * S) for x, y in pts]
                if max(p[0] for p in q) > 0 and min(p[0] for p in q) < W * S:
                    c = tuple(int(v) for v in hx(col)) + (a,)
                    if a == 255: ImageDraw.Draw(self.im).polygon(q, fill=c)
                    else: t = Image.new("RGBA", self.im.size, (0, 0, 0, 0)); ImageDraw.Draw(t).polygon(q, fill=c); self.im.alpha_composite(t)
    def ell(self, x, y, a, b, col): self.poly([(x + a * np.cos(t), y + b * np.sin(t)) for t in np.linspace(0, 2 * np.pi, 26)], col)
    def brume(self, y, h, col, a):
        yy = np.arange(H * S) / S; v = np.clip(1 - abs(yy - y) / h, 0, 1) ** 1.2 * a * 255; t = np.zeros((H * S, W * S, 4), np.uint8); t[..., :3] = hx(col).astype(np.uint8); t[..., 3] = v[:, None].astype(np.uint8); self.im.alpha_composite(Image.fromarray(t, "RGBA"))


def ciel(c): yy = np.linspace(0, 1, H * S)[:, None]; k = np.linspace(0, 1, len(c)); g = np.stack([np.interp(yy, k, [hx(q)[i] for q in c]) for i in range(3)], -1); return np.broadcast_to(g, (H * S, W * S, 3))


def crete(rng, y, amp, n, piquant=0.):
    """Ligne de crête périodique."""
    x = np.linspace(0, W, 257); v = sum(np.sin(2 * np.pi * k * x / W + rng.random() * 7) * amp / k ** .9 for k in range(1, n)); p = rng.random(256) * piquant; p = np.append(p, p[0]); return list(zip(x, y + v - p))


def rocher(t, rng, x, y, r, c):
    """Bloc à facettes : ombre à gauche, lumière en haut à droite, mousse au pied."""
    h = r * rng.uniform(.9, 1.5); p = [(x - r, y), (x - r * .95, y - h * .45), (x - r * .45, y - h * .92), (x + r * .1, y - h), (x + r * .7, y - h * .7), (x + r, y - h * .2), (x + r * .95, y)]
    t.poly([(a + (a - x) * .06, b + (b - y) * .05 - 1) for a, b in p], c[0]); t.poly(p, c[2]); t.poly([p[0], p[1], p[2], (x - r * .2, y - h * .6), (x - r * .35, y)], c[1]); t.poly([p[2], p[3], p[4], (x + r * .25, y - h * .62), (x - r * .2, y - h * .6)], c[3]); t.poly([(x + r * .1, y - h * .5), (x + r * .2, y - h * .1), (x + r * .16, y - h * .08), (x + r * .04, y - h * .45)], c[0])


def arbre(t, rng, x, y, r, c, haut=420):
    """Tronc noueux : base évasée, fourche, côté droit éclairé."""
    l = rng.uniform(-26, 26); m = lambda k: x + l * k + np.sin(k * 5 + x) * r * .3
    ys = np.linspace(0, 1, 14); lar = lambda k: r * (.62 + 1.1 * np.exp(-k * 9) - .16 * k); g = [(m(k) - lar(k), y - k * haut) for k in ys]; d = [(m(k) + lar(k), y - k * haut) for k in ys]
    t.poly([(a - 2.4, b) for a, b in g] + [(a + 2.4, b) for a, b in d[::-1]], c[0]); t.poly(g + d[::-1], c[1]); t.poly([(m(k) + lar(k) * .25, y - k * haut) for k in ys] + d[::-1], c[2]); t.poly([(m(k) + lar(k) * .72, y - k * haut) for k in ys] + d[::-1], c[3])
    for _ in range(5): k = rng.uniform(.05, .8); b = y - k * haut; t.poly([(m(k) - lar(k) * .5, b), (m(k) - lar(k) * .35, b - 40), (m(k) - lar(k) * .2, b)], c[0])
    for s in (-1, 1):
        k = rng.uniform(.3, .55); b = y - k * haut; t.poly([(m(k), b + 14), (m(k) + s * 60, b - 70), (m(k) + s * 96, b - 92), (m(k) + s * 66, b - 60), (m(k), b - 16)], c[0]); t.poly([(m(k), b + 10), (m(k) + s * 59, b - 68), (m(k) + s * 90, b - 88), (m(k), b - 12)], c[1])
    for s in (-1, 1): t.poly([(x + s * r * .8, y - 16), (x + s * r * 2.6, y + 5), (x + s * r * 1.1, y + 6)], c[1 if s < 0 else 2])


def feuillage(t, rng, y, c, n, r):
    """Masses de feuilles serrées, du fond vers l'avant ; en haut elles pendent du bord, en bas elles s'appuient au sol."""
    for i in range(n * 3):
        x = (i * .618034 % 1) * W; q = i / (n * 3); b = y + (rng.uniform(-10, 34) * (1 - q) if y < 150 else rng.uniform(-16, 4) + 20 * q); s = r * rng.uniform(.55, 1.05); k = 14
        t.poly([(x + np.cos(a) * s * (1.5 if j % 2 else 1.22), b + np.sin(a) * s * (.75 if j % 2 else .58)) for j, a in enumerate(np.linspace(0, 2 * np.pi, k * 2, endpoint=False))], c[min(len(c) - 1, int(q * len(c)))])


def lisiere(t, rng, y, c, brins, ecume=None):
    """Bord du terrain, hérissé d'herbe, qui se fond dans le sol."""
    p = crete(rng, y, 5, 6); t.poly(p + [(W, H), (0, H)], c[1])
    for a, b in p[::1]:
        for _ in range(3): X = a + rng.uniform(-4, 4); h = rng.uniform(5, 15) * brins; t.poly([(X - 2.2, b + 4), (X + 2.2, b + 4), (X + rng.uniform(-4, 4), b - h)], c[int(rng.integers(1, 3))])
    for _ in range(26):
        x = rng.random() * W; b = y + rng.uniform(14, 40); l = rng.uniform(40, 130); t.poly([(x - l, b), (x - l * .5, b - 4), (x + l * .4, b - 5), (x + l, b), (x + l * .3, b + 4), (x - l * .5, b + 5)], c[int(rng.integers(0, 3))])


def fini(t, fond, nom, y0):
    im = Image.fromarray(np.clip(fond, 0, 255).astype(np.uint8)).convert("RGBA"); im.alpha_composite(t.im); a = np.asarray(im.resize((W, H), Image.LANCZOS)).copy()
    yy = np.arange(H)[:, None]; a[..., 3] = (255 * np.clip((H - yy) / 52, 0, 1)).astype(np.uint8); Image.fromarray(a, "RGBA").save(f"{A}/horizon_{nom}.png")


PIERRE = ["2c3440", "4a5866", "74868f", "a9bcbe"]


def montagne():
    sol("montagne", ["2f6f34", "3d8439", "4f9b41", "5fae4a", "74bd55"], ["4a4648", "6e6866", "8b8480", "a39c94"], 4, fleurs=[("e8fbf4", "9fd8cc"), ("cdeef6", "f4f8d8")], cailloux=["3c5a44", "8798a4", "b8c8cc"], touffes=["3a7f38", "6cb850", "2f6f34"])
    rng = np.random.default_rng(5); t = Toile(); f = ciel(["7fd4e4", "a6e6ea", "d2f4ea", "d8f4e0"])
    t.poly(crete(rng, 175, 46, 7, 8) + [(W, H), (0, H)], "7cc4cc"); t.poly(crete(rng, 215, 34, 8, 8) + [(W, H), (0, H)], "5aa9b4"); t.brume(250, 70, "c8f0ec", .75)
    for _ in range(26): x = rng.random() * W; h = rng.uniform(70, 150); [t.poly([(x - (1 - k) * 26 - 5, 300 - h * k), (x, 300 - h * (k + .42)), (x + (1 - k) * 26 + 5, 300 - h * k)], "3f8a96") for k in (.15, .38, .6)]
    t.brume(290, 60, "a8dcdc", .7)
    for x in (60, 330, 470, 700, 905): arbre(t, rng, x + rng.uniform(-26, 26), 330, rng.uniform(16, 25), ["16323e", "245062", "2f6474", "4a8890"], 400)
    feuillage(t, rng, 12, ["1c4a54", "26606a", "327a7c"], 46, 40); feuillage(t, rng, 308, ["255c5c", "2f7264", "3d8a64"], 26, 24)
    lisiere(t, rng, 340, ["3d8439", "4f9b41", "5fae4a"], 1.)
    for x, r in ((170, 30), (212, 17), (585, 38), (640, 20), (820, 26), (988, 18)): rocher(t, rng, x, 354, r, PIERRE)
    fini(t, f, "montagne", 340)


def bambous():
    sol("bambous", ["4a5f2a", "5c7532", "72903e", "88a64a", "a4bd5c"], ["4a3c2c", "6e5a40", "8f7856", "ae966c"], 14, fleurs=[("f8e8a8", "e0a040")], cailloux=["4c5a34", "8c8a70", "b8b494"], touffes=["5c7532", "98b452", "4a5f2a"], dalles=40)
    rng = np.random.default_rng(8); t = Toile(); f = ciel(["e8e6a0", "f2eeb8", "e4eab0", "c4d88c"])
    for col, n, r, y in (("bcd088", 60, 5, 300), ("98b870", 46, 7, 316), ("6c9850", 34, 9, 326)):
        for _ in range(n): x = rng.random() * W; l = rng.uniform(-14, 14); t.poly([(x - r / 2, y), (x + r / 2, y), (x + r / 2 + l, -4), (x - r / 2 + l, -4)], col)
        t.brume(y - 40, 90, "e8efb4", .42)
    for _ in range(17):
        x = rng.random() * W; r = rng.uniform(6, 10); l = rng.uniform(-16, 16); y = 345
        for k in range(9):
            a, b = y - k * 42, y - (k + 1) * 42 + 3; xa, xb = x + l * k / 9, x + l * (k + 1) / 9
            t.poly([(xa - r - 2, a), (xa + r + 2, a), (xb + r + 2, b), (xb - r - 2, b)], "22402a"); t.poly([(xa - r, a), (xa + r, a), (xb + r, b), (xb - r, b)], "3f7a3a"); t.poly([(xa + r * .1, a), (xa + r, a), (xb + r, b), (xb + r * .1, b)], "62a048"); t.poly([(xa + r * .55, a), (xa + r * .85, a), (xb + r * .85, b), (xb + r * .55, b)], "a4cc68"); t.ell(xa, a, r + 2.4, 3, "2c5530")
        for k in range(7):
            b = rng.uniform(10, 240); s = rng.choice([-1, 1]); X = x + l * (345 - b) / 380
            for j in range(3): g = rng.uniform(-.2, .8) + j * .22; t.poly([(X, b), (X + s * 24 * np.cos(g), b + 24 * np.sin(g) - 5), (X + s * 48 * np.cos(g), b + 48 * np.sin(g)), (X + s * 22 * np.cos(g), b + 24 * np.sin(g) + 3)], ["2f6434", "4c8a3e", "78ae50"][j])
    feuillage(t, rng, 326, ["3c6a34", "54803a", "6c983f"], 24, 22); lisiere(t, rng, 346, ["5c7532", "72903e", "88a64a"], 1.2)
    for x, r in ((250, 22), (690, 28), (735, 15)): rocher(t, rng, x, 358, r, ["3a4030", "5c6448", "868c68", "b8ba90"])
    fini(t, f, "bambous", 346)


def temple():
    sol("temple", ["26405c", "30506c", "3f6480", "4f7892", "648ea4"], ["1e2a40", "3e4c68", "5a6a88", "8292ac"], 31, large=.05, fleurs=[("f8d4e4", "e87aa8"), ("e8f0ff", "a8c0f0")], cailloux=["22364c", "6c7e98", "a4b6c8"], touffes=["30506c", "5c88a0", "26405c"], dalles=110)
    rng = np.random.default_rng(3); t = Toile(); f = ciel(["141c40", "26386a", "46629a", "7a98be"]).copy()
    yy, xx = np.mgrid[0:H * S, 0:W * S] / S; d = np.hypot(xx - 700, yy - 110); f += np.exp(-np.maximum(d - 62, 0) / 60)[..., None] * hx("5a78b0") * .8; f = np.where((d < 62)[..., None], hx("f4f0dc") * (1 - .10 * (bruit(W * S, H * S, 60, 60, rng) > .55))[..., None], f)
    t.poly(crete(rng, 200, 40, 6, 6) + [(W, H), (0, H)], "3a5488"); t.brume(270, 90, "8aa8cc", .7)
    def toit(x, y, w, col, k=1.): t.poly([(x - w, y), (x - w * 1.12, y - 13 * k), (x - w * .7, y - 13 * k), (x - w * .45, y - 34 * k), (x + w * .45, y - 34 * k), (x + w * .7, y - 13 * k), (x + w * 1.12, y - 13 * k), (x + w, y)], col[0]); t.poly([(x - w * .95, y - 3), (x - w * .66, y - 15 * k), (x - w * .42, y - 31 * k), (x + w * .42, y - 31 * k), (x + w * .66, y - 15 * k), (x + w * .95, y - 3)], col[1]); [t.poly([(x + w * q * .42, y - 31 * k), (x + w * q * .42 + 3, y - 31 * k), (x + w * q * .95 + 3, y - 3), (x + w * q * .95, y - 3)], col[2]) for q in np.linspace(-1, 1, 13)]
    for x, n in ((180, 4), (880, 3)):                                              # pagodes dans la brume
        for k in range(n): w = 74 - k * 12; b = 316 - k * 52; t.poly([(x - w * .62, b), (x + w * .62, b), (x + w * .62, b - 30), (x - w * .62, b - 30)], "2c3c66"); [t.poly([(x + q - 5, b - 6), (x + q + 5, b - 6), (x + q + 5, b - 22), (x + q - 5, b - 22)], "ffcf70") for q in (-w * .36, 0, w * .36)]; toit(x, b - 26, w, ["16203e", "24345c", "3a4e7c"])
    t.brume(312, 46, "6c8cb8", .55); X = 520                                          # portique rouge
    for x in (X - 118, X - 50, X + 50, X + 118): t.poly([(x - 11, 352), (x + 11, 352), (x + 9, 120), (x - 9, 120)], "2c0c14"); t.poly([(x - 8, 350), (x + 8, 350), (x + 7, 122), (x - 7, 122)], "8a2028"); t.poly([(x + 1, 350), (x + 8, 350), (x + 7, 122), (x + 1, 122)], "c83c34"); t.poly([(x - 15, 356), (x + 15, 356), (x + 13, 336), (x - 13, 336)], "56627e")
    for y in (142, 176): t.poly([(X - 134, y), (X + 134, y), (X + 134, y + 15), (X - 134, y + 15)], "2c0c14"); t.poly([(X - 131, y + 2), (X + 131, y + 2), (X + 131, y + 12), (X - 131, y + 12)], "a82a2c"); t.poly([(X - 131, y + 2), (X + 131, y + 2), (X + 131, y + 5), (X - 131, y + 5)], "e2a53a")
    t.poly([(X - 34, 146), (X + 34, 146), (X + 34, 186), (X - 34, 186)], "e2a53a"); t.poly([(X - 30, 150), (X + 30, 150), (X + 30, 182), (X - 30, 182)], "1c2444"); toit(X, 136, 104, ["0e1630", "1f3a5c", "3c6484"], 1.35); toit(X - 118, 168, 44, ["0e1630", "1f3a5c", "3c6484"]); toit(X + 118, 168, 44, ["0e1630", "1f3a5c", "3c6484"])
    for x in (X - 84, X + 84, 60, 330, 740, 975): y = 214 + (x % 7) * 4; t.poly([(x - 1, y - 40), (x + 1, y - 40), (x + 1, y), (x - 1, y)], "2c0c14"); t.ell(x, y, 15, 17, "5a1014"); t.ell(x, y, 13, 15, "e8402c"); t.ell(x + 2, y - 1, 7, 12, "ffb04a"); t.poly([(x - 2, y + 15), (x + 2, y + 15), (x + 3, y + 30), (x - 3, y + 30)], "c8302c")
    for x in (40, 322, 748, 990): arbre(t, rng, x, 340, 11, ["0e1428", "1c2848", "2c3c62", "46608a"], 300)
    feuillage(t, rng, 6, ["7c3a6c", "b05888", "dc88b0"], 26, 32); feuillage(t, rng, 326, ["1c3050", "284668", "3c6080"], 22, 22); lisiere(t, rng, 348, ["30506c", "3f6480", "4f7892"], .9)
    for x, r in ((262, 20), (800, 24)): rocher(t, rng, x, 360, r, ["1a2440", "34466a", "56709a", "8cacc8"])
    fini(t, f, "temple", 348)


def tombeau():
    sol("tombeau", ["8a6236", "a37842", "bc9052", "cfa664", "e2bf80"], ["5a3c24", "866040", "a88058", "cba478"], 23, large=.055, cailloux=["7a5630", "a88660", "dcc09a"], touffes=["8a7a3a", "a8924a"], dalles=100)
    rng = np.random.default_rng(6); t = Toile(); f = ciel(["f0b868", "f8d08c", "fce4b0", "f4d8a4"])
    t.poly(crete(rng, 190, 40, 5, 4) + [(W, H), (0, H)], "dca468")
    for x, w, h in ((110, 90, 210), (400, 120, 170), (640, 80, 230), (900, 130, 190)): p = [(x - w, 330), (x - w * .8, 330 - h * .8), (x - w * .5, 330 - h), (x + w * .55, 330 - h * .97), (x + w * .8, 330 - h * .7), (x + w, 330)]; t.poly(p, "c88a54"); t.poly([p[2], p[3], p[4], p[5], (x + w * .2, 330), (x + w * .1, 330 - h * .7)], "e0aa70"); [t.poly([(x - w * .8, 330 - h * k), (x + w * .8, 330 - h * k - 4), (x + w * .8, 330 - h * k + 3), (x - w * .8, 330 - h * k + 5)], "b0744a") for k in (.25, .45, .66)]
    t.brume(300, 60, "fbe2b0", .7)
    def geant(x, k):                                                                    # gardiens colossaux, debout les mains sur l'épée
        c = ["6a3e26", "9c6a42", "c08c5c", "e6bc84"]; y = 352; P = lambda *l: [(x + a * k, y + b * k) for a, b in l]
        t.poly(P((-60, 0), (-56, -70), (-46, -118), (-58, -128), (-56, -152), (-30, -168), (30, -168), (56, -152), (58, -128), (46, -118), (56, -70), (60, 0)), c[0])
        t.poly(P((-55, 0), (-51, -70), (-40, -120), (-52, -130), (-50, -148), (-28, -163), (28, -163), (50, -148), (52, -130), (40, -120), (51, -70), (55, 0)), c[1]); t.poly(P((6, 0), (10, -163), (28, -163), (50, -148), (52, -130), (40, -120), (51, -70), (55, 0)), c[2])
        for q in range(4): t.poly(P((-42 - q * 2, -56 + q * 15), (44 + q * 2, -56 + q * 15), (45 + q * 2, -52 + q * 15), (-43 - q * 2, -52 + q * 15)), c[0])
        for r in (-1, 1): t.poly(P((r * 52, -148), (r * 60, -120), (r * 50, -92), (r * 34, -98), (r * 34, -140)), c[0]); t.poly(P((r * 50, -145), (r * 56, -120), (r * 48, -96), (r * 37, -100), (r * 37, -138)), c[1 if r < 0 else 3]); t.poly(P((r * 48, -100), (r * 40, -84), (r * 6, -92), (r * 6, -102), (r * 34, -106)), c[1 if r < 0 else 2])
        t.poly(P((-5, -108), (5, -108), (4, 0), (-4, 0)), c[0]); t.poly(P((-2, -104), (3, -104), (2, 0), (-1, 0)), c[3]); t.poly(P((-14, -100), (14, -100), (14, -94), (-14, -94)), c[0])
        t.poly(P((-21, -160), (-24, -196), (-16, -214), (16, -214), (24, -196), (21, -160), (0, -150)), c[0]); t.poly(P((-18, -162), (-20, -194), (20, -194), (18, -162), (0, -154)), c[2]); t.poly(P((4, -157), (6, -194), (20, -194), (18, -162)), c[3])
        t.poly(P((-27, -190), (-22, -208), (-10, -220), (10, -220), (22, -208), (27, -190), (0, -198)), c[1]); t.poly(P((-3, -218), (3, -218), (1, -240), (-1, -240)), c[0])
        t.poly(P((-15, -184), (-3, -181), (-4, -177), (-14, -179)), "4a2614"); t.poly(P((15, -184), (3, -181), (4, -177), (14, -179)), "4a2614"); t.poly(P((-9, -167), (0, -170), (9, -167), (12, -158), (0, -163), (-12, -158)), "6a3e26")
    geant(520, .86); t.brume(320, 120, "fbe2b0", .45); geant(250, 1.05); geant(800, 1.12); t.brume(330, 60, "fbe2b0", .35)
    for x in (60, 440, 980): t.poly([(x - 17, 356), (x + 17, 356), (x + 14, 190), (x - 14, 190)], "4a2c1c"); t.poly([(x - 14, 354), (x + 14, 354), (x + 11, 192), (x - 11, 192)], "a8764e"); t.poly([(x + 2, 354), (x + 14, 354), (x + 11, 192), (x + 2, 192)], "dcb080"); t.poly([(x - 22, 196), (x + 22, 196), (x + 18, 178), (x - 18, 178)], "7c5236")
    lisiere(t, rng, 350, ["a37842", "bc9052", "cfa664"], .35)
    for x, r in ((150, 26), (350, 18), (620, 30), (668, 17), (905, 22)): rocher(t, rng, x, 362, r, ["5a3824", "8c623e", "b88a5c", "e4be8c"])
    fini(t, f, "tombeau", 350)


def braises():
    sol("braises", ["2a2028", "382a32", "4a373c", "5d4546", "74544e"], ["170f14", "2a1c20", "3a282a", "54393a"], 41, large=.026, cailloux=["1e161c", "54424a", "86707a"], lave=["6a1408", "b82c0c", "f06018", "ffa428", "ffe070"], dalles=60)
    rng = np.random.default_rng(12); t = Toile(); f = ciel(["2a1024", "6a1c2c", "c8482c", "f89a48"])
    for _ in range(9): x = rng.random() * W; y = rng.uniform(10, 120); [t.ell(x + rng.uniform(-60, 60), y + rng.uniform(-12, 12), rng.uniform(30, 70), rng.uniform(10, 20), "4a1a30") for _ in range(6)]
    t.poly(crete(rng, 240, 30, 7, 10) + [(W, H), (0, H)], "7c2c30"); t.poly([(330, 330), (440, 190), (505, 92), (530, 100), (560, 92), (640, 200), (760, 330)], "3c1826"); t.poly([(545, 330), (548, 210), (530, 100), (560, 92), (640, 200), (760, 330)], "58242c")
    t.poly([(508, 94), (530, 103), (558, 93), (553, 122), (566, 180), (548, 230), (560, 330), (520, 330), (532, 220), (520, 160), (526, 124)], "f06018"); t.poly([(520, 100), (548, 98), (544, 130), (552, 180), (540, 240), (546, 330), (532, 330), (538, 230), (530, 160), (534, 124)], "ffd060"); t.brume(300, 80, "f08040", .5)
    for x, h, r in ((70, 200, 40), (180, 130, 30), (290, 170, 34), (790, 210, 44), (900, 140, 30), (980, 180, 30)): p = [(x - r, 352), (x - r * .7, 352 - h * .6), (x - r * .2, 352 - h), (x + r * .1, 352 - h * .9), (x + r * .6, 352 - h * .55), (x + r, 352)]; t.poly([(a + (a - x) * .08, b - 3) for a, b in p], "140a12"); t.poly(p, "34202a"); t.poly([p[2], p[3], p[4], p[5], (x + r * .2, 352), (x, 352 - h * .5)], "6c3a3c"); t.poly([p[3], p[4], p[5], (x + r * .75, 352), (x + r * .4, 352 - h * .5)], "c0643e")
    lisiere(t, rng, 350, ["382a32", "4a373c", "5d4546"], .3)
    for x, r in ((130, 24), (430, 20), (650, 28), (700, 16)): rocher(t, rng, x, 362, r, ["180e14", "38262c", "5c4244", "a4685a"])
    fini(t, f, "braises", 350)


if __name__ == "__main__":
    for n in sys.argv[1:] or ("montagne", "bambous", "temple", "tombeau", "braises"): globals()[n]()

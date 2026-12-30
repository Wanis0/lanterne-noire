"""Effets, décor, icônes et habillage. Usage : python3 tools/fx.py"""
import os
from math import sin, cos, pi, radians
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from scipy import ndimage as nd
from pix import *
from flat import Big

GOLD = ramp("2a160c", "6e401a", "a86a24", "e0a83c", "ffe08a")
FLAME = ramp("2c0c0c", "8c2418", "cc4824", "f08c34", "ffdc80")
RED = ramp("240810", "5c1420", "8c2028", "c0392f", "e2653f")
PAPER = ramp("3a2010", "9a7030", "c89c48", "ecd07c", "fff0b8")


A = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets")
for d in ("fx", "decor", "ui"):
    os.makedirs(f"{A}/{d}", exist_ok=True)


def noise(w, h, cell, rng, octaves=3, tile=True):
    out = np.zeros((h, w)); amp = 1; tot = 0
    for _ in range(octaves):
        gw, gh = max(1, round(w / cell)), max(1, round(h / cell))
        g = rng.random((gh, gw))
        y = (np.arange(h) / h * gh); x = (np.arange(w) / w * gw)
        out += amp * nd.map_coordinates(g, np.meshgrid(y, x, indexing="ij"), order=3, mode="grid-wrap" if tile else "nearest")
        tot += amp; amp *= .5; cell = max(1.5, cell / 2)
    return out / tot


def tones(v, levels, cols):
    """Valeur 0..1 -> aplats de couleur, transparent sous le premier seuil."""
    im = np.zeros(v.shape + (4,), np.uint8)
    for t, c in zip(levels, cols):
        im[v > t] = hx(c) + (255,)
    return Image.fromarray(im, "RGBA")


# ---------- effets en gros pixels ----------
def slash(cols, name, n=6, S=112):
    yy, xx = np.mgrid[0:S, 0:S] - S / 2 + .5
    r = np.hypot(xx, yy * 1.18); a = np.degrees(np.arctan2(yy, xx))
    rng = np.random.default_rng(4); nz = noise(S, S, 11, rng)
    ra = noise(S, 8, 3, rng, 2)[0]                       # stries du pinceau, par rayon
    fr = []
    for i in range(n):
        head = -70 + 180 * min(1, (i + .6) / 2)          # l'arc file de haut en bas
        tail = -118 + 150 * max(0, (i - 2) / 3)
        t = (a - tail) / max(1, head - tail)
        w = np.where((t > 0) & (t < 1), np.sin(np.clip(t, 0, 1) ** 1.7 * pi) ** .7, 0) * (25 if i < 4 else 25 - 8 * (i - 3))
        d = (50 - r) / np.maximum(w, .01)                 # 0 : bord extérieur, 1 : intérieur
        v = np.where((w > .8) & (d > 0) & (d < 1), 1 - d, 0)
        v = np.where(v > 0, v - np.maximum(0, nz - .42) * (.3 + .55 * max(0, i - 2)), 0)
        st = ra[np.clip((r * 1.6).astype(int), 0, S - 1)]
        v = np.where(v > 0, v + (st - .5) * .5 - np.maximum(0, .16 - t) * 1.6 * st, 0)
        fr.append(tones(v, (.06, .28, .50, .72, .90), cols))
    sheet(fr, f"{A}/fx/{name}.png")


def burst(cols, name, n=8, S=96, seed=1, flat=1.0):
    yy, xx = np.mgrid[0:S, 0:S] - S / 2 + .5
    yy = yy / flat
    r = np.hypot(xx, yy) / (S / 2)
    rng = np.random.default_rng(seed)
    n1, n2 = noise(S, S, 22, rng, 2), noise(S, S, 14, rng)
    fr = []
    for i in range(n):
        t = i / (n - 1)
        R = .32 + .60 * (1 - (1 - t) ** 3)
        q = nd.shift(n1, (-10 * t, 0), mode="wrap", order=1)
        v = np.clip(1 - r / R, 0, 1) ** .6 * (1.25 - .3 * t) + (q - .5) * 1.0 * (.6 + t) - np.clip(.95 * t - r * 1.0, 0, 1) * 1.7 - np.maximum(0, t - .45) * (.5 + n2 * 1.1)
        v[r > .98] = 0
        fr.append(tones(v, (.20, .34, .48, .62, .78, .96), cols))
    sheet(fr, f"{A}/fx/{name}.png")


def meteor():
    fr = []
    W, H = 40, 96
    rng = np.random.default_rng(8); nz = noise(W, 128, 9, rng, 2)
    yy, xx = np.mgrid[0:H, 0:W].astype(float)
    for i in range(4):
        q = nd.shift(nz, (-i * 32, 0), mode="wrap", order=1)[:H]
        t = yy / 96                                       # 0 : traînée, 1 : tête
        w = 3 + 13 * np.clip(t, 0, .86) ** 1.4
        cy = 96 - 17
        head = 1 - np.hypot(xx - 20 + .3, yy - cy) / 15
        tail = np.where(yy < cy, 1 - np.abs(xx - 20 + .3 + np.sin(yy / 9 + i * 1.6) * 2 * (1 - t)) / w, -1) * (.15 + .8 * t)
        v = np.maximum(head, tail + (q - .55) * .9 * (yy < cy + 4))
        fr.append(tones(v, (.05, .18, .32, .46, .64), ("7a1410", "d8381c", "ff8a24", "ffd650", "ffffff")))
    sheet(fr, f"{A}/fx/meteor.png")


ICE = ramp("08305e", "125c9c", "2c9cd8", "7cdcf8", "f0ffff")


def crystals():
    fr = []
    specs = [[(0, 78, 13, 4), (-15, 44, 9, -14), (14, 52, 9, 15), (-7, 30, 7, -5), (6, 26, 8, 6), (22, 20, 5, 12)],
             [(-3, 66, 12, -6), (15, 58, 10, 10), (-17, 34, 8, -20), (6, 36, 8, 3), (-8, 24, 7, -4), (23, 22, 5, 10)],
             [(4, 56, 14, 8), (-13, 62, 10, -9), (18, 34, 8, 20), (-3, 30, 9, -3), (10, 22, 7, 5), (-23, 20, 5, -10)]]
    for n, sp in enumerate(specs):
        c = Big(76, 96, 38, 90)
        rng = np.random.default_rng(n)
        for x, h, w, lean in sp:
            top = (x + lean, -h); mid = -h * .72
            L, M, Rr = (x - w * .8 + lean * .7, mid), (x + w * .12 + lean * .7, mid + 5), (x + w * .8 + lean * .7, mid)
            c.poly([top, Rr, (x + w * .55, 0), (x - w * .55, 0), L], ICE, flat=2)
            c.poly([M, Rr, (x + w * .55, 0), (x + w * .08, 0)], ICE, flat=1, line=False, tex="line", am=0)
            c.poly([top, M, (x + w * .08, 0), (x - w * .55, 0), L], ICE, flat=2, line=False)
            c.poly([L, M, (x + w * .1, mid * .45), (x - w * .3, mid * .3)], ICE, flat=3, line=False)
            c.poly([top, L, M], ICE, flat=4, line=False); c.poly([top, M, Rr], ICE, flat=2, line=False)
            c.limb([top, M, (x + w * .08, 0)], [.4, .4, .3], ICE, flat=4, line=False)
            for _ in range(int(h / 14)):                    # éclats et fêlures internes
                t = rng.uniform(.1, .65); u = rng.uniform(-.5, .4)
                px_, py = x + lean * t * .9 + w * u * .8, -h * t
                c.limb([(px_, py), (px_ + rng.uniform(-3, 3), py + rng.uniform(4, 9))], [.45, .25], ICE, flat=4 if u < 0 else 0, line=False)
        c.poly([(-30, 1), (-24, -5), (-18, -3), (-13, -9), (-6, -4), (0, -8), (7, -3), (13, -9), (19, -4), (26, -6), (31, 1), (16, 4), (-15, 4)], ICE, R=6, bias=.16)
        for _ in range(9): c.px([(rng.uniform(-30, 30), rng.uniform(-13, 3))], "f0ffff")
        fr.append(c.image())
    sheet(fr, f"{A}/fx/crystal.png")


# ---------- effets lisses ----------
# Police au pinceau « Ma Shan Zheng » (licence OFL), utilisée seulement pour dessiner ces images.
# https://github.com/google/fonts/tree/main/ofl/mashanzheng
FONT = os.environ.get("BRUSH_FONT", os.path.join(os.path.dirname(os.path.abspath(__file__)), "MaShanZheng-Regular.ttf"))
GLYPHS = {"feu": "火", "eau": "水", "foudre": "雷", "ombre": "冥"}


def han(ch, S, size):
    im = Image.new("L", (S, S), 0)
    ImageDraw.Draw(im).text((S / 2, S / 2), ch, font=ImageFont.truetype(FONT, size), fill=255, anchor="mm")
    return im


def glyphs():
    for k, ch in GLYPHS.items():
        S = 128
        o = Image.new("RGBA", (S, S), (255, 255, 255, 0)); o.putalpha(han(ch, S, 112)); o.save(f"{A}/fx/glyph_{k}.png")


def glow():
    S = 128
    yy, xx = np.mgrid[0:S, 0:S] - S / 2 + .5
    v = np.clip(1 - np.hypot(xx, yy) / (S / 2), 0, 1) ** 2.2
    Image.fromarray(np.dstack([np.full((S, S, 3), 255), v * 255]).astype(np.uint8), "RGBA").save(f"{A}/fx/glow.png")
    # étincelle à 4 branches
    S = 64; yy, xx = np.abs(np.mgrid[0:S, 0:S] - S / 2 + .5) / (S / 2)
    v = np.clip(.06 / (xx * yy * 8 + .035) * (1 - np.maximum(xx, yy)) ** 1.5, 0, 1)
    Image.fromarray(np.dstack([np.full((S, S, 3), 255), v * 255]).astype(np.uint8), "RGBA").save(f"{A}/fx/spark.png")


def circle():
    """Bagua : huit trigrammes, couronne de caractères, yin-yang au centre."""
    S = 1024; C = S / 2
    im = Image.new("L", (S, S), 0); d = ImageDraw.Draw(im)
    ring = lambda r, w, v=255: d.ellipse([C - r, C - r, C + r, C + r], outline=v, width=w)
    P = lambda r, a: (C + r * sin(radians(a)), C - r * cos(radians(a)))
    ring(502, 12); ring(482, 4); ring(398, 8)
    text = "天地玄黄宇宙洪荒日月盈昃辰宿列张寒来暑往"      # début du Classique des mille caractères
    n = len(text)
    for i, ch in enumerate(text):
        a = 360 / n * i
        g = han(ch, 96, 72).rotate(-a, resample=Image.BICUBIC)
        x, y = P(440, a); im.paste(255, (int(x - 48), int(y - 48)), g)
    for r, w in ((388, 7), (214, 6)):
        d.line([P(r, 22.5 + 45 * k) for k in range(10)], fill=255, width=w, joint="curve")
    for k, tri in enumerate((0b111, 0b110, 0b010, 0b100, 0b000, 0b001, 0b101, 0b011)):   # ordre de Fuxi
        a = 45 * k
        for j in range(3):
            r = 336 - j * 38; w = 62
            t = lambda u: (C + r * sin(radians(a)) + u * cos(radians(a)), C - r * cos(radians(a)) + u * sin(radians(a)))
            for u, v in (((-w, w),) if tri >> j & 1 else ((-w, -13), (13, w))):
                d.line([t(u), t(v)], fill=255, width=21)
        d.line([P(214, a + 22.5), P(388, a + 22.5)], fill=170, width=4)
    R = 150; ring(R + 14, 5)
    d.ellipse([C - R, C - R, C + R, C + R], fill=70); d.pieslice([C - R, C - R, C + R, C + R], 90, 270, fill=235)
    d.ellipse([C - R / 2, C - R, C + R / 2, C], fill=235); d.ellipse([C - R / 2, C, C + R / 2, C + R], fill=70)
    d.ellipse([C - 22, C - R / 2 - 22, C + 22, C - R / 2 + 22], fill=70); d.ellipse([C - 22, C + R / 2 - 22, C + 22, C + R / 2 + 22], fill=235)
    im = im.resize((512, 512), Image.LANCZOS)
    b = im.filter(ImageFilter.GaussianBlur(6))
    a = np.clip(np.asarray(im, float) + np.asarray(b, float) * .7, 0, 255)
    Image.fromarray(np.dstack([np.full((512, 512, 3), 255), a]).astype(np.uint8), "RGBA").save(f"{A}/fx/circle.png")


def talisman():
    """Fulu : papier jaune, écriture au cinabre."""
    c = Canvas(26, 44, 13, 22)
    c.poly([(-8, -18), (8, -18), (8, 18), (-8, 18)], PAPER, R=3, bias=.03)
    M = "c01c28"
    for x in range(-6, 6): c.px([(x, -16), (x, 15)], M)
    for y in range(-16, 16): c.px([(-6, y), (5, y)], M)
    m = np.asarray(han("敕", 64, 60).resize((10, 11), Image.LANCZOS)) > 105
    c.px([(x - 5, y - 14) for y in range(11) for x in range(10) if m[y, x]], M)
    for y, xs in ((-2, range(-4, 4)), (-1, (-1, 0)), (0, (-3, -2, -1, 0, 1, 2)), (1, (-4, 3)), (2, (-3, -2, 1, 2)), (3, (-1, 0)), (4, (-3, -2, -1, 0, 1, 2)), (5, (3, 2)), (6, (0, 1)), (7, (-2, -1)), (8, (-4, -3)), (9, range(-3, 3)), (10, (3,)), (11, (1, 2)), (12, (-1, 0)), (13, (-1, 0))):
        c.px([(x, y) for x in xs], M)
    c.image("3a1608").save(f"{A}/fx/talisman.png")


# ---------- décor ----------
def ground():
    """Vieux pavés, touffes d'herbe et pétales, en pixels francs ; la texture se répète."""
    from scipy.spatial import cKDTree
    S = 640; rng = np.random.default_rng(12); n = 17
    P = np.array([((i + .5 + (j % 2) * .5 + rng.uniform(-.3, .3)) * S / n, (j + .5 + rng.uniform(-.28, .28)) * S / n) for j in range(n) for i in range(n)]) % S
    allp = np.concatenate([P + (dx * S, dy * S) for dx in (-1, 0, 1) for dy in (-1, 0, 1)]); ids = np.tile(np.arange(len(P)), 9)
    yy, xx = np.mgrid[0:S, 0:S].astype(float)
    wx, wy = ((noise(S, S, 20, rng) - .5) * 13 for _ in range(2))
    d, k = cKDTree(allp * (1, 1.25)).query(np.stack([xx + wx, (yy + wy) * 1.25], -1), k=2, workers=-1)
    gap = d[..., 1] - d[..., 0]; cid = ids[k[..., 0]]
    big, mid, fine = noise(S, S, 160, rng), noise(S, S, 30, rng), rng.random((S, S))
    T1 = np.array([hx(c) for c in ("141624", "1f2233", "2a2e42", "363b51", "444a62", "565c76")])   # pierre bleue
    T2 = np.array([hx(c) for c in ("161422", "242131", "322d3f", "41394d", "51475c", "675a6e")])   # pierre rosée
    joint = gap < 2.6
    R = lambda m, x, y: np.roll(m, (y, x), (0, 1))
    v = 2.4 + rng.uniform(-.55, .55, len(P))[cid] + (big - .5) * 2.2 + (mid - .5) * 1.5
    v += (fine > .965) * 1.0 - (fine < .05) * 1.0
    v += 1.25 * (~joint & (R(joint, 1, 1) | R(joint, 0, 1))) + .6 * (~joint & R(joint, 0, 2)) - 1.0 * (~joint & (R(joint, -1, -1) | R(joint, 0, -1))) - .5 * (~joint & R(joint, 0, -2))
    c1 = noise(S, S, 34, rng, 3); v -= 1.3 * ((np.abs(c1 - .5) < .006) & (gap > 5) & (rng.random(len(P)) < .45)[cid])
    v = np.where(joint, 0, np.clip(np.rint(v), 1, 5)).astype(int)
    im = np.where((rng.random(len(P)) < .3)[cid][..., None], T2[v], T1[v]).astype(np.uint8)
    # herbe : de la terre sombre, puis des brins posés de haut en bas
    G = [hx(c) for c in ("131d1e", "1c2c28", "294032", "3a573c", "537446", "7a9858")]
    g = noise(S, S, 120, rng, 4) + np.clip(1 - gap / 9, 0, 1) * .11 + (mid - .5) * .12
    im[g > .60] = G[1]; im[(g > .60) & (fine > .6)] = G[0]
    ys, xs = np.nonzero((g > .585) & (rng.random((S, S)) < .15))
    for y, x in zip(ys, xs):
        h = int(rng.integers(2, 6)); q = rng.integers(-1, 2); t = rng.integers(0, 3)
        for u in range(h):
            im[(y - u) % S, (x + (q if u > h // 2 else 0)) % S] = G[min(5, 1 + t + (u * 3) // h)]
    for _ in range(150):                                   # pétales et feuilles tombées
        x, y = rng.integers(0, S, 2); c = [("8c4a72", "c878a4"), ("6e3a5e", "a85c8a"), ("6b5a3a", "a08a48")][rng.integers(3)]
        im[y, x] = hx(c[1]); im[y, (x + 1) % S] = hx(c[1]); im[(y + 1) % S, x] = hx(c[0])
        if rng.random() < .4: im[y, (x + 2) % S] = hx(c[0])
    Image.fromarray(im).save(f"{A}/decor/ground.png")


# ---------- interface ----------
def ink(name, W, H, seed, fade=.5):
    """Coup de pinceau à l'encre : bords fibreux, extrémités sèches."""
    rng = np.random.default_rng(seed)
    yy, xx = np.mgrid[0:H, 0:W].astype(float)
    edge = nd.zoom(noise(W // 4, H, 9, rng, 3, False), (1, W / (W // 4)), order=1)[:H, :W]
    fib = nd.zoom(noise(W // 10, H, 2.2, rng, 2, False), (1, W / (W // 10)), order=1)[:H, :W]
    dy = 1 - np.abs(yy / (H - 1) * 2 - 1); dx = np.minimum(xx, W - 1 - xx) / (W * fade * .5)
    v = np.minimum(dy * 2.4, np.clip(dx, 0, 1) * 1.7) + (edge - .5) * 1.1 + (fib - .5) * 1.5 * np.clip(1.3 - dx, .15, 1)
    a = np.clip((v - .42) * 6, 0, 1) * 238
    a[0] = a[-1] = 0; a[:, 0] = a[:, -1] = 0
    Image.fromarray(np.dstack([np.full((H, W), 9), np.full((H, W), 7), np.full((H, W), 16), a]).astype(np.uint8), "RGBA").save(f"{A}/ui/{name}.png")


def frames():
    def box(name, S, edge, hi, fill, fill2, alpha=255, cut=2):
        im = Image.new("RGBA", (S, S), (0, 0, 0, 0)); p = im.load()
        for y in range(S):
            for x in range(S):
                k = min(x, y, S - 1 - x, S - 1 - y); corner = min(x, S - 1 - x) + min(y, S - 1 - y)
                if corner < cut: continue
                if k == 0 or corner == cut: q = hx("08060e") + (255,)
                elif k == 1 or corner == cut + 1: q = hx(hi if y < S / 2 else edge) + (255,)
                elif k == 2: q = hx("0c0a16") + (alpha,)
                else:
                    t = y / S; q = tuple(int(a + (b - a) * t) for a, b in zip(hx(fill), hx(fill2))) + (alpha,)
                p[x, y] = q
        im.save(f"{A}/ui/{name}.png")
    box("panel", 24, "6e4a26", "c08a44", "1b1830", "0f0d1c", 246, 3)
    box("card", 20, "3a3454", "57507a", "272342", "1c1932", 255)
    box("btn", 20, "8a4a18", "ffdc78", "e89a34", "b05e1c", 255)
    box("btn_down", 20, "5a3014", "c08a44", "a05a1c", "8a4616", 255)
    box("btn_off", 20, "38344a", "56506c", "3a364e", "2c293c", 255)
    box("slot", 20, "4a4468", "7c74a4", "120f20", "0b0914", 235)


def icons():
    def new(bg): 
        c = Canvas(28, 28, 14, 14); yy, xx = np.mgrid[0:28, 0:28] - 13.5
        r = np.hypot(xx, yy) / 19; b = np.array([hx(q) for q in bg], float)
        q = np.clip((r * 3 + ((xx + yy) % 2) * .22).astype(int), 0, 2)
        c.rgb[:] = b[q]; c.a[:] = True
        return c
    c = new(("8c1c18", "560e1a", "2a0814"))
    c.curve([(-9, 9), (-10, 1), (-5, -2), (-4, -11), (2, -5), (5, -9), (10, 1), (8, 9), (0, 12)], ramp("5a0c10", "c42a12", "ff7a1c", "ffb030", "ffe070"), R=6)
    c.curve([(-4, 9), (-4, 3), (0, -2), (4, 4), (3, 9)], ramp("ff7a1c", "ffd046", "ffe880", "ffffff"), R=4, line=False)
    c.image(None).save(f"{A}/ui/spell_feu.png")
    c = new(("1c6ab0", "0e3a78", "081c44"))
    for x, h, w, l in ((-7, 14, 4, -3), (7, 16, 4, 3), (0, 23, 5, 0)):
        c.poly([(x + l, 11 - h), (x + w + l * .6, 16 - h), (x + w * .7, 11), (x - w * .7, 11), (x - w + l * .6, 16 - h)], ICE, flat=2)
        c.poly([(x + l, 11 - h), (x + l * .6, 18 - h), (x, 11), (x - w * .7, 11), (x - w + l * .6, 16 - h)], ICE, flat=4, line=False)
    c.image(None).save(f"{A}/ui/spell_eau.png")
    c = new(("6a5a10", "3c3414", "1c1810"))
    c.poly([(3, -12), (-8, 2), (-1, 2), (-4, 12), (8, -3), (1, -3), (6, -12)], ramp("6a4a08", "e0a010", "ffd83a", "fff48a", "ffffff"), R=3, bias=.05)
    c.image(None).save(f"{A}/ui/spell_foudre.png")
    c = new(("5c1c86", "34104e", "180828"))
    im = c.image(None); d = Image.open(f"{A}/fx/circle.png").resize((26, 26), Image.LANCZOS)
    t = Image.new("RGBA", (26, 26), (225, 80, 235, 0)); t.putalpha(d.getchannel("A").point(lambda v: 255 if v > 120 else 0)); im.alpha_composite(t, (1, 1))
    im.alpha_composite(Image.open(f"{A}/fx/talisman.png").resize((13, 22), 0), (8, 3)); im.save(f"{A}/ui/spell_ombre.png")


def app_icon():
    S = 64
    yy, xx = np.mgrid[0:S, 0:S].astype(float)
    r = np.hypot(xx - 32, yy - 36) / 46
    nz = noise(S, S, 18, np.random.default_rng(5))
    v = np.clip(1 - r, 0, 1) + (nz - .5) * .22
    im = Image.new("RGBA", (S, S)); p = np.zeros((S, S, 4), np.uint8); p[...] = hx("0d0a1e") + (255,)
    for t, c in ((.12, "17123a"), (.30, "2a1e62"), (.48, "4a2f96"), (.66, "8a4ab8"), (.80, "e08a5c")):
        p[v > t] = hx(c) + (255,)
    im = Image.fromarray(p, "RGBA")
    c = Canvas(S, S, 32, 32)
    big = Image.new("RGBA", (S, S))
    c2 = Canvas(S, S, 32, 32)
    c2.px([(0, y) for y in range(-32, -18)] + [(1, y) for y in range(-32, -18)], "ffcf55")
    c2.curve([(-15, -15), (16, -15), (25, 0), (16, 15), (-15, 15), (-24, 0)], FLAME, R=18, bias=.03)
    for u in (-.6, 0, .6):
        c2.limb([(.5 + u * 16, -15), (.5 + u * 34, 0), (.5 + u * 16, 15)], [.8, .8, .8], FLAME, flat=1, line=False)
    c2.poly([(-12, -19), (13, -19), (15, -14), (-14, -14)], GOLD, R=3); c2.poly([(-14, 14), (15, 14), (13, 19), (-12, 19)], GOLD, R=3)
    m = np.asarray(han("玄", 128, 124).resize((26, 26), Image.LANCZOS)) > 120       # « noir, mystérieux »
    c2.px([(x - 12, y - 13) for y in range(26) for x in range(26) if m[y, x]], "2a0a14")
    for k in range(12): c2.px([(-3 + q, 20 + k) for q in range(7)], "c82a30" if k % 3 else "ec5244")
    im.alpha_composite(c2.image("0a0814"))
    im = im.convert("RGB")
    im.resize((1024, 1024), 0).save(f"{A}/icon.png")
    im.resize((256, 256), 0).save(f"{A}/icon.ico", sizes=[(256, 256), (128, 128), (64, 64), (48, 48), (32, 32), (16, 16)])


if __name__ == "__main__":
    CY = ("0c2c8c", "1c74e8", "4cc0ff", "b4f4ff", "ffffff")
    slash(CY, "slash"); slash(("7a2c10", "d86c1c", "ffb038", "ffec90", "ffffff"), "slash_or"); slash(("3a0610", "8c1220", "d82c34", "ff7a72", "ffe8e0"), "slash_red"); slash(("5c0c28", "c4203c", "ff5a60", "ffb8a8", "ffffff"), "slash_foe")
    burst(("3c0c18", "8c1c1c", "e04a1c", "ff9428", "ffdc58", "ffffff"), "burst_feu")
    burst(("0c2464", "1450b0", "2090e8", "60d4ff", "c0f8ff", "ffffff"), "burst_eau", seed=5)
    burst(("1c0838", "44147c", "8a28c8", "dc50f0", "ffb0ff", "ffffff"), "burst_ombre", seed=9)
    burst(("1e1c2c", "343246", "545268", "7c7a92", "a8a6ba", "d0d0dc"), "smoke", S=64, seed=13)
    meteor(); crystals(); glyphs(); glow(); circle(); talisman()
    ground()
    ink("ink_bar", 256, 56, 2); ink("ink_small", 128, 32, 7, .6)
    frames(); icons(); app_icon()

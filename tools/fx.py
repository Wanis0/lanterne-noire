"""Effets, décor, icônes et habillage. Usage : python3 tools/fx.py"""
import os
from math import sin, cos, pi, radians
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from scipy import ndimage as nd
from pix import *
from sprites import GOLD, FLAME, BAMBOO, STEEL, RED, PAPER, LACQ, WOOD, lantern, weapon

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
    rng = np.random.default_rng(4); nz = noise(S, S, 9, rng)
    fr = []
    for i in range(n):
        head = -70 + 180 * min(1, (i + .6) / 2)          # l'arc file de haut en bas
        tail = -118 + 150 * max(0, (i - 2) / 3)
        t = (a - tail) / max(1, head - tail)
        w = np.where((t > 0) & (t < 1), np.sin(np.clip(t, 0, 1) ** 1.7 * pi) ** .7, 0) * (25 if i < 4 else 25 - 8 * (i - 3))
        d = (50 - r) / np.maximum(w, .01)                 # 0 : bord extérieur, 1 : intérieur
        v = np.where((w > .8) & (d > 0) & (d < 1), 1 - d, 0)
        v = np.where(v > 0, v - np.maximum(0, nz - .42) * (.3 + .55 * max(0, i - 2)), 0)
        fr.append(tones(v, (.04, .32, .58, .80), cols))
    sheet(fr, f"{A}/fx/{name}.png")


def burst(cols, name, n=8, S=96, seed=1, flat=1.0):
    yy, xx = np.mgrid[0:S, 0:S] - S / 2 + .5
    yy = yy / flat
    r = np.hypot(xx, yy) / (S / 2)
    rng = np.random.default_rng(seed)
    n1, n2 = noise(S, S, 20, rng), noise(S, S, 14, rng)
    fr = []
    for i in range(n):
        t = i / (n - 1)
        R = .32 + .60 * (1 - (1 - t) ** 3)
        q = nd.shift(n1, (-10 * t, 0), mode="wrap", order=1)
        v = np.clip(1 - r / R, 0, 1) ** .6 * (1.25 - .3 * t) + (q - .5) * 1.0 * (.6 + t) - np.clip(.95 * t - r * 1.0, 0, 1) * 1.7 - np.maximum(0, t - .45) * (.5 + n2 * 1.1)
        v[r > .98] = 0
        fr.append(tones(v, (.20, .36, .54, .72, .92), cols))
    sheet(fr, f"{A}/fx/{name}.png")


def meteor():
    fr = []
    W, H = 40, 96
    rng = np.random.default_rng(8); nz = noise(W, 128, 9, rng)
    yy, xx = np.mgrid[0:H, 0:W].astype(float)
    for i in range(4):
        q = nd.shift(nz, (-i * 32, 0), mode="wrap", order=1)[:H]
        t = yy / H                                       # 0 : traînée, 1 : tête
        w = 3 + 13 * np.clip(t, 0, .86) ** 1.4
        cy = H - 17
        head = 1 - np.hypot(xx - W / 2 + .5, yy - cy) / 15
        tail = np.where(yy < cy, 1 - np.abs(xx - W / 2 + .5 + np.sin(yy / 9 + i * 1.6) * 2 * (1 - t)) / w, -1) * (.15 + .8 * t)
        v = np.maximum(head, tail + (q - .55) * .9 * (yy < cy + 4))
        fr.append(tones(v, (.05, .24, .42, .62), ("c42a12", "ff7a1c", "ffd046", "ffffff")))
    sheet(fr, f"{A}/fx/meteor.png")


ICE = ramp("0c4a8c", "1c86d0", "3cc0f0", "8cecff", "f0ffff")


def crystals():
    fr = []
    specs = [[(0, 78, 13, 4), (-15, 44, 9, -14), (14, 52, 9, 15), (5, 26, 8, 6)],
             [(-3, 66, 12, -6), (15, 58, 10, 10), (-17, 34, 8, -20), (3, 28, 9, 4)],
             [(4, 56, 14, 8), (-13, 62, 10, -9), (18, 34, 8, 20), (-3, 24, 9, -3)]]
    for sp in specs:
        c = Canvas(72, 96, 36, 90)
        for x, h, w, lean in sp:
            tx = x + lean * .8
            mid = -h * .74
            L, M, Rr = (x - w * .8 + lean * .6, mid), (x + w * .15 + lean * .6, mid + 4), (x + w * .8 + lean * .6, mid)
            c.poly([(tx, -h), Rr, (x + w * .55, 0), (x - w * .55, 0), L], ICE, flat=2)
            c.poly([(tx, -h), M, (x + w * .1, 0), (x - w * .55, 0), L], ICE, flat=3, line=False)
            c.poly([(tx, -h), L, M], ICE, flat=4, line=False)
            c.poly([Rr, (x + w * .55, 0), (x + w * .3, 0), M], ICE, flat=1, line=False)
            c.limb([(x - w * .4 + lean * .5, mid * .85), (x - w * .35, mid * .35)], [.7, .5], ICE, flat=4, line=False)
        c.poly([(-26, 0), (-18, -8), (-8, -4), (0, -9), (9, -4), (19, -9), (27, 0), (14, 4), (-14, 4)], ICE, flat=4)
        fr.append(c.image("0a2f6a"))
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
    """Dalles anciennes, mousse et feuilles : texture peinte qui se répète."""
    S = 768; rng = np.random.default_rng(12)
    cells = 9; pts = []
    for j in range(cells):
        for i in range(cells):
            pts.append(((i + .5 + (j % 2) * .5 + rng.uniform(-.27, .27)) * S / cells, (j + .5 + rng.uniform(-.24, .24)) * S / cells))
    pts = np.array(pts) % S
    allp = np.concatenate([pts + (dx * S, dy * S) for dx in (-1, 0, 1) for dy in (-1, 0, 1)])
    ids = np.tile(np.arange(len(pts)), 9)
    from scipy.spatial import cKDTree
    yy, xx = np.mgrid[0:S, 0:S].astype(float)
    wx = (noise(S, S, 60, rng) - .5) * 34; wy = (noise(S, S, 60, rng) - .5) * 34
    d, k = cKDTree(allp).query(np.stack([xx + wx, (yy + wy)], -1), k=2, workers=-1)
    gap = d[..., 1] - d[..., 0]; cid = ids[k[..., 0]]
    big, mid, fine = noise(S, S, 190, rng), noise(S, S, 48, rng), noise(S, S, 7, rng, 2)
    base = np.array(hx("3d4460"), float)
    tint = rng.uniform(-1, 1, (len(pts), 1)) * 9 + rng.uniform(-3, 3, (len(pts), 3))
    col = base + tint[cid] + ((big - .5) * 46 + (mid - .5) * 34 + np.round((fine - .5) * 6) * 2.4)[..., None]
    # biseau : clair en haut à gauche, sombre en bas à droite
    h = np.clip(gap / 13, 0, 1); h = nd.gaussian_filter(h, 1.6, mode="wrap")
    lit = (h - np.roll(h, (3, 2), (0, 1)))
    col += np.clip(lit * 120, -34, 30)[..., None] * np.array([.9, 1, 1.15])
    crack = np.abs(noise(S, S, 110, rng, 4) - .5) < .0035
    col[crack & (gap > 12)] *= .74
    joint = np.clip(1 - gap / 6.5, 0, 1)[..., None]
    col = col * (1 - joint) + np.array(hx("171a2c")) * joint
    # mousse dans les joints et par plaques
    m = noise(S, S, 95, rng, 4) + np.clip(1 - gap / 24, 0, 1) * .20 + (fine - .5) * .16
    for t, c, a in ((.69, "22383a", .6), (.735, "2a4a3f", .7), (.78, "375d46", .75), (.835, "4c7650", .7)):
        q = (m > t)[..., None] * a
        col = col * (1 - q) + np.array(hx(c)) * q
    im = Image.fromarray(col.clip(0, 255).astype(np.uint8)); dr = ImageDraw.Draw(im)
    for _ in range(120):                                   # feuilles de bambou tombées
        x, y = rng.uniform(16, S - 16, 2); a = rng.uniform(0, pi); l = rng.uniform(5, 9)
        c = [hx("7d8a4a"), hx("a08a48"), hx("56733f"), hx("6b5a3a")][rng.integers(4)]
        dx, dy = cos(a) * l, sin(a) * l * .7
        dr.polygon([(x - dx + 1, y - dy + 2), (x + dy * .3 + 1, y - dx * .3 + 2), (x + dx + 1, y + dy + 2), (x - dy * .3 + 1, y + dx * .3 + 2)], fill=hx("1a1d30"))
        dr.polygon([(x - dx, y - dy), (x + dy * .3, y - dx * .3), (x + dx, y + dy), (x - dy * .3, y + dx * .3)], fill=c)
    im.save(f"{A}/decor/ground.png")


def props():
    c = Canvas(96, 176, 48, 168)                          # bouquet de bambous
    rng = np.random.default_rng(3)
    for x, h, l, b in ((-15, 128, -7, -.2), (13, 140, 9, -.17), (-3, 156, 2, -.03), (21, 100, 14, .02), (-22, 92, -13, -.05)):
        n = int(h / 19); prev = (x, 0)
        for i in range(1, n + 1):
            t = i / n; p = (x + l * t * t, -h * t)
            c.limb([prev, (p[0], p[1] + 1)], [3.3 - t, 3.2 - t], BAMBOO, bias=b)
            c.limb([(p[0] - 3 + t, p[1] + 1), (p[0] + 3 - t, p[1] + 1)], [.8, .8], BAMBOO, line=False, flat=4)
            if i > n * .35:
                for s in rng.choice([-1, 1], 3):
                    a = rng.uniform(-.35, .7); L = rng.uniform(13, 21)
                    ex, ey = p[0] + s * cos(a) * L, p[1] + sin(a) * L
                    mx, my = (p[0] + ex) / 2, (p[1] + ey) / 2 - 3
                    c.poly([p, (mx, my - 2.2), (ex, ey), (mx, my + 2.4)], BAMBOO, R=2, bias=b + rng.uniform(-.15, .12))
            prev = p
    for x in range(-28, 29, 5):
        c.poly([(x - 3, 2), (x + rng.uniform(-5, 5), -rng.uniform(6, 13)), (x + 3, 2)], BAMBOO, R=2, bias=-.12)
    c.image().save(f"{A}/decor/bambou.png")
    ST = ramp("171a2c", "2c3248", "464f6a", "69748f", "9aa6bc")
    MOSS = ramp("16302c", "28503c", "417048", "5d8c56", "88b468")
    c = Canvas(64, 112, 20, 104)                          # lampions sur leur potence laquée
    c.poly([(-9, 2), (-7, -5), (7, -5), (9, 2)], ST, R=3)
    c.limb([(0, -4), (0, -88)], [2.2, 2], LACQ)
    c.limb([(-7, -84), (12, -86), (33, -92)], [1.8, 1.8, 1.4], LACQ)
    c.limb([(-3, -96), (0, -88), (0, -80)], [.8, 2.6, 2.6], GOLD)
    c.limb([(1, -66), (18, -84)], [1.2, 1.2], LACQ)
    for x, y, q in ((29, -72, 2.1), (29, -50, 1.7)):
        c.px([(x, y - k) for k in range(9, 20 if q > 2 else 16)], "ffcf55")
        c.ell(x + .5, y, 4.9 * q, 4.3 * q, FLAME, bias=.08)
        for u in (-.55, 0, .55):
            c.limb([(x + .5 + u * 4 * q, y - 3.6 * q), (x + .5 + u * 8 * q, y), (x + .5 + u * 4 * q, y + 3.6 * q)], [.5, .5, .5], FLAME, flat=1, line=False)
        for v in (-4.2 * q, 4.2 * q):
            c.limb([(x - 3, y + v), (x + 4, y + v)], [1.5, 1.5], GOLD)
    for k in range(9): c.px([(28, -39 + k), (30, -39 + k)], "c82a30"); c.px([(29, -39 + k)], "ec5244")
    c.ell(-6, -1, 4, 2.2, MOSS, line=False)
    c.image().save(f"{A}/decor/lanterne.png")
    c = Canvas(56, 40, 28, 34)                            # rocher moussu
    c.curve([(-22, 0), (-19, -13), (-7, -24), (7, -22), (19, -12), (23, 0), (10, 3), (-11, 3)], ST, R=11)
    c.poly([(3, -20), (17, -11), (12, 1), (4, -6)], ST, R=4, bias=-.14, line=False)
    c.curve([(-17, -13), (-7, -24), (6, -23), (2, -17), (-4, -18), (-8, -11), (-13, -13)], MOSS, R=4, line=False)
    c.ell(-14, 0, 7, 3, MOSS, line=False)
    c.image().save(f"{A}/decor/rocher.png")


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
    # pièce, attaque, vie, vitesse
    c = Canvas(16, 16, 8, 8); c.ell(-.5, -.5, 6.3, 6.3, GOLD, bias=.02); c.ell(-.5, -.5, 3.4, 3.4, GOLD, bias=-.12)
    c.rect(-2, -2, 3, 3, "3a1c10"); c.image().save(f"{A}/ui/or.png")
    c = Canvas(24, 24, 12, 12); c.curve([(-5, 9), (-7, 2), (-2, -2), (-2, -10), (3, -4), (5, -6), (7, 3), (4, 9), (0, 10)], FLAME, R=6, bias=.02); c.image().save(f"{A}/ui/up_atk.png")
    # armes : dessin réduit pour tenir en diagonale dans une case
    for k in ("jian", "baton", "guandao"):
        c = Canvas(72, 72, 36, 36); weapon(c, k, {"jian": -9, "baton": 0, "guandao": -8}[k], {"jian": 9, "baton": 0, "guandao": 8}[k], 45)
        im = c.image(); b = im.getbbox(); im = im.crop(b); q = Image.new("RGBA", (48, 48)); im.thumbnail((48, 48), 0)
        q.paste(im, ((48 - im.width) // 2, (48 - im.height) // 2)); q.save(f"{A}/ui/arme_{k}.png")
    c = Canvas(24, 24, 12, 12); c.curve([(0, -5), (5, -9), (10, -5), (8, 2), (0, 9), (-8, 2), (-10, -5), (-5, -9)], RED, R=6, bias=.04); c.rect(-6, -5, 2, 2, "ffffff"); c.image().save(f"{A}/ui/up_vie.png")
    c = Canvas(24, 24, 12, 12)
    W = ramp("1c4a4c", "2f8a80", "58c4a4", "a8f0cc", "ffffff")
    for k, (y, l) in enumerate(((-6, 8), (0, 10), (6, 6))):
        c.limb([(-10, y + 1), (l - 4, y), (l, y - 2.5), (l - 1, y - 4.5)], [.8, 1.8, 1.6, .9], W)
    c.image().save(f"{A}/ui/up_vit.png")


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
    weapon(c, "jian", -10, 12, 45)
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
    CY = ("1450c8", "28a0ff", "8ce8ff", "ffffff")
    slash(CY, "slash"); slash(("a8501c", "f0982c", "ffe070", "ffffff"), "slash_or"); slash(("a01848", "f03c6c", "ff9cb0", "ffffff"), "slash_foe")
    burst(("6a1420", "d8401c", "ff9428", "ffdc58", "ffffff"), "burst_feu")
    burst(("123c94", "2090e8", "60d4ff", "c0f8ff", "ffffff"), "burst_eau", seed=5)
    burst(("34105c", "8024c0", "d84cf0", "ffa8ff", "ffffff"), "burst_ombre", seed=9)
    burst(("2a2a40", "4a4c68", "787c98", "a8acc0", "d0d4e0"), "smoke", S=64, seed=13)
    meteor(); crystals(); glyphs(); glow(); circle(); talisman()
    ground(); props()
    ink("ink_bar", 256, 56, 2); ink("ink_small", 128, 32, 7, .6)
    frames(); icons(); app_icon()

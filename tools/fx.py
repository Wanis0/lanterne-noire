"""Idéogrammes, halo, cercle rituel, talisman, icône de l'application. Usage : python3 tools/fx.py"""
import os
from math import sin, cos, pi, radians
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from scipy import ndimage as nd
from pix import *

GOLD = ramp("2a160c", "6e401a", "a86a24", "e0a83c", "ffe08a")
FLAME = ramp("2c0c0c", "8c2418", "cc4824", "f08c34", "ffdc80")
RED = ramp("240810", "5c1420", "8c2028", "c0392f", "e2653f")
PAPER = ramp("3a2010", "9a7030", "c89c48", "ecd07c", "fff0b8")


A = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art", "lisse")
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


def han(ch, S, size):
    im = Image.new("L", (S, S), 0)
    ImageDraw.Draw(im).text((S / 2, S / 2), ch, font=ImageFont.truetype(FONT, size), fill=255, anchor="mm")
    return im


FONT = os.environ.get("BRUSH_FONT", os.path.join(os.path.dirname(os.path.abspath(__file__)), "MaShanZheng-Regular.ttf"))
GLYPHS = {"feu": "火", "eau": "水", "foudre": "雷", "ombre": "冥", "lune": "月", "lames": "劍", "bois": "木"}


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
    im.resize((1024, 1024), 0).save(f"{A}/../../assets/icon.png")
    im.resize((256, 256), 0).save(f"{A}/../../assets/icon.ico", sizes=[(256, 256), (128, 128), (64, 64), (48, 48), (32, 32), (16, 16)])


if __name__ == "__main__":
    glyphs(); glow(); circle(); talisman(); app_icon()

"""Effets lumineux des techniques et leurs icônes. Usage : python3 tools/peinture.py [effets|icones]"""
import os, sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

A = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art", "lisse")
hx = lambda s: np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], float)


def bruit(n, cell, rng, oct=4, k=.5):
    out = np.zeros((n, n)); amp = 1; tot = 0
    for _ in range(oct):
        g = max(1, round(n / cell)); t = rng.random((g, g)); c = np.arange(n) / n * g
        out += amp * nd.map_coordinates(t, np.meshgrid(c, c, indexing="ij"), order=3, mode="grid-wrap"); tot += amp; amp *= k; cell = max(2, cell / 2)
    return out / tot


def seuil(v, a, b): t = np.clip((v - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def mix(a, b, t): return a * (1 - t[..., None]) + b * t[..., None]


# ------------------------------------------------------------------ effets
FEU = [(0, "a01804", 0), (.10, "e03008", .30), (.26, "ff5a10", .72), (.42, "ff9a1c", .95), (.58, "ffd83c", 1), (.80, "fff6a8", 1), (1, "ffffff", 1)]
OR = [(0, "a04a04", 0), (.10, "e87a10", .28), (.26, "ffa51e", .75), (.45, "ffd23c", .97), (.70, "fff09a", 1), (1, "ffffff", 1)]
EAU = [(0, "0a3aa0", 0), (.10, "1460e0", .30), (.26, "1f8cff", .74), (.45, "46c8ff", .96), (.70, "b4f2ff", 1), (1, "ffffff", 1)]
OMBRE = [(0, "4a0a90", 0), (.10, "7a18d8", .30), (.26, "b02cff", .74), (.45, "e064ff", .96), (.70, "ffc0ff", 1), (1, "ffffff", 1)]
SANG = [(0, "600010", 0), (.10, "a00c1c", .34), (.26, "d82030", .78), (.50, "ff6858", .95), (.80, "ffd0b8", 1), (1, "ffffff", 1)]
VENT = [(0, "204a90", 0), (.10, "3c7cd0", .24), (.26, "78b8f4", .7), (.45, "c4e6ff", .95), (.70, "ffffff", 1), (1, "ffffff", 1)]


def rampe(v, r):
    v = np.clip(v, 0, 1); x = [s[0] for s in r]; o = np.zeros(v.shape + (4,))
    for i in range(3): o[..., i] = np.interp(v, x, [hx(s[1])[i] for s in r])
    o[..., 3] = np.interp(v, x, [s[2] * 255 for s in r]); return o.astype(np.uint8)


def halo(v, s, k): return np.maximum(v, nd.gaussian_filter(v, s) * k)
def planche(fr, nom): Image.fromarray(np.concatenate(fr, 1), "RGBA").save(f"{A}/fx/{nom}.png")


def eclat(nom, r, S=224, n=8, seed=1, haut=.0):
    yy, xx = (np.mgrid[0:S, 0:S] - S / 2 + .5) / (S / 2); rng = np.random.default_rng(seed); th = np.arctan2(yy, xx); fr = []
    nz = bruit(S, 62, rng, 4, .55); n2 = bruit(S, 26, rng, 3); lob = sum(np.cos(th * k + rng.random() * 6) * .5 / k for k in (3, 5, 8))
    for i in range(n):
        u = i / (n - 1); R = .22 + .62 * (1 - (1 - u) ** 2.6); y2 = yy + haut * u; q = np.hypot(xx, y2)
        dec = np.roll(nz, int(-u * 40 * (1 if haut else .3)), 0)
        v = 1.25 - q / (R * (1 + .20 * lob)) + (dec - .5) * 1.5 * (.3 + u) - np.maximum(0, u - .22) * 1.5 * np.clip(1.2 - q / R, 0, 1) - np.maximum(0, u - .45) * (1.0 + 1.6 * n2)
        v = np.clip(v, 0, 1); fr.append(rampe(halo(nd.gaussian_filter(np.where(v > .05, .22 + .78 * v, 0), .8), 7, .8) * (1 - .25 * u), r))
    planche(fr, nom)


def meteore(nom, r, S=(256, 120), n=4):
    H, W = S; yy, xx = np.mgrid[0:H, 0:W].astype(float); cx, cy = W / 2, H - 46; rng = np.random.default_rng(3); fr = []
    nz = bruit(256, 40, rng, 4)[:, :W]
    for i in range(n):
        t = np.clip((cy - yy) / (cy - 6), 0, 1); w = 30 * (1 - t) ** .75 * (1 + .35 * np.sin(yy * .06 + i * 1.6) * t); nn = np.roll(nz, -i * 32, 0)
        x = cx + 9 * t * np.sin(yy * .045 + i * 1.57); v = np.where(yy <= cy, 1 - abs(xx - x) / np.maximum(w, .5), 0); v = np.clip(v, 0, 1) * (1 - t * .55) - np.maximum(0, nn - .45) * t * 2.4
        b = np.clip(1.15 - np.hypot(xx - cx, yy - cy) / 34, 0, 1); v = np.clip(np.maximum(v, b), 0, 1); fr.append(rampe(halo(nd.gaussian_filter(v, .8), 7, .85), r))
    planche(fr, nom)


def cristal():
    from PIL import ImageDraw
    fr = []
    for k in range(3):
        S = 4; W, H = 152, 200; im = Image.new("RGBA", (W * S, H * S)); d = ImageDraw.Draw(im); rng = np.random.default_rng(k + 2)
        for (x, h, w, t) in sorted([(76, 172, 25, rng.uniform(-6, 6)), (46, 104, 17, -22), (108, 116, 18, 20), (62, 66, 13, -10), (96, 58, 12, 9)], key=lambda q: -q[1]):
            h *= rng.uniform(.85, 1.08); y = 192; P = lambda *l: [(a * S, b * S) for a, b in l]; tx = x + t; m = x + t * .55 + w * .15
            d.polygon(P((x - w, y), (tx - w * .85, y - h * .74), (tx, y - h), (m, y - h * .66), (x + w * .1, y)), fill=(66, 168, 246, 235))
            d.polygon(P((x + w * .1, y), (m, y - h * .66), (tx, y - h), (tx + w * .85, y - h * .72), (x + w, y)), fill=(176, 238, 255, 245))
            d.polygon(P((m, y - h * .66), (tx, y - h), (tx + w * .85, y - h * .72)), fill=(240, 254, 255, 255)); d.polygon(P((x - w, y), (tx - w * .85, y - h * .74), (tx - w * .5, y - h * .7), (x - w * .55, y)), fill=(30, 96, 206, 235))
            d.line(P((x + w * .1, y), (m, y - h * .66), (tx, y - h)), fill=(255, 255, 255, 230), width=S)
        a = np.asarray(im.resize((W, H), Image.LANCZOS)).astype(float); g = nd.gaussian_filter(a[..., 3], 5) * .55
        o = np.zeros_like(a); al = a[..., 3:] / 255; o[..., :3] = a[..., :3] * al + np.array([40, 130, 255]) * (1 - al); o[..., 3] = np.maximum(a[..., 3], g); fr.append(o.astype(np.uint8))
    planche(fr, "crystal")


def divers():
    S = 192; yy, xx = (np.mgrid[0:S, 0:S] - S / 2 + .5) / (S / 2); rng = np.random.default_rng(9); fr = []; nz = bruit(S, 48, rng, 4)
    for i in range(7):                                                        # fumée douce
        u = i / 6; v = 1 - np.hypot(xx, yy + u * .2) / (.5 + .45 * u) + (nz - .5) * 1.3 - u * .55; a = seuil(v, .0, .4) * (1 - u) * 210
        fr.append(np.dstack([np.full((S, S), 58), np.full((S, S), 50), np.full((S, S), 64), a]).astype(np.uint8))
    planche(fr, "smoke")
    # croissant géant : une seule image, trois fils de lumière
    W, H = 640, 640; yy, xx = (np.mgrid[0:H, 0:W] - 320 + .5) / 320; R = np.hypot(xx, yy); a = np.degrees(np.arctan2(yy, xx)); t = np.clip((a + 100) / 200, 0, 1); w = np.sin(t * np.pi) ** 1.1; rng = np.random.default_rng(2)
    fil = np.interp(R.ravel(), np.linspace(0, 1.5, 200), rng.random(200)).reshape(H, W); d = (.93 - R) / np.maximum(w * .42, .003); v = np.where((d > 0) & (d < 1), (1 - d) ** 1.5 * .75 + .22 * (fil > .72) * (1 - d), 0) * (w > .02)
    for r0, l in ((.925, .008), (.86, .004), (.80, .003)): v = np.maximum(v, np.clip(1 - abs(R - r0 + (1 - w) * .0) / l, 0, 1) * np.clip(w * 2.4 - .5, 0, 1))
    Image.fromarray(rampe(halo(nd.gaussian_filter(v, .8), 9, 1.0), OR), "RGBA").save(f"{A}/fx/arc.png")
    # lame de lumière
    H, W = 40, 220; yy, xx = np.mgrid[0:H, 0:W].astype(float); u = xx / W; w = 6.5 * np.clip((1 - u) * 7, 0, 1) * np.clip(u * 3, 0, 1) ** .6; v = np.clip(1 - abs(yy - 19.5) / np.maximum(w, .3), 0, 1) * np.clip(u * 1.8, 0, 1); garde = np.clip(1 - np.maximum(abs(xx - 52) / 3.5, abs(yy - 19.5) / 13), 0, 1); v = np.maximum(v * (u > .22), np.maximum(garde * 3, (abs(yy - 19.5) < 2.2) * (xx > 26) * (xx < 52) * .8)); v = np.clip(v, 0, 1)
    Image.fromarray(rampe(halo(nd.gaussian_filter(v, .7), 5, .9), EAU), "RGBA").save(f"{A}/fx/lame.png")


def effets():
    eclat("burst_feu", FEU, seed=1, haut=.25); eclat("burst_eau", EAU, seed=2); eclat("burst_ombre", OMBRE, seed=5); meteore("meteor", FEU); cristal(); divers()


# ------------------------------------------------------------------ icônes des techniques (scènes miniatures)
def icones():
    F = lambda n, k, N: Image.open(f"{A}/fx/{n}.png").crop((Image.open(f"{A}/fx/{n}.png").width // N * k, 0, Image.open(f"{A}/fx/{n}.png").width // N * (k + 1), 9999 if 0 else Image.open(f"{A}/fx/{n}.png").height))
    S = 144
    def fond(c1, c2):
        yy, xx = (np.mgrid[0:S, 0:S] - S / 2) / (S / 2); v = np.clip(1.1 - np.hypot(xx, yy), 0, 1)[..., None]; v = v * (.75 + .5 * bruit(S, 40, np.random.default_rng(3), 3)[..., None])
        return Image.fromarray(np.dstack([hx(c1) * (1 - v) + hx(c2) * v, np.full((S, S), 255)]).clip(0, 255).astype(np.uint8), "RGBA")
    def pose(b, im, s, x, y, r=0): im = im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS).rotate(r, expand=True, resample=Image.BICUBIC); t = Image.new("RGBA", b.size); t.paste(im, (int(x - im.width / 2), int(y - im.height / 2))); b.alpha_composite(t)
    b = fond("1c0608", "7a1c08"); pose(b, F("meteor", 0, 4), .62, 84, 58, -28); pose(b, F("meteor", 1, 4), .34, 40, 48, -28); pose(b, F("burst_feu", 2, 8), .34, 60, 112); b.save(f"{A}/ui/spell_feu.png")
    b = fond("120c02", "7a5208"); pose(b, F("burst_feu", 1, 8), .28, 70, 116)
    from PIL import ImageDraw, ImageFilter
    for w, c in ((22, (255, 150, 20, 130)), (12, (255, 214, 60, 255)), (5, (255, 255, 235, 255))):
        l = Image.new("RGBA", b.size); ImageDraw.Draw(l).line([(92, 4), (62, 50), (88, 58), (52, 96), (74, 102), (58, 134)], fill=c, width=w, joint="curve"); b.alpha_composite(l.filter(ImageFilter.GaussianBlur(w / 6)))
    b.save(f"{A}/ui/spell_foudre.png")
    b = fond("04101e", "0e5488"); pose(b, F("crystal", 0, 3), .72, 72, 76); b.save(f"{A}/ui/spell_eau.png")
    b = fond("10041c", "4a1272"); c = Image.open(f"{A}/fx/circle.png").convert("RGBA").resize((132, 132), Image.LANCZOS); a = np.asarray(c).copy(); a[..., :3] = (232, 110, 255); pose(b, Image.fromarray(a, "RGBA"), 1, 72, 72); pose(b, Image.open(f"{A}/fx/talisman.png").resize((52, 88) if 0 else (Image.open(f"{A}/fx/talisman.png").width * 3, Image.open(f"{A}/fx/talisman.png").height * 3), 0), 1, 72, 72); b.save(f"{A}/ui/spell_ombre.png")
    b = fond("140a02", "804a0c"); pose(b, Image.open(f"{A}/fx/arc.png"), .30, 50, 72, -30); pose(b, Image.open(f"{A}/fx/arc.png"), .19, 44, 84, -30); b.save(f"{A}/ui/spell_lune.png")
    b = fond("040a1c", "123a80"); [pose(b, Image.open(f"{A}/fx/lame.png"), s, x, y, 58 + g) for s, x, y, g in ((.55, 40, 66, 0), (.55, 104, 66, 0), (.72, 72, 74, 0))]; b.save(f"{A}/ui/spell_lames.png")


if __name__ == "__main__":
    for f in sys.argv[1:] or ("effets", "icones"): globals()[f]()

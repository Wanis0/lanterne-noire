"""Effets et paysages en pixels, à la taille où le jeu les affiche (1 pixel = 1 unité).

1. planches rendues par pixelfx (licence MIT, voir LICENCES.md), coupées à l'essentiel, sans halo ;
2. dessins de ce jeu (art/lisse) réduits en palette courte, transparences tramées ;
3. cercles rituels, étincelles et rayons tracés point par point.
Usage : PIXELFX=/chemin/du/clone python3 tools/effets.py
"""
import glob, json, os, subprocess, sys, tempfile
import numpy as np
from PIL import Image

SRC, OUT = "art/lisse/", "assets/"
B4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16 + 1 / 32
hx = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
OR = ["#5c3008", "#9a5a0e", "#d48e18", "#f5b92c", "#ffde5e", "#fff4bc", "#ffffff"]

# nom : (effet, images gardées à 24 images par seconde, options)
PLANCHES = {
    "burst_feu": ("explosions/small-explosion", range(0, 22, 2), {}),
    "burst_eau": ("ice/snowflake-burst", range(3, 23, 2), {}),
    "burst_ombre": ("shadow/dark-explosion", range(8, 34, 2), {}),
    "impact": ("impacts/hit-spark", range(0, 8), {}),
    "critique": ("impacts/crit-hit", range(0, 14), {}),
    "griffes": ("melee/claw-swipe", range(1, 14), {}),
    "smoke": ("spawn/poof", range(1, 25, 2), {}),
    "foudre_sol": ("lightning/zap-hit", range(9, 20), {"palette": ["#2a1405", "#8a4a0e", "#d48e18", "#ffc83c", "#ffe88a", "#ffffff"]}),
    "colonne": ("ui/level-up", range(8, 40, 2), {"text": " ", "title": " "}),
    "boule": ("fire/fireball", range(0, 28, 4), {}),
}


def pixelfx():
    racine = os.environ["PIXELFX"]; tmp = tempfile.mkdtemp()
    P = [subprocess.Popen(["node", "tools/render.mjs", e, "--sheet", "--no-actor", "--fps", "24", "--out", f"{tmp}/{n}", "--opts", json.dumps(o)], cwd=racine, stdout=subprocess.DEVNULL) for n, (e, _, o) in PLANCHES.items()]
    assert not any(p.wait() for p in P)
    for n, (e, fr, _) in PLANCHES.items():
        b = f"{tmp}/{n}/{e}/{e.split('/')[1]}"; m = json.load(open(b + ".json"))["meta"]["pixelfx"]; s = np.asarray(Image.open(b + ".png").convert("RGBA")).copy()
        (w, h), c, (px, py) = m["frameSize"], m["columns"], m["pivot"]
        F = [s[i // c * h:i // c * h + h, i % c * w:i % c * w + w].copy() for i in fr if i < m["frames"]]
        for f in F:                                                               # les halos sont refaits par le jeu
            f[f[..., 3] < 150] = 0; f[f[..., 3] > 0, 3] = 255
        u = np.max([f[..., 3] for f in F], 0) > 0; ys, xs = np.nonzero(u); rx = int(max(px - xs.min(), xs.max() + 1 - px)); ry = int(max(py - ys.min(), ys.max() + 1 - py))
        F = [np.pad(f, ((ry, ry), (rx, rx), (0, 0)))[int(py):int(py) + 2 * ry, int(px):int(px) + 2 * rx] for f in F]
        Image.fromarray(np.concatenate(F, 1)).save(f"{OUT}fx/{n}.png"); print(n, len(F), F[0].shape[1::-1])


def grain(im, w, h, n=10, bas=.12, haut=.75, sat=1.15):
    """Réduit à w x h ; la transparence devient une trame de points pleins."""
    a = np.asarray(im.convert("RGBA")).astype(float); al = a[..., 3:] / 255
    r = lambda b: np.asarray(Image.fromarray(b.clip(0, 255).astype(np.uint8)).resize((w, h), Image.BOX)).astype(float)
    A = r(a[..., 3]); rgb = r(a[..., :3] * al) * 255 / np.maximum(A, 1)[..., None]; g = rgb.mean(-1, keepdims=True); rgb = (g + (rgb - g) * sat).clip(0, 255)
    t = bas + (haut - bas) * np.tile(B4, (h // 4 + 1, w // 4 + 1))[:h, :w]; m = A / 255 > t; rgb[~m] = rgb[m].mean(0) if m.any() else 0
    q = np.asarray(Image.fromarray(rgb.astype(np.uint8)).quantize(n, Image.MEDIANCUT, kmeans=3, dither=0).convert("RGB"))
    return np.dstack([q, m * 255]).astype(np.uint8)


def planche(nom, k, n, col, sortie=None, rot=0, **o):
    """Planche de n images, réduite image par image du facteur k."""
    im = Image.open(f"{SRC}fx/{nom}.png").convert("RGBA"); W = im.width // n; F = []
    lig = o.pop("lignes", 1); H = im.height // lig
    for l in range(lig):
        L = []
        for i in range(n):
            f = im.crop((i * W, l * H, i * W + W, l * H + H))
            if rot: f = f.rotate(rot, expand=True, resample=Image.BICUBIC)
            L.append(f)
        F.append(L)
    w, h = round(F[0][0].width * k), round(F[0][0].height * k); tout = Image.new("RGBA", (F[0][0].width * n, F[0][0].height * lig))
    for l, L in enumerate(F):
        for i, f in enumerate(L): tout.paste(f, (i * f.width, l * f.height))
    Image.fromarray(grain(tout, w * n, h * lig, col, **o)).save(f"{OUT}fx/{sortie or nom}.png"); print(sortie or nom, n, (w, h))


def cristaux():
    """Contour bleu nuit, arêtes blanches et givre au pied."""
    from scipy import ndimage as nd
    a = np.asarray(Image.open(OUT + "fx/crystal.png")).copy(); m = a[..., 3] > 0; H, W = m.shape; rng = np.random.default_rng(4); w = W // 3
    haut = m & ~np.roll(m, 1, 0); a[haut, :3] = 255; g = m & ~np.roll(m, 1, 1); a[g, :3] = hx("d8f4ff")
    d = m & ~np.roll(m, -1, 1); a[d, :3] = hx("1c5cb4"); o = nd.binary_dilation(m) & ~m; a[o] = (*hx("0b1f4a"), 255)
    for i in range(3):
        c = m[:, i * w:(i + 1) * w]; ys, xs = np.nonzero(c); b = ys.max()
        for x in range(xs.min() - 3, xs.max() + 4):
            k = int(rng.integers(1, 6)); u = i * w + x
            if i * w <= u < (i + 1) * w: a[b - k + 2:b + 2, u] = (*hx("f4fcff"), 255); a[b + 1, u, :3] = hx("9cc8ea")
    Image.fromarray(a).save(OUT + "fx/crystal.png")


def dessins():
    for k in ("jian", "baton", "guandao"): planche("coup_" + k, .62, 6, 10, lignes=2)
    planche("arc", .52, 1, 9); planche("lame", .5, 1, 8, rot=-np.degrees(1.95)); planche("crystal", .54, 3, 12, bas=.5, haut=.5); cristaux(); planche("talisman", 1, 1, 8)
    for k in ("eau", "feu", "foudre", "ombre", "lune", "lames"): planche("glyph_" + k, .42, 1, 2, bas=.45, haut=.45)
    # brins, étincelle, cible, rayons
    F = ["......|...##.|..##..|.##...|.#....|......", "......|.#....|.##...|..##..|...#..|......", "......|......|.####.|..##..|......|......", "......|..#...|..##..|..##..|...#..|......"]
    a = np.concatenate([np.array([[c == "#" for c in r] for r in f.split("|")]) for f in F], 1); Image.fromarray(np.dstack([np.full((*a.shape, 3), 255), a * 255]).astype(np.uint8)).save(OUT + "fx/touffe.png")
    fr = []
    for r in (2, 5, 9, 7, 4, 2, 1):
        o = np.zeros((21, 21, 4), np.uint8); c = 10; o[c, c - r:c + r + 1] = 255; o[c - r:c + r + 1, c] = 255; e = r // 3; o[c - e:c + e + 1, c - e:c + e + 1] = 255
        for i in range(1, r // 2 + 1): o[c + i, [c - i, c + i]] = 255; o[c - i, [c - i, c + i]] = 255
        fr.append(o)
    Image.fromarray(np.concatenate(fr, 1)).save(OUT + "fx/spark.png")
    n = 192; yy, xx = np.mgrid[0:n, 0:n] - (n - 1) / 2; R = np.hypot(xx, yy); A = np.arctan2(yy, xx); s = np.sin(A * 9 + .4) + .35 * np.sin(A * 21); v = np.clip(1 - R / 96, 0, 1); m = (s > .25) & (v * 1.5 > np.tile(B4, (n // 4, n // 4))); o = np.zeros((n, n, 4), np.uint8); o[m] = (*hx("f5b92c"), 150); o[m & (R < 62)] = (*hx("ffde5e"), 170); o[m & (R < 40)] = (*hx("fff4bc"), 200)
    Image.fromarray(o).save(OUT + "fx/rayons.png")


def cercles():
    from PIL import ImageDraw
    for nom, d in (("circle", 176), ("circle_p", 96), ("circle_m", 124), ("circle_g", 240)):
        im = Image.new("L", (d, d)); D = ImageDraw.Draw(im); c = (d - 1) / 2; P = lambda r, a: (c + r * np.cos(a), c + r * np.sin(a))
        rond = lambda r, w=1: D.ellipse((c - r, c - r, c + r, c + r), outline=255, width=w)
        r = d / 2 - 1; rond(r, 2); rond(r - 5); q = r * .74; rond(q); rond(q - 3 if d > 100 else q); rond(r * .3)
        N = max(24, int(r / 12) * 8)
        for i in range(N): D.line([P(r - 5, i * 2 * np.pi / N), P(r - (9 if i % 4 else 12), i * 2 * np.pi / N)], fill=255)
        for o in (0, np.pi / 4): D.line([P(q, o + i * np.pi / 2) for i in range(5)], fill=255)
        for i in range(8):
            x, y = P((r - 5 + q) / 2, i * np.pi / 4 + np.pi / 8); k = max(2, d // 45); D.polygon([(x - k, y), (x, y - k), (x + k, y), (x, y + k)], outline=255)
        a = np.asarray(im); Image.fromarray(np.dstack([np.full((d, d, 3), 255), (a > 0) * 255]).astype(np.uint8)).save(f"{OUT}fx/{nom}.png")
    n = 45; yy, xx = np.mgrid[0:n, 0:n] - n // 2; R = np.hypot(xx, yy * 1.5); m = (R < 22) & (R > 19) & (np.abs(np.abs(xx) - np.abs(yy * 1.5)) > 5) | (np.abs(xx) + np.abs(yy) < 3); Image.fromarray(np.dstack([np.full((n, n, 3), 255), m * 255]).astype(np.uint8)).save(OUT + "fx/cible.png")


def paysages():
    for f in sorted(glob.glob(SRC + "decor/*.png")):
        n = os.path.basename(f); im = Image.open(f); sol = n.startswith("sol"); w, h = (640, 640) if sol else (640, 262)
        o = grain(im, w, h, 18 if sol else 28, bas=.45, haut=.55, sat=1.05); Image.fromarray(o[..., :3] if sol else o).save(OUT + "decor/" + n)


if __name__ == "__main__":
    for f in sys.argv[1:] or ("pixelfx", "dessins", "cercles", "paysages"): globals()[f]()

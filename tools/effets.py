"""Effets et paysages en pixels, en gros pixels (1 pixel dessiné = 2 unités de jeu).

1. planches rendues par pixelfx (licence MIT, voir LICENCES.md), coupées au plus juste, sans halo ;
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

GLACE = {"palette": ["#151a3d", "#212f6b", "#2c58aa", "#3a8bd8", "#62c8f4", "#a6ecff", "#dcfbff", "#ffffff"]}
VOLT = {"palette": ["#2a1405", "#8a4a0e", "#d48e18", "#ffc83c", "#ffe88a", "#ffffff"]}
FEU = ["#5c1414", "#a3241a", "#e0481c", "#ff8a2a", "#ffc23d", "#fff0a0", "#ffffff"]

# nom : (effet, images gardées à 30 images par seconde, options). Un pixel dessiné vaut deux unités de jeu.
PLANCHES = {
    # glace
    "nova": ("ice/frost-nova", range(9, 84, 2), {**GLACE, "reach": 76}),
    "pics": ("ice/ice-spikes", range(1, 66, 2), {**GLACE, "reach": 118, "height": 50}),
    "bloc": ("ice/ice-shatter", (0, *range(13, 52, 2)), GLACE),
    "flocons": ("ice/snowflake-burst", range(4, 34, 2), {}),
    # feu, foudre, ombre
    "meteore": ("fire/meteor", range(8, 44, 2), {}),
    "burst_feu": ("explosions/small-explosion", range(0, 24, 2), {}),
    "eclair": ("lightning/lightning-strike", range(18, 58, 2), VOLT),
    "sceau": ("arcane/rune-circle", range(0, 120, 5), {}),
    "trou": ("shadow/black-hole", range(0, 120, 5), {}),
    "burst_ombre": ("shadow/dark-explosion", range(10, 44, 2), {}),
    # armes et chocs
    "coup_jian": ("melee/sword-slash", range(1, 15), {}),
    "coup_baton": ("melee/spin-slash", range(1, 17), {"palette": FEU}),
    "tour": ("melee/spin-slash", range(1, 17), {}),
    "coup_guandao": ("melee/heavy-cleave", range(9, 24), {}),
    "impact": ("impacts/hit-spark", range(0, 10), {}),
    "critique": ("impacts/crit-hit", range(0, 15), {}),
    "griffes": ("melee/claw-swipe", range(1, 16), {}),
    "smoke": ("spawn/poof", range(2, 34, 2), {}),
    "colonne": ("ui/level-up", range(8, 48, 2), {"text": " ", "title": " "}),
}


def pixelfx():
    """Coupe chaque planche au plus juste, sans halo, et note le point d'appui dans scripts/planches.gd."""
    racine = os.environ["PIXELFX"]; tmp = tempfile.mkdtemp(); T = {}
    P = [subprocess.Popen(["node", "tools/render.mjs", e, "--sheet", "--no-actor", "--fps", "30", "--out", f"{tmp}/{n}", "--opts", json.dumps(o)], cwd=racine, stdout=subprocess.DEVNULL) for n, (e, _, o) in PLANCHES.items()]
    assert not any(p.wait() for p in P)
    for n, (e, fr, _) in PLANCHES.items():
        b = f"{tmp}/{n}/{e}/{e.split('/')[1]}"; m = json.load(open(b + ".json"))["meta"]["pixelfx"]; s = np.asarray(Image.open(b + ".png").convert("RGBA")).copy()
        (w, h), c, (px, py) = m["frameSize"], m["columns"], m["pivot"]; B = np.tile(B4, (h // 4 + 1, w // 4 + 1))[:h, :w] * 60
        F = [s[i // c * h:i // c * h + h, i % c * w:i % c * w + w].copy() for i in fr if i < m["frames"]]
        for f in F:
            if n == "eclair": f[(f[..., 3] < 200) & (f[..., :3].max(-1) < 60)] = 0      # sans le voile noir
            v = f[..., 3] > 110 + B; f[~v] = 0; f[v, 3] = 255           # transparences tramées, les lueurs sont refaites par le jeu
        u = np.max([f[..., 3] for f in F], 0) > 0; ys, xs = np.nonzero(u); x0, y0, x1, y1 = xs.min(), ys.min(), xs.max() + 1, ys.max() + 1
        L, H = x1 - x0, y1 - y0; C = min(len(F), max(1, 2048 // L)); R = -(-len(F) // C); o = np.zeros((R * H, C * L, 4), np.uint8)
        for i, f in enumerate(F): o[i // C * H:i // C * H + H, i % C * L:i % C * L + L] = f[y0:y1, x0:x1]
        Image.fromarray(o).save(f"{OUT}fx/{n}.png"); T[n] = (len(F), C, R, int(px - x0), int(py - y0)); print(n, len(F), (L, H))
    open("scripts/planches.gd", "w").write("class_name Planches\n## Écrit par tools/effets.py : images, colonnes, rangées, point d'appui dans une image.\n\nconst T := {\n" + "".join(f'\t"{n}": {{"n": {a}, "c": {b}, "r": {c}, "o": Vector2({x}, {y})}},\n' for n, (a, b, c, x, y) in T.items()) + "}\n")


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


def dessins():
    planche("arc", .26, 1, 9); planche("lame", .27, 1, 8, rot=-np.degrees(1.95)); planche("talisman", .5, 1, 8)
    for k in ("eau", "feu", "foudre", "ombre", "lune", "lames"): planche("glyph_" + k, .24, 1, 2, bas=.45, haut=.45)
    # brins, étincelle, pièce, lueur, rayons
    F = ["..#|.#.|#..", "#..|.#.|.#.", "...|##.|..#", ".#.|.#.|..#"]
    a = np.concatenate([np.array([[c == "#" for c in r] for r in f.split("|")]) for f in F], 1); Image.fromarray(np.dstack([np.full((*a.shape, 3), 255), a * 255]).astype(np.uint8)).save(OUT + "fx/touffe.png")
    fr = []
    for r in (1, 3, 5, 4, 2, 1, 0):
        o = np.zeros((11, 11, 4), np.uint8); c = 5; o[c, c - r:c + r + 1] = 255; o[c - r:c + r + 1, c] = 255; e = r // 3; o[c - e:c + e + 1, c - e:c + e + 1] = 255; fr.append(o)
    Image.fromarray(np.concatenate(fr, 1)).save(OUT + "fx/spark.png")
    P = {".": None, "k": "3a1a08", "o": "f5b92c", "l": "fff0a0", "b": "b8740e"}; F = ["..kkk..|.kllok.|klokook|klkkkok|kookobk|.kobbk.|..kkk.."]
    o = np.array([[(*hx(P[c]), 255) if P[c] else (0, 0, 0, 0) for c in r] for r in F[0].split("|")], np.uint8); Image.fromarray(o).save(OUT + "fx/piece.png")
    yy, xx = np.mgrid[0:64, 0:64] - 31.5; v = np.clip(1 - np.hypot(xx, yy) / 32, 0, 1) ** 1.6; Image.fromarray(np.dstack([np.full((64, 64, 3), 255), v * 255]).astype(np.uint8)).save(OUT + "fx/glow.png")
    n = 192; yy, xx = np.mgrid[0:n, 0:n] - (n - 1) / 2; R = np.hypot(xx, yy); A = np.arctan2(yy, xx); s = np.sin(A * 9 + .4) + .35 * np.sin(A * 21); v = np.clip(1 - R / 96, 0, 1); m = (s > .25) & (v * 1.5 > np.tile(B4, (n // 4, n // 4))); o = np.zeros((n, n, 4), np.uint8); o[m] = (*hx("f5b92c"), 150); o[m & (R < 62)] = (*hx("ffde5e"), 170); o[m & (R < 40)] = (*hx("fff4bc"), 200)
    Image.fromarray(o).save(OUT + "fx/rayons.png")


def cercles():
    from PIL import ImageDraw
    for nom, d in (("circle", 80), ("circle_p", 48)):
        im = Image.new("L", (d, d)); D = ImageDraw.Draw(im); c = (d - 1) / 2; P = lambda r, a: (c + r * np.cos(a), c + r * np.sin(a))
        rond = lambda r, w=1: D.ellipse((c - r, c - r, c + r, c + r), outline=255, width=w)
        r = d / 2 - 1; rond(r); rond(r - 4); q = r * .74; rond(q); rond(r * .3)
        N = 24
        for i in range(N): D.line([P(r - 4, i * 2 * np.pi / N), P(r - (5 if i % 4 else 7), i * 2 * np.pi / N)], fill=255)
        for o in (0, np.pi / 4): D.line([P(q, o + i * np.pi / 2) for i in range(5)], fill=255)
        for i in range(8):
            x, y = P((r - 5 + q) / 2, i * np.pi / 4 + np.pi / 8); k = max(2, d // 45); D.polygon([(x - k, y), (x, y - k), (x + k, y), (x, y + k)], outline=255)
        a = np.asarray(im); Image.fromarray(np.dstack([np.full((d, d, 3), 255), (a > 0) * 255]).astype(np.uint8)).save(f"{OUT}fx/{nom}.png")


def paysages():
    for f in sorted(glob.glob(SRC + "decor/*.png")):
        n = os.path.basename(f); im = Image.open(f); sol = n.startswith("sol"); w, h = (320, 320) if sol else (320, 131)
        o = grain(im, w, h, 16 if sol else 24, bas=.45, haut=.55, sat=1.05); Image.fromarray(o[..., :3] if sol else o).save(OUT + "decor/" + n)


if __name__ == "__main__":
    for f in sys.argv[1:] or ("pixelfx", "dessins", "cercles", "paysages"): globals()[f]()

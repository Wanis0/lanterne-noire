"""Paysages du jeu : sols et horizons à un pixel par unité, éléments posés sur le terrain, nuages.
Usage : python3 tools/paysages.py [sols] [horizons] [elements] [nuages] [grains]
        python3 tools/paysages.py --element NOM IMAGE   image agrandie 8 fois sur fond uni -> art/generes/decor_NOM.png
        python3 tools/paysages.py --horizon NOM IMAGE   vue de 1280 sur 528 -> art/generes/vue_NOM.png, qui se répète"""
import glob, os, sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import chibi as c, generation as g
from decor import bruit

ICI = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); LISSE = os.path.join(ICI, "art", "lisse", "decor", ""); OUT = os.path.join(ICI, "assets", "decor", ""); GEN = c.GEN
NOMS = ("montagne", "bambous", "temple", "tombeau", "braises"); L, H = 640, 264
B4 = (np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) + .5) / 16


def teintes(a, n): return np.asarray(Image.fromarray(a.clip(0, 255).astype(np.uint8)).quantize(n, Image.MEDIANCUT, kmeans=3, dither=0).convert("RGB"))
def reduit(f, w, h): return np.asarray(Image.open(f).convert("RGB").resize((w, h), Image.BOX)).astype(float)


def element(nom, f):
    """Retire le fond uni (et les bandes unies que le générateur laisse parfois en haut et en bas)."""
    a = g.grille(f); k = a.astype(int); n = len(a); fond = np.median(k[n // 8:-n // 8, [0, 1, -2, -1]].reshape(-1, 3), 0)
    for y in list(range(n // 8)) + list(range(n - n // 8, n)):
        if np.abs(k[y] - np.median(k[y], 0)).max(1).mean() < 9 and np.abs(np.median(k[y], 0) - fond).max() > 12: k[y] = fond
    d = np.sqrt(((k - fond) ** 2).sum(2)); l, _ = nd.label(d < 30); bord = np.setdiff1d(np.concatenate([l[0], l[-1], l[:, 0], l[:, -1]]), 0); vide = np.isin(l, bord)
    l, _ = nd.label(d < 18); vide |= (l > 0) & (np.bincount(l.ravel())[l] >= 3)
    # frange : au contact du vide, ce qui tire encore vers le fond
    t = (k - k.mean(2, keepdims=True)) @ (fond - fond.mean()) / max(1, np.linalg.norm(fond - fond.mean()) ** 2)
    for _ in range(2): vide |= nd.binary_dilation(vide) & ~vide & (t > .5) & (d < 90)
    l, _ = nd.label(~vide, np.ones((3, 3))); t = np.bincount(l.ravel()); t[0] = 0; m = (l > 0) & (t[l] >= max(8, t.max() * .01))
    o = np.zeros((*m.shape, 4), np.uint8); o[m, :3] = a[m]; o[m, 3] = 255; y, x = np.nonzero(m); Image.fromarray(o[y.min():y.max() + 1, x.min():x.max() + 1]).save(f"{GEN}decor_{nom}.png")


def horizon(nom, f):
    """Raccorde les deux bords : la couture suit le chemin où les deux côtés se ressemblent le plus."""
    a = reduit(f, L + 64, H); g_, d = a[:, :64], a[:, L:]; e = nd.gaussian_filter(((g_ - d) ** 2).sum(2), 1); co = e.copy()
    for y in range(1, H): co[y] += np.minimum(np.minimum(np.r_[9e9, co[y - 1, :-1]], co[y - 1]), np.r_[co[y - 1, 1:], 9e9])
    x = int(co[-1].argmin()); s = np.zeros(H, int)
    for y in range(H - 1, -1, -1): s[y] = x; p = co[y - 1, max(0, x - 1):x + 2] if y else None; x = max(0, x - 1) + int(p.argmin()) if y else x
    t = np.clip((np.arange(64)[None] - s[:, None]) / 6 + .5, 0, 1)[..., None]; o = a[:, :L].copy(); o[:, :64] = d * (1 - t) + g_ * t
    Image.fromarray(o.clip(0, 255).astype(np.uint8)).save(f"{GEN}vue_{nom}.png")


def sols():
    for n in NOMS: Image.fromarray(teintes(reduit(LISSE + f"sol_{n}.png", L, L), 32)).save(OUT + f"sol_{n}.png")


def horizons():
    """Le bas de la vue prend peu à peu les couleurs du sol et s'effrange : pas de ligne droite au pied de l'horizon."""
    for i, n in enumerate(NOMS):
        f = f"{GEN}vue_{n}.png"; a = np.asarray(Image.open(f).convert("RGB")).astype(float) if os.path.exists(f) else reduit(LISSE + f"horizon_{n}.png", L, 262)
        h = len(a); rng = np.random.default_rng(i); s = np.median(np.asarray(Image.open(OUT + f"sol_{n}.png").convert("RGB")).reshape(-1, 3), 0); yy = np.arange(h)[:, None]
        v = np.clip((yy - (h - 120)) / 105, 0, 1); v = (v * v * (3 - 2 * v) * np.ones((1, L)))[..., None]; l = a.mean(2, keepdims=True); m = nd.gaussian_filter1d(l, 45, axis=1, mode="wrap")[-30:].mean(0, keepdims=True)
        a = a * (1 - v) + (s * (1 + np.clip((l - l[-30:].mean()) / 255 - (m - l[-30:].mean()) / 255 * .6, -.32, .3) * 1.5)) * v
        o = np.dstack([teintes(a, 48), np.full((h, L), 255, np.uint8)]); touffe = bruit(L, h, 46, 20, rng, 3) * 26 + rng.integers(0, 5, (1, L)); o[yy > h - 1 - touffe[h // 2][None] + 4, 3] = 0
        Image.fromarray(o).save(OUT + f"horizon_{n}.png")


def elements():
    for f in sorted(glob.glob(GEN + "decor_*.png")):
        a = Image.open(f).convert("RGBA"); o = Image.new("RGBA", (a.width + 8, a.height + 2)); o.paste(a, (4, 2)); o.save(OUT + "p_" + os.path.basename(f)[6:])


def nuages():
    """Trame qui se répète : ombres de nuages, brume ou lueurs selon le paysage."""
    v = bruit(L, L, 330, 170, np.random.default_rng(8), 3, .5); v = (v - np.quantile(v, .58)) / .1; T = np.tile(B4, (L // 4, L // 4))
    o = np.full((L, L, 4), 255, np.uint8); o[..., 3] = (v > T) * 255; Image.fromarray(o).save(OUT + "nuages.png")


# Quatre images par grain, qui tourne en tombant : 1 clair, 2 ombre. Le jeu donne la couleur.
GRAINS = {
    "petale": "......|..11..|.1112.|.1122.|..22..|....../......|...11.|..112.|.112..|.22...|....../......|......|.1111.|.2222.|......|....../......|.11...|.211..|..211.|...22.|......",
    "feuille": ".......|.11....|.1111..|..11122|...2222|......./.......|.......|1111...|2211111|...2222|......./.......|....11.|..1111.|221112.|2222...|......./.......|.......|...1111|1111122|2222...|.......",
    "luciole": "...|.1.|.../.1.|111|.1./.1.|111|.1./...|.1.|...", "braise": "...|11.|12./.1.|112|.2./.1.|.1.|.2./...|.11|.2.", "flocon": "....|.11.|.11.|..../....|.1..|111.|.1../....|....|.11.|..../..1.|.111|..1.|....", "pluie": "|".join(["...1", "...1", "..1.", "..1.", "..1.", ".1..", ".1..", ".1..", "2...", "2..."]) + "/" + "|".join(["....", "....", "...1", "...1", "..1.", "..1.", "..1.", ".2..", ".2..", "...."]) + "/" + "|".join(["...1", "...1", "..1.", "..1.", "..1.", ".1..", ".1..", ".1..", "2...", "2..."]) + "/" + "|".join(["....", "....", "...1", "...1", "..1.", "..1.", "..1.", ".2..", ".2..", "...."]),
    "sable": "........|..111111|......../........|11111112|......../........|.1111...|......../........|...11112|........"}


def grains():
    for n, s in GRAINS.items():
        F = [[[{".": (0, 0, 0, 0), "1": (255, 255, 255, 255), "2": (190, 190, 205, 255)}[q] for q in r] for r in f.split("|")] for f in s.split("/")]
        Image.fromarray(np.hstack([np.array(f, np.uint8) for f in F])).save(OUT + f"grain_{n}.png")


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["--element"]: element(*a[1:3]); a = ["elements"]
    elif a[:1] == ["--horizon"]: horizon(*a[1:3]); a = ["horizons"]
    for n in a or ("sols", "horizons", "elements", "nuages", "grains"): globals()[n]()

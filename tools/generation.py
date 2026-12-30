"""Ramène une image générée (pixels dessinés en gros blocs) à ses vrais pixels : grille, détourage, palette.
Usage : python3 tools/generation.py image.webp sortie.png [taille_du_bloc=8] [couleurs=28]"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd


def grille(f, p=8):
    """Couleur médiane du cœur de chaque bloc : les bords flous sont ignorés."""
    a = np.asarray(Image.open(f).convert("RGB")); h, w = a.shape[0] // p, a.shape[1] // p; k = p // 4
    b = a[:h * p, :w * p].reshape(h, p, w, p, 3)[:, k:p - k, :, k:p - k]
    return np.median(b.transpose(0, 2, 1, 3, 4).reshape(h, w, -1, 3), 2).astype(np.uint8)


def detoure(a, seuil=34, frange=True):
    """Fond uni : tout ce qui touche le bord et ressemble au fond, plus les trous fermés de même couleur."""
    c = a.astype(int); bord = np.concatenate([c[0], c[-1], c[:, 0], c[:, -1]]); fond = np.median(bord, 0)
    d = np.sqrt(((c - fond) ** 2).sum(2)); vide = d < seuil
    # frange : pixels mélangés au fond, seulement au contact du vide
    chroma = lambda q: q[..., 1] - (q[..., 0] + q[..., 2]) / 2
    if frange: vide |= nd.binary_dilation(vide) & ~vide & (chroma(c) > max(6, chroma(fond) * .35))
    m = ~vide; l, n = nd.label(m, np.ones((3, 3)))
    if n: t = nd.sum(m, l, range(1, n + 1)); m = np.isin(l, [i + 1 for i, v in enumerate(t) if v >= 6])
    return m


def palette(a, m, n=28):
    """Réduit les couleurs du personnage sans tramage."""
    q = Image.fromarray(a[m].reshape(1, -1, 3)).quantize(n, Image.Quantize.MEDIANCUT, kmeans=4, dither=0).convert("RGB")
    o = np.zeros((*a.shape[:2], 4), np.uint8); o[m, :3] = np.asarray(q).reshape(-1, 3); o[m, 3] = 255
    return o


def convertit(f, p=8, n=28):
    a = grille(f, p); return palette(a, detoure(a), n)


if __name__ == "__main__":
    o = convertit(sys.argv[1], int(sys.argv[3]) if len(sys.argv) > 3 else 8, int(sys.argv[4]) if len(sys.argv) > 4 else 28)
    y, x = np.nonzero(o[..., 3]); print(sys.argv[2], "personnage", np.ptp(x) + 1, "x", np.ptp(y) + 1, "pieds", y.max() + 1); Image.fromarray(o).save(sys.argv[2])

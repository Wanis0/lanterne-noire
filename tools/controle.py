"""Contrôle des sprites : pixels isolés, nombre de couleurs, ombre « coussin », pieds stables.
Usage : python3 tools/controle.py images_en_x fichier.png ..."""
import sys
import numpy as np
from PIL import Image


def controle(f, n):
    a = np.asarray(Image.open(f).convert("RGBA")).astype(int); w = a.shape[1] // n; pb = []
    op = a[..., 3] > 0; c = (a[..., 0] << 16) + (a[..., 1] << 8) + a[..., 2]; c[~op] = -1
    if ((a[..., 3] > 0) & (a[..., 3] < 255)).any(): pb.append("transparence partielle")
    k = len(np.unique(c[op])); p = np.pad(c, 1, constant_values=-1)
    v = [np.roll(p, (y, x), (0, 1))[1:-1, 1:-1] for y in (-1, 0, 1) for x in (-1, 0, 1) if x or y]
    seul = op & np.all([q != c for q in v], 0); lum = a[..., :3].sum(2)
    vide = np.sum([q == -1 for q in v], 0)
    perdu = seul & (vide >= 5)                             # pixel détaché de la silhouette
    bas = []; haut = []
    for i in range(n):
        ys = np.nonzero(op[:, i * w:(i + 1) * w].any(1))[0]; bas.append(int(ys[-1])); haut.append(int(ys[0]))
    # coussin : la lumière doit être plus forte en haut à droite qu'en bas à gauche
    m = op[:, :w]; yy, xx = np.nonzero(m); L = lum[:, :w][m]; d = (xx - xx.mean()) / (np.ptp(xx) + 1) - (yy - yy.mean()) / (np.ptp(yy) + 1)
    lumiere = L[d > .15].mean() - L[d < -.15].mean()
    print(f"{f.split('/')[-1]:28s} couleurs {k:3d}  isolés {100 * seul.sum() / op.sum():4.1f}%  perdus {int(perdu.sum()):3d}  haut {min(haut)}-{max(haut)}  bas {min(bas)}-{max(bas)}  lumière {lumiere:+.0f}  {' '.join(pb)}")


if __name__ == "__main__":
    for q in sys.argv[2:]: controle(q, int(sys.argv[1]))

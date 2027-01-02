"""Icônes des pouvoirs, des classes, des menus, des objets et des runes : dessins natifs 32x32 de art/generes, et petites grilles posées pixel par pixel.
Usage : python3 tools/icones.py (après tools/effets.py et tools/interface.py)
"""
import glob, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
import interface as I

hx, K = I.hx, I.ENCRE
B4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16 + .03
COULEURS = {"feu": "ff6a1c", "givre": "2c9cff", "foudre": "ffd23a", "astre": "ff9c2c", "acier": "4a7cff", "bois": "4ca848", "ombre": "b83cff"}


def grille(t, pal):
    l = t.split("|"); w = max(map(len, l)); T = {".": None, "k": K, **pal}
    return np.array([[(*hx(T[q]), 255) if T[q] else (0, 0, 0, 0) for q in r.ljust(w, ".")] for r in l], np.uint8)


def pose(a, c, double=True):
    """Centre un petit dessin dans un carré de c pixels dessinés, puis double chaque pixel."""
    o = np.zeros((c, c, 4), np.uint8); h, w = a.shape[:2]; y, x = (c - h) // 2, (c - w) // 2; o[y:y + h, x:x + w] = a; return o.repeat(2, 0).repeat(2, 1) if double else o


BRAISE = "....k.....|...krk....|...krrk.k.|..krork.rk|.krookkrrk|krroyoorrk|kroyyyookk|kroywyyork|.kroyyork.|..kkkkkk.."
BRAISE_P = "..k....|.krk.k.|.krrkrk|kroyork|kroywok|.kroyk.|..kkk.."


COFFRE = "...kkkkkkkkkkkkkkkk...|..kbbbyybbbbbbyybbbk..|.kbllbyybllllbyybllbk.|kbllbbyybbbbbbyybbllbk|kbbbbbyybbbbbbyybbbbbk|kbnnnnyynnnnnnyynnnnbk|kkkkkkkkkkyykkkkkkkkkk|kyyyyyyyykyykyyyyyyyyk|kbbbbbyybkwykbyybbbbbk|kbllllyylkkkklyyllllbk|kbbbbbyybbbbbbyybbbbbk|kbllllyyllllllyyllllbk|kbnnnnyynnnnnnyynnnnbk|kooooooooooooooooooook|.kkkkkkkkkkkkkkkkkkkk."
COFFRE_O = "...kkkkkkkkkkkkkkkk...|..knnnyynnnnnnyynnnk..|.knddnyynddddnyynddnk.|kndddnyynddddnyyndddnk|knnnnnyynnnnnnyynnnnnk|kkkkkkkkkkkkkkkkkkkkkk|kywyyowywwyywyoywyyywk|kyoywwyyoyywwyyywoywyk|kyyyyyyyyyyyyyyyyyyyyk|kbbbbbyybkyykbyybbbbbk|kbllllyylkkkklyyllllbk|kbbbbbyybbbbbbyybbbbbk|kbllllyyllllllyyllllbk|kbnnnnyynnnnnnyynnnnbk|kooooooooooooooooooook|.kkkkkkkkkkkkkkkkkkkk."
PIERRE = "....kkkkkkkk....|..kkllllllllkk..|.klllggggggggsk.|.kllgggggggggsk.|klggggggggggggsk|klggggggggggggsk|klggggggggggggsk|klggggggggggggsk|klggggggggggggsk|klggggggggggggsk|klggggggggggggsk|klggggggggggggsk|.kgggggggggggsk.|.kssggggggggssk.|..kkssssssssdk..|....kkkkkkkk...."


FER = "......kkkk......|....kkhhmmkk....|...khhwwcmmdk...|..khhmmwwcmmdk..|..khmmmcwwcmdk..|.khmmccwwwccddk.|.khmcwwwwwwwcdk.|khmmmccwwwccmddk|khmmmdcwwcdmmddk|kmmmddcwcddmmddk|kmmdddcwcdddmdnk|kmmddddcddddddnk|.kmdddnncnnddnk.|..kkdnnnnnnnkk..|....kkkkkkkk...."
FER_P = "..kkk..|.khcdk.|khcwcdk|kcwwwck|kmcwcdk|.kmcdk.|..kkk.."


def natif(f, c):
    """Dessin natif 32x32 (Solstice), un pixel par unité, centré dans un carré de c."""
    a = np.array(Image.open(f).convert("RGBA")); a[a[..., 3] < 128] = 0; ys, xs = np.nonzero(a[..., 3]); a = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]; return pose(a, c, False)


def fond(k, coul):
    """Pouvoir : halo tramé au pixel de la couleur de la classe, dessin natif par-dessus (38 pixels de côté)."""
    n = 38; yy, xx = np.mgrid[0:n, 0:n] - (n - 1) / 2; v = np.clip(1.2 - np.hypot(xx, yy) / 23, 0, 1) * 4; e = np.floor(v + np.tile(B4, (10, 10))[:n, :n]).clip(0, 4); f = np.array(hx(K), float) * .6
    o = np.zeros((n, n, 4), np.uint8); o[..., 3] = 255; o[..., :3] = f + (np.array(hx(COULEURS[coul])) * .5 - f) * (e / 4)[..., None] ** 1.2
    q = natif(I.C.GEN + f"pouvoir_{k}.png", n); m = q[..., 3] > 0; o[m] = q[m]; I.save(o, "spell_" + k)


def rond(c, r, creux, pal, carre):
    """Disque percé de c pixels, cerné, éclairé en haut à gauche : clair, moyen, sombre."""
    yy, xx = np.mgrid[0:c, 0:c] - (c - 1) / 2; d = np.hypot(xx, yy); t = np.maximum(abs(xx), abs(yy)) if carre else d
    o = np.zeros((c, c, 4), np.uint8); o[(d < r + 1) & (t > creux - 1)] = (*hx(K), 255); m = (d < r) & (t > creux); l = -(xx + yy) / r
    for v, s in zip(pal, (-9, -.55, .45)): o[m & (l > s)] = (*hx(v), 255)
    return o, d, l


def piece(c):
    """Petite pièce du texte, percée d'un carré comme mn_or."""
    r = c / 2 - 2; o, d, l = rond(c, r, 2.2 if c > 16 else 1.2, ("b8741c", "e8a82c", "ffe07a"), True)
    if c > 16: o[(abs(d - r + 2.2) < .5)] = (*hx("a8641a"), 255)
    return o


def anneau(c):
    """Petit anneau de jade du texte, noué de rouge comme mn_jade."""
    o, d, l = rond(c, c / 2 - 2, c / 2 - (5.5 if c > 16 else 4.3), ("2c7a4c", "4cb07a", "b4f0cc"), False); m = c // 2; n = 4 if c > 16 else 3
    o[0:n + 1, m - 2:m + 2] = (*hx(K), 255); o[1:n, m - 1:m + 1] = (*hx("d8342c"), 255); return o


def tout():
    data = open("scripts/data.gd").read(); z = data[data.index("const SPELLS"):]
    for k, c in re.findall(r'"(\w+)": \{"name".*"cl": "(\w+)"', z[:z.index("\n}")]): fond(k, c)
    N = lambda n, c, *s: [I.save(natif(I.C.GEN + n + ".png", c), q) for q in s]
    # classes : une pastille par famille
    for k, s in (("feu", "mn_braise"), ("givre", "pouvoir_eau"), ("foudre", "pouvoir_foudre"), ("astre", "pouvoir_lune"), ("acier", "pouvoir_lames"), ("bois", "pouvoir_feuilles"), ("ombre", "pouvoir_ombre")): N(s, 32, "cl_" + k)
    for n in ("bestiaire", "ensembles", "carte", "colosse", "compagnons", "defis", "entrainement", "equipement", "expeditions", "fete", "heros", "invocation", "missions", "percee", "presence", "quetes", "recit", "renaissance", "royaume", "talents", "techniques", "tour"): N("mn_" + n, 32, "ic_" + n)
    N("obj_habit_5", 32, "ic_tenues"); N("rune_orage", 32, "ic_runes"); N("mn_crane", 32, "pt_crane"); N("mn_tour", 40, "tour_g"); N("mn_cadenas", 32, "cadenas")
    N("mn_or", 40, "or_g"); N("mn_jade", 40, "jade_g"); N("mn_tome", 40, "tome_g"); N("mn_braise", 40, "braise_g"); N("mn_coffre", 44, "coffre"); N("mn_coffre_ouvert", 44, "coffre_g"); N("mn_sablier", 40, "horloge_g")
    for c, q in ((20, ""), (14, "_p")): I.save(piece(c), "or" + q); I.save(anneau(c), "jade" + q)
    # petites monnaies du texte, trop petites pour un dessin natif
    b = dict(r="a3241a", o="ff6a1c", y="ffc23d", w="fff0a0"); I.save(pose(grille(BRAISE, b), 10), "braise"); I.save(pose(grille(BRAISE_P, b), 7), "braise_p")
    s = dict(h="8ea4d8", m="4a5e9c", d="2e3a6c", n="1e2448", c="5ad8ff", w="e8fbff"); I.save(pose(grille(FER, s), 20), "fer_g"); I.save(pose(grille(FER, s)[:, :], 20, False), "fer"); I.save(pose(grille(FER_P, s), 7), "fer_p")
    # coffre posé sur le terrain
    c = dict(b="9a5a2c", l="b87a40", n="6a3a1c", y="f5b92c", w="fff4bc", o="5a2f18", d="3a1e12"); f, o = grille(COFFRE, c), grille(COFFRE_O, c); h = o.shape[0]; w = f.shape[1]
    a = np.zeros((h, w * 2, 4), np.uint8); a[h - f.shape[0]:, :w] = f; a[:, w:] = o; Image.fromarray(a).save("assets/fx/coffre.png")
    for f in sorted(glob.glob(I.C.GEN + "obj_*.png")): I.save(natif(f, 40), os.path.basename(f)[:-4])
    for f in sorted(glob.glob(I.C.GEN + "rune_*.png")): I.save(natif(f, 34), os.path.basename(f)[:-4])
    for f in sorted(glob.glob(I.C.GEN + "parure_*.png")):
        I.save(natif(f, 36), os.path.basename(f)[:-4]); I.save(natif(f, 40), os.path.basename(f)[:-4] + "_g")
    for f in sorted(glob.glob(I.C.GEN + "relique_*.png")):
        I.save(natif(f, 36), os.path.basename(f)[:-4]); I.save(natif(f, 40), os.path.basename(f)[:-4] + "_g")
    a = natif(I.C.GEN + "fx_lampion.png", 34); Image.fromarray(a).save("assets/fx/lampion.png"); I.save(natif(I.C.GEN + "fx_lampion.png", 36), "lampion"); p = I.icone(a, 14); I.save(p, "lampion_p")
    Image.fromarray(np.tile(p, (1, 4, 1)).astype(np.uint8)).save("assets/decor/grain_lampion.png")      # ceux du ciel
    b = np.asarray(Image.open("assets/sprites/lanterne_bulle_idle.png").convert("RGBA")); b = b[:, :b.shape[1] // 8]
    for k, *c in re.findall(r'"id": "(\w+)".*\n.*"noir": Color\("(\w+)"\), "milieu": Color\("(\w+)"\), "clair": Color\("(\w+)"\)', open("scripts/fetes.gd").read()):
        v = np.clip(b[..., :3] @ (.35, .5, .15) / 255 * 1.35, 0, 1)[..., None]; n, m, l = (np.array(hx(x), float) for x in c); o = b.copy()      # comme shaders/actor.gdshader, « rare »
        o[..., :3] = np.where(v < .5, n + (m - n) * v * 2, m + (l - m) * (v * 2 - 1)) * .85 + b[..., :3] * .15; I.save(o, "lampe_" + k)
    N("rune_echo", 34, "rune"); N("rune_echo", 40, "rune_g"); I.save(grille(PIERRE, dict(l="d8b0ff", g="9a5ad8", s="6a34a4", d="4a2478"))[1:15, 1:15], "rune_p")
    e = "...k...|..kyk..|kkywykk|kyywyyk|.kyyyk.|.kykyk.|.kk.kk."; I.save(grille(e, dict(y="ffce3a", w="fff8d0")), "etoile"); I.save(grille(e, dict(y="4a4266", w="4a4266")), "etoile_0")
    t = np.asarray(Image.open("assets/ui/obj_arme_2.png").convert("RGBA")); I.save(I.icone(t, 14), "objet_p"); I.save(t, "objet_g"); I.save(t, "objet")
    I.save(grille("..kk.kk...|.kwykwyk..|.kyykyykkk|kkkkkkkkyk|kykkwykkyk|kykwyyyokk|.kkyyyyok.|..kyooyok.|..kkkkkkk.", dict(y="f2b26a", w="ffe6c0", o="b8702c")), "ami_p")


if __name__ == "__main__": tout()

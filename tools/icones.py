"""Icônes des pouvoirs ajoutés, des classes et des menus : images des planches d'effets réduites, ou petites grilles posées pixel par pixel.
Usage : python3 tools/icones.py (après tools/effets.py et tools/interface.py)
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
from scipy import ndimage as nd
import interface as I

hx, K = I.hx, I.ENCRE
D = lambda n: I.C.lit(I.C.GEN + n + ".png")
B4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16 + .03
COULEURS = {"feu": "ff6a1c", "givre": "2c9cff", "foudre": "ffd23a", "astre": "ff9c2c", "acier": "4a7cff", "bois": "4ca848", "ombre": "b83cff"}
FX = {m[1]: (int(m[2]), int(m[3]), int(m[4])) for m in re.finditer(r'"(\w+)": \{"n": (\d+), "c": (\d+), "r": (\d+)', open("scripts/planches.gd").read())}


def image(n, i, zone=(0, 0, 1, 1)):
    """Une image d'une planche d'effet, recadrée en fractions (gauche, haut, droite, bas)."""
    a = np.asarray(Image.open(f"assets/fx/{n}.png").convert("RGBA")); _, c, r = FX[n]; h, w = a.shape[0] // r, a.shape[1] // c
    a = a[i // c * h:i // c * h + h, i % c * w:i % c * w + w]; x0, y0, x1, y1 = zone; return a[int(y0 * h):int(y1 * h), int(x0 * w):int(x1 * w)].copy()


def grille(t, pal):
    l = t.split("|"); w = max(map(len, l)); T = {".": None, "k": K, **pal}
    return np.array([[(*hx(T[q]), 255) if T[q] else (0, 0, 0, 0) for q in r.ljust(w, ".")] for r in l], np.uint8)


def cerne(a):
    a = np.pad(a, ((1, 1), (1, 1), (0, 0))); m = a[..., 3] > 0; a[nd.binary_dilation(m) & ~m] = (*hx(K), 255); return a


def pose(a, c, double=True):
    """Centre un petit dessin dans un carré de c pixels dessinés, puis double chaque pixel."""
    o = np.zeros((c, c, 4), np.uint8); h, w = a.shape[:2]; y, x = (c - h) // 2, (c - w) // 2; o[y:y + h, x:x + w] = a; return o.repeat(2, 0).repeat(2, 1) if double else o


def pouvoir(k, coul, q):
    """Fond tramé de la couleur de la classe, dessin par-dessus (19 pixels dessinés de côté)."""
    n = 19; yy, xx = (np.mgrid[0:n, 0:n] - (n - 1) / 2) * 2; v = np.clip(1.15 - np.hypot(xx, yy) / 21, 0, 1) * 3; e = np.floor(v + np.tile(B4, (10, 10))[:n, :n]); f = np.array(hx(K), float) * .6
    o = np.zeros((n, n, 4)); o[..., 3] = 255; o[..., :3] = f + (np.array(hx(COULEURS[coul])) * .62 - f) * (e / 3)[..., None] ** 1.2; o = o.repeat(2, 0).repeat(2, 1); m = q[..., 3] > 0; z = o[2:36, 2:36]; z[m] = q[m]; I.save(o, "spell_" + k)


def flocon():
    a = np.zeros((15, 15, 4), np.uint8); B, C = (*hx("ffffff"), 255), (*hx("62c8f4"), 255)
    for i in range(8):
        dx, dy = [(1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0), (-1, -1), (0, -1), (1, -1)][i]; L = 5 if i % 2 else 7
        for d in range(1, L + 1): a[7 + dy * d, 7 + dx * d] = B if d > 2 else C
        if not i % 2:
            for s in (-1, 1): a[7 + dy * 5 + (s if dx else 0) * 1, 7 + dx * 5 + (s if dy else 0) * 1] = C; a[7 + dy * 6 + (s * 2 if dx else 0), 7 + dx * 6 + (s * 2 if dy else 0)] = C
    a[7, 7] = B; return cerne(a)


def soleil():
    a = np.zeros((15, 15, 4), np.uint8); yy, xx = np.mgrid[0:15, 0:15] - 7; r = np.hypot(xx, yy)
    for i in range(8):
        dx, dy = [(1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0), (-1, -1), (0, -1), (1, -1)][i]
        for d in range(5, 8 if not i % 2 else 6): a[7 + dy * d, 7 + dx * d] = (*hx("f5b92c"), 255)
    for lim, c in ((4.3, "f5b92c"), (3.4, "ffde5e"), (2.3, "fff4bc")): a[r < lim] = (*hx(c), 255)
    return cerne(a)


NUAGE = "....kkkk.........|..kkllllk.kkk....|.kllwwllllkllmk..|kllwwlllllllllmk.|kllllllllmmllmmk.|kmmllmmmmmmmmmdk.|.kddmmmddmmmddk..|..kkkkkkkkkkkk...|......kyyk.......|.....kyywk.......|....kyywkkk......|....kyyyyyk......|.....kkyywk......|......kywk.......|.....kywk........|.....kkk........."
ETOILE = "...........kk....|...kk.....kok....|..kok....kok.....|.kok....kkk......|kok....kyk.......|kk....kyyyk......|..kkkkkyyykkkkk..|..kyyyywwwyyyyk..|...kyywwwwwyyk...|....kywwwwwyk....|....kywwwwwyk....|...kyywwkwwyyk...|...kyyykkkyyyk...|...kyykk.kkyyk...|...kkk.....kkk..."
FEUILLE = "...........kkkk|........kkkgglk|......kkgggllgk|.....kgggglggdk|....kggggllggdk|...kgggglggggdk|...kggglggggdk.|..kgggllggggdk.|..kgglgggggdk..|..kglgggggdk...|..klggggddk....|.klkgdddkk.....|kbkkkkkk.......|kk............."
CRANE = "....kkkkkkk....|..kkwwwwwwwkk..|.kwwwwwwwwwwbk.|.kwwwwwwwwwwbk.|kwwwwwwwwwwwbbk|kwkkkwwwwkkkwbk|kwkgkkwwkkgkkbk|kwkkkkwwkkkkkbk|kwwkkwkkwwkkwbk|.kwwwwkkwwwwbk.|..kkwwwwwwbkk..|...kwkwkwkbk...|...kwkwkwkbk...|....kkkkkkk...."
TOUR = ".......kk.......|......kyyk......|....kkrrrrkk....|..kkrrrrrrrrkk..|..kkkkkkkkkkkk..|....kwwbbwwk....|...kkrrrrrrkk...|.kkrrrrrrrrrrkk.|.kkkkkkkkkkkkkk.|...kwwwbbwwwk...|..kkrrrrrrrrkk..|kkrrrrrrrrrrrrkk|kkkkkkkkkkkkkkkk|..kwwwwbbwwwwk..|..kwwwwbbwwwwk..|..kkkkkkkkkkkk.."
LISTE = "..kkkkkkkkkkkk..|.kpppppppppppqk.|.kpkkkpppppppqk.|.kpkvkpbbbbbpqk.|.kpkkkpppppppqk.|.kpppppppppppqk.|.kpkkkpppppppqk.|.kpkvkpbbbbbpqk.|.kpkkkpppppppqk.|.kpppppppppppqk.|.kpkkkpppppppqk.|.kpkrkpbbbbbpqk.|.kpkkkpppppppqk.|.kpppppppppppqk.|.kqqqqqqqqqqqqk.|..kkkkkkkkkkkk.."
ARBRE = ".....kkkkkk.....|...kkglllggkk...|..kglllgggggdk..|..kglggggggddk..|.kkkgggggdddkkk.|kglgkkgdddkkgggk|kgggggkkkkkglllg|kggggdkbbkkggggd|.kgdddkbbkkgdddk|..kkkkbbbbkkkkk.|.....kkbbkk.....|......kbbk......|.....kbbbbk.....|..kkkbbkkbbkkk..|.knnnnnnnnnnnnk.|..kkkkkkkkkkkk.."
BRAISE = "....k.....|...krk....|...krrk.k.|..krork.rk|.krookkrrk|krroyoorrk|kroyyyookk|kroywyyork|.kroyyork.|..kkkkkk.."
BRAISE_P = "..k....|.krk.k.|.krrkrk|kroyork|kroywok|.kroyk.|..kkk.."

VAGUE = ".......kkkkk.....|.....kkwwwwwkk...|....kwwwccwwwwk..|...kwwccccckkwwk.|..kwwcccckk..kwk.|..kwccccmk...kwk.|.kwwcccmk.....k..|.kwccccmk........|.kwcccmmk........|kwwccmmmdk....kk.|kwcccmmmddkkkkwck|kcccmmmmmdddddmmk|kccmmmmmmmdddddmk|kmmmmmmmmmmddddk.|.kkkkkkkkkkkkkk.."
TORNADE = "..kkkkkkkkkkkk..|.krrooooooooorrk.|kroyyyyyyyyyyyork|kryywwwwwwwwyyyrk|.krooyyyyyyyoork.|..kkrrrooooorkk..|...kryyyyyyork...|...krywwwyyork...|....krooyoork....|.....kryyork.....|.....krywyrk.....|......kryrk......|......kryrk......|.kkk.kroyork.kk..|kroykryywyyrkyok.|.kkkkkkkkkkkkkk.."
LOTUS = "........k........|.......kwk.......|......kwpwk......|...kk.kwpwk.kk...|..kwpkkpppkkpwk..|..kwppkpppkppwk..|...kpppkpkpppk...|.kkkpppkykpppkkk.|kwppkpppyypppkppk|.kwppkppyyppkppk.|..kkppkpppkppkk..|..gkkkkkkkkkkkg..|.kglllggggggggdk.|..kkgggggggddkk..|....kkkkkkkkk...."
RONCES = "......k..........|.....kk.....k....|....klk....kk....|....klk...klk....|...kllk...klk...k|...klgk..kllk..kk|..kllgk..klgk.klk|..klggk.kllgk.klk|k.klggk.klggkkllk|kkllggkkklggkklgk|klklgggklggdkllgk|kllkggdklggdklggk|klgkggdkggddklgdk|klggkgdkgdddkggdk|kggggkkdkkddkgddk|.kkkkkkkkkkkkkkk."
FAUX = "....kkkkkkk......|..kkwwwwwwwkk....|.kwwccccccwwwkkk.|kwcckkkkkkcccwbbk|kck......kkccbnk.|kk.........kbnkk.|...........kbnk..|..........kbnk...|.........kbnk....|........kbnk.....|.......kbnk......|......kbnk.......|.....kbnk........|....kbnk.........|...kbnk..........|...kkk..........."

COFFRE = "...kkkkkkkkkkkkkkkk...|..kbbbyybbbbbbyybbbk..|.kbllbyybllllbyybllbk.|kbllbbyybbbbbbyybbllbk|kbbbbbyybbbbbbyybbbbbk|kbnnnnyynnnnnnyynnnnbk|kkkkkkkkkkyykkkkkkkkkk|kyyyyyyyykyykyyyyyyyyk|kbbbbbyybkwykbyybbbbbk|kbllllyylkkkklyyllllbk|kbbbbbyybbbbbbyybbbbbk|kbllllyyllllllyyllllbk|kbnnnnyynnnnnnyynnnnbk|kooooooooooooooooooook|.kkkkkkkkkkkkkkkkkkkk."
COFFRE_O = "...kkkkkkkkkkkkkkkk...|..knnnyynnnnnnyynnnk..|.knddnyynddddnyynddnk.|kndddnyynddddnyyndddnk|knnnnnyynnnnnnyynnnnnk|kkkkkkkkkkkkkkkkkkkkkk|kywyyowywwyywyoywyyywk|kyoywwyyoyywwyyywoywyk|kyyyyyyyyyyyyyyyyyyyyk|kbbbbbyybkyykbyybbbbbk|kbllllyylkkkklyyllllbk|kbbbbbyybbbbbbyybbbbbk|kbllllyyllllllyyllllbk|kbnnnnyynnnnnnyynnnnbk|kooooooooooooooooooook|.kkkkkkkkkkkkkkkkkkkk."
BOUSSOLE = ".....kkkkkk.....|...kkyyyyyykk...|..kyyppppppyyk..|.kyppppkkppppyk.|.kyppppkrkpppyk.|kyppppkrrkppppyk|kyppppkrkpppppyk|kypppkrrkpppppyk|kyppppkbbkppppyk|kyppppkbkpppppyk|kypppkbbkpppppyk|.kyppkbkpppppyk.|.kyppkkppppppyk.|..kyyppppppyyk..|...kkooooookk...|.....kkkkkk....."
MASQUE = "kk............kk|kwk..........kwk|kwwk........kwwk|.kwwk.kkkk.kwwk.|.kwbbkrrrrkbbwk.|..kbbrrrrrrbbk..|...krrrrrrrrk...|..krrkkrrkkrrk..|..krkyykkyykrk..|..krrkkrrkkrrk..|..krrrrkkrrrrk..|..kddrrrrrrddk..|...kdkwkkwkdk...|...kdkkkkkkdk...|....kddddddk....|.....kkkkkk....."
PATTE = "....kk...kk.....|...kwyk.kwyk....|...kyyk.kyyk.kk.|.kkkyyk.kyykkwyk|kwykkk...kk.kyyk|kyyk..kkkk..kyyk|kyyk.kwyyyk.kkk.|.kkkkwyyyyykk...|..kkwyyyyyyyk...|..kwyyyyyyyyok..|..kyyyyyyyyyok..|..kyyyoooyyook..|..kooookkoooook.|...kkkk..kkkkk.."
FANION = "...kk...........|..kyyk..........|..kbrkkkkkkkk...|..kbrrrrrrrrrk..|..kbrwwrrrwwrk..|..kbrrwwrwwrk...|..kbrrrwwwrk....|..kbrrwwrwwrk...|..kbrwwrrrwwrk..|..kbddddddddddk.|..kbkkkkkkkkkk..|..kbk...........|..kbk...........|..kbk...........|.kkbkk..........|.knnnk.........."
PIERRE = "....kkkkkkkk....|..kkllllllllkk..|.klllggggggggsk.|.kllgggggggggsk.|klggggggggggggsk|klggggggggggggsk|klggggggggggggsk|klggggggggggggsk|klggggggggggggsk|klggggggggggggsk|klggggggggggggsk|klggggggggggggsk|.kgggggggggggsk.|.kssggggggggssk.|..kkssssssssdk..|....kkkkkkkk...."
SIGNES = {
    "echo": "xxxxxxx|x.....x|x.xxx.x|x.x.x.x|x.x...x|x.xxxxx|x......", "sang": "...x...|..xxx..|..xxx..|.xxxxx.|.x.xxx.|.xx.xx.|..xxx..", "epine": "x..x..x|.x.x.x.|..xxx..|xxxxxxx|..xxx..|.x.x.x.|x..x..x",
    "meteore": "......x|....xx.|..xxx..|.xxxx..|xx.xx..|x..xx..|xxxx...", "phenix": "x..x..x|xx.x.xx|xxxxxxx|.xxxxx.|..xxx..|.xx.xx.|.x...x.", "hate": "x..x...|xx.xx..|.xx.xx.|..xx.xx|.xx.xx.|xx.xx..|x..x...",
    "moisson": "..xxx..|.x...x.|x.xxx.x|x.x.x.x|x.xxx.x|.x...x.|..xxx..", "geant": "x.....x|xx...xx|.xxxxx.|.x.x.x.|.xxxxx.|..x.x..|..x.x..", "orage": "....xx.|...xx..|..xx...|.xxxxx.|...xx..|..xx...|.xx....",
    "miroir": "...x...|..x.x..|.x..xx.|x..xxxx|.x..xx.|..x.x..|...x...", "fracas": "xxxxxxx|...x...|..xx...|...xx..|..x.x..|.x...x.|x.....x", "aube": "...x...|x..x..x|.x...x.|..xxx..|.xxxxx.|.......|xxxxxxx"}


def rune(k, coul, c=17):
    """Pierre gravée : le signe brille dans la couleur de la rune."""
    a = grille(PIERRE, dict(l="a8aabf", g="6d6f88", s="484a62", d="34364a")); r = np.array(hx(coul), float)
    for y, l in enumerate(SIGNES[k].split("|")):
        for x, q in enumerate(l):
            if q == "x": a[y + 4, x + 4, :3] = np.clip(r * .55 + 115, 0, 255) if y < 3 else r; a[y + 5, x + 4] = a[y + 5, x + 4] if y < 6 and SIGNES[k].split("|")[y + 1][x] == "x" else (*hx("2a2c40"), 255)
    return pose(a, c)


def tout():
    r = lambda n, i, z=(0, 0, 1, 1): I.icone(image(n, i, z), 34); g = lambda t, **p: pose(grille(t, p), 17)
    pouvoir("tornade", "feu", g(TORNADE, r="c9281f", o="ff8a2a", y="ffc23d", w="fff3a6")); pouvoir("pilier", "feu", r("pilier", 9, (.22, .4, .78, 1)))
    pouvoir("blizzard", "givre", pose(flocon(), 17)); pouvoir("vague", "givre", g(VAGUE, w="ffffff", c="62c8f4", m="2c7ad8", d="1c4a9c"))
    pouvoir("boule", "foudre", r("boule", 11, (.1, 0, .9, .7))); pouvoir("orage", "foudre", pose(grille(NUAGE, dict(l="7a86b8", w="dfe6ff", m="4a5688", d="2c3460", y="ffd23a")), 17))
    pouvoir("soleil", "astre", pose(soleil(), 17)); pouvoir("etoiles", "astre", g(ETOILE, o="d48e18", y="ffc83c", w="fff4bc"))
    pouvoir("faux", "acier", g(FAUX, w="ffffff", c="8ab4ff", b="a8784a", n="6a4428")); a, b = (np.asarray(Image.open(f"assets/ui/obj_arme_{i}.png").convert("RGBA")) for i in (2, 2)); d = np.where(b[:, ::-1, 3:] > 0, b[:, ::-1], a)[3:37, 3:37]; pouvoir("dagues", "acier", d)
    pouvoir("feuilles", "bois", g(FEUILLE, g="4ca848", l="c0ec84", d="1e5a28", b="7a4410")); pouvoir("ronces", "bois", g(RONCES, l="b0e878", g="4ca848", d="1e5a28")); pouvoir("lotus", "bois", g(LOTUS, w="ffe0ee", p="f088b4", y="ffde5e", g="4ca848", l="a4e070", d="1e5a28"))
    pouvoir("mains", "ombre", r("mains", 5)); pouvoir("cranes", "ombre", g(CRANE, w="e4fff0", b="7ab8a4", g="45ffc0"))
    # classes : une pastille par famille
    for k, s in (("feu", "sort_feu"), ("givre", "sort_eau"), ("foudre", "sort_foudre"), ("astre", "sort_lune"), ("acier", "sort_lames"), ("ombre", "sort_ombre")): I.save(I.icone(D(s), 22), "cl_" + k)
    I.save(pose(grille("......kkk|...kkglk.|..kglggk.|.kgglgdk.|.kglggdk.|.klggdk..|.klddk...|kbkkk....|kk.......", dict(g="4ca848", l="c0ec84", d="1e5a28", b="7a4410")), 11), "cl_bois")
    # menus et braises
    b = dict(r="a3241a", o="ff6a1c", y="ffc23d", w="fff0a0"); I.save(pose(grille(BRAISE, b), 10), "braise"); I.save(pose(grille(BRAISE_P, b), 7), "braise_p"); x = pose(grille(BRAISE, b), 10); I.save(np.asarray(Image.fromarray(x).resize((40, 40), 0)), "braise_g")
    PHENIX = grille("....k......k....|...krk....krk...|...krrk..krrk.k.|.k.krok..korkkrk|krkkrok..kokkrrk|krrkroykkyokkork|korrkoyyyyokroyk|koorkoywwyokooyk|kyookywkkwykoyyk|.kyookwkkwkooyk.|..kyyokwwkoyyk..|...kkyykkyykk...|.....kyyyyk.....|....koykkyok....|....kok..kok....|.....k....k.....", b); I.save(pose(PHENIX, 16), "ic_renaissance")
    t = dict(y="f5b92c", r="c0302c", w="f2dcc0", b="5c3008"); I.save(pose(grille(TOUR, t), 16), "ic_tour"); I.save(np.asarray(Image.fromarray(pose(grille(TOUR, t), 20)).resize((40, 40), 0)), "tour_g")
    I.save(pose(grille(LISTE, dict(p="f2e4c4", q="c0a67c", b="8a6a44", v="3f9a3a", r="e8dcc0")), 16), "ic_missions"); I.save(pose(grille(ARBRE, dict(g="3fa04a", l="b0e878", d="1c5a30", b="8a5a30", n="3a5a40")), 16), "ic_talents")

    # coffre, runes, voyages, colosse, défis
    c = dict(b="9a5a2c", l="b87a40", n="6a3a1c", y="f5b92c", w="fff4bc", o="5a2f18", d="3a1e12"); f, o = grille(COFFRE, c), grille(COFFRE_O, c); h = o.shape[0]; w = f.shape[1]
    a = np.zeros((h, w * 2, 4), np.uint8); a[h - f.shape[0]:, :w] = f; a[:, w:] = o; Image.fromarray(a).save("assets/fx/coffre.png"); I.save(pose(f, 22), "coffre"); I.save(pose(o, 22), "coffre_g")
    for m in re.finditer(r'"(\w+)": \{"name": "[^"]+", "desc": "[^"]+", "v": [^}]*Color\("(\w+)"\)', open("scripts/data.gd").read()): I.save(rune(m[1], m[2]), "rune_" + m[1])
    I.save(rune("echo", "c86aff"), "rune"); I.save(np.asarray(Image.fromarray(rune("echo", "c86aff", 18)).resize((40, 40), 0)), "rune_g"); I.save(grille(PIERRE, dict(l="d8b0ff", g="9a5ad8", s="6a34a4", d="4a2478"))[1:15, 1:15], "rune_p")
    t = np.asarray(Image.open("assets/ui/obj_arme_2.png").convert("RGBA")); I.save(I.icone(t, 14), "objet_p"); I.save(t, "objet_g"); I.save(t, "objet")
    I.save(pose(grille(BOUSSOLE, dict(y="f5b92c", o="9a5a0e", p="f2e4c4", r="e0402c", b="3a6ad0")), 16), "ic_expeditions"); I.save(pose(grille(MASQUE, dict(w="f2e4c4", b="b09a78", r="c0302c", d="7a1820", y="ffde5e")), 16), "ic_colosse")
    I.save(pose(grille(FANION, dict(y="ffde5e", b="a8784a", r="c0302c", w="fff4d8", d="7a1820", n="6a4428")), 16), "ic_defis"); I.save(rune("orage", "ffe14a", 16), "ic_runes")
    I.save(pose(grille(PATTE, dict(y="f2b26a", w="ffe6c0", o="b8702c")), 16), "ic_compagnons"); I.save(grille("..kk.kk...|.kwykwyk..|.kyykyykkk|kkkkkkkkyk|kykkwykkyk|kykwyyyokk|.kkyyyyok.|..kyooyok.|..kkkkkkk.", dict(y="f2b26a", w="ffe6c0", o="b8702c")), "ami_p")


if __name__ == "__main__": tout()

#!/usr/bin/env python3
"""Compose et synthétise tout le son du jeu : aucune banque, aucun enregistrement.

python3 tools/sons.py [musique|bruits] [nom...]   -> assets/musique/*.ogg, assets/sons/*.wav
Demande numpy, scipy et ffmpeg.
"""
import functools
import os
import subprocess
import sys
from multiprocessing import Pool

import numpy as np
from scipy import signal
from scipy.io import wavfile

ICI = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SR = 44100
TAU = 2 * np.pi


def temps(d): return np.arange(int(d * SR)) / SR
def hz(m): return 440.0 * 2 ** ((m - 69) / 12)


def bruit(n, bas, haut, graine=1):
    """Souffle filtré entre deux fréquences."""
    b = np.random.default_rng(graine).standard_normal(n + 2000)
    return signal.sosfilt(signal.butter(2, [bas, min(haut, SR * .49)], "band", fs=SR, output="sos"), b)[2000:]


def bords(x, a=.004, r=.02):
    """Attaque et fin adoucies : jamais de clic."""
    x = x.copy(); na, nr = min(len(x), max(1, int(a * SR))), min(len(x), max(1, int(r * SR)))
    x[:na] *= np.linspace(0, 1, na); x[-nr:] *= np.linspace(1, 0, nr); return x


def chant(f, dur, harmo, vib=.0, vf=5.4, glisse=0., a=.06, r=.12):
    """Son tenu : harmoniques, vibrato qui s'installe, départ glissé (en demi-tons)."""
    t = temps(dur + r); v = vib * np.clip((t - .18) / .35, 0, 1) * np.sin(TAU * vf * t) + glisse * np.exp(-t / .045)
    ph = TAU * np.cumsum(f * 2 ** (v / 12)) / SR
    y = sum(h * np.sin(k * ph) for k, h in enumerate(harmo, 1) if k * f < 15000)
    return bords(y, a, r)


# ------------------------------------------------------------------ instruments
@functools.lru_cache(None)
def corde(m, dur, eclat=1., tenue=1., bend=0.):
    """Corde pincée (guzheng, pipa, basse) : chaque harmonique s'éteint à sa vitesse."""
    f = hz(m); t = temps(min(dur + .5, 3.2) * 1.); y = np.zeros_like(t); g = f * 2 ** (bend * (1 - np.exp(-t / .07)) / 12); ph = TAU * np.cumsum(g) / SR
    for k in range(1, 26):
        if k * f > 14000: break
        y += np.sin(np.pi * k * .19) / k ** (1.55 - .5 * eclat) * np.exp(-t * (1.1 + .05 * f / 60 + .32 * k ** 1.3) / tenue) * np.sin(k * np.sqrt(1 + 1.5e-4 * k * k) * ph)
    y += .10 * eclat * bruit(len(t), 1800, 7000) * np.exp(-t / .006)
    return bords(y, .0015, .25)


@functools.lru_cache(None)
def flute(m, dur, douce=False):
    f = hz(m); h = [1, .16, .10, .02] if douce else [1, .42, .24, .09, .05]
    y = chant(f, dur, h, .22, 5.0, -.8 if not douce else -.5, .07, .16); t = temps(dur + .16)[:len(y)]
    s = bruit(len(y), f * 1.4, min(f * 4.5, 12000)); return y * (1 + .06 * np.sin(TAU * 5 * t)) + bords(s, .02, .16) * (.05 + .16 * np.exp(-t / .05))


@functools.lru_cache(None)
def erhu(m, dur):
    f = hz(m); h = [(1 / k ** .9) * (.35 + np.exp(-((k * f - 900) / 520) ** 2) + .55 * np.exp(-((k * f - 2500) / 700) ** 2)) for k in range(1, 22)]
    y = chant(f, dur, h, .34, 5.7, -1.4, .09, .14); return .62 * (y + .03 * bords(bruit(len(y), 2000, 6000), .05, .14))


@functools.lru_cache(None)
def nappe(m, dur):
    return sum(chant(hz(m) * d, dur, [1, .4, .22, .1, .04], .06, 4.2, 0, min(.9, dur * .4), .9) for d in (.9965, 1.0036)) * .5


@functools.lru_cache(None)
def cuivre(m, dur):
    f = hz(m); t = temps(dur + .12); ph = TAU * np.cumsum(f * 2 ** (.1 * np.sin(TAU * 5 * t) / 12)) / SR; o = np.clip(t / .09, 0, 1) * (.75 + .25 * np.exp(-t / .3))
    return bords(sum(np.sin(k * ph) / k * o ** (.5 + .35 * k) for k in range(1, 15) if k * f < 9000), .02, .12)


@functools.lru_cache(None)
def frappe(nom):
    if nom == "grand":                         # grand tambour
        t = temps(1.1); return np.sin(TAU * (52 * t + 3.2 * (1 - np.exp(-t / .035)))) * np.exp(-t / .26) + .35 * bruit(len(t), 90, 900) * np.exp(-t / .035)
    if nom == "petit":
        t = temps(.5); return .8 * np.sin(TAU * (165 * t + 2.0 * (1 - np.exp(-t / .02)))) * np.exp(-t / .09) + .3 * bruit(len(t), 300, 3000) * np.exp(-t / .025)
    if nom == "bois":
        t = temps(.2); return (np.sin(TAU * 980 * t) + .5 * np.sin(TAU * 1490 * t)) * np.exp(-t / .022)
    if nom == "grelot":
        t = temps(.15); return .5 * bruit(len(t), 6000, 13000) * np.exp(-t / .03)
    if nom == "cymbale":
        t = temps(1.6); return bords(.6 * bruit(len(t), 3500, 14000) * np.exp(-t / .3) + .1 * sum(np.sin(TAU * f * t) for f in (3170, 4230, 5410)) * np.exp(-t / .2))
    if nom == "cloche":
        t = temps(3.0); return bords(sum(a * np.sin(TAU * 660 * r * t) * np.exp(-t / d) for r, a, d in ((1, 1, 1.2), (2.76, .5, .6), (5.4, .22, .25), (.5, .3, 1.4))), .002, .5)
    return gong(3.5)


def gong(d=3.5, f=92.):
    t = temps(d); g = np.random.default_rng(4); y = np.zeros_like(t); ph = np.cumsum(f * (1 + .03 * np.exp(-t / .25))) / SR
    for i, r in enumerate((1, 1.48, 1.98, 2.52, 3.01, 3.71, 4.22, 5.13, 6.4, 7.7, 9.1)):
        y += (1 / (1 + .35 * i)) * np.sin(TAU * r * ph + g.uniform(0, TAU)) * np.exp(-t * (.9 + .28 * i)) * (1 - np.exp(-t / (.004 + .012 * i)))
    return bords(y + .18 * bruit(len(t), 900, 5000) * np.exp(-t / .5) * (1 - np.exp(-t / .06)), .002, .6)


INSTR = {"guzheng": lambda m, d: corde(m, max(d, 1.2), 1., 1.5), "pipa": lambda m, d: corde(m, d, 1.5, .7), "basse": lambda m, d: 1.4 * corde(m, d, .1, 1.1),
         "dizi": flute, "xiao": lambda m, d: flute(m, d, True), "erhu": erhu, "nappe": nappe, "cuivre": cuivre}

# ------------------------------------------------------------------ partitions
# Une note : degré de la gamme (1 à 5), + ou - par octave, :durée en temps. Une mesure par « | », quatre temps chacune.
GAMMES = {"gong": (0, 2, 4, 7, 9), "yu": (0, 3, 5, 7, 10), "shang": (0, 2, 5, 7, 10)}
ACCORDS = {"I": (0, 7, 12, 16, 19), "vi": (-3, 4, 9, 12, 16), "IV": (-7, 0, 5, 9, 12), "V": (-5, 2, 7, 14, 19),
           "i": (0, 7, 12, 15, 19), "iv": (-7, 0, 5, 12, 15), "v": (-5, 2, 7, 10, 14), "VI": (-4, 3, 8, 12, 15), "VII": (-2, 5, 10, 12, 17), "i5": (0, 7, 12, 14, 19), "iv5": (-7, 0, 5, 12, 17)}
P = {
    "montagne": dict(bpm=94, ton=62, gamme="gong", forme="0ABA", chant=("dizi", "erhu"), arpege=("guzheng", (0, 2, 3, 4, 3, 2, 1, 2)), nappe=.5,
        A="3:1.5 4:.5 5 4|3 2:.5 1:.5 2:2|1:1.5 2:.5 3 4|5:3 _|1+:1.5 5:.5 4 3|4 3:.5 2:.5 1:2|2 3:.5 4:.5 3 2|1:3 _", a="I V IV vi I vi V I",
        B="5 1+ 2+:1.5 1+:.5|5 4 3:2|4 5 1+:1.5 5:.5|4:3 _|3+:1.5 2+:.5 1+ 5|1+ 5:.5 4:.5 3:2|2 3 4 5|4 2 1:2", b="IV I vi V IV I V I",
        tambours=dict(grand="x.......x..x....", petit="....x.......x.x.", grelot="x.x.x.x.x.x.x.x.")),
    "bambous": dict(bpm=80, ton=67, gamme="gong", forme="0ABA", chant=("xiao", "xiao"), arpege=("guzheng", (0, 3, 2, 4, 1, 3, 2, 3)), nappe=.6, octave=0,
        A="4:2 5:.5 4:.5 3|2 3 1:2|5- 1 2:1.5 3:.5|2:3 _|4:1.5 5:.5 1+ 5|4 3:.5 2:.5 3:2|2 1:.5 5-:.5 1 2|1:3 _", a="I vi IV V I vi V I",
        B="1+:2 5 4|3:.5 4:.5 5 4:2|5 4:.5 3:.5 2:2|3:3 _|1 2 3 5|4:2 3 1|2:1.5 3:.5 2 5-|1:3 _", b="IV I V vi IV I V I",
        tambours=dict(bois="..x...x...x..x..", grelot="x...x...x...x...")),
    "temple": dict(bpm=70, ton=57, gamme="yu", forme="0AB", chant=("erhu", "xiao"), arpege=("guzheng", (0, 2, 4, 3, None, 3, 2, None)), nappe=.9, octave=12,
        A="1:2 2 1|5-:3 _|1:1.5 2:.5 3 4|3:3 _|4:2 5 4|3 2 1:2|2 1:.5 5-:.5 4- 5-|1:3 _", a="i VII i iv i VI v i",
        B="1+:2 5 4|5 4:.5 3:.5 4:2|3:1.5 4:.5 3 2|1:3 _|1+ 2+ 1+ 5|4:3 3|2 3 2 5-|1:3 _", b="VI i iv i VI i VII i",
        tambours=dict(cloche="x...............", grand="x.........x.....")),
    "tombeau": dict(bpm=90, ton=62, gamme="shang", forme="0ABA", chant=("pipa", "erhu"), arpege=("basse", (0, None, 2, 0, None, 2, 1, 2)), nappe=.7,
        A="1:.5 1:.5 2:.5 3:.5 4 3|2:.5 3:.5 2:.5 1:.5 5- 1|3:.5 3:.5 4:.5 5:.5 4 3|4:3 _|1+ 5:.5 4:.5 5 4|3:.5 4:.5 3:.5 2:.5 3:2|2 1:.5 5-:.5 2 5-|1:3 _", a="i5 VII iv5 v i5 iv5 VII i5",
        B="4:2 5 1+|5:1.5 4:.5 3:2|4 3 2 3|4:3 _|1+:1.5 2+:.5 1+ 5|4 5 4:2|3 2 5- 2|1:3 _", b="i5 iv5 VII v i5 iv5 VII i5",
        tambours=dict(grand="x..x....x.......", petit="......x.....x.xx", bois="..x...x...x...x.")),
    "braises": dict(bpm=112, ton=64, gamme="yu", forme="0AABA", chant=("erhu", "dizi"), arpege=("pipa", (0, 2, 0, 3, 0, 2, 4, 2)), nappe=.7, cuivre=.35, octave=0,
        A="1 1:.5 2:.5 3 2|1:.5 5-:.5 1:3|1 1:.5 2:.5 4 3|2:.5 3:.5 4:3|5 4:.5 3:.5 4 2|3 2:.5 1:.5 2:2|1 5- 4- 5-|1:4", a="i i VI VII i iv VII i",
        B="1+:1.5 5:.5 4 5|4:3 3|3:1.5 4:.5 3 2|1:3 5-|1+ 2+ 1+ 5|5 4 5:2|4 3:.5 2:.5 3 5-|1:4", b="VI VII iv i VI VII v i",
        tambours=dict(grand="x..x..x.x..x..x.", petit="....x.......x..x", grelot="x.xxx.xxx.xxx.xx")),
    "gardien": dict(bpm=142, ton=62, gamme="yu", forme="0AABBA", chant=("erhu", "dizi"), arpege=("pipa", (0, 0, 2, 0, 0, 3, 0, 2)), nappe=.5, cuivre=.55, octave=0,
        A="1:.5 1:.5 4 3:.5 2:.5 1|5-:.5 1:.5 2 1:2|1:.5 1:.5 4 5:.5 4:.5 3|4:4|1+ 5:.5 4:.5 5 4|3:.5 4:.5 3:.5 2:.5 1:2|2 3 2:.5 1:.5 5-|1:4", a="i i VI VII i iv VII i",
        B="1+:2 2+:2|1+ 5 4:2|5:2 1+:2|4:4|3 4 5 4|1+ 5 4 3|4 5 4 2|1:4", b="VI VII i i iv VI v i",
        tambours=dict(grand="x.x...x.x.x...x.", petit="....x..x....x.xx", cymbale="x...............", grelot="x.x.x.x.x.x.x.x.")),
}


def lit(s, gamme):
    """Liste de (temps, durée, demi-tons)."""
    out, t0 = [], 0.
    for i, mes in enumerate(s.split("|")):
        t = 0.
        for tok in mes.split():
            n, _, d = tok.partition(":"); d = float(d or 1)
            if n != "_": out.append((t0 + t, d, GAMMES[gamme][int(n[0]) - 1] + 12 * (n.count("+") - n.count("-"))))
            t += d
        assert t == 4, (i, mes, t); t0 += 4
    return out


def musique(nom):
    p = P[nom]; g = np.random.default_rng(len(nom)); b = 60 / p["bpm"]; mesures = sum(4 if c == "0" else 8 for c in p["forme"]); N = int(round(mesures * 4 * b * SR)); pistes = {}

    def pose(piste, y, t, v, pan=0.):
        """Ajoute une note ; ce qui dépasse la fin revient au début : la boucle est parfaite."""
        z = pistes.setdefault(piste, np.zeros((N, 2))); i = np.arange(int(t * SR), int(t * SR) + len(y)) % N; a = (pan + 1) * np.pi / 4
        np.add.at(z, (i, 0), y * v * np.cos(a)); np.add.at(z, (i, 1), y * v * np.sin(a))
    m0, tour = 0, 0; ton = p["ton"]; oc = p.get("octave", 12)
    for c in p["forme"]:
        n = 4 if c == "0" else 8; acc = p["b" if c == "B" else "a"].split()[:n]
        if c != "0":
            dernier = c == p["forme"][-1]; lead = p["chant"][1 if c == "B" else 0]
            for t, d, s in lit(p[c], p["gamme"]):
                hu = g.normal(0, .006); v = .9 + .1 * (t % 4 == 0) + g.normal(0, .03); T = (m0 * 4 + t) * b + max(hu, 0) + .004
                if lead == "pipa" and d >= 2:              # note longue au pipa : trémolo
                    k = int(d * 4)
                    for j in range(k): pose("chant", INSTR[lead](ton + s + oc, .3), T + j * b / 4, v * (.5 + .4 * j / k), -.1)
                else: pose("chant", INSTR[lead](ton + s + oc, round(d * b * .94, 3)), T, v, -.1)
                if tour and dernier: pose("double", INSTR["guzheng"](ton + s + oc - 12, round(d * b, 3)), T + .012, .8 * v, .3)
            tour += 1
        for i, a in enumerate(acc):
            t = (m0 + i) * 4 * b; A = ACCORDS[a]; ins, motif = p["arpege"]
            for j, k in enumerate(motif):
                if k is not None: pose("arpege", INSTR[ins](ton + A[k] - (12 if ins == "basse" else 0), round(b * .5, 3)), t + j * b / 2 + abs(g.normal(0, .005)), (.95 if j % 4 == 0 else .7) + g.normal(0, .05), .35 * (1 if j % 2 else -.4))
            for q, v in ((0, 1.), (2, .7)): pose("basse", INSTR["basse"](ton + A[0] - 24 + (12 if ton + A[0] < 60 else 0), round(1.8 * b, 3)), t + q * b, v)
            for k in (1, 2, 3): pose("nappe", INSTR["nappe"](ton + A[k] - 12, round(4 * b, 3)), t, .5, (k - 2) * .6)
            if p.get("cuivre") and c != "0":
                for q, d in ((0, .75), (1.5, .4), (2, 1.6)): pose("cuivre", INSTR["cuivre"](ton + A[0] - 12, round(d * b, 3)), t + q * b, 1.)
            for f, motif in p["tambours"].items():
                if c == "0" and f in ("petit", "cymbale") and i < 2: continue
                if f == "cymbale" and i % 4: continue
                for j, x in enumerate(motif):
                    if x == "x": pose(f, frappe(f), t + j * b / 4 + abs(g.normal(0, .003)), (1. if j % 8 == 0 else .72) + g.normal(0, .05), {"petit": .2, "bois": -.45, "grelot": .4, "cloche": .3}.get(f, 0))
        m0 += n
    vol = {"chant": .8, "double": .4, "arpege": .42, "basse": .48, "nappe": .3 * p["nappe"], "cuivre": p.get("cuivre", 0) * .5, "grand": .6, "petit": .4, "bois": .16, "grelot": .09, "cymbale": .22, "cloche": .3}
    salle = {"chant": .4, "double": .35, "arpege": .3, "basse": .05, "nappe": .5, "cuivre": .3, "grand": .15, "petit": .25, "bois": .4, "grelot": .2, "cymbale": .3, "cloche": .6}
    sec, env = np.zeros((N, 2)), np.zeros((N, 2)); norme = lambda z: np.sqrt((z ** 2).mean()) + 1e-9
    ref = {"grand": .09, "petit": .05, "bois": .05, "grelot": .05, "cymbale": .06, "cloche": .07}
    for k, z in pistes.items(): z = z * (ref.get(k, .1) / norme(z)); sec += z * vol[k]; env += z * vol[k] * salle[k]
    # réverbération circulaire : la queue de la fin résonne sous le début
    t = temps(2.4); ir = np.stack([bruit(len(t), 250, 5200, s) * np.exp(-t / .5) * np.clip(t / .015, 0, 1) for s in (11, 12)], 1); ir /= np.sqrt((ir ** 2).sum(0))
    y = sec + np.stack([np.fft.irfft(np.fft.rfft(env[:, c]) * np.fft.rfft(ir[:, c], N), N) for c in (0, 1)], 1)
    y += .7 * signal.sosfilt(signal.butter(1, 2400, 'high', fs=SR, output='sos'), np.concatenate([y[-SR:], y]), axis=0)[SR:]      # de l'air pour les petits haut-parleurs
    y *= .115 / norme(y); y = np.tanh(y * 1.15) / 1.15; y *= min(1, .89 / abs(y).max())
    f = f"{ICI}/assets/musique/{nom}.ogg"; w = f"/tmp/_{nom}_{os.getpid()}.wav"; wavfile.write(w, SR, (y * 32767).astype(np.int16))
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", w, "-c:a", "libvorbis", "-q:a", "2.5", "-map_metadata", "-1", "-fflags", "+bitexact", f], check=True); os.remove(w); return f"{nom} : {N / SR:.0f} s"


# ------------------------------------------------------------------ bruitages
def souffle(d, f0, f1, milieu=.4, largeur=.6, graine=2):
    """Lame dans l'air : souffle dont la hauteur glisse, gonfle puis s'éteint."""
    n = int(d * SR); x = np.linspace(0, 1, n); f = f0 * (f1 / f0) ** x; b = np.random.default_rng(graine).standard_normal(n); ph = TAU * np.cumsum(f) / SR
    lp = signal.sosfilt(signal.butter(2, max(120, largeur * min(f0, f1) * .5), fs=SR, output="sos"), np.stack([b, b[::-1]]))
    return bords((lp[0] * np.cos(ph) + lp[1] * np.sin(ph)) * np.exp(-((x - milieu) / .22) ** 2) * 3, .005, .03)


def metal(d, f, vie, partiels=((1, 1), (2.32, .6), (3.87, .45), (5.61, .3), (8.2, .16))):
    t = temps(d); return bords(sum(a * np.sin(TAU * f * r * t + r) * np.exp(-t * (.5 + .5 * r) / vie) for r, a in partiels), .001, .03)


def coup(d, f0, f1, vie): t = temps(d); return bords(np.sin(TAU * (f1 * t + (f0 - f1) * .02 * (1 - np.exp(-t / .02)))) * np.exp(-t / vie), .001, .02)


def explose(d, haut, vie, graine=3):
    t = temps(d); b = np.random.default_rng(graine).standard_normal(len(t)); y = np.zeros_like(t)
    for f, v in ((haut, vie * .35), (haut * .4, vie * .7), (haut * .13, vie * 1.2)): y += signal.sosfilt(signal.butter(2, f, fs=SR, output="sos"), b) * np.exp(-t / v) * (haut / f) ** .45
    return bords(y, .002, .1)


def melange(*l):
    """(son, départ, volume)..."""
    n = max(int(t * SR) + len(y) for y, t, _ in l); o = np.zeros(n)
    for y, t, v in l: i = int(t * SR); o[i:i + len(y)] += y / (abs(y).max() + 1e-9) * v
    return o


def echo(y, d=.9, v=.3, graine=9):
    t = temps(d); return np.pad(y, (0, len(t))) + v * signal.fftconvolve(np.pad(y, (0, 1)), bruit(len(t), 300, 6000, graine) * np.exp(-t / (d / 5)) / np.sqrt(len(t) * .1))[:len(y) + len(t)]


def notes(ins, l, pas, v=1., d=.35): return [(INSTR[ins](m, d), i * pas, v) for i, m in enumerate(l)]


def bruits():
    G = np.random.default_rng(8); r = {}
    r["coup_jian"] = melange((souffle(.2, 1500, 4200), 0, .8), (metal(.25, 2900, .05), .05, .12))
    r["coup_baton"] = melange((souffle(.24, 420, 1100, largeur=.9), 0, 1.), (frappe("bois"), .08, .1))
    r["coup_guandao"] = melange((souffle(.34, 300, 1700, .45, .8), 0, 1.), (metal(.4, 1500, .09), .12, .13))
    r["coup_lance"] = melange((souffle(.17, 900, 3400, .3, .5), 0, 1.), (metal(.22, 3300, .04), .07, .1))
    r["coup_hache"] = melange((souffle(.4, 220, 1100, .5, .9), 0, 1.), (coup(.3, 190, 52, .1), .16, .55), (metal(.5, 1150, .12), .17, .14))
    r["coup_eventail"] = melange((souffle(.13, 700, 2300, .35, .9), 0, .9), (souffle(.12, 900, 2600, .35, .9, graine=5), .06, .6), (frappe("bois"), .02, .07))
    r["coup_croissant"] = melange((souffle(.26, 2600, 900, .45, .5), 0, .9), (metal(.35, 2200, .08), .1, .14))
    r["coup_sabre"] = melange((souffle(.14, 1400, 3800, .35), 0, .8), (souffle(.15, 1700, 4300, .4, graine=5), .07, .8), (metal(.3, 2600, .06), .1, .12))
    r["impact"] = melange((coup(.16, 260, 95, .04), 0, 1.), (explose(.13, 3800, .05), 0, .5))
    r["critique"] = melange((coup(.3, 240, 60, .09), 0, 1.), (explose(.24, 6000, .09), 0, .7), (metal(.5, 1900, .14), .005, .4))
    r["mort"] = melange((explose(.3, 1500, .13, 5), 0, .8), (coup(.25, 330, 70, .07), 0, .5))
    r["piece"] = melange((metal(.3, 2093, .1, ((1, 1), (2, .25), (3.01, .12))), 0, .7), (metal(.35, 2794, .12, ((1, 1), (2, .25), (3.01, .12))), .055, .9))
    r["griffe"] = melange((souffle(.12, 3600, 1200, .3), 0, .8), (souffle(.12, 3300, 1000, .3, graine=5), .045, .8), (coup(.16, 200, 80, .05), .02, .7))
    r["incantation"] = echo(melange(*notes("guzheng", (74, 79, 81, 86), .035, .7), (souffle(.45, 700, 3600, .6), 0, .35)), .6)
    r["feu"] = melange((explose(.75, 2600, .24, 6), 0, 1.), (coup(.5, 170, 44, .16), 0, .9))
    t = temps(.7); arcs = bruit(len(t), 1500, 12000, 3) * np.repeat(G.random(len(t) // 300 + 1) ** 3, 300)[:len(t)] * np.exp(-t / .13)
    r["foudre"] = melange((explose(.7, 9000, .16, 7), 0, .9), (arcs, 0, .8), (coup(.5, 120, 42, .2), .02, .6))
    r["lune"] = echo(melange((souffle(.55, 500, 2600, .35, 1.), 0, 1.), (metal(.9, 880, .3, ((1, 1), (1.5, .6), (2.01, .5), (3.02, .3))), .02, .35)), .6)
    r["lame"] = melange((souffle(.14, 5200, 1500, .5), 0, .6), (metal(.4, 2350, .1), .1, .5), (coup(.14, 220, 90, .035), .1, .6))
    eclats = [(metal(.35, float(f), .07, ((1, 1), (2.7, .5), (5.1, .25))), float(d), float(v)) for f, d, v in zip(G.uniform(1700, 5200, 16), np.sort(G.uniform(.0, .75, 16)), G.uniform(.2, .55, 16))]
    r["glace"] = echo(melange((souffle(.8, 900, 6500, .25, 1.2), 0, .7), (explose(.35, 7000, .12, 8), .28, .7), (coup(.4, 150, 55, .12), .28, .6), *eclats), .7)
    t = temps(2.5); o = np.clip(t / .5, 0, 1) * np.clip((2.5 - t) / .4, 0, 1)
    grave = sum(np.sin(TAU * f * t + 1.6 * np.sin(TAU * .9 * t + k)) for k, f in enumerate((55, 58.3, 82.4, 110.7))) * (.7 + .3 * np.sin(TAU * 3.6 * t)); mages = bruit(len(t), 500, 1500, 5) * (.5 + .5 * np.sin(TAU * 3.6 * t))
    r["ombre"] = melange((bords(grave * o), 0, .75), (bords(mages * o), 0, .3), (explose(.9, 1800, .3, 9), 2.0, .8), (coup(.8, 130, 38, .25), 2.0, .8))
    r["chute"] = echo(melange((coup(.7, 150, 40, .25), 0, 1.), (gong(1.8, 70), 0, .5), *notes("erhu", (69, 65, 62), .24, .35, .24)), .5)
    r["retour"] = echo(melange((souffle(.8, 400, 3000, .6, 1.), 0, .4), *notes("guzheng", (62, 69, 74, 78, 81), .06, .7)), .8)
    r["gardien"] = melange((gong(3.2), 0, 1.), (frappe("grand"), 0, .9), (frappe("grand"), .28, .5), (frappe("grand"), .42, .8))
    r["victoire"] = echo(melange(*notes("dizi", (74, 78, 81), .11, .45, .1), (flute(86, .5), .33, .55), *notes("guzheng", (62, 69, 74, 78), .11, .6), (frappe("petit"), 0, .5), (frappe("grand"), .33, .6), (frappe("cymbale"), .33, .25)), .7)
    r["echec"] = echo(melange(*notes("erhu", (69, 67, 62), .2, .6, .2), (frappe("grand"), 0, .6)), .6)
    r["niveau"] = echo(melange(*notes("guzheng", (69, 74, 76, 81), .06, .7), (frappe("cloche"), .2, .2)), .6)
    r["lettre"] = echo(melange(*notes("pipa", (74, 76, 78, 81, 86), .05, .6), (metal(.8, 1760, .3, ((1, 1), (2.76, .4), (5.4, .2))), .25, .35), (frappe("petit"), .25, .5)), .6)
    r["percee"] = echo(melange((gong(2.6, 110), .3, .7), (frappe("grand"), .3, .9), (souffle(.6, 300, 3500, .8, 1.), 0, .5), *[(INSTR["dizi"](m, .5), .3 + .13 * i, .4) for i, m in enumerate((74, 81, 86))], *[(INSTR["guzheng"](m, 1.), .3 + .05 * i, .5) for i, m in enumerate((50, 62, 66, 69, 74, 78, 81, 86))]), .9)
    r["recompense"] = echo(melange(*notes("guzheng", (74, 78, 81, 86, 90), .055, .7), (metal(.6, 2349, .2, ((1, 1), (2, .3), (3.01, .15))), .22, .35)), .6)
    r["achat"] = melange((metal(.18, 1568, .06, ((1, 1), (2, .3))), 0, .5), (coup(.1, 420, 210, .03), 0, .7), (metal(.22, 2349, .07, ((1, 1), (2, .3))), .05, .5))
    r["toucher"] = melange((frappe("bois"), 0, .7), (coup(.05, 500, 300, .012), 0, .5))
    r["ouvrir"] = melange((souffle(.16, 1200, 3400, .5, 1.1), 0, .6), (frappe("bois"), .03, .25))
    r["fermer"] = melange((souffle(.14, 2800, 1000, .4, 1.1), 0, .6))
    r["porter"] = melange((metal(.35, 1250, .08), .02, .5), (coup(.12, 300, 120, .035), 0, .8), (souffle(.12, 900, 2600), 0, .4))
    r["invocation"] = echo(melange((souffle(.7, 350, 4200, .7, 1.), 0, .5), *notes("guzheng", (62, 64, 66, 69, 71, 74, 76, 78, 81, 83, 86), .045, .5), (frappe("cloche"), .5, .3)), .8)
    r["rare"] = echo(melange((metal(1.2, 1175, .5, ((1, 1), (2, .4), (3.01, .3), (4.2, .15))), 0, .5), *notes("dizi", (81, 86, 90), .09, .4, .15), (gong(1.8, 146), 0, .4)), .9)
    # pouvoirs ajoutés et pouvoirs propres
    t = temps(1.5); vent = bruit(len(t), 260, 1500, 11) * (.55 + .45 * np.sin(TAU * 2.6 * t)) + .5 * bruit(len(t), 1200, 4200, 12) * (.5 + .5 * np.sin(TAU * 2.6 * t + 1.2))
    r["vent"] = melange((bords(vent, .2, .6), 0, 1.), (souffle(1.0, 300, 1500, .4, 1.1), 0, .5))
    r["vague"] = echo(melange((bords(bruit(int(1.3 * SR), 180, 2600, 13) * np.linspace(0, 1, int(1.3 * SR)) ** 1.5, .1, .5), 0, .8), (explose(.8, 4200, .3, 14), .75, .9), (coup(.6, 120, 45, .2), .75, .6)), .6)
    r["seisme"] = melange((explose(1.1, 1300, .4, 15), 0, .8), (coup(1.0, 110, 30, .34), 0, 1.), (explose(.4, 3000, .1, 16), .22, .35), (explose(.4, 2500, .1, 17), .4, .25))
    r["signature"] = echo(melange((souffle(.5, 260, 3800, .7, 1.1), 0, .6), (gong(1.8, 123), .3, .6), (frappe("grand"), .3, .9), *[(INSTR["pipa"](m, .4), .3 + .035 * i, .45) for i, m in enumerate((62, 69, 74, 81))]), .7)
    r["soin"] = echo(melange(*notes("guzheng", (69, 73, 76, 81, 85), .07, .55), *notes("xiao", (81,), .1, .35, .6)), .9)
    r["tictac"] = echo(melange(*[(frappe("bois"), .16 * i, .5 + .1 * (i % 2)) for i in range(4)], (metal(1.0, 1318, .4, ((1, 1), (2.76, .4), (5.4, .2))), .64, .7)), .6)
    return r


def ecrit(nom, y):
    y = signal.resample_poly(y, 1, 2); q = np.where(abs(y) > abs(y).max() * .002)[0]; y = bords(y[:q[-1] + 1], .001, .01); y = y / abs(y).max() * .89
    wavfile.write(f"{ICI}/assets/sons/{nom}.wav", SR // 2, (y * 32767).astype(np.int16)); return f"{nom} {len(y) * 2 / SR:.2f} s"


if __name__ == "__main__":
    a = sys.argv[1:]; os.makedirs(ICI + "/assets/sons", exist_ok=True); os.makedirs(ICI + "/assets/musique", exist_ok=True)
    if not a or a[0] == "bruits":
        print(", ".join(ecrit(n, y) for n, y in bruits().items() if not a[1:] or n in a[1:]))
    if not a or a[0] == "musique":
        with Pool(min(4, os.cpu_count())) as p: print(", ".join(p.imap(musique, a[1:] or P)))

"""Bestiaire à aplats : jiangshi, esprit-renard, guerrier de terre cuite, Roi-Démon Taureau."""
from hero import *

DEAD = ramp("0d1214", "34504e", "527470", "7ea292", "b0ccb0")
QING = ramp("0d0a14", "1e2036", "2c3150", "444c74", "646e98")
MAROON = ramp("180810", "481420", "6c2028", "983430", "c45a44")
NAIL = ramp("1c1418", "8a7a70", "b4a48c", "dcd0b0", "fbf4dc")
FOX = ramp("1a0a0c", "6c281c", "9c4020", "cc682c", "f09c4c")
FOXW = ramp("20141c", "9c8488", "c4b0a8", "ece0d0", "ffffff")
SPIRIT = ramp("0c1848", "1c4cc0", "2c84ec", "68ccff", "e8ffff")
CLAY = ramp("180e0c", "5c3828", "80523a", "ac7a54", "d4a678")
CLAYD = ramp("140c0c", "3c2620", "583a2e", "785240", "987054")
IRON = ramp("0c0a10", "24222e", "383642", "54525e", "7e7c86")
BRONZE = ramp("180e0a", "5a3c1c", "86602a", "b88c40", "e8c878")
HIDE = ramp("14080a", "481a1c", "702824", "a04030", "cc6848")
MANE = ramp("0c080a", "1c1416", "2a2022", "3e3030", "5c4844")
HORN = ramp("1c1412", "6c5848", "9c8468", "ccb68c", "f4e8c4")
EMBER = ramp("2c0808", "8c2014", "d04c1c", "ff9834", "ffe48c")
MUZZLE = ramp("140808", "5c3028", "844c3a", "b07858", "d8a47c")


def jiangshi(sq=0.0, up=0.0, arm=0.0, sway=0.0, p=0.0):
    c = Flat(96, 84, 42, 76)
    y = -up; h = 1 - sq; s = sway * .7
    for x, dk in ((-5, 1), (4, 0)):
        c.poly([(x - 3, y - 6), (x + 3, y - 6), (x + 3, y - 3.4), (x + 6, y - 2), (x + 6, y + .4), (x - 3, y + .4)], BOOT, dark=dk)
    c.limb([(-6, y - 40 * h), (-11 + s, y - 28), (-11 + s * 2, y - 14)], [2.6, 2.3, 1.6], INK, hi=0)      # natte
    c.ell(-11 + s * 2, y - 12, 1.8, 2.2, RED, hi=0)
    hip = y - 5
    m = c.poly([(-6, y - 29 * h), (7, y - 29 * h), (10, y - 17 * h), (12 + s, hip), (9 + s, hip + 2.4), (6 + s, hip - .6), (2 + s, hip + 2), (-2 + s, hip - .6), (-6 + s, hip + 2.4), (-11 + s, hip - 1), (-10, y - 17 * h)], QING, sh=4)
    c.stroke([(-10.4 + s, hip - 4), (11.6 + s, hip - 4)], "b88c40", m); c.stroke([(-10.4 + s, hip - 3), (11.6 + s, hip - 3)], "5a3c1c", m)
    c.stroke([(1, y - 28 * h), (2 + s * .5, hip - 5)], "1e2036", m)
    q = round(y - 18 * h)
    c.poly([(-3, q - 4), (6, q - 4), (6, q + 5), (-3, q + 5)], BRONZE, sh=1, hi=1); c.art(-1, q - 1, [".rrr.", "rrrrr", ".r.r."], {"r": "8c2028"})
    for dy, dk in ((-2.4, 1), (1.4, 0)):                    # bras tendus
        sy = y - 25 * h + dy; ex, ey = 20 + arm * 6 - dk * 2, sy + arm * 5
        c.poly([(-2, sy - 3.4), (7, sy - 4), (ex, ey - 4), (ex + 1, ey + 4), (ex - 2, ey + 6), (ex - 4, ey + 4.4), (8, sy + 5), (-1, sy + 4)], QING, dark=dk, hi=1 - dk)
        c.poly([(ex - 1, ey - 4), (ex + 1.6, ey - 4), (ex + 2, ey + 4), (ex - 1, ey + 5.6)], RED, dark=dk, sh=1, hi=0)
        c.limb([(ex + 2, ey), (ex + 6, ey + .4)], [2.6, 2.8], DEAD, dark=dk, hi=1 - dk)
        for g in (-2, .4, 2.6): c.lock([(ex + 7, ey + g), (ex + 10, ey + g + .4), (ex + 14 + arm * 2, ey + g + 2.4)], 1.2, NAIL, hi=0, sh=0)
    H = round(y - 38 * h); x0 = 2
    c.curve([(x0 - 9, H - 6), (x0 + 6, H - 8), (x0 + 11, H - 2), (x0 + 10, H + 5), (x0 + 5, H + 10), (x0 - 3, H + 9), (x0 - 9, H + 4)], DEAD, sh=3, hi=2)
    c.ell(x0 - 8, H + 1, 2.2, 3, DEAD, hi=0)
    c.art(x0 - 4, H - 3, ["kkkk....kkkk", "krrk....krrk", "krwk....krwk", ".kk......kk.", "............", ".s........s.", ".kkkkkkkkkk.", ".kwkkwwkkwk.", "..kkkkkkkk.."], {"k": "101a1c", "r": "d8342c", "w": "ffe48c", "s": "34504e"})
    # coiffe
    c.poly([(x0 - 14, H - 6), (x0 - 11, H - 10), (x0 + 11, H - 11), (x0 + 15, H - 7), (x0 + 11, H - 4.4), (x0, H - 5.4), (x0 - 10, H - 3)], INK, sh=2)
    c.curve([(x0 - 9, H - 9), (x0 - 6, H - 16), (x0 + 1, H - 18), (x0 + 7, H - 16), (x0 + 9, H - 10), (x0, H - 8.4)], MAROON, sh=3)
    c.ell(x0 + .5, H - 19.6, 2, 2, GOLD, sh=1, hi=1)
    t = round(s + arm * 1.6)                                 # talisman
    c.poly([(x0 + 1, H - 8), (x0 + 6, H - 8), (x0 + 6 + t * .5, H), (x0 + 6 + t, H + 6), (x0 + 1 + t, H + 6), (x0 + 1 + t * .5, H)], PAPER, sh=1, hi=0)
    c.art(x0 + 2, H - 6, ["rrr", ".r.", "rrr"], {"r": "a82824"}); c.art(x0 + 2 + round(t * .5), H - 1, [".r.", "rrr", "r.r"], {"r": "a82824"}); c.art(x0 + 2 + t, H + 4, [".r."], {"r": "a82824"})
    return c.image()


def fox(p=0.0, bite=0.0, pre=0.0):
    c = Flat(108, 76, 54, 68)
    g = sin(p); y = -16 - max(0, g) * 5 + pre * 3; st = cos(p) * 9; bx = bite * 8 - pre * 4
    for k, (a, l) in enumerate(((64, 27), (38, 30), (12, 27))):      # trois queues
        w = sin(p + k * 1.1) * 8; P = []
        for i in range(6):
            t = i / 5; q = radians(180 - a - w * t + 20 * sin(t * 3.1)); P.append((bx - 12 + cos(q) * l * t, y - 3 - sin(q) * l * t))
        c.limb(P, [1.6, 3, 4.4, 5, 4, 1], FOX, dark=int(k == 0), sh=3, hi=1)
        c.limb([(P[3][0] * .4 + P[4][0] * .6, P[3][1] * .4 + P[4][1] * .6), P[4], P[5]], [4.2, 3.8, .8], FOXW, line=False, sh=2, hi=0)
        c.limb([P[5], (P[5][0] - .4, P[5][1] - 4)], [2.2, .6], SPIRIT, sh=0, hi=1)
    for x, q, dk in ((9, -st, 1), (-10, st, 1), (11, st, 0), (-8, -st, 0)):
        li = max(0, q * .4); bk = x < 0; kx, ky = bx + x + q * .5 + (-3 if bk else 1.5), y + 9 - li
        c.limb([(bx + x, y + 3), (kx, ky)], [4 if bk else 3.2, 2.4], FOX, dark=dk, hi=0)
        c.limb([(kx, ky), (bx + x + q, -2.4 - li), (bx + x + q + 2.4, -1 - li)], [2.2, 1.8, 1.6], INK, dark=dk, hi=0)
    c.curve([(bx - 15, y - 3), (bx - 7, y - 6), (bx + 3, y - 6), (bx + 11, y - 9), (bx + 15, y - 3), (bx + 12, y + 6), (bx + 3, y + 3), (bx - 5, y + 3), (bx - 13, y + 6)], FOX, sh=3, hi=2)
    c.shag([(bx + 8, y - 4), (bx + 15, y - 5), (bx + 15, y + 4), (bx + 11, y + 9), (bx + 7, y + 3)], FOXW, amp=1.6, step=4, line=False, sh=2, hi=0)
    x0, H = round(bx + 18 + bite * 3), round(y - 11 + pre * 3 + bite * 3)
    for e, dk in ((-6, 1), (3, 0)):
        c.poly([(x0 + e - 3, H - 4), (x0 + e - 3, H - 16), (x0 + e + 1, H - 13), (x0 + e + 5, H - 5)], FOX, dark=dk, sh=2); c.poly([(x0 + e - 1, H - 6), (x0 + e - 1.4, H - 12), (x0 + e + 2, H - 6)], INK, line=False, flat=1)
    c.curve([(x0 - 9, H - 3), (x0 - 2, H - 8), (x0 + 6, H - 6), (x0 + 9, H), (x0 + 5, H + 7), (x0 - 5, H + 7), (x0 - 10, H + 3)], FOX, sh=2, hi=2)
    if bite: c.poly([(x0 + 3, H + 4), (x0 + 15, H + 5), (x0 + 12, H + 6 + 7 * bite), (x0 + 2, H + 6 + 5 * bite)], MAROON, sh=0, hi=0); c.poly([(x0 + 1, H + 5 + 5 * bite), (x0 + 12, H + 4 + 7 * bite), (x0 + 11, H + 7 + 7 * bite), (x0 + 1, H + 8 + 5 * bite)], FOXW, sh=1, hi=0)
    c.poly([(x0 + 2, H - 2), (x0 + 9, H - 1), (x0 + 16, H + 2), (x0 + 16, H + 5), (x0 + 4, H + 6.4)], FOX, sh=0, hi=1)
    c.poly([(x0 - 6, H + 3), (x0 + 3, H + 2.4), (x0 + 15, H + 4), (x0 + 13, H + 6.4), (x0 + 3, H + 7), (x0 - 4, H + 8)], FOXW, line=False, sh=1, hi=0)
    if bite: c.art(x0 + 6, H + 7, ["w..w", "w..w"], {"w": "ffffff"})
    c.art(x0 + 14, H + 1, ["kkk", "kkk", ".k."], {"k": "0d0a12"})
    c.art(x0 - 3, H - 4, ["rr.....r", ".kkk.kk.", "..kbk.bk", "...kk.k."], {"k": "1a0a0c", "b": "68ccff", "r": "a82824"})
    return c.image()


def clay(p=0.0, arm=0.0, lean=0.0):
    c = Flat(116, 88, 48, 80)
    b = abs(sin(p)) * 1.8; y = -18 - b; l = sin(p) * 7; lean += 2.5; s = sin(p + .6)
    c.poly([(lean - 7, y - 16), (lean + 1, y - 16), (-5 + s, y + 6), (-8 + s, y + 11), (-11 + s, y + 6), (-15 + s * 2, y + 10), (-15, y - 4)], MAROON, dark=0, sh=4, hi=0)
    a = radians(72 - arm * 104); hx_, hy = 13 + lean + arm * 6, y - 6 + arm * 2
    P = lambda f, g: (hx_ + cos(a) * f - sin(a) * g, hy - sin(a) * f - cos(a) * g)
    c.limb([P(-6, 0), P(3, 0)], [1.4, 1.4], WOOD, hi=0)
    c.poly([P(4, -2), P(15, -3), P(27, -2.4), P(34, 4), P(27, 5), P(24, 3.4), P(20, 4.4), P(12, 3), P(4, 2.2)], STEEL, flat=3); c.poly([P(4, .4), P(16, .4), P(27, 1.6), P(34, 4), P(27, 5), P(24, 3.4), P(20, 4.4), P(12, 3), P(4, 2.2)], STEEL, flat=2, line=False); c.stroke([P(7, -1.6), P(26, -1.4)], "eef6fa")
    c.limb([P(3.4, 3.4), P(3.4, -3.4)], [1.5, 1.5], BRONZE, sh=1, hi=1); c.ell(*P(-7, 0), 2, 2, BRONZE, sh=1, hi=0)
    for x, q, dk in ((-5, -l, 1), (5, l, 0)):
        li = max(0, q) * .45; kx, ky = x + q * .6 + 2, (y - 5) / 2 - li
        c.limb([(x + lean * .3, y), (kx, ky)], [4.6, 4.4], CLAYD, dark=dk, hi=1 - dk); c.limb([(kx, ky + 1), (x + q, -4 - li)], [3.4, 3], CLAY, dark=dk, hi=0)
        c.poly([(x + q - 3.4, -5 - li), (x + q + 3.4, -5 - li), (x + q + 7, -2 - li), (x + q + 7, .4 - li), (x + q - 3.4, .4 - li)], BOOT, dark=dk, sh=1, hi=1 - dk)
    c.limb([(-8 + lean, y - 13), (-13 + lean * .5, y - 6)], [4, 3.6], CLAY, dark=1, hi=0); c.limb([(-13 + lean * .5, y - 6), (-11 - l * .3, y + 1)], [3.4, 3], CLAYD, dark=0, hi=0); c.ell(-10.6 - l * .32, y + 3, 3, 2.8, CLAY, dark=0, hi=0)
    m = c.poly([(-9, y - 2), (9.6, y - 2), (12, y + 6), (8, y + 8), (4, y + 6), (0, y + 9), (-4, y + 6), (-8, y + 8), (-12, y + 5)], CLAYD, sh=3, hi=0)
    for u in (-6, -1, 4, 9): c.stroke([(u * .8, y), (u, y + 7)], "3c2620", m)
    m = c.curve([(-9 + lean, y - 16), (9 + lean, y - 17), (10.6 + lean * .7, y - 8), (9, y + .6), (-9, y + .6), (-10 + lean * .7, y - 8)], CLAY, sh=4, hi=2)
    for v in (-10, -5): c.stroke([(-10 + lean * .6, y + v), (0 + lean * .6, y + v + 1), (11 + lean * .6, y + v)], "5c3828", m)
    for u in (-5, 0, 5): c.stroke([(u + lean, y - 14), (u + lean * .4, y)], "80523a", m)
    for q in ([(-6, -14), (-4, -11), (-5, -8), (-2, -5)],): c.stroke([(lean * .8 + u, y + v) for u, v in q], "ff9834", m); c.stroke([(lean * .8 + u - 1, y + v) for u, v in q], "180e0c", m)
    c.poly([(-9.4, y - 2.6), (10, y - 2.6), (10, y + 1), (-9.4, y + 1)], RED, sh=1, hi=0); c.ell(1.5, y - .8, 3, 2.6, BRONZE, sh=1, hi=1)
    c.poly([(-7 + lean, y - 18), (8 + lean, y - 18.6), (6 + lean, y - 13.6), (1 + lean, y - 12), (-5 + lean, y - 14)], RED, sh=2, hi=0)
    H = round(y - 24); x0 = round(lean * 1.15 + 1.5)
    c.curve([(x0 - 8, H - 6), (x0 + 5, H - 8), (x0 + 10, H - 2), (x0 + 9, H + 4), (x0 + 4, H + 8.6), (x0 - 3, H + 8), (x0 - 8, H + 3)], CLAY, sh=2, hi=0)
    c.poly([(x0 - 10, H + 3), (x0 - 10.4, H - 6), (x0 - 4, H - 11), (x0 + 5, H - 11), (x0 + 10.4, H - 6), (x0 + 10, H - 3), (x0 + 3, H - 5), (x0 - 4, H - 4), (x0 - 6, H + 2)], CLAYD, sh=2, hi=1)
    c.ell(x0 - 1, H - 13.4, 4.4, 4.2, CLAYD, sh=2, hi=1); c.limb([(x0 - 4.6, H - 10.4), (x0 + 3, H - 10.8)], [1.4, 1.4], RED, sh=0, hi=0)
    c.lock([(x0 - 5, H - 10.4), (x0 - 10, H - 9), (x0 - 14 + s, H - 5)], 1.6, RED, hi=0)
    c.art(x0 - 3, H - 3, ["kkk....kkk.", ".kkk..kkk..", ".kofk.kofk.", "..kk...kk..", "...........", ".kkkk.kkkk.", "kk..kkk..kk", ".....k.....", ".....k....."], {"k": "180e0c", "o": "ff9834", "f": "ffe48c"})
    c.art(x0 - 7, H - 2, ["k..", "ok.", ".ok", ".k.", "ok."], {"k": "180e0c", "o": "ff9834"})
    c.limb([(9 + lean, y - 13), (13 + lean, y - 9)], [4.2, 3.8], CLAY, hi=1); c.limb([(13 + lean, y - 9), (hx_ - .6, hy)], [3.6, 3], CLAYD, hi=1)
    for x, dk in ((-9, 1), (9, 0)):
        m = c.curve([(x + lean - 6, y - 12), (x + lean - 4, y - 18), (x + lean + 4, y - 18.6), (x + lean + 6, y - 12.6), (x + lean, y - 9)], CLAY, dark=dk, sh=2, hi=1 - dk); c.stroke([(x + lean - 6, y - 14), (x + lean + 6, y - 14.4)], "5c3828", m)
    c.ell(hx_, hy, 3, 2.9, CLAY, sh=1, hi=1)
    return c.image()


def bull(p=0.0, arm=0.0, roar=0.0, crouch=0.0):
    c = Flat(250, 184, 106, 170)
    b = abs(sin(p)) * 3; y = -42 - b + crouch; l = sin(p) * 9; cx = arm * 6 + 3; w = sin(p + .8) * 3
    # cape en lambeaux
    c.poly([(cx - 24, y - 42), (cx + 20, y - 42), (29 + w, y - 4), (32 + w * 1.4, -12), (25 + w, -17), (21 + w, -7), (14 + w, -14), (6 + w, -6), (-2 + w, -13), (-11 + w, -4), (-19 + w, -12), (-28 + w * 1.4, -5), (-30 + w, -16), (-37 + w * 1.4, -12), (-34, y - 8)], MAROON, sh=5, hi=0)
    for u in (-24, -12, 0, 12): c.stroke([(cx + u * .8, y - 20), (u * 1.2 + w, -14)], "481420")
    ang = 74 - arm * 100; a = radians(ang); hx_, hy = cx + 38 + arm * 12, y - 17 + arm * 6 - max(0, -arm) * 21
    P = lambda f, g: (hx_ + cos(a) * f - sin(a) * g, hy - sin(a) * f - cos(a) * g)
    c.limb([P(-48, 0), P(31, 0)], [2.3, 2.3], LACQ, sh=2, hi=1)
    c.limb([P(-52, 0), P(-45, 0)], [2, 3.2], BRONZE)
    for k in (-3, 0, 3): c.lock([P(27, 0), (P(27, 0)[0] + k * .6, P(27, 0)[1] + 8), (P(27, 0)[0] + k + w * .4, P(27, 0)[1] + 15)], 2.8, RED, hi=0)
    top = [P(31, -4), P(40, -9), P(52, -8.6), P(65, -2), P(74, 8), P(79, 17)]
    low = [P(70, 13), P(65, 17), P(60, 11), P(55, 18), P(49, 10), P(44, 16), P(40, 8), P(31, 4.4)]
    mid = [P(70, 9), P(60, 2), P(50, -1), P(40, -2), P(31, 0)]
    c.poly(top + low, STEEL, flat=2); c.poly(top + mid, STEEL, flat=3, line=False); c.stroke([P(41, -7.6), P(52, -7), P(64, -1), P(73, 8)], "eef6fa"); c.stroke([P(38, 1), P(48, 3), P(56, 6), P(64, 9)], "ff9834"); c.stroke([P(48, 3), P(50, 8)], "d04c1c"); c.stroke([P(56, 6), P(57, 11)], "d04c1c")
    c.ell(*P(31, 0), 4.6, 4.6, BRONZE, sh=2, hi=1); c.ell(*P(31, 0), 1.6, 1.6, EMBER, line=False, flat=3)
    # jambes
    for x, q, dk in ((-13, -l, 1), (13, l, 0)):
        li = max(0, q) * .6; X = x + q
        c.limb([(x * .8, y), (x + q * .5 + 2, y / 2 - li)], [11, 10.4], PANT, dark=dk, hi=2 * (1 - dk))
        m = c.poly([(X - 8, -24 - li), (X, -28 - li), (X + 8, -24 - li), (X + 8.6, -7 - li), (X - 8, -7 - li)], IRON, dark=dk, sh=3, hi=2 * (1 - dk)); c.stroke([(X - 8, -22 - li), (X, -25 - li), (X + 8, -22 - li)], "b88c40" if not dk else "86602a", m); c.stroke([(X - 8, -9 - li), (X + 8, -9 - li)], "b88c40" if not dk else "86602a", m)
        c.poly([(X, -21 - li), (X + 3, -17 - li), (X, -12 - li), (X - 3, -17 - li)], BRONZE, dark=dk, sh=1, hi=0)
        c.poly([(X - 8.6, -8 - li), (X + 8, -8 - li), (X + 13, -3 - li), (X + 12, .4 - li), (X - 8.6, .4 - li)], MANE, dark=dk, sh=2, hi=1); c.stroke([(X + 4, -1 - li), (X + 2, -6 - li)], "0c080a")
    # bras gauche
    fx, fy = cx - 40 - arm * 5, y - 7 - arm * 8 - roar * 13; ex, ey = cx - 38, y - 22 - roar * 4
    c.limb([(cx - 25, y - 35), (ex, ey)], [10.6, 9], HIDE, dark=1, sh=4, hi=1); c.limb([(ex, ey), (fx, fy)], [8.4, 7], HIDE, dark=1, sh=3, hi=0)
    m = c.limb([(ex * .4 + fx * .6, ey * .4 + fy * .6), (fx, fy - 1)], [8.8, 8], IRON, sh=3, hi=1); c.limb([(fx - 7.6, fy + .4), (fx + 7.6, fy)], [1.4, 1.4], BRONZE, hi=0)
    c.curve([(fx - 7, fy + 2), (fx + 6, fy + 1.4), (fx + 8, fy + 7), (fx + 4, fy + 12), (fx - 4, fy + 12), (fx - 8, fy + 7)], HIDE, dark=1, sh=2, hi=1)
    for k in (-3, 0, 3): c.stroke([(fx + k, fy + 7), (fx + k, fy + 11)], "14080a")
    # torse
    m = c.curve([(cx - 27, y - 42), (cx + 25, y - 42), (cx + 27, y - 24), (18, y), (-18, y), (cx - 28, y - 24)], HIDE, sh=5, hi=0)
    for sx in (-1, 1): c.curve([(cx + sx * 1.6, y - 38), (cx + sx * 17, y - 40), (cx + sx * 22, y - 32), (cx + sx * 14, y - 25), (cx + sx * 1.6, y - 26)], HIDE, sh=3, hi=2)
    m = c.poly([(cx - 23, y - 23), (cx - 9, y - 21), (cx, y - 17), (cx + 9, y - 21), (cx + 22, y - 23), (20, y + 3), (-20, y + 3)], IRON, sh=5, hi=2)
    for v in (-14, -7): c.stroke([(cx - 24, y + v - 2), (cx, y + v + 2), (cx + 24, y + v - 2)], "0c0a10", m)
    for u in (-15, -8, 8, 15): c.stroke([(cx + u, y - 20), (u * .9, y + 3)], "24222e", m)
    c.limb([(cx - 23, y - 23.6), (cx - 9, y - 21.6), (cx, y - 17.6), (cx + 9, y - 21.6), (cx + 22, y - 23.6)], [1.5] * 5, BRONZE, sh=1, hi=1)
    mx, my = round(cx * .7), round(y - 9)
    c.shag([(mx - 7, my - 6), (mx, my - 9), (mx + 7, my - 6), (mx + 8, my + 3), (mx, my + 8), (mx - 8, my + 3)], BRONZE, amp=1.8, step=5, sh=2, hi=2)
    c.art(mx - 5, my - 4, ["kkk.....kkk", ".kkk...kkk.", "..ok...ok..", ".....k.....", "....kkk....", ".kkkkkkkkk.", ".kwkwkwkwk.", "..kkkkkkk.."], {"k": "180e0a", "o": "ff9834", "w": "f4e8c4"})
    # tassettes, pagne, ceinture
    for x in (-14, 14):
        m = c.poly([(x - 9, y + 1), (x + 9, y + 1), (x + 10 + l * .2 + w * .3, y + 17), (x + l * .2 + w * .3, y + 20), (x - 10 + l * .2 + w * .3, y + 17)], IRON, sh=3, hi=1); c.stroke([(x - 10, y + 9), (x, y + 11), (x + 10, y + 9)], "0c0a10", m); c.stroke([(x - 10 + w * .3, y + 16), (x + w * .3, y + 18), (x + 10 + w * .3, y + 16)], "b88c40", m)
    c.poly([(-5.4, y + 1), (6.4, y + 1), (8 + w * .5, y + 20), (4 + w * .6, y + 26), (1 + w * .6, y + 22), (-3 + w * .6, y + 27), (-7 + w * .5, y + 19)], RED, sh=3, hi=1); c.stroke([(0, y + 6), (.6 + w * .5, y + 20)], "5c1420")
    c.limb([(-20, y + 1), (0, y + 3), (20, y + 1)], [3.2, 3.6, 3.2], BRONZE, sh=2, hi=1)
    for u in range(-18, 20, 5): c.stroke([(u - 1, y + 4), (u + 1.6, y - 1)], "5a3c1c")
    # crinière
    H = round(y - 50 - roar * 2); h0 = round(cx + 4 + arm * 3)
    for k in range(9):
        t = pi * (1.22 - k / 8 * 1.44); r = 27 + (k % 2) * 5 + sin(w + k)
        c.lock([(h0 + cos(t) * 7, H + 3 - sin(t) * 7), (h0 + cos(t + .1) * r * .62, H + 4 - sin(t + .1) * r * .55), (h0 + cos(t) * r, H + 7 - sin(t) * r * .75)], 7.4, MANE, sh=2, hi=1)
    def pauldron(sx, dk):
        X = cx + sx * 31
        for k in (-1, 0, 1): c.lock([(X + k * 7, y - 41), (X + k * 8 + sx * 2, y - 48), (X + k * 9 + sx * 6, y - 55 + abs(k) * 4)], 3.6, HORN, dark=dk, sh=1, hi=1 - dk)
        m = c.curve([(X - 14, y - 32), (X - 11, y - 42), (X, y - 46), (X + 11, y - 42), (X + 14, y - 32), (X + 8, y - 27), (X - 8, y - 27)], IRON, dark=dk, sh=4, hi=2)
        for v in (-37, -32): c.stroke([(X - 14, y + v), (X, y + v + 4), (X + 14, y + v)], "0c0a10", m)
        c.stroke([(X - 13, y - 30), (X, y - 26), (X + 13, y - 30)], "b88c40", m); c.stroke([(X - 12, y - 29), (X, y - 25), (X + 12, y - 29)], "86602a", m)
        c.poly([(X, y - 43), (X + 3.4, y - 38), (X, y - 34), (X - 3.4, y - 38)], BRONZE, dark=dk, sh=1, hi=1); c.art(round(X) - 1, round(y) - 39, ["oo", "oo"], {"o": "ff9834"})
    pauldron(-1, 1)
    # cornes
    for sx, dk in ((-1, 1), (1, 0)):
        c.limb([(h0 + sx * 10, H - 9), (h0 + sx * 23, H - 12), (h0 + sx * 33, H - 21), (h0 + sx * 34, H - 32), (h0 + sx * 29, H - 43)], [5.8, 5.4, 4.2, 2.8, .7], HORN, dark=dk, sh=2, hi=1)
        for q in (15, 20): c.limb([(h0 + sx * q, H - 16), (h0 + sx * q, H - 6)], [1.1, 1.1], BRONZE, dark=dk, sh=0, hi=0)
        c.poly([(h0 + sx * 11, H - 4), (h0 + sx * 22, H - 5), (h0 + sx * 25, H - 1), (h0 + sx * 18, H + 3), (h0 + sx * 11, H + 3)], HIDE, dark=dk, sh=2, hi=1)
    # tête
    c.curve([(h0 - 11, H - 13), (h0 + 11, H - 13), (h0 + 15, H - 4), (h0 + 11, H + 8), (h0 - 11, H + 8), (h0 - 15, H - 4)], HIDE, sh=4, hi=2)
    if roar:
        c.poly([(h0 - 8, H + 11), (h0 + 9, H + 11), (h0 + 8, H + 19 + roar * 7), (h0 + 3, H + 22 + roar * 7), (h0 - 3, H + 22 + roar * 7), (h0 - 8, H + 19 + roar * 7)], MAROON, flat=1); c.ell(h0, H + 18 + roar * 5, 4.4, 2.6, RED, line=False, sh=1, hi=0)
        for k in (-6, 6): c.lock([(h0 + k, H + 21 + roar * 6), (h0 + k, H + 13 + roar * 5)], 2, HORN, sh=0, hi=0)
        c.poly([(h0 - 8, H + 17 + roar * 7), (h0 - 4, H + 19 + roar * 7), (h0 + 4, H + 19 + roar * 7), (h0 + 8, H + 17 + roar * 7), (h0 + 6, H + 23 + roar * 7), (h0 - 6, H + 23 + roar * 7)], HIDE, sh=2, hi=0)
    c.curve([(h0 - 9, H + 3), (h0, H + 1), (h0 + 9, H + 3), (h0 + 13, H + 11), (h0 + 7, H + 17), (h0 - 7, H + 17), (h0 - 13, H + 11)], MUZZLE, sh=3, hi=2)
    c.art(h0 - 11, H - 6, ["kkkk...............kkkk", ".kkkkkk.........kkkkkk.", "..kkkkkkk.....kkkkkkk..", "...kyyyykk...kkyyyyk...", "....koywk.....kwyok....", ".....kkk.......kkk....."], {"k": "0c0406", "y": "ffc83c", "o": "ff8424", "w": "ffffff"})
    c.art(h0 - 9, H + 6, [".hhh...........hhh.", "hkkkk.........kkkkh", "kkkkk.........kkkkk", ".kkk...........kkk."], {"k": "140808", "h": "d8a47c"})
    if not roar:
        c.stroke([(h0 - 9, H + 14), (h0 - 4, H + 13), (h0 + 4, H + 13), (h0 + 9, H + 14)], "140808")
        for k in (-1, 1): c.lock([(h0 + k * 8, H + 14), (h0 + k * 8, H + 6)], 2, HORN, sh=0, hi=0)
        for k in (-5, 0, 5): c.lock([(h0 + k, H + 16), (h0 + k * 1.1 + w * .1, H + 22), (h0 + k + w * .3, H + 28 - abs(k) * .6)], 3, MANE, sh=1, hi=0)
    c.art(h0 - 4, H + 10, ["g.......g", "g.......g", "gg.....gg", ".ggg.ggg.", "..hhhhh.."], {"g": "b88c40", "h": "e8c878"})
    for k in (-2, -1, 0, 1, 2): c.lock([(h0 + k * 4, H - 12), (h0 + k * 3.6 + 1, H - 6 - abs(k))], 3, MANE, sh=0, hi=1)
    c.limb([(h0 - 12, H - 10), (h0, H - 12.4), (h0 + 12, H - 10)], [1.6] * 3, GOLD, sh=1, hi=1); c.poly([(h0 - 4, H - 12), (h0, H - 21), (h0 + 4, H - 12), (h0, H - 7)], GOLD, sh=1, hi=1); c.art(h0 - 1, H - 14, ["ro", "rr", "rr"], {"r": "c0392f", "o": "ff9834"})
    # bras droit
    qx, qy = cx + 38 + arm * 2, y - 23 - max(0, -arm) * 12
    c.limb([(cx + 25, y - 34), (qx, qy)], [10.6, 9], HIDE, sh=4, hi=2); c.limb([(qx, qy), (hx_ - 1, hy)], [8.4, 7], HIDE, sh=3, hi=1)
    ex, ey = qx * .45 + hx_ * .55, qy * .45 + hy * .55
    c.limb([(ex, ey), (hx_ - 1, hy - 1)], [8.6, 7.8], IRON, sh=3, hi=2); c.ell(ex, ey, 2.8, 2.8, BRONZE, sh=1, hi=1)
    pauldron(1, 0)
    c.curve([(hx_ - 6, hy - 5), (hx_ + 5, hy - 5.6), (hx_ + 8, hy), (hx_ + 5, hy + 6), (hx_ - 4, hy + 6), (hx_ - 7, hy)], HIDE, sh=2, hi=1)
    for k in (-3, 0, 3): c.stroke([(hx_ + 2, hy + k), (hx_ + 7, hy + k)], "14080a")
    return c.image()


def make_monster(job):
    k, out = job
    if k == "jiangshi_walk":
        f = []
        for i in range(6):
            u = max(0, sin(T * i / 6)) * 11
            f.append(jiangshi(.12 if i in (4, 5) else 0, u, 0, [0, -1.5, -3, 0, 3, 1.5][i], T * i / 6))
    elif k == "jiangshi_attack": f = [jiangshi(.08, 0, -.8, -1.5), jiangshi(0, 4, .4, 1.5), jiangshi(.04, 0, 1.2, 3), jiangshi(0, 0, .4, 0)]
    elif k == "renarde_walk": f = [fox(T * i / 6) for i in range(6)]
    elif k == "renarde_attack": f = [fox(.3, 0, 1), fox(1.2, .5), fox(1.6, 1), fox(.6, .2)]
    elif k == "terracotta_walk": f = [clay(T * i / 8) for i in range(8)]
    elif k == "terracotta_attack": f = [clay(.3, -.5, -3), clay(.4, .3, 3), clay(.5, 1, 5), clay(.4, .6, 2)]
    elif k == "taureau_walk": f = [bull(T * i / 8) for i in range(8)]
    else: f = [bull(.2, -.55, .3), bull(.3, -.8, .7, -2), bull(.4, .55, 1, 4), bull(.4, 1, 1, 8), bull(.3, .5, .3, 3)]
    sheet(f, f"{out}/{k}.png")

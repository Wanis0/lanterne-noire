"""Moteur de pixel art détaillé : plis, mèches, muscles, ombres portées, contours teintés.

Chaque forme garde sa teinte et sa lumière ; la mise en couleur se fait à la fin, ce qui permet
d'assombrir ce qui passe derrière, de nettoyer les pixels isolés et de teinter le contour."""
from pix import *


def _noise1(x, seed=0):
    i = np.floor(x); f = x - i; f = f * f * (3 - 2 * f)
    h = lambda k: np.modf(np.abs(np.sin(k * 127.1 + seed * 31.7) * 43758.5453))[0]
    return h(i) * (1 - f) + h(i + 1) * f


class Art(Canvas):
    def __init__(self, w, h, ox=0, oy=0):
        super().__init__(w, h, ox, oy)
        self.L = np.zeros((h, w)); self.rid = np.zeros((h, w), int); self.part = np.zeros((h, w), int)
        self.fix = np.zeros((h, w), bool); self.ln = np.zeros((h, w), bool)
        self.ramps = []; self.n = 0

    def stamp(self, m, rmp, R=4, line=True, flat=None, bias=0.0, clip=None, tex=None, piv=None, fr=1.0, am=.14, dirn=0.0,
              cast=.13, con=1.0, seed=0, ph=0.0):
        ys, xs = np.nonzero(m.any(1))[0], np.nonzero(m.any(0))[0]
        full = np.zeros_like(self.a)
        if not len(ys):
            return full
        y0, y1 = max(0, ys[0] // SS - 3), min(self.h, ys[-1] // SS + 4)
        x0, x1 = max(0, xs[0] // SS - 3), min(self.w, xs[-1] // SS + 4)
        box = (slice(y0, y1), slice(x0, x1))
        m = m[y0 * SS:y1 * SS, x0 * SS:x1 * SS]
        H, W = y1 - y0, x1 - x0
        d = nd.distance_transform_edt(np.pad(m, 1))[1:-1, 1:-1]
        t = np.clip(d / (R * SS), 0, 1)
        z = nd.gaussian_filter(np.sqrt(1 - (1 - t) ** 2) * R * SS, SS * .6)
        gy, gx = np.gradient(z)
        n = np.stack([-gx, -gy, np.ones_like(z)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True)
        lum = n @ LIGHT * .5 + .5
        B = lambda q: q.reshape(H, SS, W, SS).mean((1, 3))
        cov = B(m.astype(float)); px = cov > .5
        if clip is not None:
            px &= clip[box]
        L = B(lum * m) / np.maximum(cov, 1e-6)
        L = .70 + (L - .70) * con + bias
        yy, xx = np.mgrid[y0:y1, x0:x1].astype(float)
        yy -= self.oy; xx -= self.ox
        if piv is None:
            piv = ((xs[0] + xs[-1]) / 2 / SS - self.ox, (ys[0] + ys[-1]) / 2 / SS - self.oy)
        dx, dy = xx + .5 - piv[0], yy + .5 - piv[1]
        if tex == "fold":            # plis rayonnant depuis une attache
            r = np.hypot(dx, dy); u = np.arctan2(dx, dy) * fr + ph + (_noise1(r / 5, seed) - .5) * .5
            f = u - np.floor(u)
            L = L + am * (1 - 2 * f) * np.clip(r / 6, .2, 1)
        elif tex in ("line", "hair"):  # plis ou mèches parallèles, direction dirn
            a = np.radians(dirn); u = (dx * np.cos(a) + dy * np.sin(a)) * fr + ph; v = -dx * np.sin(a) + dy * np.cos(a)
            u = u + (_noise1(v / 6, seed) - .5) * .9
            f = u - np.floor(u)
            L = L + am * (1 - 2 * f)
            if tex == "hair":
                L = L + .10 * (_noise1(u.round() * 3.1, seed + 5) - .5)
        elif tex == "fur":
            f = np.modf(np.abs(np.sin(np.floor(dx / 2 + dy / 3) * 12.9 + np.floor(dy / 2.5) * 78.2 + seed) * 43758.5))[0]
            L = L + am * (f - .5) * 1.6
        elif tex == "lamel":          # plaquettes : arête claire, joint sombre
            w, h = 4, 6                    # rangées alignées, lacées, rivet clair en haut
            q = np.floor(dy).astype(int) % h; c = np.floor(dx + dy * .06).astype(int) % w
            L = L + np.where(q == h - 1, -.20, 0) + np.where(q == 0, .09, 0) + np.where(c == 0, -.10, 0) + np.where((q == 1) & (c == 2), .12, 0)
        elif tex == "metal":
            a = np.radians(dirn); u = (dx * np.cos(a) + dy * np.sin(a)) * fr + ph
            L = L + am * np.sign(np.sin(u))
        if flat is not None:
            L = np.full(L.shape, .42 + (flat - .5) * .5 / max(1, len(rmp) - 1))
        a, part = self.a[box], self.part[box]
        self.n += 1
        if cast and line:            # ombre portée sur ce qui est derrière (lumière en haut à droite)
            sh = nd.binary_dilation(px, np.array([[0, 1, 1], [0, 1, 1], [0, 0, 0]], bool), 2) & ~px & a
            self.L[box][sh] -= cast
        if line:
            ring = nd.binary_dilation(px) & ~px & a
            self.ln[box][ring] = True; self.fix[box][ring] = False
            self.rid[box][ring] = len(self.ramps)
        self.L[box][px] = L[px]; self.rid[box][px] = len(self.ramps); part[px] = self.n
        self.fix[box][px] = False; self.ln[box][px] = False
        a |= px
        self.ramps.append(rmp)
        full[box] = px
        return full

    def px(self, pts, col):
        for x, y in pts:
            x, y = int(round(x + self.ox)), int(round(y + self.oy))
            if 0 <= x < self.w and 0 <= y < self.h:
                self.rgb[y, x] = hx(col); self.a[y, x] = True; self.fix[y, x] = True; self.ln[y, x] = False

    def art(self, x, y, rows, pal):
        """Détail dessiné pixel par pixel."""
        for j, r in enumerate(rows):
            for i, ch in enumerate(r):
                if ch in pal:
                    self.px([(x + i, y + j)], pal[ch])

    def lock(self, pts, w, r, **k):
        """Mèche ou lambeau : large à la racine, pointu au bout."""
        n = len(pts)
        k.setdefault("R", w)
        return self.limb(pts, [max(.35, w * (1 - (i / (n - 1)) ** 1.4)) for i in range(n)], r, **k)

    def shag(self, pts, r, amp=2.0, step=3.0, seed=0, **k):
        """Contour hérissé : fourrure, tissu déchiré."""
        p = np.array(pts, float); n = len(p); out = []
        for i in range(n):
            a, b, c, d = p[i - 1], p[i], p[(i + 1) % n], p[(i + 2) % n]
            m = max(2, int(np.hypot(*(c - b)) / step))
            for j in range(m):
                t = j / m
                q = .5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (-a + 3 * b - 3 * c + d) * t ** 3)
                g = c - b; nrm = np.array([g[1], -g[0]]) / (np.hypot(*g) + 1e-6)
                h = np.modf(abs(np.sin((i * 17 + j * 7 + seed) * 12.98) * 4375.85))[0]
                out.append(q + nrm * amp * (h * 1.1 if (len(out) % 2) else -.15) + g / (np.hypot(*g) + 1e-6) * (amp * .5 if len(out) % 2 else 0))
        return self.poly([tuple(q) for q in out], r, **k)

    def image(self, outline=.42, rim=None, ground=.10):
        a = self.a; h, w = a.shape
        ys = np.nonzero(a.any(1))[0]
        yy = np.mgrid[0:h, 0:w][0]
        L = self.L + ground * (.5 - (yy - ys[0]) / max(1, ys[-1] - ys[0])) * 1.2
        idx = np.zeros((h, w), int)
        for i, r in enumerate(self.ramps):
            q = self.rid == i; k = len(r) - 1
            idx[q] = np.clip(1 + np.floor((L[q] - .42) / .5 * k).astype(int), 1, k)
        # nettoyage : un pixel seul dans sa teinte rejoint ses voisins
        same = np.zeros((h, w), int); s = np.zeros((h, w)); cnt = np.zeros((h, w))
        for dy, dx in ((0, 1), (1, 0), (0, -1), (-1, 0)):
            j = np.roll(idx, (dy, dx), (0, 1)); p = np.roll(self.part, (dy, dx), (0, 1)) == self.part
            p &= a
            same += p & (j == idx); s += np.where(p, j, 0); cnt += p
        lone = (same == 0) & (cnt >= 2)
        idx[lone] = np.round(s[lone] / cnt[lone]).astype(int)
        rgb = self.rgb.copy(); dark = np.zeros((h, w, 3))
        for i, r in enumerate(self.ramps):
            q = (self.rid == i) & a
            idx[q] = np.clip(idx[q], 0, len(r) - 1)
            rgb[q & ~self.fix & ~self.ln] = r[idx[q & ~self.fix & ~self.ln]]
            rgb[q & self.ln] = r[0]
            dark[q] = r[0]
        if rim is not None:           # liseré coloré sur le bord arrière
            e = a & ~np.roll(a, 1, 1) & ~self.fix
            rgb[e] = rgb[e] * .5 + np.array(hx(rim)) * .5
        ring = nd.binary_dilation(a) & ~a
        near = nd.distance_transform_edt(~a, return_indices=True)[1]
        rgb[ring] = (dark[near[0], near[1]] * outline + np.array(hx("0a0712")) * .55)[ring]
        return Image.fromarray(np.dstack([rgb, (a | ring) * 255.0]).clip(0, 255).astype(np.uint8), "RGBA")


class Big(Art):
    """Même dessin, noté sur une grille plus grossière que le rendu (facteur q)."""
    def __init__(self, w, h, ox=0, oy=0, q=1.5):
        super().__init__(round(w * q), round(h * q), round(ox * q), round(oy * q)); self.q = q

    def _p(self, pts):
        return [((x * self.q + self.ox) * SS, (y * self.q + self.oy) * SS) for x, y in pts]

    def limb(self, pts, radii, r, **k):
        return super().limb(pts, [a * self.q for a in radii], r, **k)

    def stamp(self, m, rmp, R=4, piv=None, **k):
        return super().stamp(m, rmp, R=R * self.q, piv=None if piv is None else (piv[0] * self.q, piv[1] * self.q), **k)

    def at(self, x, y, rows, pal):
        self.art(round(x * self.q), round(y * self.q), rows, pal)

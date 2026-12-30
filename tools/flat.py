"""Pixel art à aplats : 2 ou 3 tons par forme, ombre franche, contour sombre, aucun bruit."""
from pix import *


def shift(m, dx, dy):
    o = np.zeros_like(m); h, w = m.shape
    o[max(0, dy):h + min(0, dy), max(0, dx):w + min(0, dx)] = m[max(0, -dy):h + min(0, -dy), max(0, -dx):w + min(0, -dx)]
    return o


class Flat(Canvas):
    q = 1.0

    def stamp(self, m, rmp, R=None, line=True, flat=None, dark=0, sh=None, hi=None, clip=None, bias=0.0, **_):
        """rmp : [trait, creux, ombre, ton, lumière]. dark : tons en moins (pièce à l'arrière)."""
        dark = dark + (1 if bias < -.1 else 0)
        px = m.reshape(self.h, SS, self.w, SS).mean((1, 3)) > .5
        if clip is not None:
            px &= clip
        ys, xs = np.nonzero(px)
        if not len(ys):
            return px
        size = min(np.ptp(xs), np.ptp(ys)) + 1
        sh = (1 if size < 6 else 2 if size < 13 else 3 if size < 24 else 4) if sh is None else sh
        hi = (0 if size < 4 else 1 if size < 16 else 2) if hi is None else hi
        k = len(rmp) - 1
        idx = np.full(px.shape, k - 1)
        if flat is not None:
            idx[:] = flat
        else:
            if sh:
                idx[px & ~(shift(px, sh, -sh) & shift(px, 0, -max(1, sh - 1)))] = k - 2
            if hi:
                idx[px & ~shift(px, -hi, hi) & shift(px, 0, -3) & shift(px, 2, 0)] = k
            idx = idx - dark
        idx = np.clip(idx, 1, k)
        if line:
            ring = nd.binary_dilation(px) & ~px & self.a
            self.rgb[ring] = rmp[0]
        self.rgb[px] = rmp[idx[px]]
        self.a |= px
        return px

    def stroke(self, pts, col, clip=None):
        """Trait d'un pixel, sans lissage."""
        im = Image.new("L", (self.w, self.h), 0)
        ImageDraw.Draw(im).line([(int(round(x * self.q + self.ox)), int(round(y * self.q + self.oy))) for x, y in pts], fill=255)
        m = np.asarray(im) > 0
        m &= self.a if clip is None else clip
        self.rgb[m] = hx(col)

    def art(self, x, y, rows, pal):
        for j, r in enumerate(rows):
            for i, ch in enumerate(r):
                if ch in pal:
                    self.px([(x + i, y + j)], pal[ch])

    def lock(self, pts, w, r, **k):
        n = len(pts)
        return self.limb(pts, [max(.4, w * (1 - (i / (n - 1)) ** 1.6)) for i in range(n)], r, **k)

    def shag(self, pts, r, amp=2.0, step=3.0, seed=0, **k):
        p = np.array(pts, float); n = len(p); out = []
        for i in range(n):
            b, d = p[i], p[(i + 1) % n]; g = d - b; L = np.hypot(*g) + 1e-6; m = max(1, int(L / step)); nrm = np.array([g[1], -g[0]]) / L
            for j in range(m):
                out.append(b + g * j / m); out.append(b + g * (j + .6) / m + nrm * amp * (1 if (i + j + seed) % 2 else .5))
        return self.poly([tuple(q) for q in out], r, **k)

    def image(self, outline="0d0a12", **_):
        return super().image(outline)


class Big(Flat):
    """Décor : même interface, sans agrandissement."""

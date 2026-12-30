import numpy as np
def s2(q):
    p = np.pad(q, ((1, 1), (1, 1), (0, 0))); e = lambda u, v: (u == v).all(-1)
    B, D, F, Hh, E = p[:-2, 1:-1], p[1:-1, :-2], p[1:-1, 2:], p[2:, 1:-1], q
    k = ~e(B, Hh) & ~e(D, F); o = np.repeat(np.repeat(q, 2, 0), 2, 1)
    for (i, j), m, n in (((0, 0), D, B), ((0, 1), B, F), ((1, 0), D, Hh), ((1, 1), Hh, F)):
        z = k & e(m, n); t = o[i::2, j::2]; t[z] = m[z]
    return o


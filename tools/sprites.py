"""Redessine tous les personnages. Usage : python3 tools/sprites.py"""
import os
from multiprocessing import Pool
import hero
import monsters

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sprites")


def run(j):
    j[0](j[1])


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    jobs = [(monsters.make_monster, (f"{k}_{a}", OUT)) for k in ("taureau", "terracotta", "renarde", "jiangshi") for a in ("walk", "attack")]
    jobs += [(hero.make, (k, a, OUT)) for k in ("jian", "baton", "guandao") for a in ("idle", "run", "attack", "cast")]
    with Pool() as p:
        p.map(run, jobs, 1)

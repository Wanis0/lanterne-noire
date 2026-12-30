"""Planche de contrôle : tous les personnages, à la même échelle, sur un sol du jeu. Usage : python3 tools/planche.py sortie.png [zoom] [silhouette]"""
import sys
from PIL import Image
L = [("hero_jian_idle", 8, 0), ("hero_jian_attack", 6, 3), ("hero_baton_idle", 8, 0), ("hero_guandao_idle", 8, 0), ("lanterne_idle", 8, 0), ("loup_walk", 7, 1), ("loup_attack", 5, 2), ("buffle_walk", 7, 1), ("singe_walk", 7, 5), ("leopard_walk", 7, 1), ("renarde_walk", 7, 1), ("crapaud_walk", 8, 1), ("mariee_walk", 8, 1), ("jiangshi_walk", 8, 2), ("loup_spectre_walk", 7, 5), ("terracotta_walk", 8, 1), ("goule_walk", 8, 1), ("yaksha_walk", 8, 1), ("yaksha_braise_attack", 5, 3), ("buffle_braise_walk", 7, 1), ("taureau_walk", 8, 1), ("taureau_os_attack", 5, 3), ("dragon_jade_walk", 8, 1), ("dragon_attack", 5, 2)]
z = int(sys.argv[2]) if len(sys.argv) > 2 else 2; sil = len(sys.argv) > 3; W = 960; x = y = h = 0; pos = []
for n, k, f in L:
    s = Image.open(f"assets/sprites/{n}.png").convert("RGBA"); w = s.width // k; i = s.crop((w * f, 0, w * f + w, s.height)); i = i.crop(i.getbbox())
    if sil: b = Image.new("RGBA", i.size, (0, 0, 0, 255)); b.putalpha(i.getchannel("A")); i = b
    if x + i.width > W: x = 0; y += h + 10; h = 0
    pos.append((i, x, y)); x += i.width + 10; h = max(h, i.height)
H = y + h + 6; fond = Image.new("RGBA", (W, H), (255, 255, 255, 255) if sil else (74, 128, 62, 255))
for i, x, y in pos: fond.alpha_composite(i, (x, y))
fond.resize((W * z, H * z), 0).convert("RGB").save(sys.argv[1])

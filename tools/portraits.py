"""Portraits ronds : cadrage serré sur la tête du héros, tirés des planches exportées."""
from PIL import Image
for k in ("jian", "baton", "guandao"):
    i = Image.open(f"assets/sprites/hero_{k}_idle.png").convert("RGBA").crop((68, 78, 110, 120))
    b = Image.new("RGBA", i.size, {"jian": (52, 66, 96, 255), "baton": (104, 68, 40, 255), "guandao": (46, 78, 68, 255)}[k]); b.alpha_composite(i)
    b.resize((168, 168), 0).save(f"assets/ui/portrait_{k}.png")

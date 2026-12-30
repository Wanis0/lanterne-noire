#!/bin/bash
# Exporte les dessins Aseprite (art/) vers les images du jeu (assets/). Usage : bash tools/export.sh
A=${ASEPRITE:-aseprite}; cd "$(dirname "$0")/.."
strip() { "$A" -b --tag $2 art/$1.aseprite --sheet assets/sprites/$1_$2.png --sheet-type horizontal > /dev/null; }
for n in hero_jian hero_baton hero_guandao; do for t in idle run attack cast; do strip $n $t & done; done; wait
for n in goule yaksha crapaud mariee lanterne_hantee ginseng jiangshi renarde terracotta taureau taureau_os dragon dragon_jade; do
  for t in walk attack; do strip $n $t & done; done; wait
python3 tools/portraits.py

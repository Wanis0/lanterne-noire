#!/bin/bash
# Exporte les dessins Aseprite (art/) vers les images du jeu (assets/). Usage : bash tools/export.sh
set -e
A=${ASEPRITE:-aseprite}; cd "$(dirname "$0")/.."
for n in hero_jian hero_baton hero_guandao; do for t in idle run attack cast; do
  "$A" -b --tag $t art/$n.aseprite --sheet assets/sprites/${n}_$t.png --sheet-type horizontal > /dev/null; done; done
for n in jiangshi renarde terracotta taureau; do for t in walk attack; do
  "$A" -b --tag $t art/$n.aseprite --sheet assets/sprites/${n}_$t.png --sheet-type horizontal > /dev/null; done; done
for n in bambou lanterne rocher; do "$A" -b art/$n.aseprite --save-as assets/decor/$n.png; done
for n in arme_jian arme_baton arme_guandao or up_atk up_vie up_vit; do "$A" -b art/$n.aseprite --save-as assets/ui/$n.png; done

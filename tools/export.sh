#!/bin/bash
# Exporte les dessins Aseprite (art/) vers les images du jeu (assets/). Usage : bash tools/export.sh
set -e
A=${ASEPRITE:-aseprite}; cd "$(dirname "$0")/.."
strip() { "$A" -b --tag $2 art/$1.aseprite --sheet assets/sprites/$1_$2.png --sheet-type horizontal > /dev/null; }
for n in hero_jian hero_baton hero_guandao; do for t in idle run attack cast; do strip $n $t; done; done
for n in squelette araignee zombie adepte loup oeil golem spectre renard serpent oni boss_oni boss_fee boss_general boss_dame boss_dragon; do
  for t in walk attack; do strip $n $t; done; done
for n in cerisier torii rocher1 rocher2 rocher3 stele jarre etendard orbe lanterne; do "$A" -b art/$n.aseprite --save-as assets/decor/$n.png; done
for n in portrait_jian portrait_baton portrait_guandao or up_atk up_vie up_vit; do "$A" -b art/$n.aseprite --save-as assets/ui/$n.png; done

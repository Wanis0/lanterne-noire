#!/bin/bash
# Redessine la petite lanterne avec Aseprite. Usage : bash art/dessin/go.sh lanterne lanterne_portrait   (écrase les retouches faites à la main)
A=${ASEPRITE:-aseprite}; D=$(cd "$(dirname "$0")" && pwd); O=${OUT:-$D/..}
one() { "$A" -b --script-param dir="$D" --script-param kind="$1" --script-param out="$O/$2.aseprite" --script "$D/$3.lua"; }
for k in "$@"; do
  one $k $k lanterne &
done; wait

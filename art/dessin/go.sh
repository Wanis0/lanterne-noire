#!/bin/bash
# Redessine des personnages avec Aseprite. Usage : bash art/dessin/go.sh nom...   (écrase les retouches faites à la main)
A=${ASEPRITE:-aseprite}; D=$(cd "$(dirname "$0")" && pwd); O=${OUT:-$D/..}
one() { "$A" -b --script-param dir="$D" --script-param kind="$1" --script-param out="$O/$2.aseprite" --script "$D/$3.lua"; }
for k in "$@"; do
  case $k in
    jian|baton|guandao) one $k hero_$k hero ;;
    lanterne|lanterne_portrait) one $k $k lanterne ;;
    dragon|dragon_jade) one $k $k dragon ;;
    loup*|buffle*|leopard|renarde|singe*) one $k $k fauves ;;
    *) one $k $k esprits ;;
  esac &
done; wait

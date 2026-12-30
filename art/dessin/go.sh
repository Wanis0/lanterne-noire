#!/bin/bash
# Redessine des personnages avec Aseprite. Usage : bash art/dessin/go.sh nom...   (écrase les retouches faites à la main)
A=${ASEPRITE:-aseprite}; D=$(cd "$(dirname "$0")" && pwd); O=${OUT:-$D/..}
one() { "$A" -b --script-param dir="$D" --script-param kind="$1" --script-param out="$O/$2.aseprite" --script "$D/$3.lua"; }
for k in "$@"; do
  case $k in
    jian|baton|guandao) one $k hero_$k hero ;;
    jiangshi|renarde|terracotta|taureau|taureau_os) one $k $k monsters ;;
    goule|yaksha) one $k $k demons ;;
    *) one $k $k betes ;;
  esac &
done; wait

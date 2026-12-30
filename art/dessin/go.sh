# Usage : bash art/dessin/go.sh nom...   (jian baton guandao jiangshi renarde terracotta taureau bambou lanterne rocher ...)
A=${ASEPRITE:-aseprite}; D=$(cd "$(dirname "$0")" && pwd); O=${OUT:-$D/..}
one() { f=$2; "$A" -b --script-param dir="$D" --script-param kind="$1" --script-param out="$O/$f.aseprite" --script "$D/$3.lua"; }
for k in "$@"; do
  case $k in
    jian|baton|guandao) one $k hero_$k hero ;;
    jiangshi|renarde|terracotta|taureau) one $k $k monsters ;;
    *) one $k $k decor ;;
  esac &
done; wait

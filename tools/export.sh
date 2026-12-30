#!/bin/bash
# Exporte la petite lanterne depuis Aseprite. Usage : bash tools/export.sh
A=${ASEPRITE:-aseprite}; cd "$(dirname "$0")/.."
"$A" -b --tag idle art/lanterne.aseprite --sheet art/source/lanterne_idle.png --sheet-type horizontal > /dev/null
"$A" -b --tag idle art/lanterne_portrait.aseprite --sheet assets/sprites/lanterne_portrait_idle.png --sheet-type horizontal > /dev/null
python3 tools/chibi.py lanterne

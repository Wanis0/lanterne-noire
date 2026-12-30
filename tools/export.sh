#!/bin/bash
# Exporte la petite lanterne depuis Aseprite. Usage : bash tools/export.sh
A=${ASEPRITE:-aseprite}; cd "$(dirname "$0")/.."
for n in lanterne lanterne_portrait; do "$A" -b --tag idle art/$n.aseprite --sheet assets/sprites/${n}_idle.png --sheet-type horizontal > /dev/null; done

#!/bin/bash
# Draws every chart listed in charts.json into charts/ (the README embeds them with relative paths).
# Needs belt-charts 1.25.0 or newer. If `belt-charts -v` reads lower, point BELT_CHARTS at the source build:
#   BELT_CHARTS="node <belt-charts source>/bin/belt-charts.cjs" ./charts.sh
cd "$(dirname "$0")" || exit 1
read -r -a bc <<< "${BELT_CHARTS:-belt-charts}"
"${bc[@]}" render charts.json 2>&1 | grep -v '^Fontconfig warning'
status="${PIPESTATUS[0]}"
[ "$status" -eq 0 ] || exit "$status"
# belt-charts writes the thousands separator in save labels without CSV quoting.
sed -i -E 's/^([^,]*\([0-9]+,[0-9]+t\)[^,]*),/"\1",/' charts/*.csv

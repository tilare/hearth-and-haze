# round36.sh <scene names, such as props__cat>: rounds their shapes and puts them in. Without names: all of them.
# Shapes come from props36/in (the scenes as they were), settings per scene from props36/special.json.
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; export APPDATA="$W/isolated/build"; mkdir -p "$APPDATA"
N=${*:-$(ls props36/in | sed 's/.json//')}
for n in $N; do while [ $(jobs -rp | wc -l) -ge ${AT_ONCE:-8} ]; do wait -n; done; "$BLENDER" --background --python props36/round.py -- $n > isolated/r_$n.txt 2>&1 & done; wait
for n in $N; do grep -E "ROUND|Error|failed" isolated/r_$n.txt; done
python props36/slim.py $N | tail -1
timeout 300 "$G" --headless --path "${W%/dev}" -s "$W/build36.gd" -- round36 $N 2>&1 | grep -E "ERROR|rror:|DONE" -A2 | grep -v "^--"
python props36/patch.py $N
# models made by hand win over the rounded ones
[ -f props36/out/place_four.json ] && { python props36/place.py four stock room alive wardrobe valley tea brew plant kitchen; python props36/multi.py; python props36/sectors.py put; } | grep -v "PLACED\|MULTI\|SECTORS"
# and the cones of its candles become flames
timeout 200 "$G" --headless --path "${W%/dev}" -s "$W/flames37.gd" 2>&1 | grep -E "rror"

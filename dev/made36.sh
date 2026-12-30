# made36.sh <group names, such as four>: builds the models of props36/make_<name>.py and puts them into the scenes.
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; export APPDATA="$W/isolated/build"; mkdir -p "$APPDATA"
for n in $*; do "$BLENDER" --background --python props36/make_$n.py > isolated/m_$n.txt 2>&1 & done; wait
for n in $*; do grep -E "HERO|Error|failed" -B4 isolated/m_$n.txt | grep -E "HERO|rror|line" | cut -c1-300; done
python props36/slim.py $(printf "hero_%s " $*) | tail -1
# the land is cut into slices, whichever of its two groups changed
case " $* " in *" valley "*|*" room "*) land=sectors; python props36/sectors.py cut;; esac
timeout 300 "$G" --headless --path "${W%/dev}" -s "$W/build36.gd" -- made36 $* $land 2>&1 | grep -E "ERROR|rror:|DONE" -A2 | grep -v "^--"
[ -n "$ONLY" ] || python props36/place.py $*
[ -z "$land" ] || python props36/sectors.py put
# and learns anew which island of Star Tincture everything is on
[ -z "$land" ] || bash isles93.sh

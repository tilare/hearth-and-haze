# land.sh [quick]: the whole land anew after a change to its shape, roads, fields or river (props36/terrain.py, 04 in TECHNICAL.md).
# quick leaves out the models (fields, farms, bridge) and only renews ground, water, trees and maps.
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; export APPDATA="$W/isolated/build"; mkdir -p "$APPDATA"
land() { timeout 300 "$G" --headless --path "${W%/dev}" -s "$W/land112.gd" -- $1 2>&1 | grep -E "ERROR|rror:|SAVED" -A2 | grep -v "^--"; }
bash np.sh props36/ground.py shape && land; bash np.sh props36/range.py && land range   # range.sh does only this
[ "$1" = quick ] || { bash np.sh props36/put_south.py; bash made36.sh valley; }
bash np.sh props36/ground.py trees; bash np.sh props36/ground.py mill; bash np.sh props36/pots.py; bash np.sh props36/ground.py maps && land maps

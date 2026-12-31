# forest.sh: trees of the valley and where they stand (props36/trees.py, forest.py, 54 in TECHNICAL.md), then the maps that know their shadows.
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; export APPDATA="$W/isolated/build"; mkdir -p "$APPDATA"
save() { timeout 300 "$G" --headless --path "${W%/dev}" -s "$W/$1" -- $2 2>&1 | grep -E "ERROR|rror:|SAVED" -A2 | grep -v "^--"; }
bash np.sh props36/trees.py && bash np.sh props36/forest.py && save forest113.gd; bash np.sh props36/ground.py maps && save land112.gd maps

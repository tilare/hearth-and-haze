# maps.sh: only the shadow maps and bare earth anew (part of forest.sh), after models changed
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; export APPDATA="$W/isolated/build"; mkdir -p "$APPDATA"
bash np.sh props36/ground.py maps && timeout 300 "$G" --headless --path "${W%/dev}" -s "$W/land112.gd" -- maps 2>&1 | grep -E "ERROR|rror:|SAVED" -A2 | grep -v "^--"

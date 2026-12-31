# range.sh: only the mountains anew (props36/range.py), without the rest of land.sh
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; export APPDATA="$W/isolated/build"; mkdir -p "$APPDATA"
bash np.sh props36/range.py && timeout 300 "$G" --headless --path "${W%/dev}" -s "$W/land112.gd" -- range 2>&1 | grep -E "ERROR|rror:|SAVED" -A2

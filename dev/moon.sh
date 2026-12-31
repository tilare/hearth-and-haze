# moon.sh: the moon anew (props36/moon.py, 10 in TECHNICAL.md)
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; export APPDATA="$W/isolated/build"; mkdir -p "$APPDATA"
bash np.sh props36/moon.py && timeout 300 "$G" --headless --path "${W%/dev}" -s "$W/moon117.gd" 2>&1 | grep -E "ERROR|rror:|SAVED" -A2

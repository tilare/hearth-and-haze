# crops.sh: what grows on the fields (props36/crops.py, 54 in TECHNICAL.md). Also after moving a field (land.sh does it).
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; export APPDATA="$W/isolated/build"; mkdir -p "$APPDATA"
bash np.sh props36/crops.py && timeout 300 "$G" --headless --path "${W%/dev}" -s "$W/forest113.gd" -- crops 2>&1 | grep -E "ERROR|rror:|SAVED" -A2 | grep -v "^--"

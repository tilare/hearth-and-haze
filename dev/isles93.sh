# isles93.sh: gives the land what it needs to break into islands on Star Tincture (9 in TECHNICAL.md)
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; export APPDATA="$W/isolated/build"; mkdir -p "$APPDATA"
"$G" --headless --path "${W%/dev}" -s "$W/isles93.gd" 2>&1 | grep -E "ERROR|rror:|SEEDS|ANCHORS|hill|GROUND|KEELS" -A1 | grep -v "^--"

# The ground floor of the small house: models, then its scene. home78.sh [models]: without it only the scene
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; [ -z "$1" ] || bash made36.sh home; export APPDATA="$W/isolated/st"; mkdir -p "$APPDATA"
timeout 200 "$G" --headless --path "${W%/dev}" --import > /dev/null 2>&1 </dev/null; timeout 100 "$G" --headless --path "${W%/dev}" -s "$W/home78.gd" 2>&1 </dev/null | grep -E "PACK|SCRIPT|ERROR: [^BP]|Parse"

# The rod (fish: make_fish.py, water plants: make_aquarium.py, dragon and witch: make_flyers.py): rounds what moves by a shader of its own. Works from props36/in/zz_moving.json;
# FRESH=1 reads the scenes again first (only right after new faceted models were put in; it would take the new fish along).
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; export APPDATA="$W/isolated/build"
[ -n "$FRESH" ] && timeout 100 "$G" --headless --path "${W%/dev}" -s dev/dump36b.gd 2>&1 | grep "MOVING\|rror"
"$BLENDER" --background --python props36/round.py -- zz_moving 2>&1 | grep "ROUND\|rror"
cp props36/out/zz_moving.json props36/out/hero_moving.json; cp props36/out/zz_moving.bin props36/out/hero_moving.bin
python props36/slim.py hero_moving
timeout 300 "$G" --headless --path "${W%/dev}" -s "$W/build36.gd" -- made36 moving 2>&1 | grep -E "ERROR|rror:|DONE" -A2 | grep -v "^--"
python props36/place.py moving

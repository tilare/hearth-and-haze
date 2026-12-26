# Builds the wizard with Blender and puts it into the game: player/wizard/figure.glb
cd "$(dirname "$0")" || exit 1; . ../where.sh; L=../isolated/figure.txt
"$BLENDER" --background --factory-startup --python-exit-code 1 --python make.py -- "$(cd ../../player/wizard && pwd -W)/figure.glb" > $L 2>&1 || { tail -20 $L; exit 1; }
rm -rf __pycache__; grep -E "^(MADE|PART|BONES|BY) " $L
[ "$1" = noimport ] || "$G" --headless --audio-driver Dummy --path "$(cd ../.. && pwd -W)" --import 2>&1 | grep -iE "script error|parse"
true

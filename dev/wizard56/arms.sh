# Builds the wizard's arms as their owner sees them: player/wizard/own_l.glb and own_r.glb. Afterwards the grips fit as before,
# unless the hand itself changed: then bash dev/fits.sh
cd "$(dirname "$0")" || exit 1; . ../where.sh; L=../isolated/arms.txt
"$BLENDER" --background --factory-startup --python-exit-code 1 --python arms.py -- "$(cd ../../player/wizard && pwd -W)" > $L 2>&1 || { tail -20 $L; exit 1; }
rm -rf __pycache__; grep -E "^PART " $L
[ "$1" = noimport ] || "$G" --headless --audio-driver Dummy --path "$(cd ../.. && pwd -W)" --import 2>&1 | grep -iE "script error|parse"
true

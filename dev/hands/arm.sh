# Builds the wizard's arms as their owner sees them: player/wizard/arm_l.glb and arm_r.glb. After a change of the hand: bash dev/hands/fit.sh
cd "$(dirname "$0")" || exit 1; . ../where.sh; mkdir -p ../isolated; L=../isolated/arm.txt
"$BLENDER" --background --factory-startup --python-exit-code 1 --python arm.py -- "$(cd ../../player/wizard && pwd -W)" > $L 2>&1 || { tail -20 $L; exit 1; }
rm -rf __pycache__ ../wizard56/__pycache__; grep -E "^PART|^SKIN" $L
"$G" --headless --audio-driver Dummy --path "$(cd ../.. && pwd -W)" --import 2>&1 | grep -iE "script error|parse"
true

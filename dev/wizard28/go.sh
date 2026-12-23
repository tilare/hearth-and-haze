# Builds the wizard with Blender and puts it into the game: wizard.glb, arm_l.glb and arm_r.glb
cd "$(dirname "$0")" || exit 1; . ../where.sh
"$BLENDER" --background --factory-startup --python-exit-code 1 --python make.py -- kaykit_mage.glb ../../player/wizard/wizard.glb > ../isolated/wizard.txt 2>&1 || { tail -20 ../isolated/wizard.txt; exit 1; }
grep -E "^(WIZARD|ARM) " ../isolated/wizard.txt
"$G" --headless --audio-driver Dummy --path "$(cd ../.. && pwd -W)" --import 2>&1 | grep -iE "script error|parse"
true

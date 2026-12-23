# Builds the wizard and puts it into the game. Needs a Python 3.11 with: pip install bpy==4.5.* numpy
cd "$(dirname "$0")" || exit 1; . ../where.sh
"${BPY:?set BPY in dev/local.sh}" make.py kaykit_mage.glb ../../player/wizard/wizard.glb 2>&1 | grep -v INFO | tail -14
"$G" --headless --audio-driver Dummy --path "$(cd ../.. && pwd -W)" --import 2>&1 | grep -iE "script error|parse"
true

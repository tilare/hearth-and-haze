# The visions of the orb, alone, into dev/a.jpg: osee.sh <columns> <width> <visions|all>
cd "$(dirname "$0")" || exit 1; c=$1; w=$2; shift 2; rm -f s9_v8*
printf 'orbs86 %s\n' "$*" | SHOT=shot86 SHOT_TIMEOUT=200 SIZE=1280x960 bash snap.sh 2>&1 | grep -v signed; python sheet36.py a.jpg $c $w $(ls s9_v8_*.png | sed 's/s9_//;s/.png//')

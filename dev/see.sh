# bash dev/see.sh "<columns> <width>" "<day night>" <what see87 takes> ...   photographs things in their place, into dev/a.jpg
cd "$(dirname "$0")"; rm -f s9_s7_*.png; t="$2"; set -- "$1" "" "${@:3}"; c=$1; shift 2
for x in $t; do echo "${F:-see87} $x $*"; done | SHOT=shot87 SIZE=${SIZE:-1280x720} bash snap.sh
. ./where.sh; "${PY:-python}" sheet36.py a.jpg $c $(ls -tr s9_s7_*.png | sed 's/s9_//;s/.png//')

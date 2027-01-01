# aurora131.sh <columns> <width>, lines "<wild> <clock> <views> [snowy|notes]" on stdin: the northern lights (shot131.gd) on one sheet, dev/a.jpg
cd "$(dirname "$0")"; . ./where.sh; rm -f s9_au_*.png; sed 's/^/aurora131 /' | SHOT=shot131 SIZE=${SIZE:-1600x900} bash snap.sh
"${PY:-python}" sheet36.py a.jpg $1 $2 $(ls -tr s9_au_*.png | sed 's/s9_//;s/.png//')

# day126.sh <columns> <width>, lines "day126 ..." or "glass126 ..." (shot124.gd) on stdin: the sun's special days, dev/a.jpg
cd "$(dirname "$0")"; . ./where.sh; rm -f s9_dy_*.png; SHOT=shot124 SIZE=${SIZE:-1600x900} bash snap.sh; grep -h "^SUN" sh[0-9]*.txt
"${PY:-python}" sheet36.py a.jpg $1 $2 $(ls -tr s9_dy_*.png | sed 's/s9_//;s/.png//')

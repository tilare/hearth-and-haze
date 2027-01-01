# sun124.sh <columns> <width>, lines "<clock> <degrees> <weather> [compass height]" on stdin: the sun (shot124.gd) on one sheet, dev/a.jpg
cd "$(dirname "$0")"; . ./where.sh; rm -f s9_su_*.png; l=$(cat); echo "$l" | sed 's/^/sun124 /' | SHOT=shot124 SIZE=${SIZE:-1600x900} bash snap.sh
"${PY:-python}" sheet36.py a.jpg $1 $2 $(echo "$l" | awk '{print "su_"$1"_"$2"_"$3 (NF>4?"_"$4:"")}')

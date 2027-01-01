# water125.sh <columns> <width>, lines "<night> <clock> <name:from x,y,z:to x,y,z:fov> ..." on stdin: water under sun and moon (shot124.gd), dev/a.jpg
cd "$(dirname "$0")"; . ./where.sh; rm -f s9_wa_*.png; l=$(cat); echo "$l" | sed 's/^/water125 /' | SHOT=shot124 SIZE=${SIZE:-1600x900} bash snap.sh
"${PY:-python}" sheet36.py a.jpg $1 $2 $(echo "$l" | awk '{for(i=3;i<=NF;i++){split($i,p,":");print "wa_"$1"_"$2"_"p[1]}}')

# storm133.sh <columns> <width>, lines "<clock> <seconds into it> <views> [bolt|crawl|tower]" on stdin: a thunderstorm (shot133.gd) on one sheet, dev/a.jpg
cd "$(dirname "$0")"; . ./where.sh; rm -f s9_st_*.png; sed 's/^/storm133 /' | SHOT=shot133 SIZE=${SIZE:-1600x900} bash snap.sh
"${PY:-python}" sheet36.py a.jpg $1 $2 $(ls s9_st_*.png | sed 's/s9_//;s/.png//')

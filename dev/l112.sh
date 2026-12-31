# l112.sh "<times, with +weather>" "<views>" <columns>: the valley (shot112.gd) on one sheet, dev/a.jpg
cd "$(dirname "$0")"; . ./where.sh; rm -f s9_la_*.png; for t in $1; do echo "land112 ${t%+*} $([[ $t == *+* ]] && echo ${t#*+} || echo clear) $2"; done | SHOT=shot112 SIZE=${SIZE:-1600x900} bash snap.sh
"${PY:-python}" sheet36.py a.jpg ${3:-2} 1000 $(for t in $1; do for v in $2; do echo la_${v}_${t%+*}; done; done)

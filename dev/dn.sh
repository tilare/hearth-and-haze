# dn.sh <robe> <dances...>: strips of dances into a.jpg; ACT=front|back|side makes gestures instead
cd "$(dirname "$0")"; r=$1; shift; rm -f s9_*; for w in "$@"; do [ -n "$ACT" ] && echo "act67 $w $r $ACT" || echo "dance67 $w $r ${BEATS:-2} ${FROM:-4}"; done | AT_ONCE=4 SHOT=shot67 SIZE=640x640 bash snap.sh | grep -v NVIDIA
n=(); p=d; m="0 1 2 3 4 5 6 7"; x=""; [ -n "$ACT" ] && { p=a; m="0 1 2 3 4 5"; x="_$ACT"; }
for w in "$@"; do for i in $m; do n+=(${p}_${w}_$r${x}_$i); done; done; python sq.py a.jpg $(echo $m | wc -w) ${W:-250} ${n[@]}

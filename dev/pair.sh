# Several games in one tower, on this computer: pair.sh [scenario ...]. Part of tests.sh.
# LAG="200 5" puts a slow road between them: milliseconds there and back, percent lost.
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; . ./judge.sh; P="${W%/dev}"
port=$((21000 + RANDOM % 20000))
one(){ local bad=0; s=$1; shift; d="isolated/pair_$s"; rm -rf "$d"; mkdir -p "$d/board"; port=$((port+7)); to=$port
	if [ -n "$LAG" ]; then to=$((port+3)); python slowroad.py $to $port $LAG & road=$!; fi
	for r in "$@"; do p=$to; [ $r = host ] && p=$port; mkdir -p "$d/$r"
		APPDATA="$W/$d/$r" timeout 170 "$G" --headless --audio-driver Dummy --path "$P" -s "$W/test14.gd" -- $s $r $p "$W/$d/board" > t_pair_${s}_$r.txt 2>&1 & w="$w $!"; done
	wait $w; [ -n "$LAG" ] && kill $road
	JUDGE_ALSO="^ERROR"; JUDGE_NOT="resources still|resource.cpp|is not allowed on node /root/Party|_process_rpc"
	for r in "$@"; do judged "$s $r" t_pair_${s}_$r.txt ${LINES_SHOWN:-14} || bad=1; done; return $bad; }
bad=0; n=0
for s in ${*:-visit four refused vanish drop nonsense room together trip living crowd train looks chess club bliss}; do
	case $s in crowd|chess|bliss) one $s host v1 v2;; four) one $s host v1 v2 v3 v4;; *) one $s host v1;; esac & all="$all $!"; port=$((port+10)); n=$((n+1))
	# In waves: with all at once a visitor may load for longer than the host waits for a sign of life.
	if [ $((n % 8)) = 0 ]; then for a in $all; do wait $a || bad=1; done; all=""; fi; done; for a in $all; do wait $a || bad=1; done; exit $bad

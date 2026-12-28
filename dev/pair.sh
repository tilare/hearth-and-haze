# Several games in one tower, on this computer: pair.sh [scenario ...]. Part of tests.sh.
# LAG="200 5" puts a slow road between them: milliseconds there and back, percent lost.
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; P="${W%/dev}"
port=$((21000 + RANDOM % 20000))
one(){ s=$1; shift; d="isolated/pair_$s"; rm -rf "$d"; mkdir -p "$d/board"; port=$((port+7)); to=$port
	if [ -n "$LAG" ]; then to=$((port+3)); python slowroad.py $to $port $LAG & road=$!; fi
	for r in "$@"; do p=$to; [ $r = host ] && p=$port; mkdir -p "$d/$r"
		APPDATA="$W/$d/$r" timeout 170 "$G" --headless --audio-driver Dummy --path "$P" -s "$W/test14.gd" -- $s $r $p "$W/$d/board" > t_pair_${s}_$r.txt 2>&1 & w="$w $!"; done
	wait $w; [ -n "$LAG" ] && kill $road
	for r in "$@"; do f=t_pair_${s}_$r.txt; echo "[$s $r] pass $(grep -c ^PASS $f) $(grep FAILS $f || echo 'FAIL did not finish')"; grep -E "^FAIL |SCRIPT ERROR|Parse Error|^ERROR" -A2 $f | grep -vE "^PASS|^--|resources still|resource.cpp|is not allowed on node /root/Party|_process_rpc" | head -${LINES_SHOWN:-14}; done; }
for s in ${*:-visit four refused vanish drop nonsense room together trip living crowd train looks chess club bliss}; do
	case $s in crowd|chess|bliss) one $s host v1 v2;; four) one $s host v1 v2 v3 v4;; *) one $s host v1;; esac & all="$all $!"; port=$((port+10)); done; wait $all

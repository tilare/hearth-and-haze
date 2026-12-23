# Runs only the named groups of one test script, all at once: some.sh test8 cat skull
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; f=$1; shift; r=some$$
go(){ mkdir -p isolated/$r$2; APPDATA="$W/isolated/$r$2" timeout 110 "$G" --headless --fixed-fps 60 --quit-after 40000 --path "${W%/dev}" -s "$W/$f.gd" -- $1 > t_$1.txt 2>&1; }
for p in "$@"; do case $p in keep|skeep) { go ${p}1 $p; go ${p}2 $p; } & ;; *) go $p $p & ;; esac; done; wait
for p in "$@"; do for q in $({ [ $p = keep ] || [ $p = skeep ]; } && echo ${p}1 ${p}2 || echo $p); do echo "[$q] pass $(grep -c ^PASS t_$q.txt) $(grep FAILS t_$q.txt)"; grep -E "^FAIL |SCRIPT ERROR|Parse Error" -A1 t_$q.txt | grep -vE "^PASS|^--" | head -12; done; done

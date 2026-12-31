# tops.sh: cushions of snow, icicles, places for splashes and ferns of frost (props36/tops.py, 10 in TECHNICAL.md).
# Again after the balcony, the terrace, its railings, the windows' stone frames or the balcony roof changed.
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; export APPDATA="$W/isolated/build"; mkdir -p "$APPDATA"
go() { timeout 200 "$G" --headless --path "${W%/dev}" -s "$W/tops118.gd" -- $1 2>&1 | grep -E "ERROR|rror:|SAVED|DUMPED|LEAF" -A2 | grep -vE "^--|leaked|still in use|at: "; }
go; bash np.sh props36/tops.py && go save

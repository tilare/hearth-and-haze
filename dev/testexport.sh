# testexport.sh [script groups]: the suite once more, on the data of an exported game (made for this, deleted afterwards). Finds
# what only breaks there: 1.1 would have shipped with a train that could not run. Not part of tests.sh; run it before a release.
# The exported program itself takes no scripts from outside, so the usual Godot runs them on the exported data.
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; P="${W%/dev}"; X="$W/isolated/export"; rm -rf isolated/export isolated/x_*; mkdir -p "$X"
"$G" --headless --audio-driver Dummy --path "$P" --export-debug "Windows Desktop" "$X/game.exe" > "$X/export.txt" 2>&1 || { tail -5 "$X/export.txt"; exit 1; }
go(){ mkdir -p isolated/x_$2; SOURCE="$P" APPDATA="$W/isolated/x_$2" timeout 140 "$G" --main-pack "$X/game.pck" --headless --audio-driver Dummy --fixed-fps 60 --quit-after 40000 -s "$W/$1.gd" -- $2 > x_$2.txt 2>&1; }
# the groups of tests.sh that need neither two launches nor a second wizard
list=$(grep -E '^each ' tests.sh | sed 's/^each //'); [ -n "$1" ] && list="$*"
while read -r s groups; do for p in $groups; do while [ $(jobs -rp | wc -l) -ge 10 ]; do wait -n; done; go $s $p & done; done <<< "$list"; wait
bad=0; for f in x_*.txt; do p=${f#x_}; p=${p%.txt}; n=$(grep -c ^PASS $f)
if [ $n = 0 ] || grep -qE "^FAIL |SCRIPT ERROR|Parse Error" $f; then bad=$((bad+1)); echo "[$p] pass $n"; grep -E "^FAIL |SCRIPT ERROR|Parse Error" -A1 $f | head -6; fi; done
echo "$(cat x_*.txt | grep -c ^PASS) passed in $(ls x_*.txt | wc -l) groups, $bad groups to look at"; rm -rf isolated/export

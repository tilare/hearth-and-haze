# Screenshots, silent. One parallel run per input line: <function in sweep33.gd or below> [arguments]
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; i=0
while IFS= read -r l; do i=$((i+1)); while [ $(jobs -rp | wc -l) -ge 7 ]; do wait -n; done; mkdir -p isolated/sh$i; APPDATA="$W/isolated/sh$i" timeout ${SHOT_TIMEOUT:-75} "$G" --audio-driver Dummy --path "${W%/dev}" --windowed --resolution 1920x1080 -s "$W/sweep33.gd" -- $l > sh$i.txt 2>&1 </dev/null & done
wait; grep -hE -A4 "SCRIPT ERROR|SHADER ERROR|^ERROR" sh?.txt sh??.txt 2>/dev/null | grep -v "static string\|string_name.cpp" | head -30

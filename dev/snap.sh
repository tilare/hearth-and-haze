# Screenshots that stay out of the way: silent, windows off the screen, three at a time. One run per input line,
# <function in shot36.gd or the scripts it extends> [arguments] (another script: SHOT=shot42)
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; i=0; rm -f sh?.txt sh??.txt
while IFS= read -r l; do i=$((i+1)); while [ $(jobs -rp | wc -l) -ge ${AT_ONCE:-3} ]; do wait -n; done; rm -rf isolated/sn$i; mkdir -p isolated/sn$i; APPDATA="$W/isolated/sn$i" timeout ${SHOT_TIMEOUT:-160} "$G" --audio-driver Dummy --path "${W%/dev}" --windowed --resolution ${SIZE:-1280x720} --position -5000,200 -s "$W/${SHOT:-shot36}.gd" -- $l > sh$i.txt 2>&1 </dev/null & done
wait; grep -hE -A4 "SCRIPT ERROR|SHADER ERROR|^ERROR" sh?.txt sh??.txt 2>/dev/null | grep -v "static string\|string_name.cpp\|resources still in use\|resource.cpp:822\|^--" | head -30

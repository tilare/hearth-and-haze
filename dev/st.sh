# st.sh: single scenes in even light, one per input line (arguments of studio.gd)
cd "$(dirname "$0")"; W=$(pwd -W); . ./where.sh; i=0; mkdir -p isolated/st
while IFS= read -r l; do i=$((i+1)); while [ $(jobs -rp | wc -l) -ge 4 ]; do wait -n; done; APPDATA="$W/isolated/st" timeout 90 "$G" --audio-driver Dummy --path "${W%/dev}" --windowed --resolution ${SIZE:-800x640} --position -5000,200 -s "$W/studio.gd" -- $l > isolated/st$i.txt 2>&1 </dev/null & done; wait
grep -hE -A4 "SCRIPT ERROR|SHADER ERROR|^ERROR" isolated/st[0-9]*.txt | grep -v "static string\|string_name\|resources still\|resource.cpp\|^--" | head -20

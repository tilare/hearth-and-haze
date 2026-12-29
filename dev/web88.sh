# Moving pictures for the website (F:/Hearth & Haze Site): silent, off the screen, on a temporary save, at a fixed frame rate.
# printf 'flight88\nfire88\n' | bash dev/web88.sh     one run per line, a function in web88.gd; frames go to dev/isolated/web/
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; i=0; export SIZE=${SIZE:-1920x1080}
while IFS= read -r l; do i=$((i+1)); while [ $(jobs -rp | wc -l) -ge ${AT_ONCE:-2} ]; do wait -n; done; rm -rf isolated/wb$i; mkdir -p isolated/wb$i
APPDATA="$W/isolated/wb$i" timeout ${SHOT_TIMEOUT:-500} "$G" --audio-driver Dummy --path "${W%/dev}" --windowed --disable-vsync --fixed-fps 30 --resolution $SIZE --position -5000,200 -s "$W/web88.gd" -- $l > wb$i.txt 2>&1 </dev/null & done
wait; grep -hE -A4 "SCRIPT ERROR|SHADER ERROR|FILMED|SPOTS" wb?.txt wb??.txt 2>/dev/null | head -40

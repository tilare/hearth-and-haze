# Close-ups of the player's own arms: fp.sh [names]; sheets a.jpg and b.jpg
cd "$(dirname "$0")" || exit 1; n=${*:-Teacup Tankard LongPipe Joint Letter Lute WateringCan FishingRod wand book}
printf 'fp %s\n' $n | SHOT_TIMEOUT=30 bash shots.sh | grep -A3 "SCRIPT\|SHADER"; set -- $n; python fpsheet.py a.jpg ${@:1:5}; [ $# -gt 5 ] && python fpsheet.py b.jpg ${@:6}; true

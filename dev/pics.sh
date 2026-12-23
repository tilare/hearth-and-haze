# Builds, photographs and lays out the fire and the wand: bash dev/pics.sh [build steps]
cd "$(dirname "$0")" || exit 1; rm -f s9_f?.png s9_gu*.png s9_sp_*.png
if [ -n "$1" ]; then b=$(bash build18.sh "$@" 2>&1); echo "$b" | grep -E "SCRIPT|SHADER|DONE" -A2; echo "$b" | grep -q "BUILD18 DONE" || exit 1; echo "$b" | grep -q "SCRIPT ERROR: Parse" && exit 1; fi
{ printf 'fire\n' | bash shots.sh & sed 's#isolated/sh#isolated/fx#g; s#sh\$i.txt#fx$i.txt#g; s#sh?.txt sh??.txt#fx?.txt#; s#--windowed#--windowed --fixed-fps 60#' shots.sh > fixed.sh; printf 'cast\n' | bash fixed.sh; wait; rm -f fixed.sh; } | grep -E "SCRIPT|SHADER" -A5
python sheet.py a.jpg 4 f0 f1 f2 f3 f4 f5 f6 f7; python sheet.py b.jpg 4 $(for i in 00 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15; do echo gu$i; done); python sheet.py c.jpg 4 $(for i in 00 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15; do echo sp_$i; done)

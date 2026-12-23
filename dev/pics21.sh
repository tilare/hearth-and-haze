# Photographs the ward at a fixed frame rate: bash dev/pics21.sh [build steps]; a.jpg casting, b.jpg looks, c.jpg smoke, d.jpg popping
cd "$(dirname "$0")" || exit 1
if [ -n "$1" ]; then b=$(bash build21.sh "$@" 2>&1); echo "$b" | grep -E "SCRIPT|SHADER|DONE" -A2; echo "$b" | grep -q "BUILD21 DONE" || exit 1; fi
rm -f s9_w[clps]*.png; sed 's#--windowed#--windowed --fixed-fps 60#' shots.sh > fixed.sh; printf 'wardcast\nwardlook\nwardsmoke\n' | bash fixed.sh; rm -f fixed.sh
python sheet.py a.jpg 4 $(for i in 00 01 02 03 04 05 06 07 08 09 10 11 12 13 14; do echo wc$i; done); python sheet.py b.jpg 3 wl0 wl1 wl2 wl3 wl4 wl5 wl6; python sheet.py c.jpg 4 $(for i in 00 01 02 03 04 05 06 07 08 09 10 11; do echo ws$i; done); python sheet.py d.jpg 4 $(for i in 00 01 02 03 04 05 06 07 08 09 10; do echo wp$i; done)

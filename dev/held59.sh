# How the slim wizard himself holds things, a.jpg: held59.sh <robe> [names]
cd "$(dirname "$0")" || exit 1; r=${1:-Panel}; shift; n=${*:-Tankard Teacup BlissGlass LongPipe Joint WateringCan FishingRod Letter Lute wand book}; rm -f s9_he_*
printf "held59 $r %s\n" $n | SHOT=shot59 AT_ONCE=5 SIZE=720x720 bash snap.sh | grep -v NVIDIA; grep -h "^HELD" sh?.txt sh??.txt 2>/dev/null
l=""; for x in $n; do l="$l he_${x}_01 he_${x}_02 he_${x}_03 he_${x}_11 he_${x}_12 he_${x}_13"; done; python sq.py a.jpg 6 380 $l | grep -v missing
true

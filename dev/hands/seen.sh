# The hands of the whole wizard from close up: seen.sh <robe> [things] into a.jpg, seen.sh free <robe> [gesture:second ...] into b.jpg
cd "$(dirname "$0")/.." || exit 1; rm -f s9_sn_* s9_fr_*
if [ "$1" = free ]; then shift; r=${1:-Panel}; shift; printf "free135 $r ${*:-wave:1.2 point:1.3 beard:1.2 applaud:1.05 hat:1.1 shrug:.9 bow:1.3}\n" | SHOT=shot135 SIZE=720x720 bash snap.sh | grep "ERROR"; python - <<'P'
import glob, os; n = sorted({os.path.basename(f)[6:-7] for f in glob.glob('s9_fr_*_r1.png')}); print('SEEN', *n); os.system('python sq.py b.jpg 5 400 '+' '.join(f'fr_{x}_{k}' for x in n for k in ('w', 'r1', 'r2', 'l1', 'l2')))
P
exit; fi
r=${1:-Panel}; shift; n=${*:-Tankard Teacup BlissGlass LongPipe Joint WateringCan FishingRod Letter Lute wand book}
printf "seen135 $r %s\n" $n | SHOT=shot135 AT_ONCE=5 SIZE=720x720 bash snap.sh | grep "ERROR"; grep -h "^HELD" sh?.txt sh??.txt 2>/dev/null
l=""; for x in $n; do case $x in Lute|book) l="$l sn_${x}0_r1 sn_${x}0_r2 sn_${x}0_l1 sn_${x}0_l2";; wand) l="$l sn_${x}0_r1 sn_${x}0_r2";; *) l="$l sn_${x}0_r1 sn_${x}0_r2 sn_${x}1_r1 sn_${x}1_r2";; esac; done; python sq.py a.jpg 4 480 $l | grep -v missing
true

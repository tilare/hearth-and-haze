# Works out how the whole hand holds things and writes player/wizard/grips/*.tres: fit.sh [names]; SECONDS_EACH=80 SEEDS="1 2 3"
# GO_ON=1 starts from what is in dev/hands/grips.json. PICK=<seed> takes that one instead of the best. NOFIT=1 only writes what is in dev/hands/grips.json.
cd "$(dirname "$0")" || exit 1; . ../where.sh; W=$(cd .. && pwd -W); mkdir -p ../isolated; n=${*:-tankard pipe joint wand pet teacup glass can rod letter book neck below strum free}
if [ -z "$NOFIT" ]; then
"$G" --headless --audio-driver Dummy --path "${W%/dev}" -s "$W/dump59.gd" 2>&1 | grep -E "SCRIPT ERROR|Parse"
for x in $n; do rm -f ../isolated/grip_${x}_*.json; for s in ${SEEDS:-1 2 3}; do while [ $(jobs -rp | wc -l) -ge 12 ]; do wait -n; done; OPENBLAS_NUM_THREADS=1 "$BLENDER" --background --factory-startup --python-exit-code 1 --python fit.py -- $x ${SECONDS_EACH:-80} $s > ../isolated/grip_${x}_$s.txt 2>&1 & done; done; wait
grep -hE "^FIT|Error" ../isolated/grip_*.txt
python - $n <<'P'
import json, glob, sys, os
p = 'grips.json'; A = json.load(open(p)) if os.path.exists(p) else {}
for n in sys.argv[1:]:
    f = glob.glob(f'../isolated/grip_{n}_{os.environ.get("PICK", "*")}.json'); A[n] = min((json.load(open(q)) for q in f), key=lambda g: g['cost'])
json.dump(A, open(p, 'w', newline='\n'), indent=0)
P
fi
"$G" --headless --audio-driver Dummy --path "${W%/dev}" -s "$W/hands/write.gd" 2>&1 | grep -E "GRIP|SCRIPT ERROR|Parse"
python tie.py

# Fits the slim wizard's hand to everything he holds: fits.sh [names]; SECONDS_EACH=60 SEEDS="1 2 3". Then python arms59.py
cd "$(dirname "$0")" || exit 1; . ./where.sh; W=$(pwd -W); n=${*:-tankard teacup glass can rod pipe joint wand letter book neck strum}
"$G" --headless --audio-driver Dummy --path "${W%/dev}" -s "$W/dump59.gd" 2>&1 | grep -E "SCRIPT ERROR|Parse"
for x in $n; do rm -f isolated/fit_${x}_*.json; for s in ${SEEDS:-1 2 3}; do while [ $(jobs -rp | wc -l) -ge ${AT_ONCE:-14} ]; do wait -n; done; OPENBLAS_NUM_THREADS=1 "$BLENDER" --background --factory-startup --python-exit-code 1 --python fit59.py -- $x $s ${SECONDS_EACH:-40} > isolated/fit_${x}_$s.txt 2>&1 & done; done; wait
grep -h "^FIT" isolated/fit_*.txt; for x in $n; do for s in ${SEEDS:-1 2 3}; do [ -f isolated/fit_${x}_$s.json ] || { echo "== $x $s failed"; tail -5 isolated/fit_${x}_$s.txt; }; done; done

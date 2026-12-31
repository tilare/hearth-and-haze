# w118.sh <columns> "<time weather views>" ...: the weather on one sheet, dev/a.jpg; the views stand in shot118.gd
cd "$(dirname "$0")"; . ./where.sh; c=$1; shift; rm -f s9_w_*.png; printf '%s\n' "$@" | sed 's/^/weather118 /' | SHOT=shot118 SIZE=${SIZE:-1600x900} bash snap.sh | grep -v signed
"${PY:-python}" sheet36.py a.jpg $c ${WIDE:-900} $(for q in "$@"; do set -- $q; for v in ${3//,/ }; do echo w_$2_$1_$v; done; done)

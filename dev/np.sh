# np.sh <script> [arguments]: runs a script that needs numpy (gripmesh.py, handmesh.py, fungi39.py) with the Python inside Blender
cd "$(dirname "$0")" || exit 1; . ./where.sh
for p in "$(dirname "$BLENDER")"/*/python/bin/python.exe; do [ -x "$p" ] && exec "$p" "$@"; done
echo "no Python found beside $BLENDER: set BLENDER in dev/local.sh" >&2; exit 1

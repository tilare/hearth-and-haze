# Pictures of grips without the game, e.jpg: looks.sh [names]; ALL=1 every seed fits.sh tried, else the best. Two from the eyes, six around
cd "$(dirname "$0")" || exit 1; . ./where.sh; W=$(pwd -W); l=""; rm -rf isolated/look; mkdir -p isolated/look; n=${*:-tankard teacup glass can rod pipe joint wand letter book neck strum}
for x in $n; do l="$l $(python -c "import json,glob,sys;f=sorted(glob.glob('isolated/fit_%s_*.json'%sys.argv[1]),key=lambda p:json.load(open(p))['cost']);print(*(f if '$ALL' else f[:1]) or [sys.argv[1]])" $x | tr -d '\r')"; done
for x in $l; do while [ $(jobs -rp | wc -l) -ge 6 ]; do wait -n; done; "$BLENDER" --background --factory-startup --python-exit-code 1 --python look59.py -- "$W/isolated/look" $x > isolated/look/$(basename $x).txt 2>&1 & done; wait; grep -h "Error" isolated/look/*.txt | sort | uniq -c
python - $l <<'E'
import sys, os; from PIL import Image, ImageDraw
n = [os.path.basename(x).replace('.json', '').replace('fit_', '') for x in sys.argv[1:]]; z = 260; a = Image.new('RGB', (8*z, len(n)*z)); d = ImageDraw.Draw(a)
for j, x in enumerate(n):
    for i in range(8):
        f = f'isolated/look/l_{x}_{i}.png'
        if os.path.exists(f): a.paste(Image.open(f).convert('RGB').resize((z, z), Image.LANCZOS), (i*z, j*z))
    d.text((4, j*z+4), x, fill=(255, 255, 0))
a.save('e.jpg', quality=88)
E

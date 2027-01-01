# Grips without the game, into dev/b.jpg, six sides each: see.sh [names, name:seed, poses:all]. Needs a run of fit.sh first (it measures the things)
cd "$(dirname "$0")" || exit 1; . ../where.sh; rm -f ../isolated/see_*; "$BLENDER" --background --factory-startup --python-exit-code 1 --python see.py -- "${@:-wand}" 2>&1 | grep -E "^ROW|Error|line" | tee ../isolated/see.txt
cd ..; python - <<'P'
from PIL import Image, ImageDraw; import glob
n = [l.split(' ', 2)[2].strip() for l in open('isolated/see.txt') if l.startswith('ROW')]; z = 300; s = Image.new('RGB', (6*z, max(len(n), 1)*z)); d = ImageDraw.Draw(s)
for r, t in enumerate(n):
    for k in range(6): s.paste(Image.open(f'isolated/see_{r}_{k}.png').convert('RGB').resize((z, z), Image.LANCZOS), (k*z, r*z))
    d.text((6, r*z+4), t, fill=(255, 230, 120))
s.save('b.jpg', quality=90)
P

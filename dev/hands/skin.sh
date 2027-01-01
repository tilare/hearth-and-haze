# The bare hand and arm in the game, close up, into dev/b.jpg: skin.sh [grip]. Back, palm, thumb side, nails; then forearm outside, inside, from above, wrist, palm from below
cd "$(dirname "$0")/.." || exit 1; rm -f s9_skin_*; printf "skin134 $1\n" | SHOT=shot134 SIZE=1400x1050 bash snap.sh 2>&1 | grep -A3 "SCRIPT ERROR\|Parse"
python - <<'P'
from PIL import Image
s = Image.new('RGB', (2400, 1350))
for i, k in enumerate([0, 1, 4, 5, 6, 7, 8, 3]):
    p = Image.open(f's9_skin_{k}.png').convert('RGB'); W, H = p.size; s.paste(p.crop(((W-H)//2, 0, (W+H)//2, H)).resize((600, 600), Image.LANCZOS), (i % 4*600, i//4*600))
s.crop((0, 0, 2400, 1200)).save('b.jpg', quality=93)
P

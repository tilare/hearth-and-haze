# The whole hands in the game: look.sh [Tankard LongPipe Joint wand pet]. a.jpg the own view, b.jpg close up from five sides, c.jpg the cat
cd "$(dirname "$0")/.." || exit 1; n=${*:-Tankard LongPipe Joint wand pet}; rm -f s9_ow_* s9_pet_*; for x in $n; do [ $x = pet ] && echo "pet134" || echo "arms134 $x"; done | SHOT=shot134 AT_ONCE=5 SIZE=1280x720 bash snap.sh 2>/dev/null | grep -A3 "SCRIPT ERROR\|Parse"; grep -hE "^ARM|^PET" sh?.txt
python - $n <<'P'
import sys, os; from PIL import Image
n = [x for x in sys.argv[1:] if x != 'pet']; z = 460
if n:
    a = Image.new('RGB', (4*520, (len(n)+1)//2*400)); b = Image.new('RGB', (10*220, len(n)*220))
    for j, x in enumerate(n):
        for u in (0, 1):
            f = f's9_ow_{x}_{u}0.png'
            if os.path.exists(f): p = Image.open(f).convert('RGB'); W, H = p.size; a.paste(p.crop((int(W*.45), int(H*.45), W, H)).resize((520, 400), Image.LANCZOS), ((j % 2*2+u)*520, j//2*400))
            for i in range(1, 6):
                f = f's9_ow_{x}_{u}{i}.png'
                if os.path.exists(f): p = Image.open(f).convert('RGB'); W, H = p.size; b.paste(p.crop(((W-H)//2, 0, (W+H)//2, H)).resize((220, 220), Image.LANCZOS), ((u*5+i-1)*220, j*220))
    a.save('a.jpg', quality=92); b.save('b.jpg', quality=92)
if 'pet' in sys.argv:
    c = Image.new('RGB', (4*640, 2*360))
    for i, k in enumerate(('0', '1', '2', '3', '4', '1s', '3s')):
        f = f's9_pet_{k}.png'
        if os.path.exists(f): c.paste(Image.open(f).convert('RGB').resize((640, 360), Image.LANCZOS), (i % 4*640, i//4*360))
    c.save('c.jpg', quality=92)
P

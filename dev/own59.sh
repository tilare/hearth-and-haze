# How the slim wizard's own hands hold things, a.jpg (own view) and b.jpg, c.jpg (close up from five sides): own59.sh [names]
cd "$(dirname "$0")" || exit 1; n=${*:-Tankard Teacup BlissGlass LongPipe Joint WateringCan FishingRod Letter Lute wand book}; rm -f s9_ow_*
printf 'own59 %s\n' $n | SHOT=shot59 AT_ONCE=5 SIZE=1280x720 bash snap.sh; grep -h "^STRAIN" sh?.txt sh??.txt 2>/dev/null
python - $n <<'P'
import sys,os
from PIL import Image,ImageDraw
n=sys.argv[1:]; w=640; a=Image.new('RGB',(4*w,(len(n)+1)//2*360))
for j,x in enumerate(n):
    for u in range(2):
        f=f's9_ow_{x}_{u}0.png'
        if os.path.exists(f): a.paste(Image.open(f).convert('RGB').resize((w,360),Image.LANCZOS),((j%2*2+u)*w,j//2*360))
a.save('a.jpg',quality=88); z=300
for k in range(0,len(n),5):
    m=n[k:k+5]; b=Image.new('RGB',(5*z,2*len(m)*z))
    for j,x in enumerate(m):
        for u in range(2):
            for i in range(1,6):
                f=f's9_ow_{x}_{u}{i}.png'
                if os.path.exists(f): p=Image.open(f).convert('RGB'); W,h=p.size; b.paste(p.crop(((W-h)//2,0,(W+h)//2,h)).resize((z,z),Image.LANCZOS),((i-1)*z,(2*j+u)*z))
    b.save('bcd'[k//5]+'.jpg',quality=88)
P

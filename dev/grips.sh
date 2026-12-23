# How things are held, everything in one parallel run: grips.sh <classes or wand>. Makes pr.jpg (close up from all sides,
# at rest and in use) and vw.jpg (own view and mirror). Lines from standard input with EXTRA=1 are photographed as well.
cd "$(dirname "$0")" || exit 1; n=${*:-Tankard Joint wand LongPipe}; rm -f s9_vw_* s9_pr_* sh?.txt sh??.txt
{ [ -n "$EXTRA" ] && cat; printf 'pairown %s\n' $n; printf 'pairmir %s\n' $n; printf 'view %s\n' $n; } | SHOT_TIMEOUT=45 bash shots.sh | grep -A3 "SCRIPT\|SHADER"; grep -h "^BEND" sh?.txt sh??.txt 2>/dev/null
python - $n <<'P'
import sys,os
from PIL import Image
n=sys.argv[1:]; z=285; a=Image.new('RGB',(7*z,2*len(n)*z)); w=480; b=Image.new('RGB',(4*w,len(n)*270))
for j,x in enumerate(n):
    for u in range(2):
        for i in range(7):
            f=f's9_pr_{x}_{u}{i}.png'
            if os.path.exists(f): p=Image.open(f).convert('RGB'); W,h=p.size; a.paste(p.crop(((W-h)//2,0,(W+h)//2,h)).resize((z,z),Image.LANCZOS),(i*z,(2*j+u)*z))
    for i in range(4):
        f=f's9_vw_{x}{i}.png'
        if os.path.exists(f): p=Image.open(f).convert('RGB'); p=p.crop((240,135,960,540) if i<2 else (300,150,780,420)); b.paste(p.resize((w,270),Image.LANCZOS),(i*w,j*270))
a.save('pr.jpg',quality=90); b.save('vw.jpg',quality=90)
P

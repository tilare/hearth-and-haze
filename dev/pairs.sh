# Everything held, close up from all sides: pairs.sh out.jpg [names]; per name one row at rest and one in use
cd "$(dirname "$0")" || exit 1; o=$1; shift; printf 'pair %s\n' "$@" | SHOT_TIMEOUT=45 bash shots.sh | grep -A3 "SCRIPT\|SHADER"
python - "$o" "$@" <<'P'
import sys,os
from PIL import Image
o,n=sys.argv[1],sys.argv[2:]; z=285; im=Image.new('RGB',(7*z,2*len(n)*z))
for j,x in enumerate(n):
    for u in range(2):
        for i in range(7):
            f=f's9_pr_{x}_{u}{i}.png'
            if os.path.exists(f): p=Image.open(f).convert('RGB'); w,h=p.size; im.paste(p.crop(((w-h)//2,0,(w+h)//2,h)).resize((z,z),Image.LANCZOS),(i*z,(2*j+u)*z))
im.save(o,quality=90)
P

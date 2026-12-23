# The whole wizard holding things: wholes.sh out.jpg [names or book, wand]; at rest and in use, from the right and the left
cd "$(dirname "$0")" || exit 1; o=$1; shift; rm -f s9_wiz_wh_*; printf 'whole %s\n' "$@" | SHOT_TIMEOUT=45 bash shots.sh | grep -A3 "SCRIPT\|SHADER"
python - "$o" "$@" <<'P'
import sys,os
from PIL import Image
o,n=sys.argv[1],sys.argv[2:]; z=440; im=Image.new('RGB',(4*z,len(n)*z))
for j,x in enumerate(n):
    for i in range(4):
        f=f's9_wiz_wh_{x}{i}.png'
        if os.path.exists(f): p=Image.open(f).convert('RGB'); w,h=p.size; im.paste(p.crop(((w-h)//2,0,(w+h)//2,h)).resize((z,z),Image.LANCZOS),(i*z,j*z))
im.save(o,quality=90)
P

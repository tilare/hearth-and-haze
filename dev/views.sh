# How everything is held, as the player sees it: views.sh out.jpg [names]. Per name: own eyes at rest and in use, mirror at rest and in use
cd "$(dirname "$0")" || exit 1; o=$1; shift; rm -f s9_vw_*; printf 'view %s\n' "$@" | SHOT_TIMEOUT=45 bash shots.sh | grep -A3 "SCRIPT\|SHADER"; grep -h "^BEND" sh?.txt sh??.txt 2>/dev/null
python - "$o" "$@" <<'P'
import sys,os
from PIL import Image
o,n=sys.argv[1],sys.argv[2:]; w=480; im=Image.new('RGB',(4*w,len(n)*270))
for j,x in enumerate(n):
    for i in range(4):
        f=f's9_vw_{x}{i}.png'
        if os.path.exists(f):
            p=Image.open(f).convert('RGB')
            if i<2: p=p.crop((240,135,960,540))
            else: p=p.crop((300,150,780,420))
            im.paste(p.resize((w,270),Image.LANCZOS),(i*w,j*270))
im.save(o,quality=90)
P

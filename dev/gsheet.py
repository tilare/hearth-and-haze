import sys
from PIL import Image
# gsheet.py out.jpg <columns> <width> names... : grabbed pictures side by side; name:x:y:w:h (shares) cuts out a part
o,c,W=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); L=[]
for n in sys.argv[4:]:
    p=n.split(':'); m=Image.open(f'g_{p[0]}.png').convert('RGB'); w,h=m.size
    if len(p)>1: x,y,a,b=map(float,p[1:]); m=m.crop((int(x*w),int(y*h),int((x+a)*w),int((y+b)*h)))
    L.append(m.resize((W,W*m.size[1]//m.size[0]),Image.LANCZOS))
H=max(m.size[1] for m in L); s=Image.new('RGB',(c*W,((len(L)+c-1)//c)*H))
for i,m in enumerate(L): s.paste(m,((i%c)*W,(i//c)*H))
s.save(o,quality=92)

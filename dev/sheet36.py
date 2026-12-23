# sheet36.py out.jpg <columns> <width> <names>: a name may start with "-" for the picture from before
import sys,os
from PIL import Image
o,c,w,ns=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),sys.argv[4:]; h=w*9//16
im=Image.new('RGB',(w*c,h*((len(ns)+c-1)//c)))
for i,n in enumerate(ns):
    f=('before37/s9_'+n[1:] if n[0]=='-' else 's9_'+n)+'.png'
    if os.path.exists(f): im.paste(Image.open(f).convert('RGB').resize((w,h),Image.LANCZOS),(i%c*w,i//c*h))
    else: print('missing',n)
im.save(o,quality=88)

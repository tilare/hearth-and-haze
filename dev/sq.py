# sq.py out.jpg <columns> <width> <names>: square pictures on one sheet
import sys,os
from PIL import Image,ImageDraw
o,c,w,ns=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),sys.argv[4:]; im=Image.new('RGB',(w*c,w*((len(ns)+c-1)//c))); d=ImageDraw.Draw(im)
for i,n in enumerate(ns):
    f='s9_'+n+'.png'
    if os.path.exists(f): im.paste(Image.open(f).convert('RGB').resize((w,w),Image.LANCZOS),(i%c*w,i//c*w)); d.text((i%c*w+6,i//c*w+4),n,fill=(255,255,255))
    else: print('missing',n)
im.save(o,quality=88)

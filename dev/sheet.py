import sys
from PIL import Image
import os
o,c,ns=sys.argv[1],int(sys.argv[2]),sys.argv[3:]
im=Image.new('RGB',(720*c,405*((len(ns)+c-1)//c)))
for i,n in enumerate(ns):
    f='s9_'+n+'.png'
    if os.path.exists(f): im.paste(Image.open(f).resize((720,405)),(i%c*720,i//c*405))
    else: print('missing',n)
im.save(o)

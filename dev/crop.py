# crop.py out.jpg columns name:x:y:w ...  Square cut-outs of s9_<name>.png; x, y, w in percent of the width.
import sys
from PIL import Image
o,c,ns=sys.argv[1],int(sys.argv[2]),sys.argv[3:]
S=560; W=Image.new('RGB',(S*c,S*((len(ns)+c-1)//c)))
for i,n in enumerate(ns):
    n,x,y,w=n.split(':'); im=Image.open('s9_'+n+'.png').convert('RGB'); k=im.width/100; x,y,w=(float(q)*k for q in (x,y,w))
    W.paste(im.crop((int(x),int(y),int(x+w),int(y+w))).resize((S,S),Image.LANCZOS),(i%c*S,i//c*S))
W.save(o,quality=90)

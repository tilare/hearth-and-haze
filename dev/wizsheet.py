# Middle squares of the wizard's pictures on one sheet: wizsheet.py out.jpg <columns> <size> <names after s9_wiz_>
import sys
from PIL import Image
o,c,z=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); n=sys.argv[4:]; im=Image.new('RGB',(c*z,-(-len(n)//c)*z))
for i,x in enumerate(n):
    p=Image.open(f's9_wiz_{x}.png').convert('RGB'); w,h=p.size; im.paste(p.crop(((w-h)//2,0,(w+h)//2,h)).resize((z,z),Image.LANCZOS),(i%c*z,i//c*z))
im.save(o,quality=90)

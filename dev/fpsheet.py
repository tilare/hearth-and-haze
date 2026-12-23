# Close-ups of the player's own arms: fpsheet.py out.jpg <names after fp_>; per name the player's view, left, right, above, front
import sys,os
from PIL import Image
o=sys.argv[1]; n=sys.argv[2:]; z=400; v=['','_l','_r','_t','_f']; im=Image.new('RGB',(5*z,len(n)*z))
for j,x in enumerate(n):
    for i,k in enumerate(v):
        f=f's9_fp_{x}{k}.png'
        if not os.path.exists(f): continue
        p=Image.open(f).convert('RGB'); w,h=p.size
        p=p.crop((w-int(h*.95),h-int(h*.75),w-int(h*.2),h)) if not k else p.crop(((w-h)//2,0,(w+h)//2,h))
        im.paste(p.resize((z,z),Image.LANCZOS),(i*z,j*z))
im.save(o,quality=88)

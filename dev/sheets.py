# sheets.py out.jpg <columns> <width> <height> <names>
import sys; from PIL import Image
o,c,w,h=sys.argv[1],*map(int,sys.argv[2:5]); ns=sys.argv[5:]; im=Image.new('RGB',(w*c,h*((len(ns)+c-1)//c)))
for i,n in enumerate(ns):
    try: im.paste(Image.open('s9_'+n+'.png').convert('RGB').resize((w,h),Image.LANCZOS),(i%c*w,i//c*h))
    except FileNotFoundError: print('missing',n)
im.save(o,quality=88)

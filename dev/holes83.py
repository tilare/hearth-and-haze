# After `holes83` of shot83.gd: counts the pixels in which one looks out of the club, and says where
from PIL import Image; import glob
for f in sorted(glob.glob('s9_h_*.png')+glob.glob('s9_hx_*.png')):
    i=Image.open(f).convert('RGB'); b=i.tobytes(); at=[k//3 for k in range(0,len(b),3) if b[k+1]>225 and b[k+1]-b[k]>42 and b[k+1]-b[k+2]>22]
    if at: print(f[3:-4],len(at),[(k%i.width,k//i.width) for k in at[::max(1,len(at)//5)][:6]])

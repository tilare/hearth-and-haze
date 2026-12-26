# mv.sh <robe> <what>...: pictures of the slim wizard in motion, one run each, joined to a.jpg
cd "$(dirname "$0")"; r=$1; shift; rm -f s9_*; for w in "$@"; do echo "move57 $r $w"; done | AT_ONCE=4 SHOT=${SHOT:-shot57} SIZE=${SIZE:-640x640} bash snap.sh | grep -v NVIDIA; python - "$r" "$@" <<'P'
import sys,glob,re
from PIL import Image
r=sys.argv[1]; rows=[sorted(glob.glob(f's9_{w}_{r}*.png'),key=lambda n:(len(n),n)) for w in sys.argv[2:]]; w=min(330,int(2600/max(map(len,rows)))) if any(rows) else 0
im=Image.new('RGB',(w*max(map(len,rows)),w*len(rows)))
for j,q in enumerate(rows):
    for i,n in enumerate(q): im.paste(Image.open(n).convert('RGB').resize((w,w),Image.LANCZOS),(i*w,j*w))
im.save('a.jpg',quality=88); print([len(q) for q in rows])
P

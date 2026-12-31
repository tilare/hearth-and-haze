# Hides the old floor boards below the hand-made ones (the trees it once served are planted by room/forest.gd).
import re,os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from place import P
f=os.path.join(P,'room','tower_room.tscn'); s=open(f,encoding='utf8').read()
if not re.search(r'name="Boards"[^\n]*\n(?:[^\[\n][^\n]*\n)*layers = 0',s): s=re.sub(r'(\[node name="Boards"[^\n]*\n)',r'\1layers = 0\n',s); s=re.sub(r'(\[node name="Floor" type="CSGCombiner3D"[^\n]*\n)',r'\1layers = 0\n',s)
open(f,'w',encoding='utf8',newline='\n').write(s)

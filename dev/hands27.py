# The player's own hands and words get the layer that the mirror leaves out. Safe to run again.
import re,glob,os
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')); n=0
def mark(path,test):
    global n
    s=open(path,encoding='utf8',newline='').read()
    def one(m):
        global n
        if not test(m.group(2),m.group(3)): return m.group(0)
        n+=1; body=re.sub(r'^layers = \d+\r?\n','',m.group(4),flags=re.M); return m.group(1)+('layers = 64\r\n' if '\r\n' in m.group(1) else 'layers = 64\n')+body
    t=re.sub(r'(\[node name="([^"]+)" type="(?:MeshInstance3D|Label3D)" parent="([^"]+)"[^\]]*\]\r?\n)((?:[^\[\r\n][^\n]*\n)*)',one,s)
    if t!=s: open(path,'w',encoding='utf8',newline='').write(t)
hand=lambda name,parent:'Hand' in parent.split('/') or parent.endswith('Hand')
for f in glob.glob('items/*.tscn')+['grimoire/grimoire.tscn']: mark(f,hand)
mark('player/wand.tscn',lambda name,parent:name in('Skin','Cuff','Sleeve')); mark('characters/talker.tscn',lambda name,parent:name=='Label'); print('hands',n)
for f,a,b in (('visions/scenes/empty_room.tscn','current = true\n','cull_mask = 1048479\ncurrent = true\n'),):
    s=open(f,encoding='utf8',newline='').read()
    if 'cull_mask' not in s: s=s.replace(a.replace('\n','\r\n') if '\r\n' in s else a,b.replace('\n','\r\n') if '\r\n' in s else b,1); assert 'cull_mask' in s; open(f,'w',encoding='utf8',newline='').write(s)

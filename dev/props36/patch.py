# Puts the rounded meshes into the scenes, as text: only the "mesh" lines of the nodes change.
# patch.py <scene names>
import sys,os,re,json
D=os.path.dirname(os.path.abspath(__file__)); P=os.path.join(D,'..','..')
for n in sys.argv[1:]:
    f=os.path.join(P,n.replace('__','/')+'.tscn'); s=open(f,encoding='utf8').read(); head=json.load(open(os.path.join(D,'out',n+'.json')))
    s=re.sub(r'(?m)^\[ext_resource [^\n]*path="res://assets/models/rounded/[^\n]*\n','',s); blocks=re.split(r'(?m)^(?=\[)',s); at={}; root=None
    for i,b in enumerate(blocks):
        h=b.split('\n')[0]
        if not h.startswith('[node'): continue
        name=re.search(r' name="([^"]*)"',h)[1]; par=re.search(r' parent="([^"]*)"',h); path='.' if not par else name if par[1]=='.' else par[1]+'/'+name; at[path]=i
    ext=[];miss=[]
    for k,(path,_) in enumerate(head):
        if path not in at: miss.append(path); continue
        b=blocks[at[path]]; new=re.sub(r'(?m)^mesh = .*$','mesh = ExtResource("round_%03d")'%k,b)
        if 'mesh = ' not in b: miss.append(path); continue
        blocks[at[path]]=new; ext.append('[ext_resource type="ArrayMesh" path="res://assets/models/rounded/%s/%03d.res" id="round_%03d"]\n'%(n,k,k))
    s=''.join(blocks); i=s.index('\n',s.index('[gd_scene'))+1; s=s[:i]+'\n'+''.join(ext)+s[i:].lstrip('\n')
    # shapes nobody uses any more
    while True:
        gone=0; parts=re.split(r'(?m)^(?=\[)',s)
        for i,b in enumerate(parts):
            m=re.match(r'\[sub_resource type="(?:ArrayMesh|BoxMesh|CylinderMesh|SphereMesh|TorusMesh|PrismMesh|CapsuleMesh)"[^\n]* id="([^"]*)"',b)
            if m and s.count('SubResource("%s")'%m[1])==0: parts[i]=''; gone+=1
            m=re.match(r'\[ext_resource [^\n]* id="([^"]*)"',b)
            if m and s.count('ExtResource("%s")'%m[1])==0: parts[i]=''; gone+=1
        s=''.join(parts)
        if not gone: break
    s=re.sub(r'(\[gd_scene[^\]]*?) load_steps=\d+',r'\1',s); open(f,'w',encoding='utf8',newline='\n').write(s); print('PATCHED',n,len(ext),('missing',miss) if miss else '')

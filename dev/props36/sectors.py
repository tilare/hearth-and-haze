# Cuts the land around the tower into eight slices like a cake, so that only the slices in view are drawn:
#   sectors.py cut     writes out_slim/hero_sectors.*, for build36.gd (made36 sectors)
#   sectors.py put     gives the nodes their slices (children called Sector1 to Sector7), and does the same to the
#                      MultiMeshes of pines and trees. As text; may run again at any time, last of all.
import sys,os,re,json,math
D=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,D); from place import clean,path_of,P
N=8
MESHES=[('room/environment','Landscape/Village/House','village_houses'),('room/environment','Landscape/Mountain','mountains_near'),('room/environment','Landscape/Mountain2','mountains_far'),('room/environment','Landscape/Snowcap','mountain_snow'),
 ('room/valley','Land','valley_land'),('room/valley','SouthLand','valley_south'),('room/valley','SouthMountains','mountains_south'),('room/valley','SouthMountainsFar','mountains_south_far'),('room/valley','SouthSnow','mountains_south_snow')]
def blocks(sc): return re.split(r'(?m)^(?=\[)',open(os.path.join(P,sc+'.tscn'),encoding='utf8').read())
def moved(b):
    m=re.search(r'(?m)^transform = Transform3D\(([^)]*)\)',b); return [float(x) for x in m[1].split(',')] if m else [1,0,0,0,1,0,0,0,1,0,0,0]
def place_of(sc,node):
    B={path_of(b.split('\n')[0]):b for b in blocks(sc) if b.startswith('[node')}; t=[1,0,0,0,1,0,0,0,1,0,0,0]
    for i in range(len(node.split('/')),0,-1):
        a=moved(B['/'.join(node.split('/')[:i])]); t=[sum(a[3*r+k]*t[3*k+c] for k in range(3)) for r in range(3) for c in range(3)]+[sum(a[3*r+k]*t[9+k] for k in range(3))+a[9+r] for r in range(3)]
    return t
def slice_of(x,z): return int(((math.atan2(x,-z)+math.pi/N)%math.tau)/(math.tau/N))%N
def cut():
    sys.path.insert(0,os.path.join(D,'lib')); import numpy as np
    O=os.path.join(D,'out_slim'); head=[]; out=[]; have={}
    for f in('hero_valley','hero_room'):
        h=json.load(open(os.path.join(O,f+'.json'))); raw=open(os.path.join(O,f+'.bin'),'rb').read(); o=0
        for name,surfs,*_ in h:
            S=[]
            for s in surfs:
                q=[]
                for w in(3,3,3,4): q.append(np.frombuffer(raw,np.float32,s[1]*w,o).reshape(-1,w)); o+=s[1]*w*4
                S.append((s[0],q,np.frombuffer(raw,np.uint32,s[2],o).reshape(-1,3))); o+=s[2]*4
            have[name]=S
    for sc,node,mesh in MESHES:
        t=place_of(sc,node)
        for n in range(N):
            T=[]
            for mat,q,F in have[mesh]:
                c=q[0][F].mean(1); x=c@np.array(t[0:3])+t[9]; z=c@np.array(t[6:9])+t[11]; a=((np.arctan2(x,-z)+math.pi/N)%math.tau)/(math.tau/N); K=F[(a.astype(int)%N)==n]
                if not len(K): continue
                use,new=np.unique(K,return_inverse=True); T.append([mat,len(use),K.size]); out+=[v[use].tobytes() for v in q]+[new.astype(np.uint32).tobytes()]
            if T: head.append(['%s_s%d'%(mesh,n),T])
    json.dump(head,open(os.path.join(O,'hero_sectors.json'),'w')); open(os.path.join(O,'hero_sectors.bin'),'wb').write(b''.join(out)); print('SECTORS',len(head))
def put():
    made=[h[0] for h in json.load(open(os.path.join(D,'out_slim','hero_sectors.json')))]
    for sc in('room/environment','room/valley'):
        B=blocks(sc); gone={}   # what an earlier run made
        for i,b in enumerate(B):
            if re.match(r'\[node name="Sector\d"',b): B[i]=''
            m=re.match(r'\[sub_resource type="MultiMesh" id="(.*)_s(\d)"\]',b)
            if m: gone.setdefault(m[1],[]).append(b); B[i]=''
        s=''.join(B); ext=set()
        def buf(b): return [x.strip() for x in re.search(r'buffer = PackedFloat32Array\(([^)]*)\)',b)[1].split(',')]
        subs=''; B=re.split(r'(?m)^(?=\[)',s); extra={}
        for i,b in enumerate(B):
            m=re.match(r'\[sub_resource type="MultiMesh" id="([^"]*)"\]',b)
            if m:
                f=buf(b)+[x for g in gone.get(m[1],[]) for x in buf(g)]; sl=[[] for _ in range(N)]
                for k in range(0,len(f),12): sl[slice_of(float(f[k+3]),float(f[k+11]))]+=f[k:k+12]
                full=[n for n in range(N) if sl[n]]; new=''
                for j,n in enumerate(full):
                    q=re.sub(r'instance_count = \d+','instance_count = %d'%(len(sl[n])//12),b); q=re.sub(r'buffer = PackedFloat32Array\([^)]*\)',lambda _:'buffer = PackedFloat32Array(%s)'%', '.join(sl[n]),q)
                    if j: q=q.replace('id="%s"'%m[1],'id="%s_s%d"'%(m[1],n))
                    new+=q
                B[i]=new; extra[m[1]]=['%s_s%d'%(m[1],n) for n in full[1:]]
        for i,b in enumerate(B):
            if not b.startswith('[node'): continue
            p=path_of(b.split('\n')[0]); m=re.search(r'multimesh = SubResource\("([^"]*)"\)',b); keep=[l for l in b.split('\n')[1:] if re.match('material_override|cast_shadow|gi_mode|layers',l)]
            if m and m[1] in extra: B[i]=b.rstrip('\n')+'\n\n'+''.join('[node name="Sector%d" type="MultiMeshInstance3D" parent="%s"]\n%s\n\n'%(int(e[-1]),p,'\n'.join(keep+['multimesh = SubResource("%s")'%e])) for e in extra[m[1]])
            for sc2,node,mesh in MESHES:
                if sc2==sc and node==p:
                    L=[x for x in made if re.fullmatch(mesh+r'_s\d',x)]; ext|=set(L); head=re.sub(r'(?m)^mesh = .*$','mesh = ExtResource("made_%s")'%L[0],b.rstrip('\n'))
                    B[i]=head+'\n\n'+''.join('[node name="Sector%d" type="MeshInstance3D" parent="%s"]\n%s\n\n'%(int(x[-1]),p,'\n'.join(keep+['mesh = ExtResource("made_%s")'%x])) for x in L[1:])
        s=''.join(B); s=re.sub(r'(?m)^\[ext_resource [^\n]*id="made_\w*_s\d"\]\n','',s); i=s.index('\n',s.index('[gd_scene'))+1
        s=s[:i]+'\n'+''.join('[ext_resource type="ArrayMesh" path="res://assets/models/wizard_props/%s.res" id="made_%s"]\n'%(m,m) for m in sorted(ext))+s[i:].lstrip('\n'); open(os.path.join(P,sc+'.tscn'),'w',encoding='utf8',newline='\n').write(clean(s)); print('SECTORS in',sc,len(extra),'forests')
if __name__=='__main__': {'cut':cut,'put':put}[sys.argv[1]]()

# Puts hand-made models on nodes, as text: place.py <group names>. What they replace is removed.
import sys,os,re,json
D=os.path.dirname(os.path.abspath(__file__)); P=os.path.join(D,'..','..')
def path_of(h):
    name=re.search(r' name="([^"]*)"',h)[1]; par=re.search(r' parent="([^"]*)"',h); return '.' if not par else name if par[1]=='.' else par[1]+'/'+name
def clean(s):
    while True:
        gone=0; parts=re.split(r'(?m)^(?=\[)',s)
        for i,b in enumerate(parts):
            m=re.match(r'\[(sub|ext)_resource [^\n]* id="([^"]*)"',b)
            if m and s.count('%sResource("%s")'%(m[1].capitalize(),m[2]))==0: parts[i]=''; gone+=1
        s=''.join(parts)
        if not gone: return s
def put(places):
    by={}
    for q in places: by.setdefault(q['scene'],[]).append(q)
    for sc,qs in by.items():
        f=os.path.join(P,sc+'.tscn'); s=open(f,encoding='utf8').read(); blocks=re.split(r'(?m)^(?=\[)',s); ext={}; miss=[]
        for q in qs:
            for i,b in enumerate(blocks):
                if not b.startswith('[node'): continue
                p=path_of(b.split('\n')[0])
                if any(p==r or p.startswith(r+'/') for r in q['remove']): blocks[i]=''; continue
                if p!=q['node']: continue
                q['hit']=1; h,*rest=b.rstrip('\n').split('\n'); rest=[l for l in rest if not re.match(r'(mesh|multimesh%s%s) = '%('' if q.get('over') else r'|surface_material_override/\d+','' if q.get('stay') else '|transform'),l) and not (l.startswith('material_override') and not q['keep'])]
                if 'instance=' in h: h=re.sub(r' type="Node3D"','',h); h=re.sub(r' instance=ExtResource\("[^"]*"\)',' type="MeshInstance3D"',h)
                h=h.replace('type="MultiMeshInstance3D"','type="MeshInstance3D"').replace('type="Node3D"','type="MeshInstance3D"')
                a=q['at']; t=[] if not a else ['transform = Transform3D(%s)'%(', '.join('%g'%x for x in a) if len(a)==12 else '1, 0, 0, 0, 1, 0, 0, 0, 1, '+', '.join('%g'%x for x in a))]
                ext[q['mesh']]=1; blocks[i]='\n'.join([h]+[l for l in rest if l.startswith('unique_name')]+t+[l for l in rest if not re.match('unique_name|surface_mat',l)]+['mesh = ExtResource("made_%s")'%q['mesh']]+[l for l in rest if l.startswith('surface_mat')])+'\n\n'
            if not q.get('hit'): miss.append(q['node'])
        s=''.join(blocks); s=re.sub(r'(?m)^\[ext_resource [^\n]*id="made_(%s)"\]\n'%'|'.join(ext),'',s) if ext else s; i=s.index('\n',s.index('[gd_scene'))+1
        s=s[:i]+'\n'+''.join('[ext_resource type="ArrayMesh" path="res://assets/models/wizard_props/%s.res" id="made_%s"]\n'%(m,m) for m in ext)+s[i:].lstrip('\n'); s=clean(s); open(f,'w',encoding='utf8',newline='\n').write(s); print('PLACED',sc,len(ext),miss or '')
if __name__=='__main__':
    for n in sys.argv[1:]: put(json.load(open(os.path.join(D,'out','place_'+n+'.json'))))

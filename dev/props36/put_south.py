# Text edits that put the land behind the tower and the birds into the scenes: nodes for the meshes of
# make_valley.py, and two MultiMeshes of pines and trees with their places. May run again at any time.
import os,re,math,random,sys
D=os.path.dirname(os.path.abspath(__file__)); P=os.path.join(D,'..','..'); sys.path.insert(0,D)
from place import clean
src=open(os.path.join(D,'make_valley.py'),encoding='utf8').read(); SOUTH=eval(re.search(r'^SOUTH=(.*)$',src,re.M)[1]); HILLS=eval(re.search(r'^HILLS=(.*)$',src,re.M)[1])
FARMS=[(78,120),(-78,112),(20,172),(140,84)]; ROAD=[(-46,40),(-60,78),(-40,112),(0,140),(8,170),(30,210),(20,270),(-30,350)]; RIVER=[(130,-62),(300,-20),(640,70)]
def near(p,line): 
    best=1e9
    for a,b in zip(line,line[1:]):
        d=(b[0]-a[0],b[1]-a[1]); t=max(0,min(1,((p[0]-a[0])*d[0]+(p[1]-a[1])*d[1])/(d[0]**2+d[1]**2))); best=min(best,math.hypot(p[0]-a[0]-d[0]*t,p[1]-a[1]-d[1]*t))
    return best
def clear(p,extra=0):
    for x,z,w,d,yaw,_ in SOUTH:
        a=math.radians(yaw); dx,dz=p[0]-x,p[1]-z; u=dx*math.cos(a)-dz*math.sin(a); v=dx*math.sin(a)+dz*math.cos(a)
        if abs(u)<w/2+4+extra and abs(v)<d/2+4+extra: return False
    return all(math.hypot(p[0]-x,p[1]-z)>17+extra for x,z in FARMS) and near(p,ROAD)>6+extra and near(p,RIVER)>22+extra and all(math.hypot(p[0]-h[0],p[1]-h[1])>h[2]*.62 for h in HILLS)
random.seed(8)
def lump(x,z): return math.sin(x*.045+2*math.sin(z*.021))+math.sin(z*.052+1.7*math.sin(x*.026))
def places(n,lo,hi,pine):
    out=[]
    while len(out)<n:
        a=math.radians(random.uniform(108,252)); r=math.sqrt(random.uniform(lo*lo,hi*hi)); p=(math.sin(a)*r,-math.cos(a)*r)
        if not clear(p,0 if pine else -2): continue
        if pine and lump(*p)<random.uniform(-1.1,.1): continue
        g=random.uniform(0,math.tau); y=0
        for x,z,hr,hh,_ in HILLS:
            d=math.hypot(p[0]-x,p[1]-z)/hr
            if d<1: y=max(y,hh*max(0,1-d)**1.1*.95)
        if pine: h=random.uniform(8,17)*(1+.12*lump(*p)); w=h*random.uniform(.22,.30); yy=y+h/2
        else: h=random.uniform(6,12); w=h; yy=y
        out+=[(w*math.cos(g),0,w*math.sin(g),p[0],0,h,0,yy,-w*math.sin(g),0,w*math.cos(g),p[1])]
    return out
f=os.path.join(P,'room/valley.tscn'); s=open(f,encoding='utf8').read()
s=re.sub(r'(?ms)^\[node name="South[^\n]*\n.*?(?=^\[|\Z)','',s); s=re.sub(r'(?ms)^\[sub_resource type="MultiMesh" id="South_[^\n]*\n.*?(?=^\[|\Z)','',s); s=re.sub(r'(?m)^\[ext_resource [^\n]*id="made_(valley_south|mountains_south\w*)"\]\n','',s)
ext='';sub='';nodes=''
for m in('valley_south','mountains_south','mountains_south_far','mountains_south_snow'): ext+='[ext_resource type="ArrayMesh" path="res://assets/models/wizard_props/%s.res" id="made_%s"]\n'%(m,m); nodes+='[node name="South%s" type="MeshInstance3D" parent="."]\ncast_shadow = 0\ngi_mode = 0\nmesh = ExtResource("made_%s")\n\n'%({'valley_south':'Land','mountains_south':'Mountains','mountains_south_far':'MountainsFar','mountains_south_snow':'Snow'}[m],m)
for m in('pine_a','pine_b','tree_a','tree_b','tree_c'):
    if 'id="made_%s"]'%m not in s: ext+='[ext_resource type="ArrayMesh" path="res://assets/models/wizard_props/%s.res" id="made_%s"]\n'%(m,m)
for nm,mesh,n,lo,hi,pine in(('PinesA','pine_a',1100,66,385,1),('PinesB','pine_b',1100,66,385,1),('TreesA','tree_a',150,70,330,0),('TreesB','tree_b',45,70,330,0),('TreesC','tree_c',30,70,330,0)):
    q=places(n,lo,hi,pine); sub+='[sub_resource type="MultiMesh" id="South_%s"]\ntransform_format = 1\ninstance_count = %d\nmesh = ExtResource("made_%s")\nbuffer = PackedFloat32Array(%s)\n\n'%(nm,n,mesh,', '.join('%.5g'%x for t in q for x in t)); nodes+='[node name="South%s" type="MultiMeshInstance3D" parent="."]\ncast_shadow = 0\ngi_mode = 0\nmultimesh = SubResource("South_%s")\n\n'%(nm,nm)
i=s.index('\n',s.index('[gd_scene'))+1; s=s[:i]+'\n'+ext+s[i:].lstrip('\n'); i=s.index('[sub_resource'); s=s[:i]+sub+s[i:]; s=s.rstrip('\n')+'\n\n'+nodes
open(f,'w',encoding='utf8',newline='\n').write(s)
f=os.path.join(P,'climate/weather_effects.tscn'); s=open(f,encoding='utf8').read()
if 'made_valley_bird' not in s:
    s=s.replace('mesh = SubResource("ArrayMesh_aov0h")','mesh = ExtResource("made_valley_bird")'); s=re.sub(r'(?ms)^\[sub_resource type="ArrayMesh" id="ArrayMesh_aov0h"\]\n.*?(?=^\[)','',s); i=s.index('\n',s.index('[gd_scene'))+1; s=s[:i]+'\n[ext_resource type="ArrayMesh" path="res://assets/models/wizard_props/valley_bird.res" id="made_valley_bird"]\n'+s[i:].lstrip('\n'); open(f,'w',encoding='utf8',newline='\n').write(s)
print('SOUTH',len(SOUTH),'fields')

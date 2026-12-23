# Puts the wizard's own arms (player/wizard/wizard_arm.gd) into every scene with a hand. Change values here
# and run again: each run replaces the arms and leaves the rest of the scene alone.
import re,os,math
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
S='res://player/wizard/wizard_arm.gd'
def axes(x,y,z): return [x,y,z]
def norm(a): l=math.sqrt(sum(q*q for q in a)); return [q/l for q in a]
def cross(a,b): return [a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]]
def face(back,thumb):
    "basis from where the back of a right hand (the palm of a left one) and the thumb point"
    x=norm(back); z=norm(cross(x,thumb)); return [x,cross(z,x),z]
ID=face([1,0,0],[0,1,0])
# scene, parent: side, place, basis, forearm in the parent's space, and what differs from the script's own values
def hand_along(back,z):
    "the same from the back of the hand and where the fingers come from"
    z=norm(z); k=sum(p*q for p,q in zip(back,z)); x=norm([p-k*q for p,q in zip(back,z)]); return [x,cross(z,x),z]
from gripsolve import wrap,pinch,slab,sub
K=.85                     # size of the arms before the player's eyes
def grip(g,**more): return dict(index=tuple(g['index']),fingers=tuple(g['fingers']),thumb=tuple(g['thumb']),hold=tuple(g['hold']),**more)
def across(up,dip=.45):
    """a pinched stick that points along -Z: it leaves the hand past the little finger, `dip` of it away from the
    palm. `up` is where the back of the hand looks, seen along the stick"""
    c=(1-dip*dip)**.5; u=norm([up[0],up[1],0]); b=[c*u[0],c*u[1],dip]; t=[-dip*u[0],-dip*u[1],c]; return [b,t,cross(b,t)]
flat=dict(index=(.12,.2),fingers=(.12,.2),thumb=(.1,0.0,.1),hold=(.845,-.031,.004))
L=face([0,0,-1],[.5,.85,0]); BR=face([0,0,-1],[.5,.85,0]); BL=face([0,0,1],[-.5,.85,0])
BOWL=hand_along([1,0,0],[.0,-.1,1])
# Fitted to the real hand and the real shape by dev/gripmesh.py, for a right hand: where the arm's origin lies in the
# item, how it is turned there, and the angles
FIT={
 'teacup':dict(at=(0.0860,0.0520,0.0000),basis=[(0.9845,0.0664,-0.1621),(-0.0989,0.9746,-0.2011),(0.1447,0.2140,0.9661)],index=(1.3383,0.4918),fingers=(0.9303,1.2410),thumb=(0.4967,0.5135,0.7306),hold=(0.8569,-0.0397,-0.0051)),
 'tankard':dict(at=(0.0990,0.0960,-0.0015),basis=[(0.7631,-0.0446,-0.6447),(0.0926,0.9949,0.0408),(0.6396,-0.0909,0.7633)],index=(0.9870,1.2348),fingers=(1.1721,0.9608),thumb=(0.0584,-0.0160,0.7726),hold=(0.8455,-0.0420,-0.0057)),
 'can':dict(at=(0.0000,0.1120,0.1430),basis=[(0.9966,0.0450,0.0688),(-0.0588,0.9749,0.2147),(-0.0575,-0.2180,0.9743)],index=(0.5262,1.3630),fingers=(1.0832,1.6060),thumb=(-0.1877,0.0347,1.0506),hold=(0.8368,-0.0426,0.0118)),
 'joint':dict(at=(0.0000,0.0000,-0.0310),basis=[(0.8918,0.0168,0.4522),(-0.4498,0.1434,0.8816),(-0.0500,-0.9895,0.1354)],index=(1.0271,0.2998),fingers=(0.6390,0.6400),thumb=(1.0457,1.2635,0.5353),hold=(0.8609,-0.0547,0.0467)),
 'wand':dict(at=(0.0000,0.0000,-0.0350),basis=[(0.8053,0.5868,0.0842),(-0.4714,0.7200,-0.5093),(-0.3595,0.3705,0.8565)],index=(0.4099,0.8097),fingers=(1.1479,0.0535),thumb=(0.3575,0.5427,0.2949),hold=(0.8910,-0.0526,0.0350)),
}
def fit(n,**more): return {**{k:FIT[n][k] for k in ('index','fingers','thumb','hold')},**more}
A=[
 ('items/tankard.tscn','Hand',1,('item',FIT['tankard']['at']),FIT['tankard']['basis'],(.42,-.42,.80),fit('tankard',sleeve_back=-.01)),
 ('items/teacup.tscn','Hand',1,('item',FIT['teacup']['at']),FIT['teacup']['basis'],(.42,-.42,.80),fit('teacup',sleeve_back=-.01)),
 ('items/fishing_rod.tscn','Hand',1,(0,0,0),ID,(.35,-.58,.73),grip(wrap(.015/K),sleeve_back=.07)),
 ('items/long_pipe.tscn','Hand',1,('item',(0,-.058,-.534)),BOWL,(.41,-.48,.77),grip(wrap(.030/K,.845),sleeve_back=.08)),
 ('items/watering_can.tscn','Hand',1,('item',FIT['can']['at']),FIT['can']['basis'],(.36,-.78,.52),fit('can',sleeve_back=.12,elbow=(.40,-.66,-.02))),
 ('player/wand.tscn','Grip',1,FIT['wand']['at'],FIT['wand']['basis'],(.34,-.40,.85),fit('wand',sleeve_back=.03)),
 ('items/joint.tscn','Hand',1,FIT['joint']['at'],FIT['joint']['basis'],(.6,-.5,.6),fit('joint',sleeve_back=.0)),
 ('items/letter.tscn','Hand',1,(-.006,.052,0),L,(.725,-.58,.37),grip(slab(.002),sleeve_back=.05)),
 ('items/lute.tscn','Hand/RightHand',1,(0,.0,.0),face([0,1,0],[-1,0,0]),(.397,-.088,.913),dict(index=(.6,.9),fingers=(.5,.8),thumb=(.4,-.1,.3),hold=(.845,-.052,.004),sleeve_back=0.0)),
 ('items/lute.tscn','Hand/LeftHand',0,(0,0,0),face([-1,0,0],[0,-1,0]),(.338,.044,.94),grip(wrap(.026/K))),
 ('grimoire/grimoire.tscn','Book/LeftHalf/Hand',0,(-.188,-.080,-.012),BL,(-.323,-.916,.237),grip(slab(.030/K))),
 ('grimoire/grimoire.tscn','Book/RightHalf/Hand',1,(.188,-.080,-.012),BR,(.323,-.916,.237),grip(slab(.030/K))),
 ('props/petting_hand.tscn','.',0,(0,0,0),face([0,-1,0],[1,0,0]),(0,0,1),dict(sleeve_back=.09,**flat)),
]
f3=lambda v:', '.join('%.5g'%(q+0.0) for q in v)
# what the hand may turn around (in the parent's space; the thumb's axis if missing) and how far, and the elbow
Z=(0,0,1); PLAY={'items/tankard.tscn':((0,1,0),.10),'items/teacup.tscn':((0,1,0),.10),'items/fishing_rod.tscn':(None,1.5),'items/long_pipe.tscn':(None,1.0),'items/watering_can.tscn':(None,.7),'player/wand.tscn':(Z,.5),
 'items/joint.tscn':(Z,2.0),'items/letter.tscn':('palm',1.2),'Hand/RightHand':('palm',1.0),'Hand/LeftHand':(None,1.0),'grimoire/grimoire.tscn':('palm',1.2),'props/petting_hand.tscn':(None,0)}
done={}
for path,parent,side,at,b,arm,more in A:
    s=done.get(path) or open(path,encoding='utf8',newline='').read(); crlf='\r\n' in s; s=s.replace('\r\n','\n')
    # the old hand, or the arm of an earlier run
    old=[parent+'/Hand'] if parent=='Hand/LeftHand' else [parent]
    for p in {parent,*old}:
        for n in ('Skin','Cuff','Sleeve','Arm','Cloth'):
            q={p,p+'/Arm',p+'/Arm/Sleeve'} if path.startswith('props/') else {p}
            for w in q: s=re.sub(r'\[node name="%s" [^\]]*parent="%s"[^\]]*\]\n(?:[^\[\n][^\n]*\n)*\n?'%(n,re.escape(w.removeprefix('./'))),'',s)
    s=re.sub(r'\[node name="Hand" type="Node3D" parent="Hand/LeftHand"[^\]]*\]\n(?:[^\[\n][^\n]*\n)*\n?','',s)
    if S not in s:
        i=s.index('\n',s.rindex('[ext_resource') if '[ext_resource' in s else 0)+1; s=s[:i]+f'[ext_resource type="Script" path="{S}" id="arm29"]\n'+s[i:]
    if at[0]=='item':   # a place in the item instead of the hand's node
        q=[float(x) for x in re.search(r'\[node name="Hand" [^\]]*parent="\."[^\]]*\]\n(?:[^\[\n][^\n]*\n)*?transform = Transform3D\(([^)]*)\)',s).group(1).split(',')]; e=sub(at[1],q[9:]); at=[sum(q[3*r+c]*e[r] for r in range(3)) for c in range(3)]; b=[[sum(q[3*r+c]*v[r] for r in range(3)) for c in range(3)] for v in b]
    d=[sum(b[c][r]*arm[r] for r in range(3)) for c in range(3)]   # the forearm in the arm's own space
    t=[b[c][r] for r in range(3) for c in range(3)]+list(at)
    body=f'unique_name_in_owner = true\n' if path.startswith('props/') else ''
    body+=f'transform = Transform3D({f3(t)})\nscript = ExtResource("arm29")\nside = {side}\nforearm = Vector3({f3(d)})\n'
    ax,far=PLAY.get(parent) or PLAY[path]; ax=(0,1,0) if ax is None else (1,0,0) if ax=='palm' else tuple(sum(b[c][r]*ax[r] for r in range(3)) for c in range(3))
    body+=f'axis = Vector3({f3(ax)})\nplay = {float(far)}\n'+('follows = false\n' if path.startswith('props/') else '')+('elbow = Vector3(-0.33, -0.5, 0)\n' if side==0 else '')
    for k,v in more.items(): body+=f'{k} = Vector{len(v)}({f3(v)})\n' if isinstance(v,tuple) else f'{k} = {float(v)}\n'
    node=f'[node name="Arm" type="Node3D" parent="{parent}"]\n{body}\n'
    # right after its parent
    if parent=='.': i=s.index('\n\n',s.index('[node '))+2
    else:
        up,_,name=parent.rpartition('/'); m=re.search(r'\[node name="%s" [^\]]*parent="%s"[^\]]*\]\n(?:[^\[\n][^\n]*\n)*\n?'%(name,re.escape(up or '.')),s); i=m.end()
    s=s[:i]+node+s[i:]
    # what nothing uses any more
    while True:
        gone=None
        for m in re.finditer(r'\[(sub|ext)_resource [^\]]*?\bid="([^"]+)"\]\n',s):
            if s.count(('SubResource' if m[1]=='sub' else 'ExtResource')+f'("{m[2]}")')==0: gone=m; break
        if not gone: break
        e=re.compile(r'^\[(?:sub_resource|ext_resource|node|connection)',re.M).search(s,gone.end()); s=s[:gone.start()]+s[e.start():]
    done[path]=s.replace('\n','\r\n') if crlf else s
for p,s in done.items(): open(p,'w',encoding='utf8',newline='').write(s)
print('arms in',len(done),'scenes')

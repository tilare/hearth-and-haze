# Rebuilds the shapes of whole scenes: smooth, rounded, with painted creases and worn edges.
# blender --background --python round.py -- <scene names as in in/>. Reads in/, writes out/. Run through build36.sh.
import bpy, bmesh, sys, os, json, math, hashlib, numpy as np
D=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,D)
from shapes import *
from mathutils import Vector
from mathutils.bvhtree import BVHTree
# per scene: bevel = how round the edges are, skip = nodes left alone, soft = nodes only smoothed
SPECIAL=json.load(open(os.path.join(D,'special.json'))) if os.path.exists(os.path.join(D,'special.json')) else {}
WEAR={1:.30,2:.26,3:.30,4:.10,5:.05,6:.1,0:.08}
COUNT={}
def soft(v,f,angle=48,rough=None):
    # smooth where it is meant to be round, sharp elsewhere
    w,inv=weld(v); a=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); fn=-unit(a); area=np.linalg.norm(a,axis=1); at={}
    for i,t in enumerate(f):
        for c in t: at.setdefault(int(inv[c]),[]).append(i)
    V=[];N=[];F=[];lim=math.cos(math.radians(angle)); key={}
    for i,t in enumerate(f):
        if area[i]<1e-12: continue
        g=[]
        for c in t:
            q=np.array(at[int(inv[c])]); ok=fn[q]@fn[i]>lim; n=unit((fn[q][ok]*area[q][ok,None]).sum(0)); k=(int(inv[c]),*np.round(n,2))
            if k not in key: key[k]=len(V); V.append(v[c]); N.append(n)
            g.append(key[k])
        F.append(g)
    if not V: return None
    p=Piece(V,N,F,kind='soft'); q=p.v-p.v.mean(0); 
    try: p.axis=np.linalg.svd(q if len(q)<4000 else q[::7],full_matrices=False)[2][0]
    except Exception: pass
    return p
def beveled(W,T,bevel,size):
    # any other solid: straight faces keep straight, edges get round, gentle bends get smooth
    bm=bmesh.new(); vs=[bm.verts.new(Vector(p)) for p in W]
    for t in T:
        if len(set(t))==3:
            try: bm.faces.new([vs[t[0]],vs[t[2]],vs[t[1]]])
            except ValueError: pass
    bm.normal_update(); bmesh.ops.dissolve_limit(bm,angle_limit=math.radians(1.2),verts=bm.verts[:],edges=bm.edges[:]); bm.normal_update()
    e=[x for x in bm.edges if len(x.link_faces)==2 and x.calc_face_angle(0)>math.radians(32)]; r=min(size*.09,.022)*bevel
    short=min([x.calc_length() for x in e],default=0); r=min(r,max(short*.42,.0008))
    if e: bmesh.ops.bevel(bm,geom=e+[v for v in bm.verts if any(x in v.link_edges for x in e)] if len(e)<400 else e,offset=r,segments=2,profile=.5,affect='EDGES',clamp_overlap=True)
    bmesh.ops.triangulate(bm,faces=bm.faces[:]); bm.normal_update(); bm.verts.index_update(); V=np.array([v.co[:] for v in bm.verts]); F=np.array([[v.index for v in f.verts] for f in bm.faces])
    # points on the round edge are worn
    wear=np.array([min(1,sum(x.calc_face_angle(0) for x in v.link_edges if len(x.link_faces)==2)/2.2) for v in bm.verts]); bm.free()
    if not len(F): return None
    p=soft(V,F[:,::-1],62); 
    if p is None: return None
    look={tuple(np.round(a,6)):w for a,w in zip(V,wear)}; p.wear=np.array([look.get(tuple(np.round(a,6)),0) for a in p.v]); p.kind='solid'; return p
def pieces(v,n,f,opt):
    out=[]; sheets=[]; rods=[]; bevel=opt.get('bevel',1.0)
    def tally(k): COUNT[k]=COUNT.get(k,0)+1
    def flush():
        nonlocal rods
        i=0
        while i<len(rods):
            a=rods[i]; chain=[a]; j=i+1
            while j<len(rods):
                b=rods[j]; q=chain[-1]
                if b[4]!=q[4] or np.linalg.norm(b[0]-q[1])>1e-4 or np.linalg.norm(unit(b[1]-b[0])-unit(q[1]-q[0]))>1.25: break
                chain.append(b); j+=1
            if len(chain)>1:
                loop=np.linalg.norm(chain[-1][1]-chain[0][0])<1e-4 and len(chain)>4; P=[c[0] for c in chain]+([] if loop else [chain[-1][1]]); r=[c[2] for c in chain]+([] if loop else [chain[-1][3]]); out.append(tube(P,r,loop,chain[0][4])); tally('rope')
            else: out.append(turned(a[5],bevel)); tally('rod')
            i=j if len(chain)>1 else i+1
        rods=[]
    for T in split(v,f):
        t=f[T]; idx=np.unique(t); W,inv=weld(v[idx]); m=np.full(len(v),-1); m[idx]=inv; g=m[t]; g=g[(g[:,0]!=g[:,1])&(g[:,1]!=g[:,2])&(g[:,0]!=g[:,2])]
        if not len(g): continue
        if len(W)<=3: sheets.append(t); continue
        E=np.concatenate([g[:,[0,1]],g[:,[1,2]],g[:,[2,0]]]); E.sort(1); _,cnt=np.unique(E,axis=0,return_counts=True); closed=(cnt==2).all(); size=np.ptp(W,axis=0); size=float(np.sort(size)[1])
        if opt.get('soft'): p=soft(v,t,opt.get('angle',50)); out.append(p) if p else None; tally('soft'); continue
        if closed and len(W)==8:
            p=box(W,bevel)
            if p: flush() if rods else None; out.append(p); tally('box'); continue
        if len(W)>6:
            p=ring(v[idx],None) if closed and len(W)-len(cnt)+len(g)==0 else None
            if p: out.append(p); tally('ring'); continue
            if closed or len(W)>12:
                rows=rows_of(W,g) if closed else None
                if rows and len(rows)>2:
                    rd=rod_of(rows)
                    if rd: rods.append((*rd,rows)); continue
                    flush(); out.append(turned(rows,bevel)); tally('turned'); continue
        flush()
        p=None
        if closed and len(g)<900:
            try: p=beveled(W,g,bevel,max(size,.004))
            except Exception as e: print('  bevel failed',e)
        if p is None: p=soft(v,t); tally('open')
        else: tally('solid')
        if p: out.append(p)
    flush()
    if sheets:
        p=soft(v,np.concatenate(sheets),35); tally('sheets')
        if p: out.append(p)
    return out
def go(name):
    meshes=json.load(open(os.path.join(D,'in',name+'.json'))); spec=SPECIAL.get(name,{}); done=[]
    rng=np.random.default_rng(int(hashlib.md5(name.encode()).hexdigest()[:8],16))
    for m in meshes:
        opt={k:v for k,v in spec.items() if k!='nodes'}
        for k,o in spec.get('nodes',{}).items():
            if m['path'].startswith(k): opt.update(o)
        if opt.get('skip'): continue
        t=np.array(m['t']); B=t[:9].reshape(3,3); s=np.linalg.norm(B,axis=1); s=np.where(s<1e-6,1,s); surf=[]
        for q in m['surfaces']:
            v=np.array(q['v']).reshape(-1,3)*s; f=np.array(q['i']).reshape(-1,3); n=np.array(q['n']).reshape(-1,3) if q['n'] else np.zeros_like(v)
            if not q['mat']: surf.append((q,None,(v,n,f))); continue
            surf.append((q,pieces(v,n,f,opt),None))
        done.append((m,s,B/s[:,None],t[9:],surf,opt))
    paint(name,done,rng)
def paint(name,done,rng):
    # the whole scene, for the shadows in its corners
    vs=[];fs=[];b=0
    for m,s,B,o,surf,opt in done:
        if not m['seen']: continue
        for q,ps,raw in surf:
            for p in ps or []:
                if len(p.f): vs.append(p.v@B+o); fs.append(p.f+b); b+=len(p.v)
    tree=BVHTree.FromPolygons(np.concatenate(vs).tolist(),np.concatenate(fs).tolist()) if vs else None
    dirs=[]; R=14
    for i in range(R): z=1-(i+.5)/R*.92; a=i*2.399963; r=math.sqrt(1-z*z); dirs.append((r*math.cos(a),r*math.sin(a),z))
    dirs=np.array(dirs); head=[]; blob=[]; total=0
    for m,s,B,o,surf,opt in done:
        hs=[]
        for q,ps,raw in surf:
            if ps is None:
                v,n,f=raw; V=v/s; N=n; A=np.tile((1.,0,0),(len(V),1)); C=np.ones((len(V),4)); F=f
            else:
                stuff=q['mat'][1]; V=[];N=[];A=[];C=[];F=[];b=0
                for p in ps:
                    if not len(p.v): continue
                    k=len(p.v); size=np.ptp(p.v,axis=0).max(); reach=float(np.clip(size*.35,.012,opt.get('reach',.11))); w=p.v@B+o; nw=p.n@B; shade=np.ones(k)
                    if tree and k<60000:
                        up=np.where(np.abs(nw[:,1:2])<.9,(0,1.,0),(1.,0,0)); x=unit(np.cross(up,nw)); y=np.cross(nw,x)
                        for i in range(k):
                            hit=0.; O=Vector(w[i]+nw[i]*reach*.05)
                            for d in dirs:
                                h=tree.ray_cast(O,Vector(x[i]*d[0]+y[i]*d[1]+nw[i]*d[2]),reach)
                                if h[0]: hit+=(1-h[3]/reach)**.7
                            shade[i]=1-.62*min(1,hit/R*1.5)
                    lift=1+rng.normal(0,.055 if stuff in(1,2) else .035)*(p.kind!='skin'); hue=rng.normal(0,.018,3) if stuff in(1,2,5) and p.kind!='skin' else np.zeros(3)
                    c=np.clip(.5*(lift+hue)*shade[:,None]*(1+WEAR.get(stuff,.1)*np.clip(p.wear,0,1)[:,None]*np.clip(shade*1.4-.4,0,1)[:,None]),0,1)
                    if getattr(p,'tint',None) is not None: c=np.clip(c*p.tint,0,1)
                    # shadows lean toward plum
                    c=c*(1-(1-shade)[:,None]*np.array((.02,.12,-.04)))
                    nl=unit(p.n*s) if np.ptp(s)>1e-6 else p.n
                    V.append(p.v/s);N.append(nl);A.append(p.lay if getattr(p,'lay',None) is not None else np.tile(unit(p.axis),(k,1)));C.append(np.column_stack([np.clip(c,0,1),np.broadcast_to(getattr(p,'extra',.5),(k,))]));F.append(p.f+b);b+=k
                if not V: V=np.zeros((3,3));N=np.tile((0,1.,0),(3,1));A=np.tile((1.,0,0),(3,1));C=np.full((3,4),.5);F=np.array([[0,1,2]])
                else: V,N,A,C,F=(np.concatenate(z) for z in(V,N,A,C,F))
            N=np.where(np.linalg.norm(N,axis=1,keepdims=True)<.5,(0,1.,0),N); hs.append([q['res'],len(V),len(F)*3]); total+=len(V)
            blob+=[np.asarray(z,dtype='<f4').tobytes() for z in(V,N,A,C)]+[np.asarray(F,dtype='<i4').tobytes()]
        head.append([m['path'],hs])
    json.dump(head,open(os.path.join(D,'out',name+'.json'),'w')); open(os.path.join(D,'out',name+'.bin'),'wb').write(b''.join(blob)); print('ROUND',name,len(head),'meshes',total,'points',dict(COUNT)); COUNT.clear()
if __name__=='__main__':
  for n in sys.argv[sys.argv.index('--')+1:]:
      try: go(n)
      except Exception:
          import traceback; print('ROUND FAILED',n); traceback.print_exc()

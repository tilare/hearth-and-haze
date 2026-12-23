# Shapes for the wizard's props: smooth, with painted colors. Everything is in the game's own
# directions (Y up, meters). Colors are written as they look on screen; the shader converts them.
import bpy, bmesh, json, math, random
import numpy as np
from mathutils import Vector, Matrix, noise
from mathutils.bvhtree import BVHTree
TAU=math.tau; pi=math.pi
def V(*a): return Vector(a)
def hexc(h): return tuple(int(h[i:i+2],16)/255 for i in (0,2,4))
def mix(a,b,t): t=max(0,min(1,t)); return tuple(x+(y-x)*t for x,y in zip(a,b))
def sm(a,b,x):
    t=max(0,min(1,(x-a)/(b-a))); return t*t*(3-2*t)
def nz(p,s=1.0,o=0.0): return noise.noise(Vector(p)*s+Vector((o,o*1.7,-o)))
def rot(x=0,y=0,z=0): return Matrix.Rotation(math.radians(y),4,'Y')@Matrix.Rotation(math.radians(x),4,'X')@Matrix.Rotation(math.radians(z),4,'Z')
def at(x,y,z,rx=0,ry=0,rz=0,s=1.0): return Matrix.Translation((x,y,z))@rot(rx,ry,rz)@(Matrix.Scale(s,4) if not isinstance(s,tuple) else Matrix.Diagonal((*s,1)))
def spline(pts,n):
    # Catmull-Rom through points of any size, evenly by parameter
    P=[np.array(p,float) for p in pts]; P=[2*P[0]-P[1]]+P+[2*P[-1]-P[-2]]; out=[]; m=len(P)-3
    for i in range(n+1):
        t=i/n*m; k=min(int(t),m-1); f=t-k; a,b,c,d=P[k:k+4]
        out.append(tuple(.5*((2*b)+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3)))
    return out
class Thing:
    # pieces by material; each piece keeps its own vertices, so edges between pieces stay sharp
    def __init__(s,name): s.name=name; s.parts=[]; s.M=Matrix.Identity(4)
    def add(s,mat,vs,fs,col,m=None,sharp=40,uv=None,face='out'):
        T=s.M@(m or Matrix.Identity(4)); vs=[Vector(v) for v in vs]
        cs=[col(v) if callable(col) else col for v in vs]
        W=[T@v for v in vs]
        # which way it faces: out from its own middle, or up or down for sheets
        c=sum(W,Vector())/len(W); k=0
        for f in fs:
            n=(W[f[1]]-W[f[0]]).cross(W[f[2]]-W[f[0]])+((W[f[2]]-W[f[0]]).cross(W[f[3]]-W[f[0]]) if len(f)>3 else Vector()); k+=n.dot(W[f[0]]-c) if face=='out' else n.y*(1 if face=='up' else -1)
        if k<0: fs=[tuple(reversed(f)) for f in fs]
        s.parts.append((mat,W,fs,cs,sharp,uv or [(0,0)]*len(vs)))
    def grid(s,mat,nu,nv,f,col,m=None,wu=False,wv=False,sharp=180,uv=None,face='out'):
        # f(u,v) with u along, v across; wu, wv close it
        U=nu if wu else nu+1; W=nv if wv else nv+1; vs=[];uvs=[]
        for i in range(U):
            for j in range(W): vs.append(f(i/nu,j/nv)); uvs.append((i/nu,j/nv))
        fs=[(i*W+j,((i+1)%U)*W+j,((i+1)%U)*W+(j+1)%W,i*W+(j+1)%W) for i in range(nu) for j in range(nv)]
        s.add(mat,vs,fs,col,m,sharp,uvs,face)
    def lathe(s,mat,prof,col,m=None,seg=48,n=0,warp=None,sharp=38):
        # prof: radius, height
        P=spline(prof,n) if n else prof
        def f(u,v):
            i=min(int(round(u*(len(P)-1))),len(P)-1); r,y=P[i][:2]; a=v*TAU; q=V(math.sin(a)*max(r,1e-5),y,math.cos(a)*max(r,1e-5)); return warp(q,a,u) if warp else q
        s.grid(mat,len(P)-1,seg,f,col,m,wv=True,sharp=sharp)
    def tube(s,mat,pts,r,col,m=None,seg=10,n=0,closed=False,cap=True,flat=1.0):
        P=[Vector(p) for p in (spline(pts,n) if n else pts)]; k=len(P); fr=[]; up=None
        for i,p in enumerate(P):
            t=(P[(i+1)%k]-P[i-1]) if closed else (P[min(i+1,k-1)]-P[max(i-1,0)]); t.normalize()
            if up is None: up=V(0,1,0) if abs(t.y)<.9 else V(1,0,0)
            x=t.cross(up).normalized(); up=x.cross(t).normalized(); fr.append((p,x,up))
        def f(u,v):
            i=int(round(u*(k if closed else k-1)))%k; p,x,y=fr[i]; q=r(i/(k-1)) if callable(r) else r; a=v*TAU; return p+x*math.cos(a)*q+y*math.sin(a)*q*flat
        s.grid(mat,k if closed else k-1,seg,f,col,m,wu=closed,wv=True)
        if cap and not closed:
            for i in (0,k-1):
                q=(r(i/(k-1)) if callable(r) else r); s.ball(mat,q*.99,col,(m or Matrix.Identity(4))@Matrix.Translation(fr[i][0]),seg=seg,rings=6)
    def ball(s,mat,r,col,m=None,seg=20,rings=12,warp=None):
        r=r if isinstance(r,tuple) else (r,r,r)
        def f(u,v):
            a=v*TAU; b=u*pi; q=V(math.sin(b)*math.cos(a)*r[0],math.cos(b)*r[1],math.sin(b)*math.sin(a)*r[2]); return warp(q) if warp else q
        s.grid(mat,rings,seg,f,col,m,wv=True)
    def box(s,mat,size,col,m=None,bev=.002,cuts=0,seg=3,taper=None):
        bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1)
        for v in bm.verts:
            v.co=Vector((v.co.x*size[0],v.co.y*size[1],v.co.z*size[2]))
            if taper: v.co=taper(v.co)
        if bev: bmesh.ops.bevel(bm,geom=bm.edges[:]+bm.verts[:],offset=bev,segments=seg,profile=.5,affect='EDGES',clamp_overlap=True)
        if cuts:
            big=[e for e in bm.edges if e.calc_length()>min(size)*.3]; bmesh.ops.subdivide_edges(bm,edges=big,cuts=cuts,use_grid_fill=True)
        bm.verts.index_update(); s.add(mat,[v.co.copy() for v in bm.verts],[tuple(v.index for v in f.verts) for f in bm.faces],col,m,50); bm.free()
    def plate(s,mat,xy,h,col,m=None,bev=.0006):
        # a flat outline with height h along Y, from x,z pairs
        n=len(xy); bm=bmesh.new(); f=bm.faces.new([bm.verts.new((x,0,z)) for x,z in xy]); r=bmesh.ops.extrude_face_region(bm,geom=[f])
        for v in [q for q in r['geom'] if isinstance(q,bmesh.types.BMVert)]: v.co.y+=h
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
        if bev: bmesh.ops.bevel(bm,geom=[e for e in bm.edges if all(v.co.y>h*.5 for v in e.verts)],offset=bev,segments=2,profile=.5,affect='EDGES',clamp_overlap=True)
        bmesh.ops.triangulate(bm,faces=bm.faces[:]); bm.verts.index_update()
        s.add(mat,[v.co.copy() for v in bm.verts],[tuple(v.index for v in f.verts) for f in bm.faces],col,m,30); bm.free()
    def write(s,ao=.012,dark=.42,ground=None,rays=40,no_ao=('glass','sand')):
        # shading that is always there: how much of the sky near a place is hidden, baked into the colors
        vs=[];fs=[]
        for mat,v,f,c,sh,uv in s.parts:
            if mat in no_ao: continue
            b=len(vs); vs+=v; fs+=[tuple(b+i for i in q) for q in f]
        if ground is not None: b=len(vs); vs+=[V(x,ground,z) for x,z in ((-1,-1),(1,-1),(1,1),(-1,1))]; fs.append((b,b+1,b+2,b+3))
        tree=BVHTree.FromPolygons(vs,fs) if fs else None
        rnd=random.Random(3); dirs=[]
        for i in range(rays):
            z=1-(i+.5)/rays; a=i*2.399963; r=math.sqrt(1-z*z); dirs.append(V(r*math.cos(a),r*math.sin(a),z))
        by={}
        for mat,v,f,c,sh,uv in s.parts:
            me=bpy.data.meshes.new(s.name); me.from_pydata(v,[],f); me.validate(); me.set_sharp_from_angle(angle=math.radians(sh)) if sh<180 else me.shade_smooth()
            bm=bmesh.new(); bm.from_mesh(me)
            bm.to_mesh(me); bm.free(); me.calc_loop_triangles(); ln=me.corner_normals; vn=[x.vector.copy() for x in me.vertex_normals]
            sh_=[1.0]*len(v)
            if tree and mat not in no_ao:
                for i,p in enumerate(v):
                    if vn[i].length<.5: continue
                    q=vn[i].to_track_quat('Z','Y'); o=p+vn[i]*ao*.03; hit=0
                    for d in dirs:
                        h=tree.ray_cast(o,q@d,ao)
                        if h[0]: hit+=1-(h[3]/ao)**1.0*.6
                    sh_[i]=1-(1-dark)*min(1,hit/rays*1.35)
            O=by.setdefault(mat,[[],[],[],[],[]]); seen={}
            for t in me.loop_triangles:
                for li in (t.loops[0],t.loops[2],t.loops[1]):
                    vi=me.loops[li].vertex_index; nn=ln[li].vector
                    if nn.length<.5: nn=t.normal if t.normal.length>.5 else V(0,1,0)
                    key=(vi,round(nn.x,2),round(nn.y,2),round(nn.z,2))
                    if key not in seen:
                        seen[key]=len(O[0]); col=c[vi]; O[0].append(tuple(v[vi])); O[1].append(tuple(nn)); O[2].append(tuple(max(0,min(1,x*sh_[vi])) for x in col[:3])+((col[3] if len(col)>3 else 1.0),)); O[3].append(uv[vi])
                    O[4].append(seen[key])
            bpy.data.meshes.remove(me)
        import os
        d=os.path.join(os.path.dirname(os.path.abspath(__file__)),'out'); head=[]; blob=b''
        for mat,o in by.items():
            head.append([mat,len(o[0]),len(o[4])])
            for a,t in zip(o,('<f4','<f4','<f4','<f4','<i4')): blob+=np.array(a,dtype=t).tobytes()
        open(os.path.join(d,s.name+'.json'),'w').write(json.dumps(head)); open(os.path.join(d,s.name+'.bin'),'wb').write(blob)
        print('MADE',s.name,head)

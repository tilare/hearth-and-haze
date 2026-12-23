# The real skinned hand of the wizard, bent as WizardArm.bend() does it, in the space of the LEFT hand of the model
# (x along the fingers, y out of the back of the hand, z to the thumb), so that grips can be measured on it. Needs numpy.
import json,struct,os,math
import numpy as np
HERE=os.path.dirname(os.path.abspath(__file__)); KIND={5120:'i1',5121:'u1',5122:'<i2',5123:'<u2',5125:'<u4',5126:'<f4'}; WIDE=dict(SCALAR=1,VEC2=2,VEC3=3,VEC4=4,MAT4=16)
def load(path):
    b=open(path,'rb').read()
    if path.endswith('.glb'):
        n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); bufs=[b[28+n:]]
    else: j=json.loads(b); bufs=[open(os.path.join(os.path.dirname(path),q['uri']),'rb').read() for q in j['buffers']]
    def read(i):
        a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; t=np.dtype(KIND[a['componentType']]); w=WIDE[a['type']]; s=v.get('byteStride') or t.itemsize*w; o=v.get('byteOffset',0)+a.get('byteOffset',0)
        raw=np.frombuffer(bufs[v.get('buffer',0)],'u1')[o:o+s*(a['count']-1)+t.itemsize*w]; idx=np.arange(a['count'])[:,None]*s+np.arange(t.itemsize*w)
        r=raw[idx].reshape(-1).view(t).reshape(a['count'],w).astype(float)
        return r/np.iinfo(t).max if a.get('normalized') else r
    return j,read
def local(n):
    if 'matrix' in n: return np.array(n['matrix'],float).reshape(4,4).T
    m=np.eye(4); x,y,z,w=n.get('rotation',[0,0,0,1]); s=np.array(n.get('scale',[1,1,1]),float)
    m[:3,:3]=np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])*s; m[:3,3]=n.get('translation',[0,0,0]); return m
def world(j):
    up={c:i for i,n in enumerate(j['nodes']) for c in n.get('children',[])}
    def g(i): return (g(up[i]) if i in up else np.eye(4))@local(j['nodes'][i])
    return [g(i) for i in range(len(j['nodes']))]
def triangles(path):
    "vertices and triangles of a plain model"
    j,read=load(path); W=world(j); V=[]; F=[]; o=0
    for i,n in enumerate(j['nodes']):
        if 'mesh' in n:
            for p in j['meshes'][n['mesh']]['primitives']:
                v=read(p['attributes']['POSITION']); f=read(p['indices']).astype(int).reshape(-1,3); V.append(v@W[i][:3,:3].T+W[i][:3,3]); F.append(f+o); o+=len(v)
    return np.concatenate(V),np.concatenate(F)
def rot(k,a):
    k=np.array(k,float); k/=np.linalg.norm(k); c,s=math.cos(a),math.sin(a); K=np.array([[0,-k[2],k[1]],[k[2],0,-k[0]],[-k[1],k[0],0]]); return np.eye(3)+s*K+(1-c)*K@K
class Hand:
    def __init__(self):
        j,read=load(os.path.join(HERE,'../player/wizard/arm_l.glb')); W=world(j); sk=j['skins'][0]; self.names=[j['nodes'][i]['name'] for i in sk['joints']]; self.rest={n:W[i] for n,i in zip(self.names,sk['joints'])}
        self.height=None; V=[];J=[];Q=[];F=[]; o=0; mats=[m['name'] for m in j['materials']]
        inv=read(sk['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1)
        for n in j['nodes']:
            if 'mesh' in n:
                for p in j['meshes'][n['mesh']]['primitives']:
                    if mats[p['material']]!='skin': continue
                    a=p['attributes']; v=read(a['POSITION']); V.append(v); J.append(read(a['JOINTS_0']).astype(int)); Q.append(read(a['WEIGHTS_0'])); F.append(read(p['indices']).astype(int).reshape(-1,3)+o); o+=len(v)
        V=np.concatenate(V);J=np.concatenate(J);Q=np.concatenate(Q);F=np.concatenate(F)
        self.bind=np.einsum('bij,bjk->bik',np.array([self.rest[n] for n in self.names]),inv)   # should be the identity
        self.H=self.rest['wrist.l'][1,3]
        keep=V[:,0]>.70; new=np.cumsum(keep)-1; F=F[keep[F].all(1)]; self.F=new[F]; self.V=V[keep]-[0,self.H,0]; self.J=J[keep]; self.Q=Q[keep]/Q[keep].sum(1,keepdims=True)
        self.o={n:self.rest[n][:3,3]-[0,self.H,0] for n in self.names}
        # which finger a vertex belongs to at rest
        d=np.stack([(self.Q*np.isin(self.J,[self.names.index(b+'.l') for b in q])).sum(1) for q in (('index','index_tip'),('fingers','tips'),('thumb','thumb_tip'))],1)
        self.part=np.where(d.max(1)>.5,d.argmax(1),3); mid=(self.part==1); z=self.V[:,2]; self.part[mid&(z<-.026)]=4; self.part[mid&(z>=-.026)]=1   # 0 index 1 middle 2 thumb 3 palm 4 little
    def pose(self,index,fingers,thumb,together=.86):
        # translation-free 4x4 per bone, as skinning matrices about the rest places
        def about(p,R): m=np.eye(4); m[:3,:3]=R; m[:3,3]=p-R@p; return m
        N=self.names; M={n:np.eye(4) for n in N}; o=self.o; Z=[0,0,1]
        nar=np.diag([1,1,together])
        M['index.l']=about(o['index.l'],rot(Z,-index[0])); M['index_tip.l']=M['index.l']@about(o['index_tip.l'],rot(Z,-index[1]))
        M['fingers.l']=about(o['fingers.l'],rot(Z,-fingers[0])@nar); M['tips.l']=M['fingers.l']@about(o['tips.l'],rot(Z,-fingers[1]))
        M['thumb.l']=about(o['thumb.l'],rot([0,1,0],thumb[1])@rot(Z,-thumb[0])); M['thumb_tip.l']=M['thumb.l']@about(o['thumb_tip.l'],rot([.56,0,-.83],thumb[2]))
        A=np.array([M[n] for n in N]); B=(A[self.J]*self.Q[:,:,None,None]).sum(1)
        return np.einsum('nij,nj->ni',B[:,:3,:3],self.V)+B[:,:3,3]
if __name__=='__main__':
    h=Hand(); print('verts',len(h.V),'bind err',abs(h.bind-np.eye(4)).max(),'height',h.H); print({k:v.round(3).tolist() for k,v in h.o.items() if k[-2:]=='.l' and k[0] in 'fitwh'})
    for i,n in enumerate(['index','middle','thumb','palm','little']): q=h.V[h.part==i]; print(n,len(q),q.min(0).round(3),q.max(0).round(3))

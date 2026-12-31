# Everything made out of the shape of the land (terrain.py), for dev/land112.gd. Called by dev/land.sh:
#   ground.py shape     the ground in eight slices, the water, and heights for the rock below the islands
#   ground.py trees     sets pines and trees in the scenes onto the ground and fells whatever stands in the way
#   ground.py maps      what the shaders ask for: ground, crowns and roofs (they throw the shadows), roads, shore, woods
import os,sys,re,json,math
import numpy as np
D=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,D); import terrain as G; from sectors import slice_of,blocks,P
O=os.path.join(D,'out_slim'); STEP=2.8; REACH=478.; HALF=420.; SIZE=1024      # HALF and SIZE also in room/land.gdshaderinc and room/land_shadow.gd
def hexes(step,R):
    h=step*math.sqrt(3)/2; rows=int(R/h)+1; cols=int(R/step)+2; c,r=np.meshgrid(np.arange(-cols,cols+1),np.arange(-rows,rows+1)); x=(c+.5*(r%2))*step; z=r*h
    n=c.shape[1]; I=np.arange(c.size).reshape(c.shape); a,b=I[:-1,:-1],I[:-1,1:]; d,e=I[1:,:-1],I[1:,1:]; odd=(r[:-1,:-1]%2)==1
    # rows with an offset lean the other way
    T=np.concatenate([np.stack([a,b,np.where(odd,e,d)],-1).reshape(-1,3),np.stack([np.where(odd,a,b),e,d],-1).reshape(-1,3)]); return x.ravel(),z.ravel(),T
def keep(T,ok): T=T[ok[T].all(1)]; use,new=np.unique(T,return_inverse=True); return use,new.reshape(-1,3)
def up(v,T):
    n=np.cross(v[T[:,1]]-v[T[:,0]],v[T[:,2]]-v[T[:,0]])[:,1]; T=T.copy(); T[n>0]=T[n>0][:,::-1]; return T   # clockwise seen from above
def shape():
    x,z,T=hexes(STEP,REACH); r=np.hypot(x,z); use,T=keep(T,r<REACH); x,z,r=x[use],z[use],r[use]; k=(r+np.maximum(r-280,0)**2*.0061)/np.maximum(r,1e-6); x,z=x*k,z*k
    y=G.height(x,z); gx,gz=G.slope(x,z); n=np.stack([-gx,np.ones_like(gx),-gz],1); n/=np.linalg.norm(n,axis=1)[:,None]
    ring=sum(G.height(x+math.sin(a)*8,z+math.cos(a)*8) for a in np.arange(6)/6*math.tau)/6; hollow=np.clip(.5-(ring-y)*.075,.36,.62)      # darker in dips, lighter on crests
    v=np.stack([x,y,z],1); T=up(v,T); c=v[T].mean(1); S=np.array([slice_of(a,b) for a,b in zip(c[:,0],c[:,2])]); head=[]; out=[]
    for s in range(8):
        use,t=np.unique(T[S==s],return_inverse=True); head.append(['valley_ground_s%d'%s,'res://materials/valley_ground.tres',len(use),t.size]); out+=[v[use].astype('f4').tobytes(),n[use].astype('f4').tobytes(),np.stack([hollow[use]]*3+[np.full(len(use),.5)],1).astype('f4').tobytes(),np.stack([x[use],z[use]],1).astype('f4').tobytes(),t.astype('u4').tobytes()]
    # water, a little wider than its bed; red is how deep, green how far from the shore, blue and alpha where it runs
    x,z,T=hexes(4.2,712); near=G.shore(x,z); use,T=keep(T,(near<4.5)&(np.hypot(x,z)<712)); x,z,near=x[use],z[use],near[use]; v=np.stack([x,np.full_like(x,G.WATER),z],1); f=G.flow(x,z); calm=np.exp(-((x-G.LAKE[0])/60)**2-((z-G.LAKE[1])/34)**2)[:,None]; f=f*(1-.85*calm); T=up(v,T)
    head.append(['valley_water','res://materials/valley_water.tres',len(x),T.size]); out+=[v.astype('f4').tobytes(),np.tile(np.array([0,1,0],'f4'),(len(x),1)).tobytes(),np.stack([np.clip((G.WATER-G.height(x,z))/3,0,1),np.clip(-near/16+.25,0,1),f[:,0]*.5+.5,f[:,1]*.5+.5],1).astype('f4').tobytes(),np.stack([x,z],1).astype('f4').tobytes(),T.astype('u4').tobytes()]
    json.dump(head,open(os.path.join(O,'land.json'),'w')); open(os.path.join(O,'land.bin'),'wb').write(b''.join(out)); print('GROUND',sum(h[3]//3 for h in head[:8]),'triangles, water',head[-1][3]//3)
    g=np.arange(-720,721,2.); X,Z=np.meshgrid(g,g); G.height(X,Z).astype('f4').tofile(os.path.join(O,'land_heights.bin'))
def forests(sc):
    # every MultiMesh of a scene: name, model, its places
    for b in blocks(sc):
        m=re.match(r'\[sub_resource type="MultiMesh" id="([^"]*)"\]',b); k=re.search(r'mesh = ExtResource\("made_(pine|tree)_\w"\)',b)
        if m and k: yield m[1],k[1],np.array([float(x) for x in re.search(r'buffer = PackedFloat32Array\(([^)]*)\)',b)[1].split(',')]).reshape(-1,12)
def trees():
    for sc in('room/environment','room/valley'):
        f=os.path.join(P,sc+'.tscn'); s=open(f,encoding='utf8').read(); a=b=0
        for name,kind,q in forests(sc):
            x,z=q[:,3],q[:,11]; g=2. if kind=='pine' else 1.; ok=(G.road(x,z)>3.2+g)&(G.shore(x,z)>2.5+g)&~G.in_field(x,z,2.5+g)&(np.hypot(x-G.VILLAGE[0],z-G.VILLAGE[1])>34)&(np.hypot(x-G.MILL[0],z-G.MILL[1])>13)&(np.hypot(x-G.RUIN[0],z-G.RUIN[1])>14)&(np.hypot(x,z)>30)
            for fx,fz,_,_ in G.FARMS: ok&=np.hypot(x-fx,z-fz)>16
            for i,h,r in((1,None,13),(3,None,6)): ok&=np.hypot(x-G.HILLS[i][0],z-G.HILLS[i][1])>r
            if not ok.any(): ok[0]=True
            a+=len(q); q=q[ok].copy(); b+=len(q); q[:,7]=G.height(q[:,3],q[:,11])-.25+(q[:,5]*.5 if kind=='pine' else 0)
            s=re.sub(r'(\[sub_resource type="MultiMesh" id="%s"\]\n.*?instance_count = )\d+(.*?buffer = PackedFloat32Array\()[^)]*'%re.escape(name),lambda m:m[1]+str(len(q))+m[2]+', '.join('%.5g'%v for v in q.ravel()),s,count=1,flags=re.S)
        open(f,'w',encoding='utf8',newline='\n').write(s); print('TREES',sc,a,'->',b)
def mill():
    # the sails turn at a place of their own, which rises with the ground
    f=os.path.join(P,'room/valley.tscn'); s=open(f,encoding='utf8').read(); y=float(G.height(np.array([G.MILL[0]]),np.array([G.MILL[1]]))[0])+13.2
    s,n=re.subn(r'(\[node name="Mill"[^\n]*\ntransform = Transform3D\((?:[^,]*,){10}) [^,]*,',lambda m:m[1]+' %.3f,'%y,s); assert n==1; open(f,'w',encoding='utf8',newline='\n').write(s); print('MILL',round(y,2))
def maps():
    g=(np.arange(SIZE)+.5)/SIZE*2*HALF-HALF; X,Z=np.meshgrid(g,g); H=G.height(X,Z); top=H.copy(); t=2*HALF/SIZE
    def stamp(p):
        i=((p[:,0]+HALF)/t).astype(int); j=((p[:,2]+HALF)/t).astype(int); ok=(i>=0)&(j>=0)&(i<SIZE)&(j<SIZE); np.maximum.at(top,(j[ok],i[ok]),p[ok,1])
    head=json.load(open(os.path.join(O,'hero_valley.json'))); raw=open(os.path.join(O,'hero_valley.bin'),'rb').read(); o=0
    for name,surfs,*_ in head:
        at={'village_houses':np.array([-45,15,-190.]),'valley_land':np.zeros(3),'valley_south':np.zeros(3)}.get(name)
        for s in surfs:
            v=np.frombuffer(raw,'f4',s[1]*3,o).reshape(-1,3); o+=s[1]*13*4; F=np.frombuffer(raw,'u4',s[2],o).reshape(-1,3); o+=s[2]*4
            if at is None: continue
            q=v[F]+at; size=np.linalg.norm(q-np.roll(q,1,1),axis=2).max(1); n=np.clip(np.ceil(size/(t*.7)).astype(int),1,40)
            for k in np.unique(n):
                a,b=np.meshgrid(np.arange(k+1)/k,np.arange(k+1)/k); m=a+b<=1.0001; a,b=a[m],b[m]; w=np.stack([1-a-b,a,b],1); stamp(np.einsum('kc,tcd->tkd',w,q[n==k]).reshape(-1,3))
    wood=np.zeros((SIZE,SIZE))
    g8=np.arange(24)*2.39996; r8=np.sqrt((np.arange(24)+.5)/24)
    for sc in('room/environment','room/valley'):
        for _,kind,q in forests(sc):
            w=np.hypot(q[:,0],q[:,8])[:,None]; h=q[:,5][:,None]; base=q[:,7][:,None]-(h*.5 if kind=='pine' else 0); w=w*(1 if kind=='pine' else .42)
            y=base+(h*(1-r8*.93) if kind=='pine' else h*(.62+.32*np.sqrt(1-r8**2))); stamp(np.stack([(q[:,3][:,None]+w*r8*np.sin(g8)).ravel(),y.ravel(),(q[:,11][:,None]+w*r8*np.cos(g8)).ravel()],1))
            i=((q[:,3]+HALF)/t).astype(int); j=((q[:,11]+HALF)/t).astype(int); ok=(i>=0)&(j>=0)&(i<SIZE)&(j<SIZE); np.add.at(wood,(j[ok],i[ok]),1 if kind=='pine' else .8)
    k=np.exp(-(np.arange(-14,15)*t/5.)**2/2); wood=np.apply_along_axis(lambda a:np.convolve(a,k,'same'),0,wood); wood=np.apply_along_axis(lambda a:np.convolve(a,k,'same'),1,wood); wood=np.clip(wood/1.5,0,1)
    bare=np.zeros_like(H)
    for fx,fz,_,_ in G.FARMS: bare=np.maximum(bare,1-G.sm(7.5,11,np.hypot(X-fx,Z-fz)+(G.noise(X,Z,5,7)-.5)*4))
    for c,r in((G.MILL,9),((2.,-1.),12),((-45+3.,-190.),7.5),(G.RUIN[:2],9)): bare=np.maximum(bare,.85*(1-G.sm(r*.7,r*1.15,np.hypot(X-c[0],Z-c[1])+(G.noise(X,Z,6,8)-.5)*5)))
    bare=np.maximum(bare,.55*G.in_field(X,Z,2.2))
    M=np.stack([np.clip((G.track(X,Z)+2)/10,0,1),np.clip((G.shore(X,Z)+8)/32,0,1),wood,bare],-1); (M*255+.5).astype('u1').tofile(os.path.join(O,'land_paint.bin')); np.stack([top,H],-1).astype('f2').tofile(os.path.join(O,'land_tops.bin')); print('MAPS highest',top.max().round(1),'woods',wood.mean().round(3))
if __name__=='__main__': {'shape':shape,'trees':trees,'mill':mill,'maps':maps}[sys.argv[1]]()

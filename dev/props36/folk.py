# Who lives in the valley, where, and what they do when: the places, the ways between them, everybody's day, and where the animals are. After any change to the plan or to this file:
# `bash dev/np.sh props36/folk.py` writes village/plan.tres, which village/villagers.gd and village/animals.gd read. Heights are above the floor of the valley.
# The clock of a day: .08 the middle of the morning, .32 noon, .52 sunset, .60 dark, .80 the middle of the night, .97 first light.
import math,os,sys,heapq
D=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,D); import terrain as G, numpy as np; from plan import *
# cobbles stand up a little: hence the .07 for the square
VX,VZ=VILLAGE[:2]; vil=lambda x,z:(VX+x,VZ+z); ground=lambda x,z:float(G.height([x],[z])[0])+(.07 if math.hypot(x-VX-SQUARE[0],z-VZ-SQUARE[1])<SQUARE[2]-.8 else 0.); face=lambda a,b:math.degrees(math.atan2(b[0]-a[0],b[1]-a[1]))
POSE={n:i for i,n in enumerate('stand walk carry lantern shoulder chat sit doze lie hoe scythe hammer sweep fish wave point dig throw tend chop hang drink cheer paint knit wind fork pick'.split())}
P={}; HIDDEN=[]
def place(name,at,pose='stand',tool='',dwell=9.,up=0.,y=None,fair=False,steps=None,tilt=0.):
    # at: (x, z, yaw), one or several to go between. up: above the ground, or y: an own height. fair: nothing to do here under snow. steps: how one gets in, from the inside out
    at=[at] if not isinstance(at,list) else at; P[name]=dict(at=[(x,(ground(x,z) if y is None else y)+up,z,a) for x,z,a in at],pose=pose,tool=tool,dwell=dwell,fair=fair,steps=steps or [],tilt=tilt)
def home(name,h,y0,floor=.5):
    # h: x, z, yaw, wide, deep in the valley, u: where the door is. Inside nobody sees them
    x,z,a,w,d=h[:5]; u=h[5] if len(h)>5 else -w*.2; s=lambda v:spot((x,z),a,u,v); i,t,o=s(d/2-1.),s(d/2+.35),s(d/2+1.7); o2=s(d/2+2.2)
    P['home_'+name]=dict(at=[(i[0],y0+floor,i[1],a+180)],pose='stand',tool='',dwell=9.,fair=False,steps=[(i[0],y0+floor,i[1]),(t[0],y0+floor,t[1]),(o[0],ground(*o),o[1])],tilt=0.); HIDDEN.append('home_'+name)
    # before one's own door: to dig it free, or to look at what is up in the sky
    place('step_'+name,[(*s(d/2+2.3),a+12),(*spot((x,z),a,u+1.3,d/2+2.5),a-20)],'dig','shovel',14.); q=spot((x,z),a,u+.9,d/2+2.6); place('sky_'+name,(*q,face(q,vil(3,-16))))
def at_seat(o,yaw,u,v,to): p=spot(o,yaw,u,v); return (*p,yaw+to)
# ---- homes
for i,h in enumerate(HOUSES): c=vil(*h[:2]); home(str(i),(*c,*h[2:5]),ground(*c))
for n,h,u in(('bakery',BAKERY,None),('tavern',TAVERN,0.),('church',CHURCH,0.)): c=vil(*h[:2]); home(n,(*c,*h[2:5])+(() if u is None else (u,)),ground(*c))
c=spot(vil(*SMITHY[:2]),SMITHY[2],0,-1.3); home('smithy',(*c,SMITHY[2],SMITHY[3],SMITHY[4]-2.6,.7),ground(*vil(*SMITHY[:2]))); y0=ground(*vil(*SMITHY[:2])); s=lambda u,v:spot(vil(*SMITHY[:2]),SMITHY[2],u,v)
P['home_smithy']['steps']=[(*[*s(.7,-1.)][:1],y0+.5,s(.7,-1.)[1]),(s(.9,.9)[0],y0+.5,s(.9,.9)[1]),(s(1.7,2.6)[0],y0+.5,s(1.7,2.6)[1]),(s(1.9,4.2)[0],ground(*s(1.9,4.2)),s(1.9,4.2)[1])]
home('mill',(MILL[0],MILL[1],0,9.6,9.9,0.),ground(*MILL),.15)
for i,f in enumerate(FARMS): h=farmhouse_of(f); home('farm%d'%i,h[:5],ground(*f[:2]))
# ---- the village
b=vil(*BAKERY[:2]); a=BAKERY[2]; w,d=BAKERY[3:5]; q=spot(b,a,-w/2-1.05-2.35,-.4); place('oven',(*q,a+90),'fork','shovel'); place('counter',(*spot(b,a,w*.22+1.9,d/2+.75),a-15),'tend','',9.)
place('anvil',(*s(.35,2.45),SMITHY[2]+180),'hammer','hammer',y=y0+.5,steps=[(s(.35,2.45)[0],y0+.5,s(.35,2.45)[1]),(s(1.7,2.7)[0],y0+.5,s(1.7,2.7)[1]),(s(1.9,4.2)[0],ground(*s(1.9,4.2)),s(1.9,4.2)[1])])
place('bellows',(*s(-1.05,2.35),SMITHY[2]-95),'wind',y=y0+.5,steps=[(s(-1.05,2.35)[0],y0+.5,s(-1.05,2.35)[1]),(s(-1.7,3.0)[0],y0+.5,s(-1.7,3.0)[1]),(s(-1.7,4.3)[0],ground(*s(-1.7,4.3)),s(-1.7,4.3)[1])])
place('forge_sweep',[(*s(-1.2,4.3),SMITHY[2]),(*s(1.4,4.6),SMITHY[2])],'sweep','broom')
t=vil(*TAVERN[:2]); a=TAVERN[2]; d=TAVERN[4]; yt=ground(*t); s=lambda u,v:spot(t,a,u,v)
place('tavern_sweep',[(*s(-1.5,d/2+1.7),a),(*s(1.6,d/2+1.9),a),(*s(.2,d/2+3.6),a)],'sweep','broom'); place('tavern_door',(*s(1.6,d/2+1.3),a-8),'stand')
place('serve',[(*s(.9,d/2+1.5),a),(*s(1.3,d/2+3.2),a+70),(*s(.4,d/2+4.4),a+100),(*s(-1.2,d/2+2.6),a-80)],'carry','tankard',7.); place('serve_too',[(*s(-1.1,d/2+1.5),a),(*s(-1.5,d/2+4.2),a-90),(*s(.2,d/2+5.0),a+90)],'carry','tankard',8.)
n=0
for u,v,turn in((-3.4,2.6,6),(3.5,2.7,-8)):
    o=s(u,d/2+v-.2)
    for side in(-1,1):
        for l in(-.46,.46): p=spot(o,a+turn,l,side*.83); place('table_%d'%n,(*p,a+turn+(180 if side>0 else 0)),'drink','tankard',y=yt+.12); n+=1
for i,x in enumerate(STALLS): o=vil(*x[:2]); s=lambda u,v:spot(o,x[2],u,v); place('stall_%d'%i,[(*s(-.5,-.62),x[2]),(*s(.5,-.62),x[2])],'tend','',16.); place('buys_%d'%i,(*s(.35-.7*(i%2),1.75),x[2]+180),'chat','basket' if i%2==0 else '')
l=vil(*LINDEN)
for i in range(6): p=spot(l,i*60,0,1.22); place('linden_%d'%i,(*p,i*60),'sit',y=ground(*l)+.12)
P['nap']={**P['linden_0'],'pose':'doze'}; P['linden_1']['pose']='chat'; P['linden_1']['seated']=1
o=vil(*WELL); place('well',(*spot(o,12,0,1.45),12+180),'wind'); place('draws',(*spot(o,12,.15,-1.5),12),'wind','bucket')
p,q=vil(3.1,.9),vil(4.4,1.5); place('talk_a',(*p,face(p,q)),'chat','bucket'); place('talk_b',(*q,face(q,p)),'chat','basket'); p,q=vil(-.4,10.6-1.9),vil(.8,9.2); place('talk_c',(*p,face(p,q)),'chat'); place('talk_d',(*q,face(q,p)),'chat')
R=[(1.0+3.1*math.sin(k*math.pi/4),5.9+3.0*math.cos(k*math.pi/4)) for k in range(8)]; ring=[(*vil(*R[k]),face(R[k],R[(k+1)%8])) for k in range(8)]
for i in range(3): place('chase_%d'%i,[ring[(k+i*2)%8] for k in range(8)],'walk','',0.)
h=lambda i:(vil(*HOUSES[i][:2]),HOUSES[i][2],HOUSES[i][3],HOUSES[i][4])
o,a,w,d=h(0); place('knits',(*spot(o,a,w*.24,d/2+.80),a),'knit','knitting',y=ground(*o)+.12); 
o,a,w,d=h(2); g=-(w/2+2.9); place('garden',[(*spot(o,a,g+.2,1.2),a+180),(*spot(o,a,g-1.2,-.5),a+150),(*spot(o,a,g+1.1,-1.6),a+200)],'pick','',18.,fair=True)
o,a,w,d=h(8); g=-(w/2+1.6); place('hives',[(*spot(o,a,g-.8,2.2),a+180),(*spot(o,a,g+.8,2.1),a+190)],'tend','smoker',20.,fair=True)
o,a,w,d=h(6); g=-(w/2+2.5); place('chops',(*spot(o,a,g-.2,1.3),a+180),'chop','axe'); BLOCK=(*spot(o,a,g-.2,.05),a)
o,a,w,d=h(9); place('hangs',[(*spot(o,a,w/2+2.1,z),a-90) for z in(-1.6,.2,2.0)],'hang','',15.,fair=True); o,a,w,d=h(3); place('hangs_too',[(*spot(o,a,-w/2-2.3,z),a+90) for z in(-1.4,.2,1.8)],'hang','',15.,fair=True)
c=vil(*CHURCH[:2]); a=CHURCH[2]; d=CHURCH[4]; place('church_sweep',[(*spot(c,a,-1.5,d/2+2.),a),(*spot(c,a,1.4,d/2+2.2),a)],'sweep','broom'); place('church_talk',(*spot(c,a,1.9,d/2+2.8),a+30),'stand')
q=vil(3.6,35.6); EASEL=(*spot(q,16,.35,1.15),16+180-28); place('paints',(*q,16),'paint','brush')
o=vil(-10.5,19.8); HAY=1.70; e=lambda u,v:spot(o,80,u,v); place('hay',(*e(0,.85),80),'lie',y=ground(*o)+1.78,steps=[(*[e(0,-.1)[0]],ground(*o)+1.78,e(0,-.1)[1]),(e(1.7,.2)[0],ground(*e(1.7,.2)),e(1.7,.2)[1])],tilt=72.); place('forks',(*e(1.95,.1),80-90),'fork','fork')
place('snowman_a',[(*vil(3.0,10.2),200),(*vil(1.9,11.4),160)],'tend','',8.); place('snowman_b',(*vil(.6,10.9),110),'chat'); place('snowman_c',[(*vil(1.0,8.9),20),(*vil(2.9,8.8),-20)],'cheer','',7.); SNOWMAN=(*vil(1.95,10.05),5)
# where the village stands together when there are fireworks behind it, everybody with a lantern
CROWD=[(x+.35*math.sin(i*2.4),z+.35*math.cos(i*3.7)) for i,(x,z) in enumerate([(-5.4+2.05*i,9.4) for i in range(6)]+[(-4.2+1.95*i,7.5) for i in range(6)]+[(-2.6+1.95*i,5.6) for i in range(5)]+[(-1.6+1.9*i,3.7) for i in range(4)]+[(-3.4+2.2*i,11.1) for i in range(4)])]
for i,p in enumerate(CROWD): place('crowd_%d'%i,(*vil(*p),180+8*math.sin(i*1.9)),'lantern','lantern')
place('waits',(*vil(9.2,4.0),-70),'stand')
for i,(x,z,y) in enumerate(((3.4,-1.0-.2,20),(12.0,5.2,120),(24.4,8.4,60),(13.8,-5.0,200),(5.6,-17.0,180),(5.7,-31.0,200),(-8.8,-31.0,250),(-15.0,-18.3,40),(-24.8,2.5,-60),(-10.6,9.6,20),(4.6,22.5,0))): place('round_%d'%i,(*vil(x,z),y),'lantern','lantern')
# ---- around it
W=G.WATER; place('fishes',(DOCK[0]+8.45,DOCK[1]+.35,90.),'fish','rod',y=W+.665-.42,steps=[(DOCK[0]+x,W+.665+(.0 if x else -.0),DOCK[1]+.2) for x in(8.0,4.0,0.)]+[(DOCK[0]-2.6,ground(DOCK[0]-2.6,DOCK[1]),DOCK[1])])
a=spot(MILL,0,1.5,6.9),spot(MILL,0,-3.4,8.4); place('mill_sacks',[(*a[0],180),(*a[1],-60)],'carry','sack',5.); place('mill_door',(*spot(MILL,0,1.9,6.3),10),'stand')
def rows(f,L,turn,pose,tool,dwell=22.): return [(*spot(f[:2],f[4],u*f[2],v*f[3]),f[4]+turn) for u,v in L],pose,tool,dwell,0.,None,True
place('wheat',*rows(FIELDS[0],((-.3,.47),(-.1,.47),(.12,.47),(.3,.47)),180,'scythe','scythe')); place('cabbage',*rows(FIELDS[1],((-.28,.1),(0,.1),(.28,.1)),180,'hoe','hoe')); place('pumpkins',*rows(FIELDS[2],((-.2,.2),(.1,.2),(.3,.1)),180,'hoe','hoe'))
place('stubble',*rows(FIELDS[3],((0,.36),(.2,.1),(-.1,-.2)),90,'fork','fork')); place('beans',*rows(FIELDS[7],((-.3,.3),(0,.3),(.25,.3)),180,'pick','')); place('reaps',*rows(FIELDS[9],((-.3,.47),(-.05,.47),(.2,.47)),180,'scythe','scythe')); place('lavender',*rows(FIELDS[6],((-.3,.3),(0,.25),(.3,.3)),160,'pick',''))
place('south_wheat',*rows(SOUTH[0],((-.3,.47),(0,.47),(.3,.47)),180,'scythe','scythe')); place('south_cabbage',*rows(SOUTH[1],((-.25,.1),(.1,.1),(.3,.2)),180,'hoe','hoe')); place('south_beans',*rows(SOUTH[3],((-.3,.3),(0,.3),(.25,.3)),180,'pick','')); place('south_lavender',*rows(SOUTH[6],((-.3,.3),(0,.25),(.3,.3)),160,'pick','')); place('sunflowers',*rows(SOUTH[8],((-.3,.44),(.1,.44)),180,'pick',''))
f=FARMS
for n,k,c in((1,'hens_a',(6.6,6.4)),(4,'hens_b',(-.4,7.4))): place(k,[(*spot(f[n][:2],f[n][2],c[0],c[1]),f[n][2]+60),(*spot(f[n][:2],f[n][2],c[0]-2.2,c[1]-1.2),f[n][2]+20)],'throw','bowl',12.)
for i in range(6): place('yard_%d'%i,[(*spot(f[i][:2],f[i][2],-5.2,2.6),f[i][2]+20),(*spot(f[i][:2],f[i][2],-2.4,5.4),f[i][2]-60)],'sweep','broom',16.); place('carries_%d'%i,[(*spot(f[i][:2],f[i][2],5.0,1.2),f[i][2]+180),(*spot(f[i][:2],f[i][2],3.4,6.9),f[i][2])],'carry','crate',6.)
x,z,w,d,yaw=PADDOCKS[0][:5]; q=spot((x,z),yaw,2.9,d/2+1.1); place('watches',(*q,yaw+180),'stand','hoe' and ''); place('dozes',(*spot((x,z),yaw,4.4,d/2+.75),yaw+8),'doze',up=-.30)
x,z,w,d,yaw=PADDOCKS[1][:5]; place('cows',[(*spot((x,z),yaw,0,d/2-3.),yaw+180),(*spot((x,z),yaw,-2.2,1.6),yaw+150)],'throw','bowl',14.)
# ---- the balloon's station. Whoever is `aloft` stands in the basket, where village/balloon.gd shows him
B0=BALLOON[:2]; BY=BALLOON[2]; yb=ground(*B0); s=lambda u,v:spot(B0,BY,u,v); deck=yb+BALLOONDECK[1]; home('balloon',balloonhut(),yb)
e=lambda u,v,y:(s(u,v)[0],y,s(u,v)[1]); place('aloft',(*B0,BY),'stand',y=deck,steps=[e(0,0,deck),e(0,BALLOONDECK[0]-.1,deck),(s(0,6.)[0],ground(*s(0,6.)),s(0,6.)[1])]); HIDDEN.append('aloft')
place('balloon_ropes',[(*s(5.5*math.sin(t),5.5*math.cos(t)),BY+math.degrees(t)+180) for t in(.72,1.15,1.62)],'tend','',13.); place('balloon_sacks',[(*s(6.5,1.1),BY+180),(*s(1.9,5.9),BY+200)],'carry','sack',5.)
o=s(*BALLOONBENCH[:2]); place('balloon_bench',(*spot(o,BY+BALLOONBENCH[2],-.3,.08),BY+BALLOONBENCH[2]),'drink','tankard',y=yb+.12)
place('tavern_tale',(*spot(vil(*TAVERN[:2]),TAVERN[2],1.2,TAVERN[4]/2+5.4),TAVERN[2]+170),'drink','tankard')
# ---- everybody: model, home, how tall, day: (from, where). shovels: digs the way free when there is snow; wet: stays out in the rain
FOLK=[('baker','bakery',1.96,[(.94,'oven'),(.045,'counter'),(.29,'oven'),(.35,'counter'),(.47,'linden_4'),(.555,'')]),
 ('baker_girl','bakery',1.42,[(.04,'sky_0'),(.057,'sky_6'),(.075,'sky_8'),(.10,'chase_0'),(.27,''),(.34,'chase_0'),(.48,'linden_3'),(.55,'')]),
 ('boy','3',1.38,[(.07,'chase_1'),(.17,'buys_3'),(.20,'chase_1'),(.27,''),(.33,'chase_1'),(.56,'')]), ('girl','5',1.32,[(.08,'chase_2'),(.26,''),(.34,'chase_2'),(.47,'linden_2'),(.545,'')]),
 ('smith','smithy',2.10,[(.02,'anvil'),(.28,''),(.33,'anvil'),(.525,'table_0'),(.70,'')]), ('apprentice','12',1.84,[(.03,'bellows'),(.14,'draws'),(.17,'bellows'),(.29,'linden_1'),(.345,'bellows'),(.47,'forge_sweep'),(.53,'table_1'),(.68,'')]),
 ('innkeeper','tavern',2.00,[(.06,'tavern_sweep'),(.15,'tavern_door'),(.23,''),(.36,'tavern_door'),(.49,'serve'),(.725,'')]), ('waitress','9',1.90,[(.07,'hangs'),(.20,'draws'),(.23,''),(.40,'tavern_sweep'),(.495,'serve_too'),(.715,'')]),
 ('sexton','church',1.94,[(.05,'church_sweep'),(.19,'talk_d'),(.25,''),(.36,'church_sweep'),(.45,'church_talk'),(.53,'')]), ('greengrocer','4',1.96,[(.045,'stall_0'),(.48,'linden_5'),(.53,'table_2'),(.665,'')]),
 ('clothier','11',1.92,[(.055,'stall_1'),(.485,'talk_b'),(.56,'')]), ('potter','1',2.02,[(.05,'stall_2'),(.49,''),(.535,'table_3'),(.69,'')]), ('cheesewife','14',1.86,[(.048,'stall_3'),(.49,'')]),
 ('old_man','0',1.82,[(.08,'linden_0'),(.17,'nap'),(.29,''),(.36,'linden_0'),(.43,'nap'),(.54,'table_4'),(.64,'')]), ('old_woman','0',1.74,[(.07,'knits'),(.28,''),(.35,'knits'),(.555,'')]),
 ('fisherman','13',1.96,[(.985,'fishes'),(.46,''),(.53,'table_5'),(.655,'')],'wet'), ('washer','3',1.86,[(.06,'hangs_too'),(.18,'talk_c'),(.26,''),(.34,'hangs_too'),(.43,'buys_0'),(.47,'')]),
 ('gardener','2',1.88,[(.03,'garden'),(.18,'buys_1'),(.23,''),(.33,'garden'),(.55,'')]), ('beekeeper','8',1.96,[(.08,'hives'),(.23,'buys_2'),(.27,''),(.36,'hives'),(.50,'')]), ('woodcutter','6',2.08,[(.02,'chops'),(.24,''),(.32,'chops'),(.53,'table_6'),(.685,'')],'shovels'),
 ('gossip','10',1.86,[(.09,'talk_a'),(.20,'buys_0'),(.235,'talk_a'),(.29,''),(.37,'talk_a'),(.545,'')]), ('neighbor','7',1.90,[(.095,'talk_b'),(.20,'buys_2'),(.235,'talk_b'),(.285,''),(.37,'draws'),(.41,'talk_b'),(.48,'')]),
 ('watchman','16',2.04,[(.40,'waits')]+[(.56+.024*i,'round_%d'%(i%11)) for i in range(17)]+[(.975,'')]), ('miller','mill',1.94,[(.03,'mill_sacks'),(.25,''),(.33,'mill_sacks'),(.47,'mill_door'),(.55,'')]),
 ('painter','15',1.96,[(.06,'paints'),(.27,''),(.33,'paints'),(.535,'table_7'),(.675,'')]), ('sleeper','17',1.98,[(.055,'forks'),(.085,'hay'),(.51,'linden_1'),(.54,''),]),
 ('farmer_a','farm0',1.98,[(.99,'wheat'),(.14,'cabbage'),(.27,''),(.33,'pumpkins'),(.49,'carries_0'),(.545,'')]), ('shepherd','farm0',1.94,[(.01,'watches'),(.22,'dozes'),(.36,'watches'),(.54,'')]),
 ('farmer_b','farm1',1.88,[(.985,'hens_a'),(.07,'beans'),(.25,''),(.32,'cows'),(.41,'lavender'),(.485,'hens_a'),(.53,'')]), ('farmer_c','farm1',2.04,[(.01,'stubble'),(.25,''),(.33,'reaps'),(.50,'carries_1'),(.55,'')]),
 ('farmer_d','farm2',1.86,[(.01,'south_wheat'),(.26,''),(.33,'south_cabbage'),(.48,'yard_2'),(.54,'')]), ('farmer_e','farm4',1.94,[(.99,'hens_b'),(.06,'south_lavender'),(.26,''),(.34,'carries_4'),(.40,'south_lavender'),(.49,'hens_b'),(.535,'')]),
 ('farmer_f','farm3',1.90,[(.0,'yard_3'),(.06,'south_beans'),(.26,''),(.33,'south_beans'),(.50,'carries_3'),(.55,'')]), ('farmer_g','farm5',1.98,[(.0,'sunflowers'),(.15,'carries_5'),(.25,''),(.33,'sunflowers'),(.50,'yard_5'),(.55,'')]),
 ('balloonist','balloon',1.98,[(.985,'balloon_bench'),(.027,'balloon_ropes'),(.050,'aloft'),(.229,'balloon_sacks'),(.243,'aloft'),(.419,'balloon_ropes'),(.432,'aloft'),(.572,'tavern_tale'),(.665,'')])]
SHOVELS=('woodcutter','apprentice','innkeeper','sexton','gardener','farmer_a','farmer_c','farmer_d','farmer_e','farmer_f','farmer_g','miller','potter'); SNOWPLAY=dict(boy='snowman_a',girl='snowman_b',baker_girl='snowman_c')
# ---- the ways between: along the paths of the village and the roads, and from there to every place around whatever stands about
CELL=.8; HALF=248.; N=int(2*HALF/CELL)+1; cell=lambda x,z:(int(round((z+HALF)/CELL)),int(round((x+HALF)/CELL)))
def costs():
    C=np.full((N,N),2.4); X,Z=np.meshgrid(np.arange(N)*CELL-HALF,np.arange(N)*CELL-HALF); C[G.road(X.ravel(),Z.ravel()).reshape(X.shape)<1.4]=1.
    def box(o,yaw,w,d,c,m=.45): t=math.radians(yaw); u,v=(X-o[0])*math.cos(t)-(Z-o[1])*math.sin(t),(X-o[0])*math.sin(t)+(Z-o[1])*math.cos(t); k=(np.abs(u)<w/2+m)&(np.abs(v)<d/2+m); C[k]=np.maximum(C[k],c)
    def disc(o,r,c):
        i,j=cell(*o); m=int(r/CELL)+2; w=(slice(max(i-m,0),max(i+m+1,0)),slice(max(j-m,0),max(j+m+1,0))); k=np.hypot(X[w]-o[0],Z[w]-o[1])<r; C[w]=np.where(k,np.maximum(C[w],c),C[w])
    def line(p,q,c=45.): L=math.hypot(q[0]-p[0],q[1]-p[1]); [disc((p[0]+(q[0]-p[0])*t,p[1]+(q[1]-p[1])*t),.62,c) for t in np.linspace(0,1,int(L/.5)+2)]
    for L in(FIELDS,SOUTH):
        for x,z,w,d,yaw,_ in L:
            box((x,z),yaw,w,d,5.,0); Q=[spot((x,z),yaw,*v) for v in((-w/2,d/2+1.4),(w/2+1.4,d/2+1.4),(w/2+1.4,-d/2))]; line(Q[0],Q[1]); line(Q[1],Q[2])
    for x,z,w,d,yaw,_ in PADDOCKS: Q=[spot((x,z),yaw,*v) for v in((1.6,d/2),(w/2,d/2),(w/2,-d/2),(-w/2,-d/2),(-w/2,d/2),(-1.6,d/2))]; [line(a,b) for a,b in zip(Q[:-1],Q[1:])]
    for f in FARMS:
        for L in([(-12.6,6.8),(-3,9.2)],[(3.2,9.6),(13.,7.6),(14.4,-1.5)]): Q=[spot(f[:2],f[2],*v) for v in L]; [line(a,b) for a,b in zip(Q[:-1],Q[1:])]
        for (u,v),r in(((.6,4.4),1.7),((2.6,1.6),1.2),((-9.6,2.6),3.2),((-1.6,-6.8),1.6),(FARMLAMP,.5)): disc(spot(f[:2],f[2],u,v),r,30.)
        h=farmhouse_of(f); box(h[:2],h[2],h[3],h[4],1e6); box(spot(f[:2],f[2],6.6,-5.2),f[2]-13,10.,7.4,1e6)
    for h in HOUSES+[(*BAKERY,),(*TAVERN,),(*CHURCH,)]: box(vil(*h[:2]),h[2],h[3],h[4],1e6)
    box(spot(vil(*SMITHY[:2]),SMITHY[2],0,-1.3),SMITHY[2],SMITHY[3],SMITHY[4]-2.6,1e6); box(vil(*SMITHY[:2]),SMITHY[2],SMITHY[3],SMITHY[4],40.,.3); disc(MILL,5.7,1e6); disc(vil(*WATCHER),3.2,1e6)
    disc(B0,4.9,1e5); h=balloonhut(); box(h[:2],h[2],h[3],h[4],1e6); [disc(spot(B0,BY,*p),r,40.) for p,r in((BALLOONMAST[:2],.8),((6.7,0.),1.),((-6.6,-3.6),1.3),((4.4,-7.6),1.4),((-5.9,-5.4),.8),((7.4,2.),.8),((4.,8.2),.5),((-3.6,6.9),.6),(BALLOONBENCH[:2],1.1),(BALLOONLAMPS[0],.5),(BALLOONLAMPS[1],.5))]
    for x,z,a,_ in STALLS: box(vil(x,z),a,2.9,1.7,40.,.35)
    disc(vil(*WELL),1.1,1e5); disc(vil(*LINDEN),1.55,60.); [disc(vil(*l),.7,30.) for l in LAMPS]; [disc(vil(*o),r,40.) for o,r in(((8.6,5.8),2.),((-10.5,19.8),2.))]
    for u,v,_ in((-3.4,2.6,6),(3.5,2.7,-8)): disc(spot(vil(*TAVERN[:2]),TAVERN[2],u,TAVERN[4]/2+v-.2),1.5,30.)
    for i,h in enumerate(HOUSES): # gardens beside houses
        s_=1 if i%2 else -1; b=h[8]
        if b in('garden','hives'): u,v,w,d=(s_*(h[3]/2+2.9),-.2,4.6,5.) if b=='garden' else (-s_*(h[3]/2+2.7),0,4.2,4.4); box(spot(vil(*h[:2]),h[2],u,v),h[2],w,d,14.,.2)
    C[G.shore(X.ravel(),Z.ravel()).reshape(X.shape)<.3]=1e5; f=os.path.join(D,'out_slim','woods.bin'); q=np.fromfile(f,'f4').reshape(-1,6) # kind, x, z, height, width, y
    for k,x,z,h,w,_ in q[(np.abs(q[:,1])<HALF)&(np.abs(q[:,2])<HALF)]: disc((x,z),.85 if h>3 else .9,60. if h>3 else 25.)
    return C
OVER={}           # points of the net that do not lie on the ground
def ways():
    net=[]; joins=set()
    for L in [p for p,_ in G.PATHS]+[r for r in G.ROADS]:
        Q=G.spline(L,1.); s=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(Q,axis=0),axis=1))]); n=max(2,int(s[-1]/2.4)+1); Q=np.stack([np.interp(np.linspace(0,s[-1],n),s,Q[:,k]) for k in(0,1)],1); Q=Q[(np.abs(Q)<HALF-3).all(1)]; n=len(Q); a=len(net); net+=[tuple(q) for q in Q]; joins|={(a+k,a+k+1) for k in range(n-1)}
    r=[(1+7.6*math.sin(k*math.pi/6),2+7.4*math.cos(k*math.pi/6)) for k in range(12)]; r=[v for v in r if math.hypot(v[0]-WELL[0],v[1]-WELL[1])>1.8 and math.hypot(v[0]-LINDEN[0],v[1]-LINDEN[1])>2.2 and all(math.hypot(v[0]-s[0],v[1]-s[1])>2.1 for s in STALLS)]; net+=[vil(*v) for v in r+[(1.,1.5),(1.,-1.5),(-1.,3.),(3.2,-4.7),(3.0,-2.0),(6.5,-4.6),(6.3,-1.6)]]
    n=len(net); A=np.array(net); d=np.hypot(A[:,None,0]-A[None,:,0],A[:,None,1]-A[None,:,1]); own=set(joins)
    in_square=np.hypot(A[:,0]-VX-1,A[:,1]-VZ-2)<11
    clear=lambda p,q:all(C[cell(p[0]+(q[0]-p[0])*t,p[1]+(q[1]-p[1])*t)]<20 for t in np.linspace(0,1,9))
    for i in range(n):
        for j in range(i+1,n):
            if d[i,j]<(5.2 if in_square[i] and in_square[j] else 2.6) and (i,j) not in own and clear(net[i],net[j]): joins.add((i,j))
    # whatever stands alone is tied to the rest: without a way over the net somebody would walk straight through hills and houses
    # over the bridge (bridge() in make_valley.py), whose arch is higher than the ground below it
    near_=lambda p:min(range(n),key=lambda i:math.hypot(net[i][0]-p[0],net[i][1]-p[1])); X=np.linspace(-16.8,16.8,15); a=[near_((19.,-183.3)),near_((54.,-183.3))]; L=[a[0]]+[n+k for k in range(len(X))]+[a[1]]; net+=[(36.6+x,-183.3) for x in X]; n=len(net); joins|={(min(p,q),max(p,q)) for p,q in zip(L[:-1],L[1:])}
    for k,x in enumerate(X): OVER[L[k+1]]=1.75+2.7*(1-(x/19.)**2)+.16
    A=np.array(net); d=np.hypot(A[:,None,0]-A[None,:,0],A[:,None,1]-A[None,:,1])
    while True:
        up=list(range(n))
        def root(a):
            while up[a]!=a: a=up[a]
            return a
        for a,b in joins: up[root(a)]=root(b)
        G_={}; [G_.setdefault(root(i),[]).append(i) for i in range(n)]; small=sorted(G_.values(),key=len)[:-1]
        if not small: break
        g=small[0]; o=sorted((d[i,j],i,j) for i in g for j in range(n) if j not in g); i,j=next(((i,j) for l,i,j in o if clear(net[i],net[j])),o[0][1:]); joins.add((min(i,j),max(i,j)))
    return net,sorted(joins)
def flood(net):
    best=np.full((N,N),1e12); back=np.full((N,N,2),-1,int); src=np.full((N,N),-1,int); H=[]
    for i,p in enumerate(net): c=cell(*p); best[c]=0; src[c]=i; H.append((0.,c))
    heapq.heapify(H); S=[(a,b,math.hypot(a,b)*CELL) for a in(-1,0,1) for b in(-1,0,1) if a or b]
    while H:
        e,(i,j)=heapq.heappop(H)
        if e>best[i,j] or e>9e5: continue
        for a,b,l in S:
            k,m=i+a,j+b
            if 0<=k<N and 0<=m<N:
                f=e+l*(C[i,j]+C[k,m])*.5
                if f<best[k,m]: best[k,m]=f; back[k,m]=(i,j); src[k,m]=src[i,j]; heapq.heappush(H,(f,(k,m)))
    return best,back,src
def link(p,net,back,src):
    # from a place out to the net, straightened wherever nothing is in between
    c=cell(*p); L=[p]
    while tuple(back[c])!=(-1,-1): c=tuple(back[c]); L.append((c[1]*CELL-HALF,c[0]*CELL-HALF))
    s=int(src[cell(*p)]); L.append(net[s]); own=C[cell(*p)]; out=[L[0]]; i=0
    free=lambda a,b,m:all(C[cell(a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t)]<=m for t in np.linspace(0,1,int(math.hypot(b[0]-a[0],b[1]-a[1])/.35)+2))
    while i<len(L)-1:
        j=len(L)-1
        while j>i+1 and not free(L[i],L[j],max(C[cell(*L[i])],C[cell(*L[i+1])],2.5)): j-=1
        out.append(L[j]); i=j
    return s,out[1:]
def smooth(L,step=1.2):
    o=[]
    for a,b in zip(L[:-1],L[1:]): n=max(1,int(math.hypot(b[0]-a[0],b[1]-a[1])/step)); o+=[(a[0]+(b[0]-a[0])*k/n,a[1]+(b[1]-a[1])*k/n) for k in range(n)]
    return o+[L[-1]]
# ---- animals: kind, model, how large, whose. Their fields: middle, yaw, half wide, half deep, where they sleep, and what they walk around
def herds():
    o=[]; 
    for k,(x,z,w,d,yaw,who) in enumerate(PADDOCKS):
        A=lambda u,v:spot((x,z),yaw,u,v); beds=[A(-w/2+1.5+1.05*i,-d/2+2.1+.5*(i%2)) for i in range(5)] if who=='sheep' else [A(-w/2+1.9+1.75*i,-d/2+2.2) for i in range(3)]
        M=['sheep','sheep_pale','ram','sheep','sheep_dark','sheep_pale'][:6 if k==0 else 5] if who=='sheep' else [['cow_red','cow_pied','cow_dun'],['cow_dun','cow_red','cow_pied']][k//2]
        beds+=[A(-w/2+7.4+1.3*i,-d/2+2.6) for i in range(3)]; o.append(dict(kind='sheep' if who=='sheep' else 'cow',models=M,size=1.12,mid=A(.4,1.4),yaw=yaw,half=(w/2-2.2,d/2-3.2),beds=beds[:len(M)],shuns=[(*A(w/2-4,1.),1.9),(*A(-1,-3),1.9)],pace=.55,rest=(26.,60.),hides=False))
    for n,c,r in((1,(8.6,6.2),(9.4,4.2)),(4,(-2.4,7.2),(-3.2,6.0))): f=FARMS[n]; b=spot(f[:2],f[2],*r); o.append(dict(kind='hen',models=['hen_red','hen_white','hen_red','cock','hen_grey','hen_white'],size=1.25,mid=spot(f[:2],f[2],c[0]-2.0,c[1]-.6),yaw=f[2],half=(3.6,2.0),beds=[b]*6,shuns=[(*b,1.2),(*spot(f[:2],f[2],.6,4.4),1.9)],pace=.75,rest=(4.,15.),hides=True))
    o.append(dict(kind='hen',models=['hen_grey','hen_red','hen_white'],size=1.25,mid=vil(-11.6,6.6),yaw=0,half=(2.2,2.2),beds=[spot(vil(*HOUSES[0][:2]),HOUSES[0][2],-3.0,3.6)]*3,shuns=[(*vil(-10.4,2.2),.7)],pace=.75,rest=(4.,15.),hides=True))
    o.append(dict(kind='duck',models=['duck','drake','duck','duck_white','duck_white'],size=1.45,mid=(43.5,-212.),yaw=-22,half=(4.6,11.),beds=[(33.6+.7*i,-215.6-.9*(i%2)) for i in range(5)],shuns=[(45.,-222.,4.6)],pace=.42,rest=(6.,22.),hides=False))
    q=deer_place(); o.append(dict(kind='deer',models=['doe','stag','doe'],size=1.15,mid=q[0],yaw=q[2],half=(9.,6.),beds=[(q[1][0]+1.6*i,q[1][1]+1.1*i) for i in(-1,0,1)],shuns=[],pace=.95,rest=(14.,40.),hides=True)); return o
def deer_place():
    # the clearing beside the woods that the tower looks into best: open meadow, far from everybody, with trees close behind
    q=np.fromfile(os.path.join(D,'out_slim','woods.bin'),'f4').reshape(-1,6); T=q[q[:,3]>3][:,1:3]; best=None
    for x in np.arange(60,190,5.):
        for z in np.arange(-150,-30,5.):
            if G.shore([x],[z])[0]<14 or G.road([x],[z])[0]<14 or math.hypot(x-BALLOON[0],z-BALLOON[1])<45 or (np.hypot(T[:,0]-x,T[:,1]-z)<8.5).any(): continue
            n=np.hypot(T[:,0]-x,T[:,1]-z); L=math.hypot(x,z); behind=T[(n<30)&((T[:,0]-x)*x+(T[:,1]-z)*z>0)]
            t=(T[:,0]*x+T[:,1]*z)/L; off=np.abs(T[:,0]*z-T[:,1]*x)/L; front=((off<9)&(t<L)&(t>L*.72)).sum(); s=min(len(behind),14)-2.5*front-L*.03
            if len(behind)>5 and (best is None or s>best[0]): b=behind[np.argsort(np.hypot(behind[:,0]-x,behind[:,1]-z))[5]]; best=(s,(x,z),(float(b[0])+1.6,float(b[1])+1.2),0.)
    print('DEER',best); return best[1:]
DOGS=[('dog','baker_girl'),('dog_black','shepherd')]        # and whom they follow
# ---- written down
v3=lambda L:'PackedVector3Array(%s)'%', '.join('%.2f'%c for p in L for c in p)
fl=lambda L:'PackedFloat32Array(%s)'%', '.join('%g'%round(c,4) for c in L)
def write():
    global C
    C=costs(); net,joins=ways(); best,back,src=flood(net); H=[OVER.get(i,ground(*p)) for i,p in enumerate(net)]; o=['[gd_resource type="Resource" script_class="VillagePlan" format=3]\n']
    o+=['[ext_resource type="Script" path="res://village/%s.gd" id="%s"]'%(n,n) for n in('village_plan','village_place','villager_data','herd_data')]; o.append(''); ids=[]; far=[]
    for n,p in P.items():
        out=p['steps'][-1] if p['steps'] else p['at'][0]; o_=(out[0],out[-1] if p['steps'] else out[2]); s,L=link(o_,net,back,src); cost=best[cell(*o_)]
        if cost>400: far.append((n,round(cost)))
        for a,b in zip(p['at'][:-1],p['at'][1:]):
            m=max(C[cell(a[0]+(b[0]-a[0])*t,a[2]+(b[2]-a[2])*t)] for t in np.linspace(0,1,30))
            if m>max(20,C[cell(a[0],a[2])]+1,C[cell(b[0],b[2])]+1): far.append((n,'between',round(m)))
        way=[tuple(q) for q in p['steps']]+[(x,ground(x,z),z) for x,z in smooth([o_]+L)[1:]]; ids.append(n)
        o+=['[sub_resource type="Resource" id="place_%s"]'%n,'script = ExtResource("village_place")','id = &"%s"'%n,'spots = '+v3([q[:3] for q in p['at']]),'yaws = '+fl([q[3] for q in p['at']]),'pose = %d'%POSE[p['pose']],'tool = &"%s"'%p['tool'],'dwell = %g'%p['dwell'],'way = '+v3(way),'node = %d'%s]+(['is_fair_weather = true'] if p['fair'] else [])+(['is_inside = true'] if n in HIDDEN else [])+(['tilt = %g'%p['tilt']] if p['tilt'] else [])+(['is_seated = true'] if p.get('seated') or p['pose'] in('sit','doze','fish','drink','knit') else [])+['']
    for n,h,size,day,*flags in FOLK:
        assert all((d or 'home_'+h) in P for _,d in day),n
        o+=['[ext' if 0 else '[sub_resource type="Resource" id="who_%s"]'%n,'script = ExtResource("villager_data")','id = &"%s"'%n,'mesh = "res://assets/models/wizard_props/villager_%s.res"'%n,'home = &"%s"'%h,'size = %g'%size,'pace = %g'%(2.9 if size<1.5 else .95 if n.startswith('old') else 1.3),'hours = '+fl([t for t,_ in day]),'places = Array[StringName]([%s])'%', '.join('&"%s"'%(d or 'home_'+h) for _,d in day),'is_child = %s'%str(size<1.5).lower(),'shovels = %s'%str(n in SHOVELS).lower(),'minds_rain = %s'%str('wet' not in flags).lower(),'in_snow = &"%s"'%SNOWPLAY.get(n,''),'']
    hs=herds()
    for i,h in enumerate(hs):
        G2=lambda p:(p[0],max(ground(*p),W) if h['kind']=='duck' else ground(*p),p[1])
        o+=['[sub_resource type="Resource" id="herd_%d"]'%i,'script = ExtResource("herd_data")','kind = &"%s"'%h['kind'],'models = Array[String]([%s])'%', '.join('"res://assets/models/wizard_props/beast_%s.res"'%m for m in h['models']),'size = %g'%h['size'],'middle = Vector3(%.2f, %.2f, %.2f)'%G2(h['mid']),'yaw = %g'%h['yaw'],'half = Vector2(%g, %g)'%h['half'],'beds = '+v3([G2(b) for b in h['beds']]),'shuns = '+v3([(a,r,b) for a,b,r in h['shuns']]),'pace = %g'%h['pace'],'rest = Vector2(%g, %g)'%h['rest'],'hides = %s'%str(h['hides']).lower(),'']
    st=lambda q:'Transform3D(%s)'%', '.join('%.4f'%c for c in(lambda t:(math.cos(t),0,math.sin(t),0,1,0,-math.sin(t),0,math.cos(t),q[0],ground(q[0],q[1]),q[1]))(math.radians(q[2])))
    o+=['[resource]','script = ExtResource("village_plan")','points = '+v3([(p[0],h,p[1]) for p,h in zip(net,H)]),'joins = PackedInt32Array(%s)'%', '.join('%d, %d'%j for j in joins),'places = Array[ExtResource("village_place")]([%s])'%', '.join('SubResource("place_%s")'%n for n in ids),'people = Array[ExtResource("villager_data")]([%s])'%', '.join('SubResource("who_%s")'%f[0] for f in FOLK),'herds = Array[ExtResource("herd_data")]([%s])'%', '.join('SubResource("herd_%d")'%i for i in range(len(hs))),
        'dogs = {\n%s\n}'%',\n'.join('&"%s": "res://assets/models/wizard_props/beast_%s.res"'%(w,m) for m,w in DOGS),'easel = '+st(EASEL),'block = '+st(BLOCK),'snowman = '+st(SNOWMAN),'balloon = Transform3D(%.4f, 0, %.4f, 0, 1, 0, %.4f, 0, %.4f, %.3f, %.3f, %.3f)'%(math.cos(math.radians(BY)),math.sin(math.radians(BY)),-math.sin(math.radians(BY)),math.cos(math.radians(BY)),B0[0],yb,B0[1]),'']
    open(os.path.join(D,'..','..','village','plan.tres'),'w',encoding='utf8',newline='\n').write('\n'.join(o)); print('FOLK',len(FOLK),'places',len(P),'net',len(net),len(joins),'HARD TO REACH',far)
if __name__=='__main__': write()

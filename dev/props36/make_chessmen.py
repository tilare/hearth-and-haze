# The chess table and its 32 pieces: turned and carved by somebody with time. Sizes as they have always been:
# board .368 wide with its top at .292 (props/chess/board_light.gdshader lies on it), pieces as high as H says.
# Origin of a piece in the middle of its foot, its front to +Z. The trays on the sides are make_chess.py.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
S_='props/chessboard'; TOP=.292; Q=.046
H=dict(pawn=.040,rook=.047,knight=.054,bishop=.064,queen=.065,king=.076)
SIDES=dict(white=('ivory','ecd9b4','d2b27e'),black=('wood','7c3420','4a1a14'))
def turned__(T,m,prof,c,n=90,seg=32,**k): return T.add(m,lathe(prof,n,seg),c,**k)
def foot(T,m,c,gold=True,w=1.):
    # the foot all of them share: a fat ring, a hollow, a thin ring of brass
    turned__(T,m,[(0,0),(.0150*w,0),(.0172*w,.0008),(.0176*w,.0030),(.0168*w,.0052),(.0146*w,.0062),(.0136*w,.0074),(.0139*w,.0090),(.0128*w,.0108),(.0108*w,.0122),(0,.0124)],c,70,36)
    if gold: T.add('brass',hoop(.0140*w,.0009,36),'d9a848',(0,.0073,0))
def stem(T,m,c,prof): turned__(T,m,[(0,.010)]+prof,c,110,32)
def collar(T,m,c,y,r,gold=False): turned__(T,m,[(0,y-.0016),(r*.72,y-.0014),(r,y),(r*.74,y+.0014),(0,y+.0016)],c,30,32); gold and T.add('brass',hoop(r*.80,.0008,32),'d9a848',(0,y+.0016,0))
def pawn(T,m,c):
    foot(T,m,c,False,.97); stem(T,m,c,[(.0112,.0112),(.0082,.0150),(.0062,.0200),(.0056,.0240),(0,.0250)]); collar(T,m,c,.0258,.0092)
    T.add(m,ball(.0074,(1,.98,1),28,16),c,(0,.0326,0))
def rook(T,m,c):
    # a round tower: courses of stone, a door, a window, battlements
    foot(T,m,c); stem(T,m,c,[(.0122,.0112),(.0108,.0150),(.0100,.0220),(.0099,.0290),(.0110,.0325),(.0136,.0350),(.0142,.0362),(.0142,.0385),(.0100,.0392),(0,.0392)])
    for i in range(6):
        a=(i+.5)*TAU/6; g=np.linspace(a-.36,a+.36,9); T.add(m,sweep([(math.sin(x)*.0122,.0424,math.cos(x)*.0122) for x in g],lambda t:boxy(.0042,.0094,20,5.),0,(0,1,0)),c)
    for y,o in((.0172,0),(.0215,.5),(.0258,0),(.0300,.5)):
        T.add(m,hoop(.0102+.0006*(y<.019),.00035,32),'5a3a2a' if m=='wood' else 'b08e5c',(0,y,0))
    T.add('ink',plate([(-.0027,0),(.0027,0)]+[(math.cos(a)*.0027,.0045+math.sin(a)*.0027) for a in np.linspace(0,PI,10)],.0016,.0003),None,(0,.0128,.0098)); T.add('brass',plate(disc(.0015,14),.0016,.0003),'e0ac45',(0,.0262,.0090))
def knight(T,m,c):
    # a horse with a bent neck, its mane in locks
    foot(T,m,c); collar(T,m,c,.0128,.0112)
    body=join(.0045,chain([(0,.012,-.0015),(0,.021,-.0050),(0,.032,-.0055),(0,.0415,-.0015)],[.0092,.0082,.0068,.0060],14),ell((0,.0195,.0035),(.0068,.0072,.0062)))
    head=join(.0035,cap((0,.0425,.0005),(0,.0345,.0118),.0062,.0040),ell((0,.0335,.0128),(.0039,.0036,.0040)),ell((0,.0395,.0010),(.0058,.0062,.0060)))
    f=join(.0030,body,head)
    for s in(-1,1): f=join(.0011,f,cap((s*.0030,.0465,-.0022),(s*.0036,.0532,-.0030),.0019,.0005))
    f=cut(.0008,f,mirror(ell((.0046,.0410,.0052),(.0012,.0013,.0017)))); f=cut(.0006,f,mirror(ell((.0027,.0345,.0160),(.0008,.0008,.0009)))); f=cut(.0006,f,cap((-.006,.0318,.0148),(.006,.0318,.0148),.0004))
    f=cut(.0012,f,mirror(chain([(.0078,.0365,.0040),(.0075,.0330,.0015),(.0078,.0290,.0015)],.0008,8)))
    T.add(m,skin(f,(-.013,.010,-.017),(.013,.055,.019),.00055),c)
    for i in range(7):
        t=i/6; y=.0475-.0290*t; z=-.0050-.0062*math.sin(min(t*1.2,1)*PI*.55); T.add(m,cord([(0,y,z+.0022),(.0008*(-1)**i,y-.0012,z-.0016),(.0014*(-1)**i,y-.0052,z-.0026),(.0006*(-1)**i,y-.0080,z-.0014)],lambda u:.0026*(1-.75*u),10,10),lambda p,i=i:c(p)*(.78+.10*(i%2)))
    for s in(-1,1): T.add('ink',ball(.0009),None,(s*.0050,.0410,.0053))
    T.add('brass',cord([(.0055,.0372,.0052),(0,.0392,.0098),(-.0055,.0372,.0052)],.0006,14,8),'d9a848'); T.add('brass',cord([(.0042,.0335,.0092),(0,.0378,.0115),(-.0042,.0335,.0092)],.0006,14,8),'d9a848')
def bishop(T,m,c):
    # a mitre with its slit, a bead on top
    foot(T,m,c); stem(T,m,c,[(.0114,.0112),(.0084,.0160),(.0062,.0240),(.0054,.0320),(.0058,.0370),(0,.0380)]); collar(T,m,c,.0378,.0098,True); collar(T,m,c,.0412,.0072)
    o=lambda p:np.hypot(np.hypot(p[:,0],p[:,2]),0)-np.interp(p[:,1],[.0410,.0440,.0475,.0510,.0550,.0585,.0605,.0620],[.0050,.0072,.0083,.0082,.0066,.0042,.0022,-.002])
    slit=lambda p:np.maximum(np.maximum(np.abs((p[:,1]-.0528)*.80-(p[:,2]-.0042)*.60)-.00085,-(p[:,2]*.80+(p[:,1]-.0528)*.60)-.0010),p[:,1]-.0700)
    T.add(m,skin(cut(.0006,o,slit),(-.010,.0410,-.010),(.010,.063,.010),.0005),c); T.add('brass',ball(.0023,(1,1,1),18,12),'e0ac45',(0,.0620,0))
def queen(T,m,c):
    foot(T,m,c); stem(T,m,c,[(.0116,.0112),(.0088,.0165),(.0066,.0250),(.0056,.0345),(.0060,.0400),(0,.0410)]); collar(T,m,c,.0408,.0104,True); collar(T,m,c,.0442,.0078)
    def points(p,g): k=sm(.0520,.0580,p[:,1]); return p*np.stack([1+.05*k*np.cos(g*9),np.ones(len(p)),1+.05*k*np.cos(g*9)],1)+np.stack([0*g,.0016*k*np.cos(g*9),0*g],1)
    T.add(m,lathe([(0,.0440),(.0052,.0444),(.0058,.0470),(.0078,.0520),(.0104,.0566),(.0108,.0574),(.0098,.0576),(.0080,.0560),(0,.0556)],80,54,points),c)
    turned__(T,m,[(0,.0540),(.0074,.0550),(.0060,.0590),(.0030,.0612),(0,.0616)],c,30,28); T.add('brass',ball(.0022,(1,1,1),18,12),'e0ac45',(0,.0629,0))
    for i in range(9): a=i*TAU/9; T.add('brass',ball(.00125,(1,1,1),12,8),'e0ac45',(math.sin(a)*.0112,.0594,math.cos(a)*.0112))
def king(T,m,c,white):
    # a closed crown; White carries the sun on it, Black the moon
    foot(T,m,c,True,1.02); stem(T,m,c,[(.0120,.0112),(.0094,.0170),(.0072,.0260),(.0062,.0370),(.0066,.0435),(0,.0445)]); collar(T,m,c,.0442,.0112,True); collar(T,m,c,.0478,.0084)
    turned__(T,m,[(0,.0475),(.0060,.0478),(.0068,.0510),(.0092,.0560),(.0098,.0580),(.0094,.0594),(.0070,.0612),(.0034,.0634),(.0016,.0644),(0,.0646)],c,80,40); T.add('brass',hoop(.0097,.0011,40),'d9a848',(0,.0578,0))
    for i in range(6): a=i*TAU/6; g=np.linspace(0,1,9); T.add('brass',cord([(math.sin(a)*r,y,math.cos(a)*r) for r,y in((.0099,.0585),(.0092,.0602),(.0064,.0625),(.0022,.0646))],.0007,12,8),'d9a848'); T.add('brass',ball(.0013,(1,1,1),12,8),'e0ac45',(math.sin(a)*.0104,.0580,math.cos(a)*.0104))
    sign=starry_(.0062,9,.60) if white else [(x*.9,y) for x,y in crescent(.0060,26,cut=.80,off=.42)]
    T.add('brass',at(plate(sign,.0022,.0007),(0,.0698,-.0011)),'eab648'); white and T.add('brass',ball(.0029,(1,1,.72),18,12),'f2c860',(0,.0698,0)); T.add('brass',cord([(0,.0640,0),(0,.0655,0)],.0012,4,10),'d9a848')
def starry_(r,k,inn): g=np.linspace(0,TAU,k*10,False); q=np.abs(((g/TAU*k)%1)-.5)*2; R=r*(inn+(1-inn)*q**1.4); return list(zip(np.sin(g)*R,np.cos(g)*R))
def pieces():
    t=open(os.path.join(D,'..','..',S_+'.tscn'),encoding='utf8').read(); names=re.findall(r'\[node name="((White|Black)(Pawn|Rook|Knight|Bishop|Queen|King)\d+)"',t); assert len(names)==32,len(names)
    for side,(m,a,b) in SIDES.items():
        for j,kind in enumerate(H):
            T=Shape('chess_%s_%s'%(side,kind),group='chess_%s_%s'%(side,kind)); T.reach=.006
            c=(lambda p,a=a,b=b,j=j:mix(flatc(p,a),flatc(p,b),sm(.35,.85,noise3(p*V(260,40,260)+j,j)))*(.88+.22*noise3(p*V(700,90,700),j+3))[:,None])
            f=globals()[kind]; f(T,m,c,side=='white') if kind=='king' else f(T,m,c)
            hi=max(q.v[:,1].max() for ps in T.parts.values() for q in ps); print('PIECE',side,kind,'%.4f'%hi,H[kind])
    for n,side,kind in names: place(S_,'Visual/Pieces/'+n,'chess_%s_%s'%(side.lower(),kind.lower()),stay=True)
def table():
    T=Shape('chess_table'); T.reach=.05; d=grain('5c3626','3a2018',2); e=grain('6e4430','48291c',5); rng=np.random.default_rng(4)
    # the squares, each a tile of its own: pale maple and plum-stained wood, every one with its own grain
    for i in range(8):
        for j in range(8):
            x,z=(i-3.5)*Q,(j-3.5)*Q; pale=(i+j)%2==0; c=grain(*(('dcc69c','c4a474') if pale else ('5a2c5c','3a1a40')),seed=i*8+j+1); T.add('bone' if pale else 'plum_dark',at(block((Q-.0009,.010,Q-.0009),.55),(0,0,0),(0,90*((i+j*3)%2),0)),c,(x,TOP-.0050-rng.uniform(0,.00025),z))
    T.add('wood_dark',block((.372,.008,.372),.4),d,(0,TOP-.010,0))
    # the frame: a brass line, four mitred boards with a soft bead, a sun or a moon in every corner
    a=.1845; b=.1875; T.add('brass',loop(dense([(-b,0,-b),(b,0,-b),(b,0,b),(-b,0,b)],.012),.0017,260,8),'d9a848',(0,TOP-.0006,0)); W_=.0625; R=.219
    sec=lambda t:np.stack([np.interp(np.arange(28)/28,np.linspace(0,1,13),[-.030,-.030,-.028,-.012,.010,.022,.028,.031,.0305,.026,.010,-.020,-.030]),np.interp(np.arange(28)/28,np.linspace(0,1,13),[-.014,.006,.0078,.0084,.0084,.0078,.0050,-.002,-.010,-.014,-.015,-.015,-.014])],1)
    for k in range(4):
        R_=rot(0,90*k,0); L=.2498; n=40; rows=[]
        for i in range(n+1):
            s=sec(0); u=-1+2*i/n; reach=.219+s[:,0]; rows.append(np.stack([u*reach,TOP-.0072+s[:,1],reach],1))
        g=grid(rows,False,None,None,'rope'); g.axis=V(1,0,0)
        if np.einsum('ij,ij->',g.n,g.v-V(0,TOP-.008,.219)*V(0,1,1)-g.v*V(1,0,0))<0: g.n=-g.n; g.f=g.f[:,::-1]
        T.add('wood_dark',at(g,(0,0,0),R_),e)
        T.add('brass',at(hoop(.0165,.0011,36,.6),R_@V(.219,TOP+.0008,.219)),'d9a848'); sg=np.array(starry_(.0115,8,.55) if k%2 else crescent(.0115,26,cut=.80,off=.42)); T.add('brass',at(plate(sg,.0016,.0005),R_@V(.219,TOP+.0002,.219),R_@rot(-90)),'e0ac45')
        # the apron, with a carved band: phases of the moon
        side=k%2==1; T.add('wood_dark',at(block((.395,.042,.016),1.1),R_@V(0,.250,.200),R_),d)
        for y in(-.0165,.0165): T.add('wood_dark',at(cord([(-.190,.250+y,.2085),(.190,.250+y,.2085)],.0028,30,8),(0,0,0),R_),e)
        if not side:
            for i in range(7):
                x=(i-3)*.050; f=abs(i-3); sh=disc(.0102,28) if f==0 else [(q_*(1 if i>3 else -1),w) for q_,w in crescent(.0102,26,cut=(.99,.90,.80)[f-1],off=(.99,.62,.40)[f-1])][::(1 if i>3 else -1)]; T.add('brass',at(plate(sh,.0018,.0005),R_@V(x,.250,.2078),R_),'d9a848')
    # four fat turned legs, splayed a little, on round feet
    prof=[(0,.0),(.0150,.0),(.0215,.006),(.0225,.016),(.0170,.026),(.0118,.034),(.0110,.040),(.0150,.046),(.0118,.052),(.0128,.070),(.0178,.105),(.0222,.135),(.0215,.155),(.0160,.172),(.0130,.180),(.0178,.187),(.0182,.193),(.0140,.199),(.0150,.206),(.0235,.212),(.0240,.216),(.0240,.262),(0,.264)]
    for sx in(-1,1):
        for sz in(-1,1):
            lean=lambda p,g,sx=sx,sz=sz:p+np.stack([sx*(.264-p[:,1])*.085,0*g,sz*(.264-p[:,1])*.085],1); T.add('wood_dark',lathe(prof,130,32,lean),e,(sx*.186,0,sz*.186))
            at_=lambda y:V(sx*(.186+(.264-y)*.085),y,sz*(.186+(.264-y)*.085)); tilt=(math.degrees(.085)*-sz,0,math.degrees(.085)*sx); T.add('brass',hoop(.0128,.0016,30),'d0983a',at_(.0365),tilt); T.add('brass',hoop(.0142,.0016,30),'d0983a',at_(.1800),tilt)
    # two bent stretchers that meet under a turned ball
    for s in(-1,1): T.add('wood_dark',sweep([(s*.205,.060,-.205),(s*.10,.074,-.090),(0,.082,0),(-s*.10,.074,.090),(-s*.205,.060,.205)],lambda t:circ(.0088+.0030*math.sin(t*PI),12),36),d)
    T.add('wood_dark',lathe([(0,.058),(.008,.060),(.012,.068),(.022,.078),(.024,.086),(.016,.096),(.010,.101),(.012,.106),(.0135,.113),(.009,.121),(.003,.125),(0,.1255)],70,32),e); T.add('brass',hoop(.0235,.0018,34),'d0983a',(0,.084,0))
    place(S_,'Visual/Table','chess_table')
run('chessmen',table,pieces)

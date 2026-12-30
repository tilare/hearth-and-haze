# The fishing rod and its holder on the railing. The rod stands along +Y, 1.9 long, its rings and its reel toward +Z.
# fishing/rod.gdshader bends it, so nothing of it may be thinned out, and python tackle94.py gives it the materials.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
KNOTS=[.66,.83,1.01,1.18,1.36,1.53,1.70]; RINGS=[(.62,.0112,.0195),(.95,.0092,.0165),(1.27,.0076,.0138),(1.57,.0062,.0115)]
def cane_r(y): t=(y-.50)/1.40; return .0112*(1-t)+.0027*t
def rod():
    T=Shape('fishing_rod_rod'); place('items/fishing_rod','Rod','fishing_rod_rod',stay=True)
    # split cane: six strips glued to each other, with the knots of the bamboo
    ys=sorted(list(np.linspace(.48,1.892,70))+[k+d for k in KNOTS for d in(-.006,-.002,0,.002,.006)]); kn=lambda y:sum(np.exp(-((y-k)/.0028)**2) for k in KNOTS)
    prof=[(0,.48)]+[(cane_r(y)*(1+.10*kn(y)),y) for y in ys]+[(0,1.894)]; six=lambda q,g:q*(1-.050*(.5+.5*np.cos(g*6)))[:,None]*V(1,0,1)+q*V(0,1,0)
    def cane(p):
        a=np.arctan2(p[:,0],p[:,2]); s=np.abs(((a/TAU*6+.5)%1)-.5); i=np.floor(a/TAU*6+.5)%6; c=mix(flatc(p,'b97c3a'),flatc(p,'e2b264'),noise3(np.stack([i*3.7,p[:,1]*9,0*i],1),2)); c=c*(.84+.34*noise3(np.stack([np.sin(a)*9,p[:,1]*60,np.cos(a)*9],1),4))[:,None]; return mix(mix(c,flatc(p,'7a4a22'),.55*sm(.07,.0,np.abs(s-.5))),flatc(p,'6a3c1c'),.85*np.clip(kn(p[:,1]),0,1))
    T.add('wood_light',lathe(prof,0,36,six),cane)
    # butt, grip of cork rings, seat for the reel
    T.add('brass',lathe([(0,-.0030),(.0080,-.0026),(.0140,.0010),(.0172,.0080),(.0176,.0150),(.0160,.0200),(.0168,.0220),(.0168,.0290),(.0155,.0310),(.0150,.0400)],0,40),lambda p:flatc(p,'c98f36')*(.82+.36*noise3(p*160))[:,None]); [T.add('brass',at(plate(star(.0030,5,.45),.0010,.0003),(0,0,0)),'f0c862',(math.sin(a)*.0172,.0115,math.cos(a)*.0172),aim((math.sin(a),0,math.cos(a)))) for a in np.arange(6)/6*TAU]
    n=28; y0,y1=.036,.348; h=(y1-y0)/n; R=lambda y:float(np.interp(y,[.036,.07,.13,.215,.28,.32,.348],[.0158,.0156,.0147,.0143,.0143,.0152,.0140])); rows=[(0,y0)]
    for i in range(n): a=y0+i*h; rows+=[(R(a)-.0005,a+.0001),(R(a),a+.0011),(R(a+h/2),a+h/2),(R(a+h),a+h-.0011)]
    def corks(p): i=np.floor((p[:,1]-y0)/h); c=mix(flatc(p,'c0905c'),flatc(p,'dcb684'),noise3(np.stack([i*5.3,i*0,i*0],1),1)); return mix(c,flatc(p,'6e472a'),np.maximum(.38*sm(.62,.85,noise3(p*V(460,420,460),6)),.55*sm(.0009,.0002,np.minimum((p[:,1]-y0)%h,h-(p[:,1]-y0)%h))))
    T.add('cream',lathe(rows+[(R(y1)-.0005,y1),(0,y1)],0,40),corks)
    T.add('wood_dark',lathe([(0,.348),(.0128,.348),(.0128,.500),(.0112,.506),(0,.506)],0,40),lambda p:streak(p,'4c2c22','8a5236',V(60,6,60),2) if False else mix(flatc(p,'4c2c22'),flatc(p,'8a5236'),noise3(p*V(210,14,210),2))*(.85+.3*noise3(p*V(500,40,500),3))[:,None])
    for y,w in((.352,.005),(.397,.0060),(.463,.0060),(.500,.0045)): T.add('brass',lathe([(.0124,y-w),(.0142,y-w),(.0150,y-w*.6),(.0146,y),(.0150,y+w*.6),(.0142,y+w),(.0124,y+w)],0,40),'d6a040')
    # silk: long wraps at the seat and around the feet of every ring, edged with gold
    def silk(a,b,h1='6a3a78'):
        m=max(4,int((b-a)/.0011)); T.add('plum',lathe([(cane_r(max(a,.5))-.0004,a)]+[(cane_r(max(a+(b-a)*(i+.5)/m,.5))+.0007+.0002*(i%2),a+(b-a)*(i+.5)/m) for i in range(m)]+[(cane_r(max(b,.5))-.0004,b)],0,28),lambda p:flatc(p,h1)*(.80+.45*noise3(p*V(60,900,60)))[:,None])
        for y in(a,b): T.add('brass',hoop(cane_r(max(y,.5))+.0004,.00075,28),'e6b452',(0,y,0))
    silk(.507,.560); silk(.572,.578,'b8503c')
    for y,r,z in RINGS:
        c=cane_r(y); silk(y-.026,y-.009); silk(y+.009,y+.026); T.add('brass',hoop(r*.66,.0011,30),'e6b452',(0,y,z))
        for s in(-1,1): T.add('brass',cord([(0,y+s*.024,c*.96),(0,y+s*.010,c+.0010),(0,y+s*.003,z-r*.66)],lambda t:.0011,12,8),'c98f36'); T.add('brass',cord([(0,y+s*.014,c+.0008),(s*r*.5,y+s*.004,z-r*.42)],.0008,6,6),'c98f36')
    silk(1.862,1.880); T.add('brass',lathe([(.0025,1.872),(.0038,1.873),(.0036,1.893),(.0022,1.899),(0,1.900)],0,24),'d6a040'); T.add('brass',hoop(.0040,.0009,26),'e6b452',(0,1.896,.0072),(20,0,0))
    # a small ring to hang the hook into
    T.add('brass',hoop(.0042,.0008,22),'d6a040',(0,.541,.0158),(0,0,90))
    # the reel, across: two plates with the phases of the moon, the silk between them
    X=rot(0,0,90); O=V(0,.430,.050); disc_=lambda s:lathe([(0,-.0018),(.0330,-.0018),(.0352,-.0030),(.0368,-.0016),(.0368,.0016),(.0350,.0030),(.0330,.0016),(0,.0016)],0,64)
    for s in(-1,1):
        T.add('brass',disc_(s),lambda p:mix(flatc(p,'8a5c2a'),flatc(p,'c98f36'),sm(.026,.034,np.hypot(p[:,1]-.43,p[:,2]-.05)))*(.85+.3*noise3(p*140))[:,None],O+V(s*.0215,0,0),X); R1=aim((s,0,0))
        for i in range(8): a=i*TAU/8; f=abs(i-4)/4; q=O+V(s*.0232,math.cos(a)*.0245,math.sin(a)*.0245); T.add('brass',at(plate(disc(.0042,22) if i==4 else crescent(.0044,22) if i else star(.0046,5,.45),.0012,.0004),(0,0,0)),'f4d684',q,R1@rot(0,0,i*45*s))
        T.add('brass',lathe([(0,.0055),(.0050,.0052),(.0085,.0030),(.0105,.0000),(.0105,-.0010)],0,32),'dba844',O+V(s*.0232,0,0),stand((s,0,0)))
    T.add('cream',lathe([(.004,-.0185)]+[(.0268+.0010*math.sin(i*1.9)+.0004*(i%2)-.0035*(abs(i-18)/18)**3,-.0178+i*.00098) for i in range(37)]+[(.004,.0185)],0,48),lambda p:flatc(p,'e6d6ae')*(.80+.35*noise3(p*V(700,60,60)))[:,None],O,X)
    for i in range(4): a=i*TAU/4+.78; T.add('brass',cord([O+V(-.021,math.cos(a)*.0330,math.sin(a)*.0330),O+V(.021,math.cos(a)*.0330,math.sin(a)*.0330)],.0019,4,12),'d6a040')
    T.add('brass',sweep([(0,.386,.0138),(0,.410,.0152),(0,.430,.0165),(0,.450,.0152),(0,.474,.0138)],lambda t:boxy(.0165-.006*abs(2*t-1),.0036,20),24,(1,0,0)),'c98f36'); T.add('brass',sweep([(0,.430,.0145),(0,.430,.0185)],lambda t:boxy(.030,.018,24),6,(0,1,0)),'c98f36')
    q=[(0,.4350,.0762),(0,.52,.040)]+[(0,y,z) for y,r,z in RINGS]+[(0,1.896,.0072)]; P=[]
    for a,b in zip(q[:-1],q[1:]): P+=[V(*a)+(V(*b)-V(*a))*i/8 for i in range(8)]
    T.add('cream',cord(P+[V(*q[-1])],.0006,0,6),'eadcb8')
def crank():
    T=Shape('fishing_rod_crank'); place('items/fishing_rod','Crank/Handle','fishing_rod_crank',stay=True); T.add('brass',cord([(0,0,0),(.0125,0,0)],.0042,4,16),'c98f36')
    T.add('brass',sweep([(.0125,-.0185,0),(.0125,-.010,0),(.0125,0,0),(.0130,.012,.0015),(.0130,.024,.0015),(.0125,.036,0)],lambda t:boxy(.0085-.0030*math.sin(t*PI)+.0025*math.exp(-((t-.34)/.10)**2),.0032,20),30,(1,0,0)),'d6a040'); T.add('brass',ball(.0066,(.62,1,1),20,14),'c98f36',(.0125,-.0190,0)); T.add('brass',lathe([(0,.0040),(.0032,.0034),(.0048,.0010),(.0048,-.001)],0,24),'f0c55c',(.0140,0,0),stand((1,0,0)))
    T.add('wood_dark',lathe([(0,.0290),(.0045,.0286),(.0078,.0245),(.0084,.0180),(.0066,.0100),(.0046,.0050),(.0058,.0024),(.0052,.0008),(0,.0008)],30,30),lambda p:mix(flatc(p,'5a2f22'),flatc(p,'9a5a38'),noise3(p*V(80,500,500),4)),(.0135,.0350,0),stand((1,0,0))); T.add('brass',ball(.0026,seg=14,rings=10),'f0c55c',(.0425,.0350,0))
def lure():
    T=Shape('fishing_rod_lure'); place('items/fishing_rod','Lure/Float','fishing_rod_lure',stay=True)
    T.add('red_cap',lathe([(0,-.0005),(.0050,-.0015),(.0115,-.0070),(.0156,-.0140),(.0160,-.0165),(.0150,-.0172),(0,-.0172)],40,48),lambda p:flatc(p,'b8402f')*(.86+.28*noise3(p*120))[:,None]); T.add('cream',lathe([(0,-.0168),(.0155,-.0168),(.0158,-.0185),(.0140,-.0245),(.0085,-.0310),(.0035,-.0345),(0,-.0350)],40,48),lambda p:flatc(p,'efe2c4')*(.86+.28*noise3(p*120))[:,None]); T.add('brass',hoop(.0159,.0010,48),'e6b452',(0,-.0170,0))
    T.add('brass',lathe([(0,.0024),(.0030,.0020),(.0052,-.0004),(.0062,-.0026)],0,28),'d6a040'); T.add('brass',at(plate(crescent(.0062,30),.0014,.0004),(0,0,0)),'f0c55c',(.0004,-.0100,.0142),rot(-38,0,-20)); T.add('brass',at(hoop(.0024,.0006,18),(0,-.0368,0),(90,0,0)),'d6a040')
    T.add('iron',cord([(0,-.0385,0),(0,-.0560,0),(.0020,-.0640,0),(.0085,-.0672,0),(.0140,-.0630,0),(.0150,-.0545,0)],lambda t:.0011-.0006*sm(.85,1,t),36,8),'8a8894',g=.3); T.add('iron',cord([(.0149,-.0560,0),(.0122,-.0590,0)],lambda t:.0008*(1-.7*t),4,6),'8a8894')
    # a tuft of silk and two small feathers on the shank
    T.add('plum',lathe([(0,-.0400),(.0021,-.0405),(.0024,-.0440),(.0018,-.0475),(0,-.0480)],16,18),'6a3a78'); g=np.random.default_rng(2)
    for i in range(12): a=i*2.399; d=V(math.cos(a),0,math.sin(a)); T.add('lilac' if i%3 else 'amber',cord([V(0,-.0445,0)+d*.0018,V(0,-.0520,0)+d*.0050,V(0,-.0600,0)+d*(.0062+g.uniform(0,.003))],lambda t:.0006*(1-.6*t),8,5),'a878c0' if i%3 else 'e0a040')
    for s in(-1,1): T.add('teal_glow' if False else 'sage',leafy(.022,.0062,.5,.25,.03,4,8),veins('4f8a86','a4d2c0',.0062,.022,9),(-.0010*s,-.0420,.0022*s),aim((-.35*s,-1,.25*s)))
def holder():
    T=Shape('rod_holder'); place('props/fishing_spot','Visual/Holder','rod_holder',stay=True); foot=V(0,.86,.285); R=rot(-33,0,0); A=lambda m,p,h=None,q=(0,0,0),r=None,**k:T.add(m,at(p,q,r),h,foot,R,**k)
    ham=lambda q,g:q*(1+.022*(noise3(np.stack([np.cos(g)*3,q[:,1]*70,np.sin(g)*3],1),2)-.5))[:,None]*V(1,0,1)+q*V(0,1,0)
    A('brass',shell([(.0225,.0300),(.0262,.0310),(.0268,.0500),(.0258,.0900),(.0262,.1600),(.0275,.2050),(.0325,.2240),(.0350,.2280),(.0350,.2310),(.0325,.2320),(.0262,.2180),(.0222,.2000),(.0212,.1500),(.0212,.0340)],0,64,ham),lambda p:mix(flatc(p,'c08a34'),flatc(p,'7a5228'),.6*sm(.5,.8,noise3(p*38,4)))*(.80+.4*noise3(p*150,6))[:,None])
    A('leather',lathe([(.0205,.2150),(.0214,.2020),(.0208,.1500),(.0208,.0400),(.0190,.0360)],0,48),'4a2c22'); A('brass',lathe([(0,-.0060),(.0040,-.0045),(.0060,.0010),(.0048,.0060),(.0120,.0110),(.0210,.0200),(.0272,.0290),(.0285,.0340),(.0270,.0380),(.0200,.0370),(0,.0360)],50,56),'c98f36')
    for y,h in((.066,'b5623a'),(.196,'b5623a')): A('copper',lathe([(.0255,y-.0065),(.0288,y-.0060),(.0300,y),(.0288,y+.0060),(.0255,y+.0065)],0,56),h); [A('brass',ball(.0020,seg=10,rings=8),'f0c862',(math.sin(a)*.0298,y,math.cos(a)*.0298)) for a in np.arange(12)/12*TAU]
    A('brass',plate(crescent(.0150,40),.0030,.0009),'f0c55c',(-.0010,.1330,.0262),rot(0,0,-16)); [A('brass',plate(star(k,5,.45),.0024,.0007),'f0c55c',(x,y,math.sqrt(.0262**2-x*x)-.0002),rot(0,math.degrees(math.asin(x/.0262)),10)) for x,y,k in((.0075,.1390,.0042),(-.0090,.1010,.0034),(.0080,.1060,.0038),(.0010,.0900,.0028))]
    # an iron strap over the rail, hammered, its ends rolled up, and what holds the tube away from the stone
    fe=lambda p:mix(flatc(p,'3f3a45'),flatc(p,'6a6470'),noise3(p*90,3))
    curl=lambda c,r,a0,a1,n=12:[(0,c[0]+math.cos(a)*r*(1-.45*i/n),c[1]+math.sin(a)*r*(1-.45*i/n)) for i,a in enumerate(np.linspace(a0,a1,n+1))]
    T.add('iron',sweep([(0,.940,.1040),(0,.990,.1032),(0,1.040,.1030),(0,1.0625,.0960),(0,1.0665,.0700),(0,1.0665,0),(0,1.0665,-.0700),(0,1.0625,-.0960),(0,1.040,-.1032),(0,1.020,-.1045)]+curl((1.020,-.1135),.0090,.02,-3.6),lambda t:boxy(.052-.020*sm(.88,1,t)-.012*sm(.10,0,t),.0085,24),110,(1,0,0)),fe); T.add('iron',sweep([(0,.945,.1042)]+curl((.935,.1130),.0088,2.9,6.4),lambda t:boxy(.040-.016*t,.0075,20),40,(1,0,0)),fe)
    T.add('iron',cord([(0,.985,.106),(0,.984,.140),(0,.978,.172),(0,.972,.196)],lambda t:.0125-.0025*math.sin(t*PI),20,18),fe); T.add('brass',lathe([(.010,-.004),(.0190,-.004),(.0205,0),(.0190,.004),(.010,.005)],0,40),'c98f36',(0,.985,.1100),stand((0,0,1)))
    for s in(-1,1): T.add('iron',cord([(s*.012,.930,.108),(s*.016,.915,.135),(s*.014,.925,.175),(s*.010,.945,.205)],lambda t:.0055-.0012*t,20,12),fe); T.add('brass',ball(.0052,(1,1,.6),16,10),'e0b050',(s*.0165,1.030,.1080)); T.add('brass',ball(.0052,(1,.6,1),16,10),'e0b050',(s*.0165,1.0710,.040)); T.add('brass',ball(.0052,(1,.6,1),16,10),'e0b050',(s*.0165,1.0710,-.040))
run('tackle',rod,crank,lure,holder)

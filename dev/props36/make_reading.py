# What belongs to the skull: the old book it sits on, which its candle has been dripping on for years, and the slate for the best score.
# The text on the slate is a Label3D .0068 in front of the middle of its foot: nothing may stand out further there.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
S_='props/skull'
def book():
    T=Shape('skull_book'); T.reach=.03; w,d,h=.248,.205,.047; b=.0062; rng=np.random.default_rng(3)
    hide=lambda s:(lambda p:mix(flatc(p,'6a3468'),flatc(p,'3e1c42'),sm(.30,.75,noise3(p*22,s)))*(.80+.36*noise3(p*V(260,260,260),s+1))[:,None]*(1+.9*sm(.60,.80,noise3(p*34,s+5))*sm(.090,.100,np.maximum(np.abs(p[:,0])*.81,np.abs(p[:,2]))))[:,None])
    # boards that have warped a little, a round back with five bands
    def warped(p,top): return p+np.stack([0*p[:,0],(.0016*(np.abs(p[:,0])/(w/2))**3+.0010*np.sin(p[:,2]*22+1))*(1 if top else 0),0*p[:,0]],1)
    for top in(0,1): q=block((w,b,d),1.1); q=at(q,(0,b/2 if not top else h-b/2,0)); q.v=warped(q.v,top); T.add('plum',q,hide(1+top))
    back=lambda g,k=0.:np.stack([np.cos(g)*(.0165+k),np.sin(g)*(h/2+k)],1)
    g=np.linspace(-PI/2-.25,PI/2+.25,26); ring=np.concatenate([np.stack([back(g)[:,1],back(g)[:,0]],1),np.stack([back(g[::-1],-.004)[:,1],back(g[::-1],-.004)[:,0]],1)])
    def spine(x,z0=d/2-.006): return V(x,h/2,z0)
    rows=[np.stack([np.full(len(ring),x),h/2+ring[:,0],d/2-.007+ring[:,1]],1) for x in np.linspace(-w/2+.001,w/2-.001,24)]; q=grid(rows,False,None,None,'rope'); q.axis=V(1,0,0); mid_=V(0,h/2,d/2-.007)
    if np.einsum('ij,ij->',q.n[:,1:],(q.v-mid_)[:,1:])<0: q.n=-q.n; q.f=q.f[:,::-1]
    T.add('plum',q,hide(4))
    for x in(-.100,-.050,0,.050,.100): T.add('plum',cord([(x,h/2+math.sin(a)*(h/2+.0008),d/2-.007+math.cos(a)*.0178) for a in np.linspace(-1.5,1.5,20)],.0036,20,10),hide(6))
    for x in(-.108,-.092,-.058,-.042,.042,.058,.092,.108): T.add('brass',cord([(x,h/2+math.sin(a)*(h/2+.0002),d/2-.007+math.cos(a)*.0172) for a in np.linspace(-1.35,1.35,18)],.0009,18,8),'d6a040')
    for x,s in((-.025,crescent(.0095,24,cut=.80,off=.42)),(.025,star(.0090,5,.46)),(-.075,disc(.0035,16)),(.075,disc(.0035,16))): T.add('brass',plate(s,.0016,.0005),'e0ac45',(x,h/2,d/2+.0092))
    # leaves, no two of a height, swollen from the damp; a ribbon; a scrap that marks a place
    edge=lambda p:mix(flatc(p,'ead9ae'),flatc(p,'a8865a'),sm(.35,.70,noise3(p*V(5,1400,5),2)))*(.86+.24*noise3(p*V(30,300,30),4))[:,None]
    n=44
    for i in range(n): y=b+(h-2*b)*(i+.5)/n; t=(h-2*b)/n; T.add('cream',block((w-.017+rng.uniform(-.002,.002),t*1.02,d-.019+rng.uniform(-.0022,.0022)),.3),edge,(rng.uniform(-.0006,.0006),y,-.0015+rng.uniform(-.001,.001)))
    f=lambda u,v:V(-.052+(v-.5)*.011+.006*math.sin(u*3),h/2+.006-(.022)*sm(.35,1,u)+.0015*math.sin(u*9),-d/2+.030-.064*u); T.add('red_cap',sheet(16,3,f,(0,1,0),True),'a8383a')
    T.add('paper',block((.030,.0006,.034),.2),'e6d6b0',(.066,h*.62,-d/2-.002),(4,9,0))
    # worn brass: corners, and a clasp on the long side
    for sx in(-1,1):
        for top in(0,1):
            y=h+.0006 if top else .0004
            T.add('brass',at(block((.026,.0022,.026),1.1),(sx*(w/2-.0118),y-(.0006 if top else -.0006),-d/2+.0118)),'c8943a'); T.add('brass',ball(.0030,(1,.6,1),14,8),'e0ac45',(sx*(w/2-.0118),y+.0008 if top else y,-d/2+.0118))
    for x in(.078,): 
        T.add('leather',sweep([(x,h+.0012,-d/2+.034),(x,h+.0016,-d/2+.006),(x,h-.002,-d/2-.0045),(x,h*.5,-d/2-.0062),(x,.004,-d/2-.0040)],lambda t:boxy(.0150,.0026,20),26,(1,0,0)),leather('7a3f2a',3)); T.add('brass',block((.019,.013,.0046),1.1),'d6a040',(x,h*.50,-d/2-.0068)); T.add('brass',ball(.0030,(1,1,.7),14,8),'e6b850',(x,h*.50,-d/2-.0092))
    # years of wax: it ran off the skull, down the cover and over the edge
    wax=lambda p:mix(flatc(p,'ead9b4'),flatc(p,'d2b684'),sm(.3,.8,noise3(p*60,7)))
    for x,z,r,e in((-.072,.048,.021,1),(-.088,.020,.012,2),(-.050,.072,.013,3),(.082,-.040,.010,4),(.070,.060,.008,5)): T.add('wax',lathe([(0,.0052*min(r/.012,1.25)),(r*.45,.0046),(r*.82,.0028),(r,.0006),(r*.98,-.0005),(0,-.0005)],24,34,lambda p,g,e=e:p*np.stack([1+.16*np.sin(g*3+e)+.08*np.sin(g*5+e*2)]*3,1)*V(1,0,1)+p*V(0,1,0)),wax,(x,h+.0008,z))
    for x,l,r in((-.066,.030,.0052),(-.052,.019,.0042),(-.079,.013,.0036)): T.add('wax',sweep([(x,h+.002,d/2-.030),(x,h+.0026,d/2-.012),(x+.001,h-.001,d/2+.0035),(x+.001,h-.010,d/2+.0102),(x+.0015,h-l,d/2+.0108)],lambda t,r=r:circ(r*(.85+.35*math.exp(-((t-.95)/.08)**2))*(1 if t<.97 else .8),12,.75),26,(1,0,0)),wax)
    a=math.radians(6); place(S_,'Visual/BookBack','skull_book',['Visual/BookPages','Visual/BookCover'],at=(math.cos(a),0,math.sin(a),0,1,0,-math.sin(a),0,math.cos(a),0,0,.010))
def slate():
    T=Shape('skull_slate'); T.reach=.02; d=grain('8a5430','5c341e',3); W_,H_,y0=.150,.125,.0625
    # a frame of four round-edged laths, pegged, with a leg behind it, a cord and a rag of a bow
    for s in(-1,1):
        T.add('wood',block((W_,.0155,.0130),1.3),d,(0,y0+s*(H_/2-.0078),-.0005)); T.add('wood',block((.0155,H_-.027,.0120),1.3),grain('7c4a2a','52301c',5+s),(s*(W_/2-.0078),y0,-.0005))
        for t in(-1,1): T.add('brass',ball(.0026,(1,1,.55),14,8),'d6a040',(s*(W_/2-.0078),y0+t*(H_/2-.0078),.0058))
    def smear(p):
        # wiped many times, never washed
        x,y=p[:,0],p[:,1]-y0; n=noise3(np.stack([x*26+y*16,y*60-x*30,0*x],1),3); m=noise3(np.stack([x*9,y*12,0*x+3],1),6); return np.clip(.86+1.05*sm(.50,.95,n)*sm(.35,.75,m)+.25*(noise3(p*400,2)-.5),.5,1.95)
    T.put('slate',sheet(44,36,lambda u,v:((u-.5)*(W_-.026),y0+(v-.5)*(H_-.026),.0042+.0002*math.sin(u*9+v*5)),(0,0,1)),tint=smear); T.put('slate',block((W_-.024,H_-.024,.005),.4),(0,y0,.0012))
    T.add('wood',sweep([(0,.112,-.0075),(0,.066,-.040),(0,.0215,-.0745)],lambda t:boxy(.013,.0070,20),20,(1,0,0)),d); T.add('brass',block((.022,.012,.0040),1.),'c8943a',(0,.108,-.0070))
    T.add('rope',cord([(-.030,.121,-.002),(-.026,.131,.0005),(0,.1365,.001),(.026,.131,.0005),(.030,.121,-.002)],.0013,26,8),'b08a52')
    for s in(-1,1): T.add('rope',ball(.0027,(1,1,1),12,8),'b08a52',(s*.030,.1215,-.0005))
    T.add('brass',plate(star(.0052,5,.48),.0016,.0005),'e0ac45',(0,y0+H_/2-.0078,.0056))
    place(S_,'Visual/Slate/Frame','skull_slate',['Visual/Slate/Board'],at=(0,0,0))
    # a stub of chalk, worn down aslant, on the table before it
    K=Shape('skull_chalk',group='chalk'); K.put('cream',lathe([(0,-.0150),(.0040,-.0150),(.0049,-.0142),(.0051,-.004),(.0050,.0100),(.0041,.0138),(.0020,.0152),(0,.0154)],26,24,lambda p,g:p+np.stack([0*g,-.0035*np.sin(g)*(p[:,1]>.008)*np.hypot(p[:,0],p[:,2])/.005,0*g],1)),tint=lambda p:1.02+.14*noise3(p*500,2)); K.put('cream',ball(.0016,(1.3,.7,1)),(.0042,-.022,.006),tint=1.); K.put('cream',ball(.0011),(.0044,-.018,-.007),tint=1.)
    place(S_,'Visual/Slate/Chalk','skull_chalk',stay=True)
run('reading',book,slate)

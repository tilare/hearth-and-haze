# The Grimoire: eight tabs of dyed leather at the edge of its pages, and the quill the reader points with.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'dye.py')).read())
DYES=['8a5a22','54606e','7b3a6e','4c6b3f','33487c','2c6f72','8c4030','6a5334']     # Lately, then as CodexEntry.Chapter
def tabs():
    # from under the page at -x to a round end at +x; the page's edge is at 0
    h=.0186; L=.050; back=-.014; r=.0055
    end=lambda g:[(L-g-r+r*math.sin(a),s*(h/2-g-r+r*math.cos(a))) for s,A in((1,np.linspace(0,math.pi/2,8)),(-1,np.linspace(math.pi/2,0,8))) for a in A]
    for i,c in enumerate(DYES):
        T=Hero(f'book_tab_{i}'); d=dye('leather','#'+c)
        o=[(back,h/2)]+end(0)+[(back,-h/2)]; wob=lambda p:.86+.34*noise3(p*V(160,160,40),i)
        T.put('leather',plate(o,.0014,.0005),(0,0,-.0016),tint=lambda p:np.outer(wob(p),d))
        # a seam along the edge, stitch by stitch
        q=np.array([(x,y,-.0002) for x,y in [(.001,h/2-.0017)]+end(.0017)+[(.001,-h/2+.0017)]]); s=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(q,axis=0),axis=1))]); n=int(s[-1]/.0034)
        for k in range(n): t=(np.linspace(k+.18,k+.82,5)/n)*s[-1]; T.put('rope',rope(np.stack([np.interp(t,s,q[:,j]) for j in range(3)],1),.00026),tint=.95)
def quill():
    # the tip at 0; it leans back to the right and toward the reader, curving a little
    T=Hero('quill'); P=spline([(0,0,0),(.010,.016,.010),(.027,.040,.024),(.045,.071,.034),(.058,.104,.036)],80); n=len(P)-1
    side=unit(np.cross(np.gradient(P,axis=0),np.array([[0,0,1.0]]))); up=unit(np.cross(side,np.gradient(P,axis=0)))
    T.put('ivory',rope(P,lambda t:.00012+.0010*sm(0,.10,t)*(1-.80*t)),tint=lambda p:mix(np.tile(dye('ivory','#3a2030'),(len(p),1)),np.ones((len(p),3)),sm(.004,.010,np.linalg.norm(p,axis=1))[:,None]*np.ones((1,3))))
    # barbs lie side by side, parted in a few places
    for s,w in((1,.0090),(-1,.0128)):
        def f(u,v,s=s,w=w):
            t=.30+.70*u; i=t*n; k=min(int(i),n-1); q=P[k]*(1-i+k)+P[k+1]*(i-k); full=sm(0,.16,u)*(1-sm(.80,1.0,u)*.93); part=1-.30*max(0,1-abs(u-(.38 if s>0 else .57))/.016)-.22*max(0,1-abs(u-(.71 if s>0 else .25))/.013); reach=v*w*full*part*(1+.035*math.sin(u*230))
            along=unit((P[min(k+1,n)]-P[k])[None])[0]; return q+side[k]*s*reach+along*reach*.75+up[k]*(-.10*reach+.0008*math.sin(u*9+s)*v)
        def paint(p,s=s): a=noise3(p*V(500,500,90),3+s)[:,None]; b=sm(.055,.115,p[:,1])[:,None]; return mix(np.tile(dye('feather','#efe2cf'),(len(p),1)),np.tile(dye('feather','#7b4a72'),(len(p),1)),b*.85)*(.80+.36*a)
        T.put('feather',sheet(150,9,f,up=(0,0,1),both=True),tint=paint)
tabs(); quill(); finish('book')

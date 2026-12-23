# dye(material, '#rrggbb'): the tint that turns a material into a color. Read by the make_ scripts with exec, after hero or sdf.
import re
def lin(h): h=h.lstrip('#'); return np.array([(lambda x:x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4)(int(h[i:i+2],16)/255) for i in(0,2,4)])
ALB={}
def alb(m):
    if m not in ALB: t=open(os.path.join(D,'..','..','materials',m+'.tres'),encoding='utf8').read(); c=re.search(r'albedo = Color\(([^)]*)\)',t); v=[float(x) for x in c[1].split(',')[:3]]; ALB[m]=np.array([x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in v])
    return ALB[m]
def dye(m,h,k=1.): return np.minimum(lin(h)/np.maximum(alb(m),.01),1.95)*k

# Copies the grips that gripmesh.py printed (gm_*.txt) into the table FIT of arms29.py: takefit.py gm_wand_2.txt ...
import re,sys
p='arms29.py'; s=open(p,encoding='utf8').read()
for f in sys.argv[1:]:
    l=[q for q in open(f) if q.startswith(" '")][0].rstrip(); n=re.match(r" '(\w+)'",l)[1]; s,k=re.subn(r"(?m)^ '%s':dict\(at=.*$"%n,lambda m:l,s); assert k==1,n
open(p,'w',encoding='utf8').write(s)

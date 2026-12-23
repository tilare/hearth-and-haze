import json,sys,os,numpy as np
D=os.path.dirname(os.path.abspath(__file__))
for n in sys.argv[1:]:
    print('==',n)
    for m in json.load(open(D+'/in/'+n+'.json')):
        t=np.array(m['t']); B=t[:9].reshape(3,3); v=np.concatenate([np.array(q['v']).reshape(-1,3) for q in m['surfaces']])@B+t[9:]
        print('%-34s %-8s %-22s c %s  s %s'%(m['path'],m['kind'][:7],','.join(q['mat'][0] if q['mat'] else '-' for q in m['surfaces'])[:60],np.round((v.min(0)+v.max(0))/2,3),np.round(np.ptp(v,0),3)))

# Finds tempo and first beat of every record: "D:/Blender 5.3/blender.exe" -b --python dev/tempo67.py
import aud,glob,os,numpy as np
here=os.path.dirname(os.path.abspath(__file__))
for f in sorted(glob.glob(here+'/../assets/audio/music/*.*')):
    if f.endswith('.import'): continue
    s=aud.Sound(f); rate=s.specs[0]; d=s.data(); x=d.mean(axis=1); hop=int(rate/100); fps=rate/hop; n=1024; w=np.hanning(n)
    k=(len(x)-n)//hop; S=np.array([np.log1p(200*np.abs(np.fft.rfft(x[i*hop:i*hop+n]*w))) for i in range(k)]); o=np.maximum(np.diff(S,axis=0),0).sum(1); o=o-np.convolve(o,np.ones(100)/100,'same'); o=np.maximum(o,0); o/=o.std()+1e-9
    best=[]
    t=np.arange(len(o))/fps
    for bpm in np.arange(60,180,.05):
        # how strongly the onsets agree with one steady beat over the whole piece
        z=(o*np.exp(-2j*np.pi*bpm/60*t)).sum()/o.sum(); best.append((abs(z),bpm,(np.angle(z)/(-2*np.pi))%1*60/bpm))
    best.sort(reverse=True); shown=[]
    for b in best:
        if all(abs(b[1]-c[1])>1.5 for c in shown): shown.append(b)
        if len(shown)==5: break
    print('TEMPO',os.path.basename(f),'%.2fs'%(len(x)/rate),' '.join('%.3f@%.2f+%.2f'%b for b in shown))

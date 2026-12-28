# hear77.py: measures the DJ's pieces against each other, since nobody here can listen: blender --background --python hear77.py
# Shares of the loudness in six bands (dB below the whole), crest, and loudness of every fourth bar.
import aud,numpy as np,glob,os,re
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'); E=[(20,60),(60,150),(150,500),(500,2000),(2000,6000),(6000,16000)]
for p in sorted(glob.glob(os.path.join(D,'assets','audio','club','[01]*.ogg'))):
    n=os.path.basename(p)[:-4]; x=aud.Sound.file(p).data(); t=open(os.path.join(D,'props','club','tracks',n+'.tres')).read(); bpm=float(re.search(r'bpm = ([\d.]+)',t)[1]); bar=int(240/bpm*44100)
    m=x.mean(1); r=lambda v:20*np.log10(np.sqrt((v**2).mean())+1e-6); X=np.abs(np.fft.rfft(m))**2; f=np.fft.rfftfreq(len(m),1/44100); al=X.sum()
    print('%-30s rms %5.1f crest %4.1f side %5.1f |'%(n,r(x),-r(x)+20*np.log10(np.abs(x).max()),r((x[:,0]-x[:,1])/2)-r(m)),' '.join('%5.1f'%(10*np.log10(X[(f>=a)&(f<b)].sum()/al)) for a,b in E),'|',' '.join('%.0f'%r(x[i*bar:(i+4)*bar]) for i in range(0,len(x)//bar,4)))

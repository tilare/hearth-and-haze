# The ten pieces of the DJ of the Squeakeasy: blender --background --python club_music74.py [-- names]. Written with numpy,
# saved as ogg by Blender; also writes props/club/tracks/. Afterwards import, and listen: only ears can judge it.
import numpy as np,aud,os,sys
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'); SR=44100; rng=np.random.default_rng(74); TAU=2*np.pi
OUT=os.path.join(D,'assets','audio','club'); os.makedirs(OUT,exist_ok=True); os.makedirs(os.path.join(D,'props','club','tracks'),exist_ok=True)
hz=lambda n:440*2**((n-69)/12)
def tt(s): return np.arange(int(s*SR))/SR
def saw(f,s,phase=None,det=0):
    f=np.broadcast_to(np.asarray(f,float)*2**(det/1200),(int(s*SR),)); dt=f/SR; p=(np.cumsum(dt)+(rng.random() if phase is None else phase))%1; y=2*p-1
    a=p<dt; u=p[a]/dt[a]; y[a]-=u+u-u*u-1; b=p>1-dt; u=(p[b]-1)/dt[b]; y[b]-=u*u+u+u+1; return y
def square(f,s,w=.5): a=rng.random(); return saw(f,s,a)-saw(f,s,(a+w)%1)
def sine(f,s,ph=0): return np.sin(TAU*np.cumsum(np.broadcast_to(np.asarray(f,float),(int(s*SR),)))/SR+ph)
def env(s,a=.003,d=.2,sus=0.,r=.02,hold=None):
    t=tt(s); e=np.minimum(t/a,1)*(sus+(1-sus)*np.exp(-np.maximum(t-a,0)/d)); return e*np.clip((s-t)/r,0,1)
def band(x,lo=0,hi=1e9,slope=2):
    n=len(x); X=np.fft.rfft(x,axis=0); f=np.fft.rfftfreq(n,1/SR)+1e-3; H=1/np.sqrt(1+(f/hi)**(2*slope))/np.sqrt(1+(lo/f)**(2*slope)) if lo>0 else 1/np.sqrt(1+(f/hi)**(2*slope)); return np.fft.irfft(X*(H if X.ndim==1 else H[:,None]),n,axis=0)
def moving(x,fc,q=.8,poles=2,N=1024):
    """a low-pass whose cutoff moves: fc per sample"""
    h=N//4; w=np.hanning(N+1)[:-1]; y=np.concatenate([np.zeros(N),x,np.zeros(N)]); m=(len(y)-N)//h+1; idx=np.arange(N)[None]+h*np.arange(m)[:,None]; F=np.fft.rfft(y[idx]*w,axis=1); c=np.interp(idx[:,N//2]-N,np.arange(len(x)),fc)[:,None]
    f=np.fft.rfftfreq(N,1/SR)[None]/c; H=1/(1-f*f+1j*f/q); 
    if poles==4: H=H/(1-f*f+1j*f/.6)
    g=np.fft.irfft(F*H,axis=1)*w; o=np.zeros(len(y)+N); np.add.at(o,idx,g); return o[N:N+len(x)]/1.5
def reverb(x,s=1.8,lo=250,hi=6000,pre=.015):
    n=int(s*SR); t=np.arange(n)/SR; ir=rng.standard_normal((n,2))*np.exp(-t*6.9/s)[:,None]; ir=band(ir,lo,hi); ir[:int(pre*SR)]=0; ir/=np.sqrt((ir**2).sum(0)); x=x if x.ndim==2 else np.stack([x,x],1); L=len(x)+n; return np.fft.irfft(np.fft.rfft(x,L,axis=0)*np.fft.rfft(ir,L,axis=0),L,axis=0)[:len(x)]
def echo(x,s,fb=.45,n=6,hi=3500):
    o=np.zeros_like(x); y=x
    for i in range(1,n): 
        k=int(i*s*SR); 
        if k>=len(x): break
        y=band(y,200,hi,1)*fb; o[k:]+=y[:len(x)-k][:, ::(-1 if i%2 else 1)]
    return o
STYLES={'01': 'Warehouse, but small', '02': 'Acid. Lemon, mostly', '03': 'Slow and heavy, like cheese', '04': 'Fast and silly', '05': 'Dub', '06': 'Disco', '07': 'Electro swing', '08': 'Garage. No cars', '09': 'Trance', '10': 'Drum and bass'}   # for the DJ's screen
class Song:
    def __init__(s,name,title,bpm,bars): s.name=name; s.title=title; s.bpm=bpm; s.bars=bars; s.b=60/bpm; s.n=int(bars*4*s.b*SR); s.bus={}; s.kicks=[]; s.energy=np.zeros(bars); s.kick=np.zeros(bars); s.swing=0
    def at(s,bar,step): return (bar*4+step/4+(s.swing/4 if step%2==1 else 0))*s.b
    def put(s,bus,x,t,g=1.,pan=0.):
        B=s.bus.setdefault(bus,np.zeros((s.n,2))); i=int(t*SR); x=x if x.ndim==2 else np.stack([x*np.sqrt((1-pan)/2)*1.414,x*np.sqrt((1+pan)/2)*1.414],1); m=min(len(x),s.n-i)
        if m>0 and i>=0: B[i:i+m]+=x[:m]*g
    def let_go(s):
        # the last seconds lie over the next piece (MIX_SECONDS in club_beat.gd), whose beat is another one: no drums then
        i=s.n-int(6.0*SR); g=np.clip(1-(np.arange(s.n)-i)/(.05*SR),0,1)[:,None]
        for k in('kick','drums','sub'):
            if k in s.bus: s.bus[k]*=g
        s.kicks=[k for k in s.kicks if k<i/SR]
    def duck(s,depth=.8,rel=.16):
        g=np.ones(s.n); L=int(s.b*SR); t=np.arange(L)/SR; c=1-depth*np.exp(-t/rel)*np.minimum(1,1.0)
        for k in s.kicks: i=int(k*SR); m=min(L,s.n-i); g[i:i+m]=np.minimum(g[i:i+m],c[:m])
        g=np.convolve(g,np.ones(180)/180,'same'); return g[:,None]
    def save(s,mix,colors):
        mix=mix-mix.mean(0); mix=band(mix,28,17500,2); mix/=np.sqrt((mix**2).mean())+1e-9; mix=np.tanh(mix*.30)/.30; e=np.minimum(1,np.arange(s.n)/(.02*SR))[:,None]*np.minimum(1,np.arange(s.n)[::-1]/(.8*SR))[:,None]; mix=mix*e; mix*=.89/np.abs(mix).max(); rms=20*np.log10(np.sqrt((mix**2).mean()))
        p=os.path.join(OUT,s.name+'.ogg'); aud.Sound.buffer(mix.astype(np.float32),SR).write(p,SR,aud.CHANNELS_STEREO,aud.FORMAT_S16,aud.CONTAINER_OGG,aud.CODEC_VORBIS,192000)
        c=', '.join('%.3f, %.3f, %.3f, 1'%tuple(int(h[i:i+2],16)/255 for i in(0,2,4)) for h in colors); arr=lambda a:', '.join('%g'%round(float(q),3) for q in a)
        open(os.path.join(D,'props','club','tracks',s.name+'.tres'),'w',newline='\n').write(f'[gd_resource type="Resource" script_class="ClubTrack" format=3]\n\n[ext_resource type="Script" path="res://props/club/club_track.gd" id="1"]\n[ext_resource type="AudioStream" path="res://assets/audio/club/{s.name}.ogg" id="2"]\n\n[resource]\nscript = ExtResource("1")\ntitle = "{s.title}"\nstyle = "{STYLES[s.name[:2]]}"\nstream = ExtResource("2")\nbpm = {s.bpm:.1f}\nenergy = PackedFloat32Array({arr(s.energy)})\nkick = PackedFloat32Array({arr(s.kick)})\ncolors = PackedColorArray({c})\n'); print('SONG',s.name,round(s.n/SR,1),'s  rms',round(rms,1),'dB',os.path.getsize(p)//1024,'KB')
# ---- drums
def kick(f0=48,f1=190,d=.30,click=.5,drive=1.6): t=tt(.42); f=f0+(f1-f0)*np.exp(-t/.022)+260*np.exp(-t/.004); y=np.sin(TAU*np.cumsum(f)/SR)*np.exp(-t/d)*np.clip((.42-t)/.05,0,1); y+=click*band(rng.standard_normal(len(t)),1800,7000)*np.exp(-t/.004); return np.tanh(y*drive)/np.tanh(drive)
def clap(tone=1500,d=.09): t=tt(.35); n=band(rng.standard_normal((len(t),2)),tone*.6,tone*4.5); e=sum(np.where(t>=q,np.exp(-(t-q)/.006),0) for q in(0,.011,.021))*.8+np.where(t>=.030,np.exp(-(t-.030)/d),0); return n*e[:,None]*1.6
def hat(d=.03,lo=7500): t=tt(max(d*7,.05)); m=sum(np.sign(np.sin(TAU*f*t+rng.random()*6)) for f in(3170,4210,5330,6480,7990,9110))/6; return band(m*.6+rng.standard_normal(len(t))*.7,lo,16000)*np.exp(-t/d)*np.clip((t[-1]-t)/.01,0,1)
def shaker(): t=tt(.09); return band(rng.standard_normal(len(t)),5200,12000)*np.sin(np.pi*np.minimum(t/.075,1))**2*.8
def rim(f=1700): t=tt(.06); return (np.sin(TAU*f*t)+.6*np.sin(TAU*f*1.47*t))*np.exp(-t/.010)
def tom(f): t=tt(.35); return np.sin(TAU*np.cumsum(f*(1+.8*np.exp(-t/.03)))/SR)*np.exp(-t/.11)
def crash(d=1.4): t=tt(d*2.5); return band(rng.standard_normal((len(t),2)),3500,13000)*np.exp(-t/d*2)[:,None]*np.minimum(t/.002,1)[:,None]
def riser(s): t=tt(s); n=rng.standard_normal(len(t)); y=moving(n,300*(30**(t/s)),2.5); return y*(t/s)**2*np.clip((s-t)/.01,0,1)
def fall(s=2.): t=tt(s); y=moving(rng.standard_normal(len(t)),200+7000*np.exp(-t/.35),.9); return y*np.exp(-t/(s*.35))*np.clip((s-t)/.1,0,1)
def squeak(n,s=.12,bend=5,wob=0): t=tt(s); f=hz(n)*2**((bend*np.sin(np.pi*np.minimum(t/s,1))**.7)/12+wob*np.sin(TAU*28*t)/12); y=np.sin(TAU*np.cumsum(f)/SR+.9*np.sin(TAU*np.cumsum(f*2)/SR)); return y*np.minimum(t/.008,1)*np.clip((s-t)/.03,0,1)
def supersaw(ns,s,voices=5,spread=14):
    o=np.zeros((int(s*SR),2))
    for n in ns:
        for v in range(voices): d=(v/(voices-1)-.5)*2; y=saw(hz(n),s,None,d*spread); p=d*.8; o[:,0]+=y*np.sqrt((1-p)/2); o[:,1]+=y*np.sqrt((1+p)/2)
    return o/np.sqrt(len(ns)*voices)
def organ(n,s): f=hz(n); return sum(g*sine(f*k,s,rng.random()*6) for k,g in((1,1),(2,.55),(3,.28),(4,.16),(6,.06)))/2
def epiano(n,s,vel=1.): t=tt(s); f=hz(n); m=np.sin(TAU*f*14*t)*np.exp(-t/.05)*.35*vel; return (np.sin(TAU*f*t+1.1*vel*np.exp(-t/.5)*np.sin(TAU*f*t)+m)*np.exp(-t/1.1)+.25*np.sin(TAU*2*f*t)*np.exp(-t/.4))*np.minimum(t/.002,1)*np.clip((s-t)/.06,0,1)
def drums(S,bar,pat,x,g,bus='drums',pan=0,vary=.12):
    for i,c in enumerate(pat):
        if c in'xo': S.put(bus,x() if callable(x) else x,S.at(bar,i),g*(1 if c=='x' else .5)*(1+vary*(rng.random()-.5)),pan)
def kicks(S,bar,pat,k,g=1.):
    for i,c in enumerate(pat):
        if c=='x': t=S.at(bar,i); S.put('kick',k,t,g); S.kicks.append(t)
def level(S,a,b,e,k): S.energy[a:b]=np.linspace(e[0],e[1],b-a) if isinstance(e,tuple) else e; S.kick[a:b]=k

def cellar():
    """Warm house: electric piano, a round bass, everything a little late."""
    S=Song('01_cellar_door','Cellar Door, Slightly Ajar',122,48); S.swing=.13; K=kick(47,170,.28,.35,1.4); CH=[hat(.022) for _ in range(6)]; OH=hat(.11,6500); CL=clap(1300,.10)
    prog=[(53,(60,64,67,72)),(52,(59,62,67,71)),(50,(60,65,69,76)),(55,(59,65,69,74))]
    stab=[(0,1.6),(3,.8),(6,1.4),(10,.8),(13,1.)]; stab2=[(2,.8),(5,1.2),(8,.7),(11,1.6),(14,.6)]
    for b in range(48):
        full=8<=b<22 or 26<=b<44; brk=22<=b<26; root,ch=prog[(b//1)%4]; on=b<22 or b>=26
        if on: kicks(S,b,'x...x...x...x...',K)
        if b>=2 and not brk: drums(S,b,'..x...x...x...x.',OH,.20,pan=.12)
        if b>=4 and not brk: drums(S,b,'x.oxo.xox.oxo.xo',lambda:CH[rng.integers(6)],.13,pan=-.2)
        if (b>=4 and not brk and b<46): drums(S,b,'....x.......x...',CL,.34); 
        if b>=8 and not brk: drums(S,b,'...o..x....o.x..',rim(1500),.13,pan=.35)
        if b%8==7 and on: drums(S,b,'............o.xx',CL,.20)
        if full or b>=44:
            for st,ln,iv in((0,.9,0),(3,.5,12),(6,.9,0),(8,.4,7),(10,.9,0),(14,.6,-2 if b%2 else 3)): s=ln*S.b*.55; n=root-12+iv-(12 if root+iv-12>50 else 0); y=(sine(hz(n),s)+.35*band(square(hz(n),s,.4),0,420))*env(s,.005,.5,.6,.03); S.put('bass',np.tanh(y*1.3),S.at(b,st),.60)
        if 4<=b<46:
            for st,ln in(stab if b%2==0 else stab2):
                s=ln*S.b*.6+.15
                for j,n in enumerate(ch): S.put('keys',epiano(n,s,.8+.3*rng.random()),S.at(b,st)+j*.004,.17,(j-1.5)*.22)
        if brk or 14<=b<22 or 34<=b<44:
            if b%2==0: y=supersaw([c-12*(c>71) for c in ch],8*S.b,5,10); y=np.stack([moving(y[:,k],np.full(len(y),700+900*((b-22)/4 if brk else .5)),.7) for k in(0,1)],1); S.put('pad',y*env(8*S.b,.5,9,.9,.7)[:,None],S.at(b,0),.22)
        if 30<=b<44 or 22<=b<26:      # a small tune, played with one finger
            tune={0:[(0,79),(3,76),(6,74),(12,76)],1:[(2,74),(6,71),(10,74)],2:[(0,76),(3,74),(6,72),(10,69),(14,72)],3:[(4,74),(8,71),(12,69)]}[b%4]
            for st,n in tune: S.put('lead',epiano(n,.7,1.3)*.8+organ(n,.7)*env(.7,.004,.18)*.5,S.at(b,st),.20,.1)
        if b in(8,26,34): S.put('fx',crash(),S.at(b,0),.16)
        if b in(24,): S.put('fx',riser(8*S.b),S.at(b,0),.20)
        if b in(22,44): S.put('fx',fall(3.),S.at(b,0),.22)
    S.let_go(); B=S.bus; d=S.duck(.62,.13); wet=reverb(B['keys']*.5+B['lead']*.6+B['pad']*.4+B['drums']*.10,2.0); 
    level(S,0,4,(.2,.4),.8); level(S,4,8,.5,.9); level(S,8,14,.62,1); level(S,14,22,.72,1); level(S,22,26,(.25,.5),0); level(S,26,34,.85,1); level(S,34,44,.92,1); level(S,44,48,(.6,.25),.9)
    S.save(B['kick']*.95+B['drums']+d*(B['bass']*.9+B['keys']+B['pad']+B['lead']+echo(B['lead'],.75*S.b,.42)*.7+echo(B['keys'],.75*S.b,.3,4)*.35)+wet*.55*d+B['fx']+reverb(B['fx'],2.5)*.4,('ff8a3c','c0489a','ffc24a','5a6cff','ff5a5a','3ab8a8'))
def acid():
    """Acid: one line, one filter, no mercy."""
    S=Song('02_acid','The Pipe Behind the Pipe',130,52); K=kick(50,210,.24,.6,2.2); OH=hat(.09,7000); CL=clap(1700,.07); CH=[hat(.018,8500) for _ in range(4)]
    line=[(33,1,0),(33,0,0),(45,1,1),(33,0,0),(36,0,1),(33,1,0),(None,0,0),(43,1,1),(33,0,0),(33,1,0),(48,0,1),(45,1,0),(None,0,0),(40,1,1),(33,0,0),(34,1,0)]; line2=[(33,1,0),(None,0,0),(45,1,0),(57,1,1),(33,0,0),(43,0,1),(45,1,0),(33,0,0),(48,1,1),(33,0,0),(None,0,0),(40,1,0),(33,0,1),(34,1,1),(45,0,0),(33,1,0)]
    n=S.n; f=np.full(n,hz(33)); amp=np.zeros(n); cut=np.full(n,200.); st=S.b/4
    base=np.interp(np.arange(52),[0,8,16,22,28,30,34,44,48,52],[220,300,620,1100,260,900,700,1700,900,260])
    for b in range(52):
        for i,(m,acc,sl) in enumerate(line if b%4!=3 else line2):
            if m is None: continue
            t0=S.at(b,i); a=int(t0*SR); L=int(st*SR*(1.02 if sl else .62)); z=min(a+L,n); t=np.arange(z-a)/SR; f[a:min(a+int(st*SR),n)]=hz(m); e=np.minimum(t/.003,1)*np.exp(-t/(.22 if not acc else .16))*(1.25 if acc else .8)
            if not sl: e*=np.clip((L/SR-t)/.012,0,1)
            amp[a:z]=np.maximum(amp[a:z],e); q=min(a+int(st*SR),n); t=np.arange(q-a)/SR; cut[a:q]=base[b]*(1+(4.2 if acc else 1.8)*np.exp(-t/(.10 if acc else .07)))
    f=np.exp(np.convolve(np.log(f),np.ones(1800)/1800,'same')); amp=np.convolve(amp,np.ones(90)/90,'same'); y=moving(saw(f,n/SR)[:n],np.clip(cut,120,9000),7.,4,512)*amp; y=np.tanh(y*2.1)*.6; vol=np.interp(np.arange(n)/SR/(4*S.b),[0,3.9,4,8,49,52],[0,0,.5,1,1,.3]); S.bus['acid']=np.stack([y*vol]*2,1)
    for b in range(52):
        brk=26<=b<34; 
        if not brk: kicks(S,b,'x...x...x...x...' if b%8!=7 else 'x...x...x...x.x.',K)
        elif b>=32: kicks(S,b,'x.x.x.x.x.x.x.x.' if b==32 else 'xxxxxxxxxxxxxxx.',K,.45); 
        if b>=2 and not brk: drums(S,b,'..x...x...x...x.',OH,.24,pan=.1)
        if b>=8 and not brk: drums(S,b,'....x.......x...',CL,.40)
        if b>=12 and not brk or b in(30,31,32,33): drums(S,b,'xoxoxoxoxoxoxoxo',lambda:CH[rng.integers(4)],.12,pan=-.25)
        if b>=16 and not brk: drums(S,b,'..o..x.o..o..x.o',tom(110),.20,pan=.3); 
        if not brk and b>=8:
            for i in range(16):
                if i%4: S.put('sub',np.tanh(sine(hz(33 if b%8<6 else 29),st*.8)*1.5)*env(st*.8,.004,.3,.7,.015),S.at(b,i),.30)
        if 16<=b<26 or 34<=b<48:
            for i in(3,11) if b%2 else(3,6,14): c=(57,60,64,67) if b%8<6 else(53,57,60,64); y=supersaw(c,.3,5,18); S.put('stab',np.stack([moving(y[:,k],1800*np.exp(-np.arange(len(y))/SR/.12)+300,1.5) for k in(0,1)],1)*env(.3,.003,.12)[:,None],S.at(b,i),.30)
        if brk and b%2==0: c=((57,64,69,72),(53,60,69,72),(55,62,71,74),(52,59,68,71))[(b-26)//2]; y=supersaw(c,8*S.b,7,12); S.put('pad',np.stack([moving(y[:,k],np.linspace(500,500+500*(b-24),len(y)),.8) for k in(0,1)],1)*env(8*S.b,.4,9,.9,.3)[:,None],S.at(b,0),.30)
        if b in(8,16,34,42): S.put('fx',crash(),S.at(b,0),.20)
    S.put('fx',riser(16*S.b),S.at(30,0),.30); S.put('fx',fall(4.),S.at(26,0),.25); S.put('fx',fall(3.),S.at(34,0),.22)
    S.let_go(); B=S.bus; d=S.duck(.7,.10); level(S,0,8,(.3,.55),1); level(S,8,16,.7,1); level(S,16,26,.82,1); level(S,26,34,(.25,.75),.0); S.kick[32:34]=.5; level(S,34,48,1.,1); level(S,48,52,(.6,.3),1)
    S.save(B['kick']+B['drums']+d*(B['acid']*.62+echo(B['acid'],.75*S.b,.32,4)*.20+B['sub']+B['stab']+echo(B['stab'],.75*S.b,.5)*.6+B['pad'])+reverb(B['stab']*.7+B['pad']*.6+B['drums']*.12+B['acid']*.12,1.7)*.55*d+B['fx']+reverb(B['fx'],2.5)*.4,('7dff4a','2a6cff','ffe23a','2ad0c0','a4ff3a','8a3aff'))
def grandmother():
    """Slow and heavy: half the speed, twice the weight."""
    S=Song('03_grandmother','Everybody\'s Grandmother',100,40); S.swing=.18; K=kick(43,150,.42,.4,1.9); CL=clap(1100,.16); SN=clap(700,.08); OH=hat(.16,6000); CH=[hat(.020,8000) for _ in range(4)]
    prog=[33,33,29,31]; chord=[(57,60,64,71),(57,60,64,67),(53,57,64,72),(55,59,62,69)]
    for b in range(40):
        brk=18<=b<22; r=prog[b%4]; ch=chord[b%4]; on=not brk
        if on: kicks(S,b,('x.....x...x.....','x..x......x...x.')[b%2],K,1.05); 
        if b>=2 and on: drums(S,b,'....x.......x...',CL,.46); drums(S,b,'....x.......x...',SN,.22)
        if b>=4: drums(S,b,'x.xoxxxoxoxxxoxx' if b%4!=3 else 'x.xoxxxoxxxxxxxx',lambda:CH[rng.integers(4)],.13 if on else .06,pan=.2); drums(S,b,'o.x.o.x.o.x.o.x.',shaker,.15,pan=-.3)
        if b>=8 and on: drums(S,b,'......x.........',OH,.16)
        if b>=4 and on:
            for i,ln,iv in(((0,3,0),(3,2,0),(6,3,12),(10,2,0),(13,2,3)) if b%2==0 else((0,4,0),(6,2,0),(8,1.5,7),(10,3,0),(14,1.5,-2))):
                s=ln*S.b/4*.95; m=r+iv; t=tt(s); fr=hz(m)*(1-.06*np.exp(-t/.02)); w=2.1+1.2*np.sin(TAU*(b%4)/4); lfo=260+(700 if b>=12 else 250)*(.5-.5*np.cos(TAU*w*t/S.b)); y=moving(saw(fr,s)+.8*square(fr,s,.45),lfo,2.6,2)*.55+sine(fr if m>=36 else fr,s)*.95; S.put('bass',np.tanh(y*1.4)*env(s,.006,1.2,.8,.03),S.at(b,i),.62)
        if b>=8:
            for i in((2,10) if on else(0,)):
                s=.42 if on else 4*S.b; y=supersaw([c-(0 if on else 0) for c in ch],s,5,12); c_=(1500*np.exp(-np.arange(len(y))/SR/.16)+350) if on else np.linspace(500,1800,len(y)); S.put('horns',np.stack([moving(y[:,k],c_,1.1) for k in(0,1)],1)*(env(s,.012,.25,.3,.05) if on else env(s,.3,9,.9,.3))[:,None],S.at(b,i),.34 if on else .24)
        if 12<=b<18 or 22<=b<38 or brk:     # somebody whistles
            for i,m,l in{0:[(0,76,3),(4,79,2),(7,76,1),(10,74,4)],1:[(2,72,2),(6,74,2),(10,71,4)],2:[(0,72,3),(4,76,2),(8,81,5)],3:[(2,79,2),(6,76,2),(10,74,3)]}[b%4]: s=l*S.b/4+.1; t=tt(s); S.put('lead',sine(hz(m)*(1+.006*np.sin(TAU*5.5*t)*np.minimum(t/.2,1)),s)*env(s,.03,2,.8,.09)+.03*band(rng.standard_normal(int(s*SR)),1500,5000)*env(s,.02,.1),S.at(b,i),.16,-.1)
        if b in(4,12,22,30): S.put('fx',crash(1.8),S.at(b,0),.18)
        if b%8==7 and on:
            for i,q in enumerate((150,130,105,85)): S.put('drums',tom(q),S.at(b,12+i),.30,.4-.25*i)
    S.put('fx',riser(8*S.b),S.at(20,0),.26); S.put('fx',fall(4.),S.at(18,0),.24); S.put('fx',fall(4.),S.at(22,0),.20)
    S.let_go(); B=S.bus; d=S.duck(.6,.17); level(S,0,4,(.3,.45),1); level(S,4,12,.6,1); level(S,12,18,.75,1); level(S,18,22,(.25,.6),0); level(S,22,30,.9,1); level(S,30,38,.95,1); level(S,38,40,(.5,.3),1)
    S.save(B['kick']*1.05+B['drums']+d*(B['bass']+B['horns']+echo(B['horns'],.75*S.b,.45)*.45+B['lead']+echo(B['lead'],.5*S.b,.4)*.5)+reverb(B['horns']*.5+B['lead']*.8+B['drums']*.16,2.4)*.55*d+B['fx']+reverb(B['fx'],2.8)*.4,('ff3a5a','6a3aff','ff9a3a','3a7aff','e04ac0','3ac0ff'))
def feet():
    """Fast and silly. Some of the singers are employees."""
    S=Song('04_small_feet','Small Feet, Fast Floor',138,56); K=kick(52,220,.20,.6,2.3); CL=clap(1800,.07); OH=hat(.08,7200); CH=[hat(.016,8500) for _ in range(4)]
    prog=[(36,(60,64,67)),(43,(59,62,67)),(45,(60,64,69)),(41,(60,65,69))]; hook=[(0,84),(2,84),(3,88),(6,86),(8,84),(10,81),(11,84),(14,79)]; hook2=[(0,83),(2,83),(3,86),(6,88),(8,91),(11,88),(14,86)]
    for b in range(56):
        brk=24<=b<34; r,ch=prog[(b//2)%4]
        if not brk: kicks(S,b,'x...x...x...x...',K)
        elif b==32: kicks(S,b,'x...x...x.x.x.x.',K,.5)
        elif b==33: kicks(S,b,'xxxxxxxxxxxx....',K,.45)
        if b>=2 and not brk: drums(S,b,'..x...x...x...x.',OH,.24)
        if b>=4 and not brk: drums(S,b,'....x.......x...',CL,.38)
        if b>=8 and not brk: drums(S,b,'xooxooxoxooxooxo',lambda:CH[rng.integers(4)],.12,pan=.25)
        if b>=4 and not brk:
            for i in(2,3,6,7,10,11,14,15): m=r+(12 if i%4==3 else 0); s=S.b/4*.8; y=moving(saw(hz(m),s)+saw(hz(m),s,None,9),900*np.exp(-tt(s)/.06)+250,1.6)*.5+sine(hz(m),s)*.7; S.put('bass',np.tanh(y*1.5)*env(s,.003,.2,.5,.012),S.at(b,i),.52)
        if 12<=b<24 or 34<=b<52 or 28<=b<34:
            for i in(0,3,6,10,12) if not brk else(0,6,12): y=supersaw([c+(12 if j==0 else 0) for j,c in enumerate(ch)],.34,7,20); S.put('chords',np.stack([moving(y[:,k],(2600 if not brk else 700+350*(b-28))*np.exp(-np.arange(len(y))/SR/.2)+400,.9) for k in(0,1)],1)*env(.34,.004,.18,.1)[:,None],S.at(b,i),.33)
        if 8<=b<24 or 26<=b<52:
            for i,m in(hook if b%4<2 else hook2) if b%4!=3 else hook2[:4]+[(8,96),(9,95),(10,96),(11,95),(12,98)]: S.put('mice',squeak(m-(0 if b>=16 else 0),.13 if i!=8 else .20,3,(.5 if i==8 else 0)),S.at(b,i),.20,.35*np.sin(i*2.1+b))
        if b>=16 and not brk and b%4==3: S.put('mice',squeak(72,.28,-9),S.at(b,14),.16,-.4)
        if brk and b%2==0: c=[q+12 for q in ch]+[ch[0]]; y=supersaw(c,8*S.b,7,14); S.put('pad',np.stack([moving(y[:,k],np.linspace(450+250*(b-24),650+250*(b-22),len(y)),.8) for k in(0,1)],1)*env(8*S.b,.3,9,.9,.3)[:,None],S.at(b,0),.26)
        if b in(4,12,34,44): S.put('fx',crash(),S.at(b,0),.20)
    S.put('fx',riser(16*S.b),S.at(29,3.99),.28); S.put('fx',fall(4.),S.at(24,0),.24); S.put('fx',fall(3.),S.at(34,0),.22)
    S.let_go(); B=S.bus; d=S.duck(.72,.10); level(S,0,4,(.35,.5),1); level(S,4,12,.66,1); level(S,12,24,.82,1); level(S,24,34,(.25,.7),0); S.kick[32:34]=.5; level(S,34,52,1.,1); level(S,52,56,(.6,.3),1)
    S.save(B['kick']+B['drums']+d*(B['bass']+B['chords']+B['pad'])+B['mice']*(.5+.5*d)+echo(B['mice'],.75*S.b,.4)*.45+echo(B['chords'],.75*S.b,.35,4)*.4*d+reverb(B['mice']*.6+B['chords']*.4+B['pad']*.5+B['drums']*.1,1.8)*.55*d+B['fx']+reverb(B['fx'],2.5)*.4,('ff4fa0','ffd83a','3affd0','ff6a3a','6a8aff','ff4ad8'))
# ---- instruments of the second set (05 to 10)
def bus_level(S,a,b):
    i,j=int(S.at(a,0)*SR),int(S.at(b,0)*SR); return '  '.join('%s %.0f'%(k,20*np.log10(np.sqrt((v[i:j]**2).mean())+1e-6)) for k,v in S.bus.items())
def sweep(x,fc,q=.8): return np.stack([moving(x[:,k],fc,q) for k in(0,1)],1)
def curve(S,bars,values): return np.interp(np.arange(S.n)/SR/(4*S.b),bars,values)
def snare(f=190,d=.10,tone=.7): t=tt(.32); n=band(rng.standard_normal((len(t),2)),1300,9500); y=np.sin(TAU*np.cumsum(f*(1+.6*np.exp(-t/.012)))/SR)*np.exp(-t/.07); return (n*np.exp(-t/d)[:,None]*.9+tone*y[:,None])*np.clip((.32-t)/.05,0,1)[:,None]
def conga(f=210): t=tt(.3); return (np.sin(TAU*np.cumsum(f*(1+.25*np.exp(-t/.015)))/SR)*np.exp(-t/.09)+.25*band(rng.standard_normal(len(t)),900,4000)*np.exp(-t/.008))
def string(n,s,damp=2.2,bright=14,pick=.18):
    """plucked: every harmonic dies in its own time"""
    t=tt(s); f=hz(n); y=np.zeros(len(t))
    for k in range(1,bright+1):
        if f*k<15000: y+=np.sin(np.pi*k*pick)/k*np.sin(TAU*f*k*(1+.00012*k*k)*t+rng.random())*np.exp(-t*damp*(1+.35*k))
    return y*np.minimum(t/.0015,1)*np.clip((s-t)/.02,0,1)*1.6
def upright(n,s): t=tt(s); return np.tanh((string(n,s,2.4,7,.3)*.8+sine(hz(n),s)*np.exp(-t/.45)*.8+.12*band(rng.standard_normal(len(t)),500,2500)*np.exp(-t/.006))*1.2)*np.clip((s-t)/.03,0,1)
def piano(n,s,vel=1.):
    t=tt(s); f=hz(n); y=sum(np.sin(TAU*f*k*np.sqrt(1+.0004*k*k)*t*(1+q)+rng.random()*6)*np.exp(-t*(1.2+.9*k)*(f/260)**.4)/k**(1.15 if vel>1 else 1.45) for k in range(1,11) if f*k<14000 for q in(-.0006,.0006))
    return y*np.minimum(t/.002,1)*np.clip((s-t)/.05,0,1)*.42
def horn(n,s,vel=1.,mute=False):
    t=tt(s); vib=1+.005*np.sin(TAU*5.6*t)*np.clip((t-.18)/.2,0,1); f=hz(n)*vib*(1-.035*np.exp(-t/.018)); y=saw(f,s)[:len(t)]
    if mute: y=band(y,850,3200,1)*1.7
    else: y=moving(y,500+3300*vel*np.minimum(t/.05,1)*np.exp(-t/.5)+300,.9)
    return y*env(s,.018,.35,.72,.05)
def reed(n,s): t=tt(s); f=hz(n)*(1+.004*np.sin(TAU*5*t)*np.clip((t-.15)/.2,0,1)); return sum(g*sine(f*k,s) for k,g in((1,1),(2,.06),(3,.42),(4,.05),(5,.22),(7,.12)))*env(s,.02,1,.85,.04)*.6
def voice(n,s,vowels,glide=0.,small=1.35):
    """a singer with a small head: vowels are pairs of formants it moves through"""
    t=tt(s); f=hz(n)*2**(glide*np.exp(-t/.05)/12)*(1+.007*np.sin(TAU*5.8*t)*np.clip((t-.2)/.2,0,1)); x=saw(f,s)+.5*saw(f,s,None,8)+.10*rng.standard_normal(len(t)); X=np.fft.rfft(x); q=np.fft.rfftfreq(len(x),1/SR); o=np.zeros(len(t)); m=len(vowels)
    for i,v in enumerate(vowels):
        H=sum(g*np.exp(-((q-c*small)/w)**2) for c,g,w in v); w=np.clip(1-np.abs(np.clip(t/s*1.6,0,1)*(m-1)-i),0,1) if m>1 else 1; o+=np.fft.irfft(X*H,len(x))*w
    return o*env(s,.02,2,.8,.06)*.8
AH=((800,1,170),(1250,.7,190),(2700,.25,350)); OO=((340,1,120),(850,.35,150),(2300,.06,300)); EE=((320,1,110),(2250,.55,280),(3000,.4,350)); EH=((560,1,150),(1800,.6,240),(2550,.3,320))
def crackle(S,g=.05):
    x=np.zeros((S.n,2)); k=rng.integers(0,S.n,int(S.n/SR*9)); x[k]=rng.standard_normal((len(k),2))*rng.random((len(k),1))**3; S.bus['dust']=(band(x,900,7000)*9+band(rng.standard_normal((S.n,2)),500,5000)*.035)*g

def smoke():
    """Dub: one chord, a great deal of echo, and nobody in a hurry."""
    S=Song('05_smoke_in_the_walls','Smoke in the Walls',118,48); S.swing=.08; K=kick(45,150,.32,.22,1.3); CH=[hat(.02,8200) for _ in range(5)]; OH=hat(.09,7200); CL=clap(1000,.13); crackle(S,.55)
    ch=[(62,65,69,72,76),(58,62,65,69,72)]; root=[38,34]
    for b in range(48):
        brk=22<=b<28; q=(b//4)%2; c=ch[q]; r=root[q]; on=not brk
        if on: kicks(S,b,'x...x...x...x...',K)
        if b>=4 and on: drums(S,b,'..x...x...x...x.',OH,.13,pan=.15)
        if b>=8: drums(S,b,'xoxoxoxoxoxoxoxo',shaker,.10 if on else .06,pan=-.3)
        if b>=8 and on: drums(S,b,'....x.......x...',CL,.20); drums(S,b,'.......o..x.....' if b%2 else '...x......o..x..',rim(1250),.15,pan=.4)
        if b>=16 and on: drums(S,b,'..o....x..o..o..',conga(180),.16,pan=-.4); drums(S,b,'......x.......x.' if b%4==3 else '......x.........',conga(135),.16,pan=-.25)
        if b>=4 and on:
            for st,ln,iv in(((0,5,0),(6,2,0),(10,3,7),(14,2,12)) if b%2==0 else((0,5,0),(6,2,0),(9,2,12 if q else 10),(12,3,7))): s=ln*S.b/4; m=r+iv-(12 if r+iv>46 else 0); S.put('bass',np.tanh((sine(hz(m),s)+.22*sine(hz(m)*2,s)+.10*sine(hz(m)*3,s))*1.3)*env(s,.012,1.5,.8,.04),S.at(b,st),.62)
        for st,g in(((3,1.),(10,.7)) if b%4!=3 else((3,1.),(6,.6),(13,.8))):     # the chord, whose filter breathes over the whole piece
            if brk and st!=3: continue
            y=supersaw(c,.30,5,10); e=np.exp(-np.arange(len(y))/SR/.11); S.put('chord',sweep(y,350+(500+1500*(.5-.5*np.cos(TAU*b/24)))*e,1.6)*env(.30,.004,.16,.12,.06)[:,None],S.at(b,st),.50*g)
        if 16<=b<44 and b%4==0: y=supersaw([n+12 for n in c[:4]],16*S.b,5,16); S.put('pad',band(y,300,1500)*env(16*S.b,2.,99,.9,2.)[:,None],S.at(b,0),.13)
        if 22<=b<44:     # a melodica, from another room
            for i,m,l in{0:[(2,81,3),(6,79,1),(7,81,5)],1:[(4,84,2),(6,81,2),(8,79,4)],2:[(2,77,3),(6,76,1),(7,77,3),(12,74,4)],3:[(4,76,2),(8,74,6)]}[b%4]: s=l*S.b/4+.08; t=tt(s); S.put('lead',band(square(hz(m-12)*(1+.006*np.sin(TAU*4.8*t)),s,.3),250,2600,1)*env(s,.03,1,.8,.06),S.at(b,i),.19,.15)
        if b in(8,28): S.put('fx',crash(1.8),S.at(b,0),.13)
    S.put('fx',riser(8*S.b),S.at(26,0),.14); S.put('fx',fall(4.),S.at(22,0),.22)
    print('LEVELS',bus_level(S,30,42)); S.let_go(); B=S.bus; d=S.duck(.55,.15); far=echo(B['chord'],.75*S.b,.66,11,2600); bird=echo(B['lead'],.75*S.b,.55,8,2400)
    level(S,0,8,(.15,.4),.9); level(S,8,16,.5,1); level(S,16,22,.6,1); level(S,22,28,(.2,.45),0); level(S,28,36,.72,1); level(S,36,44,.8,1); level(S,44,48,(.5,.2),.9)
    S.save(B['kick']+B['drums']+B['dust']+d*(B['bass']+B['chord']+far*.85+B['pad']+B['lead']+bird*.7)+reverb(B['chord']*.5+far*.35+B['lead']*.6+B['drums']*.2,3.2,300,4500)*.6*d+B['fx']+reverb(B['fx'],3.)*.4,('3ac0a0','5a4ad8','ffb04a','2a7ab8','8ad04a','a04ad0'))
def cheese():
    """Disco: strings, horns, a guitar that never stops, and a filter that opens."""
    S=Song('06_the_cheese_stands_alone','The Cheese Stands Alone',117,48); S.swing=.06; K=kick(49,180,.24,.45,1.5); OH=hat(.10,6800); CH=[hat(.02,8000) for _ in range(5)]; SN=snare(200,.09); CL=clap(1400,.09)
    prog=[(38,(60,65,69,76)),(43,(59,65,69,76)),(40,(59,62,67,74)),(45,(61,67,70,76))]; fifth=(7,7,7,7); third=(3,4,3,4)
    air=[[(0,81,6),(6,79,2),(8,77,4),(12,76,4)],[(0,76,8),(8,74,4),(12,71,4)],[(0,74,6),(6,71,2),(8,79,8)],[(0,76,6),(6,73,2),(8,69,3),(12,73,1),(13,76,1),(14,79,1),(15,81,1)]]
    for b in range(48):
        brk=20<=b<28; r,c=prog[b%4]; on=not brk; last=b%8==7
        if on: kicks(S,b,'x...x...x...x...',K)
        elif b>=24: drums(S,b,'....x.......x...',CL,.28)
        if on and b>=2: drums(S,b,'..x...x...x...x.',OH,.22,pan=.15); drums(S,b,'xooxxooxxooxxoox',lambda:CH[rng.integers(5)],.11,pan=-.2)
        if on and b>=4: drums(S,b,'....x.......x...' if not last else '....x.......x.xx',SN,.34); drums(S,b,'....x.......x...',CL,.20)
        if b>=8: drums(S,b,'..o..xo...x..xo.',conga(230),.17,pan=-.45); drums(S,b,'x......x........',conga(165),.17,pan=-.3)
        if b>=4 and not 20<=b<24:     # octaves, and a run into the next chord
            nxt=prog[(b+1)%4][0]; line=[(0,0),(2,12),(4,0),(6,12),(7,12),(8,fifth[b%4]),(10,12),(12,third[b%4]),(14,nxt-r-1),(15,nxt-r+11)]
            for i,iv in line: s=S.b/4*(1.5 if i%4==0 else .85); m=r+iv; y=string(m,s,3.2,9,.12)*.9+sine(hz(m),s)*.75; S.put('bass',np.tanh(y*1.5)*env(s,.003,.6,.7,.02),S.at(b,i),.50)
        for i,ch in enumerate('x.xx.xx.x.xx.xxo'):     # the guitar
            if ch!='.' and b>=2:
                s=.10 if ch=='x' else .20
                for j,n in enumerate(c): S.put('guitar',band(string(n+(12 if n<64 else 0),s,7,12,.1),500,6000,1),S.at(b,i)+j*.0025,.13*(1.25 if i%4==2 else .85),.45)
        if b>=8 and b%1==0:
            for i in(0,6): s=S.b*1.1 if i else S.b*.7; [S.put('keys',epiano(n,s,1.1),S.at(b,i),.13,(j-1.5)*.25) for j,n in enumerate(c)]
        if 12<=b<46:
            for i,m,l in air[b%4]:
                s=l*S.b/4+.12; y=supersaw((m,m-12),s,7,16); y=band(y,350,7500,1)*env(s,.05 if l>1 else .015,3,.9,.10)[:,None]; S.put('strings',y,S.at(b,i),.27)
        if (28<=b<46 or 16<=b<20) and b%2:
            for i,m in((3,c[1]),(6,c[1]),(10,c[2]),(11,c[2])): [S.put('brass',horn(m+v,.24 if i!=6 else .42,1.2),S.at(b,i),.17,-.35+.25*k) for k,v in enumerate((0,12,c[3]-m))]
        if b in(4,12,28,36): S.put('fx',crash(),S.at(b,0),.18)
        if last and on: [S.put('drums',tom(f),S.at(b,12+i),.26,.3-.2*i) for i,f in enumerate((190,160,130,105))]
    S.put('fx',riser(12*S.b),S.at(25,0),.20); S.put('fx',fall(3.),S.at(20,0),.2); S.put('fx',fall(3.),S.at(28,0),.16)
    print('LEVELS',bus_level(S,30,42)); S.let_go(); B=S.bus; d=S.duck(.5,.11); fc=curve(S,[0,3.9,4,8,19.9,20,27.6,28,43,48],[500,2600,16000,16000,16000,320,6500,17000,17000,900])
    level(S,0,4,(.3,.5),1); level(S,4,12,.65,1); level(S,12,20,.8,1); level(S,20,28,(.25,.7),0); level(S,28,36,.95,1); level(S,36,44,1.,1); level(S,44,48,(.6,.3),1)
    band_=sweep(B['guitar']+B['keys']+B['strings']+B['brass']+echo(B['strings'],.75*S.b,.3,4)*.25+reverb(B['strings']*.6+B['brass']*.5+B['keys']*.3+B['guitar']*.2,1.6)*.5,fc,1.0)
    S.save(B['kick']+B['drums']+reverb(B['drums'],.7)*.10+d*(B['bass']+band_)+B['fx']+reverb(B['fx'],2.)*.4,('ffc83a','ff3a8a','ff8a2a','4a6aff','fff0a0','d03aff'))
def cheddar():
    """Electro swing: a band from a very old record, and a very new drum."""
    S=Song('07_swing_low_sweet_cheddar','Swing Low, Sweet Cheddar',124,48); S.swing=.32; K=kick(50,190,.25,.5,1.9); OH=hat(.07,7200); CH=[hat(.018,8200) for _ in range(5)]; SN=snare(215,.08); CL=clap(1500,.08); crackle(S,.8)
    Dm,Gm,Bb,A7=(38,(62,65,69,71)),(43,(62,64,67,70)),(34,(62,65,68,70)),(33,(61,64,67,69)); prog=[Dm,Dm,Gm,Dm,Bb,A7,Dm,A7]
    tune=[[(0,74,2),(3,77,1),(4,81,3),(7,80,1),(8,81,2),(10,77,2),(12,74,3)],[(2,76,1),(3,77,1),(4,74,2),(8,69,4)],[(0,74,2),(3,79,1),(4,82,3),(7,81,1),(8,79,2),(10,76,2),(12,74,3)],[(0,77,2),(3,76,1),(4,74,6)],[(0,74,1),(2,74,1),(3,77,1),(4,80,3),(8,77,2),(10,74,2),(12,70,3)],[(0,73,2),(3,76,1),(4,79,3),(7,77,1),(8,76,2),(10,73,2),(12,69,3)],[(0,74,3),(4,77,1),(6,81,1),(8,86,5)],[(4,85,1),(6,81,1),(8,79,1),(10,76,1),(12,73,2)]]
    for b in range(48):
        old=b<4 or 24<=b<32; r,c=prog[b%8]; on=not old
        if on: kicks(S,b,'x...x...x...x...',K)
        if on: drums(S,b,'....x.......x...' if b%8!=7 else '....x..x....x.xx',SN,.30); drums(S,b,'....x.......x...',CL,.24); drums(S,b,'..x...x...x...x.',OH,.20,pan=.1); 
        drums(S,b,'x..xx..xx..xx..x' if on else 'x...x..xx...x..x',lambda:CH[rng.integers(5)],.13 if on else .08,pan=-.2)
        for i,iv in((0,0),(4,7),(8,12 if r<36 else 0),(12,7 if b%2 else 3 if c in(Dm[1],Gm[1]) else 4)): m=r+iv; S.put('bass',upright(m,S.b*.85),S.at(b,i),.62)
        if on and b>=8:     # what the old record does not have
            for i in(2,3,6,10,11,14): s=S.b/4*.9; S.put('low',np.tanh(moving(saw(hz(r+(12 if r<36 else 0)),s),700*np.exp(-tt(s)/.07)+180,2.2)*1.6)*env(s,.003,.15,.5,.015),S.at(b,i),.22)
        for i in(0,4,8,12):     # the guitar: short, and the second one bites
            hard=i%8==4; s=.13 if hard else .20
            for j,n in enumerate(c): S.put('guitar',band(string(n,s,5 if hard else 3.5,12,.13),220,5500,1),S.at(b,i)+j*.004,.21 if hard else .15,.4)
        if b>=8 or old:
            for i in((3,7,11) if b%2 else(6,14)): [S.put('piano',piano(n+12,.22,1.1),S.at(b,i)+j*.003,.15,-.35) for j,n in enumerate(c)]
        if 4<=b<8 or 8<=b<24 or 28<=b<46:
            for i,m,l in tune[b%8]: s=l*S.b/4*.92; S.put('trumpet',horn(m,s+.03,1.,True),S.at(b,i),.36,-.05); 
            if 36<=b<46 or 16<=b<20: [S.put('trombone',horn(m-12,l*S.b/4*.9,1.),S.at(b,i),.20,.3) for i,m,l in tune[b%8]]
        if 16<=b<24 or 40<=b<46:     # and a clarinet that cannot sit still
            up=[c[k%4]+12*(k//4)+12 for k in range(8)]; run=up[:8]+up[6:0:-1]+up[1:3] if b%2 else [up[3],0,up[4],up[5],0,up[4],up[3],0]+up[2:8]+up[6:4:-1]
            for i,m in enumerate(run[:16]):
                if m and(b%4!=0): S.put('reed',reed(m,S.b/4*.95),S.at(b,i),.13,.35)
        if b in(4,16,32,40): S.put('fx',crash(),S.at(b,0),.18)
    S.put('fx',riser(8*S.b),S.at(30,0),.20); S.put('fx',fall(2.),S.at(4,0),.15); S.put('fx',fall(3.),S.at(32,0),.18)
    [S.put('drums',SN,S.at(31,i),.10+.02*i) for i in range(4,14)]
    print('LEVELS',bus_level(S,34,44)); S.let_go(); B=S.bus; d=S.duck(.5,.10); full=np.convolve(curve(S,[0,3.95,4,23.95,24,31.95,32,48],[0,0,1,1,0,0,1,1]),np.ones(400)/400,'same')[:,None]
    level(S,0,4,(.2,.35),0); level(S,4,8,.6,1); level(S,8,16,.72,1); level(S,16,24,.85,1); level(S,24,32,(.25,.6),0); level(S,32,40,.95,1); level(S,40,46,1.,1); level(S,46,48,(.6,.35),1)
    band_=B['guitar']+B['piano']+B['trumpet']+B['trombone']+B['reed']+B['bass']; horn_=np.repeat(band(band_.mean(1,keepdims=True)+B['drums'].mean(1,keepdims=True)*.5,320,3000,2),2,1)*2.4     # through a horn, in one ear and out of the other
    S.save(B['kick']+B['drums']*full+B['dust']*(1.4-full)+horn_*(1-full)+full*d*(band_+B['low'])+reverb(band_-B['bass']*.9+B['drums']*.12,1.1)*.32*(.4+.6*full)+echo(B['trumpet'],.5*S.b,.3,3)*.2*full+B['fx']+reverb(B['fx'],2.)*.4,('ffb43a','d8323a','ffe0a0','3a8a8a','ff7a2a','7a3ab8'))
def tail():
    """Two-step garage: the drum leaves things out, and somebody small sings."""
    S=Song('08_two_steps_and_a_tail','Two Steps and a Tail',132,52); S.swing=.30; K=kick(50,190,.24,.55,1.8); SN=snare(230,.07); CL=clap(1700,.06); CH=[hat(.016,8600) for _ in range(6)]; OH=hat(.08,7400)
    prog=[(31,(62,65,69,70)),(39,(62,65,67,70)),(36,(63,67,70,74)),(38,(60,64,66,72))]
    for b in range(52):
        brk=24<=b<32; r,c=prog[b%4]; on=not brk
        if on: kicks(S,b,('x.........x.....','x.....x...x.....','x.........x.....','x.....x..x....x.')[b%4],K)
        if on and b>=2 or b>=30: drums(S,b,'....x.......x...',SN,.34); drums(S,b,'....x.......x...',CL,.30)
        if b>=2: drums(S,b,('x.xx.xx.x.xx.xxo','x.xo.xxxx.xx.x.x')[b%2],lambda:CH[rng.integers(6)],.14 if on else .08,pan=.2)
        if b>=4 and on: drums(S,b,'..x...x...x...x.',OH,.15,pan=-.15); drums(S,b,'.......o.x.....o',SN,.13); drums(S,b,'...x..x....x....',rim(1900),.14,pan=-.4)
        if b>=8 and on:     # an organ for a bass
            for i,l,iv in(((0,2,0),(3,1,12),(6,2,0),(9,1,10),(11,1,12),(14,2,7)) if b%2==0 else((0,3,0),(5,1,12),(7,2,0),(10,1,12),(13,1,-1 if b%4==1 else -2),(15,1,-2 if b%4==1 else -1))): s=l*S.b/4*.9; m=r+iv; f=hz(m)*(1+.10*np.exp(-tt(s)/.015)); S.put('bass',np.tanh((sine(f,s)+.55*sine(f*2,s)+.30*sine(f*3,s)+.12*sine(f*5,s))*1.1)*env(s,.004,.35,.65,.02),S.at(b,i),.46)
        elif b<8 and b>=4 or brk and b>=28: S.put('bass',sine(hz(r),3.6*S.b)*env(3.6*S.b,.02,9,.9,.2),S.at(b,0),.36)
        for i,l in(((0,1.),(3,.6),(10,1.2)) if b%2==0 else((2,.8),(7,1.),(13,.6))): s=l*S.b*.8; [S.put('keys',epiano(n,s,.9)+.35*organ(n,s)*env(s,.004,.2),S.at(b,i)+j*.003,.15,(j-1.5)*.3) for j,n in enumerate(c)]
        if 12<=b<24 or 26<=b<48:     # words nobody has ever made out
            words={0:[(0,74,2,(OO,AH),-3),(3,77,1,(EE,),0),(6,74,3,(AH,EH),2),(11,70,1,(OO,),0),(12,72,3,(EH,EE),-2)],1:[(2,74,1,(AH,),0),(3,74,1,(AH,),0),(6,77,2,(EE,OO),3),(10,79,4,(AH,OO),-4)],2:[(0,79,2,(OO,AH),-3),(3,77,1,(EE,),0),(6,75,3,(AH,EH),2),(11,74,1,(OO,),0),(12,72,3,(EH,OO),2)],3:[(2,72,1,(AH,),0),(3,72,1,(AH,),0),(6,74,2,(EE,AH),-2),(10,69,4,(OO,AH),5)]}[b%4]
            for i,m,l,v,g in words: S.put('voice',voice(m,l*S.b/4+.05,v,g),S.at(b,i),.40,.2*np.sin(i))
            if(b>=36 or 20<=b<24) and b%4!=3: [S.put('voice',voice(m+(3 if m in(74,79,69) else 5 if m in(72,) else 2),l*S.b/4+.05,v,g,1.6),S.at(b,i),.18,-.5) for i,m,l,v,g in words if m in(74,)]
        if brk and b%4==0 or 32<=b<48 and b%4==0:
            for k in range(4): y=supersaw(prog[k][1],4*S.b+.1,5,12); S.put('pad',band(y,250,1700 if brk else 1100)*env(4*S.b+.1,.12,99,.9,.15)[:,None],S.at(b+k,0),.20 if brk else .11)
        if b in(8,16,32,40): S.put('fx',crash(),S.at(b,0),.16)
    S.put('fx',riser(8*S.b),S.at(30,0),.2); S.put('fx',fall(3.),S.at(24,0),.2); S.put('fx',fall(3.),S.at(32,0),.18)
    print('LEVELS',bus_level(S,36,46)); S.let_go(); B=S.bus; d=S.duck(.45,.11)
    level(S,0,8,(.3,.5),.8); level(S,8,16,.68,1); level(S,16,24,.8,1); level(S,24,32,(.25,.65),0); level(S,32,40,.92,1); level(S,40,48,.98,1); level(S,48,52,(.6,.3),.9)
    S.save(B['kick']+B['drums']+reverb(B['drums'],.6)*.12+d*(B['bass']+B['keys']+B['pad'])+B['voice']*(.4+.6*d)+echo(B['voice'],.75*S.b,.42)*.5+echo(B['keys'],.75*S.b,.3,4)*.3+reverb(B['voice']*.7+B['keys']*.35+B['pad']*.3,1.7)*.5*d+B['fx']+reverb(B['fx'],2.2)*.4,('ff5ab0','3ab0ff','c0ff5a','8a4aff','ffa04a','3affc8'))
def drainpipe():
    """Trance: a long way up, and one tune at the top of it."""
    S=Song('09_moonlight_in_the_drainpipe','Moonlight in the Drainpipe',134,56); K=kick(50,215,.22,.6,2.); OH=hat(.09,7200); CH=[hat(.016,8600) for _ in range(4)]; CL=clap(1600,.10)
    prog=[(33,(57,60,64)),(29,(57,60,65)),(36,(55,60,64)),(31,(55,59,62)),(33,(57,60,64)),(29,(57,60,65)),(31,(55,59,62)),(28,(55,59,64))]
    tune=[[(0,76,6),(6,77,2),(8,76,4),(12,72,4)],[(0,69,8),(8,72,4),(12,74,4)],[(0,76,6),(6,79,2),(8,76,8)],[(0,74,10),(10,72,2),(12,71,4)],[(0,76,6),(6,77,2),(8,76,4),(12,81,4)],[(0,81,6),(6,79,2),(8,77,4),(12,76,4)],[(0,74,6),(6,76,2),(8,79,8)],[(0,76,10),(10,74,2),(12,71,4)]]
    for b in range(56):
        brk=20<=b<36; r,c=prog[b%8]; on=not brk
        if on: kicks(S,b,'x...x...x...x...',K)
        elif b in(34,35): kicks(S,b,'x...x...x.x.x.x.' if b==34 else 'xxxxxxxxxxxx....',K,.45)
        if on and b>=2: drums(S,b,'..x...x...x...x.',OH,.24)
        if on and b>=4: drums(S,b,'....x.......x...',CL,.32); drums(S,b,'xoxxxoxxxoxxxoxx',lambda:CH[rng.integers(4)],.10,pan=.25)
        if on and b>=4 or 34>b>=28:     # between the drums, never on them
            for i in(2,3,6,7,10,11,14,15) if on else(0,4,8,12): s=S.b/4*.85; m=r+(12 if r<30 else 0); S.put('bass',np.tanh((moving(saw(hz(m),s),(950 if on else 500)*np.exp(-tt(s)/.07)+200,1.4)*.6+sine(hz(m),s)*.7)*1.4)*env(s,.003,.3,.6,.012),S.at(b,i),.50 if on else .3)
        if b>=8:     # the drainpipe
            seq=[c[0]+12,c[2]+12,c[1]+24,c[2]+12,c[0]+24,c[2]+12,c[1]+12,c[2]+24]; op=.35+.65*(b-8)/12 if b<20 else(.25+.75*(b-20)/14 if brk else 1.)
            for i in range(16): m=seq[(i*3)%8]; s=.22; S.put('arp',moving(saw(hz(m),s)+saw(hz(m),s,None,11),(500+4200*op)*np.exp(-tt(s)/.07)+300,2.)*env(s,.002,.10,.08,.04),S.at(b,i),.105*(1.2 if i%4==0 else .9),.5*np.sin(i*1.9))
        if 12<=b<20 or brk or 36<=b<54:
            y=supersaw([n+(12 if j==0 else 0) for j,n in enumerate(c)]+[c[0]],4*S.b+.12,7,14); fc=1000 if b<20 else(450+230*(b-20) if brk else 2600); S.put('pad',sweep(y,np.full(len(y),fc),.8)*env(4*S.b+.12,.06,99,.9,.14)[:,None],S.at(b,0),.21 if on else .25)
        if 24<=b<54:
            for i,m,l in tune[b%8]:
                s=l*S.b/4+.10
                if b<28: y=piano(m,s+.5,1.2); S.put('lead',y,S.at(b,i),.32)
                else: y=supersaw((m,m+12) if b>=36 else(m,),s,7,17); S.put('lead',band(y,300,3500+450*(b-28) if b<36 else 9000,1)*env(s,.012,3,.85,.08)[:,None],S.at(b,i),.27 if b>=36 else .22)
        if b in(4,12,36,44): S.put('fx',crash(1.8),S.at(b,0),.2)
    S.put('fx',riser(20*S.b),S.at(31,0),.26); S.put('fx',fall(4.),S.at(20,0),.24); S.put('fx',fall(4.),S.at(36,0),.22)
    print('LEVELS',bus_level(S,38,50)); S.let_go(); B=S.bus; d=S.duck(.72,.11)
    level(S,0,4,(.3,.45),1); level(S,4,12,.62,1); level(S,12,20,.78,1); level(S,20,36,(.2,.8),0); S.kick[34:36]=.5; level(S,36,52,1.,1); level(S,52,56,(.6,.3),1)
    S.save(B['kick']+B['drums']+d*(B['bass']+B['arp']+echo(B['arp'],.75*S.b,.5)*.7+B['pad'])+(.35+.65*d)*(B['lead']+echo(B['lead'],.75*S.b,.42)*.5)+reverb(B['lead']*.7+B['arp']*.5+B['pad']*.4+B['drums']*.1,2.8)*.6*d+B['fx']+reverb(B['fx'],3.)*.4,('4a8aff','c0d8ff','8a4aff','3ae0ff','ff6ac0','5a5aff'))
def skirting():
    """Drum and bass: the drums run, everything else floats. Counted at half its speed, so nobody on the floor has to."""
    S=Song('10_behind_the_skirting_board','Behind the Skirting Board',87,36); K=kick(54,200,.16,.6,1.9); SN=snare(205,.10,.9); GH=snare(240,.04,.4); CH=[hat(.014,8300) for _ in range(6)]; RD=hat(.13,8800)
    prog=[(33,(60,64,67,71)),(29,(57,60,64,69)),(36,(59,62,64,67)),(31,(59,62,66,69))]
    def fast(pat,x,g,bus='drums',pan=0.):
        for i,q in enumerate(pat):
            if q in'xo': S.put(bus,x() if callable(x) else x,S.at(b,i/2),g*(1 if q=='x' else .45)*(1+.12*(rng.random()-.5)),pan)
    for b in range(36):
        brk=14<=b<19; r,c=prog[b%4]; on=b>=4 and not brk
        if on or 2<=b<4:
            pat=('x.........x.....x.........x.....','x.........x.....x..x......x.....')[b%2]
            if on:
                for i,q in enumerate(pat):
                    if q=='x': t=S.at(b,i/2); S.put('kick',K,t,.95); S.kicks.append(t)
                fast('....x.......x.......x.......x...' if b%4!=3 else '....x.......x.......x.....x.x.xx',SN,.50); fast('.......o.o.......o.....o.o....o.',GH,.30,pan=.15)
            fast('x.xox.xox.xoxxxox.xox.xox.xoxoxx',lambda:CH[rng.integers(6)],.17,pan=-.2)
        if on and b>=8: fast('x...x...x...x...x...x...x...x...',RD,.10,pan=.3)
        if brk or b<4: fast('x.o.x.o.x.o.x.o.x.o.x.o.x.o.x.o.',shaker,.12,pan=.2)
        if on:
            m=r if r>=31 else r+12
            for i,l,iv in(((0,5,0),(6,2,0),(8,4,0),(13,3,7)) if b%2==0 else((0,5,0),(6,2,-5),(8,5,0),(14,2,5))):     # two saws that disagree
                s=l*S.b/4*.95; t=tt(s); f=hz(m+iv); w=350+500*(.5-.5*np.cos(TAU*(t/S.b*.75+b*.25))); y=np.stack([moving(saw(f,s,None,-13)+saw(f,s,None,q),w,1.3) for q in(11,15)],1)*.42; S.put('reese',band(y,70)*env(s,.012,9,.9,.03)[:,None],S.at(b,i),.55); S.put('sub',np.tanh(sine(f,s)*1.3)*env(s,.01,9,.9,.03),S.at(b,i),.44)
        y=supersaw([n+(0 if n>58 else 12) for n in c],4*S.b+.5,5,13); S.put('pad',band(y,280,2100)*env(4*S.b+.5,.5,99,.9,.5)[:,None],S.at(b,0),.32 if b<4 else .20 if not on else .14)
        if b>=2:
            for i,l in(((0,2.),(6,1.),(11,1.4)) if b%2==0 else((3,1.2),(8,2.),(14,.6))): [S.put('keys',epiano(n+(12 if j==0 else 0),l*S.b*.9+.2,.8),S.at(b,i)+j*.006,.16,(j-1.5)*.3) for j,n in enumerate(c)]
        if 8<=b<14 or 16<=b<34:     # a choir of one, far away
            for i,m,l,v in{0:[(0,76,6,(OO,AH)),(8,79,3,(AH,)),(12,83,4,(AH,OO))],1:[(0,81,8,(AH,OO)),(10,79,2,(OO,)),(12,76,4,(OO,AH))],2:[(0,79,5,(OO,AH)),(6,76,2,(EH,)),(8,74,6,(AH,OO))],3:[(2,74,2,(OO,)),(4,78,4,(OO,AH)),(8,81,3,(AH,)),(12,78,4,(AH,OO))]}[b%4]: S.put('voice',voice(m,l*S.b/4+.15,v,-1.),S.at(b,i),.23,.1)
        if 26<=b<34 or 10<=b<14:     # a music box
            for i in range(0,16,1): m=(c+c)[(i*5)%8]+12+12*(i%3==0); s=.5; S.put('box',(sine(hz(m),s)+.3*sine(hz(m)*3.01,s)*np.exp(-tt(s)/.05))*env(s,.002,.13),S.at(b,i),.075,.6*np.sin(i*2.4))
        if b in(4,8,19,26): S.put('fx',crash(1.8),S.at(b,0),.2)
    S.put('fx',riser(8*S.b),S.at(17,0),.24); S.put('fx',riser(4*S.b),S.at(3,0),.16); S.put('fx',fall(4.),S.at(14,0),.22)
    [S.put('drums',SN,S.at(18,i/2),.08+.012*i) for i in range(8,28)]
    print('LEVELS',bus_level(S,26,32)); S.let_go(); B=S.bus; d=S.duck(.5,.09)
    level(S,0,4,(.2,.45),0); level(S,4,8,.75,1); level(S,8,14,.85,1); level(S,14,19,(.25,.7),0); level(S,19,26,.95,1); level(S,26,33,1.,1); level(S,33,36,(.6,.3),.9)
    S.save(B['kick']+B['drums']+reverb(B['drums'],.8)*.12+d*(B['sub']+B['reese']+B['pad']+B['keys'])+B['voice']+echo(B['voice'],.75*S.b,.4)*.45+B['box']+echo(B['box'],.75*S.b,.45)*.5+reverb(B['voice']*.9+B['keys']*.4+B['pad']*.4+B['box']*.5,2.8)*.6*d+B['fx']+reverb(B['fx'],2.8)*.4,('3affa8','2a5aff','ff8a5a','6a3ad8','e0ff5a','3a9aff'))
who=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
for f in(cellar,acid,grandmother,feet,smoke,cheese,cheddar,tail,drainpipe,skirting):
    if not who or f.__name__ in who: f()

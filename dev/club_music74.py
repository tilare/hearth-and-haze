# The four pieces of the DJ of the Squeakeasy: blender --background --python club_music74.py [-- names]. Written with numpy,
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
        open(os.path.join(D,'props','club','tracks',s.name+'.tres'),'w',newline='\n').write(f'[gd_resource type="Resource" script_class="ClubTrack" format=3]\n\n[ext_resource type="Script" path="res://props/club/club_track.gd" id="1"]\n[ext_resource type="AudioStream" path="res://assets/audio/club/{s.name}.ogg" id="2"]\n\n[resource]\nscript = ExtResource("1")\ntitle = "{s.title}"\nstream = ExtResource("2")\nbpm = {s.bpm:.1f}\nenergy = PackedFloat32Array({arr(s.energy)})\nkick = PackedFloat32Array({arr(s.kick)})\ncolors = PackedColorArray({c})\n'); print('SONG',s.name,round(s.n/SR,1),'s  rms',round(rms,1),'dB',os.path.getsize(p)//1024,'KB')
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
who=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
for f in(cellar,acid,grandmother,feet):
    if not who or f.__name__ in who: f()

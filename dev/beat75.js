// the ear of the club against made-up songs: node dev/beat75.js
const fs=require('fs'); const src=fs.readFileSync(__dirname+'/../props/lantern_picture.gd','utf8'); const ear=src.split('const EAR: String = """')[1].split('"""')[0];
global.window={}; window.top=window; global.setInterval=()=>{}; eval(ear); let bad=0;
let seed=1; const R=()=>(seed=(seed*16807)%2147483647)/2147483647;
const song=(bpm,shift,make,noise)=>{ const o=[]; let t=100.3; while(t<112.3){ const b=(t-shift)*bpm/60; o.push([t,Math.max(make(b),0)+noise*R()]); t+=.012+.008*R(); } return o; };
const hit=(b,at,every,wide=.05)=>{ const d=((b-at)%every+every)%every; const q=Math.min(d,every-d); return q<wide?1-q/wide:0; };
const kinds={house:b=>hit(b,0,1)*2+hit(b,.5,1)*.7, breaks:b=>hit(b,0,4)*2+hit(b,1,2)*1.5+hit(b,2.5,4)*2+hit(b,.5,1)*.4, rock:b=>hit(b,0,2)*2+hit(b,1,2)*1.7+hit(b,.5,1)*.8, halftime:b=>hit(b,0,4)*2+hit(b,2,4)*2+hit(b,0,1)*.8+hit(b,.5,1)*.5};
for(const k in kinds) for(const bpm of [84,100,118,128,140,172]) for(const noise of [0,.25]) { const r=window.wizTempo(song(bpm,.17,kinds[k],noise),0); const f=r.bpm/bpm; const fold=[.5,1,2].some(x=>Math.abs(f-x)<.012); const t=111.9; const got=t*r.bpm/60+r.phase, want=(t-.17)*bpm/60*Math.round(f*2)/2; const off=Math.abs(((got-want)%1+1.5)%1-.5); const ok=fold&&(off<.12||f<.6&&Math.abs(off-.5)<.12); if(!ok) bad++; console.log(ok?'ok  ':'FAIL',k,bpm,noise,'->',r.bpm.toFixed(1),'off',off.toFixed(2),'sure',r.sure.toFixed(2)); }
{ const o=[]; for(let t=0;t<12;t+=.016) o.push([t,R()]); console.log('noise sure',window.wizTempo(o,0).sure.toFixed(2)); }
console.log(bad?'FAILS '+bad:'FAILS 0');

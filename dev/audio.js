// Original placeholder music and effects. Usage: node audio.js <job> <assets/audio dir>
const fs = require('fs'), path = require('path');
const [, , job, out] = process.argv;
const SR = 32000;
let seed = [...job].reduce((a, c) => a * 31 + c.charCodeAt(0) | 0, 7);
const rnd = () => { seed = seed + 0x6D2B79F5 | 0; let t = Math.imul(seed ^ seed >>> 15, 1 | seed); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; };
const nz = () => rnd() * 2 - 1, hz = m => 440 * 2 ** ((m - 69) / 12), TAU = Math.PI * 2;
const buf = s => [new Float32Array(Math.ceil(s * SR)), new Float32Array(Math.ceil(s * SR))];
const mix = (b, mono, t, g, pan = 0) => { const i0 = Math.floor(t * SR), l = g * Math.sqrt((1 - pan) / 2), r = g * Math.sqrt((1 + pan) / 2); for (let i = 0; i < mono.length && i + i0 < b[0].length; i++) if (i + i0 >= 0) { b[0][i + i0] += mono[i] * l; b[1][i + i0] += mono[i] * r; } };
function lp(x, fc) { const a = 1 - Math.exp(-TAU * fc / SR); let y = 0; for (let i = 0; i < x.length; i++) x[i] = y += a * (x[i] - y); return x; }
function hp(x, fc) { const a = 1 - Math.exp(-TAU * fc / SR); let y = 0; for (let i = 0; i < x.length; i++) { y += a * (x[i] - y); x[i] -= y; } return x; }
function pluck(m, dur, bright = .5) {
  const f = hz(m), N = SR / f - .5, n0 = Math.floor(N), fr = N - n0, d = new Float32Array(n0 + 2), o = new Float32Array(dur * SR | 0);
  let y = 0; for (let i = 0; i < d.length; i++) { y += bright * (nz() - y); d[i] = y; }
  const L = d.length; let p = 0, last = 0; const damp = Math.pow(.001, 1 / (f * dur * 1.1));
  for (let i = 0; i < o.length; i++) { const a = d[(p + 1) % L], b = d[(p + 2) % L], v = a * fr + b * (1 - fr); const s = damp * (.5 * v + .5 * last); last = v; o[i] = d[p]; d[p] = s; p = (p + 1) % L; }
  for (let i = 0; i < 40; i++) o[i] *= i / 40; const e = SR * .08 | 0; for (let i = 0; i < e; i++) o[o.length - 1 - i] *= i / e; return o;
}
function tone(m, dur, a, r, fn) { const f = hz(m), n = dur * SR | 0, o = new Float32Array(n); let ph = rnd(); for (let i = 0; i < n; i++) { const t = i / SR; ph += f * (1 + .003 * Math.sin(TAU * 4.7 * t) * Math.min(1, t)) / SR; const e = Math.min(1, t / a) * Math.min(1, (dur - t) / r); o[i] = fn(ph * TAU, t) * e * e * (3 - 2 * e); } return o; }
const bell = (m, dur) => { const f = hz(m), n = dur * SR | 0, o = new Float32Array(n); for (const [k, g, d] of [[1, 1, 1], [2.76, .4, .5], [5.4, .18, .25], [.5, .3, 1.2]]) for (let i = 0; i < n; i++) { const t = i / SR; o[i] += g * Math.sin(TAU * f * k * t) * Math.exp(-t * 4 / (dur * d)) * Math.min(1, t * 300) * Math.min(1, (dur - t) * 8); } return o; };
function reverb(b, size, fb, wet, damp = 3500) {
  const D = [1557, 1617, 1491, 1422, 1277, 1356, 1188, 1116].map(x => Math.floor(x * size)), A = [225, 556, 441, 341], c0 = 1 - Math.exp(-TAU * damp / SR);
  return b.map((x, ch) => { const y = new Float32Array(x.length); for (const d0 of D) { const d = d0 + ch * 23, z = new Float32Array(d); let p = 0, s = 0; for (let i = 0; i < x.length; i++) { const v = z[p]; s += c0 * (v - s); z[p] = x[i] * .12 + s * fb; y[i] += v; p = p + 1 === d ? 0 : p + 1; } } for (const d0 of A) { const d = d0 + ch * 23, z = new Float32Array(d); let p = 0; for (let i = 0; i < x.length; i++) { const v = z[p], w = y[i] + v * .5; z[p] = w; y[i] = v - w * .5; p = p + 1 === d ? 0 : p + 1; } } for (let i = 0; i < x.length; i++) y[i] = x[i] + y[i] * wet; return y; });
}
const wrap = (b, len) => { const n = Math.round(len * SR); return b.map(x => { const y = x.slice(0, n); for (let i = n; i < x.length; i++) y[i - n] += x[i]; return y; }); };
function save(name, b, peak, loop) {
  let m = 0; for (const x of b) for (const v of x) m = Math.max(m, Math.abs(v)); const g = 1.6 / m, n = b[0].length, C = b.length, data = n * C * 2, smpl = loop ? 68 : 0;
  const o = Buffer.alloc(44 + data + smpl); o.write('RIFF', 0); o.writeUInt32LE(36 + data + smpl, 4); o.write('WAVEfmt ', 8); o.writeUInt32LE(16, 16); o.writeUInt16LE(1, 20); o.writeUInt16LE(C, 22); o.writeUInt32LE(SR, 24); o.writeUInt32LE(SR * C * 2, 28); o.writeUInt16LE(C * 2, 32); o.writeUInt16LE(16, 34); o.write('data', 36); o.writeUInt32LE(data, 40);
  for (let i = 0; i < n; i++) for (let c = 0; c < C; c++) o.writeInt16LE(Math.round(Math.tanh(b[c][i] * g) / Math.tanh(1.6) * peak * 32767), 44 + (i * C + c) * 2);
  // loop is true (the whole file) or the second the loop starts at.
  if (loop) { const s = 44 + data; o.write('smpl', s); o.writeUInt32LE(60, s + 4); o.writeUInt32LE(Math.round(1e9 / SR), s + 16); o.writeUInt32LE(60, s + 20); o.writeUInt32LE(1, s + 36); o.writeUInt32LE(loop === true ? 0 : Math.round(loop * SR), s + 52); o.writeUInt32LE(n - 1, s + 56); }
  fs.writeFileSync(path.join(out, name + '.wav'), o); console.log(name, (n / SR).toFixed(1) + 's');
}
function vinyl(b, amt) { const n = b[0].length, h = new Float32Array(n); for (let i = 0; i < n; i++) h[i] = nz() * .012; lp(h, 2500); for (let k = 0; k < n / SR * 7; k++) { const p = rnd() * (n - 60) | 0, g = .02 + rnd() ** 4 * .16; for (let i = 0; i < 50; i++) h[p + i] += nz() * g * Math.exp(-i / 8); } for (const x of b) for (let i = 0; i < n; i++) x[i] += h[i] * amt; }
function wow(b, len) { return b.map(x => { const n = x.length, y = new Float32Array(n), w = TAU * Math.round(.55 * len) / n, w2 = TAU * Math.round(4 * len) / n; for (let i = 0; i < n; i++) { let q = i - 60 - 50 * Math.sin(w * i) - 2 * Math.sin(w2 * i); if (q < 0) q += n; const a = Math.floor(q), f = q - a; y[i] = x[a % n] * (1 - f) + x[(a + 1) % n] * f; } return y; }); }
const kick = () => { const o = new Float32Array(SR * .3 | 0); let p = 0; for (let i = 0; i < o.length; i++) { const t = i / SR; p += (48 + 70 * Math.exp(-t * 30)) / SR; o[i] = Math.sin(TAU * p) * Math.exp(-t * 13); } return o; };
const noiseHit = (d, dec, lo, hi) => { const o = new Float32Array(d * SR | 0); for (let i = 0; i < o.length; i++) o[i] = nz() * Math.exp(-i / SR * dec); return hp(lp(o, hi), lo); };

function lofi(name, { bpm, beats, bars, chords, scale, melody, swing, flute }) {
  const beat = 60 / bpm, bar = beat * beats, len = bar * bars, b = buf(len + 6), dr = buf(len + 6);
  for (let i = 0; i < bars; i++) {
    const c = chords[i % chords.length], t0 = i * bar, full = i >= 4 && i < bars - 2;
    mix(b, lp(pluck(c[0] - 12, bar * .95, .25), 700), t0, 1.0);
    const steps = beats * 2, pat = beats === 4 ? [0, 2, 1, 3, 2, 1, 3, 2] : [0, 2, 1, 3, 2, 1];
    for (let s = 0; s < steps; s++) { if (rnd() < .12) continue; const n = c[pat[s] % c.length] + (pat[s] >= c.length ? 12 : 0); mix(b, pluck(n, 1.9, .42), t0 + s * beat / 2 + (s % 2 ? swing * beat : 0) + rnd() * .012, .42 + rnd() * .12, -.35 + rnd() * .15); }
    if (full || i >= bars - 2) { const ph = melody[i % melody.length]; for (const [at, deg, d] of ph) { const oc = Math.floor(deg / 7), n = scale[((deg % 7) + 7) % 7] + 12 * oc; if (flute) mix(b, tone(n, d * beat + .15, .07, .14, (p, t) => Math.sin(p) + .18 * Math.sin(2 * p) + .07 * Math.sin(3 * p) + nz() * .05), t0 + at * beat, .3, .3); else { mix(b, pluck(n, 2.2, .7), t0 + at * beat + rnd() * .01, .7, .35); } } }
    if (full) for (let k = 0; k < beats; k++) { if (k === 0 || (beats === 4 && k === 2 && i % 2)) mix(dr, kick(), t0 + k * beat, .8); if (beats === 4 ? k % 2 : k) mix(dr, noiseHit(.18, 26, 500, 3500), t0 + k * beat + .012, beats === 4 ? .5 : .22, .1); for (const h of [0, .5 + swing]) mix(dr, noiseHit(.05, 90, 4000, 9000), t0 + (k + h) * beat, .16 + rnd() * .08, -.2); }
  }
  let r = reverb(b, 1.1, .8, .8); for (let c = 0; c < 2; c++) for (let i = 0; i < r[c].length; i++) r[c][i] += dr[c][i];
  r = wow(wrap(r, len), len); r.forEach(x => { lp(x, 4800); hp(x, 45); }); let m = 0; for (const v of r[0]) m = Math.max(m, Math.abs(v)); vinyl(r, m * .8); save(name, r, .8, true);
}
function ambient(name, { chords, dur, bells, drone, choir }) {
  const len = chords.length * dur, b = buf(len + 14);
  chords.forEach((c, i) => {
    for (const n of c) for (const det of [-.07, .06]) { const v = rnd() * TAU, sp = .08 + rnd() * .1; mix(b, lp(tone(n + det, dur + 5, 4, 4.8, (p, t) => { const o = .6 + .4 * Math.sin(TAU * sp * t + v); return Math.sin(p) + o * (.35 * Math.sin(2 * p) + .16 * Math.sin(3 * p)) + (choir ? .12 * Math.sin(5 * p) * o + .1 * nz() * o * .2 : 0); }), choir ? 1500 : 1100), i * dur, .2, rnd() * 1.4 - .7); }
    mix(b, tone(c[0] - 12, dur + 5, 4, 4.8, p => Math.sin(p) + .15 * Math.sin(2 * p)), i * dur, drone);
    let t = 1 + rnd() * 2; while (t < dur) { const n = c[rnd() * c.length | 0] + 24 + (rnd() < .3 ? 12 : 0); mix(b, bell(n, 4), i * dur + t, bells * (.4 + rnd() * .6), rnd() * 1.6 - .8); if (rnd() < .4) mix(b, bell(n + (rnd() < .5 ? 7 : 5), 4), i * dur + t + .35, bells * .4, rnd() * 1.6 - .8); t += 1.2 + rnd() * 3.4; }
  });
  const r = wrap(reverb(b, 1.7, .89, 1.5, 2600), len); r.forEach(x => hp(x, 35)); save(name, r, .75, true);
}
const D = [62, 64, 65, 67, 69, 71, 72], A = [69, 71, 72, 74, 76, 77, 79];
const mono = (s, fn) => { const o = new Float32Array(s * SR | 0); for (let i = 0; i < o.length; i++) o[i] = fn(i / SR, i); return o; };
const lerp = (a, b, u) => a + (b - a) * u;
// Resonances: x is filtered in place by F(u), a list of [Hz, bandwidth, gain] that may move as u runs from 0 to 1.
function ring(x, F, d = x.length / SR) {
  const n = x.length, Z = F(0).map(() => [0, 0]);
  for (let i = 0; i < n; i++) { let y = 0; F(i / SR / d).forEach(([fc, bw, g], j) => { const q = Math.exp(-Math.PI * bw / SR), z = Z[j], s = x[i] * (1 - q) * 2 + 2 * q * Math.cos(TAU * fc / SR) * z[0] - q * q * z[1]; z[1] = z[0]; z[0] = s; y += s * g * Math.sin(TAU * fc / SR) * 6; }); x[i] = y; }
  return x;
}
// A throat: a rough buzz pushed through a few moving resonances. f(u) is the pitch in Hz, F(u) lists [Hz, bandwidth, gain]; u runs from 0 to 1.
function throat(d, f, F, { breath = .1, rough = .02, sub = 0, a = .015, r = .06, shape = () => 1 } = {}) {
  const n = d * SR | 0, x = new Float32Array(n); let ph = 0, last = 0, jit = 0;
  for (let i = 0; i < n; i++) { const u = i / SR / d; jit += .02 * (nz() - jit); ph += f(u) * (1 + jit * rough * 8) / SR; const w = ph % 1, k = Math.floor(ph) % 2 ? 1 - sub : 1, pulse = (w < .6 ? .5 - .5 * Math.cos(TAU * w / .6) : 0) * k; x[i] = (pulse - last) * 6 + nz() * breath * (.4 + pulse); last = pulse; }
  ring(x, F, d);
  for (let i = 0; i < n; i++) { const t = i / SR; x[i] *= Math.min(1, t / a) * Math.min(1, (d - t) / r) * shape(t / d); }
  return x;
}
const vowels = { a: [800, 1250, 2500], e: [480, 1850, 2550], i: [300, 2200, 2950], o: [470, 850, 2400], u: [330, 700, 2250] };
const between = (x, y, size, bw = [80, 110, 180], g = [1, .6, .25]) => u => [0, 1, 2].map(j => [lerp(vowels[x][j], vowels[y][j], u) * size, bw[j], g[j]]);
const jobs = {
  lute: () => lofi('music/the_lute_of_least_resistance', { bpm: 72, beats: 4, bars: 24, swing: .08, scale: D, chords: [[50, 57, 62, 65], [48, 55, 60, 64], [55, 59, 62, 67], [50, 57, 62, 65]], melody: [[[0, 4, 1], [1.5, 3, .5], [2, 2, 2]], [[0, 1, 1], [1, 2, 1], [2, 4, 2]], [[0, 5, 1.5], [1.5, 4, .5], [2, 3, 1], [3, 1, 1]], [[0, 0, 3]], [[0, 7, 1], [1, 6, 1], [2, 4, 2]], [[0, 4, .5], [.5, 3, .5], [1, 2, 1], [2, 1, 2]], [[0, 3, 1], [1, 4, 1], [2, 5, 1], [3, 4, 1]], [[0, 0, 1], [1.5, 2, .5], [2, 0, 2]]] }),
  tavern: () => lofi('music/tavern_after_everyone_left', { bpm: 84, beats: 3, bars: 32, swing: .04, flute: true, scale: A, chords: [[45, 52, 57, 60], [43, 50, 55, 59], [41, 48, 57, 60], [40, 52, 55, 59]], melody: [[[0, 0, 2], [2, 1, 1]], [[0, 2, 1.5], [1.5, 1, 1.5]], [[0, 4, 2], [2, 3, 1]], [[0, 1, 3]], [[0, 2, 1], [1, 3, 1], [2, 4, 1]], [[0, 6, 1.5], [1.5, 4, 1.5]], [[0, 5, 1], [1, 4, 1], [2, 2, 1]], [[0, 1, 1.5], [1.5, -1, 1.5]]] }),
  moss: () => ambient('music/moss_listening', { dur: 11, bells: .16, drone: .3, chords: [[53, 60, 64, 71], [50, 57, 60, 69], [55, 59, 62, 69], [48, 55, 64, 67], [53, 60, 67, 69], [52, 59, 62, 67], [50, 57, 65, 69]] }),
  tree: () => ambient('music/the_tower_dreams_of_being_a_tree', { dur: 14, bells: .07, drone: .55, choir: true, chords: [[50, 57, 62, 64], [46, 53, 62, 65], [48, 55, 62, 67], [43, 55, 58, 62], [45, 52, 60, 64], [50, 57, 60, 65]] }),
  effects: () => {
    const L = 12, f = buf(L + 1);
    for (let c = 0; c < 2; c++) { const h = new Float32Array(f[0].length); for (let i = 0; i < h.length; i++) h[i] = nz(); lp(lp(h, 220), 400); for (let i = 0; i < h.length; i++) f[c][i] += h[i] * 1.6 * (1 + .35 * Math.sin(TAU * 3 * i / SR / L) + .2 * Math.sin(TAU * 7 * i / SR / L)); }
    for (let k = 0; k < 150; k++) { const big = rnd() ** 5; mix(f, noiseHit(.006 + big * .06, 90 + 400 * (1 - big), 900, 3000 + rnd() * 6000), rnd() * L, .25 + big * 1.6, rnd() * 1.2 - .6); }
    const n = L * SR, x = f.map(a => { const y = a.slice(0, n); for (let i = 0; i < SR; i++) { const w = i / SR; y[i] = y[i] * w + a[n + i] * (1 - w); } return y; }); save('ambience/fire_loop', x, .6, true);
    const wh = (d, env, fcs) => { const o = new Float32Array(d * SR | 0); let y = 0, z = 0; for (let i = 0; i < o.length; i++) { const t = i / SR, a = 1 - Math.exp(-TAU * fcs(t) / SR); y += a * (nz() - y); z += a * (y - z); o[i] = z * env(t); } return o; };
    let b = buf(3.6); mix(b, wh(2.4, t => Math.min(1, t / .95) ** 3 * Math.exp(-Math.max(0, t - .95) * 2.6), t => 300 + 1800 * Math.exp(-((t - .95) ** 2) * 12)), 0, 3.2); [74, 78, 81, 86, 90].forEach((m, i) => mix(b, bell(m, 1.4), .08 + i * .15, .13, i * .3 - .6)); mix(b, kick(), .95, .5); save('effects/fire_ignite', reverb(b, .9, .75, .5), .75);
    b = buf(3.2); mix(b, hp(wh(1.8, t => Math.min(1, t * 9) * Math.exp(-t * 2.4), t => 5500 * Math.exp(-t * 1.4) + 300), 500), .1, 2.2); [86, 81, 78, 74].forEach((m, i) => mix(b, bell(m, 1.3), .05 + i * .14, .12, .5 - i * .3)); save('effects/fire_snuff', reverb(b, .9, .75, .5), .6);
    const creak = (d, f0, f1) => { let p = 0; return mono(d, t => { const u = t / d, fr = f0 + (f1 - f0) * u + 9 * Math.sin(40 * t); p += fr / SR; const s = p % 1; return (Math.exp(-s * 14) * Math.sin(TAU * s * 7) + .4 * Math.exp(-s * 9) * Math.sin(TAU * s * 13)) * Math.sin(Math.PI * u) ** 1.5; }); };
    b = buf(1.6); mix(b, lp(noiseHit(.5, 9, 60, 500), 600), .05, 4); mix(b, wh(.8, t => Math.exp(-t * 5), () => 900), .06, .7); mix(b, lp(creak(.35, 70, 45), 1800), .22, .25); save('effects/armchair_sit', reverb(b, .5, .5, .25), .6);
    b = buf(1.4); mix(b, lp(creak(.75, 38, 62), 2200), .02, .6); save('effects/hammock_creak', reverb(b, .6, .5, .3), .4);
    b = buf(1.2); mix(b, noiseHit(.03, 150, 200, 3000), .05, 1.4); mix(b, noiseHit(.02, 220, 900, 6000), .11, .8); for (let k = 0; k < 18; k++) mix(b, noiseHit(.008, 500, 900, 7000), .15 + rnd() * .9, .3 * rnd()); save('effects/needle_drop', b, .5);
    b = buf(3); mix(b, wh(1, t => Math.sin(Math.PI * Math.min(1, t)) ** 2, t => 600 + 2200 * t), 0, .8);[69, 76, 81, 83, 88].forEach((m, i) => mix(b, bell(m, 1.5), .1 + i * .13, .2, i * .35 - .7)); save('effects/record_swap', reverb(b, 1, .8, .6), .55);
  }
};

jobs.hearth = () => {
  // Shuffled, crossfaded grains of a real recording (CC0, AntumDeluge) over the synthesized rumble.
  const b = fs.readFileSync(path.join(__dirname, 'dl/fire-1.wav')); let o = 12, d, n; while (o < b.length - 8) { n = b.readUInt32LE(o + 4); if (b.toString('latin1', o, o + 4) === 'data') { d = o + 8; break; } o += 8 + n + (n & 1); }
  const src = new Float32Array(Math.floor(n / 2 * SR / 44100)); for (let i = 0; i < src.length; i++) { const q = i * 44100 / SR, a = Math.floor(q); src[i] = (b.readInt16LE(d + a * 2) * (1 - q + a) + b.readInt16LE(d + Math.min(a + 1, n / 2 - 1) * 2) * (q - a)) / 32768; }
  const L = 24, f = buf(L + 2), G = .8 * SR | 0, X = .12 * SR | 0;
  for (let t = 0; t < (L + 1.5) * SR; t += G - X) { const s = rnd() * (src.length - G) | 0, g = new Float32Array(G); for (let i = 0; i < G; i++) g[i] = src[s + i] * Math.sqrt(Math.min(1, i / X, (G - i) / X)); mix(f, g, t / SR, .9 + rnd() * .3, rnd() * .8 - .4); }
  for (let c = 0; c < 2; c++) { const h = new Float32Array(f[0].length); for (let i = 0; i < h.length; i++) h[i] = nz(); lp(lp(h, 180), 300); for (let i = 0; i < h.length; i++) f[c][i] += h[i] * .5; }
  const m = L * SR; save('ambience/fire_loop', f.map(a => { const y = a.slice(0, m); for (let i = 0; i < SR; i++) { const w = i / SR; y[i] = y[i] * Math.sqrt(w) + a[m + i] * Math.sqrt(1 - w); } return y; }), .7, true);
};
jobs.stage3 = () => {
  const wh = (d, env, fc) => { const o = new Float32Array(d * SR | 0); let y = 0, z = 0; for (let i = 0; i < o.length; i++) { const t = i / SR, a = 1 - Math.exp(-TAU * fc(t) / SR); y += a * (nz() - y); z += a * (y - z); o[i] = z * env(t); } return o; };
  const fx = (n, s, peak, fn, rv = .2) => { const b = buf(s); fn(b); save('effects/' + n, rv ? reverb(b, .6, .6, rv) : b, peak); };
  const L = 4, d = buf(L); mix(d, hp(wh(L, () => 1, () => 1700), 500), 0, .8); for (let k = 0; k < 90; k++) mix(d, noiseHit(.01, 300, 1500, 8000), rnd() * (L - .02), .2 + rnd() * .6, rnd() - .5); save('effects/smoke_draw', d, .35, true);
  fx('smoke_exhale', 2.2, .5, b => mix(b, hp(wh(2, t => Math.min(1, t * 8) * Math.exp(-t * 1.9), t => 700 + 900 * Math.exp(-t * 2)), 200), 0, 2));
  fx('beer_pour', 2.2, .5, b => { mix(b, hp(wh(1.9, t => Math.min(1, t * 12) * Math.min(1, (1.9 - t) * 6), t => 900 + 500 * t), 250), 0, 1.3); for (let k = 0; k < 70; k++) { const t = rnd() * 1.8, f0 = 260 + 420 * t / 1.8 + rnd() * 200; mix(b, mono(.07, u => Math.sin(TAU * (f0 + 900 * u) * u) * Math.exp(-u * 50) * Math.min(1, u * 400)), t, .35, rnd() - .5); } });
  fx('beer_gulp', .7, .5, b => { for (const [t, f0] of [[.03, 170], [.27, 140]]) mix(b, mono(.2, u => Math.sin(TAU * (f0 + 700 * u * u * 8) * u) * Math.sin(Math.PI * u / .2) ** 2), t, 1); mix(b, lp(noiseHit(.12, 30, 200, 1200), 1200), .02, .5); });
  fx('beer_sigh', 1.6, .4, b => { mix(b, hp(wh(1.1, t => Math.sin(Math.PI * Math.min(1, t / 1.1)) ** 1.5, () => 1300), 350), .1, 1.6); });
  fx('roll_paper', 1.7, .4, b => { for (let k = 0; k < 26; k++) mix(b, noiseHit(.03 + rnd() * .05, 40, 1200, 7000), .05 + k * .05 + rnd() * .03, .3 + rnd() * .5, rnd() - .5); [81, 86, 90].forEach((m, i) => mix(b, bell(m, .9), .9 + i * .1, .12)); });
  fx('item_take', .6, .35, b => { mix(b, noiseHit(.05, 60, 300, 2500), .02, 1); mix(b, wh(.4, t => Math.sin(Math.PI * t / .4), () => 900), 0, .8); });
  fx('item_return', 1.2, .35, b => { mix(b, wh(.7, t => Math.sin(Math.PI * t / .7) ** 2, t => 500 + 1200 * t), 0, 1.2); [88, 83].forEach((m, i) => mix(b, bell(m, .7), .25 + i * .12, .2)); });
  fx('pipe_pack', 1.1, .4, b => { for (let k = 0; k < 14; k++) mix(b, noiseHit(.05, 60, 500, 3500), .05 + k * .05, .4 + rnd() * .5, rnd() - .5); mix(b, noiseHit(.05, 60, 150, 900), .85, 1.4); });
  fx('shape_unlocked', 3.4, .55, b => [62, 69, 74, 78, 81, 86, 90].forEach((m, i) => mix(b, bell(m, 2.6), i * .11, .4, i * .25 - .7)), .7);
  fx('smoke_thread', 2.4, .5, b => [76, 83, 88, 95].forEach((m, i) => mix(b, bell(m, 1.8), i * .06, .4, i * .4 - .6)), .6);
  fx('brass_bell', 5, .6, b => { mix(b, bell(79, 4.6), 0, 1); mix(b, bell(79.08, 4.4), 0, .6, .5); mix(b, bell(91, 2.4), 0, .25); }, .6);
};
jobs.stage4 = () => {
  // Wind: band-passed noise whose pitch and strength wander, with a faint whistle. All wander periods divide the loop.
  const L = 20, X = 2, n = (L + X) * SR | 0, b = buf(L + X);
  for (let c = 0; c < 2; c++) { let y = 0, z = 0, lo = 0, r1 = 0, r2 = 0; for (let i = 0; i < n; i++) { const t = i / SR, u = TAU * t / L, g = .55 + .25 * Math.sin(2 * u + c) + .2 * Math.sin(5 * u + 1.3 + c * .7), fc = 260 + 520 * g, a = 1 - Math.exp(-TAU * fc / SR), x = nz(); y += a * (x - y); z += a * (y - z); lo += .006 * (z - lo);
      const f = 430 + 170 * Math.sin(3 * u) + 90 * Math.sin(7 * u + 2), w = TAU * f / SR, q = .9985, s = x * .02 + 2 * q * Math.cos(w) * r1 - q * q * r2; r2 = r1; r1 = s; b[c][i] = (z - lo) * g * 2.2 + s * .035 * g * g; } }
  const m = L * SR; save('ambience/wind_loop', b.map(a => { const y = a.slice(0, m); for (let i = 0; i < X * SR; i++) { const w = i / (X * SR); y[i] = y[i] * Math.sqrt(w) + a[m + i] * Math.sqrt(1 - w); } return y; }), .6, true);
  const h = buf(4.2), o = new Float32Array(1.6 * SR | 0); let y = 0, z = 0; for (let i = 0; i < o.length; i++) { const t = i / SR, a = 1 - Math.exp(-TAU * (400 + 1500 * t) / SR); y += a * (nz() - y); z += a * (y - z); o[i] = z * Math.sin(Math.PI * t / 1.6) ** 2; }
  mix(h, o, 0, 1.6); mix(h, noiseHit(.05, 70, 200, 2500), .06, 1.2); mix(h, noiseHit(.06, 60, 150, 1800), 1.25, 1.6); [62, 69, 74, 81, 76, 88].forEach((k, i) => mix(h, bell(k, 2), .35 + i * .16, .28, i * .3 - .75)); for (let k = 0; k < 90; k++) mix(h, noiseHit(.01, 400, 2500, 9000), .3 + rnd() * 1.8, .12 * rnd(), rnd() - .5); save('effects/hourglass_flip', reverb(h, .9, .75, .5), .6);
};
jobs.stage5 = () => {
  // A quill: short scratchy strokes in small groups, on paper. Loops.
  const L = 6, b = buf(L); let t = .02;
  while (t < L - .3) { for (let k = 0, m = 2 + rnd() * 5 | 0; k < m && t < L - .25; k++) { const d = .05 + rnd() * .11, n = d * SR | 0, o = new Float32Array(n), f = 1800 + rnd() * 2600; let y = 0, z = 0; for (let i = 0; i < n; i++) { const u = i / n, a = 1 - Math.exp(-TAU * f * (.7 + .6 * u) / SR); y += a * (nz() - y); z += .12 * (y - z); o[i] = (y - z) * Math.sin(Math.PI * u) ** .7 * (.55 + .45 * Math.sin(TAU * (90 + 60 * u) * i / SR)); } mix(b, o, t, .5 + rnd() * .5, rnd() * .3 - .15); t += d + .012 + rnd() * .04; } t += .06 + rnd() * .16; }
  save('effects/quill', reverb(b, .5, .4, .15).map(x => lp(x, 6500)), .45, true);
  save('effects/quill_note', b.map(x => { const y = x.slice(0, 1.3 * SR | 0), e = .25 * SR; for (let i = 0; i < e; i++) y[y.length - 1 - i] *= i / e; return lp(y, 6000); }), .4);
};
jobs.stage6 = () => {
  const osc = fn => (p, t) => fn(p, t), soft = osc((p) => Math.sin(p) + .25 * Math.sin(2 * p) + .08 * Math.sin(3 * p));
  const loop = (name, len, peak, wet, fc, fn) => { const b = buf(len + 10); fn(b); const r = wrap(reverb(b, 1.7, .88, wet, fc), len); r.forEach(x => hp(x, 32)); save(name, r, peak, true); };
  const pads = (b, len, chords, g, fn = soft, over = 4) => { const d = len / chords.length; chords.forEach((c, i) => c.forEach((n, k) => { for (const det of [-.06, .07]) mix(b, tone(n + det, d + over, over, over, fn), i * d, g / c.length, (k % 3 - 1) * .5); })); };
  const wh = (d, env, fc) => { const o = new Float32Array(d * SR | 0); let y = 0, z = 0; for (let i = 0; i < o.length; i++) { const t = i / SR, a = 1 - Math.exp(-TAU * fc(t) / SR); y += a * (nz() - y); z += a * (y - z); o[i] = z * env(t); } return o; };
  const drop = (f0, f1, d) => mono(d, t => { const u = t / d; return Math.sin(TAU * (f0 * t + (f1 - f0) * t * u / 2)) * Math.exp(-u * 5) * Math.min(1, t * 400); });
  const fx = (n, s, peak, fn, rv = .3) => { const b = buf(s); fn(b); save('effects/' + n, reverb(b, .9, .7, rv), peak); };
  // Moon Caps: a cave. Deep slow notes, far drips.
  loop('ambience/trip_wisecaps', 24, .6, 1.6, 2200, b => { pads(b, 24, [[38, 45, 50, 57], [34, 46, 53, 58], [36, 43, 52, 55]], 1); for (let k = 0; k < 17; k++) { const f = hz([74, 77, 81, 84, 86][rnd() * 5 | 0]); mix(b, drop(f, f * 1.5, .22), rnd() * 24, .10 + rnd() * .1, rnd() * 1.6 - .8); } });
  // Star Tincture: glassy and high, with a slow choir under it.
  loop('ambience/trip_star_tincture', 28, .55, 1.8, 4200, b => { pads(b, 28, [[50, 57, 64, 69], [55, 62, 66, 71], [52, 59, 62, 69], [57, 61, 64, 71]], 1); for (let k = 0; k < 40; k++) mix(b, bell([81, 83, 86, 88, 90, 93, 95, 98][rnd() * 8 | 0], 4), rnd() * 28, .025 + rnd() * .05, rnd() * 1.8 - .9); });
  // Toad Nectar, replaced by the job venom; drawn here only so that later sounds keep their random numbers. Delete the files it writes.
  // A warm pond. The furniture supplies the melody.
  loop('ambience/trip_toad_nectar', 28, .5, 1, 1800, b => { pads(b, 28, [[36, 43], [33, 45], [29, 41], [31, 43]], 1); for (let k = 0; k < 26; k++) { const t = rnd() * 27, f = 90 + rnd() * 60; mix(b, lp(mono(.35, u => Math.sin(TAU * f * u) * (.5 + .5 * Math.sin(TAU * 34 * u)) * Math.sin(Math.PI * u / .35) ** 2), 900), t, .16, rnd() * 1.6 - .8); mix(b, drop(320 + rnd() * 300, 900, .09), rnd() * 27, .06, rnd() * 1.6 - .8); } });
  // Prism Tabs: a turning music box over shimmering fifths.
  loop('ambience/trip_prism_tabs', 24, .55, 1.3, 4600, b => { pads(b, 24, [[45, 52, 59, 64], [41, 52, 57, 67], [48, 55, 59, 66], [43, 50, 59, 69]], .9, (p, t) => Math.sin(p + .8 * Math.sin(p * 2.002) * (.5 + .5 * Math.sin(TAU * t * .21)))); const m = [76, 83, 88, 81, 90, 83, 78, 88, 71, 79, 86, 83]; for (let k = 0; k < 64; k++) mix(b, bell(m[k * 5 % 12], 2.2), k * .375, .05 + .04 * (k % 3 === 0), Math.sin(k * .7) * .8); });
  // One sung "mm" on C3. Its partials all divide the loop.
  { const L = 4, b = buf(L), f = Math.round(hz(48) * L) / L, F = [[1, 1], [2, .62], [3, .26], [4, .13], [5, .07], [6, .04], [8, .02]]; for (let c = 0; c < 2; c++) for (let i = 0; i < b[c].length; i++) { const t = i / SR, v = .35 * Math.sin(TAU * 4.75 * t + c * .4); let s = 0; for (const [k, g] of F) s += g * Math.sin(TAU * f * k * t + v * k * .5 + k * 1.3 + c * .3 * k); b[c][i] = s * (1 + .08 * Math.sin(TAU * 4.75 * t)); } save('voices/hum', [b[0].map((x, i) => (x + b[1][i]) / 2)], .5, true); }
  // The orb: a finger on the rim of a glass.
  { const L = 8, b = buf(L); for (let c = 0; c < 2; c++) for (const [m, g, w] of [[45, .8, 1], [57, .6, 2], [64, .3, 3], [76, .12, 5]]) { const f = Math.round(hz(m) * L) / L; for (const df of [0, 1 / L * w]) for (let i = 0; i < b[c].length; i++) { const t = i / SR; b[c][i] += g * .5 * Math.sin(TAU * (f + df) * t + c * w); } } save('ambience/orb_hum', b, .5, true); }
  fx('vision_shift', 3.4, .5, b => { mix(b, hp(wh(1.8, t => Math.sin(Math.PI * t / 1.8) ** 2, t => 400 + 2600 * Math.sin(Math.PI * t / 1.8)), 300), 0, 1.6); [69, 76, 81, 88].forEach((m, i) => mix(b, bell(m, 2.4), .3 + i * .19, .16, i * .4 - .6)); }, .8);
  fx('trip_wisecaps', 1.8, .5, b => { for (const t of [.02, .3, .55, .78]) { mix(b, noiseHit(.09, 40, 300, 2600), t + rnd() * .02, 1); for (let k = 0; k < 5; k++) mix(b, noiseHit(.02, 180, 900, 5000), t + rnd() * .1, .5); } mix(b, drop(170, 110, .25), 1.1, .8); });
  fx('trip_star_tincture', 2.6, .5, b => { [0, .24, .5].forEach((t, i) => { mix(b, drop(700 + i * 160, 1500 + i * 260, .13), t, .7); mix(b, bell(86 + i * 5, 1.8), t + .03, .3, i * .5 - .5); }); mix(b, drop(180, 120, .2), .95, .6); }, .7);
  fx('trip_toad_nectar', 2.2, .5, b => { for (const [t, f] of [[.02, 150], [.3, 128], [.62, 100]]) mix(b, mono(.24, u => Math.sin(TAU * (f + 2200 * u * u) * u) * Math.sin(Math.PI * u / .24) ** 2), t, 1); mix(b, lp(mono(.5, u => Math.sin(TAU * 96 * u) * (.5 + .5 * Math.sin(TAU * 27 * u)) * Math.sin(Math.PI * u / .5) ** 1.5), 700), 1.15, .9); });
  fx('trip_prism_tabs', 2.6, .5, b => { mix(b, noiseHit(.02, 260, 1500, 9000), .02, .8); mix(b, hp(wh(1.4, t => Math.min(1, t * 5) * Math.exp(-t * 2.2), t => 2500 + 4500 * t), 1500), .1, .9); [76, 79, 83, 88, 91, 95].forEach((m, i) => mix(b, bell(m, 1.7), .25 + i * .09, .16, i * .34 - .85)); }, .7);
};
jobs.stage7 = () => {
  // A throat: a rough buzz pushed through a few moving resonances. f(u) is the pitch in Hz, F(u) lists [Hz, bandwidth, gain]; u runs from 0 to 1.
  const voice = throat, L = lerp, path = (pts, u) => { const x = u * (pts.length - 1), i = Math.min(pts.length - 2, Math.floor(x)), k = x - i, e = k * k * (3 - 2 * k); return L(pts[i], pts[i + 1], e); };
  const out = (n, s, peak, fn, rv = .12, loop) => { const b = buf(s); fn(b); const w = reverb(b, .5, .5, rv); save(n, [w[0].map((x, i) => (x + w[1][i]) / 2)], peak, loop); };
  // The skull's voice is made by the job skull, below. Its first voice is still drawn here, unsaved, so the voices after it keep their random numbers.
  for (let k = 0; k < 6; k++) skulls.old(k);
  // The toad: low, wide and wet.
  [['o', 'u'], ['a', 'o'], ['u', 'o'], ['o', 'a'], ['e', 'o'], ['a', 'u']].forEach(([x, y], k) => out('voices/toad_' + (k + 1), .4, .55, b =>
    mix(b, voice(.27 + .03 * (k % 3), u => (62 + 7 * (k % 4)) * (1.1 - .2 * u), between(x, y, .74, [70, 100, 200], [1, .55, .15]), { breath: .06, rough: .09, sub: .45, a: .03, r: .09 }), 0, 1)));
  out('voices/toad_croak', 1.0, .55, b => mix(b, voice(.75, u => 74 + 22 * u, u => [[L(330, 560, u), 70, 1], [L(900, 1150, u), 120, .5], [2100, 200, .1]], { rough: .05, sub: .6, a: .06, r: .12, shape: u => .35 + .65 * Math.abs(Math.sin(Math.PI * u * 9)) }), 0, 1), .25);
  // The raven: knocks, clucks and one proper caw.
  [0, 1, 2, 3, 4, 5].forEach(k => out('voices/raven_' + (k + 1), .3, .5, b => { const p = 240 + 45 * (k % 3); if (k % 3 === 2) { for (const t of [0, .07]) mix(b, mono(.06, u => Math.sin(TAU * (900 - 2600 * u) * u) * Math.exp(-u * 60)), t, 1); } else mix(b, voice(.13 + .03 * (k % 2), u => p * (1.15 - .35 * u), u => [[L(1050, 850, u), 160, 1], [L(1900, 1600, u), 200, .7], [3100, 260, .3]], { breath: .5, rough: .22, sub: .3, r: .05 }), 0, 1); }, .2));
  out('voices/raven_caw', 2.4, .6, b => { [0, .62].forEach((t, k) => mix(b, voice(.42 + .06 * k, u => path([330, 390, 300], u), u => [[path([900, 1250, 950], u), 150, 1], [path([1700, 2100, 1700], u), 200, .8], [3200, 300, .35]], { breath: .7, rough: .28, sub: .35, a: .02, r: .14 }), t, 1)); }, .5);
  // The cat.
  out('voices/cat_meow', 1.1, .5, b => mix(b, voice(.72, u => path([430, 640, 600, 390], u), u => [[path([330, 950, 900, 480], u), 110, 1], [path([2100, 1500, 1350, 950], u), 150, .7], [3300, 260, .25]], { breath: .08, rough: .015, a: .06, r: .18, shape: u => Math.sin(Math.PI * Math.min(1, u * 1.1 + .05)) ** .6 }), 0, 1), .2);
  out('voices/cat_chirp', .6, .45, b => mix(b, voice(.34, u => path([420, 560, 820], u), u => [[path([500, 700, 900], u), 120, 1], [path([1500, 1700, 2000], u), 160, .6], [3200, 260, .2]], { breath: .06, rough: .02, a: .02, r: .08, shape: u => .55 + .45 * Math.sin(TAU * 26 * u * .34) }), 0, 1), .2);
  { // Purring: in, out, in, out. Whole pulses per breath, so it loops.
    const S = 3.2, b = buf(S), n = b[0].length, o = new Float32Array(n * 2); let y = 0, z = 0; for (let i = 0; i < n * 2; i++) { const t = (i % n) / SR, h = t % 1.6, inn = h < .75, u = inn ? h / .75 : (h - .75) / .85, rate = inn ? 28 : 24.7058824, w = (inn ? h * 28 : (h - .75) * rate) % 1, p = Math.exp(-w * 7) * (1 - Math.exp(-w * 60)); y += .10 * (nz() - y); z += (inn ? .075 : .055) * (y - z); o[i] = (z * 3 + .10 * Math.sin(TAU * (inn ? 92 : 78) * w / rate)) * p * Math.sin(Math.PI * Math.min(1, Math.max(0, u))) ** .45; }
    save('voices/cat_purr', [o.slice(n)], .55, true); }
  // Effects.
  const wh = (d, env, fc) => { const o = new Float32Array(d * SR | 0); let y = 0, z = 0; for (let i = 0; i < o.length; i++) { const t = i / SR, a = 1 - Math.exp(-TAU * fc(t) / SR); y += a * (nz() - y); z += a * (y - z); o[i] = z * env(t); } return o; };
  out('effects/wing_flap', .4, .4, b => mix(b, wh(.24, t => Math.sin(Math.PI * t / .24) ** 1.5, t => 1500 - 4200 * t), 0, 1));
  out('effects/raven_peck', .25, .35, b => { mix(b, noiseHit(.03, 180, 700, 5000), 0, 1); mix(b, mono(.08, u => Math.sin(TAU * 1450 * u) * Math.exp(-u * 70)), 0, .4); });
  out('effects/crumbs', .9, .35, b => { for (let k = 0; k < 26; k++) mix(b, noiseHit(.02, 220, 1200, 6500), .02 + rnd() ** 1.5 * .6, .3 + rnd() * .6); });
  out('effects/chalk', .8, .3, b => { for (const [t, d] of [[0, .13], [.17, .09], [.3, .2]]) mix(b, hp(wh(d, u => Math.sin(Math.PI * u / d) ** .6 * (.6 + .4 * Math.sin(TAU * 130 * u)), () => 4200), 1500), t, 1); });
  out('effects/letter', .9, .35, b => { for (let k = 0; k < 16; k++) mix(b, hp(wh(.06 + rnd() * .08, u => Math.exp(-u * 26), () => 2500 + rnd() * 3500), 700), rnd() * .5, .3 + rnd() * .6); });
  out('effects/trinket', 2.4, .45, b => [81, 86, 93].forEach((m, i) => mix(b, bell(m, 1.7), i * .09, .4)), .5);
  out('effects/cat_paw', .3, .3, b => mix(b, wh(.16, t => Math.sin(Math.PI * t / .16) ** 2, t => 900 + 5000 * t), 0, 1));
  out('effects/cat_land', .4, .5, b => { mix(b, mono(.2, u => Math.sin(TAU * (95 - 160 * u) * u) * Math.exp(-u * 24)), 0, 1); mix(b, noiseHit(.05, 60, 100, 700), 0, .8); });
  fx7('effects/plant_bloom', 4.6, .5, b => { [62, 66, 69, 74, 78, 81, 86, 90, 93].forEach((m, i) => mix(b, bell(m, 3), i * .17, .3, i * .2 - .8)); mix(b, wh(2, t => Math.sin(Math.PI * t / 2) ** 2, t => 500 + 900 * t), 0, .5); });
  { // Water from a can: many small drops over a soft hiss.
    const S = 3, b = buf(S + .4); mix(b, hp(wh(S + .4, () => .35, () => 2600), 500), 0, 1); for (let k = 0; k < 210; k++) { const f = 500 + rnd() * 1500; mix(b, mono(.05, u => Math.sin(TAU * (f + f * 9 * u) * u) * Math.exp(-u * 70) * Math.min(1, u * 900)), rnd() * S, .12 + rnd() * .3, rnd() - .5); }
    const w = b.map(x => { const y = x.slice(0, S * SR), k = .4 * SR; for (let i = 0; i < k; i++) y[i] = y[i] * Math.sqrt(i / k) + x[S * SR + i] * Math.sqrt(1 - i / k); return y; }); save('effects/water_pour', [w[0].map((x, i) => (x + w[1][i]) / 2)], .4, true); }
};
const fx7 = (n, s, peak, fn) => { const b = buf(s); fn(b); save(n, reverb(b, .9, .75, .5), peak); };
jobs.stage8 = () => {
  const out = (n, s, peak, fn, rv = .2, size = .7) => { const b = buf(s); fn(b); const w = reverb(b, size, .6, rv); save('effects/' + n, [w[0].map((x, i) => (x + w[1][i]) / 2)], peak); };
  const wh = (d, env, fc) => { const o = new Float32Array(d * SR | 0); let y = 0, z = 0; for (let i = 0; i < o.length; i++) { const t = i / SR, a = 1 - Math.exp(-TAU * fc(t) / SR); y += a * (nz() - y); z += a * (y - z); o[i] = z * env(t); } return o; };
  // A course of the lute: two strings a hair apart, the soft knock of the finger, and a wooden body.
  const course = (m, d, g = 1) => { const o = new Float32Array(d * SR | 0), a = pluck(m, d, .42), c = pluck(m + .045, d, .36), f = 1 - Math.exp(-TAU * 190 / SR); let y = 0, z = 0; for (let i = 0; i < o.length; i++) { const x = a[i] + .7 * c[i]; y += f * (x - y); z += f * (y - z); o[i] = g * (x + 1.1 * (y - z)); } return o; };
  [57, 60, 62, 64, 67, 69, 72, 74].forEach((m, k) => out('lute_' + (k + 1), 3.6, .5, b => { mix(b, course(m, 3.2 - k * .12), .002, 1); mix(b, lp(noiseHit(.03, 160, 200, 2200), 1500), 0, .12); }, .22));
  // The Toad's Waltz, 24 seconds: 16 bars of three beats at 120 a minute. Bass on one, chords on two and three, a music box above.
  { const b = buf(28), beat = .5, bass = [45, 48, 43, 45, 45, 48, 40, 45], chord = [[57, 60, 64], [60, 64, 67], [55, 62, 67], [57, 60, 64], [57, 62, 69], [60, 64, 69], [56, 59, 64], [57, 60, 64]];
    const tune = [[76, 0, 74], [72, 0, 0], [74, 72, 67], [69, 0, 0], [69, 72, 76], [79, 0, 76], [74, 71, 68], [69, 0, 0], [81, 0, 79], [76, 0, 72], [74, 76, 79], [76, 0, 0], [81, 79, 76], [79, 76, 72], [71, 74, 68], [69, 0, 81]];
    for (let i = 0; i < 16; i++) { const t = i * 3 * beat, fade = i < 14 ? 1 : .8; mix(b, lp(pluck(bass[i % 8], 1.6, .3), 900), t, 1.1 * fade); for (const k of [1, 2]) chord[i % 8].forEach((n, j) => mix(b, pluck(n, .8, .35), t + k * beat + j * .012, .26 * fade, .3)); tune[i].forEach((n, k) => { if (n) { mix(b, bell(n + 12, 1.6), t + k * beat, .2 * fade, -.2); mix(b, course(n, 1.4), t + k * beat, .22 * fade, -.2); } }); }
    const w = reverb(b, 1, .75, .5, 3200); save('effects/toads_waltz', [w[0].map((x, i) => (x + w[1][i]) / 2)], .5); }
  out('fire_yawn', 4.4, .5, b => { mix(b, wh(3.6, t => Math.min(1, t / 1.0) ** 2 * Math.exp(-Math.max(0, t - 1.1) * 1.1), t => 260 + 900 * Math.exp(-((t - 1.05) ** 2) * 3)), 0, 3); mix(b, lp(mono(2.6, t => Math.sin(TAU * (150 * t - 14 * t * t)) * Math.sin(Math.PI * Math.min(1, t / 2.6)) ** 2 * (.7 + .3 * Math.sin(TAU * 5 * t))), 500), .7, .25); });
  out('nap_thud', 1.2, .6, b => { mix(b, mono(.35, u => Math.sin(TAU * (82 - 70 * u) * u) * Math.exp(-u * 15)), 0, 1.4); mix(b, noiseHit(.08, 45, 80, 900), 0, 1.2); mix(b, pluck(45, .9, .2), .02, .35); mix(b, noiseHit(.05, 70, 100, 700), .19, .5); });
  out('star_chime', 2.6, .4, b => { mix(b, bell(81, 2.2), 0, .5); mix(b, bell(93.05, 1.2), .004, .12); }, .7, 1.2);
  out('constellation', 5.5, .5, b => [57, 64, 69, 72, 76, 81, 84, 88, 93].forEach((m, i) => { mix(b, bell(m, 3.6), i * .13, .3); if (i < 4) mix(b, tone(m, 3.2, .5, 1.8, p => Math.sin(p) + .2 * Math.sin(2 * p)), .2, .16); }), .8, 1.4);
  out('telescope_slide', .9, .35, b => { mix(b, hp(wh(.42, t => Math.sin(Math.PI * t / .42) ** 1.2, t => 1500 + 1800 * t), 700), 0, 1); mix(b, noiseHit(.03, 160, 700, 4500), .4, .9); mix(b, bell(88, .4), .4, .06); });
  out('small_knock', .8, .4, b => { for (const t of [0, .17, .34]) { mix(b, mono(.07, u => Math.sin(TAU * 620 * u) * Math.exp(-u * 75)), t, 1); mix(b, noiseHit(.015, 280, 700, 4000), t, .5); } });
  out('small_door', .9, .35, b => { let p = 0; mix(b, mono(.55, t => { p += (190 + 160 * t / .55 + 30 * Math.sin(31 * t)) / SR; const s = p % 1; return Math.exp(-s * 9) * Math.sin(TAU * s * 5) * Math.sin(Math.PI * t / .55); }), 0, .6); mix(b, noiseHit(.03, 150, 500, 3500), .56, .7); });
  out('small_applause', 3.4, .3, b => { for (let k = 0; k < 74; k++) { const t = rnd() * 2.7; mix(b, noiseHit(.02, 210, 1800, 8500), t, (.3 + .7 * rnd()) * Math.sin(Math.PI * Math.min(1, t / 2.8 + .12))); } mix(b, mono(.35, u => Math.sin(TAU * (1500 * u + 900 * u * u)) * Math.sin(Math.PI * u / .35)), 1.7, .16); });
};
// The kitchen.
jobs.kitchen = () => {
  const out = (n, s, peak, fn, rv = .15, size = .6) => { const b = buf(s); fn(b); const w = reverb(b, size, .6, rv); save('effects/' + n, [w[0].map((x, i) => (x + w[1][i]) / 2)], peak); };
  const loop = (n, len, over, peak, x) => { const y = x.slice(0, len * SR | 0), o = over * SR | 0; for (let i = 0; i < o; i++) { const k = i / o; y[i] = x[i] * Math.sqrt(k) + x[(len * SR | 0) + i] * Math.sqrt(1 - k); } save('effects/' + n, [y], peak, true); };
  { // two soft notes with breath around them, never quite steady
    const n = 5 * SR | 0, o = new Float32Array(n), air = hp(lp(mono(5, () => nz()), 3600), 1500); let p = 0, q = 0, w = 0;
    for (let i = 0; i < n; i++) { const t = i / SR; w += .0006 * (nz() * 14 - w); p += (1190 + 9 * Math.sin(TAU * 5.2 * t) + 5 * w) / SR; q += (1497 + 11 * Math.sin(TAU * 4.7 * t + 1) + 5 * w) / SR; o[i] = (.55 * Math.sin(TAU * p) + .28 * Math.sin(TAU * q)) * (.86 + .14 * Math.sin(TAU * 1.3 * t)) + air[i] * .8; }
    loop('kettle_whistle', 4, .8, .3, o); }
  { // simmering
    const n = 5 * SR | 0, o = lp(mono(5, () => nz() * .5), 420); for (let k = 0; k < 150; k++) { const at = rnd() * (n - 3000) | 0, f = 260 + rnd() * 520, g = .06 + rnd() * .16; for (let i = 0; i < 2600; i++) { const t = i / SR; o[at + i] += g * Math.sin(TAU * (f * t + f * 2.4 * t * t)) * Math.sin(Math.PI * i / 2600) ** 2; } }
    loop('kettle_simmer', 4, .8, .35, o); }
  out('tea_sip', .9, .3, b => { const x = mono(.42, t => nz() * Math.sin(Math.PI * t / .42) ** 1.6 * (.6 + .4 * Math.sin(TAU * 38 * t))); mix(b, hp(lp(x, 3200), 900), 0, 1.2); mix(b, mono(.12, u => Math.sin(TAU * (250 * u - 500 * u * u)) * Math.sin(Math.PI * u / .12)), .52, .5); });
  out('tea_tin', .8, .32, b => { mix(b, noiseHit(.04, 130, 1200, 5000), 0, .7); mix(b, bell(83, .35), .01, .16); for (let k = 0; k < 14; k++) mix(b, noiseHit(.015, 260, 1800, 6500), .14 + rnd() * .28, .15 + rnd() * .22); });
  out('cabinet_door', 1.1, .3, b => { let p = 0; mix(b, mono(.6, t => { p += (120 + 70 * t / .6 + 14 * Math.sin(23 * t)) / SR; const s = p % 1; return Math.exp(-s * 8) * Math.sin(TAU * s * 4) * Math.sin(Math.PI * t / .6); }), 0, .45); mix(b, noiseHit(.05, 90, 200, 1800), .66, .8); mix(b, mono(.1, u => Math.sin(TAU * 170 * u) * Math.exp(-u * 40)), .66, .6); });
};
// Walking into things.
jobs.bumps = () => {
  const out = (n, s, peak, fn, rv = .12, size = .5) => { const b = buf(s); fn(b); const w = reverb(b, size, .55, rv); save('effects/' + n, [w[0].map((x, i) => (x + w[1][i]) / 2)], peak); };
  const thud = (f, drop, dec, len) => mono(len, u => Math.sin(TAU * (f * u - drop * u * u)) * Math.exp(-u * dec) * Math.min(u * 400, 1));
  out('bump_wood', .7, .34, b => { mix(b, thud(118, 90, 22, .3), 0, 1); mix(b, lp(noiseHit(.09, 60, 180, 1500), 1200), 0, .6); mix(b, thud(150, 60, 30, .2), .11, .3); });
  out('bump_soft', .6, .3, b => { mix(b, thud(84, 60, 18, .32), 0, 1); mix(b, lp(noiseHit(.2, 24, 80, 700), 600), 0, .7); });
  out('bump_clay', .7, .32, b => { mix(b, thud(165, 50, 34, .2), 0, .9); mix(b, bell(67, .16), .004, .18); for (let k = 0; k < 9; k++) mix(b, noiseHit(.012, 300, 1200, 5000), .05 + rnd() * .25, .10); });
  out('bump_metal', .9, .28, b => { mix(b, thud(130, 70, 26, .25), 0, .8); for (let k = 0; k < 7; k++) mix(b, bell(74 + rnd() * 9, .2), .01 + k * k * .010 + rnd() * .01, .14 * (1 - k * .1)); });
  out('bump_glass', 1, .26, b => { mix(b, thud(120, 70, 26, .25), 0, .8); for (let k = 0; k < 10; k++) mix(b, bell(91 + rnd() * 12, .16), .015 + k * .042 + rnd() * .02, .15 * (1 - k * .085)); });
  out('bump_lute', 2.2, .24, b => { mix(b, thud(140, 70, 26, .25), 0, .7); for (const [m, t] of [[50, .02], [57, .05], [62, .07], [65, .1]]) mix(b, lp(pluck(m, 1.8, .3), 1800), t, .22); }, .2, .8);
};
// Slow random wobble around 0, about as large as 1, changing at roughly hz times a second.
const wobble = (n, hz) => { const x = new Float32Array(n); for (let i = 0; i < n; i++) x[i] = nz(); lp(lp(x, hz), hz); let s = 0; for (const v of x) s += v * v; s = Math.sqrt(s / n) || 1; return x.map(v => v / s); };
// Resampled for a pitch, as the game's pitch_scale does.
const pitched = (x, k) => { const o = new Float32Array(Math.floor(x.length / k)); for (let i = 0; i < o.length; i++) { const q = i * k, a = Math.floor(q); o[i] = x[a] * (1 - q + a) + (x[a + 1] || 0) * (q - a); } return o; };

// The draw on a pipe or joint: air sucked through the stem, past the tongue and teeth, with the ember crackling.
// It starts softly, the mouth closes a little as the breath fills, and from LOOP on it repeats while the button is held.
jobs.inhale = () => {
  const LOOP = 2.8, LEN = 4, X = .6, d = LOOP + LEN + X, n = Math.ceil(d * SR) + 1, fill = 2.6;
  const flow = wobble(n, 2.2), flutter = wobble(n, 9), spark = wobble(n, 40);
  const air = new Float32Array(n);
  for (let i = 0; i < n; i++) { const t = i / SR, on = Math.min(1, t / .28); air[i] = nz() * on * on * (3 - 2 * on) * (1 + .16 * flow[i] + .05 * flutter[i]); }
  const pull = i => Math.min(1, i * d / fill);
  // Lips and tongue make the hiss narrow and a little sung. Little below 350 Hz, which is where wind lives.
  ring(air, u => { const s = pull(u); return [[lerp(620, 880, s), 230, 1], [lerp(1300, 1650, s), 260, .75], [lerp(2450, 2700, s), 380, .4], [1980, 55, .1], [4300, 1500, .16]]; });
  hp(hp(air, 350), 350);
  // The ember: a faint sizzle and small, uneven crackles, brighter as the draw pulls through it.
  const ember = new Float32Array(n), hiss = hp(hp(new Float32Array(n).map(() => nz()), 5200), 5200);
  for (let i = 0; i < n; i++) ember[i] = hiss[i] * .05 * (.7 + .3 * spark[i]) * Math.min(1, i / SR / .5);
  for (let t = .15; t < d; t += -Math.log(1 - rnd()) / 26) { const c = noiseHit(.002 + rnd() * .006, 900 + rnd() * 900, 1400 + rnd() * 1200, 9000), g = (.08 + rnd() ** 4 * .7) * Math.min(1, t / .6); for (let i = 0; i < c.length && t * SR + i < n; i++) ember[(t * SR | 0) + i] += c[i] * g; }
  const all = air.map((v, i) => v + ember[i] * 3.2);
  const y = all.slice(0, (LOOP + LEN) * SR | 0), a = LOOP * SR | 0, b = (LOOP + LEN) * SR | 0, o = X * SR | 0;
  for (let i = 0; i < o; i++) { const k = i / o; y[a + i] = all[a + i] * Math.sqrt(k) + all[b + i] * Math.sqrt(1 - k); }
  save('effects/smoke_draw', [y], .28, LOOP);
};

// The skull. It has no lungs and no tongue; each voice makes six syllables.
const skulls = {
  // Low, slow and round, as if from inside a jar, with a soft knock of the jaw.
  hollow: k => {
    const [x, y] = [['o', 'a'], ['a', 'u'], ['u', 'o'], ['e', 'o'], ['a', 'o'], ['o', 'e']][k], p = 94 + 7 * (k % 3), d = .2 + .03 * (k % 2), b = new Float32Array(.36 * SR | 0);
    const v = throat(d, u => p * (1.04 - .1 * u), between(x, y, .9, [90, 120, 200], [.7, .8, .3]), { breath: .1, rough: .05, sub: .12, a: .02, r: .08 });
    const D = .0046 * SR | 0; let s = 0; for (let i = 0; i < v.length; i++) { s += .35 * ((v[i - D] || 0) - s); v[i] += s * .45; }
    hp(hp(v, 170), 170);
    const knock = mono(.04, t => Math.sin(TAU * 1150 * t) * Math.exp(-t * 170) + .3 * Math.sin(TAU * 2470 * t) * Math.exp(-t * 260));
    const add = (src, at, g) => { for (let i = 0; i < src.length && at + i < b.length; i++) b[at + i] += src[i] * g; };
    add(knock, 0, .2); add(lp(v, 3200), .006 * SR | 0, 1); if (k % 2) add(knock, (d + .012) * SR | 0, .14);
    return b;
  },
  // A dry whisper through the teeth, no voice at all, and the teeth themselves.
  whisper: k => {
    const [x, y] = [['a', 'o'], ['e', 'a'], ['o', 'i'], ['i', 'e'], ['a', 'e'], ['u', 'a']][k], d = .15 + .025 * (k % 3), b = new Float32Array(.3 * SR | 0);
    const v = ring(mono(d, () => nz()), between(x, y, 1.05, [120, 150, 240], [1, .75, .4]));
    for (let i = 0; i < v.length; i++) { const t = i / SR; v[i] *= Math.min(1, t / .025) * Math.min(1, (d - t) / .07) * (.85 + .15 * Math.sin(TAU * 31 * t)); }
    const add = (src, at, g) => { for (let i = 0; i < src.length && at + i < b.length; i++) b[at + i] += src[i] * g; };
    if (k % 3 === 0) add(hp(hp(mono(.055, t => nz() * Math.sin(Math.PI * t / .055)), 4500), 4500), 0, .5);
    if (k % 3 === 1) add(noiseHit(.018, 220, 2500, 8000), 0, .7);
    add(hp(v, 400), (k % 3 === 0 ? .04 : .012) * SR | 0, 1);
    add(mono(.02, t => Math.sin(TAU * 2900 * t) * Math.exp(-t * 400)), (d + .03) * SR | 0, .12);
    return b;
  },
  // Bone on bone: each syllable a small hollow knock with a hint of a vowel, like the jaw doing the talking.
  clack: k => {
    const [x, y] = [['o', 'a'], ['a', 'e'], ['u', 'o'], ['e', 'i'], ['a', 'o'], ['o', 'u']][k], f = [330, 370, 415, 440, 494, 554][(k * 4) % 6], b = new Float32Array(.24 * SR | 0);
    const tok = mono(.16, t => (Math.sin(TAU * f * t) * Math.exp(-t * 32) + .35 * Math.sin(TAU * f * 2.92 * t) * Math.exp(-t * 70) + .12 * Math.sin(TAU * f * 5.4 * t) * Math.exp(-t * 120)) * Math.min(1, t * 2000));
    const v = throat(.12, u => f / 2 * (1.03 - .06 * u), between(x, y, 1, [90, 120, 200], [1, .6, .2]), { breath: .15, rough: .04, a: .01, r: .06 });
    const add = (src, at, g) => { for (let i = 0; i < src.length && at + i < b.length; i++) b[at + i] += src[i] * g; };
    add(tok, 0, 1); add(noiseHit(.008, 500, 1200, 6000), 0, .5); add(v, .004 * SR | 0, .45);
    return b;
  },
  // The first voice, nasal with a click of teeth, for comparison.
  old: k => {
    const [x, y] = [['a', 'o'], ['e', 'a'], ['o', 'u'], ['i', 'e'], ['a', 'e'], ['u', 'a']][k], p = 128 + 14 * (k % 3), b = buf(.3);
    mix(b, noiseHit(.02, 260, 1800, 7000), 0, .5); mix(b, hp(throat(.17 + .02 * (k % 2), u => p * (1.06 - .14 * u), between(x, y, 1.12, [60, 80, 120], [.8, .9, .5]), { breath: .2, rough: .05 }), 180), .008, 1); if (k % 2) mix(b, noiseHit(.02, 300, 1500, 6000), .19, .35);
    return b[0];
  },
};
const skullRoom = (x, rv = .2) => { const w = reverb([x, x.slice()], .5, .5, rv); return [w[0].map((v, i) => (v + w[1][i]) / 2)]; };
// node audio.js skull assets/audio <voice>: puts that voice in the game.
jobs.skull = () => { const name = process.argv[4] || 'hollow'; for (let k = 0; k < 6; k++) save('voices/skull_' + (k + 1), skullRoom(skulls[name](k)), .5); };
// node audio.js skull_try <folder>: every voice's syllables, and two sentences in each as the game speaks them (pace 7).
jobs.skull_try = () => {
  for (const [name, make] of Object.entries(skulls)) {
    const syl = [0, 1, 2, 3, 4, 5].map(make), b = new Float32Array(7 * SR | 0);
    for (const [start, len, ask, breaths] of [[.2, 2.6, false, [.45]], [3.6, 2.2, true, [.6]]]) {
      for (let t = 0, last = -1; t < len; t += (.8 + .4 * rnd()) / 7) {
        const along = t / len; if (breaths.some(p => Math.abs(along - p) < .03)) { t += .12; continue; }
        let s; do s = rnd() * 6 | 0; while (s === last); last = s;
        const tune = ask ? .96 + .16 * along : 1.06 - .12 * along, x = pitched(syl[s], tune * (.95 + .1 * rnd())), at = (start + t) * SR | 0;
        for (let i = 0; i < x.length && at + i < b.length; i++) b[at + i] += x[i];
      }
    }
    save('skull_' + name, skullRoom(b), .5);
  }
};
// The magic lantern, its sheet and its cord, and a large meteor going over.
jobs.lantern = () => {
  const out = (n, s, peak, fn, rv = .15, size = .6) => { const b = buf(s); fn(b); const w = reverb(b, size, .6, rv); save('effects/' + n, [w[0].map((x, i) => (x + w[1][i]) / 2)], peak); };
  const wh = (d, env, fc) => { const o = new Float32Array(d * SR | 0); let y = 0, z = 0; for (let i = 0; i < o.length; i++) { const t = i / SR, a = 1 - Math.exp(-TAU * fc(t) / SR); y += a * (nz() - y); z += a * (y - z); o[i] = z * env(t); } return o; };
  const cloth = (b, t0, len, up) => { for (let t = 0; t < len; t += .055 + rnd() * .03) mix(b, wh(.13, u => Math.sin(Math.PI * u / .13) ** 1.4, () => 500 + 900 * (up ? t / len : 1 - t / len) + rnd() * 500), t0 + t, .7 + rnd() * .5); for (let t = 0; t < len; t += .09) mix(b, noiseHit(.02, 260, 900, 4200), t0 + t, .16); };
  out('sheet_down', 1.9, .34, b => { mix(b, noiseHit(.03, 180, 500, 3500), 0, .6); cloth(b, .05, 1.05, false); mix(b, mono(.3, u => Math.sin(TAU * (95 * u - 60 * u * u)) * Math.exp(-u * 17)), 1.12, 1.1); mix(b, noiseHit(.05, 80, 200, 1800), 1.12, .5); });
  out('sheet_up', 1.6, .3, b => { cloth(b, .02, .95, true); mix(b, noiseHit(.04, 120, 400, 3000), 1.0, .9); mix(b, mono(.12, u => Math.sin(TAU * 320 * u) * Math.exp(-u * 45)), 1.0, .5); });
  out('lantern_on', 2.2, .32, b => { mix(b, noiseHit(.02, 240, 900, 6000), 0, 1); mix(b, bell(79, .5), .01, .14); mix(b, wh(1.4, t => Math.sin(Math.PI * Math.min(1, t / 1.4)) ** 2, t => 300 + 900 * t), .08, .9); for (let k = 0; k < 11; k++) mix(b, noiseHit(.012, 420, 1500, 6500), .16 + 1.2 * (1 - (1 - k / 11) ** 1.7), .20); [74, 81, 86].forEach((m, i) => mix(b, bell(m, 1.3), .35 + i * .14, .10)); }, .3);
  out('lantern_off', 1.1, .3, b => { mix(b, noiseHit(.02, 240, 700, 5000), 0, 1); mix(b, wh(.5, t => Math.exp(-t * 8), t => 1400 * Math.exp(-t * 5) + 200), .02, .9); mix(b, bell(69, .5), .02, .12); });
  out('meteor', 5, .4, b => { mix(b, hp(wh(3, t => Math.min(1, t / .7) ** 2 * Math.exp(-Math.max(0, t - .9) * 1.9), t => 2600 * Math.exp(-t * .9) + 260), 180), 0, 2); for (let k = 0; k < 60; k++) mix(b, noiseHit(.01, 420, 2200, 8000), .3 + rnd() ** 1.4 * 2, .05 + rnd() * .1); mix(b, mono(2.4, u => Math.sin(TAU * (64 * u - 6 * u * u)) * Math.sin(Math.PI * Math.min(1, u / 2.4)) ** 2), 1.0, .5); }, .7, 1.4);
};
// Toad Venom: the swallow, the rising tone that carries the wizard out, and the place beyond.
jobs.venom = () => {
  const ease = x => { x = Math.max(0, Math.min(1, x)); return x * x * (3 - 2 * x); };
  // Taken: two wet croaks and a far-off roll of thunder.
  { const b = buf(3.2); for (const [t, f] of [[.02, 130], [.34, 104]]) mix(b, lp(mono(.32, u => Math.sin(TAU * (f + 900 * u * u) * u) * (.6 + .4 * Math.sin(TAU * 31 * u)) * Math.sin(Math.PI * u / .32) ** 2), 1400), t, 1);
    const r = new Float32Array(2.2 * SR | 0); for (let i = 0; i < r.length; i++) r[i] = nz() * Math.sin(Math.PI * i / r.length) ** 2; mix(b, lp(lp(r, 120), 160), .8, 6); save('effects/trip_toad_venom', reverb(b, .9, .75, .5), .5); }
  // The onset, 34 s: soft partials that climb two octaves, fine crackle like cellophane, and at 21 s the far side.
  { const L = 34, T = 21, b = buf(L); for (let c = 0; c < 2; c++) for (const [k, g, d] of [[1, 1, 0], [1.5, .6, .4], [2.005, .5, .9], [3.01, .22, 1.7], [4.02, .10, 2.2]]) { let ph = c * .7 + d; for (let i = 0; i < b[c].length; i++) { const t = i / SR, x = Math.min(1, t / T), f = 92 * 2 ** (2.1 * x * x) * k * (1 + .0025 * Math.sin(TAU * (.31 + .07 * k) * t + c)); ph += f / SR; const e = ease(t / 6) * (.25 + .75 * x) * (1 - ease((t - T + .4) / 5)); b[c][i] += Math.sin(TAU * ph) * g * e * .22 * (1 + .25 * Math.sin(TAU * (3 + 5 * x) * t + k)); } }
    for (let k = 0; k < 900; k++) { const t = T * Math.sqrt(rnd()); mix(b, noiseHit(.006 + rnd() * .008, 600, 2500, 9000), t, .05 * ease(t / 12), rnd() * 1.8 - .9); }
    mix(b, lp(mono(4, u => Math.sin(TAU * (58 * u + 9 * (1 - Math.exp(-u * 3)))) * Math.exp(-u * 1.1) * Math.min(1, u * 14)), 300), T - .1, .8);
    [57, 64, 69, 73, 76, 81, 85, 88, 93].forEach((m, i) => mix(b, bell(m, 5), T + i * .17, .10, i * .2 - .8)); save('effects/venom_onset', reverb(b, 1.4, .86, .7, 4000).map(x => hp(x, 32)), .5); }
  // Beyond, 40 s, looped: a very wide choir, glass that never repeats itself, and somebody small talking.
  { const L = 40, b = buf(L + 10), choir = (p, t) => Math.sin(p + .55 * Math.sin(p * 1.001 + t * .5)) + .4 * Math.sin(2 * p) + .18 * Math.sin(3 * p + Math.sin(t * .8)) + .08 * Math.sin(5 * p);
    [[33, 45, 52, 61, 64, 71], [38, 45, 54, 57, 64, 69], [35, 47, 54, 59, 66, 73], [40, 47, 56, 59, 64, 71]].forEach((c, i) => c.forEach((n, k) => { for (const det of [-.07, .06]) mix(b, tone(n + det, 15, 5, 5, choir), i * 10, .17, (k % 3 - 1) * .6); }));
    const S = [69, 71, 73, 76, 78, 81, 83, 85, 88, 90, 93]; for (let k = 0; k < 110; k++) { const t = k * L / 110; mix(b, bell(S[(k * 7 + (k >> 3)) % S.length], 2.6), t, .022 + .02 * (k % 5 === 0), Math.sin(k * .43) * .9); }
    for (let k = 0; k < 13; k++) { let t = rnd() * 38; const pan = rnd() * 1.6 - .8, n = 3 + rnd() * 5 | 0, base = 420 + rnd() * 380; for (let j = 0; j < n; j++) { const d = .07 + rnd() * .09, f0 = base * (1 + rnd() * .7), f1 = base * (1 + rnd() * .7), w = 5 + rnd() * 9; mix(b, lp(mono(d, u => Math.sin(TAU * (f0 * u + (f1 - f0) * u * u / d / 2) + 1.6 * Math.sin(TAU * w * 14 * u)) * Math.sin(Math.PI * u / d) ** 2), 2600), t, .06, pan); t += d + .02 + rnd() * .05; } }
    const r = wrap(reverb(b, 1.8, .89, 1.5, 3600), L); r.forEach(x => hp(x, 32)); save('ambience/trip_toad_venom', r, .55, true); }
};
// The cat's purr, from two CC0 recordings in dev/purr_src (see ASSETS.md): lively, then sleepy, joined into one loop.
// They were made with the microphone in the fur, all bass, so the upper purr is lifted and given overtones.
jobs.purr = () => {
  const rd = f => { const b = fs.readFileSync(path.join(__dirname, 'purr_src', f)); let p = 12; while (b.toString('latin1', p, p + 4) !== 'data') p += 8 + b.readUInt32LE(p + 4); const n = b.readUInt32LE(p + 4) >> 1, k = 44100 / SR, o = new Float32Array(n / k | 0); for (let i = 0; i < o.length; i++) { const q = i * k, a = q | 0, s = j => b.readInt16LE(p + 8 + 2 * Math.min(j, n - 1)) / 32768; o[i] = s(a) + (q - a) * (s(a + 1) - s(a)); } return o; };
  const shape = x => {
    hp(hp(x, 32), 32); for (let k = 0; k < 3; k++) lp(x, 1500);
    const e = Math.sqrt(x.reduce((a, v) => a + v * v, 0) / x.length), over = x.map(v => Math.tanh(1.8 * v / e + .6) - .537), mid = hp(hp(x.slice(), 260), 260), top = hp(over, 170);
    const y = x.map((v, i) => .55 * v / e + 3.2 * mid[i] / e + .55 * top[i]); for (let k = 0; k < 2; k++) lp(y, 1300);
    const r = Math.sqrt(y.reduce((a, v) => a + v * v, 0) / y.length); return y.map(v => v / r); };
  const parts = ['purractive.wav', 'purrsleepy.wav'].map(f => shape(rd(f))), F = .22 * SR | 0, g = [1, .8], len = parts.reduce((a, x) => a + x.length - F, 0), o = new Float32Array(len); let at = 0;
  parts.forEach((x, k) => { for (let i = 0; i < x.length; i++) o[(at + i) % len] += g[k] * x[i] * Math.sin(Math.PI / 2 * Math.min(1, i / F, (x.length - 1 - i) / F)); at += x.length - F; });
  save('voices/cat_purr', [o], .6, true);
};
// The wand, and what it does to the fire. Nothing here rings: only air, sparks and the recorded hearth.
jobs.wand = () => {
  // Pieces of the real fire (CC0, see ASSETS.md) from the loop.
  const w = fs.readFileSync('assets/audio/ambience/fire_loop.wav'), C = w.readUInt16LE(22), N = (w.readUInt32LE(40) / 2 / C) | 0, fire = (at, d, env) => { const o = new Float32Array(d * SR | 0), s0 = at * SR | 0; for (let i = 0; i < o.length; i++) o[i] = w.readInt16LE(44 + ((s0 + i) % N) * C * 2) / 32768 * env(i / SR); return o; };
  const ease = x => { x = Math.max(0, Math.min(1, x)); return x * x * (3 - 2 * x); };
  // Moving air: noise through a resonance that follows the speed of what moves.
  const air = (d, env, fc, q = 1.1) => { const o = new Float32Array(d * SR | 0); let low = 0, band = 0; for (let i = 0; i < o.length; i++) { const t = i / SR, f = 2 * Math.sin(Math.PI * Math.min(fc(t), SR / 6.5) / SR); low += f * band; const high = nz() - low - band / q; band += f * high; o[i] = band * env(t); } return o; };
  const out = (n, s, peak, fn, rv = .12, size = .5) => { const b = buf(s); fn(b); const r = reverb(b, size, .6, rv); r.forEach(x => { hp(x, 30); const e = .05 * SR | 0; for (let i = 0; i < e; i++) x[x.length - 1 - i] *= i / e; }); save('effects/' + n, r, peak); };
  const hump = (t, a, m, z) => t < m ? ease((t - a) / (m - a)) : 1 - ease((t - m) / (z - m));
  const sparks = (b, from, to, count, g) => { for (let k = 0; k < count; k++) { const u = rnd(); mix(b, noiseHit(.004 + rnd() * .012, 260 + rnd() * 500, 1100, 5000 + rnd() * 6000), from + (to - from) * u ** .8, g * (.25 + rnd() ** 3), rnd() * .8 - .4); } };
  // Times match SPARK_POSES in player/wand.gd: out by .36, back by .62, flick at .71.
  out('wand_spark', 1.7, .5, b => {
    mix(b, air(.4, t => .35 * hump(t, 0, .2, .4), t => 420 + 500 * t), 0, 1, .3);
    sparks(b, .28, .72, 46, .30); mix(b, air(.46, t => .16 * ease(t / .4), t => 2600 + 2600 * t, 2), .26, 1, .2);
    mix(b, air(.24, t => 1.5 * hump(t, 0, .10, .24), t => 700 + 2300 * hump(t, 0, .10, .24), 1.6), .60, 1, .15);
    // The spark is spat out and hisses away.
    mix(b, noiseHit(.03, 130, 500, 5000), .705, 1.1); mix(b, mono(.12, u => Math.sin(TAU * (190 * u - 420 * u * u)) * Math.exp(-u * 32)), .705, .8);
    mix(b, hp(air(.75, t => .55 * Math.exp(-t * 4.5), t => 4200 * Math.exp(-t * 1.4) + 900, 1.4), 700), .71, 1); sparks(b, .72, 1.25, 22, .22);
  });
  // The kindling takes, the draught thumps, and the hearth is burning.
  out('fire_ignite', 3.6, .72, b => {
    sparks(b, 0, .4, 30, .5); mix(b, hp(air(.45, t => .7 * hump(t, 0, .1, .45), t => 2400 - 1500 * t), 500), 0, .8);
    mix(b, lp(air(1.5, t => hump(t, 0, .34, 1.5) ** 1.6, t => 130 + 420 * hump(t, 0, .34, 1.2), .8), 1400), .1, 4.2);
    mix(b, mono(.8, u => Math.sin(TAU * (62 * u + 16 * (1 - Math.exp(-u * 9)))) * Math.min(1, u * 22) * Math.exp(-u * 5.5)), .30, 1.15);
    { const L = 3.2; let ph = 0; mix(b, lp(mono(L, u => { ph += (11 + 5 * Math.sin(u * 5)) / SR; return nz() * (.5 + .5 * Math.sin(TAU * ph)) * hump(u, 0, .4, 1.7); }), 330), .2, 2.6); }
    for (const [at, pan] of [[3.1, -.4], [11.7, .4]]) mix(b, fire(at, 3.3, t => hump(t, 0, .5, 3.3)), .2, 1.9, pan);
    sparks(b, .35, 1.5, 70, .85);
  }, .1);
  // Times match the twirl in player/wand.gd: two and a half rounds from .26 to 1.28, each quicker, then the push at 1.39.
  out('wand_gust', 2.3, .55, b => {
    mix(b, air(.36, t => .3 * hump(t, 0, .18, .36), t => 420 + 500 * t), 0, 1, .3);
    for (let k = 0; k < 5; k++) { const at = .26 + 1.02 * ((k + .5) / 5) ** (1 / 1.45), len = .36 - .045 * k, g = .45 + .16 * k; mix(b, air(len, t => g * hump(t, 0, len * .5, len) ** 1.4, t => (430 + 130 * k) * (1 + .9 * hump(t, 0, len * .5, len)), 1.7), at - len / 2, 1, k % 2 ? .55 : -.55); }
    mix(b, air(1.2, t => .30 * ease(t / 1.1) ** 2, t => 260 + 500 * t), .26, 1);
    mix(b, lp(air(.95, t => 2.6 * hump(t, 0, .16, .95) ** 1.3, t => 240 + 1000 * hump(t, 0, .14, .8), .9), 2600), 1.32, 1.3);
  });
  // The gust arrives, the flames flap, and what is left ticks and smokes.
  out('fire_snuff', 3.2, .62, b => {
    mix(b, lp(air(1.0, t => hump(t, 0, .1, 1.0) ** 1.2, t => 220 + 700 * Math.exp(-t * 4), .8), 1800), 0, 3);
    { let ph = 0; mix(b, lp(mono(.75, u => { ph += (15 + 16 * u) / SR; return nz() * Math.max(0, Math.sin(TAU * ph)) ** 1.5 * Math.exp(-u * 3.2); }), 520), .03, 5.5); }
    mix(b, fire(6.2, .8, t => Math.exp(-t * 5)), 0, 1.6); mix(b, mono(.3, u => Math.sin(TAU * (75 * u - 60 * u * u)) * Math.min(1, u * 60) * Math.exp(-u * 13)), .02, .8);
    mix(b, hp(air(1.9, t => .30 * ease(t / .3) * Math.exp(-t * 2.0), t => 3600 * Math.exp(-t * .6) + 700), 900), .45, 1);
    sparks(b, 0, .4, 26, .5); for (let k = 0; k < 13; k++) mix(b, noiseHit(.005, 500, 1800, 7000), .75 + 2.0 * rnd() ** 1.3, .25 * (.4 + rnd()), rnd() - .5);
  }, .12);
  // Water on a fire: a hard hiss that sinks.
  out('fire_douse', 3.2, .55, b => {
    mix(b, hp(air(2.8, t => Math.min(1, t * 14) * (.75 * Math.exp(-t * 3) + .35 * Math.exp(-t * 1.1)) * (.85 + .15 * Math.sin(TAU * 9 * t)), t => 5200 * Math.exp(-t * .8) + 900, .8), 700), 0, 1.6);
    sparks(b, 0, .8, 50, .5); mix(b, fire(9, .6, t => Math.exp(-t * 6)), 0, 1.3);
  });
};
// The ward across the arch. No bells here either: air, a wet film, and a low drum of a doorway.
jobs.ward = () => {
  const ease = x => { x = Math.max(0, Math.min(1, x)); return x * x * (3 - 2 * x); }, hump = (t, a, m, z) => t < m ? ease((t - a) / (m - a)) : 1 - ease((t - m) / (z - m));
  const air = (d, env, fc, q = 1.1) => { const o = new Float32Array(d * SR | 0); let low = 0, band = 0; for (let i = 0; i < o.length; i++) { const t = i / SR, f = 2 * Math.sin(Math.PI * Math.min(fc(t), SR / 6.5) / SR); low += f * band; const high = nz() - low - band / q; band += f * high; o[i] = band * env(t); } return o; };
  const make = (d, fn) => { const o = new Float32Array(d * SR | 0); for (let i = 0; i < o.length; i++) o[i] = fn(i / SR); return o; };
  const out = (n, s, peak, fn, rv = .12, size = .5) => { const b = buf(s); fn(b); const r = reverb(b, size, .6, rv); r.forEach(x => { hp(x, 30); const e = .05 * SR | 0; for (let i = 0; i < e; i++) x[x.length - 1 - i] *= i / e; }); save('effects/' + n, r, peak); };
  // A wet film being drawn: many tiny stick-slips, like a thumb on glass, blurred into one breath.
  const film = (d, env, f0, f1) => { let ph = 0; return make(d, t => { const k = t / d; ph += (f0 + (f1 - f0) * k + 14 * Math.sin(TAU * 5.3 * t)) / SR; return (Math.sin(TAU * ph) + .4 * Math.sin(TAU * ph * 2.01)) * (.55 + .45 * nz()) * env(t); }); };
  const drip = (f, dec) => { let ph = 0; return make(.09, t => { ph += f * (1 + 7 * t) / SR; return Math.sin(TAU * ph) * Math.min(1, t * 900) * Math.exp(-t * dec); }); };
  // Times match WARD_POSES in player/wand.gd: out by .34, the arch from .38 to 1.42, the push at 1.69.
  out('wand_ward', 2.6, .5, b => {
    mix(b, air(.4, t => .35 * hump(t, 0, .2, .4), t => 420 + 500 * t), 0, 1, .3);
    const up = t => Math.sin(Math.PI * Math.min(1, t / 1.1));
    mix(b, air(1.15, t => .75 * hump(t, 0, .5, 1.15), t => 380 + 900 * up(t), 2.2), .34, 1);
    mix(b, film(1.2, t => .13 * hump(t, 0, .6, 1.2), 196, 294), .34, 1); mix(b, hp(air(1.2, t => .22 * hump(t, 0, .7, 1.2), t => 2400 + 2600 * up(t), 1.6), 1500), .34, 1);
    mix(b, air(.4, t => 1.5 * hump(t, 0, .13, .4), t => 420 + 1300 * hump(t, 0, .13, .4), 1.3), 1.58, 1.1);
  });
  out('wand_poke', 1.3, .5, b => {
    mix(b, air(.36, t => .35 * hump(t, 0, .18, .36), t => 420 + 500 * t), 0, 1, .3);
    mix(b, air(.24, t => 1.2 * hump(t, 0, .1, .24), t => 600 + 1700 * hump(t, 0, .1, .24), 1.6), .46, 1, .1);
  });
  // The film runs out to the stone and pulls tight; the doorway hums once.
  out('ward_spread', 2.8, .55, b => {
    mix(b, air(1.3, t => 1.1 * hump(t, 0, .35, 1.3), t => 320 + 1500 * ease(t / 1.1), 1.5), 0, 1.1);
    mix(b, film(1.35, t => .22 * hump(t, 0, .5, 1.35), 130, 262), .02, 1); mix(b, hp(air(1.2, t => .35 * hump(t, 0, .8, 1.2), t => 1800 + 3600 * t, 1.4), 1200), 0, 1);
    mix(b, make(1.7, t => (Math.sin(TAU * (74 * t + 1.6 * (1 - Math.exp(-t * 9)))) + .35 * Math.sin(TAU * 111.5 * t)) * Math.min(1, t * 14) * Math.exp(-t * 3.1)), 1.0, .95);
  }, .16, .7);
  // A soap bubble, two meters across: a slap, a gulp of air, and drops on the sill.
  out('ward_pop', 1.9, .62, b => {
    mix(b, noiseHit(.03, 170, 500, 7000), 0, 1.5); { let ph = 0; mix(b, make(.22, t => { ph += (150 + 420 * Math.exp(-t * 38)) / SR; return Math.sin(TAU * ph) * Math.min(1, t * 1500) * Math.exp(-t * 24); }), 0, 1.5); }
    mix(b, air(.55, t => 1.2 * hump(t, 0, .05, .55), t => 1500 * Math.exp(-t * 5) + 260, 1), .01, 1);
    for (let k = 0; k < 26; k++) mix(b, drip(700 + rnd() * 1500, 60 + rnd() * 50), .06 + 1.2 * rnd() ** 1.7, .16 * (.25 + rnd()), rnd() * 1.6 - .8);
  }, .14, .6);
  // Whum.
  out('ward_cross', 1.6, .55, b => {
    mix(b, make(1.4, t => { const w = 1 + .25 * Math.sin(TAU * 6.2 * t) * Math.exp(-t * 2); return (Math.sin(TAU * (68 * t + 1.1 * Math.sin(TAU * 1.3 * t))) + .4 * Math.sin(TAU * 137 * t)) * w * hump(t, 0, .14, 1.4) ** 1.5; }), 0, 1);
    mix(b, lp(air(.9, t => .9 * hump(t, 0, .16, .9), t => 280 + 500 * hump(t, 0, .16, .9), 1.2), 1600), 0, 1); mix(b, film(.7, t => .08 * hump(t, 0, .15, .7), 240, 180), 0, 1);
  }, .16, .7);
};
// The small spells: a spark for a wick or a stove, a flick that puts it out. Air, sparks and the recorded hearth, no bells.
jobs.embers = () => {
  const w = fs.readFileSync('assets/audio/ambience/fire_loop.wav'), C = w.readUInt16LE(22), N = (w.readUInt32LE(40) / 2 / C) | 0, fire = (at, d, env) => { const o = new Float32Array(d * SR | 0), s0 = at * SR | 0; for (let i = 0; i < o.length; i++) o[i] = w.readInt16LE(44 + ((s0 + i) % N) * 2 * C) / 32768 * env(i / SR); return o; };
  const ease = x => { x = Math.max(0, Math.min(1, x)); return x * x * (3 - 2 * x); }, hump = (t, a, m, z) => t < m ? ease((t - a) / (m - a)) : 1 - ease((t - m) / (z - m));
  const air = (d, env, fc, q = 1.1) => { const o = new Float32Array(d * SR | 0); let low = 0, band = 0; for (let i = 0; i < o.length; i++) { const t = i / SR, f = 2 * Math.sin(Math.PI * Math.min(fc(t), SR / 6.5) / SR); low += f * band; const high = nz() - low - band / q; band += f * high; o[i] = band * env(t); } return o; };
  const make = (d, fn) => { const o = new Float32Array(d * SR | 0); for (let i = 0; i < o.length; i++) o[i] = fn(i / SR); return o; };
  const out = (n, s, peak, fn, rv = .1, size = .4) => { const b = buf(s); fn(b); const r = reverb(b, size, .55, rv); r.forEach(x => { hp(x, 30); const e = .05 * SR | 0; for (let i = 0; i < e; i++) x[x.length - 1 - i] *= i / e; }); save('effects/' + n, r, peak); };
  const sparks = (b, from, to, count, g) => { for (let k = 0; k < count; k++) { const u = rnd(); mix(b, noiseHit(.004 + rnd() * .010, 300 + rnd() * 500, 1300, 5000 + rnd() * 6000), from + (to - from) * u ** .8, g * (.25 + rnd() ** 3), rnd() * .8 - .4); } };
  // Times match EMBER_POSES in player/wand.gd: out by .26, up by .40, the tap at .49.
  out('wand_ember', 1.3, .36, b => {
    mix(b, air(.3, t => .3 * hump(t, 0, .15, .3), t => 460 + 500 * t), 0, 1, .3); sparks(b, .2, .5, 20, .2);
    mix(b, air(.2, t => .9 * hump(t, 0, .08, .2), t => 700 + 1800 * hump(t, 0, .08, .2), 1.6), .40, 1, .15);
    mix(b, noiseHit(.02, 200, 700, 5000), .485, .5); mix(b, hp(air(.7, t => .3 * Math.exp(-t * 3.6), t => 3600 * Math.exp(-t * 1.2) + 900, 1.4), 900), .49, 1); sparks(b, .5, 1.05, 12, .14);
  });
  // Times match PINCH_POSES: out by .26, the stroke from .36 to .50.
  out('wand_pinch', 1.0, .36, b => {
    mix(b, air(.3, t => .3 * hump(t, 0, .15, .3), t => 460 + 500 * t), 0, 1, .3);
    mix(b, air(.34, t => 1.1 * hump(t, 0, .1, .34), t => 1700 * Math.exp(-t * 5) + 380, 1.4), .34, 1);
  });
  // A wick: a breath of flame that settles at once.
  out('wick_light', 1.1, .4, b => {
    sparks(b, 0, .12, 9, .4); mix(b, lp(air(.6, t => 1.1 * hump(t, 0, .07, .6), t => 260 + 700 * hump(t, 0, .07, .5), .9), 1700), 0, 1.4);
    mix(b, fire(4.4, .9, t => hump(t, 0, .1, .9)), .04, .8);
  });
  out('wick_out', 1.4, .34, b => {
    mix(b, lp(air(.35, t => hump(t, 0, .05, .35), t => 900 * Math.exp(-t * 7) + 240, 1), 2000), 0, 1.4);
    mix(b, hp(air(1.1, t => .22 * ease(t / .1) * Math.exp(-t * 3.4), t => 4200 * Math.exp(-t * .8) + 900), 1500), .08, 1); sparks(b, .1, .8, 5, .16);
  });
  // The stove: the spark goes through the bars, the draught in the iron box takes it, the door ticks as it warms.
  out('stove_light', 2.8, .55, b => {
    sparks(b, 0, .3, 18, .5); mix(b, noiseHit(.03, 150, 700, 3500), 0, .35);
    mix(b, lp(air(1.1, t => hump(t, 0, .2, 1.1) ** 1.5, t => 170 + 380 * hump(t, 0, .2, .9), 1.5), 1000), .04, 3.0);
    mix(b, make(.6, t => Math.sin(TAU * (84 * t + 1.2 * (1 - Math.exp(-t * 11)))) * Math.min(1, t * 26) * Math.exp(-t * 7)), .14, .9);
    for (const [at, pan] of [[3.1, -.3], [11.7, .3]]) mix(b, lp(fire(at, 2.5, t => hump(t, 0, .35, 2.5)), 3200), .15, 1.5, pan);
    for (const [at, f] of [[.95, 1450], [1.42, 1180], [2.05, 1320]]) mix(b, make(.05, t => (Math.sin(TAU * f * t) + .6 * nz()) * Math.exp(-t * 170)), at, .22);
  });
  // The light on its way from the cord to the lens.
  out('light_leap', 1.3, .34, b => {
    mix(b, hp(air(1.05, t => .8 * hump(t, 0, .55, 1.05), t => 900 + 2600 * hump(t, 0, .6, 1.1), 1.6), 500), 0, 1); sparks(b, .1, .95, 26, .2); mix(b, noiseHit(.03, 160, 500, 4000), .94, .6);
  });
};
// Tea leaf poured from a tin, and the lid of a copper kettle.
jobs.leaves = () => {
  const make = (d, fn) => { const o = new Float32Array(d * SR | 0); for (let i = 0; i < o.length; i++) o[i] = fn(i / SR); return o; };
  const out = (n, s, peak, fn) => { const b = buf(s); fn(b); const r = reverb(b, .35, .5, .08); r.forEach(x => { hp(x, 60); const e = .04 * SR | 0; for (let i = 0; i < e; i++) x[x.length - 1 - i] *= i / e; }); save('effects/' + n, r, peak); };
  // Hundreds of dry flakes, in four shakes, some of them ticking on copper.
  out('leaf_pour', 1.3, .32, b => {
    for (let k = 0; k < 420; k++) { const t = .02 + .86 * rnd(), shake = .35 + .65 * Math.max(0, Math.sin(t * 34)) ** 2; mix(b, noiseHit(.003 + rnd() * .006, 500 + rnd() * 700, 1700, 4500 + rnd() * 5000), t, .28 * shake * (.3 + rnd()), rnd() - .5); }
    for (let k = 0; k < 40; k++) { const f = 900 + rnd() * 900; mix(b, make(.03, t => Math.sin(TAU * f * t) * Math.exp(-t * 210)), .20 + .85 * rnd(), .05 * (.3 + rnd()), rnd() * .6 - .3); }
  });
  const copper = (d, g) => make(d, t => [[740, 1, 26], [1190, .6, 34], [1985, .4, 48], [3120, .2, 70]].reduce((s, [f, a, k]) => s + a * Math.sin(TAU * f * t) * Math.exp(-t * k), 0) * g);
  out('lid_open', .6, .20, b => { mix(b, noiseHit(.07, 40, 900, 4200), 0, .5); mix(b, copper(.25, .35), .05, .7); });
  out('lid_close', .6, .30, b => { mix(b, noiseHit(.012, 260, 300, 3000), 0, .8); mix(b, copper(.3, .6), 0, 1); mix(b, copper(.2, .3), .075, .7); mix(b, copper(.15, .15), .12, .6); });
};
// The fishing rod: cast, reel, bite, whatever arrives, and its way back down. Wood, brass ticks, water and air; no bells.
const kit27 = () => {
  const ease = x => { x = Math.max(0, Math.min(1, x)); return x * x * (3 - 2 * x); }, hump = (t, a, m, z) => t < m ? ease((t - a) / (m - a)) : 1 - ease((t - m) / (z - m));
  const air = (d, env, fc, q = 1.1) => { const o = new Float32Array(d * SR | 0); let low = 0, band = 0; for (let i = 0; i < o.length; i++) { const t = i / SR, f = 2 * Math.sin(Math.PI * Math.min(fc(t), SR / 6.5) / SR); low += f * band; const high = nz() - low - band / q; band += f * high; o[i] = band * env(t); } return o; };
  const out = (n, s, peak, fn, rv = .08, size = .4) => { const b = buf(s); fn(b); const r = reverb(b, size, .5, rv); r.forEach(x => { hp(x, 40); const e = .05 * SR | 0; for (let i = 0; i < e; i++) x[x.length - 1 - i] *= i / e; }); save('effects/' + n, r, peak); };
  const tick = (f, g) => mono(.03, t => (Math.sin(TAU * f * t) + .5 * Math.sin(TAU * f * 2.3 * t) + .5 * nz()) * Math.exp(-t * 230) * g);
  const bubble = (f, d) => mono(d, t => Math.sin(TAU * (f * t + f * 1.1 * t * t / d)) * Math.min(1, t * 300) * Math.exp(-t * 3.5 / d));
  return { ease, hump, air, out, tick, bubble };
};
jobs.fishing = () => {
  const { ease, hump, air, out, tick, bubble } = kit27();
  out('rod_cast', 4.2, .42, b => {
    mix(b, air(.42, t => 1.3 * hump(t, 0, .17, .42), t => 420 + 2100 * hump(t, 0, .18, .42), 1.5), 0, 1, .2);
    // the reel runs, quickly at first
    for (let t = .16, gap = .011; t < 3.6; t += gap) { gap *= 1.018; mix(b, tick(2300 + rnd() * 300, .30 * (1 - ease((t - 1.6) / 2.2))), t, 1, .15); }
    mix(b, hp(air(3.2, t => .16 * hump(t, 0, .3, 3.2), t => 3000 * Math.exp(-t * .5) + 700), 600), .15, 1);
  });
  // loops: exactly eight turns of the handle, each with nine ticks and a creak of wood
  { const len = 3.2, b = buf(len + .2); for (let k = 0; k < 72; k++) mix(b, tick(1750 + 120 * (k % 3), .5 + .2 * (k % 9 === 0)), k * len / 72, 1, .1); for (let k = 0; k < 8; k++) mix(b, lp(noiseHit(.09, 40, 180, 900), 700), k * .4 + .1, .35); save('effects/rod_reel', wrap(b, len), .3, true); }
  // two tugs, wood and a humming line
  out('rod_bite', 2.4, .4, b => {
    for (const [at, g] of [[.02, 1], [.44, .8]]) { mix(b, mono(.3, t => Math.sin(TAU * (120 - 90 * t) * t) * Math.exp(-t * 17)), at, .7 * g); for (let k = 0; k < 6; k++) mix(b, tick(1900 + rnd() * 200, .6 * g), at + .02 + k * .024, 1); }
    let p = 0; mix(b, mono(1.8, t => { p += (196 + 9 * Math.sin(TAU * 5.5 * t)) / SR; return (Math.sin(TAU * p) + .4 * Math.sin(2 * TAU * p) + .2 * Math.sin(5 * TAU * p)) * Math.min(1, t * 20) * Math.exp(-t * 2.4); }), .05, .28);
  });
  out('catch_land', 1.5, .42, b => {
    mix(b, lp(noiseHit(.16, 26, 150, 2400), 2200), 0, 1.2); mix(b, mono(.2, t => Math.sin(TAU * (150 - 160 * t) * t) * Math.exp(-t * 20)), 0, .7);
    for (let k = 0; k < 15; k++) mix(b, bubble(700 + rnd() * 1300, .03 + rnd() * .04), .15 + rnd() ** 1.4 * 1.0, .16 * (.4 + rnd()), rnd() - .5);
  });
  // thrown back into the portal; the splash is the portal's own
  out('catch_thrown', 1.0, .26, b => {
    mix(b, air(.5, t => hump(t, 0, .14, .5), t => 500 + 1500 * hump(t, 0, .16, .5), 1.4), 0, 1.1);
  }, .1, .4);
};
// The hot tub: a loop of bubbles and jets, a splash with a wizard in it, wading, and the duck.
jobs.tub = () => {
  const { hump, air, out, bubble, ease } = kit27();
  { const len = 11, b = buf(len + 1); mix(b, lp(mono(len + 1, t => nz() * (.16 + .03 * Math.sin(TAU * t * 3 / len))), 330), 0, .8, -.2); mix(b, lp(hp(mono(len + 1, t => nz() * (.05 + .02 * Math.sin(TAU * t * 5 / len))), 300), 1500), 0, .5, .3);
    for (let t = 0; t < len; t += .014 + rnd() * .05) mix(b, bubble(170 + rnd() ** 2 * 950, .03 + rnd() * .07), t, .20 * (.25 + rnd()), rnd() * 1.6 - .8); save('effects/tub_bubbles', wrap(b, len), .4, true); }
  out('tub_splash', 3.2, .5, b => {
    mix(b, lp(noiseHit(.9, 5, 160, 3200), 3000), 0, 1.0); mix(b, mono(.5, t => Math.sin(TAU * (92 - 70 * t) * t) * Math.exp(-t * 8)), .01, 1.1); mix(b, bubble(150, .3), .06, 1.1); mix(b, bubble(220, .22), .22, .8);
    for (let k = 0; k < 60; k++) mix(b, bubble(300 + rnd() * 1500, .025 + rnd() * .06), .2 + rnd() ** 1.6 * 2.3, .20 * (.3 + rnd()), rnd() * 1.6 - .8);
    for (let k = 0; k < 26; k++) mix(b, lp(noiseHit(.05, 70, 900, 5000), 4200), .5 + rnd() * 1.2, .10 * rnd(), rnd() - .5);
  }, .12, .4);
  out('tub_wade', 1.5, .36, b => { mix(b, lp(air(.8, t => hump(t, 0, .2, .8), t => 260 + 900 * hump(t, 0, .24, .8), 1.2), 1900), 0, 1); mix(b, bubble(260, .14), .16, .5); for (let k = 0; k < 16; k++) mix(b, bubble(420 + rnd() * 1000, .03 + rnd() * .04), .15 + rnd() * .9, .16 * rnd(), rnd() - .5); });
  // pressed, and let go
  out('duck_squeak', .8, .3, b => { let p = 0; mix(b, mono(.24, t => { p += (760 + 520 * ease(t / .1) - 260 * ease((t - .1) / .14) + 24 * Math.sin(TAU * 31 * t)) / SR; const q = p % 1; return ((q < .34 ? 1 : -.52) * .6 + .5 * Math.sin(TAU * p) + .10 * nz()) * hump(t, 0, .03, .24); }), .02, .8); let r = 0; mix(b, mono(.2, t => { r += (640 + 330 * t / .2) / SR; return (Math.sin(TAU * r) + .4 * Math.sin(2 * TAU * r) + .5 * nz()) * hump(t, 0, .07, .2); }), .34, .3); b.forEach(x => lp(x, 4200)); }, .06, .3);
};
// The dome over the tub: a long breath into a film that swells and closes on the wood; and all that smoke, rolling away.
jobs.dome = () => {
  const { hump, air, out, bubble, ease } = kit27();
  out('dome_spread', 3.0, .46, b => {
    mix(b, air(1.7, t => .9 * hump(t, 0, .9, 1.7), t => 420 + 760 * ease(t / 1.4), 1.5), 0, 1);
    { let p = 0; mix(b, mono(1.8, t => { p += (92 + 120 * ease(t / 1.5) + 9 * Math.sin(TAU * 5.1 * t)) / SR; return (Math.sin(TAU * p) + .3 * Math.sin(2.01 * TAU * p)) * (.7 + .3 * nz()) * hump(t, 0, 1.0, 1.8); }), 0, .30); }
    { let p = 0; mix(b, mono(1.4, t => { p += (68 + 20 * Math.sin(TAU * 4.4 * t) * Math.exp(-t * 2.6)) / SR; return (Math.sin(TAU * p) + .3 * Math.sin(1.5 * TAU * p)) * Math.min(1, t * 20) * Math.exp(-t * 3.2); }), 1.5, .8); }
    for (let k = 0; k < 14; k++) mix(b, bubble(500 + rnd() * 1300, .03 + rnd() * .05), .1 + rnd() * 1.7, .12 * (.3 + rnd()), rnd() - .5);
  }, .16, .6);
  out('dome_cloud', 11, .42, b => {
    for (const [side, f, w] of [[-.6, 1, 1.0], [.6, 1.17, 1.3], [0, .62, .8]]) mix(b, lp(air(10.4, t => .8 * hump(t, 0, 2.4, 10.4) * (.70 + .30 * Math.sin(TAU * w * .33 * t + side * 4)), t => f * (190 + 420 * hump(t, 0, 3.2, 10.4) + 60 * Math.sin(TAU * .4 * w * t)), 1.1), 1500), 0, 1, side);
    let p = 0; mix(b, mono(5, t => { p += (46 - 3 * t) / SR; return Math.sin(TAU * p) * hump(t, 0, 1.6, 5); }), .3, .5);
  }, .2, .9);
};
// The portal: the air tears and water rushes to the edge, a deep loop from behind it, a splash, and it closes like a drain.
jobs.portal = () => {
  const { hump, air, out, bubble, ease } = kit27();
  out('portal_open', 2.6, .46, b => {
    mix(b, air(1.5, t => 1.2 * hump(t, 0, .55, 1.5), t => 180 + 1500 * hump(t, 0, .6, 1.5), 1.2), 0, 1, -.2); mix(b, lp(noiseHit(.12, 30, 200, 3000), 2600), .02, .8);
    let p = 0; mix(b, mono(1.7, t => { p += (62 + 70 * ease(t / .8)) / SR; return (Math.sin(TAU * p) + .35 * Math.sin(2 * TAU * p)) * hump(t, 0, .6, 1.7); }), 0, .55);
    for (let k = 0; k < 46; k++) mix(b, bubble(260 + rnd() * 1200, .03 + rnd() * .07), .35 + rnd() * 1.7, .20 * (.3 + rnd()), rnd() * 1.4 - .7);
  }, .22, .9);
  out('portal_close', 1.7, .4, b => {
    mix(b, air(1.1, t => hump(t, 0, .7, 1.1), t => 1500 - 1250 * ease(t / 1.0), 1.5), 0, 1); for (let k = 0; k < 9; k++) mix(b, bubble(420 - k * 28, .10), .28 + k * .085, .4 + .05 * k, .3 * Math.sin(k)); mix(b, bubble(140, .2), 1.05, 1.1);
  }, .2, .8);
  out('portal_splash', 2.2, .46, b => {
    mix(b, lp(noiseHit(.6, 8, 220, 3600), 3300), 0, .9); mix(b, bubble(230, .18), .03, 1); mix(b, bubble(320, .13), .15, .6);
    for (let k = 0; k < 36; k++) mix(b, bubble(420 + rnd() * 1500, .025 + rnd() * .05), .1 + rnd() ** 1.5 * 1.6, .2 * (.3 + rnd()), rnd() - .5);
  }, .25, .9);
  { const len = 12, b = buf(len + 1); mix(b, lp(mono(len + 1, t => nz() * (.3 + .1 * Math.sin(TAU * t * 2 / len))), 170), 0, 1); for (const [f, g] of [[55, .10], [82.5, .06], [110.1, .03]]) { const w = Math.round(f * len) / len; mix(b, mono(len + 1, t => Math.sin(TAU * w * t) * (.7 + .3 * Math.sin(TAU * t * 3 / len + f))), 0, g, f > 60 ? .5 : -.5); }
    // somebody large, far away
    for (const at of [2.1, 7.4]) { let p = 0; mix(b, mono(2.6, t => { p += (150 + 60 * Math.sin(Math.PI * t / 2.6) - 20 * t) / SR; return Math.sin(TAU * p) * hump(t, 0, 1.1, 2.6); }), at, .035, at > 5 ? .6 : -.4); }
    for (let t = 0; t < len; t += .2 + rnd() * .6) mix(b, bubble(240 + rnd() * 500, .05 + rnd() * .06), t, .035 * (.3 + rnd()), rnd() * 1.6 - .8); save('effects/portal_hum', wrap(b, len), .34, true); }
};
// Somebody arrives in the tower: air drawn in from all sides, a rising whirl, a soft thump as they are there, sparks. No bells.
jobs.arrival = () => {
  const { hump, air, out, ease } = kit27();
  out('wizard_arrives', 3.4, .5, b => {
    for (const [side, f] of [[-.5, 1], [.5, 1.13]]) mix(b, air(2.1, t => .9 * hump(t, 0, 1.45, 2.1) * (.72 + .28 * Math.sin(TAU * (1.4 + 1.1 * t) * t + side * 3)), t => f * (260 + 1500 * ease(t / 1.6)), 1.9), 0, 1, side);
    { let p = 0; mix(b, mono(2.0, t => { p += (70 + 75 * ease(t / 1.7)) / SR; return (Math.sin(TAU * p) + .3 * Math.sin(2 * TAU * p)) * hump(t, 0, 1.4, 2.0); }), 0, .34); }
    { let p = 0; mix(b, mono(.7, t => { p += (52 + 60 * Math.exp(-t * 16)) / SR; return Math.sin(TAU * p) * Math.min(1, t * 90) * Math.exp(-t * 7); }), 1.72, 1.1); }
    mix(b, air(1.3, t => .8 * hump(t, 0, .12, 1.3), t => 1500 * Math.exp(-t * 2.4) + 300, 1.2), 1.72, 1);
    for (let k = 0; k < 70; k++) mix(b, noiseHit(.012, 420 + rnd() * 300, 1800, 8000), .5 + 2.4 * rnd() ** .9, .22 * rnd() ** 2 + .03, rnd() * 1.4 - .7);
  }, .2, .8);
};
// The aquarium: something arrives, a knuckle on the glass, a slosh, and a quiet bubbling loop.
jobs.globe = () => {
  const { hump, air, out, bubble } = kit27();
  out('globe_splash', 2.4, .5, b => {
    mix(b, lp(noiseHit(.5, 9, 250, 3600), 3200), 0, .9); mix(b, bubble(260, .16), .03, 1.1); mix(b, bubble(340, .12), .16, .7);
    for (let k = 0; k < 34; k++) mix(b, bubble(450 + rnd() * 1500, .025 + rnd() * .05), .12 + rnd() ** 1.5 * 1.7, .22 * (.3 + rnd()), rnd() - .5);
  }, .14, .5);
  out('globe_tap', .8, .3, b => { for (const t of [0, .15]) mix(b, mono(.22, u => (Math.sin(TAU * 860 * u) + .5 * Math.sin(TAU * 1490 * u) + .2 * Math.sin(TAU * 2710 * u)) * Math.exp(-u * 34)), t, .8); });
  out('globe_slosh', 1.8, .36, b => { for (const [at, g] of [[0, 1], [.55, .6], [1.05, .35]]) { mix(b, lp(air(.5, t => hump(t, 0, .16, .5), t => 300 + 700 * hump(t, 0, .2, .5), 1.3), 1500), at, g); mix(b, bubble(300 + rnd() * 150, .1), at + .14, .3 * g); } });
  { const len = 9, b = buf(len + 1); mix(b, lp(mono(len + 1, () => nz() * .05), 420), 0, .5); for (let t = .2; t < len; t += .12 + rnd() * .9) { const n = 1 + rnd() * 4 | 0; for (let k = 0; k < n; k++) mix(b, bubble(520 + rnd() * 600 + k * 60, .03 + rnd() * .03), t + k * .07, .3 * (.4 + rnd()), rnd() * .8 - .4); } save('effects/globe_bubbles', wrap(b, len), .3, true); }
};
// The reflection: a tired, slightly nasal version of somebody, close to a pane of glass.
jobs.reflection = () => {
  [['a', 'o'], ['e', 'a'], ['o', 'e'], ['u', 'o'], ['a', 'e'], ['i', 'a']].forEach(([x, y], k) => {
    const p = 116 + 9 * (k % 3), d = .17 + .025 * (k % 2), b = new Float32Array(.32 * SR | 0), v = throat(d, u => p * (1.07 - .13 * u), between(x, y, 1.02, [70, 90, 140], [1, .75, .35]), { breath: .09, rough: .025, a: .02, r: .07 });
    // glass answers a moment later
    const D = .0021 * SR | 0; for (let i = 0; i < b.length; i++) b[i] = (v[i] || 0) + .5 * (v[i - D] || 0) - .22 * (v[i - 3 * D] || 0);
    save('voices/reflection_' + (k + 1), skullRoom(hp(b, 130), .14), .5);
  });
};
// The jar, the egg, and whoever crosses the valley. Glass, shell, straw, air and throats; no bells.
jobs.curios = () => {
  const { hump, air, out } = kit27();
  const glass = (d, g) => mono(d, u => (Math.sin(TAU * 1130 * u) + .5 * Math.sin(TAU * 1870 * u) + .2 * Math.sin(TAU * 3240 * u)) * Math.exp(-u * 42) * g);
  out('jar_tap', .5, .5, b => { for (const t of [0, .14]) mix(b, glass(.18, .8), t, 1); });
  // a breath that rises and stays as a warm hum for a moment
  out('jar_star', 2.6, .22, b => { mix(b, air(1.1, t => hump(t, 0, .5, 1.1), t => 700 + 2600 * t, 5), 0, .5);
    for (const [f, g] of [[294, 1], [441, .6], [588, .35]]) mix(b, mono(2.3, t => Math.sin(TAU * f * t + .4 * Math.sin(TAU * 3.1 * t)) * hump(t, 0, .45, 2.3) ** 1.5), .25, .26 * g, f % 2 ? .3 : -.3); }, .3, .8);
  // two knocks, from the size of whoever is out there
  out('sky_tap', 5.5, .6, b => { for (const t of [0, .62]) { mix(b, mono(1.6, u => Math.sin(TAU * (62 * u - 9 * u * u)) * Math.exp(-u * 3.2) * Math.min(1, u * 160)), t + .02, 1); mix(b, mono(.9, u => Math.sin(TAU * 143 * u) * Math.exp(-u * 7)), t + .02, .4); mix(b, lp(noiseHit(.5, 9, 60, 700), 420), t, .9); } }, .5, 1.1);
  out('egg_rock', 1.7, .55, b => { for (const [t, g] of [[0, 1], [.42, .75], [.85, .5]]) { mix(b, mono(.14, u => Math.sin(TAU * (210 - 260 * u) * u) * Math.exp(-u * 32)), t + .05, .8 * g);
    for (let k = 0; k < 34; k++) mix(b, noiseHit(.004 + rnd() * .010, 380, 1300, 5200), t + rnd() * .30, .16 * g * (.3 + rnd()), rnd() - .5); } });
  const shell = (f, k) => mono(.22, u => (Math.sin(TAU * f * u) + .55 * Math.sin(TAU * f * 2.42 * u) + .25 * Math.sin(TAU * f * 4.1 * u)) * Math.exp(-u * k));
  out('egg_knock', .4, .7, b => { mix(b, shell(410, 44), 0, .9); mix(b, noiseHit(.008, 330, 700, 4200), 0, .5); });
  out('egg_reply', .5, .55, b => { mix(b, lp(shell(265, 30), 900), 0, 1); mix(b, lp(noiseHit(.03, 120, 100, 700), 500), 0, .5); });
  out('egg_hum', 6, .24, b => { let p = 0; mix(b, lp(mono(5.8, t => { const f = 74 + 5 * Math.sin(TAU * .23 * t); p += f / SR; return (Math.sin(TAU * p) + .6 * Math.sin(2 * TAU * p) + .35 * Math.sin(3 * TAU * p) + .2 * Math.sin(5 * TAU * p)) * (.72 + .28 * Math.sin(TAU * 5.2 * t)) * hump(t, 0, 1.6, 5.8); }), 520), 0, 1); }, .2, .7);
  // far away: a long low call that sinks, answered by the hills
  out('dragon_call', 6.5, .5, b => {
    const call = throat(2.7, u => 64 * (1 + .34 * Math.sin(Math.PI * Math.min(1, u * 1.35)) - .28 * u), u => [[lerp(330, 480, Math.sin(Math.PI * u)), 110, 1], [lerp(760, 940, u), 170, .55], [1900, 320, .16]], { breath: .32, rough: .11, sub: .5, a: .35, r: 1.0 });
    lp(call, 1500); mix(b, call, 0, 1); mix(b, lp(Float32Array.from(call), 700), 1.35, .34, .5); mix(b, lp(Float32Array.from(call), 420), 2.6, .2, -.5);
  }, .4, 1.1);
  out('witch_laugh', 4.6, .4, b => {
    let t = .05; for (let k = 0; k < 9; k++) { const p = (k < 2 ? 520 + 60 * k : 640 - 34 * (k - 2)) * (1 + .02 * nz()), d = k === 1 ? .30 : .15; const v = throat(d, u => p * (1.10 - .22 * u), between('e', 'a', 1.28, [90, 130, 200], [1, .8, .4]), { breath: .22, rough: .035, a: .015, r: .06 }); mix(b, lp(hp(v, 320), 3000), t, .9 - .06 * k, -.5 + k * .1); mix(b, lp(hp(Float32Array.from(v), 320), 1100), t + .8, .22, .5); t += d + .055; }
  }, .4, 1.0);
};
// Taking a dose: the brass stopper comes out of the flask with a pop, draws a thread that snaps, and goes back; a tab comes loose.
jobs.doses = () => {
  const { hump, air, out, bubble } = kit27();
  const brass = (d, g) => mono(d, t => [[610, 1, 24], [1430, .5, 36], [2510, .3, 52]].reduce((s, [f, a, k]) => s + a * Math.sin(TAU * f * t) * Math.exp(-t * k), 0) * g);
  out('venom_pull', 1.9, .34, b => {
    for (let k = 0; k < 9; k++) mix(b, noiseHit(.02, 170, 400, 2200), .02 + k * .025, .14 + .03 * k);
    mix(b, mono(.16, t => Math.sin(TAU * (190 * t + 900 * t * t)) * Math.exp(-t * 26) * Math.min(1, t * 900)), .30, 1); mix(b, noiseHit(.03, 120, 700, 5200), .30, .5); mix(b, brass(.3, .25), .32, 1);
    // sticky: small wet ticks that get further apart, then the snap and a drop
    let t = .46; for (let k = 0; k < 15; k++) { mix(b, bubble(420 + 60 * k + 90 * rnd(), .035), t, .16 * (.5 + rnd()), rnd() * .6 - .3); t += .022 + k * .006; }
    mix(b, bubble(760, .10), 1.42, .55); mix(b, bubble(520, .16), 1.50, .35);
  }, .12, .5);
  out('venom_shut', .7, .30, b => { mix(b, noiseHit(.05, 60, 200, 1500), 0, .6); mix(b, brass(.4, .5), .05, 1); mix(b, brass(.25, .2), .13, .7); }, .10, .4);
  out('tab_loose', .7, .24, b => { for (let k = 0; k < 16; k++) mix(b, noiseHit(.006, 420, 1200, 6500), .01 + k * .014 + rnd() * .006, .2 + rnd() * .3); mix(b, mono(.05, t => Math.sin(TAU * 1250 * t) * Math.exp(-t * 120)), .27, .5); mix(b, air(.35, t => hump(t, 0, .1, .35), t => 1800 + 3000 * t, 3), .28, .10); }, .08, .4);
};
// Fireworks over the village, as they sound from two hundred meters away: thumps with the hills behind them, no cracks.
jobs.fireworks = () => {
  const { hump, air, out } = kit27();
  const boom = (f, k) => mono(1.6, t => Math.sin(TAU * (f * t + 14 * (1 - Math.exp(-t * 9)) / 9)) * Math.exp(-t * k) * Math.min(1, t * 90));
  const roll = (d, c) => lp(mono(d, t => nz() * hump(t, 0, .05, d) ** 2), c);
  [[58, 5.0], [49, 4.2], [66, 5.6]].forEach(([f, k], n) => out('fireworks_burst_' + (n + 1), 4.6, .42, b => {
    mix(b, boom(f, k), 0, 1); mix(b, roll(.5, 700), 0, .9);
    for (const [t, g, c, p] of [[.55, .30, 420, -.6], [1.05, .20, 320, .6], [1.8, .12, 240, -.2]]) { mix(b, boom(f * .9, k * .8), t, g, p); mix(b, roll(1.1, c), t, g * 1.4, p); }
    // sparks that crackle on their way down
    if (n) for (let i = 0; i < (n === 1 ? 26 : 90); i++) { const u = rnd(); mix(b, lp(noiseHit(.004 + rnd() * .006, 260, 900, 5200), 3600), .5 + 1.9 * Math.sqrt(u), .20 * (1 - u * .7) * (.3 + rnd()), rnd() * 1.6 - .8); }
  }, .5, 1.4));
  out('fireworks_rise', 1.9, .10, b => { mix(b, air(1.7, t => hump(t, 0, .15, 1.7), t => 900 + 900 * t, 9), 0, 1); mix(b, mono(1.6, t => Math.sin(TAU * (760 * t + 190 * t * t) + 2 * Math.sin(TAU * 7 * t)) * hump(t, 0, .3, 1.6) * .10), .02, 1); }, .4, 1.0);
  // a small crowd that is pleased
  out('fireworks_cheer', 5.0, .16, b => {
    for (let i = 0; i < 26; i++) { const p = 150 + 210 * rnd(), d = .7 + 1.1 * rnd(); mix(b, throat(d, u => p * (1 + .30 * Math.sin(Math.PI * Math.min(1, u * 1.3))), between('e', 'a', .95 + .25 * rnd(), [110, 160, 240], [1, .7, .25]), { breath: .25, rough: .05, sub: .1, a: .12, r: .4 }), .05 + 1.1 * rnd() ** 1.5, .16, rnd() * 1.4 - .7); }
    for (let i = 0; i < 260; i++) mix(b, noiseHit(.005, 260, 900, 3000), .5 + 3.2 * rnd() ** .8, .07 * rnd(), rnd() * 1.6 - .8); for (const c of b) c.set(lp(Float32Array.from(c), 1900));
  }, .5, 1.3);
};
jobs.shelves = () => {
  const { hump, air, out, bubble } = kit27();
  const sum = (d, L, k) => mono(d, t => L.reduce((a, [f, g, q]) => a + g * Math.sin(TAU * f * t) * Math.exp(-t * (q || k)), 0) * Math.min(1, t * 400));
  // the lowest crystal, a wet finger on a glass that was struck: the first string of the lute an octave up
  out('crystal_ring', 4.2, .34, b => { const f = hz(69); mix(b, sum(4, [[f, 1, 1.1], [f * 1.003, .6, 1.2], [f * 2.01, .28, 2.0], [f * 3.9, .10, 5], [f * 5.8, .05, 9]], 2), 0, .8); mix(b, mono(3.4, t => Math.sin(TAU * f * t + .3 * Math.sin(TAU * 5 * t)) * hump(t, 0, .35, 3.4) ** 1.4), .02, .3, .3); mix(b, noiseHit(.006, 420, 1800, 6000), 0, .25); }, .35, 1.0);
  // small water against wood and glass, a loop of 9 seconds
  { const L = 9, b = buf(L + 1.5); for (let i = 0; i < 17; i++) { const t = i * L / 17 + rnd() * .3, d = .7 + .6 * rnd(); mix(b, air(d, u => hump(u, 0, .25 * d, d), u => 520 + 700 * rnd() ** 8 + 380 * hump(u, 0, .3 * d, d), 1.3), t, .5 + .5 * rnd(), rnd() * 1.4 - .7); }
    for (let i = 0; i < 26; i++) mix(b, bubble(420 + 700 * rnd(), .05 + .05 * rnd()), rnd() * L, .10 + .14 * rnd(), rnd() * 1.2 - .6);
    for (let i = 0; i < 4; i++) mix(b, lp(mono(.5, t => Math.sin(TAU * (150 + 22 * Math.sin(TAU * 1.6 * t)) * t) * hump(t, 0, .2, .5) * (.6 + .4 * Math.sin(TAU * 31 * t))), 700), 1 + i * 2.1 + rnd(), .10); save('effects/bottle_sea', wrap(b, L), .3, true); }
  out('ship_breath', 2.4, .30, b => { mix(b, air(1.7, t => hump(t, 0, .4, 1.7), t => 700 + 500 * hump(t, 0, .5, 1.7), .9), 0, 1); mix(b, mono(1.4, t => Math.sin(TAU * 250 * t) * hump(t, 0, .4, 1.4) * .10), .1, 1); for (const t of [.7, .92, 1.2]) mix(b, lp(noiseHit(.09, 45, 90, 900), 700), t, .35); }, .1, .4);
  out('whale_small', 4.6, .26, b => { mix(b, air(.8, t => hump(t, 0, .08, .8), t => 1900 - 900 * t, 1.2), .9, .55); let p = 0; mix(b, mono(3.2, t => { p += (330 + 130 * Math.sin(1.9 * t) - 40 * t) / SR; return (Math.sin(TAU * p) + .3 * Math.sin(2 * TAU * p)) * hump(t, 0, .9, 3.2); }), 1.2, .45, .2); }, .5, 1.1);
  // seven very small people who are glad, all at once
  out('land_hello', 2.6, .16, b => { for (let i = 0; i < 11; i++) { const p = 720 + 620 * rnd(), d = .22 + .30 * rnd(); mix(b, throat(d, u => p * (1 + .22 * Math.sin(Math.PI * u * 1.2)), between('e', 'a', 1.7 + .3 * rnd(), [160, 240, 320], [1, .6, .2]), { breath: .12, rough: .03, a: .03, r: .12 }), .02 + 1.5 * rnd(), .22, rnd() * 1.2 - .6); } }, .12, .4);
  out('glass_tap', .5, .42, b => { for (const t of [0, .13]) mix(b, sum(.3, [[940, 1], [1510, .5], [2710, .2]], 36), t, .9); mix(b, noiseHit(.006, 400, 900, 5000), 0, .3); });
  out('eye_roll', 1.5, .30, b => { for (let i = 0; i < 9; i++) mix(b, bubble(260 + 60 * i + 40 * rnd(), .09), .05 + i * .11, .5); mix(b, air(1.1, t => hump(t, 0, .5, 1.1) * .5, t => 380 + 300 * t, 3), 0, .8); });
  out('drain_fright', 2.2, .36, b => { mix(b, air(.35, t => hump(t, 0, .04, .35), t => 900 - 1600 * t, 1.6), 0, 1); for (let i = 0; i < 16; i++) mix(b, bubble(180 + 420 * rnd(), .07 + .08 * rnd()), .12 + 1.5 * rnd() ** 1.6, .45 * rnd(), rnd() - .5); mix(b, mono(.4, t => Math.sin(TAU * (95 - 90 * t) * t) * Math.exp(-t * 9)), 0, .8); });
  // a scream behind thick glass, which makes it nearly comical
  out('mandrake', 3.6, .34, b => { const w = buf(3.6); mix(w, throat(2.9, u => 520 * (1 + .45 * Math.sin(Math.PI * Math.min(1, u * 1.25)) + .035 * Math.sin(TAU * 21 * u)), between('a', 'e', 1.35, [150, 200, 300], [1, .9, .5]), { breath: .25, rough: .16, sub: .15, a: .06, r: .5 }), .02, 1); for (const [k, c] of w.entries()) { lp(lp(c, 820), 1100); mix(b, c, 0, 1, k ? .2 : -.2); } }, .18, .4);
  // a hum with small crackles in it, a loop of 6 seconds
  { const L = 6, b = buf(L + .5); mix(b, lp(mono(L, t => { const q = TAU * 100 * t; return (Math.sin(q) + .5 * Math.sin(2 * q) + .35 * Math.sin(3 * q) + .16 * Math.sin(5 * q)) * (.75 + .15 * Math.sin(TAU * t / 3) + .1 * Math.sin(TAU * t * 1.5)); }), 700), 0, .30);
    for (let i = 0; i < 90; i++) { let t = rnd() * L; for (let k = 0; k < 1 + 5 * rnd(); k++) { mix(b, noiseHit(.002 + .003 * rnd(), 800, 1600, 8000), t % L, .20 * rnd(), rnd() * 1.2 - .6); t += .006 + .02 * rnd(); } } save('effects/storm_hum', wrap(b, L), .26, true); }
  out('storm_crack', 3.4, .62, b => { mix(b, noiseHit(.05, 60, 700, 9000), 0, 1); for (let i = 0; i < 40; i++) mix(b, noiseHit(.003, 600, 1500, 8000), .01 + .5 * rnd() ** 2, .5 * rnd(), rnd() * 1.4 - .7); mix(b, lp(mono(2.6, t => nz() * Math.exp(-t * 2.4) * Math.min(1, t * 40)), 260), .03, 2.4); mix(b, mono(1.2, t => Math.sin(TAU * (70 - 14 * t) * t) * Math.exp(-t * 4)), .01, .8); }, .4, 1.1);
};
jobs.railway = () => {
  const { hump, air, out } = kit27();
  // a train as long as a forearm: light wheels over short rails, a kettle's breath. A loop of 4 seconds
  { const L = 4, b = buf(L + .6), hit = (f, g) => mono(.07, t => (Math.sin(TAU * f * t) + .45 * Math.sin(TAU * f * 2.71 * t) * Math.exp(-t * 60) + .25 * nz() * Math.exp(-t * 300)) * Math.exp(-t * 95) * Math.min(1, t * 2500) * g);
    for (let i = 0; i < 8; i++) { const t = i * L / 8; for (const [d, f, g] of [[0, 1180, .8], [.085, 1010, .6], [.21, 1320, .45], [.29, 1120, .34]]) mix(b, hit(f * (1 + .03 * nz()), g * (.85 + .3 * rnd())), t + d + .004 * rnd(), .5, .2 * nz()); }
    for (let i = 0; i < 16; i++) mix(b, air(.20, t => hump(t, 0, .035, .20), t => 1500 - 2600 * t, 1.1), i * L / 16, i % 4 ? .10 : .15);
    mix(b, lp(mono(L + .5, () => nz()), 1500), 0, .05); save('effects/train_run', wrap(b, L), .30, true); }
  // two notes on something the size of a thimble
  out('train_whistle', 2.2, .24, b => { for (const [t0, d] of [[.02, .20], [.34, .85]]) { mix(b, mono(d, t => { const e = hump(t, 0, .05, d); return (Math.sin(TAU * 1175 * t + .5 * Math.sin(TAU * 6 * t)) + .75 * Math.sin(TAU * 1480 * t + .4 * Math.sin(TAU * 6 * t)) + .16 * Math.sin(TAU * 2350 * t)) * e; }), t0, .5); mix(b, air(d, t => hump(t, 0, .03, d), () => 2700, 1.4), t0, .35); } }, .16, .6);
  out('train_steam', 1.8, .22, b => { mix(b, air(1.5, t => hump(t, 0, .05, 1.5) ** 1.8, t => 3600 - 1500 * t, .9), 0, 1); for (let i = 0; i < 5; i++) mix(b, noiseHit(.02, 200, 900, 4200), .03 + i * .11 * (1 + i * .12), .22 - i * .03); });
  out('train_lever', .9, .32, b => { const click = (f, g) => mono(.16, t => (Math.sin(TAU * f * t) + .5 * Math.sin(TAU * f * 1.62 * t)) * Math.exp(-t * 42) * g); mix(b, click(620, 1), .01, .7); mix(b, noiseHit(.012, 300, 800, 5000), .01, .6); mix(b, click(1240, .6), .26, .5); mix(b, click(1190, .35), .36, .4); mix(b, air(.25, t => hump(t, 0, .1, .25), () => 1300, 3), .03, .2); });
};
jobs.emotes = () => {
  const { hump, air, out } = kit27();
  // Eight claps out of a CC0 recording of one person in a living room (dev/clap_src, see ASSETS.md): where each begins, in seconds
  { const b = fs.readFileSync(path.join(__dirname, 'clap_src/one_person.wav')), rate = b.readUInt32LE(24), k = rate / SR, at = i => 44 + 2 * i < b.length ? b.readInt16LE(44 + 2 * i) / 32768 : 0;
    [.609, .868, 1.626, 3.390, 5.408, 6.108, 6.838, 7.309].forEach((t0, n) => {
      const o = new Float32Array(.235 * SR | 0), from = (t0 - .006) * rate;
      for (let i = 0; i < o.length; i++) { const q = from + i * k, a = Math.floor(q), t = i / SR; o[i] = (at(a) + (q - a) * (at(a + 1) - at(a))) * Math.min(1, t / .002) * Math.min(1, (.235 - t) / .06); }
      save('effects/clap_' + (n + 1), [o], .6); }); }
  // a bead on a string, for going around the wheel
  out('wheel_tick', .12, .3, b => { mix(b, mono(.1, t => (Math.sin(TAU * 1050 * t) + .4 * Math.sin(TAU * 1720 * t)) * Math.exp(-t * 85) * Math.min(1, t * 3000)), 0, .6); mix(b, noiseHit(.006, 500, 900, 5000), 0, .25); });
};
// What there is to play with in the club: the fog machine, the party popper, the podium.
jobs.clubtoys = () => {
  const { hump, air, out } = kit27();
  const click = (f, d, g) => mono(d, t => (Math.sin(TAU * f * t) + .5 * Math.sin(TAU * f * 1.71 * t) * Math.exp(-t * 60)) * Math.exp(-t * 70) * Math.min(1, t * 3000) * g);
  // a fat button, down and up; the lid rattles; then steam that begins as a cough
  out('fog_button', .5, .34, b => { mix(b, click(310, .12, 1), .01, .8); mix(b, noiseHit(.02, 260, 500, 3600), .01, .6); mix(b, click(470, .1, .6), .15, .6); mix(b, noiseHit(.012, 320, 900, 4800), .15, .35); }, .10, .5);
  out('fog_steam', 7.6, .30, b => {
    mix(b, air(.35, t => hump(t, 0, .04, .35), () => 900, 1), .02, .7); mix(b, air(.25, t => hump(t, 0, .03, .25), () => 760, 1), .42, .6);
    for (const [side, f] of [[-.4, 1], [.4, 1.22]]) mix(b, lp(air(6.7, t => Math.min(1, t / .5) * Math.pow(Math.max(0, 1 - t / 6.7), .7) * (.82 + .18 * Math.sin(TAU * 1.7 * t + side * 5)), t => f * (2300 - 170 * t), .8), 5200), .7, .75, side);
    for (let i = 0; i < 34; i++) { const t = .8 + rnd() * 4.8; mix(b, mono(.07, u => (Math.sin(TAU * 2650 * u) + .6 * Math.sin(TAU * 4130 * u)) * Math.exp(-u * 85)), t, .035 + .05 * rnd(), rnd() - .5); }
  }, .14, .6);
  // a string, a soft pop, and a great deal of paper
  out('popper_bang', 2.6, .46, b => {
    mix(b, noiseHit(.02, 220, 1400, 5200), .005, .28);
    { let p = 0; mix(b, mono(.35, t => { p += (62 + 150 * Math.exp(-t * 34)) / SR; return Math.sin(TAU * p) * Math.exp(-t * 15) * Math.min(1, t * 700); }), .11, 1); }
    mix(b, noiseHit(.12, 42, 180, 2100), .11, .75);
    mix(b, air(.9, t => hump(t, 0, .05, .9) ** 1.4, t => 2600 - 1500 * t, .7), .13, .5);
    for (let i = 0; i < 120; i++) mix(b, noiseHit(.014, 330, 1600 + 1800 * rnd(), 7500), .2 + 2.1 * rnd() ** 1.5, .10 * (.3 + rnd()), 1.6 * rnd() - .8);
  }, .15, .6);
  out('popper_load', 1.1, .26, b => { mix(b, air(.45, t => hump(t, 0, .2, .45), t => 1500 + 1400 * t, 1.6), .02, .6); for (let i = 0; i < 16; i++) mix(b, noiseHit(.012, 330, 1500, 7000), .05 + .5 * rnd(), .16 * rnd()); mix(b, click(560, .1, 1), .62, .7); mix(b, click(880, .1, .5), .70, .5); }, .08, .5);
};
// The chessboard: a piece with felt under it set down, one brought to its tray, a king lying down.
jobs.chess = () => {
  const { out } = kit27();
  const knock = (f, k, g) => mono(.16, t => (Math.sin(TAU * f * t) + .55 * Math.sin(TAU * f * 1.83 * t) * Math.exp(-t * 60) + .3 * Math.sin(TAU * f * 3.1 * t) * Math.exp(-t * 110)) * Math.exp(-t * k) * Math.min(1, t * 1500) * g);
  const felt = g => noiseHit(.03, 120, 200, 1500).map(v => v * g);
  out('chess_place', .35, .42, b => { mix(b, knock(410, 42, .8), 0, 1); mix(b, felt(.7), 0, .8); mix(b, knock(520, 70, .25), .045, .7); });
  out('chess_taken', .45, .36, b => { mix(b, knock(290, 34, .8), 0, 1); mix(b, felt(.9), 0, .8); mix(b, knock(335, 50, .4), .07, .8, .1); });
  out('chess_king_falls', 1.0, .42, b => { mix(b, knock(330, 30, .9), 0, 1); mix(b, felt(.6), 0, .8); [.13, .22, .285, .33, .365].forEach((t, i) => mix(b, knock(300 + i * 14, 46, .55 * .72 ** i), t, .9, .1 - .05 * i)); });
};
// The soda fountain of the club: a lever, a hiss that climbs as the glass fills, and a glass pushed over a counter.
jobs.fizz = () => {
  const { hump, air, out, bubble } = kit27();
  out('fizz_soda', 1.7, .26, b => { mix(b, noiseHit(.012, 300, 700, 3600), .0, .5); mix(b, bubble(420, .05), .02, .4);
    mix(b, air(1.15, t => Math.min(1, t / .05) * hump(t, 0, .12, 1.15) ** .5 * (.86 + .14 * Math.sin(TAU * 23 * t)), t => 3300 + 1900 * t, .8), .03, .7); mix(b, air(1.1, t => hump(t, 0, .1, 1.1) ** .6, t => 820 + 700 * t, 1.4), .05, .4);
    for (let i = 0; i < 260; i++) { const t = .1 + 1.35 * rnd(); mix(b, bubble(1200 + 3200 * rnd() ** 1.4, .012 + .02 * rnd()), t, .22 * rnd() * (1 - t / 1.8), rnd() - .5); }
    mix(b, noiseHit(.012, 320, 600, 3000), 1.1, .3); }, .08, .5);
  out('fizz_slide', .7, .26, b => { const ring = (f, d, g) => mono(.4, t => (Math.sin(TAU * f * t) + .4 * Math.sin(TAU * f * 2.71 * t) * Math.exp(-t * 20)) * Math.exp(-t * d) * Math.min(1, t * 1500) * g);
    mix(b, air(.36, t => hump(t, 0, .05, .36) ** 1.3, t => 1500 - 1500 * t, 1.1), .0, .6); mix(b, ring(1720, 22, .3), .02, .5); mix(b, ring(2240, 26, .5), .36, .6); mix(b, noiseHit(.01, 300, 500, 2600), .36, .3); }, .06, .5);
};
// Bliss Bombs: a tablet in water, swallows from a small glass, a heart while nothing else plays, and two wizards who mean it.
jobs.bliss = () => {
  const { hump, air, out, bubble } = kit27();
  // four beats of a calm heart, 66 a minute: two soft knocks far below, no click in either. A loop
  { const L = 4 * 60 / 66, b = buf(L + .5), knock = (f, d, g) => mono(.42, t => (s => s + .30 * s * Math.abs(s) + .16 * Math.sin(TAU * 2 * f * t))(Math.sin(TAU * (f * t + 5 * (1 - Math.exp(-t * 16)) / 16))) * Math.exp(-t * d) * Math.min(1, t / .018) ** 2 * g);
    for (let i = 0; i < 4; i++) { const t = i * L / 4 + .03; mix(b, lp(knock(47, 11, 1), 190), t, .9); mix(b, lp(knock(58, 15, .62), 210), t + .285, .9); }
    save('effects/bliss_heart', wrap(b, L), .5, true); }
  out('bliss_plop', .7, .4, b => { mix(b, bubble(520, .10), .0, .9); mix(b, bubble(300, .12), .06, .7); mix(b, air(.2, t => hump(t, 0, .02, .2), t => 1500, 1.2), 0, .4); });
  // thousands of bubbles in a hurry, fewer and fewer
  out('bliss_fizz', 4.2, .22, b => { mix(b, air(3.6, t => hump(t, 0, .35, 3.6) ** 1.5, t => 6200 - 900 * t, .8), .05, .35);
    for (let i = 0; i < 620; i++) { const t = 3.7 * rnd() ** 1.5; mix(b, bubble(1500 + 3800 * rnd() ** 1.4, .012 + .022 * rnd()), .05 + t, .30 * rnd() * (1 - t / 4.4), rnd() * 1.3 - .65); }
    for (let i = 0; i < 26; i++) mix(b, bubble(500 + 700 * rnd(), .04 + .05 * rnd()), .1 + 2.6 * rnd(), .22 * rnd(), rnd() - .5); });
  // a breath out in A, voices without a word; it widens and is gone
  out('hug_glow', 4.6, .30, b => { [[45, .7], [57, 1], [64, .8], [69, .55], [73, .5], [76, .28]].forEach(([m, g], i) => { for (const s of [-1, 1]) { const f = hz(m) * (1 + s * .0022); mix(b, mono(4.3, t => (Math.sin(TAU * f * t) + .22 * Math.sin(2 * TAU * f * t) + .08 * Math.sin(3 * TAU * f * t)) * hump(t, 0, .9 + .12 * i, 4.3) ** 1.4 * g), .02 * i, .3, s * (.2 + .1 * i)); } });
    mix(b, air(3.2, t => hump(t, 0, .8, 3.2), t => 700 + 500 * hump(t, 0, 1, 3.2), .8), 0, .10); });
};
// The whale of Star Tincture: two long calls that bend, an octave below them somebody larger, far echoes, stars like fine dust.
jobs.cosmos = () => {
  const { hump, air, out } = kit27();
  out('whale_song', 13, .5, b => {
    const call = (d, f, bright) => { let p = 0; const x = mono(d, t => { const u = t / d; p += f(u) * (1 + .006 * Math.sin(TAU * 4.6 * t) * u) / SR; return (Math.sin(TAU * p) + bright * .42 * Math.sin(2 * TAU * p + .4) + bright * .2 * Math.sin(3 * TAU * p) + .3 * Math.sin(TAU * p / 2)) * hump(t, 0, d * .38, d); }); return lp(x, 1500); };
    const one = call(3.8, u => 172 + 96 * Math.sin(Math.PI * Math.min(1, u * 1.15)) - 48 * u * u, .9), two = call(4.4, u => 236 - 118 * u + 46 * Math.sin(Math.PI * 2 * u), .8), three = call(2.0, u => 330 + 170 * u * u, .5);
    for (const [x, t, g, pan] of [[one, .1, 1, -.1], [three, 4.0, .34, .3], [two, 5.6, .95, .15]]) { mix(b, x, t, g, pan); mix(b, lp(Float32Array.from(x), 620), t + .85, g * .36, .6); mix(b, lp(Float32Array.from(x), 380), t + 1.75, g * .22, -.6); }
    mix(b, call(8, u => 58 + 9 * Math.sin(Math.PI * u), .5), 1.2, .55);
    mix(b, air(10, t => .4 * hump(t, 0, 4, 10), t => 2600 + 900 * Math.sin(t * .9), 4), .4, .10);
  }, .5, 1.5);
};
// Two of the jars: a fish that falls to ink and is painted again, and a flower that breathes out light.
jobs.jars = () => {
  const { hump, air, out, bubble } = kit27();
  const sum = (d, L, k) => mono(d, t => L.reduce((a, [f, g, q]) => a + g * Math.sin(TAU * f * t) * Math.exp(-t * (q || k)), 0) * Math.min(1, t * 400));
  out('koi_ink', 7, .30, b => { mix(b, air(.7, t => hump(t, 0, .06, .7), t => 760 - 620 * t, 1.4), 0, .8); for (let i = 0; i < 9; i++) mix(b, bubble(210 + 300 * rnd(), .07 + .06 * rnd()), .15 + 2.0 * rnd() ** 1.5, .30 * rnd() + .08, rnd() - .5);
    // a soft brush on wet paper, five strokes, and one small dot for the eye
    [[3.5, .55], [4.15, .40], [4.62, .62], [5.35, .34], [5.78, .30]].forEach(([t, d], i) => mix(b, air(d, u => hump(u, 0, .35 * d, d) * (.75 + .25 * nz()), u => 1500 + 900 * Math.sin(Math.PI * u / d) + 160 * i, .9), t, .42, (i % 2 ? .3 : -.3))); mix(b, bubble(620, .07), 6.3, .32); }, .3, .8);
  out('moonflower', 4, .22, b => { mix(b, air(2.0, t => hump(t, 0, .5, 2.0), t => 520 + 380 * hump(t, 0, .6, 2.0), .9), 0, .55); [74, 81, 86, 78, 88, 93].forEach((m, i) => mix(b, sum(2.2, [[hz(m), 1, 1.6], [hz(m) * 2.003, .22, 2.6]], 1.2).map((x, k) => x * Math.min(1, k / SR * 9)), .25 + i * .17, .16 - .012 * i, i % 2 ? .45 : -.45)); }, .5, 1.1);
};
// Wisecaps: a wood that hums to itself, the glass bell, the odd cap, chimes of the mushrooms and the great tree.
jobs.grove = () => {
  const { hump, air, out, bubble } = kit27(), L = 32;
  const sum = (d, S, k) => mono(d, t => S.reduce((a, [f, g, q]) => a + g * Math.sin(TAU * f * t) * Math.exp(-t * (q || k)), 0) * Math.min(1, t * 400));
  { const b = buf(L + 10), warm = p => Math.sin(p) + .22 * Math.sin(2 * p) + .07 * Math.sin(3 * p);
    // only notes the lute has: one slow breath each
    [[38, 45, 50, 57, 64], [36, 43, 52, 55, 62], [33, 45, 52, 57, 60], [43, 50, 55, 57, 62]].forEach((c, i) => c.forEach((n, k) => { for (const d of [-.05, .06]) mix(b, tone(n + d, 13, 5, 5, warm), i * 8, .20 / (1 + k * .22), (k % 3 - 1) * .45); }));
    // leaves, moved by a breath of air that comes and goes
    for (let i = 0; i < 8; i++) mix(b, air(7, t => hump(t, 0, 3, 7), t => 1500 + 700 * Math.sin(t * .8 + i), .8), i * 4, .035 + .02 * rnd(), rnd() - .5);
    // wood that stretches, and drops off a leaf
    for (let i = 0; i < 6; i++) { const f = 70 + 40 * rnd(); mix(b, lp(mono(1.6, t => Math.sin(TAU * f * (t + .05 * t * t)) * (.6 + .4 * Math.sin(TAU * 13 * t)) * hump(t, 0, .5, 1.6)), 500), rnd() * L, .10, rnd() * 1.4 - .7); }
    for (let i = 0; i < 12; i++) mix(b, bubble(hz([72, 74, 76, 79, 81][rnd() * 5 | 0]), .16), rnd() * L, .05 + .05 * rnd(), rnd() * 1.6 - .8);
    const r = wrap(reverb(b, 1.7, .88, 1.3, 2400), L); r.forEach(x => hp(x, 34)); save('ambience/trip_wisecaps', r, .6, true); }
  out('bell_glass', 2.2, .24, b => { mix(b, sum(2, [[1180, 1, 3.2], [1187, .5, 3], [2890, .3, 6], [4730, .10, 11]], 4), .01, .8); mix(b, noiseHit(.02, 260, 900, 5000), 0, .25); }, .2, .7);
  // struck at D, and pitched by whoever plays it
  out('cap_chime', 2.6, .30, b => { const f = hz(74); mix(b, mono(2.4, t => (Math.sin(TAU * f * t) + .30 * Math.sin(TAU * f * 2.0 * t) * Math.exp(-t * 3) + .12 * Math.sin(TAU * f * 3.01 * t) * Math.exp(-t * 7)) * Math.min(1, t * 60) * Math.exp(-t * 2.2)), 0, .8); mix(b, bubble(300, .07), 0, .22); }, .35, .9);
  out('odd_bite', 2.4, .36, b => { for (let k = 0; k < 4; k++) mix(b, noiseHit(.09, 45, 300, 2600), .02 + k * .13 + rnd() * .02, .5 - .07 * k); mix(b, mono(1.5, t => Math.sin(TAU * (330 * t + 190 * t * t)) * (1 + .3 * Math.sin(TAU * 7 * t)) * hump(t, 0, .3, 1.5)), .55, .30); mix(b, sum(1.2, [[hz(86), 1, 4], [hz(93), .5, 5]], 4), 1.4, .25); }, .2, .8);
  // roots first, then wood, then a crown full of voices
  out('great_tree', 16, .42, b => {
    mix(b, lp(mono(12, t => (Math.sin(TAU * 36.7 * t) + .5 * Math.sin(TAU * 73.4 * t)) * (.8 + .2 * Math.sin(TAU * .7 * t)) * hump(t, 0, 5, 12)), 260), 0, .8);
    for (let i = 0; i < 9; i++) mix(b, lp(mono(2, t => Math.sin(TAU * (55 + 9 * i) * (t + .08 * t * t)) * (.5 + .5 * Math.sin(TAU * (9 + i) * t)) * hump(t, 0, .6, 2)), 600), .3 + i * .55, .22, rnd() - .5);
    [50, 57, 62, 64, 69, 74, 76, 81].forEach((n, i) => { for (const d of [-.05, .06]) mix(b, tone(n + d, 11 - i * .5, 3, 4.5, p => Math.sin(p) + .15 * Math.sin(2 * p)), 2 + i * .55, .15, (i % 3 - 1) * .5); });
    mix(b, air(13, t => hump(t, 0, 6, 13), t => 1700 + 900 * hump(t, 0, 7, 13), .8), 1, .12);
  }, .5, 1.6);
};
// A thunderstorm close by and behind the mountains, and the wand that calls it.
jobs.thunder = () => {
  const { hump, air, out } = kit27();
  // A tear that runs down the sky, the blow, and then it rolls off over the valley. No hard first instant: it swells in 30 ms.
  out('thunder_near', 9, .80, b => {
    for (let i = 0; i < 46; i++) { const t = .05 + .42 * rnd() ** .8; mix(b, noiseHit(.03 + .05 * rnd(), 55 + 60 * rnd(), 300, 2600 + 2200 * rnd()), t, .10 + .34 * rnd() * (t / .47), rnd() * 1.4 - .7); }
    mix(b, lp(mono(1.6, t => nz() * Math.min(1, t / .03) * Math.exp(-t * 3.4)), 900), .40, 3.0);
    mix(b, mono(2.2, t => Math.sin(TAU * (44 * t + 2.2 * (1 - Math.exp(-t * 7)))) * Math.min(1, t / .03) * Math.exp(-t * 2.1)), .42, 1.1);
    for (const [t, g, f, d] of [[.9, 1.6, 420, 2.2], [1.7, 1.5, 300, 2.6], [2.9, 1.2, 230, 3.0], [4.2, .8, 180, 3.6]]) for (const pan of [-.7, .7]) mix(b, lp(lp(mono(d, u => nz() * hump(u, 0, .25, d) ** 1.4), f), f * 1.5), t + rnd() * .2, g * 3.4 * (.7 + .5 * rnd()), pan);
  }, .5, 1.7);
  // Only the low part gets this far, in slow waves.
  out('thunder_far', 12, .55, b => {
    for (let k = 0; k < 13; k++) { const t = .1 + k * .62 + rnd() * .5, d = 1.8 + 2 * rnd(), g = Math.exp(-k * .14) * (.5 + .8 * rnd()); mix(b, lp(lp(mono(d, u => nz() * hump(u, 0, .5, d) ** 1.3), 120 + 90 * rnd()), 260), t, g * 4, rnd() * 1.6 - .8); }
    mix(b, mono(9, t => Math.sin(TAU * 38 * t + 3 * Math.sin(TAU * .7 * t)) * (.6 + .4 * Math.sin(TAU * .9 * t)) * hump(t, 0, 1.2, 9) ** 1.5), .2, .22);
  }, .6, 1.8);
  // Times match CALL_POSES in player/wand.gd: up by .5, the air gathers at the tip until 1.45.
  out('wand_call', 2.4, .42, b => {
    mix(b, air(.5, t => .4 * hump(t, 0, .25, .5), t => 420 + 500 * t), 0, 1, .3);
    mix(b, hp(lp(mono(1.2, t => { const q = TAU * 100 * t; return (Math.sin(q) + .5 * Math.sin(2 * q) + .3 * Math.sin(3 * q)) * (t / 1.1) ** 2 * (t < 1.05 ? 1 : 0); }), 900), 60), .4, .32);
    for (let i = 0; i < 60; i++) { const u = rnd() ** .55; mix(b, noiseHit(.003, 600, 1500, 8000), .45 + u * 1.0, .28 * rnd() * (.3 + u), rnd() - .5); }
    mix(b, air(1.1, t => 1.0 * (t / 1.1) ** 2, t => 500 + 2300 * (t / 1.1) ** 2, 1.5), .4, .6); mix(b, air(.4, t => hump(t, 0, .05, .4), t => 2400 - 4000 * t, 1.2), 1.45, .7);
  }, .2, .8);
};
jobs[job]();

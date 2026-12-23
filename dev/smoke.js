// Bakes the smoke shapes as 3D distance fields, and one tile of 3D noise, into PNG
// sheets of slices for Godot's 3D texture importer. Usage: node dev/smoke.js [names]
const fs = require('fs'), zlib = require('zlib'), path = require('path');
const OUT = path.join(__dirname, '..', 'smoke', 'volumes'), BAND = .05, COLS = 8, TAU = Math.PI * 2;
const { sin, cos, abs, min, max, pow, sqrt, PI, floor, hypot, exp } = Math;
const lerp = (a, b, t) => a + (b - a) * t, clamp = (x, a, b) => min(max(x, a), b), smooth = (a, b, x) => { x = clamp((x - a) / (b - a), 0, 1); return x * x * (3 - 2 * x); };
function crc(b) { let c, t = crc.t || (crc.t = Array.from({ length: 256 }, (_, n) => { c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; return c >>> 0; })); c = ~0; for (const x of b) c = t[(c ^ x) & 255] ^ (c >>> 8); return (~c) >>> 0; }
function png(file, w, h, ch, data) {
  const chunk = (type, d) => { const b = Buffer.alloc(12 + d.length); b.writeUInt32BE(d.length, 0); b.write(type, 4); d.copy(b, 8); b.writeUInt32BE(crc(b.subarray(4, 8 + d.length)), 8 + d.length); return b; };
  const head = Buffer.alloc(13); head.writeUInt32BE(w, 0); head.writeUInt32BE(h, 4); head[8] = 8; head[9] = ch === 1 ? 0 : 6;
  const raw = Buffer.alloc((w * ch + 1) * h); for (let y = 0; y < h; y++) Buffer.from(data.buffer, y * w * ch, w * ch).copy(raw, y * (w * ch + 1) + 1);
  fs.writeFileSync(file, Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', head), chunk('IDAT', zlib.deflateSync(raw, { level: 9 })), chunk('IEND', Buffer.alloc(0))]));
}
function sheet(name, nx, ny, nz, ch, get) {
  const rows = nz / COLS, w = nx * COLS, h = ny * rows, d = new Uint8Array(w * h * ch);
  for (let z = 0; z < nz; z++) for (let y = 0; y < ny; y++) for (let x = 0; x < nx; x++) { const o = ((floor(z / COLS) * ny + y) * w + (z % COLS) * nx + x) * ch; for (let c = 0; c < ch; c++) d[o + c] = get(x, y, z, c); }
  png(path.join(OUT, name + '.png'), w, h, ch, d);
  const imp = path.join(OUT, name + '.png.import');
  fs.writeFileSync(imp, `[remap]\n\nimporter="3d_texture"\ntype="CompressedTexture3D"\n\n[deps]\n\nsource_file="res://smoke/volumes/${name}.png"\n\n[params]\n\ncompress/mode=3\ncompress/high_quality=false\ncompress/lossy_quality=0.7\ncompress/hdr_compression=1\ncompress/channel_pack=0\nmipmaps/generate=false\nmipmaps/limit=-1\nslices/horizontal=${COLS}\nslices/vertical=${rows}\n`);
}
class Volume {
  constructor(name, low, high, voxel) {
    this.name = name; this.low = low; this.v = voxel; this.n = low.map((l, i) => Math.ceil((high[i] - l) / voxel)); this.n[2] = Math.ceil(this.n[2] / COLS) * COLS;
    this.d = new Float32Array(this.n[0] * this.n[1] * this.n[2]).fill(BAND);
  }
  // Every solid is made of small balls: the distance to the nearest one.
  ball(x, y, z, r) {
    const c = [x, y, z], a = [], b = [], R = r + BAND, v = this.v, n = this.n;
    for (let i = 0; i < 3; i++) { a[i] = max(0, floor((c[i] - R - this.low[i]) / v)); b[i] = min(n[i] - 1, Math.ceil((c[i] + R - this.low[i]) / v)); }
    for (let k = a[2]; k <= b[2]; k++) { const dz = this.low[2] + (k + .5) * v - z; for (let j = a[1]; j <= b[1]; j++) { const dy = this.low[1] + (j + .5) * v - y, q = dz * dz + dy * dy; if (q > R * R) continue; let o = (k * n[1] + j) * n[0] + a[0]; for (let i = a[0]; i <= b[0]; i++, o++) { const dx = this.low[0] + (i + .5) * v - x, s = sqrt(q + dx * dx) - r; if (s < this.d[o]) this.d[o] = s; } } }
  }
  curve(n, f) { for (let i = 0; i <= n; i++) { const p = f(i / n); this.ball(p[0], p[1], p[2], p[3]); } }
  sheet(nu, nv, f) { for (let i = 0; i <= nu; i++) for (let j = 0; j <= nv; j++) { const p = f(i / nu, j / nv); if (p) this.ball(p[0], p[1], p[2], p[3]); } }
  egg(c, r) { const m = min(...r), e = r.map(x => x - m); for (let i = 0; i <= 14; i++) for (let j = 0; j < 14; j++) { const a = i / 14 * PI, b = j / 14 * TAU; for (const k of [.45, 1]) this.ball(c[0] + sin(a) * cos(b) * e[0] * k, c[1] + cos(a) * e[1] * k, c[2] + sin(a) * sin(b) * e[2] * k, m); } }
  save() { const [x, y] = this.n; sheet(this.name, ...this.n, 1, (i, j, k) => clamp(Math.round((this.d[(k * y + j) * x + i] / BAND * .5 + .5) * 255), 0, 255)); console.log(this.name, 'low', this.low, 'size', this.n.map(q => +(q * this.v).toFixed(5)), 'voxels', this.n); }
}
const jobs = {
  ship() { // A galleon. The bow is at -Z.
    const s = new Volume('ship', [-.19, -.15, -.46], [.19, .52, .38], .0052);
    const deck = t => .012 + .045 * t * t + .05 * smooth(.45, .62, t) + .022 * smooth(-.62, -.8, t), wide = t => .082 * pow(max(1 - pow(abs(t), t < 0 ? 2.4 : 6), 0), .7) + .003;
    s.sheet(70, 26, (u, v) => { const t = u * 2 - 1, a = PI * v, k = pow(sin(a), .7); for (const q of [.4, .8]) s.ball(cos(a) * wide(t) * q, deck(t) - k * .1 * (1 - .45 * t * t) * q, t * .27, .009); return [cos(a) * wide(t), deck(t) - k * .1 * (1 - .45 * t * t), t * .27, .009]; });
    for (const x of [-1, 1]) { s.curve(70, u => { const t = u * 2 - 1; return [x * wide(t) * 1.04, deck(t) + .012, t * .27, .0065]; }); s.curve(60, u => { const t = u * 1.7 - .85; return [x * wide(t) * 1.02, deck(t) - .035, t * .27, .0062]; }); }
    s.sheet(10, 10, (u, v) => [(u - .5) * .13, .06 + v * .055, .262 + v * .014, .009]); // stern
    s.curve(4, u => [0, .13 + u * .035, .285, .010]);
    s.curve(40, u => [0, .055 + .075 * u, -.24 - .16 * u, lerp(.0085, .0055, u)]); // bowsprit
    const yaw = 68 * PI / 180, bil = [.927, -.375];
    for (const [z, top, sails] of [[-.155, .40, [[.135, .1, .115], [.25, .083, .085], [.34, .06, .06]]], [0, .47, [[.15, .125, .135], [.285, .102, .1], [.39, .074, .07]]], [.15, .36, [[.19, .088, .09], [.285, .066, .068]]]]) {
      s.curve(60, u => [0, lerp(0, top, u), z, lerp(.0085, .0055, u)]);
      for (const [y, half, tall] of sails) {
        s.sheet(34, 26, (u, v) => { const x = (u - .5) * 2 * half * (1 - .16 * v), w = sin(PI * u) * sin(PI * clamp(v * .9 + .05, 0, 1)), h = y - tall / 2 + v * tall + (1 - v) * .016 * sin(PI * u); return [x * cos(yaw) + bil[0] * (.046 * w - .006), h, z + x * sin(yaw) + bil[1] * (.046 * w - .006), .0062]; });
        s.curve(30, u => { const x = (u - .5) * 2.15 * half * .84; return [x * cos(yaw), y + tall / 2 + .004, z + x * sin(yaw), .0066]; });
      }
      s.curve(22, u => [.010 * sin(u * 7), top + .012, z + .10 * u, .0085 * (1 - u) + .003]); // pennant
    }
    s.sheet(26, 22, (u, v) => { const y = lerp(lerp(.09, .35, v), .125, u); return [.018 * sin(PI * u) * sin(PI * v), y, lerp(-.165, -.385, u), .0058]; }); // jib
    // The wave it rides on.
    for (const x of [-1, 1]) s.curve(46, u => { const c = sin(u * TAU * 2.5 + (x > 0 ? 1 : 0)); return [x * (.075 + .045 * u + .012 * c), -.088 + .022 * c, lerp(-.32, .33, u), .017 + .010 * c]; });
    s.curve(30, u => { const a = u * PI * 1.5; return [0, -.075 + .045 * sin(a) * (1 - u * .3), -.30 - .05 * cos(a) * (1 - u * .4), .018 * (1 - u) + .006]; });
    s.save();
  },
  jellyfish() {
    const s = new Volume('jellyfish', [-.21, -.45, -.21], [.21, .18, .21], .0052);
    s.sheet(90, 34, (u, v) => { const a = v * 104 * PI / 180, f = 1 + .07 * sin(u * TAU * 8) * v * v * v; return [cos(u * TAU) * sin(a) * .148 * f, cos(a) * .132 + .012 * sin(u * TAU * 8) * pow(v, 6), sin(u * TAU) * sin(a) * .148 * f, lerp(.0125, .0075, v)]; });
    s.sheet(80, 6, (u, v) => { const r = .142 + .012 * v + .009 * sin(u * TAU * 16) * v; return [cos(u * TAU) * r, -.034 - v * .022, sin(u * TAU) * r, .005]; }); // frill
    for (let i = 0; i < 4; i++) { const a = i * TAU / 4; s.egg([cos(a) * .047, .045, sin(a) * .047], [.026, .016, .026]); }
    for (let i = 0; i < 12; i++) { const a = i * TAU / 12, l = .30 + .09 * (i % 3) / 2; s.curve(90, u => { const r = lerp(.136, .098 + .03 * (i % 2), u); return [cos(a + .5 * u) * r + .008 * sin(u * 15 + i), -.04 - u * l, sin(a + .5 * u) * r + .008 * cos(u * 13 + i), lerp(.0068, .0036, u)]; }); }
    for (let i = 0; i < 4; i++) { const a = i * TAU / 4 + .4; s.sheet(80, 5, (u, v) => { const w = (v - .5) * .055 * (1 - .75 * u) * (1 + .45 * sin(u * 30 + i)), b = a + u * 1.6, r = .034 + .022 * sin(u * 5 + i); return [cos(b) * r - sin(b) * w, .06 - u * .36, sin(b) * r + cos(b) * w, lerp(.0105, .0055, u)]; }); }
    s.save();
  },
  dragon() { // The head is at -Z. The wings are flat here; the shader beats them.
    const s = new Volume('dragon', [-.43, -.17, -.40], [.43, .21, .47], .0058);
    const spine = t => { const z = lerp(-.235, .43, t), y = .085 * smooth(.33, .02, t) - .035 * exp(-pow((t - .36) / .16, 2)) + .06 * smooth(.62, 1, t) + .018 * sin(t * 9); return [.028 * sin(t * 8) * smooth(.5, .9, t), y, z, .021 + .044 * exp(-pow((t - .35) / .13, 2)) - .0135 * smooth(.5, .95, t)]; };
    s.curve(150, spine);
    const [, hy, hz] = spine(0), H = (x, y, z) => [x, hy + y, hz + z];
    s.egg(H(0, .012, -.02), [.040, .034, .044]); s.egg(H(0, .002, -.075), [.026, .017, .036]); s.egg(H(0, -.021, -.058), [.020, .009, .034]);
    for (const x of [-1, 1]) {
      s.ball(...H(x * .013, .019, -.104), .0075); s.egg(H(x * .027, .036, -.036), [.0125, .011, .016]);
      s.curve(24, u => [...H(x * (.02 + .03 * u), .036 + .06 * u - .02 * u * u, .005 + .075 * u), .0115 * (1 - u) + .0035]); // horns
      s.sheet(8, 6, (u, v) => [...H(x * (.034 + .038 * u), .008 + (v - .5) * .034 * (1 - u), .006 + .028 * u), .0055]); // ears
      const arm = u => [x * (.03 + u * .375), .035 + .035 * sin(u * PI * .8), -.075 - .055 * sin(u * PI * .85) + .06 * u * u];
      const tips = [[1, .02], [.8, .185], [.52, .225], [.24, .2]];
      s.curve(70, u => [...arm(u), lerp(.0125, .0055, u)]);
      s.sheet(90, 34, (u, v) => { const a = arm(u), k = (1 - u) * 4.2, scallop = .8 + .2 * abs(cos(k * PI * .82)), reach = (.225 - .15 * pow(u, 2.2)) * scallop; return [a[0] - x * v * .035 * u, a[1] - .016 * sin(v * PI * .7), a[2] + v * reach, .0076]; });
      for (const f of [.98, .72, .46, .22]) { const a = arm(f), r = .225 - .15 * pow(f, 2.2); s.curve(40, v => [a[0] - x * v * .035 * f, a[1] + .003 - .016 * sin(v * PI * .7), a[2] + v * r, .0085 - .004 * v]); }
      s.curve(6, u => [...H(0, 0, 0).map((q, i) => i ? q : 0), .02]);
      for (const [z, l] of [[-.075, .075], [.075, .09]]) { s.curve(24, u => [x * (.032 + .026 * sin(u * PI)), -.035 - u * l, z + .045 * sin(u * PI * .9), .021 * (1 - u) + .010]); for (const c of [-1, 0, 1]) s.curve(5, u => [x * (.034 + .010 * c), -.038 - l, z + .012 - .03 * u, .006]); }
    }
    for (let i = 0; i < 13; i++) { const t = .06 + i * .068, p = spine(t); s.curve(9, u => [p[0], p[1] + p[3] * .85 + u * .032 * (1 - t * .55), p[2] + u * .02, .0105 * (1 - u) * (1 - t * .4) + .003]); }
    const e = spine(1); s.sheet(20, 16, (u, v) => [e[0], e[1] + (v - .5) * .095 * sin(pow(u, .7) * PI), e[2] - .02 + u * .055, .006]); // spade
    s.save();
  },
  noise() { // Tiles. Red, green and blue bend the smoke; alpha is billows.
    const N = 64, rnd = (() => { let a = 7; return () => { a = (a * 1103515245 + 12345) & 0x7fffffff; return a / 0x7fffffff; }; })(), fields = [];
    const value = f => { const g = Float32Array.from({ length: f * f * f }, rnd); return (x, y, z) => { const p = [x, y, z].map(q => q * f / N), i = p.map(floor), t = p.map((q, k) => { q -= i[k]; return q * q * q * (q * (q * 6 - 15) + 10); }); let r = 0; for (let c = 0; c < 8; c++) { const o = [c & 1, c >> 1 & 1, c >> 2 & 1]; r += g[((i[2] + o[2]) % f * f + (i[1] + o[1]) % f) * f + (i[0] + o[0]) % f] * o.reduce((w, b, k) => w * (b ? t[k] : 1 - t[k]), 1); } return r; }; };
    const cell = f => { const g = Array.from({ length: f * f * f }, () => [rnd(), rnd(), rnd()]); return (x, y, z) => { const p = [x, y, z].map(q => q * f / N), i = p.map(floor); let m = 9; for (let a = -1; a < 2; a++) for (let b = -1; b < 2; b++) for (let c = -1; c < 2; c++) { const q = [i[0] + a, i[1] + b, i[2] + c], h = g[(((q[2] + f) % f) * f + (q[1] + f) % f) * f + (q[0] + f) % f]; m = min(m, hypot(q[0] + h[0] - p[0], q[1] + h[1] - p[1], q[2] + h[2] - p[2])); } return 1 - min(m, 1); }; };
    for (let c = 0; c < 3; c++) { const a = value(4), b = value(8), d = value(16); fields.push((x, y, z) => a(x, y, z) * .55 + b(x, y, z) * .3 + d(x, y, z) * .15); }
    { const a = cell(5), b = cell(10), d = cell(20); fields.push((x, y, z) => a(x, y, z) * .6 + b(x, y, z) * .28 + d(x, y, z) * .12); }
    const all = fields.map(f => { const v = new Float32Array(N * N * N); let lo = 9, hi = -9; for (let i = 0; i < v.length; i++) { v[i] = f(i % N, floor(i / N) % N, floor(i / N / N)); lo = min(lo, v[i]); hi = max(hi, v[i]); } return v.map(q => (q - lo) / (hi - lo)); });
    sheet('noise', N, N, N, 4, (x, y, z, c) => Math.round(all[c][(z * N + y) * N + x] * 255)); console.log('noise');
  },
};
for (const j of process.argv.length > 2 ? process.argv.slice(2) : Object.keys(jobs)) jobs[j]();

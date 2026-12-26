from robes import *
# a dark robe under a long embroidered panel
def run():
    colors(); H = .150
    robe = cloth([(.885, .050, .047), (.855, .078, .066), (.800, .098, .080), (.700, .104, .092), (.640, .102, .092), (.598, .084, .078), (.555, .098, .090), (.42, .120, .108), (.28, .136, .122), (H, .146, .130)], 10, .34, 5, .3, .006, .018); surf('robe', robe, VS(190), 'deep', 300, .007); cord(robe, .985, .0042); F = front_of([(robe, 1)])
    def panel(back):
        def f(s, v):
            v = np.asarray(v, float); z = .855-(.855-.205)*v; w = curve(np.array([.052, .060, .062, .056, .062, .070, .076])[:, None], v)[:, 0]; x = np.asarray(s)*w; y = F(z)-.006-.004*np.sin(s*3+v*6)*ss(.45, 1, v)+.35*np.abs(x)**1.6; z2 = z-.040*ss(.85, 1, v)*(1-np.abs(s)); return np.stack([x, y, z2], 1)
        return f
    p = panel(0); surf('panel', p, VS(150), 'robe', 60, .006, 'lining', u0=-1, u1=1)
    for s in (-1, 1): t = VS(200); tube(p(np.full(200, float(s)), t), .0042, 'gold', 10, dense=True, up=(0, 1, .01)); tube(p(np.full(200, s*.80), t)+A(0, -.002, 0), .0024, 'gold', 8, dense=True, up=(0, 1, .01))
    e = np.linspace(-1, 1, 80); tube(p(e, np.ones(80)), .0044, 'gold', 10, dense=True, up=(0, 1, .01))
    def put(z, pts, f, y=.007): P = np.array([(q[0], F(z)-.010-y, z+q[1]) for q in pts]); o = mesh('phase', P, f, 'gold'); o.data.polygons.foreach_set('use_smooth', [False]*len(f)); m = o.modifiers.new('s', 'SOLIDIFY'); m.thickness = .003
    from math import sin, cos, pi
    for z, ph, r in ((.500, .30, .022), (.435, .62, .024), (.362, 1.0, .028), (.288, .62, .024), (.225, .30, .022)):    # the moon waxing and waning
        a = np.linspace(-pi/2, pi/2, 20); k = 1-2*ph; sd = 1 if z > .36 else -1; out = [(sd*r*cos(t), r*sin(t)) for t in a]; inn = [(sd*r*k*cos(t), r*sin(t)) for t in a]; pts = out+inn; put(z, pts, [(i, i+1, 21+i, 20+i) for i in range(19)])
    buckled(.594, .094, .096, 'leather', .034); pouch(-.066, .530, lambda z: F(z)-.004, .95); vial(.074, .545, lambda z: F(z), 'teal', .9)
    TAGS.append('mantle')
    st = cloth([(.900, .062, .060), (.918, .080, .076), (.908, .098, .090), (.872, .114, .100), (.822, .128, .108), (.775, .134, .110)], 8, .24, 2.6, .1, .006, .012); surf('mantle', st, VS(80), 'robe', 240, .009, bands=[(.80, .975, 'trim')]); cord(st, .80, .0034); cord(st, .975, .0042)
    for i in range(12): sew(st, i*TAU/12+.26, .888, .0100, 'moon' if i % 2 else 'star5', lift=.003)
    TAGS.pop()
    sleeves('deep'); feet(0, 'point', .30); return person(front_of([(robe, 1), (st, 1), (lambda u, v: p(np.asarray(u)*2, v), 1)]))

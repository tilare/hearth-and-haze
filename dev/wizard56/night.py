from robes import *
# a mantle lined with the night
def run():
    colors(); H = .250
    robe = cloth([(.885, .050, .047), (.855, .078, .066), (.800, .096, .080), (.700, .102, .092), (.640, .100, .090), (.598, .082, .076), (.555, .096, .088), (.42, .116, .104), (H, .130, .116)], 9, .34, 4, .3, .006, .016); surf('robe', robe, VS(170), 'robe', 280, .007, bands=[(.88, .982, 'trim')]); cord(robe, .88, .0034); cord(robe, .982, .0042); F = front_of([(robe, 1)])
    for i in range(12): sew(robe, i*TAU/12+.1, .932, .0110, 'moon' if i % 2 else 'star5', lift=.003)
    buckled(.594, .090, .084, 'gold2' if 0 else 'leather', .040, buckle=False); solidball2((0, -.098, .594), .023, 'gold', (1, .45, 1)); solidball2((0, -.108, .594), .012, 'teal', (1, .5, 1))
    for i in range(-3, 4):
        if i: solidball2((.093*math.sin(i*.36), -.087*math.cos(i*.36)-.003, .594), .0052, 'gold', (1, 1, 1))
    TAGS.append('cape')
    m = cloth([(.880, .086, .076, .010), (.850, .108, .088, .014), (.790, .128, .094, .022), (.62, .150, .104, .034), (.40, .178, .122, .040), (.09, .205, .140, .046)], 9, .30, 8, .1, .006, .018); a = lambda v: 1.02+.42*ss(.05, .45, v)-.10*ss(.6, 1, v); g = open_cloth(m, a, lambda v: TAU-a(v), VS(170), 'deep', [(.985, .0046)], .0046, 300, .008, lining='night')
    r = np.random.default_rng(3); P0 = lambda u, v: m(u, v)
    for i in range(90):                 # stars on the lining, seen between body and mantle
        v = r.uniform(.42, .95); u = (1 if i % 2 else -1)*r.uniform(1.40, 2.5); p = m(A(u), A(v))[0]; c = A(0, p[1]*0+.04, p[2]); d = unit(c-p); q = p+d*.012; solidball2(q, r.uniform(.0018, .0042), 'starlight')
    TAGS.pop()
    TAGS.append('collar')
    col = cloth([(.872, .100, .086, .008), (.905, .088, .084, .012), (.955, .112, .106, .020), (1.000, .140, .124, .030)], 6, .10, 5, 0, .004, .006); w = lambda v: .80+.42*ss(.2, 1, v); open_cloth(col, w, lambda v: TAU-w(v), VS(60), 'deep', [(.985, .0042)], .0042, 200, .008, lining='night')
    TAGS.pop()
    TAGS.append('mantle')
    for s in (1, -1): solidball2((s*.070, -.080, .838), .015, 'gold', (1, .6, 1))
    tube([(.070, -.088, .834), (.036, -.112, .800), (0, -.118, .790), (-.036, -.112, .800), (-.070, -.088, .834)], .0030, 'gold', 8, 50); TAGS.pop(); sleeves('robe', 'trim'); feet(4, 'point', .36); return person(front_of([(robe, 1)]), back=.955, wide=.2)

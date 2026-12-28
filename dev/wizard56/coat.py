from robes import *
# a coat: close at the waist, cut away below
def run():
    colors(); H = .150
    tunic = cloth([(.86, .056, .046, -.004), (.80, .076, .058, -.008), (.70, .080, .066, -.010), (.60, .072, .060, -.012), (.50, .078, .062, -.018), (.375, .084, .066, -.024)], 9, .24, 2, .3, .006, .012); surf('tunic', tunic, VS(80), 'cream', 220, .005)
    coat = cloth([(.885, .052, .049), (.855, .082, .068), (.800, .101, .084), (.700, .103, .092), (.620, .094, .087), (.590, .092, .085), (.550, .100, .091), (.420, .124, .112), (.280, .146, .130), (H, .158, .140)], 9, .34, 6, .45, .006, .012)
    a = lambda v: .035+.55*ss(.47, 1, v)+.10*(1-ss(0, .2, v)); g = open_cloth(coat, a, lambda v: TAU-a(v), VS(200), 'robe', [(.985, .0044), (.915, .0034)], .0042, 330, .008, bands=[(.915, .985, 'trim'), (.30, .915, 'trim', 0, .040), (.30, .915, 'trim', .960, 1)], lining='amber')
    v = VS(400); w = float(np.interp(-tunic(np.zeros(1), A(.97))[0, 2], -g(0*v, v)[:, 2], a(v)))+.10; u = np.linspace(-w, w, 60); tube(tunic(u, 0*u+.97)+A(0, -.003, 0), .0034, 'gold', 10, dense=True)          # only as far as the coat is open, or it lies on top of it in a seat
    # the strip along the front is part of the cloth: sewn on as a sheet of its own it came through in rags wherever the coat lies over a lap
    for s1 in (.040, .960): t = np.linspace(.30, .913, 150); tube(g(np.full(150, s1), t)+A(0, -.002, 0), .0030, 'gold', 10, dense=True, up=(0, 1, .01))
    F = front_of([(coat, 1)])
    for i, z in enumerate((.640, .600, .560)):
        y = F(z)-.010; solidball2((0, y-.003, z), .0085, 'gold', (1, .6, 1))
        for s in (1, -1): tube([(s*.006, y, z), (s*.020, y+.001, z+.007), (s*.034, y+.004, z), (s*.020, y+.001, z-.007), (s*.006, y, z)], .0026, 'gold', 8, 40)
    for s in (1, -1):               # pockets with flaps, and a tall collar turned over
        u0 = .92*s; pts = [(-1, .55), (1, .55), (1, -.35), (.55, -.6), (-.55, -.6), (-1, -.35)]; sew(coat, u0, .665, .030, pts, 0, 'trim', .006); sew(coat, u0, .685, .0055, 'dot', 0, 'gold', .011)
    TAGS.append('collar')
    col = cloth([(.834, .080, .064, .000), (.862, .083, .071, .003), (.900, .078, .076, .010), (.934, .088, .088, .016), (.946, .100, .098, .018), (.934, .110, .106, .018), (.900, .118, .108, .010), (.868, .124, .104, .004)], 6, .08, 3, 0, .004, .006); w = lambda v: .62+0*v; open_cloth(col, w, lambda v: TAU-w(v), VS(70), 'trim', [(.985, .0040)], .0036, 220, .007)
    TAGS.pop()
    sleeves('robe', 'trim'); trousers('pants', .42); return person(front_of([(coat, 1)]), back=.90)

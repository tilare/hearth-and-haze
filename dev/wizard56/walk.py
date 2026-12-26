from robes import *
# ready for a walk: tunic, baggy trousers, hooded cape
def run():
    colors(); H = .375
    robe = cloth([(.885, .050, .047), (.855, .078, .066), (.800, .098, .082), (.710, .108, .096), (.645, .106, .096), (.600, .084, .078), (.555, .102, .094), (.46, .126, .113), (H, .136, .121)], 10, .34, 7, .3, .008, .022); surf('tunic', robe, VS(150), 'robe', 280, .007, bands=[(.90, .982, 'trim')]); cord(robe, .90, .0034); cord(robe, .982, .0042); F = front_of([(robe, 1)])
    buckled(.596, .092, .088, 'leather', .034, x=.0); pouch(.074, .535, F, 1.05); vial(-.062, .552, F, 'teal', .95); vial(-.090, .550, F, 'red', .85)
    TAGS.append('cape')
    cape = cloth([(.898, .066, .062), (.920, .086, .082), (.910, .104, .096), (.872, .122, .106), (.800, .146, .118), (.720, .166, .130), (.655, .176, .140)], 9, .30, 3.3, .1, .008, .022); a = lambda v: .06+.62*ss(.15, 1, v); open_cloth(cape, a, lambda v: TAU-a(v), VS(120), 'mid', [(.982, .0042)], .0040, 280, .008, lining='amber')
    TAGS.pop()
    TAGS.append('mantle')
    hood = cloth([(.880, .074, .070, .010), (.910, .094, .090, .016), (.932, .118, .110, .024), (.915, .134, .122, .028), (.880, .130, .120, .026), (.858, .112, .102, .020)], 6, .22, 1.3, 0, .010, .018); surf('hood', hood, VS(70), 'mid', 220, .010)
    TAGS.pop()
    TAGS.append('mantle'); solidball2((0, -.122, .866), .013, 'gold', (1, .6, 1)); TAGS.pop(); sleeves('robe'); trousers('pants', .42, r=.041); return person(front_of([(robe, 1), (hood, 1)]), back=.885)

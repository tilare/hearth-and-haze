# Writes the slim wizard's own arms (player/wizard/wizard_own_arm.gd, node "Own") into every scene with a hand, with the grips that fits.sh
# found: the best of each goes into grips59.json, so that this can run again without fitting. arms59.py [names whose new fits to take]
import json, re, os, sys, glob
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')); S = 'res://player/wizard/wizard_own_arm.gd'; G = 'dev/grips59.json'
grips = json.load(open(G)) if os.path.exists(G) else {}
for n in (sys.argv[1:] or [k for k in ('tankard', 'teacup', 'glass', 'can', 'rod', 'pipe', 'joint', 'wand', 'letter', 'book', 'neck', 'below', 'strum') if k not in grips]): grips[n] = min((json.load(open(f)) for f in glob.glob(f'dev/isolated/fit_{n}_*.json')), key=lambda q: q['cost']); print(n, 'cost %.2f' % (grips[n]['cost']*1e4))
json.dump(grips, open(G, 'w'), indent=0)
Y, Z = (0, 1, 0), (0, 0, 1)
# scene, parent, grip, side, what the hand may turn around in the item, how far, elbow, whether `at` counts from the item instead of the parent
T = [('items/tankard.tscn', 'Hand', 'tankard', 1, Y, .1, None, True), ('items/teacup.tscn', 'Hand', 'teacup', 1, Y, .1, None, True), ('items/bliss_glass.tscn', 'Hand', 'glass', 1, Y, .9, None, True), ('items/watering_can.tscn', 'Hand', 'can', 1, Y, .1, (.38, -.60, 0), True), ('items/fishing_rod.tscn', 'Hand', 'rod', 1, Y, 1.4, None, True), ('items/long_pipe.tscn', 'Hand', 'pipe', 1, Y, .8, None, True), ('items/joint.tscn', 'Hand', 'joint', 1, Z, 1.6, None, True),
     ('player/wand.tscn', 'Grip', 'wand', 1, Z, .15, (.32, -.30, .04), False), ('items/letter.tscn', 'Hand', 'letter', 1, Z, .15, None, True), ('grimoire/grimoire.tscn', 'Book/RightHalf/Hand', 'book', 1, Z, .15, None, False), ('grimoire/grimoire.tscn', 'Book/LeftHalf/Hand', 'book', 0, Z, .15, (-.33, -.50, 0), False), ('items/lute.tscn', 'Hand/LeftHand', 'neck', 0, Y, .1, (-.33, -.50, 0), 'path'), ('items/lute.tscn', 'Hand/LeftHand', 'below', 0, Y, .1, None, 'path'), ('items/lute.tscn', 'Hand/RightHand', 'strum', 1, Z, .5, None, 'path')]
def node_transform(s, path):
    up, _, name = path.rpartition('/'); m = re.search(r'\[node name="%s" [^\]]*parent="%s"[^\]]*\]\n((?:[^\[\n][^\n]*\n)*)' % (name, re.escape(up or '.')), s); q = re.search(r'^transform = Transform3D\(([^)]*)\)', m[1], re.M); v = [float(x) for x in q[1].split(',')] if q else [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0]; return [v[0:3], v[3:6], v[6:9]], v[9:], m.end()
mul = lambda M, v: [sum(M[r][c]*v[c] for c in range(3)) for r in range(3)]; tr = lambda M: [list(r) for r in zip(*M)]; f3 = lambda v: ', '.join('%.5g' % (q+0.0) for q in v); done = {}
for path, parent, g, side, ax, play, elbow, item in T:
    s = done.get(path) or open(path, encoding='utf8', newline='').read(); crlf = '\r\n' in s; s = s.replace('\r\n', '\n'); q = grips[g]; m = 1 if side else -1
    name = 'Below' if g == 'below' else 'Own'          # the left hand of the wizard others see, see WizardHeld; nobody sees it here
    s = re.sub(r'\[node name="%s" [^\]]*parent="%s"[^\]]*\]\n(?:[^\[\n][^\n]*\n)*\n?' % (name, re.escape(parent)), '', s)
    # the old arm is still there for today's wizard in the mirror, but nobody sees it
    s = re.sub(r'(\[node name="Arm" type="Node3D" parent="%s"[^\]]*\]\n)(?!visible)' % re.escape(parent), r'\1visible = false\n', s)
    if S not in s: i = s.index('\n', s.rindex('[ext_resource'))+1; s = s[:i]+f'[ext_resource type="Script" path="{S}" id="own59"]\n'+s[i:]
    at = [q['at'][0]*m, q['at'][1], q['at'][2]]; cols = [[c[0]*(m if i else 1), c[1]*(1 if i else m), c[2]*(1 if i else m)] for i, c in enumerate(q['basis'])]; M, o, end = node_transform(s, parent)
    if item == 'path': M2, o2, _ = node_transform(s, 'Hand'); assert M2 == [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
    if item: at = mul(tr(M), [a-b for a, b in zip(at, o)]); own = [mul(tr(M), c) for c in cols]
    else: at = mul(tr(M), at) if M != [[1, 0, 0], [0, 1, 0], [0, 0, 1]] else at; own = cols
    a = [sum(c[k]*ax[k] for k in range(3)) for c in cols]          # the axis in the arm's own directions
    t = [own[c][r] for r in range(3) for c in range(3)]+at
    body = f'transform = Transform3D({f3(t)})\nscript = ExtResource("own59")\nside = {side}\n'+''.join(f'{k} = Vector{len(q[k])}({f3(q[k])})\n' for k in ('index', 'middle', 'ring', 'thumb', 'hold'))+f'close = {q.get("close", 0)}\n'+f'axis = Vector3({f3(a)})\nplay = {float(play)}\n'+(f'elbow = Vector3({f3(elbow)})\n' if elbow else '')
    end = node_transform(s, parent)[2]; tail = s[end:]; end += 1 if tail.startswith('\n') else 0; s = s[:end]+f'[node name="{name}" type="Node3D" parent="{parent}"]\n{"visible = false" + chr(10) + "process_mode = 4" + chr(10) if name == "Below" else ""}{body}\n'+s[end:]; done[path] = s.replace('\n', '\r\n') if crlf else s
for p, s in done.items(): open(p, 'w', encoding='utf8', newline='').write(s)
print('arms in', len(done), 'scenes')

# Ties the grips to the arms in the scenes, as text. By fit.sh
import re, os
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
for n, p, parent in [('tankard', 'items/tankard', 'Hand'), ('joint', 'items/joint', 'Hand'), ('pipe', 'items/long_pipe', 'Hand'), ('wand', 'player/wand', 'Grip'), ('pet', 'props/petting_hand', '.'), ('teacup', 'items/teacup', 'Hand'), ('glass', 'items/bliss_glass', 'Hand'), ('can', 'items/watering_can', 'Hand'), ('rod', 'items/fishing_rod', 'Hand'),
                     ('letter', 'items/letter', 'Hand'), ('book_r', 'grimoire/grimoire', 'Book/RightHalf/Hand'), ('book_l', 'grimoire/grimoire', 'Book/LeftHalf/Hand'), ('strum', 'items/lute', 'Hand/RightHand'), ('neck', 'items/lute', 'Hand/LeftHand'), ('below', 'items/lute', 'Hand/LeftHand')]:
    f = os.path.join(R, p+'.tscn'); s = open(f, encoding='utf8').read(); path = f'res://player/wizard/grips/{n}.tres'
    if path in s or not os.path.exists(os.path.join(R, path[6:])): continue
    i = s.rindex('[ext_resource'); j = s.index('\n', i)+1; s = s[:j]+f'[ext_resource type="Resource" path="{path}" id="grip_{n}"]\n'+s[j:]
    s, k = re.subn(r'(\[node name="%s"[^\]]*parent="%s"[^\]]*\]\n(?:(?!\n\[).)*?script = ExtResource\("[^"]+"\)\n)' % ('Below' if n == 'below' else '(?:Own|Arm)', re.escape(parent)), rf'\1grip = ExtResource("grip_{n}")\n', s, count=1, flags=re.S); assert k == 1, p
    open(f, 'w', encoding='utf8', newline='\n').write(s); print('TIED', n, p)

# Ties the grips to the arms in the scenes, as text. By fit.sh
import re, os
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
for n, p in dict(tankard='items/tankard.tscn', joint='items/joint.tscn', pipe='items/long_pipe.tscn', wand='player/wand.tscn', pet='props/petting_hand.tscn').items():
    f = os.path.join(R, p); s = open(f, encoding='utf8').read(); path = f'res://player/wizard/grips/{n}.tres'
    if path in s or not os.path.exists(os.path.join(R, path[6:])): continue
    i = s.rindex('[ext_resource'); j = s.index('\n', i)+1; s = s[:j]+f'[ext_resource type="Resource" path="{path}" id="grip_hand"]\n'+s[j:]
    s, k = re.subn(r'(\[node name="(?:Own|Arm)"[^\]]*\]\n(?:(?!\n\[).)*?script = ExtResource\("[^"]+"\)\n)', r'\1grip = ExtResource("grip_hand")\n', s, count=1, flags=re.S); assert k == 1, p
    open(f, 'w', encoding='utf8', newline='\n').write(s); print('TIED', p)

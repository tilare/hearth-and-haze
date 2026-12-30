# Puts the niche of the pondering orb into the wall in place of its curtains: the hole in the Shell, stone and sky, candles
# and their light, and the orb closer to it. Ran once. Models: made36.sh niche (make_niche.py, where W, SP and LEDGE stand too).
import os,re,math
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
W,SP,LEDGE=.60,1.84,.50; A=187.5; FLAT=5.5*math.cos(math.radians(7.5)); a=math.radians(A); s,c=math.sin(a),math.cos(a)
def at(x,y,z,k=1.): return 'Transform3D(%s)'%', '.join('%.6f'%v for v in(c*k,0,-s*k,0,k,0,s*k,0,c*k,x,y,z))      # turned like the wall there
def wall(d): return s*d,-c*d
f='room/tower_room.tscn'; t=open(f,encoding='utf8').read(); assert 'NicheCut2' not in t
P=[(-W-.004,LEDGE-.06),(W+.004,LEDGE-.06),(W+.004,SP)]+[((W+.004)*math.cos(q/24*math.pi),SP+(W+.004)*math.sin(q/24*math.pi)) for q in range(1,24)]+[(-W-.004,SP)]
x,z=wall(FLAT-.05); B=at(x,0,z)
B=re.sub(r'Transform3D\((.*)\)',lambda m:m[0],B)
cut=f'[node name="NicheCut2" type="CSGPolygon3D" parent="Shell"]\ntransform = {B}\noperation = 2\npolygon = PackedVector2Array({", ".join("%.4f, %.4f"%q for q in P)})\ndepth = 0.34\nmaterial = ExtResource("2_pucur")\n\n'
i=t.index('[node name="Roof" type="CSGCombiner3D"'); t=t[:i]+cut+t[i:]
x,z=wall(FLAT); fl=re.search(r'path="res://room/flicker_light.gd" id="([^"]+)"',t)[1]
N=f'[node name="OrbNiche" type="Node3D" parent="Structure"]\ntransform = {at(x,0,z)}\n\n[node name="Stone" type="MeshInstance3D" parent="Structure/OrbNiche"]\n\n[node name="Sky" type="MeshInstance3D" parent="Structure/OrbNiche"]\ncast_shadow = 0\n\n'
for j,(x_,y_,z_,k) in enumerate(((-.505,.748,.075,1.),(-.415,.683,.110,1.1),(-.425,.813,.005,.95),(.440,.778,.020,1.05),(.510,.698,.090,1.))): N+=f'[node name="Flame{j+1}" type="MeshInstance3D" parent="Structure/OrbNiche"]\ntransform = Transform3D({k}, 0, 0, 0, {k}, 0, 0, 0, {k}, {x_}, {y_}, {z_})\ncast_shadow = 0\nmesh = ExtResource("candle_flame")\n\n'
for j,(x_,y_) in enumerate(((-.40,.93),(.42,.90))): N+=f'[node name="CandleLight{j+1}" type="OmniLight3D" parent="Structure/OrbNiche"]\ntransform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {x_}, {y_}, 0.13)\nlight_color = Color(1, 0.68, 0.36, 1)\nlight_energy = 0.32\nlight_specular = 0.2\nomni_range = 1.5\nomni_attenuation = 1.1\nscript = ExtResource("{fl}")\namount = 0.16\nsway = 0.008\nfollows_time = true\n\n'
i=t.index('[node name="Dormer1"'); t=t[:i]+N+t[i:]
x,z=wall(5.03); t,n=re.subn(r'(\[node name="OrbAlcove" parent="Props"[^\n]*\n)transform = [^\n]*',lambda m:m[1]+'transform = '+at(x,0,z),t); assert n==1
open(f,'w',encoding='utf8',newline='\n').write(t)
f='props/orb_alcove.tscn'; t=open(f,encoding='utf8').read()
for q in('Drape','Part9'): t=re.sub(r'\[node name="%s"[^\[]*'%q,'',t)
for q in('orb_curtains','orb_valance'): t=re.sub(r'\[ext_resource [^\n]*%s[^\n]*\n'%q,'',t)
open(f,'w',encoding='utf8',newline='\n').write(t)

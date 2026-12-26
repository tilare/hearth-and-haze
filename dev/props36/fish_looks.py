# Writes the materials of the fish, one for the skin, one for the eyes and one for the fins of each. Change them here: make_fish.py imports this first.
# wave, waves_per_meter and still say how it swims and have to be the same for skin and fins.
import os
D=os.path.dirname(os.path.abspath(__file__)); M=os.path.join(D,'..','..','materials')
BOTH=dict(wave=.24,waves_per_meter=11.,still=-.05,side_fins=.05,fanning=.25,flapping=0.,middle=(0,0,0),swelling=0.)
SKIN=dict(roughness=.36,sheen='5c8f97',sheen_strength=.35,glow_energy=0.,scale_size=.0,scale_depth=.5,scales_between=(-.05,.1))
FIN=dict(roughness=.45,translucent=.6,glow_energy=0.)
LOOKS={
 'ordinary':(dict(still=-.06,side_fins=.040),dict(scale_size=.0125,scales_between=(-.070,.135),sheen='b9b27a',sheen_strength=.30),{}),
 'gold':(dict(still=-.03,wave=.30,waves_per_meter=13.,side_fins=.046),dict(scale_size=.0100,scales_between=(-.040,.075),sheen='ffd27a',sheen_strength=.45),dict(translucent=.9)),
 'minnow':(dict(still=-.03,wave=.26,waves_per_meter=22.,side_fins=.014),dict(scale_size=.0050,scales_between=(-.038,.060),sheen='8fd0e8',sheen_strength=.6,roughness=.25),{}),
 'moon':(dict(still=.02,wave=.16,waves_per_meter=6.,side_fins=.046),dict(roughness=.55,sheen='a9bfe6',sheen_strength=.4,glow_energy=1.5),dict(glow_energy=.35)),
 'koi':(dict(still=-.08,wave=.24,waves_per_meter=10.,side_fins=.046),dict(scale_size=.0150,scale_depth=.75,scales_between=(-.095,.170),sheen='ff9a4a',sheen_strength=.22,glow_energy=2.6),dict(glow_energy=.75)),
 'frost':(dict(still=-.06,side_fins=.036),dict(roughness=.12,scale_size=.0080,scale_depth=.30,scales_between=(-.080,.140),sheen='c9f2ff',sheen_strength=.85,glow_energy=.35),dict(roughness=.15,translucent=.9,glow_energy=.12)),
 'eel':(dict(still=-.24,wave=.10,waves_per_meter=17.,side_fins=.024),dict(roughness=.22,sheen='4a78c8',sheen_strength=.5,glow_energy=3.2),dict(glow_energy=.25)),
 'ray':(dict(still=.06,wave=.18,waves_per_meter=9.,side_fins=9.,flapping=1.9),dict(roughness=.5,sheen='dfeaf2',sheen_strength=.55),dict(translucent=1.)),
 'star':(dict(still=-.04,wave=.24,waves_per_meter=17.,side_fins=.020),dict(roughness=.22,scale_size=.0055,scale_depth=.35,scales_between=(-.045,.075),sheen='7d7ae0',sheen_strength=.7,glow_energy=3.4),dict(glow_energy=1.1)),
 'odd':(dict(still=.05,wave=.20,waves_per_meter=9.,side_fins=9.),dict(roughness=.24,sheen='e8c0f0',sheen_strength=.55),dict(translucent=.8)),
 'puffer':(dict(still=.03,wave=.34,waves_per_meter=10.,side_fins=.050,fanning=.6,middle=(0,-.004,-.006),swelling=.034),dict(roughness=.42,sheen='f2e2a8',sheen_strength=.25),{}),
}
def lin(h): return ', '.join('%.4f'%(int(h[i:i+2],16)/255) for i in(0,2,4))
def value(v): return 'Color(%s, 1)'%lin(v) if isinstance(v,str) else 'Vector%d(%s)'%(len(v),', '.join('%g'%x for x in v)) if isinstance(v,tuple) else repr(float(v))
def write(name,shader,d):
    t='[gd_resource type="ShaderMaterial" format=3]\n\n[ext_resource type="Shader" path="res://fishing/%s.gdshader" id="1"]\n\n[resource]\nrender_priority = 0\nshader = ExtResource("1")\n'%shader
    t+=''.join('shader_parameter/%s = %s\n'%(k,value(v)) for k,v in d.items()); p=os.path.join(M,name+'.tres')
    if not os.path.exists(p) or open(p,encoding='utf8').read()!=t: open(p,'w',encoding='utf8',newline='\n').write(t)
for n,(b,s,f) in LOOKS.items(): c={'albedo':'cccccc',**BOTH,**b}; write('fish_'+n,'fish',{**c,**SKIN,**s}); write('eye_'+n,'fish',{**c,**SKIN}); write('fin_'+n,'fin',{**c,**FIN,**f})

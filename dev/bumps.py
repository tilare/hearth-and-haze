# Adds or refreshes the Bump node of every prop, as text, so nothing else in the scenes changes.
# Settings: tilt, sound, volume, then what rattles (groups by default, single things after "one:").
import re,sys,os
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
S='res://assets/audio/effects/'
P={
 'armchair':(1.3,'bump_soft',-13,''),'apothecary_table':(.6,'bump_glass',-15,'one:SmallBottles1,Bottle1,Potion2,StarTincture'),
 'pipe_stand':(1.3,'bump_glass',-17,'Jars'),'record_player':(.7,'bump_wood',-14,''),'record_crate':(1.5,'bump_wood',-16,''),
 'self_turning_book':(1.8,'bump_wood',-17,''),'hourglass':(1.2,'bump_wood',-16,''),'orb_alcove':(.4,'bump_soft',-15,'one:Drape'),
 'moody_plant':(2.2,'bump_clay',-14,''),'hammock':(0,'',-14,''),'rocking_chair':(0,'',-14,''),'raven_perch':(2.0,'bump_wood',-18,'','bumped:perch'),
 'table_lantern':(1.6,'bump_glass',-20,''),'telescope':(1.0,'bump_metal',-17,''),'lute':(2.2,'bump_lute',-16,''),
 'cat':(0,'',-14,''),'toad':(1.6,'bump_soft',-15,'','bumped:toad'),'kitchen':(0,'bump_metal',-14,'Tins'),'fireplace':(0,'bump_soft',-16,'','bumped:hearth'),
 'magic_lantern':(1.4,'bump_metal',-17,''),'chessboard':(1.4,'bump_wood',-17,'Pieces'),
 'aquarium':(.5,'',-14,''),
 'hot_tub':(0,'bump_wood',-15,''),
 'wardrobe':(.5,'bump_wood',-14,''),
 'jar_universe':(1.6,'bump_wood',-16,''),
 'mysterious_egg':(.6,'',-14,''),
 'stool':(2.4,'bump_wood',-16,''),'hearth_cushion':(2.0,'bump_soft',-18,''),'garden_chair':(2.0,'bump_wood',-16,''),'window_seat':(0,'bump_wood',-17,''),
 'mirror':(.5,'bump_glass',-18,'','bumped:mirror'),
 'small_door':(0,'small_knock',-14,'','bumped:small_door'),'trinket_shelf':(0,'bump_glass',-18,'Slots'),
}
def res(s,kind,path,key):
    m=re.search(r'\[ext_resource type="%s"[^\]]*path="%s" id="([^"]+)"\]'%(kind,re.escape(path)),s)
    if m: return s,m.group(1)
    line='[ext_resource type="%s" path="%s" id="%s"]\n'%(kind,path,key)
    i=s.rfind('[ext_resource'); i=s.index('\n',i)+1 if i>=0 else s.index('\n')+2
    return s[:i]+line+s[i:],key
def node(s,name,parent,tilt,snd,db,rat,moment='',body='',target='',meshes=False):
    s=re.sub(r'\n\[node name="%s" type="Node3D" parent="%s"[^\]]*\]\n(?:[^\[\n].*\n)*'%(name,re.escape(parent)),'\n',s)
    s,sc=res(s,'Script','res://interaction/bump.gd','bump_script'); lines=['script = ExtResource("%s")'%sc]; paths=[]
    for k,v in (('body',body),('target',target)):
        if v: paths.append(k); lines.append('%s = NodePath("%s")'%(k,v))
    if meshes: lines.append('rocks_body_meshes = true')
    lines.append('tilt = %s'%float(tilt))
    if rat:
        k,items=('rattles',rat[4:]) if rat.startswith('one:') else ('rattling_groups',rat); paths.append(k)
        lines.append('%s = [%s]'%(k,', '.join('NodePath("../Visual/%s")'%q for q in items.split(','))))
    if snd: s,a=res(s,'AudioStream',S+snd+'.wav','snd_'+snd); lines.append('sound = ExtResource("%s")'%a)
    lines.append('volume_db = %s'%float(db))
    if moment: lines.append('moment = &"%s"'%moment)
    np=' node_paths=PackedStringArray(%s)'%', '.join('"%s"'%q for q in paths) if paths else ''
    return s.rstrip('\n')+'\n\n[node name="%s" type="Node3D" parent="%s"%s]\n'%(name,parent,np)+'\n'.join(lines)+'\n'
def edit(p,f):
    s=open(p,encoding='utf8',newline='').read(); crlf='\r\n' in s; s=f(s.replace('\r\n','\n')); s=re.sub(r'\n{3,}','\n\n',s); s=re.sub(r' load_steps=\d+','',s,count=1)
    open(p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if crlf else s)
for n,a in P.items(): edit('props/%s.tscn'%n,lambda s:node(s,'Bump','.',*a))
edit('room/balcony.tscn',lambda s:node(s,'LemonBump','.',2.6,'bump_clay',-15,'',body='../LemonTreeBody',target='../LemonTree'))
print('bumps',len(P)+1)

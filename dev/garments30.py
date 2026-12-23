# Writes every garment of the wardrobe into player/wizard/garments/. Change them here and run again.
import os,glob
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
D='player/wizard/garments/'
for f in glob.glob(D+'*.tres'): os.remove(f)
ROBE,BORDER,HAT,BAND,LEGS,FEET=range(6); PLAIN,MOONS,VINE,WAVES,_,MUSH,FISH,FEATHER=range(8)
c=lambda h:'Color(%s, 1)'%', '.join('%.9g'%(int(h[i:i+2],16)/255) for i in (0,2,4)); n=[0]
def g(id,slot,title,text,by='',riddle='',**k):
    n[0]+=1; o=[f'id = &"{id}"',f'slot = {slot}',f'order = {1 if id=="hat_moons" else n[0]}',f'title = "{title}"',f'text = "{text}"']
    if by: o+=[f'found_by = "{by}"',f'riddle = "{riddle}"']
    for a,v in k.items(): o.append(f'{a} = '+(c(v) if isinstance(v,str) else str(v).lower()))
    open(D+id+'.tres','w',encoding='utf8',newline='\n').write('[gd_resource type="Resource" script_class="WizardGarment" format=3]\n\n[ext_resource type="Script" path="res://player/wizard/wizard_garment.gd" id="1"]\n\n[resource]\nscript = ExtResource("1")\n'+'\n'.join(o)+'\n')
def robe(id,t,x,col,shade,band,lin,metal,*b): g(id,ROBE,t,x,*b,color=col,shade=shade,band=band,lining=lin,metal=metal)
def hat(id,t,x,col,shade,band,metal,*b): g(id,HAT,t,x,*b,color=col,shade=shade,band=band,metal=metal)
def legs(id,t,x,col,band,striped,*b): g(id,LEGS,t,x,*b,color=col,band=band,striped=striped)
def feet(id,t,x,col,sole,*b): g(id,FEET,t,x,*b,color=col,shade=sole)
def sewn(id,t,hatname,x,y,thread,pat,*b): g(id,BORDER,t,x,*b,thread=thread,pattern=pat); g('hat_'+id,BAND,hatname,y,*b,thread=thread,pattern=pat)

robe('plum','The plum one','You have worn it for years. It has given up and taken your shape.','5b2a78','2b1140','3a1650','2f1546','e8b04a')
robe('midnight','Midnight blue','For evenings, and for mornings that are still evenings.','26386f','111a3a','18244e','141d42','d9c27a')
robe('moss','Moss green','Matches the forest. You could lie down in it and not be found, which is the idea.','3f6138','1b2f1c','294426','20351f','d8a94c')
robe('wine','Wine red','The stains are in there somewhere. That is why it is this color.','7c2338','38101c','551729','3f1220','e0b058')
robe('drowned','The river robe','It was hanging on your hook, in both senses. It has nearly dried.','1f7078','0c333a','15505a','113f47','dfe6d2','catch/river_robe','Someone lost it a long way down. A line is longer.')
robe('raven','Raven black','Plucked, combed and slightly too tight in the wings.','2b2a38','0e0d15','1b1a26','3b2a52','8f93b8','trinket/black_parcel','Feed somebody well dressed, and be patient.')
robe('cosmic','The color of the last star','You brought it back from the tincture. Nobody saw you pack.','2b1d5e','0d0a2b','1c1450','4a2a86','ffe9a8','codex/star_tincture','It is hanging in the sky. Drink something that knows the way.')

sewn('vine','A vine','A vine','It grows a little every spring. Do not water it.','The same vine. It found the hat by itself.','e0a13c',VINE)
sewn('moons','Moons and stars','Moons and stars','Traditional. Every wizard has them, and none can say which moon.','They show the sky of a night that nobody wrote down.','e0a13c',MOONS)
sewn('waves','Waves','Waves','In silver. They come in and go out when you are not looking.','High tide, all the way around.','b9d3dc',WAVES)
sewn('plain','Nothing at all','Nothing at all','For the wizard who has nothing to prove, or has lost the needle.','It draws attention to the face. Think it over.','cfc3ad',PLAIN)
sewn('mushrooms','Mushrooms','Mushrooms','They were not there before you were small. They will not discuss it.','Seven of them, or one that you meet seven times.','f0dcc0',MUSH,'codex/moon_caps','You would have to be much smaller to see how it is sewn.')
sewn('fishes','A row of fish','A row of fish','All swimming the same way. It is the only shoal that ever listened to you.','They go around once a day and are surprised every time.','f2a45c',FISH,'catch/sewing_box','The needle is at the bottom of the valley, still threaded.')
sewn('feathers','Feathers','Feathers','Sewn by beak. The stitches are better than yours.','One of them moved. No, it did not.','a9b4e8',FEATHER,'trinket/feather_parcel','It can only be sewn with a beak. Leave a little bread.')

hat('plum_hat','The plum hat','The point is slightly bent. So was the wizard who sold it.','5b2a78','2b1140','3a1650','d99a34')
hat('midnight_hat','The midnight hat','Darker inside than it should be.','26386f','111a3a','18244e','e8dba6')
hat('moss_hat','The moss hat','Something small lives in the tip and pays no rent.','3f6138','1b2f1c','294426','d8a94c')
hat('wine_hat','The wine hat','It arrives at parties before you do.','7c2338','38101c','551729','e0b058')
hat('straw_hat','A straw hat','For fishing. It came off somebody who was fishing.','a97c34','6a4716','7a2f26','f3e3b4','catch/straw_hat','Gone with the wind, then with the water. You have a hook.')
hat('raven_hat','The black hat','It looks at you when you are not wearing it.','2b2a38','0e0d15','1b1a26','c9cde8','trinket/black_parcel','Feed somebody well dressed, and be patient.')

legs('plum_stripes','Plum, with amber stripes','One is slightly longer. You no longer know which.','3a2b4d','c97b2f',True)
legs('moss_stripes','Moss, with cream stripes','Warm, loud and nobody can see them. Almost nobody.','35532f','e6dcc0',True)
legs('red_stockings','Plain red','For walking quickly. You have had them for years and they are like new.','8e2b30','8e2b30',False)
legs('wool','Undyed wool','They itch, which keeps you awake, which you hold against them.','cdbfa4','cdbfa4',False)
legs('odd_pair','An odd pair','They were found separately and have agreed to be a pair.','e8b83a','3d7f8c',True,'trinket/sock_parcel','Someone with wings collects socks. Pay them in crumbs.')
legs('toad_stripes','Toad green, with purple','They were gray before you left. Everything was.','6b8a32','7a3fa0',True,'codex/toad_venom','The toad knows. It is waiting for you to ask three times.')

feet('brown_boots','The brown boots','They know the way from the chair to the kettle.','6e3f24','3c2012')
feet('black_boots','The good boots','Polished once. It is remembered as a long day.','2c2630','15111a')
feet('red_boots','Red boots','They wanted to go dancing. You sat down, and now they know.','96301f','4a1a12')
feet('waders','The waders','They held the river for a while. Now they hold you, and miss it.','4d7a52','c9a23f','catch/waders','They are standing in the river without anybody in them.')
print(n[0],'garments')

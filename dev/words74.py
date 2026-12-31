# What the mice of the club say: writes characters/data/club_*.tres. Change words here.
import os; os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
def write(name,title,color,voice,pitch,db,pace,chat,L):
    ext='[ext_resource type="Script" path="res://characters/spoken_line.gd" id="1"]\n[ext_resource type="Script" path="res://characters/character_data.gd" id="2"]\n[ext_resource type="AudioStream" path="res://assets/audio/voices/%s_1.wav" id="v1"]\n'%voice+''.join(f'[ext_resource type="AudioStream" path="res://assets/audio/voices/{voice}_{i}.wav" id="v{i}"]\n' for i in range(2,7))
    o=f'[gd_resource type="Resource" script_class="CharacterData" format=3]\n\n{ext}\n'; n=0; ids=[]
    for topic,rows in L.items():
        for r in rows:
            t,need=(r if isinstance(r,tuple) else (r,())); n+=1; ids.append(f'SubResource("l{n}")'); o+=f'[sub_resource type="Resource" id="l{n}"]\nscript = ExtResource("1")\ntopic = &"{topic}"\ntext = "{t}"\n'+('needs = Array[StringName]([%s])\n'%', '.join(f'&"{q}"' for q in need) if need else '')+'\n'
    o+='[sub_resource type="AudioStreamRandomizer" id="mumbles"]\nplayback_mode = 0\nstreams_count = 6\n'+''.join(f'stream_{i}/stream = ExtResource("v{i+1}")\n' for i in range(6))
    o+=f'\n[resource]\nscript = ExtResource("2")\ntitle = "{title}"\ncolor = Color({color}, 1)\nmumbles = SubResource("mumbles")\npitch = {pitch}\nvolume_db = {db}\npace = {pace}\nchattiness = {chat}\nlines = Array[ExtResource("1")]([{", ".join(ids)}])\n'
    open(f'characters/data/{name}.tres','w',encoding='utf8',newline='\n').write(o); print(name,n)
write('club_bouncer','The Bouncer','0.86, 0.82, 0.92','toad',1.15,-8,5.0,0,{
 'greeting':['Evening.','Hold it.','Name. Never mind.','Nobody gets past me. Usually they ask first.'],
 'enter':['Are you on the list? There is no list. Go in.','Any cats on you? Fine. In.','You are taller than the last wizard. In you go.','Hat stays on. House rule. The rule is that hats are good.','Do you have the password? Me neither. In.','I have never turned anybody away. Keep that to yourself.','Age? Several hundred? That will do.','One at a time. There is one of you. Go ahead.'],
 'chat':['It is open. It was always open. The rope is for atmosphere.','I do not dance. This is me not dancing.','My mother is in there. Do not mention the earpiece.','The earpiece? It is a hazelnut on a string.','I bench a walnut.','If the large tabby asks, this is a cupboard.','You could just walk past, you know. Everybody does.'],
 'idle':['Quiet up here tonight.','Somebody downstairs is using the broom again.','Copy that. Nobody copied. It is a hazelnut.']})
write('club_dj','DJ Whiskers','1, 0.82, 0.55','reflection',1.75,-12,8.0,.3,{
 'chat':['This one is called Untitled Nine. So was the last one.','I do not take requests. I take suggestions, and then I am hurt.','Left button is bass. Right button is a button.','I was classically trained. On a wheel.','Do you feel that? That is the floor. It is made of coats.','You are the one with the lute! We sample you. All the time.','I have two records and I have never known which is which.','Keep dancing. If you stop I have to look at you.'],
 'asked':['On the list. I will pretend it was my idea.','Bold. I would have said something else. On it goes.','Never heard of it. I will nod until it starts.','That one! My cousin was conceived to that one.','You have taste. I will not say which.','Requests go in the hat. There is no hat. Fine, give it here.'],
 'broken':['That one is stuck. I blew on it. Next!','It will not play. It is not me, it is the outside world.'],
 'club_song':['This one goes out to the tall one!','Everybody be nice. Somebody chose this.','I give you what was asked for. Remember that you asked.'],
 'danced':['Yes! The tall one! Look at the tall one!','That is not a dance, but it is certainly something. More.','Somebody give that wizard some room.'],
 'fog':['The button! Somebody always finds the button. Beautiful.','Where did everybody go? There you are. Where did everybody go?','It is steam. It is mostly steam. A little of it is pea soup.','Now it looks like a real place!'],
 'podium':['Look up! Look slightly up!','The wheel is yours! It was going round anyway.','That is what the lamp is for!','Somebody has practised. Or nobody has. Marvellous.'],
 'confetti':['Who let the tall one near the string?','That was the raffle! Nobody won!','Paper! We are rich!','Somebody will have to sweep that. Not today. Not ever.'],
 'idle':['Make some noise! Quieter than that. There is a cat.','This next one goes out to whoever owns the broom.','Is everybody here? Nobody count.','Hands up! Both kinds!']})
write('club_barkeep','The Barkeep','0.95, 0.86, 0.68','raven',1.45,-8,6.5,0,{
 'beer':['One acorn stout. It has been in there since October.','Here. The foam is mostly foam.','On the house. The house is downstairs and does not know.','Pint of the brown. There is only the brown.','That is a small beer. Relatively speaking, it is enormous.'],
 'pipe':['Careful, that one is older than the barrel.','Bring it back. It lives on the cork.','Smoke rings go toward the lights, please. They like it.'],
 'full':['You have one. I admire the ambition.','That one is still full. Drink, then talk.'],
 'chat':['The bottles? Colored water, mostly. One is not. I lost track.','Thirty years behind this counter. It is made of dominoes. I am waiting for the obvious.','I water the plants with what is left. We have no plants any more.','The one with the hat like a lampshade? That is a lampshade.','You can take it to the sofa. Do not take it to the beans.','Tips are in buttons. The floor is paid off by spring.'],
 'idle':['Last orders! No. I just like saying it.','Same again for the frog.','If anybody has lost a tail, it is behind the bar.']})
write('club_roller','Twiddle','0.72, 0.92, 0.66','raven',1.6,-10,6.2,0,{
 'joint':['Fresh. Still warm from my thinking about it.','Left end in the mouth. The other left.','That one I am proud of. Go on.','Take it. I get lonely when the tray is full.','Hand rolled. I have very small hands.','Mild. I have been told. By somebody who then sat down.'],
 'none':['One moment. Art. One moment.','The tray is empty. This has never happened. I am rolling. I am rolling!'],
 'chat':['Tuck, roll, lick, twist. That is also how I was raised.','Four thousand and six. No. Four thousand and seven.','I was a watchmaker. This is the same, but people come back happier.','The one behind my ear? That is for later. It has been later for years.','Nobody asked me to stop, so.','The trick is not to sneeze. I have sneezed. We do not speak of March.','The green shade is for the light. And for the look.'],
 'idle':['Tuck. Roll. Lick. Twist.','That one came out slightly philosophical.','Eight on the tray. Nobody breathe.']})
write('club_fizzer','Fizzwick','1, 0.72, 0.80','raven',1.85,-10,6.6,0,{
 'bliss':['One fizzer. I choose. You would only dither.','Hold still. Not you. The tablet.','Eyes on the glass, please. This is the good part.','The toad ones are not made of toad. The barkeep asked.','The shape does nothing. The arguments about the shape have been terrible.','One glass, one fizzer, one straw. That is the whole science.','To the last drop. It starts at the bottom.','Sip it. Then go and stand near something warm.'],
 'chat':['The straw is not optional. I have standards.','I sorted them by shape this morning. Then somebody danced.','It is only soda until it is not.','That sign took me a week. I had to stop at two.','Two pulls is a plain soda. One and a half is a mistake.','The hat is folded from a love letter. Not one of mine.','The fountain was a perfume bottle once. Tuesdays still smell of violets.','You have one in you already. I can see it from here.'],
 'idle':['Star, moon, heart, cat. Star, moon. Bother.','There is a smudge on this. There is always a smudge.','Plain soda for the sailor! He knows what he did.','Somebody has been at the straws.']})
write('club_cloak','The Cloakroom','0.78, 0.88, 0.95','raven',1.3,-10,4.6,0,{
 'chat':['Coat? No. You need that. It is most of you.','I look after the coats. The coats look after me.','Number seven. You are always number seven. There is only one ticket.','I am not asleep. I am checking my eyelids for moths.','Somebody handed in a hat last winter. There was somebody in it.','Take your time. I have been taking mine for years.','You can leave the beard here. It will be safe. It will be warm.'],
 'idle':['Mmh. Two coats. Three coats. Sheep.','No running in the cloakroom. No reason. I just heard it once.']})
write('club_stall','Somebody in there','0.86, 0.93, 0.72','raven',1.7,-11,6.0,0,{
 'chat':['Occupied!','One moment. I have been saying that since Tuesday.','I am fine. The lock is not. We have come to an understanding.','Is it still Tuesday? Do not tell me.','Could you ask them to play the one that goes thump? They are. Never mind.','I came in for a quick think. It was not quick.','There is a lot to read in here. I wrote most of it.','Slide some cheese under the door. No reason.'],
 'idle':['Hello? Is the queue still there? Tell it I say hello.','I have named all the tiles.']})

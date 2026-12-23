extends "build6.gd"
# Stage 7, the words: characters, letters, trinkets and codex entries.
# Text lives in the .tres files from here on; edit it there.

func cast() -> void:
	person("skull", "Skull", "efe3c4", 1.0, -7.0, 7.0, .55, SKULL)
	person("toad", "Toad", "c9dc8a", 1.0, -6.0, 4.6, .45, TOAD)
	person("raven", "Raven", "e6e2ff", 1.0, -6.0, 6.0, .4, RAVEN)

func person(id: String, title: String, col: String, pitch: float, db: float, pace: float, chatty: float, said: Array) -> void:
	var c: Resource = load("res://characters/character_data.gd").new()
	c.title = title; c.color = Color(col); c.pitch = pitch; c.volume_db = db; c.pace = pace; c.chattiness = chatty
	var r := AudioStreamRandomizer.new()
	for i in 6: r.add_stream(i, load("res://assets/audio/voices/%s_%d.wav" % [id, i+1]))
	c.mumbles = r
	var lines: Array[SpokenLine] = []
	for q in said:
		var l: Resource = load("res://characters/spoken_line.gd").new()
		l.topic = StringName(q[0]); l.text = q[1]
		var n: Array[StringName] = []
		for k in q.slice(2): n.append(StringName(k))
		l.needs = n; lines.append(l)
	c.lines = lines
	ResourceSaver.save(c, "res://characters/data/%s.tres" % id)

const SKULL := [
	["poor","{score}. And I am rounding up."], ["poor","{score}. I have seen better come out of a wet log."], ["poor","{score}. Was that it, or was that the warm-up?"],
	["poor","{score}. I no longer breathe, and I could have done that."], ["poor","{score}. Brave of you to do it in front of people."],
	["fair","{score}. It had edges. I will give it edges."], ["fair","{score}. Adequate. Do not let it go to your hat."], ["fair","{score}. I felt something. It was a draft."],
	["fair","{score}. It arrived, it hung there, it left. Like my cousin."], ["fair","{score}. Good shape. Poor posture."], ["fair","{score}. If I had eyelids, one of them would have moved."],
	["good","{score}. ...Yes. Fine. {score}."], ["good","{score}. Do not look so pleased. It spoils the lines."], ["good","{score}. I am going to say it was the lighting."],
	["good","{score}. Somewhere in here, a memory of a heart did a thing."],
	["nine","Nine. I would like to sit down. I would like to be able to sit down."], ["nine","Nine. Ten is for the dead, and even we do not get it often."], ["nine","Nine. Tell no one that I was moved. I cannot be moved. I have no neck."],
	["unseen","I heard an exhale out there. I am assuming it was mediocre."], ["unseen","If you blow it outside, it does not count. I do not make the rules. I do, actually."], ["unseen","Was it good? Do not tell me. You would only say yes."],
	["chat","Oh good. Company."], ["chat","I used to have a body. It was mostly upkeep."], ["chat","People assume that I am grinning. This is just the layout."],
	["chat","You may put your keys in me. Everyone else has."], ["chat","I have been staring at that keg for ninety years. Do you know what that does to a person with no throat?"],
	["chat","The toad and I do not speak. We tried it once. He won."], ["chat","Ask me about the afterlife. No? Good. It is mostly shelving."], ["chat","I was somebody's teacher. I forget what of. Posture, by the look of it."],
	["chat","Blow a ring. Go on. I have cleared my whole evening."], ["chat","I keep the score on the slate, so that we both remember how it could be."],
	["chat","You have had a beer. I can tell, because you are listening to me.","buzz:beer"], ["chat","You are looking at me as if I were profound. Pass that joint to somebody with lungs.","buzz:joint"],
	["chat","Whatever you have taken, I want you to know that I look like this all the time.","tripping"], ["chat","You are the size of a candlestick. This is the most I have ever respected you.","tripping:moon_caps"],
	["chat","Everybody has a face today. Welcome to how I feel about furniture.","tripping:toad_nectar"], ["chat","It is raining. I am hollow. Please appreciate that I have not made it a poem.","weather:rain"],
	["chat","The fire is out. I do not feel the cold. I do feel the judgment of the kettle.","fire_out"], ["chat","That record again. My foot would be tapping. It is in Gorsh, I believe.","music"],
	["chat","Your plant is in bloom. I have not been this annoyed by a color since I had eyes.","plant_in_bloom"], ["chat","That bird is back. It looks at me like I am a bowl.","raven_here"],
	["idle","Do not mind me. I am only resting my everything."], ["idle","Somebody sighed. I believe it was the armchair."], ["idle","I spy, with my little eye. No. Never mind."],
	["idle","Nine more centuries, and I am asking for a window seat."], ["idle","Is it still today? It has been today for ages."],
	["idle","You have not blown a ring in a while. I say that without any hope.","seated"], ["idle","Night. The hour when skulls look their best.","time:night"],
	["idle","Morning. Some of us did not need to wake up for it.","time:morning"], ["idle","Good weather for being indoors, without skin.","weather:blizzard"],
	["record","Oh, this one. They played it at my funeral. I had asked them not to."], ["record","Music. Finally, something to drown out the plant."],
	["beer_finished","Finished already? I would have made that last. I would have made it last forever."], ["joint_finished","It smells like my youth in here. My youth was a barn."],
	["fire_out","Ah. Darkness. My good side."], ["trip:prism_tabs","You are going to stare at that rug for an hour. I will keep the time."], ["trip:star_tincture","Is there a ceiling? You seem unsure. I am not going to help."],
	["trip:moon_caps","Where did you go? Oh. Down there. Hello."], ["trip:toad_nectar","Do not ask the armchair about its feelings. It has been waiting for somebody to ask."],
	["sobered","And we are back. You were very interesting for a while. In your opinion."], ["trip_refused","Even the drugs have standards now. I am so proud."],
	["cat_hunted","The cat gave it a two."], ["cat_petted","Nobody ever does that to me. I am only noting it."], ["skull_impressed","That does not happen often. Do not make it happen often."],
	["plant_bloomed","It bloomed. Ninety years on this table, and nobody ever waters me."], ["sat:hammock","Careful. I knew a man who got into one of those. He is still in it."],
	["weather:thunderstorm","Thunder. It is only the sky dropping things."], ["raven_landed","The bird. Cover my sockets."], ["letter","Read it out loud. No, slower. With the voices."],
	["hourglass_agreed","You asked for now, and got now. Truly, the arts are in good hands."],
]

const TOAD := [
	["visit_1","You have the look of a person with questions. I had tenure once. In a sense. In a pond."],
	["visit_2","Still here. I do not say which one of us I mean."],
	["visit_3","On the table with it. Do not thank me. Do not ask."],
	["watered","Mm. Continue."], ["watered","At last. Somebody has read the literature."], ["watered","A little to the left. The left is where I keep my regrets."],
	["chat","One drop. I knew a two-drop person. Good listener now. Excellent legs. Oak."], ["chat","The question was better before you asked it."],
	["chat","Was I a wizard? Was the pond a moat? We can both do this all evening."], ["chat","I have never owned a hat. That hat behind me is not mine. It is a coincidence with a brim."],
	["chat","There are two kinds of toad. I am the other one."], ["chat","I once turned a prince into something useful. That is, I read about it."],
	["chat","Patience is only sitting, done on purpose."], ["chat","You want wisdom. Very well. Damp is a state of mind."], ["chat","Everything passes. Flies pass more slowly, if you wait."],
	["chat","I am not fat. I am a small toad with a large amount of evidence."], ["chat","If a kiss were going to do it, somebody would have been disappointed by now."],
	["chat","They took my name off the door. If there was a door. If there was a name."], ["chat","I miss chalk. As an ordinary toad would."], ["chat","Do not water the plant out of guilt. It can taste guilt. It likes it."],
	["chat","You have been into the vial. How is the armchair? Give it my regards.","tripping:toad_nectar"], ["chat","You are smaller than I am. Finally, a conversation at the proper angle.","tripping:moon_caps"],
	["chat","The ceiling is gone. I would have marked that as an A minus.","tripping:star_tincture"], ["chat","You smell of hops and conclusions.","buzz:beer"], ["chat","Your eyes have become quite toad. It suits you.","buzz:joint"],
	["chat","Rain. I am told that I should be outside in it. I have done my fieldwork.","weather:rain"], ["chat","Night is when the real toads sing. I have a note from my physician.","time:night"],
	["chat","That stars-and-valley business outside. I used to know the names. Of some stars. As toads do.","time:night"], ["chat","This record has the hiccups. I approve.","music"],
	["chat","The bird has been asking about me. Tell it that I am a toad.","raven_here"], ["chat","It flowered. I gave a lecture on that species. To some reeds.","plant_in_bloom"],
	["chat","The professor's letter? I would not know him. He sounds handsome.","found:letter/university"],
	["idle","Hmm."], ["idle","No, no. Carry on. I was only remembering something that did not happen."], ["idle","If anybody asks, I was in the pond."], ["idle","The third law is wrong, by the way. Good night."],
	["idle","It is warm. I will allow it.","fire_lit"], ["idle","Somebody has let the evening go out.","fire_out"],
	["trip:toad_nectar","There. Now you see why I sit."], ["trip:prism_tabs","Hexagons. I told the faculty. I mean, I told the pond."], ["trip_refused","One vessel, one tide. That is chapter one."],
	["hourglass_agreed","Asking for what you have. That is a third-year exercise. I would imagine."], ["vision:toad_professor","Whatever the orb showed you, that was a different toad."],
	["weather:thunderstorm","I did not do that. It has been years since I did that."], ["skull_impressed","The skull is pleased. Write down the date."],
	["melody:toads_waltz","Where did you hear that? No. Do not tell me. Play it again."], ["constellation:the_ascending_toad","So. You looked up. We will not speak of it."],
]

const RAVEN := [
	["empty_bowl","Bowl. Empty. Interesting."], ["empty_bowl","I flew eleven miles to look at the bottom of a dish."], ["empty_bowl","Kraa. That is raven for \"well?\""],
	["dinner","Crumbs. You do have manners. Somebody owes me a coin."], ["dinner","Is that rye? I will not ask what it is doing in a wizard."], ["dinner","A full bowl. I shall behave as if I had expected it."],
	["fed","Acceptable."], ["fed","See? We can both be reasonable."], ["fed","I accept. This is not friendship. This is catering."],
	["letter_gift","Post. It was addressed to you when I found it."], ["letter_gift","Letter for you. I have read it. It drags in the middle."], ["letter_gift","Post. The seal was like that already."],
	["trinket_gift","Here. It was nobody's. It was nobody's very recently."], ["trinket_gift","Payment. Do not have it valued."], ["trinket_gift","I found this in a pocket. The pocket did not mind."],
	["uncollected","You have still not picked up the last one. I am a courier, not a museum."], ["goodbye","I have other balconies."], ["goodbye","Well. This has been an amount of time."], ["goodbye","Do not get up. You were not going to."],
	["storm","Weather. No. Absolutely not."], ["storm","My feathers are dry clean only."],
	["chat","I do not steal. I curate."], ["chat","There is a toad in there who owes me an explanation."], ["chat","From above, you all look like lids."], ["chat","I remember faces. Yours is mostly beard, so I remember the hat."],
	["chat","Your cat and I have an agreement. It is about wings. I keep mine."], ["chat","I know the way to everywhere, and I come here. Think about that. I do."],
	["chat","Is that skull using his sockets? I am asking for my eggs."], ["chat","You smell like a very relaxed bonfire.","buzz:joint"], ["chat","You keep looking at my outline. Is there a problem with my outline?","tripping"],
	["chat","I do not normally fly at night. Black on black. You would not believe the geese.","time:night"], ["chat","Rain rolls right off. Compliments do too, but you may try.","weather:rain"],
	["chat","Green sky. It does that when nobody has tidied it.","weather:aurora"], ["idle","Kraa. Nothing. I just like how it sounds out here."], ["idle","That village has eleven chimneys and one good baker."],
	["idle","I could leave at any time. I want you to notice me not doing it."], ["melody:ravens_complaint","I do not sound like that. I do not sound like that. I do not sound like that. Well?"],
]

# ---------- letters: at most about 330 characters, so they fit the sheet
func letters() -> void:
	letter("council", "The Council of Wizards\n(Attendance)", "8a2f3c", "Dear Wizard,\nYour annual report is now forty years late. In your absence you were elected treasurer, impeached, and forgiven.\nPlease confirm that you are still practicing magic. If you are only sitting there, please confirm that it is a comfortable chair.")
	letter("mother", "Your Mother", "a57ba8", "Dear, are you eating? A bird told me beer, mostly. It was a very clear bird.\nYour cousin has a second castle. I said that you have a nice view.\nPS. I am sending socks. If the raven is wearing them, let it be.")
	letter("village", "The Village\n(all of it)", "5e8c57", "To the tower.\nThe smoke that looks like a ship came over on Tuesday. The children waved. The baker has asked to join the crew.\nCould you do one of a cow? No reason. The cow has seen the ship and is being difficult.")
	letter("university", "The Registrar", "39407e", "To whom it may concern.\nWe are still looking for a professor of ours, who left mid-lecture nineteen years ago by way of a window and a pond.\nStout. Patient. Owes the library one book. If you see anybody of that description, please tell them that nobody is angry about the west wing.")
	letter("tenant", "The Previous Tenant", "b0643f", "Hello! You do not know me. I had the tower before you did.\nA few things. The hammock is load-bearing, emotionally. The bell is honest. Do not play the orb at cards.\nIf there is a skull: that is Gerald, or it is not. I left in a hurry.")
	letter("mountain", "The Mountain", "67668d", "HELLO.\nI AM THE ONE ON THE LEFT.\nYOU LOOK AT ME A GREAT DEAL IN THE EVENINGS. IT HAS BEEN NICE.\nI WANTED TO SAY SO WHILE YOU ARE STILL THERE. NO HURRY. I WROTE THIS IN YOUR GRANDFATHER'S TIME.")
	letter("cat_society", "The Society\n(you know which one)", "dd7f2e", "Regarding the orange one.\nOur member has filed a favorable report about you: warm, quiet, rarely moves, produces interesting smoke.\nYour application to be owned has been approved. No further action is required. No further action was ever required.")
	letter("yourself", "You\n(from later on)", "432343", "It is me. You. I have borrowed the good hourglass.\nI wanted to warn you about the future, but I have been sitting here for an hour trying to think of something, and it is honestly fine.\nKeep the chair. Have the other half of whatever that is. Water the plant.")

var _letters_made := 0
func letter(id: String, sender: String, seal: String, text: String) -> void:
	var l: Resource = load("res://letters/letter_data.gd").new()
	l.id = StringName(id); l.sender = sender; l.text = text; l.seal_color = Color(seal); l.order = _letters_made
	_letters_made += 1
	ResourceSaver.save(l, "res://letters/data/%s.tres" % id)

# ---------- trinkets
func trinkets() -> void:
	mat("moonlight", "cfd8ff", .4, 0.0, "aebcff", 1.6); mat("storm_glass", "3c4a78", .1, 0.0, "6f8cff", .35)
	trinket("key", "A Small Brass Key", "It opens something. The raven says you will know what when it is too late.", func(n):
		mi(n, torus(.014,.026,10), "brass", V(0,.066,0), V(90,0,0)); mi(n, cyl(.006,.05,-1,6), "brass", V(0,.026,0)); mi(n, box(.018,.007,.006), "brass", V(.011,.008,0)); mi(n, box(.013,.007,.006), "brass", V(.009,.021,0)))
	trinket("stone", "A Stone with a Face", "The face came with the stone. It looks as if you have interrupted it.", func(n):
		sk(n, "stone_light", "Stone", func(s): s.ellipsoid(V(0,.036,0), V(.05,.037,.034)))
		for x in [-1,1]: mi(n, box(.013,.0045,.006), "ink", V(x*.017,.045,.032), V(0,x*14,x*-9))
		mi(n, box(.02,.0045,.006), "ink", V(.002,.028,.0335)))
	trinket("crown", "A Very Small Crown", "Found underneath a throne, or a chair. In good condition. It has hardly been stood up in.", func(n):
		mi(n, cyl(.034,.018,.036,10), "brass", V(0,.012,0))
		for i in 5: mi(n, cyl(.009,.03,0,4), "brass", V(cos(i*TAU/5)*.031,.034,sin(i*TAU/5)*.031)); mi(n, ball(.0045,6,3), "red_cap", V(cos(i*TAU/5)*.031,.051,sin(i*TAU/5)*.031)))
	trinket("marble", "A Marble with Weather In It", "It is raining in there. Somebody very small is annoyed about it.", func(n):
		mi(n, torus(.016,.024,10), "wood_dark", V(0,.005,0)); mi(n, ball(.03,12,8), "storm_glass", V(0,.036,0))
		for q in [[-.008,.045,.024],[.008,.041,.026],[.0,.049,.022]]: mi(n, ball(.008,6,4), "cream", V(q[0],q[1],q[2]), Vector3.ZERO, V(1.3,.7,.5)))
	trinket("thimble", "A Thimble of Moonlight", "Nearly full. Do not sew with it. The last person did, and now they have a silver coat and no shadow.", func(n):
		mi(n, cyl(.018,.036,.023,10), "iron", V(0,.018,0)); mi(n, cyl(.02,.004,-1,10), "moonlight", V(0,.0365,0)))
	trinket("tooth", "A Milk Tooth", "From a dragon, going by the scorch marks. From a small one, going by the size. It was very brave about it.", func(n):
		sk(n, "bone", "Tooth", func(s): loft(s, [V(0,.0,0),V(.004,.03,0),V(.02,.062,0)], [RR(.019),RR(.014),RR(.004)], V(0,0,1), 8, 7)); mi(n, cyl(.021,.008,.02,8), "ember", V(0,.005,0)))
	trinket("soldier", "A Tin Soldier, Seated", "He has finished. He was never told what the war was about. He would like to know if there is beer.", func(n):
		mi(n, box(.034,.02,.028), "wood", V(0,.01,-.006)); mi(n, box(.022,.032,.015), "red_cap", V(0,.036,-.008)); mi(n, ball(.0105,7,5), "skin", V(0,.062,-.006)); mi(n, cyl(.0105,.02,.0095,8), "ink", V(0,.077,-.007))
		for x in [-1,1]: mi(n, box(.008,.008,.024), "iron", V(x*.007,.024,.01)); mi(n, box(.008,.024,.008), "iron", V(x*.007,.011,.021)); mi(n, box(.006,.022,.007), "red_cap", V(x*.0145,.034,-.002), V(-24,0,x*8)))
	trinket("snail", "A Clockwork Snail", "Fully wound. It has been crossing this shelf since before it was a shelf. Do not cheer. It gets nervous.", func(n):
		sk(n, "clay", "Foot", func(s): loft(s, [V(0,.007,-.04),V(0,.009,0),V(0,.012,.03),V(0,.032,.043)], [RR(.007,.005),RR(.014,.008),RR(.012,.009),RR(.008,.008)], V(1,0,0), 10, 7))
		mi(n, cyl(.026,.02,.022,10), "brass", V(0,.037,-.006), V(0,0,90)); mi(n, torus(.012,.017,10), "wood_dark", V(.011,.037,-.006), V(0,0,90)); mi(n, torus(.012,.017,10), "wood_dark", V(-.011,.037,-.006), V(0,0,90))
		for x in [-1,1]: mi(n, cyl(.0018,.018,-1,5), "clay", V(x*.005,.046,.046), V(14,0,x*-14)); mi(n, ball(.0034,5,3), "ink", V(x*.0072,.055,.048)))
	var b: Resource = load("res://trinkets/trinket_data.gd").new()
	b.id = &"button"; b.title = "A Button"; b.text = "The raven is out of ideas, but it pays its debts. Into the cup with it."; b.order = 99
	ResourceSaver.save(b, "res://trinkets/button.tres")

var _trinkets_made := 0
func trinket(id: String, title: String, text: String, build: Callable) -> void:
	var n := Node3D.new(); n.name = title.to_pascal_case().validate_node_name().replace(",","")
	build.call(n); n.scale = Vector3.ONE
	var top := Node3D.new(); top.name = "Trinket"; add(top, n, "Model"); n.scale = Vector3.ONE*1.25
	save(top, "trinkets/scenes/%s.tscn" % id)
	var t: Resource = load("res://trinkets/trinket_data.gd").new()
	t.id = StringName(id); t.title = title; t.text = text; t.order = _trinkets_made; t.scene = load("res://trinkets/scenes/%s.tscn" % id)
	_trinkets_made += 1
	ResourceSaver.save(t, "res://trinkets/data/%s.tres" % id)

## A mesh made of continuous shapes.
func sk(parent: Node, m: String, name: String, build: Callable, pos := Vector3.ZERO) -> MeshInstance3D:
	var s := Sculpt.new(); build.call(s); s.st.generate_normals(); s.st.index()
	return mi(parent, s.st.commit(), m, pos, Vector3.ZERO, Vector3.ONE, name)

# ---------- the Grimoire
func codex7() -> void:
	entry("grudging_eight", 0, 8, "A Grudging Eight", "The one without a throat has opinions about breath. Earn one that hurts it.", "The skull gave The Wizard an eight. It then asked for the lamp to be moved, because it had something in its eye. It has no eyes.", "skull_impressed", 1)
	entry("in_bloom", 2, 8, "A Mood, Flowering", "It drinks, it sulks, it listens to records. Be kind to it for a whole day and do not mention it.", "It bloomed. The Wizard stood in front of it for some time and then apologized for things that they had not done yet.", "plant_bloomed", 1)
	entry("cat_petted", 5, 10, "An Audience with the Cat", "By the warm place lies a small orange landlord. Pay in strokes. Seven will do.", "The Wizard paid the rent. The cat has issued a receipt, in the form of hair, on everything that we own.", "cat_petted", 7)
	entry("cat_moved", 5, 11, "It Was Over There", "Look away. Look back. Look away again. Three times it will not have moved.", "The cat has now been in three places. There are no witnesses to any of the journeys, and I have a page facing the room.", "cat_moved", 3)
	entry("cat_on_lap", 5, 12, "Pinned", "Sit in the good chair and look at anything but your knees.", "The Wizard cannot get up. The Wizard has explained this to the kettle, the door and the Council. It is a matter of law.", "cat_on_lap", 1)
	entry("cat_hunted", 5, 13, "Big Game", "Breathe out something with a shape, down where the orange one can reach it.", "The cat brought down a full-grown smoke. It has been insufferable since. It has asked for a plaque.", "cat_hunted", 1)
	entry("ravens_post", 5, 14, "Second-Class Post", "Leave a little bread for somebody in a black coat. They always pay.", "A letter arrived, already opened, with crumbs in it and one correction in the margin. The correction was right.", "letter", 1)
	entry("shelf_full", 5, 15, "The Collection", "Eight small things that were nobody's. The shelf has been counting.", "The shelf is full. The Wizard admired it for an evening. The raven watched through the arch, looking like a donor.", "shelf_full", 1)

func entry(id: String, section: int, order: int, title: String, riddle: String, text: String, trigger: String, times: int) -> void:
	var e: Resource = load("res://codex/codex_entry.gd").new()
	e.id = StringName(id); e.section = section; e.order = order; e.title = title; e.riddle = riddle; e.text = text; e.trigger = StringName(trigger); e.times = times
	ResourceSaver.save(e, "res://codex/entries/%s.tres" % id)

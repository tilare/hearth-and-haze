extends "build27_catches.gd"
# What the reflection says, what the others say about all this, and the Grimoire.
func person27() -> void:
	person("reflection", "Reflection", "d9c9f2", 1.0, -7.0, 5.2, .55, [
		["chat","Oh good. It is me. Us. You."],
		["chat","I was here first. I am always here first. You arrive and there I am."],
		["chat","Raise your left hand. No, your other left."],
		["chat","Do you ever wonder where I go when you leave? Neither do I. It is very quiet."],
		["chat","The room is better on this side. We have the same one, but nobody has touched ours."],
		["chat","I practiced that look for an hour before you came."],
		["chat","Say something profound. I will move my mouth, and we can both take credit."],
		["chat","People talk to themselves all the time. They rarely get answers this good."],
		["chat","You look well. I had to look well first, of course. You are welcome."],
		["chat","The beard was my idea."],
		["chat","The hat is doing most of the work. We both know that."],
		["chat","Somebody told me that the eyes are the window to the soul. Ours have a draft."],
		["chat","I read your Grimoire as well. It is written backwards here, and it makes more sense."],
		["chat","If one of us has to go to the Council, it should be you. I am mostly glass."],
		["chat","You blinked. I saw it. I was not looking away, for once."],
		["chat","Yes? I was in the middle of being you."],
		["chat","I would offer advice, but it would be yours, and we have seen how that goes."],
		["chat","On this side, the toad admits everything."],
		["chat","The skull and I do not speak. It has no reflection. It says that it is a choice."],
		["chat","It is a good robe. It hides a great deal of sitting down."],
		["chat","Beer is an excellent idea. Mine tastes of silver.","buzz:beer"],
		["chat","I am not late. You are early. Stop swaying and we will match.","buzz:beer"],
		["chat","Our eyes are the color of a good sunset. That is not a compliment.","buzz:joint"],
		["chat","Hold on. Which of us started this conversation?","buzz:joint"],
		["chat","Look at my hands. No. Really look at them.","buzz:joint"],
		["chat","Something is happening to my face. I assume that it is happening to yours.","tripping"],
		["chat","Do not worry. I am handling this for both of us.","tripping"],
		["chat","How is the weather down there? You used to be taller. I still am.","tripping:moon_caps"],
		["chat","Come closer, small one. I will not step on you. I cannot. There is glass.","tripping:moon_caps"],
		["chat","I am wearing the sky tonight. It was cold, and then it was everything.","tripping:star_tincture"],
		["chat","There are eleven of us now. Three of us are better dressed.","tripping:prism_tabs"],
		["chat","Which one of us are you talking to? Point.","tripping:prism_tabs"],
		["chat","Ribbit. Sorry. I do not know where that came from. It came from the throat.","tripping:toad_venom"],
		["chat","The third eye does not see anything special. It is mostly for show.","tripping:toad_venom"],
		["chat","The fire is out. I cannot see you very well, which has helped.","fire_out"],
		["chat","It is late. One of us should sleep. I nominate the one with eyelids.","time:night"],
		["chat","Good morning. I say that as a fact, and not as a feeling.","time:morning"],
		["chat","That storm is on my side too. It turns the other way.","weather:thunderstorm"],
		["chat","It is snowing in both rooms. Somebody should say something.","weather:snowfall"],
		["chat","The plant is in bloom. It turned its good side to the mirror. It knows me.","plant_in_bloom"],
		["chat","You have fish now. So do I. Mine swim the other way, and are happier.","fish"],
		["chat","There is a line going out of the tower and into nothing. I only mention it.","line_out"],
		["chat","Something is on your line. I can see it over your shoulder. I will not say what.","bite"],
		["chat","I like this record. On my side it ends with the beginning.","music"],
		["chat","The soap in the doorway makes us look clean. Leave it up.","ward"],
		["chat","The Watcher waved again. I waved first.","found:codex/watcher"],
		["chat","You came back from wherever that was. I stayed here and held the room.","found:codex/toad_venom"],
		["insult","You have the posture of a wet towel. I should know, I am holding it up."],
		["insult","I have seen better beards on goats. The goats had plans."],
		["insult","I do the same as you all day, and even I find it repetitive."],
		["insult","I am contractually obliged to look like this. What is your excuse?"],
		["insult","A tower full of magic, and you came to look at this."],
		["insult","I have reflected on you. There was very little to go on."],
		["insult","You are the wisest person in this room. Think about who else is in it."],
		["insult","Mirrors do not lie. I have been trying to, for your sake."],
		["insult","That hat makes you look taller. Nothing makes you look busy."],
		["insult","There are apprentices in the village who could be you by Thursday."],
		["insult","Some wizards are never late. You have managed it without an appointment."],
		["insult","You smell of beer. I am behind glass, and I know that.","buzz:beer"],
		["insult","You have been staring at me for a while. I am still not the good-looking one.","buzz:joint"],
		["insult","You let the fire go out. It had one job, and you had one job, and they were the same job.","fire_out"],
		["insult","Most people would need magic to look like this. You just stayed up.","time:night"],
		["insult","You caught a boot. It is the most outdoor thing you have done all year.","found:catch/left_boot"],
		["insult","The fish forget you every few seconds. I envy them.","fish"],
		["insult","You have never been closer to your real height.","tripping:moon_caps"],
		["insult","You licked something from a toad. I had to do it as well.","tripping:toad_venom"],
		["insult","Every one of us agrees about you. We took a vote. There are eleven of us.","tripping:prism_tabs"],
		["idle","I can see you."],
		["idle","You have something on your robe. It is the robe."],
		["idle","Do not mind me. I am only everything you do."],
		["idle","It is quiet on this side. I have started to hum."],
		["idle","The cat looked straight at me earlier. It did not look at you."],
		["idle","I moved first just now. You did not notice. Nobody ever notices."],
		["idle","I am going to blink. Now. There."],
		["caught_odd","Is that ours? It looks like ours."],
		["caught_fish","A real fish. I will tell the other side. There will be a reversed parade."],
		["globe_full","That is all of them. It must be very quiet in there now."],
		["keepsake","More things. I now have to have that as well."],
		["cat_on_lap","It is sitting on me too. Mine is warmer."],
		["ward_raised","Another one with a shiny face. I feel replaced."],
		["came_back","You left. I stood here holding your face until you came back."],
		["bumped:mirror","That is glass. I would come through if I could, to say it to your face."],
		["skull_impressed","It was a good shape. I blew the same one. Nobody scored mine."]])

func words27() -> void:
	say8("skull", [["caught_odd","You threw it back. Somebody threw me back once, in a manner of speaking."], ["caught_odd","Is it a hand? If it is ever a hand, it may be mine."], ["caught_fish","An actual fish. I give it an eight. I give you a five, for the wait."], ["globe_full","It is getting crowded in that bowl. At least they have bodies."], ["keepsake","Another object. Put it next to me. No. Not that close."], ["used:mirror","It is talking to the mirror again. It does not talk to me like that."], ["mirror_insult","I heard that. It was good. I wish that I had said it."],
		["chat","That mirror does not show me. I have decided to take it personally.","found:codex/the_other_wizard"], ["chat","The line is still out. Whatever is in there has had time to think.","line_out"]])
	say8("toad", [["caught_fish","Hm. I knew that one. It owes me a fly."], ["globe_full","A fine pond. Small. Round. No exit. I have been in worse."], ["caught_odd","The water gives back everything except the time."], ["used:mirror","Do not ask it about me. It exaggerates."], ["chat","The fish and I have an understanding. I look at them. They understand.","fish"], ["chat","Something is pulling on your line. Let it. It is good for both of you.","bite"]])
	say8("raven", [["caught_fish","Fish. Put it on the tray. No? No."], ["caught_odd","I drop things. You pull them up. This could go on for years."], ["keepsake","That was mine. Keep it. I have another one."], ["chat","The hole in the sky with the string in it. Yours? Things are lining up.","line_out"]])
	entry_8("first_boot", 5, 23, "Gone Fishing", "Out by the railing waits a very long line. Swing back, let go, and expect nothing in particular.", "The Wizard cast a line from the top of a tower and caught a left boot. There is a proud tradition in this, and the boot is at the center of it.", "caught:left_boot")
	entry_8("first_fish", 5, 24, "Against All Odds, a Fish", "The water gives back everybody's laundry first. Be patient. Something in there has fins.", "It was a fish. The Wizard looked at it, it looked at The Wizard, and neither had prepared anything. It lives in the globe now.", "fish_kept")
	entry_8("keepsake", 5, 25, "Finders, Keepers", "Not everything goes back through the hole. Some things look around and stay.", "Something from the water has moved in and chosen its own place. We have not asked for rent. It has not asked for permission.", "keepsake")
	entry_8("keepsakes_all", 5, 26, "The Water Would Like a Word", "Eight things came out and never went home. When they are all here, somebody will write.", "The Wizard now owns a small part of another world. A letter about this is on the windowsill, in a bottle. It is politely worded and underlined twice.", "keepsakes_all")
	entry_8("globe_full", 5, 27, "The Complete Pond", "One for the night, one for the snow, one for the storm. One that cannot be, at a time when things have corners.", "Every kind of fish that there is, and one that there is not. They swim in circles around a very small tower. I find it hard to look at for long.", "globe_full")
	entry_8("the_other_wizard", 5, 28, "The Other Wizard", "By the curtain stands somebody who copies everything. Say something. Wait.", "The Wizard spoke to the mirror, and the mirror had been waiting for its turn. They have the same voice. Only one of them listens to it.", "used:mirror")
	entry_8("mirror_insult", 5, 29, "An Honest Opinion", "Keep talking to the glass. Sooner or later it will stop being polite.", "The Wizard was insulted, at length, by The Wizard. I have looked for a flaw in the argument and will keep looking.", "mirror_insult")
	entry_8("impossible_fish", 1, 6, "A Fish with Corners", "Put a tab on your tongue and a hook in the water. Reel in when the walls agree with each other.", "It has three sides and is on all of them. The Wizard put it in the globe, where it swims toward itself. The other fish have stopped asking.", "caught:impossible_fish")

# as in build8.gd, which is not among the ancestors
func entry_8(id: String, section: int, order: int, title: String, riddle: String, text: String, trigger: String, needs := []) -> void:
	var d: Resource = load("res://codex/codex_entry.gd").new(); d.id = StringName(id); d.section = section; d.order = order; d.title = title; d.riddle = riddle; d.text = text; d.trigger = StringName(trigger)
	var n: Array[StringName] = []
	for k in needs: n.append(StringName(k))
	d.needs = n; ResourceSaver.save(d, "res://codex/entries/%s.tres" % id)
func say8(id: String, said: Array) -> void:
	var p := "res://characters/data/%s.tres" % id; var c: Resource = load(p); var lines: Array[SpokenLine] = []; var had := {}
	for l in c.lines: lines.append(l); had[l.text] = 1
	for q in said:
		if had.has(q[1]): continue
		var l: Resource = load("res://characters/spoken_line.gd").new(); l.topic = StringName(q[0]); l.text = q[1]
		var n: Array[StringName] = []
		for k in q.slice(2): n.append(StringName(k))
		l.needs = n; lines.append(l)
	c.lines = lines; ResourceSaver.save(c, p)

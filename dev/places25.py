# Writes trips/places/*.tres and the words of trips/data/toad_venom.tres: python dev/places25.py
import os, re
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
q = lambda s: '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'
arr = lambda l: 'Array[String]([' + ', '.join(q(x) for x in l) + '])'
PLACES = {
'flower': (0, 0, []),
'passage': (1, 1, [
 "Every door you ever closed is still open on the other side.",
 "There is no way out of here. There is also no in. It is all just hallway, and it is very fond of you.",
 "The walls are not closing in. They are leaning over to listen.",
 "You were never lost. You were being thorough.",
 "All corridors are the same corridor, wearing different carpets.",
 "The destination has been behind you the whole time, trying not to laugh.",
 "Patterns do not repeat. They insist.",
 "Something made of corridors is delighted that you are in it.",
 "The hallway is swallowing you with excellent manners.",
 "These walls have been carved by somebody with a great deal of time and no lunch break."]),
'court': (2, 1, [
 "They show you the thing. You understand the thing. You will not be able to carry the thing home.",
 "The Toad has three eyes. One for what is. One for what might be. One for snacks.",
 "You came with a question. The Toad has already eaten it. It says the question was the good part.",
 "Nobody is in charge of the universe. There is a rota, and tonight it was your turn, and you did fine.",
 "They are not applauding you. They are applauding the fact of you.",
 "Everything they juggle is you, at different ages. They have never dropped one.",
 "The joke is eleven billion years long, and you have just walked in at the end of it. Laugh anyway. It is polite.",
 "They have been expecting you. There is a banner. The banner is also expecting you.",
 "The large one is the Toad. It was always the Toad. The one in the tower is a postcard.",
 "Everybody here is juggling, and everybody has stopped pretending it is for fun."]),
'net': (4, 1, [
 "Look into one and you find the others. Look into the others and somebody waves.",
 "Pull any thread, and a stranger far away straightens their hat.",
 "Nothing is separate. This explains the socks.",
 "You are not a thread and you are not a knot. You are the small tug between them.",
 "Every kindness you forgot about is still traveling. There goes one now.",
 "The center is wherever somebody is paying attention. For the moment, that is you. Do not let it go to your head. It is already there.",
 "If everything reflects everything, then somewhere in here is a very small tower with the kettle on.",
 "A jewel at every crossing. You are in all of them, slightly late.",
 "Somebody has tied everything to everything. The knots are showing off.",
 "You are inside a net that caught nothing, and is very proud of it."]),
'deep': (5, 1, [
 "It has swum past every worry you ever had. It thought they were plankton.",
 "The song takes a hundred years. You are in the pause between two notes, and it is a comfortable pause.",
 "You are mostly water. It says hello to the rest of itself.",
 "Deep is only high up, seen by somebody who has made peace with it.",
 "It looked at you for one second. You have now been remembered by the ocean.",
 "Nothing down here has a name. Nothing down here has ever been late.",
 "The surface was only ever the part where people argued.",
 "It is a sea, and you are at the bottom of it, breathing like a professional.",
 "The lanterns are alive. They would like you to stop apologizing.",
 "Something is coming that has never once been in a hurry."]),
'procession': (6, 1, [
 "In each tower sits a wizard who believes that theirs is the only one. You wave. All of them wave.",
 "The floor has always been moving. You called it Tuesday.",
 "They are not going anywhere. They are taking everybody along.",
 "Your tower is the one in the middle. So is everybody's.",
 "Be gentle when you stamp. Somebody down there has a back.",
 "It is toads all the way across.",
 "You have spent years wondering where life was taking you. It turns out it was just walking, and thought you were enjoying the view.",
 "Every one of them is carrying a tower. There is a light on in all of them.",
 "So that is what the tower has been standing on.",
 "They walk on nothing at all, and nothing holds them up beautifully."]),
'garden': (7, 1, [
 "Growing is just staying put with enthusiasm.",
 "What you call the ground is somebody's ceiling, and they keep it lovely.",
 "The mushroom is only the hello. The rest of the sentence is underneath, and it goes on for miles.",
 "Nothing here is finished, and nobody has complained.",
 "You are also a place where things grow. Several of them send their regards.",
 "Rot is only a party that you were not told about.",
 "The moody plant has said nice things about you here. You must never bring it up.",
 "The garden has grown while you were being small about things.",
 "Some of the mushrooms are awake. None of them are judging. One of them is judging a little.",
 "Everything here is soft, tall and breathing, and none of it needs watering."]),
'light': (3, 2, [
 "Oh. It was love. How embarrassing. How completely obvious.",
 "You have been here before. You left yourself a note. The note says: hello again, nothing to fix.",
 "It was all one thing, playing hide and seek, and it is very bad at hiding.",
 "You are allowed to put it down now. All of it. It will still be there, but lighter.",
 "Remember this. You will not. That is all right. It remembers you.",
 "There was never a test.",
 "Everything is one warm color, and it knows your name.",
 "This is the part before parts.",
 "Warm. Gold. Somebody has left the good lamp on."]),
}
os.makedirs('trips/places', exist_ok=True)
for id, (slot, part, revelations) in PLACES.items():
    open('trips/places/%s.tres' % id, 'w', encoding='utf8', newline='\n').write('''[gd_resource type="Resource" script_class="TripPlace" format=3]

[ext_resource type="Script" path="res://trips/trip_place.gd" id="1_place"]

[resource]
script = ExtResource("1_place")
id = &"%s"
part = %d
slot = %d
revelations = %s
''' % (id, part, slot, arr(revelations)))
KEEP = [
 "Here is a floor. Somebody has kindly put you on it.",
 "You wrote the secret of everything on your sleeve. It says \"cheese, but sideways.\"",
 "You came back with the answer. It was in your other robe.",
 "You understood all of it. What is left is a strong feeling about spoons.",
 "The universe asked you to pass on a message. The message was \"hm.\"",
 "Hands. Two of them. That seems like the right number, but who decided.",
 "The room is exactly as you left it, and has the nerve to look innocent.",
 "You have forgotten the meaning of life. You do remember that it was shorter than expected."]
p = 'trips/data/toad_venom.tres'; s = open(p, encoding='utf8').read()
s = re.sub(r'^lines = .*\n', '', s, flags=re.M); s = re.sub(r'^keepsakes = .*\n', '', s, flags=re.M)
s = re.sub(r'^(end_line = .*\n)', lambda m: m[1] + 'keepsakes = %s\n' % arr(KEEP), s, flags=re.M)
open(p, 'w', encoding='utf8', newline='\n').write(s)
print(len(PLACES), 'places,', sum(len(v[2]) for v in PLACES.values()), 'revelations,', len(KEEP), 'keepsakes')

# Everything in the Grimoire: writes codex/entries/ anew. Change words, order and triggers HERE, then run: python dev/book69.py
# A picture: (id, title, riddle, text, trigger, more). A note right after it, in its margin: (id, text, trigger, more).
# more: needs=[states], times=n, tally=(words, moment counted; "seated" is the time spent sitting)
import os, glob, json
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'codex', 'entries'))
F = lambda s: ['found:smoke/' + s]
BOOK = [
[ # ---------------- Smoke
 ('pipe', 'The Pipe', 'It is long, it is bent, and it is resting on its stand. It has been resting all day.', 'Older than The Wizard and in better shape. Between the two of them they have one good idea an evening.', 'used:long_pipe', {}),
  ('old_tidewater', 'Old Tidewater: tastes of rain. Improves the memory, The Wizard said, four times.', 'packed:old_tidewater', {}),
  ('mossback', 'Mossback: cured beneath a troll. The Wizard is now harder to move.', 'packed:mossback', {}),
  ('emberleaf', 'Emberleaf: goes well with fire, wool and not going outside.', 'packed:emberleaf', {}),
  ('widows_plum', "Widow's Plum: lost an argument to it. Asked for a second bowl.", 'packed:widows_plum', {}),
 ('joint', 'The Small Scroll', 'A letter rolled up tight, meant to be read with fire. Read it to the end.', 'Rolled by magic, smoked by hand. The Wizard then looked at the fire for nine minutes and said “exactly”.', 'joint_finished', dict(tally=('Joints concluded', 'joint_finished'))),
 ('plain_puff', 'The Plain Puff', 'Before any trick there is a breath with no ideas in it.', 'It was smoke-shaped. Every master began here, and most of them had the sense to stop.', 'puffed', {}),
 ('ring', 'The Ring', 'Breathe out a door with nothing on either side.', 'A hole, politely surrounded. The Wizard looked at me as if I should clap. I am a book.', 'smoke:ring', dict(tally=('Rings blown', 'smoke:ring'))),
  ('full_breath', 'One of them was large enough to post a cat through. The cat has declined.', 'full:ring', {}),
 ('leapfrog', 'A Ring Through a Ring', 'The large and patient goes ahead. The small and hasty finds the door in it.', 'Two rings, taking turns being first. The Wizard called it a breakthrough. Technically it was.', '', dict(needs=F('leapfrog'))),
 ('ship', 'The Sailing Ship', 'A circle, given to the open sky, comes home with sails.', 'It has a full crew, no cargo and no destination. The Wizard says it reminds them of someone.', '', dict(needs=F('ship'))),
  ('through_the_rigging', 'Sailed clean through a ring. The crew cheered.', 'thread:ship', {}),
 ('jellyfish', 'The Jellyfish', 'Lie down between two posts. Breathe in until there is no more in. Now let the sea out.', 'No brain, no bones, drifts wherever the air is going. The Wizard and the jellyfish got along at once.', '', dict(needs=F('jellyfish'))),
 ('dragon', 'The Tiny Dragon', 'Feed a ring to the thing that eats logs. Something will be hatched, and offended.', 'Four inches of fury. It believes it is guarding the armchair. Nobody has told it otherwise.', '', dict(needs=F('dragon'))),
  ('dragon_ring', "Blew a ring of its own. It was better than The Wizard's.", 'dragon_puffed', {}),
], [ # ---------------- Creatures
 ('cat_petted', 'The Cat', 'By the warm place lies a small orange landlord. Pay in strokes.', 'Small, orange, and the owner of the building. The Wizard pays rent in strokes. Receipts are issued as hair.', 'cat_petted', dict(tally=('Strokes paid', 'cat_petted'))),
  ('cat_on_lap', 'Sat on The Wizard, who was unable to get up. It is a matter of law.', 'cat_on_lap', {}),
  ('cat_hunted', 'Brought down a full-grown smoke. Has asked for a plaque.', 'cat_hunted', {}),
  ('cat_moved', 'Was in three places today. No witnesses.', 'cat_moved', dict(times=3)),
 ('toad', 'The Toad', 'A wide philosopher sits by the wardrobe. It will not begin the conversation.', 'It was here before the stool. Asked where it came from, it blinked, one eye at a time. The Wizard wrote that down.', 'used:toad', {}),
 ('skull', 'The Skull', 'The one without a throat has opinions about breath. Ask for one.', 'Reviews smoke for a living, which is generous on both counts. It has seldom been impressed by anything with lungs.', 'used:skull', {}),
  ('grudging_eight', 'Gave The Wizard an eight. Said there was something in its eye. It has no eyes.', 'skull_impressed', {}),
 ('ravens_post', 'The Raven', 'Leave a little bread for somebody in a black coat. They always pay.', 'Delivers letters, already opened, with crumbs in them and one correction in the margin. The correction is always right.', 'letter', {}),
  ('shelf_full', 'All eight of its gifts are on the shelf now. It looks in sometimes, like a donor.', 'shelf_full', {}),
 ('egg', 'The Egg', 'Something on the hearthstone has not made up its mind. Knock.', 'The Wizard knocked, and it knocked back. Neither of them has mentioned it to the toad.', 'egg_answered', {}),
 ('first_fish', 'The Fish', "The water gives back everybody's laundry first. Be patient. Something in there has fins.", 'The Wizard looked at it, it looked at The Wizard, and neither had prepared anything. It lives in the globe now.', 'fish_kept', {}),
  ('impossible_fish', 'One of them has three sides, and is on all of them.', 'caught:impossible_fish', {}),
  ('globe_full', 'Every kind there is, and one that there is not. I cannot look at it for long.', 'globe_full', {}),
 ('saw_dragon', 'The Dragon', 'In fair weather, by day, keep an eye on the far side of the valley.', 'Crossed the valley without looking down. The Wizard waved. It is not certain what they would have done if it had waved back.', 'saw:dragon', {}),
 ('saw_witch', 'The Witch', 'At night, somebody has a longer way home than you.', 'Went by on a broom, with a lantern in front and a cat behind. The Wizard has a tower instead, which is slower.', 'saw:witch', {}),
 ('small_door', 'The Neighbor', 'Under the shelf there is a door for somebody small. What grows beside it is not always there.', 'Very small, very polite, and has been keeping a list. The Wizard has promised to stomp less.', 'small_door', {}),
  ('smaller_door', 'The Neighbor has a neighbor, and the same complaint about them. We did not ask how far this goes.', 'smaller_door', {}),
], [ # ---------------- Brews & Trips
 ('beer', 'Beer', 'It sleeps in oak and wakes up in your hand. See it through to the bottom.', 'Notes of bread, honey and Tuesday. The Wizard finished it in five gulps and pronounced it “a drink”.', 'beer_finished', dict(tally=('Tankards emptied', 'beer_finished'))),
  ('fifth_beer', 'By the fifth, everything was solved. The solution is on a coaster. We own no coasters.', 'beer_finished', dict(times=5)),
 ('tea', 'Tea', 'Four tins stand in the kitchen beside something that would like to sing.', 'Hot water with a purpose. The kettle sang, The Wizard listened to the end, and only then remembered the cup.', 'kettle_sang', {}),
  ('dusk_chamomile', 'Dusk Chamomile: the candles lowered themselves.', 'tea:dusk_chamomile', {}),
  ('hearthroot', 'Hearthroot: warm all over, like a brick with hobbies.', 'tea:hearthroot', {}),
  ('starflower', 'Starflower: small lights came along. Nobody asked.', 'tea:starflower', {}),
  ('thunderleaf', 'Thunderleaf: crossed the room in record time, for no reason.', 'tea:thunderleaf', {}),
  ('every_leaf', 'All four now. The kettle hums when The Wizard walks past.', 'every_leaf', {}),
 ('wisecaps', 'Wisecaps', 'They live under glass and think about you. Lift the bell and let them finish.', 'The floor remembered being a forest. The Wizard remembered being a guest, and wiped both feet.', 'trip:wisecaps', {}),
  ('odd_cap', 'One of them grew by somebody’s front door and was not like the rest. After a bite, the footstool was addressed as “Your Majesty”.', 'odd_cap', {}),
  ('great_tree', 'There was a tree in the middle of the room. It had been there the whole time. It was very nice about it.', 'great_tree', {}),
  ('eyes_closed', 'Shut both eyes to rest them. It was busier in there than out here.', 'eyes_closed', {}),
 ('star_tincture', 'Star Tincture', 'There is a night kept in glass. It does not mind being let out.', 'The roof resigned. The Wizard lay on the floor and thanked several stars by name. They were the wrong names.', 'trip:star_tincture', {}),
  ('star_whale', 'Something very large went over the tower, singing. It looked down. We looked up. Nobody was in a hurry.', 'star_whale', {}),
 ('prism_tabs', 'Prism Tabs', 'A tin that hums in a color. Its contents are flat. Nothing else will be.', 'The rug went out with the tide. The Wizard spent an hour apologizing to a corner for not noticing it sooner.', 'trip:prism_tabs', {}),
 ('toad_venom', 'Toad Venom', 'Earn the regard of the fat philosopher. Accept what is offered. Sit down before it is offered twice.', 'The room opened like an eye and I went through it. I was told everything. I wrote it down. The page says: soup.', 'trip:toad_venom', {}),
 ('bliss_bombs', 'Bliss Bombs', 'A glass of water, waiting for something with a shape to jump into it. You will not find it on the table.', 'It fizzed. The Wizard drank it, went very quiet, and then told a tankard how warm it was. The tankard was warm.', 'trip:bliss_bombs', {}),
  ('bliss_again', 'Had another, so that the first one would not be lonely.', 'bliss_again', {}),
  ('hugged', 'Hugged somebody, with both arms and all of the hat.', 'hugged', {}),
 ('sobered', 'The Bell', 'When it is all a bit much, ask the small brass one to say its only word.', 'One ring, and The Wizard was entirely present. It was described as “loud in here”. There was no sound.', 'sobered', dict(tally=('Times it was needed', 'sobered'))),
  ('needless_bell', 'Rung once while perfectly sober. The bell checked twice.', 'sobered_for_nothing', {}),
 ('orb', 'The Orb', 'Something round has been waiting for you to look at it properly.', 'The Wizard pondered the orb. The orb, for its part, had been pondering The Wizard for some time, and has notes.', 'vision:any', {}),
  ('cold_ponder', 'Asked with the fire out, it said more. We let it keep most of it.', 'vision:any', dict(needs=['fire_out'])),
], [ # ---------------- The Sky
 ('the_idle_king', 'The Idle King', 'Seven stars have been sitting down since before there were chairs.', 'He has ruled the winter sky for an age without once getting up. The Wizard calls him an influence.', 'constellation:the_idle_king', {}),
 ('the_ascending_toad', 'The Ascending Toad', 'Wide, low, and higher than it has any right to be.', 'I showed this page to the toad. It looked at it for a long time, and then asked who else knew.', 'constellation:the_ascending_toad', {}),
 ('the_long_pipe', 'The Long Pipe', 'A line of stars, slightly bent, with a warm one at the end.', 'The red star brightens every few minutes. I have decided not to think about who is on the other end.', 'constellation:the_long_pipe', {}),
 ('the_tipped_tankard', 'The Tipped Tankard', 'Someone up there has spilled something. That is what the milky part is.', 'It pours all night and is never empty. The Wizard wept a little and blamed the lens.', 'constellation:the_tipped_tankard', {}),
 ('the_unmoved_cat', 'The Unmoved Cat', 'The other stars go around it. It has not asked them to.', 'Every star turns except these. Sailors steer by it. It has never acknowledged them.', 'constellation:the_unmoved_cat', {}),
 ('own_constellation', "One of One's Own", 'Introduce five stars to each other, then step back and let them talk.', 'It resembles nothing. The Wizard named it at once. I have checked, and it was there all along.', 'constellation:own', {}),
 ('thrown_stars', 'Falling Stars', "One of the glass's sands is blue-white and in a hurry. Turn it over, then look north.", 'Several hundred stars left without notice. The Wizard made one wish, forgot which, and approved of the arrangement.', 'weather:meteor_shower', {}),
 ('saw_fireworks', 'Fireworks', 'On a clear night, wait until the village has something to celebrate.', 'There were fireworks over the village. The Wizard was not invited, and had the best seat.', 'saw:fireworks', {}),
 ('watcher', 'The Watcher', 'At night, look for whoever is looking. They are down there, being up late.', 'They have a tower, a telescope and nothing to do. The Wizard waved for some time. It was like a mirror, but shorter.', 'sight:watcher', {}),
], [ # ---------------- The Water
 ('hot_tub', 'The Hot Tub', 'Follow the balcony west until the roof gives up. Something round is steaming there.', 'The Wizard sat in hot water of their own free will and stayed there. They kept the hat on. So did the duck.', 'tub_soaked', {}),
  ('tub_splash', 'Entered from above. Some of the water has been reported in the valley.', 'tub_splash', {}),
  ('swimwear', 'There is a bathing suit. It has stripes, and opinions about the cold.', 'swimwear_on', {}),
 ('tub_dome', 'The Bubble', "On the rim of the tub stands a small ring that has never been anybody's size.", 'Rain falls on it, wind goes around it, and smoke has nowhere else to be. After some time neither did The Wizard.', 'dome_raised', {}),
  ('cloud_released', 'Let it all go at once. The village reports a warm front and moderate giggling.', 'cloud_released', {}),
 ('water_portal', 'A Hole with Water in It', 'The rod by the railing does not need a river. Swing back, let go, and stand clear of the air.', 'The Wizard cast a line at nothing, and the nothing opened. Behind it everything is water. This explains the boots.', 'portal_opened', {}),
 ('first_boot', 'The Left Boot', 'The hole in the air returns what was lost, beginning with the least needed.', 'The first thing ever caught from this tower. There is a proud tradition in fishing, and the boot is at the center of it.', 'caught:left_boot', {}),
 ('keepsake', 'Finders, Keepers', 'Not everything goes back through the hole. Some things look around and stay.', 'Something from the water has moved in and chosen its own place. We have not asked for rent. It has not asked for permission.', 'keepsake', {}),
  ('keepsakes_all', 'Seven of them now. The water has written. It is underlined twice.', 'keepsakes_all', {}),
 ('bottle_ship', 'The S.S. Unlikely', 'A ship is under way and will never arrive. It could use some breath.', 'The Wizard blew against the bottle, and it gathered speed. Its captain writes everything down. In there, that is most of the job.', 'ship_blown', {}),
  ('bottle_whale', 'Something came up beside it, breathed, and went back down.', 'bottle_whale', {}),
 ('in_bloom', 'The Plant', 'It drinks, it sulks, it listens to records. Be kind to it for a whole day and do not mention it.', 'It bloomed. The Wizard stood in front of it for some time and then apologized for things that they had not done yet.', 'plant_bloomed', {}),
], [ # ---------------- Curiosities
 ('jar_universe', 'Some Night, Bottled', 'A jar stands among the curiosities, above the table with the potions. Whatever is in it was not pickled.', 'One universe, lightly used. The Wizard tapped on the glass, and there was a star more than before.', 'star_made', {}),
  ('sky_tapped', "Tapped on a very small sky. Something then tapped on ours.", 'sky_tapped', {}),
 ('little_land', 'The Little Land', 'Seven people live under glass. Keep looking in on them, and they will draw conclusions.', 'They have put up a statue of somebody very large, with a pointed hat. The Wizard tries to look in more thoughtfully now.', 'land_statue', {}),
 ('mandrake', 'The Mandrake', 'One of the labels on the shelf is a clear instruction. You know what to do.', 'The jar said not to wake it. The Wizard only tapped. It has gone back to sleep, and holds a grudge there.', 'mandrake_woken', {}),
 ('storm_fed', 'Bottled Lightning', 'There is a flask that runs dry in good weather. Give it bad weather.', 'The storm went on until the flask was full. That is more lightning than anybody should own who sits that close to a keg.', 'storm_fed', {}),
 ('train_called', 'The Local Service', 'Beside the smallest door in the tower there is a signal. It still works.', 'It carries buttons. The Wizard has asked where they come from, and the driver has asked where they go.', 'train_called', {}),
  ('train_ridden', 'Rode it all the way around. Saw everything we ever lost behind the furniture.', 'train_ridden', {}),
 ('dressed', 'The Wardrobe', 'There are clothes standing in a cupboard with nobody inside. Do them a favor.', 'The Wizard put on something else. The tower took a moment to recognize them, and then pretended that it had known all along.', 'dressed', {}),
  ('wardrobe_full', 'Has worn all four robes. Went back to the one that was nearest.', 'every_robe', {}),
 ('the_other_wizard', 'The Other Wizard', 'By the curtain stands somebody who copies everything. Say something. Wait.', 'They have the same voice as The Wizard. Only one of the two listens to it.', 'used:mirror', {}),
  ('mirror_insult', 'Was rude. I have looked for a flaw in the argument, and will keep looking.', 'mirror_insult', {}),
 ('polite_door', 'The Polite Door', 'The arch lets everything in and never asks. The glowing stone beside it knows some manners.', 'The Wizard hung a bubble in the doorway. The wind knocked, was not admitted, and wrote its name on the outside.', 'ward_raised', {}),
 ('polite_glass', 'The Hourglass', 'Ask the sand for exactly what you already have.', 'The Wizard demanded the present moment, and received it. The hourglass calls this its easiest shift.', 'hourglass_agreed', dict(tally=('Time spent sitting', 'seated'))),
  ('foretold', 'The book on the lectern knew about it beforehand. It has been unbearable ever since.', 'foretold', {}),
  ('dawn_chair', 'The sun came up and found The Wizard already seated. It assumed an early riser.', 'time:morning', dict(needs=['seated'])),
], [ # ---------------- Music
 ('lullaby', 'Lullaby for a Fireplace', 'Five steps down the stairs, and then the fire yawns.', 'The flames lay down like dogs. The Wizard then forgot the ending, so they are still waiting for it.', 'melody:lullaby', dict(tally=('Fires snuffed without it', 'fire_out'))),
 ('ravens_complaint', "The Raven's Complaint", 'The same note three times, and then a higher one, as if to say: well?', 'The raven has asked me to record that it does not sound like that. It then repeated it three times.', 'melody:ravens_complaint', {}),
 ('toads_waltz', "The Toad's Waltz", 'One is heavy. Two and three are lighter. Everything about it is round.', 'The toad did not dance. The toad has never danced. The toad would like to know who taught you that.', 'melody:toads_waltz', {}),
 ('unfinished_nap', 'Song of the Unfinished Nap', 'Climb gently to the top of the lute, then think better of it.', 'Very peaceful. It stops where the composer did, with a small thud. The Wizard plays the thud well.', 'melody:unfinished_nap', {}),
  ('recital', 'Played all four in one sitting. There was applause from inside the wall.', 'recital', {}),
 ('crystals', 'The Crystals', 'Eight things on a shelf know the same notes as the lute. Touch one.', 'The Wizard rang one, and it rang on for as long as it liked. They seem a little larger than yesterday.', 'crystal_rung', {}),
 ('records', 'The Record Player', 'A horn stands in the corner, waiting for somebody to put something on.', 'It plays what it is given and passes no remarks. I have been asked to learn from this.', 'record', dict(tally=('Records played', 'record'))),
  ('jam', 'The Wizard joined in halfway and left before the end. This is called jazz.', 'jam', {}),
  ('tree_dream', "Played the tower its dream. A leaf came in and lay down. We said nothing.", '', dict(needs=['record:the_tower_dreams_of_being_a_tree', 'weather:autumn_wind'])),
 ('moving_pictures', 'The Restless Bedsheet', 'A lamp hangs from a beam that would rather be a window. Pull the cord.', 'Small people in a bright rectangle did things all evening. The Wizard did none of them, and felt very well informed.', 'picture', {}),
 ('danced', 'Dancing', 'The floor has been walked on for years. It wonders whether that is all.', 'Nobody had asked. The candles kept time, the rug kept quiet, and the robe arrived everywhere half a beat late.', 'danced', {}),
  ('every_dance', 'Has danced every dance there is. The knees have asked for a meeting.', 'every_dance', {}),
 ('squeakeasy', 'The Squeakeasy', 'The smallest householder in the tower complains about the noise from above. There is nothing above. Go and agree with them.', 'The Wizard came home at an unreasonable hour with a button in one ear, and said that nobody had been there. I have not asked who nobody was.', 'club_entered', {}),
  ('bouncer_passed', 'The large one at the door let The Wizard in. It lets everybody in. This is a secret.', 'bouncer_passed', {}),
  ('club_danced', 'Danced on a floor made of missing buttons. Recognized several.', 'club_danced', {}),
  ('club_song', 'Chose the music, for once. The mice were very good about it.', 'club_song', {}),
  ('size_kept', 'The mushrooms wore off. The Wizard did not, out of politeness to the ceiling.', 'size_kept', {}),
]]
for f in glob.glob('*.tres'): os.remove(f)
q = lambda s: json.dumps(s, ensure_ascii=False); pictures = notes = 0
for chapter, rows in enumerate(BOOK):
    order = 0; of = ''
    for r in rows:
        note = len(r) == 4; id, trigger, more = r[0], r[-2], r[-1]; pictures += not note; notes += note
        if not note: of = id
        L = [f'id = &"{id}"', f'chapter = {chapter}', f'order = {order}']; order += 1
        L += [f'note_of = &"{of}"', f'text = {q(r[1])}'] if note else [f'title = {q(r[1])}', f'riddle = {q(r[2])}', f'text = {q(r[3])}']
        if 'tally' in more: L += [f'tally = {q(more["tally"][0])}', f'tally_of = &"{more["tally"][1]}"']
        if trigger: L.append(f'trigger = &"{trigger}"')
        if 'times' in more: L.append(f'times = {more["times"]}')
        if 'needs' in more: L.append('needs = Array[StringName]([%s])' % ', '.join(f'&"{n}"' for n in more['needs']))
        open(id+'.tres', 'w', encoding='utf8', newline='\n').write('[gd_resource type="Resource" script_class="CodexEntry" format=3]\n\n[ext_resource type="Script" path="res://codex/codex_entry.gd" id="1_entry"]\n\n[resource]\nscript = ExtResource("1_entry")\n'+'\n'.join(L)+'\n')
print(pictures, 'pictures,', notes, 'notes')

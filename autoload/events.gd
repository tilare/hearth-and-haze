extends Node
## Central event bus. Systems emit here so the codex, characters and room can react
## without knowing about each other.

@warning_ignore_start("unused_signal")

## The player used an interactable.
signal interacted(id: StringName)
## Something worth counting, for the Grimoire. Send any name; see codex.gd.
signal happened(moment: StringName)
## The player is looking at a different interactable. Null when looking at nothing.
signal focus_changed(interactable: Interactable)
## The key is held down for something that wants it held: how far along that is, from 0 (let go) to 1.
signal hold_changed(share: float)
## A short line of text should appear on screen.
signal remarked(text: String)

## The fire was lit or went out.
signal fire_changed(lit: bool)
## Something wants the wand waved at it; the spells are named in wand.gd. `landed` is
## called when the spell gets there.
signal spell_requested(spell: StringName, target: Node3D, landed: Callable)
## The wand is in the player's hand, so nothing else is.
signal casting_changed(casting: bool)
## Something wants the player to sit in it.
signal seat_requested(seat: Seat)
## The player settled into a seat, or got up (null).
signal seated_changed(seat: Seat)
signal record_started(record: RecordData)
signal record_stopped
## A video began to play on the sheet of the magic lantern.
signal picture_started
## Debug only: finish slow changes, such as frost creeping over the window.
signal slow_changes_skipped

## A held item's home wants the player to take that item.
signal item_requested(home: ItemHome)
## Whatever is in the player's hands should float back to its place.
signal put_away_requested
## Controls to show briefly, e.g. when picking something up.
signal hinted(text: String)
## Beer or smoke took effect. Amount is a fraction of the remaining headroom.
signal buzz_added(kind: StringName, amount: float)
## Clear every effect at once.
signal sober_requested
## One kind of buzz is completely gone.
signal buzz_worn_off(kind: StringName)
## A sip from the teacup; `share` is the part of a full cup.
signal tea_sipped(tea: TeaData, share: float)
signal beer_finished
signal joint_finished

## The pipe was packed from one of the jars.
signal pipe_packed(weed: PipeweedData)
## A plain cloud of smoke, without a shape.
signal puffed
signal smoke_exhaled(shape: SmokeShape, charge: float)
## The player picked another shape on the mouse wheel.
signal smoke_shape_selected(data: SmokeShapeData, index: int, count: int)
signal smoke_shape_unlocked(data: SmokeShapeData)
## One shape flew through the ring `hoop`.
signal smoke_threaded(shape: SmokeShape, hoop: SmokeShape)
signal smoke_touched_fire(shape: SmokeShape)
## Something wants the player to lean in close, or to step back again.
signal lean_requested(lean: LeanIn)
signal lean_ended
## The player leaned in, or stepped back (null).
signal lean_changed(lean: LeanIn)
## Text to show while leaning in. Accepts BBCode.
signal lean_described(text: String)
## The rows to choose from while leaning in, and the one that is chosen. See LeanIn.has_rows.
signal lean_listed(rows: Array[LeanRow], chosen: int)

## A trip was swallowed, reached its peak, or is completely over.
signal trip_started(trip: TripData)
signal trip_peaked(trip: TripData)
signal trip_ended(trip: TripData)
## The wizard has left the room without moving, or is back in it.
signal adrift_changed(adrift: bool)
## The toad handed over the venom, from this place.
signal venom_given(from: Vector3)
## The player took what the raven brought. A letter goes to the hand, a trinket to the shelf.
signal letter_taken(letter: LetterData, from: Vector3)
signal trinket_taken(trinket: TrinketData, from: Vector3)
## The player's foot came down here.
signal stepped(place: Vector3)
## The player walked into something solid, at this velocity. See Bump.
signal bumped(body: Node3D, place: Vector3, velocity: Vector3)
## The player came down from a jump or a drop, at this speed.
signal landed(place: Vector3, speed: float)

## A string of the lute was plucked, counted from 0.
signal note_played(string: int, from: Vector3)
## The room recognized a melody. Props that care react by its id.
signal melody_played(melody: MelodyData)

## The player put something else on: slot to id of a WizardClothing, as it is saved.
signal clothes_changed(worn: Dictionary)
## Into the bathing suit, or back into whatever was worn before.
signal swimwear_asked
## The pause menu is open while the room carries on, because others are there.
signal menu_opened(open: bool)

signal codex_entry_found(entry: CodexEntry)
## The player opened or closed the Grimoire.
signal reading_changed(reading: bool)
## Something in the hand fills the view, so whatever is behind it cannot be used.
signal view_covered_changed(covered: bool)

signal time_changed(phase: TimePhase)
signal weather_changed(weather: WeatherData)
## Sent every frame of a lightning flash, ending with strength 0.
signal lightning_flashed(direction: Vector3, strength: float)
## Lightning struck the roof of the tower.
signal tower_struck
## Sent every frame of a large meteor: where its head and the end of its tail are, ending with strength 0.
signal meteor_passed(head: Vector3, tail: Vector3, strength: float)

## The tiny dragon blows a ring of its own.
signal dragon_puffed(dragon: SmokeShape)

## The fishing line went out over the railing, and something took it.
signal line_cast
signal line_bitten
## A fish or a keepsake was taken off the hook, here. Whatever takes it in listens.
signal catch_landed(data: CatchData, from: Vector3)

## Somebody crossing the valley is at their closest: &"dragon" or &"witch".
signal passer_near(kind: StringName)

## The player went into the club of the mice, or came out of it.
signal club_changed(inside: bool)

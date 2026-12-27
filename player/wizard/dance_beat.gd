class_name DanceBeat
## To what everybody dances: the record that is playing, if it has a steady beat, or else a beat
## of its own, which is the same for all wizards in one tower.

## Beats per minute without music.
const USUAL: float = 104.0
## Quick dances take two steps to every beat of a slow record.
const SLOW: float = 95.0

## Set by the record player.
static var deck: RecordPlayer


## How many beats have passed, and how many there are in a second.
static func now(quick: bool) -> Vector2:
	var pace: float = USUAL
	var seconds: float = Party.shared_seconds()
	if is_instance_valid(deck) and deck.is_heard() and deck.current.bpm > 0.0:
		pace = deck.current.bpm
		seconds = deck.heard_seconds()
		if quick and pace < SLOW:
			pace *= 2.0
	return Vector2(seconds * pace / 60.0, pace / 60.0)

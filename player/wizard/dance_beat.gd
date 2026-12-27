class_name DanceBeat
## To what everybody dances: one steady beat, the same for all wizards in one tower. Records have
## nothing to do with it, by request of the user.

## Beats per minute.
const PACE: float = 104.0


## How many beats have passed, and how many there are in a second.
static func now() -> Vector2:
	return Vector2(Party.shared_seconds(), 1.0) * PACE / 60.0

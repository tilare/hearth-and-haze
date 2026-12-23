class_name Waltz
## The timing of the Toad's Waltz, shared by everyone who dances to it.
## `along` runs from 0 to 1 over the whole dance.

const SECONDS: float = 24.0
const BEATS: float = 48.0


static func beats(along: float) -> float:
	return along * BEATS


## A rise and fall on every bar of three: down on one, up on two and three.
static func lift(along: float) -> float:
	return sin(fposmod(beats(along) / 3.0, 1.0) * PI)

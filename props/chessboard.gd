class_name Chessboard
extends Node3D
## Alone, a game somebody left standing: Anderssen against Kieseritzky, London 1851, after the
## last move. In company, a real one: as soon as two wizards sit on the two cushions, the pieces
## float to where they begin. Whoever gets up only interrupts it. It lasts as long as the
## company does, is never saved, and the old game returns once the host is alone.
##
## The rules are in ChessGame. The host starts and allows, everybody plays every move.

const LINES: Array[String] = [
	"White has given away nearly everything and won. You feel this is a lesson, and decline it.",
	"Black is a queen, two rooks and a bishop ahead, and has lost. It happens.",
	"The bishops wear better hats than you do.",
	"You study the board for a long time. The board does not study you back, which seems rude.",
]
const WHITE_LINES: Array[String] = [
	"You sit down with White. You have already won, which takes the pressure off.",
	"White, again. You try to look like somebody who meant to lose the queen.",
]
const BLACK_LINES: Array[String] = [
	"You sit down with Black. It is over, but the cushion is good.",
	"Black, again. You are ahead by a queen, two rooks and a bishop. It does not help.",
]
const WAITING_LINE: String = "You sit down with %s. The other cushion waits for an opponent."
const RETURN_LINE: String = "You sit down with %s again. The match waits for the other cushion."
const BEGIN_LINE: String = "The pieces go home, to begin. White moves first."
const GO_ON_LINE: String = "The match goes on. %s to move."

const PLAY_HINT: String = "[Mouse]  Choose a square        [{use_item}]  Lift, set down        Hold  [{use_item}]  on your king: give up        [{put_away}]  Sit back"
const WATCH_HINT: String = "[{put_away}]  Step back"
## The second key in the first hint after the mouse.
const RINGED_KEY: int = 2

## A cushion under somebody: lower and a little wider.
const PRESSED: Vector3 = Vector3(1.05, 0.66, 1.05)

const SQUARE: float = 0.046
## Where taken pieces stand, from the middle of the board: White's to the right as White sees it.
const TRAY: Vector3 = Vector3(0.290, -0.0415, 0.0)
const TRAY_ROW: float = 0.046

const EYE_HEIGHT: float = 0.76
const EYE_AWAY: float = 0.36
const EYE_PITCH: float = -0.98
## Meters over the board per pixel of the mouse.
const POINTING: float = 0.00045
const LIFTED: float = 0.030
const FOLLOWING: float = 16.0

const MOVE_SECONDS: float = 0.65
const BEGIN_SECONDS: float = 0.9
const BEGIN_STAGGER: float = 0.045
const FALL_SECONDS: float = 0.5
## After both sat down.
const BEGIN_AFTER: float = 1.2
## If the host says nothing to a move, it did not happen.
const ANSWER_SECONDS: float = 3.0
const GIVE_UP_SECONDS: float = 1.8

const MARK_SPEED: float = 7.0
const TEAL: Color = Color(0.22, 0.80, 0.70)
const AMBER: Color = Color(1.0, 0.60, 0.18)
const ALARM: Color = Color(1.0, 0.36, 0.12)
const POINTER: Color = Color(0.85, 1.0, 0.93)

const KIND_NAMES: Dictionary[String, ChessGame.Kind] = {
	"Pawn": ChessGame.Kind.PAWN, "Knight": ChessGame.Kind.KNIGHT, "Bishop": ChessGame.Kind.BISHOP,
	"Rook": ChessGame.Kind.ROOK, "Queen": ChessGame.Kind.QUEEN, "King": ChessGame.Kind.KING,
}
const ENDINGS: Dictionary[StringName, String] = {
	&"mate": "Checkmate. %s wins.",
	&"given_up": "The king lies down. %s wins.",
	&"stalemate": "Stalemate: nothing may move, and nobody has won.",
	&"material": "A draw. Nobody has enough left to win with.",
	&"repeated": "A draw. This has all been here three times now.",
	&"fifty": "A draw. Fifty moves, and nothing came of them.",
}

## The match, or null while the old game stands.
var game: ChessGame

var _next: int = 0
var _squash: Dictionary[Node3D, Tween] = {}
var _were_both: bool = false

## Pieces by the square they stand on.
var _standing: Dictionary[int, MeshInstance3D] = {}
var _taken_count: Dictionary[bool, int] = {true: 0, false: 0}
var _flights: Dictionary[Node3D, Tween] = {}
## How everything stands in the old game.
var _rest_places: Dictionary[MeshInstance3D, Transform3D] = {}
var _rest_squares: Dictionary[MeshInstance3D, String] = {}
var _rest_meshes: Dictionary[MeshInstance3D, Mesh] = {}

## Where the player points, on the board in meters.
var _pointer: Vector2 = Vector2.ZERO
var _lifted: int = ChessGame.NOWHERE
var _targets: PackedInt32Array = PackedInt32Array()
## Where a pawn is about to become something else, and what.
var _promoting: int = ChessGame.NOWHERE
var _choice: int = 0
## Moves played when the last one was sent off, or -1.
var _sent_at: int = -1
## How long the player has been holding down their own king, or below 0.
var _holding: float = -1.0

var _marks: PackedColorArray = PackedColorArray()
var _goals: PackedColorArray = PackedColorArray()

@onready var _white: Seat = %WhiteSeat
@onready var _black: Seat = %BlackSeat
@onready var _interactable: Interactable = $Interactable
@onready var _lean: LeanIn = %LeanIn
@onready var _pieces: Node3D = %Pieces
@onready var _light: MeshInstance3D = %Light
@onready var _sound: AudioStreamPlayer3D = %Sound
@onready var _bump: Bump = $Bump


func _ready() -> void:
	for node: Node in _pieces.get_children():
		var piece: MeshInstance3D = node as MeshInstance3D
		_rest_places[piece] = piece.transform
		_rest_squares[piece] = piece.get_meta(&"square")
		_rest_meshes[piece] = piece.mesh
	_marks.resize(ChessGame.SQUARES)
	_goals.resize(ChessGame.SQUARES)
	_white.occupied_changed.connect(_on_occupied_changed.bind(_white, $Visual/CushionA))
	_black.occupied_changed.connect(_on_occupied_changed.bind(_black, $Visual/CushionB))
	_lean.refusal = _refuse
	_lean.entered.connect(_on_leaned_in)
	_lean.left.connect(_on_leaned_out)
	_lean.looked.connect(_point)
	_lean.confirmed.connect(_confirm)
	_lean.wheel_turned.connect(_choose)
	_lean.side_pressed.connect(_choose)
	Party.room.share(self, {&"begin": [], &"move": [TYPE_INT, TYPE_INT], &"give_up": [TYPE_BOOL]}, [&"begin"])
	Party.changed.connect(_on_party_changed)


func _process(delta: float) -> void:
	_update_hold(delta)
	_follow_pointer(delta)
	_update_marks(delta)


## Whether a match has begun and is not over.
func is_on() -> bool:
	return game != null and game.is_open()


func both_seated() -> bool:
	return _white.is_busy() and _black.is_busy()


# Shared with everybody, see SharedRoom

func may(action: StringName, args: Array, who: int) -> bool:
	match action:
		&"begin":
			return Party.in_company() and both_seated() and not is_on()
		&"move":
			return is_on() and both_seated() and args[0] == game.moves.size() \
					and Party.room.holder_of(_seat_of(game.white_moves)) == who and game.is_legal(args[1])
		&"give_up":
			return is_on() and Party.room.holder_of(_seat_of(args[0])) == who
	return false


func perform(action: StringName, args: Array, mine: bool) -> void:
	match action:
		&"begin":
			_begin(mine)
		&"move":
			if is_on() and args[0] == game.moves.size() and game.is_legal(args[1]):
				_play_move(args[1], mine)
		&"give_up":
			if is_on():
				game.give_up(args[0])
				_lay_down(game.king_of(args[0]))
				_after_change(mine)


## For whoever comes in the middle of it.
func shared_state() -> Dictionary:
	if not game:
		return {}
	var given_up: int = 0
	if game.reason == &"given_up":
		given_up = 2 if game.result == ChessGame.Result.WHITE_WINS else 1
	return {"moves": game.moves, "given_up": given_up}


func take_state(state: Dictionary) -> void:
	var moves: Variant = state.get("moves")
	if not moves is PackedInt32Array:
		return
	game = ChessGame.new()
	_set_up(false)
	for move: int in moves as PackedInt32Array:
		if not game.is_legal(move):
			break
		_carry_out(move, false)
		game.play(move)
	var given_up: int = state.get("given_up", 0)
	if given_up:
		game.give_up(given_up == 1)
		_lay_down(game.king_of(given_up == 1))
	Codex.set_state(&"chess", is_on())
	_refresh()


# The match

func _begin(mine: bool) -> void:
	game = ChessGame.new()
	_put_down()
	_set_up(true)
	Codex.set_state(&"chess", true)
	if _my_seat():
		Events.remarked.emit(BEGIN_LINE)
	if mine:
		Events.happened.emit(&"chess_begun")
	_refresh()


func _play_move(move: int, mine: bool) -> void:
	_forget_lift()
	var taken: int = game.taken_by(move)
	var took_queen: bool = taken != ChessGame.NOWHERE and absi(game.board[taken]) == ChessGame.Kind.QUEEN
	_carry_out(move, true)
	game.play(move)
	_after_change(mine)
	if mine and game.is_open():
		if took_queen:
			Events.happened.emit(&"chess_queen_taken")
		elif ChessGame.promoted_of(move) != ChessGame.Kind.NONE:
			Events.happened.emit(&"chess_promoted")
		elif game.is_in_check():
			Events.happened.emit(&"chess_check")


func _after_change(mine: bool) -> void:
	if not game.is_open():
		_forget_lift()
		Codex.set_state(&"chess", false)
		if _my_seat() and not _lean.active:
			Events.remarked.emit(_ending())
		if mine:
			Events.happened.emit(&"chess_draw" if game.result == ChessGame.Result.DRAW else StringName("chess_" + game.reason))
	_refresh()


## The company is gone, and with it the match.
func _on_party_changed() -> void:
	if game and not Party.in_company():
		game = null
		_forget_lift()
		if _lean.active:
			_lean.leave()
		Codex.set_state(&"chess", false)
		for piece: MeshInstance3D in _rest_places:
			var rest: Transform3D = _rest_places[piece]
			piece.mesh = _rest_meshes[piece]
			piece.set_meta(&"square", _rest_squares[piece])
			_bump.rest_at(piece, rest.basis.get_euler())
			_fly(piece, rest.origin, 0.0, BEGIN_SECONDS, 0.10)
		_standing.clear()
		_refresh()


func _on_occupied_changed(occupied: bool, seat: Seat, cushion: Node3D) -> void:
	# From one cushion the other is out of reach without getting up first.
	if not Party.shown.is_echo:
		(_black if seat == _white else _white).interactable.enabled = not occupied
	_press(cushion, occupied)
	var both: bool = both_seated()
	if occupied and not Party.shown.is_echo:
		Events.remarked.emit(_sitting_line(seat, both))
	elif both and is_on() and _my_seat():
		Events.remarked.emit(GO_ON_LINE % _side(game.white_moves))
	if both and not _were_both and not is_on() and not Party.is_visiting():
		get_tree().create_timer(BEGIN_AFTER).timeout.connect(_begin_if_ready)
	_were_both = both
	if not both:
		_put_down()
	_refresh()


func _begin_if_ready() -> void:
	if Party.in_company() and both_seated() and not is_on():
		Party.room.ask(self, &"begin")


func _sitting_line(seat: Seat, both: bool) -> String:
	if is_on():
		return GO_ON_LINE % _side(game.white_moves) if both else RETURN_LINE % _side(seat == _white)
	if Party.in_company():
		return "You sit down with %s." % _side(seat == _white) if both else WAITING_LINE % _side(seat == _white)
	return (WHITE_LINES if seat == _white else BLACK_LINES).pick_random()


func _press(cushion: Node3D, pressed: bool) -> void:
	if _squash.has(cushion):
		_squash[cushion].kill()
	var tween: Tween = create_tween()
	_squash[cushion] = tween
	if pressed:
		tween.tween_interval(0.7)
		tween.tween_property(cushion, "scale", PRESSED, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	else:
		# It takes its time to forget who sat on it.
		tween.tween_property(cushion, "scale", Vector3.ONE, 1.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)


func _seat_of(white: bool) -> Seat:
	return _white if white else _black


## The cushion the player sits on, or null.
func _my_seat() -> Seat:
	return _white if _white.occupied else _black if _black.occupied else null


func _is_my_turn() -> bool:
	return is_on() and both_seated() and _seat_of(game.white_moves).occupied


func _side(white: bool) -> String:
	return "White" if white else "Black"


# The pieces

func _set_up(slowly: bool) -> void:
	_standing.clear()
	_taken_count = {true: 0, false: 0}
	var order: int = 0
	for piece: MeshInstance3D in _rest_places:
		piece.mesh = _rest_meshes[piece]
		_bump.rest_at(piece, _rest_places[piece].basis.get_euler())
		_stand(piece, _home_of(piece), order * BEGIN_STAGGER if slowly else -1.0, BEGIN_SECONDS)
		order += 1


## Where a piece begins, by its name: "WhiteRook2" on h1.
func _home_of(piece: MeshInstance3D) -> int:
	var title: String = piece.name
	var number: int = title.right(1).to_int()
	var kind: ChessGame.Kind = _kind_of(piece)
	var file: int = number - 1
	if kind != ChessGame.Kind.PAWN:
		file = ChessGame.BACK_RANK.find(kind) if number == 1 else ChessGame.BACK_RANK.rfind(kind)
	var rank: int = 1 if kind == ChessGame.Kind.PAWN else 0
	return file + ChessGame.SIDE * (rank if _is_white(piece) else 7 - rank)


func _is_white(piece: MeshInstance3D) -> bool:
	return piece.name.begins_with("White")


func _kind_of(piece: MeshInstance3D) -> ChessGame.Kind:
	return KIND_NAMES[str(piece.name).substr(5).rstrip("0123456789")]


func _mesh_for(kind: ChessGame.Kind, white: bool) -> Mesh:
	for piece: MeshInstance3D in _rest_meshes:
		if _is_white(piece) == white and _kind_of(piece) == kind:
			return _rest_meshes[piece]
	return null


## Moves whatever a move moves. Before the game knows of it.
func _carry_out(move: int, slowly: bool) -> void:
	var from: int = ChessGame.from_of(move)
	var to: int = ChessGame.to_of(move)
	var delay: float = 0.0 if slowly else -1.0
	var taken: int = game.taken_by(move)
	if taken != ChessGame.NOWHERE:
		_put_in_tray(_standing[taken], slowly)
		_standing.erase(taken)
	var rook: int = game.rook_with(move)
	if rook != ChessGame.NOWHERE:
		var tower: MeshInstance3D = _standing[ChessGame.from_of(rook)]
		_standing.erase(ChessGame.from_of(rook))
		_stand(tower, ChessGame.to_of(rook), 0.35 if slowly else -1.0, MOVE_SECONDS)
	var piece: MeshInstance3D = _standing[from]
	_standing.erase(from)
	if ChessGame.promoted_of(move) != ChessGame.Kind.NONE:
		piece.mesh = _mesh_for(ChessGame.promoted_of(move) as ChessGame.Kind, _is_white(piece))
	_stand(piece, to, delay, MOVE_SECONDS)


func _put_in_tray(piece: MeshInstance3D, slowly: bool) -> void:
	var white: bool = _is_white(piece)
	var count: int = _taken_count[white]
	_taken_count[white] += 1
	piece.set_meta(&"square", "")
	var side: float = 1.0 if white else -1.0
	var there: Vector3 = Vector3(side * (TRAY.x + count / 8 * TRAY_ROW), TRAY.y, (count % 8 - 3.5) * SQUARE)
	_fly(piece, there, 0.0 if slowly else -1.0, MOVE_SECONDS * 1.3, 0.07, preload("res://assets/audio/effects/chess_taken.wav"))


func _stand(piece: MeshInstance3D, square: int, delay: float, seconds: float) -> void:
	_standing[square] = piece
	piece.set_meta(&"square", ChessGame.name_of(square))
	_fly(piece, place_of(square), delay, seconds, 0.035 if seconds < BEGIN_SECONDS else 0.10)


## The middle of a square, among the pieces.
static func place_of(square: int) -> Vector3:
	return Vector3((square % ChessGame.SIDE - 3.5) * SQUARE, 0.0, (3.5 - square / ChessGame.SIDE) * SQUARE)


## Lifts a piece over the others and sets it down there. A delay below 0 means at once.
func _fly(piece: Node3D, there: Vector3, delay: float, seconds: float, height: float, landing: AudioStream = preload("res://assets/audio/effects/chess_place.wav")) -> void:
	if _flights.has(piece):
		_flights[piece].kill()
		_flights.erase(piece)
	if delay < 0.0:
		piece.position = there
		return
	var from: Vector3 = piece.position
	if from.is_equal_approx(there):
		return
	var tween: Tween = create_tween()
	_flights[piece] = tween
	tween.tween_interval(delay)
	tween.tween_method(func(share: float) -> void:
		var along: float = smoothstep(0.0, 1.0, share)
		piece.position = from.lerp(there, along) + Vector3.UP * height * sin(PI * along), 0.0, 1.0, seconds)
	tween.tween_callback(func() -> void:
		piece.position = there
		_make_sound(landing))


func _make_sound(stream: AudioStream) -> void:
	if _sound.stream != stream:
		_sound.stream = stream
	_sound.pitch_scale = randf_range(0.94, 1.06)
	_sound.play()


## A king that gives up lies down to where there is room.
func _lay_down(square: int) -> void:
	var king: MeshInstance3D = _standing[square]
	var best: Vector2i = Vector2i(0, -1 if _is_white(king) else 1)
	for way: Vector2i in [best, -best, Vector2i(1, 0), Vector2i(-1, 0)]:
		var beside: Vector2i = Vector2i(square % ChessGame.SIDE, square / ChessGame.SIDE) + way
		if not Rect2i(0, 0, ChessGame.SIDE, ChessGame.SIDE).has_point(beside) or not _standing.has(beside.x + beside.y * ChessGame.SIDE):
			best = way
			break
	var toward: Vector3 = Vector3(best.x, 0.0, -best.y)
	var upright: Quaternion = Quaternion.from_euler(_rest_places[king].basis.get_euler())
	var flat: Quaternion = Quaternion(Vector3.UP.cross(toward).normalized(), deg_to_rad(95.0)) * upright
	_put_down()
	if _flights.has(king):
		_flights[king].kill()
	var there: Vector3 = place_of(square) + Vector3.UP * 0.0165 - toward * 0.012
	var from: Vector3 = place_of(square)
	var tween: Tween = create_tween()
	_flights[king] = tween
	tween.tween_method(func(share: float) -> void:
		king.position = from.lerp(there, share)
		king.quaternion = upright.slerp(flat, share), 0.0, 1.0, FALL_SECONDS).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	tween.tween_callback(func() -> void:
		_bump.rest_at(king, king.rotation)
		_make_sound(preload("res://assets/audio/effects/chess_king_falls.wav")))


# Leaning over it

func _refuse() -> String:
	if not game:
		_next = (_next + 1) % LINES.size()
		return LINES[_next - 1]
	var turn: float
	if _my_seat():
		turn = 0.0 if _white.occupied else PI
	else:
		# Between the two who play, on whichever side one stands.
		turn = PI / 2.0 if to_local(Party.own_player().global_position).x > 0.0 else -PI / 2.0
	var around: Basis = Basis(Vector3.UP, turn)
	_lean.transform = Transform3D(around * Basis(Vector3.RIGHT, EYE_PITCH), around * Vector3(0.0, EYE_HEIGHT, EYE_AWAY))
	_lean.hint = PLAY_HINT if _my_seat() else WATCH_HINT
	_lean.ringed = RINGED_KEY if _my_seat() else -1
	return ""


func _on_leaned_in() -> void:
	_pointer = _flat(_lean.transform.basis.z) * SQUARE * 2.5
	_refresh()


func _on_leaned_out() -> void:
	_put_down()
	_refresh()


func _point(motion: Vector2) -> void:
	if not _my_seat() or _promoting != ChessGame.NOWHERE:
		return
	var before: int = _pointed()
	var moved: Vector2 = motion * POINTING * Settings.mouse_sensitivity
	var limit: Vector2 = Vector2.ONE * SQUARE * 3.99
	_pointer = (_pointer + _flat(_lean.transform.basis.x) * moved.x + _flat(_lean.transform.basis.z) * moved.y).clamp(-limit, limit)
	if _pointed() != before:
		_refresh_marks()


func _flat(way: Vector3) -> Vector2:
	return Vector2(way.x, way.z).normalized()


## The square under the pointer.
func _pointed() -> int:
	return floori(_pointer.x / SQUARE + 4.0) + ChessGame.SIDE * floori(4.0 - _pointer.y / SQUARE)


func _confirm() -> void:
	if not is_on() or not _my_seat() or _sent_at >= 0:
		return
	var square: int = _pointed()
	var holds: bool = square == game.king_of(_white.occupied) and _promoting == ChessGame.NOWHERE
	if _is_my_turn():
		_use(square)
	if holds:
		_holding = 0.0
	_refresh()


## A click of whoever has the move.
func _use(square: int) -> void:
	if _promoting != ChessGame.NOWHERE:
		_send(ChessGame.move_of(_lifted, _promoting, ChessGame.PROMOTIONS[_choice]))
	elif _lifted != ChessGame.NOWHERE and square in _targets:
		if game.promotes(_lifted, square):
			_promoting = square
			_choice = 0
			_show_choice()
		else:
			_send(ChessGame.move_of(_lifted, square))
	elif square != _lifted and game.is_of(square, game.white_moves):
		_put_down()
		_lift(square)
	else:
		_put_down()


## What a pawn becomes.
func _choose(step: int) -> void:
	if _promoting != ChessGame.NOWHERE:
		_choice = wrapi(_choice + step, 0, ChessGame.PROMOTIONS.size())
		_show_choice()
		_refresh()


func _show_choice() -> void:
	_standing[_lifted].mesh = _mesh_for(ChessGame.PROMOTIONS[_choice], game.white_moves)


func _lift(square: int) -> void:
	_targets = game.targets_of(square)
	_lifted = square
	var piece: MeshInstance3D = _standing[square]
	if _flights.has(piece):
		_flights[piece].kill()
		_flights.erase(piece)


func _send(move: int) -> void:
	_sent_at = game.moves.size()
	var number: int = _sent_at
	get_tree().create_timer(ANSWER_SECONDS).timeout.connect(func() -> void:
		if _sent_at == number:
			_put_down()
			_refresh())
	Party.room.ask(self, &"move", [number, move])


## Back to where it came from, if anything was lifted.
func _put_down() -> void:
	if _lifted != ChessGame.NOWHERE and _standing.has(_lifted):
		var piece: MeshInstance3D = _standing[_lifted]
		piece.mesh = _rest_meshes[piece] if absi(game.board[_lifted]) == _kind_of(piece) else piece.mesh
		_fly(piece, place_of(_lifted), 0.0, 0.25, 0.0)
	_forget_lift()


func _forget_lift() -> void:
	_lifted = ChessGame.NOWHERE
	_promoting = ChessGame.NOWHERE
	_targets.clear()
	_sent_at = -1
	if _holding >= 0.0:
		_holding = -1.0
		Events.hold_changed.emit(0.0)


func _follow_pointer(delta: float) -> void:
	if _lifted == ChessGame.NOWHERE:
		return
	var there: Vector3 = Vector3(_pointer.x, 0.0, _pointer.y)
	if _promoting != ChessGame.NOWHERE or _sent_at >= 0:
		there = place_of(_promoting if _promoting != ChessGame.NOWHERE else _pointed())
	var piece: MeshInstance3D = _standing[_lifted]
	piece.position = piece.position.lerp(there + Vector3.UP * LIFTED, 1.0 - exp(-FOLLOWING * delta))


func _update_hold(delta: float) -> void:
	if _holding < 0.0:
		return
	_holding += delta
	if not Input.is_action_pressed("use_item") or Party.in_menu or not is_on() or not _lean.active \
			or _pointed() != game.king_of(_white.occupied):
		_holding = -1.0
		Events.hold_changed.emit(0.0)
	elif _holding >= GIVE_UP_SECONDS:
		_holding = -1.0
		Events.hold_changed.emit(1.0)
		_put_down()
		Party.room.ask(self, &"give_up", [_white.occupied])
	else:
		Events.hold_changed.emit(maxf(inverse_lerp(Interactor.TAP_SECONDS, GIVE_UP_SECONDS, _holding), 0.0))


# What one sees and reads

func _refresh() -> void:
	# During a match it is not the old game that is looked at, so nobody has remarks about that.
	_interactable.id = &"chess_match" if game else &"chessboard"
	if not game:
		_interactable.prompt = "Consider the position"
	elif _is_my_turn():
		_interactable.prompt = "Make your move"
	else:
		_interactable.prompt = "Look over the board" if _my_seat() or not is_on() else "Watch the match"
	_refresh_marks()
	if _lean.active:
		Events.lean_described.emit("[center]%s[/center]" % _description())


func _description() -> String:
	if not game:
		return ""
	if not game.is_open():
		return _ending() + ("\nFor another one, somebody gets up and sits down again." if _my_seat() else "")
	var turn: String = "%s to move." % _side(game.white_moves)
	if not both_seated():
		return "The match waits until both cushions are taken. " + turn
	if _promoting != ChessGame.NOWHERE:
		return "The pawn becomes a %s. Turn the wheel for something else, click to agree." % (ChessGame.Kind.find_key(ChessGame.PROMOTIONS[_choice]) as String).to_lower()
	var danger: String = " The king is in check." if game.is_in_check() else ""
	if _is_my_turn():
		if _lifted != ChessGame.NOWHERE and _targets.is_empty():
			return "That one has nowhere to go." + danger
		return "Your move, with %s.%s" % [_side(game.white_moves), danger]
	var who: Dictionary = Party.members.get(Party.room.holder_of(_seat_of(game.white_moves)), {})
	return "%s%s is thinking.%s" % [str(who.get("name", "Somebody")).replace("[", "[lb]"), "" if _my_seat() else ", with %s," % _side(game.white_moves), danger]


func _ending() -> String:
	var text: String = ENDINGS[game.reason]
	return text % _side(game.result == ChessGame.Result.WHITE_WINS) if "%s" in text else text


func _refresh_marks() -> void:
	_goals.fill(Color(0, 0, 0, 0))
	if game:
		if not game.moves.is_empty():
			for square: int in [ChessGame.from_of(game.moves[-1]), ChessGame.to_of(game.moves[-1])]:
				_goals[square] = Color(AMBER, 0.62)
		if game.is_in_check() and game.reason != &"given_up":
			_goals[game.king_of(game.white_moves)] = Color(ALARM, 0.95)
		if _lean.active and _my_seat():
			for square: int in _targets:
				_goals[square] = Color(TEAL, 0.55 if game.board[square] == ChessGame.Kind.NONE else 0.95)
			var under: Color = _goals[_pointed()]
			_goals[_pointed()] = Color(under.lerp(POINTER, 0.55 if under.a > 0.0 else 1.0), maxf(under.a, 0.6))


func _update_marks(delta: float) -> void:
	if _marks == _goals:
		return
	var shows: bool = false
	for square: int in _marks.size():
		var now: Color = _marks[square]
		var goal: Color = _goals[square]
		# What is dark takes the new color at once and only then grows bright.
		var hue: Color = goal if now.a < 0.02 else now.lerp(goal, 1.0 - exp(-MARK_SPEED * 2.0 * delta)) if goal.a > 0.0 else now
		var strength: float = move_toward(now.a, goal.a, MARK_SPEED * delta)
		_marks[square] = goal if is_equal_approx(strength, goal.a) and (goal.a == 0.0 or hue.is_equal_approx(goal)) else Color(hue, strength)
		shows = shows or _marks[square].a > 0.0
	_light.visible = shows
	(_light.mesh as PlaneMesh).material.set(&"shader_parameter/marks", _marks)

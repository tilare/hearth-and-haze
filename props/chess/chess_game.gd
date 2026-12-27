class_name ChessGame
extends RefCounted
## The rules of chess and one match, without a board to look at. A square is a number: its file
## from 0 (a) plus eight times its rank from 0 (1). A move is one number too, so it is easily sent.

enum Kind { NONE, PAWN, KNIGHT, BISHOP, ROOK, QUEEN, KING }
enum Result { OPEN, WHITE_WINS, BLACK_WINS, DRAW }

const SIDE: int = 8
const SQUARES: int = 64
const NOWHERE: int = -1
const BACK_RANK: Array[Kind] = [Kind.ROOK, Kind.KNIGHT, Kind.BISHOP, Kind.QUEEN, Kind.KING, Kind.BISHOP, Kind.KNIGHT, Kind.ROOK]
## What a pawn may become, the usual one first.
const PROMOTIONS: Array[Kind] = [Kind.QUEEN, Kind.ROOK, Kind.BISHOP, Kind.KNIGHT]
const STRAIGHT: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const SLANTED: Array[Vector2i] = [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]
const LEAPS: Array[Vector2i] = [Vector2i(1, 2), Vector2i(2, 1), Vector2i(-1, 2), Vector2i(-2, 1), Vector2i(1, -2), Vector2i(2, -1), Vector2i(-1, -2), Vector2i(-2, -1)]
const KING_FILE: int = 4
## Moves by one side without a pawn or a capture, counting both sides: fifty each.
const QUIET_LIMIT: int = 100
const REPEATS: int = 3
## Bits of `castling`: king's and queen's side for White, then for Black.
const ALL_CASTLING: int = 15

## Kinds by square, White's above 0 and Black's below.
var board: PackedInt32Array = PackedInt32Array()
var white_moves: bool = true
var castling: int = ALL_CASTLING
## The square a pawn has just jumped over, or NOWHERE.
var passant: int = NOWHERE
var quiet: int = 0
var moves: PackedInt32Array = PackedInt32Array()
var result: Result = Result.OPEN
## Why it is over: mate, given_up, stalemate, material, repeated or fifty.
var reason: StringName

## How often each position was there.
var _seen: Dictionary[String, int] = {}


func _init() -> void:
	board.resize(SQUARES)
	for file: int in SIDE:
		board[file] = BACK_RANK[file]
		board[file + SIDE] = Kind.PAWN
		board[file + SIDE * 6] = -Kind.PAWN
		board[file + SIDE * 7] = -BACK_RANK[file]
	_seen[_position()] = 1


static func move_of(from: int, to: int, promoted: Kind = Kind.NONE) -> int:
	return from | to << 6 | promoted << 12


static func from_of(move: int) -> int:
	return move & 63


static func to_of(move: int) -> int:
	return move >> 6 & 63


static func promoted_of(move: int) -> int:
	return move >> 12


## Such as "e4".
static func name_of(square: int) -> String:
	return "abcdefgh"[square % SIDE] + str(square / SIDE + 1)


func is_open() -> bool:
	return result == Result.OPEN


## Whether a piece stands there that belongs to this side.
func is_of(square: int, white: bool) -> bool:
	return board[square] > 0 if white else board[square] < 0


func king_of(white: bool) -> int:
	return board.find(Kind.KING if white else -Kind.KING)


func is_in_check() -> bool:
	return _is_attacked(board, king_of(white_moves), not white_moves)


## Where the piece on this square may go now.
func targets_of(from: int) -> PackedInt32Array:
	var targets: PackedInt32Array = PackedInt32Array()
	if not is_open() or not is_of(from, white_moves):
		return targets
	for to: int in _reach(from):
		var after: PackedInt32Array = _after(move_of(from, to))
		if not _is_attacked(after, after.find(Kind.KING if white_moves else -Kind.KING), not white_moves):
			targets.append(to)
	return targets


func promotes(from: int, to: int) -> bool:
	return absi(board[from]) == Kind.PAWN and to / SIDE in [0, SIDE - 1]


func is_legal(move: int) -> bool:
	# Anything at all may have been sent.
	if move < 0 or move != move_of(from_of(move), to_of(move), promoted_of(move) as Kind):
		return false
	var from: int = from_of(move)
	if to_of(move) not in targets_of(from):
		return false
	return promoted_of(move) in PROMOTIONS if promotes(from, to_of(move)) else promoted_of(move) == Kind.NONE


## The square of the piece this move takes, or NOWHERE. Ask before playing it.
func taken_by(move: int) -> int:
	var to: int = to_of(move)
	if board[to] != Kind.NONE:
		return to
	if absi(board[from_of(move)]) == Kind.PAWN and to == passant:
		return to % SIDE + from_of(move) / SIDE * SIDE
	return NOWHERE


## The rook's own move if this one castles, or NOWHERE. Ask before playing it.
func rook_with(move: int) -> int:
	var from: int = from_of(move)
	var to: int = to_of(move)
	if absi(board[from]) != Kind.KING or absi(to - from) != 2:
		return NOWHERE
	return move_of(from + 3, from + 1) if to > from else move_of(from - 4, from - 1)


## Plays a move and finds out whether that ends the match. Returns whether it was allowed.
func play(move: int) -> bool:
	if not is_legal(move):
		return false
	var from: int = from_of(move)
	var to: int = to_of(move)
	var kind: int = absi(board[from])
	quiet = 0 if kind == Kind.PAWN or taken_by(move) != NOWHERE else quiet + 1
	board = _after(move)
	passant = (from + to) / 2 if kind == Kind.PAWN and absi(to - from) == SIDE * 2 else NOWHERE
	for square: int in [from, to]:
		castling &= ~_rights_at(square)
	white_moves = not white_moves
	moves.append(move)
	var position: String = _position()
	_seen[position] = _seen.get(position, 0) + 1
	_judge(_seen[position])
	return true


func give_up(white: bool) -> void:
	if is_open():
		_end(Result.BLACK_WINS if white else Result.WHITE_WINS, &"given_up")


func _judge(times: int) -> void:
	if not _can_move():
		if is_in_check():
			_end(Result.BLACK_WINS if white_moves else Result.WHITE_WINS, &"mate")
		else:
			_end(Result.DRAW, &"stalemate")
	elif _is_too_little():
		_end(Result.DRAW, &"material")
	elif times >= REPEATS:
		_end(Result.DRAW, &"repeated")
	elif quiet >= QUIET_LIMIT:
		_end(Result.DRAW, &"fifty")


func _end(how: Result, why: StringName) -> void:
	result = how
	reason = why


func _can_move() -> bool:
	for square: int in SQUARES:
		if not targets_of(square).is_empty():
			return true
	return false


## Whether nobody could ever be mated with what is left.
func _is_too_little() -> bool:
	var small: Array[int] = []
	for square: int in SQUARES:
		match absi(board[square]):
			Kind.PAWN, Kind.ROOK, Kind.QUEEN:
				return false
			Kind.KNIGHT, Kind.BISHOP:
				small.append(square)
	if small.size() < 2:
		return true
	# Any number of bishops that all stand on squares of one color.
	return small.all(func(square: int) -> bool:
		return absi(board[square]) == Kind.BISHOP and _shade(square) == _shade(small[0]))


func _shade(square: int) -> int:
	return (square % SIDE + square / SIDE) % 2


## Everything that makes a position the same one again.
func _position() -> String:
	var en_passant: int = NOWHERE
	if passant != NOWHERE:
		# It only counts if somebody could really take that way.
		var behind: int = passant + (-SIDE if white_moves else SIDE)
		for step: int in [-1, 1]:
			var from: int = _step(behind, Vector2i(step, 0))
			if from != NOWHERE and board[from] == (Kind.PAWN if white_moves else -Kind.PAWN) and passant in targets_of(from):
				en_passant = passant
	return "%s %s %d %d" % [board, white_moves, castling, en_passant]


## What castling is lost when something leaves this square or arrives on it.
func _rights_at(square: int) -> int:
	match square:
		0: return 2
		4: return 3
		7: return 1
		56: return 8
		60: return 12
		63: return 4
	return 0


## The board after a move that fits the way of its piece.
func _after(move: int) -> PackedInt32Array:
	var after: PackedInt32Array = board.duplicate()
	var from: int = from_of(move)
	var taken: int = taken_by(move)
	if taken != NOWHERE:
		after[taken] = Kind.NONE
	var rook: int = rook_with(move)
	if rook != NOWHERE:
		after[to_of(rook)] = after[from_of(rook)]
		after[from_of(rook)] = Kind.NONE
	after[to_of(move)] = after[from] if promoted_of(move) == Kind.NONE else signi(after[from]) * promoted_of(move)
	after[from] = Kind.NONE
	return after


## Squares the piece can go to by its nature, without asking what becomes of its king.
func _reach(from: int) -> PackedInt32Array:
	var white: bool = board[from] > 0
	var squares: PackedInt32Array = PackedInt32Array()
	match absi(board[from]):
		Kind.PAWN:
			var ahead: Vector2i = Vector2i(0, 1 if white else -1)
			var next: int = _step(from, ahead)
			if next != NOWHERE and board[next] == Kind.NONE:
				squares.append(next)
				var jump: int = _step(next, ahead)
				if from / SIDE == (1 if white else 6) and board[jump] == Kind.NONE:
					squares.append(jump)
			for side: int in [-1, 1]:
				var aside: int = _step(from, ahead + Vector2i(side, 0))
				if aside != NOWHERE and (is_of(aside, not white) or aside == passant):
					squares.append(aside)
		Kind.KNIGHT:
			squares = _along(from, LEAPS, false)
		Kind.BISHOP:
			squares = _along(from, SLANTED, true)
		Kind.ROOK:
			squares = _along(from, STRAIGHT, true)
		Kind.QUEEN:
			squares = _along(from, STRAIGHT + SLANTED, true)
		Kind.KING:
			squares = _along(from, STRAIGHT + SLANTED, false)
			squares.append_array(_castles(from, white))
	return squares


func _along(from: int, ways: Array[Vector2i], far: bool) -> PackedInt32Array:
	var squares: PackedInt32Array = PackedInt32Array()
	for way: Vector2i in ways:
		var at: int = _step(from, way)
		while at != NOWHERE and not is_of(at, board[from] > 0):
			squares.append(at)
			if not far or board[at] != Kind.NONE:
				break
			at = _step(at, way)
	return squares


func _castles(from: int, white: bool) -> PackedInt32Array:
	var squares: PackedInt32Array = PackedInt32Array()
	var rights: int = castling if white else castling >> 2
	if not rights & 3 or from != KING_FILE + (0 if white else 56) or _is_attacked(board, from, not white):
		return squares
	# The king may not pass through an attack. Where he arrives is looked at with every move.
	if rights & 1 and _is_empty([from + 1, from + 2]) and not _is_attacked(board, from + 1, not white):
		squares.append(from + 2)
	if rights & 2 and _is_empty([from - 1, from - 2, from - 3]) and not _is_attacked(board, from - 1, not white):
		squares.append(from - 2)
	return squares


func _is_empty(squares: Array[int]) -> bool:
	return squares.all(func(square: int) -> bool: return board[square] == Kind.NONE)


static func _step(from: int, way: Vector2i) -> int:
	var file: int = from % SIDE + way.x
	var rank: int = from / SIDE + way.y
	return file + rank * SIDE if file >= 0 and file < SIDE and rank >= 0 and rank < SIDE else NOWHERE


static func _is_attacked(on: PackedInt32Array, square: int, by_white: bool) -> bool:
	var whose: int = 1 if by_white else -1
	for side: int in [-1, 1]:
		var pawn: int = _step(square, Vector2i(side, -whose))
		if pawn != NOWHERE and on[pawn] == Kind.PAWN * whose:
			return true
	for leap: Vector2i in LEAPS:
		var knight: int = _step(square, leap)
		if knight != NOWHERE and on[knight] == Kind.KNIGHT * whose:
			return true
	for way: Vector2i in STRAIGHT + SLANTED:
		var slider: Kind = Kind.ROOK if way.x == 0 or way.y == 0 else Kind.BISHOP
		var at: int = _step(square, way)
		var is_next: bool = true
		while at != NOWHERE:
			var piece: int = on[at] * whose
			if piece == slider or piece == Kind.QUEEN or is_next and piece == Kind.KING:
				return true
			if on[at] != Kind.NONE:
				break
			is_next = false
			at = _step(at, way)
	return false

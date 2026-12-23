class_name StarChart
extends RefCounted
## Every star that can be joined, which ones the player has joined, and what they make.

class Star:
	## Stays the same between versions, for the save file.
	var key: String
	## In degrees around the pole.
	var place: Vector2
	var size: float
	var warm: bool = false
	## Index of the figure it belongs to, or -1.
	var figure: int = -1

const FIGURES_DIR: String = "res://stars/constellations"
const LOOSE_STARS: int = 95
const LOOSE_SEED: int = 4711
const LOOSE_RADIUS: float = 58.0
## Room kept free around every star of a figure, and around every other loose star.
const FIGURE_ROOM: float = 4.2
const LOOSE_ROOM: float = 4.5
## How much of a figure must be joined, with nothing wrong, before the rest gives itself away.
const TELLING_PART: float = 0.5
## Fewer stars than this are not worth naming.
const OWN_FIGURE: int = 5

const OWN_NAMES: Array[String] = [
	"The Slightly Open Door", "The Other Sock", "The Unpaid Bill", "The Spoon, Resting",
	"The Lesser Ladle", "The Goose Who Knew", "The Hat of Somebody Taller", "The Queue",
	"The Reasonable Snake", "The Last Biscuit", "The Uncle", "The Stairs to Nowhere in Particular",
	"The Kettle, Thinking", "The Bed, Unmade", "The Fish With a Plan", "The Forgotten Errand",
]

var stars: Array[Star] = []
var figures: Array[ConstellationData] = []
## Pairs of stars joined by the player, smaller index first.
var links: Array[Vector2i] = []


func _init() -> void:
	for file: String in ResourceLoader.list_directory(FIGURES_DIR):
		figures.append(load(FIGURES_DIR.path_join(file)) as ConstellationData)
	for index: int in figures.size():
		_add_figure(index)
	_scatter()


## Joins two stars, or parts them if they already were.
func toggle(a: int, b: int) -> void:
	var link: Vector2i = Vector2i(mini(a, b), maxi(a, b))
	if link in links:
		links.erase(link)
	else:
		links.append(link)


## Every star that can be reached from this one along the player's lines, itself included.
func group_of(star: int) -> Array[int]:
	var group: Array[int] = [star]
	var next: int = 0
	while next < group.size():
		for link: Vector2i in links:
			if link.x == group[next] and link.y not in group:
				group.append(link.y)
			elif link.y == group[next] and link.x not in group:
				group.append(link.x)
		next += 1
	return group


## The figure these stars make, or -1.
func figure_of(group: Array[int]) -> int:
	var figure: int = stars[group[0]].figure
	if figure < 0 or is_found(figure) or group.size() != figures[figure].stars.size():
		return -1
	return figure if _all_in(group, figure) else -1


## The figure these stars are clearly on their way to, or -1.
func figure_begun(group: Array[int]) -> int:
	var figure: int = stars[group[0]].figure
	if figure < 0 or is_found(figure) or not _all_in(group, figure):
		return -1
	return figure if group.size() >= figures[figure].stars.size() * TELLING_PART else -1


func is_found(figure: int) -> bool:
	return Progress.has(figures[figure].progress_id())


## Marks a figure as found and replaces the player's lines with the proper ones.
func settle(group: Array[int]) -> void:
	Progress.discover(figures[stars[group[0]].figure].progress_id())
	links = links.filter(func(link: Vector2i) -> bool: return link.x not in group)


## Groups of the player's own making that are large enough to deserve a name.
func own_figures() -> Array[Array]:
	var groups: Array[Array] = []
	var seen: Array[int] = []
	for link: Vector2i in links:
		if link.x in seen:
			continue
		var group: Array[int] = group_of(link.x)
		seen.append_array(group)
		if group.size() >= OWN_FIGURE:
			groups.append(group)
	return groups


## The same stars always get the same name.
func name_for(group: Array[int]) -> String:
	var keys: Array = group.map(func(star: int) -> String: return stars[star].key)
	keys.sort()
	return OWN_NAMES[posmod(",".join(keys).hash(), OWN_NAMES.size())]


func save_links() -> PackedStringArray:
	var saved: PackedStringArray = PackedStringArray()
	for link: Vector2i in links:
		saved.append("%s-%s" % [stars[link.x].key, stars[link.y].key])
	return saved


## Lines to stars that no longer exist are dropped.
func load_links(saved: PackedStringArray) -> void:
	var by_key: Dictionary[String, int] = {}
	for index: int in stars.size():
		by_key[stars[index].key] = index
	links.clear()
	for entry: String in saved:
		var ends: PackedStringArray = entry.split("-")
		if ends.size() == 2 and by_key.has(ends[0]) and by_key.has(ends[1]) and ends[0] != ends[1]:
			toggle(by_key[ends[0]], by_key[ends[1]])


func _all_in(group: Array[int], figure: int) -> bool:
	return group.all(func(star: int) -> bool: return stars[star].figure == figure)


func _add_figure(index: int) -> void:
	var figure: ConstellationData = figures[index]
	for number: int in figure.stars.size():
		var star: Star = Star.new()
		star.key = "%s:%d" % [figure.id, number]
		star.place = figure.stars[number]
		star.size = figure.sizes[number]
		star.warm = number == figure.warm_star
		star.figure = index
		stars.append(star)


## Stars that belong to nothing yet. Always in the same places.
func _scatter() -> void:
	var fixed: int = stars.size()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = LOOSE_SEED
	for number: int in LOOSE_STARS:
		var star: Star = Star.new()
		star.key = "loose:%d" % number
		star.place = Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * LOOSE_RADIUS
		star.size = lerpf(0.42, 0.62, rng.randf())
		if _has_room(star.place, fixed):
			stars.append(star)


func _has_room(place: Vector2, fixed: int) -> bool:
	for index: int in stars.size():
		var room: float = FIGURE_ROOM if index < fixed else LOOSE_ROOM
		if stars[index].place.distance_to(place) < room:
			return false
	return true

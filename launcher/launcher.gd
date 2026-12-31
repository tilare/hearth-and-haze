extends Control
## The window: what is here, what is new, and one big button. The work itself is in repo.gd, or, in the
## public launcher, which is a program of its own and knows no Git, in builds.gd.
## Arguments after "--": --root <folder of the game>, --time <morning, day, sunset or night>, and for tests
## --public and --from <address on this computer> in place of GitHub.

const Repo: GDScript = preload("res://repo.gd")
const Builds: GDScript = preload("res://builds.gd")
const HERE: String = "http://127.0.0.1:"

const CHECK_EVERY: float = 300.0
## Coming back to the window looks again, but not at every click.
const CHECK_PAUSE_MSEC: int = 20000
const MARGIN: float = 56.0
const COLUMN: float = 600.0
## The size everything is laid out for. A window of another shape gives the notes more room.
const BASE: Vector2 = Vector2(1280.0, 720.0)
const SMALLEST: float = 0.6
## How close to the edge of the window one can take hold of it. No button reaches into this.
const GRIP: float = 9.0

# The colors of the game's menus, see ui/theme.tres
const CREAM: Color = Color(0.965, 0.902, 0.784)
const AMBER: Color = Color(1.0, 0.816, 0.541)
const BRASS: Color = Color(0.851, 0.58, 0.247)
const PLUM: Color = Color(0.165, 0.102, 0.204, 0.90)
const PLUM_LIGHT: Color = Color(0.29, 0.173, 0.314)
const EDGE: Color = Color(0.42, 0.247, 0.424)
const NIGHT: Color = Color(0.106, 0.063, 0.133)
const GREEN: Color = Color(0.62, 0.86, 0.60)
const ROSE: Color = Color(0.95, 0.58, 0.55)
const QUIET: Color = Color(0.80, 0.72, 0.74)

## How each kind of change is called and colored.
const KINDS: Dictionary[String, Array] = {
	"added": ["New", Color(1.0, 0.816, 0.541)],
	"changed": ["Changed", Color(0.80, 0.68, 0.93)],
	"fixed": ["Fixed", Color(0.62, 0.86, 0.60)],
	"removed": ["Removed", Color(0.95, 0.58, 0.55)],
}

const LINES: Array[String] = [
	"Nothing is due today.",
	"The cat has been in charge. It went fine.",
	"Everything is where you left it, except the cat.",
	"The kettle remembers you.",
	"There is weather, and you are above most of it.",
	"The chair has kept your shape.",
]

var repo: RefCounted
## The launcher everybody gets, instead of the one for working on the game.
var is_public: bool = false
## What is known about the project, see Repo.look().
var known: Dictionary = {state = Repo.State.CHECKING}
## An update or a start is under way.
var working: bool = false

var _task: int = -1
var _closing: bool = false
var _placing: bool = false
var _last_check: int = 0
var _entries: Array[Dictionary] = []
var _incoming: PackedStringArray = []
var _unread: PackedStringArray = []
## What was opened or closed by hand, and what is open right now.
var _unfolded: Dictionary[String, bool] = {}
var _open: Dictionary[String, bool] = {}
var _memory: ConfigFile = ConfigFile.new()
var _time: float = 0.0

var _regular: FontFile
var _capitals: FontFile
var _italic: FontFile
var _backdrop: TextureRect
var _dot: Panel
var _status: Label
var _detail: Label
var _main_button: Button
var _skip: Button
var _again: Button
var _editor: Button
var _bar: ProgressBar
var _notes: RichTextLabel
var _close: Button


func _ready() -> void:
	get_tree().auto_accept_quit = false
	is_public = OS.has_feature("template") or "--public" in OS.get_cmdline_user_args()
	if is_public:
		var from: String = _argument("--from", "")
		repo = Builds.new(_argument("--root", OS.get_executable_path().get_base_dir()), from if from.begins_with(HERE) else "")
	else:
		repo = Repo.new(_argument("--root", ProjectSettings.globalize_path("res://").path_join("..").simplify_path()))
	repo.progressed = func(step: int, done: int, all: int) -> void: _show_progress.call_deferred(step, done, all)
	_memory.load(_memory_path())
	_regular = _load_font("IMFellEnglish-Regular.ttf")
	_capitals = _load_font("IMFellEnglishSC-Regular.ttf")
	_italic = _load_font("IMFellEnglish-Italic.ttf")
	_fit_window()
	_build()
	_show_state()
	check()
	var timer: Timer = Timer.new()
	timer.wait_time = CHECK_EVERY
	timer.timeout.connect(check)
	add_child(timer)
	timer.start()


func _process(delta: float) -> void:
	_time += delta
	var drift: Vector2 = Vector2(sin(_time * 0.045), sin(_time * 0.031) * 0.7)
	(_backdrop.material as ShaderMaterial).set_shader_parameter("drift", drift)
	if known.state == Repo.State.CHECKING or working:
		_dot.modulate.a = 0.6 + 0.4 * sin(_time * 4.0)
	else:
		_dot.modulate.a = 1.0


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		close()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN and repo and _last_check > 0:
		if Time.get_ticks_msec() - _last_check > CHECK_PAUSE_MSEC:
			check()


## Looks at GitHub, without holding up the window.
func check() -> void:
	if working or _task != -1:
		return
	_last_check = Time.get_ticks_msec()
	_run(func() -> void:
		# What is here first: it is known at once, and it can be read meanwhile.
		if _entries.is_empty():
			_take_notes.call_deferred(repo.notes(), PackedStringArray(), _since_read())
		var found: Dictionary = repo.look()
		var incoming: PackedStringArray = repo.incoming()
		var history: Array[Dictionary] = repo.notes()
		var unread: PackedStringArray = _since_read()
		_take_look.call_deferred(found, history, incoming, unread))


func update() -> void:
	if working or _task != -1:
		return
	working = true
	_show_progress(-1, 0, 0)
	_run(func() -> void:
		var result: Dictionary = repo.update()
		_finish_update.call_deferred(result))


## Starts the game, or the editor, and leaves.
func play(editor: bool = false) -> void:
	if working or _task != -1 and known.state != Repo.State.CHECKING:
		return
	working = true
	_show_progress(Repo.Step.PREPARING, 0, 0)
	_run(func() -> void:
		var ready_to_go: bool = repo.prepare()
		_start.call_deferred(ready_to_go, editor))


func close() -> void:
	if _placing:
		# Files are being put in their places. That takes seconds, and has to be whole.
		_detail.text = "One moment, the files are being put in their places. Closing right after."
		_closing = true
		return
	_remember_size()
	_remember_read()
	if working:
		# Only a download can be running. It may break off at any point; nothing here has changed yet.
		OS.kill(OS.get_process_id())
		return
	hide()
	get_window().hide()
	get_tree().quit()


func _run(work: Callable) -> void:
	_wait_for_task()
	_task = WorkerThreadPool.add_task(work)


func _wait_for_task() -> void:
	if _task != -1:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


func _take_look(found: Dictionary, history: Array[Dictionary], incoming: PackedStringArray, unread: PackedStringArray) -> void:
	_wait_for_task()
	known = found
	_show_state()
	_take_notes(history, incoming, unread)


func _take_notes(history: Array[Dictionary], incoming: PackedStringArray, unread: PackedStringArray) -> void:
	_entries = history
	_incoming = incoming
	_unread = unread
	_write_notes()


func _finish_update(result: Dictionary) -> void:
	_wait_for_task()
	working = false
	_placing = false
	if _closing:
		close()
		return
	if result.launcher_changed and result.state == Repo.State.CURRENT:
		# This very program is newer now. What is unread stays unread.
		_remember_size()
		OS.create_process(OS.get_executable_path(), _own_arguments())
		get_tree().quit()
		return
	if result.state == Repo.State.CURRENT:
		known.state = Repo.State.CHECKING
		_show_state()
		check()
		return
	if not str(result.trouble).is_empty():
		push_warning(str(result.trouble))
	known.state = result.state
	known.trouble = str(result.trouble)
	_show_state()


func _start(ready_to_go: bool, editor: bool) -> void:
	_wait_for_task()
	working = false
	_placing = false
	if not ready_to_go:
		known.state = Repo.State.FAILED
		known.trouble = "Files of the game are missing." if is_public else "Godot could not prepare the files."
		_show_state()
		return
	if not repo.start(editor):
		known.state = Repo.State.FAILED
		known.trouble = "The game did not start."
		_show_state()
		return
	close()


# ---- What is shown

func _show_state() -> void:
	var state: int = known.state
	var behind: int = known.get("behind", 0)
	var ahead: int = known.get("ahead", 0)
	var version: String = known.get("version", "")
	var color: Color = AMBER
	var status: String = ""
	var detail: String = ""
	match state:
		Repo.State.CHECKING:
			status = "Looking for news"
			color = QUIET
		Repo.State.CURRENT:
			status = "Up to date"
			detail = "Version %s, the newest there is." % version
			color = GREEN
		Repo.State.BEHIND:
			status = "Version %s is here" % known.newest_version if is_public else "%s behind" % _amount(behind, "update")
			detail = "You have %s. The newest is %s." % [version, known.newest_version]
			if is_public:
				detail = "You have %s. The update is a download of %s." % [version, _megabytes(known.size)]
		Repo.State.MISSING:
			status = "Not here yet"
			detail = "The game is a download of %s." % _megabytes(known.size) if known.get("size", 0) > 0 \
					else _first_line(known.trouble) if known.get("trouble", "") \
					else "The game has to be downloaded, but GitHub cannot be reached right now."
		Repo.State.BROKEN:
			status = "Something is missing"
			detail = "Files of the game are gone or damaged. Repairing downloads %s." % _megabytes(known.size)
			color = ROSE
		Repo.State.LOCKED:
			status = "Already at it"
			detail = "Another window of the launcher is updating the game."
			color = QUIET
		Repo.State.COLLIDING:
			status = "Your changes are in the way"
			detail = "%s waiting, but %s edited here too: %s. Commit your work, or ask Claude to join the two. Nothing was touched." % [
					_amount(behind, "update"), _amount(known.files.size(), "file was", "files were"), _some(known.files)]
			color = ROSE
		Repo.State.AHEAD:
			status = "%s not shared yet" % _amount(ahead, "change")
			detail = "You have everything from GitHub, and commits of your own that are not there yet."
		Repo.State.SPLIT:
			status = "Two versions to join"
			detail = "%s waiting, and you have %s not shared yet. Join them first: git pull --rebase, or ask Claude." % [
					_amount(behind, "update"), _amount(ahead, "change")]
			color = ROSE
		Repo.State.BRANCH:
			status = "On a branch of its own"
			detail = "You are on \"%s\", so nothing is updated. Switch back to main for updates." % known.branch \
					if known.branch != "HEAD" else "Git is in the middle of something, so nothing is updated."
		Repo.State.OFFLINE:
			status = "GitHub cannot be reached"
			detail = "Version %s is here and ready to play." % version
			color = QUIET
		Repo.State.REFUSED:
			status = "GitHub wants you to sign in"
			detail = "Try again and sign in when a window opens. Your account also has to be invited to the project."
			color = ROSE
		Repo.State.NO_GIT:
			status = "Git is missing"
			detail = "Without Git and Git LFS there are no updates. GETTING_STARTED.md says where to get them."
			color = ROSE
		Repo.State.BUSY:
			status = "The game is still open"
			detail = "Close the game first, then update. If it is nowhere to be seen, end it in the Task Manager." if is_public else "Close the game and the Godot editor first, then update."
		Repo.State.FAILED:
			status = "That did not work"
			detail = _first_line(known.get("trouble", "")) + ("" if is_public and version.is_empty() else " You can still play what is here.")
			color = ROSE
	_status.text = status
	_detail.text = detail
	_dot.self_modulate = color
	_status.add_theme_color_override("font_color", color)
	var offers_update: bool = state == Repo.State.BEHIND or state == Repo.State.BUSY
	var has_no_game: bool = state in [Repo.State.MISSING, Repo.State.BROKEN] or is_public and version.is_empty()
	_bar.hide()
	_main_button.show()
	_main_button.text = "Repair" if state == Repo.State.BROKEN else "Install" if has_no_game else "Update" if offers_update else "Play"
	_main_button.disabled = state == Repo.State.CHECKING or state == Repo.State.LOCKED \
			or state == Repo.State.MISSING and known.get("size", 0) == 0
	_skip.visible = offers_update and not has_no_game
	_again.visible = state in [Repo.State.OFFLINE, Repo.State.REFUSED, Repo.State.FAILED, Repo.State.NO_GIT,
			Repo.State.COLLIDING, Repo.State.SPLIT, Repo.State.BRANCH, Repo.State.LOCKED] or _main_button.disabled and state != Repo.State.CHECKING
	_editor.visible = not is_public
	_again.position.x = MARGIN + (290 if is_public else 470)


func _show_progress(step: int, done: int, all: int) -> void:
	if not working:
		return
	_main_button.hide()
	_skip.hide()
	_again.hide()
	_editor.hide()
	_bar.show()
	_placing = step == Repo.Step.PLACING or step == Repo.Step.PREPARING
	_bar.indeterminate = step != Repo.Step.DOWNLOADING or all == 0
	_dot.self_modulate = AMBER
	_status.add_theme_color_override("font_color", AMBER)
	_status.text = "Updating"
	match step:
		Repo.Step.DOWNLOADING:
			_detail.text = "Downloading %s of %s" % [_megabytes(done), _megabytes(all)] if all > 0 else "Downloading"
			_bar.max_value = maxf(all, 1.0)
			_bar.value = done
		Repo.Step.PLACING:
			_detail.text = "Putting everything in its place"
		Repo.Step.CHECKING_FILES:
			_detail.text = "Looking at what is here already"
		Repo.Step.PREPARING:
			_status.text = "Preparing"
			_detail.text = "Opening the tower" if is_public else "Godot is getting the new files ready. On a fresh copy this takes a few minutes."
		_:
			_detail.text = "Asking GitHub"


func _write_notes() -> void:
	var place: float = _notes.get_v_scroll_bar().value
	var groups: Array[Dictionary] = [
		{name = "New in this update", id = "incoming", entries = [] as Array[Dictionary]},
		{name = "New since you last looked", id = "unread", entries = [] as Array[Dictionary]},
		{name = "Earlier", id = "earlier", entries = [] as Array[Dictionary]},
	]
	for entry: Dictionary in _entries:
		groups[0 if _incoming.has(entry.id) else 1 if _unread.has(entry.id) else 2].entries.append(entry)
	_notes.clear()
	var plain: Array[Dictionary] = _entries.filter(func(entry: Dictionary) -> bool: return not entry.technical)
	var latest: Dictionary = plain[0] if not plain.is_empty() else {}
	for group: Dictionary in groups:
		if group.entries.is_empty():
			continue
		var name: String = group.name
		if group.id == "earlier" and groups[0].entries.is_empty() and groups[1].entries.is_empty():
			name = "All changes"
		_write(name + "\n", _capitals, 27, BRASS if group.id == "earlier" else AMBER)
		_write("\n", _regular, 8, CREAM)
		var hidden: Array[Dictionary] = []
		for entry: Dictionary in group.entries:
			if entry.technical:
				hidden.append(entry)
			else:
				# What is new lies open. Of the old, only the latest, if there is nothing newer.
				_write_entry(entry, CREAM, group.id != "earlier" or name == "All changes" and entry == latest)
		if not hidden.is_empty():
			var open: bool = _unfolded.get(group.id, false)
			_open[group.id] = open
			_notes.push_meta(group.id, RichTextLabel.META_UNDERLINE_ON_HOVER)
			_write("Behind the scenes: %s  %s\n" % [_amount(hidden.size(), "change"), "(hide)" if open else "(show)"], _italic, 19, QUIET)
			_notes.pop()
			_write("\n", _regular, 8, CREAM)
			if open:
				for entry: Dictionary in hidden:
					_write_entry(entry, QUIET, false)
		_write("\n", _regular, 12, CREAM)
	await get_tree().process_frame
	_notes.get_v_scroll_bar().value = place


## A change: its title opens and closes it. Closed, it says in one line how much is in it.
func _write_entry(entry: Dictionary, color: Color, is_open: bool) -> void:
	var sections: Dictionary[String, PackedStringArray] = entry.sections
	is_open = _unfolded.get(entry.id, is_open)
	_open[entry.id] = is_open
	_notes.push_meta(entry.id, RichTextLabel.META_UNDERLINE_ON_HOVER)
	_write(entry.title + "\n", _regular, 24, color)
	_notes.pop()
	var facts: PackedStringArray = [entry.version, Repo.Notes.date(entry.when)]
	if not str(entry.who).is_empty():
		facts.append(entry.who)
	_write("  \u00b7  ".join(facts) + "\n", _italic, 17, QUIET)
	if is_open:
		for kind: String in sections:
			_write("\n", _regular, 6, color)
			_write(KINDS[kind][0] + "\n", _capitals, 20, KINDS[kind][1])
			# Two columns, so that long lines stay clear of the bullets.
			_notes.push_table(2)
			_notes.set_table_column_expand(0, false)
			_notes.set_table_column_expand(1, true)
			for line: String in sections[kind]:
				_notes.push_cell()
				_write("\u2022", _regular, 19, KINDS[kind][1])
				_notes.pop()
				_notes.push_cell()
				_write(line, _regular, 18, color.lerp(QUIET, 0.25))
				_notes.pop()
			_notes.pop()
			_write("\n", _regular, 4, color)
	elif not sections.is_empty():
		var first: bool = true
		for kind: String in sections:
			var text: String = "%d %s" % [sections[kind].size(), str(KINDS[kind][0]).to_lower()]
			_write(text if first else "     " + text, _regular, 17, KINDS[kind][1])
			first = false
		_write("\n", _regular, 17, color)
	_write("\n", _regular, 7, color)
	_notes.add_hr(100, 1, Color(EDGE, 0.8))
	_write("\n", _regular, 9, color)


## Plain text, never markup: whatever somebody wrote into a change is shown as it is.
func _write(text: String, font: Font, font_size: int, color: Color) -> void:
	_notes.push_font(font, font_size)
	_notes.push_color(color)
	_notes.add_text(text)
	_notes.pop()
	_notes.pop()


# ---- What was read already

func _memory_path() -> String:
	return "user://launcher.cfg"


## Changes here that came after the launcher was last closed. Called on the thread.
func _since_read() -> PackedStringArray:
	var last: String = _memory.get_value("notes", repo.root, "")
	return PackedStringArray() if last.is_empty() else repo.since(last)


## The size the window was pulled to, for the next time.
func _remember_size() -> void:
	if DisplayServer.get_name() == "headless" or get_window().mode != Window.MODE_WINDOWED:
		return
	_memory.set_value("window", "size", get_window().size)
	_memory.save(_memory_path())


func _remember_read() -> void:
	if _entries.is_empty() or str(repo.head()).is_empty():
		return
	_memory.set_value("notes", repo.root, repo.head())
	_memory.save(_memory_path())


# ---- Building the window

func _fit_window() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var screen: Rect2i = DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	var larger: float = clampf(screen.size.y / 1040.0, 0.6, 2.5)
	var smallest: Vector2i = Vector2i(BASE * SMALLEST).min(screen.size)
	var wanted: Variant = _memory.get_value("window", "size", Vector2i(BASE * larger))
	get_window().min_size = smallest
	get_window().size = (wanted as Vector2i if wanted is Vector2i else Vector2i(BASE * larger)).clamp(smallest, screen.size)
	get_window().position = screen.position + (screen.size - get_window().size) / 2
	# Past the window node, which adds "(DEBUG)"
	DisplayServer.window_set_title.call_deferred("Hearth & Haze")
	var icon: Image = Image.new()
	if icon.load_png_from_buffer(FileAccess.get_file_as_bytes("res://icon.png")) == OK:
		DisplayServer.set_icon(icon)


func _build() -> void:
	theme = Theme.new()
	theme.default_font = _regular
	theme.default_font_size = 21
	theme.set_color("font_color", "Label", CREAM)

	_backdrop = TextureRect.new()
	_backdrop.set_anchors_preset(PRESET_FULL_RECT)
	_backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_backdrop.mouse_filter = MOUSE_FILTER_IGNORE
	var picture: Image = Image.new()
	if picture.load_jpg_from_buffer(FileAccess.get_file_as_bytes("res://pictures/%s.jpg" % _time_of_day())) == OK:
		picture.generate_mipmaps()
		_backdrop.texture = ImageTexture.create_from_image(picture)
	_backdrop.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_backdrop.material = _material("res://backdrop.gdshader")
	add_child(_backdrop)

	# The window has no frame of its own: it is moved by whatever is no button, and pulled larger at its edges.
	gui_input.connect(func(event: InputEvent) -> void:
		var pointer: InputEventMouse = event as InputEventMouse
		if not pointer:
			return
		var edge: int = edge_at(pointer.position, size)
		mouse_default_cursor_shape = _cursor_for(edge)
		var click: InputEventMouseButton = event as InputEventMouseButton
		if click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
			if edge == DisplayServer.WINDOW_EDGE_MAX:
				get_window().start_drag()
			else:
				get_window().start_resize(edge as DisplayServer.WindowResizeEdge))

	var title: Label = _label(Vector2(MARGIN, 64), Vector2(COLUMN, 120), _capitals, 92, Color(1, 0.88, 0.66))
	title.text = "Hearth & Haze"
	_shade(title)
	title.material = _material("res://title.gdshader")
	var gather: Callable = func(shown: float) -> void: (title.material as ShaderMaterial).set_shader_parameter("shown", shown)
	gather.call(0.0)
	create_tween().tween_method(gather, 0.0, 1.0, 1.8).set_delay(0.2)
	var line: Label = _label(Vector2(MARGIN + 4, 176), Vector2(COLUMN, 40), _italic, 25, Color(0.97, 0.91, 0.8))
	line.text = LINES.pick_random()
	_shade(line)

	_dot = Panel.new()
	_dot.position = Vector2(MARGIN + 2, 453)
	_dot.size = Vector2(14, 14)
	_dot.add_theme_stylebox_override("panel", _box(Color.WHITE, Color.TRANSPARENT, 0, 7))
	add_child(_dot)
	_status = _label(Vector2(MARGIN + 28, 436), Vector2(COLUMN - 28, 46), _capitals, 34, CREAM)
	_shade(_status)
	_detail = _label(Vector2(MARGIN + 2, 486), Vector2(COLUMN - 40, 84), _regular, 20, CREAM)
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_shade(_detail)

	_main_button = _button("Play", Vector2(MARGIN, 600), Vector2(270, 72), 38)
	_main_button.add_theme_font_override("font", _capitals)
	_main_button.add_theme_color_override("font_color", NIGHT)
	_main_button.add_theme_color_override("font_hover_color", NIGHT)
	_main_button.add_theme_color_override("font_pressed_color", NIGHT)
	_main_button.add_theme_color_override("font_focus_color", NIGHT)
	_main_button.add_theme_color_override("font_disabled_color", Color(NIGHT, 0.6))
	_main_button.add_theme_stylebox_override("normal", _box(Color(0.93, 0.66, 0.32), Color(1, 0.86, 0.6), 2, 14))
	_main_button.add_theme_stylebox_override("hover", _box(Color(1, 0.76, 0.42), Color(1, 0.93, 0.75), 2, 14))
	_main_button.add_theme_stylebox_override("pressed", _box(BRASS, AMBER, 2, 14))
	_main_button.add_theme_stylebox_override("disabled", _box(Color(0.55, 0.45, 0.42), Color(0.62, 0.52, 0.5), 2, 14))
	_main_button.pressed.connect(func() -> void:
		if _main_button.text == "Play":
			play()
		else:
			update())
	_bar = ProgressBar.new()
	_bar.position = Vector2(MARGIN, 622)
	_bar.size = Vector2(COLUMN - 40, 28)
	_bar.show_percentage = false
	_bar.add_theme_stylebox_override("background", _box(Color(NIGHT, 0.85), EDGE, 1, 14))
	_bar.add_theme_stylebox_override("fill", _box(Color(0.93, 0.66, 0.32), Color(1, 0.86, 0.6), 1, 14))
	add_child(_bar)

	_editor = _button("Open in Godot", Vector2(MARGIN + 290, 600), Vector2(170, 44), 20)
	_editor.pressed.connect(play.bind(true))
	_again = _button("Try again", Vector2(MARGIN + 470, 600), Vector2(120, 44), 20)
	_again.pressed.connect(func() -> void:
		if _task == -1 and not working:
			known.state = Repo.State.CHECKING
			_show_state()
			check())
	_skip = _button("Play without updating", Vector2(MARGIN + 286, 648), Vector2(210, 28), 18)
	_skip.flat = true
	_skip.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_skip.add_theme_font_override("font", _italic)
	_skip.pressed.connect(play)

	var panel: Panel = Panel.new()
	panel.set_anchor_and_offset(SIDE_RIGHT, 1.0, -MARGIN)
	panel.set_anchor_and_offset(SIDE_BOTTOM, 1.0, -48.0)
	panel.set_anchor_and_offset(SIDE_LEFT, 0.55, 0.0)
	panel.set_anchor_and_offset(SIDE_TOP, 0.0, 64.0)
	panel.add_theme_stylebox_override("panel", _box(PLUM, EDGE, 2, 16))
	add_child(panel)
	_notes = RichTextLabel.new()
	_notes.set_anchor_and_offset(SIDE_LEFT, 0.0, 30.0)
	_notes.set_anchor_and_offset(SIDE_TOP, 0.0, 22.0)
	_notes.set_anchor_and_offset(SIDE_RIGHT, 1.0, -16.0)
	_notes.set_anchor_and_offset(SIDE_BOTTOM, 1.0, -20.0)
	_notes.add_theme_constant_override("line_separation", 2)
	_notes.add_theme_constant_override("table_h_separation", 10)
	_notes.add_theme_constant_override("table_v_separation", 5)
	var grabber: StyleBoxFlat = _box(BRASS, Color.TRANSPARENT, 0, 4)
	var groove: StyleBoxFlat = _box(Color(NIGHT, 0.6), Color.TRANSPARENT, 0, 4)
	groove.content_margin_left = 4
	groove.content_margin_right = 4
	var scroll: VScrollBar = _notes.get_v_scroll_bar()
	scroll.add_theme_stylebox_override("scroll", groove)
	for look: String in ["grabber", "grabber_highlight", "grabber_pressed"]:
		scroll.add_theme_stylebox_override(look, grabber)
	_notes.meta_clicked.connect(func(id: Variant) -> void:
		_unfolded[str(id)] = not _open.get(str(id), false)
		_write_notes())
	panel.add_child(_notes)

	_close = _button("\u00d7", Vector2(1232, 10), Vector2(38, 38), 28)
	_close.pressed.connect(close)
	_pin(_close, 1.0, 0.0)
	var small: Button = _button("\u2013", Vector2(1188, 10), Vector2(38, 38), 24)
	small.pressed.connect(func() -> void: get_window().mode = Window.MODE_MINIMIZED)
	_pin(small, 1.0, 0.0)
	for low: Control in [_dot, _status, _detail, _main_button, _bar, _editor, _again, _skip] as Array[Control]:
		_pin(low, 0.0, 1.0)


## Which edge of a window of this size is held at this point; WINDOW_EDGE_MAX for none.
static func edge_at(point: Vector2, extent: Vector2) -> int:
	var column: int = 0 if point.x < GRIP else 2 if point.x >= extent.x - GRIP else 1
	var row: int = 0 if point.y < GRIP else 2 if point.y >= extent.y - GRIP else 1
	if row == 1:
		return [DisplayServer.WINDOW_EDGE_LEFT, DisplayServer.WINDOW_EDGE_MAX, DisplayServer.WINDOW_EDGE_RIGHT][column]
	if row == 0:
		return [DisplayServer.WINDOW_EDGE_TOP_LEFT, DisplayServer.WINDOW_EDGE_TOP, DisplayServer.WINDOW_EDGE_TOP_RIGHT][column]
	return [DisplayServer.WINDOW_EDGE_BOTTOM_LEFT, DisplayServer.WINDOW_EDGE_BOTTOM, DisplayServer.WINDOW_EDGE_BOTTOM_RIGHT][column]


func _cursor_for(edge: int) -> CursorShape:
	match edge:
		DisplayServer.WINDOW_EDGE_LEFT, DisplayServer.WINDOW_EDGE_RIGHT:
			return CURSOR_HSIZE
		DisplayServer.WINDOW_EDGE_TOP, DisplayServer.WINDOW_EDGE_BOTTOM:
			return CURSOR_VSIZE
		DisplayServer.WINDOW_EDGE_TOP_LEFT, DisplayServer.WINDOW_EDGE_BOTTOM_RIGHT:
			return CURSOR_FDIAGSIZE
		DisplayServer.WINDOW_EDGE_TOP_RIGHT, DisplayServer.WINDOW_EDGE_BOTTOM_LEFT:
			return CURSOR_BDIAGSIZE
	return CURSOR_ARROW


## Keeps what was placed for BASE at its distance from the right (1) or lower (1) edge.
func _pin(control: Control, across: float, down: float) -> void:
	var place: Rect2 = Rect2(control.offset_left, control.offset_top, control.offset_right - control.offset_left, control.offset_bottom - control.offset_top)
	place.position -= BASE * Vector2(across, down)
	# The far side first: a near anchor beyond it would be held back.
	control.set_anchor_and_offset(SIDE_RIGHT, across, place.end.x)
	control.set_anchor_and_offset(SIDE_LEFT, across, place.position.x)
	control.set_anchor_and_offset(SIDE_BOTTOM, down, place.end.y)
	control.set_anchor_and_offset(SIDE_TOP, down, place.position.y)


func _button(text: String, place: Vector2, extent: Vector2, font_size: int) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.position = place
	button.size = extent
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", CREAM)
	button.add_theme_color_override("font_focus_color", CREAM)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", AMBER)
	button.add_theme_color_override("font_disabled_color", Color(CREAM, 0.4))
	button.add_theme_stylebox_override("normal", _box(Color(PLUM_LIGHT, 0.85), EDGE, 1, 9))
	button.add_theme_stylebox_override("hover", _box(Color(0.39, 0.227, 0.4), BRASS, 1, 9))
	button.add_theme_stylebox_override("pressed", _box(Color(0.22, 0.122, 0.251), BRASS, 2, 9))
	button.add_theme_stylebox_override("disabled", _box(Color(PLUM_LIGHT, 0.4), Color(EDGE, 0.5), 1, 9))
	button.add_theme_stylebox_override("focus", _box(Color.TRANSPARENT, Color(AMBER, 0.8), 2, 9))
	add_child(button)
	return button


func _label(place: Vector2, extent: Vector2, font: Font, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.position = place
	label.size = extent
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(label)
	return label


func _shade(label: Label) -> void:
	label.add_theme_color_override("font_shadow_color", Color(0.05, 0.02, 0.08, 0.55))
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.add_theme_constant_override("shadow_outline_size", 9)


func _box(fill: Color, edge: Color, width: int, corner: int) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(width)
	box.set_corner_radius_all(corner)
	box.corner_detail = 10
	return box


func _material(path: String) -> ShaderMaterial:
	var material_made: ShaderMaterial = ShaderMaterial.new()
	material_made.shader = load(path)
	return material_made


func _load_font(file: String) -> FontFile:
	var font: FontFile = FontFile.new()
	# The public launcher carries them along, see dev/publiclauncher.sh.
	font.data = FileAccess.get_file_as_bytes("res://fonts/" + file if FileAccess.file_exists("res://fonts/" + file)
			else ProjectSettings.globalize_path("res://").path_join("../assets/fonts/im_fell_english").simplify_path().path_join(file))
	return font


func _time_of_day() -> String:
	var hour: int = Time.get_datetime_dict_from_system().hour
	var now: String = "morning" if hour >= 5 and hour < 10 else "day" if hour >= 10 and hour < 17 \
			else "sunset" if hour >= 17 and hour < 21 else "night"
	return _argument("--time", now)


func _own_arguments() -> PackedStringArray:
	var arguments: PackedStringArray = [] if OS.has_feature("template") \
			else ["--path", ProjectSettings.globalize_path("res://").trim_suffix("/")]
	if not OS.get_cmdline_user_args().is_empty():
		arguments.append("--")
		arguments.append_array(OS.get_cmdline_user_args())
	return arguments


func _argument(name: String, fallback: String) -> String:
	var given: PackedStringArray = OS.get_cmdline_user_args()
	var at: int = given.find(name)
	return given[at + 1] if at >= 0 and at + 1 < given.size() else fallback


# ---- Words

static func _amount(count: int, one: String, many: String = "") -> String:
	return "%d %s" % [count, one if count == 1 else many if not many.is_empty() else one + "s"]


static func _megabytes(bytes: int) -> String:
	return "%.1f MB" % (bytes / 1048576.0) if bytes < 10485760 else "%d MB" % roundi(bytes / 1048576.0)


static func _some(files: PackedStringArray) -> String:
	if files.size() <= 2:
		return ", ".join(files)
	return "%s and %d more" % [files[0], files.size() - 1]


static func _first_line(text: String) -> String:
	for line: String in text.split("\n", false):
		if not line.strip_edges().is_empty():
			return line.strip_edges().left(140).trim_suffix(".") + "."
	return "Something went wrong."

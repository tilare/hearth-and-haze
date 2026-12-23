class_name SettingsPage
extends CenterContainer
## The settings in five tabs. Every row is built from the list in Settings, so a new setting
## needs nothing here. Pointing at a row explains it at the bottom; what cannot be changed right
## now is pale and says why.

const TITLE_WIDTH: float = 330.0
const VALUE_WIDTH: float = 80.0
const ROW_HEIGHT: float = 44.0
const PALE: Color = Color(1.0, 1.0, 1.0, 0.6)
## A picture that may be gone afterwards has to be confirmed within this time.
const KEEP_SECONDS: float = 10.0
const RISKY: Array[StringName] = [&"window_mode", &"monitor"]
const RESTART: String = "DLSS is installed. Leave the tower and come back, then you can choose it."
const NEXT_START: String = "Frame Generation begins the next time you enter the tower."
const KEYS_HELP: String = "Click a key, then press the new one. If it is taken, the two trade places."

var tab: StringName = Settings.DISPLAY

var _controls: Dictionary[StringName, Control] = {}
var _rows: Dictionary[StringName, Control] = {}
var _values: Dictionary[StringName, Label] = {}
var _pages: Dictionary[StringName, Control] = {}
var _tabs: Dictionary[StringName, Button] = {}
var _keys: Dictionary[StringName, Button] = {}
var _install: Button
## The action that waits for its new key.
var _waiting: StringName = &""
var _risked: StringName = &""
var _before: Variant
var _keep_left: float = 0.0
var _filling: bool = false

@onready var back: Button = %SettingsBack
@onready var _panel: Control = %SettingsPanel
@onready var _tab_row: HBoxContainer = %Tabs
@onready var _body: ScrollContainer = %Body
@onready var _pages_box: VBoxContainer = %Pages
@onready var _help: Label = %Help
@onready var _keep: Control = %Keep
@onready var _keep_text: Label = %KeepText


func _ready() -> void:
	var group: ButtonGroup = ButtonGroup.new()
	for name_of_tab: StringName in Settings.TABS:
		_add_tab(name_of_tab, group)
	for setting: Setting in Settings.all:
		_add_setting(setting)
	_add_install()
	_add_keys()
	(%ResetTab as Button).pressed.connect(func() -> void:
		Settings.reset(tab)
		_say("%s is as it was on the first day." % tab))
	(%KeepYes as Button).pressed.connect(_answer.bind(true))
	(%KeepNo as Button).pressed.connect(_answer.bind(false))
	Settings.changed.connect(func(_key: StringName) -> void: _fill())
	visibility_changed.connect(_on_visibility_changed)
	_keep.hide()
	open_tab(tab)


func _exit_tree() -> void:
	if _risked:
		Settings.put(_risked, _before)


func _process(delta: float) -> void:
	if not _risked:
		return
	_keep_left -= delta
	_keep_text.text = "Can you see this?\nGoing back in %d." % ceili(_keep_left)
	if _keep_left <= 0.0:
		_answer(false)


## Before everything else, because the next key is meant for the waiting action.
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if _risked and event.is_action_pressed("pause"):
		_answer(false)
		get_viewport().set_input_as_handled()
	elif _waiting and event.is_pressed() and (event is InputEventKey or event is InputEventMouseButton):
		get_viewport().set_input_as_handled()
		_take_key(event)


func _unhandled_key_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if not is_visible_in_tree() or _risked or not key.pressed or key.echo:
		return
	if key.physical_keycode == KEY_Q or key.physical_keycode == KEY_E:
		var step: int = 1 if key.physical_keycode == KEY_E else -1
		open_tab(Settings.TABS[posmod(Settings.TABS.find(tab) + step, Settings.TABS.size())])
		get_viewport().set_input_as_handled()


func open_tab(which: StringName) -> void:
	_stop_waiting()
	tab = which
	for other: StringName in _pages:
		_pages[other].visible = other == which
	_tabs[which].button_pressed = true
	_body.scroll_vertical = 0
	_say("")
	_fill()


## The slider, switch or list of a setting.
func control(key: StringName) -> Control:
	return _controls[key]


## The button that shows the key of an action.
func key_button(action: StringName) -> Button:
	return _keys[action]


func _on_visibility_changed() -> void:
	_stop_waiting()
	if _risked:
		_answer(false)
	if is_visible_in_tree():
		Settings.refresh_choices()
		for key: StringName in [&"monitor", &"output_device"]:
			_list_choices(Settings.find(key))
		_say("")
		_fill()


#region Building

func _add_tab(name_of_tab: StringName, group: ButtonGroup) -> void:
	var button: Button = Button.new()
	button.text = name_of_tab
	button.toggle_mode = true
	button.button_group = group
	button.theme_type_variation = &"TabButton"
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 46.0
	button.pressed.connect(open_tab.bind(name_of_tab))
	_tab_row.add_child(button)
	# Between the two keys at the ends.
	_tab_row.move_child(button, _tab_row.get_child_count() - 2)
	_tabs[name_of_tab] = button
	var page: VBoxContainer = VBoxContainer.new()
	page.add_theme_constant_override("separation", 2)
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pages_box.add_child(page)
	_pages[name_of_tab] = page


func _add_setting(setting: Setting) -> void:
	var row: HBoxContainer = _add_row(_pages[setting.tab], setting.title)
	var key: StringName = setting.key
	match setting.kind:
		Setting.Kind.SWITCH:
			var switch: CheckButton = CheckButton.new()
			switch.toggled.connect(func(on: bool) -> void: _choose(key, on))
			_controls[key] = switch
			var gap: Control = Control.new()
			gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(gap)
		Setting.Kind.SLIDER:
			var slider: HSlider = HSlider.new()
			slider.min_value = setting.low
			slider.max_value = setting.high
			slider.step = setting.step
			slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			slider.value_changed.connect(func(value: float) -> void: _choose(key, value))
			_controls[key] = slider
		Setting.Kind.CHOICE:
			var list: OptionButton = OptionButton.new()
			list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			list.clip_text = true
			list.item_selected.connect(func(index: int) -> void: _choose(key, setting.choices[index][0]))
			_controls[key] = list
			_list_choices(setting)
	row.add_child(_controls[key])
	if setting.kind == Setting.Kind.SLIDER:
		var number: Label = Label.new()
		number.custom_minimum_size.x = VALUE_WIDTH
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(number)
		_values[key] = number
	_rows[key] = row
	_explain(row, _controls[key], func() -> String:
		var problem: String = _problem(key)
		if key == &"frame_generation" and Graphics.frames_wait():
			return NEXT_START
		return problem if problem else setting.help)


func _add_install() -> void:
	var page: Node = _pages[Settings.GRAPHICS]
	var row: HBoxContainer = _add_row(page, "NVIDIA's files")
	page.move_child(row, _rows[&"upscaler"].get_index() + 1)
	_install = Button.new()
	_install.text = "Install DLSS"
	_install.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_install.pressed.connect(_open_installer)
	row.add_child(_install)
	_rows[&"install"] = row
	_explain(row, _install, func() -> String:
		return RESTART if Graphics.is_installed else "DLSS belongs to NVIDIA. This shows their license, and downloads it from them once you accept.")


func _add_keys() -> void:
	var page: Node = _pages[Settings.CONTROLS]
	var title: Label = Label.new()
	title.text = "Keys"
	title.theme_type_variation = &"SectionLabel"
	page.add_child(title)
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 48)
	grid.add_theme_constant_override("v_separation", 4)
	page.add_child(grid)
	for action: StringName in Settings.ACTIONS:
		var row: HBoxContainer = _add_row(grid, Settings.ACTIONS[action], 0.0)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		(row.get_child(0) as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var button: Button = Button.new()
		button.custom_minimum_size.x = 170.0
		button.pressed.connect(_wait_for_key.bind(action))
		row.add_child(button)
		_keys[action] = button
		_explain(row, button, func() -> String: return KEYS_HELP)
	var fixed: Label = Label.new()
	fixed.text = "Esc, F1, the wheel and the lute's 1 to 8 stay where they are."
	fixed.modulate = PALE
	page.add_child(fixed)


func _add_row(page: Node, title: String, width: float = TITLE_WIDTH) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.custom_minimum_size.y = ROW_HEIGHT
	row.add_theme_constant_override("separation", 14)
	var label: Label = Label.new()
	label.text = title
	label.custom_minimum_size.x = width
	row.add_child(label)
	page.add_child(row)
	return row


func _explain(row: Control, handle: Control, text: Callable) -> void:
	var tell: Callable = func() -> void:
		if not _waiting:
			_say(text.call())
	row.mouse_entered.connect(tell)
	handle.focus_entered.connect(tell)


func _list_choices(setting: Setting) -> void:
	var list: OptionButton = _controls[setting.key] as OptionButton
	list.clear()
	for choice: Array in setting.choices:
		list.add_item(choice[1])

#endregion

#region Showing and changing

func _say(text: String) -> void:
	_help.text = text if text else "Point at something to read what it does."


func _fill() -> void:
	if not is_visible_in_tree():
		return
	_filling = true
	for setting: Setting in Settings.all:
		var value: Variant = Settings.value_of(setting.key)
		var is_stuck: bool = not _problem(setting.key).is_empty()
		_rows[setting.key].modulate = PALE if is_stuck else Color.WHITE
		match setting.kind:
			Setting.Kind.SWITCH:
				var switch: CheckButton = _controls[setting.key] as CheckButton
				switch.set_pressed_no_signal(value)
				switch.disabled = is_stuck
			Setting.Kind.SLIDER:
				var slider: HSlider = _controls[setting.key] as HSlider
				slider.set_value_no_signal(value)
				slider.editable = not is_stuck
				_values[setting.key].text = setting.describe(value)
			Setting.Kind.CHOICE:
				var list: OptionButton = _controls[setting.key] as OptionButton
				var index: int = setting.choices.find_custom(func(choice: Array) -> bool: return choice[0] == value)
				# A screen or device that is gone: the first one is what is used instead.
				list.select(maxi(index, 0))
				list.disabled = is_stuck
	var presets: OptionButton = _controls[&"quality"] as OptionButton
	presets.set_item_disabled(_index_of(&"quality", Settings.Quality.CUSTOM), true)
	var upscalers: OptionButton = _controls[&"upscaler"] as OptionButton
	var dlss: int = _index_of(&"upscaler", Settings.Upscaler.DLSS)
	upscalers.set_item_disabled(dlss, not Graphics.has_dlss())
	upscalers.set_item_tooltip(dlss, Graphics.dlss_problem())
	# Frame Generation keeps it on, whatever was chosen.
	var reflex: OptionButton = _controls[&"reflex"] as OptionButton
	reflex.set_item_disabled(0, Graphics.makes_frames())
	if Graphics.makes_frames():
		reflex.select(maxi(Settings.reflex, 1))
	_rows[&"install"].visible = Graphics.can_install_dlss()
	_install.disabled = Graphics.is_installed
	# Both never matter at once, and there is room for one.
	_rows[&"frame_generation"].visible = not _rows[&"install"].visible
	for action: StringName in _keys:
		_keys[action].text = "Press a key" if action == _waiting else KeyNames.of_action(action)
	_filling = false


func _index_of(key: StringName, value: int) -> int:
	return Settings.find(key).choices.find_custom(func(choice: Array) -> bool: return choice[0] == value)


## Why a setting does nothing at the moment.
func _problem(key: StringName) -> String:
	match key:
		&"monitor":
			return "There is only one screen." if DisplayServer.get_screen_count() < 2 else ""
		&"window_height":
			return "Only in a window." if Settings.value_of(&"window_mode") != Settings.WindowMode.WINDOW else ""
		&"vsync":
			return "Frame Generation needs this to be off." if Graphics.makes_frames() else ""
		&"reflex":
			return "" if Graphics.has_reflex() else "Reflex needs an NVIDIA card."
		&"frame_generation":
			return Graphics.frames_problem()
		&"upscale_quality":
			return "Upscaling is off." if Settings.upscaler == Settings.Upscaler.OFF else ""
		&"sharpness":
			return "Only FSR 2 needs this." if Graphics.upscaler() != Settings.Upscaler.FSR2 else ""
		&"antialiasing":
			return "Upscaling smooths edges by itself." if Settings.upscaler != Settings.Upscaler.OFF else ""
	return ""


func _choose(key: StringName, value: Variant) -> void:
	if _filling:
		return
	var before: Variant = Settings.value_of(key)
	Settings.put(key, value)
	if key == &"upscaler" and Graphics.dlss_problem():
		_say(Graphics.dlss_problem())
	if key == &"frame_generation" and Graphics.frames_wait():
		_say(NEXT_START)
	if key in RISKY and value != before:
		_risked = key
		_before = before
		_keep_left = KEEP_SECONDS
		_panel.hide()
		_keep.show()
		(%KeepNo as Button).grab_focus()


func _answer(is_kept: bool) -> void:
	var key: StringName = _risked
	_risked = &""
	_keep.hide()
	_panel.show()
	if not is_kept:
		Settings.put(key, _before)
	if is_visible_in_tree():
		_controls[key].grab_focus()


func _wait_for_key(action: StringName) -> void:
	_waiting = action
	_say("Press the new key for \"%s\". Esc leaves it as it is." % Settings.ACTIONS[action])
	_fill()


func _stop_waiting() -> void:
	if _waiting:
		_waiting = &""
		_fill()


func _take_key(event: InputEvent) -> void:
	var action: StringName = _waiting
	if event.is_action("pause"):
		_stop_waiting()
		_say(KEYS_HELP)
	elif not Settings.can_bind(event):
		_say("%s has a meaning of its own. Another one, please." % KeyNames.of_event(event))
	else:
		_waiting = &""
		Settings.bind(action, event)
		_say("\"%s\" is on %s now." % [Settings.ACTIONS[action], KeyNames.of_action(action)])
		_fill()


## The add-on's own dialog: it shows NVIDIA's license, checks it, and downloads only after it was
## accepted there.
func _open_installer() -> void:
	var dialog: ConfirmationDialog = (load(Graphics.DLSS_DIALOG) as GDScript).new()
	# Two long licenses have to fit.
	dialog.theme = preload("res://ui/theme.tres").duplicate()
	dialog.theme.default_font_size = 17
	add_child(dialog)
	dialog.connect(&"finished", func(is_done: bool, message: String) -> void:
		Graphics.is_installed = Graphics.is_installed or is_done
		# The license was read and accepted; what happens next stands on the page.
		if is_done:
			dialog.hide()
		_say(RESTART if is_done else "That did not work: %s" % message)
		_fill())
	dialog.visibility_changed.connect(func() -> void:
		if not dialog.visible:
			dialog.queue_free())
	dialog.popup_centered()

#endregion

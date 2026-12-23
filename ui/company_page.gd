class_name CompanyPage
extends PanelContainer
## Opening the tower to others, visiting theirs, and who is here.

const WELCOME: String = "Up to four wizards fit in one tower. Friends need Steam running, and the code."

@onready var back: Button = %CompanyBack
@onready var _alone: Control = %Alone
@onready var _busy: Control = %Busy
@onready var _busy_line: Label = %BusyLine
@onready var _together: Control = %Together
@onready var _code_row: Control = %CodeRow
@onready var _code: Label = %Code
@onready var _copy: Button = %Copy
@onready var _where: Label = %Where
@onready var _list: VBoxContainer = %List
@onready var _leave: Button = %LeaveCompany
@onready var _typed: LineEdit = %Typed
@onready var _visit: Button = %Visit
@onready var _status: Label = %Status


func _ready() -> void:
	(%Open as Button).pressed.connect(Party.open_tower)
	(%Cancel as Button).pressed.connect(Party.leave)
	_leave.pressed.connect(Party.leave)
	_visit.pressed.connect(_go)
	_typed.text_submitted.connect(func(_text: String) -> void: _go())
	_typed.text_changed.connect(_tidy)
	_copy.pressed.connect(func() -> void:
		DisplayServer.clipboard_set(Party.code)
		_status.text = "Copied.")
	Party.changed.connect(_refresh)
	Party.told.connect(func(text: String) -> void: _status.text = text)
	_status.text = WELCOME
	_tidy("")
	_refresh()


## What the keyboard starts on.
func first_button() -> Button:
	return %Open as Button if _alone.visible else _leave if _together.visible else %Cancel as Button


func _tidy(text: String) -> void:
	var tidy: String = Party.tidy_code(text)
	if tidy != text:
		_typed.text = tidy
		_typed.caret_column = tidy.length()
	_visit.disabled = tidy.length() != Party.CODE_LENGTH


func _go() -> void:
	if not _visit.disabled:
		_status.text = ""
		Party.visit(_typed.text)


func _refresh() -> void:
	var stage: Party.Stage = Party.stage
	if stage != Party.Stage.ALONE and _status.text == WELCOME:
		_status.text = ""
	elif stage == Party.Stage.ALONE and not _status.text:
		_status.text = WELCOME
	_alone.visible = stage == Party.Stage.ALONE
	_together.visible = Party.is_connected_up()
	_busy.visible = not _alone.visible and not _together.visible
	(%Cancel as Button).visible = stage != Party.Stage.LEAVING
	match stage:
		Party.Stage.OPENING:
			_busy_line.text = "Propping the door open..."
		Party.Stage.SEARCHING:
			_busy_line.text = "Looking for the tower with the code %s..." % Party.code
		Party.Stage.ENTERING:
			_busy_line.text = "Knocking..."
		Party.Stage.LEAVING:
			_busy_line.text = "Down the stairs..."
	if not _together.visible:
		return
	var hosting: bool = stage == Party.Stage.HOSTING
	if hosting and Party.members.size() < 2:
		_status.text = "The tower is open. Give this code to your friends."
	_code_row.visible = hosting
	_code.text = Party.code
	_where.text = "Your tower" if hosting else "The tower of %s" % Party.members[Party.HOST]["name"]
	_leave.text = "Close the tower" if hosting else "Go home"
	_show_members(hosting)


func _show_members(hosting: bool) -> void:
	for row: Node in _list.get_children():
		_list.remove_child(row)
		row.queue_free()
	for id: int in Party.members:
		var row: HBoxContainer = HBoxContainer.new()
		var called: Label = Label.new()
		called.text = Party.members[id]["name"]
		if id == Party.own_id():
			called.text += "  (you)"
		called.custom_minimum_size.y = 44.0
		called.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		called.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(called)
		if hosting and id != Party.HOST:
			var out: Button = Button.new()
			out.text = "Show out"
			out.pressed.connect(Party.show_out.bind(id))
			row.add_child(out)
		_list.add_child(row)

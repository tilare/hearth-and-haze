class_name Setting
extends RefCounted
## One line of the settings page: what it is called, which values it may have, and where it is
## saved. The list of all of them is in Settings; the page, saving and resetting follow from it.

enum Kind { SLIDER, SWITCH, CHOICE }

var key: StringName
var tab: StringName
## Section in settings.cfg.
var section: String
var kind: Kind
var title: String
## Shown at the bottom of the page while it is pointed at.
var help: String
var fallback: Variant
var low: float = 0.0
var high: float = 1.0
var step: float = 0.05
## How the number beside a slider is written, after it was multiplied by "factor".
var format: String = "%d%%"
var factor: float = 100.0
## [value, name] each.
var choices: Array[Array] = []
## Choices that depend on this computer; whatever is saved is believed.
var is_open: bool = false


func _init(p_key: StringName, p_tab: StringName, p_section: String, p_title: String, p_fallback: Variant, p_help: String) -> void:
	key = p_key
	tab = p_tab
	section = p_section
	title = p_title
	fallback = p_fallback
	help = p_help
	kind = Kind.SWITCH if fallback is bool else Kind.SLIDER


func between(p_low: float, p_high: float, p_step: float, p_format: String = "%d%%", p_factor: float = 100.0) -> Setting:
	low = p_low
	high = p_high
	step = p_step
	format = p_format
	factor = p_factor
	return self


func from(p_choices: Array[Array], p_is_open: bool = false) -> Setting:
	kind = Kind.CHOICE
	choices = p_choices
	is_open = p_is_open
	return self


## The nearest allowed value. Whatever makes no sense becomes the fallback.
func fit(value: Variant) -> Variant:
	match kind:
		Kind.SWITCH:
			return value if value is bool else fallback
		Kind.SLIDER:
			return clampf(float(value), low, high) if value is float or value is int else fallback
	if typeof(value) != typeof(fallback):
		return fallback
	if is_open or choices.any(func(choice: Array) -> bool: return choice[0] == value):
		return value
	return fallback


func describe(value: float) -> String:
	return format % snappedf(value * factor, 0.01)

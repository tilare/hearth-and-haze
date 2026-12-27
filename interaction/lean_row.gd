class_name LeanRow
extends RefCounted
## One row of the list beside a close-up: what it is about, and what is chosen in it.

var title: String
var value: String
var index: int
var count: int
## Chosen, but not yet as things are, such as a hat that is only being tried on.
var is_pending: bool


func _init(p_title: String, p_value: String, p_index: int, p_count: int, p_is_pending: bool = false) -> void:
	title = p_title
	value = p_value
	index = p_index
	count = p_count
	is_pending = p_is_pending

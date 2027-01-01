class_name RecordSleeve
extends Node3D
## One sleeve in the crate, colored and titled for its record. Stands on its origin.

@onready var _cover: MeshInstance3D = %Cover
@onready var _emblem: MeshInstance3D = %Emblem
## What the record is about, in relief on the medal.
@onready var _picture: MeshInstance3D = %Picture
@onready var _title: Label3D = %Title
@onready var _style: Label3D = %Style


func show_record(record: RecordData) -> void:
	_title.text = record.title
	_style.text = record.style
	_picture.mesh = record.picture
	_paint(_cover, record.label_color.lerp(Color("2a1c30"), 0.35))
	_paint(_emblem, record.label_color.lightened(0.25))


func _paint(mesh: MeshInstance3D, color: Color) -> void:
	var material: ShaderMaterial = mesh.material_override.duplicate() as ShaderMaterial
	material.set_shader_parameter("albedo", color)
	mesh.material_override = material

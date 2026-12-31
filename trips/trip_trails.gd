class_name TripTrails
extends CompositorEffect
## Bright lights leave colored trails across the view as the head turns.
## Runs on the rendering thread, in a small compute shader.

const SHADER_PATH: String = "res://trips/trip_trails.glsl"
const CONTEXT: StringName = &"trip_trails"
const TRAIL: StringName = &"trail"
const GROUP_SIZE: int = 8
## Per second: how far the color turns, and how fast it is gone.
const HUE: float = 3.4
const FADE: float = 2.1
const FADE_SHORT: float = 3.6
## While the head turns fast, strong trails would wrap around the whole view: they are gone this many
## times sooner then, and this much of them is left.
const HURRY_FADE: float = 2.6
const HURRY_LEFT: float = 0.6
## Up to the first strength trails are weak enough to stay as they are.
const HURRY_FROM: Vector2 = Vector2(0.6, 0.85)

var strength: float = 0.0
## Whether the light changes its color on the way.
var turns: bool = true
## How fast the head turns, 0 to 1.
var hurry: float = 0.0
var frame_seconds: float = 0.016

var _device: RenderingDevice
var _shader: RID
var _pipeline: RID


func _init() -> void:
	effect_callback_type = EFFECT_CALLBACK_TYPE_POST_TRANSPARENT
	access_resolved_color = true
	enabled = false
	RenderingServer.call_on_render_thread(_prepare)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and _shader.is_valid():
		# The pipeline goes with it.
		_device.free_rid(_shader)


func _prepare() -> void:
	_device = RenderingServer.get_rendering_device()
	if not _device:
		return
	var file: RDShaderFile = load(SHADER_PATH) as RDShaderFile
	_shader = _device.shader_create_from_spirv(file.get_spirv())
	_pipeline = _device.compute_pipeline_create(_shader)


func _render_callback(_type: int, render_data: RenderData) -> void:
	if not _pipeline.is_valid():
		return
	var buffers: RenderSceneBuffersRD = render_data.get_render_scene_buffers() as RenderSceneBuffersRD
	var size: Vector2i = buffers.get_internal_size()
	if size.x == 0 or size.y == 0:
		return
	if not buffers.has_texture(CONTEXT, TRAIL):
		var usage: int = RenderingDevice.TEXTURE_USAGE_STORAGE_BIT | RenderingDevice.TEXTURE_USAGE_CAN_COPY_TO_BIT
		buffers.create_texture(CONTEXT, TRAIL, RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT, usage,
				RenderingDevice.TEXTURE_SAMPLES_1, size, 1, 1, true, false)
		_device.texture_clear(buffers.get_texture(CONTEXT, TRAIL), Color(0.0, 0.0, 0.0, 0.0), 0, 1, 0, 1)

	var set_rid: RID = UniformSetCacheRD.get_cache(_shader, 0, [
		_image(0, buffers.get_color_layer(0)), _image(1, buffers.get_texture_slice(CONTEXT, TRAIL, 0, 0, 1, 1))])
	var held_back: float = hurry * smoothstep(HURRY_FROM.x, HURRY_FROM.y, strength)
	var fade: float = (FADE if turns else FADE_SHORT) * lerpf(1.0, HURRY_FADE, held_back)
	var settings: PackedByteArray = PackedFloat32Array([size.x, size.y, strength * lerpf(1.0, HURRY_LEFT, held_back), frame_seconds,
			HUE if turns else 0.0, fade, 0.0, 0.0]).to_byte_array()
	var list: int = _device.compute_list_begin()
	_device.compute_list_bind_compute_pipeline(list, _pipeline)
	_device.compute_list_bind_uniform_set(list, set_rid, 0)
	_device.compute_list_set_push_constant(list, settings, settings.size())
	_device.compute_list_dispatch(list, ceili(float(size.x) / GROUP_SIZE), ceili(float(size.y) / GROUP_SIZE), 1)
	_device.compute_list_end()


func _image(binding: int, texture: RID) -> RDUniform:
	var uniform: RDUniform = RDUniform.new()
	uniform.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
	uniform.binding = binding
	uniform.add_id(texture)
	return uniform

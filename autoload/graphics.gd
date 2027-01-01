class_name Graphics
extends RefCounted
## What the graphics settings mean to the renderer, and the presets made of them.
## Room, mirror, smoke and breakthrough ask here; the values themselves are in Settings.

## The single settings a preset consists of.
const DETAILS: Array[StringName] = [
	&"antialiasing", &"shadows", &"bounce", &"corners", &"reflections", &"haze", &"smoke", &"mirror",
]
## High and Max Beauty are what the game was made and measured with.
const PRESETS: Dictionary[int, Array] = {
	2: [1, 0, 1, 0, false, 1, 0, 0],
	3: [2, 1, 1, 1, false, 1, 1, 1],
	0: [2, 2, 2, 1, false, 2, 2, 2],
	1: [3, 3, 3, 2, true, 3, 3, 1],
}
const CUSTOM: int = 4
const MSAA: Array[Viewport.MSAA] = [
	Viewport.MSAA_DISABLED, Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X, Viewport.MSAA_8X,
]
const SHADOW_SIZES: Array[int] = [2048, 4096, 4096, 4096]
const SHADOW_FILTERS: Array[RenderingServer.ShadowQuality] = [
	RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW,
	RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_HIGH,
]
const BOUNCE_RAYS: Array[RenderingServer.EnvironmentSDFGIRayCount] = [
	RenderingServer.ENV_SDFGI_RAY_COUNT_8, RenderingServer.ENV_SDFGI_RAY_COUNT_8,
	RenderingServer.ENV_SDFGI_RAY_COUNT_16, RenderingServer.ENV_SDFGI_RAY_COUNT_64,
]
const HAZE_CELLS: Array[Vector2i] = [Vector2i(64, 48), Vector2i(64, 48), Vector2i(96, 64), Vector2i(160, 128)]
## Share of the steps that smoke and flames are walked through with.
const VOLUME_DETAIL: Array[float] = [0.5, 0.7, 1.0, 1.0]
const PASSAGE_STEPS: Array[int] = [34, 44, 54, 80]
const MIRROR_SCALE: Array[float] = [0.5, 0.7, 1.0]
## Share of the window's width and height that is really drawn, per upscaling quality.
const RENDER_SCALE: Array[float] = [1.0, 0.667, 0.588, 0.5]

## Pictures shown per picture drawn with Frame Generation. More is possible from the 50 series on,
## but nobody has looked at that.
const FRAMES: int = 2
const DLSS: StringName = &"LatencyUpscaling"
const DLSS_DIALOG: String = "res://addons/latency_upscaling/nvidia_runtime_dialog.gd"
## Where the add-on looks for NVIDIA's files in an exported game: beside its own library.
const DLSS_FOLDER: String = "nvidia"

## NVIDIA's files arrived since the start; they are used from the next one on.
static var is_installed: bool = false


static func preset(quality: int) -> Dictionary[StringName, Variant]:
	var values: Dictionary[StringName, Variant] = {}
	for index: int in DETAILS.size():
		values[DETAILS[index]] = PRESETS[quality][index]
	return values


## Which preset these values are, or CUSTOM.
static func preset_of(values: Dictionary[StringName, Variant]) -> int:
	for quality: int in PRESETS:
		var wanted: Dictionary[StringName, Variant] = preset(quality)
		if DETAILS.all(func(key: StringName) -> bool: return values[key] == wanted[key]):
			return quality
	return CUSTOM


static func apply(environment: Environment, view: Viewport) -> void:
	environment.sdfgi_enabled = Settings.bounce > 0
	environment.ssao_enabled = Settings.corners > 0
	environment.ssil_enabled = Settings.corners > 1
	environment.ssr_enabled = Settings.reflections
	environment.volumetric_fog_enabled = Settings.haze > 0
	RenderingServer.gi_set_use_half_resolution(Settings.bounce < 3)
	RenderingServer.environment_set_sdfgi_ray_count(BOUNCE_RAYS[Settings.bounce])
	var cells: Vector2i = HAZE_CELLS[Settings.haze]
	RenderingServer.environment_set_volumetric_fog_volume_size(cells.x, cells.y)
	RenderingServer.directional_shadow_atlas_set_size(SHADOW_SIZES[Settings.shadows], true)
	RenderingServer.directional_soft_shadow_filter_set_quality(SHADOW_FILTERS[Settings.shadows])
	RenderingServer.positional_soft_shadow_filter_set_quality(SHADOW_FILTERS[Settings.shadows])
	RenderingServer.global_shader_parameter_set(&"volume_detail", VOLUME_DETAIL[Settings.smoke])
	view.positional_shadow_atlas_size = SHADOW_SIZES[Settings.shadows]
	apply_upscaler(view)


## The upscaler that really runs: without DLSS, whoever chose it gets FSR 2.
static func upscaler() -> Settings.Upscaler:
	if Settings.upscaler == Settings.Upscaler.DLSS and not has_dlss():
		return Settings.Upscaler.FSR2
	return Settings.upscaler


## Has to happen before the first 3D camera is there: the add-on starts with that, and would later give back
## the viewport as it found it.
static func apply_upscaler(view: Viewport) -> void:
	var running: Settings.Upscaler = upscaler()
	# The add-on borrows the viewport while it works, and has to give it back first.
	var add_on: Object = _add_on()
	if add_on:
		add_on.set(&"dlss_quality", Settings.upscale_quality + 1)
		add_on.set(&"dlss_enabled", running == Settings.Upscaler.DLSS)
	# Both upscalers smooth edges by themselves.
	var smooth: bool = running != Settings.Upscaler.OFF
	view.msaa_3d = Viewport.MSAA_DISABLED if smooth else MSAA[Settings.antialiasing]
	view.screen_space_aa = (Viewport.SCREEN_SPACE_AA_SMAA if Settings.antialiasing == 1 and not smooth
			else Viewport.SCREEN_SPACE_AA_DISABLED)
	if running == Settings.Upscaler.DLSS:
		return
	view.fsr_sharpness = 2.0 * (1.0 - Settings.sharpness)
	view.scaling_3d_mode = (Viewport.SCALING_3D_MODE_FSR2 if running == Settings.Upscaler.FSR2
			else Viewport.SCALING_3D_MODE_BILINEAR)
	view.scaling_3d_scale = RENDER_SCALE[Settings.upscale_quality] if smooth else 1.0


## The frame limit, together with Reflex and Frame Generation. While Reflex runs, the limit has to
## be its own, or it cannot tell when to begin a frame.
static func apply_pace(limit: int) -> void:
	var add_on: Object = _add_on()
	var with_reflex: bool = has_reflex() and (Settings.reflex > 0 or makes_frames())
	if add_on:
		add_on.set(&"frame_generation", int(makes_frames()))
		add_on.set(&"mfg_multiplier", FRAMES)
		add_on.set(&"reflex_mode", maxi(Settings.reflex, 1) if with_reflex else 0)
		add_on.set(&"reflex_fps_limit", float(limit) if with_reflex else 0.0)
	Engine.max_fps = 0 if with_reflex else limit


static func has_reflex() -> bool:
	var add_on: Object = _add_on()
	return add_on != null and bool(add_on.call(&"is_reflex_supported"))


## Whether Frame Generation is chosen and was prepared when the game started.
static func makes_frames() -> bool:
	return (Settings.frame_generation and Settings.upscaler == Settings.Upscaler.DLSS and has_dlss()
			and bool(_frames_status().get("available", false)))


## How many pictures reach the screen for each one that is really drawn.
static func shown_per_frame() -> int:
	return FRAMES if makes_frames() and bool(_add_on().call(&"is_frame_generation_active")) else 1


## Why Frame Generation cannot be chosen, or nothing if it can.
static func frames_problem() -> String:
	if not has_dlss() or not bool(_add_on().call(&"is_frame_generation_supported")):
		return "Frame Generation needs DLSS and an RTX card of the 40 series or newer."
	return "" if Settings.upscaler == Settings.Upscaler.DLSS else "Only together with DLSS."


## Chosen, but too late for this time.
static func frames_wait() -> bool:
	return Settings.frame_generation and not frames_problem() and not makes_frames()


static func has_dlss() -> bool:
	var add_on: Object = _add_on()
	return add_on != null and bool(add_on.call(&"is_dlss_supported"))


## Whether everything is there for DLSS except NVIDIA's own files.
static func can_install_dlss() -> bool:
	if has_dlss() or _add_on() == null:
		return false
	var dlss: Dictionary = _dlss_status()
	return (RenderingServer.get_video_adapter_vendor() == "NVIDIA" and bool(dlss.get("tensor_core_hint", false))
			and not (dlss.get("runtime_missing", []) as Array).is_empty())


## The folder NVIDIA's files go into in an exported game, or nothing for the add-on's usual one.
static func dlss_target() -> String:
	return OS.get_executable_path().get_base_dir().path_join(DLSS_FOLDER) if OS.has_feature("template") else ""


## Why DLSS cannot be chosen, or nothing if it can.
static func dlss_problem() -> String:
	if has_dlss():
		return ""
	if is_installed:
		return "DLSS is there from the next start on."
	if can_install_dlss():
		return "DLSS needs NVIDIA's own files once: see \"Install DLSS\"."
	if _add_on() == null or RenderingServer.get_video_adapter_vendor() != "NVIDIA":
		return "DLSS needs an NVIDIA RTX card. FSR 2 works on every card."
	return "DLSS cannot run here: %s" % _dlss_status().get("reason", "the card is too old")


static func _dlss_status() -> Dictionary:
	var status: Dictionary = _add_on().call(&"get_status")
	return (status.get("upscaling", {}) as Dictionary).get("dlss", {})


static func _frames_status() -> Dictionary:
	var status: Dictionary = _add_on().call(&"get_status")
	return (status.get("upscaling", {}) as Dictionary).get("frame_generation", {})


static func _add_on() -> Object:
	return Engine.get_singleton(DLSS) if Engine.has_singleton(DLSS) else null

extends Node
## Налаштування (user://settings.cfg).

var quality := 1
var volume := 0.8
var render_scale := 0.8
var shadows := 1
var msaa := 0
var fxaa := false
var draw_dist := 120.0
var fps_limit := 60
var show_fps := false
var autonomy := true
var rot_speed := 1.0
var time_speed := 1.0
var need_rate := 1.0
var rain_on := true
var show_bubbles := true

const PATH := "user://settings.cfg"
const KEYS := ["quality", "volume", "render_scale", "shadows", "msaa", "fxaa", "draw_dist", "fps_limit", "show_fps", "autonomy", "rot_speed", "time_speed", "need_rate", "rain_on", "show_bubbles"]


func load_settings() -> void:
	var cf := ConfigFile.new()
	if cf.load(PATH) != OK:
		return
	for k in KEYS:
		var cur: Variant = get(k)
		set(k, type_convert(cf.get_value("s", k, cur), typeof(cur)))


func save_settings() -> void:
	var cf := ConfigFile.new()
	for k in KEYS:
		cf.set_value("s", k, get(k))
	cf.save(PATH)


func apply_preset(i: int) -> void:
	quality = i
	match i:
		0:
			render_scale = 0.6
			shadows = 0
			msaa = 0
			fxaa = false
			draw_dist = 70.0
		1:
			render_scale = 0.8
			shadows = 1
			msaa = 0
			fxaa = false
			draw_dist = 120.0
		_:
			render_scale = 1.0
			shadows = 2
			msaa = 1
			fxaa = false
			draw_dist = 200.0


func apply(vp: Viewport) -> void:
	vp.scaling_3d_scale = clampf(render_scale, 0.4, 1.0)
	var ms := [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X]
	vp.msaa_3d = ms[clampi(msaa, 0, 2)]
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if fxaa else Viewport.SCREEN_SPACE_AA_DISABLED
	Engine.max_fps = fps_limit
	var sizes := [1024, 2048, 4096]
	RenderingServer.directional_shadow_atlas_set_size(sizes[clampi(shadows, 0, 2)], true)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW if shadows >= 2 else RenderingServer.SHADOW_QUALITY_HARD)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.0001)))

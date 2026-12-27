extends Node3D
class_name DayNightController
## 罪恶都市海岸天空、昼夜光照与热带暴雨粒子控制器（粉金晚霞 -> 霓虹暗夜 -> 倾盆暴雨夜 -> 大西洋日出 -> 迈阿密艳阳）

var world_env: WorldEnvironment = null
var sun_light: DirectionalLight3D = null
var _sky_mat: ProceduralSkyMaterial = null
var _cached_ocean_mat: ShaderMaterial = null
var rain_streaks: CPUParticles3D = null
var rain_splashes: CPUParticles3D = null
var lightning_bolt_mesh: MeshInstance3D = null
var lightning_sky_light: OmniLight3D = null
var _bolt_im: ImmediateMesh = null
var _bolt_mat: StandardMaterial3D = null
var _lightning_flash: float = 0.0
var _lightning_cd: float = 2.5
var _bolt_age: float = -1.0
var _bolt_duration: float = 0.44
var _was_raining: bool = false
var _strike_counter: int = 0
var _pending_thunders: Array[Dictionary] = []

var _last_applied_hour: float = -999.0
var _last_applied_rain: float = -1.0
var _last_applied_flash: float = -1.0
var _last_applied_weather: String = ""
var _last_applied_old_weather: String = ""
var _last_applied_new_weather: String = ""
var _last_applied_weather_interp: float = -1.0
var _last_applied_extra_idx: int = -2
var _applied_preset: String = ""
var _last_vp_width: int = -1
var _indoor_cutscene_active: bool = false
var _indoor_fill_color: Color = Color(0.54, 0.44, 0.38)
var _indoor_fill_energy: float = 0.58
const CULL_ZONES_PATH: String = "res://scripts/data/vc_cull_zones.json"
const MOON_ANGLES: Array[float] = [3.2, 5.0, 7.5, 11.5, 16.5, 23.0, 29.5]
var _moon_size_idx: int = 2
var _cull_cell_size: float = 80.0
var _cull_zones: Array = []
var _cull_cells: Dictionary = {}
var _roof_check_timer: float = 0.0
var _cached_roof_sheltered: bool = false
var _trails_layer: CanvasLayer = null
var _trails_rect: ColorRect = null
var _trails_mat: ShaderMaterial = null


func _ready() -> void:
	_load_cull_zones()
	_setup_environment()
	_setup_rain_particles()
	_setup_lightning_rig()
	_apply_graphics_preset(GameState.graphics_preset)
	_apply_time(GameState.time_of_day, 0.016, true)


func _process(delta: float) -> void:
	if GameState.graphics_preset != _applied_preset:
		_apply_graphics_preset(GameState.graphics_preset)
	_sync_retina_render_scale()
	_update_lightning_and_thunder(delta)
	_apply_time(GameState.time_of_day, delta, false)
	_update_rain_rig(delta)


func _sync_retina_render_scale() -> void:
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var cur_w: int = int(vp.get_visible_rect().size.x)
	if cur_w <= 0 or cur_w == _last_vp_width:
		return
	_last_vp_width = cur_w
	var is_macos: bool = (OS.get_name() == "macOS")
	if is_macos:
		if _applied_preset == "ECO":
			vp.scaling_3d_scale = clampf(1366.0 / float(cur_w), 0.58, 0.85) if cur_w > 1366 else 0.85
		elif _applied_preset == "CINEMA":
			vp.scaling_3d_scale = clampf(1920.0 / float(cur_w), 0.72, 1.0) if cur_w > 1920 else 1.0
		else:
			vp.scaling_3d_scale = clampf(1680.0 / float(cur_w), 0.65, 1.0) if cur_w > 1680 else 1.0
	else:
		if _applied_preset == "ECO" and cur_w > 1600:
			vp.scaling_3d_scale = clampf(1600.0 / float(cur_w), 0.65, 1.0)
		else:
			vp.scaling_3d_scale = 1.0


func _apply_graphics_preset(preset: String) -> void:
	_applied_preset = preset
	_last_vp_width = -1
	if world_env == null or world_env.environment == null or sun_light == null:
		return
	var env: Environment = world_env.environment
	var vp: Viewport = get_viewport()
	var is_macos: bool = (OS.get_name() == "macOS")
	match preset:
		"ECO":
			Engine.max_fps = 40 if is_macos else 60
			env.sdfgi_enabled = false
			env.ssil_enabled = false
			env.ssao_enabled = false
			env.ssr_enabled = false
			env.volumetric_fog_enabled = false
			sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			sun_light.directional_shadow_max_distance = 115.0 if is_macos else 135.0
			sun_light.directional_shadow_blend_splits = false
			if vp != null:
				vp.msaa_3d = Viewport.MSAA_DISABLED
				vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
		"CINEMA":
			Engine.max_fps = 60 if is_macos else 120
			env.sdfgi_enabled = false
			env.ssil_enabled = false
			env.ssao_enabled = true
			env.ssr_enabled = true
			env.ssr_max_steps = 32 if is_macos else 40
			env.volumetric_fog_enabled = true
			sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
			sun_light.directional_shadow_split_1 = 0.08
			sun_light.directional_shadow_split_2 = 0.22
			sun_light.directional_shadow_split_3 = 0.50
			sun_light.directional_shadow_max_distance = 240.0 if is_macos else 280.0
			sun_light.directional_shadow_blend_splits = true
			if vp != null:
				vp.msaa_3d = Viewport.MSAA_2X
				vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
		_:
			Engine.max_fps = 60 if is_macos else 120
			env.sdfgi_enabled = false
			env.ssil_enabled = false
			env.ssao_enabled = true
			env.ssr_enabled = not is_macos
			if not is_macos:
				env.ssr_max_steps = 20
			env.volumetric_fog_enabled = false
			sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			sun_light.directional_shadow_split_1 = 0.18
			sun_light.directional_shadow_max_distance = 145.0 if is_macos else 165.0
			sun_light.directional_shadow_blend_splits = not is_macos
			if vp != null:
				vp.msaa_3d = Viewport.MSAA_DISABLED if is_macos else Viewport.MSAA_2X
				vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	_sync_retina_render_scale()
	apply_custom_graphics_overrides()


func apply_custom_graphics_overrides() -> void:
	if world_env == null or world_env.environment == null or sun_light == null:
		return
	var env: Environment = world_env.environment
	var us: Dictionary = GameState.user_settings
	if us.is_empty():
		return
	env.ssao_enabled = bool(us.get("ssao", env.ssao_enabled))
	var bloom_lvl: int = clampi(int(us.get("bloom_level", 1)), 0, 2)
	env.glow_enabled = (bloom_lvl > 0)
	if bloom_lvl == 1:
		env.glow_intensity = 0.42
	elif bloom_lvl == 2:
		env.glow_intensity = 0.64
	env.adjustment_enabled = true
	env.adjustment_brightness = clampf(float(us.get("brightness", 1.0)), 0.70, 1.35)
	env.adjustment_contrast = clampf(1.07 * float(us.get("contrast", 1.0)), 0.75, 1.45)
	var sh_q: int = clampi(int(us.get("shadow_quality", 1)), 0, 2)
	sun_light.shadow_enabled = true
	if sh_q == 0:
		sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		sun_light.directional_shadow_max_distance = 105.0
	elif sh_q == 1:
		sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		sun_light.directional_shadow_max_distance = 160.0
	else:
		sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		sun_light.directional_shadow_max_distance = 250.0


func _setup_environment() -> void:
	var sky := Sky.new()
	_sky_mat = ProceduralSkyMaterial.new()
	_sky_mat.sky_top_color = Color(0.19, 0.42, 0.78)
	_sky_mat.sky_horizon_color = Color(0.88, 0.58, 0.52)
	_sky_mat.sky_curve = 0.16
	_sky_mat.ground_bottom_color = Color(0.03, 0.12, 0.22)
	_sky_mat.ground_horizon_color = Color(0.56, 0.44, 0.46)
	_sky_mat.ground_curve = 0.12
	_sky_mat.sun_angle_max = 18.0
	_sky_mat.sun_curve = 0.09
	_sky_mat.energy_multiplier = 1.0
	sky.sky_material = _sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.sky_rotation = Vector3(0.0, deg_to_rad(-28.0), 0.0)

	# 电影级 ACES 色调映射（真实摄影级动态范围与高光滚降）
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.94
	env.tonemap_white = 6.5

	# 实时光照与环境光遮蔽（默认关闭极耗电的 SDFGI / SSIL / 全屏 64 步 SSR，保留 2K HDRI 天空光 + SSAO 真实质感）
	env.sdfgi_enabled = false
	env.sdfgi_use_occlusion = false
	env.sdfgi_read_sky_light = true
	env.sdfgi_cascades = 3
	env.sdfgi_min_cell_size = 0.65
	env.sdfgi_energy = 1.0
	env.sdfgi_bounce_feedback = 0.4

	env.ssao_enabled = false
	env.ssao_radius = 1.15
	env.ssao_intensity = 1.65
	env.ssao_power = 1.35
	env.ssao_detail = 0.55
	env.ssao_horizon = 0.08
	env.ssao_sharpness = 0.94

	env.ssil_enabled = false
	env.ssil_radius = 4.0
	env.ssil_intensity = 0.65
	env.ssil_sharpness = 0.92

	# Forward+ 屏幕空间实时反射 (SSR)：默认关闭以大幅降温，按 F3 切影院档时启用
	env.ssr_enabled = false
	env.ssr_max_steps = 32
	env.ssr_fade_in = 0.12
	env.ssr_fade_out = 1.80
	env.ssr_depth_tolerance = 0.35

	# 克制电影级光学泛光（仅真实高亮度光源泛晕，不糊屏）
	env.glow_enabled = true
	env.glow_normalized = true
	env.glow_intensity = 0.42
	env.glow_strength = 0.86
	env.glow_bloom = 0.08
	env.glow_hdr_threshold = 1.15
	env.glow_hdr_scale = 1.8
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT

	# 热带海岸空气透视 + 克制电影级体积光雾（保留清澈绚丽晚霞云层，不泛白糊屏）
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_density = 0.00024
	env.fog_aerial_perspective = 0.38
	env.fog_sky_affect = 0.10

	env.volumetric_fog_enabled = false
	env.volumetric_fog_density = 0.00075
	env.volumetric_fog_albedo = Color(0.95, 0.84, 0.76)
	env.volumetric_fog_anisotropy = 0.58
	env.volumetric_fog_length = 200.0
	env.volumetric_fog_detail_spread = 2.0
	env.volumetric_fog_sky_affect = 0.06

	# 胶片级对比度与色彩微调
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = 1.07
	env.adjustment_saturation = 1.04

	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.82
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY

	world_env = WorldEnvironment.new()
	world_env.name = "ViceCityEnvironment"
	world_env.environment = env
	add_child(world_env)

	_trails_layer = CanvasLayer.new()
	_trails_layer.name = "TimecycTrailsLayer"
	_trails_layer.layer = 1
	add_child(_trails_layer)
	_trails_rect = ColorRect.new()
	_trails_rect.name = "TrailsTintOverlay"
	_trails_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_trails_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tr_sh := Shader.new()
	tr_sh.code = """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform vec3 blur_rgb = vec3(0.0);
uniform float blur_strength = 0.0;
uniform vec2 trail_dir = vec2(0.0);
void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 base = texture(screen_tex, uv).rgb;
	vec2 uv_c = uv - vec2(0.5);
	float edge = clamp(dot(uv_c, uv_c) * 1.9, 0.0, 1.0);
	vec2 rad_dir = uv_c * 0.012 * (0.4 + blur_strength * 4.5);
	vec2 tap_step = trail_dir * 0.0085 + rad_dir;
	vec3 acc = base * 0.34;
	acc += texture(screen_tex, clamp(uv - tap_step * 1.0, 0.0, 1.0)).rgb * 0.24;
	acc += texture(screen_tex, clamp(uv - tap_step * 2.2, 0.0, 1.0)).rgb * 0.18;
	acc += texture(screen_tex, clamp(uv - tap_step * 3.6, 0.0, 1.0)).rgb * 0.14;
	acc += texture(screen_tex, clamp(uv - tap_step * 5.2, 0.0, 1.0)).rgb * 0.10;
	float hi = smoothstep(0.45, 1.15, dot(acc, vec3(0.299, 0.587, 0.114)));
	vec3 trail_col = mix(acc, acc * (0.86 + blur_rgb * 0.55) + blur_rgb * 0.14, 0.55 + hi * 0.35);
	float w = clamp(blur_strength * (0.55 + 0.65 * edge + hi * 0.45), 0.0, 0.42);
	COLOR = vec4(mix(base, trail_col, w), clamp(w * 0.92, 0.0, 0.42));
}
"""
	_trails_mat = ShaderMaterial.new()
	_trails_mat.shader = tr_sh
	_trails_rect.material = _trails_mat
	_trails_layer.add_child(_trails_rect)

	sun_light = DirectionalLight3D.new()
	sun_light.name = "ViceCitySun"
	sun_light.shadow_enabled = true
	sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun_light.directional_shadow_split_1 = 0.08
	sun_light.directional_shadow_split_2 = 0.22
	sun_light.directional_shadow_split_3 = 0.50
	sun_light.directional_shadow_blend_splits = true
	sun_light.directional_shadow_max_distance = 240.0
	sun_light.shadow_bias = 0.025
	sun_light.shadow_normal_bias = 0.36
	sun_light.shadow_blur = 0.85
	sun_light.light_angular_distance = 0.55
	add_child(sun_light)


func _make_radial_soft_tex(ring_mode: bool = false) -> GradientTexture2D:
	var grad := Gradient.new()
	if ring_mode:
		grad.offsets = PackedFloat32Array([0.0, 0.42, 0.72, 1.0])
		grad.colors = PackedColorArray([
			Color(1.0, 1.0, 1.0, 0.15),
			Color(1.0, 1.0, 1.0, 0.85),
			Color(1.0, 1.0, 1.0, 0.35),
			Color(1.0, 1.0, 1.0, 0.0),
		])
	else:
		grad.offsets = PackedFloat32Array([0.0, 0.38, 0.72, 1.0])
		grad.colors = PackedColorArray([
			Color(1.0, 1.0, 1.0, 1.0),
			Color(1.0, 1.0, 1.0, 0.52),
			Color(1.0, 1.0, 1.0, 0.14),
			Color(1.0, 1.0, 1.0, 0.0),
		])
	var tex := GradientTexture2D.new()
	tex.width = 64
	tex.height = 64
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.gradient = grad
	return tex


func _setup_rain_particles() -> void:
	# 1. 电影级纤细斜向半透明银蓝雨丝幕（带生命周期渐隐，告别粗白条感）
	rain_streaks = CPUParticles3D.new()
	rain_streaks.name = "RainStreaks3D"
	rain_streaks.emitting = false
	rain_streaks.amount = 1350
	rain_streaks.lifetime = 0.46
	rain_streaks.preprocess = 0.5
	rain_streaks.local_coords = false
	rain_streaks.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain_streaks.emission_box_extents = Vector3(26.0, 9.5, 26.0)
	rain_streaks.direction = Vector3(-0.07, -1.0, -0.04).normalized()
	rain_streaks.spread = 2.2
	rain_streaks.gravity = Vector3(0.0, -20.0, 0.0)
	rain_streaks.initial_velocity_min = 32.0
	rain_streaks.initial_velocity_max = 40.0

	var streak_ramp := Gradient.new()
	streak_ramp.offsets = PackedFloat32Array([0.0, 0.25, 0.75, 1.0])
	streak_ramp.colors = PackedColorArray([
		Color(0.70, 0.84, 1.00, 0.0),
		Color(0.72, 0.86, 1.00, 0.50),
		Color(0.66, 0.80, 0.98, 0.36),
		Color(0.62, 0.76, 0.94, 0.0),
	])
	rain_streaks.color_ramp = streak_ramp

	var streak_sh := Shader.new()
	streak_sh.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

void fragment() {
	float v_fade = sin(clamp(UV.y, 0.0, 1.0) * 3.14159265);
	v_fade = pow(v_fade, 1.35);
	float h_fade = sin(clamp(UV.x, 0.0, 1.0) * 3.14159265);
	float d = length(VERTEX);
	float near_fade = smoothstep(1.2, 4.2, d);
	float far_fade = 1.0 - smoothstep(30.0, 52.0, d);
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * v_fade * pow(h_fade, 0.65) * near_fade * far_fade * 0.96;
}
"""
	var streak_mat := ShaderMaterial.new()
	streak_mat.shader = streak_sh

	var streak_mesh := QuadMesh.new()
	streak_mesh.size = Vector2(0.022, 1.12)
	streak_mesh.material = streak_mat
	rain_streaks.mesh = streak_mesh
	rain_streaks.particle_flag_align_y = true
	rain_streaks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rain_streaks.visible = false
	add_child(rain_streaks)

	# 2. 贴地水平涟漪水花圈（使用水平 PlaneMesh 贴合积水路面透视，绝不竖立漂浮！）
	rain_splashes = CPUParticles3D.new()
	rain_splashes.name = "RainGroundSplashes"
	rain_splashes.emitting = false
	rain_splashes.amount = 95
	rain_splashes.lifetime = 0.26
	rain_splashes.local_coords = false
	rain_splashes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain_splashes.emission_box_extents = Vector3(18.0, 0.02, 18.0)
	rain_splashes.direction = Vector3(0.0, 1.0, 0.0)
	rain_splashes.spread = 15.0
	rain_splashes.gravity = Vector3.ZERO
	rain_splashes.initial_velocity_min = 0.02
	rain_splashes.initial_velocity_max = 0.08
	rain_splashes.scale_amount_min = 0.55
	rain_splashes.scale_amount_max = 1.45

	var splash_ramp := Gradient.new()
	splash_ramp.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	splash_ramp.colors = PackedColorArray([
		Color(0.68, 0.88, 1.0, 0.36),
		Color(0.68, 0.88, 1.0, 0.22),
		Color(0.68, 0.88, 1.0, 0.0),
	])
	rain_splashes.color_ramp = splash_ramp

	var splash_mat := StandardMaterial3D.new()
	splash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	splash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	splash_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	splash_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	splash_mat.vertex_color_use_as_albedo = true
	splash_mat.albedo_texture = _make_radial_soft_tex(true)

	var splash_plane := PlaneMesh.new()
	splash_plane.size = Vector2(0.32, 0.32)
	splash_plane.material = splash_mat
	rain_splashes.mesh = splash_plane
	rain_splashes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rain_splashes)


func _setup_lightning_rig() -> void:
	_bolt_im = ImmediateMesh.new()
	_bolt_mat = StandardMaterial3D.new()
	_bolt_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_bolt_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_bolt_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_bolt_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_bolt_mat.vertex_color_use_as_albedo = true
	_bolt_mat.albedo_color = Color(0.86, 0.95, 1.0, 1.0)
	_bolt_mat.emission_enabled = true
	_bolt_mat.emission = Color(0.72, 0.90, 1.0)
	_bolt_mat.emission_energy_multiplier = 4.6

	lightning_bolt_mesh = MeshInstance3D.new()
	lightning_bolt_mesh.name = "StormLightningBolt3D"
	lightning_bolt_mesh.mesh = _bolt_im
	lightning_bolt_mesh.material_override = _bolt_mat
	lightning_bolt_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lightning_bolt_mesh.visible = false
	add_child(lightning_bolt_mesh)

	lightning_sky_light = OmniLight3D.new()
	lightning_sky_light.name = "StormLightningLight"
	lightning_sky_light.light_color = Color(0.76, 0.88, 1.0)
	lightning_sky_light.omni_range = 420.0
	lightning_sky_light.omni_attenuation = 0.75
	lightning_sky_light.shadow_enabled = false
	lightning_sky_light.visible = false
	add_child(lightning_sky_light)


func trigger_lightning_strike(close_strike: bool = true, fixed_yaw_offset: float = 999.0) -> Vector3:
	_strike_counter += 1
	var cam: Camera3D = get_viewport().get_camera_3d()
	var anchor: Vector3 = cam.global_position if cam != null else (GameState.player.global_position if GameState.player != null else Vector3(266.0, 2.0, 0.0))
	var fwd: Vector3 = -cam.global_transform.basis.z if cam != null else Vector3.FORWARD
	fwd.y = 0.0
	if fwd.length_squared() < 0.001:
		fwd = Vector3.FORWARD
	fwd = fwd.normalized()

	var yaw_off: float = fixed_yaw_offset if absf(fixed_yaw_offset) < 10.0 else randf_range(-0.34, 0.34)
	var dir_xz: Vector3 = fwd.rotated(Vector3.UP, yaw_off)
	var dist: float = randf_range(165.0, 225.0) if close_strike else randf_range(255.0, 340.0)
	var strike_base: Vector3 = Vector3(anchor.x, 0.0, anchor.z) + dir_xz * dist

	var top_y: float = randf_range(142.0, 168.0)
	var bot_y: float = randf_range(8.0, 18.0) if close_strike else randf_range(46.0, 72.0)
	_rebuild_forked_bolt_geometry(strike_base + Vector3(randf_range(-14.0, 14.0), top_y, randf_range(-14.0, 14.0)), strike_base + Vector3(0.0, bot_y, 0.0), close_strike)

	_bolt_age = 0.0
	_bolt_duration = 0.46 if close_strike else 0.36
	_lightning_flash = 1.0 if close_strike else 0.68
	if lightning_bolt_mesh != null:
		lightning_bolt_mesh.visible = true
	if lightning_sky_light != null:
		lightning_sky_light.global_position = strike_base + Vector3(0.0, 88.0, 0.0)
		lightning_sky_light.visible = true
		lightning_sky_light.light_energy = 4.2 if close_strike else 2.4

	# 真实声速延迟：近处落地霹雳几乎瞬间炸响 (0.05s) 并震动镜头；中远云间闪电约 0.38s 后传来滚雷！
	var delay_sec: float = 0.05 if close_strike else 0.38
	_pending_thunders.append({
		"timer": delay_sec,
		"close": close_strike,
		"pitch": randf_range(0.90, 1.08),
		"shake": 0.20 if close_strike else 0.07,
	})
	GameState.lightning_struck.emit(strike_base, close_strike)
	return strike_base


func _rebuild_forked_bolt_geometry(top_pt: Vector3, bot_pt: Vector3, close_strike: bool) -> void:
	if _bolt_im == null:
		return
	_bolt_im.clear_surfaces()
	_bolt_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)

	var steps: int = 16 if close_strike else 12
	var spine: Array[Vector3] = []
	for i: int in range(steps + 1):
		var t: float = float(i) / float(steps)
		var p: Vector3 = top_pt.lerp(bot_pt, t)
		if i > 0 and i < steps:
			var jag: float = sin(t * PI) * (11.5 if close_strike else 15.0)
			p.x += randf_range(-jag, jag)
			p.z += randf_range(-jag, jag)
		spine.append(p)

	# 主干电弧双正交宽带（任何水平视角均呈现饱满立体闪电主干 + 蓝白高亮电浆核心）
	for i: int in range(spine.size() - 1):
		var t0: float = float(i) / float(steps)
		var w_main: float = lerpf(1.65, 0.72, t0)
		_emit_bolt_segment(spine[i], spine[i + 1], w_main, Color(0.92, 0.97, 1.0, 0.98))
		_emit_bolt_segment(spine[i], spine[i + 1], w_main * 2.35, Color(0.38, 0.72, 1.0, 0.34))

	# 分叉侧枝闪电 (4 条蜿蜒曲折向下劈裂的分叉电弧与次级细枝)
	var branch_indices: Array = [3, 6, 9, 12] if close_strike else [3, 6, 9]
	for b_val in branch_indices:
		var b_idx: int = int(b_val)
		if b_idx >= spine.size() - 1:
			continue
		var cur: Vector3 = spine[b_idx]
		var side_sign: float = -1.0 if (b_idx % 2 == 0) else 1.0
		var base_step := Vector3(side_sign * randf_range(4.2, 6.8), -randf_range(5.5, 8.2), randf_range(-4.0, 4.0))
		for s: int in range(6):
			var jag_off := Vector3(randf_range(-4.6, 4.6), randf_range(-1.4, 1.2), randf_range(-4.6, 4.6))
			var nxt: Vector3 = cur + base_step + jag_off
			var bw: float = lerpf(0.82, 0.16, float(s) / 6.0)
			_emit_bolt_segment(cur, nxt, bw, Color(0.80, 0.93, 1.0, 0.90 * (1.0 - float(s) * 0.13)))
			if s == 2:
				var twig_end: Vector3 = nxt + Vector3(side_sign * randf_range(3.5, 6.5), -randf_range(5.0, 8.0), randf_range(-4.0, 4.0))
				_emit_bolt_segment(nxt, twig_end, 0.28, Color(0.72, 0.88, 1.0, 0.62))
			cur = nxt

	_bolt_im.surface_end()


func _emit_bolt_segment(a: Vector3, b: Vector3, half_w: float, col: Color) -> void:
	for axis_x: bool in [true, false]:
		var off: Vector3 = Vector3(half_w, 0.0, 0.0) if axis_x else Vector3(0.0, 0.0, half_w)
		var v0: Vector3 = a - off
		var v1: Vector3 = a + off
		var v2: Vector3 = b + off
		var v3: Vector3 = b - off
		_bolt_im.surface_set_color(col)
		_bolt_im.surface_add_vertex(v0)
		_bolt_im.surface_set_color(col)
		_bolt_im.surface_add_vertex(v1)
		_bolt_im.surface_set_color(col)
		_bolt_im.surface_add_vertex(v2)
		_bolt_im.surface_set_color(col)
		_bolt_im.surface_add_vertex(v0)
		_bolt_im.surface_set_color(col)
		_bolt_im.surface_add_vertex(v2)
		_bolt_im.surface_set_color(col)
		_bolt_im.surface_add_vertex(v3)


func _update_lightning_and_thunder(delta: float) -> void:
	# 处理延迟到达的雷鸣声波与镜头微震
	for idx: int in range(_pending_thunders.size() - 1, -1, -1):
		var item: Dictionary = _pending_thunders[idx]
		var rem: float = float(item["timer"]) - delta
		if rem <= 0.0:
			var is_close: bool = bool(item["close"])
			AudioManager.play_thunder(is_close, float(item["pitch"]))
			if GameState.player != null and is_instance_valid(GameState.player) and GameState.player.has_method("add_camera_shake"):
				GameState.player.call("add_camera_shake", float(item["shake"]))
			_pending_thunders.remove_at(idx)
		else:
			item["timer"] = rem
			_pending_thunders[idx] = item

	# 更新 3D 分叉闪电二次回击闪烁包络 (Main stroke -> dip -> restrike -> plasma decay)
	if _bolt_age >= 0.0:
		_bolt_age += delta
		if _bolt_age >= _bolt_duration:
			_bolt_age = -1.0
			_lightning_flash = 0.0
			if lightning_bolt_mesh != null:
				lightning_bolt_mesh.visible = false
			if lightning_sky_light != null:
				lightning_sky_light.visible = false
		else:
			var u: float = _bolt_age / _bolt_duration
			var pulse: float = 1.0
			if u < 0.24:
				pulse = 1.0
			elif u < 0.36:
				pulse = 0.24
			elif u < 0.58:
				pulse = 0.96
			else:
				pulse = pow(maxf(0.0, 1.0 - (u - 0.58) / 0.42), 1.8)
			_lightning_flash = pulse
			if _bolt_mat != null:
				_bolt_mat.albedo_color.a = clampf(pulse, 0.0, 1.0)
				_bolt_mat.emission_energy_multiplier = 1.2 + pulse * 4.2
			if lightning_sky_light != null:
				lightning_sky_light.light_energy = pulse * 3.8


func _load_cull_zones() -> void:
	var abs_p: String = ProjectSettings.globalize_path(CULL_ZONES_PATH)
	if not FileAccess.file_exists(abs_p):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(abs_p))
	if parsed is Dictionary:
		var d: Dictionary = parsed as Dictionary
		_cull_cell_size = maxf(10.0, float(d.get("cell_size", 80.0)))
		if d.get("zones", null) is Array:
			_cull_zones = d["zones"] as Array
		if d.get("cells", null) is Dictionary:
			_cull_cells = d["cells"] as Dictionary


func get_cull_zone_flags_at(pos: Vector3) -> int:
	if _cull_zones.is_empty():
		return 0
	var cx: int = int(floor(pos.x / _cull_cell_size))
	var cz: int = int(floor(pos.z / _cull_cell_size))
	var key: String = "%d,%d" % [cx, cz]
	if not _cull_cells.has(key):
		return 0
	var flags: int = 0
	var bucket: Array = _cull_cells[key] as Array
	for idx_v: Variant in bucket:
		var zi: int = int(idx_v)
		if zi < 0 or zi >= _cull_zones.size():
			continue
		var z: Array = _cull_zones[zi] as Array
		if z.size() < 7:
			continue
		if pos.x >= float(z[0]) and pos.x <= float(z[3]) and pos.y >= float(z[1]) - 0.8 and pos.y <= float(z[4]) + 1.2 and pos.z >= float(z[2]) and pos.z <= float(z[5]):
			flags |= int(z[6])
	return flags


func is_in_no_rain_cull_zone(pos: Vector3) -> bool:
	if GameState.active_interior_id != "" or _indoor_cutscene_active:
		return true
	return (get_cull_zone_flags_at(pos) & 8) != 0


func _has_overhead_roof(pos: Vector3, delta: float) -> bool:
	_roof_check_timer -= delta
	if _roof_check_timer > 0.0:
		return _cached_roof_sheltered
	_roof_check_timer = 0.12
	var w3d: World3D = get_world_3d()
	if w3d == null or w3d.direct_space_state == null:
		_cached_roof_sheltered = false
		return false
	var q := PhysicsRayQueryParameters3D.create(pos + Vector3(0.0, 1.15, 0.0), pos + Vector3(0.0, 24.0, 0.0), 1)
	var hit: Dictionary = w3d.direct_space_state.intersect_ray(q)
	_cached_roof_sheltered = not hit.is_empty()
	return _cached_roof_sheltered


func try_shoot_moon(shot_dir: Vector3) -> bool:
	if sun_light == null or GameState.active_interior_id != "":
		return false
	var h: float = fposmod(GameState.time_of_day, 24.0)
	if h >= 6.0 and h <= 18.6:
		return false
	var moon_dir: Vector3 = sun_light.global_transform.basis.z.normalized()
	if moon_dir.y <= 0.05:
		return false
	if shot_dir.normalized().dot(moon_dir) >= 0.985:
		_moon_size_idx = (_moon_size_idx + 1) % MOON_ANGLES.size()
		_apply_time(GameState.time_of_day, 0.016, true)
		return true
	return false


func _update_rain_rig(delta: float) -> void:
	var r_amt: float = GameState.rain_intensity
	var indoor_active: bool = (GameState.active_interior_id != "" or _indoor_cutscene_active)
	var check_pos: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else Vector3.ZERO
	var cur_cull_flags: int = 0 if indoor_active else get_cull_zone_flags_at(check_pos)
	if cur_cull_flags != GameState.active_cull_zone_flags:
		GameState.active_cull_zone_flags = cur_cull_flags
		_apply_time(GameState.time_of_day, delta, true)
	var sheltered: bool = indoor_active or ((cur_cull_flags & 8) != 0) or (r_amt > 0.05 and _has_overhead_roof(check_pos, delta))
	var audio_rain: float = r_amt * (0.18 if indoor_active else (0.55 if sheltered else 1.0))
	AudioManager.update_rain_ambience(audio_rain)
	var active: bool = (r_amt > 0.05) and not sheltered
	if rain_streaks != null:
		if not active:
			if rain_streaks.emitting or rain_streaks.visible:
				rain_streaks.emitting = false
				rain_streaks.visible = false
				rain_streaks.restart()
				rain_streaks.emitting = false
		else:
			rain_streaks.visible = true
			rain_streaks.emitting = true
	if rain_splashes != null:
		if not active:
			if rain_splashes.emitting or rain_splashes.visible:
				rain_splashes.emitting = false
				rain_splashes.visible = false
				rain_splashes.restart()
				rain_splashes.emitting = false
		else:
			rain_splashes.visible = true
			rain_splashes.emitting = true
	if indoor_active:
		if lightning_bolt_mesh != null:
			lightning_bolt_mesh.visible = false
		if lightning_sky_light != null:
			lightning_sky_light.visible = false

	if (r_amt > 0.05) and not _was_raining:
		# 刚开启暴雨时，0.85 秒内立刻劈下一道开场闪电与炸雷！
		_lightning_cd = 0.85
	_was_raining = (r_amt > 0.05)

	if not (r_amt > 0.05):
		return

	var cam: Camera3D = get_viewport().get_camera_3d()
	var anchor: Vector3 = cam.global_position if cam != null else (GameState.player.global_position if GameState.player != null else Vector3.ZERO)
	var cam_fwd: Vector3 = -cam.global_transform.basis.z if cam != null else Vector3.FORWARD
	cam_fwd.y = 0.0
	if rain_streaks != null:
		rain_streaks.global_position = anchor + cam_fwd * 8.5 + Vector3(0.0, 11.5, 0.0)
	if rain_splashes != null:
		var ground_y: float = 0.08
		if GameState.player != null and is_instance_valid(GameState.player):
			ground_y = maxf(0.08, GameState.player.global_position.y - 0.12)
		rain_splashes.global_position = Vector3(anchor.x + cam_fwd.x * 9.0, ground_y, anchor.z + cam_fwd.z * 9.0)

	if _bolt_age < 0.0 and r_amt > 0.55:
		_lightning_cd -= delta
		if _lightning_cd <= 0.0:
			_lightning_cd = randf_range(4.8, 8.6)
			var is_close_bolt: bool = (_strike_counter % 2 == 0)
			trigger_lightning_strike(is_close_bolt)


func _resolve_ocean_shader_mat() -> ShaderMaterial:
	if _cached_ocean_mat != null and is_instance_valid(_cached_ocean_mat):
		return _cached_ocean_mat
	if GameState.city_root != null and is_instance_valid(GameState.city_root):
		var ocean_n: Node3D = GameState.city_root.get_node_or_null("ViceBayOcean") as Node3D
		if ocean_n != null:
			for ch: Node in ocean_n.get_children():
				if ch is MeshInstance3D and (ch as MeshInstance3D).material_override is ShaderMaterial:
					_cached_ocean_mat = (ch as MeshInstance3D).material_override as ShaderMaterial
					return _cached_ocean_mat
	return null


func _apply_time(hour: float, _delta: float = 0.016, force_apply: bool = false) -> void:
	if sun_light == null or world_env == null:
		return

	var rain_amt: float = GameState.rain_intensity
	var w_mode: String = GameState.weather_mode
	var old_w_mode: String = GameState.old_weather_mode if GameState.old_weather_mode != "" else w_mode
	var new_w_mode: String = GameState.new_weather_mode if GameState.new_weather_mode != "" else w_mode
	var w_interp: float = GameState.weather_interp
	var cur_extra_idx: int = TimeCycleData.resolve_extra_colour_index(GameState.active_interior_id, GameState.active_mission_id)
	if not force_apply:
		var hour_diff: float = absf(hour - _last_applied_hour)
		var rain_diff: float = absf(rain_amt - _last_applied_rain)
		var interp_diff: float = absf(w_interp - _last_applied_weather_interp)
		var flash_active: bool = _lightning_flash > 0.005 or _last_applied_flash > 0.005
		if hour_diff < 0.025 and rain_diff < 0.015 and interp_diff < 0.020 and w_mode == _last_applied_weather and old_w_mode == _last_applied_old_weather and new_w_mode == _last_applied_new_weather and cur_extra_idx == _last_applied_extra_idx and not flash_active:
			return
	_last_applied_hour = hour
	_last_applied_rain = rain_amt
	_last_applied_flash = _lightning_flash
	_last_applied_weather = w_mode
	_last_applied_old_weather = old_w_mode
	_last_applied_new_weather = new_w_mode
	_last_applied_weather_interp = w_interp
	_last_applied_extra_idx = cur_extra_idx

	var env: Environment = world_env.environment
	var tc: Dictionary = TimeCycleData.sample_dual_weather(old_w_mode, new_w_mode, w_interp, hour)
	var day_angle: float = ((hour - 6.0) / 24.0) * TAU
	var elevation: float = sin(day_angle)

	var sunset_weight: float = exp(-pow((hour - 17.8) / 1.75, 2.0))
	var dawn_weight: float = exp(-pow((hour - 6.3) / 1.55, 2.0))
	var day_weight: float = clampf(elevation, 0.0, 1.0)
	var night_weight: float = clampf(-elevation * 1.35, 0.0, 1.0)

	var sun_pitch: float = lerpf(16.0, 56.0, smoothstep(0.0, 0.85, day_weight))
	if sunset_weight > 0.35 or dawn_weight > 0.35:
		sun_pitch = lerpf(sun_pitch, 14.5, maxf(sunset_weight, dawn_weight))
	var active_pitch: float = lerpf(sun_pitch, 42.0, smoothstep(0.25, 0.75, night_weight))
	var active_yaw: float = lerpf(-118.0 + cos(day_angle) * 26.0, -58.0, smoothstep(0.25, 0.75, night_weight))
	sun_light.rotation_degrees = Vector3(-active_pitch, active_yaw, 0.0)

	var tc_dir: Color = tc.get("dir", Color(1.0, 0.94, 0.86))
	var tc_amb: Color = tc.get("amb", Color(0.32, 0.34, 0.42))
	var tc_amb_obj: Color = tc.get("amb_obj", tc_amb)
	var tc_amb_bl: Color = tc.get("amb_bl", tc_amb)
	var tc_amb_obj_bl: Color = tc.get("amb_obj_bl", tc_amb_obj)
	var tc_sky_top: Color = tc.get("sky_top", Color(0.04, 0.08, 0.24))
	var tc_sky_bot: Color = tc.get("sky_bot", Color(0.88, 0.56, 0.62))
	var tc_sun_core: Color = tc.get("sun_core", Color(1.0, 0.68, 0.26))
	var tc_sun_corona: Color = tc.get("sun_corona", Color(1.0, 0.74, 0.38))
	var tc_sun_size: float = float(tc.get("sun_size", 3.5))
	var tc_spr_size: float = float(tc.get("sprite_size", 1.5))
	var tc_spr_bght: float = float(tc.get("sprite_brightness", 1.0))
	var tc_shdw: float = float(tc.get("shadow_strength", 0.55))
	var tc_light_shd: float = float(tc.get("light_shadow_strength", 0.50))
	var tc_pole_shd: float = float(tc.get("pole_shadow_strength", 0.50))
	var tc_light_ground: float = float(tc.get("light_on_ground", 1.0))
	var tc_low_clouds: Color = tc.get("low_clouds", tc_sky_bot)
	var tc_top_cloud: Color = tc.get("top_cloud", tc_sky_top)
	var tc_bot_cloud: Color = tc.get("bottom_cloud", tc_sky_bot)
	var tc_blur: Color = tc.get("blur", Color(0.2, 0.2, 0.2))
	var tc_water: Color = tc.get("water", Color(0.24, 0.58, 0.76, 0.76))
	var tc_fog: Color = tc.get("fog", tc_sky_bot)
	var tc_far_clip: float = float(tc.get("far_clip", 1800.0))
	var tc_fog_start: float = float(tc.get("fog_start", 100.0))

	GameState.timecyc_amb_obj = tc_amb_obj
	GameState.timecyc_amb_bl = tc_amb_bl
	GameState.timecyc_amb_obj_bl = tc_amb_obj_bl
	GameState.timecyc_sun_corona = tc_sun_corona
	GameState.timecyc_sprite_size = tc_spr_size
	GameState.timecyc_sprite_brightness = tc_spr_bght
	GameState.timecyc_shadow_strength = tc_shdw
	GameState.timecyc_light_shadow = tc_light_shd
	GameState.timecyc_pole_shadow = tc_pole_shd
	GameState.timecyc_light_on_ground = tc_light_ground
	GameState.timecyc_blur = tc_blur

	var sun_day := Color(1.0, 0.96, 0.90).lerp(tc_dir, 0.65)
	var sun_sunset := Color(1.0, 0.70, 0.48).lerp(tc_dir, 0.55)
	var sun_dawn := Color(1.0, 0.78, 0.62).lerp(tc_dir, 0.55)
	var sun_night := Color(0.56, 0.70, 0.98).lerp(tc_amb.lerp(tc_amb_bl, 0.35), 0.38)

	var light_col: Color = sun_day.lerp(sun_night, night_weight)
	var fog_col: Color = tc_fog
	light_col = light_col.lerp(sun_sunset, sunset_weight * (1.0 - rain_amt * 0.7))
	light_col = light_col.lerp(sun_dawn, dawn_weight * (1.0 - rain_amt * 0.7))

	var overcast_dim: float = 0.76 if w_mode == "CLOUDY" else (0.64 if w_mode == "FOGGY" else (1.06 if w_mode == "EXTRASUNNY" else 1.0))
	if _sky_mat != null:
		var cloud_blend: float = clampf(0.18 + rain_amt * 0.45 + (0.28 if w_mode == "CLOUDY" else 0.0), 0.14, 0.72)
		var top_c: Color = tc_sky_top.lerp(tc_top_cloud, cloud_blend * 0.55)
		var bot_c: Color = tc_sky_bot.lerp(tc_low_clouds.lerp(tc_bot_cloud, 0.45), cloud_blend * 0.60)
		if night_weight > 0.15:
			var clear_night_top := Color(0.055, 0.085, 0.215)
			var clear_night_bot := Color(0.165, 0.145, 0.295)
			var nw_lift: float = smoothstep(0.15, 0.80, night_weight)
			top_c = Color(maxf(top_c.r, clear_night_top.r * nw_lift), maxf(top_c.g, clear_night_top.g * nw_lift), maxf(top_c.b, clear_night_top.b * nw_lift))
			bot_c = Color(maxf(bot_c.r, clear_night_bot.r * nw_lift), maxf(bot_c.g, clear_night_bot.g * nw_lift), maxf(bot_c.b, clear_night_bot.b * nw_lift))
		if rain_amt > 0.01:
			var storm_top := Color(0.11, 0.13, 0.28) if night_weight > 0.35 else Color(0.22, 0.27, 0.34)
			var storm_bot := Color(0.20, 0.17, 0.34) if night_weight > 0.35 else Color(0.36, 0.41, 0.48)
			top_c = top_c.lerp(storm_top, rain_amt * 0.78)
			bot_c = bot_c.lerp(storm_bot, rain_amt * 0.78)
		_sky_mat.sky_top_color = top_c
		_sky_mat.sky_horizon_color = bot_c
		_sky_mat.ground_horizon_color = bot_c.lerp(tc_bot_cloud, 0.25).darkened(0.22)
		_sky_mat.ground_bottom_color = Color(tc_water.r, tc_water.g, tc_water.b).darkened(0.45)
		_sky_mat.sky_curve = lerpf(0.15, 0.22, night_weight)
		var disc_hide: float = clampf(rain_amt * 1.35 + (0.75 if w_mode in ["CLOUDY", "FOGGY"] else 0.0), 0.0, 1.0)
		var moon_ang: float = MOON_ANGLES[clampi(_moon_size_idx, 0, MOON_ANGLES.size() - 1)]
		var day_sun_ang: float = clampf(tc_sun_size * 5.2, 8.0, 32.0)
		_sky_mat.sun_angle_max = lerpf(lerpf(day_sun_ang, moon_ang, night_weight), 0.0, disc_hide)
		_sky_mat.sun_curve = lerpf(0.075, 0.025, night_weight)
		var sky_e: float = lerpf(1.04, 0.92, night_weight) * overcast_dim
		sky_e *= lerpf(1.0, 0.84, rain_amt)
		sky_e += _lightning_flash * 1.25
		_sky_mat.energy_multiplier = maxf(sky_e, 0.74 if night_weight > 0.35 else 0.24)

	sun_light.shadow_opacity = clampf(lerpf(0.38, 0.96, tc_shdw), 0.25, 0.98)

	var ocean_smat: ShaderMaterial = _resolve_ocean_shader_mat()
	if ocean_smat != null:
		var w_rgb := Color(tc_water.r, tc_water.g, tc_water.b, 1.0)
		var wave_sc: float = GameState.get_weather_wave_scale()
		ocean_smat.set_shader_parameter("shallow_color", w_rgb.lightened(0.14))
		ocean_smat.set_shader_parameter("lagoon_color", w_rgb.darkened(0.18))
		ocean_smat.set_shader_parameter("deep_color", w_rgb.darkened(0.48))
		ocean_smat.set_shader_parameter("sunset_glint", tc_sun_core.lerp(tc_sun_corona, 0.35).lerp(light_col, 0.40))
		ocean_smat.set_shader_parameter("wave_height", GameState.get_wave_amp_at())
		ocean_smat.set_shader_parameter("wave_speed", lerpf(1.05, 1.95, clampf((wave_sc - 0.45) / 2.4, 0.0, 1.0)))

	if rain_amt > 0.01:
		var storm_fog := Color(0.11, 0.12, 0.24) if night_weight > 0.35 else Color(0.34, 0.40, 0.48)
		fog_col = fog_col.lerp(storm_fog, rain_amt * 0.82)
		var storm_light := Color(0.38, 0.52, 0.76) if night_weight > 0.35 else Color(0.66, 0.74, 0.84)
		light_col = light_col.lerp(storm_light, rain_amt * 0.68)
		if _lightning_flash > 0.01:
			fog_col = fog_col.lerp(Color(0.55, 0.72, 1.0), _lightning_flash * 0.45)

	sun_light.light_color = light_col
	var day_sun_e: float = lerpf(1.38, 1.96, clampf(day_weight, 0.0, 1.0)) * overcast_dim
	if sunset_weight > 0.2 or dawn_weight > 0.2:
		day_sun_e = lerpf(day_sun_e, 1.92, maxf(sunset_weight, dawn_weight))
	var night_moon_e: float = 0.48 * (1.0 - rain_amt * 0.35)
	var base_sun_e: float = lerpf(day_sun_e, night_moon_e, night_weight)
	sun_light.light_energy = base_sun_e * (1.0 - rain_amt * 0.55 * (1.0 - night_weight)) + _lightning_flash * 0.95

	if sunset_weight > 0.05 and rain_amt < 0.3:
		fog_col = fog_col.lerp(Color(1.0, 0.68, 0.54), sunset_weight * 0.55)

	var fog_span: float = maxf(180.0, tc_far_clip - maxf(0.0, tc_fog_start))
	var fog_base: float = clampf(1.45 / fog_span, 0.00020, 0.0038)
	if w_mode == "FOGGY":
		fog_base = maxf(fog_base, 0.0034)
	elif w_mode == "CLOUDY":
		fog_base = maxf(fog_base, 0.00062)
	env.fog_light_color = fog_col
	env.fog_light_energy = lerpf(1.0, 0.82, night_weight)
	env.fog_density = lerpf(fog_base, maxf(fog_base, 0.00125 if night_weight > 0.35 else 0.00145), rain_amt)
	env.fog_sky_affect = lerpf(0.08, 0.42 if night_weight > 0.35 else 0.52, rain_amt)
	env.volumetric_fog_albedo = fog_col.lerp(Color(0.12, 0.16, 0.32) if night_weight > 0.35 else Color.WHITE, 0.24)
	env.volumetric_fog_density = lerpf(0.00065, 0.0014 if night_weight > 0.35 else 0.0034, rain_amt)
	env.volumetric_fog_sky_affect = lerpf(0.06, 0.35 if night_weight > 0.35 else 0.28, rain_amt)

	var amb_obj_mix: Color = GameState.timecyc_amb_obj.lerp(GameState.timecyc_amb_obj_bl, 0.35)
	var amb_bl_mix: Color = GameState.timecyc_amb_bl.lerp(amb_obj_mix, 0.40)
	var amb_col: Color = tc_amb.lerp(amb_bl_mix, 0.28).lerp(Color(0.74, 0.77, 0.84), 0.34).lerp(Color(0.44, 0.44, 0.54), night_weight * 0.45)
	if _indoor_cutscene_active:
		sun_light.visible = false
		env.ambient_light_sky_contribution = 0.06
		env.ambient_light_color = _indoor_fill_color
		env.ambient_light_energy = _indoor_fill_energy
		env.fog_density = 0.0
		env.volumetric_fog_density = 0.0
		env.tonemap_exposure = 1.04
		env.glow_intensity = 0.42
	elif cur_extra_idx >= 0:
		var ec: Dictionary = TimeCycleData.sample_extra_colour(cur_extra_idx)
		var ec_amb: Color = ec["amb"] as Color
		var ec_dir: Color = ec["dir"] as Color
		var ec_blur: Color = ec["blur"] as Color
		var dir_lum: float = maxf(ec_dir.r, maxf(ec_dir.g, ec_dir.b))
		tc_far_clip = float(ec.get("far_clip", tc_far_clip))
		sun_light.visible = (dir_lum > 0.03)
		if sun_light.visible:
			sun_light.rotation_degrees = Vector3(-52.0, -96.0, 0.0)
			sun_light.light_color = ec_dir.lerp(Color(1.0, 0.96, 0.92), 0.35)
			sun_light.light_energy = lerpf(0.32, 1.18, clampf(dir_lum / 0.871, 0.0, 1.0))
		if _sky_mat != null and dir_lum <= 0.30 and not WorldGameplayCatalog.ADDITIVE_SUB_INTERIORS.has(GameState.active_interior_id):
			_sky_mat.sky_top_color = ec["sky_top"] as Color
			_sky_mat.sky_horizon_color = (ec["sky_bot"] as Color).lerp(ec_blur, 0.18)
			_sky_mat.sun_angle_max = 0.0
			_sky_mat.energy_multiplier = 0.22
		env.ambient_light_sky_contribution = 0.08 if dir_lum <= 0.30 else 0.22
		env.ambient_light_color = ec_amb.lerp(ec_blur, 0.28).lerp(Color(0.72, 0.70, 0.68), 0.52 if dir_lum > 0.30 else 0.38)
		env.ambient_light_energy = lerpf(0.56, 0.72, clampf(dir_lum / 0.871, 0.0, 1.0))
		env.fog_density = 0.0
		env.volumetric_fog_density = 0.0
		env.tonemap_exposure = 1.04
		env.glow_intensity = 0.44
		if _trails_layer != null:
			_trails_layer.visible = false
	else:
		sun_light.visible = true
		var tunnel_boost: float = 1.18 if ((GameState.active_cull_zone_flags & 32) != 0 and night_weight < 0.45) else 1.0
		env.ambient_light_sky_contribution = lerpf(0.66, 0.18, night_weight)
		env.ambient_light_color = amb_col
		env.ambient_light_energy = lerpf(0.62, 0.58, night_weight) * (1.0 - rain_amt * 0.15) * tunnel_boost
		env.tonemap_exposure = lerpf(1.00, 1.08, night_weight)
		env.glow_intensity = lerpf(0.34, 0.56, maxf(night_weight, rain_amt * 0.35))
		env.glow_bloom = clampf(0.05 + night_weight * 0.06, 0.04, 0.16)
		var blur_rgb: Color = GameState.timecyc_blur
		var blur_lum: float = clampf(blur_rgb.get_luminance(), 0.0, 0.85)
		var trails_on: bool = (int(GameState.user_settings.get("bloom_level", 1)) > 0)
		var cur_cam: Camera3D = get_viewport().get_camera_3d() if get_viewport() != null else null
		var trail_vel := Vector2.ZERO
		if cur_cam != null and has_meta("_prev_cam_yaw"):
			var py: float = float(get_meta("_prev_cam_yaw"))
			var dyaw: float = wrapf(cur_cam.global_rotation.y - py, -PI, PI)
			trail_vel = Vector2(clampf(dyaw * 8.0, -1.6, 1.6), 0.0)
		if cur_cam != null:
			set_meta("_prev_cam_yaw", cur_cam.global_rotation.y)
		if _trails_mat != null:
			_trails_mat.set_shader_parameter("blur_rgb", Vector3(blur_rgb.r, blur_rgb.g, blur_rgb.b))
			_trails_mat.set_shader_parameter("blur_strength", clampf(blur_lum * 0.24, 0.0, 0.22) if trails_on else 0.0)
			_trails_mat.set_shader_parameter("trail_dir", trail_vel if trails_on else Vector2.ZERO)
		if _trails_layer != null:
			_trails_layer.visible = (trails_on and blur_lum > 0.02 and GameState.active_interior_id == "")
		sun_light.shadow_opacity = clampf(lerpf(0.38, 0.96, GameState.timecyc_shadow_strength), 0.25, 0.98)
		sun_light.shadow_blur = clampf(lerpf(1.8, 0.75, clampf(GameState.timecyc_pole_shadow, 0.0, 1.0)), 0.65, 2.2)

	var active_cam: Camera3D = get_viewport().get_camera_3d() if get_viewport() != null else null
	if active_cam != null:
		active_cam.far = clampf(tc_far_clip * 1.35, 380.0, 3200.0)

	GameState.night_factor = GameState.compute_night_factor(hour)
	GameState.road_wetness = GameState.compute_road_wetness(GameState.night_factor, rain_amt)


func set_indoor_cutscene_mode(enabled: bool, fill_color: Color = Color(0.54, 0.44, 0.38), fill_energy: float = 0.58) -> void:
	_indoor_cutscene_active = enabled
	_indoor_fill_color = fill_color
	_indoor_fill_energy = fill_energy
	if sun_light != null:
		sun_light.visible = not enabled
	_apply_time(GameState.time_of_day, 0.016, true)

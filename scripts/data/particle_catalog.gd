extends RefCounted
class_name ParticleCatalog
## 粒子生命周期、色彩衰减、尺寸扩散、重力阻尼与风阻物理参数表

const DATA_PATH: String = "res://scripts/data/vc_particles.json"

const FLAG_ZCHECK_FIRST: int = 1
const FLAG_ZCHECK_STEP: int = 2
const FLAG_DRAW_OPAQUE: int = 4
const FLAG_SCREEN_TRAIL: int = 8
const FLAG_SPEED_TRAIL: int = 16
const FLAG_RAND_VERT_V: int = 32
const FLAG_CYCLE_ANIM: int = 64
const FLAG_DRAW_DARK: int = 128
const FLAG_VERT_TRAIL: int = 256
const FLAG_DRAWTOP2D: int = 2048
const FLAG_CLIPOUT2D: int = 4096

static var _loaded: bool = false
static var _table: Dictionary = {}
static var _by_index: Dictionary = {}


static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var raw: String = ""
	if FileAccess.file_exists(DATA_PATH):
		raw = FileAccess.get_file_as_string(DATA_PATH)
	else:
		var abs_p: String = ProjectSettings.globalize_path(DATA_PATH)
		if FileAccess.file_exists(abs_p):
			raw = FileAccess.get_file_as_string(abs_p)
	if raw != "":
		var parsed: Variant = JSON.parse_string(raw)
		if parsed is Dictionary:
			_table = parsed as Dictionary
			for k: Variant in _table.keys():
				var entry: Variant = _table[k]
				if entry is Dictionary:
					var idx_v: int = int((entry as Dictionary).get("index", -1))
					if idx_v >= 0:
						_by_index[idx_v] = entry


static func get_by_index(idx: int) -> Dictionary:
	_ensure_loaded()
	if _by_index.has(idx):
		return _by_index[idx] as Dictionary
	return _table.get("SMOKE", {}) as Dictionary


static func get_all() -> Dictionary:
	_ensure_loaded()
	return _table


static func get_all_names() -> Array:
	_ensure_loaded()
	return _table.keys()


static func get_particle(type_name: String) -> Dictionary:
	return get_spec(type_name)


static func has_type(type_name: String) -> bool:
	_ensure_loaded()
	return _table.has(type_name.to_upper())


static func get_spec(type_name: String) -> Dictionary:
	_ensure_loaded()
	var k: String = type_name.to_upper()
	if _table.has(k):
		return _table[k] as Dictionary
	return _table.get("SMOKE", {}) as Dictionary


static func get_color(type_name: String, alpha_or_fallback: Variant = -1.0) -> Color:
	var s: Dictionary = get_spec(type_name)
	if s.is_empty() and alpha_or_fallback is Color:
		return alpha_or_fallback as Color
	var c: Array = s.get("color", [200, 200, 200]) as Array
	var a: float = clampf(float(s.get("fade_alpha_initial", 200)) / 255.0, 0.05, 1.0)
	if alpha_or_fallback is float or alpha_or_fallback is int:
		var fv: float = float(alpha_or_fallback)
		if fv >= 0.0:
			a = fv
	elif alpha_or_fallback is Color:
		a = (alpha_or_fallback as Color).a
	return Color(float(c[0]) / 255.0, float(c[1]) / 255.0, float(c[2]) / 255.0, a)


static func get_lifetime_sec(type_name: String, fallback: float = 0.6) -> float:
	var s: Dictionary = get_spec(type_name)
	var ms: int = int(s.get("default_life_ms", int(fallback * 1000.0)))
	return clampf(float(maxi(ms, 60)) / 1000.0, 0.06, 12.0)


static func get_initial_size(type_name: String, fallback: float = 0.25) -> float:
	var s: Dictionary = get_spec(type_name)
	return maxf(0.005, float(s.get("initial_size", fallback)))


static func get_default_size(type_name: String, fallback: float = 0.25) -> float:
	return get_initial_size(type_name, fallback)


static func get_gravity_vec(type_name: String) -> Vector3:
	var s: Dictionary = get_spec(type_name)
	var g: float = float(s.get("grav_acc", 0.0))
	return Vector3(0.0, -g * 180.0, 0.0)


static func apply_to_cpu_particles(
	cp: CPUParticles3D,
	pcfg: Dictionary,
	fallback_color: Array,
	scale_override: float = -1.0,
	emit_dir: Vector3 = Vector3.UP,
	wind_strength: float = 0.0
) -> void:
	if cp == null:
		return
	var life_ms: float = float(pcfg.get("default_life_ms", 1200.0))
	var base_life_s: float = (life_ms * 0.001) if life_ms > 0.0 else 1.2
	cp.lifetime = clampf(base_life_s, 0.25, 3.6)
	var life_err_ms: float = maxf(0.0, float(pcfg.get("life_span_err", 0.0)))
	if life_err_ms > 0.0 and base_life_s > 0.01:
		cp.lifetime_randomness = clampf((life_err_ms * 0.001) / maxf(0.25, base_life_s), 0.0, 0.85)
	var dv := Vector3(emit_dir.x, maxf(0.15, emit_dir.y), emit_dir.z)
	cp.direction = dv.normalized()
	var vel_err: float = float(pcfg.get("vel_random_err", 0.0))
	cp.spread = clampf(16.0 + vel_err * 90.0, 12.0, 58.0)
	var pos_err: float = float(pcfg.get("pos_random_err", 0.0))
	if pos_err > 0.02:
		cp.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		cp.emission_sphere_radius = clampf(pos_err * 0.5, 0.04, 1.4)
	var grav_cfg: float = float(pcfg.get("grav_acc", 0.0))
	var wind_f: float = float(pcfg.get("wind_factor", 0.0))
	var wind_accel: float = wind_f * (0.45 + clampf(wind_strength, 0.0, 1.0) * 2.2)
	cp.gravity = Vector3(wind_accel * 0.8, clampf(grav_cfg * 24.0, -9.8, 6.5) if absf(grav_cfg) > 0.0005 else 0.9, wind_accel * 0.4)
	var fric_cfg: float = float(pcfg.get("friction_decel", 0.0))
	if fric_cfg > 0.0:
		cp.damping_min = clampf(fric_cfg * 0.04, 0.1, 4.0)
		cp.damping_max = cp.damping_min * 1.4
	var rot_spd: float = float(pcfg.get("rot_speed", 0.0))
	var rot_err: float = absf(float(pcfg.get("rot_rate_err", 0.0)))
	if absf(rot_spd) > 0.001 or rot_err > 0.001:
		var r_base: float = absf(rot_spd) * 45.0
		var r_var: float = rot_err * 45.0
		cp.angular_velocity_min = -(r_base + r_var)
		cp.angular_velocity_max = r_base + r_var
	cp.initial_velocity_min = 0.45
	cp.initial_velocity_max = 1.45 + clampf(vel_err * 2.5, 0.0, 1.8)
	var p_init_sz: float = maxf(0.05, float(pcfg.get("initial_size", 0.0)))
	var sc_p: float = clampf(scale_override if scale_override > 0.0 else p_init_sz, 0.15, 2.2)
	var exp_r: float = clampf(float(pcfg.get("expansion_rate", 0.0)) * 2.5, -0.5, 2.4)
	var exp_err: float = clampf(absf(float(pcfg.get("expansion_rate_err", 0.0))) * 2.5, 0.0, 0.65)
	if absf(exp_r) > 0.05 or exp_err > 0.01:
		var sc_curve := Curve.new()
		sc_curve.add_point(Vector2(0.0, 1.0))
		sc_curve.add_point(Vector2(1.0, clampf(1.0 + exp_r, 0.25, 3.2)))
		cp.scale_amount_curve = sc_curve
		if exp_err > 0.01:
			cp.scale_amount_min = clampf(1.0 - exp_err * 0.4, 0.55, 1.0)
			cp.scale_amount_max = clampf(1.0 + exp_err * 0.5, 1.0, 1.65)
	var pc_arr: Array = pcfg.get("color", []) as Array
	var use_rgb: Array = pc_arr if (pc_arr.size() >= 3 and (int(pc_arr[0]) + int(pc_arr[1]) + int(pc_arr[2])) > 0) else fallback_color
	var cvar_a: Array = pcfg.get("color_var", [0, 0, 0]) as Array
	var vr: float = float(cvar_a[0]) / 255.0 if cvar_a.size() > 0 else 0.0
	var vg: float = float(cvar_a[1]) / 255.0 if cvar_a.size() > 1 else 0.0
	var vb: float = float(cvar_a[2]) / 255.0 if cvar_a.size() > 2 else 0.0
	var base_r: float = float(use_rgb[0]) / 255.0
	var base_g: float = float(use_rgb[1]) / 255.0
	var base_b: float = float(use_rgb[2]) / 255.0
	if vr > 0.005 or vg > 0.005 or vb > 0.005:
		var init_ramp := Gradient.new()
		init_ramp.set_color(0, Color(clampf(base_r - vr, 0.0, 1.0), clampf(base_g - vg, 0.0, 1.0), clampf(base_b - vb, 0.0, 1.0), 1.0))
		init_ramp.set_color(1, Color(clampf(base_r + vr, 0.0, 1.0), clampf(base_g + vg, 0.0, 1.0), clampf(base_b + vb, 0.0, 1.0), 1.0))
		cp.color_initial_ramp = init_ramp
	var a_init: float = clampf(float(pcfg.get("fade_alpha_initial", 160)) / 255.0, 0.12, 0.92)
	var a_amt: float = float(pcfg.get("fade_alpha_amt", 0))
	var a_time_ms: float = maxf(0.0, float(pcfg.get("fade_alpha_time", 0)))
	var a_start_t: float = clampf((a_time_ms * 0.001) / maxf(0.25, base_life_s), 0.05, 0.85) if a_time_ms > 0.0 else 0.0
	var a_end: float = clampf(a_init - (a_amt / 255.0 if a_amt > 0.0 else a_init * 0.85), 0.0, a_init)
	var b_init: float = clampf(float(pcfg.get("fade_to_black_initial", 255)) / 255.0, 0.0, 1.0)
	var b_amt: float = clampf(float(pcfg.get("fade_to_black_amt", 0)) / 255.0, 0.0, 1.0)
	var b_time_ms: float = maxf(0.0, float(pcfg.get("fade_to_black_time", 0)))
	var b_t: float = clampf((b_time_ms * 0.001) / maxf(0.25, base_life_s), 0.10, 0.90) if b_time_ms > 0.0 else 0.5
	var b_end: float = clampf(b_init - b_amt, 0.0, 1.0)
	var grad := Gradient.new()
	grad.set_color(0, Color(base_r * b_init, base_g * b_init, base_b * b_init, a_init * 0.55))
	grad.set_color(1, Color(base_r * b_end, base_g * b_end, base_b * b_end, a_end * 0.35))
	if a_start_t > 0.06 and a_start_t < 0.90:
		var mid_b: float = lerpf(b_init, b_end, clampf(a_start_t / maxf(0.05, b_t), 0.0, 1.0))
		grad.add_point(a_start_t, Color(base_r * mid_b, base_g * mid_b, base_b * mid_b, a_init * 0.52))
	elif b_time_ms > 0.0 and b_t > 0.10 and b_t < 0.90:
		var mid_a: float = lerpf(a_init * 0.55, a_end * 0.35, b_t)
		grad.add_point(b_t, Color(base_r * b_end, base_g * b_end, base_b * b_end, mid_a))
	cp.color_ramp = grad
	var pflags: int = int(pcfg.get("flags", 0))
	var start_f: int = maxi(0, int(pcfg.get("start_anim_frame", 0)))
	var final_f: int = maxi(start_f, int(pcfg.get("final_anim_frame", 0)))
	var anim_spd: float = maxf(0.0, float(pcfg.get("anim_speed", 0.0)))
	var pmat := StandardMaterial3D.new()
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if (pflags & FLAG_DRAW_OPAQUE) == 0:
		pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pmat.vertex_color_use_as_albedo = true
	pmat.albedo_color = Color.WHITE
	if final_f > start_f or anim_spd > 0.01:
		pmat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		pmat.particles_anim_h_frames = maxi(1, final_f - start_f + 1)
		pmat.particles_anim_v_frames = 1
		pmat.particles_anim_loop = (pflags & FLAG_CYCLE_ANIM) != 0
		cp.anim_speed_min = anim_spd * 0.08
		cp.anim_speed_max = anim_spd * 0.12
		cp.anim_offset_min = float(start_f) / float(maxi(1, final_f + 1))
		cp.anim_offset_max = float(final_f) / float(maxi(1, final_f + 1))
	else:
		pmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	var sx: float = maxf(0.0, float(pcfg.get("stretch_x", 0.0)))
	var sy: float = maxf(0.0, float(pcfg.get("stretch_y", 0.0)))
	var trail_m: float = float(pcfg.get("trail_len_mult", 0.0))
	var q_w: float = sc_p * clampf(1.0 + sx * 2.0, 1.0, 2.8)
	var q_h: float = sc_p * clampf(1.0 + sy * 2.0, 1.0, 3.2)
	if trail_m > 1.5 and (pflags & (FLAG_SPEED_TRAIL | FLAG_VERT_TRAIL | FLAG_SCREEN_TRAIL)) != 0:
		q_h = maxf(q_h, sc_p * clampf(1.0 + trail_m * 0.01, 1.15, 2.8))
	var qm := QuadMesh.new()
	qm.size = Vector2(q_w, q_h)
	qm.material = pmat
	cp.mesh = qm
	var create_r: float = float(pcfg.get("create_range", 0.0))
	cp.visibility_range_end = clampf(create_r, 24.0, 140.0) if create_r > 1.0 else 75.0

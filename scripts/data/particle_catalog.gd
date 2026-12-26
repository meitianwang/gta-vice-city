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

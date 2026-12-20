extends RefCounted
class_name TimeCycleData
## 全天候 24 小时 52 列天空光照、多层云彩、日冕精灵、建筑/动态物体双通道环境光、地面投光与 64 小时双天气连续插值表

const WEATHER_TYPES: Array[String] = ["SUNNY", "CLOUDY", "RAINY", "FOGGY", "EXTRASUNNY", "HURRICANE"]
const WEATHER_ID_TO_NAME: Array[String] = ["SUNNY", "CLOUDY", "RAINY", "FOGGY", "EXTRASUNNY", "HURRICANE"]
const DATA_52_PATH: String = "res://scripts/data/vc_timecyc_52.json"

## 64 小时自然天气轮转表（0=SUNNY, 1=CLOUDY, 2=RAINY, 3=FOGGY, 4=EXTRASUNNY, 5=HURRICANE）
const WEATHER_LIST_NORMAL: Array[int] = [
	4, 4, 4, 4, 4, 4, 4, 4, 0, 0, 0, 4, 4, 4, 0, 0,
	0, 4, 4, 4, 4, 0, 0, 4, 4, 4, 4, 4, 4, 4, 4, 4,
	4, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 2, 2, 2,
	1, 0, 0, 0, 0, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4,
]

const WEATHER_LIST_HURRICANE: Array[int] = [
	4, 4, 4, 4, 4, 4, 4, 4, 0, 0, 0, 4, 4, 4, 0, 0,
	0, 4, 4, 1, 5, 5, 1, 0, 4, 4, 4, 4, 4, 4, 4, 4,
	4, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 5, 5, 5,
	1, 0, 0, 0, 0, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4,
]

const EXTRA_COLOURS: Array[int] = [
	0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11,
	12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23,
]

const INTERIOR_EXTRA_COLOUR_INDEX: Dictionary = {
	"int_club": 0,
	"int_stripclb": 1,
	"int_hotel": 2,
	"int_bank": 3,
	"int_polhq": 4,
	"int_mall": 5,
	"int_range": 6,
	"int_mansion": 7,
	"int_stadint": 8,
	"int_concerth": 11,
	"int_poulet": 12,
	"int_bar": 14,
	"int_recstudio": 16,
	"int_printworks": 17,
	"int_caferobina": 18,
	"int_kaufman": 19,
	"int_lawyers": 20,
	"int_apt3c": 21,
}

static var _loaded: bool = false
static var _blocks: Dictionary = {}


static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var raw: String = ""
	if FileAccess.file_exists(DATA_52_PATH):
		raw = FileAccess.get_file_as_string(DATA_52_PATH)
	else:
		var abs_p: String = ProjectSettings.globalize_path(DATA_52_PATH)
		if FileAccess.file_exists(abs_p):
			raw = FileAccess.get_file_as_string(abs_p)
	if raw != "":
		var parsed: Variant = JSON.parse_string(raw)
		if parsed is Dictionary:
			_blocks = parsed as Dictionary


static func weather_name_from_id(wid: int) -> String:
	return WEATHER_ID_TO_NAME[clampi(wid, 0, WEATHER_ID_TO_NAME.size() - 1)]


static func get_scheduled_weather_pair(total_hours_index: int, hurricane_region: bool = false) -> Array[String]:
	var lst: Array[int] = WEATHER_LIST_HURRICANE if hurricane_region else WEATHER_LIST_NORMAL
	var i0: int = posmod(total_hours_index, 64)
	var i1: int = (i0 + 1) & 63
	return [weather_name_from_id(lst[i0]), weather_name_from_id(lst[i1])]


static func resolve_extra_colour_index(interior_id: String, active_mission: String = "") -> int:
	if interior_id == "":
		return -1
	if interior_id == "int_stadint":
		if active_mission == "stadium_bloodring":
			return 9
		if active_mission == "stadium_hotring":
			return 10
		return 8
	return int(INTERIOR_EXTRA_COLOUR_INDEX.get(interior_id, -1))


static func _c255(row: Array, idx: int) -> Color:
	return Color(float(row[idx]) / 255.0, float(row[idx + 1]) / 255.0, float(row[idx + 2]) / 255.0, 1.0)


static func _c255_rgba(row: Array, idx: int) -> Color:
	return Color(float(row[idx]) / 255.0, float(row[idx + 1]) / 255.0, float(row[idx + 2]) / 255.0, float(row[idx + 3]) / 255.0)


static func _row_to_dict(row: Array) -> Dictionary:
	var amb_c: Color = _c255(row, 0)
	var amb_obj_c: Color = _c255(row, 3)
	var amb_bl_c: Color = _c255(row, 6)
	var amb_obj_bl_c: Color = _c255(row, 9)
	var dir_c: Color = _c255(row, 12)
	var sky_top_c: Color = _c255(row, 15)
	var sky_bot_c: Color = _c255(row, 18)
	var sun_core_c: Color = _c255(row, 21)
	var sun_corona_c: Color = _c255(row, 24)
	var low_clouds_c: Color = _c255(row, 36)
	var top_cloud_c: Color = _c255(row, 39)
	var bot_cloud_c: Color = _c255(row, 42)
	var blur_c: Color = _c255(row, 45)
	var water_c: Color = _c255_rgba(row, 48)
	return {
		"raw_52": row,
		"amb": amb_c,
		"ambient": amb_c,
		"amb_obj": amb_obj_c,
		"amb_bl": amb_bl_c,
		"amb_obj_bl": amb_obj_bl_c,
		"dir": dir_c,
		"sun_color": dir_c,
		"sky_top": sky_top_c,
		"sky_bot": sky_bot_c,
		"fog": sky_bot_c.lerp(low_clouds_c, 0.25),
		"sun_core": sun_core_c,
		"sun_corona": sun_corona_c,
		"sun_size": float(row[27]),
		"sprite_size": float(row[28]),
		"sprite_brightness": float(row[29]),
		"shadow_strength": float(row[30]) / 255.0,
		"light_shadow_strength": float(row[31]) / 255.0,
		"pole_shadow_strength": float(row[32]) / 255.0,
		"far_clip": float(row[33]),
		"fog_start": float(row[34]),
		"light_on_ground": float(row[35]),
		"low_clouds": low_clouds_c,
		"top_cloud": top_cloud_c,
		"bottom_cloud": bot_cloud_c,
		"blur": blur_c,
		"water": water_c,
	}


static func _lerp_row52(a: Array, b: Array, t: float) -> Array:
	var out: Array = []
	out.resize(52)
	for i: int in range(52):
		out[i] = lerpf(float(a[i]), float(b[i]), t)
	return out


static func sample_raw_52(weather: String, hour: float) -> Array:
	_ensure_loaded()
	var key: String = weather.to_upper()
	if not _blocks.has(key):
		key = "SUNNY"
	var arr: Array = _blocks.get(key, []) as Array
	if arr.size() < 24:
		var fb: Array = []
		fb.resize(52)
		return fb
	var h_wrap: float = fposmod(hour, 24.0)
	var h0: int = int(floor(h_wrap)) % 24
	var h1: int = (h0 + 1) % 24
	var t: float = h_wrap - floor(h_wrap)
	return _lerp_row52(arr[h0] as Array, arr[h1] as Array, t)


static func sample_extra_colour(idx: int) -> Dictionary:
	_ensure_loaded()
	var arr: Array = _blocks.get("EXTRACOLOURS", []) as Array
	if arr.is_empty():
		return {"amb": Color(0.2, 0.2, 0.2), "amb_obj": Color(0.2, 0.2, 0.2), "dir": Color(0.5, 0.5, 0.5), "sky_top": Color.BLACK, "sky_bot": Color.BLACK, "blur": Color(0.2, 0.15, 0.05), "far_clip": 2000.0, "fog_start": 100.0}
	var row: Array = arr[clampi(idx, 0, arr.size() - 1)] as Array
	return _row_to_dict(row)


static func sample(weather: String, hour: float) -> Dictionary:
	return _row_to_dict(sample_raw_52(weather, hour))


static func sample_dual_weather(old_weather: String, new_weather: String, blend_t: float, hour: float) -> Dictionary:
	var r0: Array = sample_raw_52(old_weather, hour)
	if old_weather == new_weather or blend_t <= 0.0005:
		return _row_to_dict(r0)
	var r1: Array = sample_raw_52(new_weather, hour)
	if blend_t >= 0.9995:
		return _row_to_dict(r1)
	return _row_to_dict(_lerp_row52(r0, r1, clampf(blend_t, 0.0, 1.0)))

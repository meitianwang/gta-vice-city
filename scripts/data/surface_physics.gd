extends RefCounted
class_name SurfacePhysics
## 35 类碰撞表面材质到橡胶附着力组、湿滑修正、滚阻、车辙类型与轮下粒子的完整物理映射表

enum SurfaceType {
	ROAD = 0,
	HARD = 1,
	LOOSE = 2,
	SAND = 3,
	WET = 4,
	GRASS = 5,
}

enum AdhesiveGroup {
	RUBBER = 0,
	HARD = 1,
	ROAD = 2,
	LOOSE = 3,
	SAND = 4,
	WET = 5,
}

## 橡胶轮胎对 6 大附着力组的基准摩擦系数（按柏油路 Road = 4.5 归一化：4.5/4.5, 3.6/4.5, 3.2/4.5, 2.4/4.5, 2.0/4.5）
const RUBBER_ADHESION_NORM: Dictionary = {
	AdhesiveGroup.RUBBER: 1.000,
	AdhesiveGroup.ROAD: 1.000,
	AdhesiveGroup.HARD: 0.800,
	AdhesiveGroup.LOOSE: 0.711,
	AdhesiveGroup.WET: 0.533,
	AdhesiveGroup.SAND: 0.444,
}

## 表面分类基础配置（Road=1.000, Hard=0.800, Loose=0.711, Wet=0.533, Sand=0.444）
const PROFILES: Dictionary = {
	SurfaceType.ROAD: {
		"name": "asphalt",
		"grip_mult": 1.000,
		"drift_mult": 1.000,
		"rolling_drag": 1.00,
		"skidmark": "asphalt",
		"particle": "RUBBER_SMOKE",
		"dust_color": Color(0.76, 0.78, 0.82, 0.42),
		"screech": true,
	},
	SurfaceType.HARD: {
		"name": "concrete",
		"grip_mult": 0.800,
		"drift_mult": 0.820,
		"rolling_drag": 1.04,
		"skidmark": "asphalt",
		"particle": "RUBBER_SMOKE",
		"dust_color": Color(0.84, 0.82, 0.78, 0.36),
		"screech": true,
	},
	SurfaceType.LOOSE: {
		"name": "gravel",
		"grip_mult": 0.711,
		"drift_mult": 0.660,
		"rolling_drag": 1.24,
		"skidmark": "dirt",
		"particle": "SAND",
		"dust_color": Color(0.72, 0.64, 0.50, 0.56),
		"screech": false,
	},
	SurfaceType.SAND: {
		"name": "sand",
		"grip_mult": 0.444,
		"drift_mult": 0.460,
		"rolling_drag": 1.48,
		"skidmark": "sand",
		"particle": "SAND",
		"dust_color": Color(0.95, 0.85, 0.62, 0.64),
		"screech": false,
	},
	SurfaceType.WET: {
		"name": "wet_surface",
		"grip_mult": 0.533,
		"drift_mult": 0.540,
		"rolling_drag": 1.08,
		"skidmark": "none",
		"particle": "WATER_SPARK",
		"dust_color": Color(0.80, 0.88, 0.96, 0.52),
		"screech": false,
	},
	SurfaceType.GRASS: {
		"name": "grass",
		"grip_mult": 0.711,
		"drift_mult": 0.650,
		"rolling_drag": 1.26,
		"skidmark": "mud",
		"particle": "WHEEL_DIRT",
		"dust_color": Color(0.44, 0.56, 0.34, 0.45),
		"screech": false,
	},
}

## wet_mode: 0 => (1.0 - 0.25 * wet), 1 => (1.0 - 0.40 * wet), 2 => (1.0 + 0.50 * wet), 3 => 1.0
const COL_MATERIALS: Array[Dictionary] = [
	{"id": 0, "name": "default_road", "group": AdhesiveGroup.ROAD, "surf": SurfaceType.ROAD, "wet_mode": 0, "drag": 1.00, "skid": "asphalt", "particle": "RUBBER_SMOKE", "screech": true},
	{"id": 1, "name": "tarmac", "group": AdhesiveGroup.ROAD, "surf": SurfaceType.ROAD, "wet_mode": 0, "drag": 1.00, "skid": "asphalt", "particle": "RUBBER_SMOKE", "screech": true},
	{"id": 2, "name": "grass", "group": AdhesiveGroup.LOOSE, "surf": SurfaceType.GRASS, "wet_mode": 1, "drag": 1.26, "skid": "mud", "particle": "WHEEL_DIRT", "screech": false},
	{"id": 3, "name": "gravel", "group": AdhesiveGroup.LOOSE, "surf": SurfaceType.LOOSE, "wet_mode": 3, "drag": 1.24, "skid": "dirt", "particle": "SAND", "screech": false},
	{"id": 4, "name": "mud_dry", "group": AdhesiveGroup.HARD, "surf": SurfaceType.HARD, "wet_mode": 0, "drag": 1.12, "skid": "mud", "particle": "WHEEL_DIRT", "screech": false},
	{"id": 5, "name": "pavement", "group": AdhesiveGroup.ROAD, "surf": SurfaceType.ROAD, "wet_mode": 0, "drag": 1.00, "skid": "asphalt", "particle": "RUBBER_SMOKE", "screech": true},
	{"id": 6, "name": "car_body", "group": AdhesiveGroup.HARD, "surf": SurfaceType.HARD, "wet_mode": 1, "drag": 1.04, "skid": "none", "particle": "SPARK", "screech": false},
	{"id": 7, "name": "glass", "group": AdhesiveGroup.HARD, "surf": SurfaceType.HARD, "wet_mode": 1, "drag": 1.02, "skid": "none", "particle": "GLASS", "screech": false},
	{"id": 8, "name": "transparent_cloth", "group": AdhesiveGroup.HARD, "surf": SurfaceType.HARD, "wet_mode": 0, "drag": 1.06, "skid": "none", "particle": "SMOKE", "screech": false},
	{"id": 9, "name": "garage_door", "group": AdhesiveGroup.HARD, "surf": SurfaceType.HARD, "wet_mode": 1, "drag": 1.04, "skid": "none", "particle": "SPARK_SMALL", "screech": false},
	{"id": 10, "name": "car_panel", "group": AdhesiveGroup.HARD, "surf": SurfaceType.HARD, "wet_mode": 1, "drag": 1.04, "skid": "none", "particle": "SPARK_SMALL", "screech": false},
	{"id": 11, "name": "thick_metal_plate", "group": AdhesiveGroup.HARD, "surf": SurfaceType.HARD, "wet_mode": 1, "drag": 1.02, "skid": "asphalt", "particle": "SPARK_SMALL", "screech": true},
	{"id": 12, "name": "scaffold_pole", "group": AdhesiveGroup.HARD, "surf": SurfaceType.HARD, "wet_mode": 1, "drag": 1.04, "skid": "none", "particle": "SPARK_SMALL", "screech": false},
	{"id": 13, "name": "lamp_post", "group": AdhesiveGroup.HARD, "surf": SurfaceType.HARD, "wet_mode": 1, "drag": 1.04, "skid": "none", "particle": "SPARK_SMALL", "screech": false},
	{"id": 14, "name": "fire_hydrant", "group": AdhesiveGroup.HARD, "surf": SurfaceType.HARD, "wet_mode": 1, "drag": 1.04, "skid": "none", "particle": "WATER_HYDRANT", "screech": false},
	{"id": 15, "name": "girder", "group": AdhesiveGroup.HARD, "surf": SurfaceType.HARD, "wet_mode": 1, "drag": 1.02, "skid": "asphalt", "particle": "SPARK_SMALL", "screech": true},
	{"id": 16, "name": "metal_chain_fence", "group": AdhesiveGroup.HARD, "surf": SurfaceType.HARD, "wet_mode": 1, "drag": 1.04, "skid": "none", "particle": "SPARK_SMALL", "screech": false},
	{"id": 17, "name": "ped", "group": AdhesiveGroup.RUBBER, "surf": SurfaceType.ROAD, "wet_mode": 1, "drag": 1.00, "skid": "blood", "particle": "BLOOD", "screech": false},
	{"id": 18, "name": "sand", "group": AdhesiveGroup.SAND, "surf": SurfaceType.SAND, "wet_mode": 2, "drag": 1.48, "skid": "sand", "particle": "SAND", "screech": false},
	{"id": 19, "name": "water", "group": AdhesiveGroup.WET, "surf": SurfaceType.WET, "wet_mode": 3, "drag": 1.16, "skid": "none", "particle": "WATER_SPARK", "screech": false},
	{"id": 20, "name": "wood_crates", "group": AdhesiveGroup.ROAD, "surf": SurfaceType.ROAD, "wet_mode": 0, "drag": 1.05, "skid": "asphalt", "particle": "WOOD_SPLINTERS", "screech": false},
	{"id": 21, "name": "wood_bench", "group": AdhesiveGroup.ROAD, "surf": SurfaceType.ROAD, "wet_mode": 0, "drag": 1.05, "skid": "asphalt", "particle": "WOOD_SPLINTERS", "screech": false},
	{"id": 22, "name": "wood_solid", "group": AdhesiveGroup.ROAD, "surf": SurfaceType.ROAD, "wet_mode": 0, "drag": 1.03, "skid": "asphalt", "particle": "RUBBER_SMOKE", "screech": false},
	{"id": 23, "name": "rubber", "group": AdhesiveGroup.RUBBER, "surf": SurfaceType.ROAD, "wet_mode": 1, "drag": 1.02, "skid": "asphalt", "particle": "RUBBER_SMOKE", "screech": true},
	{"id": 24, "name": "plastic", "group": AdhesiveGroup.HARD, "surf": SurfaceType.HARD, "wet_mode": 1, "drag": 1.04, "skid": "none", "particle": "SMOKE", "screech": false},
	{"id": 25, "name": "hedge", "group": AdhesiveGroup.LOOSE, "surf": SurfaceType.GRASS, "wet_mode": 0, "drag": 1.32, "skid": "mud", "particle": "TREE_LEAVES", "screech": false},
	{"id": 26, "name": "steep_cliff", "group": AdhesiveGroup.LOOSE, "surf": SurfaceType.LOOSE, "wet_mode": 1, "drag": 1.28, "skid": "dirt", "particle": "SAND", "screech": false},
	{"id": 27, "name": "container", "group": AdhesiveGroup.HARD, "surf": SurfaceType.HARD, "wet_mode": 1, "drag": 1.02, "skid": "asphalt", "particle": "SPARK_SMALL", "screech": true},
	{"id": 28, "name": "news_vendor", "group": AdhesiveGroup.HARD, "surf": SurfaceType.HARD, "wet_mode": 1, "drag": 1.04, "skid": "none", "particle": "DEBRIS", "screech": false},
	{"id": 29, "name": "wheelbase", "group": AdhesiveGroup.RUBBER, "surf": SurfaceType.ROAD, "wet_mode": 1, "drag": 1.00, "skid": "none", "particle": "RUBBER_SMOKE", "screech": false},
	{"id": 30, "name": "cardboard_box", "group": AdhesiveGroup.LOOSE, "surf": SurfaceType.LOOSE, "wet_mode": 0, "drag": 1.18, "skid": "none", "particle": "DEBRIS", "screech": false},
	{"id": 31, "name": "transparent_stone", "group": AdhesiveGroup.HARD, "surf": SurfaceType.HARD, "wet_mode": 0, "drag": 1.04, "skid": "asphalt", "particle": "RUBBER_SMOKE", "screech": true},
	{"id": 32, "name": "metal_gate", "group": AdhesiveGroup.HARD, "surf": SurfaceType.HARD, "wet_mode": 1, "drag": 1.04, "skid": "none", "particle": "SPARK_SMALL", "screech": false},
	{"id": 33, "name": "sand_beach", "group": AdhesiveGroup.SAND, "surf": SurfaceType.SAND, "wet_mode": 2, "drag": 1.48, "skid": "sand", "particle": "SAND", "screech": false},
	{"id": 34, "name": "concrete_beach", "group": AdhesiveGroup.ROAD, "surf": SurfaceType.ROAD, "wet_mode": 0, "drag": 1.00, "skid": "asphalt", "particle": "RUBBER_SMOKE", "screech": true},
]

const SURFACE_GRID_PATH: String = "res://assets/vc/world/col/vc_surface_grid.bin"

static var _grid_loaded: bool = false
static var _grid_valid: bool = false
static var _grid_ver: int = 0
static var _grid_nx: int = 0
static var _grid_nz: int = 0
static var _grid_min_x: float = -2100.0
static var _grid_min_z: float = -2000.0
static var _grid_cell_m: float = 2.5
static var _grid_cells: PackedByteArray = PackedByteArray()


static func _ensure_grid_loaded() -> void:
	if _grid_loaded:
		return
	_grid_loaded = true
	var f: FileAccess = FileAccess.open(SURFACE_GRID_PATH, FileAccess.READ)
	if f == null:
		var abs_p: String = ProjectSettings.globalize_path(SURFACE_GRID_PATH)
		if FileAccess.file_exists(abs_p):
			f = FileAccess.open(abs_p, FileAccess.READ)
	if f == null or f.get_length() < 28:
		return
	var magic: String = f.get_buffer(4).get_string_from_ascii()
	var ver: int = f.get_32()
	var min_x: float = f.get_float()
	var min_z: float = f.get_float()
	var cell_m: float = f.get_float()
	var nx: int = f.get_32()
	var nz: int = f.get_32()
	var expected_bytes: int = nx * nz * 2
	if magic != "VCSG" or (ver != 1 and ver != 2) or nx <= 0 or nz <= 0 or cell_m <= 0.0:
		return
	var buf: PackedByteArray = f.get_buffer(expected_bytes)
	if buf.size() < expected_bytes:
		return
	_grid_ver = ver
	_grid_nx = nx
	_grid_nz = nz
	_grid_min_x = min_x
	_grid_min_z = min_z
	_grid_cell_m = cell_m
	_grid_cells = buf
	_grid_valid = true


static func get_wet_multiplier(col_id: int, road_wetness: float) -> float:
	var w: float = clampf(road_wetness, 0.0, 1.0)
	if w <= 0.001:
		return 1.0
	var cid: int = clampi(col_id, 0, COL_MATERIALS.size() - 1)
	var wm: int = int(COL_MATERIALS[cid]["wet_mode"])
	if wm == 0:
		return 1.0 - 0.25 * w
	if wm == 1:
		return 1.0 - 0.40 * w
	if wm == 2:
		return 1.0 + 0.50 * w
	return 1.0


static func get_col_material_spec(col_id: int) -> Dictionary:
	var cid: int = clampi(col_id, 0, COL_MATERIALS.size() - 1)
	return COL_MATERIALS[cid]


static func get_col_base_grip(col_id: int) -> float:
	var spec: Dictionary = get_col_material_spec(col_id)
	var grp: int = int(spec["group"])
	return float(RUBBER_ADHESION_NORM.get(grp, 1.0))


static func sample_col_material(pos: Vector3) -> int:
	_ensure_grid_loaded()
	if _grid_valid:
		var ix: int = int(floor((pos.x - _grid_min_x) / _grid_cell_m))
		var iz: int = int(floor((pos.z - _grid_min_z) / _grid_cell_m))
		if ix >= 0 and ix < _grid_nx and iz >= 0 and iz < _grid_nz:
			var off: int = (iz * _grid_nx + ix) * 2
			var raw_b: int = int(_grid_cells[off])
			var qy: int = int(_grid_cells[off + 1])
			if qy != 255:
				var cell_y: float = float(qy) / 6.0 - 6.0
				if pos.y > cell_y + 3.6:
					return 1
				if _grid_ver == 2:
					return clampi(raw_b, 0, 34)
				match raw_b:
					SurfaceType.HARD: return 11
					SurfaceType.LOOSE: return 3
					SurfaceType.SAND: return 18
					SurfaceType.WET: return 19
					SurfaceType.GRASS: return 2
					_: return 1
	return 1


static func sample_wheel_surface(pos: Vector3, road_wetness: float) -> Dictionary:
	var col_id: int = sample_col_material(pos)
	var spec: Dictionary = get_col_material_spec(col_id)
	var grp: int = int(spec["group"])
	var base_grip: float = float(RUBBER_ADHESION_NORM.get(grp, 1.0))
	var wet_mult: float = get_wet_multiplier(col_id, road_wetness)
	var eff_grip: float = clampf(base_grip * wet_mult, 0.25, 1.15)
	var st: int = int(spec["surf"])
	var base_prof: Dictionary = PROFILES.get(st, PROFILES[SurfaceType.ROAD])
	var screech_ok: bool = bool(spec["screech"]) and road_wetness < 0.72
	var part_type: String = "WATER_SPARK" if (road_wetness >= 0.55 and grp in [AdhesiveGroup.ROAD, AdhesiveGroup.HARD, AdhesiveGroup.WET]) else String(spec["particle"])
	return {
		"col_id": col_id,
		"name": String(spec["name"]),
		"group": grp,
		"surface_type": st,
		"base_grip": base_grip,
		"wet_mult": wet_mult,
		"grip_mult": eff_grip,
		"drift_mult": clampf(float(base_prof["drift_mult"]) * wet_mult, 0.25, 1.15),
		"rolling_drag": float(spec["drag"]),
		"skidmark": "none" if road_wetness >= 0.65 and String(spec["skid"]) == "asphalt" else String(spec["skid"]),
		"particle": part_type,
		"dust_color": base_prof["dust_color"] as Color,
		"screech": screech_ok,
	}


static func sample_surface(pos: Vector3, road_wetness: float) -> int:
	var col_id: int = sample_col_material(pos)
	var spec: Dictionary = get_col_material_spec(col_id)
	var st: int = int(spec["surf"])
	if (st == SurfaceType.ROAD or st == SurfaceType.HARD) and road_wetness >= 0.65:
		return SurfaceType.WET
	return st


static func get_profile(surface_type: int) -> Dictionary:
	return PROFILES.get(surface_type, PROFILES[SurfaceType.ROAD])

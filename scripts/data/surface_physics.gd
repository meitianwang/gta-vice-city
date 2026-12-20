extends RefCounted
class_name SurfacePhysics
## 全地形轮胎附着力、打滑声学与扬尘粒子物理矩阵

enum SurfaceType {
	ROAD = 0,
	HARD = 1,
	LOOSE = 2,
	SAND = 3,
	WET = 4,
	GRASS = 5,
}

## 各材质对应的胎面抓地系数、滚阻系数、侧滑阈值与扬尘颜色
const PROFILES: Dictionary = {
	SurfaceType.ROAD: {
		"name": "asphalt",
		"grip_mult": 1.00,
		"drift_mult": 1.00,
		"rolling_drag": 1.00,
		"dust_color": Color(0.76, 0.78, 0.82, 0.42),
		"screech": true,
	},
	SurfaceType.HARD: {
		"name": "concrete",
		"grip_mult": 1.00,
		"drift_mult": 0.98,
		"rolling_drag": 1.02,
		"dust_color": Color(0.84, 0.82, 0.78, 0.36),
		"screech": true,
	},
	SurfaceType.LOOSE: {
		"name": "gravel",
		"grip_mult": 0.71,
		"drift_mult": 0.66,
		"rolling_drag": 1.24,
		"dust_color": Color(0.72, 0.64, 0.50, 0.56),
		"screech": false,
	},
	SurfaceType.SAND: {
		"name": "sand",
		"grip_mult": 0.533,
		"drift_mult": 0.50,
		"rolling_drag": 1.48,
		"dust_color": Color(0.95, 0.85, 0.62, 0.64),
		"screech": false,
	},
	SurfaceType.WET: {
		"name": "wet_road",
		"grip_mult": 0.80,
		"drift_mult": 0.72,
		"rolling_drag": 1.06,
		"dust_color": Color(0.80, 0.88, 0.96, 0.52),
		"screech": true,
	},
	SurfaceType.GRASS: {
		"name": "grass",
		"grip_mult": 0.444,
		"drift_mult": 0.46,
		"rolling_drag": 1.28,
		"dust_color": Color(0.44, 0.56, 0.34, 0.45),
		"screech": false,
	},
}


const SURFACE_GRID_PATH: String = "res://assets/vc/world/col/vc_surface_grid.bin"

static var _grid_loaded: bool = false
static var _grid_valid: bool = false
static var _grid_nx: int = 0
static var _grid_nz: int = 0
static var _grid_min_x: float = -2000.0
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
	if magic != "VCSG" or ver != 1 or nx <= 0 or nz <= 0 or cell_m <= 0.0:
		return
	var buf: PackedByteArray = f.get_buffer(expected_bytes)
	if buf.size() < expected_bytes:
		return
	_grid_nx = nx
	_grid_nz = nz
	_grid_min_x = min_x
	_grid_min_z = min_z
	_grid_cell_m = cell_m
	_grid_cells = buf
	_grid_valid = true


static func sample_surface(pos: Vector3, road_wetness: float) -> int:
	_ensure_grid_loaded()
	if _grid_valid:
		var ix: int = int(floor((pos.x - _grid_min_x) / _grid_cell_m))
		var iz: int = int(floor((pos.z - _grid_min_z) / _grid_cell_m))
		if ix >= 0 and ix < _grid_nx and iz >= 0 and iz < _grid_nz:
			var off: int = (iz * _grid_nx + ix) * 2
			var st: int = int(_grid_cells[off])
			var qy: int = int(_grid_cells[off + 1])
			if qy != 255:
				var cell_y: float = float(qy) / 6.0 - 6.0
				if pos.y > cell_y + 3.6:
					return SurfaceType.WET if road_wetness >= 0.45 else SurfaceType.ROAD
				if (st == SurfaceType.ROAD or st == SurfaceType.HARD) and road_wetness >= 0.45:
					return SurfaceType.WET
				return clampi(st, SurfaceType.ROAD, SurfaceType.GRASS)
	return SurfaceType.WET if road_wetness >= 0.45 else SurfaceType.ROAD


static func get_profile(surface_type: int) -> Dictionary:
	return PROFILES.get(surface_type, PROFILES[SurfaceType.ROAD])

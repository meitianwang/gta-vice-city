extends RefCounted
class_name SurfacePhysics
## 罪恶都市全地形轮胎附着力、打滑声学与扬尘粒子物理矩阵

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
		"grip_mult": 0.94,
		"drift_mult": 0.96,
		"rolling_drag": 1.02,
		"dust_color": Color(0.84, 0.82, 0.78, 0.36),
		"screech": true,
	},
	SurfaceType.LOOSE: {
		"name": "gravel",
		"grip_mult": 0.74,
		"drift_mult": 0.68,
		"rolling_drag": 1.24,
		"dust_color": Color(0.72, 0.64, 0.50, 0.56),
		"screech": false,
	},
	SurfaceType.SAND: {
		"name": "sand",
		"grip_mult": 0.62,
		"drift_mult": 0.56,
		"rolling_drag": 1.48,
		"dust_color": Color(0.95, 0.85, 0.62, 0.64),
		"screech": false,
	},
	SurfaceType.WET: {
		"name": "wet_road",
		"grip_mult": 0.72,
		"drift_mult": 0.64,
		"rolling_drag": 1.06,
		"dust_color": Color(0.80, 0.88, 0.96, 0.52),
		"screech": true,
	},
	SurfaceType.GRASS: {
		"name": "grass",
		"grip_mult": 0.78,
		"drift_mult": 0.72,
		"rolling_drag": 1.22,
		"dust_color": Color(0.44, 0.56, 0.34, 0.45),
		"screech": false,
	},
}


static func sample_surface(pos: Vector3, road_wetness: float) -> int:
	# 东岸黄金海滩 (Ocean Beach / Washington Beach / Vice Point 沙滩带)
	if pos.x >= 312.0 and pos.x <= 406.0 and absf(pos.z) <= 520.0:
		return SurfaceType.SAND
	# 绿叶高尔夫球场 (Leaf Links) 草坪与果岭
	if pos.x >= 26.0 and pos.x <= 118.0 and pos.z >= -224.0 and pos.z <= -132.0:
		return SurfaceType.GRASS
	# 海星岛庄园草坪（非主干道区域）
	if pos.x >= -55.0 and pos.x <= 75.0 and absf(pos.z) <= 115.0 and absf(pos.z) > 13.0 and absf(pos.x - 10.0) > 13.0:
		return SurfaceType.GRASS
	# 主干道与跑道沥青路面
	var on_road: bool = false
	for rx: float in GameState.all_avenue_x:
		if absf(pos.x - rx) <= 11.2:
			on_road = true
			break
	if not on_road:
		for rz: float in GameState.road_z_coords:
			if absf(pos.z - rz) <= 11.2:
				on_road = true
				break
	if on_road or (pos.z >= 520.0 and pos.x <= -120.0):
		return SurfaceType.WET if road_wetness >= 0.45 else SurfaceType.ROAD
	return SurfaceType.WET if road_wetness >= 0.55 else SurfaceType.HARD


static func get_profile(surface_type: int) -> Dictionary:
	return PROFILES.get(surface_type, PROFILES[SurfaceType.ROAD])

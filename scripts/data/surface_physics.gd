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


static func sample_surface(pos: Vector3, road_wetness: float) -> int:
	# 北角遥控越野沙滩赛道与东岛海岸线白沙滩
	if pos.x >= 655.0 and pos.x <= 915.0 and pos.z >= -905.0 and pos.z <= -650.0 and pos.y <= 15.0:
		return SurfaceType.SAND
	if pos.y <= 9.5 and pos.z >= -1300.0 and pos.z <= 1660.0:
		var beach_edge_x: float = 575.0 if pos.z < 50.0 else (465.0 if pos.z < 450.0 else 355.0)
		if pos.x >= beach_edge_x:
			return SurfaceType.SAND
	# 市中心北侧越野泥地赛场与小海地废车堆场碎石土路
	if pos.x >= -625.0 and pos.x <= -395.0 and pos.z >= -1545.0 and pos.z <= -1385.0 and pos.y <= 14.0:
		return SurfaceType.LOOSE
	if pos.x >= -1396.0 and pos.x <= -1210.0 and pos.z >= -230.0 and pos.z <= 42.0 and pos.y <= 10.0:
		return SurfaceType.LOOSE

	var in_leaf_links: bool = (pos.x >= -213.0 and pos.x <= 163.0 and pos.z >= -797.0 and pos.z <= 241.0 and pos.y <= 18.0)
	var in_starfish: bool = (pos.x >= -695.0 and pos.x <= -140.0 and pos.z >= 285.0 and pos.z <= 780.0 and pos.y <= 12.0)
	if in_leaf_links or in_starfish:
		var on_island_road: bool = false
		if GameState.city_root is ViceCityWorld:
			on_island_road = (GameState.city_root as ViceCityWorld).is_on_car_road(pos, 17.5)
		if not on_island_road:
			return SurfaceType.GRASS

	return SurfaceType.WET if road_wetness >= 0.45 else SurfaceType.ROAD


static func get_profile(surface_type: int) -> Dictionary:
	return PROFILES.get(surface_type, PROFILES[SurfaceType.ROAD])

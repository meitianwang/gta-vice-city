extends RefCounted
class_name PropPhysicsData
## 1986 罪恶都市可破坏街头道具物理参数与互动效果表

const PROFILES: Dictionary = {
	"lamppost": {
		"mass": 600.0, "smash_speed": 6.5, "hp": 35.0,
		"effect": "sparks", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.30, "up_impulse": 5.2, "spin_speed": 8.4,
	},
	"traffic_light": {
		"mass": 1200.0, "smash_speed": 8.5, "hp": 55.0,
		"effect": "sparks", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.15, "up_impulse": 4.4, "spin_speed": 6.8,
	},
	"fire_hydrant": {
		"mass": 180.0, "smash_speed": 4.2, "hp": 20.0,
		"effect": "water_geyser", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.45, "up_impulse": 7.4, "spin_speed": 11.5,
	},
	"parking_meter": {
		"mass": 60.0, "smash_speed": 3.0, "hp": 14.0,
		"effect": "coin_burst", "coin_count": 4, "explosion_radius": 0.0,
		"rebound": 1.55, "up_impulse": 6.2, "spin_speed": 12.8,
	},
	"mailbox": {
		"mass": 120.0, "smash_speed": 4.0, "hp": 22.0,
		"effect": "paper_flutter", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.40, "up_impulse": 5.8, "spin_speed": 10.2,
	},
	"newspaper_box": {
		"mass": 90.0, "smash_speed": 3.5, "hp": 18.0,
		"effect": "paper_flutter", "coin_count": 1, "explosion_radius": 0.0,
		"rebound": 1.45, "up_impulse": 5.6, "spin_speed": 11.0,
	},
	"trash_can": {
		"mass": 55.0, "smash_speed": 2.4, "hp": 12.0,
		"effect": "paper_flutter", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.60, "up_impulse": 6.0, "spin_speed": 13.5,
	},
	"traffic_cone": {
		"mass": 14.0, "smash_speed": 1.5, "hp": 5.0,
		"effect": "none", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.85, "up_impulse": 6.6, "spin_speed": 16.0,
	},
	"beach_umbrella": {
		"mass": 38.0, "smash_speed": 2.6, "hp": 12.0,
		"effect": "wood_splinter", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.55, "up_impulse": 6.4, "spin_speed": 10.6,
	},
	"beach_chair": {
		"mass": 24.0, "smash_speed": 2.0, "hp": 10.0,
		"effect": "wood_splinter", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.65, "up_impulse": 5.8, "spin_speed": 12.4,
	},
	"cafe_furniture": {
		"mass": 35.0, "smash_speed": 2.5, "hp": 12.0,
		"effect": "wood_splinter", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.55, "up_impulse": 5.6, "spin_speed": 11.8,
	},
	"park_bench": {
		"mass": 140.0, "smash_speed": 4.8, "hp": 32.0,
		"effect": "wood_splinter", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.28, "up_impulse": 4.6, "spin_speed": 7.5,
	},
	"explosive_barrel": {
		"mass": 85.0, "smash_speed": 5.5, "hp": 22.0,
		"effect": "explosion", "coin_count": 0, "explosion_radius": 10.5,
		"rebound": 1.20, "up_impulse": 8.0, "spin_speed": 14.0,
	},
	"generic": {
		"mass": 120.0, "smash_speed": 4.0, "hp": 18.0,
		"effect": "sparks", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.32, "up_impulse": 5.4, "spin_speed": 8.8,
	},
}


static func get_profile(kind: String) -> Dictionary:
	return PROFILES.get(kind, PROFILES["generic"])

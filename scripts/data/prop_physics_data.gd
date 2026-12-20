extends RefCounted
class_name PropPhysicsData
## 可破坏街头与室内陈设物理参数与破坏反应配置表

const PROFILES: Dictionary = {
	"lamppost": {
		"mass": 600.0, "smash_speed": 4.2, "hp": 120.0, "bullet_breakable": false,
		"effect": "sparks", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.30, "up_impulse": 5.2, "spin_speed": 8.4,
	},
	"streetlight": {
		"mass": 600.0, "smash_speed": 4.2, "hp": 120.0, "bullet_breakable": false,
		"effect": "sparks", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.30, "up_impulse": 5.2, "spin_speed": 8.4,
	},
	"bollard_light": {
		"mass": 85.0, "smash_speed": 2.4, "hp": 45.0, "bullet_breakable": false,
		"effect": "sparks", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.48, "up_impulse": 5.8, "spin_speed": 11.2,
	},
	"traffic_light": {
		"mass": 1200.0, "smash_speed": 5.2, "hp": 150.0, "bullet_breakable": false,
		"effect": "sparks", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.15, "up_impulse": 4.4, "spin_speed": 6.8,
	},
	"fire_hydrant": {
		"mass": 180.0, "smash_speed": 3.0, "hp": 90.0, "bullet_breakable": false,
		"effect": "water_geyser", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.45, "up_impulse": 7.4, "spin_speed": 11.5,
	},
	"gas_pump": {
		"mass": 320.0, "smash_speed": 3.4, "hp": 36.0, "bullet_breakable": true,
		"effect": "explosion", "coin_count": 0, "explosion_radius": 9.5,
		"rebound": 1.15, "up_impulse": 6.5, "spin_speed": 8.0,
	},
	"explosive_barrel": {
		"mass": 85.0, "smash_speed": 3.0, "hp": 22.0, "bullet_breakable": true,
		"effect": "explosion", "coin_count": 0, "explosion_radius": 9.0,
		"rebound": 1.20, "up_impulse": 8.0, "spin_speed": 14.0,
	},
	"smash_glass": {
		"mass": 25.0, "smash_speed": 1.2, "hp": 1.0, "bullet_breakable": true,
		"effect": "glass_shatter", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.0, "up_impulse": 2.8, "spin_speed": 12.0,
	},
	"parking_meter": {
		"mass": 60.0, "smash_speed": 2.4, "hp": 60.0, "bullet_breakable": false,
		"effect": "coin_burst", "coin_count": 4, "explosion_radius": 0.0,
		"rebound": 1.55, "up_impulse": 6.2, "spin_speed": 12.8,
	},
	"street_sign": {
		"mass": 55.0, "smash_speed": 2.2, "hp": 60.0, "bullet_breakable": false,
		"effect": "sparks", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.50, "up_impulse": 5.8, "spin_speed": 11.4,
	},
	"mailbox": {
		"mass": 120.0, "smash_speed": 3.2, "hp": 80.0, "bullet_breakable": false,
		"effect": "paper_flutter", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.40, "up_impulse": 5.8, "spin_speed": 10.2,
	},
	"newspaper_box": {
		"mass": 90.0, "smash_speed": 2.8, "hp": 55.0, "bullet_breakable": false,
		"effect": "paper_flutter", "coin_count": 1, "explosion_radius": 0.0,
		"rebound": 1.45, "up_impulse": 5.6, "spin_speed": 11.0,
	},
	"news_vendor": {
		"mass": 90.0, "smash_speed": 2.8, "hp": 55.0, "bullet_breakable": false,
		"effect": "paper_flutter", "coin_count": 2, "explosion_radius": 0.0,
		"rebound": 1.45, "up_impulse": 5.6, "spin_speed": 11.0,
	},
	"phone_booth": {
		"mass": 185.0, "smash_speed": 4.2, "hp": 110.0, "bullet_breakable": false,
		"effect": "coin_burst", "coin_count": 2, "explosion_radius": 0.0,
		"rebound": 1.25, "up_impulse": 4.8, "spin_speed": 7.6,
	},
	"trash_can": {
		"mass": 55.0, "smash_speed": 2.2, "hp": 35.0, "bullet_breakable": false,
		"effect": "paper_flutter", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.60, "up_impulse": 6.0, "spin_speed": 13.5,
	},
	"cardboard_box": {
		"mass": 20.0, "smash_speed": 1.2, "hp": 14.0, "bullet_breakable": true,
		"effect": "paper_flutter", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.75, "up_impulse": 5.8, "spin_speed": 14.5,
	},
	"wood_crate": {
		"mass": 72.0, "smash_speed": 2.4, "hp": 28.0, "bullet_breakable": true,
		"effect": "wood_splinter", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.42, "up_impulse": 5.2, "spin_speed": 9.6,
	},
	"barrel": {
		"mass": 80.0, "smash_speed": 2.6, "hp": 60.0, "bullet_breakable": false,
		"effect": "sparks", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.38, "up_impulse": 5.4, "spin_speed": 10.2,
	},
	"traffic_cone": {
		"mass": 14.0, "smash_speed": 1.5, "hp": 5.0, "bullet_breakable": true,
		"effect": "none", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.85, "up_impulse": 6.6, "spin_speed": 16.0,
	},
	"beach_umbrella": {
		"mass": 38.0, "smash_speed": 2.6, "hp": 18.0, "bullet_breakable": true,
		"effect": "wood_splinter", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.55, "up_impulse": 6.4, "spin_speed": 10.6,
	},
	"beach_chair": {
		"mass": 24.0, "smash_speed": 2.0, "hp": 16.0, "bullet_breakable": true,
		"effect": "wood_splinter", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.65, "up_impulse": 5.8, "spin_speed": 12.4,
	},
	"cafe_furniture": {
		"mass": 35.0, "smash_speed": 2.5, "hp": 18.0, "bullet_breakable": true,
		"effect": "wood_splinter", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.55, "up_impulse": 5.6, "spin_speed": 11.8,
	},
	"park_bench": {
		"mass": 140.0, "smash_speed": 3.6, "hp": 55.0, "bullet_breakable": false,
		"effect": "wood_splinter", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.28, "up_impulse": 4.6, "spin_speed": 7.5,
	},
	"bench": {
		"mass": 140.0, "smash_speed": 3.6, "hp": 55.0, "bullet_breakable": false,
		"effect": "wood_splinter", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.28, "up_impulse": 4.6, "spin_speed": 7.5,
	},
	"generic_prop": {
		"mass": 110.0, "smash_speed": 3.2, "hp": 45.0, "bullet_breakable": false,
		"effect": "sparks", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.32, "up_impulse": 5.4, "spin_speed": 8.8,
	},
	"generic": {
		"mass": 110.0, "smash_speed": 3.2, "hp": 45.0, "bullet_breakable": false,
		"effect": "sparks", "coin_count": 0, "explosion_radius": 0.0,
		"rebound": 1.32, "up_impulse": 5.4, "spin_speed": 8.8,
	},
}


static func get_profile(kind: String) -> Dictionary:
	return PROFILES.get(kind, PROFILES["generic"])

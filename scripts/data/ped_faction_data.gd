extends RefCounted
class_name PedFactionData
## 1986 罪恶都市阵营生态、人物行为参数与行政区人群分布矩阵

const FACTIONS: Dictionary = {
	"civ": {
		"label": "市民",
		"hp": 100.0, "fear": 55, "temper": 28, "lawfulness": 60,
		"attack_mult": 0.85, "speed_mult": 1.0,
		"weapons": ["fists"],
		"hostile_to": [],
		"shirt": Color(0.86, 0.84, 0.80), "pants": Color(0.24, 0.30, 0.42), "accent": Color(0.95, 0.42, 0.68),
	},
	"beach_tourist": {
		"label": "海滩游客",
		"hp": 100.0, "fear": 75, "temper": 18, "lawfulness": 70,
		"attack_mult": 0.75, "speed_mult": 1.04,
		"weapons": ["fists"],
		"hostile_to": [],
		"shirt": Color(0.98, 0.56, 0.66), "pants": Color(0.18, 0.74, 0.82), "accent": Color(1.0, 0.86, 0.28),
	},
	"skater": {
		"label": "海滨旱冰滑手",
		"hp": 100.0, "fear": 72, "temper": 20, "lawfulness": 68,
		"attack_mult": 0.75, "speed_mult": 1.82,
		"weapons": ["fists"],
		"hostile_to": [],
		"shirt": Color(0.98, 0.42, 0.74), "pants": Color(0.16, 0.78, 0.90), "accent": Color(1.0, 0.88, 0.22),
	},
	"security": {
		"label": "安保警卫",
		"hp": 115.0, "fear": 20, "temper": 58, "lawfulness": 85,
		"attack_mult": 1.12, "speed_mult": 1.02,
		"weapons": ["pistol", "nightstick"],
		"hostile_to": [],
		"shirt": Color(0.20, 0.30, 0.48), "pants": Color(0.14, 0.18, 0.28), "accent": Color(0.92, 0.78, 0.22),
	},
	"golfer": {
		"label": "绿叶高尔夫球手",
		"hp": 100.0, "fear": 45, "temper": 40, "lawfulness": 65,
		"attack_mult": 1.05, "speed_mult": 0.96,
		"weapons": ["golf_club"],
		"hostile_to": [],
		"shirt": Color(0.94, 0.90, 0.72), "pants": Color(0.24, 0.54, 0.36), "accent": Color(0.94, 0.36, 0.24),
	},
	"dockworker": {
		"label": "罪恶港码头工人",
		"hp": 115.0, "fear": 32, "temper": 62, "lawfulness": 45,
		"attack_mult": 1.15, "speed_mult": 0.94,
		"weapons": ["hammer", "fists"],
		"hostile_to": [],
		"shirt": Color(0.26, 0.42, 0.62), "pants": Color(0.22, 0.24, 0.28), "accent": Color(0.96, 0.74, 0.16),
	},
	"cubans": {
		"label": "古巴帮 (Los Cabrones)",
		"hp": 100.0, "fear": 20, "temper": 65, "lawfulness": 10,
		"attack_mult": 1.10, "speed_mult": 1.05,
		"weapons": ["pistol", "uzi", "machete"],
		"hostile_to": ["haitians", "sharks"],
		"shirt": Color(0.95, 0.94, 0.90), "pants": Color(0.22, 0.24, 0.28), "accent": Color(0.92, 0.16, 0.18),
	},
	"haitians": {
		"label": "海地帮 (Haitians)",
		"hp": 100.0, "fear": 20, "temper": 68, "lawfulness": 10,
		"attack_mult": 1.10, "speed_mult": 1.05,
		"weapons": ["pistol", "tec9", "knife"],
		"hostile_to": ["cubans", "vercetti_gang"],
		"shirt": Color(0.38, 0.24, 0.68), "pants": Color(0.18, 0.20, 0.26), "accent": Color(0.20, 0.68, 0.96),
	},
	"sharks": {
		"label": "鲨鱼帮 (Streetwannabes)",
		"hp": 100.0, "fear": 22, "temper": 65, "lawfulness": 10,
		"attack_mult": 1.05, "speed_mult": 1.06,
		"weapons": ["pistol", "baseball_bat", "tec9"],
		"hostile_to": ["cubans", "haitians", "bikers"],
		"shirt": Color(0.22, 0.34, 0.56), "pants": Color(0.18, 0.22, 0.32), "accent": Color(0.86, 0.22, 0.28),
	},
	"bikers": {
		"label": "罪恶飞车党 (Vice City Bikers)",
		"hp": 115.0, "fear": 15, "temper": 72, "lawfulness": 10,
		"attack_mult": 1.18, "speed_mult": 1.02,
		"weapons": ["pistol", "chromegun", "baseball_bat"],
		"hostile_to": ["sharks"],
		"shirt": Color(0.14, 0.14, 0.16), "pants": Color(0.16, 0.18, 0.22), "accent": Color(0.88, 0.44, 0.14),
	},
	"diaz_cartel": {
		"label": "迪亚兹毒枭护卫",
		"hp": 115.0, "fear": 15, "temper": 70, "lawfulness": 10,
		"attack_mult": 1.20, "speed_mult": 1.04,
		"weapons": ["uzi", "ruger", "pistol"],
		"hostile_to": ["haitians", "cubans"],
		"shirt": Color(0.96, 0.58, 0.74), "pants": Color(0.92, 0.92, 0.94), "accent": Color(0.98, 0.80, 0.22),
	},
	"vercetti_gang": {
		"label": "维尔切蒂家族枪手",
		"hp": 125.0, "fear": 12, "temper": 70, "lawfulness": 15,
		"attack_mult": 1.25, "speed_mult": 1.06,
		"weapons": ["uzi", "mp5", "pistol"],
		"hostile_to": ["haitians", "sharks", "forelli"],
		"shirt": Color(0.14, 0.72, 0.84), "pants": Color(0.20, 0.26, 0.36), "accent": Color(1.0, 0.32, 0.76),
	},
	"forelli": {
		"label": "福雷利黑手党枪手",
		"hp": 125.0, "fear": 14, "temper": 75, "lawfulness": 10,
		"attack_mult": 1.25, "speed_mult": 1.04,
		"weapons": ["mp5", "ruger", "pistol"],
		"hostile_to": ["vercetti_gang"],
		"shirt": Color(0.16, 0.16, 0.20), "pants": Color(0.14, 0.14, 0.18), "accent": Color(0.84, 0.16, 0.22),
	},
	"police": {
		"label": "VCPD 罪恶都市巡警",
		"hp": 100.0, "fear": 10, "temper": 35, "lawfulness": 100,
		"attack_mult": 1.05, "speed_mult": 1.08,
		"weapons": ["pistol", "nightstick"],
		"hostile_to": [],
		"shirt": Color(0.68, 0.60, 0.44), "pants": Color(0.24, 0.22, 0.18), "accent": Color(0.96, 0.78, 0.22),
	},
	"vice_squad": {
		"label": "VCPD 便衣缉毒警",
		"hp": 125.0, "fear": 8, "temper": 45, "lawfulness": 100,
		"attack_mult": 1.20, "speed_mult": 1.12,
		"weapons": ["uzi", "mp5"],
		"hostile_to": [],
		"shirt": Color(0.92, 0.90, 0.96), "pants": Color(0.86, 0.86, 0.90), "accent": Color(0.18, 0.84, 0.88),
	},
	"swat": {
		"label": "VCPD 特警 (SWAT)",
		"hp": 150.0, "fear": 5, "temper": 45, "lawfulness": 100,
		"attack_mult": 1.30, "speed_mult": 1.06,
		"weapons": ["mp5", "shotgun"],
		"hostile_to": [],
		"shirt": Color(0.12, 0.18, 0.28), "pants": Color(0.10, 0.14, 0.22), "accent": Color(0.86, 0.90, 0.96),
	},
	"fbi": {
		"label": "FBI 联邦特工",
		"hp": 175.0, "fear": 5, "temper": 50, "lawfulness": 100,
		"attack_mult": 1.38, "speed_mult": 1.12,
		"weapons": ["mp5", "carbine"],
		"hostile_to": [],
		"shirt": Color(0.10, 0.12, 0.16), "pants": Color(0.08, 0.10, 0.14), "accent": Color(0.96, 0.82, 0.24),
	},
	"army": {
		"label": "美军国民警卫队 (US Army)",
		"hp": 200.0, "fear": 2, "temper": 60, "lawfulness": 100,
		"attack_mult": 1.50, "speed_mult": 1.08,
		"weapons": ["carbine", "m60"],
		"hostile_to": [],
		"shirt": Color(0.32, 0.40, 0.24), "pants": Color(0.28, 0.34, 0.20), "accent": Color(0.46, 0.38, 0.24),
	},
	"medic": {
		"label": "急救医护人员",
		"hp": 100.0, "fear": 65, "temper": 20, "lawfulness": 70,
		"attack_mult": 0.70, "speed_mult": 1.10,
		"weapons": ["fists"],
		"hostile_to": [],
		"shirt": Color(0.94, 0.96, 0.98), "pants": Color(0.18, 0.34, 0.56), "accent": Color(0.92, 0.16, 0.18),
	},
	"fireman": {
		"label": "罪恶都市消防员",
		"hp": 120.0, "fear": 10, "temper": 20, "lawfulness": 80,
		"attack_mult": 1.15, "speed_mult": 1.02,
		"weapons": ["fists"],
		"hostile_to": [],
		"shirt": Color(0.18, 0.16, 0.14), "pants": Color(0.16, 0.14, 0.12), "accent": Color(0.98, 0.84, 0.14),
	},
}

## 各行政区街头行人与帮派的地域分布（决定每个街区的独特人文风貌）
const DISTRICT_PED_POOLS: Dictionary = {
	"Ocean Beach": ["beach_tourist", "beach_tourist", "skater", "civ", "civ"],
	"Washington Beach": ["civ", "beach_tourist", "skater", "civ"],
	"Vice Point": ["civ", "beach_tourist", "skater", "civ", "sharks"],
	"Starfish Island": ["civ", "diaz_cartel", "security", "civ"],
	"Leaf Links": ["golfer", "golfer", "golfer", "civ"],
	"Prawn Island": ["sharks", "sharks", "civ"],
	"Downtown": ["civ", "civ", "security", "bikers", "bikers"],
	"Little Haiti": ["haitians", "haitians", "civ", "civ"],
	"Little Havana": ["cubans", "cubans", "civ", "civ"],
	"Viceport": ["dockworker", "dockworker", "civ"],
	"Escobar International": ["civ", "security", "dockworker", "beach_tourist"],
	"Fort Baxter Air Base": ["army", "army"],
}


const PED_STATS: Dictionary = {
	"timid_female": {
		"fear": 84, "temper": 10, "attack_mult": 0.65, "flee_mult": 1.06,
		"gun_panic": true, "can_kick": false, "punch_only": true,
	},
	"tourist": {
		"fear": 76, "temper": 16, "attack_mult": 0.75, "flee_mult": 1.05,
		"gun_panic": true, "can_kick": false, "punch_only": true,
	},
	"sensible_civ": {
		"fear": 64, "temper": 26, "attack_mult": 0.85, "flee_mult": 1.02,
		"gun_panic": true, "can_kick": false, "punch_only": true,
	},
	"street_guy": {
		"fear": 46, "temper": 48, "attack_mult": 0.96, "flee_mult": 1.00,
		"gun_panic": true, "can_kick": false, "punch_only": true,
	},
	"tough_guy": {
		"fear": 26, "temper": 74, "attack_mult": 1.12, "flee_mult": 0.98,
		"gun_panic": true, "can_kick": true, "punch_only": false,
	},
	"taxi_driver": {
		"fear": 28, "temper": 78, "attack_mult": 1.08, "flee_mult": 0.98,
		"gun_panic": true, "can_kick": false, "punch_only": true,
	},
	"golfer": {
		"fear": 42, "temper": 56, "attack_mult": 1.05, "flee_mult": 0.96,
		"gun_panic": true, "can_kick": false, "punch_only": false,
	},
	"dockworker": {
		"fear": 24, "temper": 72, "attack_mult": 1.18, "flee_mult": 0.95,
		"gun_panic": true, "can_kick": true, "punch_only": false,
	},
	"criminal": {
		"fear": 20, "temper": 82, "attack_mult": 1.16, "flee_mult": 1.04,
		"gun_panic": false, "can_kick": true, "punch_only": false,
	},
	"gang": {
		"fear": 16, "temper": 78, "attack_mult": 1.15, "flee_mult": 1.04,
		"gun_panic": false, "can_kick": true, "punch_only": false,
	},
	"cop": {
		"fear": 8, "temper": 45, "attack_mult": 1.10, "flee_mult": 1.08,
		"gun_panic": false, "can_kick": false, "punch_only": false,
	},
	"swat": {
		"fear": 4, "temper": 55, "attack_mult": 1.32, "flee_mult": 1.08,
		"gun_panic": false, "can_kick": true, "punch_only": false,
	},
	"medic": {
		"fear": 68, "temper": 18, "attack_mult": 0.72, "flee_mult": 1.08,
		"gun_panic": true, "can_kick": false, "punch_only": true,
	},
	"fireman": {
		"fear": 14, "temper": 42, "attack_mult": 1.15, "flee_mult": 1.02,
		"gun_panic": true, "can_kick": false, "punch_only": true,
	},
}


static func is_gang_faction(faction_id: String) -> bool:
	return faction_id in ["cubans", "haitians", "sharks", "bikers", "diaz_cartel", "vercetti_gang", "forelli"]


static func faction_to_visual_preset(role: String, faction_id: String) -> String:
	if role == "clerk":
		return "clerk"
	match faction_id:
		"cubans":
			return "cuban"
		"haitians":
			return "haitian"
		"sharks":
			return "sharks"
		"bikers":
			return "bikers"
		"diaz_cartel":
			return "diaz"
		"vercetti_gang":
			return "vercetti"
		"forelli":
			return "forelli"
		"golfer":
			return "golfer"
		"beach_tourist":
			return "beach_civ"
		"skater":
			return "skater"
		"security":
			return "security"
		"dockworker":
			return "male_civ"
		"medic":
			return "medic"
		"fireman":
			return "fireman"
		"police":
			return "police"
		"vice_squad":
			return "vice_squad"
		"swat":
			return "swat"
		"fbi":
			return "fbi"
		"army":
			return "army"
		_:
			return role


static func resolve_ped_stat(role: String, faction_id: String, is_female: bool, vehicle_type: String = "", seed_val: int = 0) -> Dictionary:
	var stat_id: String = "sensible_civ"
	var vt: String = vehicle_type.to_lower()
	if role == "swat" or faction_id in ["swat", "fbi", "army"]:
		stat_id = "swat"
	elif role == "police" or faction_id in ["police", "vice_squad"]:
		stat_id = "cop"
	elif role == "gang" or is_gang_faction(faction_id):
		stat_id = "gang"
	elif faction_id == "golfer":
		stat_id = "golfer"
	elif faction_id == "dockworker":
		stat_id = "dockworker"
	elif faction_id == "medic":
		stat_id = "medic"
	elif faction_id == "fireman":
		stat_id = "fireman"
	elif vt.find("taxi") >= 0 or vt.find("cabbie") >= 0 or vt.find("kaufman") >= 0 or vt.find("zebra") >= 0:
		stat_id = "timid_female" if is_female else "taxi_driver"
	elif not is_female and (vt.find("truck") >= 0 or vt.find("van") >= 0 or vt.find("pickup") >= 0 or vt.find("sabre") >= 0 or vt.find("muscle") >= 0 or vt.find("stallion") >= 0 or vt.find("trash") >= 0 or vt.find("flatbed") >= 0 or vt.find("mule") >= 0 or vt.find("yankee") >= 0 or vt.find("benson") >= 0):
		stat_id = "tough_guy"
	elif is_female:
		stat_id = "timid_female"
	elif faction_id == "beach_tourist":
		stat_id = "tourist" if (absi(seed_val) % 4 != 0) else "street_guy"
	else:
		var roll: int = absi(seed_val) % 10
		if roll <= 3:
			stat_id = "sensible_civ"
		elif roll <= 7:
			stat_id = "street_guy"
		elif roll == 8:
			stat_id = "tough_guy"
		else:
			stat_id = "criminal"
	var out: Dictionary = (PED_STATS.get(stat_id, PED_STATS["sensible_civ"]) as Dictionary).duplicate()
	out["id"] = stat_id
	return out


static func get_faction(faction_id: String) -> Dictionary:
	return FACTIONS.get(faction_id, FACTIONS["civ"])


static func are_factions_hostile(a: String, b: String) -> bool:
	if a == b or a == "" or b == "":
		return false
	var fa: Dictionary = get_faction(a)
	var hostile: Array = fa.get("hostile_to", [])
	return b in hostile


static func pick_district_faction(district_name: String, vercetti_owned: bool = false) -> String:
	var key: String = "Ocean Beach"
	for k: String in DISTRICT_PED_POOLS.keys():
		if district_name.find(k) >= 0:
			key = k
			break
	var pool: Array = DISTRICT_PED_POOLS.get(key, ["civ"])
	var picked: String = String(pool[randi() % pool.size()])
	if picked == "diaz_cartel" and vercetti_owned:
		return "vercetti_gang"
	return picked

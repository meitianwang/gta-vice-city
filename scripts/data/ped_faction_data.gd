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
		"hp": 100.0, "fear": 20, "temper": 58, "lawfulness": 85,
		"attack_mult": 1.12, "speed_mult": 1.02,
		"weapons": ["pistol"],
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
		"hp": 100.0, "fear": 32, "temper": 62, "lawfulness": 45,
		"attack_mult": 1.15, "speed_mult": 0.94,
		"weapons": ["fists"],
		"hostile_to": [],
		"shirt": Color(0.26, 0.42, 0.62), "pants": Color(0.22, 0.24, 0.28), "accent": Color(0.96, 0.74, 0.16),
	},
	"cubans": {
		"label": "古巴帮 (Los Cabrones)",
		"hp": 100.0, "fear": 20, "temper": 65, "lawfulness": 10,
		"attack_mult": 1.10, "speed_mult": 1.05,
		"weapons": ["pistol", "fists"],
		"hostile_to": ["haitians", "sharks"],
		"shirt": Color(0.95, 0.94, 0.90), "pants": Color(0.22, 0.24, 0.28), "accent": Color(0.92, 0.16, 0.18),
	},
	"haitians": {
		"label": "海地帮 (Haitians)",
		"hp": 100.0, "fear": 20, "temper": 68, "lawfulness": 10,
		"attack_mult": 1.10, "speed_mult": 1.05,
		"weapons": ["pistol", "fists"],
		"hostile_to": ["cubans", "vercetti_gang"],
		"shirt": Color(0.38, 0.24, 0.68), "pants": Color(0.18, 0.20, 0.26), "accent": Color(0.20, 0.68, 0.96),
	},
	"sharks": {
		"label": "鲨鱼帮 (Streetwannabes)",
		"hp": 100.0, "fear": 22, "temper": 65, "lawfulness": 10,
		"attack_mult": 1.05, "speed_mult": 1.06,
		"weapons": ["pistol"],
		"hostile_to": ["cubans", "haitians", "bikers"],
		"shirt": Color(0.22, 0.34, 0.56), "pants": Color(0.18, 0.22, 0.32), "accent": Color(0.86, 0.22, 0.28),
	},
	"bikers": {
		"label": "罪恶飞车党 (Vice City Bikers)",
		"hp": 100.0, "fear": 15, "temper": 72, "lawfulness": 10,
		"attack_mult": 1.18, "speed_mult": 1.02,
		"weapons": ["pistol", "fists"],
		"hostile_to": ["sharks"],
		"shirt": Color(0.14, 0.14, 0.16), "pants": Color(0.16, 0.18, 0.22), "accent": Color(0.88, 0.44, 0.14),
	},
	"diaz_cartel": {
		"label": "迪亚兹毒枭护卫",
		"hp": 100.0, "fear": 15, "temper": 70, "lawfulness": 10,
		"attack_mult": 1.20, "speed_mult": 1.04,
		"weapons": ["pistol", "fists"],
		"hostile_to": ["haitians", "cubans"],
		"shirt": Color(0.96, 0.58, 0.74), "pants": Color(0.92, 0.92, 0.94), "accent": Color(0.98, 0.80, 0.22),
	},
	"vercetti_gang": {
		"label": "维尔切蒂家族枪手",
		"hp": 100.0, "fear": 12, "temper": 70, "lawfulness": 15,
		"attack_mult": 1.25, "speed_mult": 1.06,
		"weapons": ["pistol"],
		"hostile_to": ["haitians", "sharks", "forelli"],
		"shirt": Color(0.14, 0.72, 0.84), "pants": Color(0.20, 0.26, 0.36), "accent": Color(1.0, 0.32, 0.76),
	},
	"forelli": {
		"label": "福雷利黑手党枪手",
		"hp": 100.0, "fear": 14, "temper": 75, "lawfulness": 10,
		"attack_mult": 1.25, "speed_mult": 1.04,
		"weapons": ["pistol"],
		"hostile_to": ["vercetti_gang"],
		"shirt": Color(0.16, 0.16, 0.20), "pants": Color(0.14, 0.14, 0.18), "accent": Color(0.84, 0.16, 0.22),
	},
	"police": {
		"label": "VCPD 罪恶都市巡警",
		"hp": 100.0, "armor": 0.0, "fear": 10, "temper": 35, "lawfulness": 100,
		"attack_mult": 1.05, "speed_mult": 1.08,
		"weapons": ["pistol", "nightstick"],
		"hostile_to": [],
		"shirt": Color(0.68, 0.60, 0.44), "pants": Color(0.24, 0.22, 0.18), "accent": Color(0.96, 0.78, 0.22),
	},
	"vice_squad": {
		"label": "VCPD 便衣缉毒警",
		"hp": 100.0, "armor": 0.0, "fear": 8, "temper": 45, "lawfulness": 100,
		"attack_mult": 1.20, "speed_mult": 1.12,
		"weapons": ["uzi", "mp5"],
		"hostile_to": [],
		"shirt": Color(0.92, 0.90, 0.96), "pants": Color(0.86, 0.86, 0.90), "accent": Color(0.18, 0.84, 0.88),
	},
	"swat": {
		"label": "VCPD 特警 (SWAT)",
		"hp": 100.0, "armor": 50.0, "fear": 5, "temper": 45, "lawfulness": 100,
		"attack_mult": 1.30, "speed_mult": 1.06,
		"weapons": ["mp5", "shotgun"],
		"hostile_to": [],
		"shirt": Color(0.12, 0.18, 0.28), "pants": Color(0.10, 0.14, 0.22), "accent": Color(0.86, 0.90, 0.96),
	},
	"fbi": {
		"label": "FBI 联邦特工",
		"hp": 100.0, "armor": 100.0, "fear": 5, "temper": 50, "lawfulness": 100,
		"attack_mult": 1.38, "speed_mult": 1.12,
		"weapons": ["mp5", "carbine"],
		"hostile_to": [],
		"shirt": Color(0.10, 0.12, 0.16), "pants": Color(0.08, 0.10, 0.14), "accent": Color(0.96, 0.82, 0.24),
	},
	"army": {
		"label": "美军国民警卫队 (US Army)",
		"hp": 100.0, "armor": 150.0, "fear": 2, "temper": 60, "lawfulness": 100,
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
		"hp": 100.0, "fear": 10, "temper": 20, "lawfulness": 80,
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


static func is_faction_hostile_to_player(faction_id: String) -> bool:
	if faction_id == "haitians":
		return GameState.completed_missions.has("trojan_voodoo")
	if faction_id == "forelli":
		return true
	return false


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


const IDE_PED_STATS: Dictionary = {
	"STAT_PLAYER": {"id": "STAT_PLAYER", "flee_distance": 0.0, "heading_change_rate": 15.0, "fear": 50, "temper": 50, "lawfulness": 50, "sexiness": 50, "attack_strength": 3.0, "attack_mult": 3.0, "defend_weakness": 0.4, "flags": 6, "punch_only": false, "can_knee_head": true, "can_kick": true, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_COP": {"id": "STAT_COP", "flee_distance": 20.0, "heading_change_rate": 7.5, "fear": 10, "temper": 30, "lawfulness": 100, "sexiness": 50, "attack_strength": 1.0, "attack_mult": 1.0, "defend_weakness": 1.0, "flags": 2, "punch_only": false, "can_knee_head": true, "can_kick": false, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_MEDIC": {"id": "STAT_MEDIC", "flee_distance": 20.0, "heading_change_rate": 7.5, "fear": 70, "temper": 30, "lawfulness": 60, "sexiness": 40, "attack_strength": 0.8, "attack_mult": 0.8, "defend_weakness": 1.4, "flags": 128, "punch_only": false, "can_knee_head": false, "can_kick": false, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": true},
	"STAT_FIREMAN": {"id": "STAT_FIREMAN", "flee_distance": 20.0, "heading_change_rate": 7.5, "fear": 10, "temper": 20, "lawfulness": 60, "sexiness": 80, "attack_strength": 1.2, "attack_mult": 1.2, "defend_weakness": 0.8, "flags": 2, "punch_only": false, "can_knee_head": true, "can_kick": false, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_GANG1": {"id": "STAT_GANG1", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 20, "temper": 65, "lawfulness": 10, "sexiness": 40, "attack_strength": 1.0, "attack_mult": 1.0, "defend_weakness": 1.0, "flags": 6, "punch_only": false, "can_knee_head": true, "can_kick": true, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_GANG2": {"id": "STAT_GANG2", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 20, "temper": 65, "lawfulness": 10, "sexiness": 40, "attack_strength": 1.0, "attack_mult": 1.0, "defend_weakness": 1.0, "flags": 14, "punch_only": false, "can_knee_head": true, "can_kick": true, "can_roundhouse": true, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_GANG3": {"id": "STAT_GANG3", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 20, "temper": 65, "lawfulness": 10, "sexiness": 40, "attack_strength": 1.0, "attack_mult": 1.0, "defend_weakness": 1.0, "flags": 6, "punch_only": false, "can_knee_head": true, "can_kick": true, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_GANG4": {"id": "STAT_GANG4", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 20, "temper": 65, "lawfulness": 10, "sexiness": 40, "attack_strength": 1.0, "attack_mult": 1.0, "defend_weakness": 1.0, "flags": 6, "punch_only": false, "can_knee_head": true, "can_kick": true, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_GANG5": {"id": "STAT_GANG5", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 20, "temper": 65, "lawfulness": 10, "sexiness": 40, "attack_strength": 1.0, "attack_mult": 1.0, "defend_weakness": 1.0, "flags": 14, "punch_only": false, "can_knee_head": true, "can_kick": true, "can_roundhouse": true, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_GANG6": {"id": "STAT_GANG6", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 20, "temper": 65, "lawfulness": 10, "sexiness": 40, "attack_strength": 1.0, "attack_mult": 1.0, "defend_weakness": 1.0, "flags": 6, "punch_only": false, "can_knee_head": true, "can_kick": true, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_GANG7": {"id": "STAT_GANG7", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 20, "temper": 65, "lawfulness": 10, "sexiness": 40, "attack_strength": 1.0, "attack_mult": 1.0, "defend_weakness": 1.0, "flags": 6, "punch_only": false, "can_knee_head": true, "can_kick": true, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_STREET_GUY": {"id": "STAT_STREET_GUY", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 45, "temper": 30, "lawfulness": 30, "sexiness": 60, "attack_strength": 1.0, "attack_mult": 1.0, "defend_weakness": 1.0, "flags": 6, "punch_only": false, "can_knee_head": true, "can_kick": true, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_SUIT_GUY": {"id": "STAT_SUIT_GUY", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 35, "temper": 60, "lawfulness": 60, "sexiness": 30, "attack_strength": 0.8, "attack_mult": 0.8, "defend_weakness": 1.2, "flags": 130, "punch_only": false, "can_knee_head": true, "can_kick": false, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": true},
	"STAT_SENSIBLE_GUY": {"id": "STAT_SENSIBLE_GUY", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 65, "temper": 30, "lawfulness": 70, "sexiness": 20, "attack_strength": 0.7, "attack_mult": 0.7, "defend_weakness": 1.1, "flags": 128, "punch_only": false, "can_knee_head": false, "can_kick": false, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": true},
	"STAT_GEEK_GUY": {"id": "STAT_GEEK_GUY", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 56, "temper": 10, "lawfulness": 40, "sexiness": 5, "attack_strength": 0.5, "attack_mult": 0.5, "defend_weakness": 1.7, "flags": 129, "punch_only": true, "can_knee_head": false, "can_kick": false, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": true},
	"STAT_OLD_GUY": {"id": "STAT_OLD_GUY", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 40, "temper": 10, "lawfulness": 40, "sexiness": 5, "attack_strength": 0.4, "attack_mult": 0.4, "defend_weakness": 2.5, "flags": 19, "punch_only": true, "can_knee_head": true, "can_kick": false, "can_roundhouse": false, "no_dive": true, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_TOUGH_GUY": {"id": "STAT_TOUGH_GUY", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 30, "temper": 70, "lawfulness": 50, "sexiness": 60, "attack_strength": 1.1, "attack_mult": 1.1, "defend_weakness": 1.5, "flags": 130, "punch_only": false, "can_knee_head": true, "can_kick": false, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": true},
	"STAT_STREET_GIRL": {"id": "STAT_STREET_GIRL", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 45, "temper": 30, "lawfulness": 30, "sexiness": 60, "attack_strength": 0.9, "attack_mult": 0.9, "defend_weakness": 1.0, "flags": 6, "punch_only": false, "can_knee_head": true, "can_kick": true, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_SUIT_GIRL": {"id": "STAT_SUIT_GIRL", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 30, "temper": 60, "lawfulness": 60, "sexiness": 30, "attack_strength": 0.6, "attack_mult": 0.6, "defend_weakness": 1.6, "flags": 130, "punch_only": false, "can_knee_head": true, "can_kick": false, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": true},
	"STAT_SENSIBLE_GIRL": {"id": "STAT_SENSIBLE_GIRL", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 65, "temper": 30, "lawfulness": 70, "sexiness": 20, "attack_strength": 0.5, "attack_mult": 0.5, "defend_weakness": 1.1, "flags": 128, "punch_only": false, "can_knee_head": false, "can_kick": false, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": true},
	"STAT_GEEK_GIRL": {"id": "STAT_GEEK_GIRL", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 80, "temper": 10, "lawfulness": 40, "sexiness": 5, "attack_strength": 0.4, "attack_mult": 0.4, "defend_weakness": 1.9, "flags": 129, "punch_only": true, "can_knee_head": false, "can_kick": false, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": true},
	"STAT_OLD_GIRL": {"id": "STAT_OLD_GIRL", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 80, "temper": 10, "lawfulness": 40, "sexiness": 5, "attack_strength": 0.3, "attack_mult": 0.3, "defend_weakness": 3.0, "flags": 177, "punch_only": true, "can_knee_head": false, "can_kick": false, "can_roundhouse": false, "no_dive": true, "one_hit_knockdown": true, "shopping_bags": false, "gun_panic": true},
	"STAT_TOUGH_GIRL": {"id": "STAT_TOUGH_GIRL", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 30, "temper": 70, "lawfulness": 50, "sexiness": 60, "attack_strength": 1.1, "attack_mult": 1.1, "defend_weakness": 1.5, "flags": 2, "punch_only": false, "can_knee_head": true, "can_kick": false, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_TRAMP_MALE": {"id": "STAT_TRAMP_MALE", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 60, "temper": 50, "lawfulness": 20, "sexiness": 10, "attack_strength": 0.9, "attack_mult": 0.9, "defend_weakness": 1.6, "flags": 18, "punch_only": false, "can_knee_head": true, "can_kick": false, "can_roundhouse": false, "no_dive": true, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_TRAMP_FEMALE": {"id": "STAT_TRAMP_FEMALE", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 30, "temper": 30, "lawfulness": 20, "sexiness": 10, "attack_strength": 0.9, "attack_mult": 0.9, "defend_weakness": 1.6, "flags": 18, "punch_only": false, "can_knee_head": true, "can_kick": false, "can_roundhouse": false, "no_dive": true, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_TOURIST": {"id": "STAT_TOURIST", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 100, "temper": 20, "lawfulness": 70, "sexiness": 30, "attack_strength": 0.8, "attack_mult": 0.8, "defend_weakness": 1.8, "flags": 132, "punch_only": false, "can_knee_head": false, "can_kick": true, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": true},
	"STAT_PROSTITUTE": {"id": "STAT_PROSTITUTE", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 40, "temper": 20, "lawfulness": 40, "sexiness": 100, "attack_strength": 0.7, "attack_mult": 0.7, "defend_weakness": 1.0, "flags": 2, "punch_only": false, "can_knee_head": true, "can_kick": false, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_CRIMINAL": {"id": "STAT_CRIMINAL", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 30, "temper": 55, "lawfulness": 10, "sexiness": 60, "attack_strength": 1.2, "attack_mult": 1.2, "defend_weakness": 1.3, "flags": 14, "punch_only": false, "can_knee_head": true, "can_kick": true, "can_roundhouse": true, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_BUSKER": {"id": "STAT_BUSKER", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 49, "temper": 20, "lawfulness": 40, "sexiness": 90, "attack_strength": 1.0, "attack_mult": 1.0, "defend_weakness": 1.0, "flags": 17, "punch_only": true, "can_knee_head": false, "can_kick": false, "can_roundhouse": false, "no_dive": true, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_TAXIDRIVER": {"id": "STAT_TAXIDRIVER", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 16, "temper": 80, "lawfulness": 30, "sexiness": 30, "attack_strength": 0.8, "attack_mult": 0.8, "defend_weakness": 1.5, "flags": 130, "punch_only": false, "can_knee_head": true, "can_kick": false, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": true},
	"STAT_PSYCHO": {"id": "STAT_PSYCHO", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 0, "temper": 100, "lawfulness": 0, "sexiness": 50, "attack_strength": 1.0, "attack_mult": 1.0, "defend_weakness": 1.0, "flags": 134, "punch_only": false, "can_knee_head": true, "can_kick": true, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": true},
	"STAT_STEWARD": {"id": "STAT_STEWARD", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 40, "temper": 30, "lawfulness": 70, "sexiness": 20, "attack_strength": 0.7, "attack_mult": 0.7, "defend_weakness": 1.1, "flags": 128, "punch_only": false, "can_knee_head": false, "can_kick": false, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": true},
	"STAT_SPORTSFAN": {"id": "STAT_SPORTSFAN", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 40, "temper": 50, "lawfulness": 70, "sexiness": 20, "attack_strength": 0.7, "attack_mult": 0.7, "defend_weakness": 1.1, "flags": 142, "punch_only": false, "can_knee_head": true, "can_kick": true, "can_roundhouse": true, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": true},
	"STAT_SHOPPER": {"id": "STAT_SHOPPER", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 30, "temper": 75, "lawfulness": 50, "sexiness": 40, "attack_strength": 1.5, "attack_mult": 1.5, "defend_weakness": 1.5, "flags": 170, "punch_only": false, "can_knee_head": true, "can_kick": false, "can_roundhouse": true, "no_dive": false, "one_hit_knockdown": true, "shopping_bags": false, "gun_panic": true},
	"STAT_OLDSHOPPER": {"id": "STAT_OLDSHOPPER", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 45, "temper": 65, "lawfulness": 70, "sexiness": 20, "attack_strength": 1.0, "attack_mult": 1.0, "defend_weakness": 2.5, "flags": 242, "punch_only": false, "can_knee_head": true, "can_kick": false, "can_roundhouse": false, "no_dive": true, "one_hit_knockdown": true, "shopping_bags": true, "gun_panic": true},
	"STAT_BEACH_GUY": {"id": "STAT_BEACH_GUY", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 52, "temper": 60, "lawfulness": 60, "sexiness": 30, "attack_strength": 0.8, "attack_mult": 0.8, "defend_weakness": 1.2, "flags": 130, "punch_only": false, "can_knee_head": true, "can_kick": false, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": true},
	"STAT_BEACH_GIRL": {"id": "STAT_BEACH_GIRL", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 59, "temper": 30, "lawfulness": 30, "sexiness": 60, "attack_strength": 0.9, "attack_mult": 0.9, "defend_weakness": 1.0, "flags": 6, "punch_only": false, "can_knee_head": true, "can_kick": true, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_SKATER": {"id": "STAT_SKATER", "flee_distance": 20.0, "heading_change_rate": 6.0, "fear": 40, "temper": 40, "lawfulness": 60, "sexiness": 80, "attack_strength": 0.7, "attack_mult": 0.7, "defend_weakness": 1.0, "flags": 177, "punch_only": true, "can_knee_head": false, "can_kick": false, "can_roundhouse": false, "no_dive": true, "one_hit_knockdown": true, "shopping_bags": false, "gun_panic": true},
	"STAT_STD_MISSION": {"id": "STAT_STD_MISSION", "flee_distance": 20.0, "heading_change_rate": 15.0, "fear": 50, "temper": 50, "lawfulness": 50, "sexiness": 50, "attack_strength": 1.0, "attack_mult": 1.0, "defend_weakness": 1.0, "flags": 6, "punch_only": false, "can_knee_head": true, "can_kick": true, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": false},
	"STAT_COWARD": {"id": "STAT_COWARD", "flee_distance": 17.0, "heading_change_rate": 7.5, "fear": 65, "temper": 30, "lawfulness": 70, "sexiness": 20, "attack_strength": 0.7, "attack_mult": 0.7, "defend_weakness": 1.1, "flags": 128, "punch_only": false, "can_knee_head": false, "can_kick": false, "can_roundhouse": false, "no_dive": false, "one_hit_knockdown": false, "shopping_bags": false, "gun_panic": true},
}

const PED_TYPES: Dictionary = {
	"PLAYER1": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 0.0, "heading_change_rate": 15.0, "threat": [], "avoid": []},
	"PLAYER2": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 0.0, "heading_change_rate": 15.0, "threat": [], "avoid": []},
	"PLAYER3": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 0.0, "heading_change_rate": 15.0, "threat": [], "avoid": []},
	"PLAYER4": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 0.0, "heading_change_rate": 15.0, "threat": [], "avoid": []},
	"SPECIAL": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 17.0, "heading_change_rate": 7.5, "threat": [], "avoid": []},
	"CIVMALE": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 17.0, "heading_change_rate": 7.5, "threat": ["GUN", "EXPLOSION", "DEADPEDS"], "avoid": ["PLAYER1", "PLAYER2", "PLAYER3", "PLAYER4", "CIVMALE", "CIVFEMALE", "COP", "GANG1", "GANG2", "GANG3", "GANG4", "GANG5", "GANG6", "GANG7", "GANG8", "GANG9", "CRIMINAL", "SPECIAL"]},
	"CIVFEMALE": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 17.0, "heading_change_rate": 7.5, "threat": ["GUN", "EXPLOSION", "DEADPEDS"], "avoid": ["PLAYER1", "PLAYER2", "PLAYER3", "PLAYER4", "CIVMALE", "CIVFEMALE", "COP", "GANG1", "GANG2", "GANG3", "GANG4", "GANG5", "GANG6", "GANG7", "GANG8", "GANG9", "CRIMINAL", "SPECIAL"]},
	"COP": {"radius": 2.0, "see_range": 2.0, "hear_range": 2.0, "flee_distance": 20.0, "heading_change_rate": 7.5, "threat": ["GUN", "EXPLOSION", "DEADPEDS"], "avoid": ["CIVMALE", "CIVFEMALE", "COP"]},
	"GANG1": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 17.0, "heading_change_rate": 7.5, "threat": ["GUN", "GANG2", "GANG3", "GANG4", "GANG5", "GANG6", "GANG7", "GANG8", "GANG9", "EXPLOSION"], "avoid": ["GANG1"]},
	"GANG2": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 17.0, "heading_change_rate": 7.5, "threat": ["GUN", "GANG1", "GANG3", "GANG4", "GANG5", "GANG6", "GANG7", "GANG8", "GANG9", "EXPLOSION"], "avoid": ["GANG2"]},
	"GANG3": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 17.0, "heading_change_rate": 7.5, "threat": ["GUN", "GANG1", "GANG2", "GANG4", "GANG5", "GANG6", "GANG7", "GANG8", "GANG9", "EXPLOSION"], "avoid": ["GANG3"]},
	"GANG4": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 17.0, "heading_change_rate": 7.5, "threat": ["GUN", "GANG1", "GANG2", "GANG3", "GANG5", "GANG6", "GANG7", "GANG8", "GANG9", "EXPLOSION"], "avoid": ["GANG4"]},
	"GANG5": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 17.0, "heading_change_rate": 7.5, "threat": ["GUN", "GANG1", "GANG2", "GANG3", "GANG4", "GANG6", "GANG7", "GANG8", "GANG9", "EXPLOSION"], "avoid": ["GANG5"]},
	"GANG6": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 17.0, "heading_change_rate": 7.5, "threat": ["GUN", "GANG1", "GANG2", "GANG3", "GANG4", "GANG5", "GANG7", "GANG8", "GANG9", "EXPLOSION"], "avoid": ["GANG6"]},
	"GANG7": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 17.0, "heading_change_rate": 7.5, "threat": ["GUN", "GANG1", "GANG2", "GANG3", "GANG4", "GANG5", "GANG6", "GANG8", "GANG9", "EXPLOSION"], "avoid": ["GANG7"]},
	"GANG8": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 17.0, "heading_change_rate": 7.5, "threat": ["GUN", "GANG1", "GANG2", "GANG3", "GANG4", "GANG5", "GANG6", "GANG7", "GANG9", "EXPLOSION"], "avoid": ["GANG8"]},
	"GANG9": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 17.0, "heading_change_rate": 7.5, "threat": ["GUN", "GANG1", "GANG2", "GANG3", "GANG4", "GANG5", "GANG6", "GANG7", "GANG8", "EXPLOSION"], "avoid": ["GANG9"]},
	"EMERGENCY": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 20.0, "heading_change_rate": 7.5, "threat": ["EXPLOSION"], "avoid": ["CIVMALE", "CIVFEMALE", "COP"]},
	"CRIMINAL": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 17.0, "heading_change_rate": 7.5, "threat": ["GUN", "COP", "COP_CAR", "EXPLOSION"], "avoid": ["COP", "GANG1", "GANG2", "GANG3", "GANG4", "GANG5", "GANG6", "GANG7", "GANG8", "GANG9"]},
	"PROSTITUTE": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 17.0, "heading_change_rate": 7.5, "threat": ["GUN", "EXPLOSION", "DEADPEDS"], "avoid": ["COP", "GANG1", "GANG2", "GANG3", "GANG4", "GANG5", "GANG6", "GANG7", "GANG8", "GANG9"]},
	"FIREMAN": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 20.0, "heading_change_rate": 7.5, "threat": ["EXPLOSION"], "avoid": ["CIVMALE", "CIVFEMALE", "COP"]},
	"MEDIC": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 20.0, "heading_change_rate": 7.5, "threat": ["EXPLOSION"], "avoid": ["CIVMALE", "CIVFEMALE", "COP"]},
	"UNUSED1": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 17.0, "heading_change_rate": 7.5, "threat": ["GUN", "EXPLOSION", "DEADPEDS"], "avoid": ["PLAYER1", "PLAYER2", "PLAYER3", "PLAYER4", "CIVMALE", "CIVFEMALE", "COP", "GANG1", "GANG2", "GANG3", "GANG4", "GANG5", "GANG6", "GANG7", "GANG8", "GANG9", "CRIMINAL", "SPECIAL"]},
	"UNUSED2": {"radius": 2.0, "see_range": 6.0, "hear_range": 6.0, "flee_distance": 17.0, "heading_change_rate": 7.5, "threat": ["GUN", "EXPLOSION", "DEADPEDS"], "avoid": ["PLAYER1", "PLAYER2", "PLAYER3", "PLAYER4", "CIVMALE", "CIVFEMALE", "COP", "GANG1", "GANG2", "GANG3", "GANG4", "GANG5", "GANG6", "GANG7", "GANG8", "GANG9", "CRIMINAL", "SPECIAL"]},
}

const FACTION_TO_PEDTYPE: Dictionary = {
	"civ": "CIVMALE",
	"beach_tourist": "CIVMALE",
	"skater": "CIVMALE",
	"security": "CIVMALE",
	"golfer": "CIVMALE",
	"dockworker": "CIVMALE",
	"cubans": "GANG1",
	"haitians": "GANG2",
	"sharks": "GANG3",
	"diaz_cartel": "GANG4",
	"vercetti_gang": "GANG6",
	"bikers": "GANG5",
	"forelli": "GANG7",
	"police": "COP",
	"vice_squad": "COP",
	"swat": "COP",
	"fbi": "COP",
	"army": "COP",
	"medic": "EMERGENCY",
	"fireman": "FIREMAN",
}

static var _zone_ped_loaded: bool = false
static var _zone_ped_boxes: Array = []
static var _zone_ped_groups: Dictionary = {}
static var _zone_ped_defs: Dictionary = {}
static var _pedgrp_rows: Array = []


static func _ensure_zone_peds_loaded() -> void:
	if _zone_ped_loaded:
		return
	_zone_ped_loaded = true
	var zpath: String = "res://scripts/data/vc_zone_peds.json"
	var raw: String = ""
	if FileAccess.file_exists(zpath):
		raw = FileAccess.get_file_as_string(zpath)
	else:
		var abs_p: String = ProjectSettings.globalize_path(zpath)
		if FileAccess.file_exists(abs_p):
			raw = FileAccess.get_file_as_string(abs_p)
	if raw == "":
		return
	var parsed: Variant = JSON.parse_string(raw)
	if parsed is Dictionary:
		var d: Dictionary = parsed as Dictionary
		_zone_ped_boxes = d.get("boxes", []) as Array
		_zone_ped_groups = d.get("zones", {}) as Dictionary
		_zone_ped_defs = d.get("peds", {}) as Dictionary
		_pedgrp_rows = d.get("pedgrp_rows", []) as Array


static func get_ped_definition(code: String) -> Dictionary:
	_ensure_zone_peds_loaded()
	return _zone_ped_defs.get(code.to_upper(), {}) as Dictionary


static func get_pedgrp_rows() -> Array:
	_ensure_zone_peds_loaded()
	return _pedgrp_rows


const ZONE_TO_PEDGRP_ALIAS: Dictionary = {
	"armybas": "docks",
	"baggag": "airport",
	"boatyrd": "docks",
	"caryrd": "street5",
	"gang1": "rich1",
	"gang2": "ghetto2",
	"iccream": "street4",
	"kaufcab": "ghetto1",
	"pornstu": "club1",
	"printwk": "ghetto1",
	"testt": "street1",
}


static func pick_zone_pedgrp_row(pos: Vector3, hour: float) -> Dictionary:
	_ensure_zone_peds_loaded()
	if _pedgrp_rows.is_empty():
		return {}
	var zkey: String = "default"
	var best_area: float = 1e20
	for b_var: Variant in _zone_ped_boxes:
		var b: Dictionary = b_var as Dictionary
		if pos.x >= float(b["min_x"]) and pos.x <= float(b["max_x"]) and pos.z >= float(b["min_z"]) and pos.z <= float(b["max_z"]):
			var area: float = (float(b["max_x"]) - float(b["min_x"])) * (float(b["max_z"]) - float(b["min_z"]))
			if area < best_area:
				best_area = area
				zkey = String(b["zone"])
	var is_day: bool = (hour >= 6.0 and hour < 20.0)
	var time_tok: String = "day" if is_day else "night"
	var z_low: String = zkey.to_lower()
	if ZONE_TO_PEDGRP_ALIAS.has(z_low):
		z_low = String(ZONE_TO_PEDGRP_ALIAS[z_low])
	for r_var: Variant in _pedgrp_rows:
		if r_var is Dictionary:
			var rd: Dictionary = r_var as Dictionary
			var lbl: String = String(rd.get("label", "")).to_lower()
			if lbl.contains(z_low) and (lbl.contains(time_tok) or not (lbl.contains("day") or lbl.contains("night"))):
				return rd
	for r_var2: Variant in _pedgrp_rows:
		if r_var2 is Dictionary:
			var rd2: Dictionary = r_var2 as Dictionary
			var lbl2: String = String(rd2.get("label", "")).to_lower()
			if lbl2.contains(z_low):
				return rd2
	return _pedgrp_rows[0] as Dictionary


static func is_pedtype_threat(ped_type: String, other_ped_type: String) -> bool:
	var pt: String = ped_type.to_upper()
	var ot: String = other_ped_type.to_upper()
	if pt == "" or ot == "" or pt == ot:
		return false
	return pedtype_has_threat(pt, ot)


static func resolve_ped_type(explicit_pedtype: String, role: String, faction_id: String, is_female: bool, is_criminal: bool = false) -> String:
	var pt: String = explicit_pedtype.to_upper()
	if pt != "" and PED_TYPES.has(pt):
		return pt
	if is_criminal:
		return "CRIMINAL"
	if role in ["police", "swat", "fbi", "army"]:
		return "COP"
	if faction_id in FACTION_TO_PEDTYPE:
		var mapped_pt: String = String(FACTION_TO_PEDTYPE[faction_id])
		if mapped_pt == "CIVMALE" and is_female:
			return "CIVFEMALE"
		return mapped_pt
	return "CIVFEMALE" if is_female else "CIVMALE"


static func get_ped_type_spec(ped_type: String) -> Dictionary:
	var pt: String = ped_type.to_upper()
	return PED_TYPES.get(pt, PED_TYPES["CIVMALE"]) as Dictionary


static func pedtype_has_threat(ped_type: String, threat_token: String) -> bool:
	var spec: Dictionary = get_ped_type_spec(ped_type)
	var arr: Array = spec.get("threat", []) as Array
	return threat_token.to_upper() in arr


static func pedtype_avoids(ped_type: String, target_token: String) -> bool:
	var spec: Dictionary = get_ped_type_spec(ped_type)
	var arr: Array = spec.get("avoid", []) as Array
	return target_token.to_upper() in arr


static func sample_zone_ped_spec(pos: Vector3, hour: float, seed_val: int, vercetti_owned: bool = false) -> Dictionary:
	_ensure_zone_peds_loaded()
	if _zone_ped_groups.is_empty() or _zone_ped_defs.is_empty():
		return {}
	var zkey: String = "default"
	var best_area: float = 1e20
	for b_var: Variant in _zone_ped_boxes:
		var b: Dictionary = b_var as Dictionary
		if pos.x >= float(b["min_x"]) and pos.x <= float(b["max_x"]) and pos.z >= float(b["min_z"]) and pos.z <= float(b["max_z"]):
			var area: float = (float(b["max_x"]) - float(b["min_x"])) * (float(b["max_z"]) - float(b["min_z"]))
			if area < best_area:
				best_area = area
				zkey = String(b["zone"])
	var zgrp: Dictionary = _zone_ped_groups.get(zkey, _zone_ped_groups.get("default", {})) as Dictionary
	var is_day: bool = (hour >= 6.0 and hour < 20.0)
	var codes: Array = zgrp.get("day" if is_day else "night", []) as Array
	if codes.is_empty():
		codes = (_zone_ped_groups.get("default", {}) as Dictionary).get("day", []) as Array
	if codes.is_empty():
		return {}
	var code: String = String(codes[absi(seed_val) % codes.size()]).to_upper()
	var pdef: Dictionary = _zone_ped_defs.get(code, {}) as Dictionary
	if pdef.is_empty():
		return {}
	var fac: String = String(pdef.get("faction", "civ"))
	var mod_file: String = String(pdef.get("model", "male01.glb"))
	var pedtype_str: String = String(pdef.get("pedtype", "CIVFEMALE" if bool(pdef.get("female", false)) else "CIVMALE"))
	var stat_str: String = String(pdef.get("stat", "STAT_STREET_GUY"))
	var estate_owned: bool = vercetti_owned or GameState.vercetti_estate_owned or GameState.completed_missions.has("rub_out")
	if fac == "diaz_cartel" and estate_owned:
		fac = "vercetti_gang"
		pedtype_str = "GANG6"
		stat_str = "STAT_GANG6"
		mod_file = "vercetti.glb" if (absi(seed_val) % 2 == 0) else "vercetti_gang2.glb"
	return {
		"zone": zkey,
		"code": code,
		"model": "glb:" + mod_file,
		"faction": fac,
		"pedtype": pedtype_str,
		"stat": stat_str,
		"anim_group": String(pdef.get("anim_group", "")),
		"voice_group": String(pdef.get("voice_group", "woman" if bool(pdef.get("female", false)) else "man")),
		"cars_mask": int(pdef.get("cars_mask", 0)),
		"radio": pdef.get("radio", [9, 9]),
		"female": bool(pdef.get("female", false)),
	}


static func resolve_ped_stat_from_ide(ide_stat: String, role: String, faction_id: String, is_female: bool, seed_val: int = 0) -> Dictionary:
	var st_u: String = ide_stat.to_upper()
	if st_u != "" and IDE_PED_STATS.has(st_u):
		var exact: Dictionary = (IDE_PED_STATS[st_u] as Dictionary).duplicate()
		exact["flee_mult"] = clampf(float(exact.get("flee_distance", 17.0)) / 17.0, 0.85, 1.25)
		return exact
	var fallback_key: String = "STAT_SENSIBLE_GIRL" if is_female else "STAT_SENSIBLE_GUY"
	if role in ["police", "swat", "fbi", "army"]:
		fallback_key = "STAT_COP"
	elif faction_id == "medic":
		fallback_key = "STAT_MEDIC"
	elif faction_id == "fireman":
		fallback_key = "STAT_FIREMAN"
	elif faction_id == "cubans":
		fallback_key = "STAT_GANG1"
	elif faction_id == "haitians":
		fallback_key = "STAT_GANG2"
	elif faction_id == "sharks":
		fallback_key = "STAT_GANG3"
	elif faction_id == "diaz_cartel":
		fallback_key = "STAT_GANG4"
	elif faction_id == "bikers":
		fallback_key = "STAT_GANG5"
	elif faction_id == "vercetti_gang":
		fallback_key = "STAT_GANG6"
	elif faction_id == "forelli":
		fallback_key = "STAT_GANG7"
	elif faction_id == "skater":
		fallback_key = "STAT_SKATER"
	elif faction_id == "beach_tourist":
		fallback_key = "STAT_TOURIST" if (absi(seed_val) % 3 == 0) else ("STAT_BEACH_GIRL" if is_female else "STAT_BEACH_GUY")
	elif faction_id == "dockworker":
		fallback_key = "STAT_TOUGH_GUY"
	else:
		var roll: int = absi(seed_val) % 10
		if roll == 0:
			fallback_key = "STAT_SHOPPER"
		elif roll == 1:
			fallback_key = "STAT_OLDSHOPPER" if is_female else "STAT_OLD_GUY"
		elif roll <= 4:
			fallback_key = "STAT_STREET_GIRL" if is_female else "STAT_STREET_GUY"
		elif roll <= 7:
			fallback_key = "STAT_SUIT_GIRL" if is_female else "STAT_SUIT_GUY"
		elif roll == 8:
			fallback_key = "STAT_TOUGH_GIRL" if is_female else "STAT_TOUGH_GUY"
		else:
			fallback_key = "STAT_CRIMINAL"
	var out_fb: Dictionary = (IDE_PED_STATS.get(fallback_key, IDE_PED_STATS["STAT_STREET_GUY"]) as Dictionary).duplicate()
	out_fb["flee_mult"] = clampf(float(out_fb.get("flee_distance", 17.0)) / 17.0, 0.85, 1.25)
	return out_fb


static func pick_district_faction(district_name: String, vercetti_owned: bool = false) -> String:
	var key: String = "Ocean Beach"
	for k: String in DISTRICT_PED_POOLS.keys():
		if district_name.find(k) >= 0:
			key = k
			break
	var pool: Array = DISTRICT_PED_POOLS.get(key, ["civ"])
	var picked: String = String(pool[randi() % pool.size()])
	var estate_owned: bool = vercetti_owned or GameState.vercetti_estate_owned or GameState.completed_missions.has("rub_out")
	if picked == "diaz_cartel" and estate_owned:
		return "vercetti_gang"
	return picked

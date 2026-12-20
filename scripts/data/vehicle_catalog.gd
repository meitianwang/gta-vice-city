extends RefCounted
class_name VehicleCatalog
## 1986 罪恶都市全系陆海空载具数据库（精确动力、驱动形式、悬挂、转向与原厂双色烤漆方案）

const COLOR_PALETTE: Array[Color] = [
	Color(0.020, 0.020, 0.020), # 0
	Color(0.961, 0.961, 0.961), # 1
	Color(0.165, 0.467, 0.631), # 2
	Color(0.518, 0.016, 0.063), # 3
	Color(0.149, 0.216, 0.224), # 4
	Color(0.525, 0.267, 0.431), # 5
	Color(1.000, 0.714, 0.063), # 6
	Color(0.298, 0.459, 0.718), # 7
	Color(0.741, 0.745, 0.776), # 8
	Color(0.369, 0.439, 0.447), # 9
	Color(0.192, 0.000, 0.000), # 10
	Color(0.353, 0.129, 0.141), # 11
	Color(0.518, 0.016, 0.063), # 12
	Color(0.388, 0.196, 0.180), # 13
	Color(0.710, 0.078, 0.000), # 14
	Color(0.541, 0.227, 0.259), # 15
	Color(0.392, 0.051, 0.102), # 16
	Color(0.545, 0.235, 0.267), # 17
	Color(0.620, 0.184, 0.169), # 18
	Color(0.639, 0.227, 0.184), # 19
	Color(0.824, 0.337, 0.200), # 20
	Color(0.573, 0.337, 0.208), # 21
	Color(0.722, 0.486, 0.149), # 22
	Color(0.827, 0.341, 0.200), # 23
	Color(0.886, 0.353, 0.349), # 24
	Color(0.467, 0.165, 0.145), # 25
	Color(0.882, 0.467, 0.263), # 26
	Color(0.769, 0.275, 0.212), # 27
	Color(0.882, 0.471, 0.267), # 28
	Color(0.765, 0.349, 0.220), # 29
	Color(0.275, 0.282, 0.251), # 30
	Color(0.455, 0.467, 0.380), # 31
	Color(0.459, 0.467, 0.388), # 32
	Color(0.569, 0.541, 0.239), # 33
	Color(0.580, 0.549, 0.400), # 34
	Color(1.000, 0.612, 0.063), # 35
	Color(0.847, 0.647, 0.204), # 36
	Color(0.788, 0.741, 0.490), # 37
	Color(0.788, 0.773, 0.569), # 38
	Color(0.831, 0.784, 0.306), # 39
	Color(0.102, 0.200, 0.180), # 40
	Color(0.141, 0.184, 0.169), # 41
	Color(0.114, 0.216, 0.247), # 42
	Color(0.235, 0.290, 0.231), # 43
	Color(0.176, 0.314, 0.216), # 44
	Color(0.322, 0.412, 0.322), # 45
	Color(0.176, 0.408, 0.243), # 46
	Color(0.486, 0.635, 0.510), # 47
	Color(0.298, 0.322, 0.306), # 48
	Color(0.337, 0.467, 0.357), # 49
	Color(0.063, 0.078, 0.314), # 50
	Color(0.282, 0.369, 0.518), # 51
	Color(0.110, 0.153, 0.271), # 52
	Color(0.110, 0.216, 0.435), # 53
	Color(0.169, 0.282, 0.471), # 54
	Color(0.278, 0.361, 0.514), # 55
	Color(0.267, 0.486, 0.573), # 56
	Color(0.239, 0.404, 0.671), # 57
	Color(0.294, 0.490, 0.510), # 58
	Color(0.502, 0.690, 0.718), # 59
	Color(0.239, 0.137, 0.200), # 60
	Color(0.110, 0.161, 0.282), # 61
	Color(0.204, 0.224, 0.255), # 62
	Color(0.251, 0.271, 0.298), # 63
	Color(0.290, 0.176, 0.169), # 64
	Color(0.337, 0.243, 0.200), # 65
	Color(0.255, 0.275, 0.298), # 66
	Color(0.404, 0.153, 0.192), # 67
	Color(0.514, 0.353, 0.459), # 68
	Color(0.525, 0.522, 0.529), # 69
	Color(0.090, 0.090, 0.090), # 70
	Color(0.180, 0.180, 0.180), # 71
	Color(0.271, 0.271, 0.271), # 72
	Color(0.361, 0.361, 0.361), # 73
	Color(0.451, 0.451, 0.451), # 74
	Color(0.541, 0.541, 0.541), # 75
	Color(0.631, 0.631, 0.631), # 76
	Color(0.722, 0.722, 0.722), # 77
	Color(0.812, 0.812, 0.812), # 78
	Color(0.871, 0.875, 0.906), # 79
	Color(0.667, 0.686, 0.667), # 80
	Color(0.416, 0.451, 0.420), # 81
	Color(0.667, 0.686, 0.667), # 82
	Color(0.733, 0.745, 0.710), # 83
	Color(0.878, 0.875, 0.839), # 84
	Color(0.416, 0.435, 0.439), # 85
	Color(0.376, 0.388, 0.373), # 86
	Color(0.416, 0.451, 0.420), # 87
	Color(0.667, 0.686, 0.667), # 88
	Color(0.733, 0.745, 0.710), # 89
	Color(0.129, 0.161, 0.169), # 90
	Color(0.204, 0.220, 0.259), # 91
	Color(0.255, 0.275, 0.282), # 92
	Color(0.306, 0.349, 0.376), # 93
	Color(0.255, 0.271, 0.298), # 94
]

const LEGACY_ALIASES: Dictionary = {
	"vipera_gt": "infernus",
	"sabre_muscle": "sabre_turbo",
	"ocean_cabrio": "stinger",
	"vcpd_cruiser": "police",
	"vice_suv": "fbi_rancher",
	"vice_taxi": "kaufman_cab",
	"vice_sedan": "admiral",
	"jet_speedboat": "squalo",
	"luxury_yacht": "marquis",
	"swamp_airboat": "speeder",
	"maverick_heli": "maverick",
	"attack_heli": "hunter",
	"vcpd_heli": "police_maverick",
	"hearse": "romero",
	"peren": "perennial",
	"topfun": "top_fun",
	"spand": "spand_express",
	"zebra_cab": "zebra",
	"hotring_racer": "hotring",
	"hotring_racer_a": "hotring_a",
	"hotring_racer_b": "hotring_b",
	"hotrina": "hotring_a",
	"hotrinb": "hotring_b",
	"bloodring_banger": "bloodring",
	"bloodring_banger_b": "bloodring_b",
	"bloodra": "bloodring",
	"bloodrb": "bloodring_b",
	"pcj600": "pcj_600",
	"rhino": "rhino_tank",
	"barracks": "barracks_ol",
	"cuban_jetmax": "jetmax",
	"pizzaboy": "pizza_boy",
	"rcbandit": "rc_bandit",
	"rcbaron": "rc_baron",
	"rcraider": "rc_raider",
	"rcgoblin": "rc_goblin",
	"ambulan": "ambulance",
	"bfinject": "bf_injection",
	"blistac": "blista_compact",
	"coastg": "coastguard",
	"cuban": "cuban_hermes",
	"esperant": "esperanto",
	"fbicar": "fbi_washington",
	"fbiranch": "fbi_rancher",
	"firetruk": "fire_truck",
	"gangbur": "gang_burrito",
	"greenwoo": "greenwood",
	"kaufman": "kaufman_cab",
	"landstal": "landstalker",
	"linerun": "linerunner",
	"lovefist": "love_fist",
	"mesa": "mesa_grande",
	"mrwhoop": "mr_whoopee",
	"pheonix": "phoenix",
	"polmav": "police_maverick",
	"sabretur": "sabre_turbo",
	"seaspar": "sea_sparrow",
	"securica": "securicar",
	"sentxs": "sentinel_xs",
	"trash": "trashmaster",
	"vcnmav": "vcn_maverick",
	"vicechee": "vice_cheetah",
	"washing": "washington",
}

const VEHICLES: Dictionary = {
	"infernus": {
		"name": "Infernus 地狱火超跑", "domain": "land", "visual_class": "supercar", "mesh_base": "vipera_gt",
		"mass": 1600.0, "max_speed_kmh": 240.0, "max_speed": 61.20, "accel": 9.86, "brake": 21.45,
		"gears": 5, "drive_type": "4", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.55, "max_lat_g": 11.59, "grip": 9.31, "drift_grip": 1.72, "roll_factor": 0.095,
		"traction_bias": 0.52, "susp_force": 1.80, "susp_damp": 0.19, "damage_mult": 0.72,
		"max_hp": 1000.0, "value": 95000, "size": Vector3(2.00, 1.30, 4.40),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[2, 2], [11, 11], [12, 12], [35, 35], [36, 36]],
	},
	"cheetah": {
		"name": "Cheetah 猎豹跑车", "domain": "land", "visual_class": "supercar", "mesh_base": "vipera_gt",
		"mass": 1200.0, "max_speed_kmh": 230.0, "max_speed": 58.65, "accel": 10.88, "brake": 21.64,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.61, "max_lat_g": 15.86, "grip": 12.74, "drift_grip": 1.91, "roll_factor": 0.078,
		"traction_bias": 0.50, "susp_force": 2.20, "susp_damp": 0.20, "damage_mult": 0.54,
		"max_hp": 1000.0, "value": 105000, "size": Vector3(2.00, 1.40, 4.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[25, 25], [36, 36], [52, 52], [3, 3], [53, 53], [76, 76]],
	},
	"banshee": {
		"name": "Banshee 女妖敞篷跑车", "domain": "land", "visual_class": "cabrio", "mesh_base": "ocean_cabrio",
		"mass": 1400.0, "max_speed_kmh": 200.0, "max_speed": 51.00, "accel": 11.22, "brake": 21.64,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 34.0,
		"wheelbase": 2.61, "max_lat_g": 13.42, "grip": 10.78, "drift_grip": 1.81, "roll_factor": 0.095,
		"traction_bias": 0.53, "susp_force": 1.80, "susp_damp": 0.18, "damage_mult": 0.49,
		"max_hp": 1000.0, "value": 45000, "size": Vector3(2.30, 1.60, 4.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 1], [3, 3], [36, 36], [57, 57]],
	},
	"stinger": {
		"name": "Stinger 毒刺敞篷跑车", "domain": "land", "visual_class": "cabrio", "mesh_base": "ocean_cabrio",
		"mass": 1400.0, "max_speed_kmh": 200.0, "max_speed": 51.00, "accel": 9.52, "brake": 21.45,
		"gears": 5, "drive_type": "F", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.73, "max_lat_g": 14.64, "grip": 11.76, "drift_grip": 1.83, "roll_factor": 0.095,
		"traction_bias": 0.52, "susp_force": 1.80, "susp_damp": 0.20, "damage_mult": 0.50,
		"max_hp": 1000.0, "value": 35000, "size": Vector3(1.90, 1.50, 4.70),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[5, 5], [6, 6], [10, 10], [35, 35], [33, 33], [8, 8], [2, 2], [3, 3]],
	},
	"comet": {
		"name": "Comet 彗星跑车", "domain": "land", "visual_class": "cabrio", "mesh_base": "ocean_cabrio",
		"mass": 1400.0, "max_speed_kmh": 200.0, "max_speed": 51.00, "accel": 9.52, "brake": 21.45,
		"gears": 5, "drive_type": "4", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.73, "max_lat_g": 13.42, "grip": 10.78, "drift_grip": 1.94, "roll_factor": 0.086,
		"traction_bias": 0.50, "susp_force": 2.00, "susp_damp": 0.15, "damage_mult": 0.60,
		"max_hp": 1000.0, "value": 35000, "size": Vector3(1.90, 1.60, 4.70),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 1], [12, 12], [2, 2], [6, 6], [4, 4], [46, 46], [53, 53]],
	},
	"deluxo": {
		"name": "Deluxo 德劳瑞恩跑车", "domain": "land", "visual_class": "supercar", "mesh_base": "vipera_gt",
		"mass": 1600.0, "max_speed_kmh": 200.0, "max_speed": 51.00, "accel": 8.84, "brake": 19.50,
		"gears": 5, "drive_type": "4", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.84, "max_lat_g": 9.76, "grip": 7.84, "drift_grip": 1.83, "roll_factor": 0.076,
		"traction_bias": 0.52, "susp_force": 2.25, "susp_damp": 0.16, "damage_mult": 0.52,
		"max_hp": 1000.0, "value": 35000, "size": Vector3(2.20, 1.70, 4.90),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 1], [3, 3], [6, 6], [46, 46]],
	},
	"phoenix": {
		"name": "Phoenix 凤凰肌肉跑车", "domain": "land", "visual_class": "muscle", "mesh_base": "sabre_muscle",
		"mass": 1400.0, "max_speed_kmh": 200.0, "max_speed": 51.00, "accel": 9.52, "brake": 16.57,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.84, "max_lat_g": 11.20, "grip": 9.10, "drift_grip": 1.78, "roll_factor": 0.128,
		"traction_bias": 0.50, "susp_force": 1.40, "susp_damp": 0.15, "damage_mult": 0.60,
		"max_hp": 1000.0, "value": 45000, "size": Vector3(2.00, 1.50, 4.90),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 1], [3, 3], [2, 2], [6, 6], [79, 41], [8, 41], [12, 76], [16, 76], [23, 76]],
	},
	"sabre_turbo": {
		"name": "Sabre Turbo 涡轮军刀", "domain": "land", "visual_class": "muscle", "mesh_base": "sabre_muscle",
		"mass": 1800.0, "max_speed_kmh": 180.0, "max_speed": 45.90, "accel": 10.88, "brake": 12.00,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 33.0,
		"wheelbase": 2.61, "max_lat_g": 12.81, "grip": 10.29, "drift_grip": 1.81, "roll_factor": 0.132,
		"traction_bias": 0.52, "susp_force": 1.30, "susp_damp": 0.10, "damage_mult": 0.55,
		"max_hp": 1000.0, "value": 45000, "size": Vector3(2.10, 2.10, 4.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[61, 39]],
	},
	"sabre": {
		"name": "Sabre 军刀肌肉车", "domain": "land", "visual_class": "muscle", "mesh_base": "sabre_muscle",
		"mass": 1700.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 8.16, "brake": 16.57,
		"gears": 4, "drive_type": "R", "engine_type": "P", "steer_lock": 35.0,
		"wheelbase": 2.84, "max_lat_g": 10.37, "grip": 8.33, "drift_grip": 1.72, "roll_factor": 0.143,
		"traction_bias": 0.51, "susp_force": 1.20, "susp_damp": 0.15, "damage_mult": 0.52,
		"max_hp": 1000.0, "value": 19000, "size": Vector3(2.00, 1.50, 4.90),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[2, 39], [9, 39], [17, 1], [21, 1], [33, 0], [37, 0], [41, 29], [56, 29]],
	},
	"hotring": {
		"name": "Hotring Racer 环形赛道赛车", "domain": "land", "visual_class": "muscle", "mesh_base": "sabre_muscle",
		"mass": 1600.0, "max_speed_kmh": 220.0, "max_speed": 56.10, "accel": 12.24, "brake": 19.50,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.61, "max_lat_g": 14.03, "grip": 11.27, "drift_grip": 1.91, "roll_factor": 0.090,
		"traction_bias": 0.51, "susp_force": 1.90, "susp_damp": 0.13, "damage_mult": 0.56,
		"max_hp": 1000.0, "value": 45000, "size": Vector3(2.30, 1.30, 4.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[7, 36], [16, 48], [20, 2], [51, 22], [58, 80], [72, 2], [72, 22]],
	},
	"bloodring": {
		"name": "Bloodring Banger 竞技撞车", "domain": "land", "visual_class": "muscle", "mesh_base": "sabre_muscle",
		"mass": 2100.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 8.16, "brake": 12.09,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 35.0,
		"wheelbase": 2.90, "max_lat_g": 9.76, "grip": 7.84, "drift_grip": 1.50, "roll_factor": 0.143,
		"traction_bias": 0.52, "susp_force": 1.20, "susp_damp": 0.03, "damage_mult": 0.30,
		"max_hp": 1000.0, "value": 500, "size": Vector3(2.10, 2.30, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[51, 39], [57, 38], [45, 29], [34, 9], [65, 9], [14, 1], [12, 9], [26, 1]],
	},
	"stallion": {
		"name": "Stallion 种马敞篷肌肉车", "domain": "land", "visual_class": "cabrio", "mesh_base": "ocean_cabrio",
		"mass": 1600.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 7.82, "brake": 15.93,
		"gears": 4, "drive_type": "R", "engine_type": "P", "steer_lock": 35.0,
		"wheelbase": 2.90, "max_lat_g": 9.76, "grip": 7.84, "drift_grip": 1.61, "roll_factor": 0.114,
		"traction_bias": 0.55, "susp_force": 1.50, "susp_damp": 0.10, "damage_mult": 0.64,
		"max_hp": 1000.0, "value": 19000, "size": Vector3(2.10, 1.80, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[57, 8], [8, 17], [43, 21], [54, 38], [67, 8], [37, 78], [65, 79], [25, 78]],
	},
	"blista_compact": {
		"name": "Blista Compact 紧凑轿跑", "domain": "land", "visual_class": "sedan", "mesh_base": "vice_sedan",
		"mass": 1000.0, "max_speed_kmh": 200.0, "max_speed": 51.00, "accel": 10.20, "brake": 21.45,
		"gears": 5, "drive_type": "F", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.73, "max_lat_g": 14.64, "grip": 11.76, "drift_grip": 1.83, "roll_factor": 0.066,
		"traction_bias": 0.50, "susp_force": 2.60, "susp_damp": 0.10, "damage_mult": 0.50,
		"max_hp": 1000.0, "value": 35000, "size": Vector3(1.90, 1.50, 4.70),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[8, 1], [12, 1], [16, 1], [22, 1], [34, 1], [35, 1], [41, 1], [42, 1], [54, 1]],
	},
	"admiral": {
		"name": "Admiral 海军上将轿车", "domain": "land", "visual_class": "sedan", "mesh_base": "vice_sedan",
		"mass": 1650.0, "max_speed_kmh": 165.0, "max_speed": 42.08, "accel": 7.48, "brake": 16.57,
		"gears": 5, "drive_type": "F", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.84, "max_lat_g": 10.37, "grip": 8.33, "drift_grip": 1.72, "roll_factor": 0.143,
		"traction_bias": 0.51, "susp_force": 1.20, "susp_damp": 0.15, "damage_mult": 0.56,
		"max_hp": 1000.0, "value": 35000, "size": Vector3(2.00, 1.50, 4.90),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[37, 37], [42, 42], [53, 53], [62, 62], [7, 7], [10, 10], [11, 11], [15, 15]],
	},
	"sentinel": {
		"name": "Sentinel 哨兵豪华轿车", "domain": "land", "visual_class": "sedan", "mesh_base": "vice_sedan",
		"mass": 1400.0, "max_speed_kmh": 165.0, "max_speed": 42.08, "accel": 8.16, "brake": 19.83,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.84, "max_lat_g": 11.10, "grip": 8.92, "drift_grip": 1.72, "roll_factor": 0.132,
		"traction_bias": 0.55, "susp_force": 1.30, "susp_damp": 0.13, "damage_mult": 0.56,
		"max_hp": 1000.0, "value": 35000, "size": Vector3(2.00, 1.60, 4.90),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[30, 0], [2, 0], [36, 0], [8, 0], [10, 0], [11, 0], [14, 0], [49, 0]],
	},
	"sentinel_xs": {
		"name": "Sentinel XS 运动哨兵", "domain": "land", "visual_class": "sedan", "mesh_base": "vice_sedan",
		"mass": 1700.0, "max_speed_kmh": 200.0, "max_speed": 51.00, "accel": 8.16, "brake": 19.50,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.84, "max_lat_g": 11.59, "grip": 9.31, "drift_grip": 1.72, "roll_factor": 0.114,
		"traction_bias": 0.55, "susp_force": 1.50, "susp_damp": 0.13, "damage_mult": 0.65,
		"max_hp": 1000.0, "value": 35000, "size": Vector3(2.00, 1.60, 4.90),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[51, 0], [61, 0], [41, 0], [11, 0], [64, 0], [40, 0], [38, 0], [10, 0]],
	},
	"washington": {
		"name": "Washington 华盛顿行政车", "domain": "land", "visual_class": "sedan", "mesh_base": "vice_sedan",
		"mass": 1850.0, "max_speed_kmh": 180.0, "max_speed": 45.90, "accel": 7.14, "brake": 14.62,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.84, "max_lat_g": 10.37, "grip": 8.33, "drift_grip": 1.40, "roll_factor": 0.171,
		"traction_bias": 0.51, "susp_force": 1.00, "susp_damp": 1.20, "damage_mult": 0.60,
		"max_hp": 1000.0, "value": 18000, "size": Vector3(2.00, 2.00, 4.90),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[9, 9], [30, 30], [36, 36], [42, 42], [13, 13], [25, 25], [54, 54], [60, 60]],
	},
	"oceanic": {
		"name": "Oceanic 海洋复古老爷车", "domain": "land", "visual_class": "sedan", "mesh_base": "vice_sedan",
		"mass": 1900.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 5.44, "brake": 12.00,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.90, "max_lat_g": 10.37, "grip": 8.33, "drift_grip": 1.50, "roll_factor": 0.171,
		"traction_bias": 0.52, "susp_force": 1.00, "susp_damp": 0.10, "damage_mult": 0.45,
		"max_hp": 1000.0, "value": 20000, "size": Vector3(1.90, 1.70, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[51, 1], [58, 8], [60, 1], [68, 8], [2, 1], [13, 8], [22, 1], [36, 8]],
	},
	"esperanto": {
		"name": "Esperanto 复古双门轿车", "domain": "land", "visual_class": "sedan", "mesh_base": "vice_sedan",
		"mass": 1800.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 6.12, "brake": 12.00,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 28.0,
		"wheelbase": 2.90, "max_lat_g": 10.98, "grip": 8.82, "drift_grip": 1.72, "roll_factor": 0.171,
		"traction_bias": 0.52, "susp_force": 1.00, "susp_damp": 0.05, "damage_mult": 0.54,
		"max_hp": 1000.0, "value": 19000, "size": Vector3(2.00, 1.60, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[45, 75], [47, 76], [33, 75], [13, 76], [54, 75], [69, 76], [59, 75], [87, 76]],
	},
	"idaho": {
		"name": "Idaho 爱达荷复古轿车", "domain": "land", "visual_class": "sedan", "mesh_base": "vice_sedan",
		"mass": 1600.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 5.44, "brake": 12.09,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.90, "max_lat_g": 9.15, "grip": 7.35, "drift_grip": 1.50, "roll_factor": 0.171,
		"traction_bias": 0.52, "susp_force": 1.00, "susp_damp": 0.10, "damage_mult": 0.44,
		"max_hp": 1000.0, "value": 20000, "size": Vector3(1.90, 1.70, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[62, 37], [78, 38], [2, 62], [3, 87], [2, 78], [5, 78], [5, 62], [7, 78]],
	},
	"manana": {
		"name": "Manana 迷你双门车", "domain": "land", "visual_class": "sedan", "mesh_base": "vice_sedan",
		"mass": 1000.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 5.10, "brake": 15.60,
		"gears": 4, "drive_type": "F", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.61, "max_lat_g": 12.20, "grip": 9.80, "drift_grip": 1.85, "roll_factor": 0.107,
		"traction_bias": 0.50, "susp_force": 1.60, "susp_damp": 0.08, "damage_mult": 0.50,
		"max_hp": 1000.0, "value": 9000, "size": Vector3(2.00, 1.40, 4.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[58, 1], [69, 1], [75, 77], [18, 1], [32, 1], [45, 45], [13, 1], [34, 1]],
	},
	"virgo": {
		"name": "Virgo 经典美式轿跑", "domain": "land", "visual_class": "muscle", "mesh_base": "sabre_muscle",
		"mass": 1700.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 5.10, "brake": 13.65,
		"gears": 4, "drive_type": "R", "engine_type": "P", "steer_lock": 32.0,
		"wheelbase": 2.61, "max_lat_g": 12.20, "grip": 9.80, "drift_grip": 1.85, "roll_factor": 0.114,
		"traction_bias": 0.50, "susp_force": 1.50, "susp_damp": 0.08, "damage_mult": 0.85,
		"max_hp": 1000.0, "value": 9000, "size": Vector3(2.00, 1.50, 4.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[40, 65], [71, 72], [52, 66], [64, 72], [30, 72], [60, 72]],
	},
	"greenwood": {
		"name": "Greenwood 格林伍德轿车", "domain": "land", "visual_class": "sedan", "mesh_base": "vice_sedan",
		"mass": 1800.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 5.10, "brake": 12.00,
		"gears": 4, "drive_type": "R", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.90, "max_lat_g": 10.98, "grip": 8.82, "drift_grip": 1.72, "roll_factor": 0.143,
		"traction_bias": 0.52, "susp_force": 1.20, "susp_damp": 0.09, "damage_mult": 0.54,
		"max_hp": 1000.0, "value": 19000, "size": Vector3(2.00, 1.70, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[78, 78], [80, 13], [2, 78], [11, 79], [16, 8], [25, 8], [33, 78], [42, 79]],
	},
	"glendale": {
		"name": "Glendale 经典四门老爷车", "domain": "land", "visual_class": "sedan", "mesh_base": "vice_sedan",
		"mass": 1600.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 5.44, "brake": 12.09,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.90, "max_lat_g": 9.15, "grip": 7.35, "drift_grip": 1.50, "roll_factor": 0.171,
		"traction_bias": 0.52, "susp_force": 1.00, "susp_damp": 0.10, "damage_mult": 0.40,
		"max_hp": 1000.0, "value": 20000, "size": Vector3(1.90, 1.70, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[67, 76], [68, 76], [78, 76], [2, 76], [16, 76], [18, 76], [25, 76], [45, 88]],
	},
	"voodoo": {
		"name": "Voodoo 海地帮跳跳车", "domain": "land", "visual_class": "lowrider", "mesh_base": "sabre_muscle",
		"mass": 1800.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 7.82, "brake": 12.67,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.90, "max_lat_g": 11.59, "grip": 9.31, "drift_grip": 1.72, "roll_factor": 0.107,
		"traction_bias": 0.45, "susp_force": 1.60, "susp_damp": 0.05, "damage_mult": 0.41,
		"max_hp": 1000.0, "value": 30000, "size": Vector3(2.10, 1.80, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[13, 72]],
	},
	"cuban_hermes": {
		"name": "Cuban Hermes 古巴火焰车", "domain": "land", "visual_class": "flame_muscle", "mesh_base": "sabre_muscle",
		"mass": 2150.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 8.50, "brake": 12.00,
		"gears": 5, "drive_type": "4", "engine_type": "P", "steer_lock": 40.0,
		"wheelbase": 2.90, "max_lat_g": 9.15, "grip": 7.35, "drift_grip": 1.61, "roll_factor": 0.214,
		"traction_bias": 0.53, "susp_force": 0.80, "susp_damp": 0.08, "damage_mult": 0.55,
		"max_hp": 1000.0, "value": 10000, "size": Vector3(2.10, 2.20, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 1]],
	},
	"hermes": {
		"name": "Hermes 赫尔墨斯复古车", "domain": "land", "visual_class": "muscle", "mesh_base": "sabre_muscle",
		"mass": 1950.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 6.12, "brake": 12.00,
		"gears": 5, "drive_type": "F", "engine_type": "P", "steer_lock": 28.0,
		"wheelbase": 2.90, "max_lat_g": 9.00, "grip": 6.86, "drift_grip": 1.61, "roll_factor": 0.171,
		"traction_bias": 0.51, "susp_force": 1.00, "susp_damp": 0.05, "damage_mult": 0.42,
		"max_hp": 1000.0, "value": 19000, "size": Vector3(2.00, 2.00, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[2, 2], [16, 16], [17, 17], [21, 21], [32, 32], [38, 38], [43, 43], [60, 60]],
	},
	"stretch": {
		"name": "Stretch 加长豪华礼宾车", "domain": "land", "visual_class": "limo", "mesh_base": "vice_sedan",
		"mass": 2200.0, "max_speed_kmh": 180.0, "max_speed": 45.90, "accel": 4.50, "brake": 19.50,
		"gears": 5, "drive_type": "F", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 4.23, "max_lat_g": 9.00, "grip": 6.57, "drift_grip": 1.72, "roll_factor": 0.143,
		"traction_bias": 0.50, "susp_force": 1.20, "susp_damp": 0.07, "damage_mult": 0.72,
		"max_hp": 1000.0, "value": 40000, "size": Vector3(2.00, 1.30, 7.30),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[84, 84], [1, 1], [79, 79], [78, 78]],
	},
	"love_fist": {
		"name": "Love Fist 摇滚礼宾车", "domain": "land", "visual_class": "limo", "mesh_base": "vice_sedan",
		"mass": 2700.0, "max_speed_kmh": 180.0, "max_speed": 45.90, "accel": 5.10, "brake": 19.50,
		"gears": 5, "drive_type": "4", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 4.23, "max_lat_g": 11.10, "grip": 8.92, "drift_grip": 1.50, "roll_factor": 0.143,
		"traction_bias": 0.51, "susp_force": 1.20, "susp_damp": 0.09, "damage_mult": 0.47,
		"max_hp": 1000.0, "value": 40000, "size": Vector3(2.00, 1.60, 7.30),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[13, 13]],
	},
	"romero": {
		"name": "Romero's Hearse 罗密欧灵车", "domain": "land", "visual_class": "limo", "mesh_base": "vice_sedan",
		"mass": 2500.0, "max_speed_kmh": 150.0, "max_speed": 38.25, "accel": 4.76, "brake": 16.26,
		"gears": 5, "drive_type": "F", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 3.22, "max_lat_g": 9.76, "grip": 7.84, "drift_grip": 1.60, "roll_factor": 0.122,
		"traction_bias": 0.53, "susp_force": 1.40, "susp_damp": 0.10, "damage_mult": 1.25,
		"max_hp": 1000.0, "value": 10000, "size": Vector3(1.90, 1.40, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[0, 1], [70, 1], [71, 1], [72, 1], [73, 1]],
	},
	"taxi": {
		"name": "Vice City Taxi 黄色出租车", "domain": "land", "visual_class": "taxi", "mesh_base": "vice_taxi",
		"mass": 1450.0, "max_speed_kmh": 180.0, "max_speed": 45.90, "accel": 6.46, "brake": 17.74,
		"gears": 5, "drive_type": "F", "engine_type": "P", "steer_lock": 35.0,
		"wheelbase": 3.13, "max_lat_g": 12.20, "grip": 9.80, "drift_grip": 1.72, "roll_factor": 0.122,
		"traction_bias": 0.52, "susp_force": 1.40, "susp_damp": 0.10, "damage_mult": 0.51,
		"max_hp": 1000.0, "value": 20000, "size": Vector3(2.10, 1.60, 5.40),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[6, 75], [6, 73], [6, 76]],
	},
	"cabbie": {
		"name": "Cabbie 复古圆顶出租车", "domain": "land", "visual_class": "taxi", "mesh_base": "vice_taxi",
		"mass": 1750.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 7.48, "brake": 13.65,
		"gears": 4, "drive_type": "R", "engine_type": "P", "steer_lock": 40.0,
		"wheelbase": 2.90, "max_lat_g": 12.81, "grip": 10.29, "drift_grip": 1.83, "roll_factor": 0.071,
		"traction_bias": 0.54, "susp_force": 2.40, "susp_damp": 0.09, "damage_mult": 0.40,
		"max_hp": 1000.0, "value": 10000, "size": Vector3(2.20, 2.30, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[6, 76]],
	},
	"kaufman_cab": {
		"name": "Kaufman Cab 考夫曼出租车", "domain": "land", "visual_class": "taxi", "mesh_base": "vice_taxi",
		"mass": 1650.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 8.16, "brake": 13.65,
		"gears": 4, "drive_type": "R", "engine_type": "P", "steer_lock": 40.0,
		"wheelbase": 2.90, "max_lat_g": 12.20, "grip": 9.80, "drift_grip": 1.91, "roll_factor": 0.086,
		"traction_bias": 0.52, "susp_force": 2.00, "susp_damp": 0.11, "damage_mult": 0.32,
		"max_hp": 1000.0, "value": 10000, "size": Vector3(2.10, 2.20, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[6, 76]],
	},
	"landstalker": {
		"name": "Landstalker 越野休旅车", "domain": "land", "visual_class": "suv", "mesh_base": "vice_suv",
		"mass": 1700.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 6.80, "brake": 12.09,
		"gears": 5, "drive_type": "4", "engine_type": "D", "steer_lock": 35.0,
		"wheelbase": 2.90, "max_lat_g": 10.37, "grip": 8.33, "drift_grip": 1.83, "roll_factor": 0.101,
		"traction_bias": 0.51, "susp_force": 1.70, "susp_damp": 0.08, "damage_mult": 0.23,
		"max_hp": 1000.0, "value": 25000, "size": Vector3(2.00, 2.00, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[11, 73], [18, 74], [47, 75], [41, 76], [64, 73], [52, 74], [56, 75], [32, 76]],
	},
	"rancher": {
		"name": "Rancher 牧场硬派越野", "domain": "land", "visual_class": "suv", "mesh_base": "vice_suv",
		"mass": 2500.0, "max_speed_kmh": 170.0, "max_speed": 43.35, "accel": 6.80, "brake": 13.65,
		"gears": 5, "drive_type": "4", "engine_type": "P", "steer_lock": 35.0,
		"wheelbase": 3.19, "max_lat_g": 11.22, "grip": 9.02, "drift_grip": 1.68, "roll_factor": 0.156,
		"traction_bias": 0.50, "susp_force": 1.10, "susp_damp": 0.10, "damage_mult": 0.35,
		"max_hp": 1000.0, "value": 40000, "size": Vector3(2.50, 2.60, 5.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[32, 3], [32, 42], [32, 53], [32, 66], [32, 14], [32, 32]],
	},
	"patriot": {
		"name": "Patriot 爱国者军用越野", "domain": "land", "visual_class": "suv", "mesh_base": "vice_suv",
		"mass": 2500.0, "max_speed_kmh": 170.0, "max_speed": 43.35, "accel": 6.46, "brake": 15.93,
		"gears": 5, "drive_type": "4", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 3.31, "max_lat_g": 11.22, "grip": 9.02, "drift_grip": 1.68, "roll_factor": 0.114,
		"traction_bias": 0.50, "susp_force": 1.50, "susp_damp": 0.10, "damage_mult": 0.25,
		"max_hp": 1000.0, "value": 40000, "size": Vector3(2.40, 2.20, 5.70),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[43, 0]],
	},
	"mesa_grande": {
		"name": "Mesa Grande 吉普越野车", "domain": "land", "visual_class": "suv", "mesh_base": "vice_suv",
		"mass": 1300.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 7.82, "brake": 12.09,
		"gears": 5, "drive_type": "4", "engine_type": "D", "steer_lock": 35.0,
		"wheelbase": 2.03, "max_lat_g": 11.59, "grip": 9.31, "drift_grip": 1.83, "roll_factor": 0.107,
		"traction_bias": 0.51, "susp_force": 1.60, "susp_damp": 0.07, "damage_mult": 0.30,
		"max_hp": 1000.0, "value": 25000, "size": Vector3(2.00, 2.20, 3.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[30, 65], [48, 65], [64, 68], [64, 71], [11, 73], [60, 68], [74, 64]],
	},
	"bf_injection": {
		"name": "BF Injection 海滩越野沙丘车", "domain": "land", "visual_class": "buggy", "mesh_base": "ocean_cabrio",
		"mass": 800.0, "max_speed_kmh": 170.0, "max_speed": 43.35, "accel": 11.90, "brake": 12.00,
		"gears": 4, "drive_type": "R", "engine_type": "P", "steer_lock": 35.0,
		"wheelbase": 2.03, "max_lat_g": 14.64, "grip": 11.76, "drift_grip": 1.89, "roll_factor": 0.132,
		"traction_bias": 0.50, "susp_force": 1.30, "susp_damp": 0.05, "damage_mult": 0.40,
		"max_hp": 1000.0, "value": 15000, "size": Vector3(2.00, 1.50, 3.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[54, 37], [13, 1], [25, 1], [38, 59], [42, 1], [46, 1], [55, 1], [2, 37]],
	},
	"sandking": {
		"name": "Sandking 沙漠之王拉力越野", "domain": "land", "visual_class": "suv", "mesh_base": "vice_suv",
		"mass": 2000.0, "max_speed_kmh": 170.0, "max_speed": 43.35, "accel": 8.50, "brake": 15.93,
		"gears": 5, "drive_type": "4", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 3.31, "max_lat_g": 11.22, "grip": 9.02, "drift_grip": 1.68, "roll_factor": 0.095,
		"traction_bias": 0.50, "susp_force": 1.80, "susp_damp": 0.15, "damage_mult": 0.35,
		"max_hp": 1000.0, "value": 40000, "size": Vector3(2.40, 2.20, 5.70),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[15, 78], [49, 78], [69, 78], [45, 78], [51, 78], [66, 78], [56, 78], [12, 78]],
	},
	"bobcat": {
		"name": "Bobcat 山猫皮卡", "domain": "land", "visual_class": "suv", "mesh_base": "vice_suv",
		"mass": 2000.0, "max_speed_kmh": 165.0, "max_speed": 42.08, "accel": 5.78, "brake": 16.57,
		"gears": 5, "drive_type": "4", "engine_type": "D", "steer_lock": 35.0,
		"wheelbase": 2.90, "max_lat_g": 10.98, "grip": 8.82, "drift_grip": 1.63, "roll_factor": 0.086,
		"traction_bias": 0.57, "susp_force": 2.00, "susp_damp": 0.12, "damage_mult": 0.20,
		"max_hp": 1000.0, "value": 26000, "size": Vector3(2.10, 2.30, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[5, 8], [32, 8], [43, 8], [67, 8], [11, 11], [8, 90], [2, 2], [83, 13]],
	},
	"pony": {
		"name": "Pony 商用厢式货车", "domain": "land", "visual_class": "van", "mesh_base": "vice_suv",
		"mass": 2600.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 5.10, "brake": 12.00,
		"gears": 5, "drive_type": "R", "engine_type": "D", "steer_lock": 30.0,
		"wheelbase": 3.48, "max_lat_g": 10.37, "grip": 8.33, "drift_grip": 1.50, "roll_factor": 0.066,
		"traction_bias": 0.46, "susp_force": 2.60, "susp_damp": 0.07, "damage_mult": 0.50,
		"max_hp": 1000.0, "value": 20000, "size": Vector3(2.00, 2.60, 6.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[62, 62], [58, 58], [62, 62], [58, 58], [32, 32], [88, 88], [1, 1], [3, 3]],
	},
	"burrito": {
		"name": "Burrito 街区面包车", "domain": "land", "visual_class": "van", "mesh_base": "vice_suv",
		"mass": 1900.0, "max_speed_kmh": 150.0, "max_speed": 38.25, "accel": 8.50, "brake": 16.57,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.90, "max_lat_g": 11.83, "grip": 9.51, "drift_grip": 1.66, "roll_factor": 0.132,
		"traction_bias": 0.51, "susp_force": 1.30, "susp_damp": 0.08, "damage_mult": 0.50,
		"max_hp": 1000.0, "value": 26000, "size": Vector3(2.30, 2.30, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[41, 41], [48, 48], [52, 52], [64, 64], [71, 71], [85, 85], [10, 10], [62, 62]],
	},
	"gang_burrito": {
		"name": "Gang Burrito 鲨鱼帮战车", "domain": "land", "visual_class": "van", "mesh_base": "vice_suv",
		"mass": 2000.0, "max_speed_kmh": 150.0, "max_speed": 38.25, "accel": 9.18, "brake": 20.47,
		"gears": 5, "drive_type": "4", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.90, "max_lat_g": 11.59, "grip": 9.31, "drift_grip": 1.83, "roll_factor": 0.122,
		"traction_bias": 0.52, "susp_force": 1.40, "susp_damp": 0.14, "damage_mult": 0.50,
		"max_hp": 1000.0, "value": 26000, "size": Vector3(2.10, 2.30, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[16, 74]],
	},
	"mr_whoopee": {
		"name": "Mr. Whoopee 樱桃冰淇淋车", "domain": "land", "visual_class": "icecream", "mesh_base": "vice_suv",
		"mass": 1700.0, "max_speed_kmh": 145.0, "max_speed": 36.98, "accel": 4.50, "brake": 12.00,
		"gears": 4, "drive_type": "F", "engine_type": "D", "steer_lock": 35.0,
		"wheelbase": 2.90, "max_lat_g": 9.15, "grip": 7.35, "drift_grip": 1.61, "roll_factor": 0.143,
		"traction_bias": 0.50, "susp_force": 1.20, "susp_damp": 0.10, "damage_mult": 0.77,
		"max_hp": 1000.0, "value": 29000, "size": Vector3(2.00, 2.50, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 16], [1, 56], [1, 17], [1, 53], [1, 5], [1, 35]],
	},
	"securicar": {
		"name": "Securicar 银行运钞装甲车", "domain": "land", "visual_class": "armored", "mesh_base": "vice_suv",
		"mass": 7000.0, "max_speed_kmh": 170.0, "max_speed": 43.35, "accel": 4.50, "brake": 16.38,
		"gears": 5, "drive_type": "R", "engine_type": "D", "steer_lock": 27.0,
		"wheelbase": 3.94, "max_lat_g": 9.15, "grip": 7.35, "drift_grip": 1.50, "roll_factor": 0.143,
		"traction_bias": 0.46, "susp_force": 1.20, "susp_damp": 0.10, "damage_mult": 0.35,
		"max_hp": 1500.0, "value": 40000, "size": Vector3(2.60, 3.20, 6.80),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[4, 75]],
	},
	"trashmaster": {
		"name": "Trashmaster 重型垃圾车", "domain": "land", "visual_class": "truck", "mesh_base": "vice_suv",
		"mass": 5500.0, "max_speed_kmh": 110.0, "max_speed": 28.05, "accel": 4.50, "brake": 12.00,
		"gears": 4, "drive_type": "R", "engine_type": "D", "steer_lock": 30.0,
		"wheelbase": 4.64, "max_lat_g": 9.00, "grip": 5.68, "drift_grip": 1.72, "roll_factor": 0.122,
		"traction_bias": 0.50, "susp_force": 1.40, "susp_damp": 0.06, "damage_mult": 0.20,
		"max_hp": 1000.0, "value": 5000, "size": Vector3(2.90, 3.20, 8.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 75]],
	},
	"linerunner": {
		"name": "Linerunner 重型半挂牵引车", "domain": "land", "visual_class": "truck", "mesh_base": "vice_suv",
		"mass": 3800.0, "max_speed_kmh": 120.0, "max_speed": 30.60, "accel": 6.12, "brake": 15.60,
		"gears": 5, "drive_type": "R", "engine_type": "D", "steer_lock": 25.0,
		"wheelbase": 4.35, "max_lat_g": 11.59, "grip": 9.31, "drift_grip": 1.40, "roll_factor": 0.095,
		"traction_bias": 0.40, "susp_force": 1.80, "susp_damp": 0.04, "damage_mult": 0.25,
		"max_hp": 1000.0, "value": 35000, "size": Vector3(2.60, 3.20, 7.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[13, 76], [24, 77], [63, 78], [42, 76], [54, 77], [39, 78], [11, 76], [62, 77]],
	},
	"bus": {
		"name": "Vice City Bus 城市公交车", "domain": "land", "visual_class": "bus", "mesh_base": "vice_suv",
		"mass": 5500.0, "max_speed_kmh": 130.0, "max_speed": 33.15, "accel": 4.50, "brake": 12.00,
		"gears": 4, "drive_type": "R", "engine_type": "D", "steer_lock": 30.0,
		"wheelbase": 4.64, "max_lat_g": 9.00, "grip": 6.37, "drift_grip": 1.83, "roll_factor": 0.143,
		"traction_bias": 0.45, "susp_force": 1.20, "susp_damp": 0.07, "damage_mult": 0.75,
		"max_hp": 1000.0, "value": 15000, "size": Vector3(2.90, 3.20, 8.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[43, 82], [48, 82], [56, 82], [58, 82], [63, 82], [2, 82]],
	},
	"caddy": {
		"name": "Golf Caddy 绿叶高尔夫球车", "domain": "land", "visual_class": "caddy", "mesh_base": "faggio",
		"mass": 1000.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 6.46, "brake": 25.35,
		"gears": 1, "drive_type": "4", "engine_type": "E", "steer_lock": 30.0,
		"wheelbase": 2.03, "max_lat_g": 12.20, "grip": 9.80, "drift_grip": 1.83, "roll_factor": 0.086,
		"traction_bias": 0.50, "susp_force": 2.00, "susp_damp": 0.09, "damage_mult": 0.50,
		"max_hp": 1000.0, "value": 9000, "size": Vector3(2.00, 2.80, 3.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[58, 1], [2, 1], [5, 1], [18, 1], [32, 1], [45, 1], [13, 1], [34, 1]],
	},
	"police": {
		"name": "VCPD 罪恶都市巡逻警车", "domain": "land", "visual_class": "police", "mesh_base": "vcpd_cruiser",
		"mass": 1600.0, "max_speed_kmh": 200.0, "max_speed": 51.00, "accel": 9.52, "brake": 21.64,
		"gears": 5, "drive_type": "4", "engine_type": "P", "steer_lock": 35.0,
		"wheelbase": 2.90, "max_lat_g": 12.81, "grip": 10.29, "drift_grip": 1.68, "roll_factor": 0.086,
		"traction_bias": 0.52, "susp_force": 2.00, "susp_damp": 0.12, "damage_mult": 0.24,
		"max_hp": 1000.0, "value": 25000, "size": Vector3(2.10, 1.60, 5.00),
		"has_siren": true, "is_bike": false, "underglow": false, "color_pairs": [[46, 1]],
	},
	"vice_cheetah": {
		"name": "VCPD 缉毒组便衣猎豹", "domain": "land", "visual_class": "vice_police", "mesh_base": "vipera_gt",
		"mass": 1200.0, "max_speed_kmh": 230.0, "max_speed": 58.65, "accel": 10.88, "brake": 21.64,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.61, "max_lat_g": 15.86, "grip": 12.74, "drift_grip": 1.91, "roll_factor": 0.078,
		"traction_bias": 0.50, "susp_force": 2.20, "susp_damp": 0.20, "damage_mult": 0.54,
		"max_hp": 1000.0, "value": 105000, "size": Vector3(2.00, 1.40, 4.50),
		"has_siren": true, "is_bike": false, "underglow": false, "color_pairs": [[3, 3], [6, 6], [7, 7], [52, 52], [76, 76]],
	},
	"enforcer": {
		"name": "VCPD Enforcer 特警装甲运兵车", "domain": "land", "visual_class": "swat_van", "mesh_base": "vice_suv",
		"mass": 4000.0, "max_speed_kmh": 170.0, "max_speed": 43.35, "accel": 5.78, "brake": 16.38,
		"gears": 5, "drive_type": "R", "engine_type": "D", "steer_lock": 27.0,
		"wheelbase": 3.94, "max_lat_g": 10.37, "grip": 8.33, "drift_grip": 1.50, "roll_factor": 0.095,
		"traction_bias": 0.46, "susp_force": 1.80, "susp_damp": 0.10, "damage_mult": 0.16,
		"max_hp": 1500.0, "value": 40000, "size": Vector3(2.40, 2.90, 6.80),
		"has_siren": true, "is_bike": false, "underglow": false, "color_pairs": [[46, 1]],
	},
	"fbi_rancher": {
		"name": "FBI Rancher 联邦重装越野", "domain": "land", "visual_class": "fbi_suv", "mesh_base": "vice_suv",
		"mass": 3500.0, "max_speed_kmh": 170.0, "max_speed": 43.35, "accel": 7.48, "brake": 16.57,
		"gears": 5, "drive_type": "4", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 3.31, "max_lat_g": 11.22, "grip": 9.02, "drift_grip": 1.68, "roll_factor": 0.156,
		"traction_bias": 0.50, "susp_force": 1.10, "susp_damp": 0.20, "damage_mult": 0.30,
		"max_hp": 1000.0, "value": 40000, "size": Vector3(2.40, 2.50, 5.70),
		"has_siren": true, "is_bike": false, "underglow": false, "color_pairs": [[6, 6]],
	},
	"fbi_washington": {
		"name": "FBI Washington 联邦特工轿车", "domain": "land", "visual_class": "fbi_car", "mesh_base": "vice_sedan",
		"mass": 1500.0, "max_speed_kmh": 190.0, "max_speed": 48.45, "accel": 8.16, "brake": 19.50,
		"gears": 5, "drive_type": "4", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 2.84, "max_lat_g": 11.35, "grip": 9.11, "drift_grip": 1.96, "roll_factor": 0.107,
		"traction_bias": 0.51, "susp_force": 1.60, "susp_damp": 0.12, "damage_mult": 0.23,
		"max_hp": 1000.0, "value": 18000, "size": Vector3(2.00, 1.60, 4.90),
		"has_siren": true, "is_bike": false, "underglow": false, "color_pairs": [[71, 73]],
	},
	"ambulance": {
		"name": "Vice City Ambulance 急救救护车", "domain": "land", "visual_class": "ambulance", "mesh_base": "vice_suv",
		"mass": 2600.0, "max_speed_kmh": 190.0, "max_speed": 48.45, "accel": 8.16, "brake": 13.65,
		"gears": 5, "drive_type": "4", "engine_type": "D", "steer_lock": 35.0,
		"wheelbase": 3.77, "max_lat_g": 11.59, "grip": 9.31, "drift_grip": 1.72, "roll_factor": 0.122,
		"traction_bias": 0.47, "susp_force": 1.40, "susp_damp": 0.07, "damage_mult": 0.33,
		"max_hp": 1000.0, "value": 10000, "size": Vector3(2.20, 2.00, 6.50),
		"has_siren": true, "is_bike": false, "underglow": false, "color_pairs": [[1, 3]],
	},
	"fire_truck": {
		"name": "VCFD Firetruck 重型消防水炮车", "domain": "land", "visual_class": "firetruck", "mesh_base": "vice_suv",
		"mass": 6500.0, "max_speed_kmh": 170.0, "max_speed": 43.35, "accel": 7.48, "brake": 19.50,
		"gears": 5, "drive_type": "R", "engine_type": "D", "steer_lock": 27.0,
		"wheelbase": 4.47, "max_lat_g": 9.00, "grip": 6.37, "drift_grip": 1.50, "roll_factor": 0.143,
		"traction_bias": 0.50, "susp_force": 1.20, "susp_damp": 0.08, "damage_mult": 0.26,
		"max_hp": 1500.0, "value": 15000, "size": Vector3(2.90, 3.20, 7.70),
		"has_siren": true, "is_bike": false, "underglow": false, "color_pairs": [[3, 1]],
	},
	"barracks_ol": {
		"name": "Barracks OL 美军重型运兵卡车", "domain": "land", "visual_class": "military_truck", "mesh_base": "vice_suv",
		"mass": 10500.0, "max_speed_kmh": 180.0, "max_speed": 45.90, "accel": 4.50, "brake": 19.50,
		"gears": 5, "drive_type": "4", "engine_type": "D", "steer_lock": 27.0,
		"wheelbase": 4.47, "max_lat_g": 10.37, "grip": 8.33, "drift_grip": 1.50, "roll_factor": 0.143,
		"traction_bias": 0.47, "susp_force": 1.20, "susp_damp": 0.05, "damage_mult": 0.26,
		"max_hp": 1500.0, "value": 10000, "size": Vector3(3.30, 3.20, 7.70),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[43, 0]],
	},
	"rhino_tank": {
		"name": "Rhino 犀牛重型主战坦克", "domain": "land", "visual_class": "tank", "mesh_base": "rhino_tank",
		"mass": 18000.0, "max_speed_kmh": 80.0, "max_speed": 26.50, "accel": 5.40, "brake": 16.00,
		"gears": 4, "drive_type": "4", "engine_type": "D", "steer_lock": 20.0,
		"wheelbase": 3.62, "max_lat_g": 9.15, "grip": 7.35, "drift_grip": 1.72, "roll_factor": 0.095,
		"traction_bias": 0.50, "susp_force": 1.80, "susp_damp": 0.05, "damage_mult": 0.09,
		"max_hp": 5000.0, "value": 110000, "size": Vector3(3.45, 2.48, 6.25),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 1], [3, 3], [53, 53]],
	},
	"pcj_600": {
		"name": "PCJ-600 公路竞速跑摩", "domain": "land", "visual_class": "sport_bike", "mesh_base": "pcj_600",
		"mass": 500.0, "max_speed_kmh": 188.0, "handling_max_velocity": 190.0, "bike_drag": 0.015, "max_speed": 52.22, "accel": 14.20, "brake": 22.00,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 35.0,
		"wheelbase": 1.40, "max_lat_g": 16.00, "grip": 13.80, "drift_grip": 2.04, "roll_factor": 0.240,
		"traction_bias": 0.48, "susp_force": 0.85, "susp_damp": 0.15, "damage_mult": 0.15,
		"max_hp": 1000.0, "value": 10000, "size": Vector3(0.86, 1.14, 2.28),
		"has_siren": false, "is_bike": true, "underglow": false, "color_pairs": [[13, 13], [22, 22], [35, 35], [38, 38], [2, 2], [3, 3], [48, 48], [51, 51]],
	},
	"faggio": {
		"name": "Faggio 意式复古踏板车", "domain": "land", "visual_class": "scooter", "mesh_base": "faggio",
		"mass": 350.0, "max_speed_kmh": 115.0, "handling_max_velocity": 190.0, "bike_drag": 0.040, "max_speed": 31.94, "accel": 8.20, "brake": 22.00,
		"gears": 3, "drive_type": "R", "engine_type": "P", "steer_lock": 35.0,
		"wheelbase": 1.40, "max_lat_g": 16.00, "grip": 13.80, "drift_grip": 2.04, "roll_factor": 0.240,
		"traction_bias": 0.49, "susp_force": 1.00, "susp_damp": 0.15, "damage_mult": 0.11,
		"max_hp": 1000.0, "value": 10000, "size": Vector3(0.76, 1.06, 1.92),
		"has_siren": false, "is_bike": true, "underglow": false, "color_pairs": [[2, 37], [68, 78], [11, 79], [15, 8], [33, 37], [44, 78], [56, 79], [60, 8]],
	},
	"pizza_boy": {
		"name": "Pizza Boy 披萨外卖踏板车", "domain": "land", "visual_class": "pizza_scooter", "mesh_base": "faggio",
		"mass": 350.0, "max_speed_kmh": 115.0, "handling_max_velocity": 190.0, "bike_drag": 0.040, "max_speed": 31.94, "accel": 8.20, "brake": 22.00,
		"gears": 3, "drive_type": "R", "engine_type": "P", "steer_lock": 35.0,
		"wheelbase": 1.40, "max_lat_g": 16.00, "grip": 13.80, "drift_grip": 2.04, "roll_factor": 0.240,
		"traction_bias": 0.49, "susp_force": 1.00, "susp_damp": 0.15, "damage_mult": 0.11,
		"max_hp": 1000.0, "value": 10000, "size": Vector3(0.76, 1.06, 1.92),
		"has_siren": false, "is_bike": true, "underglow": false, "color_pairs": [[14, 6]],
	},
	"sanchez": {
		"name": "Sanchez 越野泥地摩托", "domain": "land", "visual_class": "dirt_bike", "mesh_base": "pcj_600",
		"mass": 500.0, "max_speed_kmh": 158.0, "handling_max_velocity": 190.0, "bike_drag": 0.022, "max_speed": 43.89, "accel": 12.60, "brake": 22.00,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 35.0,
		"wheelbase": 1.40, "max_lat_g": 16.00, "grip": 13.80, "drift_grip": 2.56, "roll_factor": 0.240,
		"traction_bias": 0.48, "susp_force": 0.85, "susp_damp": 0.15, "damage_mult": 0.15,
		"max_hp": 1000.0, "value": 10000, "size": Vector3(0.86, 1.14, 2.28),
		"has_siren": false, "is_bike": true, "underglow": false, "color_pairs": [[6, 6], [46, 46], [53, 53], [3, 3]],
	},
	"freeway": {
		"name": "Freeway 美式哈雷巡航重机", "domain": "land", "visual_class": "chopper_bike", "mesh_base": "pcj_600",
		"mass": 800.0, "max_speed_kmh": 152.0, "handling_max_velocity": 190.0, "bike_drag": 0.025, "max_speed": 42.22, "accel": 11.40, "brake": 22.00,
		"gears": 4, "drive_type": "R", "engine_type": "P", "steer_lock": 35.0,
		"wheelbase": 1.40, "max_lat_g": 14.64, "grip": 11.76, "drift_grip": 1.87, "roll_factor": 0.240,
		"traction_bias": 0.51, "susp_force": 0.65, "susp_damp": 0.20, "damage_mult": 0.24,
		"max_hp": 1000.0, "value": 10000, "size": Vector3(0.86, 1.14, 2.28),
		"has_siren": false, "is_bike": true, "underglow": false, "color_pairs": [[79, 79], [84, 84], [7, 7], [11, 11], [19, 19], [22, 22], [36, 36], [53, 53]],
	},
	"angel": {
		"name": "Angel 飞车党定制哈雷", "domain": "land", "visual_class": "chopper_bike", "mesh_base": "pcj_600",
		"mass": 800.0, "max_speed_kmh": 156.0, "handling_max_velocity": 190.0, "bike_drag": 0.024, "max_speed": 43.33, "accel": 11.80, "brake": 22.00,
		"gears": 4, "drive_type": "R", "engine_type": "P", "steer_lock": 35.0,
		"wheelbase": 1.40, "max_lat_g": 14.64, "grip": 11.76, "drift_grip": 1.96, "roll_factor": 0.240,
		"traction_bias": 0.52, "susp_force": 0.65, "susp_damp": 0.20, "damage_mult": 0.24,
		"max_hp": 1000.0, "value": 10000, "size": Vector3(0.86, 1.14, 2.28),
		"has_siren": false, "is_bike": true, "underglow": false, "color_pairs": [[14, 75]],
	},
	"squalo": {
		"name": "Squalo 竞速劈浪快艇", "domain": "water", "visual_class": "speedboat", "mesh_base": "jet_speedboat",
		"mass": 2200.0, "max_speed_kmh": 162.0, "max_speed": 45.00, "accel": 11.20, "brake": 14.00,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 24.0,
		"wheelbase": 3.65, "max_lat_g": 16.00, "grip": 13.80, "drift_grip": 4.80, "roll_factor": 0.240,
		"traction_bias": 0.65, "susp_force": 0.45, "susp_damp": 5.00, "damage_mult": 0.33,
		"max_hp": 1000.0, "value": 60000, "size": Vector3(2.35, 1.18, 6.30),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 3], [1, 5], [1, 16], [1, 22], [1, 35], [1, 44], [1, 53], [1, 57]],
	},
	"speeder": {
		"name": "Speeder 经典海湾游艇", "domain": "water", "visual_class": "speedboat", "mesh_base": "jet_speedboat",
		"mass": 2200.0, "max_speed_kmh": 138.0, "max_speed": 38.33, "accel": 9.20, "brake": 14.00,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 20.0,
		"wheelbase": 3.65, "max_lat_g": 16.00, "grip": 13.80, "drift_grip": 4.80, "roll_factor": 0.132,
		"traction_bias": 0.65, "susp_force": 1.30, "susp_damp": 3.00, "damage_mult": 0.39,
		"max_hp": 1000.0, "value": 30000, "size": Vector3(2.35, 1.18, 6.30),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 3], [1, 5], [1, 16], [1, 22], [1, 35], [1, 44], [1, 53], [1, 57]],
	},
	"jetmax": {
		"name": "Jetmax 双引擎竞速赛艇", "domain": "water", "visual_class": "speedboat", "mesh_base": "jet_speedboat",
		"mass": 3000.0, "max_speed_kmh": 165.0, "max_speed": 45.83, "accel": 11.60, "brake": 14.00,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 24.0,
		"wheelbase": 3.65, "max_lat_g": 16.00, "grip": 13.80, "drift_grip": 4.80, "roll_factor": 0.229,
		"traction_bias": 0.50, "susp_force": 0.75, "susp_damp": 4.00, "damage_mult": 0.45,
		"max_hp": 1000.0, "value": 48000, "size": Vector3(2.35, 1.18, 6.30),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[36, 13]],
	},
	"marquis": {
		"name": "Marquis 科尔特斯豪华帆船游艇", "domain": "water", "visual_class": "yacht", "mesh_base": "luxury_yacht",
		"mass": 5000.0, "max_speed_kmh": 44.0, "max_speed": 12.22, "accel": 2.40, "brake": 14.00,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 38.0,
		"wheelbase": 4.80, "max_lat_g": 9.00, "grip": 5.50, "drift_grip": 4.80, "roll_factor": 0.171,
		"traction_bias": 0.40, "susp_force": 1.00, "susp_damp": 3.00, "damage_mult": 0.38,
		"max_hp": 1000.0, "value": 99000, "size": Vector3(3.55, 2.45, 9.60),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[12, 35], [50, 32], [40, 26], [66, 36]],
	},
	"rio": {
		"name": "Rio 迈阿密海湾巡航艇", "domain": "water", "visual_class": "yacht", "mesh_base": "luxury_yacht",
		"mass": 3000.0, "max_speed_kmh": 54.0, "max_speed": 15.00, "accel": 3.10, "brake": 14.00,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 20.0,
		"wheelbase": 4.80, "max_lat_g": 9.00, "grip": 5.50, "drift_grip": 4.80, "roll_factor": 0.171,
		"traction_bias": 0.50, "susp_force": 1.00, "susp_damp": 3.00, "damage_mult": 0.23,
		"max_hp": 1000.0, "value": 70000, "size": Vector3(3.55, 2.45, 9.60),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 1]],
	},
	"tropic": {
		"name": "Tropic 热带休闲快艇", "domain": "water", "visual_class": "speedboat", "mesh_base": "jet_speedboat",
		"mass": 2200.0, "max_speed_kmh": 84.0, "max_speed": 23.33, "accel": 5.60, "brake": 14.00,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 24.0,
		"wheelbase": 3.65, "max_lat_g": 16.00, "grip": 13.80, "drift_grip": 4.80, "roll_factor": 0.095,
		"traction_bias": 0.45, "susp_force": 1.80, "susp_damp": 3.00, "damage_mult": 0.33,
		"max_hp": 1000.0, "value": 73000, "size": Vector3(2.35, 1.18, 6.30),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 1]],
	},
	"predator": {
		"name": "VCPD Predator 警用巡逻炮艇", "domain": "water", "visual_class": "police_boat", "mesh_base": "jet_speedboat",
		"mass": 2200.0, "max_speed_kmh": 112.0, "max_speed": 31.11, "accel": 7.80, "brake": 14.00,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 24.0,
		"wheelbase": 3.65, "max_lat_g": 16.00, "grip": 13.80, "drift_grip": 4.80, "roll_factor": 0.171,
		"traction_bias": 0.58, "susp_force": 1.00, "susp_damp": 3.00, "damage_mult": 0.33,
		"max_hp": 1000.0, "value": 40000, "size": Vector3(2.35, 1.18, 6.30),
		"has_siren": true, "is_bike": false, "underglow": false, "color_pairs": [[46, 1]],
	},
	"coastguard": {
		"name": "Coastguard 海岸警卫快艇", "domain": "water", "visual_class": "police_boat", "mesh_base": "jet_speedboat",
		"mass": 1200.0, "max_speed_kmh": 108.0, "max_speed": 30.00, "accel": 7.40, "brake": 14.00,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 24.0,
		"wheelbase": 3.65, "max_lat_g": 16.00, "grip": 13.80, "drift_grip": 4.80, "roll_factor": 0.171,
		"traction_bias": 0.70, "susp_force": 1.00, "susp_damp": 3.00, "damage_mult": 0.18,
		"max_hp": 1000.0, "value": 10000, "size": Vector3(2.35, 1.18, 6.30),
		"has_siren": true, "is_bike": false, "underglow": false, "color_pairs": [[1, 15], [1, 53]],
	},
	"dinghy": {
		"name": "Dinghy 轻型充气艇", "domain": "water", "visual_class": "dinghy", "mesh_base": "jet_speedboat",
		"mass": 800.0, "max_speed_kmh": 76.0, "max_speed": 21.11, "accel": 5.20, "brake": 14.00,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 3.65, "max_lat_g": 16.00, "grip": 13.80, "drift_grip": 4.80, "roll_factor": 0.171,
		"traction_bias": 1.00, "susp_force": 1.00, "susp_damp": 4.50, "damage_mult": 0.12,
		"max_hp": 1000.0, "value": 5000, "size": Vector3(2.35, 1.18, 6.30),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 15], [1, 53]],
	},
	"maverick": {
		"name": "Maverick 独行侠民用直升机", "domain": "air", "visual_class": "heli", "mesh_base": "maverick_heli",
		"mass": 5000.0, "max_speed_kmh": 200.0, "max_speed": 64.00, "accel": 14.00, "brake": 19.00,
		"gears": 1, "drive_type": "4", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 3.94, "max_lat_g": 9.00, "grip": 6.37, "drift_grip": 1.94, "roll_factor": 0.034,
		"traction_bias": 0.50, "susp_force": 5.00, "susp_damp": 0.15, "damage_mult": 0.75,
		"max_hp": 1000.0, "value": 45000, "size": Vector3(2.30, 2.35, 6.80),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 14], [1, 42], [1, 57], [54, 1], [1, 3], [3, 1], [12, 39], [74, 35]],
	},
	"vcn_maverick": {
		"name": "VCN Maverick 新闻采访直升机", "domain": "air", "visual_class": "heli", "mesh_base": "maverick_heli",
		"mass": 3500.0, "max_speed_kmh": 200.0, "max_speed": 64.00, "accel": 14.00, "brake": 19.00,
		"gears": 1, "drive_type": "4", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 3.94, "max_lat_g": 9.00, "grip": 6.37, "drift_grip": 1.94, "roll_factor": 0.034,
		"traction_bias": 0.50, "susp_force": 5.00, "susp_damp": 0.15, "damage_mult": 0.65,
		"max_hp": 1000.0, "value": 50000, "size": Vector3(2.30, 2.35, 6.80),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 2]],
	},
	"police_maverick": {
		"name": "VCPD Maverick 警用探照直升机", "domain": "air", "visual_class": "police_heli", "mesh_base": "vcpd_heli",
		"mass": 4500.0, "max_speed_kmh": 200.0, "max_speed": 64.00, "accel": 14.00, "brake": 19.00,
		"gears": 1, "drive_type": "4", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 3.94, "max_lat_g": 9.00, "grip": 6.37, "drift_grip": 1.94, "roll_factor": 0.034,
		"traction_bias": 0.50, "susp_force": 5.00, "susp_damp": 0.10, "damage_mult": 0.65,
		"max_hp": 1000.0, "value": 52000, "size": Vector3(2.30, 2.35, 6.80),
		"has_siren": true, "is_bike": false, "underglow": false, "color_pairs": [[46, 1]],
	},
	"sparrow": {
		"name": "Sparrow 麻雀轻型气泡直升机", "domain": "air", "visual_class": "light_heli", "mesh_base": "maverick_heli",
		"mass": 2500.0, "max_speed_kmh": 200.0, "max_speed": 64.00, "accel": 14.00, "brake": 19.00,
		"gears": 1, "drive_type": "4", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 3.94, "max_lat_g": 9.00, "grip": 6.37, "drift_grip": 1.94, "roll_factor": 0.034,
		"traction_bias": 0.50, "susp_force": 5.00, "susp_damp": 0.10, "damage_mult": 0.50,
		"max_hp": 1000.0, "value": 25000, "size": Vector3(2.30, 2.35, 6.80),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 3]],
	},
	"sea_sparrow": {
		"name": "Sea Sparrow 水上武装直升机", "domain": "air", "visual_class": "light_heli", "mesh_base": "maverick_heli",
		"mass": 3000.0, "max_speed_kmh": 200.0, "max_speed": 64.00, "accel": 14.00, "brake": 19.00,
		"gears": 1, "drive_type": "4", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 3.94, "max_lat_g": 9.00, "grip": 6.37, "drift_grip": 1.94, "roll_factor": 0.034,
		"traction_bias": 0.50, "susp_force": 5.00, "susp_damp": 0.10, "damage_mult": 0.60,
		"max_hp": 1000.0, "value": 28000, "size": Vector3(2.30, 2.35, 6.80),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[75, 2]],
	},
	"hunter": {
		"name": "Hunter 阿帕奇军用武装直升机", "domain": "air", "visual_class": "attack_heli", "mesh_base": "hunter",
		"mass": 10000.0, "max_speed_kmh": 200.0, "max_speed": 64.00, "accel": 14.00, "brake": 19.00,
		"gears": 1, "drive_type": "4", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 3.36, "max_lat_g": 9.00, "grip": 6.37, "drift_grip": 1.94, "roll_factor": 0.114,
		"traction_bias": 0.50, "susp_force": 1.50, "susp_damp": 0.10, "damage_mult": 0.50,
		"max_hp": 1500.0, "value": 99000, "size": Vector3(2.10, 2.20, 5.80),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[43, 0]],
	},
	"skimmer": {
		"name": "Skimmer 罪恶湾双浮筒水上飞机", "domain": "air", "visual_class": "seaplane", "mesh_base": "skimmer",
		"mass": 5000.0, "max_speed_kmh": 200.0, "max_speed": 51.00, "accel": 5.78, "brake": 6.50,
		"gears": 1, "drive_type": "4", "engine_type": "P", "steer_lock": 24.0,
		"wheelbase": 3.83, "max_lat_g": 10.13, "grip": 8.13, "drift_grip": 4.80, "roll_factor": 0.057,
		"traction_bias": 0.50, "susp_force": 3.00, "susp_damp": 0.75, "damage_mult": 0.50,
		"max_hp": 1000.0, "value": 10000, "size": Vector3(3.20, 2.15, 6.60),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 3], [1, 5], [1, 16], [1, 22], [1, 35], [1, 44], [1, 53], [1, 57]],
	},
	"perennial": {
		"name": "Perennial 常青藤旅行车", "domain": "land", "visual_class": "wagon", "mesh_base": "peren",
		"mass": 1200.0, "max_speed_kmh": 150.0, "max_speed": 38.25, "accel": 4.42, "brake": 11.00,
		"gears": 5, "drive_type": "F", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 3.13, "max_lat_g": 11.59, "grip": 9.31, "drift_grip": 1.72, "roll_factor": 0.122,
		"traction_bias": 0.53, "susp_force": 1.40, "susp_damp": 0.10, "damage_mult": 0.60,
		"max_hp": 1000.0, "value": 10000, "size": Vector3(1.90, 1.40, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[18, 1], [37, 1], [55, 1], [59, 1], [43, 1], [47, 1], [66, 1], [31, 1]],
	},
	"moonbeam": {
		"name": "Moonbeam 月光家用厢车", "domain": "land", "visual_class": "van", "mesh_base": "moonbeam",
		"mass": 2000.0, "max_speed_kmh": 150.0, "max_speed": 38.25, "accel": 5.10, "brake": 11.00,
		"gears": 5, "drive_type": "F", "engine_type": "D", "steer_lock": 30.0,
		"wheelbase": 3.50, "max_lat_g": 10.98, "grip": 8.82, "drift_grip": 1.72, "roll_factor": 0.122,
		"traction_bias": 0.47, "susp_force": 1.40, "susp_damp": 0.10, "damage_mult": 0.75,
		"max_hp": 1000.0, "value": 16000, "size": Vector3(2.20, 2.50, 5.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[43, 43], [48, 48], [54, 54], [61, 61], [64, 64], [9, 9], [13, 13], [32, 32]],
	},
	"walton": {
		"name": "Walton 沃尔顿老式农卡", "domain": "land", "visual_class": "pickup", "mesh_base": "walton",
		"mass": 1850.0, "max_speed_kmh": 150.0, "max_speed": 38.25, "accel": 4.76, "brake": 12.67,
		"gears": 4, "drive_type": "4", "engine_type": "D", "steer_lock": 35.0,
		"wheelbase": 3.11, "max_lat_g": 9.76, "grip": 7.84, "drift_grip": 1.48, "roll_factor": 0.086,
		"traction_bias": 0.50, "susp_force": 2.00, "susp_damp": 0.12, "damage_mult": 0.19,
		"max_hp": 1000.0, "value": 26000, "size": Vector3(2.10, 2.10, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[72, 72], [93, 93], [4, 4], [11, 11], [42, 42], [51, 51], [60, 60], [64, 64]],
	},
	"regina": {
		"name": "Regina 瑞吉娜木纹旅行车", "domain": "land", "visual_class": "wagon", "mesh_base": "regina",
		"mass": 1500.0, "max_speed_kmh": 165.0, "max_speed": 42.08, "accel": 5.44, "brake": 11.00,
		"gears": 4, "drive_type": "F", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 3.27, "max_lat_g": 9.76, "grip": 7.84, "drift_grip": 1.83, "roll_factor": 0.143,
		"traction_bias": 0.52, "susp_force": 1.20, "susp_damp": 0.10, "damage_mult": 0.48,
		"max_hp": 1000.0, "value": 18000, "size": Vector3(1.90, 1.70, 4.90),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[53, 32], [15, 32], [45, 32], [34, 30], [65, 32], [14, 32], [12, 32], [43, 32]],
	},
	"rumpo": {
		"name": "Rumpo 朗普货运面包车", "domain": "land", "visual_class": "van", "mesh_base": "rumpo",
		"mass": 2000.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 6.12, "brake": 11.00,
		"gears": 5, "drive_type": "F", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 3.65, "max_lat_g": 12.20, "grip": 9.80, "drift_grip": 1.61, "roll_factor": 0.122,
		"traction_bias": 0.48, "susp_force": 1.40, "susp_damp": 0.05, "damage_mult": 0.60,
		"max_hp": 1000.0, "value": 26000, "size": Vector3(2.10, 2.10, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[78, 73], [16, 72], [1, 75], [18, 74], [88, 88], [37, 1], [59, 59], [19, 19]],
	},
	"top_fun": {
		"name": "Top Fun 遥控竞赛改装厢车", "domain": "land", "visual_class": "van", "mesh_base": "topfun",
		"mass": 1900.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 5.10, "brake": 11.70,
		"gears": 5, "drive_type": "R", "engine_type": "D", "steer_lock": 30.0,
		"wheelbase": 3.65, "max_lat_g": 10.37, "grip": 8.33, "drift_grip": 1.50, "roll_factor": 0.078,
		"traction_bias": 0.46, "susp_force": 2.20, "susp_damp": 0.07, "damage_mult": 0.43,
		"max_hp": 1000.0, "value": 20000, "size": Vector3(2.00, 2.60, 6.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[88, 75]],
	},
	"zebra": {
		"name": "Zebra Cab 斑马纹王牌出租车", "domain": "land", "visual_class": "taxi", "mesh_base": "zebra",
		"mass": 2250.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 8.84, "brake": 17.55,
		"gears": 4, "drive_type": "R", "engine_type": "P", "steer_lock": 40.0,
		"wheelbase": 3.82, "max_lat_g": 12.20, "grip": 9.80, "drift_grip": 1.72, "roll_factor": 0.090,
		"traction_bias": 0.52, "susp_force": 1.90, "susp_damp": 0.11, "damage_mult": 0.18,
		"max_hp": 1000.0, "value": 10000, "size": Vector3(2.20, 2.30, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[12, 73]],
	},
	"baggage": {
		"name": "Baggage Handler 机场行李牵引车", "domain": "land", "visual_class": "utility", "mesh_base": "baggage",
		"mass": 1000.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 4.76, "brake": 25.35,
		"gears": 1, "drive_type": "4", "engine_type": "E", "steer_lock": 30.0,
		"wheelbase": 2.31, "max_lat_g": 12.20, "grip": 9.80, "drift_grip": 1.83, "roll_factor": 0.086,
		"traction_bias": 0.50, "susp_force": 2.00, "susp_damp": 0.09, "damage_mult": 0.50,
		"max_hp": 1000.0, "value": 9000, "size": Vector3(2.00, 2.80, 3.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 73], [1, 74], [1, 75], [1, 76], [1, 77], [1, 78], [1, 79]],
	},
	"boxville": {
		"name": "Boxville 方盒厢式配送车", "domain": "land", "visual_class": "truck", "mesh_base": "boxville",
		"mass": 5500.0, "max_speed_kmh": 140.0, "max_speed": 35.70, "accel": 4.76, "brake": 11.00,
		"gears": 5, "drive_type": "R", "engine_type": "D", "steer_lock": 30.0,
		"wheelbase": 4.15, "max_lat_g": 10.00, "grip": 8.04, "drift_grip": 1.50, "roll_factor": 0.190,
		"traction_bias": 0.46, "susp_force": 0.90, "susp_damp": 0.08, "damage_mult": 0.40,
		"max_hp": 1000.0, "value": 22000, "size": Vector3(3.00, 3.80, 6.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[22, 77], [32, 76], [46, 75], [57, 74], [66, 74], [78, 75], [1, 74]],
	},
	"benson": {
		"name": "Benson 本森轻型厢式货车", "domain": "land", "visual_class": "truck", "mesh_base": "benson",
		"mass": 3500.0, "max_speed_kmh": 140.0, "max_speed": 35.70, "accel": 5.10, "brake": 11.00,
		"gears": 5, "drive_type": "R", "engine_type": "D", "steer_lock": 30.0,
		"wheelbase": 3.90, "max_lat_g": 10.00, "grip": 8.04, "drift_grip": 1.50, "roll_factor": 0.068,
		"traction_bias": 0.46, "susp_force": 2.50, "susp_damp": 0.11, "damage_mult": 0.53,
		"max_hp": 1000.0, "value": 22000, "size": Vector3(2.30, 3.30, 6.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[87, 54], [87, 64], [8, 2], [33, 55], [56, 69], [89, 11], [33, 2]],
	},
	"spand_express": {
		"name": "Spand Express 速派快递冷藏车", "domain": "land", "visual_class": "truck", "mesh_base": "spand",
		"mass": 2400.0, "max_speed_kmh": 150.0, "max_speed": 38.25, "accel": 5.10, "brake": 11.00,
		"gears": 5, "drive_type": "F", "engine_type": "D", "steer_lock": 30.0,
		"wheelbase": 4.31, "max_lat_g": 10.98, "grip": 8.82, "drift_grip": 1.72, "roll_factor": 0.122,
		"traction_bias": 0.47, "susp_force": 1.40, "susp_damp": 0.10, "damage_mult": 0.90,
		"max_hp": 1000.0, "value": 16000, "size": Vector3(2.20, 2.50, 5.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[9, 9], [32, 32], [69, 69], [73, 73], [81, 81], [34, 34]],
	},
	"mule": {
		"name": "Mule 骡子中型货运卡车", "domain": "land", "visual_class": "truck", "mesh_base": "mule",
		"mass": 3500.0, "max_speed_kmh": 140.0, "max_speed": 35.70, "accel": 4.08, "brake": 11.00,
		"gears": 5, "drive_type": "R", "engine_type": "D", "steer_lock": 30.0,
		"wheelbase": 4.31, "max_lat_g": 10.00, "grip": 8.04, "drift_grip": 1.50, "roll_factor": 0.068,
		"traction_bias": 0.46, "susp_force": 2.50, "susp_damp": 0.11, "damage_mult": 0.53,
		"max_hp": 1000.0, "value": 22000, "size": Vector3(2.30, 3.30, 6.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[63, 63], [67, 67], [69, 69], [91, 91], [3, 3], [7, 7]],
	},
	"yankee": {
		"name": "Yankee 扬基重型货运卡车", "domain": "land", "visual_class": "truck", "mesh_base": "yankee",
		"mass": 4500.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 4.76, "brake": 11.00,
		"gears": 5, "drive_type": "R", "engine_type": "D", "steer_lock": 30.0,
		"wheelbase": 5.32, "max_lat_g": 9.15, "grip": 7.35, "drift_grip": 1.50, "roll_factor": 0.095,
		"traction_bias": 0.50, "susp_force": 1.80, "susp_damp": 0.12, "damage_mult": 0.45,
		"max_hp": 1000.0, "value": 22000, "size": Vector3(2.40, 3.80, 6.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[28, 72], [36, 73], [48, 74], [59, 72], [67, 73], [34, 74], [13, 72], [18, 73]],
	},
	"flatbed": {
		"name": "Flatbed 平板重型运输卡车", "domain": "land", "visual_class": "truck", "mesh_base": "flatbed",
		"mass": 8500.0, "max_speed_kmh": 150.0, "max_speed": 38.25, "accel": 3.40, "brake": 19.50,
		"gears": 5, "drive_type": "R", "engine_type": "D", "steer_lock": 27.0,
		"wheelbase": 5.98, "max_lat_g": 10.74, "grip": 8.62, "drift_grip": 1.50, "roll_factor": 0.081,
		"traction_bias": 0.46, "susp_force": 2.10, "susp_damp": 0.05, "damage_mult": 0.43,
		"max_hp": 1000.0, "value": 10000, "size": Vector3(3.10, 4.10, 7.70),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[84, 15], [84, 58], [84, 31], [32, 74], [43, 31], [1, 31], [77, 31], [32, 74]],
	},
	"packer": {
		"name": "Packer 斜坡轿运拖车", "domain": "land", "visual_class": "truck", "mesh_base": "packer",
		"mass": 8000.0, "max_speed_kmh": 150.0, "max_speed": 38.25, "accel": 4.42, "brake": 11.12,
		"gears": 5, "drive_type": "R", "engine_type": "D", "steer_lock": 30.0,
		"wheelbase": 10.13, "max_lat_g": 7.93, "grip": 6.37, "drift_grip": 1.83, "roll_factor": 0.114,
		"traction_bias": 0.35, "susp_force": 1.50, "susp_damp": 0.04, "damage_mult": 0.40,
		"max_hp": 1000.0, "value": 20000, "size": Vector3(2.90, 3.60, 8.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[74, 76], [93, 77], [76, 78], [15, 76], [31, 77], [43, 78], [48, 76]],
	},
	"coach": {
		"name": "Coach 长途豪华大巴", "domain": "land", "visual_class": "bus", "mesh_base": "coach",
		"mass": 9500.0, "max_speed_kmh": 150.0, "max_speed": 38.25, "accel": 4.42, "brake": 11.12,
		"gears": 5, "drive_type": "R", "engine_type": "D", "steer_lock": 30.0,
		"wheelbase": 7.85, "max_lat_g": 7.93, "grip": 6.37, "drift_grip": 1.83, "roll_factor": 0.114,
		"traction_bias": 0.35, "susp_force": 1.50, "susp_damp": 0.04, "damage_mult": 0.48,
		"max_hp": 1000.0, "value": 20000, "size": Vector3(2.90, 3.60, 8.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[56, 75], [75, 79], [13, 76], [44, 27], [67, 77], [55, 52], [21, 26], [74, 15]],
	},
	"hotring_a": {
		"name": "Hotring Racer A 热环赛车 A 型", "domain": "land", "visual_class": "sport", "mesh_base": "hotrina",
		"mass": 1600.0, "max_speed_kmh": 220.0, "max_speed": 56.10, "accel": 12.24, "brake": 19.50,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 3.11, "max_lat_g": 14.03, "grip": 11.27, "drift_grip": 1.91, "roll_factor": 0.090,
		"traction_bias": 0.51, "susp_force": 1.90, "susp_damp": 0.13, "damage_mult": 0.56,
		"max_hp": 1000.0, "value": 45000, "size": Vector3(2.30, 1.30, 4.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[2, 35], [36, 2], [51, 53], [91, 2], [11, 22], [40, 35]],
	},
	"hotring_b": {
		"name": "Hotring Racer B 热环赛车 B 型", "domain": "land", "visual_class": "sport", "mesh_base": "hotrinb",
		"mass": 1600.0, "max_speed_kmh": 220.0, "max_speed": 56.10, "accel": 12.24, "brake": 19.50,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 3.11, "max_lat_g": 14.03, "grip": 11.27, "drift_grip": 1.91, "roll_factor": 0.090,
		"traction_bias": 0.51, "susp_force": 1.90, "susp_damp": 0.13, "damage_mult": 0.56,
		"max_hp": 1000.0, "value": 45000, "size": Vector3(2.30, 1.30, 4.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[7, 53], [3, 40], [35, 53], [40, 75], [42, 2], [46, 6]],
	},
	"bloodring_b": {
		"name": "Bloodring Banger B 血环撞击赛车 B 型", "domain": "land", "visual_class": "muscle", "mesh_base": "bloodrb",
		"mass": 1600.0, "max_speed_kmh": 160.0, "max_speed": 40.80, "accel": 8.84, "brake": 12.09,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 35.0,
		"wheelbase": 3.58, "max_lat_g": 10.98, "grip": 8.82, "drift_grip": 1.50, "roll_factor": 0.171,
		"traction_bias": 0.52, "susp_force": 1.00, "susp_damp": 0.06, "damage_mult": 0.30,
		"max_hp": 1000.0, "value": 500, "size": Vector3(2.00, 2.00, 5.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[51, 9], [57, 1], [45, 9], [34, 1], [65, 9], [14, 1], [12, 9], [26, 1]],
	},
	"rc_bandit": {
		"name": "RC Bandit 遥控越野模型赛车", "domain": "land", "visual_class": "rc_car", "mesh_base": "rcbandit",
		"mass": 100.0, "max_speed_kmh": 75.0, "max_speed": 19.12, "accel": 11.90, "brake": 11.00,
		"gears": 1, "drive_type": "4", "engine_type": "E", "steer_lock": 25.0,
		"wheelbase": 0.80, "max_lat_g": 13.42, "grip": 10.78, "drift_grip": 1.61, "roll_factor": 0.107,
		"traction_bias": 0.49, "susp_force": 1.60, "susp_damp": 0.10, "damage_mult": 0.05,
		"max_hp": 1000.0, "value": 500, "size": Vector3(0.80, 1.00, 1.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[17, 27], [28, 38], [38, 47], [46, 57], [41, 27], [57, 48], [67, 58], [64, 37]],
	},
	"rc_baron": {
		"name": "RC Baron 遥控双翼轰炸模型机", "domain": "air", "visual_class": "seaplane", "mesh_base": "rcbaron",
		"mass": 150.0, "max_speed_kmh": 75.0, "max_speed": 28.00, "accel": 10.50, "brake": 19.00,
		"gears": 1, "drive_type": "4", "engine_type": "P", "steer_lock": 25.0,
		"wheelbase": 0.97, "max_lat_g": 13.42, "grip": 10.78, "drift_grip": 1.61, "roll_factor": 0.068,
		"traction_bias": 0.50, "susp_force": 2.50, "susp_damp": 0.10, "damage_mult": 0.08,
		"max_hp": 1000.0, "value": 300, "size": Vector3(0.80, 0.20, 1.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[14, 75]],
	},
	"rc_raider": {
		"name": "RC Raider 遥控特技模型直升机", "domain": "air", "visual_class": "light_heli", "mesh_base": "rcraider",
		"mass": 100.0, "max_speed_kmh": 75.0, "max_speed": 28.00, "accel": 10.50, "brake": 19.00,
		"gears": 1, "drive_type": "4", "engine_type": "P", "steer_lock": 25.0,
		"wheelbase": 0.85, "max_lat_g": 13.42, "grip": 10.78, "drift_grip": 1.61, "roll_factor": 0.107,
		"traction_bias": 0.50, "susp_force": 1.60, "susp_damp": 0.10, "damage_mult": 0.10,
		"max_hp": 1000.0, "value": 500, "size": Vector3(0.80, 1.00, 1.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[14, 75]],
	},
	"rc_goblin": {
		"name": "RC Goblin 遥控工程模型直升机", "domain": "air", "visual_class": "light_heli", "mesh_base": "rcgoblin",
		"mass": 100.0, "max_speed_kmh": 75.0, "max_speed": 28.00, "accel": 10.50, "brake": 19.00,
		"gears": 1, "drive_type": "4", "engine_type": "P", "steer_lock": 25.0,
		"wheelbase": 0.85, "max_lat_g": 13.42, "grip": 10.78, "drift_grip": 1.61, "roll_factor": 0.107,
		"traction_bias": 0.50, "susp_force": 1.60, "susp_damp": 0.10, "damage_mult": 0.05,
		"max_hp": 1000.0, "value": 800, "size": Vector3(0.80, 1.00, 1.50),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[14, 75]],
	},
	"chopper": {
		"name": "VCPD Chopper 警用巡逻直升机", "domain": "air", "visual_class": "police_heli", "mesh_base": "chopper",
		"mass": 25500.0, "max_speed_kmh": 200.0, "max_speed": 64.00, "accel": 14.00, "brake": 19.00,
		"gears": 1, "drive_type": "4", "engine_type": "P", "steer_lock": 30.0,
		"wheelbase": 3.94, "max_lat_g": 9.00, "grip": 6.37, "drift_grip": 1.94, "roll_factor": 0.034,
		"traction_bias": 0.50, "susp_force": 5.00, "susp_damp": 0.10, "damage_mult": 1.00,
		"max_hp": 1000.0, "value": 10000, "size": Vector3(2.30, 2.35, 6.80),
		"has_siren": true, "is_bike": false, "underglow": false, "color_pairs": [[46, 1]],
	},
	"airtrain": {
		"name": "Airtrain 民航宽体客机", "domain": "air", "visual_class": "airliner", "mesh_base": "airtrain",
		"mass": 25500.0, "max_speed_kmh": 220.0, "max_speed": 72.00, "accel": 12.00, "brake": 19.00,
		"gears": 1, "drive_type": "4", "engine_type": "D", "steer_lock": 24.0,
		"wheelbase": 9.80, "max_lat_g": 7.08, "grip": 5.68, "drift_grip": 1.50, "roll_factor": 0.045,
		"traction_bias": 0.46, "susp_force": 1.20, "susp_damp": 0.05, "damage_mult": 1.00,
		"max_hp": 2500.0, "value": 10000, "size": Vector3(18.00, 6.20, 24.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 1]],
	},
	"deaddodo": {
		"name": "DeadDodo 单发轻型广告飞机", "domain": "air", "visual_class": "seaplane", "mesh_base": "deaddodo",
		"mass": 25500.0, "max_speed_kmh": 190.0, "max_speed": 58.00, "accel": 13.00, "brake": 19.00,
		"gears": 1, "drive_type": "4", "engine_type": "P", "steer_lock": 24.0,
		"wheelbase": 3.83, "max_lat_g": 10.13, "grip": 8.13, "drift_grip": 4.80, "roll_factor": 0.057,
		"traction_bias": 0.50, "susp_force": 3.00, "susp_damp": 0.75, "damage_mult": 1.00,
		"max_hp": 1000.0, "value": 10000, "size": Vector3(7.40, 2.30, 6.80),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[1, 3]],
	},
	"reefer": {
		"name": "Reefer 远洋渔船", "domain": "water", "visual_class": "boat", "mesh_base": "reefer",
		"mass": 5000.0, "max_speed_kmh": 58.0, "max_speed": 16.11, "accel": 3.40, "brake": 12.00,
		"gears": 5, "drive_type": "R", "engine_type": "P", "steer_lock": 25.0,
		"wheelbase": 4.06, "max_lat_g": 12.00, "grip": 10.80, "drift_grip": 4.80, "roll_factor": 0.171,
		"traction_bias": 0.45, "susp_force": 1.00, "susp_damp": 3.00, "damage_mult": 0.38,
		"max_hp": 1000.0, "value": 25000, "size": Vector3(3.50, 4.00, 7.00),
		"has_siren": false, "is_bike": false, "underglow": false, "color_pairs": [[57, 8], [8, 17], [43, 21], [54, 38], [67, 8], [37, 78], [65, 79], [25, 78]],
	},
}

const DISTRICT_TRAFFIC_POOLS: Dictionary = {
	"Ocean Beach": ["oceanic", "stinger", "cheetah", "banshee", "admiral", "taxi", "cabbie", "faggio", "pcj_600", "stallion", "bf_injection", "comet", "perennial", "regina"],
	"Washington Beach": ["admiral", "sentinel", "washington", "greenwood", "stinger", "taxi", "cabbie", "blista_compact", "pcj_600", "faggio", "moonbeam", "regina"],
	"Vice Point": ["cheetah", "banshee", "comet", "sentinel", "admiral", "blista_compact", "taxi", "pcj_600", "stallion", "moonbeam", "perennial"],
	"Starfish Island": ["infernus", "cheetah", "comet", "sentinel_xs", "admiral", "stinger", "banshee", "phoenix"],
	"Leaf Links": ["caddy", "caddy", "sentinel", "admiral", "comet", "stinger"],
	"Prawn Island": ["gang_burrito", "sabre", "phoenix", "sentinel", "pony", "burrito", "pcj_600", "rumpo", "moonbeam"],
	"Downtown": ["sentinel", "washington", "greenwood", "banshee", "freeway", "angel", "taxi", "bus", "virgo", "sabre", "benson", "boxville"],
	"Little Haiti": ["voodoo", "voodoo", "greenwood", "pony", "bobcat", "manana", "idaho", "burrito", "kaufman_cab", "sanchez", "perennial", "walton", "rumpo"],
	"Little Havana": ["cuban_hermes", "cuban_hermes", "hermes", "greenwood", "sabre", "kaufman_cab", "kaufman_cab", "esperanto", "perennial", "regina", "rumpo"],
	"Viceport": ["linerunner", "trashmaster", "greenwood", "pony", "bobcat", "rancher", "securicar", "burrito", "glendale", "flatbed", "packer", "yankee", "mule", "benson", "boxville"],
	"Escobar International": ["taxi", "cabbie", "bus", "landstalker", "admiral", "rancher", "baggage", "perennial", "rumpo"],
	"Fort Baxter Air Base": ["patriot", "barracks_ol", "mesa_grande", "flatbed"],
}

static func resolve_id(vtype: String) -> String:
	var k: String = vtype.to_lower()
	if VEHICLES.has(k):
		return k
	if LEGACY_ALIASES.has(k):
		return String(LEGACY_ALIASES[k])
	return "admiral"

static func get_spec(vtype: String) -> Dictionary:
	return VEHICLES[resolve_id(vtype)]

const HANDLING_DATA_PATH: String = "res://scripts/data/vc_handling_full.json"
const TRAFFIC_ZONES_PATH: String = "res://scripts/data/vc_traffic_zones.json"

const FLAG_1G_BOOST: int = 0x0000001
const FLAG_2G_BOOST: int = 0x0000002
const FLAG_REV_BONNET: int = 0x0000004
const FLAG_HANGING_BOOT: int = 0x0000008
const FLAG_NO_DOORS: int = 0x0000010
const FLAG_IS_VAN: int = 0x0000020
const FLAG_IS_BUS: int = 0x0000040
const FLAG_IS_LOW: int = 0x0000080
const FLAG_DBL_EXHAUST: int = 0x0000100
const FLAG_TAILGATE_BOOT: int = 0x0000200
const FLAG_NOSWING_BOOT: int = 0x0000400
const FLAG_NONPLAYER_STABILISER: int = 0x0000800
const FLAG_NEUTRALHANDLING: int = 0x0001000
const FLAG_HAS_NO_ROOF: int = 0x0002000
const FLAG_IS_BIG: int = 0x0004000
const FLAG_HALOGEN_LIGHTS: int = 0x0008000
const FLAG_IS_BIKE: int = 0x0010000
const FLAG_IS_HELI: int = 0x0020000
const FLAG_IS_PLANE: int = 0x0040000
const FLAG_IS_BOAT: int = 0x0080000
const FLAG_NO_EXHAUST: int = 0x0100000
const FLAG_REARWHEEL_1ST: int = 0x0200000
const FLAG_HANDBRAKE_TYRE: int = 0x0400000
const FLAG_SIT_IN_BOAT: int = 0x0800000
const FLAG_FAT_REARW: int = 0x1000000
const FLAG_NARROW_FRONTW: int = 0x2000000
const FLAG_GOOD_INSAND: int = 0x4000000

const TRAFFIC_CLASS_ORDER: Array[String] = [
	"normal", "poorfamily", "richfamily", "executive", "worker",
	"big", "taxi", "moped", "motorbike", "leisureboat", "workerboat",
]

const GANG_VEHICLE_BY_SLOT: Array[String] = [
	"cuban_hermes",
	"voodoo",
	"gang_burrito",
	"admiral",
	"securicar",
	"angel",
	"caddy",
]

static var _handling_loaded: bool = false
static var _handling_std: Dictionary = {}
static var _handling_bike: Dictionary = {}
static var _handling_boat: Dictionary = {}
static var _handling_flying: Dictionary = {}
static var _handling_cat_map: Dictionary = {}

static var _traffic_loaded: bool = false
static var _traffic_ide_cars: Dictionary = {}
static var _traffic_class_pools: Dictionary = {}
static var _traffic_zone_classes: Dictionary = {}
static var _traffic_zone_gangs: Dictionary = {}
static var _traffic_boxes: Array = []


static func _ensure_handling_loaded() -> void:
	if _handling_loaded:
		return
	_handling_loaded = true
	var raw: String = ""
	if FileAccess.file_exists(HANDLING_DATA_PATH):
		raw = FileAccess.get_file_as_string(HANDLING_DATA_PATH)
	else:
		var abs_p: String = ProjectSettings.globalize_path(HANDLING_DATA_PATH)
		if FileAccess.file_exists(abs_p):
			raw = FileAccess.get_file_as_string(abs_p)
	if raw == "":
		return
	var parsed: Variant = JSON.parse_string(raw)
	if parsed is Dictionary:
		var d: Dictionary = parsed as Dictionary
		_handling_std = d.get("standard", {}) as Dictionary
		_handling_bike = d.get("bike", {}) as Dictionary
		_handling_boat = d.get("boat", {}) as Dictionary
		_handling_flying = d.get("flying", {}) as Dictionary
		_handling_cat_map = d.get("catalog_map", {}) as Dictionary


static func _ensure_traffic_loaded() -> void:
	if _traffic_loaded:
		return
	_traffic_loaded = true
	var raw: String = ""
	if FileAccess.file_exists(TRAFFIC_ZONES_PATH):
		raw = FileAccess.get_file_as_string(TRAFFIC_ZONES_PATH)
	else:
		var abs_p: String = ProjectSettings.globalize_path(TRAFFIC_ZONES_PATH)
		if FileAccess.file_exists(abs_p):
			raw = FileAccess.get_file_as_string(abs_p)
	if raw == "":
		return
	var parsed: Variant = JSON.parse_string(raw)
	if parsed is Dictionary:
		var d: Dictionary = parsed as Dictionary
		_traffic_ide_cars = d.get("ide_cars", {}) as Dictionary
		_traffic_class_pools = d.get("class_pools", {}) as Dictionary
		_traffic_zone_classes = d.get("zone_classes", {}) as Dictionary
		_traffic_zone_gangs = d.get("zone_gangs", {}) as Dictionary
		_traffic_boxes = d.get("boxes", []) as Array


static func get_handling_key(vtype: String) -> String:
	_ensure_handling_loaded()
	var vid: String = resolve_id(vtype)
	return String(_handling_cat_map.get(vid, vid.to_upper()))


static func get_full_handling(vtype: String) -> Dictionary:
	_ensure_handling_loaded()
	var hkey: String = get_handling_key(vtype)
	return _handling_std.get(hkey, {}) as Dictionary


static func get_handling_flags(vtype: String) -> int:
	var h: Dictionary = get_full_handling(vtype)
	return int(h.get("flags", 0))


static func has_handling_flag(vtype: String, flag_mask: int) -> bool:
	return (get_handling_flags(vtype) & flag_mask) != 0


static func is_open_top(vtype: String) -> bool:
	var spec: Dictionary = get_spec(vtype)
	if bool(spec.get("is_bike", false)):
		return true
	var fl: int = get_handling_flags(vtype)
	return (fl & (FLAG_HAS_NO_ROOF | FLAG_NO_DOORS)) != 0


static func get_bike_handling(vtype: String) -> Dictionary:
	_ensure_handling_loaded()
	var hkey: String = get_handling_key(vtype)
	return _handling_bike.get(hkey, {}) as Dictionary


static func get_boat_handling(vtype: String) -> Dictionary:
	_ensure_handling_loaded()
	var hkey: String = get_handling_key(vtype)
	return _handling_boat.get(hkey, {}) as Dictionary


static func get_flying_handling(vtype: String) -> Dictionary:
	_ensure_handling_loaded()
	var hkey: String = get_handling_key(vtype)
	return _handling_flying.get(hkey, {}) as Dictionary


static func has_offroad_ability(vtype: String) -> bool:
	return has_handling_flag(vtype, FLAG_GOOD_INSAND)


static func get_ide_car_info(vtype: String) -> Dictionary:
	_ensure_traffic_loaded()
	var vid: String = resolve_id(vtype)
	return _traffic_ide_cars.get(vid, {}) as Dictionary


static func resolve_info_zone_at(pos: Vector3) -> String:
	_ensure_traffic_loaded()
	var best_zone: String = ""
	var best_area: float = 1e20
	for b_var: Variant in _traffic_boxes:
		var b: Dictionary = b_var as Dictionary
		if pos.x >= float(b["min_x"]) and pos.x <= float(b["max_x"]) and pos.z >= float(b["min_z"]) and pos.z <= float(b["max_z"]):
			var area: float = (float(b["max_x"]) - float(b["min_x"])) * (float(b["max_z"]) - float(b["min_z"]))
			if area < best_area:
				best_area = area
				best_zone = String(b["zone"])
	return best_zone


static func _pick_from_class_by_frq(cls_name: String, is_raining: bool, rng_roll: int) -> String:
	var pool: Array = _traffic_class_pools.get(cls_name, []) as Array
	if pool.is_empty():
		return ""
	var total_w: int = 0
	var filtered: Array = []
	for item_v: Variant in pool:
		var item: Array = item_v as Array
		if item.size() < 2:
			continue
		var cid: String = resolve_id(String(item[0]))
		if not VEHICLES.has(cid):
			continue
		var frq: int = maxi(0, int(item[1]))
		if frq <= 0:
			continue
		var comp_hex: int = int(item[2]) if item.size() > 2 else 0
		var rule_nibble: int = (comp_hex >> 12) & 0xF
		if rule_nibble == 2 and not is_raining:
			frq = maxi(1, frq / 2)
		if is_raining and is_open_top(cid) and cls_name not in ["leisureboat", "workerboat"]:
			frq = maxi(1, frq / 3)
		total_w += frq
		filtered.append([cid, total_w])
	if total_w <= 0 or filtered.is_empty():
		return ""
	var target: int = absi(rng_roll) % total_w
	for pair_v: Variant in filtered:
		var pair: Array = pair_v as Array
		if target < int(pair[1]):
			return String(pair[0])
	return String((filtered[filtered.size() - 1] as Array)[0])


static func pick_traffic_vehicle_at(pos: Vector3, hour: float, is_marine: bool = false, is_raining: bool = false, seed_val: int = -1) -> String:
	_ensure_traffic_loaded()
	var r0: int = absi(seed_val) if seed_val >= 0 else randi()
	var r1: int = absi(r0 * 1103515245 + 12345) if seed_val >= 0 else randi()
	var is_day: bool = (hour >= 6.0 and hour < 20.0)
	var tk: String = "day" if is_day else "night"
	var zname: String = resolve_info_zone_at(pos)
	if is_marine:
		var w_leisure: int = 500
		var w_worker: int = 500
		if zname != "" and _traffic_zone_classes.has(zname):
			var zc_mv: Variant = (_traffic_zone_classes[zname] as Dictionary).get(tk, {})
			if zc_mv is Dictionary:
				var zc_md: Dictionary = zc_mv as Dictionary
				var wl: int = int(zc_md.get("leisureboat", 0))
				var ww: int = int(zc_md.get("workerboat", 0))
				if (wl + ww) > 0:
					w_leisure = wl
					w_worker = ww
		var cls_m: String = "leisureboat" if (r0 % maxi(1, w_leisure + w_worker)) < w_leisure else "workerboat"
		var picked_b: String = _pick_from_class_by_frq(cls_m, is_raining, r1)
		if picked_b != "":
			return picked_b
		return "reefer" if cls_m == "workerboat" else "squalo"

	if zname != "" and _traffic_zone_gangs.has(zname):
		var zg: Dictionary = (_traffic_zone_gangs[zname] as Dictionary).get(tk, {}) as Dictionary
		var gp_v: Variant = zg.get("gang_permille", {})
		var cop_pm: int = maxi(0, int(zg.get("cop_permille", 0)))
		var g_roll: int = r0 % 1000
		var g_acc: int = 0
		if gp_v is Dictionary:
			var gp_d: Dictionary = gp_v as Dictionary
			for gk_v: Variant in gp_d.keys():
				var g_vid: String = resolve_id(String(gk_v))
				var g_w: int = maxi(0, int(gp_d[gk_v]))
				g_acc += g_w
				if g_roll < g_acc and VEHICLES.has(g_vid):
					if g_vid == "admiral" and (GameState.vercetti_estate_owned or GameState.completed_missions.has("rub_out")):
						g_vid = "sentinel"
					return g_vid
		if cop_pm > 0 and g_roll < (g_acc + cop_pm):
			return "vcpd_cruiser"

	if zname != "" and _traffic_zone_classes.has(zname):
		var zc_lv: Variant = (_traffic_zone_classes[zname] as Dictionary).get(tk, {})
		if zc_lv is Dictionary:
			var zc_ld: Dictionary = zc_lv as Dictionary
			var land_sum: int = 0
			for ci: int in range(9):
				var cname: String = TRAFFIC_CLASS_ORDER[ci]
				var cw: int = maxi(0, int(zc_ld.get(cname, 0)))
				if is_raining and ci in [7, 8]:
					cw = cw / 3
				land_sum += cw
			if land_sum > 0:
				var c_roll: int = r0 % land_sum
				var c_acc: int = 0
				for ci2: int in range(9):
					var cname2: String = TRAFFIC_CLASS_ORDER[ci2]
					var cw2: int = maxi(0, int(zc_ld.get(cname2, 0)))
					if is_raining and ci2 in [7, 8]:
						cw2 = cw2 / 3
					c_acc += cw2
					if c_roll < c_acc:
						var picked_c: String = _pick_from_class_by_frq(cname2, is_raining, r1)
						if picked_c != "":
							return picked_c
						break

	var fb_cls: Array[String] = ["normal", "poorfamily", "richfamily", "worker", "taxi"]
	var fb_pick: String = _pick_from_class_by_frq(fb_cls[r0 % fb_cls.size()], is_raining, r1)
	if fb_pick != "":
		return fb_pick
	return "greenwood"


static func pick_authentic_color(vtype: String, seed_val: int = -1) -> Color:
	var spec: Dictionary = get_spec(vtype)
	var pairs: Array = spec.get("color_pairs", [[1, 1]])
	if pairs.is_empty():
		return Color(0.95, 0.95, 0.96)
	var idx: int = (absi(seed_val) if seed_val >= 0 else randi()) % pairs.size()
	var pair: Array = pairs[idx]
	var cidx: int = clampi(int(pair[0]), 0, COLOR_PALETTE.size() - 1)
	return COLOR_PALETTE[cidx]


static func pick_secondary_color(vtype: String, seed_val: int = -1) -> Color:
	var spec: Dictionary = get_spec(vtype)
	var pairs: Array = spec.get("color_pairs", [[1, 1]])
	if pairs.is_empty():
		return Color(0.90, 0.90, 0.92)
	var idx: int = (absi(seed_val) if seed_val >= 0 else randi()) % pairs.size()
	var pair: Array = pairs[idx]
	var cidx: int = clampi(int(pair[1]), 0, COLOR_PALETTE.size() - 1)
	return COLOR_PALETTE[cidx]


static func pick_spawn_colors(vtype: String, seed_val: int = -1) -> Array:
	var spec: Dictionary = get_spec(vtype)
	var pairs: Array = spec.get("color_pairs", [[1, 1]])
	if pairs.is_empty():
		return [Color(0.95, 0.95, 0.96), Color(0.90, 0.90, 0.92)]
	var idx: int = (absi(seed_val) if seed_val >= 0 else randi()) % pairs.size()
	var pair: Array = pairs[idx]
	var c1: int = clampi(int(pair[0]), 0, COLOR_PALETTE.size() - 1)
	var c2: int = clampi(int(pair[1]) if pair.size() > 1 else c1, 0, COLOR_PALETTE.size() - 1)
	return [COLOR_PALETTE[c1], COLOR_PALETTE[c2]]


static func pick_district_vehicle(district_name: String) -> String:
	var key: String = "Ocean Beach"
	for k: String in DISTRICT_TRAFFIC_POOLS.keys():
		if district_name.find(k) >= 0:
			key = k
			break
	var pool: Array = DISTRICT_TRAFFIC_POOLS.get(key, ["admiral"])
	var pick: String = String(pool[randi() % pool.size()])
	return pick if VEHICLES.has(pick) else "admiral"

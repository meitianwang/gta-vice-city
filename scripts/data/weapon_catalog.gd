extends RefCounted
class_name WeaponCatalog
## 10 槽位 33 款武器数据库与近战连招动作参数表

const SLOT_NAMES: Array[String] = [
	"徒手 / 指虎",
	"近战冷兵器",
	"投掷爆破物",
	"手枪",
	"霰弹枪",
	"冲锋枪 (可车载扫射)",
	"突击步枪",
	"重型火力",
	"狙击步枪",
	"特殊装备",
]

const WEAPONS: Array[Dictionary] = [
	# --- 槽位 0：徒手 / 指虎 ---
	{
		"id": "fists", "name": "徒手格斗 (Unarmed)", "short": "拳头",
		"slot": 0, "category": "melee", "fire_type": "MELEE",
		"damage": 8.0, "range": 2.4, "fire_rate": 0.30, "pellets": 1, "spread": 0.0,
		"clip_size": 0, "reserve_max": 0, "reload_time": 0.1,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.0, "recoil_yaw": 0.0, "price": 0, "shop": "none",
		"sfx": "melee", "model": "none", "projectile": ""
	},
	{
		"id": "brass_knuckle", "name": "黄铜指虎 (Brass Knuckles)", "short": "指虎",
		"slot": 0, "category": "melee", "fire_type": "MELEE",
		"damage": 16.0, "range": 2.0, "fire_rate": 0.28, "pellets": 1, "spread": 0.0,
		"clip_size": 0, "reserve_max": 0, "reload_time": 0.1,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.0, "recoil_yaw": 0.0, "price": 50, "shop": "hardware",
		"sfx": "melee", "model": "brass_knuckle", "projectile": ""
	},
	# --- 槽位 1：近战冷兵器 ---
	{
		"id": "screwdriver", "name": "重型螺丝刀 (Screwdriver)", "short": "螺丝刀",
		"slot": 1, "category": "melee", "fire_type": "MELEE",
		"damage": 45.0, "range": 1.8, "fire_rate": 0.25, "pellets": 1, "spread": 0.0,
		"clip_size": 0, "reserve_max": 0, "reload_time": 0.1,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.0, "recoil_yaw": 0.0, "price": 10, "shop": "hardware",
		"sfx": "knife", "model": "screwdriver", "projectile": ""
	},
	{
		"id": "golf_club", "name": "高尔夫球杆 (Golf Club)", "short": "球杆",
		"slot": 1, "category": "melee", "fire_type": "MELEE",
		"damage": 21.0, "range": 1.5, "fire_rate": 0.34, "pellets": 1, "spread": 0.0,
		"clip_size": 0, "reserve_max": 0, "reload_time": 0.1,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.0, "recoil_yaw": 0.0, "price": 120, "shop": "hardware",
		"sfx": "golf_club", "model": "golf_club", "projectile": ""
	},
	{
		"id": "nightstick", "name": "VCPD 警棍 (Nightstick)", "short": "警棍",
		"slot": 1, "category": "melee", "fire_type": "MELEE",
		"damage": 21.0, "range": 1.5, "fire_rate": 0.30, "pellets": 1, "spread": 0.0,
		"clip_size": 0, "reserve_max": 0, "reload_time": 0.1,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.0, "recoil_yaw": 0.0, "price": 80, "shop": "hardware",
		"sfx": "bat_swing", "model": "nightstick", "projectile": ""
	},
	{
		"id": "knife", "name": "战术短刀 (Knife)", "short": "短刀",
		"slot": 1, "category": "melee", "fire_type": "MELEE",
		"damage": 21.0, "range": 1.8, "fire_rate": 0.25, "pellets": 1, "spread": 0.0,
		"clip_size": 0, "reserve_max": 0, "reload_time": 0.1,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.0, "recoil_yaw": 0.0, "price": 90, "shop": "hardware",
		"sfx": "knife", "model": "knife", "projectile": ""
	},
	{
		"id": "baseball_bat", "name": "木质棒球棍 (Baseball Bat)", "short": "棒球棍",
		"slot": 1, "category": "melee", "fire_type": "MELEE",
		"damage": 21.0, "range": 2.0, "fire_rate": 0.34, "pellets": 1, "spread": 0.0,
		"clip_size": 0, "reserve_max": 0, "reload_time": 0.1,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.0, "recoil_yaw": 0.0, "price": 80, "shop": "hardware",
		"sfx": "bat_swing", "model": "baseball_bat", "projectile": ""
	},
	{
		"id": "hammer", "name": "铁匠羊角锤 (Hammer)", "short": "铁锤",
		"slot": 1, "category": "melee", "fire_type": "MELEE",
		"damage": 21.0, "range": 1.5, "fire_rate": 0.28, "pellets": 1, "spread": 0.0,
		"clip_size": 0, "reserve_max": 0, "reload_time": 0.1,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.0, "recoil_yaw": 0.0, "price": 20, "shop": "hardware",
		"sfx": "hammer", "model": "hammer", "projectile": ""
	},
	{
		"id": "cleaver", "name": "厨师砍骨刀 (Meat Cleaver)", "short": "砍骨刀",
		"slot": 1, "category": "melee", "fire_type": "MELEE",
		"damage": 24.0, "range": 1.9, "fire_rate": 0.28, "pellets": 1, "spread": 0.0,
		"clip_size": 0, "reserve_max": 0, "reload_time": 0.1,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.0, "recoil_yaw": 0.0, "price": 50, "shop": "hardware",
		"sfx": "knife", "model": "cleaver", "projectile": ""
	},
	{
		"id": "machete", "name": "丛林开山刀 (Machete)", "short": "开山刀",
		"slot": 1, "category": "melee", "fire_type": "MELEE",
		"damage": 24.0, "range": 2.0, "fire_rate": 0.30, "pellets": 1, "spread": 0.0,
		"clip_size": 0, "reserve_max": 0, "reload_time": 0.1,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.0, "recoil_yaw": 0.0, "price": 100, "shop": "hardware",
		"sfx": "katana", "model": "machete", "projectile": ""
	},
	{
		"id": "katana", "name": "东洋武士刀 (Katana)", "short": "武士刀",
		"slot": 1, "category": "melee", "fire_type": "MELEE",
		"damage": 30.0, "range": 2.1, "fire_rate": 0.34, "pellets": 1, "spread": 0.0,
		"clip_size": 0, "reserve_max": 0, "reload_time": 0.1,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.0, "recoil_yaw": 0.0, "price": 300, "shop": "hardware",
		"sfx": "katana", "model": "katana", "projectile": ""
	},
	{
		"id": "chainsaw", "name": "工业油锯 (Chainsaw)", "short": "电锯",
		"slot": 1, "category": "melee", "fire_type": "MELEE",
		"damage": 35.0, "range": 1.7, "fire_rate": 0.24, "pellets": 1, "spread": 0.0,
		"clip_size": 0, "reserve_max": 0, "reload_time": 0.1,
		"auto": true, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.004, "recoil_yaw": 0.004, "price": 500, "shop": "hardware",
		"sfx": "chainsaw", "model": "chainsaw", "projectile": ""
	},
	# --- 槽位 2：投掷爆破物 ---
	{
		"id": "grenade", "name": "M67 破片手雷 (Grenade)", "short": "手雷",
		"slot": 2, "category": "thrown", "fire_type": "PROJECTILE",
		"move_aim": true, "move_fire": false, "aim_move": true,
		"damage": 165.0, "range": 30.0, "fire_rate": 0.72, "pellets": 1, "spread": 0.01,
		"clip_size": 1, "reserve_max": 9999, "reload_time": 0.001,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.012, "recoil_yaw": 0.0, "price": 300, "shop": "ammu",
		"sfx": "grenade_throw", "model": "grenade", "projectile": "grenade"
	},
	{
		"id": "teargas", "name": "催泪瓦斯弹 (Tear Gas)", "short": "催泪弹",
		"slot": 2, "category": "thrown", "fire_type": "PROJECTILE",
		"move_aim": true, "move_fire": false, "aim_move": true,
		"damage": 18.0, "range": 30.0, "fire_rate": 0.72, "pellets": 1, "spread": 0.01,
		"clip_size": 1, "reserve_max": 9999, "reload_time": 0.001,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.010, "recoil_yaw": 0.0, "price": 250, "shop": "ammu",
		"sfx": "teargas_throw", "model": "teargas", "projectile": "teargas"
	},
	{
		"id": "molotov", "name": "莫洛托夫燃烧瓶 (Molotov)", "short": "燃烧瓶",
		"slot": 2, "category": "thrown", "fire_type": "PROJECTILE",
		"move_aim": true, "move_fire": false, "aim_move": true,
		"damage": 95.0, "range": 25.0, "fire_rate": 0.75, "pellets": 1, "spread": 0.012,
		"clip_size": 1, "reserve_max": 9999, "reload_time": 0.001,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.012, "recoil_yaw": 0.0, "price": 280, "shop": "ammu",
		"sfx": "molotov_throw", "model": "molotov", "projectile": "molotov"
	},
	{
		"id": "remote_grenade", "name": "遥控破片手雷 (Remote Grenade)", "short": "遥控手雷",
		"slot": 2, "category": "thrown", "fire_type": "PROJECTILE",
		"move_aim": true, "move_fire": false, "aim_move": true,
		"damage": 175.0, "range": 30.0, "fire_rate": 0.72, "pellets": 1, "spread": 0.01,
		"clip_size": 1, "reserve_max": 9999, "reload_time": 0.001,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.012, "recoil_yaw": 0.0, "price": 1000, "shop": "phil",
		"sfx": "remote_grenade_throw", "model": "grenade", "projectile": "remote_grenade"
	},
	# --- 槽位 3：手枪 ---
	{
		"id": "pistol", "name": "Colt .45 半自动手枪 (Pistol)", "short": "Colt.45",
		"slot": 3, "category": "sidearm", "fire_type": "INSTANT_HIT",
		"aim_mode": "third_person", "sight_kind": "ring_sm", "move_aim": false, "move_fire": true, "aim_move": true,
		"damage": 25.0, "range": 30.0, "fire_rate": 0.233, "pellets": 1, "spread": 0.012,
		"clip_size": 17, "reserve_max": 9999, "reload_time": 0.45,
		"auto": false, "drive_by": false, "crouch_fire": true,
		"recoil_pitch": 0.016, "recoil_yaw": 0.005, "price": 100, "shop": "ammu",
		"sfx": "pistol", "model": "pistol", "projectile": ""
	},
	{
		"id": "python", "name": ".357 蟒蛇左轮手枪 (Python)", "short": ".357左轮",
		"slot": 3, "category": "sidearm", "fire_type": "INSTANT_HIT",
		"aim_mode": "third_person", "sight_kind": "ring_sm", "move_aim": false, "move_fire": false, "aim_move": false,
		"damage": 135.0, "range": 30.0, "fire_rate": 0.700, "pellets": 1, "spread": 0.006,
		"clip_size": 6, "reserve_max": 9999, "reload_time": 1.00,
		"auto": false, "drive_by": false, "crouch_fire": true,
		"recoil_pitch": 0.036, "recoil_yaw": 0.010, "price": 2000, "shop": "ammu",
		"sfx": "python", "model": "python", "projectile": ""
	},
	# --- 槽位 4：霰弹枪 ---
	{
		"id": "chromegun", "name": "镀铬泵动霰弹枪 (Chrome Shotgun)", "short": "泵动喷子",
		"slot": 4, "category": "long_gun", "fire_type": "INSTANT_HIT",
		"aim_mode": "third_person", "sight_kind": "ring_sm", "move_aim": false, "move_fire": false, "aim_move": false,
		"damage": 10.0, "range": 40.0, "fire_rate": 0.733, "pellets": 8, "spread": 0.056,
		"clip_size": 1, "reserve_max": 9999, "reload_time": 0.45,
		"auto": false, "drive_by": false, "crouch_fire": true,
		"recoil_pitch": 0.042, "recoil_yaw": 0.012, "price": 500, "shop": "ammu",
		"sfx": "shotgun", "model": "chromegun", "projectile": ""
	},
	{
		"id": "shotgun", "name": "SPAS-12 战斗霰弹枪 (S.P.A.S. 12)", "short": "SPAS-12",
		"slot": 4, "category": "long_gun", "fire_type": "INSTANT_HIT",
		"aim_mode": "third_person", "sight_kind": "ring_sm", "move_aim": false, "move_fire": false, "aim_move": false,
		"damage": 14.3, "range": 30.0, "fire_rate": 0.200, "pellets": 7, "spread": 0.060,
		"clip_size": 7, "reserve_max": 9999, "reload_time": 0.75,
		"auto": true, "drive_by": false, "crouch_fire": true,
		"recoil_pitch": 0.040, "recoil_yaw": 0.014, "price": 4000, "shop": "ammu",
		"sfx": "spas12", "model": "shotgun", "projectile": ""
	},
	{
		"id": "stubby", "name": "短管双发霰弹枪 (Stubby Shotgun)", "short": "短管喷子",
		"slot": 4, "category": "long_gun", "fire_type": "INSTANT_HIT",
		"aim_mode": "third_person", "sight_kind": "ring_sm", "move_aim": false, "move_fire": false, "aim_move": false,
		"damage": 15.0, "range": 15.0, "fire_rate": 1.200, "pellets": 8, "spread": 0.095,
		"clip_size": 1, "reserve_max": 9999, "reload_time": 0.75,
		"auto": false, "drive_by": false, "crouch_fire": true,
		"recoil_pitch": 0.052, "recoil_yaw": 0.018, "price": 600, "shop": "ammu",
		"sfx": "shotgun", "model": "stubby", "projectile": ""
	},
	# --- 槽位 5：冲锋枪（支持车载侧窗射击） ---
	{
		"id": "tec9", "name": "TEC-9 街头冲锋枪 (Tec-9)", "short": "TEC-9",
		"slot": 5, "category": "sidearm", "fire_type": "INSTANT_HIT",
		"aim_mode": "third_person", "sight_kind": "ring_sm", "move_aim": false, "move_fire": true, "aim_move": true,
		"damage": 20.0, "range": 30.0, "fire_rate": 0.200, "pellets": 1, "spread": 0.032,
		"clip_size": 50, "reserve_max": 9999, "reload_time": 0.50,
		"auto": true, "drive_by": true, "crouch_fire": true,
		"recoil_pitch": 0.010, "recoil_yaw": 0.010, "price": 300, "shop": "ammu",
		"sfx": "tec9", "model": "tec9", "projectile": ""
	},
	{
		"id": "uzi", "name": "Uz-I 紧凑冲锋枪 (Uz-I)", "short": "Uz-I",
		"slot": 5, "category": "sidearm", "fire_type": "INSTANT_HIT",
		"aim_mode": "third_person", "sight_kind": "ring_sm", "move_aim": false, "move_fire": false, "aim_move": false,
		"damage": 20.0, "range": 45.0, "fire_rate": 0.067, "pellets": 1, "spread": 0.025,
		"clip_size": 30, "reserve_max": 9999, "reload_time": 0.50,
		"auto": true, "drive_by": true, "crouch_fire": true,
		"recoil_pitch": 0.010, "recoil_yaw": 0.008, "price": 400, "shop": "ammu",
		"sfx": "uzi", "model": "uzi", "projectile": ""
	},
	{
		"id": "smg", "name": "Ingram Mac-10 消音冲锋枪 (Mac-10)", "short": "Mac-10",
		"slot": 5, "category": "sidearm", "fire_type": "INSTANT_HIT",
		"aim_mode": "third_person", "sight_kind": "ring_sm", "move_aim": false, "move_fire": true, "aim_move": true,
		"damage": 15.0, "range": 30.0, "fire_rate": 0.233, "pellets": 1, "spread": 0.024,
		"clip_size": 30, "reserve_max": 9999, "reload_time": 0.50,
		"auto": true, "drive_by": true, "crouch_fire": true,
		"recoil_pitch": 0.009, "recoil_yaw": 0.008, "price": 300, "shop": "ammu",
		"sfx": "uzi", "model": "smg", "projectile": ""
	},
	{
		"id": "mp5", "name": "MP5 战术冲锋枪 (MP5)", "short": "MP5",
		"slot": 5, "category": "sidearm", "fire_type": "INSTANT_HIT",
		"aim_mode": "third_person", "sight_kind": "ring_sm", "move_aim": false, "move_fire": false, "aim_move": false,
		"damage": 35.0, "range": 45.0, "fire_rate": 0.100, "pellets": 1, "spread": 0.017,
		"clip_size": 30, "reserve_max": 9999, "reload_time": 0.50,
		"auto": true, "drive_by": true, "crouch_fire": true,
		"recoil_pitch": 0.010, "recoil_yaw": 0.006, "price": 3000, "shop": "ammu",
		"sfx": "mp5", "model": "mp5", "projectile": ""
	},
	# --- 槽位 6：突击步枪 ---
	{
		"id": "ruger", "name": "Kruger 突击步枪 (Kruger)", "short": "Kruger",
		"slot": 6, "category": "long_gun", "fire_type": "INSTANT_HIT",
		"aim_mode": "first_person_rifle", "sight_kind": "ring_lg", "move_aim": false, "move_fire": false, "aim_move": false,
		"damage": 35.0, "range": 90.0, "fire_rate": 0.167, "pellets": 1, "spread": 0.014,
		"clip_size": 30, "reserve_max": 9999, "reload_time": 1.00,
		"auto": true, "drive_by": false, "crouch_fire": true,
		"recoil_pitch": 0.014, "recoil_yaw": 0.006, "price": 1000, "shop": "ammu",
		"sfx": "ruger", "model": "ruger", "projectile": ""
	},
	{
		"id": "carbine", "name": "M4 军用突击步枪 (M4)", "short": "M4 步枪",
		"slot": 6, "category": "long_gun", "fire_type": "INSTANT_HIT",
		"aim_mode": "first_person_rifle", "sight_kind": "ring_lg", "move_aim": false, "move_fire": false, "aim_move": false,
		"damage": 40.0, "range": 90.0, "fire_rate": 0.100, "pellets": 1, "spread": 0.011,
		"clip_size": 30, "reserve_max": 9999, "reload_time": 1.00,
		"auto": true, "drive_by": false, "crouch_fire": true,
		"recoil_pitch": 0.013, "recoil_yaw": 0.005, "price": 5000, "shop": "ammu",
		"sfx": "m4", "model": "carbine", "projectile": ""
	},
	# --- 槽位 7：重型火力 ---
	{
		"id": "rpg", "name": "RPG-7 火箭筒 (Rocket Launcher)", "short": "RPG-7",
		"slot": 7, "category": "heavy", "fire_type": "PROJECTILE",
		"aim_mode": "first_person_rocket", "sight_kind": "rocket", "move_aim": false, "move_fire": false, "aim_move": false,
		"damage": 320.0, "range": 55.0, "fire_rate": 1.20, "pellets": 1, "spread": 0.004,
		"clip_size": 1, "reserve_max": 9999, "reload_time": 1.20,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.052, "recoil_yaw": 0.008, "price": 8000, "shop": "ammu",
		"sfx": "rocket", "model": "rpg", "projectile": "rocket"
	},
	{
		"id": "flamethrower", "name": "军用火焰喷射器 (Flamethrower)", "short": "喷火器",
		"slot": 7, "category": "heavy", "fire_type": "AREA_EFFECT",
		"aim_mode": "third_person", "sight_kind": "ring_sm", "move_aim": false, "move_fire": false, "aim_move": false,
		"damage": 25.0, "range": 5.1, "fire_rate": 0.033, "pellets": 1, "spread": 0.08,
		"clip_size": 500, "reserve_max": 9999, "reload_time": 0.10,
		"auto": true, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.004, "recoil_yaw": 0.004, "price": 7500, "shop": "ammu",
		"sfx": "flame", "model": "flamethrower", "projectile": "flame"
	},
	{
		"id": "m60", "name": "M60 通用重机枪 (M60)", "short": "M60重机枪",
		"slot": 7, "category": "heavy", "fire_type": "INSTANT_HIT",
		"aim_mode": "first_person_rifle", "sight_kind": "ring_lg", "move_aim": false, "move_fire": false, "aim_move": false,
		"damage": 130.0, "range": 75.0, "fire_rate": 0.133, "pellets": 1, "spread": 0.022,
		"clip_size": 100, "reserve_max": 9999, "reload_time": 0.50,
		"auto": true, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.017, "recoil_yaw": 0.010, "price": 8000, "shop": "ammu",
		"sfx": "m60", "model": "m60", "projectile": ""
	},
	{
		"id": "minigun", "name": "M134 六管加特林机枪 (Minigun)", "short": "加特林",
		"slot": 7, "category": "heavy", "fire_type": "INSTANT_HIT",
		"aim_mode": "third_person", "sight_kind": "ring_sm", "move_aim": false, "move_fire": false, "aim_move": false,
		"damage": 140.0, "range": 75.0, "fire_rate": 0.033, "pellets": 1, "spread": 0.024,
		"clip_size": 500, "reserve_max": 9999, "reload_time": 0.35,
		"auto": true, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.007, "recoil_yaw": 0.008, "price": 10000, "shop": "ammu",
		"sfx": "minigun", "model": "minigun", "projectile": ""
	},
	# --- 槽位 8：狙击步枪 ---
	{
		"id": "sniper", "name": ".308 栓动狙击步枪 (Sniper Rifle)", "short": "栓动狙击",
		"slot": 8, "category": "sniper", "fire_type": "SNIPER",
		"aim_mode": "first_person_sniper", "sight_kind": "sniper", "move_aim": false, "move_fire": false, "aim_move": false,
		"damage": 125.0, "range": 100.0, "fire_rate": 0.500, "pellets": 1, "spread": 0.001,
		"clip_size": 1, "reserve_max": 9999, "reload_time": 1.401,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.038, "recoil_yaw": 0.004, "price": 1500, "shop": "ammu",
		"sfx": "sniper", "model": "sniper", "projectile": ""
	},
	{
		"id": "laserscope", "name": ".308 PSG-1 激光狙击镜 (PSG-1)", "short": "PSG-1",
		"slot": 8, "category": "sniper", "fire_type": "SNIPER",
		"aim_mode": "first_person_sniper", "sight_kind": "laserscope", "move_aim": false, "move_fire": false, "aim_move": false,
		"damage": 125.0, "range": 100.0, "fire_rate": 0.200, "pellets": 1, "spread": 0.0005,
		"clip_size": 7, "reserve_max": 9999, "reload_time": 1.401,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.026, "recoil_yaw": 0.003, "price": 6000, "shop": "ammu",
		"sfx": "sniper", "model": "laserscope", "projectile": ""
	},
	# --- 槽位 9：特殊装备 ---
	{
		"id": "camera", "name": "胶片照相机 (Camera)", "short": "照相机",
		"slot": 9, "category": "special", "fire_type": "CAMERA",
		"aim_mode": "first_person_camera", "sight_kind": "camera", "move_aim": false, "move_fire": false, "aim_move": false,
		"damage": 0.0, "range": 100.0, "fire_rate": 0.50, "pellets": 1, "spread": 0.0,
		"clip_size": 36, "reserve_max": 36, "reload_time": 1.401,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.0, "recoil_yaw": 0.0, "price": 0, "shop": "none",
		"sfx": "ui_click", "model": "camera", "projectile": ""
	},
	{
		"id": "detonator", "name": "遥控引爆器 (Detonator)", "short": "引爆器",
		"slot": 9, "category": "special", "fire_type": "DETONATOR",
		"aim_mode": "none", "sight_kind": "none", "move_aim": true, "move_fire": false, "aim_move": true,
		"damage": 0.0, "range": 25.0, "fire_rate": 0.45, "pellets": 1, "spread": 0.0,
		"clip_size": 0, "reserve_max": 0, "reload_time": 0.001,
		"auto": false, "drive_by": false, "crouch_fire": false,
		"recoil_pitch": 0.0, "recoil_yaw": 0.0, "price": 0, "shop": "none",
		"sfx": "detonator_trigger", "model": "detonator", "projectile": ""
	},
]

const DECAP_WEAPONS: Array[String] = [
	"python", "chromegun", "shotgun", "stubby",
	"ruger", "carbine", "sniper", "laserscope",
	"m60", "minigun", "katana", "chainsaw", "machete", "cleaver",
]


static func can_decapitate_head(wid: String) -> bool:
	return wid in DECAP_WEAPONS


## 徒手格斗 15 招正面/四向反击/倒地追击参数表与近战武器距离系数
const MELEE_WEAPON_RANGE_FACTOR: float = 0.80

const FISTFITE_MOVES: Dictionary = {
	"Null": {"name": "Null", "start_frame": 0, "end_frame": 0, "combo_frame": 0, "start_sec": 0.0, "end_sec": 0.0, "radius": 0.0, "reach_mult": 1.0, "hit_level": "N", "anim_raw": "null", "anim_clip": "", "damage": 0, "dmg_mult": 1.0, "flags": 0, "knockdown": false},
	"StdPunch": {"name": "StdPunch", "start_frame": 5, "end_frame": 8, "combo_frame": 0, "start_sec": 0.1667, "end_sec": 0.2667, "radius": 0.4, "reach_mult": 1.0, "hit_level": "M", "anim_raw": "punchR", "anim_clip": "punch_r", "damage": 1, "dmg_mult": 1.0, "flags": 1, "knockdown": false},
	"Idle": {"name": "Idle", "start_frame": 0, "end_frame": 0, "combo_frame": 0, "start_sec": 0.0, "end_sec": 0.0, "radius": 0.0, "reach_mult": 1.0, "hit_level": "N", "anim_raw": "FIGHTIDLE", "anim_clip": "fight_idle", "damage": 0, "dmg_mult": 1.0, "flags": 0, "knockdown": false},
	"Shuffle_f": {"name": "Shuffle_f", "start_frame": 0, "end_frame": 0, "combo_frame": 0, "start_sec": 0.0, "end_sec": 0.0, "radius": 0.0, "reach_mult": 1.0, "hit_level": "N", "anim_raw": "FIGHTsh_F", "anim_clip": "fight_sh_f", "damage": 0, "dmg_mult": 1.0, "flags": 0, "knockdown": false},
	"Knee": {"name": "Knee", "start_frame": 9, "end_frame": 12, "combo_frame": 0, "start_sec": 0.3, "end_sec": 0.4, "radius": 0.34, "reach_mult": 1.2, "hit_level": "L", "anim_raw": "FIGHTknee", "anim_clip": "fight_knee", "damage": 2, "dmg_mult": 2.0, "flags": 0, "knockdown": false},
	"PunchHook": {"name": "PunchHook", "start_frame": 7, "end_frame": 10, "combo_frame": 0, "start_sec": 0.2333, "end_sec": 0.3333, "radius": 0.32, "reach_mult": 1.15, "hit_level": "H", "anim_raw": "FIGHTLhook", "anim_clip": "fight_lhook", "damage": 2, "dmg_mult": 2.0, "flags": 1, "knockdown": false},
	"Jab": {"name": "Jab", "start_frame": 6, "end_frame": 10, "combo_frame": 0, "start_sec": 0.2, "end_sec": 0.3333, "radius": 0.32, "reach_mult": 1.2, "hit_level": "H", "anim_raw": "FIGHTjab", "anim_clip": "fight_jab", "damage": 2, "dmg_mult": 2.0, "flags": 1, "knockdown": false},
	"Punch": {"name": "Punch", "start_frame": 8, "end_frame": 11, "combo_frame": 0, "start_sec": 0.2667, "end_sec": 0.3667, "radius": 0.34, "reach_mult": 1.4, "hit_level": "H", "anim_raw": "FIGHTpunch", "anim_clip": "fight_punch", "damage": 1, "dmg_mult": 1.0, "flags": 0, "knockdown": false},
	"LongKick": {"name": "LongKick", "start_frame": 9, "end_frame": 13, "combo_frame": 0, "start_sec": 0.3, "end_sec": 0.4333, "radius": 0.33, "reach_mult": 1.5, "hit_level": "M", "anim_raw": "FIGHTlngkck", "anim_clip": "fight_lngkck", "damage": 3, "dmg_mult": 3.0, "flags": 0, "knockdown": true},
	"RoundHouse": {"name": "RoundHouse", "start_frame": 9, "end_frame": 13, "combo_frame": 0, "start_sec": 0.3, "end_sec": 0.4333, "radius": 0.35, "reach_mult": 1.2, "hit_level": "M", "anim_raw": "FIGHTrndhse", "anim_clip": "fight_rndhse", "damage": 3, "dmg_mult": 3.0, "flags": 1, "knockdown": true},
	"FwdLeft": {"name": "FwdLeft", "start_frame": 13, "end_frame": 18, "combo_frame": 0, "start_sec": 0.4333, "end_sec": 0.6, "radius": 0.32, "reach_mult": 1.2, "hit_level": "H", "anim_raw": "FIGHTkick", "anim_clip": "fight_kick", "damage": 2, "dmg_mult": 2.0, "flags": 0, "knockdown": false},
	"FwdRight": {"name": "FwdRight", "start_frame": 6, "end_frame": 13, "combo_frame": 0, "start_sec": 0.2, "end_sec": 0.4333, "radius": 0.36, "reach_mult": 1.35, "hit_level": "M", "anim_raw": "FIGHThead", "anim_clip": "fight_head", "damage": 3, "dmg_mult": 3.0, "flags": 0, "knockdown": true},
	"BackKick": {"name": "BackKick", "start_frame": 19, "end_frame": 24, "combo_frame": 0, "start_sec": 0.6333, "end_sec": 0.8, "radius": 0.36, "reach_mult": 1.13, "hit_level": "L", "anim_raw": "FIGHTbkickL", "anim_clip": "fight_bkick_l", "damage": 2, "dmg_mult": 2.0, "flags": 0, "knockdown": true},
	"BackFlip": {"name": "BackFlip", "start_frame": 19, "end_frame": 24, "combo_frame": 0, "start_sec": 0.6333, "end_sec": 0.8, "radius": 0.34, "reach_mult": 1.13, "hit_level": "L", "anim_raw": "FIGHTbkickL", "anim_clip": "fight_bkick_l", "damage": 2, "dmg_mult": 2.0, "flags": 0, "knockdown": true},
	"BackLeft": {"name": "BackLeft", "start_frame": 13, "end_frame": 18, "combo_frame": 0, "start_sec": 0.4333, "end_sec": 0.6, "radius": 0.36, "reach_mult": 1.9, "hit_level": "H", "anim_raw": "FIGHTelbowL", "anim_clip": "fight_elbow_l", "damage": 2, "dmg_mult": 2.0, "flags": 0, "knockdown": false},
	"BackRight": {"name": "BackRight", "start_frame": 12, "end_frame": 16, "combo_frame": 0, "start_sec": 0.4, "end_sec": 0.5333, "radius": 0.35, "reach_mult": 1.6, "hit_level": "M", "anim_raw": "FIGHTbkickR", "anim_clip": "fight_bkick_r", "damage": 2, "dmg_mult": 2.0, "flags": 0, "knockdown": false},
	"RightSweep": {"name": "RightSweep", "start_frame": 8, "end_frame": 12, "combo_frame": 0, "start_sec": 0.2667, "end_sec": 0.4, "radius": 0.3, "reach_mult": 1.3, "hit_level": "H", "anim_raw": "FIGHTelbowR", "anim_clip": "fight_elbow_r", "damage": 2, "dmg_mult": 2.0, "flags": 0, "knockdown": false},
	"GroundKick": {"name": "GroundKick", "start_frame": 11, "end_frame": 15, "combo_frame": 0, "start_sec": 0.3667, "end_sec": 0.5, "radius": 0.5, "reach_mult": 0.4, "hit_level": "G", "anim_raw": "KICK_floor", "anim_clip": "kick_floor", "damage": 3, "dmg_mult": 3.0, "flags": 0, "knockdown": true},
	"HitFront": {"name": "HitFront", "start_frame": 4, "end_frame": 0, "combo_frame": 0, "start_sec": 0.1333, "end_sec": 0.0, "radius": 0.0, "reach_mult": 1.0, "hit_level": "N", "anim_raw": "HIT_front", "anim_clip": "hit_front", "damage": 0, "dmg_mult": 1.0, "flags": 0, "knockdown": false},
	"HitBack": {"name": "HitBack", "start_frame": 4, "end_frame": 0, "combo_frame": 0, "start_sec": 0.1333, "end_sec": 0.0, "radius": 0.0, "reach_mult": 1.0, "hit_level": "N", "anim_raw": "HIT_back", "anim_clip": "hit_back", "damage": 0, "dmg_mult": 1.0, "flags": 0, "knockdown": false},
	"HitRight": {"name": "HitRight", "start_frame": 4, "end_frame": 0, "combo_frame": 0, "start_sec": 0.1333, "end_sec": 0.0, "radius": 0.0, "reach_mult": 1.0, "hit_level": "N", "anim_raw": "HIT_R", "anim_clip": "hit_r", "damage": 0, "dmg_mult": 1.0, "flags": 0, "knockdown": false},
	"HitLeft": {"name": "HitLeft", "start_frame": 4, "end_frame": 0, "combo_frame": 0, "start_sec": 0.1333, "end_sec": 0.0, "radius": 0.0, "reach_mult": 1.0, "hit_level": "N", "anim_raw": "HIT_L", "anim_clip": "hit_l", "damage": 0, "dmg_mult": 1.0, "flags": 0, "knockdown": false},
	"HitBody": {"name": "HitBody", "start_frame": 4, "end_frame": 0, "combo_frame": 0, "start_sec": 0.1333, "end_sec": 0.0, "radius": 0.0, "reach_mult": 1.0, "hit_level": "N", "anim_raw": "HIT_bodyblow", "anim_clip": "hit_bodyblow", "damage": 0, "dmg_mult": 1.0, "flags": 0, "knockdown": false},
	"HitChest": {"name": "HitChest", "start_frame": 4, "end_frame": 0, "combo_frame": 0, "start_sec": 0.1333, "end_sec": 0.0, "radius": 0.0, "reach_mult": 1.0, "hit_level": "N", "anim_raw": "HIT_chest", "anim_clip": "hit_chest", "damage": 0, "dmg_mult": 1.0, "flags": 0, "knockdown": false},
	"HitHead": {"name": "HitHead", "start_frame": 4, "end_frame": 0, "combo_frame": 0, "start_sec": 0.1333, "end_sec": 0.0, "radius": 0.0, "reach_mult": 1.0, "hit_level": "N", "anim_raw": "HIT_head", "anim_clip": "hit_head", "damage": 0, "dmg_mult": 1.0, "flags": 0, "knockdown": false},
	"HitBigStep": {"name": "HitBigStep", "start_frame": 4, "end_frame": 0, "combo_frame": 0, "start_sec": 0.1333, "end_sec": 0.0, "radius": 0.0, "reach_mult": 1.0, "hit_level": "N", "anim_raw": "HIT_walk", "anim_clip": "hit_walk", "damage": 0, "dmg_mult": 1.0, "flags": 0, "knockdown": false},
	"HitOnFloor": {"name": "HitOnFloor", "start_frame": 0, "end_frame": 0, "combo_frame": 0, "start_sec": 0.0, "end_sec": 0.0, "radius": 0.0, "reach_mult": 1.0, "hit_level": "N", "anim_raw": "FLOOR_hit", "anim_clip": "floor_hit", "damage": 0, "dmg_mult": 1.0, "flags": 0, "knockdown": false},
	"HitBehind": {"name": "HitBehind", "start_frame": 4, "end_frame": 0, "combo_frame": 0, "start_sec": 0.1333, "end_sec": 0.0, "radius": 0.0, "reach_mult": 1.0, "hit_level": "N", "anim_raw": "HIT_behind", "anim_clip": "hit_behind", "damage": 0, "dmg_mult": 1.0, "flags": 0, "knockdown": false},
	"Attack1": {"name": "Attack1", "start_frame": 0, "end_frame": 0, "combo_frame": 0, "start_sec": 0.0, "end_sec": 0.0, "radius": 0.0, "reach_mult": 0.8, "hit_level": "H", "anim_raw": "default", "anim_clip": "", "damage": 0, "dmg_mult": 1.0, "flags": 0, "knockdown": false},
	"Attack2": {"name": "Attack2", "start_frame": 0, "end_frame": 0, "combo_frame": 0, "start_sec": 0.0, "end_sec": 0.0, "radius": 0.0, "reach_mult": 0.8, "hit_level": "H", "anim_raw": "default", "anim_clip": "", "damage": 0, "dmg_mult": 1.0, "flags": 0, "knockdown": false},
	"Attack3": {"name": "Attack3", "start_frame": 0, "end_frame": 0, "combo_frame": 0, "start_sec": 0.0, "end_sec": 0.0, "radius": 0.0, "reach_mult": 0.8, "hit_level": "M", "anim_raw": "default", "anim_clip": "", "damage": 0, "dmg_mult": 1.0, "flags": 0, "knockdown": false},
	"Idle2Norm": {"name": "Idle2Norm", "start_frame": 0, "end_frame": 0, "combo_frame": 0, "start_sec": 0.0, "end_sec": 0.0, "radius": 0.0, "reach_mult": 1.0, "hit_level": "N", "anim_raw": "FIGHT2IDLE", "anim_clip": "fight_2_idle", "damage": 0, "dmg_mult": 1.0, "flags": 0, "knockdown": false},
}

const FRONTAL_FIST_CHAIN: Array[String] = ["Jab", "Punch", "PunchHook", "LongKick", "RoundHouse"]
const DIRECTIONAL_FIST_MOVES: Array[String] = ["FwdLeft", "FwdRight", "BackKick", "BackFlip", "BackLeft", "BackRight", "RightSweep"]

const MELEE_COMBO_CHAIN: Array[Dictionary] = [
	{"name": "Jab", "start_frame": 6, "end_frame": 10, "combo_frame": 0, "start_sec": 0.2, "end_sec": 0.3333, "radius": 0.32, "reach_mult": 1.2, "hit_level": "H", "anim_raw": "FIGHTjab", "anim_clip": "fight_jab", "damage": 2, "dmg_mult": 2.0, "flags": 1, "knockdown": false},
	{"name": "PunchHook", "start_frame": 7, "end_frame": 10, "combo_frame": 0, "start_sec": 0.2333, "end_sec": 0.3333, "radius": 0.32, "reach_mult": 1.15, "hit_level": "H", "anim_raw": "FIGHTLhook", "anim_clip": "fight_lhook", "damage": 2, "dmg_mult": 2.0, "flags": 1, "knockdown": false},
	{"name": "RoundHouse", "start_frame": 9, "end_frame": 13, "combo_frame": 0, "start_sec": 0.3, "end_sec": 0.4333, "radius": 0.35, "reach_mult": 1.2, "hit_level": "M", "anim_raw": "FIGHTrndhse", "anim_clip": "fight_rndhse", "damage": 3, "dmg_mult": 3.0, "flags": 1, "knockdown": true},
]

const MELEE_GROUND_KICK: Dictionary = {"name": "GroundKick", "start_frame": 11, "end_frame": 15, "combo_frame": 0, "start_sec": 0.3667, "end_sec": 0.5, "radius": 0.5, "reach_mult": 0.4, "hit_level": "G", "anim_raw": "KICK_floor", "anim_clip": "kick_floor", "damage": 3, "dmg_mult": 3.0, "flags": 0, "knockdown": true}
const MELEE_RUNNING_PUNCH: Dictionary = {"name": "StdPunch", "start_frame": 5, "end_frame": 8, "combo_frame": 0, "start_sec": 0.1667, "end_sec": 0.2667, "radius": 0.4, "reach_mult": 1.0, "hit_level": "M", "anim_raw": "punchR", "anim_clip": "punch_r", "damage": 1, "dmg_mult": 1.0, "flags": 1, "knockdown": false}


static func get_fistfite_move(move_name: String) -> Dictionary:
	return FISTFITE_MOVES.get(move_name, FISTFITE_MOVES["Jab"]) as Dictionary


static func select_fistfite_move(combo_step: int, local_input: Vector2, has_target: bool, local_target_dir: Vector2, target_dist: float, target_downed: bool, is_running: bool) -> Dictionary:
	if target_downed:
		return FISTFITE_MOVES["GroundKick"] as Dictionary
	if is_running:
		return FISTFITE_MOVES["StdPunch"] as Dictionary
	# local_input: x = 右(+) / 左(-), y = 前(+) / 后(-)
	if has_target and local_target_dir.length_squared() > 0.04:
		if local_target_dir.y < -0.42:
			if local_target_dir.x < -0.32:
				return FISTFITE_MOVES["BackLeft"] as Dictionary
			if local_target_dir.x > 0.32:
				return FISTFITE_MOVES["BackRight"] as Dictionary
			return FISTFITE_MOVES["BackKick" if (combo_step % 2 == 0) else "BackFlip"] as Dictionary
		if absf(local_target_dir.x) > 0.58 and local_target_dir.y < 0.55:
			if local_target_dir.x > 0.0:
				return FISTFITE_MOVES["RightSweep" if (combo_step % 2 == 1) else "FwdRight"] as Dictionary
			return FISTFITE_MOVES["FwdLeft"] as Dictionary
	if local_input.length_squared() > 0.22:
		if local_input.y < -0.45:
			if local_input.x < -0.32:
				return FISTFITE_MOVES["BackLeft"] as Dictionary
			if local_input.x > 0.32:
				return FISTFITE_MOVES["BackRight"] as Dictionary
			return FISTFITE_MOVES["BackKick" if (combo_step % 2 == 0) else "BackFlip"] as Dictionary
		if local_input.y > 0.25 and absf(local_input.x) > 0.42:
			return FISTFITE_MOVES["FwdRight" if local_input.x > 0.0 else "FwdLeft"] as Dictionary
		if absf(local_input.x) > 0.68:
			return FISTFITE_MOVES["RightSweep" if local_input.x > 0.0 else "FwdLeft"] as Dictionary
	if has_target and target_dist < 0.96 and (combo_step % 3 == 1):
		return FISTFITE_MOVES["Knee"] as Dictionary
	var chain_key: String = FRONTAL_FIST_CHAIN[posmod(combo_step, FRONTAL_FIST_CHAIN.size())]
	return FISTFITE_MOVES[chain_key] as Dictionary

const CHEAT_PACKS: Dictionary = {
	"THUGSTOOLS": ["brass_knuckle", "baseball_bat", "molotov", "pistol", "chromegun", "tec9", "ruger", "flamethrower", "sniper"],
	"PROFESSIONALTOOLS": ["katana", "remote_grenade", "python", "stubby", "smg", "carbine", "rpg", "laserscope"],
	"NUTTERTOOLS": ["chainsaw", "grenade", "python", "shotgun", "mp5", "carbine", "minigun", "laserscope"],
}

const CHEAT_PACK_AMMO: Dictionary = {
	"THUGSTOOLS": {
		"brass_knuckle": 1,
		"baseball_bat": 1,
		"molotov": 10,
		"pistol": 100,
		"chromegun": 50,
		"tec9": 150,
		"ruger": 120,
		"flamethrower": 200,
		"sniper": 25,
	},
	"PROFESSIONALTOOLS": {
		"katana": 1,
		"remote_grenade": 10,
		"python": 40,
		"stubby": 25,
		"smg": 100,
		"carbine": 150,
		"rpg": 5,
		"laserscope": 21,
	},
	"NUTTERTOOLS": {
		"chainsaw": 1,
		"grenade": 10,
		"python": 40,
		"shotgun": 30,
		"mp5": 100,
		"carbine": 150,
		"minigun": 500,
		"laserscope": 21,
	},
}

const HIDDEN_PACKAGE_UNLOCKS: Array[Dictionary] = [
	{"count": 10,  "reward_id": "armor",        "label": "防弹护甲常驻补给（海景酒店 / 庄园 / 海曼顶层公寓）"},
	{"count": 20,  "reward_id": "chainsaw",     "label": "工业汽油电锯常驻补给 (Chainsaw)"},
	{"count": 30,  "reward_id": "python",       "label": ".357 蟒蛇左轮常驻补给 (Python)"},
	{"count": 40,  "reward_id": "flamethrower", "label": "军用火焰喷射器常驻补给 (Flamethrower)"},
	{"count": 50,  "reward_id": "laserscope",   "label": "PSG-1 激光狙击步枪常驻补给"},
	{"count": 60,  "reward_id": "minigun",      "label": "M134 六管加特林常驻补给 (Minigun)"},
	{"count": 70,  "reward_id": "rpg",          "label": "RPG-7 火箭筒常驻补给"},
	{"count": 80,  "reward_id": "sea_sparrow",  "label": "水上麻雀直升机（维尔切蒂庄园后院解锁）"},
	{"count": 90,  "reward_id": "rhino_tank",   "label": "犀牛重型坦克（巴克斯特空军基地解锁）"},
	{"count": 100, "reward_id": "hunter",       "label": "阿帕奇武装直升机 + $100,000 终极现金奖赏"},
]

static var _id_to_index: Dictionary = {}


static func _ensure_index() -> void:
	if not _id_to_index.is_empty():
		return
	for i: int in range(WEAPONS.size()):
		_id_to_index[String(WEAPONS[i]["id"])] = i
	# 兼容常用别名
	_id_to_index["m4"] = _id_to_index.get("carbine", 0)
	_id_to_index["colt45"] = _id_to_index.get("pistol", 0)
	_id_to_index["mac10"] = _id_to_index.get("smg", 0)
	_id_to_index["ingram"] = _id_to_index.get("smg", 0)
	_id_to_index["kruger"] = _id_to_index.get("ruger", 0)
	_id_to_index["spas12"] = _id_to_index.get("shotgun", 0)
	_id_to_index["stubby_shotgun"] = _id_to_index.get("stubby", 0)
	_id_to_index["chrome_shotgun"] = _id_to_index.get("chromegun", 0)
	_id_to_index["brass_knuckles"] = _id_to_index.get("brass_knuckle", 0)
	_id_to_index["meat_cleaver"] = _id_to_index.get("cleaver", 0)
	_id_to_index["tear_gas"] = _id_to_index.get("teargas", 0)
	_id_to_index["bomb"] = _id_to_index.get("remote_grenade", 0)
	_id_to_index["unarmed"] = 0


static func find_index(weapon_id: String) -> int:
	_ensure_index()
	return int(_id_to_index.get(weapon_id.to_lower(), 0))


static func index_of(weapon_id: String) -> int:
	return find_index(weapon_id)


static func get_by_id(weapon_id: String) -> Dictionary:
	var idx: int = find_index(weapon_id)
	return WEAPONS[idx]


static func get_by_index(idx: int) -> Dictionary:
	return WEAPONS[clampi(idx, 0, WEAPONS.size() - 1)]


static func get_slot_weapons(slot_idx: int) -> Array[int]:
	var out: Array[int] = []
	for i: int in range(WEAPONS.size()):
		if int(WEAPONS[i]["slot"]) == slot_idx:
			out.append(i)
	return out


static func is_shared_slot_caliber(slot_idx: int) -> bool:
	return slot_idx in [4, 5, 6]


static func get_drop_ammo_cap(weapon_id: String) -> int:
	var w: Dictionary = get_by_id(weapon_id)
	var canonical: String = String(w.get("id", "fists"))
	match canonical:
		"pistol":
			return 17
		"python":
			return 6
		"chromegun":
			return 8
		"shotgun":
			return 7
		"stubby":
			return 5
		"tec9":
			return 50
		"uzi", "smg", "mp5", "ruger", "carbine":
			return 30
		"sniper":
			return 10
		"laserscope":
			return 7
		"grenade", "teargas", "molotov", "rpg":
			return 2
		"flamethrower":
			return 75
		"m60":
			return 50
		"minigun":
			return 250
		"camera":
			return 18
		_:
			return 1


static func get_ped_initial_ammo(weapon_id: String) -> int:
	var w: Dictionary = get_by_id(weapon_id)
	if int(w.get("clip_size", 0)) <= 0 and String(w.get("category", "melee")) == "melee":
		return 1
	return maxi(6, get_drop_ammo_cap(weapon_id) * 3)


static func get_pickup_glow_color(weapon_id: String) -> Color:
	var w: Dictionary = get_by_id(weapon_id)
	var canonical: String = String(w.get("id", "fists"))
	if canonical == "brass_knuckle":
		return Color(128.0 / 255.0, 128.0 / 255.0, 128.0 / 255.0)
	var slot_idx: int = int(w.get("slot", 0))
	match slot_idx:
		1:
			return Color(97.0 / 255.0, 194.0 / 255.0, 247.0 / 255.0)
		2:
			return Color(27.0 / 255.0, 89.0 / 255.0, 130.0 / 255.0)
		3:
			return Color(149.0 / 255.0, 194.0 / 255.0, 24.0 / 255.0)
		4:
			return Color(45.0 / 255.0, 155.0 / 255.0, 90.0 / 255.0)
		5:
			return Color(255.0 / 255.0, 227.0 / 255.0, 79.0 / 255.0)
		6:
			return Color(254.0 / 255.0, 137.0 / 255.0, 0.0)
		7:
			return Color(164.0 / 255.0, 40.0 / 255.0, 178.0 / 255.0)
		8:
			return Color(249.0 / 255.0, 131.0 / 255.0, 215.0 / 255.0)
		_:
			return Color(180.0 / 255.0, 210.0 / 255.0, 235.0 / 255.0)

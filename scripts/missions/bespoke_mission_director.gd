extends Node3D
class_name BespokeMissionDirector
## 独立任务与竞技场玩法导演：移动纸板靶场、遥控工程厢车、街头AI竞速、体育馆三项赛事、轨道射击、仪表槽与专属剧情关卡

var mm: Node3D = null
var active_mid: String = ""
var sub_stage: int = 0
var stage_clock: float = 0.0
var score_pts: int = 0
var target_goal: int = 0
var custom_meter: float = 0.0
var aux_timer: float = 0.0
var lap_current: int = 1
var lap_total: int = 1

var _props: Array[Node3D] = []
var _ai_racers: Array[Dictionary] = []
var _range_lanes: Array[Dictionary] = []
var _cones: Array[Node3D] = []
var _rc_host_van: VehicleActor = null
var _rc_unit: VehicleActor = null
var _rc_carrying_bomb: bool = false
var _rc_bomb_mesh: MeshInstance3D = null
var _rc_drop_cd: float = 0.0
var _rail_carrier: VehicleActor = null
var _rail_waypoints: Array[Vector3] = []
var _rail_wp_idx: int = 0
var _rail_speed: float = 18.0
var _vip_npc: NpcActor = null
var _ally_npcs: Array[NpcActor] = []
var _rival_vehicles: Array[VehicleActor] = []
var _pending_targets: Array[Vector3] = []
var _storefront_targets: Array[CardboardTargetPart] = []
var _mall_window_nodes: Array[Node3D] = []
var _dodo_pairs: Array[Dictionary] = []
var _dodo_active_pair: int = -1
var _dodo_flyer_fx: CPUParticles3D = null
var _copland_lured_cops: Array[NpcActor] = []
var _collector_route: Array[Dictionary] = []
var _collector_idx: int = 0
var _chaos_prev_kills: int = 0
var _chaos_prev_veh_dmg: float = 0.0
var _prev_sub_stage: int = 1
var _gspot_reveal_timer: float = 0.0
var _stadium_pa_cd: float = 8.0
static var _street_races_cache: Array = []
static var _mall_windows_cache: Array = []

const BESPOKE_IDS: Array[String] = [
	"four_iron", "demolition_man", "no_escape", "the_shootist", "the_driver",
	"naval_engagement", "bombs_away", "psycho_killer", "messing_with_the_man",
	"check_out_at_the_check_in", "friendly_rivalry", "dildo_dodo", "two_bit_hit",
	"stunt_boat_challenge", "cannon_fodder", "trojan_voodoo", "juju_scramble",
	"dirty_lickin_s", "love_juice", "alloy_wheels_of_steel", "hog_tied",
	"gun_runner", "boomshine_saigon", "road_kill", "autocide", "loose_ends",
	"v_i_p", "cabmaggedon", "checkpoint_charlie", "recruitment_drive",
	"g_spotlight", "sunshine_race_1", "sunshine_race_2", "sunshine_race_3",
	"sunshine_race_4", "sunshine_race_5", "sunshine_street_race",
	"chopper_checkpoint_ocean", "chopper_checkpoint_vp", "chopper_checkpoint_lh",
	"chopper_checkpoint_dt", "top_fun_rc_challenge", "top_fun_rc_baron",
	"top_fun_rc_raider", "pcj_playground", "cone_crazy", "trial_by_dirt",
	"test_track", "rifle_range_challenge",
	"stadium_hotring", "stadium_bloodring", "stadium_dirtring",
	"phnom_penh_86", "supply_and_demand",
	"the_chase", "shakedown", "bar_brawl", "cop_land", "the_job",
	"cap_the_collector", "jury_fury", "riot", "treacherous_swine",
	"mall_shootout", "guardian_angels", "sir_yes_sir", "all_hands_on_deck",
	"death_row", "rub_out", "spilling_the_beans", "hit_the_courier",
	"keep_your_friends_close",
]


class CardboardTargetPart extends StaticBody3D:
	var director: BespokeMissionDirector = null
	var lane_idx: int = 0
	var part_idx: int = 0
	var points_worth: int = 1
	var broken: bool = false
	var mesh_inst: Node3D = null
	var mall_node: Node3D = null
	var store_id: String = ""

	func apply_damage(_dmg: float, hit_pos: Vector3, _attacker: Node = null) -> void:
		if broken:
			return
		broken = true
		collision_layer = 0
		if mesh_inst != null:
			mesh_inst.visible = false
		if mall_node != null and is_instance_valid(mall_node):
			mall_node.visible = false
		if store_id != "":
			AudioManager.play_sfx_3d("glass_break", hit_pos, -2.5, randf_range(0.94, 1.16), 36.0)
			if director != null and is_instance_valid(director):
				director._spawn_glass_shatter_fx(hit_pos)
		else:
			AudioManager.play_sfx_3d("crash_light", hit_pos, -6.5, randf_range(1.15, 1.35), 28.0)
		if director != null and is_instance_valid(director):
			director._on_range_part_hit(lane_idx, part_idx, points_worth)


class ExplosiveBarrelProp extends StaticBody3D:
	var exploded: bool = false

	func apply_damage(_dmg: float, _hit_pos: Vector3, attacker: Node = null) -> void:
		if exploded:
			return
		exploded = true
		collision_layer = 0
		var world_r: Node = get_tree().current_scene if get_tree() != null else get_parent()
		WeaponSystem.spawn_explosion(world_r, global_position + Vector3(0.0, 0.45, 0.0), 6.5, 240.0, attacker)
		queue_free()


const DIRTRING_CHECKPOINT_COUNT: int = 32

const RACE_AND_CHOPPER_CONFIGS: Dictionary = {
	"sunshine_race_1": {
		"entry_fee": 100, "reward": 400,
		"veh_pos": Vector3(-996.0, 5.2, 832.0),
		"pts": [Vector3(-1210.0, 5.2, 920.0), Vector3(-1380.0, 5.4, 820.0), Vector3(-1185.0, 5.2, 680.0), Vector3(-996.0, 5.2, 832.0)],
		"line": "街头赛事发令员：第一站【极速航站楼】报名费 $100 已缴清，驾驶自备赛车驶上起跑格夺取 $400 头奖！",
	},
	"sunshine_race_2": {
		"entry_fee": 500, "reward": 2000,
		"veh_pos": Vector3(212.0, 4.5, 1180.0),
		"pts": [Vector3(265.0, 4.5, 760.0), Vector3(355.0, 4.5, 220.0), Vector3(445.0, 4.5, -340.0), Vector3(245.0, 4.5, 420.0), Vector3(212.0, 4.5, 1180.0)],
		"line": "街头赛事发令员：第二站【海洋大道狂飙】报名费 $500 已缴清，踩死油门横扫东海岸赢走 $2,000！",
	},
	"sunshine_race_3": {
		"entry_fee": 1000, "reward": 4000,
		"veh_pos": Vector3(-996.0, 5.2, 832.0),
		"pts": [Vector3(-1120.0, 5.1, 480.0), Vector3(-1085.0, 5.1, -120.0), Vector3(-885.0, 5.1, -240.0), Vector3(-885.0, 5.1, 360.0), Vector3(-996.0, 5.2, 832.0)],
		"line": "街头赛事发令员：第三站【西岛边界冲刺】报名费 $1,000 已缴清，征服连续急弯赢取 $4,000！",
	},
	"sunshine_race_4": {
		"entry_fee": 2000, "reward": 8000,
		"veh_pos": Vector3(-865.0, 5.0, -620.0),
		"pts": [Vector3(-865.0, 5.0, -1160.0), Vector3(-565.0, 5.0, -1120.0), Vector3(-590.0, 5.0, -640.0), Vector3(-865.0, 5.0, -620.0)],
		"line": "街头赛事发令员：第四站【金融城巡航】报名费 $2,000 已缴清，在摩天大楼长街冲线赢取 $8,000！",
	},
	"sunshine_race_5": {
		"entry_fee": 5000, "reward": 20000,
		"veh_pos": Vector3(465.0, 4.5, 45.0),
		"pts": [Vector3(485.0, 4.8, -680.0), Vector3(365.0, 4.8, -1080.0), Vector3(165.0, 4.6, -420.0), Vector3(185.0, 4.5, 520.0), Vector3(465.0, 4.5, 45.0)],
		"line": "街头赛事发令员：第五站【东岛环游赛】报名费 $5,000 已缴清，跑赢全程赢取 $20,000 巨额奖金！",
	},
	"sunshine_street_race": {
		"entry_fee": 10000, "reward": 40000,
		"veh_pos": Vector3(-996.0, 5.2, 832.0),
		"pts": [Vector3(-885.0, 5.2, 220.0), Vector3(-865.0, 5.2, -620.0), Vector3(-310.0, 5.2, -960.0), Vector3(385.0, 5.2, -620.0), Vector3(245.0, 4.8, 720.0), Vector3(-385.0, 8.2, 545.0), Vector3(-996.0, 5.2, 832.0)],
		"line": "地下赛事主办人：环岛耐力总决赛报名费 $10,000 已缴清，击败群雄拿走 $40,000 总冠军头奖！",
	},
	"chopper_checkpoint_ocean": {
		"timer": 240.0, "veh_pos": Vector3(28.446, 10.471, 1311.761),
		"pts": [
			Vector3(77.8, 11.9, 1224.7), Vector3(103.5, 12.2, 1127.9), Vector3(203.4, 15.5, 1135.5),
			Vector3(260.3, 7.1, 1217.5), Vector3(164.6, 15.9, 1245.7), Vector3(70.0, 13.1, 1278.6),
			Vector3(37.7, 13.5, 1373.5), Vector3(-61.6, 24.4, 1381.0), Vector3(-155.6, 11.5, 1349.1),
			Vector3(-185.5, 8.7, 1444.6), Vector3(-113.9, 23.4, 1513.1), Vector3(-27.1, 13.2, 1561.8),
			Vector3(53.0, 26.7, 1502.8), Vector3(128.6, 13.4, 1438.5), Vector3(178.8, 17.4, 1351.7),
			Vector3(140.4, 17.3, 1259.0), Vector3(49.5, 12.2, 1300.5),
		],
		"obj": "驾驶麻雀直升机限时穿过海洋海滩高空检查点",
	},
	"chopper_checkpoint_vp": {
		"timer": 240.0, "veh_pos": Vector3(375.845, 5.516, -332.919),
		"pts": [
			Vector3(418.9, 17.9, -424.2), Vector3(468.3, 11.8, -511.3), Vector3(388.0, 18.8, -570.6),
			Vector3(402.4, 13.5, -669.8), Vector3(414.7, 20.3, -769.0), Vector3(404.7, 30.1, -868.3),
			Vector3(431.2, 19.8, -964.5), Vector3(530.7, 13.6, -954.3), Vector3(560.1, 16.9, -858.4),
			Vector3(535.7, 28.4, -761.9), Vector3(436.7, 14.3, -759.5), Vector3(416.7, 8.1, -661.6),
			Vector3(365.7, 7.7, -575.4), Vector3(368.5, 15.7, -475.0), Vector3(325.9, 10.9, -384.4),
			Vector3(362.1, 16.9, -291.0), Vector3(299.0, 38.0, -366.2),
		],
		"obj": "驾驶麻雀直升机限时穿过罪恶角高空检查点",
	},
	"chopper_checkpoint_lh": {
		"timer": 270.0, "veh_pos": Vector3(-886.594, 7.977, -236.569),
		"pts": [
			Vector3(-884.3, 8.9, -236.4), Vector3(-877.3, 9.9, -136.6), Vector3(-962.6, 9.4, -84.4),
			Vector3(-1009.0, 14.9, 4.2), Vector3(-1024.4, 10.5, 103.2), Vector3(-1047.1, 6.7, 200.7),
			Vector3(-1089.4, 15.6, 291.0), Vector3(-1107.4, 10.5, 389.6), Vector3(-1071.7, 6.8, 483.0),
			Vector3(-1041.9, 18.6, 578.1), Vector3(-1097.6, 20.5, 661.4), Vector3(-1171.6, 17.4, 594.1),
			Vector3(-1151.2, 17.7, 495.9), Vector3(-1150.5, 8.4, 396.0), Vector3(-1120.8, 13.9, 300.6),
			Vector3(-1154.2, 22.9, 206.2), Vector3(-1174.7, 10.1, 109.1), Vector3(-1093.5, 13.4, 50.4),
			Vector3(-1040.0, 16.2, -34.2), Vector3(-1011.1, 8.8, -129.9), Vector3(-945.0, 11.2, -204.9),
			Vector3(-894.8, 21.5, -291.0),
		],
		"obj": "驾驶麻雀直升机限时穿过小海地空中检查点",
	},
	"chopper_checkpoint_dt": {
		"timer": 300.0, "veh_pos": Vector3(-569.145, 16.840, -851.092),
		"pts": [
			Vector3(-649.1, 52.3, -818.0), Vector3(-687.4, 13.2, -877.9), Vector3(-681.0, 8.8, -1029.7),
			Vector3(-685.8, 34.8, -1160.2), Vector3(-681.2, 23.1, -1228.0), Vector3(-715.1, 13.0, -1268.3),
			Vector3(-739.7, 21.2, -1298.5), Vector3(-772.6, 23.6, -1323.5), Vector3(-778.6, 22.0, -1364.6),
			Vector3(-737.9, 11.7, -1385.7), Vector3(-693.8, 12.1, -1391.2), Vector3(-621.2, 19.8, -1392.3),
			Vector3(-568.4, 11.0, -1334.9), Vector3(-500.5, 18.2, -1338.8), Vector3(-450.3, 13.1, -1330.7),
			Vector3(-437.3, 13.6, -1292.0), Vector3(-437.2, 14.7, -1241.4), Vector3(-434.3, 30.3, -1171.0),
			Vector3(-433.3, 53.1, -1130.9), Vector3(-471.9, 59.1, -1085.2), Vector3(-527.0, 74.0, -1030.0),
			Vector3(-526.2, 76.0, -894.1), Vector3(-479.9, 32.7, -829.3), Vector3(-496.4, 17.9, -746.3),
			Vector3(-534.4, 13.1, -739.8), Vector3(-574.5, 12.4, -742.6), Vector3(-654.6, 13.9, -751.5),
			Vector3(-673.6, 14.4, -819.6), Vector3(-658.5, 16.9, -917.8),
		],
		"obj": "驾驶麻雀直升机限时穿过市中心摩天楼检查点",
	},
}


static func handles_mission(mid: String) -> bool:
	return BESPOKE_IDS.has(mid)


func cleanup() -> void:
	var pl: PlayerController = GameState.player as PlayerController
	if GameState.rc_remote_active and pl != null and is_instance_valid(pl):
		pl.end_rc_remote_session()
	if GameState.rail_shooter_active and pl != null and is_instance_valid(pl):
		GameState.rail_shooter_active = false
		GameState.rail_carrier_node = null
		pl.collision_layer = 2
	if _gspot_reveal_timer > 0.0:
		_gspot_reveal_timer = 0.0
		GameState.cutscene_cam_active = false
	if _dodo_flyer_fx != null and is_instance_valid(_dodo_flyer_fx):
		_dodo_flyer_fx.queue_free()
	_dodo_flyer_fx = null
	_dodo_pairs.clear()
	_dodo_active_pair = -1
	_copland_lured_cops.clear()
	_set_garage_override("mission_copland", -1)
	_set_garage_override("mission_sir_yes_sir", -1)
	_set_garage_override("mission_havana_tank", -1)
	for mw_n: Node3D in _mall_window_nodes:
		if mw_n != null and is_instance_valid(mw_n):
			mw_n.visible = true
	_mall_window_nodes.clear()
	GameState.clear_mission_hud_extras()
	for p: Node3D in _props:
		if p != null and is_instance_valid(p):
			p.queue_free()
	_props.clear()
	_cones.clear()
	_range_lanes.clear()
	_ai_racers.clear()
	_ally_npcs.clear()
	_rival_vehicles.clear()
	_pending_targets.clear()
	_storefront_targets.clear()
	_collector_route.clear()
	_collector_idx = 0
	GameState.mission_blips.clear()
	_rail_waypoints.clear()
	_rc_host_van = null
	_rc_unit = null
	_rc_carrying_bomb = false
	_rc_bomb_mesh = null
	_rail_carrier = null
	_vip_npc = null
	active_mid = ""
	sub_stage = 0
	stage_clock = 0.0
	score_pts = 0
	target_goal = 0
	custom_meter = 0.0
	aux_timer = 0.0


func _ground(pos: Vector3, lift: float = 0.12) -> Vector3:
	if mm != null and mm.has_method("_ground_pos"):
		return mm.call("_ground_pos", pos, lift)
	return pos


func _reg_entity(n: Node) -> void:
	if n == null or mm == null:
		return
	var arr: Array = mm.get("_mission_entities")
	if not arr.has(n):
		arr.append(n)


func _set_obj(txt: String, pos: Vector3, col: Color = Color(0.98, 0.78, 0.24), show_beacon: bool = true) -> void:
	if mm != null and mm.has_method("_set_objective"):
		mm.call("_set_objective", txt, pos, col, show_beacon)


func _win(reward: int) -> void:
	cleanup()
	if mm != null and mm.has_method("_complete_mission"):
		mm.call("_complete_mission", reward)


func _fail(reason: String) -> void:
	cleanup()
	if mm != null and mm.has_method("_fail_mission"):
		mm.call("_fail_mission", reason)


func _spawn_veh(spawner: WorldSpawner, vtype: String, pos: Vector3, yaw: float, mode: String, col: Color, tag: String) -> VehicleActor:
	if spawner == null:
		return null
	var vt: String = vtype
	if VehicleCatalog.LEGACY_ALIASES.has(vt):
		vt = String(VehicleCatalog.LEGACY_ALIASES[vt])
	if not VehicleCatalog.VEHICLES.has(vt):
		push_error("BespokeMissionDirector._spawn_veh: unregistered vehicle_type '%s'" % vtype)
		return null
	var p_use: Vector3 = pos if (pos.y < 0.3 or pos.y > 14.0) else _ground(pos, 0.18)
	var v: VehicleActor = spawner.spawn_vehicle(vt, p_use, yaw, mode, col, tag)
	if v != null:
		_reg_entity(v)
	return v


func _adopt_or_spawn_veh(pl: PlayerController, spawner: WorldSpawner, vtype: String, pos: Vector3, yaw: float, col: Color, tag: String) -> VehicleActor:
	var vt: String = String(VehicleCatalog.LEGACY_ALIASES[vtype]) if VehicleCatalog.LEGACY_ALIASES.has(vtype) else vtype
	if pl != null and pl.current_vehicle != null and is_instance_valid(pl.current_vehicle) and pl.current_vehicle.vehicle_type == vt:
		pl.current_vehicle.mission_tag = tag
		return pl.current_vehicle
	return _spawn_veh(spawner, vt, pos, yaw, "PARKED", col, tag)


func _spawn_foe(spawner: WorldSpawner, pos: Vector3, preset: String, wep: String, hp_val: float = 135.0, tag: String = "bespoke_foe") -> NpcActor:
	if spawner == null:
		return null
	var p_use: Vector3 = pos if pos.y > 13.5 else _ground(pos, 0.10)
	var en: NpcActor = spawner.spawn_npc("gang", p_use, tag)
	if en != null:
		if en.visuals != null:
			en.visuals.setup_style(preset, randi() % 999)
		en.max_hp = hp_val
		en.hp = hp_val
		if wep != "" and en.visuals != null:
			en.visuals.set_loadout_visuals(wep, "", "")
			en._carried_weapons[wep] = WeaponCatalog.get_ped_initial_ammo(wep)
		en.ai_state = "combat"
		en._combat_enemy = GameState.player
		_reg_entity(en)
		var te: Array = mm.get("_target_enemies")
		te.append(en)
	return en


func _spawn_glow_marker(pos: Vector3, col: Color, rad: float = 1.25, height: float = 2.4) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = rad
	cyl.bottom_radius = rad
	cyl.height = height
	cyl.cap_top = false
	cyl.cap_bottom = false
	mi.mesh = cyl
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.material_override = VCAssetLoader.create_soft_corona_material(Color(col.r, col.g, col.b, 0.62), height * 0.5)
	add_child(mi)
	mi.global_position = pos + Vector3(0.0, height * 0.5, 0.0)
	_props.append(mi)
	return mi


func _spawn_ramp_prop(pos: Vector3, yaw: float, width: float = 4.2, length: float = 7.5, pitch_deg: float = 20.0, water_wood: bool = false, use_tall_water: bool = false) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(width, 0.36, length)
	cs.shape = bx
	sb.add_child(cs)
	var glb_path: String = ("res://assets/vc/props/waterjump2.glb" if use_tall_water else "res://assets/vc/props/waterjump1.glb") if water_wood else "res://assets/vc/props/landjump.glb"
	var vis: Node3D = VCAssetLoader.load_gltf_node(glb_path)
	if vis != null:
		vis.rotation.x = -deg_to_rad(pitch_deg)
		sb.add_child(vis)
	add_child(sb)
	sb.global_position = pos
	sb.rotation = Vector3(deg_to_rad(pitch_deg), yaw, 0.0)
	_props.append(sb)
	return sb


func _spawn_roof_stairs_prop(pos: Vector3, yaw: float) -> Node3D:
	var holder := Node3D.new()
	var vis: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/props/dt_gspot_stairs.glb")
	if vis != null:
		vis.position.y = 0.91
		holder.add_child(vis)
	add_child(holder)
	holder.global_position = pos
	holder.rotation.y = yaw
	_props.append(holder)
	return holder


func _set_garage_override(gid: String, force_open: int) -> void:
	var root_n: Node = get_tree().current_scene if get_tree() != null else null
	if root_n == null:
		return
	var wgd: Node = root_n.find_child("WorldGameplayDirector", true, false)
	if wgd != null and wgd.has_method("set_mission_garage_override"):
		wgd.call("set_mission_garage_override", gid, force_open)


static func _get_street_races() -> Array:
	if _street_races_cache.is_empty():
		var raw_s: String = FileAccess.get_file_as_string("res://scripts/data/vc_street_races.json")
		if raw_s != "":
			var parsed: Variant = JSON.parse_string(raw_s)
			if parsed is Array:
				_street_races_cache = parsed as Array
	return _street_races_cache


func _spawn_glass_shatter_fx(pos: Vector3) -> void:
	var p := CPUParticles3D.new()
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 0.96
	p.amount = 22
	p.lifetime = 0.75
	var qm := BoxMesh.new()
	qm.size = Vector3(0.11, 0.14, 0.02)
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.82, 0.95, 1.0, 0.74)
	mat.roughness = 0.06
	qm.material = mat
	p.mesh = qm
	p.direction = Vector3(0.0, 0.45, 0.0)
	p.spread = 150.0
	p.initial_velocity_min = 2.6
	p.initial_velocity_max = 6.8
	p.gravity = Vector3(0.0, -13.5, 0.0)
	add_child(p)
	p.global_position = pos
	_props.append(p)


func _build_range_lanes(round_idx: int = 1) -> void:
	for d: Dictionary in _range_lanes:
		var h: Node3D = d.get("holder", null) as Node3D
		if h != null and is_instance_valid(h):
			h.queue_free()
	_range_lanes.clear()
	if round_idx == 1:
		var part_glbs: Array[String] = [
			"res://assets/vc/props/tar_top.glb",
			"res://assets/vc/props/tar_upleft.glb",
			"res://assets/vc/props/tar_upright.glb",
			"res://assets/vc/props/tar_downleft.glb",
			"res://assets/vc/props/tar_downright.glb",
		]
		var part_col_centers: Array[Vector3] = [
			Vector3(0.005, 0.873, 0.010),
			Vector3(0.403, 0.284, 0.029),
			Vector3(-0.403, 0.284, 0.009),
			Vector3(0.411, -0.317, 0.025),
			Vector3(-0.397, -0.317, 0.025),
		]
		var part_sizes: Array[Vector3] = [
			Vector3(0.48, 0.66, 0.38),
			Vector3(0.82, 0.56, 0.38),
			Vector3(0.82, 0.56, 0.38),
			Vector3(0.82, 0.68, 0.38),
			Vector3(0.82, 0.68, 0.38),
		]
		var r1_specs: Array[Dictionary] = [
			{"pos": Vector3(-673.29, 4.18, -1236.5), "min_z": -1238.52, "max_z": -1227.00, "vel": 2.45, "pts": 1},
			{"pos": Vector3(-676.11, 4.18, -1228.5), "min_z": -1238.52, "max_z": -1227.00, "vel": -3.25, "pts": 2},
			{"pos": Vector3(-679.04, 4.18, -1237.2), "min_z": -1238.52, "max_z": -1227.00, "vel": 4.15, "pts": 3},
		]
		for li: int in range(r1_specs.size()):
			var sp_d: Dictionary = r1_specs[li]
			var p0: Vector3 = sp_d["pos"] as Vector3
			var holder := Node3D.new()
			add_child(holder)
			_props.append(holder)
			holder.global_position = p0
			holder.rotation.y = PI * 0.5
			var frame_vis: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/props/tar_frame.glb")
			if frame_vis != null:
				frame_vis.position = Vector3(0.0, 0.73, 0.0)
				holder.add_child(frame_vis)
			var target_parts: Array[CardboardTargetPart] = []
			for pi: int in range(part_glbs.size()):
				var cp := CardboardTargetPart.new()
				cp.director = self
				cp.lane_idx = li
				cp.part_idx = pi
				cp.points_worth = int(sp_d["pts"])
				cp.collision_layer = 16
				cp.collision_mask = 0
				cp.position = Vector3(0.0, 0.73, 0.0)
				var cs := CollisionShape3D.new()
				var bs := BoxShape3D.new()
				bs.size = part_sizes[pi]
				cs.shape = bs
				cs.position = part_col_centers[pi]
				cp.add_child(cs)
				var part_vis: Node3D = VCAssetLoader.load_gltf_node(part_glbs[pi])
				if part_vis != null:
					cp.add_child(part_vis)
					cp.mesh_inst = part_vis
				holder.add_child(cp)
				target_parts.append(cp)
			_range_lanes.append({
				"holder": holder,
				"parts": target_parts,
				"axis": "z",
				"x": p0.x,
				"y": p0.y,
				"z": p0.z,
				"base_y": p0.y,
				"round_idx": 1,
				"single_cutout": false,
				"pop_phase": 0.0,
				"min_c": float(sp_d["min_z"]),
				"max_c": float(sp_d["max_z"]),
				"vel": float(sp_d["vel"]),
				"respawn_cd": 0.0,
			})
		return

	var cutout_specs: Array[Dictionary] = []
	if round_idx == 2:
		cutout_specs = [
			{"pos": Vector3(-683.07, 3.81, -1269.74), "glb": "res://assets/vc/props/tar_gun1.glb", "axis": "z", "min_c": -1271.2, "max_c": -1268.2, "vel": 1.85, "yaw": PI * 0.5, "pts": 1},
			{"pos": Vector3(-683.11, 3.81, -1272.55), "glb": "res://assets/vc/props/tar_gun2.glb", "axis": "z", "min_c": -1273.9, "max_c": -1271.1, "vel": -2.10, "yaw": PI * 0.5, "pts": 1},
			{"pos": Vector3(-683.23, 3.81, -1275.01), "glb": "res://assets/vc/props/tar_gun1.glb", "axis": "z", "min_c": -1276.5, "max_c": -1273.6, "vel": 2.25, "yaw": PI * 0.5, "pts": 1},
			{"pos": Vector3(-683.64, 6.56, -1278.10), "glb": "res://assets/vc/props/tar_gun2.glb", "axis": "z", "min_c": -1279.4, "max_c": -1276.8, "vel": -2.40, "yaw": PI * 0.5, "pts": 1},
			{"pos": Vector3(-683.54, 6.62, -1275.25), "glb": "res://assets/vc/props/tar_gun1.glb", "axis": "z", "min_c": -1276.6, "max_c": -1273.9, "vel": 2.30, "yaw": PI * 0.5, "pts": 1},
			{"pos": Vector3(-683.54, 6.62, -1272.39), "glb": "res://assets/vc/props/tar_gun1.glb", "axis": "z", "min_c": -1273.7, "max_c": -1271.0, "vel": -2.15, "yaw": PI * 0.5, "pts": 1},
		]
	else:
		cutout_specs = [
			{"pos": Vector3(-674.16, 3.81, -1288.23), "glb": "res://assets/vc/props/tar_gun1.glb", "axis": "x", "min_c": -675.4, "max_c": -672.9, "vel": 1.90, "yaw": 0.0, "pts": 1},
			{"pos": Vector3(-673.46, 3.81, -1279.29), "glb": "res://assets/vc/props/tar_gun2.glb", "axis": "x", "min_c": -674.6, "max_c": -672.2, "vel": -2.05, "yaw": 0.0, "pts": 1},
			{"pos": Vector3(-683.23, 3.81, -1281.50), "glb": "res://assets/vc/props/tar_gun1.glb", "axis": "x", "min_c": -684.4, "max_c": -682.0, "vel": 2.15, "yaw": 0.0, "pts": 1},
			{"pos": Vector3(-683.73, 3.81, -1289.19), "glb": "res://assets/vc/props/tar_gun2.glb", "axis": "x", "min_c": -684.9, "max_c": -682.4, "vel": -2.25, "yaw": 0.0, "pts": 1},
			{"pos": Vector3(-678.21, 3.81, -1293.04), "glb": "res://assets/vc/props/tar_gun1.glb", "axis": "x", "min_c": -679.8, "max_c": -676.6, "vel": 2.50, "yaw": 0.0, "pts": 2},
			{"pos": Vector3(-682.67, 7.00, -1279.42), "glb": "res://assets/vc/props/tar_gun2.glb", "axis": "x", "min_c": -683.9, "max_c": -681.4, "vel": -2.35, "yaw": 0.0, "pts": 1},
			{"pos": Vector3(-673.10, 7.00, -1277.80), "glb": "res://assets/vc/props/tar_gun1.glb", "axis": "x", "min_c": -674.3, "max_c": -671.9, "vel": 2.35, "yaw": 0.0, "pts": 1},
		]
	for ci_t: int in range(cutout_specs.size()):
		var cs_d: Dictionary = cutout_specs[ci_t]
		var p_c: Vector3 = cs_d["pos"] as Vector3
		var holder_c := Node3D.new()
		add_child(holder_c)
		_props.append(holder_c)
		holder_c.global_position = p_c
		holder_c.rotation.y = float(cs_d["yaw"])
		var cp_c := CardboardTargetPart.new()
		cp_c.director = self
		cp_c.lane_idx = ci_t
		cp_c.part_idx = 0
		cp_c.points_worth = int(cs_d["pts"])
		cp_c.collision_layer = 16
		cp_c.collision_mask = 0
		var col_c := CollisionShape3D.new()
		var box_c := BoxShape3D.new()
		box_c.size = Vector3(0.95, 1.85, 0.42)
		col_c.shape = box_c
		col_c.position = Vector3(0.0, 0.92, 0.0)
		cp_c.add_child(col_c)
		var gun_vis: Node3D = VCAssetLoader.load_gltf_node(String(cs_d["glb"]))
		if gun_vis != null:
			cp_c.add_child(gun_vis)
			cp_c.mesh_inst = gun_vis
		holder_c.add_child(cp_c)
		var parts_arr: Array[CardboardTargetPart] = [cp_c]
		_range_lanes.append({
			"holder": holder_c,
			"parts": parts_arr,
			"axis": String(cs_d["axis"]),
			"x": p_c.x,
			"y": p_c.y,
			"z": p_c.z,
			"base_y": p_c.y,
			"round_idx": round_idx,
			"single_cutout": true,
			"pop_phase": float(ci_t) * 1.18,
			"min_c": float(cs_d["min_c"]),
			"max_c": float(cs_d["max_c"]),
			"vel": float(cs_d["vel"]),
			"respawn_cd": 0.0,
		})


func _on_range_part_hit(lane_idx: int, _part_idx: int, pts: int) -> void:
	if active_mid == "shakedown":
		score_pts += 1
		GameState.active_mission_counter_label = "PANES"
		GameState.active_mission_counter_text = "%d / %d" % [score_pts, target_goal]
		return
	score_pts += pts
	GameState.rifle_range_best_score = maxi(GameState.rifle_range_best_score, score_pts)
	AudioManager.play_sfx("pickup", -5.0, 1.25)
	if lane_idx >= 0 and lane_idx < _range_lanes.size():
		var lane: Dictionary = _range_lanes[lane_idx]
		var all_broken: bool = true
		for p: CardboardTargetPart in (lane["parts"] as Array):
			if not p.broken:
				all_broken = false
				break
		if all_broken:
			if not bool(lane.get("single_cutout", false)):
				score_pts += 1
				GameState.rifle_range_best_score = maxi(GameState.rifle_range_best_score, score_pts)
			lane["respawn_cd"] = 1.35 if bool(lane.get("single_cutout", false)) else 0.65
	GameState.active_mission_counter_label = "SCORE"
	GameState.active_mission_counter_text = "%d / %d" % [score_pts, target_goal]


func _tick_range_lanes(delta: float) -> void:
	for lane: Dictionary in _range_lanes:
		var h: Node3D = lane["holder"] as Node3D
		if h == null or not is_instance_valid(h):
			continue
		var axis_s: String = String(lane.get("axis", "z"))
		var min_c: float = float(lane.get("min_c", -1238.52))
		var max_c: float = float(lane.get("max_c", -1227.00))
		var rcd: float = float(lane["respawn_cd"])
		if rcd > 0.0:
			rcd -= delta
			lane["respawn_cd"] = rcd
			if rcd <= 0.0:
				for p: CardboardTargetPart in (lane["parts"] as Array):
					p.broken = false
					p.collision_layer = 16
					if p.mesh_inst != null:
						p.mesh_inst.visible = true
				lane[axis_s] = min_c if float(lane["vel"]) > 0.0 else max_c
		var nc: float = float(lane[axis_s]) + float(lane["vel"]) * delta
		if nc > max_c:
			nc = max_c
			lane["vel"] = -absf(float(lane["vel"]))
		elif nc < min_c:
			nc = min_c
			lane["vel"] = absf(float(lane["vel"]))
		lane[axis_s] = nc
		var cur_y: float = float(lane.get("base_y", lane.get("y", 4.18)))
		if int(lane.get("round_idx", 1)) >= 2:
			var ph: float = float(lane.get("pop_phase", 0.0)) + delta * 1.95
			lane["pop_phase"] = ph
			if sin(ph) < -0.52:
				cur_y -= 1.65
		h.global_position = Vector3(float(lane["x"]), cur_y, float(lane["z"]))


func _spawn_explosive_barrel(pos: Vector3) -> ExplosiveBarrelProp:
	var b := ExplosiveBarrelProp.new()
	b.collision_layer = 16
	b.collision_mask = 0
	var cs := CollisionShape3D.new()
	var cyl_s := CylinderShape3D.new()
	cyl_s.radius = 0.42
	cyl_s.height = 1.12
	cs.shape = cyl_s
	cs.position = Vector3(0.0, 0.56, 0.0)
	b.add_child(cs)
	var mi := MeshInstance3D.new()
	var cyl_m := CylinderMesh.new()
	cyl_m.top_radius = 0.36
	cyl_m.bottom_radius = 0.36
	cyl_m.height = 1.06
	mi.mesh = cyl_m
	mi.position = Vector3(0.0, 0.53, 0.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.86, 0.16, 0.14)
	mat.roughness = 0.42
	mat.metallic = 0.25
	mi.material_override = mat
	b.add_child(mi)
	add_child(b)
	b.global_position = pos
	_props.append(b)
	return b


func _grant_exact_range_pistol(pl: PlayerController, total_rounds: int = 100) -> void:
	if pl == null:
		return
	pl.give_weapon("pistol", true)
	var p_idx: int = WeaponSystem.find_index("pistol")
	if p_idx > 0:
		var c_sz: int = mini(17, total_rounds)
		pl.clip_ammo[p_idx] = c_sz
		pl.reserve_ammo[p_idx] = maxi(0, total_rounds - c_sz)
		pl._equip_weapon(p_idx)


func _get_range_pistol_ammo(pl: PlayerController) -> int:
	if pl == null:
		return 0
	var p_idx: int = WeaponSystem.find_index("pistol")
	if p_idx <= 0 or p_idx >= pl.clip_ammo.size():
		return 0
	return int(pl.clip_ammo[p_idx]) + int(pl.reserve_ammo[p_idx])


func _sync_ally_vehicle_boarding(ally: NpcActor, seat_idx: int, pl: PlayerController, delta: float) -> void:
	if ally == null or not is_instance_valid(ally) or ally.is_dead or pl == null:
		return
	ally.visible = true
	var pv: VehicleActor = pl.current_vehicle
	if pv != null and is_instance_valid(pv) and pv.domain == "land" and seat_idx < maxi(1, pv.get_passenger_capacity()):
		if not ally.in_vehicle and ally._boarding_vehicle == null:
			if ally.global_position.distance_to(pv.global_position) > 16.0:
				ally.global_position = pv.global_position + Vector3(1.8 + float(seat_idx) * 0.8, 0.2, 0.6)
			ally.board_vehicle_as_passenger(pv, seat_idx)
	else:
		if ally.in_vehicle:
			ally.exit_passenger_vehicle()
		elif ally._boarding_vehicle == null:
			var follow_off := Vector3(1.3 + float(seat_idx) * 0.9, 0.0, 1.1)
			var dist_p: float = ally.global_position.distance_to(pl.global_position)
			if dist_p > 26.0:
				ally.global_position = _ground(pl.global_position + follow_off, 0.1)
			elif dist_p > 3.4:
				var dir_f: Vector3 = (pl.global_position + follow_off - ally.global_position)
				dir_f.y = 0.0
				if dir_f.length() > 0.15:
					ally.global_position += dir_f.normalized() * minf(dir_f.length(), 6.6 * delta)
					ally._wander_yaw = atan2(-dir_f.x, -dir_f.z)


func _spawn_ai_racers(spawner: WorldSpawner, start_pos: Vector3, pts: Array[Vector3], models: Array[String], base_spd: float, loop_laps: int = 1) -> void:
	_ai_racers.clear()
	if pts.is_empty() or spawner == null:
		return
	var first_dir: Vector3 = (pts[0] - start_pos)
	first_dir.y = 0.0
	var start_yaw: float = atan2(-first_dir.x, -first_dir.z) if first_dir.length() > 0.2 else 0.0
	var right_v := Vector3(cos(start_yaw), 0.0, -sin(start_yaw))
	var back_v := Vector3(sin(start_yaw), 0.0, cos(start_yaw))
	var palette: Array[Color] = [
		Color(0.95, 0.22, 0.24), Color(0.22, 0.68, 0.96), Color(0.96, 0.82, 0.18),
		Color(0.32, 0.92, 0.46), Color(0.86, 0.32, 0.94), Color(0.98, 0.52, 0.18),
		Color(0.92, 0.94, 0.96),
	]
	for i: int in range(models.size()):
		var side_off: float = (-2.6 if (i % 2 == 0) else 2.6)
		var row_off: float = 4.5 + float(i / 2) * 5.8
		var rp: Vector3 = start_pos + right_v * side_off + back_v * row_off
		var rv: VehicleActor = _spawn_veh(spawner, models[i], rp, start_yaw, "PARKED", palette[i % palette.size()], "ai_racer_%d" % i)
		if rv != null:
			rv.has_ai_driver = true
			rv._sync_ai_driver_visual()
			_ai_racers.append({
				"veh": rv,
				"pts": pts.duplicate(),
				"idx": 0,
				"lap": 1,
				"laps_total": loop_laps,
				"finished": false,
				"spd": base_spd * randf_range(0.94, 1.04),
			})


func _tick_ai_racers(delta: float, pl_pos: Vector3, player_chk_done: int, total_chks: int) -> Dictionary:
	var ahead_count: int = 0
	var any_finished: bool = false
	for r: Dictionary in _ai_racers:
		var rv: VehicleActor = r.get("veh", null) as VehicleActor
		if rv == null or not is_instance_valid(rv) or rv.is_destroyed:
			continue
		if bool(r["finished"]):
			any_finished = true
			ahead_count += 1
			continue
		var pts: Array = r["pts"]
		var idx: int = int(r["idx"])
		var lap_i: int = int(r["lap"])
		var target_p: Vector3 = pts[idx] as Vector3
		var to_t: Vector3 = target_p - rv.global_position
		var dist_xz: float = Vector2(to_t.x, to_t.z).length()
		if dist_xz < 11.5:
			idx += 1
			if idx >= pts.size():
				if lap_i < int(r["laps_total"]):
					lap_i += 1
					idx = 0
				else:
					r["finished"] = true
					any_finished = true
					ahead_count += 1
					continue
			r["idx"] = idx
			r["lap"] = lap_i
			target_p = pts[idx] as Vector3
			to_t = target_p - rv.global_position
		var desired_yaw: float = atan2(-to_t.x, -to_t.z)
		var yaw_err: float = wrapf(desired_yaw - rv.rotation.y, -PI, PI)
		rv.rotation.y = lerp_angle(rv.rotation.y, desired_yaw, clampf(delta * 4.6, 0.0, 1.0))
		var ai_done: int = (lap_i - 1) * pts.size() + idx
		var rubber: float = 1.0
		if ai_done > player_chk_done + 1:
			rubber = 0.84
		elif ai_done < player_chk_done:
			rubber = 1.12
		var corner_mult: float = clampf(1.0 - absf(yaw_err) * 0.42, 0.52, 1.0)
		var tgt_spd: float = float(r["spd"]) * rubber * corner_mult
		rv.current_speed = move_toward(rv.current_speed, tgt_spd, 16.0 * delta)
		var fwd := Vector3(-sin(rv.rotation.y), 0.0, -cos(rv.rotation.y))
		if rv.domain == "air":
			var vy_t: float = clampf((target_p.y - rv.global_position.y) * 2.2, -9.0, 9.0)
			rv.velocity = Vector3(fwd.x * rv.current_speed, vy_t, fwd.z * rv.current_speed)
		else:
			if not rv.is_on_floor():
				rv.velocity.y -= 19.6 * delta
			else:
				rv.velocity.y = -0.4
			rv.velocity.x = fwd.x * rv.current_speed
			rv.velocity.z = fwd.z * rv.current_speed
		rv.move_and_slide()
		if ai_done > player_chk_done:
			ahead_count += 1
		elif ai_done == player_chk_done and idx < pts.size():
			if rv.global_position.distance_to(target_p) + 1.5 < pl_pos.distance_to(target_p):
				ahead_count += 1
	var rank: int = 1 + ahead_count
	var total_cars: int = 1 + _ai_racers.size()
	GameState.active_mission_counter_label = "POS"
	GameState.active_mission_counter_text = "%d / %d" % [rank, total_cars]
	return {"rank": rank, "any_finished": any_finished, "total": total_cars, "total_chks": total_chks}


func _spawn_traffic_cones(positions: Array[Vector3]) -> void:
	_cones.clear()
	var proto_cone: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/props/trafficcone.glb")
	for cp: Vector3 in positions:
		var holder := Node3D.new()
		add_child(holder)
		holder.global_position = cp
		var cone_vis: Node3D = (proto_cone.duplicate() as Node3D) if proto_cone != null else VCAssetLoader.load_gltf_node("res://assets/vc/props/trafficcone.glb")
		if cone_vis != null:
			cone_vis.position.y = 0.31
			holder.add_child(cone_vis)
		_props.append(holder)
		_cones.append(holder)
	if proto_cone != null:
		proto_cone.free()


func _check_any_cone_hit(veh: VehicleActor) -> bool:
	if veh == null or not is_instance_valid(veh):
		return false
	var vp: Vector3 = veh.global_position
	var fwd := Vector3(-sin(veh.rotation.y), 0.0, -cos(veh.rotation.y))
	var right_v := Vector3(cos(veh.rotation.y), 0.0, -sin(veh.rotation.y))
	for c: Node3D in _cones:
		if c == null or not is_instance_valid(c):
			continue
		var rel: Vector3 = c.global_position - vp
		if absf(rel.y) > 1.8:
			continue
		var local_z: float = absf(rel.dot(fwd))
		var local_x: float = absf(rel.dot(right_v))
		if local_x < 1.04 and local_z < 2.28:
			AudioManager.play_sfx_3d("crash_light", c.global_position, -4.0, 1.18, 28.0)
			c.rotation.x = deg_to_rad(82.0)
			return true
	return false


func _start_rail_carrier(pl: PlayerController, carrier: VehicleActor, waypoints: Array[Vector3], spd: float, offset: Vector3, rail_weapon: String) -> void:
	_rail_carrier = carrier
	_rail_waypoints = waypoints.duplicate()
	_rail_wp_idx = 0
	_rail_speed = spd
	if carrier != null:
		carrier.has_ai_driver = true
		carrier._sync_ai_driver_visual()
	if pl != null and is_instance_valid(pl):
		if pl.current_vehicle != null:
			pl.exit_current_vehicle()
		if rail_weapon != "" and pl.has_method("give_weapon"):
			pl.call("give_weapon", rail_weapon, true)
		GameState.rail_shooter_active = true
		GameState.rail_carrier_node = carrier
		GameState.rail_carrier_offset = offset


func _tick_rail_carrier(delta: float, loop_orbit: bool = false) -> bool:
	if _rail_carrier == null or not is_instance_valid(_rail_carrier) or _rail_carrier.is_destroyed:
		return true
	if _rail_waypoints.is_empty():
		return true
	var tgt: Vector3 = _rail_waypoints[_rail_wp_idx]
	var to_t: Vector3 = tgt - _rail_carrier.global_position
	if to_t.length() < 9.5:
		_rail_wp_idx += 1
		if _rail_wp_idx >= _rail_waypoints.size():
			if loop_orbit:
				_rail_wp_idx = 0
			else:
				_rail_carrier.velocity = Vector3.ZERO
				_rail_carrier.current_speed = 0.0
				return true
		tgt = _rail_waypoints[_rail_wp_idx]
		to_t = tgt - _rail_carrier.global_position
	var dir_n: Vector3 = to_t.normalized() if to_t.length() > 0.05 else Vector3.FORWARD
	var yaw_t: float = atan2(-dir_n.x, -dir_n.z)
	_rail_carrier.rotation.y = lerp_angle(_rail_carrier.rotation.y, yaw_t, clampf(delta * 2.8, 0.0, 1.0))
	_rail_carrier.current_speed = _rail_speed
	_rail_carrier.rotor_rpm = 1.0
	_rail_carrier.global_position += dir_n * (_rail_speed * delta)
	return false


func _attach_rc_bomb_visual(rc: VehicleActor, attach: bool) -> void:
	_rc_carrying_bomb = attach
	if _rc_bomb_mesh != null and is_instance_valid(_rc_bomb_mesh):
		_rc_bomb_mesh.queue_free()
		_rc_bomb_mesh = null
	if attach and rc != null and is_instance_valid(rc):
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.14
		cm.bottom_radius = 0.14
		cm.height = 0.44
		mi.mesh = cm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.95, 0.22, 0.16)
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.24, 0.12)
		mat.emission_energy_multiplier = 0.9
		mi.material_override = mat
		mi.position = Vector3(0.0, -0.34, 0.0)
		mi.rotation.z = PI * 0.5
		rc.add_child(mi)
		_rc_bomb_mesh = mi


func start_stadium_event(event_idx: int, spawner: WorldSpawner, pl: PlayerController, vcw: ViceCityWorld) -> void:
	cleanup()
	var ids: Array[String] = ["stadium_hotring", "stadium_bloodring", "stadium_dirtring"]
	var titles: Array[String] = [
		"热圈竞速赛 (Hotring)",
		"血环破坏王 (Bloodring)",
		"泥地越野赛 (Dirtring)",
	]
	active_mid = ids[clampi(event_idx, 0, 2)]
	sub_stage = 1
	mm.set("active_id", active_mid)
	mm.set("stage", 1)
	GameState.active_mission_id = active_mid
	GameState.active_mission_title = titles[event_idx]
	if vcw != null and vcw.has_method("set_active_interior"):
		vcw.call("set_active_interior", "int_stadint")

	if event_idx == 0:
		# 1. 热圈耐力竞速：椭圆形高速赛道 12 圈 vs 7 辆 AI 赛车 + 维修站补血带
		var oval_pts: Array[Vector3] = [
			Vector3(-1302.0, 256.2, -1250.0),
			Vector3(-1398.0, 256.2, -1188.0),
			Vector3(-1496.0, 256.2, -1250.0),
			Vector3(-1395.0, 256.2, -1314.0),
		]
		lap_current = 1
		lap_total = 12
		score_pts = 0
		_pending_targets = oval_pts.duplicate()
		var sp0 := Vector3(-1395.0, 256.4, -1314.0)
		pl.teleport_to_world_pos(sp0, deg_to_rad(-90.0))
		var p_car: VehicleActor = _spawn_veh(spawner, "hotring", sp0, deg_to_rad(-90.0), "PARKED", Color(0.98, 0.24, 0.32), "stadium_hotring_player")
		if p_car != null:
			mm.set("_target_vehicle", p_car)
			pl.enter_vehicle(p_car)
		var ai_models: Array[String] = [
			"hotring", "hotring_a", "hotring_b",
			"hotring", "hotring_a", "hotring_b",
			"hotring", "hotring_a", "hotring_b",
			"hotring", "hotring_a", "hotring_b",
			"hotring", "hotring_a", "hotring_b",
		]
		_spawn_ai_racers(spawner, sp0, oval_pts, ai_models, 31.0, lap_total)
		_spawn_glow_marker(Vector3(-1395.0, 256.1, -1322.5), Color(0.24, 0.96, 0.48), 2.8, 2.2)
		mm.set("mission_timer", -1.0)
		GameState.active_mission_meter_label = "CAR"
		GameState.active_mission_meter_ratio = 1.0
		GameState.active_mission_meter_color = Color(0.38, 0.86, 0.98)
		_set_obj("16 车热圈 12 圈耐力赛：冲过椭圆形赛道检查点夺取前 3 名（南侧绿圈为维修站）", _pending_targets[0], Color(1.0, 0.42, 0.82), true)
	elif event_idx == 1:
		# 2. 血环破坏王：碗形竞技场 vs 6 辆狂暴撞击车，初始 30s，每次冲过随机光柱 +15s，累积冲上 60s 夺冠
		var bowl_sp := Vector3(-1395.0, 256.4, -1062.0)
		pl.teleport_to_world_pos(bowl_sp, 0.0)
		var b_car: VehicleActor = _spawn_veh(spawner, "bloodring", bowl_sp, 0.0, "PARKED", Color(0.92, 0.28, 0.16), "stadium_bloodring_player")
		if b_car != null:
			mm.set("_target_vehicle", b_car)
			pl.enter_vehicle(b_car)
		var bowl_spots: Array[Vector3] = [
			Vector3(-1322.0, 256.2, -1000.0), Vector3(-1400.0, 256.2, -946.0),
			Vector3(-1478.0, 256.2, -1000.0), Vector3(-1358.0, 256.2, -972.0),
			Vector3(-1442.0, 256.2, -1028.0), Vector3(-1400.0, 256.2, -1000.0),
		]
		_pending_targets = [bowl_spots[0]]
		for bi: int in range(15):
			var ring_rad: float = 34.0 if bi < 7 else 52.0
			var ring_cnt: float = 7.0 if bi < 7 else 8.0
			var ring_idx: float = float(bi) if bi < 7 else float(bi - 7)
			var ang: float = TAU * ring_idx / ring_cnt
			var bp := Vector3(-1400.0 + cos(ang) * ring_rad, 256.4, -1000.0 + sin(ang) * (ring_rad * 0.78))
			var foe_b: VehicleActor = _spawn_veh(spawner, "bloodring" if bi % 2 == 0 else "bloodring_b", bp, ang + PI, "PARKED", Color(0.56, 0.18, 0.18), "bloodring_foe_%d" % bi)
			if foe_b != null:
				foe_b.has_ai_driver = true
				foe_b._sync_ai_driver_visual()
				_rival_vehicles.append(foe_b)
		mm.set("mission_timer", 30.0)
		target_goal = maxi(60, GameState.bloodring_goal_sec)
		var goal_mm: int = target_goal / 60
		var goal_ss: int = target_goal % 60
		GameState.active_mission_counter_label = "GOAL"
		GameState.active_mission_counter_text = "%02d:%02d" % [goal_mm, goal_ss]
		_set_obj("血环破坏王：躲避并撞开疯车，连续抢吃随机光柱将剩余时间推升至 %d 秒！" % target_goal, _pending_targets[0], Color(1.0, 0.32, 0.28), true)
	else:
		# 3. 泥地摩托特技赛：无倒计时淘汰，收集场内全部 12 处跳台/独木桥检查点，按完赛耗时分三档奖金
		var dirt_sp := Vector3(-1409.5, 294.8, -1489.4)
		pl.teleport_to_world_pos(dirt_sp, 0.0)
		var d_bike: VehicleActor = _spawn_veh(spawner, "sanchez", dirt_sp, 0.0, "PARKED", Color(0.98, 0.62, 0.14), "stadium_dirtring_player")
		if d_bike != null:
			mm.set("_target_vehicle", d_bike)
			pl.enter_vehicle(d_bike)
		_pending_targets = [
			Vector3(-1352.0, 293.8, -1476.0), Vector3(-1338.0, 294.6, -1481.0),
			Vector3(-1326.0, 295.4, -1486.0), Vector3(-1318.0, 294.8, -1490.0),
			Vector3(-1312.0, 294.2, -1495.0), Vector3(-1329.0, 295.1, -1501.0),
			Vector3(-1348.0, 296.0, -1506.0), Vector3(-1368.0, 295.3, -1509.0),
			Vector3(-1388.0, 294.5, -1463.0), Vector3(-1405.0, 295.3, -1468.0),
			Vector3(-1422.0, 296.2, -1472.0), Vector3(-1439.0, 295.5, -1476.0),
			Vector3(-1456.0, 294.8, -1481.0), Vector3(-1469.0, 295.2, -1487.0),
			Vector3(-1482.0, 295.6, -1492.0), Vector3(-1494.0, 294.7, -1497.0),
			Vector3(-1504.0, 293.8, -1502.0), Vector3(-1486.0, 294.2, -1507.0),
			Vector3(-1468.0, 294.6, -1510.0), Vector3(-1450.0, 294.9, -1504.0),
			Vector3(-1432.0, 295.2, -1498.0), Vector3(-1416.0, 294.9, -1493.0),
			Vector3(-1398.0, 295.6, -1484.0), Vector3(-1380.0, 296.2, -1477.0),
			Vector3(-1364.0, 295.0, -1492.0), Vector3(-1342.0, 294.4, -1469.0),
			Vector3(-1324.0, 295.8, -1474.0), Vector3(-1358.0, 296.4, -1513.0),
			Vector3(-1394.0, 295.0, -1512.0), Vector3(-1442.0, 296.1, -1514.0),
			Vector3(-1476.0, 295.4, -1473.0), Vector3(-1409.5, 294.6, -1489.4),
		]
		score_pts = 0
		target_goal = _pending_targets.size()
		_cones.clear()
		for dt_pt: Vector3 in _pending_targets:
			_cones.append(_spawn_glow_marker(dt_pt - Vector3(0.0, 0.8, 0.0), Color(0.98, 0.78, 0.24), 1.6, 2.2))
		_sync_multi_blips(_pending_targets, Color(0.98, 0.78, 0.24))
		stage_clock = 0.0
		mm.set("mission_timer", -1.0)
		GameState.active_mission_counter_label = "RINGS"
		GameState.active_mission_counter_text = "0 / %d" % target_goal
		_set_obj("泥地摩托障碍赛：骑桑切斯按任意顺序收集全场全部 %d 处特技光环（5 分钟内完赛赢 $50,000 头奖）" % target_goal, _pending_targets[0], Color(0.98, 0.78, 0.24), false)

	GameState.show_mission_title(titles[event_idx])
	mm.call("refresh_corona_visibility")
	GameState.mission_state_changed.emit()


func start_bespoke(mid: String, chosen: Dictionary, spawner: WorldSpawner, col: Color) -> void:
	cleanup()
	active_mid = mid
	sub_stage = 1
	stage_clock = 0.0
	var pl: PlayerController = GameState.player as PlayerController
	var vcw: ViceCityWorld = mm.call("_get_vc_world") if mm != null and mm.has_method("_get_vc_world") else null
	_prev_sub_stage = 1
	_gspot_reveal_timer = 0.0

	match mid:
		"the_shootist":
			if vcw != null:
				vcw.force_load_around(Vector3(-667.8, 4.3, -1235.0), 180.0)
				if vcw.has_method("set_active_interior"):
					vcw.call("set_active_interior", "int_range")
			if pl != null:
				pl.teleport_to_world_pos(Vector3(-666.46, 4.12, -1231.72), PI * 0.5)
				_grant_exact_range_pistol(pl, 100)
			score_pts = 0
			target_goal = 60
			_build_range_lanes(1)
			mm.set("mission_timer", 60.0)
			GameState.active_mission_counter_label = "SCORE"
			GameState.active_mission_counter_text = "0 / 60"
			_set_obj("第 1/3 轮滑轨人形靶试炼：击碎三道滑轨五段人形靶（三轮累计需满 60 分）", Vector3(-676.1, 4.8, -1232.0), col, false)
			AudioManager.play_mission_voice("bnk2_1", "菲尔·卡西迪：站稳第 1 轮滑轨射击位，兄弟！三轮测试总分得打满 60 分！")

		"rifle_range_challenge":
			if vcw != null:
				vcw.force_load_around(Vector3(-667.8, 4.3, -1235.0), 180.0)
				if vcw.has_method("set_active_interior"):
					vcw.call("set_active_interior", "int_range")
			if pl != null:
				pl.teleport_to_world_pos(Vector3(-666.46, 4.12, -1231.72), PI * 0.5)
				_grant_exact_range_pistol(pl, 100)
			score_pts = 0
			target_goal = 45
			_build_range_lanes(1)
			mm.set("mission_timer", 120.0)
			GameState.active_mission_counter_label = "SCORE"
			GameState.active_mission_counter_text = "0 / 45"
			_set_obj("武装国度射击挑战：限时轰出 45 分以上解锁【快速换弹】特技并刷新最高纪录！", Vector3(-676.1, 4.8, -1232.0), col, false)
			GameState.show_subtitle("靶场教官：计时开始！后排远靶每片 3 分，打出 45 分即可解锁快速换弹！", 5.5)

		"demolition_man":
			# 登上 Top Fun 遥控厢车 -> 操控 RC Goblin 抓起炸药桶逐层投放到在建大楼 4 处油桶（工地工人与保安阻截），首次抓弹才启动 7 分钟计时，全炸后实时坍塌
			var van_p := Vector3(229.99, 4.20, 348.74)
			if vcw != null:
				vcw.force_load_around(Vector3(125.0, 12.0, 365.0), 240.0)
			_rc_host_van = _spawn_veh(spawner, "top_fun", van_p, deg_to_rad(90.0), "PARKED", Color(0.86, 0.88, 0.94), "demo_top_fun")
			_pending_targets = [
				Vector3(97.57, 1.97, 381.66),
				Vector3(156.55, 10.85, 348.03),
				Vector3(88.15, 20.08, 361.87),
				Vector3(140.01, 29.32, 383.12),
			]
			for bp: Vector3 in _pending_targets:
				_spawn_glow_marker(bp, Color(1.0, 0.36, 0.22), 1.35, 2.2)
			_spawn_glow_marker(Vector3(224.5, 4.2, 348.7), Color(0.28, 0.95, 0.54), 1.5, 2.0)
			_spawn_foe(spawner, Vector3(101.0, 2.0, 378.0), "worker", "hammer", 90.0, "demo_worker")
			_spawn_foe(spawner, Vector3(152.5, 10.9, 352.0), "worker", "hammer", 90.0, "demo_worker")
			_spawn_foe(spawner, Vector3(92.0, 20.1, 365.0), "security", "pistol", 110.0, "demo_guard")
			_spawn_foe(spawner, Vector3(136.0, 29.3, 379.5), "security", "pistol", 115.0, "demo_guard")
			mm.set("mission_timer", -1.0)
			score_pts = 0
			target_goal = 4
			_set_obj("登上工地对面的 Top Fun 遥控工程厢车启动 RC Goblin", van_p, col, true)
			GameState.show_subtitle("埃弗里：钻进那辆 Top Fun 厢式车，用遥控直升机把四颗炸药逐层投进工地油桶！", 6.0)

		"bombs_away":
			# 登上 Top Fun 厢车 -> 操控 RC Baron 双翼机飞临海星岛岸边按开火键投弹炸毁 3 艘古巴快艇与逃窜车辆
			var van_ba := Vector3(-768.0, 5.5, -142.0)
			if vcw != null:
				vcw.force_load_around(Vector3(-455.0, 4.0, 455.0), 260.0)
			_rc_host_van = _spawn_veh(spawner, "top_fun", van_ba, deg_to_rad(-90.0), "PARKED", Color(0.86, 0.88, 0.94), "bombs_top_fun")
			var boat_pts: Array[Vector3] = [
				Vector3(-485.0, -0.22, 420.0),
				Vector3(-455.0, -0.22, 465.0),
				Vector3(-425.0, -0.22, 495.0),
			]
			for i_b: int in range(boat_pts.size()):
				var cb: VehicleActor = _spawn_veh(spawner, "jetmax", boat_pts[i_b], float(i_b) * 0.6, "PARKED", Color(0.94, 0.34, 0.18), "cuban_boat_%d" % i_b)
				if cb != null:
					_rival_vehicles.append(cb)
			var esc_car: VehicleActor = _spawn_veh(spawner, "cuban_hermes", Vector3(-448.0, 4.5, 476.0), 0.0, "PARKED", Color(0.92, 0.24, 0.16), "cuban_getaway")
			if esc_car != null:
				_rival_vehicles.append(esc_car)
			_spawn_foe(spawner, Vector3(-452.0, 4.5, 472.0), "cuban", "uzi", 120.0, "cuban_dock")
			_spawn_foe(spawner, Vector3(-442.0, 4.5, 482.0), "cuban", "pistol", 120.0, "cuban_dock")
			mm.set("mission_timer", -1.0)
			_set_obj("登上小海地河岸的 Top Fun 遥控厢车启动 RC Baron 轰炸机", van_ba, col, true)
			GameState.show_subtitle("普莱特阿姨：古巴帮正把快艇停在海星岛岸边，开遥控双翼机去把船和人都炸上天！", 6.0)

		"top_fun_rc_challenge":
			var tf1 := Vector3(718.465, 6.394, -701.400)
			_rc_host_van = _adopt_or_spawn_veh(pl, spawner, "top_fun", tf1, deg_to_rad(320.8), Color(0.88, 0.90, 0.95), "tf_bandit_van")
			_pending_targets = [
				Vector3(720.2, 5.1, -724.0), Vector3(772.4, 9.7, -737.4), Vector3(801.9, 8.0, -755.2),
				Vector3(818.4, 7.9, -723.4), Vector3(789.7, 7.7, -689.7), Vector3(840.7, 6.0, -673.8),
				Vector3(881.6, 5.5, -694.4), Vector3(869.7, 12.0, -734.2), Vector3(857.4, 5.8, -775.2),
				Vector3(879.9, 6.7, -804.5), Vector3(888.1, 7.7, -838.5), Vector3(874.3, 7.1, -866.9),
				Vector3(815.8, 5.9, -881.5), Vector3(808.5, 3.7, -851.4), Vector3(824.7, 2.6, -827.1),
				Vector3(795.4, 4.5, -821.6), Vector3(766.2, 6.0, -835.1), Vector3(750.1, 7.6, -882.1),
				Vector3(726.1, 8.1, -840.0), Vector3(756.2, 11.7, -792.2), Vector3(727.6, 5.4, -776.0),
				Vector3(700.2, 6.5, -800.8), Vector3(673.1, 8.8, -831.9), Vector3(672.2, 6.7, -798.6),
				Vector3(692.8, 4.7, -761.7), Vector3(741.0, 5.2, -716.3),
			]
			lap_current = 1
			lap_total = 2
			score_pts = 0
			_set_obj("进入沙滩 Top Fun 厢车：操控 RC Bandit 跑完 2 圈击败 3 辆对手遥控车", tf1, col, true)

		"top_fun_rc_baron":
			var tf2 := Vector3(307.900, 21.500, -1254.600)
			_rc_host_van = _adopt_or_spawn_veh(pl, spawner, "top_fun", tf2, deg_to_rad(180.5), Color(0.88, 0.90, 0.95), "tf_baron_van")
			_pending_targets = [
				Vector3(313.0, 21.5, -1238.3), Vector3(321.4, 25.4, -1102.1), Vector3(317.8, 23.2, -949.3),
				Vector3(289.4, 21.4, -789.5), Vector3(201.6, 21.9, -689.7), Vector3(378.6, 14.8, -564.2),
				Vector3(346.6, 13.2, -445.9), Vector3(331.9, 12.4, -344.5), Vector3(337.1, 18.4, -243.4),
				Vector3(407.5, 18.1, -102.4), Vector3(332.6, 19.1, 12.2), Vector3(284.9, 16.0, 144.5),
				Vector3(225.0, 13.9, 271.5), Vector3(194.3, 13.1, 365.0), Vector3(179.9, 11.3, 500.0),
				Vector3(171.7, 11.3, 638.9), Vector3(149.8, 10.0, 738.3), Vector3(95.3, 9.5, 838.3),
				Vector3(-22.7, 10.1, 869.5), Vector3(-107.2, 12.4, 895.3), Vector3(-190.5, 14.1, 944.9),
				Vector3(-186.3, 26.1, 1075.0), Vector3(-193.0, 10.7, 1232.9), Vector3(-164.5, 10.3, 1402.9),
				Vector3(-115.3, 9.5, 1512.7), Vector3(-11.8, 10.0, 1576.6), Vector3(110.6, 10.5, 1588.1),
				Vector3(174.5, 14.7, 1527.7), Vector3(259.5, 26.4, 1234.8),
			]
			lap_current = 1
			lap_total = 1
			score_pts = 0
			_set_obj("进入商场顶楼 Top Fun 厢车：操控 RC Baron 双翼机击败 3 架对手飞机夺得第 1 名", tf2, col, true)

		"top_fun_rc_raider":
			var tf3 := Vector3(-1235.171, 8.770, 1235.171)
			_rc_host_van = _adopt_or_spawn_veh(pl, spawner, "top_fun", tf3, deg_to_rad(337.8), Color(0.88, 0.90, 0.95), "tf_raider_van")
			_pending_targets = [
				Vector3(-1290.8, 15.4, 1253.5), Vector3(-1369.8, 12.2, 1256.4),
				Vector3(-1482.5, 8.9, 1254.7), Vector3(-1573.5, 15.8, 1239.7),
				Vector3(-1785.9, 10.0, 1343.8), Vector3(-1793.3, 16.1, 1248.6),
				Vector3(-1689.2, 8.0, 1103.1), Vector3(-1774.5, 9.0, 1060.9),
				Vector3(-1793.9, 8.9, 908.7), Vector3(-1788.0, 36.3, 884.2),
				Vector3(-1646.7, 7.9, 929.4), Vector3(-1563.5, 10.2, 814.6),
				Vector3(-1514.8, 9.2, 951.4), Vector3(-1488.3, 20.2, 892.7),
				Vector3(-1355.3, 9.2, 951.8), Vector3(-1352.4, 19.8, 751.1),
				Vector3(-1240.3, 16.3, 841.2), Vector3(-1253.9, 7.9, 1056.7),
				Vector3(-1270.1, 16.3, 1151.5), Vector3(-1270.5, 8.9, 1272.4),
			]
			score_pts = 0
			target_goal = _pending_targets.size()
			_set_obj("进入机场货场 Top Fun 厢车：操控 RC Raider 穿过全部 20 处机场高难度光环", tf3, col, true)

		"the_driver":
			# 驾驶 Sentinel 与希拉里·金的 Sabre Turbo 街头对决，全程 2★ 警车追堵，必须率先冲线
			var start_d := Vector3(482.0, 4.4, 72.0)
			if vcw != null:
				vcw.force_load_around(start_d, 220.0)
			var p_sent: VehicleActor = _spawn_veh(spawner, "sentinel", start_d, 0.0, "PARKED", Color(0.26, 0.34, 0.48), "driver_player_car")
			mm.set("_target_vehicle", p_sent)
			if pl != null and p_sent != null:
				pl.teleport_to_world_pos(start_d, 0.0)
				pl.enter_vehicle(p_sent)
			_pending_targets = [
				Vector3(410.0, 4.6, 360.0), Vector3(235.0, 4.6, 780.0),
				Vector3(88.0, 4.4, 985.0), Vector3(165.0, 4.5, 420.0),
				Vector3(468.0, 4.4, 65.0),
			]
			var hilary_models: Array[String] = ["sabre_turbo"]
			_spawn_ai_racers(spawner, start_d, _pending_targets, hilary_models, 27.8, 1)
			if pl != null:
				GameState.ensure_min_wanted_stars(2, 95.0, "非法街头飙车竞速", pl.global_position, true)
			lap_current = 1
			lap_total = 1
			score_pts = 0
			mm.set("mission_timer", -1.0)
			_set_obj("顶着两星警力围堵跑赢希拉里·金的涡轮军刀跑车！（必须第 1 名冲线）", _pending_targets[0], col, true)
			GameState.show_subtitle("希拉里·金：跑不过我的涡轮军刀，就别指望我替你们开劫案接应车！", 6.0)

		"alloy_wheels_of_steel":
			# 必须骑 Freeway 或 Angel 重型巡航摩托参赛，与 3 名飞车党骑手同场竞速夺得第 1 名
			var start_aw := Vector3(-590.0, 5.0, -642.0)
			var aw_bike: VehicleActor = _spawn_veh(spawner, "angel", start_aw, PI, "PARKED", Color(0.68, 0.14, 0.16), "alloy_player_angel")
			mm.set("_target_vehicle", aw_bike)
			_pending_targets = [
				Vector3(-585.0, 5.0, -890.0), Vector3(-760.0, 5.0, -1140.0),
				Vector3(-895.0, 5.0, -910.0), Vector3(-740.0, 5.0, -650.0),
				Vector3(-595.0, 5.0, -645.0),
			]
			var biker_models: Array[String] = ["angel", "freeway", "angel"]
			_spawn_ai_racers(spawner, start_aw, _pending_targets, biker_models, 25.5, 1)
			lap_current = 1
			lap_total = 1
			score_pts = 0
			sub_stage = 1
			_set_obj("跨上 Angel 或 Freeway 重型机车驶入起跑线与 3 名飞车党同场竞速", start_aw, col, true)
			GameState.show_subtitle("米奇·贝克：只准骑 Angel 或 Freeway 重机！跑赢我们三个弟兄才算有种！", 6.0)

		"sunshine_race_1", "sunshine_race_2", "sunshine_race_3", "sunshine_race_4", "sunshine_race_5", "sunshine_street_race":
			var sr_idx: int = (int(mid.right(1)) - 1) if mid != "sunshine_street_race" else 5
			var sr_table: Array = _get_street_races()
			var cfg_sr: Dictionary = RACE_AND_CHOPPER_CONFIGS[mid]
			var sr_start: Vector3 = cfg_sr["veh_pos"] as Vector3
			var sr_grid: Array[Vector3] = []
			var sr_yaw: float = 0.0
			_pending_targets.clear()
			if sr_idx >= 0 and sr_idx < sr_table.size():
				var row_sr: Dictionary = sr_table[sr_idx] as Dictionary
				var ps_a: Array = row_sr.get("player_start", []) as Array
				if ps_a.size() >= 3:
					sr_start = Vector3(float(ps_a[0]), float(ps_a[1]), float(ps_a[2]))
				sr_yaw = deg_to_rad(float(row_sr.get("grid_heading_vc", 0.0)))
				for g_a: Variant in (row_sr.get("ai_grid", []) as Array):
					var ga: Array = g_a as Array
					if ga.size() >= 3:
						sr_grid.append(Vector3(float(ga[0]), float(ga[1]), float(ga[2])))
				for cp_a: Variant in (row_sr.get("checkpoints", []) as Array):
					var cpa: Array = cp_a as Array
					if cpa.size() >= 3:
						_pending_targets.append(Vector3(float(cpa[0]), float(cpa[1]), float(cpa[2])))
			if _pending_targets.is_empty():
				for pt_v: Variant in (cfg_sr["pts"] as Array):
					_pending_targets.append(pt_v as Vector3)
			if vcw != null:
				vcw.force_load_around(sr_start, 240.0)
			var sr_rivals: Array[String] = ["cheetah", "infernus", "banshee"]
			var sr_spd: float = 28.5 + float(sr_idx + 1) * 1.15
			_spawn_ai_racers(spawner, sr_start, _pending_targets, sr_rivals, sr_spd, 1)
			for gi_r: int in range(mini(sr_grid.size(), _ai_racers.size())):
				var rv_g: VehicleActor = _ai_racers[gi_r].get("veh", null) as VehicleActor
				if rv_g != null and is_instance_valid(rv_g):
					rv_g.global_position = _ground(sr_grid[gi_r], 0.20)
					rv_g.rotation.y = sr_yaw
			lap_current = 1
			lap_total = 1
			score_pts = 0
			mm.set("mission_timer", -1.0)
			if pl != null and pl.current_vehicle != null and pl.current_vehicle.domain == "land":
				pl.current_vehicle.global_position = _ground(sr_start, 0.22)
				pl.current_vehicle.rotation.y = sr_yaw
				sub_stage = 2
				stage_clock = 0.0
				_set_obj("%s：击败 3 辆对手超跑率先冲过 %d 处检查点夺取 $%d 头奖！" % [String(chosen.get("title", "")).split(" (")[0], _pending_targets.size(), int(cfg_sr.get("reward", 400))], _pending_targets[0], col, true)
			else:
				sub_stage = 1
				_spawn_glow_marker(sr_start, col, 2.8, 2.8)
				_set_obj("请自备一辆陆地赛车或摩托驶上起跑格发车（已缴报名费 $%d）" % int(cfg_sr.get("entry_fee", 100)), sr_start, col, true)
			GameState.show_subtitle(String(cfg_sr.get("line", "")), 5.5)

		"phnom_penh_86":
			# 第 1 阶段：兰斯驾驶 Maverick 环绕虾岛豪宅盘旋，汤米在舱门使用无限备弹 M60 轨道扫射天台与庭院鲨鱼帮；第 2 阶段：索降落地拾取手提箱
			var prawn_c := Vector3(17.90, 4.50, -1035.50)
			if vcw != null:
				vcw.force_load_around(prawn_c, 250.0)
			var heli_sp := Vector3(58.0, 22.0, -995.0)
			var mav: VehicleActor = _spawn_veh(spawner, "maverick", heli_sp, deg_to_rad(135.0), "PARKED", Color(0.22, 0.56, 0.88), "lance_maverick")
			var orbit_pts: Array[Vector3] = [
				Vector3(54.0, 19.5, -1035.0), Vector3(18.0, 18.5, -1072.0),
				Vector3(-22.0, 19.0, -1035.0), Vector3(18.0, 18.0, -998.0),
			]
			_start_rail_carrier(pl, mav, orbit_pts, 13.5, Vector3(1.15, 0.35, 0.15), "m60")
			var shark_spots: Array[Vector3] = [
				Vector3(10.0, 4.6, -1028.0), Vector3(25.0, 4.6, -1029.0),
				Vector3(9.0, 4.6, -1042.0), Vector3(26.0, 4.6, -1041.0),
				Vector3(18.0, 11.2, -1035.0), Vector3(14.0, 11.2, -1039.0),
				Vector3(22.0, 11.2, -1031.0), Vector3(18.0, 4.6, -1022.0),
			]
			mm.get("_target_enemies").clear()
			for sp_s: Vector3 in shark_spots:
				_spawn_foe(spawner, sp_s, "sharks", "ruger" if randf() < 0.4 else "uzi", 125.0, "prawn_shark")
			target_goal = shark_spots.size()
			_set_objective_rail("在兰斯盘旋的直升机舱门端稳 M60 扫清虾岛豪宅鲨鱼帮 (0/%d)" % target_goal, prawn_c, col)
			GameState.show_subtitle("兰斯：我把直升机稳在豪宅上空盘旋，汤米，用 M60 把天台和院子里的杂碎全扫平！", 6.0)

		"supply_and_demand":
			# 第 1 阶段：驾驶 Squalo 与 2 艘走私快艇竞速抢先抵达内海游艇；第 2 阶段：兰斯掌舵返航，汤米站船尾轨道射击拦截追兵快艇与武装直升机
			var jetty_sd := Vector3(-378.50, -0.22, 660.00)
			if vcw != null:
				vcw.force_load_around(jetty_sd, 240.0)
			var sq_boat: VehicleActor = _spawn_veh(spawner, "squalo", jetty_sd, PI, "PARKED", Color(1.0, 0.28, 0.72), "supply_squalo")
			mm.set("_target_vehicle", sq_boat)
			_pending_targets = [
				Vector3(-280.0, 0.0, 520.0), Vector3(-165.0, 0.0, 260.0),
				Vector3(-65.0, 0.0, 45.0), Vector3(16.5, 0.0, -11.5),
			]
			var boat_rivals: Array[String] = ["speeder", "reefer"]
			_spawn_ai_racers(spawner, Vector3(-355.0, -0.22, 640.0), _pending_targets, boat_rivals, 24.5, 1)
			mm.set("mission_timer", 155.0)
			_set_obj("登上豪宅南码头快艇，抢在竞争走私艇前冲抵内海接货游艇！", jetty_sd, col, true)
			GameState.show_subtitle("兰斯：快上船！比那帮走私客先赶到货船，回程换我开船你来开火！", 6.0)

		"naval_engagement":
			# 第 1 阶段：乘里科驾驶的快艇逼近海星岛码头（轨道射击肃清海地快艇与岸防枪手）；第 2 阶段：快艇被炸后登岸夺取 3 只货箱并顶着 4★ 撤回咖啡屋
			var rico_sp := Vector3(-612.0, -0.22, 1485.0)
			var dock_ne := Vector3(-378.5, 2.2, 652.0)
			if vcw != null:
				vcw.force_load_around(rico_sp, 220.0)
			var rico_boat: VehicleActor = _spawn_veh(spawner, "speeder", rico_sp, 0.0, "PARKED", Color(0.96, 0.38, 0.16), "rico_speeder")
			var water_path: Array[Vector3] = [
				Vector3(-540.0, -0.22, 1220.0), Vector3(-465.0, -0.22, 920.0),
				Vector3(-395.0, -0.22, 675.0),
			]
			_start_rail_carrier(pl, rico_boat, water_path, 26.0, Vector3(0.45, 0.72, 0.25), "ruger")
			mm.get("_target_enemies").clear()
			for i_h: int in range(6):
				_spawn_foe(spawner, dock_ne + Vector3(-10.0 + float(i_h) * 4.0, 0.5, -4.0 + float(i_h % 2) * 5.0), "haitian", "uzi", 130.0, "haitian_dock")
			target_goal = 6
			_set_objective_rail("乘里科的快艇逼近海星岛码头，扫清码头交易的海地帮枪手", dock_ne, col)
			GameState.show_subtitle("里科：我来掌舵冲向海星岛码头，汤米，端起步枪把岸上的海地杂碎全撂倒！", 6.0)

		"messing_with_the_man":
			# 2:00 限时混乱度槽 (CHAOS METER)：摧毁载具、击倒街头巡警与敌帮以打满 100% 混乱槽
			mm.set("mission_timer", 120.0)
			custom_meter = 0.0
			_chaos_prev_kills = GameState.total_kills + (GameState.road_vehicles_destroyed + GameState.boats_destroyed + GameState.aircraft_destroyed) * 4
			_chaos_prev_veh_dmg = 0.0
			if pl != null:
				pl.give_weapon("mp5", true)
				GameState.ensure_min_wanted_stars(2, 95.0, "飞车党街头暴动挑战", pl.global_position, true)
			for i_m: int in range(6):
				var ang_m: float = TAU * float(i_m) / 6.0
				_spawn_foe(spawner, Vector3(-625.0 + cos(ang_m) * 18.0, 5.0, -760.0 + sin(ang_m) * 18.0), "sharks", "uzi", 120.0, "chaos_target")
			GameState.active_mission_meter_label = "CHAOS"
			GameState.active_mission_meter_ratio = 0.0
			GameState.active_mission_meter_color = Color(0.98, 0.44, 0.22)
			_set_obj("限时 2 分钟在市中心开火扫射载具与武装目标，将右上角混乱槽 (CHAOS) 打满 100%！", Vector3(-625.0, 5.0, -760.0), col, false)
			GameState.show_subtitle("米奇·贝克：给你两分钟！去把外头闹个底朝天，让整座城市知道飞车党的厉害！", 6.0)

		"boomshine_saigon":
			# 烈酒眩晕摇晃镜头 + 转向漂移 + 菲尔失血生命槽 (PHIL'S HEALTH)：先冲往市中心医院，再改道送往小海地老军医诊所
			var pat_pos := Vector3(-1096.0, 5.2, -328.0)
			var pat_v: VehicleActor = _spawn_veh(spawner, "patriot", pat_pos, 0.0, "PARKED", Color(0.36, 0.42, 0.28), "phil_patriot")
			mm.set("_target_vehicle", pat_v)
			if pl != null and pat_v != null:
				pl.teleport_to_world_pos(pat_pos, 0.0)
				pl.enter_vehicle(pat_v)
			custom_meter = 100.0
			GameState.drunk_sway_intensity = 1.05
			GameState.active_mission_meter_label = "PHIL"
			GameState.active_mission_meter_ratio = 1.0
			GameState.active_mission_meter_color = Color(0.96, 0.30, 0.32)
			_pending_targets = [
				Vector3(-871.0, 4.6, -1155.5),
				Vector3(-956.0, 5.1, -412.0),
			]
			mm.set("mission_timer", -1.0)
			_set_obj("顶着烈酒蒸汽眩晕驾驶悍马，在菲尔失血归零前火速赶往市中心医院！", _pending_targets[0], col, true)
			GameState.show_subtitle("菲尔·卡西迪：呃啊……烈酒炸药把我的胳膊炸飞了！快……快开车送我去医院！", 6.0)

		"dildo_dodo":
			var skim_p := Vector3(-73.9, -0.18, -957.9)
			if vcw != null:
				vcw.force_load_around(skim_p, 220.0)
			var skim: VehicleActor = _spawn_veh(spawner, "skimmer", skim_p, deg_to_rad(90.0), "PARKED", Color(0.96, 0.26, 0.32), "film_skimmer")
			mm.set("_target_vehicle", skim)
			var raw_pairs: Array = [
				[Vector3(-703.0, 39.0, 1496.0), Vector3(-872.0, 49.0, 574.0)],
				[Vector3(-601.0, 38.0, -660.0), Vector3(-354.2, 41.0, -1088.0)],
				[Vector3(-464.2, 34.0, -1459.3), Vector3(-861.4, 48.5, -1084.8)],
				[Vector3(-872.8, 29.0, -805.8), Vector3(-1070.8, 29.0, -88.0)],
				[Vector3(-1130.2, 30.0, 182.7), Vector3(-1433.8, 39.5, 807.1)],
				[Vector3(-867.4, 34.0, 343.2), Vector3(-771.9, 44.1, -304.6)],
			]
			_dodo_pairs.clear()
			_dodo_active_pair = -1
			_pending_targets.clear()
			for pi_d: int in range(raw_pairs.size()):
				var b_pos: Vector3 = raw_pairs[pi_d][0] as Vector3
				var r_pos: Vector3 = raw_pairs[pi_d][1] as Vector3
				var b_ring: MeshInstance3D = _spawn_glow_marker(b_pos - Vector3(0.0, 3.2, 0.0), Color(0.22, 0.56, 1.0), 6.2, 6.4)
				var r_ring: MeshInstance3D = _spawn_glow_marker(r_pos - Vector3(0.0, 3.2, 0.0), Color(1.0, 0.22, 0.26), 6.2, 6.4)
				b_ring.visible = false
				r_ring.visible = false
				_dodo_pairs.append({"blue": b_pos, "red": r_pos, "done": false, "blue_node": b_ring, "red_node": r_ring})
				_pending_targets.append(b_pos)
			if skim != null:
				_dodo_flyer_fx = CPUParticles3D.new()
				_dodo_flyer_fx.emitting = false
				_dodo_flyer_fx.amount = 36
				_dodo_flyer_fx.lifetime = 2.4
				var fq := QuadMesh.new()
				fq.size = Vector2(0.32, 0.42)
				var fmat := StandardMaterial3D.new()
				fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				fmat.cull_mode = BaseMaterial3D.CULL_DISABLED
				fmat.albedo_color = Color(0.98, 0.96, 0.92, 0.95)
				fq.material = fmat
				_dodo_flyer_fx.mesh = fq
				_dodo_flyer_fx.position = Vector3(0.0, -0.35, 2.8)
				_dodo_flyer_fx.direction = Vector3(0.0, -0.25, 1.0)
				_dodo_flyer_fx.spread = 42.0
				_dodo_flyer_fx.initial_velocity_min = 2.5
				_dodo_flyer_fx.initial_velocity_max = 6.2
				_dodo_flyer_fx.gravity = Vector3(0.0, -2.4, 0.0)
				skim.add_child(_dodo_flyer_fx)
			custom_meter = 100.0
			score_pts = 0
			target_goal = _dodo_pairs.size()
			mm.set("mission_timer", -1.0)
			_set_obj("登上电影厂后码头水上飞机，从水面加速拉起升空投放全城宣传单", skim_p, col, true)
			GameState.show_subtitle("史蒂夫：后码头停着水上飞机，穿过蓝色起点开始撒传单，一路飞进红色终点，注意燃油表！", 6.0)

		"cone_crazy":
			# 多层车库顶楼 Stallion 穿桩挑战：首检前计时冻结，每吃 1 点 +12 秒，碰倒或撞碎任意一个交通雪糕筒立即判定失败！
			var cc_sp := Vector3(127.0, 26.0, 1158.0)
			if vcw != null:
				vcw.force_load_around(cc_sp, 180.0)
			var stal: VehicleActor = _adopt_or_spawn_veh(pl, spawner, "stallion", cc_sp, PI, Color(0.94, 0.24, 0.22), "cone_stallion")
			mm.set("_target_vehicle", stal)
			_pending_targets = [
				Vector3(108.8, 27.7, 1228.8), Vector3(112.6, 27.7, 1232.9),
				Vector3(140.3, 25.5, 1209.5), Vector3(115.2, 25.5, 1147.5),
				Vector3(131.5, 25.5, 1182.9),
			]
			var cone_pts: Array[Vector3] = []
			for pt_c: Vector3 in _pending_targets:
				for ci: int in range(4):
					var a_c: float = PI * 0.25 + TAU * float(ci) / 4.0
					cone_pts.append(pt_c + Vector3(cos(a_c) * 3.45, 0.0, sin(a_c) * 3.45))
			_spawn_traffic_cones(cone_pts)
			score_pts = 0
			target_goal = _pending_targets.size()
			aux_timer = 0.0
			mm.set("mission_timer", -1.0)
			GameState.active_mission_counter_label = "CONES"
			GameState.active_mission_counter_text = "INTACT"
			_set_obj("驾驶敞篷跑车吃下第 1 个光圈启动加时赛（严禁碰倒任何雪糕筒，0/%d）" % target_goal, _pending_targets[0], col, true)

		"pcj_playground":
			var pcj_sp := Vector3(507.4, 6.8, 308.8)
			var pcj_v: VehicleActor = _adopt_or_spawn_veh(pl, spawner, "pcj_600", pcj_sp, deg_to_rad(176.0), Color(0.18, 0.56, 0.94), "playground_pcj")
			mm.set("_target_vehicle", pcj_v)
			_pending_targets = [
				Vector3(450.0, 20.5, 389.0), Vector3(460.0, 12.0, 400.4),
				Vector3(460.0, 11.5, 441.5), Vector3(453.0, 15.0, 517.8),
				Vector3(429.5, 5.0, 580.6), Vector3(392.0, 5.5, 661.3),
				Vector3(366.5, 17.3, 719.2), Vector3(349.5, 18.0, 762.2),
				Vector3(342.3, 5.5, 802.3), Vector3(316.0, 5.5, 858.0),
				Vector3(285.0, 5.5, 890.0), Vector3(256.7, 11.0, 955.0),
				Vector3(242.5, 5.5, 1111.8), Vector3(228.6, 5.5, 1147.9),
				Vector3(193.5, 5.2, 1303.3), Vector3(201.4, 5.2, 1318.7),
				Vector3(188.6, 5.2, 1357.5), Vector3(167.2, 5.2, 1369.2),
				Vector3(129.6, 3.5, 1337.8), Vector3(78.7, 7.5, 1300.0),
				Vector3(70.1, 5.0, 1220.4), Vector3(12.5, 5.4, 1192.0),
				Vector3(5.0, 15.6, 1253.5), Vector3(19.8, 11.3, 1308.9),
			]
			score_pts = 0
			target_goal = _pending_targets.size()
			mm.set("mission_timer", -1.0)
			_set_obj("跨上 PCJ-600 冲过第 1 处检查点触发 2 分钟街巷飞跃计时 (0/%d)" % target_goal, pcj_sp, col, true)

		"trial_by_dirt":
			var td_sp := Vector3(-425.8, 3.8, -1407.0)
			var td_bike: VehicleActor = _adopt_or_spawn_veh(pl, spawner, "sanchez", td_sp, deg_to_rad(80.0), Color(0.96, 0.58, 0.14), "dirt_sanchez")
			mm.set("_target_vehicle", td_bike)
			var loop_td: Array[Vector3] = [
				Vector3(-456.0, 8.2, -1417.9), Vector3(-488.4, 8.5, -1425.9),
				Vector3(-529.6, 3.6, -1430.0), Vector3(-560.0, 4.3, -1460.0),
				Vector3(-535.0, 3.8, -1500.0), Vector3(-500.6, 3.8, -1507.1),
				Vector3(-450.2, 3.8, -1481.4), Vector3(-418.0, 4.0, -1432.1),
			]
			_pending_targets.clear()
			for _l: int in range(2):
				for p_td: Vector3 in loop_td:
					_pending_targets.append(p_td)
			if GameState.trial_by_dirt_records_count >= 1:
				_spawn_dirt_track_barrels(loop_td)
			lap_current = 1
			lap_total = 2
			score_pts = 0
			target_goal = _pending_targets.size()
			mm.set("mission_timer", -1.0)
			GameState.active_mission_counter_label = "LAP"
			GameState.active_mission_counter_text = "1 / 2 · 00:00"
			_set_obj("骑乘桑切斯越野摩托跑完 2 圈泥地赛道刷新个人最快纪录", _pending_targets[0], col, true)

		"test_track":
			var tt_sp := Vector3(-426.0, 4.5, -1412.5)
			var tt_suv: VehicleActor = _adopt_or_spawn_veh(pl, spawner, "landstalker", tt_sp, deg_to_rad(80.0), Color(0.24, 0.52, 0.34), "dirt_landstalker")
			mm.set("_target_vehicle", tt_suv)
			var loop_tt: Array[Vector3] = [
				Vector3(-418.0, 4.0, -1432.1), Vector3(-450.2, 3.8, -1481.4),
				Vector3(-500.6, 3.8, -1507.1), Vector3(-535.0, 3.8, -1500.0),
				Vector3(-560.0, 4.3, -1460.0), Vector3(-529.6, 3.6, -1430.0),
				Vector3(-488.4, 8.5, -1425.9), Vector3(-456.0, 8.2, -1417.9),
			]
			_pending_targets.clear()
			for _l2: int in range(2):
				for p_tt: Vector3 in loop_tt:
					_pending_targets.append(p_tt)
			if GameState.test_track_records_count >= 1:
				_spawn_dirt_track_barrels(loop_tt)
			lap_current = 1
			lap_total = 2
			score_pts = 0
			target_goal = _pending_targets.size()
			mm.set("mission_timer", -1.0)
			GameState.active_mission_counter_label = "LAP"
			GameState.active_mission_counter_text = "1 / 2 · 00:00"
			_set_obj("驾驶 Landstalker 四驱越野车反向跑完 2 圈泥地赛道刷新最快纪录", _pending_targets[0], col, true)

		"checkpoint_charlie", "stunt_boat_challenge":
			var is_cc: bool = (mid == "checkpoint_charlie")
			var b_sp: Vector3 = Vector3(-576.4, -0.28, 1505.2) if is_cc else Vector3(168.0, -0.22, -296.0)
			var b_type: String = (pl.current_vehicle.vehicle_type if (is_cc and pl != null and pl.current_vehicle != null and pl.current_vehicle.vehicle_type in ["squalo", "jetmax"]) else ("squalo" if is_cc else "speeder"))
			var b_veh: VehicleActor = _adopt_or_spawn_veh(pl, spawner, b_type, b_sp, deg_to_rad(250.0) if is_cc else 0.0, Color(0.24, 0.82, 0.98) if is_cc else Color(0.96, 0.36, 0.18), "boat_trial_" + mid)
			mm.set("_target_vehicle", b_veh)
			if is_cc:
				_pending_targets = [
					Vector3(-540.1, 0.2, 1526.9), Vector3(-458.2, 0.2, 1575.2),
					Vector3(-361.2, 0.2, 1599.6), Vector3(-333.0, 0.2, 1678.1),
					Vector3(-401.3, 0.2, 1730.7), Vector3(-312.3, 0.2, 1715.6),
					Vector3(-273.3, 0.2, 1556.2), Vector3(-272.4, 2.6, 1449.7),
					Vector3(-275.4, 2.6, 1360.2), Vector3(-305.6, 2.6, 1214.4),
					Vector3(-298.6, 0.2, 1074.4), Vector3(-252.0, 0.2, 939.9),
					Vector3(-85.0, 0.2, 766.0), Vector3(158.0, 0.2, 634.0),
					Vector3(279.0, 0.2, 475.0), Vector3(410.0, 0.2, 269.0),
					Vector3(392.0, 0.2, -20.0), Vector3(249.0, 0.2, -100.0),
					Vector3(194.0, 0.2, 170.0), Vector3(49.0, 0.2, 150.0),
					Vector3(-64.0, 0.2, 156.0), Vector3(-93.0, 0.2, -67.0),
					Vector3(-70.0, 0.2, -294.0), Vector3(25.0, 0.2, -394.0),
					Vector3(196.0, 0.2, -403.0), Vector3(304.4, 0.2, -540.6),
				]
				_spawn_ramp_prop(Vector3(-295.0, 0.15, 1280.0), deg_to_rad(25.0), 4.8, 8.2, -16.0, true, false)
				_spawn_ramp_prop(Vector3(-135.0, 0.15, 780.0), deg_to_rad(10.0), 4.8, 8.2, -16.0, true, true)
				_cones.clear()
				for cc_pt: Vector3 in _pending_targets:
					_cones.append(_spawn_glow_marker(cc_pt, Color(0.24, 0.94, 0.86), 1.9, 2.5))
				_sync_multi_blips(_pending_targets, Color(0.24, 0.94, 0.86))
			else:
				_pending_targets = [
					Vector3(65.0, 0.2, -420.0), Vector3(-45.0, 2.5, -485.0),
					Vector3(-110.0, 0.2, -520.0), Vector3(-245.0, 0.2, -210.0),
					Vector3(-165.0, 2.5, 185.0), Vector3(45.0, 0.2, 340.0),
				]
				_spawn_ramp_prop(Vector3(-32.0, 0.15, -475.0), deg_to_rad(60.0), 4.8, 8.2, -16.0, true, false)
				_spawn_ramp_prop(Vector3(-175.0, 0.15, 168.0), deg_to_rad(-25.0), 4.8, 8.2, -16.0, true, true)
			score_pts = 0
			target_goal = _pending_targets.size()
			var cc_lvl: int = clampi(GameState.boatyard_cc_level, 1, 6)
			var cc_timers: Array[float] = [150.0, 140.0, 130.0, 125.0, 120.0, 115.0]
			mm.set("mission_timer", cc_timers[cc_lvl - 1] if is_cc else 180.0)
			GameState.active_mission_counter_label = "PACKS"
			GameState.active_mission_counter_text = "0 / %d" % target_goal
			_set_obj("驾驶高速快艇飞跃水上木跳台，限时捞取海湾全部 %d 份包裹 (第 %d 级)" % [target_goal, cc_lvl] if is_cc else "驾驶高速快艇飞跃水上木跳台，限时冲过全部 %d 处检查点" % target_goal, _pending_targets[0], col, not is_cc)

		"chopper_checkpoint_ocean", "chopper_checkpoint_vp", "chopper_checkpoint_lh", "chopper_checkpoint_dt":
			var cfg_hc: Dictionary = RACE_AND_CHOPPER_CONFIGS[mid]
			var hc_sp: Vector3 = cfg_hc["veh_pos"] as Vector3
			var sp_heli: VehicleActor = _adopt_or_spawn_veh(pl, spawner, "sparrow", hc_sp, 0.0, Color(0.36, 0.94, 0.78), "hc_sparrow_" + mid)
			mm.set("_target_vehicle", sp_heli)
			_pending_targets.clear()
			for pt_h: Variant in (cfg_hc["pts"] as Array):
				_pending_targets.append(pt_h as Vector3)
			for ring_p: Vector3 in _pending_targets:
				_spawn_glow_marker(ring_p - Vector3(0.0, 1.5, 0.0), Color(0.28, 0.94, 0.88), 2.8, 3.0)
			score_pts = 0
			target_goal = _pending_targets.size()
			mm.set("mission_timer", float(cfg_hc.get("timer", 195.0)))
			GameState.active_mission_counter_label = "GATES"
			GameState.active_mission_counter_text = "0 / %d" % target_goal
			_set_obj(String(cfg_hc.get("obj", "")), hc_sp, col, true)

		"g_spotlight":
			# 骑 PCJ-600 进入市中心写字楼升降梯 -> 升至高层飞跃连环天台斜坡 -> 抵达顶楼调整巨型探照灯投射女郎广告牌
			var gs_sp := Vector3(-65.0, 3.9, -932.5)
			var gs_bike: VehicleActor = _spawn_veh(spawner, "pcj_600", gs_sp, deg_to_rad(90.0), "PARKED", Color(0.96, 0.28, 0.74), "spotlight_pcj")
			mm.set("_target_vehicle", gs_bike)
			_pending_targets = [
				Vector3(-492.0, 5.2, -918.0),
				Vector3(-535.0, 22.4, -995.0),
				Vector3(-585.0, 24.0, -1085.0),
				Vector3(-665.0, 26.2, -1175.0),
				Vector3(-755.0, 28.5, -1235.0),
			]
			for ri: int in range(1, _pending_targets.size() - 1):
				var rp_cur: Vector3 = _pending_targets[ri]
				var rp_nxt: Vector3 = _pending_targets[ri + 1]
				var dir_r: Vector3 = rp_nxt - rp_cur
				var yaw_r: float = atan2(-dir_r.x, -dir_r.z)
				_spawn_ramp_prop(rp_cur, yaw_r, 5.2, 9.0, 0.0, false)
				_spawn_ramp_prop(rp_cur + dir_r.normalized() * 5.2 + Vector3(0.0, 1.1, 0.0), yaw_r, 4.6, 5.6, -19.0, false)
			_spawn_ramp_prop(_pending_targets[4], 0.0, 8.0, 8.0, 0.0, false)
			_spawn_roof_stairs_prop(_pending_targets[4] + Vector3(3.2, -8.2, -2.0), 0.0)
			_spawn_glow_marker(_pending_targets[4], Color(1.0, 0.44, 0.92), 1.8, 3.2)
			mm.set("mission_timer", 240.0)
			_set_obj("骑乘 PCJ-600 赶往市中心写字楼升降梯入口，飞跃摩天楼天台点亮巨型探照灯", gs_sp, col, true)
			GameState.show_subtitle("史蒂夫：骑 PCJ 冲上写字楼高层天台，把顶楼探照灯投满整座市中心夜空！", 6.0)

		"four_iron":
			# 第 1 阶段：前往绿叶球场门外服装店换高尔夫球服；第 2 阶段：穿过高尔夫球场安检门（自动剥夺枪械仅留高尔夫球杆）与球童保镖决斗并追截乘球车逃跑的地产商
			var outfit_p := Vector3(106.5, 14.7, -267.2)
			_spawn_glow_marker(outfit_p, Color(0.96, 0.78, 0.24), 1.2, 2.2)
			_set_obj("前往绿叶高尔夫俱乐部入口换上球场制服并通过金属安检门", outfit_p, col, true)
			GameState.show_subtitle("埃弗里：球场门口有金属安检门，换上球服拎着四号铁杆进去敲碎那老家伙的硬骨头！", 6.0)

		"no_escape":
			# 第 1 阶段：潜入华盛顿警署夺取更衣室警服与二楼钥匙卡；第 2 阶段：打开地牢放出卡姆·琼斯；第 3 阶段：带卡姆冲进喷漆房消掉 4★ 通缉并送回卡姆铺子
			var pol_door := Vector3(396.5, 5.4, 472.9)
			_set_obj("潜入华盛顿海滩警局总部更衣室换上警服并夺取牢房钥匙卡", pol_door, col, true)
			GameState.show_subtitle("肯：卡姆·琼斯就关在华盛顿警局看守所里，溜进更衣室换身警服再拿钥匙卡救人！", 6.0)

		"two_bit_hit":
			# 第 1 阶段：前往小哈瓦那换上古巴帮街头花衫；第 2 阶段：突袭小海地葬礼车队，追击抛撒炸药棺材逃窜的海地帮首领灵车 Romero！
			var cuban_cloth := Vector3(-1032.0, 5.1, 468.0)
			_spawn_glow_marker(cuban_cloth, Color(0.98, 0.52, 0.18), 1.2, 2.2)
			_set_obj("先前往小哈瓦那服装铺换上古巴帮花衬衫伪装", cuban_cloth, col, true)
			GameState.show_subtitle("埃弗里：先穿上古巴帮的衣服再去大闹海地帮老大的葬礼，让他们两家拼个你死我活！", 6.0)

		"cannon_fodder":
			for ci_cf: int in range(3):
				var cb_ally: NpcActor = spawner.spawn_npc("gang", _ground(Vector3(-1164.0 + float(ci_cf) * 1.4, 4.9, 610.0), 0.1), "cuban_squad_%d" % ci_cf)
				if cb_ally != null:
					if cb_ally.visuals != null:
						cb_ally.visuals.setup_style("cuban", 31 + ci_cf)
						cb_ally.visuals.set_loadout_visuals("carbine" if ci_cf == 0 else "uzi", "", "")
					cb_ally.ai_state = "clerk_idle"
					_ally_npcs.append(cb_ally)
					_reg_entity(cb_ally)
			var cf_car_p := Vector3(-1160.0, 4.9, 605.0)
			var cf_car: VehicleActor = _spawn_veh(spawner, "esperanto", cf_car_p, 0.0, "PARKED", Color(0.94, 0.76, 0.22), "cuban_squad_car")
			mm.set("_target_vehicle", cf_car)
			score_pts = 0
			_set_obj("找一辆四门轿车停在罗宾娜咖啡馆门口，搭载 3 名古巴帮弟兄赶赴小海地窄巷", cf_car_p, col, true)
			GameState.show_subtitle("乌贝托：找辆能坐下四个人的车，带上三个古巴好汉杀去小海地窄巷抢货车！", 6.0)

		"trojan_voodoo":
			var pepe_npc: NpcActor = spawner.spawn_npc("gang", _ground(Vector3(-1163.5, 4.9, 611.0), 0.1), "pepe_ally")
			if pepe_npc != null:
				if pepe_npc.visuals != null:
					pepe_npc.visuals.setup_style("cuban", 55)
					pepe_npc.visuals.set_loadout_visuals("pistol", "", "")
				pepe_npc.ai_state = "clerk_idle"
				_ally_npcs.append(pepe_npc)
				_reg_entity(pepe_npc)
			var voo_sp := Vector3(-1024.0, 5.1, 188.0)
			var h_voo: VehicleActor = _spawn_veh(spawner, "voodoo", voo_sp, 0.0, "PARKED", Color(0.58, 0.14, 0.22), "trojan_voodoo_car")
			mm.set("_target_vehicle", h_voo)
			for cv_i: int in range(2):
				var c_voo: VehicleActor = _spawn_veh(spawner, "voodoo", Vector3(-1096.0 + float(cv_i) * 6.5, 5.1, 92.0), 0.0, "PARKED", Color(0.58, 0.14, 0.22), "cuban_convoy_voodoo_%d" % cv_i)
				if c_voo != null:
					c_voo.has_ai_driver = true
					c_voo._sync_ai_driver_visual()
					_rival_vehicles.append(c_voo)
			_set_obj("带上佩佩夺取一辆海地帮 Voodoo 轿车，与古巴车队汇合混入海地制毒总厂", voo_sp, col, true)
			GameState.show_subtitle("佩佩：弄一辆海地帮的巫毒轿车，咱们跟兄弟们的车队一块大摇大摆混进他们大院！", 6.0)

		"juju_scramble":
			# 依次回收 3 只巫毒药箱：第 1 箱触发 2★ 警伏，第 2 箱升至 4★ 特警围捕，第 3 箱升至 5★ 联邦追缉，限时逃回普莱特木屋
			_pending_targets = [
				Vector3(-925.0, 5.2, -62.0),
				Vector3(-864.0, 5.2, -148.0),
				Vector3(-988.0, 5.2, -195.0),
				Vector3(-962.8, 5.1, -104.2),
			]
			score_pts = 0
			mm.set("mission_timer", 75.0)
			if mm.has_method("_spawn_briefcase"):
				mm.call("_spawn_briefcase", _ground(_pending_targets[0], 0.15))
			_set_obj("赶在条子搜出前夺回第 1 只巫毒草药箱 (0/3)", _pending_targets[0], col, true)
			GameState.show_subtitle("普莱特阿姨：有人走漏了风声，条子正守着老太太藏货的地方，快去把三箱药粉抢回来！", 6.0)

		"dirty_lickin_s":
			# 登上街对面天台狙击点掩护海地帮街头肉搏，射杀两波古巴帮援军（含持武士刀面包车增援），若海地帮全灭则任务失败！
			var roof_dl := Vector3(-956.0, 11.4, -76.0)
			if pl != null:
				pl.give_weapon("sniper", true)
			_spawn_glow_marker(roof_dl, Color(0.62, 0.38, 0.98), 1.4, 2.5)
			_ally_npcs.clear()
			var brawl_c := Vector3(-926.0, 5.1, -46.0)
			if vcw != null:
				vcw.force_load_around(brawl_c, 200.0)
			for hi: int in range(3):
				var h_ally: NpcActor = spawner.spawn_npc("gang", _ground(brawl_c + Vector3(-2.5 + float(hi) * 2.2, 0.0, -2.0), 0.1), "haitian_ally")
				if h_ally != null:
					if h_ally.visuals != null:
						h_ally.visuals.setup_style("haitian", 200 + hi)
					h_ally.max_hp = 260.0
					h_ally.hp = 260.0
					_reg_entity(h_ally)
					_ally_npcs.append(h_ally)
			mm.get("_target_enemies").clear()
			for ci2: int in range(5):
				var c_foe: NpcActor = _spawn_foe(spawner, brawl_c + Vector3(-4.0 + float(ci2) * 2.0, 0.0, 4.5), "cuban", "baseball_bat", 115.0, "cuban_brawler")
				if c_foe != null and not _ally_npcs.is_empty():
					c_foe._combat_enemy = _ally_npcs[ci2 % _ally_npcs.size()]
			target_goal = 8
			GameState.active_mission_meter_label = "ALLIES"
			GameState.active_mission_meter_ratio = 1.0
			GameState.active_mission_meter_color = Color(0.58, 0.42, 0.98)
			_set_obj("登上小海地天台狙击位，用狙击枪暗中掩护海地帮手下全歼古巴帮拳手", roof_dl, col, true)
			GameState.show_subtitle("普莱特阿姨：站到天台狙击点上，别被他们瞧见，绝不能让我的海地孩子们输掉这场架！", 6.0)

		"psycho_killer":
			# 驾驶爱拳礼车驶抵唱片行签售人群 -> 变装疯子开枪杀害保安并驾 Sentinel 逃窜 -> 追上并击毙疯子
			var limo_pk := Vector3(-860.0, 5.0, -1155.0)
			var lf_car: VehicleActor = _spawn_veh(spawner, "love_fist", limo_pk, 0.0, "PARKED", Color(0.22, 0.12, 0.28), "pk_limo")
			mm.set("_target_vehicle", lf_car)
			var sign_spot := Vector3(-712.0, 5.0, -1042.0)
			_spawn_glow_marker(sign_spot, Color(1.0, 0.36, 0.72), 2.2, 2.4)
			_set_obj("驾驶爱拳乐队加长礼车前往市中心唱片行签售会引出连环跟踪狂", limo_pk, col, true)
			GameState.show_subtitle("杰兹：那个疯子发信说要在唱片行签售现场宰了我们！快开礼车过去把他引出来！", 6.0)

		"love_juice":
			# 第 1 阶段：前往接头点按喇叭；第 2 阶段：毒贩黑吃黑骑 PCJ-600 逃窜，追杀夺回原料包；第 3 阶段：接梅赛德斯并在 90 秒内飙回录音棚
			var deal_lj := Vector3(-745.0, 5.0, -1020.0)
			_spawn_glow_marker(deal_lj, Color(1.0, 0.36, 0.72), 2.0, 2.4)
			_set_obj("驾车前往市中心接头点按响喇叭向毒贩购买特调原料", deal_lj, col, true)
			GameState.show_subtitle("杰兹：去接头点按喇叭拿货，办完事顺道去把梅赛德斯接来录音棚玩玩！", 6.0)

		"hog_tied":
			# 骑高速摩托借阶梯飞跃上阿莫科天台潜入鲨鱼帮大院 -> 夺回米奇专属 Angel 机车 -> 冲上大院木跳台飞返飞车党酒吧
			var jump_ht := Vector3(-548.0, 5.0, -792.0)
			var fast_b: VehicleActor = _spawn_veh(spawner, "pcj_600", Vector3(-588.0, 5.0, -650.0), 0.0, "PARKED", Color(0.88, 0.24, 0.18), "ht_jump_bike")
			_spawn_ramp_prop(jump_ht, deg_to_rad(-45.0), 4.2, 8.0, -21.0, false)
			var compound_p := Vector3(-518.0, 5.2, -812.0)
			var mitch_angel: VehicleActor = _spawn_veh(spawner, "angel", compound_p, PI, "PARKED", Color(0.76, 0.12, 0.14), "mitch_stolen_angel")
			mm.set("_target_vehicle", mitch_angel)
			_spawn_ramp_prop(compound_p + Vector3(-12.0, 0.4, 10.0), deg_to_rad(135.0), 4.2, 7.5, -20.0, true)
			for gi: int in range(6):
				var ga: float = TAU * float(gi) / 6.0
				_spawn_foe(spawner, compound_p + Vector3(cos(ga) * 8.0, 0.0, sin(ga) * 8.0), "sharks", "mac10" if gi % 2 == 0 else "uzi", 130.0, "shark_compound")
			if fast_b != null:
				_set_obj("骑乘高速摩托冲上街对角斜坡飞入鲨鱼帮据点，夺回米奇的专属 Angel 重机", jump_ht, col, true)
			GameState.show_subtitle("米奇·贝克：鲨鱼帮把我的宝贝机车锁在街后头大院里了，骑快车从斜坡飞上屋顶杀进去！", 6.0)

		"gun_runner":
			# 追击西岛主干道巡航的 2 辆走私军火商 Patriot 皮卡，猛烈撞击或射击令其掉落军火木箱，拾取全部军火并摧毁货车（附敌帮摩托护卫）
			var gr1 := Vector3(-1035.0, 5.2, -52.0)
			var gr2 := Vector3(-1045.0, 5.2, 165.0)
			var t1: VehicleActor = _spawn_veh(spawner, "patriot", gr1, 0.0, "TRAFFIC", Color(0.46, 0.38, 0.24), "arms_dealer_1")
			var t2: VehicleActor = _spawn_veh(spawner, "patriot", gr2, PI, "TRAFFIC", Color(0.46, 0.38, 0.24), "arms_dealer_2")
			if t1 != null:
				_rival_vehicles.append(t1)
			if t2 != null:
				_rival_vehicles.append(t2)
			for bi_g: int in range(3):
				_spawn_foe(spawner, gr1 + Vector3(-5.0 + float(bi_g) * 5.0, 0.0, -8.0), "sharks", "uzi", 125.0, "arms_escort")
			score_pts = 0
			target_goal = 2
			GameState.active_mission_counter_label = "CRATES"
			GameState.active_mission_counter_text = "0 / 2"
			_set_obj("追撞西岛干道上的 2 辆走私军火皮卡，轰爆货车并夺取散落的重军火箱", gr1, col, false)
			GameState.show_subtitle("菲尔·卡西迪：军火贩子的两辆皮卡正在西岛送货，撞翻他们把武器全捡回来！", 6.0)

		"road_kill":
			# 披萨外送员卡尔骑着 Pizza Boy 在东岛沿街送餐（剩余 25 份），必须在派送归零前将其截杀！
			var rk_p := Vector3(112.0, 4.5, 985.0)
			if vcw != null:
				vcw.force_load_around(rk_p, 200.0)
			var pboy: VehicleActor = _spawn_veh(spawner, "pizza_boy", rk_p, 0.0, "TRAFFIC", Color(0.92, 0.20, 0.18), "carl_pizzaboy")
			mm.set("_target_vehicle", pboy)
			var carl: NpcActor = _spawn_foe(spawner, rk_p + Vector3(0.8, 0.0, 0.0), "pizza_worker", "pistol", 145.0, "carl_pearson")
			_vip_npc = carl
			score_pts = 25
			aux_timer = 6.0
			GameState.active_mission_counter_label = "LEFT"
			GameState.active_mission_counter_text = "25"
			_set_obj("在披萨外卖员卡尔送完剩余 25 份订单前将其彻底截杀！", rk_p, col, false)
			GameState.show_subtitle("神秘雇主：目标叫卡尔·皮尔森，正在华盛顿送披萨。别让他送完今天这趟单。", 6.0)

		"check_out_at_the_check_in":
			# 第 1 阶段：在航站楼棕榈花坛后拾取狙击枪；第 2 阶段：保持隐蔽距离槽 (DISTANCE) 观察女人向目标问路离开后远程狙杀目标与保镖；第 3 阶段：拾取手提箱顶着 3★ 与黑衣杀手车送往市中心枪店
			var plant_p := Vector3(-1468.0, 7.88, 830.5)
			if vcw != null:
				vcw.force_load_around(plant_p, 220.0)
			_spawn_glow_marker(plant_p, Color(0.32, 0.94, 1.0), 1.1, 2.0)
			_set_obj("在航站楼大厅棕榈花坛后方取走雇主藏好的狙击步枪", plant_p, col, true)
			GameState.show_subtitle("神秘雇主：狙击步枪藏在候机大厅北侧植物后面，别靠目标太近以免打草惊蛇。", 6.0)

		"autocide":
			# 9:00 限时按顺序逐一猎杀潜伏东岛的 5 组欧洲银行劫匪（广告牌维修工、运钞车司机、皮卡双匪、海湾游艇头目、街车骑手）
			mm.set("mission_timer", 540.0)
			if pl != null:
				pl.give_weapon("sniper", true)
				pl.give_weapon("uzi", false)
			score_pts = 0
			target_goal = 5
			_spawn_autocide_wave(1, spawner, col)
			GameState.show_subtitle("神秘雇主：欧洲劫匪团伙共五组目标，给你九分钟把名单上的人一个接一个抹掉。", 6.0)

		"loose_ends":
			# 从小哈瓦那雪糕厂后院杀穿油桶重兵防线 -> 冲上厂房天台夺取停机坪手提箱 -> 驾驶天台 Maverick 直升机飞抵国际机场停机坪
			var gate_le := Vector3(-892.0, 5.2, 565.0)
			if vcw != null:
				vcw.force_load_around(gate_le, 220.0)
			mm.get("_target_enemies").clear()
			var le_spots: Array[Vector3] = [
				Vector3(-892.0, 5.2, 558.0), Vector3(-886.0, 5.2, 552.0),
				Vector3(-898.0, 5.2, 548.0), Vector3(-890.0, 9.5, 542.0),
				Vector3(-884.0, 13.8, 538.0), Vector3(-894.0, 13.8, 534.0),
			]
			for lp: Vector3 in le_spots:
				_spawn_foe(spawner, lp, "forelli", "carbine", 145.0, "loose_ends_agent")
			var roof_heli_p := Vector3(-888.0, 14.2, 528.0)
			var le_mav: VehicleActor = _spawn_veh(spawner, "maverick", roof_heli_p, 0.0, "PARKED", Color(0.92, 0.94, 0.98), "loose_ends_heli")
			mm.set("_target_vehicle", le_mav)
			_set_obj("杀穿雪糕厂后院至顶楼停机坪重兵防线 (0/6)", gate_le, col, false)
			GameState.show_subtitle("神秘雇主：雪糕厂天台正在做一笔不该做的交易，杀上去拿走货箱，开天台直升机送去机场。", 6.0)

		"v_i_p":
			# 1:00 限时驾驶考夫曼出租车赶抵海星岛豪宅门前按喇叭 -> 死对头出租车抢走贵宾 -> 撞毁对手车逼贵宾改乘我方出租车 -> 护送贵宾抵国际机场
			var kc_p := Vector3(-1003.1, 4.0, -207.0)
			var kc_v: VehicleActor = _adopt_or_spawn_veh(pl, spawner, "kaufman_cab", kc_p, 0.0, Color(0.98, 0.82, 0.16), "vip_kaufman_cab")
			mm.set("_target_vehicle", kc_v)
			mm.set("mission_timer", 90.0)
			_set_obj("1 分半内驾驶考夫曼出租车赶赴海星岛豪宅门前按喇叭迎客", Vector3(-542.0, 8.5, 534.0), col, true)
			GameState.show_subtitle("多丽丝：海星岛来了趟高级专车单！一分半内赶到按喇叭接人，别让对手公司抢了先！", 6.0)

		"friendly_rivalry":
			# 西岛三条主干道上正有 3 辆对手 VC 出租车巡游抢客，逐一追击并彻底摧毁 3 辆移动敌车
			var fr_cab: VehicleActor = _adopt_or_spawn_veh(pl, spawner, "kaufman_cab", Vector3(-1003.1, 4.0, -207.0), 0.0, Color(0.98, 0.82, 0.16), "fr_kaufman_cab")
			mm.set("_target_vehicle", fr_cab)
			var rival_pts: Array[Vector3] = [
				Vector3(-925.0, 5.1, 165.0),
				Vector3(-1045.0, 5.1, 485.0),
				Vector3(-865.0, 5.0, -640.0),
			]
			for i_fr: int in range(3):
				var rcab: VehicleActor = _spawn_veh(spawner, "taxi", rival_pts[i_fr], float(i_fr) * 1.1, "TRAFFIC", Color(0.88, 0.72, 0.18), "rival_cab_%d" % i_fr)
				if rcab != null:
					_rival_vehicles.append(rcab)
			target_goal = 3
			GameState.active_mission_counter_label = "CABS"
			GameState.active_mission_counter_text = "0 / 3"
			_set_obj("追踪并彻底摧毁正在西岛各街区巡游抢客的 3 辆竞争出租车 (0/3)", rival_pts[0], col, false)
			GameState.show_subtitle("多丽丝：对手公司一次派了三辆车抢光了街面客源，去把那三辆破车全给我撞报废！", 6.0)

		"cabmaggedon":
			# 第 1 阶段：驾驶考夫曼出租车驶入罪恶港空地按喇叭；第 2 阶段：陷入 6 辆敌方出租车围攻，撑过 60 秒死亡冲撞；第 3 阶段：斑马王牌首领车 Zebra Cab 登场，彻底击败首领车！
			var cm_cab: VehicleActor = _adopt_or_spawn_veh(pl, spawner, "kaufman_cab", Vector3(-1003.1, 4.0, -207.0), 0.0, Color(0.98, 0.82, 0.16), "cm_kaufman_cab")
			mm.set("_target_vehicle", cm_cab)
			var arena_cm := Vector3(-738.0, 5.2, 1285.0)
			_spawn_glow_marker(arena_cm, Color(1.0, 0.84, 0.18), 2.5, 2.6)
			_set_obj("驾驶考夫曼出租车前往罪恶港货场空地按喇叭接应神秘大客户", arena_cm, col, true)
			GameState.show_subtitle("多丽丝：梅赛德斯小姐在罪恶港仓库区叫了专车，快开考夫曼出租车过去接她！", 6.0)

		"recruitment_drive":
			var rd_spot := Vector3(-695.0, 5.0, -965.0)
			_spawn_glow_marker(rd_spot, Color(0.96, 0.42, 0.92), 2.0, 2.4)
			_set_obj("前往市中心街头会见女演员坎蒂·苏克斯，摆平她的恶霸经纪人", rd_spot, col, true)
			AudioManager.play_mission_voice("porn1_1", "史蒂夫：我的新片非得坎蒂·苏克斯出演不可！去市中心帮她把那个吸血经纪人摆平！")

		"the_chase":
			var peek_window := Vector3(384.2, 8.8, -251.5)
			_spawn_glow_marker(peek_window, col, 1.4, 2.2)
			_set_obj("前往罪恶角公寓爬上二层露台窥视窗户查明赃款去向", peek_window, col, true)
			AudioManager.play_mission_voice("cok1_1", "迪亚兹：去罪恶角那混蛋的公寓窗户盯紧他，别弄死他，看他往哪跑！")

		"shakedown":
			mm.set("mission_timer", 300.0)
			var mall_door := Vector3(380.1, 11.8, -999.0)
			score_pts = 0
			target_goal = 24
			GameState.active_mission_counter_label = "PANES"
			GameState.active_mission_counter_text = "0 / 24"
			_set_obj("限时 5 分钟赶赴北角大型购物中心，进入商场砸碎 5 家商铺全部 24 扇橱窗玻璃！", mall_door, col, true)
			AudioManager.play_mission_voice("bud1_1", "汤米：五分钟之内把北角商场那几家店铺的橱窗全给我砸了，让他们知道现在谁说了算！")

		"bar_brawl":
			for bi_a: int in range(2):
				var bg: NpcActor = spawner.spawn_npc("gang", _ground(pl.global_position + Vector3(2.2 + float(bi_a) * 1.8, 0.0, 1.5), 0.1), "estate_enforcer")
				if bg != null:
					if bg.visuals != null:
						bg.visuals.setup_style("diaz", 40 + bi_a)
						bg.visuals.set_loadout_visuals("uzi", "", "")
					_ally_npcs.append(bg)
					_reg_entity(bg)
			var cafe_p := Vector3(240.9, 4.8, 1241.8)
			_set_obj("带领两名庄园打手前往海洋大道街角咖啡馆逼问幕后安保公司", cafe_p, col, true)
			AudioManager.play_mission_voice("bud2_1", "汤米：带上弟兄去海滨咖啡馆，看看是哪家安保公司敢在我的地盘收钱！")

		"cop_land":
			GameState.set_meta("tarbrush_exploded", false)
			if GameState.city_root != null and GameState.city_root.has_method("_sync_all_dynamic_landmarks"):
				GameState.city_root.call("_sync_all_dynamic_landmarks")
			_copland_lured_cops.clear()
			_set_garage_override("mission_copland", 0)
			var lance_cl: NpcActor = spawner.spawn_npc("gang", _ground(pl.global_position + Vector3(2.4, 0.0, 1.2), 0.1), "lance_copland")
			if lance_cl != null:
				if lance_cl.visuals != null:
					lance_cl.visuals.setup_style("lance", 7)
					lance_cl.visuals.set_loadout_visuals("pistol", "", "")
				_ally_npcs.append(lance_cl)
				_reg_entity(lance_cl)
			var lure_cops_garage := Vector3(457.28, 4.80, -333.10)
			_spawn_glow_marker(lure_cops_garage, col, 2.8, 2.6)
			_set_obj("与兰斯前往罪恶角秘密车库，引燃通缉并将 2 名警察诱入开启的车库门内夺取警服！", lure_cops_garage, col, true)
			AudioManager.play_mission_voice("bud3_1", "汤米：先把两个警察骗进罪恶角车库扒下警服，再混进北角商场把咖啡厅炸上天！")

		"the_job":
			var crew_styles: Array[String] = ["cam", "phil", "hilary"]
			for ci_j: int in range(3):
				var cr: NpcActor = spawner.spawn_npc("gang", _ground(Vector3(494.0 + float(ci_j) * 1.6, 4.0, 82.0), 0.1), "heist_crew_%d" % ci_j)
				if cr != null:
					if cr.visuals != null:
						cr.visuals.setup_style(crew_styles[ci_j], 11 + ci_j)
						cr.visuals.set_loadout_visuals("shotgun" if ci_j == 1 else "pistol", "", "")
					_ally_npcs.append(cr)
					_reg_entity(cr)
			var heist_cab: VehicleActor = _spawn_veh(spawner, "kaufman_cab", Vector3(496.5, 4.0, 85.5), deg_to_rad(220.0), "PARKED", Color(0.98, 0.82, 0.16), "heist_taxi")
			mm.set("_target_vehicle", heist_cab)
			_set_obj("登上马里布门口的考夫曼出租车，载齐卡姆、菲尔与希拉里前往小哈瓦那大腐败银行", Vector3(-893.0, 6.0, 341.0), col, true)
			AudioManager.play_mission_voice("bnk4_1", "汤米：全员上车！希拉里负责在外头接应，卡姆和菲尔跟我进大腐败银行开金库！")

		"cap_the_collector":
			_collector_route = [
				{"id": "boatyard", "name": "罪恶港船厂", "pos": Vector3(-640.9, 6.8, 1491.8)},
				{"id": "sunshine_autos", "name": "阳光车行", "pos": Vector3(-1014.5, 6.0, 833.3)},
				{"id": "cherry_popper", "name": "樱桃波普雪糕厂", "pos": Vector3(-878.5, 5.2, 575.1)},
				{"id": "kaufman_cabs", "name": "考夫曼出租车公司", "pos": Vector3(-1003.1, 4.0, -207.0)},
				{"id": "interglobal_films", "name": "虾岛电影制片厂", "pos": Vector3(-65.0, 3.9, -932.5)},
				{"id": "malibu_club", "name": "马里布俱乐部", "pos": Vector3(499.8, 4.5, 63.8)},
			]
			_collector_idx = 0
			aux_timer = 0.0
			var c0: Vector3 = _collector_route[0]["pos"] as Vector3
			if vcw != null:
				vcw.force_load_around(c0, 200.0)
			var mob_bike: VehicleActor = _spawn_veh(spawner, "sanchez", c0, 0.0, "PARKED", Color(0.18, 0.18, 0.20), "mafia_collector_sanchez")
			if mob_bike != null:
				mob_bike.max_hp = 1400.0
				mob_bike.hp = 1400.0
				_rival_vehicles.append(mob_bike)
			mm.get("_target_enemies").clear()
			_spawn_foe(spawner, c0 + Vector3(-1.2, 0.0, 0.5), "forelli", "uzi", 165.0, "collector_driver")
			_spawn_foe(spawner, c0 + Vector3(1.2, 0.0, -0.5), "forelli", "shotgun", 165.0, "collector_gunner")
			GameState.active_mission_counter_label = "TAXED"
			GameState.active_mission_counter_text = "0 / %d" % _collector_route.size()
			_set_obj("桑尼派来的双人摩托收账队正在【%s】强征资产分红！赶在他们洗劫全部产业前截杀两人！" % String(_collector_route[0]["name"]), c0, col, false)
			AudioManager.play_mission_voice("cap1_2", "欧内斯特：汤米！桑尼派了两个骑越野摩托的黑手党挨家洗劫你的资产，快截住他们！")

		"jury_fury":
			if pl != null:
				pl.give_weapon("hammer", true)
			var j1_pos := Vector3(191.4, 3.4, 1026.7)
			var j2_pos := Vector3(536.4, 7.6, -217.4)
			var car1: VehicleActor = _spawn_veh(spawner, "sentinel", j1_pos, 0.0, "PARKED", Color(0.76, 0.16, 0.22), "juror_car_1")
			var car2: VehicleActor = _spawn_veh(spawner, "admiral", j2_pos, PI * 0.5, "PARKED", Color(0.18, 0.36, 0.68), "juror_car_2")
			if car1 != null:
				_rival_vehicles.append(car1)
			if car2 != null:
				_rival_vehicles.append(car2)
			var juror_npc: NpcActor = spawner.spawn_npc("civilian", _ground(j1_pos + Vector3(-2.6, 0.0, 1.5), 0.1), "juror_ped_1")
			if juror_npc != null:
				_ally_npcs.append(juror_npc)
				_reg_entity(juror_npc)
			GameState.active_mission_counter_label = "JURORS"
			GameState.active_mission_counter_text = "0 / 2"
			_set_obj("持铁锤前往海洋海滩与罪恶角砸毁两名陪审员的座驾恐吓对方（严禁杀害陪审员！）", j1_pos, col, false)
			AudioManager.play_mission_voice("law3_1", "肯：吓唬那两个陪审员就行，拿铁锤把他们的车砸烂，千万别闹出人命！")

		"riot":
			var raf_r := Vector3(97.5, 4.4, 1133.6)
			_spawn_glow_marker(raf_r, col, 1.8, 2.4)
			_set_obj("前往拉斐尔服装店换上蓝领货运工装服", raf_r, col, true)
			AudioManager.play_mission_voice("law4_1a", "埃弗里：先去拉斐尔店里换身工人连体服，再去斯潘德货运场站挑起罢工暴乱！")

		"treacherous_swine":
			if pl != null:
				pl.give_weapon("chainsaw", true)
			var roof_ts := Vector3(476.8, 5.0, -30.4)
			_spawn_glow_marker(roof_ts, col, 1.8, 2.4)
			_set_obj("带上电锯前往罪恶角顶层公寓处决出卖交易的叛徒冈萨雷斯", roof_ts, col, true)
			AudioManager.play_mission_voice("col1_1", "科尔特斯：冈萨雷斯出卖了你的码头交易，拿上这把电锯去让他闭嘴。")

		"mall_shootout":
			var mall_meet := Vector3(6.1, 9.1, 937.1)
			_spawn_glow_marker(mall_meet, col, 1.8, 2.4)
			_set_obj("前往华盛顿购物中心二层露台与法国信使皮埃尔接头", mall_meet, col, true)
			AudioManager.play_mission_voice("col2_1", "科尔特斯：去华盛顿购物中心找法国信使皮埃尔，把导弹制导芯片带回游艇。")

		"guardian_angels":
			var garage_gun := Vector3(154.8, 4.2, 1193.6)
			_spawn_glow_marker(garage_gun, col, 1.8, 2.4)
			_set_obj("前往海洋海滩多层停车场取走科尔特斯预留的克鲁格步枪并与兰斯会合", garage_gun, col, true)
			AudioManager.play_mission_voice("col3_1", "科尔特斯：我把一把克鲁格步枪留在了多层停车场，拿上它去保护迪亚兹的交易。")

		"sir_yes_sir":
			var convoy_pos := Vector3(-760.4, 4.3, -101.9)
			if vcw != null:
				vcw.force_load_around(convoy_pos, 220.0)
			var tank_v: VehicleActor = _spawn_veh(spawner, "rhino_tank", convoy_pos, 0.0, "PARKED", Color(0.28, 0.34, 0.22), "convoy_rhino")
			mm.set("_target_vehicle", tank_v)
			var escort_b: VehicleActor = _spawn_veh(spawner, "barracks_ol", convoy_pos + Vector3(0.0, 0.0, -14.0), 0.0, "PARKED", Color(0.28, 0.34, 0.22), "convoy_barracks")
			var escort_p: VehicleActor = _spawn_veh(spawner, "patriot", convoy_pos + Vector3(0.0, 0.0, 12.0), 0.0, "PARKED", Color(0.28, 0.34, 0.22), "convoy_patriot")
			if escort_b != null:
				_rival_vehicles.append(escort_b)
			if escort_p != null:
				_rival_vehicles.append(escort_p)
			mm.get("_target_enemies").clear()
			for ai_s: int in range(6):
				_spawn_foe(spawner, convoy_pos + Vector3(-4.2 if ai_s % 2 == 0 else 4.2, 0.0, -6.0 + float(ai_s / 2) * 6.0), "army", "carbine", 160.0, "convoy_soldier")
			custom_meter = 0.0
			_set_obj("追踪西岛南下军方装甲车队，趁机夺取犀牛主战坦克并赶在自毁程序引爆前驶入罪恶港车库！", convoy_pos, col, false)
			AudioManager.play_mission_voice("col4_1", "科尔特斯：军方车队正在西岛押运犀牛坦克，替我把它抢进罪恶港车库！")

		"all_hands_on_deck":
			var yacht_deck := Vector3(-390.5, 6.2, 1344.2)
			if vcw != null:
				vcw.force_load_around(yacht_deck, 240.0)
			if pl != null:
				pl.teleport_to_world_pos(yacht_deck, 0.0)
				pl.give_weapon("ruger", true)
			_vip_npc = spawner.spawn_npc("gang", yacht_deck + Vector3(-3.0, 0.0, 2.0), "colonel_cortez_yacht")
			if _vip_npc != null:
				if _vip_npc.visuals != null:
					_vip_npc.visuals.setup_style("cortez", 1)
				_vip_npc.max_hp = 500.0
				_vip_npc.hp = 500.0
				_reg_entity(_vip_npc)
			_spawn_ahod_wave(1, spawner)
			GameState.active_mission_meter_label = "CORTEZ"
			GameState.active_mission_meter_ratio = 1.0
			GameState.active_mission_meter_color = Color(0.98, 0.78, 0.24)
			_set_obj("第 1/3 波海湾突围：守住游艇甲板，击沉左右包抄的法国特工快艇！", yacht_deck, col, false)
			AudioManager.play_mission_voice("col5_1", "科尔特斯：法国特工封锁了海湾航道！汤米，守住甲板帮我杀出公海！")

		"death_row":
			custom_meter = 1.0
			GameState.active_mission_meter_label = "LANCE"
			GameState.active_mission_meter_ratio = 1.0
			GameState.active_mission_meter_color = Color(0.32, 0.92, 0.56)
			var junkyard_pos := Vector3(-1240.3, 4.5, -7.5)
			if vcw != null:
				vcw.force_load_around(junkyard_pos, 220.0)
			mm.get("_target_enemies").clear()
			for d_off: Vector3 in [Vector3(-12.0, 0.0, -8.0), Vector3(10.0, 0.0, -8.0), Vector3(-6.0, 0.0, 6.0), Vector3(8.0, 0.0, 6.0), Vector3(0.0, 0.0, 12.0), Vector3(-16.0, 0.0, 2.0)]:
				_spawn_foe(spawner, junkyard_pos + d_off, "diaz", "uzi", 145.0, "junkyard_guard")
			_vip_npc = spawner.spawn_npc("gang", _ground(junkyard_pos + Vector3(0.0, 0.0, 15.0), 0.1), "captured_lance")
			if _vip_npc != null:
				if _vip_npc.visuals != null:
					_vip_npc.visuals.setup_style("lance", 7)
				_vip_npc.max_hp = 350.0
				_vip_npc.hp = 350.0
				_reg_entity(_vip_npc)
			var esc_car: VehicleActor = _spawn_veh(spawner, "trashmaster", junkyard_pos + Vector3(10.0, 0.0, -12.0), 0.0, "PARKED", Color(0.36, 0.52, 0.34), "junkyard_escape")
			mm.set("_target_vehicle", esc_car)
			_set_obj("兰斯生命垂危！赶在生命槽耗尽前杀入小海地废车场机库解救兰斯！", junkyard_pos, col, false)
			AudioManager.play_mission_voice("resc_1", "肯特·保罗：迪亚兹的手下把兰斯绑在小海地废车场机库里拷打，再晚他就没命了！")

		"rub_out":
			if pl != null:
				pl.give_weapon("carbine", true)
			var lance_ro: NpcActor = spawner.spawn_npc("gang", _ground(pl.global_position + Vector3(2.2, 0.0, 1.2), 0.1), "lance_rubout")
			if lance_ro != null:
				if lance_ro.visuals != null:
					lance_ro.visuals.setup_style("lance", 7)
					lance_ro.visuals.set_loadout_visuals("carbine", "", "")
				lance_ro.max_hp = 420.0
				lance_ro.hp = 420.0
				_ally_npcs.append(lance_ro)
				_reg_entity(lance_ro)
			GameState.active_mission_meter_label = "LANCE"
			GameState.active_mission_meter_ratio = 1.0
			GameState.active_mission_meter_color = Color(0.38, 0.92, 0.58)
			var courtyard_ro := Vector3(-354.0, 5.0, 580.6)
			if vcw != null:
				vcw.force_load_around(courtyard_ro, 220.0)
			mm.get("_target_enemies").clear()
			for r_off: Vector3 in [Vector3(-12.0, 0.0, -10.0), Vector3(8.0, 0.0, -12.0), Vector3(-6.0, 0.0, 6.0), Vector3(6.0, 0.0, 4.0), Vector3(-16.0, 0.0, 2.0)]:
				_spawn_foe(spawner, courtyard_ro + r_off, "diaz", "uzi", 145.0, "mansion_guard_ext")
			_set_obj("与兰斯杀穿海星岛豪宅东侧迷宫庭院，突入庄园内厅清剿里卡多·迪亚兹！", courtyard_ro, col, true)
			AudioManager.play_mission_voice("ass_1", "兰斯：拿好这把 M4，汤米！今晚咱们从侧廊攻进庄园，让迪亚兹血债血偿！")

		"spilling_the_beans":
			var malibu_info := Vector3(491.0, 4.4, 77.7)
			_set_obj("前往罪恶角马里布俱乐部找肯特·保罗打听三合会印钞船情报", malibu_info, col, true)
			AudioManager.play_mission_voice("cnt1_1", "欧内斯特：假钞集团的雕版刚运抵港口，先去马里布俱乐部撬开肯特·保罗的嘴！")

		"hit_the_courier":
			var helipad_p := Vector3(-683.1, 5.4, 1567.0)
			if vcw != null:
				vcw.force_load_around(helipad_p, 220.0)
			var heli_c: VehicleActor = _spawn_veh(spawner, "maverick", helipad_p + Vector3(0.0, 0.4, -4.0), 0.0, "PARKED", Color(0.16, 0.22, 0.34), "courier_heli")
			var car_c: VehicleActor = _spawn_veh(spawner, "sentinel", helipad_p + Vector3(8.0, 0.0, 8.0), PI, "PARKED", Color(0.12, 0.12, 0.15), "courier_car")
			if heli_c != null:
				_rival_vehicles.append(heli_c)
			if car_c != null:
				_rival_vehicles.append(car_c)
			mm.get("_target_enemies").clear()
			_vip_npc = _spawn_foe(spawner, helipad_p + Vector3(2.0, 0.0, 2.0), "prostitute", "uzi", 175.0, "female_plate_courier")
			for gi_c: int in range(4):
				_spawn_foe(spawner, helipad_p + Vector3(-6.0 + float(gi_c) * 4.0, 0.0, -2.0 + float(gi_c % 2) * 5.0), "security", "carbine", 145.0, "syndicate_female_guard")
			_set_obj("赶赴罪恶港停机坪截杀假钞雕版女信使与护卫（切勿炸毁雕版手提箱！）", helipad_p, col, false)
			AudioManager.play_mission_voice("cnt2_1", "欧内斯特：女信使的直升机正在罪恶港停机坪降落，干掉她把假钞印版抢回来！")

		"keep_your_friends_close":
			var safe_office := Vector3(-378.5, 19.3, 595.0)
			if vcw != null:
				vcw.force_load_around(safe_office, 220.0)
				if vcw.has_method("set_active_interior"):
					vcw.call("set_active_interior", "int_mansion")
			if pl != null:
				pl.teleport_to_world_pos(safe_office, PI)
				if spawner != null and spawner.has_method("spawn_dropped_weapon_pickup"):
					spawner.call("spawn_dropped_weapon_pickup", "shotgun", 21, safe_office + Vector3(-2.1, -0.1, 1.3))
					spawner.call("spawn_dropped_weapon_pickup", "carbine", 90, safe_office + Vector3(2.1, -0.1, 1.3))
				pl.give_weapon("carbine", true)
				pl.give_weapon("shotgun", false)
			custom_meter = 1.0
			score_pts = 0
			aux_timer = 0.0
			GameState.active_mission_meter_label = "SAFE"
			GameState.active_mission_meter_ratio = 1.0
			GameState.active_mission_meter_color = Color(0.36, 0.96, 0.52)
			mm.get("_target_enemies").clear()
			var wave1_pts: Array[Vector3] = [
				Vector3(-378.4, 18.8, 581.5),
				Vector3(-375.8, 17.6, 576.0),
				Vector3(-381.0, 17.6, 576.0),
				Vector3(-376.5, 13.0, 566.0),
				Vector3(-380.5, 13.0, 566.0),
			]
			for wp_r: Vector3 in wave1_pts:
				_spawn_foe(spawner, wp_r, "forelli", "uzi", 145.0, "forelli_safe_raider")
			_set_obj("第 1/3 阶段：驻守庄园书房保险金库，歼灭冲上大楼梯洗劫现金的弗雷利枪手！", safe_office, col, false)
			AudioManager.play_mission_voice("fin_11a", "汤米：想抢老子的金库？放马过来，今晚谁也别想活着走出这座庄园！")


func _set_objective_rail(txt: String, pos: Vector3, col: Color) -> void:
	_set_obj(txt, pos, col, false)


func _mission_reward(mid: String) -> int:
	if mm != null:
		for row: Dictionary in (mm.get("MISSION_CATALOG") as Array):
			if String(row.get("id", "")) == mid:
				return int(row.get("reward", 2000))
	return 2000


func _count_alive() -> int:
	if mm != null and mm.has_method("_count_alive_targets"):
		return int(mm.call("_count_alive_targets"))
	return 0


func _spawn_autocide_wave(wave_idx: int, spawner: WorldSpawner, col: Color) -> void:
	mm.get("_target_enemies").clear()
	_rival_vehicles.clear()
	var vcw: ViceCityWorld = mm.call("_get_vc_world") if mm != null and mm.has_method("_get_vc_world") else null
	match wave_idx:
		1:
			var p1 := Vector3(186.0, 11.4, 512.0)
			if vcw != null:
				vcw.force_load_around(p1, 180.0)
			_spawn_foe(spawner, p1, "worker", "pistol", 110.0, "autocide_griffin")
			_set_obj("目标 1/5：远程狙杀华盛顿广告牌高架上的迈克·格里芬", p1, col, false)
		2:
			var p2 := Vector3(295.0, 4.5, 195.0)
			if vcw != null:
				vcw.force_load_around(p2, 180.0)
			var sec_v: VehicleActor = _spawn_veh(spawner, "securicar", p2, 0.0, "TRAFFIC", Color(0.18, 0.28, 0.56), "autocide_tanner_van")
			if sec_v != null:
				_rival_vehicles.append(sec_v)
			_set_obj("目标 2/5：拦截并摧毁迪克·坦纳驾驶的装甲运钞车", p2, col, false)
		3:
			var p3 := Vector3(382.0, 4.6, -342.0)
			if vcw != null:
				vcw.force_load_around(p3, 180.0)
			var bob_v: VehicleActor = _spawn_veh(spawner, "bobcat", p3, 0.0, "PARKED", Color(0.56, 0.16, 0.16), "autocide_bobcat")
			if bob_v != null:
				_rival_vehicles.append(bob_v)
			_spawn_foe(spawner, p3 + Vector3(-2.2, 0.0, 1.5), "forelli", "shotgun", 140.0, "autocide_hammond")
			_spawn_foe(spawner, p3 + Vector3(2.2, 0.0, -1.5), "forelli", "uzi", 140.0, "autocide_carter")
			_set_obj("目标 3/5：铲除罪恶角珠宝行外潜伏的哈蒙德与卡特双匪", p3, col, false)
		4:
			var p4 := Vector3(-68.0, -0.22, 615.0)
			if vcw != null:
				vcw.force_load_around(p4, 200.0)
			var boat_k: VehicleActor = _spawn_veh(spawner, "tropic", p4, 0.0, "PARKED", Color(0.94, 0.94, 0.98), "autocide_kong_boat")
			if boat_k != null:
				_rival_vehicles.append(boat_k)
			_spawn_foe(spawner, p4 + Vector3(0.0, 1.6, 0.0), "forelli", "ruger", 135.0, "autocide_kong")
			_set_obj("目标 4/5：击毙华盛顿内海游艇上的尼克·孔或炸沉其游艇", p4, col, false)
		5:
			var p5 := Vector3(145.0, 4.5, 885.0)
			if vcw != null:
				vcw.force_load_around(p5, 180.0)
			var pcj_d: VehicleActor = _spawn_veh(spawner, "pcj_600", p5, 0.0, "TRAFFIC", Color(0.18, 0.72, 0.34), "autocide_dilson_bike")
			if pcj_d != null:
				_rival_vehicles.append(pcj_d)
			_spawn_foe(spawner, p5 + Vector3(0.7, 0.0, 0.0), "forelli", "uzi", 145.0, "autocide_dilson")
			_set_obj("目标 5/5：追杀骑乘高速街车逃窜的查理·迪尔森", p5, col, false)
	GameState.active_mission_counter_label = "TARGETS"
	GameState.active_mission_counter_text = "%d / 5" % (wave_idx - 1)


func update_bespoke(delta: float, pl: PlayerController, spawner: WorldSpawner) -> void:
	if active_mid == "" or pl == null or not is_instance_valid(pl):
		return
	stage_clock += delta
	if sub_stage != _prev_sub_stage:
		var prev_s: int = maxi(1, sub_stage - 1)
		_prev_sub_stage = sub_stage
		AudioManager.play_mission_stage_dialogue(active_mid, "stage_%d" % prev_s)
	if _rc_drop_cd > 0.0:
		_rc_drop_cd = maxf(0.0, _rc_drop_cd - delta)
	if _stadium_pa_cd > 0.0:
		_stadium_pa_cd = maxf(0.0, _stadium_pa_cd - delta)
	var reward: int = _mission_reward(active_mid)

	# ── 1. 海曼纪念体育馆三套独立赛事 ──
	if active_mid == "stadium_hotring":
		var p_car: VehicleActor = mm.get("_target_vehicle") as VehicleActor
		if p_car == null or not is_instance_valid(p_car) or p_car.is_destroyed:
			_fail("热圈赛车已在撞击中损毁退赛")
			return
		GameState.active_mission_meter_ratio = clampf(p_car.hp / maxf(1.0, p_car.max_hp), 0.0, 1.0)
		if p_car.global_position.distance_to(Vector3(-1395.0, 256.2, -1322.5)) < 6.2 and p_car.hp < p_car.max_hp:
			p_car.hp = minf(p_car.max_hp, p_car.hp + 360.0 * delta)
		var total_chks: int = lap_total * 4
		var race_st: Dictionary = _tick_ai_racers(delta, pl.global_position, score_pts, total_chks)
		var cur_pt: Vector3 = _pending_targets[score_pts % 4]
		if pl.global_position.distance_to(cur_pt) < 15.0:
			AudioManager.play_sfx("pickup", -3.2, 1.18)
			score_pts += 1
			if (score_pts % 4) == 0 and _stadium_pa_cd <= 0.0:
				_stadium_pa_cd = 6.5
				AudioManager.play_mission_voice(MissionDialogueCatalog.pick_stadium_pa("hotring", score_pts / 4))
			lap_current = mini(lap_total, 1 + (score_pts / 4))
			if score_pts >= total_chks:
				var rk: int = int(race_st["rank"])
				var hot_sec: int = maxi(1, int(roundf(stage_clock)))
				if GameState.hotring_best_pos <= 0 or rk < GameState.hotring_best_pos:
					GameState.hotring_best_pos = rk
				if rk <= 3:
					if GameState.hotring_best_time_sec <= 0 or hot_sec < GameState.hotring_best_time_sec:
						GameState.hotring_best_time_sec = hot_sec
					var avg_lap: float = float(stage_clock) / float(maxi(1, lap_total))
					if GameState.hotring_best_lap_sec <= 0.01 or avg_lap < GameState.hotring_best_lap_sec:
						GameState.hotring_best_lap_sec = avg_lap
					if not GameState.side_jobs_completed.has("stadium_hotring"):
						GameState.side_jobs_completed.append("stadium_hotring")
					if not GameState.completed_missions.has("hyman_memorial_arena"):
						GameState.completed_missions.append("hyman_memorial_arena")
					var prizes: Array[int] = [5000, 1500, 500]
					_win(prizes[rk - 1])
				else:
					_fail("热圈耐力赛仅获第 %d 名，需进入前 3 名" % rk)
				return
			_set_obj("热圈耐力赛：第 %d/%d 圈 · 当前排名第 %d（绿圈可维修赛车）" % [lap_current, lap_total, int(race_st["rank"])], _pending_targets[score_pts % 4], Color(1.0, 0.42, 0.82), true)
		return

	if active_mid == "stadium_bloodring":
		var b_car: VehicleActor = mm.get("_target_vehicle") as VehicleActor
		if b_car == null or not is_instance_valid(b_car) or b_car.is_destroyed:
			_fail("血环战车已被撞毁淘汰")
			return
		for foe_b: VehicleActor in _rival_vehicles:
			if foe_b == null or not is_instance_valid(foe_b):
				continue
			if foe_b.is_destroyed:
				if not bool(foe_b.get_meta("br_kill_paid", false)):
					foe_b.set_meta("br_kill_paid", true)
					GameState.bloodring_kills += 1
					GameState.add_cash(100, "血环竞技撞毁对手奖励")
					AudioManager.play_sfx("cash", -4.0, 1.12)
				continue
			var to_pl: Vector3 = b_car.global_position - foe_b.global_position
			var yaw_b: float = atan2(-to_pl.x, -to_pl.z)
			foe_b.rotation.y = lerp_angle(foe_b.rotation.y, yaw_b, clampf(delta * 3.4, 0.0, 1.0))
			foe_b.current_speed = move_toward(foe_b.current_speed, 24.0, 14.0 * delta)
			var fwd_b := Vector3(-sin(foe_b.rotation.y), 0.0, -cos(foe_b.rotation.y))
			foe_b.velocity = Vector3(fwd_b.x * foe_b.current_speed, -0.5 if foe_b.is_on_floor() else foe_b.velocity.y - 19.0 * delta, fwd_b.z * foe_b.current_speed)
			foe_b.move_and_slide()
		var cur_bp: Vector3 = _pending_targets[0]
		if pl.global_position.distance_to(cur_bp) < 12.0:
			AudioManager.play_sfx("pickup", -2.8, 1.22)
			if _stadium_pa_cd <= 0.0:
				_stadium_pa_cd = 5.5
				AudioManager.play_mission_voice(MissionDialogueCatalog.pick_stadium_pa("bloodring"))
			var new_t: float = float(mm.get("mission_timer")) + 15.0
			mm.set("mission_timer", new_t)
			if new_t >= float(target_goal):
				var first_br_win: bool = not GameState.side_jobs_completed.has("stadium_bloodring")
				if first_br_win:
					GameState.side_jobs_completed.append("stadium_bloodring")
					if spawner != null and spawner.has_method("_sync_package_reward_vehicles"):
						spawner.call("_sync_package_reward_vehicles")
				if not GameState.completed_missions.has("hyman_memorial_arena"):
					GameState.completed_missions.append("hyman_memorial_arena")
				var br_prize: int = maxi(1, target_goal / 60) * 1000
				GameState.longest_bloodring_sec = maxi(GameState.longest_bloodring_sec, target_goal)
				GameState.bloodring_goal_sec = mini(360, target_goal + 60)
				_win(br_prize)
				return
			var next_bp := Vector3(-1400.0 + randf_range(-74.0, 74.0), 256.2, -1000.0 + randf_range(-56.0, 56.0))
			_pending_targets[0] = next_bp
			_set_obj("血环破坏王：+15 秒！继续抢吃光柱把剩余时间推上 %d 秒！" % target_goal, next_bp, Color(1.0, 0.32, 0.28), true)
		return

	if active_mid == "stadium_dirtring":
		GameState.active_mission_counter_label = "RINGS"
		GameState.active_mission_counter_text = "%d / %d" % [score_pts, target_goal]
		if _pending_targets.is_empty():
			GameState.mission_blips.clear()
			if not GameState.side_jobs_completed.has("stadium_dirtring"):
				GameState.side_jobs_completed.append("stadium_dirtring")
			if not GameState.completed_missions.has("hyman_memorial_arena"):
				GameState.completed_missions.append("hyman_memorial_arena")
			var dr_sec1: int = maxi(1, int(roundf(stage_clock)))
			if GameState.dirtring_best_sec <= 0 or dr_sec1 < GameState.dirtring_best_sec:
				GameState.dirtring_best_sec = dr_sec1
			var dr_prize: int = 50000 if stage_clock < 300.0 else (10000 if stage_clock < 600.0 else 5000)
			_win(dr_prize)
			return
		var hit_dr_idx: int = -1
		for di_r: int in range(_pending_targets.size()):
			if pl.global_position.distance_to(_pending_targets[di_r]) < 7.8:
				hit_dr_idx = di_r
				break
		if hit_dr_idx >= 0:
			AudioManager.play_sfx("pickup", -3.0, 1.2)
			if _stadium_pa_cd <= 0.0:
				_stadium_pa_cd = 5.0
				AudioManager.play_mission_voice(MissionDialogueCatalog.pick_stadium_pa("cheer" if (score_pts % 2 == 0) else "ooh", score_pts))
			_pending_targets.remove_at(hit_dr_idx)
			if hit_dr_idx < _cones.size():
				var rm_c: Node3D = _cones[hit_dr_idx]
				_cones.remove_at(hit_dr_idx)
				if rm_c != null and is_instance_valid(rm_c):
					rm_c.queue_free()
			score_pts += 1
			_sync_multi_blips(_pending_targets, Color(0.98, 0.78, 0.24))
			if _pending_targets.is_empty():
				GameState.mission_blips.clear()
				if not GameState.side_jobs_completed.has("stadium_dirtring"):
					GameState.side_jobs_completed.append("stadium_dirtring")
				if not GameState.completed_missions.has("hyman_memorial_arena"):
					GameState.completed_missions.append("hyman_memorial_arena")
				var dr_sec2: int = maxi(1, int(roundf(stage_clock)))
				if GameState.dirtring_best_sec <= 0 or dr_sec2 < GameState.dirtring_best_sec:
					GameState.dirtring_best_sec = dr_sec2
				var dr_prize2: int = 50000 if stage_clock < 300.0 else (10000 if stage_clock < 600.0 else 5000)
				_win(dr_prize2)
			else:
				_set_obj("泥地摩托障碍赛：已收集 %d/%d 处特技光环（耗时 %ds）" % [score_pts, target_goal, int(stage_clock)], _pending_targets[0], Color(0.98, 0.78, 0.24), false)
		return

	# ── 2. 室内三轮人形滑轨与立体巷战靶场 ──
	if active_mid in ["the_shootist", "rifle_range_challenge"]:
		_tick_range_lanes(delta)
		var p_idx_r: int = WeaponSystem.find_index("pistol")
		if p_idx_r > 0 and pl.weapon_index != p_idx_r:
			pl._equip_weapon(p_idx_r)
		var ammo_left: int = _get_range_pistol_ammo(pl)
		var rem_t: float = float(mm.get("mission_timer"))
		if active_mid == "rifle_range_challenge":
			GameState.rifle_range_best_score = maxi(GameState.rifle_range_best_score, score_pts)
			if score_pts >= target_goal:
				GameState.fast_reload_unlocked = true
				if (ammo_left <= 0 and not pl.is_reloading) or rem_t <= 0.8:
					pl.teleport_to_world_pos(Vector3(-664.58, 4.12, -1233.74), PI * 0.5)
					_win(reward)
			elif (ammo_left <= 0 and not pl.is_reloading) or rem_t <= 0.8:
				pl.teleport_to_world_pos(Vector3(-664.58, 4.12, -1233.74), PI * 0.5)
				_fail("100 发靶场手枪弹药或时间已耗尽，总分未达到 45 分！")
			return
		if sub_stage == 1 and (rem_t <= 1.2 or (ammo_left <= 0 and not pl.is_reloading)):
			sub_stage = 2
			mm.set("mission_timer", 55.0)
			pl.teleport_to_world_pos(Vector3(-664.73, 4.12, -1269.09), PI * 0.5)
			_grant_exact_range_pistol(pl, 100)
			_build_range_lanes(2)
			_set_obj("第 2/3 轮街巷持枪人形靶：瞄准微缩街景门面与二楼窗口探出的 6 具持枪靶！", Vector3(-683.2, 5.2, -1273.5), Color(0.98, 0.78, 0.24), false)
			AudioManager.play_mission_voice("bnk2_2", "菲尔·卡西迪：干得不赖！进第 2 轮库房街巷靶位，盯紧高低窗户！")
		elif sub_stage == 2 and (rem_t <= 1.2 or (ammo_left <= 0 and not pl.is_reloading)):
			sub_stage = 3
			mm.set("mission_timer", 55.0)
			pl.teleport_to_world_pos(Vector3(-677.75, 4.12, -1272.03), 0.0)
			_grant_exact_range_pistol(pl, 100)
			_build_range_lanes(3)
			_set_obj("第 3/3 轮远距屋顶与巷道靶：击倒远处屋顶与深巷探出的 7 具持枪靶，把总分冲上 60 分！", Vector3(-678.2, 5.8, -1288.0), Color(0.98, 0.78, 0.24), false)
			AudioManager.play_mission_voice("bnk2_3", "菲尔·卡西迪：最后一轮高台远靶！拿出真本事把总分推过 60 分！")
		elif sub_stage == 3:
			GameState.rifle_range_best_score = maxi(GameState.rifle_range_best_score, score_pts)
			if (rem_t <= 0.8 or (ammo_left <= 0 and not pl.is_reloading)):
				pl.teleport_to_world_pos(Vector3(-664.58, 4.12, -1233.74), PI * 0.5)
				if score_pts >= target_goal:
					AudioManager.play_mission_voice("bnk2_5", "菲尔·卡西迪：好枪法，兄弟！这票银行大买卖算我一个！")
					_win(reward)
				else:
					_fail("三轮靶场测试结束，累计得分 %d 未满 60 分！" % score_pts)
			elif score_pts >= target_goal + 15:
				pl.teleport_to_world_pos(Vector3(-664.58, 4.12, -1233.74), PI * 0.5)
				AudioManager.play_mission_voice("bnk2_5", "菲尔·卡西迪：好枪法，兄弟！这票银行大买卖算我一个！")
				_win(reward)
		return

	# ── 3. Top Fun 厢车遥控系列 (RC Goblin / RC Baron / RC Bandit / RC Raider) ──
	if active_mid == "demolition_man":
		if sub_stage == 1:
			if _rc_host_van == null or not is_instance_valid(_rc_host_van) or _rc_host_van.is_destroyed:
				_fail("Top Fun 遥控工程厢车已被损毁")
				return
			if pl.current_vehicle == _rc_host_van:
				sub_stage = 2
				var ret_p: Vector3 = _rc_host_van.global_position + Vector3(-2.4, 0.1, 0.0)
				_rc_unit = _spawn_veh(spawner, "rc_goblin", Vector3(231.0, 6.0, -206.0), deg_to_rad(90.0), "PARKED", Color(0.96, 0.32, 0.22), "demo_rc_goblin")
				pl.enter_rc_remote_vehicle(_rc_unit, ret_p, deg_to_rad(90.0))
				_set_obj("操控 RC Goblin 飞抵厢车旁绿圈抓起第 1 颗定时炸药（首次抓弹后才开始 7 分钟倒计时）", Vector3(231.0, 5.0, -206.0), Color(0.28, 0.95, 0.54), true)
				GameState.show_subtitle("遥控终端：靠近厢车旁炸药桶自动挂载，飞到工地红圈油桶上方按【左键/空格】投弹！", 6.0)
		elif sub_stage == 2:
			if _rc_unit == null or not is_instance_valid(_rc_unit) or _rc_unit.is_destroyed or not GameState.rc_remote_active:
				_fail("RC Goblin 遥控直升机已被击毁")
				return
			var pickup_p := Vector3(231.0, 5.2, -206.0)
			if not _rc_carrying_bomb:
				if _rc_unit.global_position.distance_to(pickup_p) < 4.5:
					_attach_rc_bomb_visual(_rc_unit, true)
					AudioManager.play_sfx("pickup", -3.0, 1.1)
					if float(mm.get("mission_timer")) < 0.0:
						mm.set("mission_timer", 420.0)
					_sync_multi_blips(_pending_targets, Color(1.0, 0.36, 0.22))
					_set_obj("已挂载炸药！可按任意顺序飞往工地任意楼层红圈油桶投弹 (%d/4)" % score_pts, _pending_targets[0], Color(1.0, 0.36, 0.22), false)
			else:
				var near_any_barrel: bool = false
				for bp_chk: Vector3 in _pending_targets:
					if _rc_unit.global_position.distance_to(bp_chk) < 3.6:
						near_any_barrel = true
						break
				var drop_want: bool = Input.is_action_just_pressed("fire") or Input.is_key_pressed(KEY_SPACE) or near_any_barrel
				if drop_want:
					for bi: int in range(_pending_targets.size()):
						if _rc_unit.global_position.distance_to(_pending_targets[bi]) < 5.5:
							var planted_p: Vector3 = _pending_targets[bi]
							_pending_targets.remove_at(bi)
							_attach_rc_bomb_visual(_rc_unit, false)
							score_pts += 1
							AudioManager.play_sfx("pickup", -2.5, 1.25)
							WeaponSystem.spawn_explosion(get_parent(), planted_p, 4.5, 140.0, null)
							_sync_multi_blips(_pending_targets, Color(1.0, 0.36, 0.22))
							if _pending_targets.is_empty():
								GameState.mission_blips.clear()
								pl.end_rc_remote_session()
								var vcw_d: ViceCityWorld = mm.call("_get_vc_world") if mm.has_method("_get_vc_world") else null
								if not GameState.completed_missions.has("demolition_man"):
									GameState.completed_missions.append("demolition_man")
								if vcw_d != null and vcw_d.has_method("_sync_all_dynamic_landmarks"):
									vcw_d.call("_sync_all_dynamic_landmarks")
								_win(reward)
								return
							_set_obj("炸药安放成功 (%d/4)！飞回 Top Fun 厢车旁绿圈挂载下一颗炸药" % score_pts, pickup_p, Color(0.28, 0.95, 0.54), true)
							break
		return

	if active_mid == "bombs_away":
		if sub_stage == 1:
			if _rc_host_van == null or not is_instance_valid(_rc_host_van) or _rc_host_van.is_destroyed:
				_fail("Top Fun 遥控厢车已损毁")
				return
			if pl.current_vehicle == _rc_host_van:
				sub_stage = 2
				var ret_ba: Vector3 = _rc_host_van.global_position + Vector3(2.4, 0.1, 0.0)
				_rc_unit = _spawn_veh(spawner, "rc_baron", Vector3(-752.0, 9.0, -142.0), deg_to_rad(-135.0), "PARKED", Color(0.92, 0.24, 0.20), "bombs_rc_baron")
				if _rc_unit != null:
					_rc_unit._fw_speed = 21.0
					_rc_unit.current_speed = 21.0
				pl.enter_rc_remote_vehicle(_rc_unit, ret_ba, 0.0)
				_set_obj("操控 RC Baron 飞抵海星岛泊位，按【左键】投弹炸沉全部古巴快艇与逃跑车辆！", Vector3(-455.0, 8.0, 465.0), Color(0.92, 0.42, 0.98), false)
				GameState.show_subtitle("遥控提示：W/S 控制油门，方向键/A/D 控制俯仰横滚，按【鼠标左键】向下方投掷航弹！", 6.0)
		elif sub_stage == 2:
			if _rc_unit == null or not is_instance_valid(_rc_unit) or _rc_unit.is_destroyed or not GameState.rc_remote_active:
				_fail("RC Baron 遥控轰炸机已坠毁")
				return
			if Input.is_action_just_pressed("fire") and _rc_drop_cd <= 0.0:
				_rc_drop_cd = 0.65
				var drop_p: Vector3 = _ground(_rc_unit.global_position, 0.2)
				if GameState.is_water_xz(drop_p.x, drop_p.z):
					drop_p.y = 0.0
				WeaponSystem.spawn_explosion(get_parent(), drop_p, 11.5, 380.0, pl)
			var boats_left: int = 0
			var focus_p := Vector3(-455.0, 2.0, 465.0)
			for rv_b: VehicleActor in _rival_vehicles:
				if rv_b != null and is_instance_valid(rv_b) and not rv_b.is_destroyed:
					boats_left += 1
					focus_p = rv_b.global_position
			GameState.active_mission_counter_label = "BOATS"
			GameState.active_mission_counter_text = "%d LEFT" % boats_left
			GameState.set_gps_target(focus_p, "古巴快艇目标", Color(0.62, 0.38, 0.98))
			if boats_left == 0 and _count_alive() == 0:
				pl.end_rc_remote_session()
				_win(reward)
		return

	if active_mid in ["top_fun_rc_challenge", "top_fun_rc_baron", "top_fun_rc_raider"]:
		if sub_stage == 1:
			if _rc_host_van == null or not is_instance_valid(_rc_host_van) or _rc_host_van.is_destroyed:
				_fail("Top Fun 遥控竞技厢车已损毁")
				return
			if pl.current_vehicle == _rc_host_van:
				sub_stage = 2
				var ret_tf: Vector3 = _rc_host_van.global_position + Vector3(2.4, 0.2, 0.0)
				if active_mid == "top_fun_rc_challenge":
					var sp_rc1 := Vector3(740.8, 5.0, -721.6)
					_rc_unit = _spawn_veh(spawner, "rc_bandit", sp_rc1, deg_to_rad(320.0), "PARKED", Color(0.96, 0.24, 0.24), "player_rc_bandit")
					pl.enter_rc_remote_vehicle(_rc_unit, ret_tf, 0.0)
					var m1: Array[String] = ["rc_bandit", "rc_bandit", "rc_bandit"]
					_spawn_ai_racers(spawner, sp_rc1, _pending_targets, m1, 18.5, 2)
					_set_obj("沙滩遥控赛车：击败 3 辆对手 RC Bandit 率先跑完 2 圈赛道！", _pending_targets[0], Color(0.96, 0.88, 0.26), true)
				elif active_mid == "top_fun_rc_baron":
					var sp_rc2 := Vector3(316.0, 21.2, -1238.3)
					_rc_unit = _spawn_veh(spawner, "rc_baron", sp_rc2, 0.0, "PARKED", Color(0.96, 0.26, 0.20), "player_rc_baron")
					if _rc_unit != null:
						_rc_unit._fw_speed = 21.0
						_rc_unit.current_speed = 21.0
					pl.enter_rc_remote_vehicle(_rc_unit, ret_tf, 0.0)
					var m2: Array[String] = ["rc_baron", "rc_baron", "rc_baron"]
					_spawn_ai_racers(spawner, sp_rc2, _pending_targets, m2, 22.0, 1)
					_set_obj("遥控双翼机竞速：击败 3 架对手 RC Baron 率先飞抵大洋海滩终点！", _pending_targets[0], Color(0.96, 0.88, 0.26), true)
				else:
					var sp_rc3 := Vector3(-1237.8, 13.3, 1227.2)
					_rc_unit = _spawn_veh(spawner, "rc_raider", sp_rc3, 0.0, "PARKED", Color(0.24, 0.78, 0.96), "player_rc_raider")
					pl.enter_rc_remote_vehicle(_rc_unit, ret_tf, 0.0)
					GameState.active_mission_counter_label = "GATES"
					GameState.active_mission_counter_text = "0 / 20"
					_set_obj("操控 RC Raider 遥控直升机穿过全部 20 处机场停机坪光环 (0/20)", _pending_targets[0], Color(0.96, 0.88, 0.26), true)
		elif sub_stage == 2:
			if _rc_unit == null or not is_instance_valid(_rc_unit) or _rc_unit.is_destroyed or not GameState.rc_remote_active:
				_fail("遥控载具已损毁")
				return
			if active_mid == "top_fun_rc_raider":
				if _rc_unit.global_position.distance_to(_pending_targets[0]) < 8.5:
					AudioManager.play_sfx("pickup", -3.0, 1.2)
					_pending_targets.remove_at(0)
					score_pts += 1
					GameState.active_mission_counter_text = "%d / %d" % [score_pts, target_goal]
					if _pending_targets.is_empty():
						var rc_s0: int = maxi(1, int(roundf(stage_clock)))
						var prev_rc0: int = int(GameState.rc_race_best_sec.get(active_mid, 0))
						if prev_rc0 <= 0 or rc_s0 < prev_rc0:
							GameState.rc_race_best_sec[active_mid] = rc_s0
						pl.end_rc_remote_session()
						_win(reward)
					else:
						_set_obj("操控 RC Raider 穿过剩余检查点 (%d/%d)" % [score_pts, target_goal], _pending_targets[0], Color(0.96, 0.88, 0.26), true)
			else:
				var tot_rc: int = _pending_targets.size() * lap_total
				var rc_st: Dictionary = _tick_ai_racers(delta, _rc_unit.global_position, score_pts, tot_rc)
				var cur_rc_p: Vector3 = _pending_targets[score_pts % _pending_targets.size()]
				var rad_rc: float = 17.5 if active_mid == "top_fun_rc_baron" else 9.5
				if _rc_unit.global_position.distance_to(cur_rc_p) < rad_rc:
					AudioManager.play_sfx("pickup", -3.0, 1.2)
					score_pts += 1
					if score_pts >= tot_rc:
						pl.end_rc_remote_session()
						if int(rc_st["rank"]) == 1:
							var rc_s1: int = maxi(1, int(roundf(stage_clock)))
							var prev_rc1: int = int(GameState.rc_race_best_sec.get(active_mid, 0))
							if prev_rc1 <= 0 or rc_s1 < prev_rc1:
								GameState.rc_race_best_sec[active_mid] = rc_s1
							_win(reward)
						else:
							_fail("遥控竞速仅获第 %d 名，需夺得第 1 名" % int(rc_st["rank"]))
						return
					_set_obj("遥控竞速进行中：当前排名第 %d/%d（冲向下个赛段）" % [int(rc_st["rank"]), int(rc_st["total"])], _pending_targets[score_pts % _pending_targets.size()], Color(0.96, 0.88, 0.26), true)
		return

	# ── 4. 街头 AI 赛车对抗 (The Driver / Alloy Wheels of Steel / Sunshine Races 1..6) ──
	if active_mid in ["the_driver", "alloy_wheels_of_steel", "sunshine_race_1", "sunshine_race_2", "sunshine_race_3", "sunshine_race_4", "sunshine_race_5", "sunshine_street_race"]:
		if active_mid == "alloy_wheels_of_steel" and sub_stage == 1:
			if pl.current_vehicle != null and pl.current_vehicle.vehicle_type in ["angel", "freeway"]:
				sub_stage = 2
				GameState.show_subtitle("米奇·贝克：好车！三、二、一——拧满油门冲！", 4.5)
			else:
				return
		if active_mid.begins_with("sunshine_") and sub_stage == 1:
			var grid_p: Vector3 = RACE_AND_CHOPPER_CONFIGS[active_mid]["veh_pos"] as Vector3
			var sr_idx_t: int = (int(active_mid.right(1)) - 1) if active_mid != "sunshine_street_race" else 5
			var sr_tbl_t: Array = _get_street_races()
			if sr_idx_t >= 0 and sr_idx_t < sr_tbl_t.size():
				var psa: Array = (sr_tbl_t[sr_idx_t] as Dictionary).get("player_start", []) as Array
				if psa.size() >= 3:
					grid_p = Vector3(float(psa[0]), float(psa[1]), float(psa[2]))
			if pl.current_vehicle != null and pl.current_vehicle.domain == "land" and pl.global_position.distance_to(grid_p) < 12.0:
				sub_stage = 2
				stage_clock = 0.0
				_set_obj("正式发车！击败 3 辆对手超跑率先冲过 %d 处检查点夺取 $%d 头奖！" % [_pending_targets.size(), int(RACE_AND_CHOPPER_CONFIGS[active_mid].get("reward", reward))], _pending_targets[0], Color(1.0, 0.56, 0.22), true)
			else:
				return
		var tot_sr: int = _pending_targets.size()
		var sr_st: Dictionary = _tick_ai_racers(delta, pl.global_position, score_pts, tot_sr)
		if bool(sr_st["any_finished"]) and active_mid == "the_driver":
			_fail("希拉里·金已抢先冲过马里布终点线！")
			return
		var nxt_sr: Vector3 = _pending_targets[score_pts]
		if pl.global_position.distance_to(nxt_sr) < 14.5:
			AudioManager.play_sfx("pickup", -3.0, 1.18)
			score_pts += 1
			if score_pts >= tot_sr:
				if int(sr_st["rank"]) == 1:
					if active_mid.begins_with("sunshine_"):
						var sr_sec: int = maxi(1, int(ceil(stage_clock)))
						var prev_sr: int = int(GameState.street_race_best_sec.get(active_mid, 0))
						if prev_sr <= 0 or sr_sec < prev_sr:
							GameState.street_race_best_sec[active_mid] = sr_sec
					GameState.clear_wanted(false)
					_win(reward)
				else:
					_fail("街头赛事仅获第 %d 名，必须夺得第 1 名才能获胜！" % int(sr_st["rank"]))
				return
			_set_obj("街头竞速：当前第 %d/%d 名 · 剩余 %d 处检查点" % [int(sr_st["rank"]), int(sr_st["total"]), tot_sr - score_pts], _pending_targets[score_pts], Color(1.0, 0.56, 0.22), true)
		return

	# ── 5. 轨道射击任务 (Phnom Penh '86 / Supply & Demand / Naval Engagement) ──
	if active_mid == "phnom_penh_86":
		if sub_stage == 1:
			_tick_rail_carrier(delta, true)
			var alive_pp: int = _count_alive()
			GameState.active_mission_objective = "直升机舱门 M60 轨道扫射：肃清虾岛豪宅鲨鱼帮 (%d/%d)" % [target_goal - alive_pp, target_goal]
			if alive_pp == 0:
				sub_stage = 2
				GameState.rail_shooter_active = false
				GameState.rail_carrier_node = null
				pl.collision_layer = 2
				if mm != null and mm.has_method("play_mid_mission_cutscene_if_interactive"):
					mm.call("play_mid_mission_cutscene_if_interactive", "cok_2b")
				var drop_roof := Vector3(17.90, 5.2, -1026.0)
				pl.teleport_to_world_pos(drop_roof, PI)
				var loot_pp: Vector3 = _ground(Vector3(17.90, 4.50, -1035.50), 0.14)
				if mm.has_method("_spawn_briefcase"):
					mm.call("_spawn_briefcase", loot_pp)
				_set_obj("外围枪手已肃清！冲入豪宅夺回货款手提箱，兰斯将在空中掩护接应", loot_pp, Color(0.98, 0.42, 0.22), true)
				AudioManager.play_mission_voice("cok2_13", "兰斯：干得漂亮！我把你放下去拿手提箱，我在上面掩护你！")
		elif sub_stage == 2:
			var bc: Node3D = mm.get("_briefcase_node") as Node3D
			if bc != null and is_instance_valid(bc) and pl.global_position.distance_to(bc.global_position) < 4.2:
				_win(reward)
		return

	if active_mid == "supply_and_demand":
		var sq_v: VehicleActor = mm.get("_target_vehicle") as VehicleActor
		if sq_v == null or not is_instance_valid(sq_v) or sq_v.is_destroyed:
			_fail("走私快艇已被摧毁")
			return
		if sub_stage == 1:
			var sd_st: Dictionary = _tick_ai_racers(delta, pl.global_position, score_pts, _pending_targets.size())
			if bool(sd_st["any_finished"]):
				_fail("竞争走私快艇已抢先一步截走了游艇上的货物！")
				return
			if pl.global_position.distance_to(_pending_targets[score_pts]) < 18.0:
				AudioManager.play_sfx("pickup", -3.0, 1.15)
				score_pts += 1
				if score_pts >= _pending_targets.size():
					sub_stage = 2
					mm.set("mission_timer", -1.0)
					_ai_racers.clear()
					var ret_path: Array[Vector3] = [
						Vector3(-65.0, -0.22, 110.0), Vector3(-185.0, -0.22, 340.0),
						Vector3(-295.0, -0.22, 540.0), Vector3(-378.5, -0.22, 658.0),
					]
					_start_rail_carrier(pl, sq_v, ret_path, 22.0, Vector3(0.0, 0.85, 0.95), "ruger")
					mm.get("_target_enemies").clear()
					for bi_s: int in range(3):
						var chase_b: VehicleActor = _spawn_veh(spawner, "speeder", sq_v.global_position + Vector3(-14.0 + float(bi_s) * 14.0, 0.0, -24.0), 0.0, "PARKED", Color(0.24, 0.28, 0.34), "sd_pursuit_boat_%d" % bi_s)
						if chase_b != null:
							_rival_vehicles.append(chase_b)
							_spawn_foe(spawner, chase_b.global_position + Vector3(0.0, 0.8, 0.0), "sharks", "uzi", 115.0, "sd_boat_gunner")
					var atk_heli: VehicleActor = _spawn_veh(spawner, "sparrow", sq_v.global_position + Vector3(18.0, 16.0, 32.0), PI, "PARKED", Color(0.86, 0.24, 0.22), "sd_pursuit_heli")
					if atk_heli != null:
						_rival_vehicles.append(atk_heli)
					_set_objective_rail("货物到手！兰斯驾船返航，站稳甲板击退追击快艇与武装直升机！", Vector3(-378.5, 1.0, 658.0), Color(0.98, 0.42, 0.22))
					GameState.show_subtitle("兰斯：货抢到手了！换我来掌舵冲回豪宅，汤米，把追上来的快艇和直升机全打爆！", 6.0)
				else:
					_set_obj("快艇抢货竞速：当前第 %d 名 · 冲向下个航标" % int(sd_st["rank"]), _pending_targets[score_pts], Color(0.98, 0.42, 0.22), true)
		elif sub_stage == 2:
			var arrived: bool = _tick_rail_carrier(delta, false)
			for i_rv: int in range(_rival_vehicles.size()):
				var rv_s: VehicleActor = _rival_vehicles[i_rv]
				if rv_s != null and is_instance_valid(rv_s) and not rv_s.is_destroyed:
					var offset_s := Vector3(-12.0 + float(i_rv) * 10.0, 14.0 if rv_s.domain == "air" else 0.0, -18.0)
					rv_s.global_position = rv_s.global_position.lerp(sq_v.global_position + offset_s, clampf(delta * 1.4, 0.0, 1.0))
					rv_s.rotation.y = sq_v.rotation.y
			if arrived:
				_win(reward)
		return

	if active_mid == "naval_engagement":
		if sub_stage == 1:
			var docked: bool = _tick_rail_carrier(delta, false)
			var alive_ne: int = _count_alive()
			if docked or alive_ne == 0:
				sub_stage = 2
				GameState.rail_shooter_active = false
				GameState.rail_carrier_node = null
				pl.collision_layer = 2
				if _rail_carrier != null and is_instance_valid(_rail_carrier):
					WeaponSystem.spawn_explosion(get_parent(), _rail_carrier.global_position + Vector3(0.0, 0.8, 0.0), 7.5, 180.0, null)
					_rail_carrier.apply_damage(9999.0, _rail_carrier.global_position, null)
				pl.teleport_to_world_pos(Vector3(-378.5, 3.2, 646.0), PI)
				_pending_targets = [
					Vector3(-374.0, 3.2, 638.0),
					Vector3(-384.0, 3.2, 634.0),
					Vector3(-378.5, 4.5, 622.0),
				]
				if mm.has_method("_spawn_briefcase"):
					mm.call("_spawn_briefcase", _ground(_pending_targets[0], 0.14))
				GameState.ensure_min_wanted_stars(4, 150.0, "海星岛码头黑帮火并", pl.global_position, true)
				_set_obj("里科的快艇被炸毁了！登岸夺取全部 3 只白粉手提箱 (0/3)", _pending_targets[0], Color(0.98, 0.48, 0.18), true)
				GameState.show_subtitle("汤米：该死，里科连人带船被炸上天了！先把岸上的货抢到手再找车撤！", 5.5)
		elif sub_stage == 2:
			if pl.global_position.distance_to(_pending_targets[0]) < 4.2:
				AudioManager.play_sfx("pickup", -3.0, 1.18)
				_pending_targets.remove_at(0)
				score_pts += 1
				if _pending_targets.is_empty():
					sub_stage = 3
					_set_obj("3 只货箱全部到手！突破四星追捕撤回小哈瓦那罗宾娜咖啡馆", Vector3(-1168.5, 4.9, 616.2), Color(0.98, 0.48, 0.18), true)
				else:
					if mm.has_method("_spawn_briefcase"):
						mm.call("_spawn_briefcase", _ground(_pending_targets[0], 0.14))
					_set_obj("继续夺取剩余货箱 (%d/3)" % score_pts, _pending_targets[0], Color(0.98, 0.48, 0.18), true)
		elif sub_stage == 3:
			if Vector2(pl.global_position.x - (-1168.5), pl.global_position.z - 616.2).length() < 11.0:
				GameState.clear_wanted(false)
				_win(reward)
		return

	# ── 6. 仪表槽与特技挑战任务 (Chaos / Boomshine / Dildo Dodo / Cone Crazy / PCJ / Dirt / Boat / Chopper / Spotlight) ──
	if active_mid == "messing_with_the_man":
		var cur_score_k: int = GameState.total_kills + (GameState.road_vehicles_destroyed + GameState.boats_destroyed + GameState.aircraft_destroyed) * 4
		var diff_k: int = maxi(0, cur_score_k - _chaos_prev_kills)
		_chaos_prev_kills = cur_score_k
		if diff_k > 0:
			custom_meter = minf(100.0, custom_meter + float(diff_k) * 8.5)
		if pl.fire_cooldown > 0.0:
			custom_meter = minf(100.0, custom_meter + delta * 5.2)
		GameState.active_mission_meter_ratio = clampf(custom_meter / 100.0, 0.0, 1.0)
		if custom_meter >= 100.0:
			_win(reward)
		return

	if active_mid == "boomshine_saigon":
		var pat_b: VehicleActor = mm.get("_target_vehicle") as VehicleActor
		if pat_b == null or not is_instance_valid(pat_b) or pat_b.is_destroyed:
			_fail("护送菲尔的越野车已被损毁")
			return
		custom_meter = maxf(0.0, custom_meter - delta * 0.95)
		GameState.active_mission_meter_ratio = clampf(custom_meter / 100.0, 0.0, 1.0)
		if custom_meter <= 0.0:
			_fail("菲尔因伤势过重失血休克")
			return
		if sub_stage == 1:
			if pl.global_position.distance_to(_pending_targets[0]) < 14.0:
				sub_stage = 2
				_set_obj("菲尔拒绝进大医院！火速改道送往小海地前军医私人诊所", _pending_targets[1], Color(0.56, 0.84, 0.32), true)
				GameState.show_subtitle("菲尔：别停大医院！里头全是条子和越战宪兵！送我去小海地老军医那儿！", 6.0)
		elif sub_stage == 2:
			if pl.global_position.distance_to(_pending_targets[1]) < 13.0:
				_win(reward)
		return

	if active_mid == "dildo_dodo":
		var sk_v: VehicleActor = mm.get("_target_vehicle") as VehicleActor
		if sk_v == null or not is_instance_valid(sk_v) or sk_v.is_destroyed:
			_fail("水上飞机已坠毁")
			return
		if sub_stage == 1:
			if pl.current_vehicle == sk_v:
				sub_stage = 2
				GameState.active_mission_meter_label = "FUEL"
				GameState.active_mission_meter_ratio = 1.0
				GameState.active_mission_meter_color = Color(0.98, 0.72, 0.22)
				GameState.active_mission_counter_label = "DROPS"
				GameState.active_mission_counter_text = "0 / %d" % target_goal
				var blue_blips: Array[Vector3] = []
				for pd0: Dictionary in _dodo_pairs:
					if not bool(pd0["done"]):
						(pd0["blue_node"] as MeshInstance3D).visible = true
						(pd0["red_node"] as MeshInstance3D).visible = false
						blue_blips.append(pd0["blue"] as Vector3)
				_sync_multi_blips(blue_blips, Color(0.24, 0.62, 1.0))
				_set_obj("飞入任意一处【蓝色高空光环】开始抛撒传单 (0/%d)" % target_goal, blue_blips[0], Color(0.24, 0.62, 1.0), false)
		elif sub_stage == 2:
			custom_meter = maxf(0.0, custom_meter - delta * 0.36)
			GameState.active_mission_meter_ratio = clampf(custom_meter / 100.0, 0.0, 1.0)
			if custom_meter <= 0.0:
				_fail("水上飞机燃油已耗尽！")
				return
			if _dodo_active_pair < 0:
				for pi_chk: int in range(_dodo_pairs.size()):
					var pd_b: Dictionary = _dodo_pairs[pi_chk]
					if bool(pd_b["done"]):
						continue
					if pl.global_position.distance_to(pd_b["blue"] as Vector3) < 22.0:
						_dodo_active_pair = pi_chk
						AudioManager.play_sfx("pickup", -3.0, 1.12)
						if _dodo_flyer_fx != null and is_instance_valid(_dodo_flyer_fx):
							_dodo_flyer_fx.emitting = true
						for pi_h: int in range(_dodo_pairs.size()):
							(_dodo_pairs[pi_h]["blue_node"] as MeshInstance3D).visible = false
							(_dodo_pairs[pi_h]["red_node"] as MeshInstance3D).visible = (pi_h == pi_chk)
						var red_t: Vector3 = pd_b["red"] as Vector3
						GameState.mission_blips.clear()
						_set_obj("正在抛撒传单！沿街区飞抵前方【红色终点光环】完成该航段 (%d/%d)" % [score_pts, target_goal], red_t, Color(1.0, 0.24, 0.28), false)
						break
			else:
				var pd_act: Dictionary = _dodo_pairs[_dodo_active_pair]
				var red_goal: Vector3 = pd_act["red"] as Vector3
				if pl.global_position.distance_to(red_goal) < 22.0:
					AudioManager.play_sfx("pickup", -2.5, 1.24)
					pd_act["done"] = true
					(pd_act["red_node"] as MeshInstance3D).visible = false
					_dodo_active_pair = -1
					if _dodo_flyer_fx != null and is_instance_valid(_dodo_flyer_fx):
						_dodo_flyer_fx.emitting = false
					score_pts += 1
					GameState.active_mission_counter_text = "%d / %d" % [score_pts, target_goal]
					var rem_blues: Array[Vector3] = []
					for pd_r: Dictionary in _dodo_pairs:
						if not bool(pd_r["done"]):
							(pd_r["blue_node"] as MeshInstance3D).visible = true
							rem_blues.append(pd_r["blue"] as Vector3)
					if rem_blues.is_empty():
						GameState.mission_blips.clear()
						_win(reward)
					else:
						_sync_multi_blips(rem_blues, Color(0.24, 0.62, 1.0))
						_set_obj("航段传单投放完成！飞往下一处【蓝色起点光环】 (%d/%d)" % [score_pts, target_goal], rem_blues[0], Color(0.24, 0.62, 1.0), false)
		return

	if active_mid == "cone_crazy":
		var stal_c: VehicleActor = mm.get("_target_vehicle") as VehicleActor
		if stal_c != null and is_instance_valid(stal_c) and _check_any_cone_hit(stal_c):
			GameState.active_mission_counter_text = "BROKEN"
			_fail("撞倒了交通雪糕筒，穿桩挑战失败！")
			return
		if pl.current_vehicle != null and _check_any_cone_hit(pl.current_vehicle):
			GameState.active_mission_counter_text = "BROKEN"
			_fail("撞倒了交通雪糕筒，穿桩挑战失败！")
			return
		if pl.global_position.distance_to(_pending_targets[0]) < 4.6:
			AudioManager.play_sfx("pickup", -2.8, 1.22)
			if score_pts == 0:
				aux_timer = 0.0
			_pending_targets.remove_at(0)
			score_pts += 1
			var cur_tm: float = float(mm.get("mission_timer"))
			mm.set("mission_timer", 12.0 if cur_tm < 0.0 else cur_tm + 12.0)
			if score_pts > 1:
				aux_timer += 0.0
			if _pending_targets.is_empty():
				var elapsed_whole: int = maxi(1, int(ceil(stage_clock)))
				var cc_payout: int = 200
				if elapsed_whole < GameState.cone_crazy_best_sec:
					GameState.cone_crazy_best_sec = elapsed_whole
					cc_payout = 200 * (1 << mini(12, GameState.cone_crazy_records_count))
					GameState.cone_crazy_records_count += 1
				_win(cc_payout)
			else:
				_set_obj("完美穿桩 (+12s)！继续小心绕开雪糕筒吃下剩余光圈 (%d/%d)" % [score_pts, target_goal], _pending_targets[0], Color(0.36, 0.92, 0.44), true)
		return

	if active_mid == "pcj_playground":
		if pl.current_vehicle == null or not pl.current_vehicle.has_method("is_motorcycle") or not pl.current_vehicle.is_motorcycle():
			return
		if pl.global_position.distance_to(_pending_targets[0]) < 6.8:
			AudioManager.play_sfx("pickup", -3.0, 1.2)
			if score_pts == 0:
				mm.set("mission_timer", 120.0)
			_pending_targets.remove_at(0)
			score_pts += 1
			GameState.active_mission_counter_label = "GATES"
			GameState.active_mission_counter_text = "%d / %d" % [score_pts, target_goal]
			if _pending_targets.is_empty():
				_win(reward)
			else:
				_set_obj("PCJ 街车游乐场：飞跃街巷斜坡收集检查点 (%d/%d)" % [score_pts, target_goal], _pending_targets[0], Color(0.36, 0.92, 0.44), true)
		return

	if active_mid == "checkpoint_charlie":
		if _pending_targets.is_empty():
			GameState.mission_blips.clear()
			var cc_lv_done: int = clampi(GameState.boatyard_cc_level, 1, 6)
			var cc_rewards: Array[int] = [5000, 6000, 7000, 8000, 9000, 15000]
			GameState.boatyard_cc_level = mini(6, cc_lv_done + 1)
			_win(cc_rewards[cc_lv_done - 1])
			return
		var hit_cc_idx: int = -1
		for ci_p: int in range(_pending_targets.size()):
			if pl.global_position.distance_to(_pending_targets[ci_p]) < 13.5:
				hit_cc_idx = ci_p
				break
		if hit_cc_idx >= 0:
			AudioManager.play_sfx("pickup", -3.0, 1.18)
			_pending_targets.remove_at(hit_cc_idx)
			if hit_cc_idx < _cones.size():
				var rm_pk: Node3D = _cones[hit_cc_idx]
				_cones.remove_at(hit_cc_idx)
				if rm_pk != null and is_instance_valid(rm_pk):
					rm_pk.queue_free()
			score_pts += 1
			GameState.active_mission_counter_text = "%d / %d" % [score_pts, target_goal]
			_sync_multi_blips(_pending_targets, Color(0.24, 0.94, 0.86))
			if _pending_targets.is_empty():
				GameState.mission_blips.clear()
				var cc_lv_w: int = clampi(GameState.boatyard_cc_level, 1, 6)
				var cc_rw: Array[int] = [5000, 6000, 7000, 8000, 9000, 15000]
				GameState.boatyard_cc_level = mini(6, cc_lv_w + 1)
				_win(cc_rw[cc_lv_w - 1])
			else:
				_set_obj("船厂走私线（第 %d 级）：已捞取包裹 %d/%d" % [clampi(GameState.boatyard_cc_level, 1, 6), score_pts, target_goal], _pending_targets[0], Color(0.24, 0.94, 0.86), false)
		return

	if active_mid in ["trial_by_dirt", "test_track", "stunt_boat_challenge", "chopper_checkpoint_ocean", "chopper_checkpoint_vp", "chopper_checkpoint_lh", "chopper_checkpoint_dt"]:
		if active_mid in ["trial_by_dirt", "test_track"]:
			var sec_i: int = maxi(0, int(floor(stage_clock)))
			GameState.active_mission_counter_text = "%d / 2 · %02d:%02d" % [lap_current, sec_i / 60, sec_i % 60]
		if _pending_targets.is_empty():
			if active_mid in ["trial_by_dirt", "test_track"]:
				_finish_dirt_time_trial(active_mid)
			else:
				if active_mid.begins_with("chopper_"):
					var ch_s0: int = maxi(1, int(roundf(stage_clock)))
					var prev_ch0: int = int(GameState.chopper_checkpoint_best_sec.get(active_mid, 0))
					if prev_ch0 <= 0 or ch_s0 < prev_ch0:
						GameState.chopper_checkpoint_best_sec[active_mid] = ch_s0
				_win(reward)
			return
		var chk_rad: float = 17.5 if active_mid.begins_with("chopper_") else (13.5 if active_mid in ["checkpoint_charlie", "stunt_boat_challenge"] else 9.5)
		if pl.global_position.distance_to(_pending_targets[0]) < chk_rad:
			AudioManager.play_sfx("pickup", -3.0, 1.18)
			_pending_targets.remove_at(0)
			score_pts += 1
			if active_mid in ["trial_by_dirt", "test_track"]:
				var half_pts: int = maxi(1, target_goal / 2)
				lap_current = 2 if score_pts >= half_pts else 1
				var sec_now: int = maxi(0, int(floor(stage_clock)))
				GameState.active_mission_counter_text = "%d / 2 · %02d:%02d" % [lap_current, sec_now / 60, sec_now % 60]
				var prior_recs: int = GameState.trial_by_dirt_records_count if active_mid == "trial_by_dirt" else GameState.test_track_records_count
				if score_pts == half_pts and prior_recs >= 2:
					_spawn_dirt_track_haitian_bikers(spawner)
			else:
				GameState.active_mission_counter_text = "%d / %d" % [score_pts, target_goal]
			if _pending_targets.is_empty():
				if active_mid in ["trial_by_dirt", "test_track"]:
					_finish_dirt_time_trial(active_mid)
				else:
					if active_mid.begins_with("chopper_"):
						var ch_s1: int = maxi(1, int(roundf(stage_clock)))
						var prev_ch1: int = int(GameState.chopper_checkpoint_best_sec.get(active_mid, 0))
						if prev_ch1 <= 0 or ch_s1 < prev_ch1:
							GameState.chopper_checkpoint_best_sec[active_mid] = ch_s1
					_win(reward)
			else:
				var prog_msg: String = ("越野计时赛进行中 (%d/%d)" if active_mid in ["trial_by_dirt", "test_track"] else "限时挑战进行中 (%d/%d)") % [score_pts, target_goal]
				_set_obj(prog_msg, _pending_targets[0], Color(0.38, 0.94, 0.82), true)
		return

	if active_mid == "g_spotlight":
		if sub_stage == 1:
			if pl.global_position.distance_to(_pending_targets[0]) < 8.5:
				sub_stage = 2
				var bike_gs: VehicleActor = pl.current_vehicle
				if bike_gs != null and is_instance_valid(bike_gs):
					bike_gs.global_position = _pending_targets[1] + Vector3(0.0, 0.8, 0.0)
					bike_gs.velocity = Vector3.ZERO
				else:
					pl.teleport_to_world_pos(_pending_targets[1] + Vector3(0.0, 0.6, 0.0), 0.0)
				_pending_targets.remove_at(0)
				_pending_targets.remove_at(0)
				AudioManager.play_sfx("pickup", -2.5, 0.92)
				_set_obj("已乘写字楼升降梯抵达高层！驾车飞跃连环天台斜坡冲上探照灯塔楼", _pending_targets[0], Color(0.96, 0.42, 0.92), true)
		elif sub_stage == 2:
			if pl.global_position.distance_to(_pending_targets[0]) < 8.5:
				AudioManager.play_sfx("pickup", -3.0, 1.2)
				var last_roof_pos: Vector3 = _pending_targets[0]
				_pending_targets.remove_at(0)
				if _pending_targets.is_empty():
					if GameState.time_of_day > 5.5 and GameState.time_of_day < 20.5:
						GameState.set_clock_time(22, 30, 0)
					sub_stage = 3
					_gspot_reveal_timer = 4.6
					var beam_target: Vector3 = last_roof_pos + Vector3(38.0, 12.0, -54.0)
					var beam_mi := MeshInstance3D.new()
					var beam_cyl := CylinderMesh.new()
					beam_cyl.top_radius = 9.5
					beam_cyl.bottom_radius = 0.85
					beam_cyl.height = last_roof_pos.distance_to(beam_target)
					beam_cyl.cap_top = false
					beam_cyl.cap_bottom = false
					beam_mi.mesh = beam_cyl
					beam_mi.material_override = VCAssetLoader.create_soft_corona_material(Color(1.0, 0.52, 0.92, 0.52), 18.0)
					add_child(beam_mi)
					beam_mi.global_position = (last_roof_pos + beam_target) * 0.5
					beam_mi.look_at_from_position(beam_mi.global_position, beam_target, Vector3.UP)
					beam_mi.rotate_object_local(Vector3.RIGHT, PI * 0.5)
					_props.append(beam_mi)
					GameState.cutscene_cam_look = beam_target
					GameState.cutscene_cam_pos = last_roof_pos + Vector3(-18.0, 6.5, 24.0)
					GameState.cutscene_cam_fov = 50.0
					GameState.cutscene_cam_active = true
					GameState.show_subtitle("巨型探照灯已调校完毕，夜幕下的摩天大楼巨幕投影点亮全城！", 4.5)
					return
				else:
					_set_obj("继续飞跃下一座摩天楼天台跳台（剩余 %d 处）" % _pending_targets.size(), _pending_targets[0], Color(0.96, 0.42, 0.92), true)
		elif sub_stage == 3:
			_gspot_reveal_timer = maxf(0.0, _gspot_reveal_timer - delta)
			var t_a: float = clampf(1.0 - (_gspot_reveal_timer / 4.2), 0.0, 1.0)
			GameState.cutscene_cam_pos = GameState.cutscene_cam_pos.lerp(GameState.cutscene_cam_look + Vector3(44.0, -8.0, 38.0), delta * 0.45)
			GameState.cutscene_cam_fov = lerpf(50.0, 44.0, t_a)
			if _gspot_reveal_timer <= 0.0:
				GameState.cutscene_cam_active = false
				GameState.show_banner("SPOTLIGHT ON!", "巨型探照灯已点亮市中心夜空！", Color(1.0, 0.46, 0.92))
				_win(reward)
		return

	# ── 7. 帮派、资产、考夫曼出租车与电话暗杀独立剧本 ──
	if active_mid == "four_iron":
		if sub_stage == 1:
			if pl.global_position.distance_to(Vector3(106.5, 14.7, -267.2)) < 4.2:
				sub_stage = 2
				pl.set_outfit_by_index(3)
				pl.give_weapon("golf_club", true)
				AudioManager.play_sfx("pickup", -3.0, 1.1)
				score_pts = 0
				var gate_pos := Vector3(101.9, 9.5, -245.5)
				_spawn_glow_marker(gate_pos, Color(0.96, 0.76, 0.22), 1.5, 2.2)
				_set_obj("前往绿叶乡村俱乐部大门穿过金属安检门（枪械将暂存于门外）", gate_pos, Color(0.96, 0.76, 0.22), true)
		elif sub_stage == 2:
			if score_pts == 0 and (pl.global_position.x < 103.2 or pl.global_position.distance_to(Vector3(101.9, 9.5, -245.5)) < 8.5):
				score_pts = 1
				var confiscated: Dictionary = {}
				for wi: int in range(1, pl.owned_weapons.size()):
					if pl.owned_weapons[wi]:
						var wid_g: String = String(WeaponSystem.WEAPONS[wi].get("id", ""))
						var slot_g: int = int(WeaponSystem.WEAPONS[wi].get("slot", 0))
						if wid_g != "golf_club" and slot_g >= 2:
							confiscated[wid_g] = maxi(1, int(pl.clip_ammo[wi]) + int(pl.reserve_ammo[wi]))
							pl.owned_weapons[wi] = false
							pl.clip_ammo[wi] = 0
							pl.reserve_ammo[wi] = 0
				if not confiscated.is_empty() and spawner != null and spawner.has_method("spawn_dead_ped_weapons"):
					spawner.call("spawn_dead_ped_weapons", _ground(Vector3(105.2, 9.6, -245.5), 0.12), confiscated)
				pl.give_weapon("golf_club", true)
				var tee_pos := Vector3(54.0, 6.2, -245.0)
				mm.get("_target_enemies").clear()
				var caddy_esc: VehicleActor = _spawn_veh(spawner, "caddy", tee_pos + Vector3(5.0, 0.0, 2.0), 0.0, "PARKED", Color(0.94, 0.94, 0.96), "target_golf_caddy")
				mm.set("_target_vehicle", caddy_esc)
				for gi_f: int in range(3):
					_spawn_foe(spawner, tee_pos + Vector3(-3.0 + float(gi_f) * 3.0, 0.0, -3.5), "rich", "golf_club", 100.0, "golf_bodyguard")
				_vip_npc = _spawn_foe(spawner, tee_pos, "rich", "golf_club", 150.0, "golf_tycoon")
				_set_obj("已通过安检门卸除枪械！用高尔夫球杆击败地产商与球童保镖！", tee_pos, Color(0.96, 0.76, 0.22), false)
			elif score_pts == 1 and (_vip_npc == null or not is_instance_valid(_vip_npc) or _vip_npc.is_dead):
				_win(reward)
		return

	if active_mid == "no_escape":
		if sub_stage == 1:
			var locker_pos := Vector3(405.7, 5.35, 485.6)
			if GameState.active_interior_id == "int_polhq" and GameState.gps_target_pos.distance_to(locker_pos) > 1.0:
				_spawn_glow_marker(locker_pos, Color(0.98, 0.72, 0.34), 1.0, 2.0)
				_set_obj("进入东侧警员更衣室换上警局制服伪装", locker_pos, Color(0.96, 0.24, 0.68), true)
			if pl.global_position.distance_to(locker_pos) < 4.5 or (GameState.active_interior_id == "int_polhq" and GameState.is_wearing_cop_uniform()):
				sub_stage = 2
				pl.set_outfit_by_index(5)
				AudioManager.play_sfx("pickup", -3.0, 1.1)
				var key_pos := Vector3(376.8, 6.82, 484.8)
				_spawn_glow_marker(key_pos, Color(0.38, 0.88, 1.0), 1.0, 2.0)
				_set_obj("已换上警服伪装！上二楼刑警办公大厅拿取牢房钥匙卡", key_pos, Color(0.96, 0.24, 0.68), true)
		elif sub_stage == 2:
			if pl.global_position.distance_to(Vector3(376.8, 6.82, 484.8)) < 4.5:
				sub_stage = 3
				AudioManager.play_sfx("pickup", -3.0, 1.18)
				var cell_pos := Vector3(387.5, 2.45, 501.5)
				_spawn_glow_marker(cell_pos, Color(0.98, 0.82, 0.22), 1.1, 2.0)
				_set_obj("钥匙卡已到手！下到底层羁押牢房打开铁门救出卡姆·琼斯", cell_pos, Color(0.96, 0.24, 0.68), true)
		elif sub_stage == 3:
			if pl.global_position.distance_to(Vector3(387.5, 2.45, 501.5)) < 5.0:
				sub_stage = 4
				var cam_npc: NpcActor = spawner.spawn_npc("cam", Vector3(387.5, 2.50, 503.2), "cam_jones_ally")
				if cam_npc != null:
					cam_npc.max_hp = 350.0
					cam_npc.hp = 350.0
					_reg_entity(cam_npc)
					_vip_npc = cam_npc
				mm.get("_target_enemies").clear()
				_spawn_foe(spawner, Vector3(391.5, 3.85, 494.0), "security", "pistol", 110.0, "polhq_guard")
				_spawn_foe(spawner, Vector3(392.0, 5.35, 479.5), "security", "shotgun", 115.0, "polhq_guard")
				GameState.ensure_min_wanted_stars(4, 165.0, "武装劫狱救走重犯卡姆·琼斯", pl.global_position, true)
				_set_obj("警报拉响！保护卡姆杀出警署，驾车进入喷漆房消除四星通缉后送往小海地卡姆铺子", Vector3(-833.0, 5.0, 348.0), Color(0.96, 0.24, 0.68), true)
				GameState.show_subtitle("卡姆·琼斯：谢了老兄！条子全追上来了，先找家喷漆房甩掉他们再去我铺子！", 6.0)
		elif sub_stage == 4:
			if _vip_npc != null and is_instance_valid(_vip_npc):
				if _vip_npc.is_dead:
					_fail("开锁专家卡姆·琼斯在突围中身亡！")
					return
				_sync_ally_vehicle_boarding(_vip_npc, 0, pl, delta)
			if GameState.wanted_level == 0 and Vector2(pl.global_position.x - (-833.0), pl.global_position.z - 348.0).length() < 11.5:
				_win(reward)
			elif Vector2(pl.global_position.x - (-833.0), pl.global_position.z - 348.0).length() < 11.5 and GameState.wanted_level > 0:
				GameState.show_help_message("请先驶入喷漆修车行 (Pay 'n' Spray) 消除通缉星级，再返回卡姆铺子！", 3.5)
		return

	if active_mid == "two_bit_hit":
		if sub_stage == 1:
			if pl.global_position.distance_to(Vector3(-1032.0, 5.1, 468.0)) < 4.5:
				sub_stage = 2
				pl.set_outfit_by_index(4)
				AudioManager.play_sfx("pickup", -3.0, 1.1)
				var fun_p := Vector3(-962.0, 5.2, -168.0)
				var hearse: VehicleActor = _spawn_veh(spawner, "romero", fun_p, 0.0, "PARKED", Color(0.10, 0.10, 0.12), "haitian_lord_hearse")
				mm.set("_target_vehicle", hearse)
				_spawn_veh(spawner, "voodoo", fun_p + Vector3(-5.5, 0.0, 6.0), 0.0, "PARKED", Color(0.56, 0.12, 0.20), "funeral_voodoo")
				mm.get("_target_enemies").clear()
				for fi: int in range(4):
					_spawn_foe(spawner, fun_p + Vector3(-4.0 + float(fi) * 2.8, 0.0, -3.5), "haitian", "uzi", 125.0, "funeral_guard")
				_vip_npc = _spawn_foe(spawner, fun_p + Vector3(0.0, 0.0, 2.0), "haitian", "ruger", 190.0, "haitian_gang_lord")
				aux_timer = 3.5
				_set_obj("已换上古巴帮装束！前往小海地葬礼现场刺杀海地帮首领（小心其灵车抛投炸药棺材）", fun_p, Color(0.96, 0.76, 0.22), false)
		elif sub_stage == 2:
			var hearse_v: VehicleActor = mm.get("_target_vehicle") as VehicleActor
			if hearse_v != null and is_instance_valid(hearse_v) and not hearse_v.is_destroyed and pl.global_position.distance_to(hearse_v.global_position) < 55.0:
				hearse_v.ai_mode = "TRAFFIC"
				hearse_v.has_ai_driver = true
				aux_timer -= delta
				if aux_timer <= 0.0:
					aux_timer = 3.8
					var back_p: Vector3 = hearse_v.global_position + Vector3(sin(hearse_v.rotation.y), 0.35, cos(hearse_v.rotation.y)) * 3.8
					WeaponSystem.spawn_explosion(get_parent(), back_p, 6.2, 165.0, hearse_v)
			var lord_dead: bool = (_vip_npc == null or not is_instance_valid(_vip_npc) or _vip_npc.is_dead)
			var hearse_dead: bool = (hearse_v == null or not is_instance_valid(hearse_v) or hearse_v.is_destroyed)
			if lord_dead and hearse_dead:
				_win(reward)
			elif lord_dead and hearse_v != null and is_instance_valid(hearse_v):
				_set_obj("继续摧毁逃窜的葬礼灵车彻底灭口！", hearse_v.global_position, Color(0.96, 0.76, 0.22), false)
		return

	if active_mid == "cannon_fodder":
		if sub_stage == 1:
			if score_pts == 0:
				if pl.current_vehicle != null and pl.current_vehicle.domain == "land" and not pl.current_vehicle.is_motorcycle() and pl.global_position.distance_to(Vector3(-1162.0, 4.9, 608.0)) < 14.0:
					if pl.current_vehicle.get_passenger_capacity() < 3:
						GameState.show_subtitle("古巴头目：这车坐不下咱们四兄弟，换辆四门轿车过来！", 3.5)
					else:
						score_pts = 1
						for ci_b: int in range(_ally_npcs.size()):
							var al_c: NpcActor = _ally_npcs[ci_b]
							if al_c != null and is_instance_valid(al_c) and not al_c.is_dead:
								al_c.board_vehicle_as_passenger(pl.current_vehicle, ci_b)
						_set_obj("古巴突击小队已登车！驾车前往小海地工厂外巷支援", Vector3(-1088.0, 5.1, 84.0), Color(0.98, 0.48, 0.18), true)
			elif pl.global_position.distance_to(Vector3(-1088.0, 5.1, 84.0)) < 14.0:
				sub_stage = 2
				score_pts = 0
				for al_exit: NpcActor in _ally_npcs:
					if al_exit != null and is_instance_valid(al_exit) and al_exit.in_vehicle:
						al_exit.exit_passenger_vehicle()
				var alley_c := Vector3(-1118.0, 5.1, 72.0)
				var blk_car: VehicleActor = _spawn_veh(spawner, "stallion", alley_c, deg_to_rad(90.0), "PARKED", Color(0.52, 0.14, 0.22), "haitian_blockade")
				if blk_car != null:
					_rival_vehicles.append(blk_car)
				mm.get("_target_enemies").clear()
				for hi_c: int in range(4):
					_spawn_foe(spawner, alley_c + Vector3(-2.0, 0.0, -4.0 + float(hi_c) * 2.6), "haitian", "uzi", 130.0, "cf_alley_guard")
				_spawn_foe(spawner, Vector3(-1126.0, 10.8, 68.0), "haitian", "sniper", 120.0, "cf_roof_sniper")
				var drug_van: VehicleActor = _spawn_veh(spawner, "pony", Vector3(-1136.0, 5.1, 66.0), 0.0, "PARKED", Color(0.86, 0.86, 0.90), "haitian_drug_pony")
				mm.set("_target_vehicle", drug_van)
				_set_obj("掩护古巴弟兄肃清巷口路障卫兵与屋顶狙击手，杀入内院夺取 Pony 厢货！", alley_c, Color(0.98, 0.48, 0.18), false)
				GameState.show_subtitle("古巴头目：小心厂房屋顶上有狙击手！先把狙击手和路障车干掉！", 5.5)
		elif sub_stage == 2:
			if score_pts == 0 and _count_alive() <= 1:
				score_pts = 1
				var reinf_cab: VehicleActor = _spawn_veh(spawner, "kaufman_cab", Vector3(-1096.0, 5.1, 78.0), deg_to_rad(90.0), "PARKED", Color(0.94, 0.76, 0.18), "cf_reinf_cab")
				if reinf_cab != null:
					_rival_vehicles.append(reinf_cab)
				for ri_c: int in range(3):
					_spawn_foe(spawner, Vector3(-1098.0 - float(ri_c) * 2.0, 5.1, 76.0 + float(ri_c) * 1.8), "haitian", "uzi", 120.0, "cf_reinf_gunman")
			var van_cf: VehicleActor = mm.get("_target_vehicle") as VehicleActor
			if van_cf == null or not is_instance_valid(van_cf) or van_cf.is_destroyed:
				_fail("满载货物的厢式车已被炸毁")
				return
			if pl.current_vehicle == van_cf:
				sub_stage = 3
				GameState.ensure_min_wanted_stars(2, 110.0, "劫走小海地工厂毒品货车", pl.global_position, true)
				_set_obj("已夺取货物厢式车！驾驶厢货撤回小哈瓦那罗宾娜咖啡馆", Vector3(-1166.0, 4.9, 614.0), Color(0.98, 0.48, 0.18), true)
		elif sub_stage == 3:
			var van_cf2: VehicleActor = mm.get("_target_vehicle") as VehicleActor
			if van_cf2 == null or not is_instance_valid(van_cf2) or van_cf2.is_destroyed:
				_fail("满载货物的厢式车已被炸毁")
				return
			if Vector2(van_cf2.global_position.x - (-1166.0), van_cf2.global_position.z - 614.0).length() < 12.0:
				GameState.clear_wanted(false)
				_win(reward)
		return

	if active_mid == "trojan_voodoo":
		if not _ally_npcs.is_empty() and (_ally_npcs[0] == null or not is_instance_valid(_ally_npcs[0]) or _ally_npcs[0].is_dead):
			_fail("佩佩在行动中阵亡！")
			return
		if sub_stage == 1:
			if pl.current_vehicle != null and pl.current_vehicle.vehicle_type == "voodoo":
				if not _ally_npcs.is_empty() and not _ally_npcs[0].in_vehicle:
					_ally_npcs[0].force_board_vehicle_immediately(pl.current_vehicle, 0)
				sub_stage = 2
				var fac_gate := Vector3(-1115.0, 5.1, 72.0)
				_set_obj("驾驶海地帮 Voodoo 轿车携佩佩混入小海地制毒总厂内院停稳", fac_gate, Color(0.98, 0.48, 0.18), true)
		elif sub_stage == 2:
			if pl.global_position.distance_to(Vector3(-1115.0, 5.1, 72.0)) < 12.0:
				sub_stage = 3
				if not _ally_npcs.is_empty() and _ally_npcs[0].in_vehicle:
					_ally_npcs[0].exit_passenger_vehicle()
				_pending_targets = [
					Vector3(-1132.0, 5.2, 65.0),
					Vector3(-1142.0, 5.2, 72.0),
					Vector3(-1136.0, 9.2, 58.0),
				]
				_cones.clear()
				for bp_t: Vector3 in _pending_targets:
					_cones.append(_spawn_glow_marker(bp_t, Color(1.0, 0.32, 0.22), 1.1, 2.0))
				_sync_multi_blips(_pending_targets, Color(1.0, 0.32, 0.22))
				mm.get("_target_enemies").clear()
				for gi_t: int in range(6):
					_spawn_foe(spawner, Vector3(-1134.0 + float(gi_t % 3) * 5.0, 5.2, 62.0 + float(gi_t / 3) * 8.0), "haitian", "uzi", 135.0, "factory_guard")
				score_pts = 0
				_set_obj("下车杀入海地制毒厂车间，按任意顺序在 3 处设备支架安放定时炸药 (0/3)", _pending_targets[0], Color(1.0, 0.36, 0.22), false)
		elif sub_stage == 3:
			var hit_tv: int = -1
			for bi_tv: int in range(_pending_targets.size()):
				if pl.global_position.distance_to(_pending_targets[bi_tv]) < 3.8:
					hit_tv = bi_tv
					break
			if hit_tv >= 0:
				AudioManager.play_sfx("pickup", -2.6, 1.2)
				_pending_targets.remove_at(hit_tv)
				if hit_tv < _cones.size():
					var mk_tv: Node3D = _cones[hit_tv]
					_cones.remove_at(hit_tv)
					if mk_tv != null and is_instance_valid(mk_tv):
						mk_tv.queue_free()
				_sync_multi_blips(_pending_targets, Color(1.0, 0.32, 0.22))
				score_pts += 1
				if score_pts == 1:
					mm.set("mission_timer", 45.0)
					GameState.show_subtitle("定时引信已激活！45 秒后全厂起爆，快安完剩下炸药冲出大院！", 5.5)
				if _pending_targets.is_empty():
					GameState.mission_blips.clear()
					sub_stage = 4
					var gate_closed: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/props/comgate2_closed.glb")
					if gate_closed != null:
						add_child(gate_closed)
						gate_closed.global_position = Vector3(-1102.0, 6.3, 72.0)
						gate_closed.rotation.y = deg_to_rad(90.0)
						_props.append(gate_closed)
					_spawn_roof_stairs_prop(Vector3(-1106.0, 5.1, 82.0), deg_to_rad(-90.0))
					_set_obj("正门铁闸已锁死！沿东侧墙边天台铁梯翻越屋顶冲出逃生点！", Vector3(-1065.0, 5.1, 145.0), Color(0.36, 0.96, 0.54), true)
				else:
					_set_obj("继续安放剩余定时炸药 (%d/3)" % score_pts, _pending_targets[0], Color(1.0, 0.36, 0.22), false)
		elif sub_stage == 4:
			if pl.global_position.distance_to(Vector3(-1065.0, 5.1, 145.0)) < 14.0:
				for ex_i: int in range(3):
					WeaponSystem.spawn_explosion(get_parent(), Vector3(-1135.0 + float(ex_i) * 5.0, 6.5, 65.0), 14.0, 400.0, null)
				GameState.set_meta("haitian_factory_exploded", true)
				if not GameState.completed_missions.has("trojan_voodoo"):
					GameState.completed_missions.append("trojan_voodoo")
				var vcw_tv: ViceCityWorld = mm.call("_get_vc_world") if mm.has_method("_get_vc_world") else null
				if vcw_tv != null and vcw_tv.has_method("_sync_all_dynamic_landmarks"):
					vcw_tv.call("_sync_all_dynamic_landmarks")
				_win(reward)
		return

	if active_mid == "juju_scramble":
		if pl.global_position.distance_to(_pending_targets[0]) < 4.5:
			AudioManager.play_sfx("pickup", -2.8, 1.18)
			_pending_targets.remove_at(0)
			score_pts += 1
			if score_pts == 1:
				GameState.ensure_min_wanted_stars(2, 110.0, "警方蹲守草药藏匿点", pl.global_position, true)
				mm.set("mission_timer", 65.0)
				if mm.has_method("_spawn_briefcase"):
					mm.call("_spawn_briefcase", _ground(_pending_targets[0], 0.15))
				_set_obj("条子埋伏！顶着两星追捕赶往第 2 处屋顶/巷口草药箱 (1/3)", _pending_targets[0], Color(0.58, 0.36, 0.96), true)
			elif score_pts == 2:
				GameState.ensure_min_wanted_stars(4, 150.0, "特警封锁小海地街区", pl.global_position, true)
				mm.set("mission_timer", 75.0)
				if mm.has_method("_spawn_briefcase"):
					mm.call("_spawn_briefcase", _ground(_pending_targets[0], 0.15))
				_set_obj("通缉升至四星！突破特警封锁抢回最后 1 只草药箱 (2/3)", _pending_targets[0], Color(0.58, 0.36, 0.96), true)
			elif score_pts == 3:
				GameState.ensure_min_wanted_stars(5, 190.0, "联邦探员全城围捕", pl.global_position, true)
				mm.set("mission_timer", 90.0)
				_set_obj("3 只草药箱全部到手！突破五星围捕火速撤回普莱特阿姨木屋！", _pending_targets[0], Color(0.58, 0.36, 0.96), true)
			else:
				GameState.clear_wanted(false)
				_win(reward)
		return

	if active_mid == "dirty_lickin_s":
		var allies_alive: int = 0
		for ha: NpcActor in _ally_npcs:
			if ha != null and is_instance_valid(ha) and not ha.is_dead:
				allies_alive += 1
		GameState.active_mission_meter_ratio = clampf(float(allies_alive) / 3.0, 0.0, 1.0)
		if allies_alive == 0:
			_fail("海地帮街头弟兄已全军覆没！")
			return
		if pl.global_position.distance_to(Vector3(-926.0, 5.1, -46.0)) < 14.0:
			_fail("靠得太近暴露了暗中狙击行踪！")
			return
		var foes_left: int = _count_alive()
		if sub_stage == 1 and foes_left <= 1:
			sub_stage = 2
			var van_dl: VehicleActor = _spawn_veh(spawner, "burrito", Vector3(-915.0, 5.1, -38.0), PI, "PARKED", Color(0.92, 0.28, 0.18), "cuban_katana_van")
			if van_dl != null:
				_rival_vehicles.append(van_dl)
			for ki: int in range(3):
				var kf: NpcActor = _spawn_foe(spawner, Vector3(-918.0 + float(ki) * 2.2, 5.1, -41.0), "cuban", "katana", 130.0, "cuban_katana_wave")
				if kf != null and not _ally_npcs.is_empty():
					kf._combat_enemy = _ally_npcs[0]
			GameState.show_subtitle("普莱特阿姨：小心！古巴帮开面包车运来了拿武士刀的援兵，快用狙击枪点掉他们！", 5.5)
		elif sub_stage == 2 and foes_left == 0:
			_win(reward)
		return

	if active_mid == "psycho_killer":
		if sub_stage == 1:
			if pl.global_position.distance_to(Vector3(-712.0, 5.0, -1042.0)) < 12.0:
				sub_stage = 2
				var psy_car: VehicleActor = _spawn_veh(spawner, "sentinel", Vector3(-698.0, 5.0, -1036.0), 0.0, "TRAFFIC", Color(0.86, 0.22, 0.56), "psycho_getaway_car")
				if psy_car != null:
					psy_car.max_hp = 1200.0
					psy_car.hp = 1200.0
					_rival_vehicles.append(psy_car)
				mm.get("_target_enemies").clear()
				_vip_npc = _spawn_foe(spawner, Vector3(-699.0, 5.0, -1036.0), "psycho", "python", 210.0, "love_fist_psycho")
				mm.set("mission_timer", 150.0)
				_set_obj("变装疯子开枪后驾车逃窜！在他逃出市中心前将其连人带车彻底消灭！", Vector3(-698.0, 5.0, -1036.0), Color(1.0, 0.32, 0.68), false)
				GameState.show_subtitle("疯狂跟踪狂：爱拳乐队只能属于我一个人！去死吧！", 5.5)
		elif sub_stage == 2:
			var psy_alive: bool = (_vip_npc != null and is_instance_valid(_vip_npc) and not _vip_npc.is_dead)
			var car_alive: bool = (not _rival_vehicles.is_empty() and _rival_vehicles[0] != null and is_instance_valid(_rival_vehicles[0]) and not _rival_vehicles[0].is_destroyed)
			if psy_alive:
				GameState.set_gps_target(_vip_npc.global_position, "变装连环杀手", Color(1.0, 0.32, 0.68))
			elif car_alive:
				GameState.set_gps_target(_rival_vehicles[0].global_position, "杀手逃逸轿车", Color(1.0, 0.32, 0.68))
			else:
				_win(reward)
		return

	if active_mid == "love_juice":
		if sub_stage == 1:
			if pl.global_position.distance_to(Vector3(-745.0, 5.0, -1020.0)) < 10.5 and (pl.current_vehicle == null or Input.is_action_pressed("horn") or stage_clock > 4.0):
				sub_stage = 2
				var stolen_cash: int = mini(500, GameState.cash)
				if stolen_cash > 0:
					GameState.spend_cash(stolen_cash)
				var d_bike: VehicleActor = _spawn_veh(spawner, "pcj_600", Vector3(-738.0, 5.0, -1012.0), 0.0, "TRAFFIC", Color(0.18, 0.78, 0.42), "dealer_thief_pcj")
				if d_bike != null:
					_rival_vehicles.append(d_bike)
				mm.get("_target_enemies").clear()
				_vip_npc = _spawn_foe(spawner, Vector3(-738.0, 5.0, -1012.0), "sharks", "uzi", 160.0, "love_juice_dealer")
				_set_obj("毒贩收钱后骑 PCJ-600 卷款潜逃！追上去击毙毒贩夺回原料箱", Vector3(-738.0, 5.0, -1012.0), Color(1.0, 0.32, 0.68), false)
				GameState.show_subtitle("毒贩：谢啦傻瓜，钱和货老子全笑纳了！", 5.0)
		elif sub_stage == 2:
			var dl_dead: bool = (_vip_npc == null or not is_instance_valid(_vip_npc) or _vip_npc.is_dead)
			var bk_dead: bool = (_rival_vehicles.is_empty() or _rival_vehicles[0] == null or not is_instance_valid(_rival_vehicles[0]) or _rival_vehicles[0].is_destroyed)
			if dl_dead or bk_dead:
				sub_stage = 3
				var merc_apt := Vector3(312.0, 4.6, -245.0)
				_spawn_glow_marker(merc_apt, Color(1.0, 0.44, 0.82), 1.8, 2.4)
				_set_obj("特调原料已夺回！前往罪恶角公寓接上梅赛德斯", merc_apt, Color(1.0, 0.32, 0.68), true)
		elif sub_stage == 3:
			if pl.global_position.distance_to(Vector3(312.0, 4.6, -245.0)) < 10.0:
				sub_stage = 4
				mm.set("mission_timer", 90.0)
				_set_obj("梅赛德斯已上车！限时 90 秒飙回市中心爱拳乐队录音棚！", Vector3(-866.5, 5.0, -1161.2), Color(1.0, 0.32, 0.68), true)
				GameState.show_subtitle("梅赛德斯：汤米，踩快点，别让乐队那帮家伙等急了！", 5.0)
		elif sub_stage == 4:
			if pl.global_position.distance_to(Vector3(-866.5, 5.0, -1161.2)) < 11.5:
				_win(reward)
		return

	if active_mid == "hog_tied":
		var m_bike: VehicleActor = mm.get("_target_vehicle") as VehicleActor
		if m_bike == null or not is_instance_valid(m_bike) or m_bike.is_destroyed:
			_fail("米奇·贝克的专属重机已被损毁")
			return
		if sub_stage == 1:
			if pl.current_vehicle == m_bike:
				sub_stage = 2
				for wi: int in range(2):
					_spawn_veh(spawner, "gang_burrito", Vector3(-548.0 + float(wi) * 12.0, 5.0, -765.0), 0.0, "TRAFFIC", Color(0.24, 0.32, 0.56), "shark_pursuit_van")
				_set_obj("已夺回米奇的专属 Angel 机车！冲上院内木跳台飞出重围送回机车酒吧", Vector3(-597.2, 5.0, -646.5), Color(0.88, 0.44, 0.24), true)
		elif sub_stage == 2:
			if Vector2(m_bike.global_position.x - (-597.2), m_bike.global_position.z - (-646.5)).length() < 11.5:
				_win(reward)
		return

	if active_mid == "gun_runner":
		var alive_trucks: int = 0
		var first_tp := Vector3.ZERO
		for tv: VehicleActor in _rival_vehicles:
			if tv != null and is_instance_valid(tv) and not tv.is_destroyed:
				alive_trucks += 1
				if first_tp == Vector3.ZERO:
					first_tp = tv.global_position
				if tv.hp < tv.max_hp * 0.65 and not tv.has_meta("dropped_crate"):
					tv.set_meta("dropped_crate", true)
					var crate_p: Vector3 = _ground(tv.global_position - Vector3(0.0, 0.0, 3.0), 0.15)
					_pending_targets.append(crate_p)
					_spawn_glow_marker(crate_p, Color(0.56, 0.94, 0.36), 1.0, 1.8)
		for ci_g: int in range(_pending_targets.size() - 1, -1, -1):
			if pl.global_position.distance_to(_pending_targets[ci_g]) < 4.5:
				_pending_targets.remove_at(ci_g)
				score_pts += 1
				pl.give_weapon("m60" if score_pts == 1 else "rpg", false)
				AudioManager.play_sfx("pickup", -2.8, 1.15)
		GameState.active_mission_counter_text = "%d / 2" % mini(2, score_pts + (2 - alive_trucks))
		if first_tp != Vector3.ZERO:
			GameState.set_gps_target(first_tp, "军火走私皮卡", Color(0.56, 0.84, 0.32))
		if alive_trucks == 0 and _pending_targets.is_empty():
			_win(reward)
		return

	if active_mid == "road_kill":
		aux_timer -= delta
		if aux_timer <= 0.0:
			aux_timer = 5.5
			score_pts = maxi(0, score_pts - 1)
			GameState.active_mission_counter_text = str(score_pts)
			if score_pts <= 0:
				_fail("外卖员卡尔已完成全部 25 单派送，委托失败！")
				return
		var pboy_v: VehicleActor = mm.get("_target_vehicle") as VehicleActor
		var carl_dead: bool = (_vip_npc == null or not is_instance_valid(_vip_npc) or _vip_npc.is_dead)
		var scooter_dead: bool = (pboy_v == null or not is_instance_valid(pboy_v) or pboy_v.is_destroyed)
		if carl_dead and scooter_dead:
			_win(reward)
		elif pboy_v != null and is_instance_valid(pboy_v) and not pboy_v.is_destroyed:
			GameState.set_gps_target(pboy_v.global_position, "披萨外卖员卡尔", Color(0.32, 0.92, 1.0))
		elif _vip_npc != null and is_instance_valid(_vip_npc):
			GameState.set_gps_target(_vip_npc.global_position, "披萨外卖员卡尔", Color(0.32, 0.92, 1.0))
		return

	if active_mid == "check_out_at_the_check_in":
		var target_spot := Vector3(-1402.0, 8.2, 858.0)
		if sub_stage == 1:
			if pl.global_position.distance_to(Vector3(-1426.0, 8.2, 832.0)) < 4.2:
				sub_stage = 2
				pl.give_weapon("sniper", true)
				AudioManager.play_sfx("pickup", -3.0, 1.15)
				mm.get("_target_enemies").clear()
				_vip_npc = _spawn_foe(spawner, target_spot, "rich", "pistol", 110.0, "airport_mark")
				_spawn_foe(spawner, target_spot + Vector3(1.8, 0.0, -1.0), "security", "uzi", 130.0, "airport_bodyguard")
				stage_clock = 0.0
				GameState.active_mission_meter_label = "DIST"
				GameState.active_mission_meter_color = Color(0.36, 0.88, 0.98)
				_set_obj("保持安全距离（勿贴近警觉线），待女乘客问完话离开后开镜狙杀目标与保镖！", target_spot, Color(0.32, 0.92, 1.0), false)
		elif sub_stage == 2:
			var dist_m: float = pl.global_position.distance_to(target_spot)
			GameState.active_mission_meter_ratio = clampf((46.0 - dist_m) / 34.0, 0.0, 1.0)
			if dist_m < 12.0 and _count_alive() > 0:
				_fail("靠得太近惊动了航站楼目标与特工保镖！")
				return
			if _count_alive() == 0:
				sub_stage = 3
				GameState.active_mission_meter_ratio = -1.0
				if mm.has_method("_spawn_briefcase"):
					mm.call("_spawn_briefcase", _ground(target_spot, 0.14))
				GameState.ensure_min_wanted_stars(3, 130.0, "国际机场航站楼狙击暗杀", pl.global_position, true)
				_set_obj("目标已击毙！冲上前夺取手提箱并逃离机场", target_spot, Color(0.32, 0.92, 1.0), true)
		elif sub_stage == 3:
			if pl.global_position.distance_to(target_spot) < 4.5:
				sub_stage = 4
				_spawn_veh(spawner, "admiral", Vector3(-1350.0, 5.4, 815.0), 0.0, "TRAFFIC", Color(0.08, 0.08, 0.10), "black_agent_car")
				_set_obj("手提箱已到手！突破三星封锁与黑衣杀手追截，送达市中心武装国度枪店", Vector3(-675.5, 5.0, -1206.0), Color(0.32, 0.92, 1.0), true)
		elif sub_stage == 4:
			if Vector2(pl.global_position.x - (-675.5), pl.global_position.z - (-1206.0)).length() < 11.0:
				GameState.clear_wanted(false)
				_win(reward)
		return

	if active_mid == "autocide":
		var foes_a: int = _count_alive()
		var vehs_a: int = 0
		for av: VehicleActor in _rival_vehicles:
			if av != null and is_instance_valid(av) and not av.is_destroyed:
				vehs_a += 1
				GameState.set_gps_target(av.global_position, "欧洲劫匪目标", Color(0.32, 0.92, 1.0))
		var cleared_wave: bool = (foes_a == 0 and (sub_stage != 2 or vehs_a == 0))
		if sub_stage == 4 and vehs_a == 0:
			cleared_wave = true
		if cleared_wave:
			sub_stage += 1
			if sub_stage > 5:
				_win(reward)
			else:
				AudioManager.play_sfx("pickup", -3.0, 1.15)
				_spawn_autocide_wave(sub_stage, spawner, Color(0.32, 0.92, 1.0))
		return

	if active_mid == "loose_ends":
		var roof_bc := Vector3(-888.0, 14.0, 534.0)
		if sub_stage == 1:
			var left_le: int = _count_alive()
			GameState.active_mission_objective = "杀穿雪糕厂天台防线 (%d/6)" % (6 - left_le)
			if left_le == 0:
				sub_stage = 2
				if mm.has_method("_spawn_briefcase"):
					mm.call("_spawn_briefcase", roof_bc)
				_set_obj("天台守卫已肃清！夺取停机坪手提箱并登上旁边的 Maverick 直升机", roof_bc, Color(0.32, 0.92, 1.0), true)
		elif sub_stage == 2:
			if pl.global_position.distance_to(roof_bc) < 5.0 or (pl.current_vehicle != null and pl.current_vehicle.domain == "air"):
				sub_stage = 3
				_set_obj("驾驶天台直升机将货物送达国际机场贵宾停机坪！", Vector3(-1412.0, 8.5, 835.0), Color(0.32, 0.92, 1.0), true)
		elif sub_stage == 3:
			if pl.global_position.distance_to(Vector3(-1412.0, 8.5, 835.0)) < 16.0:
				_win(reward)
		return

	if active_mid == "v_i_p":
		var my_cab: VehicleActor = mm.get("_target_vehicle") as VehicleActor
		if my_cab == null or not is_instance_valid(my_cab) or my_cab.is_destroyed:
			_fail("考夫曼专车已损毁")
			return
		var mansion_vip := Vector3(-542.0, 8.5, 534.0)
		if sub_stage == 1:
			if pl.current_vehicle == my_cab and my_cab.global_position.distance_to(mansion_vip) < 13.0:
				sub_stage = 2
				mm.set("mission_timer", -1.0)
				var r_cab: VehicleActor = _spawn_veh(spawner, "taxi", mansion_vip + Vector3(5.0, 0.0, 3.0), 0.0, "TRAFFIC", Color(0.88, 0.68, 0.16), "vip_stealer_cab")
				if r_cab != null:
					r_cab.max_hp = 1100.0
					r_cab.hp = 1100.0
					_rival_vehicles.append(r_cab)
				_set_obj("死对头出租车截胡了贵宾！猛烈撞击对手出租车逼贵宾跳车改乘你的专车！", mansion_vip, Color(1.0, 0.84, 0.18), false)
				GameState.show_subtitle("对手司机：这单机场大活归我们罪恶城出租车公司了，滚一边去！", 5.5)
		elif sub_stage == 2:
			var rc_v: VehicleActor = _rival_vehicles[0] if not _rival_vehicles.is_empty() else null
			if rc_v == null or not is_instance_valid(rc_v) or rc_v.is_destroyed or rc_v.hp < rc_v.max_hp * 0.52:
				sub_stage = 3
				AudioManager.play_sfx("pickup", -3.0, 1.12)
				_set_obj("贵宾已惊慌跳上你的考夫曼出租车！甩开追撞将贵宾安全送抵国际机场航站楼", Vector3(-1512.0, 6.2, 782.0), Color(1.0, 0.84, 0.18), true)
				GameState.show_subtitle("贵宾乘客：那疯子车要炸了！快、快开你的车送我去机场！", 5.5)
			else:
				GameState.set_gps_target(rc_v.global_position, "抢客出租车", Color(1.0, 0.84, 0.18))
		elif sub_stage == 3:
			if Vector2(my_cab.global_position.x - (-1512.0), my_cab.global_position.z - 782.0).length() < 14.0:
				_win(reward)
		return

	if active_mid == "friendly_rivalry":
		var left_fr: int = 0
		var focus_fr := Vector3.ZERO
		for rc_fr: VehicleActor in _rival_vehicles:
			if rc_fr != null and is_instance_valid(rc_fr) and not rc_fr.is_destroyed:
				left_fr += 1
				if focus_fr == Vector3.ZERO:
					focus_fr = rc_fr.global_position
		var done_fr: int = 3 - left_fr
		GameState.active_mission_counter_text = "%d / 3" % done_fr
		GameState.active_mission_objective = "追踪并摧毁西岛抢客出租车 (%d/3)" % done_fr
		if left_fr == 0:
			_win(reward)
		else:
			GameState.set_gps_target(focus_fr, "竞争对手出租车", Color(1.0, 0.84, 0.18))
		return

	if active_mid == "cabmaggedon":
		var arena_c := Vector3(-738.0, 5.2, 1285.0)
		if sub_stage == 1:
			if pl.current_vehicle != null and pl.current_vehicle.is_taxi_vehicle() and pl.global_position.distance_to(arena_c) < 14.0:
				sub_stage = 2
				mm.set("mission_timer", 60.0)
				_rival_vehicles.clear()
				for ci_m: int in range(6):
					var ang_cm: float = TAU * float(ci_m) / 6.0
					var cp_m := arena_c + Vector3(cos(ang_cm) * 28.0, 0.2, sin(ang_cm) * 28.0)
					var ambush_cab: VehicleActor = _spawn_veh(spawner, "taxi", cp_m, ang_cm + PI, "PARKED", Color(0.86, 0.68, 0.14), "cabmaggedon_pack_%d" % ci_m)
					if ambush_cab != null:
						ambush_cab.has_ai_driver = true
						ambush_cab._sync_ai_driver_visual()
						_rival_vehicles.append(ambush_cab)
				_set_obj("中计了！在 6 辆疯狂出租车的死亡围攻下坚持存活 60 秒！", arena_c, Color(1.0, 0.84, 0.18), false)
				GameState.show_subtitle("对手车队：考夫曼的杂碎，今天让你们连人带车交代在罪恶港！", 6.0)
		elif sub_stage == 2:
			for ac: VehicleActor in _rival_vehicles:
				if ac != null and is_instance_valid(ac) and not ac.is_destroyed:
					var to_p: Vector3 = pl.global_position - ac.global_position
					ac.rotation.y = lerp_angle(ac.rotation.y, atan2(-to_p.x, -to_p.z), clampf(delta * 3.0, 0.0, 1.0))
					ac.current_speed = move_toward(ac.current_speed, 21.0, 13.0 * delta)
					var fw_c := Vector3(-sin(ac.rotation.y), 0.0, -cos(ac.rotation.y))
					ac.velocity = Vector3(fw_c.x * ac.current_speed, -0.5, fw_c.z * ac.current_speed)
					ac.move_and_slide()
			if float(mm.get("mission_timer")) <= 1.2:
				sub_stage = 3
				mm.set("mission_timer", -1.0)
				for ac2: VehicleActor in _rival_vehicles:
					if ac2 != null and is_instance_valid(ac2) and not ac2.is_destroyed:
						ac2.apply_damage(9999.0, ac2.global_position, null)
				_rival_vehicles.clear()
				var zebra: VehicleActor = _spawn_veh(spawner, "zebra_cab", arena_c + Vector3(0.0, 0.2, -34.0), 0.0, "PARKED", Color(0.98, 0.86, 0.20), "boss_zebra_cab")
				if zebra != null:
					zebra.max_hp = 1850.0
					zebra.hp = 1850.0
					zebra.has_ai_driver = true
					zebra._sync_ai_driver_visual()
					_rival_vehicles.append(zebra)
				GameState.active_mission_meter_label = "ZEBRA"
				GameState.active_mission_meter_ratio = 1.0
				GameState.active_mission_meter_color = Color(1.0, 0.78, 0.18)
				_set_obj("首领座驾【斑马出租车 Zebra Cab】杀入战场！彻底击毁斑马王牌首领车！", arena_c, Color(1.0, 0.84, 0.18), false)
				GameState.show_subtitle("斑马王牌车手：考夫曼抢不走我的地盘，受死吧！", 6.0)
		elif sub_stage == 3:
			var zb: VehicleActor = _rival_vehicles[0] if not _rival_vehicles.is_empty() else null
			if zb == null or not is_instance_valid(zb) or zb.is_destroyed:
				_win(reward)
				return
			GameState.active_mission_meter_ratio = clampf(zb.hp / maxf(1.0, zb.max_hp), 0.0, 1.0)
			var to_pz: Vector3 = pl.global_position - zb.global_position
			zb.rotation.y = lerp_angle(zb.rotation.y, atan2(-to_pz.x, -to_pz.z), clampf(delta * 3.8, 0.0, 1.0))
			zb.current_speed = move_toward(zb.current_speed, 24.5, 16.0 * delta)
			var fw_z := Vector3(-sin(zb.rotation.y), 0.0, -cos(zb.rotation.y))
			zb.velocity = Vector3(fw_z.x * zb.current_speed, -0.5, fw_z.z * zb.current_speed)
			zb.move_and_slide()
			GameState.set_gps_target(zb.global_position, "斑马王牌首领车", Color(1.0, 0.84, 0.18))
		return

	if active_mid == "recruitment_drive":
		if sub_stage == 1:
			if pl.global_position.distance_to(Vector3(-695.0, 5.0, -965.0)) < 11.0:
				sub_stage = 2
				var pimp_car: VehicleActor = _spawn_veh(spawner, "sentinel", Vector3(-686.0, 5.0, -958.0), 0.0, "TRAFFIC", Color(0.72, 0.16, 0.58), "candy_pimp_car")
				if pimp_car != null:
					_rival_vehicles.append(pimp_car)
				mm.get("_target_enemies").clear()
				_vip_npc = _spawn_foe(spawner, Vector3(-687.0, 5.0, -958.0), "forelli", "uzi", 170.0, "candy_pimp")
				for pi_g: int in range(3):
					_spawn_foe(spawner, Vector3(-692.0 + float(pi_g) * 2.6, 5.0, -962.0), "sharks", "pistol", 120.0, "pimp_goon")
				_set_obj("恶霸经纪人拒绝放人并驾车逃跑！追杀经纪人及其打手解救坎蒂·苏克斯", Vector3(-686.0, 5.0, -958.0), Color(0.96, 0.42, 0.92), false)
				AudioManager.play_mission_voice("porn1_3", "恶霸经纪人：坎蒂是老子的摇钱树！小的们，把这多管闲事的家伙废了！")
		elif sub_stage == 2:
			if _count_alive() == 0:
				sub_stage = 3
				var candy_ally: NpcActor = spawner.spawn_npc("candy", _ground(Vector3(-692.5, 5.0, -963.5), 0.1), "candy_suxxx_ally")
				if candy_ally != null:
					candy_ally.max_hp = 260.0
					candy_ally.hp = 260.0
					candy_ally.ai_state = "clerk_idle"
					_reg_entity(candy_ally)
					_ally_npcs.append(candy_ally)
				var pizza_dt := Vector3(-903.0, 4.5, -800.3)
				_spawn_glow_marker(pizza_dt, Color(0.96, 0.42, 0.92), 1.8, 2.4)
				_set_obj("坎蒂已获救加盟！接上坎蒂前往市中心披萨餐厅一并邀约梅赛德斯试镜", pizza_dt, Color(0.96, 0.42, 0.92), true)
		elif sub_stage == 3:
			for ai_r: int in range(_ally_npcs.size()):
				if _ally_npcs[ai_r] != null and is_instance_valid(_ally_npcs[ai_r]):
					if _ally_npcs[ai_r].is_dead:
						_fail("女演员在途中遇害！")
						return
					_sync_ally_vehicle_boarding(_ally_npcs[ai_r], ai_r, pl, delta)
			if pl.global_position.distance_to(Vector3(-903.0, 4.5, -800.3)) < 10.5:
				if pl.current_vehicle != null and pl.current_vehicle.get_passenger_capacity() < 2:
					GameState.show_subtitle("梅赛德斯：这车太挤啦汤米，换辆至少能坐我们两个女生的车来！", 3.5)
				else:
					sub_stage = 4
					var merc_ally: NpcActor = spawner.spawn_npc("mercedes", _ground(Vector3(-900.8, 4.5, -798.5), 0.1), "mercedes_ally")
					if merc_ally != null:
						merc_ally.max_hp = 260.0
						merc_ally.hp = 260.0
						merc_ally.ai_state = "clerk_idle"
						_reg_entity(merc_ally)
						_ally_npcs.append(merc_ally)
					_set_obj("两位女主角均已同行！驾车护送坎蒂与梅赛德斯返回虾岛电影制片厂摄影棚", Vector3(-8.4, 4.9, -958.5), Color(0.96, 0.42, 0.92), true)
					AudioManager.play_mission_voice("porn1_5", "梅赛德斯：拍电影？听起来超棒，汤米，快带我们去虾岛片场瞧瞧！")
		elif sub_stage == 4:
			for ai_r2: int in range(_ally_npcs.size()):
				if _ally_npcs[ai_r2] != null and is_instance_valid(_ally_npcs[ai_r2]):
					if _ally_npcs[ai_r2].is_dead:
						_fail("女演员在途中遇害！")
						return
					_sync_ally_vehicle_boarding(_ally_npcs[ai_r2], ai_r2, pl, delta)
			if pl.global_position.distance_to(Vector3(-8.4, 4.9, -958.5)) < 12.0:
				for al_out: NpcActor in _ally_npcs:
					if al_out != null and is_instance_valid(al_out) and al_out.in_vehicle:
						al_out.exit_passenger_vehicle()
				_win(reward)
		return

	_update_story_bespoke(delta, pl, spawner, reward)


func _spawn_mall_storefront_panes() -> void:
	_storefront_targets.clear()
	_mall_window_nodes.clear()
	if _mall_windows_cache.is_empty():
		var raw_mw: String = FileAccess.get_file_as_string("res://scripts/data/vc_mall_windows.json")
		if raw_mw != "":
			var parsed_mw: Variant = JSON.parse_string(raw_mw)
			if parsed_mw is Dictionary:
				_mall_windows_cache = (parsed_mw as Dictionary).get("windows", []) as Array
	var vcw_m: Node = mm.call("_get_vc_world") if mm != null and mm.has_method("_get_vc_world") else null
	var mall_root: Node = vcw_m.get_node_or_null("Interior_int_mall") if vcw_m != null else null
	target_goal = _mall_windows_cache.size()
	GameState.active_mission_counter_label = "PANES"
	GameState.active_mission_counter_text = "0 / %d" % target_goal
	for wi: int in range(_mall_windows_cache.size()):
		var wd: Dictionary = _mall_windows_cache[wi] as Dictionary
		var ca: Array = wd.get("center", [403.0, 13.5, -1035.0]) as Array
		var sa: Array = wd.get("size", [2.8, 2.5, 0.5]) as Array
		var yaw_w: float = float(wd.get("yaw", 0.0))
		var nd_name: String = String(wd.get("node_name", ""))
		var st_id: String = String(wd.get("store", "mall"))
		var cp := CardboardTargetPart.new()
		cp.director = self
		cp.lane_idx = wi
		cp.part_idx = 0
		cp.points_worth = 1
		cp.store_id = st_id
		cp.collision_layer = 16
		cp.collision_mask = 0
		if mall_root != null and nd_name != "":
			var real_nd: Node3D = mall_root.find_child(nd_name, true, false) as Node3D
			if real_nd != null:
				real_nd.visible = true
				cp.mall_node = real_nd
				_mall_window_nodes.append(real_nd)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(maxf(0.65, float(sa[0])), maxf(0.65, float(sa[1])), maxf(0.65, float(sa[2])))
		cs.shape = bs
		cp.add_child(cs)
		add_child(cp)
		cp.global_position = Vector3(float(ca[0]), float(ca[1]), float(ca[2]))
		cp.rotation.y = yaw_w
		_props.append(cp)
		_storefront_targets.append(cp)


func _spawn_ahod_wave(wave_idx: int, spawner: WorldSpawner) -> void:
	mm.get("_target_enemies").clear()
	_rival_vehicles.clear()
	var yacht_c := Vector3(-390.5, 0.0, 1344.2)
	if wave_idx == 1:
		for bi: int in range(3):
			var bp := yacht_c + Vector3(-24.0 + float(bi) * 24.0, -0.2, 22.0)
			var b: VehicleActor = _spawn_veh(spawner, "speeder", bp, PI, "PARKED", Color(0.18, 0.22, 0.30), "ahod_boat_%d" % bi)
			if b != null:
				_rival_vehicles.append(b)
			_spawn_foe(spawner, Vector3(-390.5 + float(bi - 1) * 4.5, 6.2, 1348.5), "security", "uzi", 140.0, "ahod_boarder")
	elif wave_idx == 2:
		for bi2: int in range(3):
			var bp2 := yacht_c + Vector3(-18.0 + float(bi2) * 18.0, -0.2, -28.0)
			var b2: VehicleActor = _spawn_veh(spawner, "predator", bp2, 0.0, "PARKED", Color(0.22, 0.26, 0.36), "ahod_blockade_%d" % bi2)
			if b2 != null:
				_rival_vehicles.append(b2)
			_spawn_foe(spawner, Vector3(-390.5 + float(bi2 - 1) * 5.0, 6.2, 1339.0), "security", "carbine", 155.0, "ahod_commando")
	else:
		for hi: int in range(2):
			var hp := Vector3(-390.5 + (-22.0 if hi == 0 else 22.0), 18.0, 1344.2)
			var h: VehicleActor = _spawn_veh(spawner, "maverick", hp, 0.0, "PARKED", Color(0.16, 0.18, 0.24), "ahod_heli_%d" % hi)
			if h != null:
				_rival_vehicles.append(h)
			_spawn_foe(spawner, Vector3(-390.5 + float(hi) * 4.0, 6.2, 1344.2), "army", "carbine", 170.0, "ahod_air_trooper")


func _sync_multi_blips(points: Array[Vector3], col: Color) -> void:
	GameState.mission_blips.clear()
	for p: Vector3 in points:
		GameState.mission_blips.append({"pos": p, "color": col})


func _update_story_bespoke(delta: float, pl: PlayerController, spawner: WorldSpawner, reward: int) -> void:
	var vcw: ViceCityWorld = mm.call("_get_vc_world") if mm != null and mm.has_method("_get_vc_world") else null

	if active_mid == "the_chase":
		var hideout_p := Vector3(56.4, 8.8, -1081.1)
		if sub_stage == 1:
			if pl.global_position.distance_to(Vector3(384.2, 8.8, -251.5)) < 6.5 or pl.global_position.distance_to(Vector3(370.99, 12.4, -256.28)) < 8.5:
				sub_stage = 2
				mm.get("_target_enemies").clear()
				_vip_npc = spawner.spawn_npc("sharks", Vector3(370.99, 12.45, -256.28), "rooftop_thief")
				if _vip_npc != null:
					_vip_npc.max_hp = 260.0
					_vip_npc.hp = 260.0
					if _vip_npc.visuals != null:
						_vip_npc.visuals.set_visible_weapon("pistol")
					_vip_npc.ai_state = "flee"
					_reg_entity(_vip_npc)
				_spawn_foe(spawner, Vector3(371.6, 16.55, -267.7), "sharks", "ruger", 100.0, "rooftop_sniper_guard")
				_spawn_explosive_barrel(Vector3(347.5, 14.58, -417.4))
				_spawn_explosive_barrel(Vector3(352.9, 14.58, -416.5))
				var bfi: VehicleActor = _spawn_veh(spawner, "bf_injection", Vector3(376.9, 5.2, -477.0), 0.0, "PARKED", Color(0.92, 0.72, 0.16), "chase_thief_bfi")
				if bfi != null:
					bfi.max_hp = 1800.0
					bfi.hp = 1800.0
					_rival_vehicles.append(bfi)
				_pending_targets = [
					Vector3(373.8, 16.55, -265.3),
					Vector3(358.7, 16.53, -277.0),
					Vector3(350.5, 12.54, -317.5),
					Vector3(350.2, 14.58, -412.0),
					Vector3(356.6, 12.07, -428.2),
					Vector3(376.9, 5.2, -477.0),
				]
				score_pts = 0
				GameState.active_mission_meter_label = "DIST"
				GameState.active_mission_meter_color = Color(0.98, 0.68, 0.22)
				GameState.active_mission_meter_ratio = 0.15
				_set_obj("偷钱贼翻上公寓天台逃窜！沿连排屋顶紧追其后（小心天台枪手与红油桶，切勿打死偷钱贼！）", Vector3(373.8, 16.55, -265.3), Color(0.98, 0.68, 0.22), false)
				AudioManager.play_mission_voice("cok1_2", "偷钱贼：见鬼，是迪亚兹派来的人！休想在屋顶抓到我！")
		elif sub_stage == 2:
			var bfi_wait: VehicleActor = _rival_vehicles[0] if not _rival_vehicles.is_empty() else null
			if _vip_npc == null or not is_instance_valid(_vip_npc) or _vip_npc.is_dead or (bfi_wait != null and bfi_wait.is_destroyed):
				_fail("你弄死了偷钱贼，再也查不到迪亚兹赃款的藏匿地点了！")
				return
			var r_wp: Vector3 = _pending_targets[mini(score_pts, _pending_targets.size() - 1)]
			var d_roof: Vector3 = r_wp - _vip_npc.global_position
			var dist_pl_roof: float = pl.global_position.distance_to(_vip_npc.global_position)
			var run_spd: float = 8.4 if dist_pl_roof < 28.0 else 5.2
			if d_roof.length() < 2.2:
				if score_pts + 1 < _pending_targets.size():
					score_pts += 1
				else:
					sub_stage = 3
					if _vip_npc != null and is_instance_valid(_vip_npc):
						_vip_npc.queue_free()
					_vip_npc = null
					if bfi_wait != null:
						bfi_wait.has_ai_driver = true
						bfi_wait._sync_ai_driver_visual()
					_pending_targets = [
						Vector3(380.0, 5.0, -640.0),
						Vector3(380.0, 5.0, -820.0),
						Vector3(240.0, 5.2, -965.0),
						hideout_p,
					]
					score_pts = 0
					_set_obj("偷钱贼跳下屋顶钻进 BF Injection 沙滩车！立刻驾车紧追其后查明虾岛老巢！", bfi_wait.global_position if bfi_wait != null else hideout_p, Color(0.98, 0.68, 0.22), false)
					return
			else:
				_vip_npc.global_position += d_roof.normalized() * minf(d_roof.length(), run_spd * delta)
				_vip_npc._wander_yaw = atan2(-d_roof.x, -d_roof.z)
			GameState.active_mission_meter_ratio = clampf(dist_pl_roof / 140.0, 0.0, 1.0)
			GameState.set_gps_target(_vip_npc.global_position, "屋顶逃窜偷钱贼", Color(0.98, 0.68, 0.22))
			if dist_pl_roof > 150.0:
				_fail("在连排屋顶跟丢了偷钱贼！")
		elif sub_stage == 3:
			var bfi_v: VehicleActor = _rival_vehicles[0] if not _rival_vehicles.is_empty() else null
			if bfi_v == null or not is_instance_valid(bfi_v) or bfi_v.is_destroyed:
				_fail("你弄死了偷钱贼，再也查不到迪亚兹赃款的藏匿地点了！")
				return
			var wp_c: Vector3 = _pending_targets[mini(score_pts, _pending_targets.size() - 1)]
			var to_wp: Vector3 = wp_c - bfi_v.global_position
			if Vector2(to_wp.x, to_wp.z).length() < 16.0:
				if score_pts + 1 < _pending_targets.size():
					score_pts += 1
				else:
					AudioManager.play_mission_voice("cok1_5", "汤米：原来躲在虾岛这座废弃豪宅里……回去向迪亚兹复命！")
					_win(reward)
					return
			bfi_v.rotation.y = lerp_angle(bfi_v.rotation.y, atan2(-to_wp.x, -to_wp.z), clampf(delta * 4.2, 0.0, 1.0))
			var dist_thief: float = pl.global_position.distance_to(bfi_v.global_position)
			var tgt_s: float = 24.0 if dist_thief < 55.0 else 15.0
			bfi_v.current_speed = move_toward(bfi_v.current_speed, tgt_s, 14.0 * delta)
			var fw_b := Vector3(-sin(bfi_v.rotation.y), 0.0, -cos(bfi_v.rotation.y))
			bfi_v.velocity = Vector3(fw_b.x * bfi_v.current_speed, -0.5, fw_b.z * bfi_v.current_speed)
			bfi_v.move_and_slide()
			GameState.active_mission_meter_ratio = clampf(dist_thief / 175.0, 0.0, 1.0)
			GameState.set_gps_target(bfi_v.global_position, "偷钱贼沙滩车", Color(0.98, 0.68, 0.22))
			if dist_thief > 180.0:
				_fail("跟丢了偷钱贼的沙滩车！")
		return

	if active_mid == "shakedown":
		if sub_stage == 1:
			if GameState.active_interior_id == "int_mall":
				sub_stage = 2
				_spawn_mall_storefront_panes()
				for si_g: int in range(4):
					_spawn_foe(spawner, Vector3(414.0 + float(si_g - 1) * 8.0, 12.1, -1060.0 - float(si_g) * 18.0), "security", "pistol", 125.0, "mall_pig_guard")
				GameState.ensure_min_wanted_stars(2, 120.0, "北角商场打砸勒索", pl.global_position, false)
				AudioManager.play_mission_voice("bud1_3", "汤米：把这五家死硬店铺的 24 扇落地玻璃全给我打碎！")
		elif sub_stage == 2:
			var store_sums: Dictionary = {}
			var store_counts: Dictionary = {}
			var rem_total: int = 0
			for st_p: CardboardTargetPart in _storefront_targets:
				if st_p != null and is_instance_valid(st_p) and not st_p.broken:
					rem_total += 1
					var sk: String = st_p.store_id if st_p.store_id != "" else ("pane_%d" % st_p.lane_idx)
					store_sums[sk] = (store_sums.get(sk, Vector3.ZERO) as Vector3) + st_p.global_position
					store_counts[sk] = int(store_counts.get(sk, 0)) + 1
			var shop_blips: Array[Vector3] = []
			for sk_k: Variant in store_sums.keys():
				var cnt_s: int = maxi(1, int(store_counts[sk_k]))
				shop_blips.append((store_sums[sk_k] as Vector3) / float(cnt_s))
			_sync_multi_blips(shop_blips, Color(1.0, 0.36, 0.28))
			if rem_total == 0 or score_pts >= target_goal:
				_mall_window_nodes.clear()
				AudioManager.play_mission_voice("bud1_5", "商铺老板：别砸了！保护费我们交，全都交给维尔切蒂庄园！")
				_win(reward)
			else:
				_set_obj("砸碎北角购物中心剩余 %d 家商铺橱窗玻璃 (%d/%d)" % [shop_blips.size(), score_pts, target_goal], shop_blips[0], Color(1.0, 0.36, 0.28), false)
		return

	if active_mid == "bar_brawl":
		for al_b: NpcActor in _ally_npcs:
			if al_b != null and is_instance_valid(al_b) and not al_b.is_dead and al_b.global_position.distance_to(pl.global_position) > 18.0 and pl.current_vehicle == null:
				al_b.global_position = _ground(pl.global_position + Vector3(randf_range(-2.5, 2.5), 0.0, randf_range(-2.5, 2.5)), 0.1)
		if sub_stage == 1:
			var cafe_p := Vector3(240.9, 4.8, 1241.8)
			if pl.global_position.distance_to(cafe_p) < 15.0:
				sub_stage = 2
				mm.get("_target_enemies").clear()
				_spawn_foe(spawner, cafe_p + Vector3(-2.5, 0.0, 2.0), "security", "pistol", 140.0, "dbp_cafe_guard_1")
				_spawn_foe(spawner, cafe_p + Vector3(2.5, 0.0, -2.0), "security", "shotgun", 140.0, "dbp_cafe_guard_2")
				_set_obj("干掉海滨咖啡馆门前站岗的两名 DBP 安保人员！", cafe_p, Color(1.0, 0.42, 0.24), false)
				AudioManager.play_mission_voice("bud2_2", "汤米：把门口那两个穿制服的安保给我放倒！")
		elif sub_stage == 2:
			if _count_alive() == 0:
				sub_stage = 3
				mm.set("mission_timer", 300.0)
				var dbp_hq := Vector3(142.0, 4.6, 1020.0)
				if vcw != null:
					vcw.force_load_around(dbp_hq, 180.0)
				for di_g: int in range(4):
					_spawn_foe(spawner, dbp_hq + Vector3(-5.0 + float(di_g) * 3.4, 0.0, -3.0 + float(di_g % 2) * 5.0), "security", "uzi", 145.0, "dbp_hq_guard")
				_set_obj("限时 5 分钟捣毁华盛顿海滩的 DBP 安保公司大院！", dbp_hq, Color(1.0, 0.42, 0.24), false)
				AudioManager.play_mission_voice("bud2_4", "咖啡馆老板：是前面街区 DBP 安保公司逼我交的钱，别杀我！")
		elif sub_stage == 3:
			if _count_alive() == 0:
				sub_stage = 4
				for bi_f: int in range(2):
					var fp := Vector3(138.0 + float(bi_f) * 4.5, 4.5, 1038.0 + float(bi_f) * 6.0)
					var bike_f: VehicleActor = _spawn_veh(spawner, "pcj_600", fp, 0.0, "TRAFFIC", Color(0.16, 0.28, 0.62), "dbp_flee_bike_%d" % bi_f)
					if bike_f != null:
						_rival_vehicles.append(bike_f)
					_spawn_foe(spawner, fp + Vector3(0.8, 0.0, 0.0), "security", "uzi", 140.0, "dbp_flee_rider")
				_set_obj("两名残余安保骑摩托向大洋海滩南端逃窜，追上去斩草除根！", Vector3(138.0, 4.5, 1038.0), Color(1.0, 0.42, 0.24), false)
				AudioManager.play_mission_voice("bud2_6", "汤米：还有两个骑摩托跑了，别放走一个活口！")
		elif sub_stage == 4:
			if _count_alive() == 0:
				_win(reward)
		return

	if active_mid == "cop_land":
		var lockup_p := Vector3(457.28, 4.80, -333.10)
		var tarbrush_p := Vector3(466.8, 12.2, -1005.2)
		var estate_ret := Vector3(-378.5, 12.5, 552.7)
		var lance_ally: NpcActor = _ally_npcs[0] if not _ally_npcs.is_empty() else null
		if lance_ally != null and is_instance_valid(lance_ally):
			if lance_ally.is_dead:
				_fail("兰斯·万斯在行动中阵亡！")
				return
			if pl.current_vehicle != null and not lance_ally.in_vehicle and lance_ally._boarding_vehicle == null and lance_ally.global_position.distance_to(pl.global_position) < 18.0:
				lance_ally.board_vehicle_as_passenger(pl.current_vehicle, 0)
			elif pl.current_vehicle == null and lance_ally.in_vehicle:
				lance_ally.exit_passenger_vehicle()
			elif pl.current_vehicle == null and lance_ally.global_position.distance_to(pl.global_position) > 16.0 and sub_stage != 15:
				lance_ally.global_position = _ground(pl.global_position + Vector3(1.5, 0.0, 1.2), 0.1)
		if sub_stage == 1:
			var dist_lockup: float = pl.global_position.distance_to(lockup_p)
			if dist_lockup < 32.0 and GameState.wanted_level < 2:
				GameState.ensure_min_wanted_stars(2, 120.0, "诱捕巡警行动", pl.global_position, true)
			var want_door_open: bool = (GameState.wanted_level >= 1 and dist_lockup < 24.0)
			_set_garage_override("mission_copland", 1 if want_door_open else 0)
			if want_door_open and spawner != null:
				var valid_lured: Array[NpcActor] = []
				for lc: NpcActor in _copland_lured_cops:
					if lc != null and is_instance_valid(lc) and not lc.is_dead:
						valid_lured.append(lc)
				_copland_lured_cops = valid_lured
				while _copland_lured_cops.size() < 2:
					var off_x: float = -2.2 + float(_copland_lured_cops.size()) * 4.4
					var cop_n: NpcActor = spawner.spawn_npc("police", _ground(lockup_p + Vector3(off_x, 0.0, 10.5), 0.1), "copland_lure_cop")
					if cop_n == null:
						break
					cop_n.ai_state = "combat"
					cop_n._combat_enemy = pl
					_reg_entity(cop_n)
					_copland_lured_cops.append(cop_n)
				for lc_m: NpcActor in _copland_lured_cops:
					var to_in: Vector3 = lockup_p - lc_m.global_position
					to_in.y = 0.0
					if to_in.length() > 2.2:
						lc_m.global_position += to_in.normalized() * (4.4 * delta)
			var pl_in_box: bool = (absf(pl.global_position.x - lockup_p.x) < 7.4 and absf(pl.global_position.z - lockup_p.z) < 7.8)
			var cops_in_box: int = 0
			if spawner != null and "npcs" in spawner:
				for n_any: Variant in (spawner.get("npcs") as Array):
					var np: NpcActor = n_any as NpcActor
					if np != null and is_instance_valid(np) and not np.is_dead and np.npc_role == "police":
						if np.global_position.distance_to(lockup_p) < 10.5:
							cops_in_box += 1
			if pl_in_box and GameState.wanted_level >= 1 and cops_in_box >= 2:
				if pl.current_vehicle != null:
					pl.exit_current_vehicle()
				if lance_ally != null and is_instance_valid(lance_ally):
					if lance_ally.in_vehicle:
						lance_ally.exit_passenger_vehicle()
					lance_ally.global_position = _ground(lockup_p + Vector3(1.4, 0.0, -1.0), 0.1)
				_set_garage_override("mission_copland", 0)
				sub_stage = 15
				aux_timer = 2.3
				AudioManager.play_sfx("melee", -2.0, 0.94)
				GameState.show_subtitle("巡警：站住，不许动——呃啊！！（车库卷帘门落下，一阵闷响）", 2.4)
		elif sub_stage == 15:
			aux_timer -= delta
			if aux_timer > 0.6 and int(aux_timer * 5.0) % 2 == 0:
				pass
			if aux_timer <= 0.0:
				for lc_rm: NpcActor in _copland_lured_cops:
					if lc_rm != null and is_instance_valid(lc_rm):
						lc_rm.queue_free()
				_copland_lured_cops.clear()
				if spawner != null and "npcs" in spawner:
					var rm_extra: int = 0
					for n_any2: Variant in (spawner.get("npcs") as Array):
						var np2: NpcActor = n_any2 as NpcActor
						if np2 != null and is_instance_valid(np2) and not np2.is_dead and np2.npc_role == "police" and np2.global_position.distance_to(lockup_p) < 11.0:
							np2.queue_free()
							rm_extra += 1
							if rm_extra >= 2:
								break
				GameState.clear_wanted(false)
				if pl.has_method("set_outfit_by_index"):
					pl.set_outfit_by_index(5)
				if lance_ally != null and is_instance_valid(lance_ally) and lance_ally.visuals != null:
					lance_ally.visuals.setup_style("cop", 7)
				_set_garage_override("mission_copland", 1)
				sub_stage = 2
				var cop_car: VehicleActor = _spawn_veh(spawner, "police", lockup_p + Vector3(0.0, 0.2, 10.2), 0.0, "PARKED", Color(0.16, 0.44, 0.28), "copland_cruiser")
				mm.set("_target_vehicle", cop_car)
				_set_obj("你与兰斯已换上 VCPD 警服！驾驶警车潜入北角大型购物中心【塔布拉什咖啡厅】安放定时炸弹", Vector3(380.1, 11.8, -999.0), Color(0.36, 0.82, 1.0), true)
				AudioManager.play_mission_voice("bud3_2", "兰斯：这身警服还挺合身！快开警车去北角商场咖啡厅装炸弹！")
		elif sub_stage == 2:
			if GameState.active_interior_id == "int_mall":
				_set_obj("走进商场一层塔布拉什咖啡厅柜台安放引信炸弹！", tarbrush_p, Color(1.0, 0.36, 0.24), true)
				if pl.global_position.distance_to(tarbrush_p) < 4.5:
					sub_stage = 3
					aux_timer = 5.0
					AudioManager.play_sfx("reload", -2.5, 1.0)
					_set_obj("定时炸弹已启动（5 秒引爆）！立刻撤出咖啡厅！！", Vector3(380.1, 12.0, -1000.5), Color(1.0, 0.22, 0.22), true)
					AudioManager.play_mission_voice("bud3_3", "汤米：五秒引信已点火——兰斯，快往外跑！！")
		elif sub_stage == 3:
			aux_timer -= delta
			if aux_timer <= 0.0:
				sub_stage = 4
				GameState.set_meta("tarbrush_exploded", true)
				if GameState.city_root != null and GameState.city_root.has_method("_sync_all_dynamic_landmarks"):
					GameState.city_root.call("_sync_all_dynamic_landmarks")
				WeaponSystem.spawn_explosion(get_parent(), tarbrush_p, 9.5, 220.0, null)
				GameState.ensure_min_wanted_stars(5, 240.0, "北角购物中心爆炸案", pl.global_position, true)
				_set_obj("咖啡厅已被炸毁！突破五星联邦重围逃回海星岛维尔切蒂庄园！", estate_ret, Color(0.98, 0.42, 0.84), true)
		elif sub_stage == 4:
			if GameState.active_interior_id == "" and pl.global_position.distance_to(estate_ret) < 15.0:
				GameState.clear_wanted(false)
				_win(reward)
		return

	if active_mid == "the_job":
		if _ally_npcs.size() >= 2:
			if (_ally_npcs[0] == null or not is_instance_valid(_ally_npcs[0]) or _ally_npcs[0].is_dead) and sub_stage < 5:
				_fail("保险库爆破专家卡姆·琼斯阵亡，银行劫案失败！")
				return
			if _ally_npcs[1] == null or not is_instance_valid(_ally_npcs[1]) or _ally_npcs[1].is_dead:
				_fail("重火力掩护手菲尔·卡西迪阵亡，银行劫案失败！")
				return
			if sub_stage >= 2 and sub_stage <= 5 and _ally_npcs[0] != null and is_instance_valid(_ally_npcs[0]):
				GameState.active_mission_meter_label = "CAM"
				GameState.active_mission_meter_color = Color(0.36, 0.88, 0.98)
				GameState.active_mission_meter_ratio = clampf(_ally_npcs[0].hp / maxf(1.0, _ally_npcs[0].max_hp), 0.0, 1.0)
		var bank_door := Vector3(-896.5, 7.0, 341.0)
		var vault_pos := Vector3(-918.0, 6.5, 331.5)
		var mgr_office := Vector3(-916.5, 10.8, 346.5)
		var pns_lh := Vector3(-1108.5, 5.2, 392.0)
		var cam_home := Vector3(-862.0, 5.0, 295.0)
		if sub_stage == 1:
			var heist_v: VehicleActor = mm.get("_target_vehicle") as VehicleActor
			if pl.current_vehicle != null and pl.current_vehicle == heist_v:
				for ci_j2: int in range(_ally_npcs.size()):
					var cr_a: NpcActor = _ally_npcs[ci_j2]
					if cr_a != null and is_instance_valid(cr_a) and not cr_a.in_vehicle and cr_a._boarding_vehicle == null:
						cr_a.board_vehicle_as_passenger(heist_v, ci_j2)
			if pl.global_position.distance_to(bank_door) < 13.0:
				sub_stage = 2
				for cr_ex: NpcActor in _ally_npcs:
					if cr_ex != null and is_instance_valid(cr_ex) and cr_ex.in_vehicle:
						cr_ex.exit_passenger_vehicle()
				if pl.current_vehicle != null:
					pl.exit_current_vehicle()
				if pl.has_method("set_outfit_by_index"):
					pl.set_outfit_by_index(8)
				_set_obj("已换上劫案面具服！步入大腐败银行大厅，保护开锁专家卡姆与菲尔攻向金库大门", bank_door, Color(0.98, 0.78, 0.24), true)
				AudioManager.play_mission_voice("bk4_12a", "汤米：希拉里在街区兜圈接应，卡姆、菲尔，戴好面具进银行！")
		elif sub_stage == 2:
			if GameState.active_interior_id == "int_bank":
				for ci_in: int in range(mini(2, _ally_npcs.size())):
					var cr_in: NpcActor = _ally_npcs[ci_in]
					if cr_in != null and is_instance_valid(cr_in) and cr_in.global_position.distance_to(pl.global_position) > 25.0:
						cr_in.global_position = pl.global_position + Vector3(-1.4 + float(ci_in) * 2.8, 0.0, 1.2)
				if mm.get("_target_enemies").is_empty():
					for bi_g: int in range(3):
						_spawn_foe(spawner, Vector3(-909.0 - float(bi_g) * 3.0, 6.5, 336.0 + float(bi_g) * 3.0), "security", "pistol", 130.0, "bank_guard")
				if _count_alive() == 0 and pl.global_position.distance_to(vault_pos) < 8.0:
					sub_stage = 3
					_vip_npc = spawner.spawn_npc("civilian", mgr_office, "bank_manager")
					if _vip_npc != null:
						_reg_entity(_vip_npc)
					_set_obj("金库电子锁需行长密码！上二楼行长办公室押解银行行长下来开锁", mgr_office, Color(0.98, 0.78, 0.24), true)
					AudioManager.play_mission_voice("bk4_14b", "卡姆：这老式铁门改了电子密码！汤米，去楼上办公室把银行行长揪下来！")
		elif sub_stage == 3:
			if pl.global_position.distance_to(mgr_office) < 5.5:
				sub_stage = 4
				_set_obj("已控制银行行长！将行长押回金库大门前输入密码", vault_pos, Color(0.98, 0.78, 0.24), true)
		elif sub_stage == 4:
			if _vip_npc != null and is_instance_valid(_vip_npc):
				_vip_npc.global_position = _vip_npc.global_position.lerp(pl.global_position + Vector3(1.2, 0.0, 0.8), clampf(delta * 4.0, 0.0, 1.0))
			if pl.global_position.distance_to(vault_pos) < 6.5:
				sub_stage = 5
				mm.get("_target_enemies").clear()
				for sw_i: int in range(5):
					var sw: NpcActor = spawner.spawn_npc("swat", Vector3(-905.0 - float(sw_i % 3) * 3.2, 6.5, 336.0 + float(sw_i / 3) * 5.0), "bank_breach_swat")
					if sw != null:
						sw.ai_state = "combat"
						sw._combat_enemy = pl
						_reg_entity(sw)
						mm.get("_target_enemies").append(sw)
				if mm.has_method("_spawn_briefcase"):
					mm.call("_spawn_briefcase", vault_pos + Vector3(-1.5, 0.1, 0.0))
				GameState.ensure_min_wanted_stars(4, 240.0, "大腐败银行特大劫案", pl.global_position, true)
				_set_obj("警报触发，SWAT 特警强攻突入大厅！夺取金库现钞箱杀出银行正门！", vault_pos, Color(1.0, 0.28, 0.28), true)
				AudioManager.play_mission_voice("bk4_19a", "特警指挥官：银行已被包围！突击队绳降强攻，格杀勿论！")
		elif sub_stage == 5:
			if GameState.active_interior_id == "":
				sub_stage = 6
				var esc_cab: VehicleActor = _spawn_veh(spawner, "kaufman_cab", Vector3(-888.5, 5.8, 341.0), 0.0, "PARKED", Color(0.98, 0.82, 0.16), "hilary_getaway")
				mm.set("_target_vehicle", esc_cab)
				_set_obj("希拉里驾车接应时中弹牺牲！夺取接应出租车冲进小哈瓦那喷漆室消除四星通缉，再返回卡姆安全屋！", pns_lh, Color(0.32, 0.96, 0.62), true)
				AudioManager.play_mission_voice("bk4_19b", "菲尔：希拉里替咱们挡枪倒下了！快上车冲去喷漆室甩掉条子！")
		elif sub_stage == 6:
			if GameState.wanted_level == 0:
				_set_obj("通缉已解除！携金库巨款返回卡姆·琼斯安全屋分赃", cam_home, Color(0.32, 0.96, 0.62), true)
				if pl.global_position.distance_to(cam_home) < 12.0:
					_win(reward)
		return

	if active_mid == "cap_the_collector":
		if _count_alive() == 0:
			AudioManager.play_mission_voice("cap1_12", "汤米：想替桑尼收我的税？下辈子吧！")
			_win(reward)
			return
		var cur_stop: Dictionary = _collector_route[mini(_collector_idx, _collector_route.size() - 1)]
		var stop_p: Vector3 = cur_stop["pos"] as Vector3
		var sbike: VehicleActor = _rival_vehicles[0] if not _rival_vehicles.is_empty() else null
		aux_timer += delta
		if sbike != null and is_instance_valid(sbike) and not sbike.is_destroyed:
			var to_st: Vector3 = stop_p - sbike.global_position
			if Vector2(to_st.x, to_st.z).length() > 9.0:
				sbike.rotation.y = lerp_angle(sbike.rotation.y, atan2(-to_st.x, -to_st.z), clampf(delta * 4.0, 0.0, 1.0))
				sbike.current_speed = move_toward(sbike.current_speed, 21.0, 14.0 * delta)
				var fw_m := Vector3(-sin(sbike.rotation.y), 0.0, -cos(sbike.rotation.y))
				sbike.velocity = Vector3(fw_m.x * sbike.current_speed, -0.5, fw_m.z * sbike.current_speed)
				sbike.move_and_slide()
				for en_r: Variant in (mm.get("_target_enemies") as Array):
					if en_r is NpcActor and is_instance_valid(en_r) and not (en_r as NpcActor).is_dead:
						(en_r as NpcActor).global_position = sbike.global_position + Vector3(0.8, 0.2, 0.0)
				aux_timer = 0.0
			elif aux_timer >= 24.0:
				aux_timer = 0.0
				GameState.spend_cash(mini(GameState.cash, 200))
				_collector_idx += 1
				GameState.active_mission_counter_text = "%d / %d" % [_collector_idx, _collector_route.size()]
				if _collector_idx >= _collector_route.size():
					_fail("弗雷利家族收账人已洗劫完你名下的全部商业资产！")
					return
				var nxt_nm: String = String(_collector_route[_collector_idx]["name"])
				_set_obj("一处产业已被强征！收账双匪正骑桑切斯赶往【%s】，立刻追上去干掉他们！" % nxt_nm, _collector_route[_collector_idx]["pos"] as Vector3, Color(1.0, 0.34, 0.26), false)
				AudioManager.play_mission_voice("cap1_4", "黑手党收账员：这家店榨干了，骑车去汤米下一处场子收钱！")
			GameState.set_gps_target(sbike.global_position, "黑手党收账摩托", Color(1.0, 0.34, 0.26))
		return

	if active_mid == "jury_fury":
		for j_ped: NpcActor in _ally_npcs:
			if j_ped != null and is_instance_valid(j_ped) and j_ped.is_dead:
				_fail("你弄死了陪审员！肯严令只能砸车恐吓不能杀人！")
				return
		var smashed: int = 0
		var active_blips: Array[Vector3] = []
		for jc: VehicleActor in _rival_vehicles:
			if jc == null or not is_instance_valid(jc) or jc.is_destroyed or jc.hp < jc.max_hp * 0.55:
				smashed += 1
			else:
				active_blips.append(jc.global_position)
		_sync_multi_blips(active_blips, Color(0.98, 0.78, 0.24))
		GameState.active_mission_counter_text = "%d / 2" % smashed
		if smashed >= 2:
			AudioManager.play_mission_voice("law3_4", "陪审员：别砸了！我判桑尼的人无罪还不行吗！！")
			_win(reward)
		elif not active_blips.is_empty():
			GameState.set_gps_target(active_blips[0], "陪审员座驾 (%d/2)" % smashed, Color(0.98, 0.78, 0.24))
		return

	if active_mid == "riot":
		var depot_p := Vector3(145.0, 4.5, 695.0)
		if sub_stage == 1:
			if pl.global_position.distance_to(Vector3(97.5, 4.4, 1133.6)) < 6.5:
				sub_stage = 2
				if pl.has_method("set_outfit_by_index"):
					pl.set_outfit_by_index(2)
				if vcw != null:
					vcw.force_load_around(depot_p, 180.0)
				mm.get("_target_enemies").clear()
				for wi_r: int in range(6):
					_spawn_foe(spawner, depot_p + Vector3(-6.0 + float(wi_r) * 2.4, 0.0, -3.0 + float(wi_r % 2) * 4.5), "spandex", "", 100.0, "striking_worker")
				for ti_r: int in range(3):
					var trk: VehicleActor = _spawn_veh(spawner, "spand_express", depot_p + Vector3(-10.0 + float(ti_r) * 10.0, 0.2, 14.0), 0.0, "PARKED", Color(0.88, 0.90, 0.96), "riot_truck_%d" % ti_r)
					if trk != null:
						_rival_vehicles.append(trk)
				_set_obj("已换上工装！前往斯潘德货运场站痛揍至少 4 名罢工工人挑起全面暴动！", depot_p, Color(0.98, 0.62, 0.22), true)
		elif sub_stage == 2:
			if _count_alive() <= 2:
				sub_stage = 3
				for si_r: int in range(3):
					_spawn_foe(spawner, depot_p + Vector3(-6.0 + float(si_r) * 6.0, 0.0, 10.0), "security", "pistol", 125.0, "depot_guard")
				_set_obj("货运场站暴动已点燃！炸毁院内全部 3 辆斯潘德快递厢式货车 (0/3)", depot_p + Vector3(0.0, 0.0, 14.0), Color(1.0, 0.34, 0.22), false)
				AudioManager.play_mission_voice("law4_1b", "货运场保安：工人们暴动了！守住那三辆快递卡车！")
		elif sub_stage == 3:
			var left_trks: Array[Vector3] = []
			for tr_v: VehicleActor in _rival_vehicles:
				if tr_v != null and is_instance_valid(tr_v) and not tr_v.is_destroyed:
					left_trks.append(tr_v.global_position)
			_sync_multi_blips(left_trks, Color(1.0, 0.34, 0.22))
			if left_trks.is_empty():
				_win(reward)
			else:
				_set_obj("摧毁场站内剩余斯潘德快递货车 (%d/3)" % (3 - left_trks.size()), left_trks[0], Color(1.0, 0.34, 0.22), false)
		return

	if active_mid == "treacherous_swine":
		var gonz_p := Vector3(476.8, 5.0, -30.4)
		var pns_vp := Vector3(325.0, 4.5, -435.0)
		if sub_stage == 1:
			if pl.global_position.distance_to(gonz_p) < 14.0:
				sub_stage = 2
				mm.get("_target_enemies").clear()
				_vip_npc = _spawn_foe(spawner, gonz_p + Vector3(0.0, 0.0, 4.0), "gonzalez", "", 185.0, "gonzalez_target")
				_spawn_foe(spawner, gonz_p + Vector3(-3.0, 0.0, -2.0), "diaz", "uzi", 140.0, "gonzalez_guard_1")
				_spawn_foe(spawner, gonz_p + Vector3(3.0, 0.0, -2.0), "diaz", "pistol", 140.0, "gonzalez_guard_2")
				_set_obj("冈萨雷斯惊慌逃向街面！用电锯处决叛徒冈萨雷斯！", gonz_p, Color(1.0, 0.32, 0.28), false)
				AudioManager.play_mission_voice("col1_4", "冈萨雷斯：救命啊！科尔特斯派了个拿电锯的疯子来砍我！")
		elif sub_stage == 2:
			if _vip_npc == null or not is_instance_valid(_vip_npc) or _vip_npc.is_dead:
				sub_stage = 3
				GameState.ensure_min_wanted_stars(2, 120.0, "当街电锯凶杀", pl.global_position, true)
				_set_obj("冈萨雷斯已伏诛！驾车驶入罪恶角喷漆室清洗血迹消除两星通缉", pns_vp, Color(0.32, 0.96, 0.62), true)
			else:
				GameState.set_gps_target(_vip_npc.global_position, "叛徒冈萨雷斯", Color(1.0, 0.32, 0.28))
		elif sub_stage == 3:
			if GameState.wanted_level == 0 or pl.global_position.distance_to(pns_vp) < 9.0:
				GameState.clear_wanted(false)
				_win(reward)
		return

	if active_mid == "mall_shootout":
		var mall_meet := Vector3(6.1, 9.1, 937.1)
		var pier_ret := Vector3(-396.5, 2.2, 1344.2)
		if sub_stage == 1:
			if pl.global_position.distance_to(mall_meet) < 8.5:
				sub_stage = 2
				mm.get("_target_enemies").clear()
				var pierre_bike: VehicleActor = _spawn_veh(spawner, "pcj_600", Vector3(24.0, 4.3, 912.0), 0.0, "TRAFFIC", Color(0.22, 0.44, 0.86), "pierre_escape_bike")
				if pierre_bike != null:
					_rival_vehicles.append(pierre_bike)
				_vip_npc = _spawn_foe(spawner, Vector3(22.5, 4.3, 912.0), "forelli", "pistol", 165.0, "french_courier_pierre")
				for gi_m: int in range(4):
					_spawn_foe(spawner, mall_meet + Vector3(-5.0 + float(gi_m) * 3.5, 0.0, -4.0), "security", "uzi", 135.0, "french_gign_agent")
				_set_obj("法国特工突袭搅局！信使皮埃尔携制导芯片夺路逃窜，追杀皮埃尔夺取芯片箱！", Vector3(22.5, 4.3, 912.0), Color(1.0, 0.38, 0.26), false)
				AudioManager.play_mission_voice("col2_10", "法国特工：法国安全局！放下导弹芯片立刻投降！")
		elif sub_stage == 2:
			if _vip_npc == null or not is_instance_valid(_vip_npc) or _vip_npc.is_dead:
				sub_stage = 3
				var drop_c: Vector3 = _ground(pl.global_position + Vector3(1.5, 0.0, 1.5), 0.14) if _vip_npc == null else _ground(_vip_npc.global_position, 0.14)
				if mm.has_method("_spawn_briefcase"):
					mm.call("_spawn_briefcase", drop_c)
				GameState.ensure_min_wanted_stars(2, 120.0, "抢夺军方制导芯片", pl.global_position, true)
				_set_obj("拾取掉落的导弹制导芯片手提箱！", drop_c, Color(0.98, 0.82, 0.24), true)
			else:
				GameState.set_gps_target(_vip_npc.global_position, "法国信使皮埃尔", Color(1.0, 0.38, 0.26))
		elif sub_stage == 3:
			var bc_m: Node3D = mm.get("_briefcase_node") as Node3D
			if bc_m == null or not is_instance_valid(bc_m) or pl.global_position.distance_to(bc_m.global_position) < 4.5:
				sub_stage = 4
				if bc_m != null and is_instance_valid(bc_m):
					bc_m.visible = false
				_set_obj("制导芯片已到手！突破封锁将芯片安全送回二号码头科尔特斯游艇", pier_ret, Color(0.98, 0.78, 0.24), true)
		elif sub_stage == 4:
			if pl.global_position.distance_to(pier_ret) < 12.0:
				GameState.clear_wanted(false)
				_win(reward)
		return

	if active_mid == "guardian_angels":
		var alley_deal := Vector3(198.0, 4.4, 922.0)
		if sub_stage == 1:
			if pl.global_position.distance_to(Vector3(154.8, 4.2, 1193.6)) < 7.5:
				sub_stage = 2
				pl.give_weapon("ruger", true)
				var lance_car: VehicleActor = _spawn_veh(spawner, "infernus", Vector3(160.5, 4.2, 1188.0), 0.0, "PARKED", Color(0.96, 0.96, 0.98), "lance_white_infernus")
				mm.set("_target_vehicle", lance_car)
				_set_obj("已取得克鲁格步枪！与兰斯驾驶白色炼狱跑车赶赴华盛顿后巷高台掩护迪亚兹交易", alley_deal, Color(0.98, 0.78, 0.24), true)
				AudioManager.play_mission_voice("col3_10", "兰斯：好枪！上我的白色跑车，迪亚兹和古巴人的交易马上开始了！")
		elif sub_stage == 2:
			if pl.global_position.distance_to(alley_deal) < 18.0:
				sub_stage = 3
				_vip_npc = spawner.spawn_npc("gang", _ground(alley_deal, 0.1), "diaz_vip_deal")
				if _vip_npc != null:
					if _vip_npc.visuals != null:
						_vip_npc.visuals.setup_style("diaz", 1)
					_vip_npc.max_hp = 450.0
					_vip_npc.hp = 450.0
					_reg_entity(_vip_npc)
				GameState.active_mission_meter_label = "DIAZ"
				GameState.active_mission_meter_ratio = 1.0
				GameState.active_mission_meter_color = Color(0.98, 0.56, 0.24)
				mm.get("_target_enemies").clear()
				for hi_g: int in range(6):
					_spawn_foe(spawner, alley_deal + Vector3(-14.0 + float(hi_g) * 5.2, 0.0, 16.0 + float(hi_g % 2) * 6.0), "haitian", "uzi", 130.0, "haitian_crasher")
				_set_obj("海地帮杀手冲进后巷劫货！保护里卡多·迪亚兹并歼灭全部海地伏兵！", alley_deal, Color(1.0, 0.36, 0.26), false)
		elif sub_stage == 3:
			if _vip_npc == null or not is_instance_valid(_vip_npc) or _vip_npc.is_dead:
				_fail("里卡多·迪亚兹在火拼中身亡！")
				return
			GameState.active_mission_meter_ratio = clampf(_vip_npc.hp / maxf(1.0, _vip_npc.max_hp), 0.0, 1.0)
			if _count_alive() == 0:
				sub_stage = 4
				var pl_bike: VehicleActor = _spawn_veh(spawner, "sanchez", alley_deal + Vector3(4.0, 0.2, 4.0), 0.0, "PARKED", Color(0.92, 0.24, 0.18), "ga_player_sanchez")
				var thief_bike: VehicleActor = _spawn_veh(spawner, "sanchez", alley_deal + Vector3(0.0, 0.2, -18.0), 0.0, "TRAFFIC", Color(0.22, 0.36, 0.88), "ga_haitian_thief_bike")
				if pl_bike != null:
					mm.set("_target_vehicle", pl_bike)
				if thief_bike != null:
					_rival_vehicles.append(thief_bike)
				_spawn_foe(spawner, alley_deal + Vector3(0.5, 0.2, -18.0), "haitian", "uzi", 150.0, "haitian_bag_snatcher")
				_set_obj("海地飞车贼抢走了迪亚兹的货款箱！骑上旁边的桑切斯越野摩托追杀劫匪夺回货款！", alley_deal + Vector3(0.0, 0.2, -18.0), Color(1.0, 0.36, 0.26), false)
				AudioManager.play_mission_voice("col3_14", "迪亚兹：那个海地杂碎骑摩托抢走了老子的钱！快骑那辆摩托追回来！")
		elif sub_stage == 4:
			if _count_alive() == 0:
				sub_stage = 5
				_set_obj("货款手提箱已夺回！返回后巷把货款交还给里卡多·迪亚兹", alley_deal, Color(0.98, 0.78, 0.24), true)
		elif sub_stage == 5:
			if pl.global_position.distance_to(alley_deal) < 10.0:
				AudioManager.play_mission_voice("col3_15", "迪亚兹：干得漂亮，小子！以后来海星岛替我办事，少不了你的好处！")
				_win(reward)
		return

	if active_mid == "sir_yes_sir":
		var tank_v: VehicleActor = mm.get("_target_vehicle") as VehicleActor
		var lockup_tank := Vector3(-832.72, 5.20, 1498.45)
		var army_depot := Vector3(-1047.51, 4.40, 477.14)
		if tank_v == null or not is_instance_valid(tank_v) or tank_v.is_destroyed:
			_fail("军方犀牛主战坦克已被摧毁！")
			return
		if sub_stage == 1:
			var to_depot: Vector3 = army_depot - tank_v.global_position
			to_depot.y = 0.0
			_set_garage_override("mission_havana_tank", 1 if to_depot.length() < 26.0 else 0)
			if to_depot.length() < 8.0:
				_set_garage_override("mission_havana_tank", 0)
				_fail("军方护送车队已驶入小哈瓦那军用仓库并锁门，任务失败！")
				return
			tank_v.global_position += to_depot.normalized() * (3.6 * delta)
			GameState.set_gps_target(tank_v.global_position, "押运中的犀牛坦克", Color(0.98, 0.78, 0.24))
			if pl.current_vehicle == tank_v:
				_set_garage_override("mission_havana_tank", 0)
				sub_stage = 2
				custom_meter = 0.0
				GameState.active_mission_meter_label = "DETONATION"
				GameState.active_mission_meter_color = Color(1.0, 0.28, 0.24)
				GameState.active_mission_meter_ratio = 0.0
				GameState.ensure_min_wanted_stars(3, 180.0, "劫持军方主战坦克", pl.global_position, true)
				_spawn_glow_marker(lockup_tank, Color(0.32, 0.96, 0.56), 3.6, 3.0)
				_set_obj("警告：坦克防盗自毁倒计时已启动！赶在自毁槽蓄满前将犀牛坦克驶入罪恶港秘密车库！", lockup_tank, Color(0.32, 0.96, 0.56), true)
				AudioManager.play_mission_voice("col4_14", "车载警报：未经授权驾驶！自毁引爆程序已启动！")
		elif sub_stage == 2:
			custom_meter += delta / 145.0
			GameState.active_mission_meter_ratio = clampf(custom_meter, 0.0, 1.0)
			if custom_meter >= 1.0:
				WeaponSystem.spawn_explosion(get_parent(), tank_v.global_position, 12.0, 9999.0, null)
				_fail("坦克自毁程序已引爆！")
				return
			var dist_tank_bay: float = tank_v.global_position.distance_to(lockup_tank)
			_set_garage_override("mission_sir_yes_sir", 1 if dist_tank_bay < 26.0 else 0)
			if dist_tank_bay < 9.5:
				if pl.current_vehicle == tank_v:
					pl.exit_current_vehicle()
				_set_garage_override("mission_sir_yes_sir", 0)
				GameState.clear_wanted(false)
				_win(reward)
		return

	if active_mid == "all_hands_on_deck":
		if _vip_npc == null or not is_instance_valid(_vip_npc) or _vip_npc.is_dead:
			_fail("科尔特斯上校在甲板战斗中阵亡！")
			return
		GameState.active_mission_meter_ratio = clampf(_vip_npc.hp / maxf(1.0, _vip_npc.max_hp), 0.0, 1.0)
		var boats_alive: int = 0
		for rv_a: VehicleActor in _rival_vehicles:
			if rv_a != null and is_instance_valid(rv_a) and not rv_a.is_destroyed:
				boats_alive += 1
		if _count_alive() == 0 and (sub_stage < 3 or boats_alive == 0):
			sub_stage += 1
			if sub_stage == 2:
				_spawn_ahod_wave(2, spawner)
				_set_obj("第 2/3 波封锁线：炸开河口特工封锁艇并肃清登船突击队！", _vip_npc.global_position, Color(0.98, 0.78, 0.24), false)
			elif sub_stage == 3:
				_spawn_ahod_wave(3, spawner)
				_set_obj("第 3/3 波空中突袭：击落盘旋游艇上空的法国武装直升机与空降兵！", _vip_npc.global_position, Color(1.0, 0.36, 0.24), false)
				AudioManager.play_mission_voice("col5_12", "科尔特斯：小心头顶，维尔切蒂先生！他们派武装直升机过来了！")
			else:
				_win(reward)
		return

	if active_mid == "death_row":
		var hosp_dt := Vector3(-871.0, 4.4, -1155.5)
		if _vip_npc == null or not is_instance_valid(_vip_npc) or _vip_npc.is_dead:
			_fail("兰斯·万斯未能挺过酷刑！")
			return
		if sub_stage == 1:
			custom_meter -= delta / 185.0
			GameState.active_mission_meter_ratio = clampf(custom_meter, 0.0, 1.0)
			if custom_meter <= 0.0:
				_fail("赶到太迟，兰斯已在废车场气绝身亡！")
				return
			if pl.global_position.distance_to(_vip_npc.global_position) < 6.5 and _count_alive() == 0:
				sub_stage = 2
				GameState.active_mission_meter_ratio = -1.0
				for ci_d: int in range(2):
					var chase_c: VehicleActor = _spawn_veh(spawner, "comet", Vector3(-1185.0, 4.6, -12.0 + float(ci_d) * 7.0), 0.0, "TRAFFIC", Color(0.86, 0.22, 0.26), "diaz_pursuit_comet_%d" % ci_d)
					if chase_c != null:
						_rival_vehicles.append(chase_c)
				_set_obj("兰斯已解救！撞开迪亚兹追杀跑车，火速将重伤的兰斯送往市中心舒曼医院！", hosp_dt, Color(0.32, 0.96, 0.58), true)
				AudioManager.play_mission_voice("resc_4", "兰斯：我就知道你会来救我，汤米……先送我去医院，回头咱们宰了迪亚兹！")
		elif sub_stage == 2:
			_vip_npc.global_position = pl.global_position + Vector3(0.8, 0.2, 0.5)
			if pl.global_position.distance_to(hosp_dt) < 13.0:
				_win(reward)
		return

	if active_mid == "rub_out":
		var lance_ally: NpcActor = _ally_npcs[0] if not _ally_npcs.is_empty() else null
		if lance_ally == null or not is_instance_valid(lance_ally) or lance_ally.is_dead:
			_fail("兰斯·万斯在进攻庄园时阵亡！")
			return
		GameState.active_mission_meter_ratio = clampf(lance_ally.hp / maxf(1.0, lance_ally.max_hp), 0.0, 1.0)
		if sub_stage == 1:
			if GameState.active_interior_id == "int_mansion" or (_count_alive() == 0 and pl.global_position.distance_to(Vector3(-354.0, 5.0, 580.6)) < 12.0):
				sub_stage = 2
				if vcw != null and GameState.active_interior_id != "int_mansion" and vcw.has_method("set_active_interior"):
					vcw.call("set_active_interior", "int_mansion")
					pl.teleport_to_world_pos(Vector3(-338.5, 4.6, 578.8), deg_to_rad(270.0))
				lance_ally.global_position = pl.global_position + Vector3(1.5, 0.0, 1.0)
				mm.get("_target_enemies").clear()
				_vip_npc = _spawn_foe(spawner, Vector3(-378.5, 19.3, 592.0), "diaz", "uzi", 420.0, "boss_ricardo_diaz")
				for di_m: int in range(4):
					_spawn_foe(spawner, Vector3(-378.5 + float(di_m - 1) * 3.5, 13.5, 575.0 + float(di_m % 2) * 5.0), "diaz", "carbine", 160.0, "mansion_stair_guard")
				_set_obj("杀上庄园大厅主楼梯攻入二层监控书房，彻底铲除毒枭里卡多·迪亚兹！", Vector3(-378.5, 19.3, 592.0), Color(1.0, 0.32, 0.26), true)
				AudioManager.play_mission_voice("ass_12", "迪亚兹：兰斯你这吃里扒外的叛徒！来人，把他们两个全给我打成筛子！")
		elif sub_stage == 2:
			if _vip_npc == null or not is_instance_valid(_vip_npc) or _vip_npc.is_dead:
				_win(reward)
		return

	if active_mid == "spilling_the_beans":
		var malibu_p := Vector3(491.0, 4.4, 77.7)
		var ship_bridge := Vector3(-625.0, 9.2, 1348.0)
		var pw_ret := Vector3(-1062.6, 5.0, 278.8)
		if sub_stage == 1:
			if GameState.active_interior_id == "int_club" or pl.global_position.distance_to(malibu_p) < 8.5:
				sub_stage = 2
				if vcw != null:
					vcw.force_load_around(ship_bridge, 220.0)
				mm.get("_target_enemies").clear()
				for si_b: int in range(5):
					_spawn_foe(spawner, ship_bridge + Vector3(-5.0 + float(si_b) * 2.6, -1.5, -6.0 + float(si_b % 2) * 5.0), "security", "uzi", 135.0, "freighter_guard")
				_set_obj("肯特·保罗招供雕版情报在罪恶港货轮船长手里！登船攻上驾驶室逼问航运主管", ship_bridge, Color(0.98, 0.78, 0.24), true)
		elif sub_stage == 2:
			if pl.global_position.distance_to(ship_bridge) < 8.5 and _count_alive() <= 1:
				sub_stage = 3
				GameState.ensure_min_wanted_stars(2, 120.0, "强闯港口远洋货轮", pl.global_position, true)
				_set_obj("已逼问出假钞雕版交接时间！撤离货轮返回小海地印钞厂向欧内斯特复命", pw_ret, Color(0.32, 0.96, 0.62), true)
				AudioManager.play_mission_voice("cnt1_2", "航运主管：别开枪！印钞雕版明天由女信使乘直升机送来港口停机坪！")
		elif sub_stage == 3:
			if pl.global_position.distance_to(pw_ret) < 10.5 or GameState.active_interior_id == "int_printworks":
				GameState.clear_wanted(false)
				_win(reward)
		return

	if active_mid == "hit_the_courier":
		var pw_ret2 := Vector3(-1062.6, 5.0, 278.8)
		if sub_stage == 1:
			var courier_car: VehicleActor = _rival_vehicles[1] if _rival_vehicles.size() > 1 else null
			if _vip_npc != null and is_instance_valid(_vip_npc) and not _vip_npc.is_dead:
				if courier_car != null and is_instance_valid(courier_car) and not courier_car.is_destroyed:
					if pl.global_position.distance_to(_vip_npc.global_position) < 42.0 and not _vip_npc.in_vehicle and _vip_npc._boarding_vehicle == null:
						_vip_npc.board_vehicle_as_passenger(courier_car, 0)
					if _vip_npc.in_vehicle:
						courier_car.has_ai_driver = true
						var esc_to: Vector3 = pw_ret2 - courier_car.global_position
						if Vector2(esc_to.x, esc_to.z).length() < 18.0:
							_vip_npc.exit_passenger_vehicle()
						else:
							courier_car.rotation.y = lerp_angle(courier_car.rotation.y, atan2(-esc_to.x, -esc_to.z), clampf(delta * 3.2, 0.0, 1.0))
							courier_car.current_speed = move_toward(courier_car.current_speed, 18.5, 11.0 * delta)
							var fw_cc := Vector3(-sin(courier_car.rotation.y), 0.0, -cos(courier_car.rotation.y))
							courier_car.velocity = Vector3(fw_cc.x * courier_car.current_speed, -0.5, fw_cc.z * courier_car.current_speed)
							courier_car.move_and_slide()
				elif courier_car != null and courier_car.is_destroyed and _vip_npc.in_vehicle:
					_fail("女信使座驾爆炸，假钞雕版手提箱在烈焰中损毁！")
					return
				GameState.set_gps_target(courier_car.global_position if (_vip_npc.in_vehicle and courier_car != null) else _vip_npc.global_position, "假钞雕版女信使", Color(1.0, 0.36, 0.28))
			else:
				sub_stage = 2
				var drop_pl: Vector3 = _ground(Vector3(-683.1, 5.4, 1567.0), 0.14) if _vip_npc == null else _ground(_vip_npc.global_position, 0.14)
				if mm.has_method("_spawn_briefcase"):
					mm.call("_spawn_briefcase", drop_pl)
				_set_obj("女信使已击毙！立即拾取地上的假钞雕版手提箱", drop_pl, Color(0.98, 0.82, 0.24), true)
		elif sub_stage == 2:
			var bc_c: Node3D = mm.get("_briefcase_node") as Node3D
			if bc_c == null or not is_instance_valid(bc_c) or pl.global_position.distance_to(bc_c.global_position) < 4.5:
				sub_stage = 3
				if bc_c != null and is_instance_valid(bc_c):
					bc_c.visible = false
				_set_obj("假钞雕版已到手！将雕版护送回小海地印钞厂正式投产！", pw_ret2, Color(0.32, 0.96, 0.62), true)
				AudioManager.play_mission_voice("cnt2_3", "汤米：雕版到手了，送回印钞厂让老欧内斯特开动印钞机！")
		elif sub_stage == 3:
			if pl.global_position.distance_to(pw_ret2) < 11.0 or GameState.active_interior_id == "int_printworks":
				if GameState.is_property_owned("print_works"):
					GameState.complete_property_asset("print_works")
				_win(reward)
		return

	if active_mid == "keep_your_friends_close":
		var safe_pos := Vector3(-378.4, 19.3, 595.0)
		var roof_door_in := Vector3(-330.1, 28.5, 578.9)
		var roof_door_out := Vector3(-335.0, 29.0, 576.5)
		var roof_lance := Vector3(-361.94, 29.9, 571.63)
		var foyer_sonny := Vector3(-378.44, 13.0, 562.0)
		if sub_stage == 1:
			var alive_s1: int = _count_alive()
			if alive_s1 > 0:
				var raiders_at_safe: int = 0
				for en_v: Variant in (mm.get("_target_enemies") as Array):
					var en_r: NpcActor = en_v as NpcActor
					if en_r != null and is_instance_valid(en_r) and not en_r.is_dead:
						var d_safe: float = en_r.global_position.distance_to(safe_pos)
						if d_safe < 13.5:
							raiders_at_safe += 1
						elif d_safe > 6.0:
							var st_dir: Vector3 = (Vector3(-378.4, 18.8, 584.0) - en_r.global_position)
							if st_dir.length() > 1.0:
								en_r.global_position += st_dir.normalized() * minf(st_dir.length(), 4.2 * delta)
				if raiders_at_safe > 0:
					aux_timer += delta * float(raiders_at_safe)
					while aux_timer >= 0.30:
						aux_timer -= 0.30
						if GameState.cash > 0:
							var stolen: int = mini(20, GameState.cash)
							GameState.cash -= stolen
							GameState.cash_changed.emit(GameState.cash, -stolen)
					custom_meter = maxf(0.0, custom_meter - delta * 0.012 * float(raiders_at_safe))
					GameState.active_mission_meter_ratio = custom_meter
					if custom_meter <= 0.0:
						_fail("庄园保险金库已被弗雷利家族洗劫一空！")
						return
			elif score_pts == 0:
				score_pts = 1
				var wave2_pts: Array[Vector3] = [
					Vector3(-378.4, 18.8, 580.5),
					Vector3(-375.2, 16.5, 573.3),
					Vector3(-381.4, 16.5, 573.3),
					Vector3(-378.5, 13.0, 563.0),
				]
				for wp_r2: Vector3 in wave2_pts:
					_spawn_foe(spawner, wp_r2, "forelli", "carbine", 150.0, "forelli_safe_raider")
				GameState.show_subtitle("弗雷利枪手：继续冲上二楼书房，把维尔切蒂保险柜里的钞票全搬空！", 4.5)
			else:
				sub_stage = 2
				score_pts = 0
				GameState.active_mission_meter_label = "LANCE"
				GameState.active_mission_meter_color = Color(1.0, 0.64, 0.22)
				GameState.active_mission_meter_ratio = 1.0
				_vip_npc = _spawn_foe(spawner, roof_lance, "lance", "carbine", 380.0, "traitor_lance_vance")
				var roof_guards: Array[Vector3] = [
					Vector3(-355.0, 29.9, 575.0),
					Vector3(-366.5, 29.9, 574.5),
					Vector3(-369.1, 30.2, 578.5),
				]
				for rg_p: Vector3 in roof_guards:
					_spawn_foe(spawner, rg_p, "forelli", "uzi", 160.0, "roof_forelli_guard")
				_spawn_explosive_barrel(Vector3(-353.5, 29.9, 573.2))
				_spawn_explosive_barrel(Vector3(-364.8, 29.9, 576.8))
				var stage2_wp: Vector3 = roof_door_in if GameState.active_interior_id == "int_mansion" else roof_lance
				_set_obj("第 2/3 阶段：叛徒兰斯沿东侧楼梯逃往庄园顶楼停机坪，追上天台处决兰斯·万斯！", stage2_wp, Color(1.0, 0.64, 0.22), true)
				AudioManager.play_mission_voice("fin_12a", "兰斯：抱歉了汤米，这只是一笔生意——有本事上天台停机坪来抓我啊！")
		elif sub_stage == 2:
			if _vip_npc != null and is_instance_valid(_vip_npc) and not _vip_npc.is_dead:
				GameState.active_mission_meter_ratio = clampf(_vip_npc.hp / maxf(1.0, _vip_npc.max_hp), 0.0, 1.0)
				var nav_s2: Vector3 = roof_door_in if GameState.active_interior_id == "int_mansion" else _vip_npc.global_position
				GameState.set_gps_target(nav_s2, "天台通道" if GameState.active_interior_id == "int_mansion" else "叛徒兰斯·万斯", Color(1.0, 0.64, 0.22))
			else:
				sub_stage = 3
				GameState.active_mission_meter_label = "SONNY"
				GameState.active_mission_meter_color = Color(1.0, 0.24, 0.28)
				GameState.active_mission_meter_ratio = 1.0
				mm.get("_target_enemies").clear()
				_vip_npc = _spawn_foe(spawner, foyer_sonny, "sonny", "carbine", 520.0, "boss_sonny_forelli")
				var sonny_guards: Array[Vector3] = [
					Vector3(-375.4, 13.0, 559.5),
					Vector3(-381.5, 13.0, 559.5),
					Vector3(-384.1, 13.0, 563.5),
					Vector3(-373.0, 13.0, 563.5),
				]
				for sg_p: Vector3 in sonny_guards:
					_spawn_foe(spawner, sg_p, "forelli", "carbine", 175.0, "sonny_elite_guard")
				var stage3_wp: Vector3 = roof_door_out if GameState.active_interior_id == "" else foyer_sonny
				_set_obj("第 3/3 阶段：返回庄园正厅主楼梯，桑尼·弗雷利携亲卫破门而入——彻底了结桑尼！", stage3_wp, Color(1.0, 0.24, 0.28), true)
				AudioManager.play_mission_voice("fin_12c", "桑尼·弗雷利：汤米！你替我坐了十五年牢，你赚的每一分钱都该归我！！")
		elif sub_stage == 3:
			if _vip_npc != null and is_instance_valid(_vip_npc) and not _vip_npc.is_dead:
				GameState.active_mission_meter_ratio = clampf(_vip_npc.hp / maxf(1.0, _vip_npc.max_hp), 0.0, 1.0)
				var nav_s3: Vector3 = roof_door_out if GameState.active_interior_id == "" else _vip_npc.global_position
				GameState.set_gps_target(nav_s3, "庄园天台入口" if GameState.active_interior_id == "" else "桑尼·弗雷利", Color(1.0, 0.24, 0.28))
			else:
				AudioManager.play_mission_voice("finkill", "汤米：从此北方黑手党彻底滚出罪恶都市——这座城市现在姓维尔切蒂！")
				_win(reward)
			return


func _spawn_dirt_track_barrels(track_pts: Array[Vector3]) -> void:
	var barrel_offsets: Array[Vector3] = [
		Vector3(1.4, 0.0, -1.2),
		Vector3(-1.5, 0.0, 1.3),
	]
	for bi: int in range(track_pts.size()):
		if bi % 2 == 1:
			var base_p: Vector3 = track_pts[bi]
			for bo: Vector3 in barrel_offsets:
				_spawn_explosive_barrel(_ground(base_p + bo, 0.05))


func _spawn_dirt_track_haitian_bikers(spawner: Node) -> void:
	if spawner == null:
		return
	var ws: WorldSpawner = spawner as WorldSpawner
	if active_mid == "test_track":
		var suv_p := _ground(Vector3(-478.7, 4.4, -1524.0), 0.18)
		var h_suv: VehicleActor = _spawn_veh(ws, "landstalker", suv_p, deg_to_rad(30.0), "TRAFFIC", Color(0.62, 0.14, 0.18), "dirt_haitian_suv")
		if h_suv != null:
			h_suv.has_ai_driver = true
			h_suv._sync_ai_driver_visual()
			_rival_vehicles.append(h_suv)
	for hi_d: int in range(3):
		var bp := _ground(Vector3(-478.7 + float(hi_d) * 5.8, 4.4, -1520.0 + float(hi_d) * 3.0), 0.15)
		var h_bk: VehicleActor = _spawn_veh(ws, "sanchez", bp + Vector3(1.3, 0.0, 0.0), deg_to_rad(35.0), "TRAFFIC", Color(0.72, 0.16, 0.18), "dirt_haitian_bike_%d" % hi_d)
		if h_bk != null:
			h_bk.has_ai_driver = true
			h_bk._sync_ai_driver_visual()
			_rival_vehicles.append(h_bk)
		_spawn_foe(ws, bp, "haitian", "machete", 100.0, "dirt_haitian_ambush")
	GameState.show_subtitle("海地帮砍刀追兵：别让那小子再刷赛道纪录，撞翻他！！", 5.0)


func _finish_dirt_time_trial(mid_name: String) -> void:
	var elapsed_whole: int = maxi(1, int(ceil(stage_clock)))
	var is_dirt_bike: bool = (mid_name == "trial_by_dirt")
	var prev_best: int = GameState.trial_by_dirt_best_sec if is_dirt_bike else GameState.test_track_best_sec
	var is_rain: bool = (GameState.rain_intensity >= 0.25 or GameState.weather_mode in ["RAINY", "HURRICANE"])
	if elapsed_whole >= prev_best:
		_fail("完赛用时 %02d:%02d 未能打破当前个人最快纪录 %02d:%02d！" % [elapsed_whole / 60, elapsed_whole % 60, prev_best / 60, prev_best % 60])
		return
	var new_count: int = 1
	if is_dirt_bike:
		GameState.trial_by_dirt_best_sec = elapsed_whole
		GameState.trial_by_dirt_records_count += 1
		new_count = GameState.trial_by_dirt_records_count
	else:
		GameState.test_track_best_sec = elapsed_whole
		GameState.test_track_records_count += 1
		new_count = GameState.test_track_records_count
	var payout: int = (100 * new_count) * (3 if is_rain else 1) + (1000 if is_rain else 0)
	var rec_sub: String = "大雨泥泞赛道破纪录大奖（第 %d 次刷新 · %02d:%02d）！" % [new_count, elapsed_whole / 60, elapsed_whole % 60] if is_rain else "第 %d 次刷新个人最快圈速纪录（%02d:%02d）！" % [new_count, elapsed_whole / 60, elapsed_whole % 60]
	GameState.show_help_message(rec_sub, 4.2)
	_win(payout)

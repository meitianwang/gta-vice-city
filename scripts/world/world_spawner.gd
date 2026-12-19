extends Node3D
class_name WorldSpawner
## 开放世界近景流式生态生成器：围绕玩家所在岛屿/大桥动态维持高密度车流、行人、展示超跑与 VCPD 警力追缉

const MAX_TRAFFIC_CARS: int = 16
const MAX_PEDESTRIANS: int = 22

var _spawn_tick: float = 0.0
var _police_tick: float = 0.0
var _roadblock_cooldown: float = 0.0
var _good_citizen_cd: float = 18.0
var _emergency_amb_cd: float = 0.0
var _emergency_fire_cd: float = 0.0
var _active_beach_ball: Node3D = null
var _sunbathers: Array[NpcActor] = []
var _fort_baxter_guards: Array[NpcActor] = []
var _pickups: Array[Dictionary] = []
var _world_pickups: Array[Dictionary] = []
var _active_cargens: Dictionary = {} # gen_idx -> VehicleActor
var _package_reward_vehicles: Dictionary = {} # reward_key -> VehicleActor
var _seed_counter: int = 100
var _hud_cache: HudController = null
var _boot_pop_complete: bool = true
var _boot_pickup_spots: Array[Dictionary] = []
var _boot_vessel_specs: Array[Dictionary] = []
var _boot_wildlife_done: bool = false
var _boot_cargen_cursor: int = 0
var _boot_traffic_rem: int = 0
var _boot_police_car_rem: int = 0
var _boot_ped_rem: int = 0
var _boot_police_ped_rem: int = 0

static var _s_pickup_corona_tex: Texture2D = null
static var _s_pickup_rim_shader: Shader = null
static var _s_pickup_bubble_shader: Shader = null
static var _s_pickup_rim_only_mats: Dictionary = {}
static var _s_pickup_rimmed_mats: Dictionary = {}
static var _s_pickup_bubble_mats: Dictionary = {}


static func clear_cache() -> void:
	_s_pickup_corona_tex = null
	_s_pickup_rim_shader = null
	_s_pickup_bubble_shader = null
	_s_pickup_rim_only_mats.clear()
	_s_pickup_rimmed_mats.clear()
	_s_pickup_bubble_mats.clear()


func _ready() -> void:
	GameState.spawner = self
	if GameState.streaming_boot_in_progress:
		_prepare_streaming_boot_queues()
		return
	_boot_pop_complete = true
	_spawn_signature_parked_cars()
	_spawn_marina_vessels_and_helicopters()
	_sync_package_reward_vehicles()
	_spawn_vice_city_world_pickups()
	_spawn_vice_bay_wildlife()
	_populate_initial_traffic_and_peds()


func is_streaming_boot_complete() -> bool:
	return _boot_pop_complete


func _prepare_streaming_boot_queues() -> void:
	_boot_pop_complete = false
	_boot_pickup_spots = _get_world_pickup_spots()
	_boot_vessel_specs.clear()
	if GameState.use_real_vc_world:
		_boot_vessel_specs = [
			{"type": "squalo", "pos": Vector3(-25.0, -0.22, 1345.0), "yaw": 0.0, "col": Color(0.96, 0.96, 0.98), "mode": "PARKED", "tag": "marina"},
			{"type": "jetmax", "pos": Vector3(-42.0, -0.22, 1360.0), "yaw": PI * 0.5, "col": Color(1.0, 0.24, 0.68), "mode": "PARKED", "tag": "marina"},
			{"type": "speeder", "pos": Vector3(685.0, -0.22, 1260.0), "yaw": 0.0, "col": Color(0.08, 0.92, 0.88), "mode": "PARKED", "tag": "marina"},
			{"type": "marquis", "pos": Vector3(715.0, -0.22, 1220.0), "yaw": PI, "col": Color(0.96, 0.95, 0.92), "mode": "PARKED", "tag": "marina"},
			{"type": "maverick", "pos": Vector3(-378.0, 22.0, 575.0), "yaw": 0.0, "col": Color(0.96, 0.96, 0.98), "mode": "PARKED", "tag": "helipad"},
			{"type": "police_maverick", "pos": Vector3(500.6, 18.0, -513.4), "yaw": PI * 0.5, "col": Color(0.14, 0.22, 0.38), "mode": "PARKED", "tag": "helipad"},
		]
	_boot_wildlife_done = false
	_boot_cargen_cursor = 0
	_boot_traffic_rem = 13
	_boot_police_car_rem = 1
	_boot_ped_rem = 16
	_boot_police_ped_rem = 2


func step_streaming_boot() -> bool:
	if _boot_pop_complete:
		return true

	if not _boot_pickup_spots.is_empty():
		var pk_n: int = 0
		while pk_n < 5 and not _boot_pickup_spots.is_empty():
			var sp: Dictionary = _boot_pickup_spots.pop_front()
			_spawn_single_world_pickup(sp)
			pk_n += 1
		return false

	if not _boot_wildlife_done:
		_boot_wildlife_done = true
		_spawn_vice_bay_wildlife()
		return false

	if not _boot_vessel_specs.is_empty():
		var vs: Dictionary = _boot_vessel_specs.pop_front()
		spawn_vehicle(String(vs["type"]), vs["pos"], float(vs["yaw"]), String(vs["mode"]), vs["col"], String(vs["tag"]))
		return false

	var vc_world: ViceCityWorld = _get_vc_world()
	if GameState.use_real_vc_world and vc_world != null:
		var gens: Array = vc_world.get_car_generators()
		var center: Vector3 = GameState.NEW_GAME_SPAWN_POS
		if GameState.player != null and is_instance_valid(GameState.player):
			center = GameState.player.global_position
		var spawned_parked: int = 0
		while _boot_cargen_cursor < gens.size() and spawned_parked < 2:
			var idx_g: int = _boot_cargen_cursor
			_boot_cargen_cursor += 1
			if _active_cargens.has(idx_g):
				continue
			var g: Dictionary = gens[idx_g] as Dictionary
			var pa: Array = g["p"] as Array
			var gpos := Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
			if gpos.distance_to(center) > 195.0:
				continue
			if not _is_vehicle_space_free(gpos, 6.5):
				continue
			var gy: float = _sample_node_ground(gpos, 2.4, 3.6, false)
			if gy < -50.0:
				continue
			var v_id: String = String(g.get("v", "random"))
			if v_id == "random" or v_id == "":
				v_id = _pick_district_vehicle_type(gpos)
			var col_ovr := Color(0, 0, 0, 0)
			var c1: int = int(g.get("c1", -1))
			if c1 >= 0 and c1 < VehicleCatalog.COLOR_PALETTE.size():
				col_ovr = VehicleCatalog.COLOR_PALETTE[c1]
			gpos.y = gy + 0.03
			var pv: VehicleActor = spawn_vehicle(v_id, gpos, float(g.get("yaw", 0.0)), "PARKED", col_ovr, "vc_cargen")
			_active_cargens[idx_g] = pv
			spawned_parked += 1
		if _boot_cargen_cursor < gens.size():
			return false

	if _boot_traffic_rem > 0 or _boot_police_car_rem > 0:
		var tc_n: int = 0
		while tc_n < 2 and (_boot_traffic_rem > 0 or _boot_police_car_rem > 0):
			if _boot_traffic_rem > 0:
				_boot_traffic_rem -= 1
				_spawn_random_traffic_car(true)
			elif _boot_police_car_rem > 0:
				_boot_police_car_rem -= 1
				_spawn_random_traffic_car(true, "vcpd_cruiser")
			tc_n += 1
		return false

	if _boot_ped_rem > 0 or _boot_police_ped_rem > 0:
		var pd_n: int = 0
		while pd_n < 3 and (_boot_ped_rem > 0 or _boot_police_ped_rem > 0):
			if _boot_ped_rem > 0:
				_boot_ped_rem -= 1
				_spawn_random_pedestrian(true)
			elif _boot_police_ped_rem > 0:
				_boot_police_ped_rem -= 1
				_spawn_random_pedestrian(true, "police")
			pd_n += 1
		return false

	_boot_pop_complete = true
	_sync_package_reward_vehicles()
	return true


func _process(delta: float) -> void:
	if not _boot_pop_complete:
		return
	_spawn_tick += delta
	_police_tick += delta
	if _roadblock_cooldown > 0.0:
		_roadblock_cooldown = maxf(0.0, _roadblock_cooldown - delta)
	if _good_citizen_cd > 0.0:
		_good_citizen_cd = maxf(0.0, _good_citizen_cd - delta)
	if _emergency_amb_cd > 0.0:
		_emergency_amb_cd = maxf(0.0, _emergency_amb_cd - delta)
	if _emergency_fire_cd > 0.0:
		_emergency_fire_cd = maxf(0.0, _emergency_fire_cd - delta)
	_update_pickups(delta)
	_update_world_pickups(delta)
	_cleanup_police_roadblocks()

	_update_police_siren_audio()
	_update_overhead_police_chopper_audio()

	if _spawn_tick >= 0.9:
		_spawn_tick = 0.0
		_maintain_world_population()
		_sync_package_reward_vehicles()

	if _police_tick >= 2.4:
		_police_tick = 0.0
		_maintain_police_response()


func _update_police_siren_audio() -> void:
	if GameState.player == null or not is_instance_valid(GameState.player):
		AudioManager.update_police_siren(false, 999.0)
		return
	var p_pos: Vector3 = GameState.player.global_position
	var nearest_d: float = 999.0
	var found: bool = false
	for v_node: Node in get_tree().get_nodes_in_group("vehicles"):
		var vh: VehicleActor = v_node as VehicleActor
		if vh == null or not is_instance_valid(vh) or vh.is_destroyed:
			continue
		if vh.is_siren_active():
			found = true
			nearest_d = minf(nearest_d, vh.global_position.distance_to(p_pos))
	AudioManager.update_police_siren(found, nearest_d)


func reset_world_for_respawn(spawn_pos: Vector3) -> void:
	for rb_node: Node in get_tree().get_nodes_in_group("police_roadblocks"):
		var rb: PoliceRoadblock = rb_node as PoliceRoadblock
		if rb != null and is_instance_valid(rb):
			rb.dissolve_roadblock(true)

	for v_node: Node in get_tree().get_nodes_in_group("vehicles"):
		var v: VehicleActor = v_node as VehicleActor
		if v == null or not is_instance_valid(v) or v.driver_player != null:
			continue
		if v.mission_tag in ["marina", "helipad", "signature_parked"]:
			if v.is_on_fire:
				v.extinguish_fire(99.0)
			v._blocked_horn_timer = 0.0
			continue
		if v.mission_tag != "" and v.mission_tag != "vc_cargen":
			continue
		v.remove_from_group("vehicles")
		v.remove_from_group("damageable")
		v.collision_layer = 0
		v.collision_mask = 0
		v.set_physics_process(false)
		v.set_process(false)
		v.visible = false
		v.queue_free()
	_active_cargens.clear()

	for n_node: Node in get_tree().get_nodes_in_group("npcs"):
		var npc: NpcActor = n_node as NpcActor
		if npc == null or not is_instance_valid(npc) or npc.mission_tag != "":
			continue
		npc.remove_from_group("npcs")
		npc.remove_from_group("damageable")
		npc.collision_layer = 0
		npc.collision_mask = 0
		npc.set_physics_process(false)
		npc.set_process(false)
		npc.visible = false
		npc.queue_free()

	for hz_node: Node in get_tree().get_nodes_in_group("transient_world_hazards"):
		if hz_node != null and is_instance_valid(hz_node):
			hz_node.remove_from_group("transient_world_hazards")
			hz_node.remove_from_group("active_fires")
			hz_node.set_physics_process(false)
			hz_node.set_process(false)
			if hz_node is Node3D:
				(hz_node as Node3D).visible = false
			hz_node.queue_free()
	for af_node: Node in get_tree().get_nodes_in_group("active_fires"):
		if af_node != null and is_instance_valid(af_node):
			af_node.remove_from_group("active_fires")
			af_node.set_process(false)
			af_node.queue_free()

	for pk_item: Dictionary in _pickups:
		var pk_n: Node = pk_item.get("node") as Node
		if pk_n != null and is_instance_valid(pk_n):
			pk_n.queue_free()
	_pickups.clear()
	if GameState.player is PlayerController and is_instance_valid(GameState.player):
		(GameState.player as PlayerController).pending_weapon_swap.clear()

	_spawn_tick = 0.0
	_police_tick = 0.0
	_roadblock_cooldown = 0.0
	AudioManager.update_police_siren(false, 999.0)
	AudioManager.update_police_chopper_overhead(false, 999.0)

	if GameState.use_real_vc_world:
		_maintain_vc_car_generators(spawn_pos, true)
	if GameState.intro_stage <= 1 and spawn_pos.distance_to(GameState.NEW_GAME_SPAWN_POS) < 220.0:
		if GameState.mission_manager != null and is_instance_valid(GameState.mission_manager) and GameState.mission_manager.has_method("_ensure_intro_alley_vehicles"):
			GameState.mission_manager.call("_ensure_intro_alley_vehicles")

	var raw_td: Variant = GameState.user_settings.get("traffic_density", 1)
	var td_idx: int = clampi(int(raw_td) if (raw_td is int or raw_td is float) else 1, 0, 2)
	var td_mult: float = 0.55 if td_idx == 0 else (1.40 if td_idx == 2 else 1.0)
	var seed_cars: int = maxi(4, int(roundf(10.0 * td_mult)))
	var seed_peds: int = maxi(6, int(roundf(13.0 * td_mult)))
	for _ci: int in range(seed_cars):
		_spawn_random_traffic_car(true)
	_spawn_random_traffic_car(true, "vcpd_cruiser")
	for _pi: int in range(seed_peds):
		_spawn_random_pedestrian(true)
	for _cpi: int in range(2):
		_spawn_random_pedestrian(true, "police")


func _update_overhead_police_chopper_audio() -> void:
	if GameState.player == null or not is_instance_valid(GameState.player):
		AudioManager.update_police_chopper_overhead(false, 999.0)
		return
	var pl_veh: VehicleActor = GameState.player.get("current_vehicle") as VehicleActor
	if pl_veh != null and is_instance_valid(pl_veh) and pl_veh.domain == "air":
		AudioManager.update_police_chopper_overhead(false, 999.0)
		return
	var p_pos: Vector3 = GameState.player.global_position
	var nearest_d: float = 999.0
	var found: bool = false
	for v_node: Node in get_tree().get_nodes_in_group("vehicles"):
		var vh: VehicleActor = v_node as VehicleActor
		if vh != null and is_instance_valid(vh) and not vh.is_destroyed and vh.ai_mode in ["POLICE_HELI", "POLICE_HELI_RETREAT"]:
			found = true
			nearest_d = minf(nearest_d, vh.global_position.distance_to(p_pos))
	AudioManager.update_police_chopper_overhead(found, nearest_d)


func _get_vc_world() -> ViceCityWorld:
	if GameState.city_root is ViceCityWorld:
		return GameState.city_root as ViceCityWorld
	return null


func _spawn_signature_parked_cars() -> void:
	if GameState.use_real_vc_world:
		var seed_center: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else GameState.NEW_GAME_SPAWN_POS
		_maintain_vc_car_generators(seed_center, true)
		return
	# 1986 罪恶都市地标专属停放载具（包含消防车/救护车/披萨车/出租车/特种车与各帮派代表座驾）
	var showcase: Array[Dictionary] = [
		{"type": "oceanic",      "pos": Vector3(266.8, 0.22, 202.0),  "yaw": 0.0,      "col": Color(0.95, 0.95, 0.96)},
		{"type": "pcj_600",      "pos": Vector3(264.6, 0.22, 224.2),  "yaw": 0.25,     "col": Color(0.96, 0.16, 0.28)},
		{"type": "faggio",       "pos": Vector3(264.8, 0.22, 174.5),  "yaw": -0.35,    "col": Color(0.46, 0.92, 0.86)},
		{"type": "ambulance",    "pos": Vector3(254.0, 0.22, 214.0),  "yaw": 0.0,      "col": Color(0.96, 0.96, 0.98)},
		{"type": "police",       "pos": Vector3(258.5, 0.22, -55.0),  "yaw": 0.0,      "col": Color(0.95, 0.96, 0.99)},
		{"type": "pizza_boy",    "pos": Vector3(260.0, 0.22, -162.0), "yaw": 0.0,      "col": Color(0.90, 0.14, 0.16)},
		{"type": "stinger",      "pos": Vector3(195.5, 0.22, -182.0), "yaw": 0.0,      "col": Color(1.0, 0.22, 0.64)},
		{"type": "cheetah",      "pos": Vector3(190.5, 0.22, -196.0), "yaw": 0.0,      "col": Color(0.96, 0.16, 0.20)},
		{"type": "infernus",     "pos": Vector3(24.0, 0.22, -32.0),   "yaw": 0.0,      "col": Color(0.96, 0.96, 0.98)},
		{"type": "stretch",      "pos": Vector3(-12.0, 0.22, -32.0),  "yaw": 0.0,      "col": Color(0.94, 0.94, 0.96)},
		{"type": "caddy",        "pos": Vector3(68.0, 0.22, -172.0),  "yaw": 0.5,      "col": Color(0.95, 0.95, 0.90)},
		{"type": "fire_truck",   "pos": Vector3(-254.0, 0.24, -220.0),"yaw": 0.0,      "col": Color(0.88, 0.10, 0.12)},
		{"type": "freeway",      "pos": Vector3(-258.0, 0.22, -268.0),"yaw": 0.2,      "col": Color(0.14, 0.14, 0.16)},
		{"type": "voodoo",       "pos": Vector3(-312.0, 0.22, -22.0), "yaw": 0.0,      "col": Color(0.42, 0.18, 0.62)},
		{"type": "kaufman_cab",  "pos": Vector3(-315.0, 0.22, -46.0), "yaw": 0.0,      "col": Color(0.98, 0.80, 0.14)},
		{"type": "sabre_turbo",  "pos": Vector3(-315.0, 0.22, 222.0), "yaw": PI * 0.5, "col": Color(0.96, 0.18, 0.24)},
		{"type": "deluxo",       "pos": Vector3(-303.0, 0.22, 222.0), "yaw": PI * 0.5, "col": Color(0.82, 0.85, 0.88)},
		{"type": "cuban_hermes", "pos": Vector3(-262.0, 0.22, 162.0), "yaw": 0.0,      "col": Color(0.14, 0.14, 0.16)},
		{"type": "mr_whoopee",   "pos": Vector3(-262.0, 0.22, 256.0), "yaw": 0.0,      "col": Color(0.98, 0.72, 0.84)},
		{"type": "barracks_ol",  "pos": Vector3(-455.0, 0.22, 598.0), "yaw": -PI * 0.5,"col": Color(0.28, 0.34, 0.22)},
		{"type": "skimmer",      "pos": Vector3(-16.0, -0.22, -315.0),"yaw": PI * 0.5, "col": Color(0.96, 0.94, 0.90)},
	]
	for item: Dictionary in showcase:
		spawn_vehicle(String(item["type"]), item["pos"], float(item["yaw"]), "PARKED", item["col"], "signature_parked")


func _spawn_marina_vessels_and_helicopters() -> void:
	if GameState.use_real_vc_world:
		var vc_boats: Array[Dictionary] = [
			{"type": "speeder",  "pos": Vector3(685.0, -0.22, 1260.0),  "yaw": 0.0,      "col": Color(0.08, 0.92, 0.88)},
			{"type": "marquis",  "pos": Vector3(715.0, -0.22, 1220.0),  "yaw": PI,       "col": Color(0.96, 0.95, 0.92)},
		]
		for vb: Dictionary in vc_boats:
			spawn_vehicle(String(vb["type"]), vb["pos"], float(vb["yaw"]), "PARKED", vb["col"], "marina")
		var vc_helis: Array[Dictionary] = [
			{"type": "police_maverick", "pos": Vector3(-678.0, 26.2, -756.0), "yaw": PI * 0.5, "col": Color(0.14, 0.22, 0.38)},
		]
		for vh: Dictionary in vc_helis:
			spawn_vehicle(String(vh["type"]), vh["pos"], float(vh["yaw"]), "PARKED", vh["col"], "helipad")
		return
	# 1. 五大游艇码头泊位：科尔特斯上校豪华游艇 (Ocean Bay Marina)、海星岛庄园码头快艇、罪恶港造船厂竞速艇
	var moored_boats: Array[Dictionary] = [
		{"type": "luxury_yacht",  "pos": Vector3(114.0, -0.22, 315.0), "yaw": 0.0,       "col": Color(0.96, 0.96, 0.98)},
		{"type": "jet_speedboat", "pos": Vector3(132.0, -0.28, 308.0), "yaw": PI * 0.5,  "col": Color(1.0, 0.24, 0.68)},
		{"type": "jet_speedboat", "pos": Vector3(426.0, -0.28, 17.2),  "yaw": -PI * 0.5, "col": Color(0.06, 0.94, 0.88)},
		{"type": "luxury_yacht",  "pos": Vector3(441.5, -0.22, 24.0),  "yaw": 0.0,       "col": Color(0.06, 0.92, 0.90)},
		{"type": "jet_speedboat", "pos": Vector3(90.0, -0.28, -54.8),  "yaw": -PI * 0.5, "col": Color(0.18, 0.86, 1.0)},
		{"type": "luxury_yacht",  "pos": Vector3(105.0, -0.22, -48.0), "yaw": 0.0,       "col": Color(1.0, 0.74, 0.20)},
		{"type": "jet_speedboat", "pos": Vector3(-104.0, -0.28, 348.2),"yaw": -PI * 0.5, "col": Color(0.16, 0.96, 0.90)},
		{"type": "swamp_airboat", "pos": Vector3(-104.0, -0.24, 362.0),"yaw": -PI * 0.5, "col": Color(0.96, 0.34, 0.24)},
		{"type": "jet_speedboat", "pos": Vector3(-104.0, -0.28, -85.2),"yaw": -PI * 0.5, "col": Color(1.0, 0.58, 0.16)},
	]
	for b: Dictionary in moored_boats:
		spawn_vehicle(String(b["type"]), b["pos"], float(b["yaw"]), "PARKED", b["col"], "marina")

	# 2. 海湾主航道与外海动态巡航 AI 快艇/游艇（严格位于开阔深水航道，绝不搁浅在绿叶高尔夫岛）
	var cruising_boats: Array[Dictionary] = [
		{"type": "luxury_yacht",  "pos": Vector3(-42.0, -0.22, -168.0), "yaw": PI,  "col": Color(0.08, 0.94, 0.88)},
		{"type": "jet_speedboat", "pos": Vector3(-76.0, -0.28, 145.0),  "yaw": 0.0, "col": Color(1.0, 0.24, 0.66)},
		{"type": "luxury_yacht",  "pos": Vector3(468.0, -0.22, -80.0),  "yaw": PI,  "col": Color(1.0, 0.32, 0.72)},
		{"type": "jet_speedboat", "pos": Vector3(454.0, -0.28, 92.0),   "yaw": 0.0, "col": Color(0.98, 0.78, 0.16)},
	]
	for cb: Dictionary in cruising_boats:
		spawn_vehicle(String(cb["type"]), cb["pos"], float(cb["yaw"]), "MARINE_CRUISE", cb["col"], "marine_ai")

	# 3. 七大停机坪直升机：维尔切蒂庄园屋顶 Maverick、巴克斯特空军基地阿帕奇 Hunter、VCPD警局楼顶警直、VCN新闻大楼与埃斯科巴机场
	var helis: Array[Dictionary] = [
		{"type": "maverick_heli", "pos": Vector3(10.0, 18.28, -62.0),    "yaw": 0.0,       "col": Color(0.96, 0.96, 0.98)},
		{"type": "vcpd_heli",     "pos": Vector3(242.0, 14.28, -65.0),   "yaw": PI * 0.5,  "col": Color(0.14, 0.22, 0.38)},
		{"type": "maverick_heli", "pos": Vector3(322.0, 0.28, 225.0),    "yaw": PI * 0.5,  "col": Color(1.0, 0.24, 0.68)},
		{"type": "maverick_heli", "pos": Vector3(-315.0, 96.28, -350.0), "yaw": -PI * 0.5, "col": Color(1.0, 0.30, 0.74)},
		{"type": "maverick_heli", "pos": Vector3(-315.0, 108.28, -195.0),"yaw": -PI * 0.5, "col": Color(0.08, 0.92, 0.90)},
		{"type": "maverick_heli", "pos": Vector3(-280.0, 0.30, 680.0),   "yaw": -PI * 0.5, "col": Color(0.96, 0.80, 0.20)},
	]
	for h: Dictionary in helis:
		spawn_vehicle(String(h["type"]), h["pos"], float(h["yaw"]), "PARKED", h["col"], "helipad")


func get_unlocked_progression_vehicle_specs() -> Array[Dictionary]:
	var pkg_count: int = GameState.hidden_packages_collected.size()
	var finale_done: bool = GameState.completed_missions.has("keep_your_friends_close")
	var specs: Array[Dictionary] = []
	if pkg_count >= 80:
		specs.append({"key": "pkg80_sea_sparrow", "type": "sea_sparrow", "pos": Vector3(-379.00, 4.20, 632.10), "yaw": deg_to_rad(187.2), "col": Color(0.94, 0.94, 0.96), "always": true})
	if pkg_count >= 90:
		specs.append({"key": "pkg90_rhino", "type": "rhino_tank", "pos": Vector3(-1720.30, 8.80, 239.60), "yaw": deg_to_rad(92.0), "col": Color(0.28, 0.34, 0.22), "always": true})
	if pkg_count >= 100 or finale_done:
		specs.append({"key": "pkg100_hunter_base", "type": "hunter", "pos": Vector3(-1681.20, 8.70, 103.70), "yaw": PI, "col": Color(0.24, 0.30, 0.18), "always": true})
	if pkg_count >= 100 and finale_done:
		specs.append({"key": "pkg100_hunter_ocean", "type": "hunter", "pos": Vector3(-72.40, 6.70, 1607.90), "yaw": 0.0, "col": Color(0.24, 0.30, 0.18), "always": true})
	if GameState.completed_missions.has("rub_out"):
		specs.append({"key": "prog_estate_maverick", "type": "maverick", "pos": Vector3(-391.00, 34.00, 573.00), "yaw": deg_to_rad(355.5), "col": Color(0.96, 0.96, 0.98), "always": false})
	if GameState.max_hp_bonus_unlocked or GameState.side_jobs_completed.has("pizza_10") or GameState.completed_missions.has("pizza_boy_10"):
		specs.append({"key": "prog_estate_pizzaboy", "type": "pizza_boy", "pos": Vector3(-350.80, 5.40, 534.90), "yaw": deg_to_rad(86.5), "col": Color(0.88, 0.14, 0.16), "always": false})
	if GameState.is_property_owned("cherry_popper"):
		specs.append({"key": "prog_cherry_mrwhoop", "type": "mr_whoopee", "pos": Vector3(-867.61, 4.11, 572.20), "yaw": deg_to_rad(277.5), "col": Color(0.98, 0.82, 0.88), "always": false})
	if GameState.completed_missions.has("dildo_dodo"):
		specs.append({"key": "prog_jetty_skimmer", "type": "skimmer", "pos": Vector3(-141.10, -0.35, -1030.40), "yaw": PI, "col": Color(0.96, 0.94, 0.90), "always": false})
	if GameState.completed_missions.has("stadium_bloodring"):
		specs.append({"key": "prog_bloodring_b", "type": "bloodring_b", "pos": Vector3(-1131.40, 2.40, -1236.60), "yaw": deg_to_rad(241.0), "col": Color(0.76, 0.22, 0.18), "always": false})
		specs.append({"key": "prog_bloodring_a", "type": "bloodring", "pos": Vector3(-1115.40, 2.40, -1265.10), "yaw": deg_to_rad(238.0), "col": Color(0.24, 0.44, 0.72), "always": false})
	if GameState.is_property_owned("boatyard"):
		specs.append({"key": "prog_boatyard_jetmax", "type": "jetmax", "pos": Vector3(-592.30, -0.28, 1510.30), "yaw": deg_to_rad(250.0), "col": Color(0.96, 0.24, 0.32), "always": false})
		specs.append({"key": "prog_boatyard_squalo", "type": "squalo", "pos": Vector3(-576.40, -0.28, 1505.20), "yaw": deg_to_rad(250.0), "col": Color(0.96, 0.96, 0.98), "always": false})
	if GameState.completed_missions.has("publicity_tour"):
		specs.append({"key": "prog_love_fist", "type": "love_fist", "pos": Vector3(-865.29, 3.82, -1158.36), "yaw": deg_to_rad(2.3), "col": Color(0.08, 0.08, 0.10), "always": false})
	if GameState.completed_missions.has("the_fastest_boat"):
		specs.append({"key": "prog_baron2_predator", "type": "predator", "pos": Vector3(-69.30, -0.30, -72.62), "yaw": deg_to_rad(104.6), "col": Color(0.16, 0.26, 0.46), "always": false})
		specs.append({"key": "prog_baron2_tropic", "type": "tropic", "pos": Vector3(237.48, -0.30, -302.24), "yaw": deg_to_rad(86.2), "col": Color(0.96, 0.96, 0.98), "always": false})
		specs.append({"key": "prog_baron2_dinghy1", "type": "dinghy", "pos": Vector3(403.03, -0.30, 178.58), "yaw": deg_to_rad(350.0), "col": Color(0.88, 0.36, 0.18), "always": false})
		specs.append({"key": "prog_baron2_dinghy2", "type": "dinghy", "pos": Vector3(231.05, -0.30, 130.18), "yaw": deg_to_rad(357.5), "col": Color(0.88, 0.36, 0.18), "always": false})
	return specs


func _sync_package_reward_vehicles() -> void:
	var specs: Array[Dictionary] = get_unlocked_progression_vehicle_specs()
	var active_keys: Dictionary = {}
	for sp_chk: Dictionary in specs:
		active_keys[String(sp_chk["key"])] = true

	var p_pos: Vector3 = GameState.NEW_GAME_SPAWN_POS
	var has_pl: bool = (GameState.player != null and is_instance_valid(GameState.player))
	if has_pl:
		p_pos = GameState.player.global_position

	var erase_keys: Array[String] = []
	for ex_k_v: Variant in _package_reward_vehicles.keys():
		var ex_k: String = String(ex_k_v)
		var ex_veh: Variant = _package_reward_vehicles[ex_k]
		if not active_keys.has(ex_k):
			if ex_veh is VehicleActor and is_instance_valid(ex_veh) and (ex_veh as VehicleActor).driver_player == null:
				(ex_veh as VehicleActor).queue_free()
			erase_keys.append(ex_k)
		elif ex_veh is VehicleActor and is_instance_valid(ex_veh):
			var va := ex_veh as VehicleActor
			if va.driver_player != null:
				va.mission_tag = ""
				erase_keys.append(ex_k)
			elif not ex_k.begins_with("pkg") and has_pl and va.global_position.distance_squared_to(p_pos) > 84100.0:
				va.queue_free()
				erase_keys.append(ex_k)
	for ek: String in erase_keys:
		_package_reward_vehicles.erase(ek)

	for sp: Dictionary in specs:
		var rkey: String = String(sp["key"])
		var existing: Variant = _package_reward_vehicles.get(rkey, null)
		if existing is VehicleActor and is_instance_valid(existing) and not (existing as VehicleActor).is_destroyed:
			continue
		var rpos: Vector3 = sp["pos"] as Vector3
		var always_spawn: bool = bool(sp.get("always", false))
		if not always_spawn and has_pl and rpos.distance_squared_to(p_pos) > 67600.0:
			continue
		if has_pl and rpos.distance_squared_to(p_pos) < 625.0 and _package_reward_vehicles.has(rkey):
			continue
		var spawned: VehicleActor = spawn_vehicle(String(sp["type"]), rpos, float(sp["yaw"]), "PARKED", sp["col"], "package_reward")
		if spawned != null:
			_package_reward_vehicles[rkey] = spawned


func _populate_initial_traffic_and_peds() -> void:
	# 延迟一帧等待物理空间构建完毕后，严格在干燥道路与人行道上初始化街区生态
	call_deferred("_deferred_initial_population")


func _deferred_initial_population() -> void:
	for _i: int in range(13):
		_spawn_random_traffic_car(true)
	_spawn_random_traffic_car(true, "vcpd_cruiser")
	for _j: int in range(16):
		_spawn_random_pedestrian(true)
	for _fc: int in range(2):
		_spawn_random_pedestrian(true, "police")


func _maintain_vc_car_generators(center: Vector3, allow_visible: bool = false) -> void:
	var vc_world: ViceCityWorld = _get_vc_world()
	if vc_world == null:
		return
	var gens: Array = vc_world.get_car_generators()
	if gens.is_empty():
		return
	var cam: Camera3D = get_viewport().get_camera_3d()

	# 清理超出 235m 且无玩家驾驶的生成车位实例，释放池位
	var stale_keys: Array[int] = []
	for k_raw: Variant in _active_cargens.keys():
		var gi: int = int(k_raw)
		var v_raw: Variant = _active_cargens[gi]
		if not is_instance_valid(v_raw):
			stale_keys.append(gi)
			continue
		var v_ex: VehicleActor = v_raw as VehicleActor
		if v_ex == null:
			stale_keys.append(gi)
			continue
		if v_ex.driver_player != null:
			# 玩家开走后解绑车位，待玩家离开远后再刷新下一辆
			v_ex.mission_tag = ""
			stale_keys.append(gi)
			continue
		var dv: float = v_ex.global_position.distance_to(center)
		if dv > 240.0 and (cam == null or not cam.is_position_in_frustum(v_ex.global_position + Vector3(0.0, 1.2, 0.0))):
			v_ex.queue_free()
			stale_keys.append(gi)
	for sk: int in stale_keys:
		_active_cargens.erase(sk)

	for i: int in range(gens.size()):
		if _active_cargens.has(i):
			continue
		var g: Dictionary = gens[i] as Dictionary
		var pa: Array = g["p"] as Array
		var gpos := Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
		var d: float = gpos.distance_to(center)
		if d > 195.0 or (not allow_visible and d < 42.0):
			continue
		if not allow_visible and not _is_hidden_from_player_camera(gpos, 45.0, 145.0):
			continue
		if not _is_vehicle_space_free(gpos, 6.5):
			continue
		var v_id: String = String(g.get("v", "random"))
		var yaw_g: float = float(g.get("yaw", 0.0))
		if v_id == "random" or v_id == "":
			v_id = _pick_district_vehicle_type(gpos)
		var col_ovr := Color(0, 0, 0, 0)
		var c1: int = int(g.get("c1", -1))
		if v_id == "kaufman_cab" and GameState.completed_missions.has("cabmaggedon") and Vector2(gpos.x + 1003.1, gpos.z + 207.4).length_squared() < 25.0:
			v_id = "zebra"
		elif v_id == "infernus" and GameState.completed_missions.has("rub_out") and Vector2(gpos.x + 363.0, gpos.z - 532.2).length_squared() < 25.0:
			c1 = 1
			yaw_g = 0.0
		if c1 >= 0 and c1 < VehicleCatalog.COLOR_PALETTE.size():
			col_ovr = VehicleCatalog.COLOR_PALETTE[c1]
		var gy: float = _sample_node_ground(gpos, 2.4, 3.6, false)
		if gy < -50.0:
			continue
		gpos.y = gy + 0.12
		var pv: VehicleActor = spawn_vehicle(v_id, gpos, yaw_g, "PARKED", col_ovr, "vc_cargen")
		_active_cargens[i] = pv


func _maintain_world_population() -> void:
	if GameState.player == null or not is_instance_valid(GameState.player):
		return
	var p_pos: Vector3 = GameState.player.global_position
	var cam: Camera3D = get_viewport().get_camera_3d()

	if GameState.use_real_vc_world:
		_maintain_vc_car_generators(p_pos, false)

	var traffic_count: int = 0
	var patrol_cruiser_count: int = 0
	for v_node: Node in get_tree().get_nodes_in_group("vehicles"):
		var v: VehicleActor = v_node as VehicleActor
		if v == null or not is_instance_valid(v):
			continue
		if v.driver_player != null or v.mission_tag != "" or v.ai_mode in ["POLICE_HELI", "POLICE_HELI_RETREAT", "POLICE_ROADBLOCK"]:
			continue
		var d_v: float = v.global_position.distance_to(p_pos)
		var v_in_view: bool = (cam != null and cam.is_position_in_frustum(v.global_position + Vector3(0.0, 1.2, 0.0)))
		# 任何无司机遗留在路上的临时空车/事故弃车，离开视野 72m 或距离 135m 即迅速清理，绝不长期堵死马路！
		if v.ai_mode == "PARKED":
			if d_v > 135.0 or (d_v > 72.0 and not v_in_view):
				v.queue_free()
		elif d_v > 225.0 or (d_v > 155.0 and not v_in_view):
			v.queue_free()
		elif v.ai_mode in ["TRAFFIC", "TRAFFIC_PANIC"]:
			traffic_count += 1
			if v.is_police:
				patrol_cruiser_count += 1

	var raw_td: Variant = GameState.user_settings.get("traffic_density", 1)
	var td_idx: int = clampi(int(raw_td) if (raw_td is int or raw_td is float) else 1, 0, 2)
	var td_mult: float = 0.55 if td_idx == 0 else (1.40 if td_idx == 2 else 1.0)
	var max_cars: int = maxi(4, int(roundf(float(MAX_TRAFFIC_CARS) * td_mult)))
	var max_peds: int = maxi(6, int(roundf(float(MAX_PEDESTRIANS) * td_mult)))

	if traffic_count < max_cars:
		var spawn_burst: int = mini(2, max_cars - traffic_count)
		for _b: int in range(spawn_burst):
			if GameState.wanted_level == 0 and patrol_cruiser_count < 1:
				_spawn_random_traffic_car(false, "vcpd_cruiser")
				patrol_cruiser_count += 1
			else:
				_spawn_random_traffic_car(false)

	var ped_count: int = 0
	var patrol_cop_count: int = 0
	for n_node: Node in get_tree().get_nodes_in_group("npcs"):
		var npc: NpcActor = n_node as NpcActor
		if npc == null or not is_instance_valid(npc):
			continue
		if npc.mission_tag != "":
			continue
		var d_n: float = npc.global_position.distance_to(p_pos)
		var n_in_view: bool = (cam != null and cam.is_position_in_frustum(npc.global_position + Vector3(0.0, 1.0, 0.0)))
		if d_n > 145.0 or (d_n > 98.0 and not n_in_view):
			npc.queue_free()
		elif npc.role in ["civ", "gang"]:
			ped_count += 1
		elif npc.role == "police":
			patrol_cop_count += 1

	if ped_count < max_peds:
		for _pb: int in range(mini(2, max_peds - ped_count)):
			if (GameState.time_of_day >= 20.0 or GameState.time_of_day < 5.0) and randf() < 0.16:
				_spawn_random_pedestrian(false, "prostitute")
			else:
				_spawn_random_pedestrian(false)
	if GameState.wanted_level == 0 and patrol_cop_count < 2:
		_spawn_random_pedestrian(false, "police")
	_maintain_fort_baxter_garrison(p_pos)
	_maintain_emergency_dispatches(p_pos)
	_maintain_beach_ecosystem(p_pos)
	if GameState.wanted_level == 0 and _good_citizen_cd <= 0.0 and GameState.active_mission_id == "":
		_maybe_spawn_cop_chasing_criminal(p_pos)


func dispatch_police_helicopter_if_needed(immediate_close: bool = false) -> VehicleActor:
	var stars: int = GameState.wanted_level
	if stars < 3 or GameState.player == null or not is_instance_valid(GameState.player) or (GameState.active_cull_zone_flags & 16) != 0:
		return null

	var desired_helis: int = 2 if stars >= 4 else 1
	var active_helis: int = 0
	var existing_heli: VehicleActor = null
	for v_node: Node in get_tree().get_nodes_in_group("vehicles"):
		var vh: VehicleActor = v_node as VehicleActor
		if vh != null and is_instance_valid(vh) and not vh.is_destroyed and vh.ai_mode == "POLICE_HELI":
			active_helis += 1
			existing_heli = vh
	if active_helis >= desired_helis:
		return existing_heli

	var p_pos: Vector3 = GameState.player.global_position
	var cam: Camera3D = get_viewport().get_camera_3d()
	var back_dir := Vector3(0.0, 0.0, 1.0)
	if cam != null:
		var cf: Vector3 = -cam.global_transform.basis.z
		cf.y = 0.0
		if cf.length() > 0.05:
			back_dir = -cf.normalized()

	var side_dir := Vector3(-back_dir.z, 0.0, back_dir.x)
	var side_sign: float = 1.0 if (active_helis % 2 == 0) else -1.0
	var spawn_dist: float = randf_range(68.0, 88.0) if immediate_close else randf_range(135.0, 175.0)
	var spawn_alt: float = maxf(p_pos.y + 30.0, 38.0) + float(active_helis) * 8.0
	var h_pos: Vector3 = p_pos + back_dir * spawn_dist + side_dir * (side_sign * 28.0)
	if GameState.use_real_vc_world:
		h_pos.x = clampf(h_pos.x, -2050.0, 920.0)
		h_pos.z = clampf(h_pos.z, -1850.0, 1950.0)
	else:
		h_pos.x = clampf(h_pos.x, -560.0, 560.0)
		h_pos.z = clampf(h_pos.z, -470.0, 470.0)
	h_pos.y = spawn_alt

	var heli_Type: String = "police_maverick"
	var face_yaw: float = atan2(-(p_pos.x - h_pos.x), -(p_pos.z - h_pos.z))
	var cop_heli: VehicleActor = spawn_vehicle(heli_Type, h_pos, face_yaw, "POLICE_HELI")
	cop_heli.has_ai_driver = true
	cop_heli.rotor_rpm = 1.0
	var launch_dir: Vector3 = (p_pos - h_pos)
	launch_dir.y = 0.0
	if launch_dir.length() > 1.0:
		launch_dir = launch_dir.normalized()
		cop_heli.velocity = launch_dir * 46.0
		cop_heli.current_speed = 46.0
	return cop_heli


func _maintain_police_response() -> void:
	var stars: int = GameState.wanted_level
	if stars <= 0 or GameState.player == null or not is_instance_valid(GameState.player) or (GameState.active_cull_zone_flags & 16) != 0:
		return

	if stars >= 3:
		dispatch_police_helicopter_if_needed(false)
		if _roadblock_cooldown <= 0.0:
			var rb_deployed: Node3D = deploy_police_roadblock_ahead(false)
			if rb_deployed != null:
				_roadblock_cooldown = 16.0 if stars < 4 else 10.5

	var p_pos: Vector3 = GameState.player.global_position
	var p_veh: VehicleActor = GameState.player.get("current_vehicle") as VehicleActor
	var player_in_water: bool = GameState.is_water_xz(p_pos.x, p_pos.z) or (p_veh != null and is_instance_valid(p_veh) and p_veh.domain == "sea")

	# 绝不凭空在玩家面前刷出步行警察！所有警力均通过远处视锥外/街角遮挡出动的警车（或海上武装巡逻艇）赶赴现场追捕
	if player_in_water:
		if stars < 2:
			return
		var active_boats: int = 0
		for v_node: Node in get_tree().get_nodes_in_group("vehicles"):
			var vb: VehicleActor = v_node as VehicleActor
			if vb != null and is_instance_valid(vb) and vb.ai_mode == "POLICE_MARINE" and not vb.is_destroyed:
				active_boats += 1
		if active_boats < mini(stars - 1, 2):
			for _att: int in range(18):
				var ang: float = randf() * TAU
				var dist_w: float = randf_range(125.0, 210.0)
				var b_cand := Vector3(p_pos.x + cos(ang) * dist_w, -0.24, clampf(p_pos.z + sin(ang) * dist_w, -1950.0, 1950.0))
				if not GameState.is_water_xz(b_cand.x, b_cand.z):
					continue
				if not _is_hidden_from_player_camera(b_cand, 110.0, 200.0):
					continue
				if _is_vehicle_space_free(b_cand, 16.0):
					var p_boat: VehicleActor = spawn_vehicle("predator", b_cand, atan2(-(p_pos.x - b_cand.x), -(p_pos.z - b_cand.z)), "POLICE_MARINE")
					p_boat.has_ai_driver = true
					break
		return

	var active_cops: int = get_tree().get_nodes_in_group("police_units").size()
	var active_cop_cars: int = 0
	for v_node: Node in get_tree().get_nodes_in_group("vehicles"):
		var v: VehicleActor = v_node as VehicleActor
		if v != null and is_instance_valid(v) and v.ai_mode == "POLICE_PURSUIT" and not v.is_destroyed and not v.is_submerged:
			active_cop_cars += 1

	var desired_cars: int = mini(stars, 5)
	var max_total_officers: int = stars * 2 + 3
	if active_cop_cars >= desired_cars or active_cops >= max_total_officers:
		return

	# 在距离玩家 105m~205m 的镜头背后或建筑遮挡相邻干道生成 VCPD 警车 / SWAT 特警 / FBI / 军方载具，拉响警笛疾驰包抄！
	var vc_w_pol: ViceCityWorld = _get_vc_world()
	if GameState.use_real_vc_world and vc_w_pol != null:
		for _vc_cop_try: int in range(20):
			var samp_c: Dictionary = vc_w_pol.sample_road_spawn_near(p_pos, 95.0, 195.0)
			if samp_c.is_empty():
				break
			var c_pos: Vector3 = samp_c["pos"] as Vector3
			var c_yaw: float = float(samp_c["yaw"])
			if not _is_hidden_from_player_camera(c_pos, 85.0, 185.0):
				continue
			if not _is_vehicle_space_free(c_pos, 14.0):
				continue
			var gy_c: float = _sample_node_ground(c_pos, 2.8, 4.0, false)
			if gy_c < -50.0:
				continue
			c_pos.y = gy_c + 0.16
			var cop_arch_vc: String = "police"
			var cop_paint_vc: Color = Color(0, 0, 0, 0)
			if stars >= 6:
				cop_arch_vc = "rhino_tank" if randf() < 0.48 else "barracks_ol"
				cop_paint_vc = Color(0.28, 0.34, 0.22)
			elif stars == 5:
				cop_arch_vc = "fbi_rancher"
				cop_paint_vc = Color(0.08, 0.10, 0.14)
			elif stars == 4:
				cop_arch_vc = "enforcer" if randf() < 0.65 else "police"
				cop_paint_vc = Color(0.10, 0.16, 0.28) if cop_arch_vc == "enforcer" else Color(0, 0, 0, 0)
			elif stars == 3 and randf() < 0.45:
				cop_arch_vc = "vice_cheetah"
				cop_paint_vc = Color(0.16, 0.18, 0.24)
			var cop_car_vc: VehicleActor = spawn_vehicle(cop_arch_vc, c_pos, c_yaw, "POLICE_PURSUIT", cop_paint_vc)
			cop_car_vc.has_ai_driver = true
			if samp_c.has("cur_id") and samp_c.has("next_id"):
				cop_car_vc.bind_vc_road_link(
					int(samp_c["cur_id"]),
					int(samp_c["next_id"]),
					int(samp_c.get("lanes", 1)),
					float(samp_c.get("median", 0.0)),
					int(samp_c.get("cross", 0)),
					int(samp_c.get("lane_idx", 0)),
					int(samp_c.get("opp_lanes", 1))
				)
			var cop_fwd := Vector3(-sin(c_yaw), 0.0, -cos(c_yaw))
			cop_car_vc.current_speed = 15.5
			cop_car_vc.velocity = cop_fwd * 15.5
			return
		return

	for _attempt: int in range(22):
		var rx_cand: float = GameState.road_x_coords[randi() % GameState.road_x_coords.size()]
		if absf(rx_cand - p_pos.x) > 260.0:
			continue
		var z_offset: float = randf_range(125.0, 220.0) * (1.0 if randi() % 2 == 0 else -1.0)
		var cz: float = clampf(p_pos.z + z_offset, -435.0, 435.0)
		var lane_x: float = rx_cand + (-4.6 if p_pos.z > cz else 4.6)
		var dry_y: float = _sample_dry_ground(lane_x, cz)
		if dry_y < -50.0:
			continue
		var cand := Vector3(lane_x, dry_y + 0.24, cz)
		if not _is_hidden_from_player_camera(cand, 118.0, 220.0):
			continue
		if not _is_vehicle_space_free(cand, 15.0):
			continue
		var cop_yaw: float = PI if p_pos.z > cz else 0.0
		# 1~6 星阶梯式警力部署：
		# 1~2★ VCPD 巡逻警车 | 3★ VCPD 缉毒便衣猎豹跑车 | 4★ SWAT 特警装甲车 Enforcer | 5★ FBI 联邦重装越野 | 6★ 美军 Rhino 坦克与军用运兵车！
		var cop_arch: String = "police"
		var cop_paint: Color = Color(0, 0, 0, 0)
		if stars >= 6:
			cop_arch = "rhino_tank" if randf() < 0.48 else "barracks_ol"
			cop_paint = Color(0.28, 0.34, 0.22)
		elif stars == 5:
			cop_arch = "fbi_rancher"
			cop_paint = Color(0.08, 0.10, 0.14)
		elif stars == 4:
			cop_arch = "enforcer" if randf() < 0.65 else "police"
			cop_paint = Color(0.10, 0.16, 0.28) if cop_arch == "enforcer" else Color(0, 0, 0, 0)
		elif stars == 3 and randf() < 0.45:
			cop_arch = "vice_cheetah"
			cop_paint = Color(0.16, 0.18, 0.24)
		var cop_car: VehicleActor = spawn_vehicle(cop_arch, cand, cop_yaw, "POLICE_PURSUIT", cop_paint)
		cop_car.has_ai_driver = true
		return


func _sample_node_ground(node_pos: Vector3, max_up: float = 2.4, max_down: float = 3.2, check_headroom: bool = false) -> float:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(
		Vector3(node_pos.x, node_pos.y + max_up, node_pos.z),
		Vector3(node_pos.x, node_pos.y - max_down, node_pos.z),
		1
	)
	var hit: Dictionary = space.intersect_ray(q)
	if hit.is_empty():
		return -999.0
	var nrm: Vector3 = hit["normal"]
	var hy: float = float(hit["position"].y)
	if nrm.y < 0.75 or hy < -0.08:
		return -999.0
	if hy < 0.20 and GameState.is_water_xz(node_pos.x, node_pos.z):
		return -999.0
	if check_headroom:
		var hq := PhysicsRayQueryParameters3D.create(
			Vector3(node_pos.x, hy + 0.25, node_pos.z),
			Vector3(node_pos.x, hy + 1.85, node_pos.z),
			1
		)
		if not space.intersect_ray(hq).is_empty():
			return -999.0
	return hy


func _sample_dry_ground(x: float, z: float) -> float:
	if GameState.is_water_xz(x, z):
		return -999.0
	for b_entry: Dictionary in GameState.building_footprints:
		var rect: Rect2 = b_entry["rect"]
		if rect.grow(1.2).has_point(Vector2(x, z)):
			return -999.0
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var top_y: float = 45.0 if GameState.use_real_vc_world else 15.0
	var max_y: float = 34.0 if GameState.use_real_vc_world else 7.5
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, top_y, z), Vector3(x, -1.0, z), 1)
	var hit: Dictionary = space.intersect_ray(q)
	if hit.is_empty():
		return -999.0
	var nrm: Vector3 = hit["normal"]
	var hy: float = float(hit["position"].y)
	if nrm.y < 0.78 or hy < -0.08 or hy > max_y:
		return -999.0
	return hy


func _is_hidden_from_player_camera(cand_pos: Vector3, min_dist: float, min_unoccluded_front_dist: float) -> bool:
	if GameState.player == null or not is_instance_valid(GameState.player):
		return true
	var p_pos: Vector3 = GameState.player.global_position
	var d_player: float = cand_pos.distance_to(p_pos)
	if d_player < min_dist:
		return false

	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return d_player >= min_dist

	var target_eye: Vector3 = cand_pos + Vector3(0.0, 1.35, 0.0)
	var to_cand: Vector3 = target_eye - cam.global_position
	var cam_dist: float = to_cand.length()
	if cam_dist < min_dist:
		return false

	var cam_fwd: Vector3 = -cam.global_transform.basis.z.normalized()
	var in_view_cone: bool = (
		cam.is_position_in_frustum(cand_pos + Vector3(0.0, 0.9, 0.0))
		or cam.is_position_in_frustum(cand_pos + Vector3(0.0, 2.3, 0.0))
		or cam_fwd.dot(to_cand.normalized()) > 0.34
	)
	if not in_view_cone:
		# 位于玩家镜头背后或侧后方盲区：自然无感生成
		return true

	if cam_dist >= min_unoccluded_front_dist:
		# 位于远端天际线 200m+ 之外：允许远景汇入
		return true

	# 位于镜头前方中距离时：必须有真实城市建筑墙体完全遮挡视线（如街角转弯后方），否则严禁当面凭空刷出！
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var los_q := PhysicsRayQueryParameters3D.create(cam.global_position, target_eye, 1)
	var los_hit: Dictionary = space.intersect_ray(los_q)
	if los_hit.is_empty():
		return false
	var hit_pos: Vector3 = los_hit["position"]
	return hit_pos.distance_to(target_eye) > 9.5


func _pick_district_vehicle_type(pos: Vector3) -> String:
	var district_hint: String = GameState.current_district
	if GameState.use_real_vc_world:
		if pos.x <= -1180.0 and pos.z >= 150.0 and pos.z <= 850.0:
			district_hint = "Fort Baxter Air Base"
		elif pos.x <= -1050.0 and pos.z > 850.0:
			district_hint = "Escobar International"
		elif pos.x >= 40.0 or (pos.x >= -150.0 and pos.z >= 820.0):
			district_hint = "Vice Point" if pos.z <= 220.0 else ("Washington Beach" if pos.z < 920.0 else "Ocean Beach")
		elif pos.x > -720.0 and pos.z >= 260.0 and pos.z <= 820.0:
			district_hint = "Starfish Island"
		elif pos.x > -240.0 and pos.z < 260.0:
			district_hint = "Prawn Island" if pos.z <= -760.0 else "Leaf Links"
		else:
			district_hint = "Downtown" if pos.z <= -380.0 else ("Little Haiti" if pos.z <= 320.0 else ("Little Havana" if pos.z <= 960.0 else "Viceport"))
		return VehicleCatalog.pick_district_vehicle(district_hint)
	if pos.z > 518.0 and pos.x <= -110.0:
		district_hint = "Fort Baxter Air Base" if (pos.x <= -410.0 and pos.z <= 690.0) else "Escobar International"
	elif pos.x >= 148.0:
		district_hint = "Vice Point" if pos.z <= -160.0 else ("Washington Beach" if pos.z < 125.0 else "Ocean Beach")
	elif pos.x > -120.0:
		district_hint = "Starfish Island" if absf(pos.z) <= 120.0 else ("Leaf Links" if pos.z > -232.0 else "Prawn Island")
	else:
		district_hint = "Downtown" if pos.z <= -185.0 else ("Little Haiti" if pos.z <= 45.0 else ("Little Havana" if pos.z <= 268.0 else "Viceport"))
	return VehicleCatalog.pick_district_vehicle(district_hint)


func _spawn_random_traffic_car(is_initial: bool = false, forced_type: String = "") -> void:
	if GameState.cutscene_active:
		return
	var ref_pos: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else GameState.NEW_GAME_SPAWN_POS

	var vc_world: ViceCityWorld = _get_vc_world()
	if GameState.use_real_vc_world and vc_world != null:
		for _vc_try: int in range(22):
			var samp: Dictionary = vc_world.sample_road_spawn_near(ref_pos, 38.0 if is_initial else 72.0, 185.0)
			if samp.is_empty():
				break
			var sp_pos: Vector3 = samp["pos"] as Vector3
			var sp_yaw: float = float(samp["yaw"])
			if not is_initial and not _is_hidden_from_player_camera(sp_pos, 68.0, 155.0):
				continue
			var gy_t: float = _sample_node_ground(sp_pos, 2.8, 4.0, false)
			if gy_t < -50.0:
				continue
			sp_pos.y = gy_t + 0.04
			if _is_vehicle_space_free(sp_pos, 15.0):
				var chosen_vc: String = forced_type if forced_type != "" else _pick_district_vehicle_type(sp_pos)
				var car_vc: VehicleActor = spawn_vehicle(chosen_vc, sp_pos, sp_yaw, "TRAFFIC")
				if samp.has("cur_id") and samp.has("next_id"):
					car_vc.bind_vc_road_link(
						int(samp["cur_id"]),
						int(samp["next_id"]),
						int(samp.get("lanes", 1)),
						float(samp.get("median", 0.0)),
						int(samp.get("cross", 0)),
						int(samp.get("lane_idx", 0)),
						int(samp.get("opp_lanes", 1))
					)
				var fwd_vc := Vector3(-sin(sp_yaw), 0.0, -cos(sp_yaw))
				var spd_vc: float = randf_range(10.5, 14.8)
				car_vc.current_speed = spd_vc
				car_vc.velocity = fwd_vc * spd_vc
				return
		return

	for _attempt: int in range(22):
		var cand_x: float = 0.0
		var cand_z: float = 0.0
		var yaw: float = 0.0
		var lane_off: float = 2.45 if (randi() % 2 == 0) else 7.15
		var span_r: float = 135.0 if is_initial else 155.0

		if randf() < 0.28:
			var bz: float = GameState.causeway_z_coords[randi() % GameState.causeway_z_coords.size()]
			var dir_east: bool = (randi() % 2 == 0)
			cand_x = clampf(ref_pos.x + randf_range(-span_r, span_r), -460.0, 265.0)
			cand_z = bz + (lane_off if dir_east else -lane_off)
			yaw = -PI * 0.5 if dir_east else PI * 0.5
		else:
			var near_roads: Array[float] = []
			for rx: float in GameState.road_x_coords:
				if absf(rx - ref_pos.x) < 185.0:
					near_roads.append(rx)
			if near_roads.is_empty():
				near_roads = GameState.road_x_coords
			var rx_pick: float = near_roads[randi() % near_roads.size()]
			var dir_south: bool = (randi() % 2 == 0)
			cand_x = rx_pick + (-lane_off if dir_south else lane_off)
			cand_z = clampf(ref_pos.z + randf_range(-span_r, span_r), -430.0, 430.0)
			yaw = PI if dir_south else 0.0

		# 不直接刷在十字路口正中心，保证初始车流均位于标准路段车道内
		var inside_junction: bool = false
		for ax_chk: float in GameState.all_avenue_x:
			for az_chk: float in GameState.road_z_coords:
				if absf(cand_x - ax_chk) < 16.0 and absf(cand_z - az_chk) < 16.0:
					inside_junction = true
					break
			if inside_junction:
				break
		if inside_junction:
			continue

		var dry_y: float = _sample_dry_ground(cand_x, cand_z)
		if dry_y < -50.0:
			continue
		var pos := Vector3(cand_x, dry_y + 0.24, cand_z)

		if is_initial:
			if pos.distance_to(ref_pos) < 28.0:
				continue
		else:
			if not _is_hidden_from_player_camera(pos, 65.0, 142.0):
				continue

		if _is_vehicle_space_free(pos, 16.0):
			var chosen: String = forced_type if forced_type != "" else _pick_district_vehicle_type(pos)
			var car: VehicleActor = spawn_vehicle(chosen, pos, yaw, "TRAFFIC")
			# 出生自带顺滑巡航初速度，直接无缝汇入正常行驶车流！
			var fwd_c := Vector3(-sin(yaw), 0.0, -cos(yaw))
			var init_spd: float = randf_range(9.5, 13.0)
			car.current_speed = init_spd
			car.velocity = fwd_c * init_spd
			return


func _is_vehicle_space_free(pos: Vector3, min_dist: float) -> bool:
	for v_node: Node in get_tree().get_nodes_in_group("vehicles"):
		var v: Node3D = v_node as Node3D
		if v != null and is_instance_valid(v) and v.global_position.distance_to(pos) < min_dist:
			return false
	return true


func _spawn_random_pedestrian(is_initial: bool = false, role_override: String = "civ") -> void:
	if GameState.cutscene_active:
		return
	var ref_pos: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else GameState.NEW_GAME_SPAWN_POS
	var vc_world: ViceCityWorld = _get_vc_world()
	if GameState.use_real_vc_world and vc_world != null:
		for _vc_p: int in range(20):
			var p_samp: Dictionary = vc_world.sample_ped_spawn_near(ref_pos, 32.0 if is_initial else 42.0, 118.0)
			if p_samp.is_empty():
				break
			var p_cand: Vector3 = p_samp["pos"] as Vector3
			if p_cand == Vector3.ZERO:
				break
			if p_cand.distance_to(GameState.NEW_GAME_SPAWN_POS) < 24.0:
				continue
			if not is_initial and not _is_hidden_from_player_camera(p_cand, 38.0, 96.0):
				continue
			var gy_p: float = _sample_node_ground(p_cand, 2.2, 3.0, true)
			if gy_p < -50.0:
				continue
			p_cand.y = gy_p + 0.14
			var spawned_p: NpcActor = null
			if role_override == "civ":
				var z_spec: Dictionary = PedFactionData.sample_zone_ped_spec(p_cand, GameState.time_of_day, _seed_counter + 1, GameState.is_property_owned("vercetti_estate"))
				spawned_p = spawn_zone_npc(z_spec, p_cand) if not z_spec.is_empty() else spawn_npc("civ", p_cand)
			else:
				spawned_p = spawn_npc(role_override, p_cand)
			var cid_p: int = int(p_samp.get("cur_id", -1))
			var nid_p: int = int(p_samp.get("next_id", -1))
			if spawned_p != null and cid_p >= 0 and nid_p >= 0:
				spawned_p.bind_vc_ped_link(cid_p, nid_p, int(p_samp.get("cross", 0)))
			return
		return
	var span_p: float = 105.0 if is_initial else 108.0
	for _attempt: int in range(24):
		var px: float = 266.0
		var pz: float = 215.0
		if role_override == "civ" and ref_pos.x > 130.0 and randf() < 0.24:
			px = randf_range(316.0, 378.0) # 海滨木栈长廊与黄金白沙滩市民
			pz = clampf(ref_pos.z + randf_range(-span_p, span_p), -430.0, 430.0)
		elif randf() < 0.30:
			# 横向街区人行道市民 (严格位于 rz ± 12.0 人行道台阶上，绝不刷进机动车道)
			var rz_pick: float = _nearest_road_z(ref_pos.z + randf_range(-90.0, 90.0))
			pz = rz_pick + (12.0 if randi() % 2 == 0 else -12.0)
			px = clampf(ref_pos.x + randf_range(-span_p, span_p), -540.0, 302.0)
		else:
			# 南北大道人行道市民 (严格位于 rx ± 12.0 人行道台阶上)
			var rx: float = _nearest_road_x(ref_pos.x + randf_range(-90.0, 90.0))
			px = rx + (12.0 if randi() % 2 == 0 else -12.0)
			pz = clampf(ref_pos.z + randf_range(-span_p, span_p), -430.0, 430.0)

		# 严格排除机动车道沥青路面与路口斑马线正中
		var on_roadbed: bool = false
		for ax_c: float in GameState.all_avenue_x:
			if absf(px - ax_c) < 10.6:
				on_roadbed = true
				break
		for az_c: float in GameState.road_z_coords:
			if absf(pz - az_c) < 10.6:
				on_roadbed = true
				break
		if on_roadbed:
			continue

		var dry_y: float = _sample_dry_ground(px, pz)
		if dry_y < -50.0:
			continue
		var cand := Vector3(px, dry_y + 0.14, pz)
		if is_initial:
			if cand.distance_to(ref_pos) < 14.0:
				continue
		else:
			if not _is_hidden_from_player_camera(cand, 34.0, 84.0):
				continue
		var lead_npc: NpcActor = spawn_npc(role_override, cand)
		# 30% 概率两两结伴并肩逛街
		if role_override == "civ" and randf() < 0.30:
			var buddy_pos := cand + Vector3(0.95 if absf(px - 280.0) > 12.0 else 0.0, 0.0, 1.05)
			var by: float = _sample_dry_ground(buddy_pos.x, buddy_pos.z)
			if by > -50.0:
				buddy_pos.y = by + 0.14
				var buddy: NpcActor = spawn_npc("civ", buddy_pos)
				if buddy != null and lead_npc != null:
					buddy._walk_dir = lead_npc._walk_dir
		return


func _nearest_road_x(x_val: float) -> float:
	var best: float = GameState.road_x_coords[0]
	for rx: float in GameState.road_x_coords:
		if absf(rx - x_val) < absf(best - x_val):
			best = rx
	return best


func _nearest_road_z(z_val: float) -> float:
	var best: float = GameState.road_z_coords[0]
	for rz: float in GameState.road_z_coords:
		if absf(rz - z_val) < absf(best - z_val):
			best = rz
	return best


func _cleanup_police_roadblocks() -> void:
	var p_pos: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else Vector3.ZERO
	var stars: int = GameState.wanted_level
	for rb_node: Node in get_tree().get_nodes_in_group("police_roadblocks"):
		var rb: PoliceRoadblock = rb_node as PoliceRoadblock
		if rb == null or not is_instance_valid(rb):
			continue
		if stars <= 0:
			rb.dissolve_roadblock(false)
		elif GameState.player != null and rb.global_position.distance_to(p_pos) > 255.0:
			rb.dissolve_roadblock(true)


func deploy_police_roadblock_ahead(immediate_for_test: bool = false) -> Node3D:
	if GameState.player == null or not is_instance_valid(GameState.player):
		return null
	var p: CharacterBody3D = GameState.player
	var pl_veh: VehicleActor = p.get("current_vehicle") as VehicleActor
	var p_pos: Vector3 = pl_veh.global_position if (pl_veh != null and is_instance_valid(pl_veh)) else p.global_position
	if GameState.is_water_xz(p_pos.x, p_pos.z):
		return null

	var active_rbs: Array[Node] = get_tree().get_nodes_in_group("police_roadblocks")
	var max_rbs: int = 3 if immediate_for_test else mini(2, maxi(1, GameState.wanted_level - 1))
	if active_rbs.size() >= max_rbs and not immediate_for_test:
		return null

	var travel_dir := Vector3.ZERO
	if pl_veh != null and is_instance_valid(pl_veh) and absf(pl_veh.current_speed) > 2.2:
		travel_dir = Vector3(pl_veh.velocity.x, 0.0, pl_veh.velocity.z)
	if travel_dir.length() < 0.2:
		var cam_y: float = float(p.call("get_camera_yaw")) if p.has_method("get_camera_yaw") else p.rotation.y
		travel_dir = Vector3(-sin(cam_y), 0.0, -cos(cam_y))
	travel_dir = travel_dir.normalized()

	var vc_w_rb: ViceCityWorld = _get_vc_world()
	if GameState.use_real_vc_world and vc_w_rb != null:
		var rb_dists: Array[float] = []
		if immediate_for_test:
			rb_dists.assign([62.0, 78.0, 96.0])
		else:
			rb_dists.assign([132.0, 155.0, 178.0])
		for d_rb: float in rb_dists:
			var probe_p: Vector3 = p_pos + travel_dir * d_rb
			var snapped_rb: Dictionary = vc_w_rb.snap_vehicle_to_car_graph(probe_p, travel_dir)
			if snapped_rb.is_empty():
				continue
			var u_rb: int = int(snapped_rb["cur_id"])
			var w_rb: int = int(snapped_rb["next_id"])
			var pu_rb: Vector3 = vc_w_rb.get_car_node_pos(u_rb)
			var pw_rb: Vector3 = vc_w_rb.get_car_node_pos(w_rb)
			var mid_rb: Vector3 = pu_rb.lerp(pw_rb, 0.5)
			var gy_rb: float = _sample_node_ground(mid_rb, 2.8, 4.0, false)
			if gy_rb < -50.0:
				continue
			var rb_pos_vc := Vector3(mid_rb.x, gy_rb, mid_rb.z)
			if rb_pos_vc.distance_to(p_pos) < 38.0:
				continue
			if not immediate_for_test and not _is_hidden_from_player_camera(rb_pos_vc, 108.0, 155.0):
				continue
			var too_close_vc: bool = false
			for ex_n: Node in active_rbs:
				var ex_r: Node3D = ex_n as Node3D
				if ex_r != null and is_instance_valid(ex_r) and ex_r.global_position.distance_to(rb_pos_vc) < 75.0:
					too_close_vc = true
					break
			if too_close_vc or not _is_vehicle_space_free(rb_pos_vc, 10.0):
				continue
			var seg_v_rb := Vector3(pw_rb.x - pu_rb.x, 0.0, pw_rb.z - pu_rb.z)
			var app_yaw_vc: float = atan2(-seg_v_rb.x, -seg_v_rb.z) if seg_v_rb.length_squared() > 0.1 else atan2(-travel_dir.x, -travel_dir.z)
			var rb_vc := PoliceRoadblock.new()
			add_child(rb_vc)
			rb_vc.setup_roadblock(self, rb_pos_vc, app_yaw_vc, 1.0)
			return rb_vc
		return null

	var prefer_ns: bool = absf(travel_dir.z) >= absf(travel_dir.x)
	var dist_candidates: Array[float] = []
	if immediate_for_test:
		dist_candidates.assign([56.0, 68.0, 80.0, 46.0, 94.0])
	else:
		dist_candidates.assign([138.0, 155.0, 172.0, 190.0])

	for pass_idx: int in range(2):
		var use_ns: bool = prefer_ns if pass_idx == 0 else (not prefer_ns)
		for d_ahead: float in dist_candidates:
			var cand_x: float = 0.0
			var cand_z: float = 0.0
			var approach_yaw: float = 0.0
			var mirror_s: float = 1.0

			if use_ns:
				var rx: float = _nearest_road_x(p_pos.x)
				if absf(rx - p_pos.x) > 48.0 and pass_idx == 0:
					break
				var dir_z: float = -1.0 if travel_dir.z <= 0.0 else 1.0
				approach_yaw = 0.0 if dir_z < 0.0 else PI
				cand_x = rx
				cand_z = clampf(p_pos.z + dir_z * d_ahead, -430.0, 430.0)
				for az: float in GameState.road_z_coords:
					if absf(cand_z - az) < 16.5:
						cand_z += dir_z * 18.5
						break
				cand_z = clampf(cand_z, -430.0, 430.0)
				# 根据玩家所在车道智能选择封锁侧，确保钉刺带精准横铺在前方行车逃生通道上
				var rel_right: float = (p_pos.x - rx) * (-dir_z)
				mirror_s = -1.0 if rel_right < -1.8 else 1.0
			else:
				var rz: float = _nearest_road_z(p_pos.z)
				if absf(rz - p_pos.z) > 48.0 and pass_idx == 0:
					break
				var dir_x: float = 1.0 if travel_dir.x >= 0.0 else -1.0
				approach_yaw = -PI * 0.5 if dir_x > 0.0 else PI * 0.5
				cand_z = rz
				cand_x = clampf(p_pos.x + dir_x * d_ahead, -520.0, 295.0)
				for ax: float in GameState.all_avenue_x:
					if absf(cand_x - ax) < 16.5:
						cand_x += dir_x * 18.5
						break
				cand_x = clampf(cand_x, -520.0, 295.0)
				var rel_right_ew: float = (p_pos.z - rz) * dir_x
				mirror_s = -1.0 if rel_right_ew < -1.8 else 1.0

			var ground_y: float = _sample_dry_ground(cand_x, cand_z)
			if ground_y < -50.0:
				continue
			var rb_pos := Vector3(cand_x, ground_y, cand_z)
			if rb_pos.distance_to(p_pos) < 34.0:
				continue
			if not immediate_for_test and not _is_hidden_from_player_camera(rb_pos, 115.0, 150.0):
				continue

			var too_close_rb: bool = false
			for ex_node: Node in active_rbs:
				var ex_rb: Node3D = ex_node as Node3D
				if ex_rb != null and is_instance_valid(ex_rb) and ex_rb.global_position.distance_to(rb_pos) < 78.0:
					too_close_rb = true
					break
			if too_close_rb or not _is_vehicle_space_free(rb_pos, 9.5):
				continue

			var rb := PoliceRoadblock.new()
			add_child(rb)
			rb.setup_roadblock(self, rb_pos, approach_yaw, mirror_s)
			return rb
	return null


func spawn_vehicle(arch_id: String, pos: Vector3, yaw: float, mode: String = "TRAFFIC", col: Color = Color(0, 0, 0, 0), tag: String = "") -> VehicleActor:
	var canonical_id: String = String(VehicleCatalog.LEGACY_ALIASES[arch_id]) if VehicleCatalog.LEGACY_ALIASES.has(arch_id) else arch_id
	if not VehicleCatalog.VEHICLES.has(canonical_id):
		push_error("WorldSpawner.spawn_vehicle: unregistered vehicle arch_id '%s'" % arch_id)
		return null
	var v := VehicleActor.new()
	v.mission_tag = tag
	add_child(v)
	v.global_position = pos
	v.rotation.y = yaw
	v.setup_vehicle(canonical_id, col, mode)
	return v


func spawn_npc(role: String, pos: Vector3, tag: String = "", seed_override: int = -1) -> NpcActor:
	var use_seed: int = seed_override
	if use_seed < 0:
		_seed_counter += 1
		use_seed = _seed_counter
	var npc := NpcActor.new()
	add_child(npc)
	npc.global_position = pos
	npc.setup_npc(role, use_seed, tag)
	return npc


func spawn_zone_npc(zone_spec: Dictionary, pos: Vector3, seed_override: int = -1) -> NpcActor:
	var use_seed: int = seed_override
	if use_seed < 0:
		_seed_counter += 1
		use_seed = _seed_counter
	var npc := NpcActor.new()
	npc.preconfigure_zone_ped(zone_spec)
	add_child(npc)
	npc.global_position = pos
	var fac_s: String = String(zone_spec.get("faction", "civ"))
	var spawn_r: String = "gang" if PedFactionData.is_gang_faction(fac_s) else ("swat" if fac_s == "army" else ("police" if fac_s == "police" else "civ"))
	npc.setup_npc(spawn_r, use_seed, "")
	return npc


func _spawn_vice_bay_wildlife() -> void:
	if GameState.use_real_vc_world:
		return


static func resolve_driver_faction_for_vehicle(vehicle_type: String, is_police: bool) -> String:
	var vt: String = VehicleCatalog.resolve_id(vehicle_type)
	match vt:
		"cuban_hermes":
			return "cubans"
		"voodoo":
			return "haitians"
		"gang_burrito":
			return "sharks"
		"angel":
			return "bikers"
		"caddy":
			return "golfer"
		"fbi_rancher", "fbi_washington":
			return "fbi"
		"enforcer":
			return "swat"
		"barracks_ol", "rhino_tank", "hunter":
			return "army"
		"vice_cheetah":
			return "vice_squad"
		"ambulance":
			return "medic"
		"fire_truck":
			return "fireman"
	return "police" if is_police else "civ"


func spawn_ejected_driver(pos: Vector3, is_police: bool, seed_override: int = -1, vehicle_type: String = "") -> NpcActor:
	var fac: String = resolve_driver_faction_for_vehicle(vehicle_type, is_police)
	var npc: NpcActor = spawn_npc(fac, pos, "", seed_override)
	if not is_police and npc != null and npc.has_method("configure_driver_profile"):
		npc.configure_driver_profile(vehicle_type)
	if is_police or fac in ["cubans", "haitians", "sharks", "bikers", "vercetti_gang", "diaz_cartel"]:
		npc.ai_state = "combat"
		if GameState.player != null and is_instance_valid(GameState.player):
			npc._combat_enemy = GameState.player
	else:
		npc.ai_state = "flee"
	return npc


func _maintain_fort_baxter_garrison(p_pos: Vector3) -> void:
	if not GameState.use_real_vc_world:
		return
	var gate_center := Vector3(-1640.0, 4.5, 315.0)
	if p_pos.distance_to(gate_center) > 215.0:
		for g: NpcActor in _fort_baxter_guards:
			if g != null and is_instance_valid(g):
				g.queue_free()
		_fort_baxter_guards.clear()
		return
	var alive_g: Array[NpcActor] = []
	for g: NpcActor in _fort_baxter_guards:
		if g != null and is_instance_valid(g) and not g.is_dead:
			alive_g.append(g)
	_fort_baxter_guards = alive_g
	if _fort_baxter_guards.size() >= 3:
		return
	var posts: Array[Vector3] = [
		Vector3(-1655.0, 5.2, 295.0),
		Vector3(-1635.0, 5.2, 322.0),
		Vector3(-1682.0, 5.2, 312.0),
	]
	for gp: Vector3 in posts:
		if _fort_baxter_guards.size() >= 3:
			break
		var gy: float = _sample_node_ground(gp, 3.0, 4.5, false)
		if gy < -50.0:
			continue
		var soldier: NpcActor = spawn_npc("army", Vector3(gp.x, gy + 0.14, gp.z))
		if soldier != null:
			_fort_baxter_guards.append(soldier)


func _maybe_spawn_cop_chasing_criminal(p_pos: Vector3) -> void:
	_good_citizen_cd = randf_range(42.0, 68.0)
	var vc_world: ViceCityWorld = _get_vc_world()
	var spawn_base := Vector3.ZERO
	if GameState.use_real_vc_world and vc_world != null:
		var samp: Dictionary = vc_world.sample_ped_spawn_near(p_pos, 32.0, 68.0)
		if samp.is_empty():
			return
		spawn_base = samp["pos"] as Vector3
		var gy: float = _sample_node_ground(spawn_base, 2.2, 3.0, true)
		if gy < -50.0:
			return
		spawn_base.y = gy + 0.14
	else:
		var rx: float = _nearest_road_x(p_pos.x) + 12.0
		var rz: float = clampf(p_pos.z + 38.0, -400.0, 400.0)
		var gy_f: float = _sample_dry_ground(rx, rz)
		if gy_f < -50.0:
			return
		spawn_base = Vector3(rx, gy_f + 0.14, rz)
	var crim: NpcActor = spawn_npc("civ", spawn_base)
	var cop: NpcActor = spawn_npc("police", spawn_base + Vector3(0.0, 0.0, 4.8))
	if crim != null and cop != null:
		crim.is_street_criminal = true
		crim.ai_state = "flee"
		crim._flee_origin = cop.global_position
		crim._state_timer = 18.0
		cop._chased_criminal = crim
		cop.ai_state = "cop_chase_crim"
		if cop.visuals != null and is_instance_valid(cop.visuals):
			cop.visuals.set_visible_weapon("nightstick")


func _maintain_emergency_dispatches(p_pos: Vector3) -> void:
	if GameState.cutscene_active or GameState.active_mission_id != "":
		return
	if _emergency_fire_cd <= 0.0:
		for vn: Node in get_tree().get_nodes_in_group("vehicles"):
			var fv: VehicleActor = vn as VehicleActor
			if fv == null or not is_instance_valid(fv) or not fv.is_on_fire or fv.is_destroyed:
				continue
			if fv.global_position.distance_to(p_pos) <= 85.0:
				_emergency_fire_cd = 38.0
				_dispatch_emergency_vehicle("fire_truck", "FIRE_DISPATCH", fv.global_position, fv)
				break
	if _emergency_amb_cd <= 0.0:
		for nn: Node in get_tree().get_nodes_in_group("npcs"):
			var dn: NpcActor = nn as NpcActor
			if dn == null or not is_instance_valid(dn) or not dn.is_dead or dn._cpr_claimed:
				continue
			if dn.global_position.distance_to(p_pos) <= 68.0:
				_emergency_amb_cd = 34.0
				_dispatch_emergency_vehicle("ambulance", "AMBULANCE_DISPATCH", dn.global_position, null)
				break


func _dispatch_emergency_vehicle(veh_id: String, dispatch_mode: String, target_pos: Vector3, target_veh: VehicleActor) -> void:
	var vc_w: ViceCityWorld = _get_vc_world()
	if GameState.use_real_vc_world and vc_w != null:
		var samp: Dictionary = vc_w.sample_road_spawn_near(target_pos, 58.0, 125.0)
		if samp.is_empty():
			return
		var sp_p: Vector3 = samp["pos"] as Vector3
		var gy: float = _sample_node_ground(sp_p, 2.5, 3.6, false)
		if gy < -50.0 or not _is_vehicle_space_free(sp_p, 12.0):
			return
		sp_p.y = gy + 0.08
		var yaw_e: float = atan2(-(target_pos.x - sp_p.x), -(target_pos.z - sp_p.z))
		var ev: VehicleActor = spawn_vehicle(veh_id, sp_p, yaw_e, dispatch_mode)
		ev.has_ai_driver = true
		ev.dispatch_target_pos = target_pos
		ev.dispatch_target_veh = target_veh


func spawn_medic_from_ambulance(amb: VehicleActor, casualty_pos: Vector3) -> void:
	if amb == null or not is_instance_valid(amb):
		return
	var out_p: Vector3 = amb.global_position + amb.global_transform.basis.x * (amb.get_half_width() + 0.9)
	var medic: NpcActor = spawn_npc("medic", out_p)
	if medic != null:
		medic._scan_medic_cpr_target()
		if medic._cpr_target == null:
			medic._wander_yaw = atan2(-(casualty_pos.x - out_p.x), -(casualty_pos.z - out_p.z))


func _maintain_beach_ecosystem(p_pos: Vector3) -> void:
	var on_east_beach: bool = (
		(GameState.use_real_vc_world and p_pos.x >= 420.0 and p_pos.z >= -450.0 and p_pos.z <= 1350.0)
		or (not GameState.use_real_vc_world and p_pos.x >= 295.0)
	)
	if not on_east_beach:
		if _active_beach_ball != null and is_instance_valid(_active_beach_ball) and _active_beach_ball.global_position.distance_to(p_pos) > 130.0:
			_active_beach_ball.queue_free()
			_active_beach_ball = null
		return
	if _active_beach_ball == null or not is_instance_valid(_active_beach_ball):
		var bx: float = (p_pos.x + 18.0) if not GameState.use_real_vc_world else clampf(p_pos.x + 22.0, 480.0, 620.0)
		var bz: float = p_pos.z + randf_range(-16.0, 16.0)
		var by: float = _sample_node_ground(Vector3(bx, p_pos.y + 3.0, bz), 4.0, 6.0, false) if GameState.use_real_vc_world else _sample_dry_ground(bx, bz)
		if by > -20.0 and not GameState.is_water_xz(bx, bz):
			var ball := BeachBallProp.new()
			add_child(ball)
			ball.global_position = Vector3(bx, by + 0.45, bz)
			_active_beach_ball = ball
			var towel_cols: Array[Color] = [Color(0.98, 0.34, 0.56), Color(0.14, 0.84, 0.92), Color(1.0, 0.78, 0.18)]
			for si: int in range(2):
				var sx: float = bx + (-3.2 if si == 0 else 3.4)
				var sz: float = bz + randf_range(-3.0, 3.0)
				var sy: float = _sample_node_ground(Vector3(sx, by + 2.0, sz), 3.0, 4.0, false) if GameState.use_real_vc_world else _sample_dry_ground(sx, sz)
				if sy > -20.0 and GameState.rain_intensity < 0.25:
					var sb: NpcActor = spawn_npc("civ", Vector3(sx, sy + 0.06, sz))
					if sb != null:
						sb.start_sunbathing(towel_cols[si % towel_cols.size()])
						_sunbathers.append(sb)


class BeachBallProp extends Node3D:
	var vel: Vector3 = Vector3.ZERO
	var radius: float = 0.42
	var keepie_streak: int = 0
	var _hit_cd: float = 0.0
	var _mesh_node: MeshInstance3D = null

	func _ready() -> void:
		add_to_group("beach_balls")
		_mesh_node = MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = radius
		sm.height = radius * 2.0
		_mesh_node.mesh = sm
		var mat := StandardMaterial3D.new()
		if ResourceLoader.exists("res://assets/vc/world/tex/T_beachball_BC.jpg"):
			mat.albedo_texture = load("res://assets/vc/world/tex/T_beachball_BC.jpg") as Texture2D
		else:
			mat.albedo_color = Color(0.98, 0.28, 0.32)
		mat.roughness = 0.35
		_mesh_node.material_override = mat
		add_child(_mesh_node)

	func _physics_process(delta: float) -> void:
		if _hit_cd > 0.0:
			_hit_cd = maxf(0.0, _hit_cd - delta)
		vel.y -= 13.5 * delta
		vel.x = move_toward(vel.x, 0.0, 0.85 * delta)
		vel.z = move_toward(vel.z, 0.0, 0.85 * delta)
		global_position += vel * delta
		if _mesh_node != null:
			_mesh_node.rotate_x(vel.z * delta * 1.8)
			_mesh_node.rotate_z(-vel.x * delta * 1.8)
		var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
		var gq := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 1.2, 0.0), global_position + Vector3(0.0, -3.0, 0.0), 1)
		var gh: Dictionary = space.intersect_ray(gq)
		var floor_y: float = float(gh["position"].y) if not gh.is_empty() else 0.0
		if global_position.y - radius <= floor_y:
			global_position.y = floor_y + radius
			if vel.y < -1.2:
				vel.y = -vel.y * 0.62
			else:
				vel.y = 0.0
			if keepie_streak > 0:
				keepie_streak = 0
		var pl: CharacterBody3D = GameState.player
		if pl != null and is_instance_valid(pl) and _hit_cd <= 0.0:
			var head_p: Vector3 = pl.global_position + Vector3(0.0, 1.62, 0.0)
			var body_p: Vector3 = pl.global_position + Vector3(0.0, 0.98, 0.0)
			if global_position.distance_to(head_p) <= radius + 0.52:
				_hit_cd = 0.24
				var away_h: Vector3 = global_position - head_p
				away_h.y = 0.0
				vel = away_h.normalized() * 2.2 + Vector3(0.0, 8.2, 0.0)
				keepie_streak += 1
				GameState.keepie_uppy_best = maxi(GameState.keepie_uppy_best, keepie_streak)
				AudioManager.play_sfx_3d("pickup", global_position, -6.5, clampf(0.95 + float(keepie_streak) * 0.03, 0.95, 1.55), 26.0, 4.0)
				GameState.show_help_message("海滩排球顶球：%d 连击（最高纪录：%d）" % [keepie_streak, GameState.keepie_uppy_best], 2.4)
			elif global_position.distance_to(body_p) <= radius + 0.50:
				_hit_cd = 0.22
				var kick_d: Vector3 = global_position - body_p
				kick_d.y = 0.0
				vel = kick_d.normalized() * 5.6 + Vector3(0.0, 4.2, 0.0)
				AudioManager.play_sfx_3d("fist_hit", global_position, -8.0, 1.35, 22.0, 4.0)


func _get_world_pickup_spots() -> Array[Dictionary]:
	var spots: Array[Dictionary] = []
	if GameState.use_real_vc_world:
		for wp: Dictionary in PickupCatalog.WORLD_PICKUPS:
			spots.append(wp.duplicate(true))
		for pr: Dictionary in PickupCatalog.PACKAGE_REWARD_PICKUPS:
			spots.append(pr.duplicate(true))
		for op: Dictionary in PickupCatalog.OUTFIT_PICKUPS:
			spots.append(op.duplicate(true))
		for prop: Dictionary in PickupCatalog.PROPERTIES:
			spots.append({
				"kind": "save_icon",
				"mode": PickupCatalog.MODE_ON_STREET,
				"pos": prop["save_pos"],
				"int": String(prop.get("save_int", "")),
				"save_prop_id": String(prop["id"]),
				"save_title": String(prop["name"]),
			})
	else:
		spots = [
			{"kind": "bribe", "mode": "on_street_slow", "pos": Vector3(248.0, 1.05, 165.0)},
			{"kind": "bribe", "mode": "on_street_slow", "pos": Vector3(212.0, 1.05, -28.0)},
			{"kind": "bribe", "mode": "on_street_slow", "pos": Vector3(178.0, 1.05, -225.0)},
			{"kind": "bribe", "mode": "on_street_slow", "pos": Vector3(38.0, 1.05, 68.0)},
			{"kind": "bribe", "mode": "on_street_slow", "pos": Vector3(10.0, 1.05, -285.0)},
			{"kind": "bribe", "mode": "on_street_slow", "pos": Vector3(-245.0, 1.05, -210.0)},
			{"kind": "bribe", "mode": "on_street_slow", "pos": Vector3(-318.0, 1.05, 198.0)},
			{"kind": "bribe", "mode": "on_street_slow", "pos": Vector3(-248.0, 1.05, 760.0)},
			{"kind": "health", "mode": "on_street_slow", "pos": Vector3(260.0, 1.05, 224.0)},
			{"kind": "health", "mode": "on_street_slow", "pos": Vector3(268.0, 1.05, -242.0)},
			{"kind": "health", "mode": "on_street_slow", "pos": Vector3(-265.0, 1.05, -242.0)},
			{"kind": "health", "mode": "on_street_slow", "pos": Vector3(10.0, 1.05, -22.0)},
			{"kind": "armor", "mode": "on_street_slow", "pos": Vector3(254.0, 1.05, -52.0)},
			{"kind": "armor", "mode": "on_street_slow", "pos": Vector3(245.0, 1.05, 128.0)},
			{"kind": "armor", "mode": "on_street_slow", "pos": Vector3(-310.0, 1.05, 148.0)},
			{"kind": "armor", "mode": "on_street_slow", "pos": Vector3(-458.0, 1.05, 616.0)},
			{"kind": "adrenaline", "mode": "on_street_slow", "pos": Vector3(242.0, 1.05, 212.0)},
			{"kind": "adrenaline", "mode": "on_street_slow", "pos": Vector3(196.0, 1.05, -168.0)},
			{"kind": "adrenaline", "mode": "on_street_slow", "pos": Vector3(-295.0, 1.05, -52.0)},
			{"kind": "weapon", "mode": "on_street_slow", "weapon_id": "chainsaw", "ammo": 1, "pos": Vector3(242.0, 1.05, 185.0)},
			{"kind": "weapon", "mode": "on_street_slow", "weapon_id": "python", "ammo": 12, "pos": Vector3(26.0, 1.05, -45.0)},
			{"kind": "weapon", "mode": "on_street_slow", "weapon_id": "flamethrower", "ammo": 150, "pos": Vector3(-295.0, 1.05, 240.0)},
			{"kind": "weapon", "mode": "on_street_slow", "weapon_id": "laserscope", "ammo": 14, "pos": Vector3(-242.0, 1.05, -268.0)},
			{"kind": "weapon", "mode": "on_street_slow", "weapon_id": "minigun", "ammo": 500, "pos": Vector3(-448.0, 1.05, 628.0)},
			{"kind": "weapon", "mode": "on_street_slow", "weapon_id": "m60", "ammo": 100, "pos": Vector3(-335.0, 1.05, 322.0)},
		]
	return spots


func _spawn_vice_city_world_pickups() -> void:
	for sp: Dictionary in _get_world_pickup_spots():
		_spawn_single_world_pickup(sp)


func _spawn_single_world_pickup(sp: Dictionary) -> void:
	var kind: String = String(sp["kind"])
	var spawn_pos: Vector3 = sp["pos"]
	if not GameState.use_real_vc_world or spawn_pos.y <= -90.0:
		var gy_s: float = _sample_node_ground(spawn_pos, 3.0, 6.0, false)
		if gy_s > -900.0:
			spawn_pos.y = gy_s + 0.86
	var mode: String = String(sp.get("mode", PickupCatalog.MODE_ON_STREET_SLOW))
	var wid: String = String(sp.get("weapon_id", ""))
	var ammo_cnt: int = int(sp.get("ammo", PickupCatalog.STREET_DEFAULT_AMMO.get(wid, 1)))
	var entry: Dictionary = {
		"node": null,
		"kind": kind,
		"mode": mode,
		"weapon_id": wid,
		"ammo": ammo_cnt,
		"price": int(sp.get("price", 0)),
		"hint": String(sp.get("hint", "")),
		"outfit_idx": int(sp.get("outfit_idx", 0)),
		"label": String(sp.get("label", "")),
		"min_packages": int(sp.get("min_packages", 0)),
		"safehouse": String(sp.get("safehouse", "")),
		"save_prop_id": String(sp.get("save_prop_id", "")),
		"save_title": String(sp.get("save_title", "")),
		"int": String(sp.get("int", "")),
		"unlock_prop": String(sp.get("unlock_prop", "")),
		"unlock_asset": String(sp.get("unlock_asset", "")),
		"unlock_mission": String(sp.get("unlock_mission", "")),
		"unlock_100pct": bool(sp.get("unlock_100pct", false)),
		"pos": spawn_pos,
		"respawn": 0.0,
		"deny_cd": 0.0,
		"waiting_respawn": false,
		"consumed_once": false,
		"phase": randf() * TAU,
	}
	_world_pickups.append(entry)


func _ensure_world_pickup_visual(wp: Dictionary) -> Node3D:
	var existing: Node3D = wp.get("node", null) as Node3D
	if existing != null and is_instance_valid(existing):
		return existing
	var kind: String = String(wp["kind"])
	var spawn_pos: Vector3 = wp["pos"]
	var holder := Node3D.new()
	holder.position = spawn_pos
	add_child(holder)

	if kind == "weapon":
		var wid_spot: String = String(wp.get("weapon_id", "pistol"))
		holder.add_child(_build_weapon_pickup_visual(wid_spot))
		AssetLibrary.apply_visibility_range(holder, 115.0)
		wp["node"] = holder
		return holder

	var glb_name: String = "bribe.glb"
	var glow_c := Color(1.0, 0.88, 0.42)
	var sc_m: float = 1.25
	if kind == "health":
		glb_name = "health.glb"
		glow_c = Color(1.0, 0.58, 0.98)
	elif kind == "armor":
		glb_name = "bodyarmour.glb"
		glow_c = Color(0.24, 1.0, 0.98)
		sc_m = 1.35
	elif kind == "adrenaline":
		glb_name = "adrenaline.glb"
		glow_c = Color(1.0, 0.58, 0.98)
	elif kind == "save_icon":
		glb_name = "pickupsave.glb"
		glow_c = Color(1.0, 0.58, 0.98)
	elif kind == "info":
		glb_name = "info.glb"
		glow_c = Color(0.46, 0.94, 1.0)
	elif kind == "outfit":
		glb_name = "clothesp.glb"
		glow_c = Color(1.0, 0.72, 0.34)

	holder.add_child(build_pickup_prop_visual(glb_name, glow_c, sc_m, -0.82, 0.52))
	AssetLibrary.apply_visibility_range(holder, 115.0)
	wp["node"] = holder
	return holder


func _is_world_pickup_unlocked(wp: Dictionary) -> bool:
	if bool(wp.get("consumed_once", false)):
		return false
	if String(wp.get("int", "")) != GameState.active_interior_id:
		return false
	var min_pkg: int = int(wp.get("min_packages", 0))
	if min_pkg > 0:
		if GameState.hidden_packages_collected.size() < min_pkg:
			return false
		var sh_id: String = String(wp.get("safehouse", ""))
		if sh_id != "" and not GameState.is_property_owned(sh_id):
			return false
	var save_pid: String = String(wp.get("save_prop_id", ""))
	if save_pid != "":
		if GameState.active_mission_id != "" or not GameState.is_property_owned(save_pid):
			return false
	var u_prop: String = String(wp.get("unlock_prop", ""))
	if u_prop != "" and not GameState.is_property_owned(u_prop):
		return false
	var u_asset: String = String(wp.get("unlock_asset", ""))
	if u_asset != "" and not GameState.completed_assets.has(u_asset):
		return false
	var u_mis: String = String(wp.get("unlock_mission", ""))
	if u_mis != "" and not GameState.completed_missions.has(u_mis):
		return false
	if bool(wp.get("unlock_100pct", false)):
		if float(GameState.get_completion_stats().get("percent", 0.0)) < 99.9:
			return false
	return true


func _consume_world_pickup_entry(wp: Dictionary) -> void:
	var holder: Node3D = wp.get("node", null) as Node3D
	if holder != null and is_instance_valid(holder):
		holder.visible = false
	var mode: String = String(wp.get("mode", PickupCatalog.MODE_ON_STREET_SLOW))
	var kind: String = String(wp.get("kind", ""))
	if mode == PickupCatalog.MODE_ONCE:
		wp["consumed_once"] = true
		wp["waiting_respawn"] = false
		wp["respawn"] = 0.0
		return
	var delay_sec: float = PickupCatalog.get_respawn_seconds(mode, kind)
	if delay_sec < 0.0:
		wp["consumed_once"] = true
		wp["waiting_respawn"] = false
		wp["respawn"] = 0.0
	else:
		wp["waiting_respawn"] = true
		wp["respawn"] = delay_sec


func force_materialize_world_pickups_near(center: Vector3, radius: float = 140.0) -> void:
	var r2: float = radius * radius
	for wp: Dictionary in _world_pickups:
		if not _is_world_pickup_unlocked(wp):
			continue
		var bp: Vector3 = wp["pos"]
		var dx: float = bp.x - center.x
		var dz: float = bp.z - center.z
		if dx * dx + dz * dz <= r2:
			var h: Node3D = _ensure_world_pickup_visual(wp)
			h.visible = not bool(wp.get("waiting_respawn", false))


func _update_world_pickups(delta: float) -> void:
	if _world_pickups.is_empty() or GameState.player == null or not is_instance_valid(GameState.player):
		return
	var pl: PlayerController = GameState.player as PlayerController
	var in_veh: bool = (pl.current_vehicle != null and is_instance_valid(pl.current_vehicle))
	var actor_pos: Vector3 = pl.current_vehicle.global_position if in_veh else pl.global_position
	var can_collect_foot: bool = (not in_veh and not pl.is_wasted and not pl.is_busted and not GameState.cutscene_active)
	var foot_center: Vector3 = pl.global_position + Vector3(0.0, 0.85, 0.0)
	var now_ms_bob: float = float(Time.get_ticks_msec()) * 0.0036
	var best_swap_d2: float = 999.0
	if pl.has_pending_weapon_swap():
		var cur_n: Node3D = pl.pending_weapon_swap.get("node", null) as Node3D
		if cur_n != null and is_instance_valid(cur_n):
			var sdx: float = foot_center.x - cur_n.global_position.x
			var sdz: float = foot_center.z - cur_n.global_position.z
			best_swap_d2 = sdx * sdx + sdz * sdz

	for wp: Dictionary in _world_pickups:
		if float(wp.get("deny_cd", 0.0)) > 0.0:
			wp["deny_cd"] = maxf(0.0, float(wp["deny_cd"]) - delta)
		var unlocked: bool = _is_world_pickup_unlocked(wp)
		var holder: Node3D = wp.get("node", null) as Node3D
		if not unlocked:
			if holder != null and is_instance_valid(holder):
				holder.visible = false
			continue

		var base_p: Vector3 = wp["pos"]
		var dx_h: float = actor_pos.x - base_p.x
		var dz_h: float = actor_pos.z - base_p.z
		var d2_horiz: float = dx_h * dx_h + dz_h * dz_h

		if bool(wp.get("waiting_respawn", false)):
			var resp: float = maxf(0.0, float(wp.get("respawn", 0.0)) - delta)
			wp["respawn"] = resp
			if resp <= 0.0:
				var gate_sq: float = PickupCatalog.get_respawn_distance_gate_sq(String(wp.get("mode", "")))
				if d2_horiz > gate_sq:
					wp["waiting_respawn"] = false
					if holder != null and is_instance_valid(holder):
						holder.visible = true
			continue

		if d2_horiz > 18225.0:
			continue

		if holder == null or not is_instance_valid(holder):
			holder = _ensure_world_pickup_visual(wp)
		if not holder.visible:
			holder.visible = true

		if d2_horiz <= 9025.0:
			holder.rotation.y += delta * PI
			var bob_ph: float = float(wp.get("phase", 0.0)) + now_ms_bob
			holder.position.y = base_p.y + sin(bob_ph) * 0.075

		var kind: String = String(wp["kind"])
		if in_veh:
			if kind == "bribe" and GameState.wanted_level > 0 and not pl.is_wasted and not pl.is_busted and not GameState.cutscene_active:
				if d2_horiz < PickupCatalog.COLLECT_VEHICLE_BRIBE_D2 and absf(actor_pos.y - base_p.y) < PickupCatalog.COLLECT_VEHICLE_BRIBE_DY:
					_apply_bribe_pickup_effect()
					_consume_world_pickup_entry(wp)
			continue

		if not can_collect_foot:
			continue
		if absf(foot_center.y - base_p.y) >= PickupCatalog.COLLECT_FOOT_DY:
			continue
		var fdx: float = foot_center.x - base_p.x
		var fdz: float = foot_center.z - base_p.z
		var fd2: float = fdx * fdx + fdz * fdz
		if fd2 >= PickupCatalog.COLLECT_FOOT_D2:
			continue

		var consumed: bool = false
		if kind == "bribe":
			if GameState.wanted_level > 0:
				_apply_bribe_pickup_effect()
				consumed = true
		elif kind == "health":
			if pl.hp < pl.max_hp - 0.2:
				pl.hp = pl.max_hp
				AudioManager.play_sfx("pickup", -4.0, 1.12)
				consumed = true
		elif kind == "armor":
			if pl.armor < pl.max_armor - 0.2:
				pl.armor = pl.max_armor
				AudioManager.play_sfx("reload", -4.2, 1.15)
				consumed = true
		elif kind == "adrenaline":
			GameState.trigger_adrenaline(PickupCatalog.ADRENALINE_DURATION_SEC)
			AudioManager.play_sfx("pickup", -3.5, 1.32)
			consumed = true
		elif kind == "info":
			var msg_i: String = String(wp.get("hint", ""))
			if msg_i != "":
				GameState.show_help_message(msg_i, 5.2)
			AudioManager.play_sfx("ui_select", -4.2, 1.18)
			consumed = true
		elif kind == "outfit":
			var o_idx: int = int(wp.get("outfit_idx", 0))
			GameState.screen_fade_requested.emit(0.26, Color.BLACK)
			pl.set_outfit_by_index(o_idx)
			if GameState.wanted_level > 0 and GameState.wanted_level <= 2:
				GameState.clear_wanted(false)
			AudioManager.play_sfx("pickup", -3.4, 1.08)
			var o_name: String = String(CharacterVisuals.TOMMY_OUTFITS[posmod(o_idx, CharacterVisuals.TOMMY_OUTFITS.size())].get("name", "新服装")).split(" (")[0]
			GameState.show_help_message("已换上 %s。" % o_name, 3.0)
			consumed = true
		elif kind == "save_icon":
			if GameState.active_mission_id == "" and not GameState.pause_menu_open:
				AudioManager.play_sfx("ui_select", -4.2, 1.0)
				var stitle_sv: String = String(wp.get("save_title", "安全屋")).split(" (")[0]
				var fe: Node = get_node_or_null("/root/FrontendMenu")
				if fe != null and fe.has_method("open_pause_menu") and not GameState.is_direct_gameplay_cli():
					fe.call("open_pause_menu", "save", stitle_sv)
				else:
					pl.hp = pl.max_hp
					GameState.time_of_day = GameState.time_of_day + 6.0
					GameState.clear_wanted(false)
					GameState.save_game_to_slot(1, stitle_sv)
					GameState.show_help_message("%s 休息并保存进度完成（时间推进 6 小时）。" % stitle_sv, 4.2)
				consumed = true
		elif kind == "weapon":
			var wid_p: String = String(wp.get("weapon_id", "pistol"))
			var w_ammo: int = maxi(1, int(wp.get("ammo", PickupCatalog.STREET_DEFAULT_AMMO.get(wid_p, 1))))
			var w_price: int = int(wp.get("price", 0))
			if w_price > 0:
				var w_cfg: Dictionary = WeaponCatalog.get_by_id(wid_p)
				var w_name: String = String(w_cfg.get("short", wid_p))
				if GameState.spend_cash(w_price):
					pl.try_collect_dropped_weapon(wid_p, w_ammo, true)
					AudioManager.play_sfx("cash", -3.8, 1.05)
					AudioManager.play_sfx("weapon_pickup", -3.5, 1.0)
					GameState.show_help_message("已在菲尔军火库购入 %s（+%d 发，-$%d）。" % [w_name, w_ammo, w_price], 3.2)
					consumed = true
				else:
					var d_cd: float = float(wp.get("deny_cd", 0.0))
					if d_cd <= 0.0:
						wp["deny_cd"] = 2.0
						AudioManager.play_sfx("buzzer_deny", -4.5, 1.0)
						GameState.show_help_message("菲尔军火库：%s 售价 $%d（现金不足）。" % [w_name, w_price], 2.8)
			else:
				var res_w: Dictionary = pl.try_collect_dropped_weapon(wid_p, w_ammo, false)
				if bool(res_w.get("collected", false)) or int(res_w.get("extracted_ammo", 0)) > 0:
					AudioManager.play_sfx("weapon_pickup", -3.5, 1.0)
					consumed = true
				elif fd2 < best_swap_d2:
					best_swap_d2 = fd2
					pl.pending_weapon_swap = {"node": holder, "weapon_id": wid_p, "price": 0, "ammo": w_ammo}

		if consumed:
			_consume_world_pickup_entry(wp)


func _apply_bribe_pickup_effect() -> void:
	var new_w: int = maxi(0, GameState.wanted_level - 1)
	if new_w == 0:
		GameState.clear_wanted(false)
	else:
		GameState.wanted_level = new_w
		GameState.wanted_heat = maxf(0.0, GameState.wanted_heat - 95.0)
		GameState.wanted_changed.emit(GameState.wanted_level, GameState.wanted_heat)
	AudioManager.play_sfx("pickup", -3.4, 1.22)


static func _get_pickup_corona_tex() -> Texture2D:
	if _s_pickup_corona_tex != null:
		return _s_pickup_corona_tex
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for py: int in range(64):
		var dy: float = (float(py) - 31.5) / 31.5
		for px: int in range(64):
			var dx: float = (float(px) - 31.5) / 31.5
			var r: float = sqrt(dx * dx + dy * dy)
			var core: float = clampf(exp(-r * r * 3.8), 0.0, 1.0)
			var edge: float = clampf(1.0 - r, 0.0, 1.0)
			var a: float = core * edge * 0.92
			img.set_pixel(px, py, Color(1.0, 1.0, 1.0, a))
	_s_pickup_corona_tex = ImageTexture.create_from_image(img)
	return _s_pickup_corona_tex


static func _get_pickup_rim_material(glow_col: Color, rim_strength: float = 0.76) -> ShaderMaterial:
	var key: String = "%d_%d_%d_%d" % [
		int(round(glow_col.r * 255.0)),
		int(round(glow_col.g * 255.0)),
		int(round(glow_col.b * 255.0)),
		int(round(rim_strength * 100.0)),
	]
	if _s_pickup_rim_only_mats.has(key):
		return _s_pickup_rim_only_mats[key] as ShaderMaterial
	if _s_pickup_rim_shader == null:
		_s_pickup_rim_shader = Shader.new()
		_s_pickup_rim_shader.code = """shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never;
uniform vec4 glow_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float rim_power = 2.35;
uniform float outer_strength = 0.78;
uniform float inner_strength = 0.09;
void fragment() {
	float ndv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float rim = pow(1.0 - ndv, rim_power);
	float g = clamp(inner_strength + rim * outer_strength, 0.0, 1.0);
	ALBEDO = glow_color.rgb * g;
	ALPHA = g * glow_color.a;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = _s_pickup_rim_shader
	sm.set_shader_parameter("glow_color", Color(glow_col.r, glow_col.g, glow_col.b, 1.0))
	sm.set_shader_parameter("outer_strength", rim_strength)
	sm.set_shader_parameter("inner_strength", rim_strength * 0.12)
	_s_pickup_rim_only_mats[key] = sm
	return sm


static func _apply_pickup_rim_outline(node_n: Node3D, glow_col: Color, rim_strength: float = 0.76) -> void:
	if node_n == null or rim_strength <= 0.01:
		return
	var rim_pass: ShaderMaterial = _get_pickup_rim_material(glow_col, rim_strength)
	var rim_key: String = "%d_%d_%d_%d" % [
		int(round(glow_col.r * 255.0)),
		int(round(glow_col.g * 255.0)),
		int(round(glow_col.b * 255.0)),
		int(round(rim_strength * 100.0)),
	]
	_apply_pickup_rim_recursive(node_n, rim_pass, rim_key)


static func _get_pickup_bubble_material(base_m: Material) -> Material:
	var key: int = base_m.get_instance_id()
	if _s_pickup_bubble_mats.has(key):
		return _s_pickup_bubble_mats[key] as Material
	if _s_pickup_bubble_shader == null:
		_s_pickup_bubble_shader = Shader.new()
		_s_pickup_bubble_shader.code = """shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never;
uniform sampler2D bubble_tex : source_color, filter_linear_mipmap;
void fragment() {
	vec3 col = texture(bubble_tex, UV).rgb;
	float ndv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float rim = pow(1.0 - ndv, 1.55);
	float strength = mix(0.16, 0.78, rim);
	ALBEDO = col * strength;
	ALPHA = strength;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = _s_pickup_bubble_shader
	sm.render_priority = 1
	if base_m is BaseMaterial3D:
		var bm3: BaseMaterial3D = base_m as BaseMaterial3D
		if bm3.albedo_texture != null:
			sm.set_shader_parameter("bubble_tex", bm3.albedo_texture)
	_s_pickup_bubble_mats[key] = sm
	return sm


static func _apply_pickup_rim_recursive(cur_n: Node, rim_pass: ShaderMaterial, rim_key: String) -> void:
	if cur_n is MeshInstance3D:
		var mi: MeshInstance3D = cur_n as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mi.mesh != null:
			var scnt: int = mi.mesh.get_surface_count()
			for s: int in range(scnt):
				var base_m: Material = mi.get_surface_override_material(s)
				if base_m == null:
					base_m = mi.mesh.surface_get_material(s)
				if base_m != null:
					var mat_name: String = base_m.resource_name.to_lower()
					if mat_name.contains("bluepink"):
						mi.set_surface_override_material(s, _get_pickup_bubble_material(base_m))
						continue
					var mkey: String = "%d_%s" % [base_m.get_instance_id(), rim_key]
					var wrapped: Material = _s_pickup_rimmed_mats.get(mkey) as Material
					if wrapped == null:
						wrapped = base_m.duplicate() as Material
						wrapped.next_pass = rim_pass
						_s_pickup_rimmed_mats[mkey] = wrapped
					mi.set_surface_override_material(s, wrapped)
	for ch: Node in cur_n.get_children():
		_apply_pickup_rim_recursive(ch, rim_pass, rim_key)


static func _collect_pickup_mesh_bounds(root_n: Node3D, cur_xf: Transform3D, out_state: Dictionary) -> void:
	for ch: Node in root_n.get_children():
		if ch is Node3D:
			var c3: Node3D = ch as Node3D
			var xf: Transform3D = cur_xf * c3.transform
			if c3 is MeshInstance3D:
				var mi: MeshInstance3D = c3 as MeshInstance3D
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				if mi.mesh != null:
					var box: AABB = xf * mi.mesh.get_aabb()
					if not bool(out_state.get("has", false)):
						out_state["aabb"] = box
						out_state["has"] = true
					else:
						out_state["aabb"] = (out_state["aabb"] as AABB).merge(box)
			_collect_pickup_mesh_bounds(c3, xf, out_state)


static func _add_pickup_ground_pool(root: Node3D, glow_col: Color, offset_y: float, pool_size: float = 1.18, alpha_v: float = 0.42) -> void:
	var ground_glow := MeshInstance3D.new()
	var d_quad := QuadMesh.new()
	d_quad.size = Vector2(pool_size, pool_size)
	ground_glow.mesh = d_quad
	ground_glow.rotation_degrees.x = -90.0
	ground_glow.position = Vector3(0.0, offset_y, 0.0)
	ground_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var d_mat := StandardMaterial3D.new()
	d_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	d_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	d_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	d_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	d_mat.albedo_texture = _get_pickup_corona_tex()
	d_mat.albedo_color = Color(glow_col.r, glow_col.g, glow_col.b, alpha_v)
	ground_glow.material_override = d_mat
	root.add_child(ground_glow)


static func build_pickup_prop_visual(pickup_glb: String, glow_col: Color, scale_mult: float = 1.25, ground_offset_y: float = -0.80, rim_strength: float = 0.55) -> Node3D:
	var root := Node3D.new()
	var res_p: String = pickup_glb if pickup_glb.begins_with("res://") else ("res://assets/vc/pickups/" + pickup_glb)
	var inst: Node3D = VCAssetLoader.load_gltf_node(res_p, true)
	if inst == null and not pickup_glb.begins_with("res://"):
		inst = VCAssetLoader.load_gltf_node("res://assets/vc/weapons/" + pickup_glb, true)
	if inst != null:
		var b_state: Dictionary = {"has": false}
		_collect_pickup_mesh_bounds(inst, Transform3D.IDENTITY, b_state)
		inst.scale = Vector3.ONE * scale_mult
		if bool(b_state.get("has", false)):
			var box: AABB = b_state["aabb"] as AABB
			inst.position = -box.get_center() * scale_mult
		_apply_pickup_rim_outline(inst, glow_col, rim_strength)
		root.add_child(inst)
	else:
		var fb := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.28
		sm.height = 0.56
		fb.mesh = sm
		fb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var fm := StandardMaterial3D.new()
		fm.albedo_color = glow_col
		fm.emission_enabled = true
		fm.emission = glow_col
		fb.material_override = fm
		root.add_child(fb)
	if ground_offset_y < -0.05:
		_add_pickup_ground_pool(root, glow_col, ground_offset_y, 1.24, 0.38)
	return root


func _build_money_pickup_visual() -> Node3D:
	var root := Node3D.new()
	var tilt := Node3D.new()
	tilt.rotation_degrees = Vector3(16.0, 0.0, 6.0)
	root.add_child(tilt)

	var money_glow := Color(0.702, 1.0, 0.663)
	var inst: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/pickups/money.glb", true)
	if inst != null:
		var b_state: Dictionary = {"has": false}
		_collect_pickup_mesh_bounds(inst, Transform3D.IDENTITY, b_state)
		var sc: float = 1.44
		inst.scale = Vector3.ONE * sc
		if bool(b_state.get("has", false)):
			var box: AABB = b_state["aabb"] as AABB
			inst.position = -box.get_center() * sc
		_apply_pickup_rim_outline(inst, money_glow, 0.82)
		tilt.add_child(inst)
	else:
		var fb := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.28, 0.10, 0.13)
		fb.mesh = bm
		fb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.28, 0.68, 0.34)
		fb.material_override = m
		tilt.add_child(fb)
	_add_pickup_ground_pool(root, money_glow, -0.47, 0.78, 0.34)
	AssetLibrary.apply_visibility_range(root, 88.0)
	return root


func _build_weapon_pickup_visual(weapon_id: String) -> Node3D:
	var root := Node3D.new()
	var wcfg: Dictionary = WeaponCatalog.get_by_id(weapon_id)
	var canonical_id: String = String(wcfg.get("id", weapon_id))
	var glow_col: Color = WeaponCatalog.get_pickup_glow_color(canonical_id)

	var tilt := Node3D.new()
	root.add_child(tilt)

	var file_key: String = canonical_id
	if not CharacterVisuals.VC_WEAPON_FILE_MAP.has(file_key):
		file_key = weapon_id
	var inst: Node3D = null
	if CharacterVisuals.VC_WEAPON_FILE_MAP.has(file_key):
		var glb_file: String = String(CharacterVisuals.VC_WEAPON_FILE_MAP[file_key])
		inst = VCAssetLoader.load_gltf_node("res://assets/vc/weapons/" + glb_file, true)

	var is_vertical_shaft: bool = false
	if inst != null:
		var b_state: Dictionary = {"has": false}
		_collect_pickup_mesh_bounds(inst, Transform3D.IDENTITY, b_state)
		var sc: float = 1.25
		var center_v: Vector3 = Vector3.ZERO
		if bool(b_state.get("has", false)):
			var box: AABB = b_state["aabb"] as AABB
			center_v = box.get_center()
			is_vertical_shaft = (box.size.y > box.size.x * 1.35) and (canonical_id not in ["grenade", "molotov", "teargas"])
			var max_ext: float = maxf(box.size.x, maxf(box.size.y, box.size.z))
			if canonical_id == "minigun":
				sc = 1.20
			elif canonical_id == "rpg":
				sc = 1.12
			else:
				sc = clampf(0.64 / maxf(max_ext, 0.16), 1.20, 2.15)
		inst.scale = Vector3.ONE * sc
		inst.position = -center_v * sc
		_apply_pickup_rim_outline(inst, glow_col, 0.92)
		tilt.add_child(inst)
	else:
		var fb := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.42, 0.16, 0.08)
		fb.mesh = bm
		fb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var fm := StandardMaterial3D.new()
		fm.albedo_color = Color(0.22, 0.24, 0.28)
		fb.material_override = fm
		tilt.add_child(fb)

	if is_vertical_shaft:
		tilt.rotation_degrees = Vector3(0.0, 0.0, -45.0)
	elif canonical_id == "minigun":
		tilt.rotation_degrees = Vector3(0.0, 0.0, 14.0)
	else:
		tilt.rotation_degrees = Vector3(0.0, 0.0, 8.0)

	var corona := MeshInstance3D.new()
	var c_quad := QuadMesh.new()
	c_quad.size = Vector2(0.92, 0.92)
	corona.mesh = c_quad
	corona.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var c_mat := StandardMaterial3D.new()
	c_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	c_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	c_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	c_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	c_mat.billboard_keep_scale = true
	c_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	c_mat.albedo_texture = _get_pickup_corona_tex()
	c_mat.albedo_color = Color(glow_col.r, glow_col.g, glow_col.b, 0.30)
	corona.material_override = c_mat
	root.add_child(corona)

	_add_pickup_ground_pool(root, glow_col, -0.77, 1.16, 0.44)

	AssetLibrary.apply_visibility_range(root, 95.0)
	return root


func _find_dead_ped_pickup_pos(ped_pos: Vector3, min_spacing: float, height_offset: float, angle_seed: float = -1.0) -> Vector3:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var origin_los: Vector3 = ped_pos + Vector3(0.0, 0.36, 0.0)
	var base_ang: float = angle_seed if angle_seed >= 0.0 else (randf() * TAU)
	var min_sq: float = min_spacing * min_spacing

	for attempt: int in range(14):
		var a1: float = base_ang + float(attempt) * 0.58 + randf_range(-0.18, 0.18)
		var a2: float = (a1 if attempt < 8 else randf() * TAU)
		var rad: float = 1.50 if attempt < 10 else 0.92
		var off_xz := Vector3(sin(a1) * rad, 0.0, cos(a2) * rad)
		var cand_xz: Vector3 = ped_pos + off_xz
		var dir_xz: Vector3 = off_xz.normalized() if off_xz.length_squared() > 0.001 else Vector3.FORWARD
		var los_end: Vector3 = cand_xz + Vector3(0.0, 0.36, 0.0) + dir_xz * 0.38
		var lq := PhysicsRayQueryParameters3D.create(origin_los, los_end, 1)
		if not space.intersect_ray(lq).is_empty():
			continue
		var gy: float = _sample_node_ground(cand_xz, 1.8, 3.6, false)
		if gy < -900.0:
			continue
		var cand_p := Vector3(cand_xz.x, gy + height_offset, cand_xz.z)
		var too_close: bool = false
		for ex: Dictionary in _pickups:
			var ex_n: Node3D = ex.get("node") as Node3D
			if ex_n != null and is_instance_valid(ex_n):
				var dx: float = ex_n.global_position.x - cand_p.x
				var dz: float = ex_n.global_position.z - cand_p.z
				if (dx * dx + dz * dz) < min_sq:
					too_close = true
					break
		if not too_close:
			return cand_p

	var gy_fb: float = _sample_node_ground(ped_pos, 1.8, 3.2, false)
	if gy_fb < -900.0:
		return Vector3(99999.0, -9999.0, 99999.0)
	return Vector3(ped_pos.x, gy_fb + height_offset, ped_pos.z)


func spawn_dead_ped_money(ped_pos: Vector3, total_cash: int) -> void:
	if total_cash < 10:
		return
	var num_wads: int = mini(7, int(total_cash / 20) + 1)
	var base_val: int = maxi(1, int(total_cash / num_wads))
	var start_ang: float = randf() * TAU
	for i: int in range(num_wads):
		var seed_a: float = start_ang + float(i) * (TAU / float(maxi(1, num_wads)))
		var spawn_p: Vector3 = _find_dead_ped_pickup_pos(ped_pos, 0.46, 0.50, seed_a)
		if spawn_p.y < -900.0:
			continue
		var wad_val: int = base_val + (randi() & 7)
		var node: Node3D = _build_money_pickup_visual()
		node.rotation.y = randf() * TAU
		add_child(node)
		node.global_position = spawn_p
		_pickups.append({
			"node": node,
			"kind": "money",
			"cash": wad_val,
			"weapon_id": "",
			"ammo": 0,
			"base_y": spawn_p.y,
			"phase": randf() * TAU,
			"ttl": 30.0
		})


func spawn_dead_ped_weapons(ped_pos: Vector3, weapon_ammo_map: Dictionary, preserve_full_ammo: bool = false) -> void:
	if weapon_ammo_map.is_empty():
		return
	var idx_i: int = 0
	var start_ang: float = randf() * TAU
	for raw_k: Variant in weapon_ammo_map.keys():
		var raw_wid: String = String(raw_k)
		if raw_wid == "" or raw_wid in ["fists", "unarmed", "none", "detonator"]:
			continue
		var wcfg: Dictionary = WeaponCatalog.get_by_id(raw_wid)
		var wid: String = String(wcfg.get("id", "fists"))
		if wid == "fists":
			continue
		var is_melee: bool = int(wcfg.get("clip_size", 0)) <= 0 and String(wcfg.get("category", "melee")) == "melee"
		var rem_ammo: int = int(weapon_ammo_map[raw_k])
		if not is_melee and rem_ammo <= 0:
			continue
		var drop_ammo: int = 1 if is_melee else (rem_ammo if preserve_full_ammo else mini(rem_ammo, WeaponCatalog.get_drop_ammo_cap(wid)))

		var merged: bool = false
		for ex: Dictionary in _pickups:
			if String(ex.get("kind", "")) != "weapon" or String(ex.get("weapon_id", "")) != wid:
				continue
			var ex_n: Node3D = ex.get("node") as Node3D
			if ex_n == null or not is_instance_valid(ex_n):
				continue
			if ex_n.global_position.distance_squared_to(ped_pos) <= 56.25:
				if not is_melee:
					ex["ammo"] = mini(9999, int(ex.get("ammo", 0)) + drop_ammo)
				ex["ttl"] = maxf(float(ex.get("ttl", 0.0)), 20.0)
				ex_n.visible = true
				merged = true
				break
		if merged:
			continue

		var spawn_p: Vector3 = _find_dead_ped_pickup_pos(ped_pos, 1.20, 0.80, start_ang + float(idx_i) * 1.65)
		idx_i += 1
		if spawn_p.y < -900.0:
			continue
		var node: Node3D = _build_weapon_pickup_visual(wid)
		node.rotation.y = randf() * TAU
		add_child(node)
		node.global_position = spawn_p
		_pickups.append({
			"node": node,
			"kind": "weapon",
			"cash": 0,
			"weapon_id": wid,
			"ammo": drop_ammo,
			"base_y": spawn_p.y,
			"phase": randf() * TAU,
			"ttl": 20.0
		})


func spawn_loot_drop(pos: Vector3, cash_amount: int, _include_med_or_ammo: bool = false) -> void:
	if cash_amount <= 0:
		return
	var gy: float = _sample_node_ground(pos, 1.6, 3.0, false)
	var final_p: Vector3 = Vector3(pos.x, (gy + 0.50) if gy > -900.0 else pos.y, pos.z)
	var node: Node3D = _build_money_pickup_visual()
	node.rotation.y = randf() * TAU
	add_child(node)
	node.global_position = final_p
	_pickups.append({
		"node": node,
		"kind": "money",
		"cash": cash_amount,
		"weapon_id": "",
		"ammo": 0,
		"base_y": final_p.y,
		"phase": randf() * TAU,
		"ttl": 30.0
	})


func _notify_money_pickup_hud(_world_pos: Vector3, _amount: int) -> void:
	pass


func consume_weapon_swap_pickup(target_node: Variant) -> bool:
	if target_node == null or not is_instance_valid(target_node):
		return false
	var pl_ref: PlayerController = GameState.player as PlayerController if (GameState.player != null and is_instance_valid(GameState.player)) else null
	if pl_ref == null or pl_ref.current_vehicle != null or pl_ref.is_wasted or pl_ref.is_busted:
		return false
	for i: int in range(_pickups.size() - 1, -1, -1):
		var item: Dictionary = _pickups[i]
		if item.get("node") != target_node or String(item.get("kind", "")) != "weapon":
			continue
		var n: Node3D = target_node as Node3D
		if n == null or not is_instance_valid(n):
			return false
		var p_center: Vector3 = pl_ref.global_position + Vector3(0.0, 0.85, 0.0)
		var dx: float = p_center.x - n.global_position.x
		var dz: float = p_center.z - n.global_position.z
		if absf(p_center.y - n.global_position.y) >= 2.0 or (dx * dx + dz * dz) >= 2.10:
			return false
		var wid: String = String(item.get("weapon_id", ""))
		var ammo: int = int(item.get("ammo", 0))
		var res: Dictionary = pl_ref.try_collect_dropped_weapon(wid, ammo, true)
		if bool(res.get("collected", false)):
			AudioManager.play_sfx("weapon_pickup", -3.6, 1.0)
			pl_ref.pending_weapon_swap.clear()
			n.queue_free()
			_pickups.remove_at(i)
			return true
		return false
	for wp: Dictionary in _world_pickups:
		if wp.get("node") != target_node or String(wp.get("kind", "")) != "weapon":
			continue
		if bool(wp.get("waiting_respawn", false)) or bool(wp.get("consumed_once", false)):
			return false
		var wn: Node3D = target_node as Node3D
		if wn == null or not is_instance_valid(wn):
			return false
		var p_center_w: Vector3 = pl_ref.global_position + Vector3(0.0, 0.85, 0.0)
		var wdx: float = p_center_w.x - wn.global_position.x
		var wdz: float = p_center_w.z - wn.global_position.z
		if absf(p_center_w.y - wn.global_position.y) >= 2.0 or (wdx * wdx + wdz * wdz) >= 2.10:
			return false
		var w_price: int = int(wp.get("price", 0))
		if w_price > 0 and not GameState.spend_cash(w_price):
			return false
		var wid_w: String = String(wp.get("weapon_id", "pistol"))
		var ammo_w: int = maxi(1, int(wp.get("ammo", PickupCatalog.STREET_DEFAULT_AMMO.get(wid_w, 1))))
		var res_w: Dictionary = pl_ref.try_collect_dropped_weapon(wid_w, ammo_w, true)
		if bool(res_w.get("collected", false)):
			if w_price > 0:
				AudioManager.play_sfx("cash", -3.8, 1.05)
			AudioManager.play_sfx("weapon_pickup", -3.6, 1.0)
			pl_ref.pending_weapon_swap.clear()
			_consume_world_pickup_entry(wp)
			return true
		return false
	return false


func _update_pickups(delta: float) -> void:
	var pl_ref: PlayerController = GameState.player as PlayerController if (GameState.player != null and is_instance_valid(GameState.player)) else null
	if pl_ref != null:
		pl_ref.pending_weapon_swap.clear()
	if _pickups.is_empty():
		return

	var can_collect_on_foot: bool = (
		pl_ref != null
		and pl_ref.current_vehicle == null
		and not pl_ref.is_wasted
		and not pl_ref.is_busted
	)
	var p_center: Vector3 = (pl_ref.global_position + Vector3(0.0, 0.85, 0.0)) if can_collect_on_foot else Vector3(99999.0, 99999.0, 99999.0)
	var best_swap_d2: float = 999.0
	var now_sec: float = float(Time.get_ticks_msec()) * 0.001

	for i: int in range(_pickups.size() - 1, -1, -1):
		var item: Dictionary = _pickups[i]
		var raw_n: Variant = item.get("node")
		if raw_n == null or not is_instance_valid(raw_n):
			_pickups.remove_at(i)
			continue
		var n: Node3D = raw_n as Node3D
		if n == null:
			_pickups.remove_at(i)
			continue

		var ttl: float = float(item.get("ttl", 0.0)) - delta
		item["ttl"] = ttl
		if ttl <= 0.0:
			n.queue_free()
			_pickups.remove_at(i)
			continue

		if ttl < 1.2:
			n.visible = (int(ttl * 24.0) % 2) == 0
		elif ttl < 3.6:
			n.visible = (int(ttl * 13.0) % 2) == 0
		else:
			n.visible = true

		n.rotation.y += delta * PI
		var base_y: float = float(item.get("base_y", n.position.y))
		var ph: float = float(item.get("phase", 0.0))
		n.position.y = base_y + sin(ph + now_sec * 3.6) * 0.045

		if not can_collect_on_foot:
			continue

		var dy: float = absf(p_center.y - n.global_position.y)
		if dy >= 2.0:
			continue
		var dx: float = p_center.x - n.global_position.x
		var dz: float = p_center.z - n.global_position.z
		var d2: float = dx * dx + dz * dz
		if d2 >= 1.80:
			continue

		var kind: String = String(item.get("kind", "money"))
		if kind == "money":
			var amt: int = maxi(1, int(item.get("cash", 10)))
			var pickup_pos: Vector3 = n.global_position
			GameState.add_cash(amt, "")
			AudioManager.play_sfx("cash", -4.2, randf_range(0.98, 1.04))
			_notify_money_pickup_hud(pickup_pos, amt)
			n.queue_free()
			_pickups.remove_at(i)
		elif kind == "weapon":
			var wid: String = String(item.get("weapon_id", ""))
			var ammo: int = int(item.get("ammo", 0))
			var res: Dictionary = pl_ref.try_collect_dropped_weapon(wid, ammo, false)
			if bool(res.get("collected", false)):
				AudioManager.play_sfx("weapon_pickup", -3.8, 1.0)
				n.queue_free()
				_pickups.remove_at(i)
			else:
				if int(res.get("extracted_ammo", 0)) > 0:
					item["ammo"] = 0
					AudioManager.play_sfx("weapon_pickup", -4.2, 1.04)
				if d2 < best_swap_d2:
					best_swap_d2 = d2
					pl_ref.pending_weapon_swap = {
						"node": n,
						"weapon_id": wid
					}

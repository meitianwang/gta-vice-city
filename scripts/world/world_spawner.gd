extends Node3D
class_name WorldSpawner
## 开放世界近景流式生态生成器：围绕玩家所在岛屿/大桥动态维持高密度车流、行人、展示超跑与 VCPD 警力追缉

const MAX_TRAFFIC_CARS: int = 16
const MAX_PEDESTRIANS: int = 22

var _spawn_tick: float = 0.0
var _police_tick: float = 0.0
var _roadblock_cooldown: float = 0.0
var _pickups: Array[Dictionary] = []
var _world_pickups: Array[Dictionary] = []
var _active_cargens: Dictionary = {} # gen_idx -> VehicleActor
var _seed_counter: int = 100


func _ready() -> void:
	GameState.spawner = self
	_spawn_signature_parked_cars()
	_spawn_marina_vessels_and_helicopters()
	_spawn_vice_city_world_pickups()
	_spawn_vice_bay_wildlife()
	_populate_initial_traffic_and_peds()


func _process(delta: float) -> void:
	_spawn_tick += delta
	_police_tick += delta
	if _roadblock_cooldown > 0.0:
		_roadblock_cooldown = maxf(0.0, _roadblock_cooldown - delta)
	_update_pickups(delta)
	_update_world_pickups(delta)
	_cleanup_police_roadblocks()

	AudioManager.update_police_siren(GameState.wanted_level > 0)
	_update_overhead_police_chopper_audio()

	if _spawn_tick >= 0.9:
		_spawn_tick = 0.0
		_maintain_world_population()

	if _police_tick >= 2.4:
		_police_tick = 0.0
		_maintain_police_response()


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
		# 原版 1986 罪恶都市真实泊位流式生成器（148 个原版路侧车位/豪宅车道/停车场车位），绝不在机动车道正中间摆放死车！
		_maintain_vc_car_generators(Vector3(240.0, 4.3, 1272.0), true)
		return
	# 1986 罪恶都市地标专属停放载具（包含消防车/救护车/披萨车/出租车/特种车与各帮派经典座驾）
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
		{"type": "rhino_tank",   "pos": Vector3(-465.0, 0.26, 616.0), "yaw": -PI * 0.5,"col": Color(0.28, 0.34, 0.22)},
		{"type": "barracks_ol",  "pos": Vector3(-455.0, 0.22, 598.0), "yaw": -PI * 0.5,"col": Color(0.28, 0.34, 0.22)},
		{"type": "skimmer",      "pos": Vector3(-16.0, -0.22, -315.0),"yaw": PI * 0.5, "col": Color(0.96, 0.94, 0.90)},
	]
	for item: Dictionary in showcase:
		spawn_vehicle(String(item["type"]), item["pos"], float(item["yaw"]), "PARKED", item["col"], "signature_parked")


func _spawn_marina_vessels_and_helicopters() -> void:
	if GameState.use_real_vc_world:
		var vc_boats: Array[Dictionary] = [
			{"type": "squalo",   "pos": Vector3(-25.0, -0.22, 1345.0),  "yaw": 0.0,      "col": Color(0.96, 0.96, 0.98)},
			{"type": "jetmax",   "pos": Vector3(-42.0, -0.22, 1360.0),  "yaw": PI * 0.5, "col": Color(1.0, 0.24, 0.68)},
			{"type": "speeder",  "pos": Vector3(685.0, -0.22, 1260.0),  "yaw": 0.0,      "col": Color(0.08, 0.92, 0.88)},
			{"type": "marquis",  "pos": Vector3(715.0, -0.22, 1220.0),  "yaw": PI,       "col": Color(0.96, 0.95, 0.92)},
		]
		for vb: Dictionary in vc_boats:
			spawn_vehicle(String(vb["type"]), vb["pos"], float(vb["yaw"]), "PARKED", vb["col"], "marina")
		var vc_helis: Array[Dictionary] = [
			{"type": "maverick",       "pos": Vector3(-378.0, 22.0, 575.0),  "yaw": 0.0,       "col": Color(0.96, 0.96, 0.98)},
			{"type": "hunter",         "pos": Vector3(-1355.0, 6.2, 1294.0), "yaw": -PI * 0.5, "col": Color(0.24, 0.30, 0.18)},
			{"type": "police_maverick","pos": Vector3(500.6, 18.0, -513.4),  "yaw": PI * 0.5,  "col": Color(0.14, 0.22, 0.38)},
		]
		for vh: Dictionary in vc_helis:
			spawn_vehicle(String(vh["type"]), vh["pos"], float(vh["yaw"]), "PARKED", vh["col"], "helipad")
		return
	# 1. 五大原版罪恶都市游艇码头泊位：科尔特斯上校豪华游艇 (Ocean Bay Marina)、海星岛庄园码头快艇、罪恶港造船厂竞速艇！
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

	# 3. 七大原版罪恶都市停机坪直升机：维尔切蒂庄园屋顶 Maverick、巴克斯特空军基地阿帕奇 Hunter、VCPD警局楼顶警直、VCN新闻大楼与埃斯科巴机场！
	var helis: Array[Dictionary] = [
		{"type": "maverick_heli", "pos": Vector3(10.0, 18.28, -62.0),    "yaw": 0.0,       "col": Color(0.96, 0.96, 0.98)},
		{"type": "buzzard_heli",  "pos": Vector3(-495.0, 0.30, 625.0),   "yaw": -PI * 0.5, "col": Color(0.24, 0.30, 0.18)},
		{"type": "vcpd_heli",     "pos": Vector3(242.0, 14.28, -65.0),   "yaw": PI * 0.5,  "col": Color(0.14, 0.22, 0.38)},
		{"type": "maverick_heli", "pos": Vector3(322.0, 0.28, 225.0),    "yaw": PI * 0.5,  "col": Color(1.0, 0.24, 0.68)},
		{"type": "maverick_heli", "pos": Vector3(-315.0, 96.28, -350.0), "yaw": -PI * 0.5, "col": Color(1.0, 0.30, 0.74)},
		{"type": "maverick_heli", "pos": Vector3(-315.0, 108.28, -195.0),"yaw": -PI * 0.5, "col": Color(0.08, 0.92, 0.90)},
		{"type": "maverick_heli", "pos": Vector3(-280.0, 0.30, 680.0),   "yaw": -PI * 0.5, "col": Color(0.96, 0.80, 0.20)},
	]
	for h: Dictionary in helis:
		spawn_vehicle(String(h["type"]), h["pos"], float(h["yaw"]), "PARKED", h["col"], "helipad")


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

	# 清理超出 235m 且无玩家驾驶的原版生成车位实例，释放池位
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
			# 玩家开走后解绑车位，待玩家离开远后再按原版规则刷新下一辆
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
		if v_id == "random" or v_id == "":
			v_id = _pick_district_vehicle_type(gpos)
		var col_ovr := Color(0, 0, 0, 0)
		var c1: int = int(g.get("c1", -1))
		if c1 >= 0 and c1 < VehicleCatalog.COLOR_PALETTE.size():
			col_ovr = VehicleCatalog.COLOR_PALETTE[c1]
		var gy: float = _sample_node_ground(gpos, 2.4, 3.6, false)
		if gy < -50.0:
			continue
		gpos.y = gy + 0.12
		var pv: VehicleActor = spawn_vehicle(v_id, gpos, float(g.get("yaw", 0.0)), "PARKED", col_ovr, "vc_cargen")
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

	var td_idx: int = clampi(int(GameState.user_settings.get("traffic_density", 1)), 0, 2)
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
		elif npc.role == "civ":
			ped_count += 1
		elif npc.role == "police":
			patrol_cop_count += 1

	if ped_count < max_peds:
		for _pb: int in range(mini(2, max_peds - ped_count)):
			_spawn_random_pedestrian(false)
	if GameState.wanted_level == 0 and patrol_cop_count < 2:
		_spawn_random_pedestrian(false, "police")


func dispatch_police_helicopter_if_needed(immediate_close: bool = false) -> VehicleActor:
	var stars: int = GameState.wanted_level
	if stars < 3 or GameState.player == null or not is_instance_valid(GameState.player):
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

	var heli_Type: String = "buzzard_heli" if stars >= 6 else "vcpd_heli"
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
	GameState.push_feed("VCPD 空中支援", "猎鹰警用直升机已升空锁定目标，开启强光探照灯搜捕！", Color(0.38, 0.76, 1.0))
	return cop_heli


func _maintain_police_response() -> void:
	var stars: int = GameState.wanted_level
	if stars <= 0 or GameState.player == null or not is_instance_valid(GameState.player):
		return

	if stars >= 3:
		dispatch_police_helicopter_if_needed(false)
		if _roadblock_cooldown <= 0.0:
			var rb_deployed: Node3D = deploy_police_roadblock_ahead(false)
			if rb_deployed != null:
				_roadblock_cooldown = 16.0 if stars < 4 else 10.5

	var p_pos: Vector3 = GameState.player.global_position
	var player_in_water: bool = GameState.is_water_xz(p_pos.x, p_pos.z)

	# 绝不凭空在玩家面前刷出步行警察！所有警力均通过远处视锥外/街角遮挡出动的警车（或海上巡逻艇）赶赴现场下车追捕
	if player_in_water:
		var active_boats: int = 0
		for v_node: Node in get_tree().get_nodes_in_group("vehicles"):
			var vb: VehicleActor = v_node as VehicleActor
			if vb != null and is_instance_valid(vb) and vb.ai_mode == "POLICE_MARINE" and not vb.is_destroyed:
				active_boats += 1
		if active_boats < mini(stars, 2):
			for _att: int in range(14):
				var ang: float = randf() * TAU
				var dist_w: float = randf_range(145.0, 215.0)
				var b_cand := Vector3(p_pos.x + cos(ang) * dist_w, -0.28, clampf(p_pos.z + sin(ang) * dist_w, -450.0, 450.0))
				if not GameState.is_water_xz(b_cand.x, b_cand.z):
					continue
				if not _is_hidden_from_player_camera(b_cand, 130.0, 205.0):
					continue
				if _is_vehicle_space_free(b_cand, 16.0):
					var p_boat: VehicleActor = spawn_vehicle("jet_speedboat", b_cand, atan2(-(p_pos.x - b_cand.x), -(p_pos.z - b_cand.z)), "POLICE_MARINE", Color(0.12, 0.20, 0.42))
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
				cop_arch_vc = "fbi_rancher" if randf() < 0.72 else "fbi_washington"
				cop_paint_vc = Color(0.08, 0.10, 0.14)
			elif stars == 4:
				cop_arch_vc = "enforcer" if randf() < 0.65 else "police"
				cop_paint_vc = Color(0.10, 0.16, 0.28) if cop_arch_vc == "enforcer" else Color(0, 0, 0, 0)
			elif stars == 3 and randf() < 0.45:
				cop_arch_vc = "vice_cheetah"
				cop_paint_vc = Color(0.16, 0.18, 0.24)
			var cop_car_vc: VehicleActor = spawn_vehicle(cop_arch_vc, c_pos, c_yaw, "POLICE_PURSUIT", cop_paint_vc)
			cop_car_vc.has_ai_driver = true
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
		# 经典罪恶都市 1~6 星阶梯式警力部署：
		# 1~2★ VCPD 巡逻警车 | 3★ VCPD 缉毒便衣猎豹跑车 | 4★ SWAT 特警装甲车 Enforcer | 5★ FBI 联邦重装越野 | 6★ 美军 Rhino 坦克与军用运兵车！
		var cop_arch: String = "police"
		var cop_paint: Color = Color(0, 0, 0, 0)
		if stars >= 6:
			cop_arch = "rhino_tank" if randf() < 0.48 else "barracks_ol"
			cop_paint = Color(0.28, 0.34, 0.22)
		elif stars == 5:
			cop_arch = "fbi_rancher" if randf() < 0.72 else "fbi_washington"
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
	var ref_pos: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else Vector3(240.0, 4.3, 1272.0)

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
			sp_pos.y = gy_t + 0.16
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
						int(samp.get("lane_idx", 0))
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
	var ref_pos: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else Vector3(240.0, 4.4, 1272.0)
	var vc_world: ViceCityWorld = _get_vc_world()
	if GameState.use_real_vc_world and vc_world != null:
		for _vc_p: int in range(20):
			var p_samp: Dictionary = vc_world.sample_ped_spawn_near(ref_pos, 20.0 if is_initial else 42.0, 118.0)
			if p_samp.is_empty():
				break
			var p_cand: Vector3 = p_samp["pos"] as Vector3
			if p_cand == Vector3.ZERO:
				break
			if not is_initial and not _is_hidden_from_player_camera(p_cand, 38.0, 96.0):
				continue
			var gy_p: float = _sample_node_ground(p_cand, 2.2, 3.0, true)
			if gy_p < -50.0:
				continue
			p_cand.y = gy_p + 0.14
			var chosen_role: String = role_override
			if chosen_role == "civ":
				var fac_pick: String = PedFactionData.pick_district_faction(GameState.current_district, GameState.vercetti_estate_owned)
				if fac_pick in ["cubans", "haitians", "sharks", "bikers", "diaz_cartel", "vercetti_gang", "forelli"]:
					chosen_role = "gang"
				elif fac_pick == "army":
					chosen_role = "swat"
			var spawned_p: NpcActor = spawn_npc(chosen_role, p_cand)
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
		# 原版罪恶都市街头烟火气：30% 概率两两结伴并肩逛街！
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
			GameState.push_feed("VCPD 前方封路", "特警已在前方干道架设双警车横排路障与破胎钉刺带！", Color(1.0, 0.42, 0.28))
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
			GameState.push_feed(
				"VCPD 封路拦截",
				"警方已在前方干道布设双警车路障与 6.8m 破胎钉刺带！小心避让钢钉或撞开拒马冲卡！",
				Color(1.0, 0.36, 0.32)
			)
			return rb
	return null


func spawn_vehicle(arch_id: String, pos: Vector3, yaw: float, mode: String = "TRAFFIC", col: Color = Color(0, 0, 0, 0), tag: String = "") -> VehicleActor:
	var v := VehicleActor.new()
	v.mission_tag = tag
	add_child(v)
	v.global_position = pos
	v.rotation.y = yaw
	v.setup_vehicle(arch_id, col, mode)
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


func _spawn_vice_bay_wildlife() -> void:
	# 罪恶海湾粉红火烈鸟与大西洋海豚生态
	var seed_w: int = 1
	var flamingo_spots: Array[Vector3] = [
		Vector3(10.0, -0.30, -118.0),
		Vector3(16.0, -0.30, -120.0),
		Vector3(4.0, -0.30, -119.0),
		Vector3(104.0, -0.30, -126.0),
		Vector3(110.0, -0.30, -130.0),
		Vector3(388.0, -0.30, 395.0),
		Vector3(384.0, -0.30, 405.0),
	]
	for fp: Vector3 in flamingo_spots:
		var fl := WildlifeActor.new()
		add_child(fl)
		fl.setup_wildlife("flamingo", fp, seed_w)
		seed_w += 1

	var dolphin_spots: Array[Vector3] = [
		Vector3(114.0, -0.45, 12.0),
		Vector3(-82.0, -0.45, -26.0),
		Vector3(108.0, -0.45, 132.0),
		Vector3(442.0, -0.45, -18.0),
		Vector3(456.0, -0.45, 44.0),
	]
	for dp: Vector3 in dolphin_spots:
		var dl := WildlifeActor.new()
		add_child(dl)
		dl.setup_wildlife("dolphin", dp, seed_w)
		seed_w += 1


func spawn_ejected_driver(pos: Vector3, is_police: bool, seed_override: int = -1) -> NpcActor:
	var npc: NpcActor = spawn_npc("police" if is_police else "civ", pos, "", seed_override)
	npc.ai_state = "combat" if is_police else "flee"
	return npc


func spawn_player_supercar_drop() -> VehicleActor:
	if GameState.player == null or not is_instance_valid(GameState.player):
		return null
	var p: CharacterBody3D = GameState.player
	var fwd := -Basis(Vector3.UP, p.call("get_camera_yaw") if p.has_method("get_camera_yaw") else p.rotation.y).z
	var flat_fwd: Vector3 = Vector3(fwd.x, 0.0, fwd.z).normalized()
	var space: PhysicsDirectSpaceState3D = p.get_world_3d().direct_space_state
	var box := BoxShape3D.new()
	box.size = Vector3(2.4, 1.2, 5.1)

	var drop_pos: Vector3 = p.global_position + flat_fwd * 6.5 + Vector3(0.0, 0.25, 0.0)
	var found_clear: bool = false
	for angle_deg: float in [0.0, 35.0, -35.0, 75.0, -75.0, 130.0, -130.0, 180.0]:
		var dir: Vector3 = flat_fwd.rotated(Vector3.UP, deg_to_rad(angle_deg))
		for dist: float in [6.5, 9.5]:
			var cand: Vector3 = p.global_position + dir * dist
			if not GameState.use_real_vc_world:
				cand.x = clampf(cand.x, -560.0, 392.0)
				cand.z = clampf(cand.z, -460.0, 460.0)
			if GameState.is_water_xz(cand.x, cand.z):
				continue
			var gq := PhysicsRayQueryParameters3D.create(cand + Vector3(0.0, 2.0, 0.0), cand + Vector3(0.0, -0.6, 0.0), 1)
			var ghit: Dictionary = space.intersect_ray(gq)
			if ghit.is_empty() or float(ghit["position"].y) < -0.08:
				continue
			var sq := PhysicsShapeQueryParameters3D.new()
			sq.shape = box
			sq.transform = Transform3D(Basis(Vector3.UP, p.rotation.y), Vector3(cand.x, float(ghit["position"].y) + 0.95, cand.z))
			sq.collision_mask = 1 | 4 | 16
			if space.intersect_shape(sq, 1).is_empty():
				drop_pos = Vector3(cand.x, float(ghit["position"].y) + 0.22, cand.z)
				found_clear = true
				break
		if found_clear:
			break
	if not found_clear:
		var best_rx: float = _nearest_road_x(p.global_position.x)
		var fallback_z: float = clampf(p.global_position.z, -420.0, 420.0)
		var fb_y: float = _sample_dry_ground(best_rx + 4.4, fallback_z)
		drop_pos = Vector3(best_rx + 4.4, maxf(0.22, fb_y + 0.22), fallback_z)
		if GameState.is_water_xz(p.global_position.x, p.global_position.z):
			GameState.set_gps_target(drop_pos, "空投超跑停放点", Color(0.08, 0.96, 0.88))
			var car_shore: VehicleActor = spawn_vehicle("vipera_gt", drop_pos, 0.0, "PARKED", Color(0.06, 0.96, 0.88))
			AudioManager.play_sfx("phone", -4.0, 1.1)
			GameState.push_feed("街头车库空投", "当前在海面！超跑已送达最近岸边大道并标定 GPS（海上可按 K 呼叫快艇）", Color(0.08, 0.96, 0.88))
			return car_shore

	var car: VehicleActor = spawn_vehicle("vipera_gt", drop_pos, p.rotation.y, "PARKED", Color(0.06, 0.96, 0.88))
	AudioManager.play_sfx("phone", -4.0, 1.1)
	GameState.push_feed("街头车库空投", "已将 Infernus 地狱火超跑送达空旷路面！按 F 驾驶", Color(0.08, 0.96, 0.88))
	return car


func spawn_player_heli_drop(heli_type: String = "buzzard_heli") -> VehicleActor:
	if GameState.player == null or not is_instance_valid(GameState.player):
		return null
	var p: CharacterBody3D = GameState.player
	var cam_y: float = float(p.call("get_camera_yaw")) if p.has_method("get_camera_yaw") else p.rotation.y
	var flat_fwd: Vector3 = Vector3(-sin(cam_y), 0.0, -cos(cam_y)).normalized()
	var space: PhysicsDirectSpaceState3D = p.get_world_3d().direct_space_state
	var drop_pos: Vector3 = p.global_position + flat_fwd * 8.5 + Vector3(0.0, 0.35, 0.0)
	for ang_d: float in [0.0, 40.0, -40.0, 90.0, -90.0, 180.0]:
		var dir: Vector3 = flat_fwd.rotated(Vector3.UP, deg_to_rad(ang_d))
		var cand: Vector3 = p.global_position + dir * 8.8
		var gq := PhysicsRayQueryParameters3D.create(cand + Vector3(0.0, 8.0, 0.0), cand + Vector3(0.0, -6.0, 0.0), 1)
		var ghit: Dictionary = space.intersect_ray(gq)
		if not ghit.is_empty() and float(ghit["position"].y) >= -0.15:
			drop_pos = Vector3(cand.x, float(ghit["position"].y) + 0.30, cand.z)
			break
	var heli: VehicleActor = spawn_vehicle(heli_type, drop_pos, cam_y, "PARKED")
	AudioManager.play_sfx("phone", -4.0, 1.2)
	GameState.push_feed("帕加索斯航空调度", "已将 %s 送达前方空地/楼顶！按 F 登机起飞" % heli.display_name, Color(1.0, 0.72, 0.20))
	return heli


func spawn_player_boat_drop(boat_type: String = "jet_speedboat") -> VehicleActor:
	if GameState.player == null or not is_instance_valid(GameState.player):
		return null
	var p: CharacterBody3D = GameState.player
	var p_pos: Vector3 = p.global_position
	# 自动匹配距离玩家最近的海湾、大西洋或大沼泽地泊位（若在大沼泽地则直接召唤水陆两栖飓风气垫船！）
	if p_pos.z > 480.0 and boat_type == "jet_speedboat":
		boat_type = "swamp_airboat"
	var water_spots: Array[Vector3] = [
		Vector3(422.0, -0.28, clampf(p_pos.z, -420.0, 420.0)),
		Vector3(134.0, -0.28, clampf(p_pos.z, -420.0, 420.0)),
		Vector3(92.0, -0.28, clampf(p_pos.z, -90.0, 90.0)),
		Vector3(-114.0, -0.28, clampf(p_pos.z, -420.0, 220.0)),
		Vector3(-380.0, -0.22, 690.0),
	]
	var best_spot: Vector3 = water_spots[0]
	for ws: Vector3 in water_spots:
		if ws.distance_to(p_pos) < best_spot.distance_to(p_pos):
			best_spot = ws
	var boat: VehicleActor = spawn_vehicle(boat_type, best_spot, 0.0, "PARKED", Color(0.06, 0.96, 0.90))
	GameState.set_gps_target(best_spot, boat.display_name + " 泊位", Color(0.08, 0.96, 0.92))
	AudioManager.play_sfx("phone", -4.0, 1.05)
	GameState.push_feed("海湾游艇俱乐部", "已将 %s 停靠至最近海岸水面并开启雷达导航！" % boat.display_name, Color(0.08, 0.96, 0.92))
	return boat


func _spawn_vice_city_world_pickups() -> void:
	# 原版《罪恶都市 (1986)》全城 16 处旋转悬浮经典道具：8 枚消星警徽 (Police Bribe)、4 颗粉红加血心 (Health)、4 件浅蓝防弹衣 (Armor)
	var spots: Array[Dictionary] = [
		{"kind": "bribe", "pos": Vector3(248.0, 1.05, 165.0)},
		{"kind": "bribe", "pos": Vector3(212.0, 1.05, -28.0)},
		{"kind": "bribe", "pos": Vector3(178.0, 1.05, -225.0)},
		{"kind": "bribe", "pos": Vector3(38.0, 1.05, 68.0)},
		{"kind": "bribe", "pos": Vector3(10.0, 1.05, -285.0)},
		{"kind": "bribe", "pos": Vector3(-245.0, 1.05, -210.0)},
		{"kind": "bribe", "pos": Vector3(-318.0, 1.05, 198.0)},
		{"kind": "bribe", "pos": Vector3(-248.0, 1.05, 760.0)},
		{"kind": "health", "pos": Vector3(260.0, 1.05, 224.0)},
		{"kind": "health", "pos": Vector3(268.0, 1.05, -242.0)},
		{"kind": "health", "pos": Vector3(-265.0, 1.05, -242.0)},
		{"kind": "health", "pos": Vector3(10.0, 1.05, -22.0)},
		{"kind": "armor", "pos": Vector3(254.0, 1.05, -52.0)},
		{"kind": "armor", "pos": Vector3(245.0, 1.05, 128.0)},
		{"kind": "armor", "pos": Vector3(-310.0, 1.05, 148.0)},
		{"kind": "armor", "pos": Vector3(-458.0, 1.05, 616.0)},
		# 经典肾上腺素药丸 (Adrenaline Pill) 与全城隐秘武器拾取点
		{"kind": "adrenaline", "pos": Vector3(242.0, 1.05, 212.0)},
		{"kind": "adrenaline", "pos": Vector3(196.0, 1.05, -168.0)},
		{"kind": "adrenaline", "pos": Vector3(-295.0, 1.05, -52.0)},
		{"kind": "weapon", "weapon_id": "chainsaw", "pos": Vector3(242.0, 1.05, 185.0)},
		{"kind": "weapon", "weapon_id": "python", "pos": Vector3(26.0, 1.05, -45.0)},
		{"kind": "weapon", "weapon_id": "flamethrower", "pos": Vector3(-295.0, 1.05, 240.0)},
		{"kind": "weapon", "weapon_id": "laserscope", "pos": Vector3(-242.0, 1.05, -268.0)},
		{"kind": "weapon", "weapon_id": "minigun", "pos": Vector3(-448.0, 1.05, 628.0)},
		{"kind": "weapon", "weapon_id": "m60", "pos": Vector3(-335.0, 1.05, 322.0)},
	]
	for sp: Dictionary in spots:
		var kind: String = String(sp["kind"])
		var holder := Node3D.new()
		holder.position = sp["pos"]
		add_child(holder)

		var col: Color = Color(0.24, 0.72, 1.0)
		if kind == "health":
			col = Color(1.0, 0.28, 0.66)
		elif kind == "armor":
			col = Color(0.16, 0.96, 0.98)
		elif kind == "adrenaline":
			col = Color(1.0, 0.42, 0.92)
		elif kind == "weapon":
			col = Color(1.0, 0.80, 0.18)
		var mesh_n := MeshInstance3D.new()
		mesh_n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if kind == "bribe":
			var cm := CylinderMesh.new()
			cm.top_radius = 0.42
			cm.bottom_radius = 0.42
			cm.height = 0.14
			cm.radial_segments = 6
			mesh_n.mesh = cm
			mesh_n.rotation_degrees.x = 90.0
		elif kind == "health":
			var bm := BoxMesh.new()
			bm.size = Vector3(0.62, 0.62, 0.22)
			mesh_n.mesh = bm
			mesh_n.rotation_degrees.z = 45.0
		else:
			var am := BoxMesh.new()
			am.size = Vector3(0.58, 0.70, 0.26)
			mesh_n.mesh = am
		var mat := StandardMaterial3D.new()
		mat.albedo_color = col
		mat.emission_enabled = true
		mat.emission = col
		mat.emission_energy_multiplier = 2.8
		mesh_n.material_override = mat
		holder.add_child(mesh_n)

		# 原版《罪恶都市》标志性脚下霓虹光环，让路边道具在奔跑或飙车时一眼辨认
		var ring_p := MeshInstance3D.new()
		var rtm := TorusMesh.new()
		rtm.inner_radius = 0.46
		rtm.outer_radius = 0.56
		ring_p.mesh = rtm
		ring_p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ring_p.position = Vector3(0.0, -0.88, 0.0)
		ring_p.material_override = mat
		holder.add_child(ring_p)

		AssetLibrary.apply_visibility_range(holder, 115.0)
		_world_pickups.append({"node": holder, "kind": kind, "weapon_id": String(sp.get("weapon_id", "")), "pos": sp["pos"], "respawn": 0.0, "phase": randf() * TAU})


func _update_world_pickups(delta: float) -> void:
	if _world_pickups.is_empty() or GameState.player == null or not is_instance_valid(GameState.player):
		return
	var pl: PlayerController = GameState.player as PlayerController
	var p_pos: Vector3 = pl.current_vehicle.global_position if (pl.current_vehicle != null and is_instance_valid(pl.current_vehicle)) else pl.global_position
	var grab_r: float = 3.8 if pl.current_vehicle != null else 2.2
	for wp: Dictionary in _world_pickups:
		var holder: Node3D = wp["node"]
		if holder == null or not is_instance_valid(holder):
			continue
		var resp: float = float(wp["respawn"])
		if resp > 0.0:
			resp = maxf(0.0, resp - delta)
			wp["respawn"] = resp
			if resp <= 0.0:
				holder.visible = true
			continue
		holder.rotation.y += delta * 2.4
		var base_p: Vector3 = wp["pos"]
		var bob_ph: float = float(wp.get("phase", 0.0)) + Time.get_ticks_msec() * 0.0036
		holder.position.y = base_p.y + sin(bob_ph) * 0.12
		if holder.global_position.distance_squared_to(p_pos) <= grab_r * grab_r:
			var kind: String = String(wp["kind"])
			var consumed: bool = false
			if kind == "bribe" and GameState.wanted_level > 0:
				var new_w: int = maxi(0, GameState.wanted_level - 1)
				if new_w == 0:
					GameState.clear_wanted(false)
				else:
					GameState.wanted_level = new_w
					GameState.wanted_heat = maxf(0.0, GameState.wanted_heat - 95.0)
					GameState.wanted_changed.emit(GameState.wanted_level, GameState.wanted_heat)
				GameState.push_feed("★ 消星警徽 (Police Bribe)", "拾取警徽贿赂成功！通缉星级立即下降 1 星！", Color(0.28, 0.78, 1.0))
				AudioManager.play_sfx("cash", -3.5, 1.22)
				consumed = true
			elif kind == "health" and pl.hp < pl.max_hp:
				pl.hp = pl.max_hp
				GameState.push_feed("♥ 急救红心", "生命值已完全恢复！", Color(1.0, 0.36, 0.72))
				AudioManager.play_sfx("cash", -4.5, 1.12)
				consumed = true
			elif kind == "armor" and pl.armor < pl.max_armor:
				pl.armor = pl.max_armor
				GameState.push_feed("🛡 防弹背心", "防弹护甲已补满至 100！", Color(0.18, 0.96, 0.98))
				AudioManager.play_sfx("reload", -4.5, 1.15)
				consumed = true
			elif kind == "adrenaline":
				GameState.trigger_adrenaline(16.0)
				AudioManager.play_sfx("cash", -3.5, 1.35)
				consumed = true
			elif kind == "weapon":
				var wid_p: String = String(wp.get("weapon_id", "pistol"))
				if pl.has_method("give_weapon"):
					pl.call("give_weapon", wid_p, true)
				var winfo: Dictionary = WeaponCatalog.get_by_id(wid_p)
				GameState.push_feed("🔫 拾取街头武器", "已获得：%s！" % String(winfo["name"]), Color(1.0, 0.82, 0.24))
				AudioManager.play_sfx("reload", -3.5, 1.12)
				consumed = true
			if consumed:
				holder.visible = false
				wp["respawn"] = 45.0


func spawn_loot_drop(pos: Vector3, cash_amount: int, include_med_or_ammo: bool) -> void:
	var node := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.38, 0.14, 0.22)
	node.mesh = bm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var col: Color = Color(0.22, 1.0, 0.48) if not include_med_or_ammo else Color(0.18, 0.92, 1.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 2.6
	node.material_override = mat
	add_child(node)
	node.global_position = pos
	_pickups.append({
		"node": node,
		"cash": cash_amount,
		"bonus": include_med_or_ammo,
		"ttl": 34.0
	})


func _update_pickups(delta: float) -> void:
	if _pickups.is_empty():
		return
	var pl_ref: PlayerController = GameState.player as PlayerController if (GameState.player != null and is_instance_valid(GameState.player)) else null
	var p_pos: Vector3 = (pl_ref.current_vehicle.global_position if (pl_ref.current_vehicle != null and is_instance_valid(pl_ref.current_vehicle)) else pl_ref.global_position) if pl_ref != null else Vector3(9999, 9999, 9999)
	var pick_r: float = 3.8 if (pl_ref != null and pl_ref.current_vehicle != null) else 2.6
	for i: int in range(_pickups.size() - 1, -1, -1):
		var item: Dictionary = _pickups[i]
		var raw_n: Variant = item.get("node")
		if raw_n == null or not is_instance_valid(raw_n):
			_pickups.remove_at(i)
			continue
		var n: MeshInstance3D = raw_n as MeshInstance3D
		if n == null:
			_pickups.remove_at(i)
			continue
		var ttl: float = float(item["ttl"]) - delta
		item["ttl"] = ttl
		n.rotation.y += delta * 3.2
		if ttl <= 0.0:
			n.queue_free()
			_pickups.remove_at(i)
			continue
		if n.global_position.distance_to(p_pos) < pick_r:
			var amt: int = int(item["cash"])
			GameState.add_cash(amt, "拾取街头战利品")
			if bool(item["bonus"]) and GameState.player != null:
				var pl: PlayerController = GameState.player as PlayerController
				if pl != null:
					pl.hp = minf(pl.max_hp, pl.hp + 22.0)
					var ammo_slot: int = pl.weapon_index
					if ammo_slot <= 0 or ammo_slot >= WeaponSystem.WEAPONS.size() or String(WeaponSystem.WEAPONS[ammo_slot]["category"]) == "melee":
						ammo_slot = 2
					var r_max: int = int(WeaponSystem.WEAPONS[ammo_slot]["reserve_max"])
					var add_n: int = maxi(12, int(WeaponSystem.WEAPONS[ammo_slot]["clip_size"]))
					pl.reserve_ammo[ammo_slot] = mini(r_max, pl.reserve_ammo[ammo_slot] + add_n)
			AudioManager.play_sfx("cash", -5.0, randf_range(0.96, 1.08))
			n.queue_free()
			_pickups.remove_at(i)

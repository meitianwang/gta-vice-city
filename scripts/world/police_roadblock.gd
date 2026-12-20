extends Node3D
class_name PoliceRoadblock
## VCPD 战术封路路障与破胎钉刺带总成：双警车斜向封锁半幅车道 + 可撞飞爆闪拒马 + 掩体射击警员 + 6.8m 伸缩钢刺破胎带

const STRIP_HALF_WIDTH: float = 3.40

var spawner_ref: Node = null
var side_sign: float = 1.0
var spike_strip_node: Node3D = null
var cruisers: Array = []
var officers: Array = []
var barricades: Array = []
var strobe_mats_red: Array[StandardMaterial3D] = []
var strobe_mats_blue: Array[StandardMaterial3D] = []
var flare_omni: OmniLight3D = null
var _strobe_phase: float = 0.0
var _shouted: bool = false
var spikes_triggered_count: int = 0


func _ready() -> void:
	add_to_group("police_roadblocks")


func setup_roadblock(spawner: Node, world_pos: Vector3, approach_yaw: float, mirror_side: float = 1.0) -> void:
	spawner_ref = spawner
	side_sign = 1.0 if mirror_side >= 0.0 else -1.0
	global_position = world_pos
	rotation.y = approach_yaw

	_build_barricades_and_spike_strip()
	_spawn_blockade_cruisers_and_officers()
	AudioManager.play_sfx_3d("spike_deploy", world_pos, -5.5, randf_range(0.95, 1.08), 55.0, 10.0)


func get_spike_strip_world_center() -> Vector3:
	if spike_strip_node != null and is_instance_valid(spike_strip_node):
		return spike_strip_node.global_position
	return to_global(Vector3(5.85 * side_sign, 0.05, 0.20))


func _build_barricades_and_spike_strip() -> void:
	var s: float = side_sign
	var world_parent: Node = get_parent() if get_parent() != null else self
	var bar_x_list: Array[float] = [-8.5 * s, -3.2 * s, 2.05 * s]
	for b_idx: int in range(bar_x_list.size()):
		var prop := BreakableProp.new()
		prop.collision_layer = 16
		prop.collision_mask = 0
		var cs := CollisionShape3D.new()
		var bshape := BoxShape3D.new()
		bshape.size = Vector3(2.95, 1.08, 0.48)
		cs.shape = bshape
		cs.position = Vector3(0.0, 0.54, 0.0)
		prop.add_child(cs)

		var barrier_mesh: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/props/sub_roadbarrier.glb", true)
		if barrier_mesh != null:
			barrier_mesh.name = "RoadBarrierMesh"
			barrier_mesh.scale = Vector3(0.32, 0.82, 1.0)
			barrier_mesh.position = Vector3(0.0, 0.69, 0.0)
			prop.add_child(barrier_mesh)

		world_parent.add_child(prop)
		prop.global_position = to_global(Vector3(bar_x_list[b_idx], 0.0, 1.05))
		prop.rotation.y = rotation.y
		barricades.append(prop)

	for cx_off: float in [-9.4 * s, 1.35 * s, 9.45 * s]:
		var cone_node: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/props/trafficcone.glb", true)
		if cone_node != null:
			cone_node.name = "TrafficCone"
			cone_node.position = Vector3(cx_off, 0.34, 1.55)
			add_child(cone_node)

	spike_strip_node = Node3D.new()
	spike_strip_node.name = "SpikeStripRoot"
	spike_strip_node.position = Vector3(5.85 * s, 0.02, 0.25)
	add_child(spike_strip_node)

	for st_off: float in [-2.60, -0.87, 0.87, 2.60]:
		var stinger_seg: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/props/plc_stinger.glb", true)
		if stinger_seg != null:
			stinger_seg.name = "StingerSeg"
			stinger_seg.position = Vector3(st_off, 0.11, 0.0)
			stinger_seg.rotation_degrees = Vector3(0.0, 90.0, 0.0)
			spike_strip_node.add_child(stinger_seg)


func _spawn_blockade_cruisers_and_officers() -> void:
	if spawner_ref == null or not is_instance_valid(spawner_ref):
		return
	var s: float = side_sign
	var stars: int = GameState.wanted_level
	var blockade_veh_id: String = "vcpd_cruiser"
	var unit_r: String = "police"
	if stars >= 6:
		blockade_veh_id = "barracks_ol"
		unit_r = "army"
	elif stars == 5:
		blockade_veh_id = "fbi_washington" if randf() < 0.55 else "fbi_rancher"
		unit_r = "fbi"
	elif stars == 4:
		blockade_veh_id = "enforcer"
		unit_r = "swat"

	var car_configs: Array[Dictionary] = [
		{"local": Vector3(-6.05 * s, 0.24, -0.35), "yaw_off": 1.18 * s},
		{"local": Vector3(-0.65 * s, 0.24, -0.55), "yaw_off": -1.12 * s},
	]
	for cfg: Dictionary in car_configs:
		var c_pos: Vector3 = to_global(cfg["local"])
		var c_yaw: float = rotation.y + float(cfg["yaw_off"])
		var cop_car: VehicleActor = spawner_ref.call("spawn_vehicle", blockade_veh_id, c_pos, c_yaw, "POLICE_ROADBLOCK") as VehicleActor
		if cop_car != null:
			cruisers.append(cop_car)

	var cop_offsets: Array[Vector3] = [
		Vector3(-4.55 * s, 0.14, -2.55),
		Vector3(-1.85 * s, 0.14, -2.75),
	]
	for off_v: Vector3 in cop_offsets:
		var n_pos: Vector3 = to_global(off_v)
		var officer: NpcActor = spawner_ref.call("spawn_npc", unit_r, n_pos) as NpcActor
		if officer != null:
			officer.rotation.y = rotation.y + PI # 面向 +Z 来车方向
			officer.ai_state = "combat"
			officer._roadblock_post = true
			officer._roadblock_anchor = n_pos
			officer._tactical_crouch = true
			officers.append(officer)


func _physics_process(delta: float) -> void:
	_strobe_phase += delta * 12.5
	var red_on: bool = sin(_strobe_phase) > 0.0
	for rm: StandardMaterial3D in strobe_mats_red:
		rm.emission_energy_multiplier = 5.4 if red_on else 0.45
	for bm: StandardMaterial3D in strobe_mats_blue:
		bm.emission_energy_multiplier = 0.45 if red_on else 5.4
	if flare_omni != null and is_instance_valid(flare_omni):
		flare_omni.light_color = Color(1.0, 0.20, 0.18) if red_on else Color(0.18, 0.55, 1.0)
		flare_omni.light_energy = 2.6 if GameState.night_factor > 0.25 else 1.5

	if spike_strip_node == null or not is_instance_valid(spike_strip_node):
		return

	var strip_world: Vector3 = spike_strip_node.global_position
	if not _shouted and GameState.player != null and is_instance_valid(GameState.player):
		if global_position.distance_to(GameState.player.global_position) < 48.0:
			_shouted = true
			for raw_off: Variant in officers:
				if raw_off == null or not is_instance_valid(raw_off):
					continue
				var off_c: NpcActor = raw_off as NpcActor
				if off_c != null and not off_c.is_dead:
					off_c._play_voice("chase", true)
					break

	# 逐车轮高精度检测是否碾过 6.8m 钢刺破胎带（包含高速防隧穿包络）
	for v_node: Node in get_tree().get_nodes_in_group("vehicles"):
		var veh: VehicleActor = v_node as VehicleActor
		if veh == null or not is_instance_valid(veh):
			continue
		if veh.domain != "land" or veh.is_destroyed or veh.ai_mode == "POLICE_ROADBLOCK":
			continue
		if not veh.is_on_floor():
			continue
		if veh.global_position.distance_to(strip_world) > 8.6:
			continue

		var z_sweep_half: float = maxf(0.56, absf(veh.current_speed) * delta * 0.72)
		for w_i: int in range(veh.get_wheel_count()):
			if veh.tire_blown[w_i]:
				continue
			var w_local: Vector3 = spike_strip_node.to_local(veh.get_wheel_world_pos(w_i))
			if absf(w_local.x) <= STRIP_HALF_WIDTH + 0.24 and absf(w_local.z) <= z_sweep_half:
				if veh.blow_tire(w_i, null, true):
					spikes_triggered_count += 1


func dissolve_roadblock(force_despawn_units: bool = false) -> void:
	for raw_c: Variant in cruisers:
		if raw_c == null or not is_instance_valid(raw_c):
			continue
		var c: VehicleActor = raw_c as VehicleActor
		if c != null:
			if force_despawn_units and c.driver_player == null:
				c.remove_from_group("vehicles")
				c.remove_from_group("damageable")
				c.collision_layer = 0
				c.collision_mask = 0
				c.set_physics_process(false)
				c.set_process(false)
				c.queue_free()
			elif not c.is_destroyed and c.ai_mode == "POLICE_ROADBLOCK":
				c.ai_mode = "TRAFFIC"
				c.has_ai_driver = true
				c.cop_crew = 0
	for raw_off: Variant in officers:
		if raw_off == null or not is_instance_valid(raw_off):
			continue
		var off_n: NpcActor = raw_off as NpcActor
		if off_n != null:
			if force_despawn_units:
				off_n.remove_from_group("npcs")
				off_n.remove_from_group("damageable")
				off_n.collision_layer = 0
				off_n.collision_mask = 0
				off_n.set_physics_process(false)
				off_n.set_process(false)
				off_n.queue_free()
			elif not off_n.is_dead:
				off_n.ai_state = "wander"
	for raw_b: Variant in barricades:
		if raw_b != null and is_instance_valid(raw_b):
			(raw_b as Node).queue_free()
	remove_from_group("police_roadblocks")
	queue_free()

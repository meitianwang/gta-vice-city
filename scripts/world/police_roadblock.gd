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

	# 共享红蓝爆闪警示灯材质与高可视反光材质
	var red_beacon := StandardMaterial3D.new()
	red_beacon.albedo_color = Color(1.0, 0.14, 0.20)
	red_beacon.emission_enabled = true
	red_beacon.emission = Color(1.0, 0.12, 0.18)
	red_beacon.emission_energy_multiplier = 4.5
	strobe_mats_red.append(red_beacon)

	var blue_beacon := StandardMaterial3D.new()
	blue_beacon.albedo_color = Color(0.14, 0.52, 1.0)
	blue_beacon.emission_enabled = true
	blue_beacon.emission = Color(0.14, 0.52, 1.0)
	blue_beacon.emission_energy_multiplier = 0.6
	strobe_mats_blue.append(blue_beacon)

	var police_blue_mat := StandardMaterial3D.new()
	police_blue_mat.albedo_color = Color(0.10, 0.28, 0.68)
	police_blue_mat.roughness = 0.36
	police_blue_mat.metallic = 0.25

	var white_refl_mat := StandardMaterial3D.new()
	white_refl_mat.albedo_color = Color(0.96, 0.98, 1.0)
	white_refl_mat.roughness = 0.25
	white_refl_mat.emission_enabled = true
	white_refl_mat.emission = Color(0.85, 0.92, 1.0)
	white_refl_mat.emission_energy_multiplier = 0.55

	var hazard_yellow_mat := StandardMaterial3D.new()
	hazard_yellow_mat.albedo_color = Color(1.0, 0.78, 0.10)
	hazard_yellow_mat.roughness = 0.32
	hazard_yellow_mat.emission_enabled = true
	hazard_yellow_mat.emission = Color(1.0, 0.68, 0.08)
	hazard_yellow_mat.emission_energy_multiplier = 0.85

	var dark_steel_mat := StandardMaterial3D.new()
	dark_steel_mat.albedo_color = Color(0.14, 0.15, 0.18)
	dark_steel_mat.metallic = 0.78
	dark_steel_mat.roughness = 0.34

	var chrome_spike_mat := StandardMaterial3D.new()
	chrome_spike_mat.albedo_color = Color(0.92, 0.95, 1.0)
	chrome_spike_mat.metallic = 0.95
	chrome_spike_mat.roughness = 0.12
	chrome_spike_mat.emission_enabled = true
	chrome_spike_mat.emission = Color(0.75, 0.84, 0.98)
	chrome_spike_mat.emission_energy_multiplier = 0.38

	var cone_orange_mat := StandardMaterial3D.new()
	cone_orange_mat.albedo_color = Color(1.0, 0.38, 0.06)
	cone_orange_mat.roughness = 0.42
	cone_orange_mat.emission_enabled = true
	cone_orange_mat.emission = Color(1.0, 0.32, 0.04)
	cone_orange_mat.emission_energy_multiplier = 0.55

	# 1. 三具可高速撞飞的 VCPD 警用防暴拒马护栏 (BreakableProp, Layer 16)
	var world_parent: Node = get_parent() if get_parent() != null else self
	var bar_x_list: Array[float] = [-8.5 * s, -3.2 * s, 2.05 * s]
	for b_idx: int in range(bar_x_list.size()):
		var prop := BreakableProp.new()
		prop.collision_layer = 16
		prop.collision_mask = 0
		var cs := CollisionShape3D.new()
		var bshape := BoxShape3D.new()
		bshape.size = Vector3(1.85, 1.02, 0.48)
		cs.shape = bshape
		cs.position = Vector3(0.0, 0.51, 0.0)
		prop.add_child(cs)

		# 横梁蓝白反光条纹板 + A 字钢架支腿 + 顶部红蓝爆闪警灯球
		var top_plank := MeshInstance3D.new()
		var tpm := BoxMesh.new()
		tpm.size = Vector3(1.82, 0.22, 0.10)
		top_plank.mesh = tpm
		top_plank.position = Vector3(0.0, 0.84, 0.0)
		top_plank.material_override = police_blue_mat
		prop.add_child(top_plank)

		for st_i: int in [-2, 0, 2]:
			var stripe := MeshInstance3D.new()
			var stm := BoxMesh.new()
			stm.size = Vector3(0.24, 0.225, 0.115)
			stripe.mesh = stm
			stripe.position = Vector3(float(st_i) * 0.30, 0.84, 0.0)
			stripe.material_override = white_refl_mat
			prop.add_child(stripe)

		var low_plank := MeshInstance3D.new()
		var lpm := BoxMesh.new()
		lpm.size = Vector3(1.72, 0.13, 0.08)
		low_plank.mesh = lpm
		low_plank.position = Vector3(0.0, 0.46, 0.0)
		low_plank.material_override = hazard_yellow_mat
		prop.add_child(low_plank)

		for leg_x: float in [-0.72, 0.72]:
			for leg_ang: float in [-16.0, 16.0]:
				var leg := MeshInstance3D.new()
				var lbox := BoxMesh.new()
				lbox.size = Vector3(0.07, 0.98, 0.07)
				leg.mesh = lbox
				leg.position = Vector3(leg_x, 0.47, -sin(deg_to_rad(leg_ang)) * 0.42)
				leg.rotation_degrees.x = leg_ang
				leg.material_override = dark_steel_mat
				prop.add_child(leg)

		for lamp_side: int in [-1, 1]:
			var dome := MeshInstance3D.new()
			var dm := SphereMesh.new()
			dm.radius = 0.085
			dm.height = 0.15
			dome.mesh = dm
			dome.position = Vector3(float(lamp_side) * 0.68, 1.02, 0.0)
			dome.material_override = red_beacon if ((lamp_side + b_idx) % 2 == 0) else blue_beacon
			prop.add_child(dome)

		world_parent.add_child(prop)
		prop.global_position = to_global(Vector3(bar_x_list[b_idx], 0.0, 1.05))
		prop.rotation.y = rotation.y
		barricades.append(prop)

	# 2. 路障旁高可视荧光雪糕筒锥桶
	for cx_off: float in [-9.4 * s, 1.35 * s, 9.45 * s]:
		var cone_m := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.04
		cyl.bottom_radius = 0.21
		cyl.height = 0.68
		cyl.radial_segments = 12
		cone_m.mesh = cyl
		cone_m.position = Vector3(cx_off, 0.34, 1.55)
		cone_m.material_override = cone_orange_mat
		add_child(cone_m)

		var band := MeshInstance3D.new()
		var bcyl := CylinderMesh.new()
		bcyl.top_radius = 0.095
		bcyl.bottom_radius = 0.135
		bcyl.height = 0.14
		bcyl.radial_segments = 12
		band.mesh = bcyl
		band.position = Vector3(cx_off, 0.42, 1.55)
		band.material_override = white_refl_mat
		add_child(band)

	# 3. 铺设在唯一空旷逃生车道上的 6.8m 伸缩折叠钢刺破胎带 (SpikeStripRoot)
	spike_strip_node = Node3D.new()
	spike_strip_node.name = "SpikeStripRoot"
	spike_strip_node.position = Vector3(5.85 * s, 0.02, 0.25)
	add_child(spike_strip_node)

	# 端头黄黑手提战术投掷箱
	var deploy_case := MeshInstance3D.new()
	var dcm := BoxMesh.new()
	dcm.size = Vector3(0.56, 0.22, 0.42)
	deploy_case.mesh = dcm
	deploy_case.position = Vector3(-STRIP_HALF_WIDTH * s - 0.32 * s, 0.11, 0.0)
	deploy_case.material_override = hazard_yellow_mat
	spike_strip_node.add_child(deploy_case)

	# 贴地重型金属折叠底垫 + 双侧黄黑反光警戒边条
	var base_bar := MeshInstance3D.new()
	var bbm := BoxMesh.new()
	bbm.size = Vector3(STRIP_HALF_WIDTH * 2.0, 0.048, 0.44)
	base_bar.mesh = bbm
	base_bar.position = Vector3(0.0, 0.024, 0.0)
	base_bar.material_override = dark_steel_mat
	spike_strip_node.add_child(base_bar)

	for edge_z: float in [-0.20, 0.20]:
		var haz_strip := MeshInstance3D.new()
		var hsm := BoxMesh.new()
		hsm.size = Vector3(STRIP_HALF_WIDTH * 1.98, 0.054, 0.055)
		haz_strip.mesh = hsm
		haz_strip.position = Vector3(0.0, 0.028, edge_z)
		haz_strip.material_override = hazard_yellow_mat
		spike_strip_node.add_child(haz_strip)

	# 28 根双排交错朝向来车方向倾斜 18° 的镀铬中空破胎钢刺
	var spike_mesh := CylinderMesh.new()
	spike_mesh.top_radius = 0.004
	spike_mesh.bottom_radius = 0.030
	spike_mesh.height = 0.165
	spike_mesh.radial_segments = 6
	for sp_idx: int in range(28):
		var frac: float = (float(sp_idx) + 0.5) / 28.0
		var sx: float = lerpf(-STRIP_HALF_WIDTH + 0.14, STRIP_HALF_WIDTH - 0.14, frac)
		var sz_off: float = -0.085 if (sp_idx % 2 == 0) else 0.085
		var tooth := MeshInstance3D.new()
		tooth.mesh = spike_mesh
		tooth.position = Vector3(sx, 0.10, sz_off)
		tooth.rotation_degrees = Vector3(18.0, 0.0, 0.0)
		tooth.material_override = chrome_spike_mat
		spike_strip_node.add_child(tooth)

	# 钉刺带两端地面红色爆闪战术警示灯饼 + 点光源映亮钢刺寒光
	for puck_x: float in [-STRIP_HALF_WIDTH + 0.08, 0.0, STRIP_HALF_WIDTH - 0.08]:
		var puck := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.09
		pm.bottom_radius = 0.11
		pm.height = 0.05
		pm.radial_segments = 12
		puck.mesh = pm
		puck.position = Vector3(puck_x, 0.04, 0.28)
		puck.material_override = red_beacon if puck_x != 0.0 else blue_beacon
		spike_strip_node.add_child(puck)

	flare_omni = OmniLight3D.new()
	flare_omni.light_color = Color(1.0, 0.24, 0.16)
	flare_omni.light_energy = 2.1
	flare_omni.light_specular = 1.6
	flare_omni.omni_range = 7.5
	flare_omni.omni_attenuation = 1.3
	flare_omni.shadow_enabled = false
	flare_omni.position = Vector3(0.0, 0.48, 0.15)
	spike_strip_node.add_child(flare_omni)


func _spawn_blockade_cruisers_and_officers() -> void:
	if spawner_ref == null or not is_instance_valid(spawner_ref):
		return
	var s: float = side_sign

	# 两辆斜向八字横停封锁主车道的 VCPD 警车（红蓝警灯全开，实体可撞击冲卡！）
	var car_configs: Array[Dictionary] = [
		{"local": Vector3(-6.05 * s, 0.24, -0.35), "yaw_off": 1.18 * s},
		{"local": Vector3(-0.65 * s, 0.24, -0.55), "yaw_off": -1.12 * s},
	]
	for cfg: Dictionary in car_configs:
		var c_pos: Vector3 = to_global(cfg["local"])
		var c_yaw: float = rotation.y + float(cfg["yaw_off"])
		var cop_car: VehicleActor = spawner_ref.call("spawn_vehicle", "vcpd_cruiser", c_pos, c_yaw, "POLICE_ROADBLOCK") as VehicleActor
		if cop_car != null:
			cruisers.append(cop_car)

	# 两名依托警车车体掩护向来车举枪拦截的 VCPD 警员（4星以上升级 SWAT）
	var unit_r: String = "swat" if GameState.wanted_level >= 4 else "police"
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

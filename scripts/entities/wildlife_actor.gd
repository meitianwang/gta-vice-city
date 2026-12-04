extends CharacterBody3D
class_name WildlifeActor
## GTA 6 莱昂尼达野生动物生态演员：大沼泽地短吻鳄 (Alligator)、粉红火烈鸟群 (Flamingo) 与海湾跃水海豚 (Dolphin)

var species: String = "alligator" # "alligator" | "flamingo" | "dolphin"
var hp: float = 95.0
var is_dead: bool = false

var _home_pos: Vector3 = Vector3.ZERO
var _wander_yaw: float = 0.0
var _anim_phase: float = 0.0
var _state: String = "idle" # "idle" | "stalk" | "flee_fly" | "breach"
var _attack_cd: float = 0.0
var _jaw_upper: Node3D = null
var _tail_pivot: Node3D = null
var _wing_left: Node3D = null
var _wing_right: Node3D = null
var _neck_pivot: Node3D = null
var _visual_root: Node3D = null


func setup_wildlife(kind: String, spawn_pos: Vector3, seed_val: int = 1) -> void:
	species = kind
	_home_pos = spawn_pos
	global_position = spawn_pos
	_anim_phase = float(seed_val) * 1.37
	_wander_yaw = fmod(float(seed_val) * 2.19, TAU)
	rotation.y = _wander_yaw

	collision_layer = 8
	collision_mask = 1
	add_to_group("wildlife")
	add_to_group("damageable")
	if species == "alligator":
		hp = 115.0
		add_to_group("hostile_wildlife")
	elif species == "flamingo":
		hp = 30.0
	else:
		hp = 80.0
		collision_layer = 0
		collision_mask = 0

	_build_species_mesh()
	AssetLibrary.apply_visibility_range(_visual_root, 125.0)


func _build_species_mesh() -> void:
	_visual_root = Node3D.new()
	add_child(_visual_root)

	if species != "dolphin":
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(0.85, 0.55, 2.45) if species == "alligator" else Vector3(0.55, 1.35, 0.55)
		cs.shape = bs
		cs.position = Vector3(0.0, bs.size.y * 0.5, 0.0)
		add_child(cs)

	match species:
		"alligator":
			var scale_dark := _mat(Color(0.16, 0.24, 0.15), 0.72, 0.08)
			var belly_tan := _mat(Color(0.46, 0.48, 0.34), 0.82)
			var eye_amber := _mat(Color(0.95, 0.82, 0.16), 0.2, 0.0, Color(0.92, 0.78, 0.12), 1.4)
			var tooth_white := _mat(Color(0.94, 0.92, 0.86), 0.4)
			# 宽扁重甲躯干 + 背部骨质鳞脊
			_sphere(_visual_root, Vector3(0.0, 0.26, 0.0), Vector3(0.42, 0.20, 0.92), scale_dark)
			_sphere(_visual_root, Vector3(0.0, 0.16, 0.0), Vector3(0.36, 0.10, 0.84), belly_tan)
			for sc_i: int in range(-3, 4):
				_sphere(_visual_root, Vector3(-0.11, 0.44, float(sc_i) * 0.22), Vector3(0.055, 0.055, 0.085), scale_dark)
				_sphere(_visual_root, Vector3(0.11, 0.44, float(sc_i) * 0.22), Vector3(0.055, 0.055, 0.085), scale_dark)
			# 四肢短粗爬行鳄爪
			for lx: float in [-0.42, 0.42]:
				for lz: float in [-0.52, 0.52]:
					_sphere(_visual_root, Vector3(lx, 0.15, lz), Vector3(0.14, 0.11, 0.18), scale_dark)
			# 可张合长吻鳄颌与锯齿利牙 (-Z 前方)
			_sphere(_visual_root, Vector3(0.0, 0.20, -1.16), Vector3(0.24, 0.07, 0.44), belly_tan)
			_jaw_upper = Node3D.new()
			_jaw_upper.position = Vector3(0.0, 0.26, -0.78)
			_visual_root.add_child(_jaw_upper)
			_sphere(_jaw_upper, Vector3(0.0, 0.04, -0.38), Vector3(0.25, 0.085, 0.46), scale_dark)
			for ex: float in [-0.14, 0.14]:
				_sphere(_jaw_upper, Vector3(ex, 0.13, -0.10), Vector3(0.055, 0.055, 0.065), eye_amber)
				for tz: float in [-0.24, -0.44, -0.64]:
					_sphere(_jaw_upper, Vector3(ex * 1.35, -0.03, tz), Vector3(0.018, 0.038, 0.018), tooth_white)
			# 摆动有力的锯齿长鳄尾 (+Z 后方)
			_tail_pivot = Node3D.new()
			_tail_pivot.position = Vector3(0.0, 0.24, 0.82)
			_visual_root.add_child(_tail_pivot)
			_sphere(_tail_pivot, Vector3(0.0, 0.0, 0.58), Vector3(0.24, 0.15, 0.68), scale_dark)
			_sphere(_tail_pivot, Vector3(0.0, 0.0, 1.28), Vector3(0.11, 0.10, 0.48), scale_dark)

		"flamingo":
			var coral_pink := _mat(Color(1.0, 0.38, 0.62), 0.58, 0.02, Color(1.0, 0.32, 0.58), 0.35)
			var wing_tip := _mat(Color(0.10, 0.10, 0.12), 0.65)
			var leg_mat := _mat(Color(0.92, 0.48, 0.56), 0.55)
			# 修长涉水双腿
			for lx: float in [-0.07, 0.07]:
				_cyl(_visual_root, Vector3(lx, 0.42, 0.0), 0.016, 0.84, leg_mat)
			# 粉红羽毛躯干 + 双侧可振翅羽翼
			_sphere(_visual_root, Vector3(0.0, 0.88, 0.04), Vector3(0.19, 0.17, 0.28), coral_pink)
			_wing_left = Node3D.new()
			_wing_left.position = Vector3(-0.16, 0.92, 0.02)
			_visual_root.add_child(_wing_left)
			_sphere(_wing_left, Vector3(-0.22, 0.0, 0.02), Vector3(0.26, 0.03, 0.16), coral_pink)
			_sphere(_wing_left, Vector3(-0.42, 0.0, 0.04), Vector3(0.12, 0.025, 0.12), wing_tip)

			_wing_right = Node3D.new()
			_wing_right.position = Vector3(0.16, 0.92, 0.02)
			_visual_root.add_child(_wing_right)
			_sphere(_wing_right, Vector3(0.22, 0.0, 0.02), Vector3(0.26, 0.03, 0.16), coral_pink)
			_sphere(_wing_right, Vector3(0.42, 0.0, 0.04), Vector3(0.12, 0.025, 0.12), wing_tip)

			# 优雅 S 形修长脖颈与弯钩黑尖鸟喙
			_neck_pivot = Node3D.new()
			_neck_pivot.position = Vector3(0.0, 0.98, -0.18)
			_visual_root.add_child(_neck_pivot)
			var neck_rod := _cyl(_neck_pivot, Vector3(0.0, 0.24, -0.06), 0.032, 0.52, coral_pink)
			neck_rod.rotation_degrees.x = 14.0
			_sphere(_neck_pivot, Vector3(0.0, 0.50, -0.13), Vector3(0.075, 0.070, 0.095), coral_pink)
			var beak := _sphere(_neck_pivot, Vector3(0.0, 0.46, -0.25), Vector3(0.032, 0.045, 0.095), wing_tip)
			beak.rotation_degrees.x = 28.0

		"dolphin":
			var blue_silver := _mat(Color(0.32, 0.52, 0.68), 0.22, 0.35)
			var belly_white := _mat(Color(0.88, 0.93, 0.97), 0.28, 0.15)
			_sphere(_visual_root, Vector3(0.0, 0.0, 0.0), Vector3(0.30, 0.28, 1.15), blue_silver)
			_sphere(_visual_root, Vector3(0.0, -0.08, -0.05), Vector3(0.24, 0.18, 0.98), belly_white)
			_sphere(_visual_root, Vector3(0.0, -0.04, -1.20), Vector3(0.10, 0.08, 0.32), blue_silver)
			var dorsal := _sphere(_visual_root, Vector3(0.0, 0.34, 0.10), Vector3(0.04, 0.24, 0.22), blue_silver)
			dorsal.rotation_degrees.x = -26.0
			_tail_pivot = Node3D.new()
			_tail_pivot.position = Vector3(0.0, 0.0, 1.05)
			_visual_root.add_child(_tail_pivot)
			_sphere(_tail_pivot, Vector3(0.0, 0.0, 0.22), Vector3(0.38, 0.04, 0.18), blue_silver)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_anim_phase += delta * 5.2
	if _attack_cd > 0.0:
		_attack_cd = maxf(0.0, _attack_cd - delta)

	var p: Node3D = GameState.player as Node3D
	var dist_p: float = global_position.distance_to(p.global_position) if (p != null and is_instance_valid(p)) else 999.0
	if dist_p > 130.0:
		return

	match species:
		"alligator":
			_process_alligator(delta, p, dist_p)
		"flamingo":
			_process_flamingo(delta, p, dist_p)
		"dolphin":
			_process_dolphin(delta)


func _process_alligator(delta: float, p: Node3D, dist_p: float) -> void:
	var spd: float = 0.85
	var jaw_open: float = 0.06 + maxf(0.0, sin(_anim_phase * 0.35)) * 0.12
	if p != null and dist_p < 15.5:
		var pl_ctrl: PlayerController = p as PlayerController
		var target_pos: Vector3 = p.global_position
		if pl_ctrl == null or pl_ctrl.current_vehicle == null:
			var to_p: Vector3 = target_pos - global_position
			to_p.y = 0.0
			if to_p.length() > 0.35:
				_wander_yaw = lerp_angle(_wander_yaw, atan2(-to_p.x, -to_p.z), clampf(delta * 5.5, 0.0, 1.0))
			spd = 4.65
			jaw_open = 0.52
			if dist_p < 2.55 and _attack_cd <= 0.0:
				_attack_cd = 1.45
				jaw_open = 0.85
				if p.has_method("apply_damage"):
					p.call("apply_damage", 18.0, global_position, self)
				GameState.push_feed("大沼泽地生态警报", "短吻鳄猛烈扑咬！快用随身枪械反击或跳上气垫船！", Color(0.46, 0.96, 0.42))
	else:
		if sin(_anim_phase * 0.22) > 0.65:
			_wander_yaw += delta * 0.45
		if global_position.distance_to(_home_pos) > 26.0:
			var back: Vector3 = _home_pos - global_position
			_wander_yaw = lerp_angle(_wander_yaw, atan2(-back.x, -back.z), clampf(delta * 3.0, 0.0, 1.0))

	rotation.y = _wander_yaw
	var fwd := Vector3(-sin(_wander_yaw), 0.0, -cos(_wander_yaw))
	velocity.x = fwd.x * spd
	velocity.z = fwd.z * spd

	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var gq := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 3.0, 0.0), global_position + Vector3(0.0, -3.0, 0.0), 1)
	var ghit: Dictionary = space.intersect_ray(gq)
	var target_y: float = -0.36
	if not ghit.is_empty() and float(ghit["position"].y) > -0.36:
		target_y = float(ghit["position"].y)
	velocity.y = (target_y - global_position.y) * 8.0
	move_and_slide()

	if _jaw_upper != null:
		_jaw_upper.rotation.x = lerpf(_jaw_upper.rotation.x, jaw_open, clampf(delta * 10.0, 0.0, 1.0))
	if _tail_pivot != null:
		_tail_pivot.rotation.y = sin(_anim_phase * (2.2 if spd > 2.0 else 0.8)) * 0.28


func _process_flamingo(delta: float, _p: Node3D, dist_p: float) -> void:
	if _state != "flee_fly" and dist_p < 13.5:
		_state = "flee_fly"
		_wander_yaw += randf_range(-0.6, 0.6)

	if _state == "flee_fly":
		rotation.y = _wander_yaw
		var fwd := Vector3(-sin(_wander_yaw), 0.0, -cos(_wander_yaw))
		global_position += fwd * (11.5 * delta) + Vector3(0.0, 3.8 * delta, 0.0)
		var flap: float = sin(_anim_phase * 4.2) * 0.68
		if _wing_left != null:
			_wing_left.rotation.z = flap
		if _wing_right != null:
			_wing_right.rotation.z = -flap
		if _neck_pivot != null:
			_neck_pivot.rotation.x = 0.55
		if global_position.y > 42.0:
			_state = "idle"
			global_position = _home_pos
			if _wing_left != null:
				_wing_left.rotation.z = 0.0
			if _wing_right != null:
				_wing_right.rotation.z = 0.0
	else:
		if _neck_pivot != null:
			# 涉水优雅低头觅食动作
			var dip: float = clampf(sin(_anim_phase * 0.42) * 1.4, -0.15, 0.95)
			_neck_pivot.rotation.x = dip


func _process_dolphin(delta: float) -> void:
	_wander_yaw += delta * 0.24
	rotation.y = _wander_yaw
	var fwd := Vector3(-sin(_wander_yaw), 0.0, -cos(_wander_yaw))
	global_position.x = _home_pos.x + cos(_wander_yaw) * 24.0
	global_position.z = _home_pos.z + sin(_wander_yaw) * 24.0
	# 周期性跃出海面形成优美抛物线！
	var cycle: float = fmod(_anim_phase * 0.36, TAU)
	var leap: float = sin(cycle)
	if leap > 0.15:
		var h: float = (leap - 0.15) * 2.65
		global_position.y = -0.35 + h
		_visual_root.rotation.x = cos(cycle) * -0.58
	else:
		global_position.y = -0.52 + sin(_anim_phase) * 0.08
		_visual_root.rotation.x = 0.0
	if _tail_pivot != null:
		_tail_pivot.rotation.x = sin(_anim_phase * 2.6) * 0.32
	var look_dir: Vector3 = Vector3(-sin(_wander_yaw + 1.57), 0.0, -cos(_wander_yaw + 1.57))
	if look_dir.length() > 0.1:
		rotation.y = atan2(-fwd.z, fwd.x)


func on_nearby_gunshot(shot_pos: Vector3) -> void:
	if is_dead:
		return
	if species == "flamingo" and global_position.distance_to(shot_pos) < 48.0:
		_state = "flee_fly"


func apply_damage(amount: float, _hit_pos: Vector3 = Vector3.ZERO, attacker: Node = null) -> void:
	if is_dead or species == "dolphin":
		return
	hp -= amount
	var from_player: bool = (attacker == GameState.player or attacker == GameState.partner_actor)
	if from_player:
		GameState.hitmarker_triggered.emit(hp <= 0.0)
	if hp <= 0.0:
		is_dead = true
		collision_layer = 0
		_visual_root.rotation_degrees.z = 165.0
		_visual_root.position.y = 0.18
		if species == "alligator" and from_player:
			GameState.add_cash(120, "猎获大沼泽地巨型短吻鳄皮")
			GameState.push_social_post("VCN 罪恶都市晚间新闻", "Vice City 1986", "奇闻：一名身穿夏威夷衬衫的男子徒步制服了一条闯入海湾岸边的三米长短吻鳄！", "1986")
		var tw: Tween = create_tween()
		tw.tween_interval(14.0)
		tw.tween_callback(queue_free)


func _sphere(parent: Node3D, pos: Vector3, half_ext: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	sm.radial_segments = 14
	sm.rings = 8
	mi.mesh = sm
	mi.scale = half_ext
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _cyl(parent: Node3D, pos: Vector3, r: float, h: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = 10
	mi.mesh = cm
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _mat(col: Color, rough: float = 0.65, metal: float = 0.05, emis: Color = Color.BLACK, emis_e: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if emis_e > 0.0:
		m.emission_enabled = true
		m.emission = emis
		m.emission_energy_multiplier = emis_e
	return m

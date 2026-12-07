extends CharacterBody3D
class_name PartnerActor
## 《罪恶都市 (1986)》任务限定拍档控制器（兰斯·万斯 Lance Vance —— 白色休闲西装、并肩作战、副驾协同射击与剧情台词）

var partner_id: String = "lance"
var visuals: CharacterVisuals = null
var _speech_label: Label3D = null
var _speech_timer: float = 0.0
var _fire_cd: float = 0.6
var _bark_cd: float = 6.0
var _riding_vehicle: VehicleActor = null
var _was_on_floor_p: bool = true
var _prev_vy_p: float = 0.0


func _ready() -> void:
	GameState.partner_actor = self
	collision_layer = 8
	collision_mask = 1 | 4 | 8 | 16
	add_to_group("player_allies")

	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.74
	cs.shape = cap
	cs.position = Vector3(0.0, 0.87, 0.0)
	add_child(cs)

	visuals = CharacterVisuals.new()
	visuals.name = "PartnerVisuals"
	add_child(visuals)
	refresh_partner_identity()
	var active_now: bool = GameState.is_partner_active()
	visible = active_now
	collision_layer = 8 if active_now else 0


func refresh_partner_identity() -> void:
	partner_id = GameState.get_partner_id()
	var prof: Dictionary = GameState.get_partner_profile()
	if visuals != null:
		visuals.setup_style(partner_id, 2027, int(prof["outfit_idx"]))
		visuals.set_loadout_visuals("fists", String(prof["long_gun_id"]), String(prof["sidearm_id"]))


func say_callout(text: String, col: Color = Color(0.45, 0.94, 1.0), dur: float = 2.6) -> void:
	if _speech_label == null or not is_instance_valid(_speech_label):
		_speech_label = Label3D.new()
		_speech_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_speech_label.shaded = false
		_speech_label.pixel_size = 0.0042
		_speech_label.font_size = 40
		_speech_label.outline_size = 13
		_speech_label.outline_modulate = Color(0.03, 0.03, 0.07, 0.98)
		_speech_label.position = Vector3(0.0, 2.22, 0.0)
		add_child(_speech_label)
	_speech_label.text = text
	_speech_label.modulate = col
	_speech_label.visible = true
	_speech_timer = dur


func arrive_near_player(callout_text: String = "") -> void:
	var p: CharacterBody3D = GameState.player
	if p == null or not is_instance_valid(p):
		return
	var p_veh: VehicleActor = p.get("current_vehicle") as VehicleActor
	if p_veh == null or not is_instance_valid(p_veh):
		var p_yaw: float = float(p.call("get_camera_yaw")) if p.has_method("get_camera_yaw") else p.rotation.y
		var basis_p := Basis(Vector3.UP, p_yaw)
		global_position = p.global_position + basis_p * Vector3(2.1, 0.0, 0.6) + Vector3(0.0, 0.25, 0.0)
		velocity = Vector3.ZERO
		if visuals != null:
			visuals.position = Vector3.ZERO
			visuals.rotation = Vector3(0.0, p_yaw, 0.0)
			visuals.set_seated_scale(1.0)
	if callout_text != "":
		say_callout(callout_text, Color(0.45, 0.94, 1.0), 3.0)


func _physics_process(delta: float) -> void:
	if _speech_timer > 0.0:
		_speech_timer -= delta
		if _speech_timer <= 0.0 and _speech_label != null and is_instance_valid(_speech_label):
			_speech_label.visible = false
	if _fire_cd > 0.0:
		_fire_cd -= delta
	if _bark_cd > 0.0:
		_bark_cd -= delta

	if not GameState.is_partner_active():
		_riding_vehicle = null
		visible = false
		collision_layer = 0
		velocity = Vector3.ZERO
		if _speech_label != null and is_instance_valid(_speech_label):
			_speech_label.visible = false
		if visuals != null:
			visuals.position = Vector3.ZERO
			visuals.set_seated_scale(1.0)
		return

	var p: CharacterBody3D = GameState.player
	if p == null or not is_instance_valid(p) or bool(p.get("is_wasted")):
		return

	var prof: Dictionary = GameState.get_partner_profile()
	var p_veh: VehicleActor = p.get("current_vehicle") as VehicleActor

	# 1. 玩家在车/船/直升机上：拍档自动坐进右侧副驾驶，封闭硬顶车藏于深色座舱内防穿模，敞篷/快艇/气垫船则贴合座椅面向前方
	if p_veh != null and is_instance_valid(p_veh) and not p_veh.is_destroyed:
		if _riding_vehicle != p_veh:
			_riding_vehicle = p_veh
			if p_veh.domain == "land" and p_veh.has_method("pulse_door_open"):
				p_veh.call("pulse_door_open", 1)
		collision_layer = 0
		velocity = Vector3.ZERO
		var open_cockpit: bool = p_veh.has_method("has_open_cockpit") and bool(p_veh.call("has_open_cockpit"))
		var fp_hide: bool = p.has_method("is_in_first_person_vehicle") and bool(p.call("is_in_first_person_vehicle"))
		visible = open_cockpit and not fp_hide

		var seat_info: Dictionary = p_veh.call("get_seat_local_pose", true) if p_veh.has_method("get_seat_local_pose") else {"pos": Vector3(0.42, 0.50, 0.20), "scale": 0.82}
		var seat_local: Vector3 = seat_info["pos"]
		var seat_scale: float = float(seat_info["scale"])
		var ref_xf: Transform3D = p_veh.visual_root.global_transform if (p_veh.visual_root != null and is_instance_valid(p_veh.visual_root)) else p_veh.global_transform
		global_position = ref_xf * seat_local
		visuals.global_transform = Transform3D(ref_xf.basis.orthonormalized(), global_position)
		visuals.set_seated_scale(seat_scale)
		visuals.set_seated_recline(float(seat_info.get("recline", 14.0)))

		var enemy: Node3D = _find_hostile_target(48.0)
		var driveby_active: bool = (enemy != null) and p_veh.domain != "air"
		var sidearm_id: String = String(prof["sidearm_id"])
		visuals.set_loadout_visuals(sidearm_id if driveby_active else "fists", String(prof["long_gun_id"]), sidearm_id)
		var p_spd_norm: float = clampf(absf(p_veh.current_speed) / maxf(12.0, p_veh.max_speed), 0.0, 1.0)
		var db_yaw_p: float = -0.85
		var db_pitch_p: float = 0.0
		if driveby_active and enemy != null and is_instance_valid(enemy):
			var to_en_p: Vector3 = (enemy.global_position + Vector3(0.0, 1.05, 0.0)) - (global_position + Vector3(0.0, 0.72, 0.0))
			var local_en: Vector3 = ref_xf.basis.orthonormalized().transposed() * to_en_p
			db_yaw_p = atan2(-local_en.x, -local_en.z)
			db_pitch_p = clampf(atan2(local_en.y, maxf(0.8, Vector2(local_en.x, local_en.z).length())), -0.45, 0.45)
		visuals.set_vehicle_drive_state(p_spd_norm, p_veh.steer_input, p_veh.current_speed < -0.65, db_yaw_p, driveby_active)
		visuals.animate(delta, 0.0, driveby_active, db_pitch_p, p_veh.steer_input, 0.0, false, "passenger_driveby" if driveby_active else "sitting_passenger")
		if driveby_active:
			var muzzle_world: Vector3 = visuals.get_muzzle_global_pos()
			_shoot_at_enemy(enemy, sidearm_id, muzzle_world)
		return

	# 刚随玩家一同下车
	if _riding_vehicle != null:
		var prev_v: VehicleActor = _riding_vehicle
		_riding_vehicle = null
		if is_instance_valid(prev_v):
			if prev_v.domain == "land" and prev_v.has_method("pulse_door_open"):
				prev_v.call("pulse_door_open", 1)
			var was_bike_p: bool = prev_v.has_method("is_motorcycle") and bool(prev_v.call("is_motorcycle"))
			global_position = prev_v.global_position + prev_v.global_transform.basis.x * 2.25 + Vector3(0.0, 0.35, 0.0)
			visuals.position = Vector3.ZERO
			visuals.rotation = Vector3(0.0, prev_v.rotation.y, 0.0)
			visuals.set_seated_scale(1.0)
			visuals.trigger_vehicle_exit(was_bike_p, 1.0)
		else:
			visuals.position = Vector3.ZERO
			visuals.rotation = Vector3.ZERO
			visuals.set_seated_scale(1.0)

	visible = true
	collision_layer = 8

	# 若与玩家距离过远（如玩家跳伞/传送），平滑跟进到街角附近
	var dist_p: float = global_position.distance_to(p.global_position)
	if dist_p > 42.0:
		var p_right := Basis(Vector3.UP, p.rotation.y).x
		global_position = p.global_position + p_right * 2.1 + Vector3(0.0, 0.35, 1.4)
		velocity = Vector3.ZERO

	var p_swimming: bool = bool(p.get("is_swimming"))
	var p_crouching: bool = bool(p.get("is_crouching"))
	var target_enemy: Node3D = _find_hostile_target(38.0)
	var in_combat: bool = (target_enemy != null) or (p.has_method("is_reticle_visible") and bool(p.call("is_reticle_visible")) and GameState.wanted_level > 0)

	# 跟随目标点：位于玩家右翼身侧偏后，任务中清晰可见且交战时拉开侧翼掩护位
	var p_yaw: float = float(p.call("get_camera_yaw")) if p.has_method("get_camera_yaw") else p.rotation.y
	var basis_p := Basis(Vector3.UP, p_yaw)
	var follow_offset: Vector3 = basis_p * Vector3(1.85 if not in_combat else 2.75, 0.0, 0.65)
	var goal_pos: Vector3 = p.global_position + follow_offset
	var to_goal := Vector3(goal_pos.x - global_position.x, 0.0, goal_pos.z - global_position.z)
	var goal_dist: float = to_goal.length()

	var desired_vel := Vector3.ZERO
	if goal_dist > 0.75:
		var spd: float = 6.35 if goal_dist > 6.0 else (4.25 if goal_dist > 2.4 else 2.15)
		if p_crouching and goal_dist < 4.5:
			spd = 2.35
		desired_vel = to_goal.normalized() * spd

	var in_water: bool = p_swimming or (global_position.y < -0.95 and GameState.is_water_xz(global_position.x, global_position.z))
	velocity.x = lerpf(velocity.x, desired_vel.x, clampf(delta * 9.0, 0.0, 1.0))
	velocity.z = lerpf(velocity.z, desired_vel.z, clampf(delta * 9.0, 0.0, 1.0))
	if in_water:
		velocity.y = (-1.10 - global_position.y) * 9.0
	elif is_on_floor():
		velocity.y = -0.4
	else:
		velocity.y -= 17.5 * delta

	var pre_vy_p: float = velocity.y
	move_and_slide()
	var on_floor_p: bool = is_on_floor()
	if not _was_on_floor_p and on_floor_p and not in_water:
		var imp_p: float = maxf(absf(pre_vy_p), absf(_prev_vy_p))
		if imp_p >= 2.5:
			visuals.trigger_landing(imp_p)
	_was_on_floor_p = on_floor_p
	_prev_vy_p = velocity.y
	visuals.set_airborne_state(not on_floor_p and not in_water, velocity.y, false)

	var gun_to_use: String = "fists"
	var aiming_vis: bool = false
	var aim_pitch_p: float = 0.0
	var prev_p_yaw: float = visuals.rotation.y
	if target_enemy != null and not in_water:
		gun_to_use = String(prof["long_gun_id"])
		aiming_vis = true
		var to_e: Vector3 = target_enemy.global_position - global_position
		var horiz_e: float = maxf(0.8, Vector2(to_e.x, to_e.z).length())
		aim_pitch_p = clampf(atan2((target_enemy.global_position.y + 1.05) - (global_position.y + 1.38), horiz_e), -0.55, 0.55)
		if Vector2(to_e.x, to_e.z).length() > 0.2:
			visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-to_e.x, -to_e.z), delta * 12.0)
	else:
		var h_spd: float = Vector2(velocity.x, velocity.z).length()
		if h_spd > 0.15:
			visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-velocity.x, -velocity.z), delta * 10.0)

	visuals.set_loadout_visuals(gun_to_use, String(prof["long_gun_id"]), String(prof["sidearm_id"]))
	var move_spd: float = Vector2(velocity.x, velocity.z).length()
	var yaw_rate_p: float = wrapf(visuals.rotation.y - prev_p_yaw, -PI, PI) / maxf(delta, 0.001)
	var bank_p: float = 0.0 if aiming_vis else clampf(-yaw_rate_p * clampf(move_spd / 5.5, 0.0, 1.0) * 0.028, -0.12, 0.12)
	var lean_p: float = -0.075 if (move_spd > 4.6 and not aiming_vis) else (-0.025 if (move_spd > 2.2 and not aiming_vis) else 0.0)
	visuals.animate(delta, move_spd, aiming_vis, aim_pitch_p, bank_p, lean_p, in_water, "", p_crouching and not in_water, false)
	if aiming_vis and target_enemy != null:
		visuals.snap_combat_aim(aim_pitch_p, p_crouching and not in_water, false)
		_shoot_at_enemy(target_enemy, gun_to_use, visuals.get_muzzle_global_pos())


func _find_hostile_target(max_dist: float) -> Node3D:
	var best: Node3D = null
	var best_d: float = max_dist
	var tree: SceneTree = get_tree()
	if tree == null:
		return null

	if GameState.wanted_level > 0:
		for cop: Node in tree.get_nodes_in_group("police_units"):
			if cop is Node3D and is_instance_valid(cop) and not bool(cop.get("is_dead")):
				var d: float = global_position.distance_to((cop as Node3D).global_position)
				if d < best_d:
					best_d = d
					best = cop as Node3D

	for en: Node in tree.get_nodes_in_group("enemies"):
		if en is Node3D and is_instance_valid(en) and not bool(en.get("is_dead")):
			var st: String = String(en.get("ai_state")) if "ai_state" in en else "combat"
			if st == "combat":
				var d2: float = global_position.distance_to((en as Node3D).global_position)
				if d2 < best_d:
					best_d = d2
					best = en as Node3D

	# 遇野生危险生物靠近时拍档也会开枪保护玩家
	for wl: Node in tree.get_nodes_in_group("hostile_wildlife"):
		if wl is Node3D and is_instance_valid(wl) and not bool(wl.get("is_dead")):
			var d3: float = global_position.distance_to((wl as Node3D).global_position)
			if d3 < minf(best_d, 20.0):
				best_d = d3
				best = wl as Node3D
	return best


func _shoot_at_enemy(enemy: Node3D, weapon_id: String, muzzle_pos: Vector3) -> void:
	if _fire_cd > 0.0 or enemy == null or not is_instance_valid(enemy):
		return
	var wcfg: Dictionary = WeaponSystem.get_by_id(weapon_id if weapon_id != "rpg" else "carbine")
	_fire_cd = maxf(0.26, float(wcfg["fire_rate"]) * 2.4)

	if _bark_cd <= 0.0:
		_bark_cd = randf_range(7.5, 12.0)
		var lines: Array[String] = ["来跳兰斯·万斯之舞吧！", "汤米，我从侧翼火力压制他们！", "交给我掩护，快把他们全摆平！"]
		say_callout(lines[randi() % lines.size()], Color(0.32, 0.94, 1.0), 2.5)

	var aim_p: Vector3 = enemy.global_position + Vector3(randf_range(-0.32, 0.32), 1.05, randf_range(-0.32, 0.32))
	var shot_dir: Vector3 = (aim_p - muzzle_pos).normalized() if aim_p.distance_to(muzzle_pos) > 0.25 else visuals.get_muzzle_forward()
	var wid_p: String = String(wcfg["id"])
	visuals.trigger_fire_recoil(wid_p)
	WeaponSystem.spawn_muzzle_flash(get_parent(), muzzle_pos, shot_dir, wid_p)
	WeaponSystem.spawn_shell_casing(get_parent(), visuals.get_breech_global_pos(), visuals.get_weapon_right_dir(), wid_p)
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var ex: Array[RID] = [get_rid()]
	if _riding_vehicle != null and is_instance_valid(_riding_vehicle):
		ex.append(_riding_vehicle.get_rid())
	var chest_p: Vector3 = global_position + Vector3(0.0, 1.28, 0.0)
	var pw_q := PhysicsRayQueryParameters3D.create(chest_p, muzzle_pos, 1 | 4 | 16)
	pw_q.exclude = ex
	pw_q.hit_from_inside = true
	pw_q.hit_back_faces = true
	var ray_orig_p: Vector3 = chest_p if not space.intersect_ray(pw_q).is_empty() else muzzle_pos
	var q := PhysicsRayQueryParameters3D.create(ray_orig_p, aim_p, 1 | 4 | 8 | 16)
	q.exclude = ex
	q.hit_from_inside = true
	q.hit_back_faces = true
	var hit: Dictionary = space.intersect_ray(q)
	var end_p: Vector3 = aim_p
	if not hit.is_empty():
		end_p = hit["position"]
		var col: Object = hit["collider"]
		var hit_n: Vector3 = hit.get("normal", -shot_dir)
		WeaponSystem.spawn_surface_impact(get_parent(), end_p, hit_n, "flesh" if col is NpcActor else ("metal" if col is VehicleActor else "concrete"))
		if col != null and col.has_method("apply_damage"):
			col.call("apply_damage", float(wcfg["damage"]) * 0.72, end_p, self)
	WeaponSystem.spawn_tracer(get_parent(), muzzle_pos + shot_dir * 0.08, end_p, Color(1.0, 0.90, 0.52), 225.0)
	AudioManager.play_sfx(String(wcfg["sfx"]), -9.5, randf_range(0.95, 1.08))

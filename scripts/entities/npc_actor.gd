extends CharacterBody3D
class_name NpcActor
## 1986 罪恶都市街头市民、七大帮派（古巴帮/海地帮/鲨鱼帮/飞车党/迪亚兹/维尔切蒂/福雷利）、店员与 VCPD/SWAT/FBI/美军 AI

var role: String = "civ" # civ, gang, police, swat, clerk
var faction: String = "civ"
var mission_tag: String = ""
var max_hp: float = 100.0
var hp: float = 100.0
var is_dead: bool = false

var visuals: CharacterVisuals = null
var ai_state: String = "wander" # wander, flee, combat, clerk_idle, clerk_hands_up
var _wander_yaw: float = 0.0
var _state_timer: float = 2.0
var _fire_timer: float = 0.8
var _strafe_sign: float = 1.0
var _leg_cripple_timer: float = 0.0

var _ped_route_ready: bool = false
var _walk_axis: String = "ns"
var _avenue_coord: float = 280.0
var _sidewalk_side: float = 1.0
var _walk_dir: float = 1.0
var _personal_offset: float = 0.0
var _crossing_active: bool = false
var _crossing_junction: float = 0.0
var _crossing_target_end: float = 0.0
var _waiting_at_light: bool = false
var _wait_facing_yaw: float = 0.0
var _wall_block_timer: float = 0.0

var _speech_label: Label3D = null
var _speech_timer: float = 0.0
var _bark_timer: float = 0.0
var _call_timer: float = 0.0
var _last_countdown_shown: int = -1
var _call_crime_reason: String = "肇事逃逸"
var _call_min_stars: int = 1
var _call_heat_amount: float = 36.0
var _call_is_violent: bool = false
var _hothead_brawler: bool = false
var _melee_cd: float = 0.0
var _argue_elapsed: float = 0.0
var _greet_stage: int = 0
var _police_warn_timer: float = 0.0
var _police_warn_shout_cd: float = 0.0
var _police_arrest_timer: float = 0.0
var _police_provoke_count: int = 0
var _last_hit_from_vehicle: bool = false
var _in_melee_hit: bool = false
var _force_melee_knockdown: bool = false
var _knockdown_timer: float = 0.0
var _veh_hit_cd: float = 0.0
var _walk_speed_mult: float = 1.0
var _dodge_timer: float = 0.0
var _dodge_vel: Vector3 = Vector3.ZERO
var _bump_cd: float = 0.0
var _aim_panic_cd: float = 0.0
var _horn_react_cd: float = 0.0
var _npc_mag_ammo: int = 8
var _npc_mag_max: int = 8
var _npc_reload_timer: float = 0.0
var _npc_reload_max: float = 1.35
var _tactical_crouch: bool = false
var _combat_aim_pitch: float = 0.0
var _npc_melee_combo: int = 0
var _npc_turn_bank: float = 0.0
var _npc_was_on_floor: bool = true
var _npc_prev_vy: float = 0.0
var _ped_cower_timer: float = 0.0
var _flee_origin: Vector3 = Vector3.ZERO
var _combat_bark_cd: float = 0.0
var _combat_los_ok: bool = false
var _combat_los_cd: float = 0.0
var _combat_flank_dir: Vector3 = Vector3.ZERO
var _idle_stop_timer: float = 0.0
var _idle_pause_cd: float = 12.0
var _roadblock_post: bool = false
var _roadblock_anchor: Vector3 = Vector3.ZERO
var _vc_ped_cur: int = -1
var _vc_ped_next: int = -1
var _vc_ped_cross: int = 0
var _vc_ped_stuck_t: float = 0.0


func bind_vc_ped_link(cur_id: int, next_id: int, cross_flag: int = 0) -> void:
	_vc_ped_cur = cur_id
	_vc_ped_next = next_id
	_vc_ped_cross = cross_flag


func _play_voice(event_key: String, force: bool = false) -> void:
	var is_fem: bool = visuals != null and is_instance_valid(visuals) and visuals._is_female_rig
	AudioManager.play_npc_voice(role, faction, is_fem, event_key, global_position, force)


func setup_npc(npc_role: String, seed_val: int = 0, tag: String = "") -> void:
	role = npc_role
	mission_tag = tag
	collision_layer = 8
	collision_mask = 1 | 2 | 4 | 8 | 16
	add_to_group("npcs")
	add_to_group("damageable")
	if role == "gang":
		faction = PedFactionData.pick_district_faction(GameState.current_district, GameState.is_property_owned("vercetti_estate"))
		if not (faction in ["cubans", "haitians", "sharks", "bikers", "diaz_cartel", "vercetti_gang", "forelli"]):
			faction = "sharks"
		add_to_group("enemies")
	elif role == "police":
		faction = "vice_squad" if GameState.wanted_level == 3 else "police"
		add_to_group("police_units")
	elif role == "swat":
		faction = "army" if GameState.wanted_level >= 6 else ("fbi" if GameState.wanted_level == 5 else "swat")
		add_to_group("police_units")
	elif role == "clerk":
		faction = "civ"
	else:
		faction = PedFactionData.pick_district_faction(GameState.current_district, GameState.is_property_owned("vercetti_estate"))
	var f_spec: Dictionary = PedFactionData.get_faction(faction)
	max_hp = float(f_spec.get("hp", 100.0)) if role != "clerk" else 100.0
	hp = max_hp

	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.72
	cs.shape = cap
	cs.position = Vector3(0.0, 0.86, 0.0)
	add_child(cs)

	visuals = CharacterVisuals.new()
	add_child(visuals)
	visuals.setup_style(role, seed_val)
	AssetLibrary.apply_visibility_range(visuals, 108.0)
	if role == "gang":
		var g_wep: String = "carbine" if (seed_val % 5 == 0) else ("smg" if (seed_val % 2 == 0) else "pistol")
		visuals.set_visible_weapon(g_wep)
		_npc_mag_max = 16 if g_wep in ["smg", "carbine"] else 8
		_npc_mag_ammo = _npc_mag_max
		ai_state = "combat" if tag != "" else "wander"
	elif role == "police":
		var p_wep: String = "shotgun" if (seed_val % 4 == 0 and GameState.wanted_level >= 3) else "pistol"
		visuals.set_visible_weapon(p_wep)
		_npc_mag_max = 6 if p_wep == "shotgun" else 9
		_npc_mag_ammo = _npc_mag_max
		_tactical_crouch = (absi(seed_val) % 3 == 0)
		ai_state = "combat" if GameState.wanted_level > 0 else "wander"
	elif role == "swat":
		visuals.set_visible_weapon("carbine")
		_npc_mag_max = 18
		_npc_mag_ammo = _npc_mag_max
		_tactical_crouch = (absi(seed_val) % 2 == 0)
		ai_state = "combat" if GameState.wanted_level > 0 else "wander"
	elif role == "clerk":
		visuals.set_visible_weapon("fists")
		ai_state = "clerk_idle"

	_wander_yaw = randf() * TAU
	_strafe_sign = 1.0 if (seed_val % 2 == 0) else -1.0
	_fire_timer = randf_range(0.5, 1.4)
	_walk_dir = 1.0 if (seed_val % 2 == 0) else -1.0
	_personal_offset = clampf(float((seed_val % 5) - 2) * 0.22, -0.45, 0.45)
	_walk_speed_mult = randf_range(0.84, 1.18)
	_idle_pause_cd = randf_range(7.0, 22.0)
	_combat_bark_cd = randf_range(0.6, 2.4)


func _physics_process(delta: float) -> void:
	if is_dead:
		var floor_hit: bool = is_on_floor()
		var drag: float = 11.5 if floor_hit else 2.2
		velocity.x = move_toward(velocity.x, 0.0, delta * drag)
		velocity.z = move_toward(velocity.z, 0.0, delta * drag)
		if not floor_hit:
			velocity.y -= 23.0 * delta
		elif velocity.y < -2.2:
			velocity.y = -velocity.y * 0.26
		else:
			velocity.y = -0.3
		move_and_slide()
		if visuals != null and is_instance_valid(visuals):
			visuals.update_ragdoll(delta, velocity, is_on_floor())
		return

	_state_timer -= delta
	if _veh_hit_cd > 0.0:
		_veh_hit_cd = maxf(0.0, _veh_hit_cd - delta)
	if _bump_cd > 0.0:
		_bump_cd = maxf(0.0, _bump_cd - delta)
	if _aim_panic_cd > 0.0:
		_aim_panic_cd = maxf(0.0, _aim_panic_cd - delta)
	if _horn_react_cd > 0.0:
		_horn_react_cd = maxf(0.0, _horn_react_cd - delta)
	if _dodge_timer > 0.0:
		_dodge_timer = maxf(0.0, _dodge_timer - delta)
	if _ped_cower_timer > 0.0:
		_ped_cower_timer = maxf(0.0, _ped_cower_timer - delta)
	if _combat_bark_cd > 0.0:
		_combat_bark_cd = maxf(0.0, _combat_bark_cd - delta)
	if _combat_los_cd > 0.0:
		_combat_los_cd = maxf(0.0, _combat_los_cd - delta)
	if _knockdown_timer > 0.0:
		_knockdown_timer = maxf(0.0, _knockdown_timer - delta)
		var kf: bool = is_on_floor()
		var kdrag: float = 9.2 if kf else 1.4
		velocity.x = move_toward(velocity.x, 0.0, delta * kdrag)
		velocity.z = move_toward(velocity.z, 0.0, delta * kdrag)
		if not kf:
			velocity.y -= 22.0 * delta
		elif velocity.y < -2.0:
			velocity.y = -velocity.y * 0.24
		else:
			velocity.y = -0.3
		move_and_slide()
		if visuals != null and is_instance_valid(visuals):
			var still_kd: bool = visuals.update_knockdown(delta, velocity, is_on_floor())
			if not still_kd:
				_knockdown_timer = 0.0
		if _knockdown_timer <= 0.0:
			collision_layer = 8
		return
	if _leg_cripple_timer > 0.0:
		_leg_cripple_timer = maxf(0.0, _leg_cripple_timer - delta)
	if _melee_cd > 0.0:
		_melee_cd -= delta
	if _speech_timer > 0.0:
		_speech_timer -= delta
		if _speech_timer <= 0.0 and _speech_label != null and is_instance_valid(_speech_label):
			_speech_label.visible = false

	var player_ref: CharacterBody3D = GameState.player
	var dist_to_player: float = 999.0
	if player_ref != null and is_instance_valid(player_ref):
		dist_to_player = global_position.distance_to(player_ref.global_position)

	if role == "clerk":
		if player_ref != null and is_instance_valid(player_ref) and dist_to_player < 16.0:
			var to_cust: Vector3 = player_ref.global_position - global_position
			to_cust.y = 0.0
			if to_cust.length() > 0.15:
				visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-to_cust.x, -to_cust.z), delta * 8.0)
		var g_mode: String = "hands_up" if ai_state == "clerk_hands_up" else ""
		visuals.animate(delta, 0.0, false, 0.0, 0.0, 0.0, false, g_mode)
		return

	if role in ["police", "swat"]:
		if GameState.wanted_level > 0:
			ai_state = "combat"
			_police_warn_timer = 0.0
		else:
			# 0星通缉时若附近有开火帮派，街头巡警会主动出枪制止火拼（经典罪恶都市警匪街头混战生态）
			var active_gang_target: Node3D = _pick_combat_target(player_ref)
			if active_gang_target != null and active_gang_target != player_ref and active_gang_target != GameState.partner_actor:
				ai_state = "combat"
				_police_warn_timer = 0.0
			else:
				ai_state = "wander"
				_police_arrest_timer = 0.0
				_update_patrol_police_observation(delta, player_ref, dist_to_player)
	elif role == "gang" and dist_to_player < 34.0:
		ai_state = "combat"

	var desired_vel := Vector3.ZERO
	var aiming_now: bool = false
	var gesture_now: String = ""

	match ai_state:
		"flee":
			visuals.set_phone_visible(false)
			if _ped_cower_timer > 0.0:
				# 枪响/爆炸/举枪近距离威慑时先抱头蹲伏惊恐一瞬间，再发足狂奔（经典罪恶都市行人惊慌反应）
				desired_vel = Vector3.ZERO
				gesture_now = "hands_up"
				if _flee_origin.length_squared() > 0.5:
					var to_th: Vector3 = _flee_origin - global_position
					to_th.y = 0.0
					if to_th.length() > 0.2:
						visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-to_th.x, -to_th.z), delta * 10.0)
			else:
				var ref_threat: Vector3 = _flee_origin if _flee_origin.length_squared() > 0.5 else (player_ref.global_position if (player_ref != null and is_instance_valid(player_ref)) else Vector3.ZERO)
				if ref_threat.length_squared() > 0.5:
					var away: Vector3 = global_position - ref_threat
					away.y = 0.0
					if away.length() > 0.1:
						var flee_yaw: float = atan2(-away.x, -away.z)
						_wander_yaw = lerp_angle(_wander_yaw, flee_yaw, delta * 3.8)
				var flee_dir := Vector3(-sin(_wander_yaw), 0.0, -cos(_wander_yaw))
				# 遇墙平滑偏转绕行，绝不贴墙原地踏步！
				var space_f: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
				var fq := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 0.9, 0.0), global_position + Vector3(0.0, 0.9, 0.0) + flee_dir * 2.2, 1)
				if not space_f.intersect_ray(fq).is_empty():
					_wander_yaw += (1.15 if (get_instance_id() % 2 == 0) else -1.15) * delta * 6.0
					flee_dir = Vector3(-sin(_wander_yaw), 0.0, -cos(_wander_yaw))
				desired_vel = flee_dir * (4.45 + float(absi(get_instance_id()) % 5) * 0.14)
				if _state_timer <= 0.0 and dist_to_player > 38.0:
					ai_state = "wander"
					_flee_origin = Vector3.ZERO
					_ped_route_ready = false

		"driver_argue":
			gesture_now = "argue"
			_argue_elapsed += delta
			_bark_timer -= delta
			if player_ref != null and is_instance_valid(player_ref):
				var to_p_arg: Vector3 = player_ref.global_position - global_position
				to_p_arg.y = 0.0
				if to_p_arg.length() > 0.15:
					var face_arg: float = atan2(-to_p_arg.x, -to_p_arg.z)
					visuals.rotation.y = lerp_angle(visuals.rotation.y, face_arg, delta * 10.0)
					var dir_arg: Vector3 = to_p_arg.normalized()
					if dist_to_player > 3.5:
						desired_vel = dir_arg * 2.85
					elif dist_to_player < 2.2:
						desired_vel = -dir_arg * 1.45

				var player_aiming_gun: bool = player_ref.has_method("is_reticle_visible") and bool(player_ref.call("is_reticle_visible"))
				if player_aiming_gun and dist_to_player < 22.0:
					say_overhead("卧槽有枪！！别开火我这就走！", Color(1.0, 0.86, 0.32), 3.2)
					ai_state = "flee"
					_state_timer = 8.0
				elif _argue_elapsed > 1.0 and dist_to_player > 17.5:
					say_overhead("撞完车还想跑？！我这就去街角电话亭打 911！", Color(1.0, 0.36, 0.44), 3.6)
					GameState.push_feed("路怒车主", "“撞了车还想肇事逃逸？！我这就打 911 叫 VCPD！”", Color(1.0, 0.42, 0.48))
					_begin_police_call(3.2)
				elif _hothead_brawler and _argue_elapsed > 2.6 and dist_to_player < 12.0:
					say_overhead("少废话！下来单挑，今天别想走！", Color(1.0, 0.32, 0.28), 3.5)
					_play_voice("bump", true)
					ai_state = "driver_brawl"
					_state_timer = 11.0
				elif _bark_timer <= 0.0:
					_bark_timer = 2.8
					var argue_lines: Array[String] = [
						"喂！你会不会开车啊？！新提的车全刮花了！",
						"长没长眼睛？！看看我保险杠，下来赔钱！（按 H 可安抚）",
						"你驾照买来的吧？！撞完车想装没事？！",
						"搞什么鬼！知道在罪恶都市修车多贵吗？！"
					]
					var pick_l: String = argue_lines[absi(get_instance_id() + int(_argue_elapsed * 3.0)) % argue_lines.size()]
					say_overhead(pick_l, Color(1.0, 0.84, 0.26), 2.7)
					if _argue_elapsed < 0.5:
						_play_voice("crash", true)

			if _state_timer <= 0.0 and ai_state == "driver_argue":
				say_overhead("算我倒霉！下次开车给我注意点！", Color(0.92, 0.88, 0.78), 2.8)
				ai_state = "wander"
				_ped_route_ready = false

		"driver_brawl":
			gesture_now = "melee_guard"
			if player_ref != null and is_instance_valid(player_ref):
				var player_gun_out: bool = player_ref.has_method("is_reticle_visible") and bool(player_ref.call("is_reticle_visible"))
				if player_gun_out and dist_to_player < 20.0:
					say_overhead("有枪！！好汉饶命！！", Color(1.0, 0.84, 0.30), 2.8)
					ai_state = "flee"
					_state_timer = 8.0
				else:
					var to_p_b: Vector3 = player_ref.global_position - global_position
					to_p_b.y = 0.0
					if to_p_b.length() > 0.15:
						var face_b: float = atan2(-to_p_b.x, -to_p_b.z)
						visuals.rotation.y = lerp_angle(visuals.rotation.y, face_b, delta * 12.0)
						if dist_to_player > 1.85:
							desired_vel = to_p_b.normalized() * 3.85
						elif _melee_cd <= 0.0:
							_melee_cd = 0.72 if _npc_melee_combo < 2 else 1.05
							visuals.trigger_melee_swing(_npc_melee_combo)
							var is_finisher: bool = (_npc_melee_combo == 2)
							_npc_melee_combo = (_npc_melee_combo + 1) % 3
							AudioManager.play_sfx_3d("fist_hit", global_position, -3.5, randf_range(0.95, 1.06), 34.0)
							var p_veh: Object = player_ref.get("current_vehicle")
							if p_veh != null and is_instance_valid(p_veh) and p_veh.has_method("apply_damage"):
								p_veh.call("apply_damage", 22.0 if is_finisher else 14.0, player_ref.global_position, self)
							elif player_ref.has_method("apply_damage"):
								player_ref.call("apply_damage", 6.0 if is_finisher else 3.8, player_ref.global_position, self)
			if _state_timer <= 0.0 or dist_to_player > 32.0:
				ai_state = "wander"
				_ped_route_ready = false

		"driver_call_police":
			gesture_now = "call_police"
			visuals.set_phone_visible(true)
			_call_timer -= delta
			# 若玩家拿枪近距离指着目击者威慑，目击者会吓得挂断 911 电话逃跑（真实 GTA/RDR2 目击者威慑）
			var intimidated: bool = false
			if player_ref != null and is_instance_valid(player_ref) and dist_to_player < 13.5:
				var p_aiming: bool = player_ref.has_method("is_reticle_visible") and bool(player_ref.call("is_reticle_visible")) and int(player_ref.get("weapon_index")) > 0
				if p_aiming:
					var cam_p: Camera3D = player_ref.get("camera") as Camera3D
					if cam_p != null:
						var cam_f: Vector3 = -cam_p.global_transform.basis.z.normalized()
						var to_me: Vector3 = (global_position + Vector3(0.0, 1.2, 0.0) - cam_p.global_position).normalized()
						if cam_f.dot(to_me) > 0.93:
							visuals.set_phone_visible(false)
							say_overhead("别开枪！！我马上挂断不报警了！！", Color(1.0, 0.84, 0.30), 3.0)
							GameState.push_feed("目击者被震慑", "你举枪威慑住了目击者，对方中断了 911 报警逃离现场！", Color(0.45, 1.0, 0.72))
							ai_state = "flee"
							_state_timer = 9.0
							intimidated = true
			if not intimidated:
				if player_ref != null and is_instance_valid(player_ref):
					var to_p_c: Vector3 = player_ref.global_position - global_position
					to_p_c.y = 0.0
					if to_p_c.length() > 0.15:
						visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-to_p_c.x, -to_p_c.z), delta * 9.0)
						if dist_to_player < 4.0:
							desired_vel = -to_p_c.normalized() * 1.95
						elif dist_to_player > 8.5 and dist_to_player < 20.0:
							desired_vel = to_p_c.normalized() * 1.15

				var secs_left: int = maxi(1, int(ceil(_call_timer)))
				GameState.set_witness_alert_notice("📱 目击者正在拨打 911 (%ds)：%s · 举枪威慑/阻止可免通缉" % [secs_left, _call_crime_reason], 0.45)
				if secs_left != _last_countdown_shown and _call_timer > 0.0:
					_last_countdown_shown = secs_left
					say_overhead("📱 喂 911 吗？%s！(接通中 %ds)" % [_call_crime_reason, secs_left], Color(1.0, 0.74, 0.24), 1.25)

				if _call_timer <= 0.0:
					visuals.set_phone_visible(false)
					AudioManager.play_sfx("phone", -3.8, 1.18)
					say_overhead("已向 VCPD 上报你的衣着与位置！警车马上到！", Color(1.0, 0.36, 0.46), 3.8)
					GameState.push_feed("VCPD 911 报警台", "目击者报警已接通（%s），警方已立案调度！" % _call_crime_reason, Color(1.0, 0.35, 0.45))
					GameState.ensure_min_wanted_stars(_call_min_stars, _call_heat_amount, "目击者 911 报案：" + _call_crime_reason, global_position, _call_is_violent)
					ai_state = "flee"
					_state_timer = 7.0

		"combat":
			var combat_target: Node3D = _pick_combat_target(player_ref)
			if combat_target != null and is_instance_valid(combat_target):
				var is_cop_unit: bool = role in ["police", "swat"]
				var police_searching: bool = (is_cop_unit and combat_target == player_ref and not GameState.in_police_sight)
				var goal_pos: Vector3 = GameState.get_police_search_target() if police_searching else combat_target.global_position
				var dist_t: float = global_position.distance_to(goal_pos)
				var to_p: Vector3 = goal_pos - global_position
				var flat_to_p := Vector3(to_p.x, 0.0, to_p.z)
				var non_lethal_arrest: bool = (is_cop_unit and GameState.wanted_level == 1 and not GameState.violent_crime_committed)

				# 缓存真实建筑遮挡视线检测（每 0.22s 刷新一次），禁止警匪对着墙体无脑盲射！
				if _combat_los_cd <= 0.0:
					_combat_los_cd = 0.22
					if police_searching:
						_combat_los_ok = false
					else:
						var my_eye_c: Vector3 = global_position + Vector3(0.0, 1.48, 0.0)
						var t_eye_c: Vector3 = combat_target.global_position + Vector3(0.0, 1.15, 0.0)
						_combat_los_ok = (dist_t < 52.0) and GameState.has_clear_world_los(my_eye_c, t_eye_c)

				if flat_to_p.length() > 0.2:
					var face_yaw: float = atan2(-flat_to_p.x, -flat_to_p.z)
					visuals.rotation.y = lerp_angle(visuals.rotation.y, face_yaw, delta * 10.0)
					var dir_p: Vector3 = flat_to_p.normalized()
					var right_p := Vector3(-dir_p.z, 0.0, dir_p.x)
					if police_searching:
						# 脱离视野后：警员收枪快步搜索最后目击点周边，不隔墙开火！
						aiming_now = false
						_tactical_crouch = false
						_police_arrest_timer = 0.0
						if dist_t > 6.5:
							desired_vel = dir_p * 3.85 + right_p * _strafe_sign * 0.85
						else:
							desired_vel = right_p * _strafe_sign * 1.95
						if _combat_bark_cd <= 0.0 and dist_to_player < 42.0:
							_combat_bark_cd = randf_range(5.0, 8.5)
							var search_barks: Array[String] = [
								"目标丢失！拉网搜查周边街角！",
								"总部，嫌犯逃离视野，正在排查最后目击点！",
								"睁大眼睛！他跑不远！"
							]
							say_overhead(search_barks[absi(get_instance_id() + int(Time.get_ticks_msec() / 1000)) % search_barks.size()], Color(0.55, 0.88, 1.0), 2.5)
							_play_voice("chase")
					elif non_lethal_arrest:
						# 真实 GTA 1星非暴力规则：巡警奔跑逼近口头拘捕，绝不无脑直接枪毙市民！
						if dist_t > 2.6:
							desired_vel = dir_p * 4.35
						else:
							desired_vel = Vector3.ZERO
						aiming_now = false
						if _bark_timer <= 0.0 and dist_t < 24.0:
							_bark_timer = 3.2
							say_overhead("VCPD！立刻停下举手！按 [X] 配合缴罚单！", Color(0.45, 0.88, 1.0), 2.8)
						# 若玩家在 1 星期间举枪瞄准警员，立即升级为暴力拒捕 2 星！
						if combat_target == player_ref and int(player_ref.get("weapon_index")) > 0 and player_ref.has_method("is_reticle_visible") and bool(player_ref.call("is_reticle_visible")) and dist_t < 26.0:
							GameState.evaluate_crime("aim_at_police", player_ref.global_position)
						elif combat_target == player_ref and player_ref.get("current_vehicle") == null and dist_t < 3.35:
							_police_arrest_timer += delta
							GameState.set_police_warning_notice("🚓 巡警正在实施拘捕（按 [X] 缴罚单，逃跑将升级追捕）", 0.5)
							if _police_arrest_timer >= 2.2 and player_ref.has_method("_surrender_minor_offense"):
								_police_arrest_timer = 0.0
								player_ref.call("_surrender_minor_offense")
						else:
							_police_arrest_timer = maxf(0.0, _police_arrest_timer - delta * 1.5)
					else:
						# 经典罪恶都市被捕 (BUSTED)：警员冲近步行玩家或低速停车的驾驶门时可强行拘捕！
						var p_car_b: VehicleActor = player_ref.get("current_vehicle") as VehicleActor if combat_target == player_ref else null
						var can_bust_now: bool = (combat_target == player_ref and is_cop_unit and GameState.wanted_level >= 1 and dist_t < 3.4 and (p_car_b == null or (p_car_b.domain == "land" and absf(p_car_b.current_speed) < 2.8)))
						if can_bust_now:
							desired_vel = dir_p * 2.2
							aiming_now = true
							var prev_arr: float = _police_arrest_timer
							_police_arrest_timer += delta
							if prev_arr <= 0.05 and _police_arrest_timer > 0.05:
								_play_voice("arrest", true)
							GameState.set_police_warning_notice("🚨 VCPD 警员正在强行拘捕（BUSTED）！快加速或反击挣脱！", 0.5)
							if _police_arrest_timer >= 1.65 and player_ref.has_method("trigger_busted"):
								_police_arrest_timer = 0.0
								player_ref.call("trigger_busted")
						else:
							_police_arrest_timer = maxf(0.0, _police_arrest_timer - delta * 1.4)
							# 战场喊话：警员/SWAT/帮派交火时有节奏的战术口令
							if _combat_bark_cd <= 0.0 and dist_t < 36.0:
								_combat_bark_cd = randf_range(5.2, 9.0)
								if role == "swat":
									var sw_l: Array[String] = ["SWAT 交叉火力压制！", "别让他躲进掩体！推进！", "注意侧翼包抄！"]
									say_overhead(sw_l[absi(get_instance_id()) % sw_l.size()], Color(0.45, 0.86, 1.0), 2.3)
									_play_voice("fight")
								elif role == "police":
									var cp_l: Array[String] = ["VCPD！放下武器！", "请求增援，嫌犯拒捕开火！", "压制他！别让他跑了！"]
									say_overhead(cp_l[absi(get_instance_id()) % cp_l.size()], Color(0.48, 0.88, 1.0), 2.3)
									_play_voice("fight")
								elif role == "gang":
									var gn_l: Array[String] = ["干死这个混蛋！！", "敢闯我们的地盘，打成筛子！", "兄弟们上！别让他活着走！"]
									say_overhead(gn_l[absi(get_instance_id()) % gn_l.size()], Color(1.0, 0.42, 0.36), 2.3)
									_play_voice("fight")

							# 路障坚守警员：玩家尚未冲破路障时蹲守警车掩体射击，不傻冲到自己钉刺带前送人头！
							if _roadblock_post and dist_t > 13.0 and dist_t < 52.0:
								var to_anchor: Vector3 = _roadblock_anchor - global_position
								to_anchor.y = 0.0
								desired_vel = to_anchor.normalized() * 2.6 if to_anchor.length() > 1.2 else Vector3.ZERO
								_tactical_crouch = true
							elif not _combat_los_ok:
								# 视线被墙/车辆挡住时：主动沿侧翼绕出掩体拉枪线，绝不对着墙开火！
								_tactical_crouch = false
								desired_vel = dir_p * 3.1 + right_p * _strafe_sign * 2.85
							elif _npc_reload_timer > 0.0:
								# 换弹时原地蹲伏/横向撤步躲子弹，不再站桩挨打！
								_tactical_crouch = true
								desired_vel = -dir_p * 1.1 + right_p * _strafe_sign * 1.85
							else:
								if dist_t > 18.0:
									desired_vel = dir_p * 3.6 + right_p * _strafe_sign * 1.45
								elif dist_t < 8.0:
									desired_vel = -dir_p * 2.4 + right_p * _strafe_sign * 2.0
								else:
									desired_vel = right_p * _strafe_sign * 2.15
								# 防止同伴扎堆重叠：与邻近同阵营单位保持最小 1.65m 战术散开间距
								for ally_n: Node in get_tree().get_nodes_in_group("police_units" if is_cop_unit else "enemies"):
									if ally_n == self or not is_instance_valid(ally_n):
										continue
									var ally3: Node3D = ally_n as Node3D
									if ally3 == null:
										continue
									var sep: Vector3 = global_position - ally3.global_position
									sep.y = 0.0
									var d_sep: float = sep.length()
									if d_sep > 0.05 and d_sep < 1.65:
										desired_vel += (sep / d_sep) * (1.65 - d_sep) * 2.4

							if _state_timer <= 0.0:
								_state_timer = randf_range(1.4, 2.8)
								_strafe_sign = -_strafe_sign
								if is_cop_unit and not _roadblock_post:
									_tactical_crouch = (_combat_los_ok and dist_t > 9.5 and dist_t < 32.0 and randf() < 0.42)
							aiming_now = dist_t < 48.0 and _combat_los_ok
							if aiming_now:
								var horiz_t: float = maxf(0.8, Vector2(to_p.x, to_p.z).length())
								_combat_aim_pitch = clampf(atan2((combat_target.global_position.y + 1.05) - (global_position.y + 1.38), horiz_t), -0.58, 0.58)
								_try_shoot_target(delta, combat_target)
							else:
								_combat_aim_pitch = 0.0
		_:
			if role == "police" and _police_warn_timer > 0.0 and player_ref != null and is_instance_valid(player_ref):
				var to_pw: Vector3 = player_ref.global_position - global_position
				to_pw.y = 0.0
				if to_pw.length() > 0.15:
					visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-to_pw.x, -to_pw.z), delta * 10.0)
				desired_vel = Vector3.ZERO
			elif role in ["civ", "police"]:
				# 1. 原版罪恶都市街头实时交互：来车横向扑闪躲车、举枪瞄准吓跑路人、冲刺撞肩吐槽/回击！
				if role == "civ":
					_check_street_interactions(player_ref, dist_to_player)
				if _dodge_timer > 0.0:
					desired_vel = _dodge_vel
				elif role == "civ" and not _crossing_active and _idle_stop_timer > 0.0:
					_idle_stop_timer = maxf(0.0, _idle_stop_timer - delta)
					desired_vel = Vector3.ZERO
				else:
					if role == "civ" and not _crossing_active and not _waiting_at_light and GameState.rain_intensity < 0.35:
						_idle_pause_cd -= delta
						if _idle_pause_cd <= 0.0:
							_idle_pause_cd = randf_range(16.0, 34.0)
							if randf() < 0.28:
								_idle_stop_timer = randf_range(2.0, 4.4)
					desired_vel = _compute_city_pedestrian_velocity()
			else:
				if _state_timer <= 0.0:
					_state_timer = randf_range(2.5, 5.5)
					_wander_yaw += randf_range(-1.2, 1.2)
				if global_position.x > 395.0 or (global_position.x > -118.0 and global_position.x < 152.0 and absf(global_position.z) > 105.0):
					_wander_yaw += PI * 0.85
				desired_vel = Vector3(-sin(_wander_yaw), 0.0, -cos(_wander_yaw)) * 1.55

	if _leg_cripple_timer > 0.0:
		desired_vel *= 0.45

	if desired_vel.length() > 0.1:
		var step_dir: Vector3 = desired_vel.normalized()
		var check_ahead: Vector3 = global_position + step_dir * 2.4
		if GameState.is_water_xz(check_ahead.x, check_ahead.z):
			_wander_yaw += PI * 0.85
			desired_vel = -desired_vel * 0.5
		elif ((Engine.get_physics_frames() + absi(get_instance_id())) % 6) == 0:
			var space_n: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
			var gq_n := PhysicsRayQueryParameters3D.create(check_ahead + Vector3(0.0, 2.0, 0.0), check_ahead + Vector3(0.0, -1.2, 0.0), 1)
			var ghit_n: Dictionary = space_n.intersect_ray(gq_n)
			if ghit_n.is_empty() or float(ghit_n["position"].y) < -0.18:
				_wander_yaw += PI * 0.85
				desired_vel = Vector3.ZERO
				if _vc_ped_cur >= 0 and _vc_ped_next >= 0:
					var prev_id: int = _vc_ped_cur
					_vc_ped_cur = _vc_ped_next
					_vc_ped_next = prev_id

	var npc_in_water: bool = (global_position.y < -0.95 and GameState.is_water_xz(global_position.x, global_position.z))
	velocity.x = lerpf(velocity.x, desired_vel.x, clampf(delta * 7.5, 0.0, 1.0))
	velocity.z = lerpf(velocity.z, desired_vel.z, clampf(delta * 7.5, 0.0, 1.0))
	if npc_in_water:
		velocity.y = (-1.20 - global_position.y) * 8.0
		aiming_now = false
		if dist_to_player > 65.0:
			queue_free()
			return
	elif is_on_floor():
		velocity.y = -0.4
	else:
		velocity.y -= 17.5 * delta

	var pre_vy_n: float = velocity.y
	move_and_slide()
	if not npc_in_water and global_position.y < -2.4:
		if mission_tag == "":
			queue_free()
			return
		elif GameState.use_real_vc_world and GameState.city_root is ViceCityWorld:
			global_position = (GameState.city_root as ViceCityWorld).find_safe_surface_pos(global_position, false)
			velocity = Vector3.ZERO
	var on_floor_n: bool = is_on_floor()
	if not _npc_was_on_floor and on_floor_n and not npc_in_water and visuals != null and is_instance_valid(visuals):
		var imp_n: float = maxf(absf(pre_vy_n), absf(_npc_prev_vy))
		if imp_n >= 2.6:
			visuals.trigger_landing(imp_n)
	_npc_was_on_floor = on_floor_n
	_npc_prev_vy = velocity.y
	if get_slide_collision_count() > 0 and ai_state == "wander":
		if role != "civ":
			_wander_yaw += PI * 0.65
		elif not _waiting_at_light:
			for ci: int in range(get_slide_collision_count()):
				var sc: KinematicCollision3D = get_slide_collision(ci)
				if sc.get_collider() is StaticBody3D and absf(sc.get_normal().y) < 0.45:
					_wall_block_timer += delta
					if _wall_block_timer > 0.55:
						_wall_block_timer = 0.0
						if not _crossing_active:
							_walk_dir = -_walk_dir
					break
	else:
		_wall_block_timer = 0.0

	var spd: float = Vector2(velocity.x, velocity.z).length()
	var prev_npc_yaw: float = visuals.rotation.y
	if not aiming_now and ai_state not in ["driver_argue", "driver_call_police", "driver_brawl"]:
		if spd > 0.12:
			visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-velocity.x, -velocity.z), delta * 9.0)
		elif _waiting_at_light:
			visuals.rotation.y = lerp_angle(visuals.rotation.y, _wait_facing_yaw, delta * 8.0)
	var yaw_rate_n: float = wrapf(visuals.rotation.y - prev_npc_yaw, -PI, PI) / maxf(delta, 0.001)
	var tgt_bank_n: float = 0.0 if aiming_now else clampf(-yaw_rate_n * clampf(spd / 5.5, 0.0, 1.0) * 0.028, -0.12, 0.12)
	_npc_turn_bank = lerpf(_npc_turn_bank, tgt_bank_n, clampf(delta * 9.0, 0.0, 1.0))
	var npc_fwd_lean: float = -0.075 if (spd > 4.4 and not aiming_now) else (-0.025 if (spd > 2.2 and not aiming_now) else 0.0)
	if dist_to_player <= 96.0:
		var anim_stride: int = 1
		if ai_state == "wander" and not aiming_now:
			var cam_chk: Camera3D = get_viewport().get_camera_3d()
			var in_cam: bool = (cam_chk == null) or cam_chk.is_position_in_frustum(global_position + Vector3(0.0, 1.0, 0.0))
			if not in_cam and dist_to_player > 14.0:
				anim_stride = 6
			elif dist_to_player > 38.0:
				anim_stride = 2
		if anim_stride == 1 or ((Engine.get_physics_frames() + absi(get_instance_id())) % anim_stride) == 0:
			var anim_dt: float = delta * float(anim_stride)
			var npc_reloading: bool = _npc_reload_timer > 0.0
			var npc_rprog: float = clampf(1.0 - _npc_reload_timer / maxf(0.1, _npc_reload_max), 0.0, 1.0) if npc_reloading else 0.0
			var crouch_now: bool = _tactical_crouch and aiming_now and spd < 1.8
			var npc_cover_mode: String = ""
			if _tactical_crouch and spd < 1.2 and ai_state == "combat":
				npc_cover_mode = "hug_low" if npc_reloading else ("peek_over" if aiming_now else "")
			visuals.set_cover_state(npc_cover_mode, 1.0 if (get_instance_id() % 2 == 0) else -1.0)
			visuals.set_limp_factor(1.0 if _leg_cripple_timer > 0.0 else 0.0)
			visuals.set_airborne_state(not on_floor_n and not npc_in_water, velocity.y, false)
			visuals.animate(anim_dt, spd, aiming_now, _combat_aim_pitch if aiming_now else 0.0, _npc_turn_bank, npc_fwd_lean, npc_in_water, gesture_now, crouch_now, npc_cover_mode != "", npc_reloading, npc_rprog)


func _pick_combat_target(player_ref: CharacterBody3D) -> Node3D:
	# 1. 经典罪恶都市警匪生态：街头警员发现附近帮派分子交火时也会自动对峙射击！
	if role in ["police", "swat"] and GameState.wanted_level <= 0:
		var near_gang: Node3D = null
		var best_gd: float = 28.0
		for en_raw: Variant in GameState.get_cached_enemies():
			if not is_instance_valid(en_raw):
				continue
			var g_npc: NpcActor = en_raw as NpcActor
			if g_npc == null or not is_instance_valid(g_npc) or g_npc.is_dead:
				continue
			if g_npc.ai_state == "combat":
				var gd: float = global_position.distance_to(g_npc.global_position)
				if gd < best_gd:
					best_gd = gd
					near_gang = g_npc
		if near_gang != null:
			return near_gang

	var partner: CharacterBody3D = GameState.partner_actor
	if partner != null and is_instance_valid(partner) and partner.visible and GameState.is_partner_active():
		if player_ref == null or not is_instance_valid(player_ref):
			return partner
		var dp: float = global_position.distance_to(player_ref.global_position)
		var dpart: float = global_position.distance_to(partner.global_position)
		if dpart + 5.0 < dp and (get_instance_id() % 3 == 0):
			return partner
	return player_ref


func _update_patrol_police_observation(delta: float, player_ref: CharacterBody3D, dist_to_player: float) -> void:
	if _police_warn_shout_cd > 0.0:
		_police_warn_shout_cd = maxf(0.0, _police_warn_shout_cd - delta)
	if player_ref == null or not is_instance_valid(player_ref) or bool(player_ref.get("is_wasted")):
		_police_warn_timer = 0.0
		return
	if dist_to_player > 26.0 or player_ref.get("current_vehicle") != null:
		if _police_warn_timer > 0.8:
			say_overhead("算你识相，快走吧。", Color(0.55, 0.88, 1.0), 2.2)
		_police_warn_timer = 0.0
		return

	var has_gun: bool = int(player_ref.get("weapon_index")) > 0
	if not has_gun:
		if _police_warn_timer > 0.8:
			say_overhead("很好，保持守法，市民。", Color(0.55, 0.88, 1.0), 2.4)
		_police_warn_timer = 0.0
		return

	var my_eye: Vector3 = global_position + Vector3(0.0, 1.55, 0.0)
	var p_eye: Vector3 = player_ref.global_position + Vector3(0.0, 1.35, 0.0)
	if not GameState.has_clear_world_los(my_eye, p_eye):
		_police_warn_timer = maxf(0.0, _police_warn_timer - delta * 2.0)
		return

	# 1) 玩家拿枪直接瞄准警员 -> 立刻 2 星致命威胁！
	var p_aiming: bool = player_ref.has_method("is_reticle_visible") and bool(player_ref.call("is_reticle_visible"))
	if p_aiming:
		var cam_p: Camera3D = player_ref.get("camera") as Camera3D
		if cam_p != null:
			var cam_f: Vector3 = -cam_p.global_transform.basis.z.normalized()
			var to_cop: Vector3 = (global_position + Vector3(0.0, 1.15, 0.0) - cam_p.global_position).normalized()
			if cam_f.dot(to_cop) > 0.91:
				say_overhead("他拿枪指着我！！请求紧急支援！！", Color(1.0, 0.28, 0.34), 3.4)
				GameState.evaluate_crime("aim_at_police", player_ref.global_position)
				_police_warn_timer = 0.0
				return

	# 2) 在警察面前公然亮枪晃悠（20m内）-> 先给 3.5 秒警告期，拒不收枪则升 1 星
	if dist_to_player <= 20.0:
		_police_warn_timer += delta
		var remain_s: int = maxi(1, int(ceil(3.5 - _police_warn_timer)))
		GameState.set_police_warning_notice("⚠ 警员警告：立刻按 [1] 收起武器 (%ds 后将实施拘捕)" % remain_s, 0.45)
		if _police_warn_shout_cd <= 0.0:
			_police_warn_shout_cd = 2.0
			say_overhead("VCPD！把武器收起来！数到三！(%ds)" % remain_s, Color(1.0, 0.72, 0.26), 2.0)
		if _police_warn_timer >= 3.5:
			_police_warn_timer = 0.0
			say_overhead("拒绝配合！立刻控制嫌犯！", Color(1.0, 0.32, 0.36), 3.0)
			GameState.evaluate_crime("brandish_refused", player_ref.global_position)
	else:
		_police_warn_timer = maxf(0.0, _police_warn_timer - delta)


func interact_dialogue(protagonist_id: String) -> void:
	if is_dead or role in ["police", "swat"]:
		if role in ["police", "swat"] and GameState.wanted_level == 0:
			_police_provoke_count += 1
			if _police_provoke_count == 1:
				say_overhead("保持守法，市民。VCPD 正在执勤。", Color(0.55, 0.88, 1.0), 2.8)
			elif _police_provoke_count == 2:
				say_overhead("退后！再干扰公务我就以妨碍执法拘捕你！", Color(1.0, 0.72, 0.26), 3.0)
				GameState.set_police_warning_notice("⚠ 警员警告：切勿继续贴脸挑衅执勤警员", 2.8)
			else:
				_police_provoke_count = 0
				say_overhead("你被捕了！妨碍警务人员执行公务！", Color(1.0, 0.34, 0.38), 3.0)
				GameState.evaluate_crime("provoke_police", global_position)
		return
	var who_name: String = "Tommy" if protagonist_id != "lance" else "Lance"
	if ai_state == "driver_argue":
		ai_state = "wander"
		_ped_route_ready = false
		say_overhead("行吧行吧，看你态度还行，这次就算了！", Color(0.45, 1.0, 0.72), 3.2)
		GameState.push_feed(who_name + " 安抚成功", "路怒车主消了气离开，避免了一场 911 报警！", Color(0.38, 1.0, 0.72))
		AudioManager.play_sfx("ui_click", -5.0, 1.15)
		return
	if _greet_stage == 0:
		_greet_stage = 1
		var greet_replies: Array[String] = [
			"嘿！今天 Ocean Drive 的日落绝了，对吧？",
			"哟兄弟！听说马里布夜总会今晚全是 80 年代复古金曲！",
			"早啊！小心点，最近 VCPD 查车牌查得很严！"
		]
		say_overhead(greet_replies[absi(get_instance_id()) % greet_replies.size()], Color(0.48, 0.96, 1.0), 3.2)
		GameState.push_feed(who_name + " 街头问候", "与市民友好寒暄（再次按 H 可挑衅激怒）", Color(0.45, 0.94, 1.0))
	else:
		_greet_stage = 0
		if randf() < 0.45 or role == "gang":
			say_overhead("你找茬是吧？！来啊试试看！", Color(1.0, 0.36, 0.32), 3.0)
			if role == "gang":
				ai_state = "combat"
			else:
				ai_state = "driver_brawl"
				_state_timer = 10.0
		else:
			say_overhead("神经病啊你！离我远点！", Color(1.0, 0.82, 0.34), 2.8)
			ai_state = "flee"
			_state_timer = 6.0


func start_carjacked_reaction(eject_dir: Vector3) -> void:
	if is_dead:
		return
	velocity = Vector3(eject_dir.x * 3.8, 2.2, eject_dir.z * 3.8)
	_knockdown_timer = 1.38
	collision_layer = 0
	if visuals != null and is_instance_valid(visuals):
		if Vector2(eject_dir.x, eject_dir.z).length() > 0.1:
			visuals.rotation.y = atan2(eject_dir.x, eject_dir.z)
		visuals.start_knockdown(velocity, _knockdown_timer, int(get_instance_id()), false)
	_play_voice("jacked", true)
	if randf() < 0.28:
		say_overhead("敢抢老子的车？！给我滚下来！！", Color(1.0, 0.34, 0.32), 3.4)
		ai_state = "driver_brawl"
		_state_timer = 9.0
	else:
		say_overhead("救命啊！！有人当街抢车！！", Color(1.0, 0.84, 0.30), 3.4)
		ai_state = "flee"
		_state_timer = 8.0


func say_overhead(text: String, col: Color = Color(1.0, 0.88, 0.30), duration: float = 3.0) -> void:
	if _speech_label == null or not is_instance_valid(_speech_label):
		_speech_label = Label3D.new()
		_speech_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_speech_label.shaded = false
		_speech_label.pixel_size = 0.0044
		_speech_label.font_size = 42
		_speech_label.outline_size = 14
		_speech_label.outline_modulate = Color(0.03, 0.03, 0.07, 0.98)
		_speech_label.position = Vector3(0.0, 2.26, 0.0)
		add_child(_speech_label)
	_speech_label.text = text
	_speech_label.modulate = col
	_speech_label.visible = true
	_speech_timer = duration


func start_witness_911_call(reason: String, min_stars: int = 1, heat_amount: float = 38.0, is_violent: bool = false, call_seconds: float = 4.6) -> void:
	if is_dead or role != "civ":
		return
	_call_crime_reason = reason
	_call_min_stars = min_stars
	_call_heat_amount = heat_amount
	_call_is_violent = is_violent
	_begin_police_call(call_seconds)
	GameState.push_feed("现场目击者", "有市民目击了「%s」，正在冲向电话亭拨打 911！（威慑或阻止可避免通缉）" % reason, Color(1.0, 0.76, 0.28))


func _begin_police_call(call_seconds: float = 3.5) -> void:
	ai_state = "driver_call_police"
	_call_timer = call_seconds
	_last_countdown_shown = -1
	visuals.set_phone_visible(true)
	AudioManager.play_sfx("dial_911", -4.8, 1.0)


func start_crash_driver_reaction(reaction_kind: String, impact_speed: float, hothead: bool = false) -> void:
	if is_dead:
		return
	if reaction_kind == "call_police":
		_call_crime_reason = "恶意撞车肇事"
		_call_min_stars = 1
		_call_heat_amount = 36.0
		_call_is_violent = false
		GameState.push_feed("事故车主", "“喂 911 吗？有人撞了我的车！”（车主正在向 VCPD 报警）", Color(0.42, 0.94, 1.0))
		_begin_police_call(4.2)
	else:
		ai_state = "driver_argue"
		_state_timer = 9.5
		_argue_elapsed = 0.0
		_bark_timer = 0.0
		_hothead_brawler = hothead and impact_speed > 7.5
		GameState.push_feed("路怒车主", "被撞车主下车找你理论！（可徒手走近按 H 赔礼安抚，逃逸将报警）", Color(1.0, 0.78, 0.24))


func _init_ped_route() -> void:
	_ped_route_ready = true
	_walk_speed_mult = lerpf(0.84, 1.24, float(absi(get_instance_id()) % 17) / 16.0)
	if global_position.x >= 313.0:
		_walk_axis = "beach"
		_avenue_coord = clampf(global_position.x, 316.0, 386.0)
		return

	var best_rx: float = GameState.all_avenue_x[0]
	for ax: float in GameState.all_avenue_x:
		if absf(ax - global_position.x) < absf(best_rx - global_position.x):
			best_rx = ax
	var best_rz: float = GameState.road_z_coords[0]
	for az: float in GameState.road_z_coords:
		if absf(az - global_position.z) < absf(best_rz - global_position.z):
			best_rz = az

	var err_ns_sw: float = absf(absf(global_position.x - best_rx) - 11.8)
	var err_ew_sw: float = absf(absf(global_position.z - best_rz) - 11.8)
	if err_ew_sw + 1.5 < err_ns_sw:
		_walk_axis = "ew"
		_avenue_coord = best_rz
		_sidewalk_side = 1.0 if global_position.z >= best_rz else -1.0
	else:
		_walk_axis = "ns"
		_avenue_coord = best_rx
		_sidewalk_side = 1.0 if global_position.x >= best_rx else -1.0


func _compute_vc_real_pedestrian_velocity() -> Vector3:
	var vc_world: ViceCityWorld = GameState.city_root as ViceCityWorld
	if vc_world == null:
		return Vector3.ZERO
	_waiting_at_light = false

	if _vc_ped_cur < 0 or _vc_ped_next < 0:
		var snapped: Dictionary = vc_world.snap_ped_to_graph(global_position)
		if snapped.is_empty():
			return Vector3.ZERO
		bind_vc_ped_link(int(snapped["cur_id"]), int(snapped["next_id"]), int(snapped["cross"]))

	var p_nxt: Vector3 = vc_world.get_ped_node_pos(_vc_ped_next)
	var to_nxt := Vector3(p_nxt.x - global_position.x, 0.0, p_nxt.z - global_position.z)
	var dist_nxt: float = to_nxt.length()

	if dist_nxt < 1.65:
		var nxt_info: Dictionary = vc_world.pick_next_ped_node(_vc_ped_next, _vc_ped_cur)
		if not nxt_info.is_empty():
			bind_vc_ped_link(_vc_ped_next, int(nxt_info["next_id"]), int(nxt_info["cross"]))
			p_nxt = vc_world.get_ped_node_pos(_vc_ped_next)
			to_nxt = Vector3(p_nxt.x - global_position.x, 0.0, p_nxt.z - global_position.z)
			dist_nxt = to_nxt.length()

	if dist_nxt < 0.05:
		return Vector3.ZERO

	var dir_v: Vector3 = to_nxt / dist_nxt
	var lat_v := Vector3(-dir_v.z, 0.0, dir_v.x)

	# 准备踏入原版斑马线连接段时：观察路口红绿灯或避让来车
	if _vc_ped_cross > 0 and dist_nxt > 4.5:
		var sig: Dictionary = GameState.get_intersection_light(p_nxt.x, p_nxt.z)
		var cross_ns: bool = absf(dir_v.z) >= absf(dir_v.x)
		var car_sig: String = String(sig["ew" if cross_ns else "ns"])
		if car_sig != "RED":
			_waiting_at_light = true
			_wait_facing_yaw = atan2(-dir_v.x, -dir_v.z)
			return Vector3.ZERO

	var base_spd: float = 2.65 if GameState.rain_intensity > 0.45 else (2.05 if _vc_ped_cross > 0 else 1.52 * _walk_speed_mult)
	return (dir_v + lat_v * (_personal_offset * 0.14)).normalized() * base_spd


func _compute_city_pedestrian_velocity() -> Vector3:
	if not _ped_route_ready:
		_init_ped_route()
	if GameState.use_real_vc_world and GameState.city_root is ViceCityWorld:
		return _compute_vc_real_pedestrian_velocity()
	_waiting_at_light = false

	if _walk_axis == "beach":
		if absf(global_position.z) > 445.0 or (absf(global_position.z) < 12.0 and _avenue_coord > 325.0):
			_walk_dir = -_walk_dir
		var bx_err: float = clampf((_avenue_coord - global_position.x) * 1.5, -1.0, 1.0)
		return Vector3(bx_err, 0.0, _walk_dir * 1.48)

	if _walk_axis == "ns":
		var max_z_lim: float = 88.0 if absf(_avenue_coord - 10.0) < 2.0 else 455.0
		if absf(global_position.z) > max_z_lim and (global_position.z * _walk_dir > 0.0):
			_walk_dir = -_walk_dir

		var sidewalk_x: float = _avenue_coord + _sidewalk_side * 11.8 + _personal_offset
		if _crossing_active:
			var cross_x: float = _avenue_coord + _sidewalk_side * 11.8 + _personal_offset * 0.45
			if (global_position.z - _crossing_target_end) * _walk_dir >= 0.0:
				_crossing_active = false
				if (get_instance_id() + int(absf(_crossing_junction))) % 4 == 0:
					var turn_dir_x: float = -_sidewalk_side
					var test_x: float = _avenue_coord + turn_dir_x * 28.0
					if not GameState.is_water_xz(test_x, _crossing_junction) and test_x > -550.0 and test_x < 304.0:
						_walk_axis = "ew"
						_sidewalk_side = _walk_dir
						_avenue_coord = _crossing_junction
						_walk_dir = turn_dir_x
			return Vector3(clampf((cross_x - global_position.x) * 3.0, -1.4, 1.4), 0.0, _walk_dir * 2.08)

		for rz: float in GameState.road_z_coords:
			if not GameState.has_intersection(_avenue_coord, rz):
				continue
			var dz_to_j: float = (rz - global_position.z) * _walk_dir
			if dz_to_j > 9.9 and dz_to_j < 14.9:
				if GameState.can_ped_cross(_avenue_coord, rz, "ns"):
					_crossing_active = true
					_crossing_junction = rz
					_crossing_target_end = rz + _walk_dir * 14.0
					var cx: float = _avenue_coord + _sidewalk_side * 11.8 + _personal_offset * 0.45
					return Vector3(clampf((cx - global_position.x) * 3.0, -1.4, 1.4), 0.0, _walk_dir * 2.08)
				else:
					var wait_z: float = rz - _walk_dir * (13.85 + absf(_personal_offset) * 0.55)
					var to_wait := Vector3(sidewalk_x - global_position.x, 0.0, wait_z - global_position.z)
					_waiting_at_light = true
					_wait_facing_yaw = PI if _walk_dir > 0.0 else 0.0
					if to_wait.length() < 0.35:
						return Vector3.ZERO
					return to_wait.normalized() * minf(1.35, to_wait.length() * 2.4)

		return Vector3(clampf((sidewalk_x - global_position.x) * 2.6, -1.5, 1.5), 0.0, _walk_dir * (2.65 if GameState.rain_intensity > 0.45 else 1.56 * _walk_speed_mult))

	var next_x_probe: float = global_position.x + _walk_dir * 8.0
	if GameState.is_water_xz(next_x_probe, global_position.z) or next_x_probe < -550.0 or next_x_probe > 304.0:
		_walk_dir = -_walk_dir

	var sidewalk_z: float = _avenue_coord + _sidewalk_side * 11.8 + _personal_offset
	if _crossing_active:
		var cross_z: float = _avenue_coord + _sidewalk_side * 11.8 + _personal_offset * 0.45
		if (global_position.x - _crossing_target_end) * _walk_dir >= 0.0:
			_crossing_active = false
			if (get_instance_id() + int(absf(_crossing_junction))) % 4 == 0:
				var turn_dir_z: float = -_sidewalk_side
				_walk_axis = "ns"
				_sidewalk_side = _walk_dir
				_avenue_coord = _crossing_junction
				_walk_dir = turn_dir_z
		return Vector3(_walk_dir * 2.08, 0.0, clampf((cross_z - global_position.z) * 3.0, -1.4, 1.4))

	for rx: float in GameState.all_avenue_x:
		if not GameState.has_intersection(rx, _avenue_coord):
			continue
		var dx_to_j: float = (rx - global_position.x) * _walk_dir
		if dx_to_j > 9.9 and dx_to_j < 14.9:
			if GameState.can_ped_cross(rx, _avenue_coord, "ew"):
				_crossing_active = true
				_crossing_junction = rx
				_crossing_target_end = rx + _walk_dir * 14.0
				var cz: float = _avenue_coord + _sidewalk_side * 11.8 + _personal_offset * 0.45
				return Vector3(_walk_dir * 2.08, 0.0, clampf((cz - global_position.z) * 3.0, -1.4, 1.4))
			else:
				var wait_x: float = rx - _walk_dir * (13.85 + absf(_personal_offset) * 0.55)
				var to_wait_ew := Vector3(wait_x - global_position.x, 0.0, sidewalk_z - global_position.z)
				_waiting_at_light = true
				_wait_facing_yaw = -PI * 0.5 if _walk_dir > 0.0 else PI * 0.5
				if to_wait_ew.length() < 0.35:
					return Vector3.ZERO
				return to_wait_ew.normalized() * minf(1.35, to_wait_ew.length() * 2.4)

	return Vector3(_walk_dir * (2.65 if GameState.rain_intensity > 0.45 else 1.56 * _walk_speed_mult), 0.0, clampf((sidewalk_z - global_position.z) * 2.6, -1.5, 1.5))


func _check_street_interactions(player_ref: CharacterBody3D, dist_to_player: float) -> void:
	# A. 躲避迎面高速冲来的汽车（原版罪恶都市经典扑闪躲车！）
	if _dodge_timer <= 0.0 and dist_to_player < 52.0:
		var tree: SceneTree = get_tree()
		if tree != null:
			for v_node: Node in tree.get_nodes_in_group("vehicles"):
				var vh: VehicleActor = v_node as VehicleActor
				if vh == null or not is_instance_valid(vh) or vh.is_destroyed or vh.domain != "land":
					continue
				if absf(vh.current_speed) < 6.0:
					continue
				var rel: Vector3 = global_position - vh.global_position
				rel.y = 0.0
				var d_vh: float = rel.length()
				if d_vh > 13.5 or d_vh < 1.2:
					continue
				var v_dir: Vector3 = vh.velocity
				v_dir.y = 0.0
				if v_dir.length() < 5.5:
					continue
				v_dir = v_dir.normalized()
				var fwd_proj: float = rel.dot(v_dir)
				var lat_vec: Vector3 = rel - v_dir * fwd_proj
				if fwd_proj > 1.0 and lat_vec.length() < 2.65:
					var side_dir: Vector3 = lat_vec.normalized() if lat_vec.length() > 0.1 else Vector3(-v_dir.z, 0.0, v_dir.x)
					_dodge_vel = side_dir * 5.2
					_dodge_timer = 0.85
					if randf() < 0.55:
						say_overhead("小心！！看路啊！！", Color(1.0, 0.84, 0.28), 2.2)
						_play_voice("dodge")
					return

	if player_ref == null or not is_instance_valid(player_ref):
		return

	# B. 汤米拿枪瞄准路人 -> 吓得尖叫逃跑！
	if _aim_panic_cd <= 0.0 and dist_to_player < 16.0 and int(player_ref.get("weapon_index")) > 0:
		var p_aim: bool = player_ref.has_method("is_reticle_visible") and bool(player_ref.call("is_reticle_visible"))
		if p_aim:
			var cam_p: Camera3D = player_ref.get("camera") as Camera3D
			if cam_p != null:
				var cf: Vector3 = -cam_p.global_transform.basis.z.normalized()
				var to_me: Vector3 = (global_position + Vector3(0.0, 1.15, 0.0) - cam_p.global_position).normalized()
				if cf.dot(to_me) > 0.94:
					_aim_panic_cd = 4.0
					say_overhead("别开枪！！求你别杀我！！", Color(1.0, 0.82, 0.28), 3.0)
					_play_voice("panic", true)
					_flee_origin = player_ref.global_position
					_ped_cower_timer = randf_range(0.45, 0.85)
					ai_state = "flee"
					_state_timer = 8.5
					return

	# C. 汤米冲刺撞肩交互 -> 路人踉跄回头吐槽（暴脾气会回嘴或挥拳！）
	if _bump_cd <= 0.0 and dist_to_player < 1.15 and player_ref.get("current_vehicle") == null:
		var p_spd: float = Vector2(player_ref.velocity.x, player_ref.velocity.z).length()
		if p_spd > 3.6:
			_bump_cd = 3.2
			var push_d: Vector3 = (global_position - player_ref.global_position)
			push_d.y = 0.0
			if push_d.length() > 0.05:
				_dodge_vel = push_d.normalized() * 3.0
				_dodge_timer = 0.32
			var bump_lines: Array[String] = [
				"喂！走路长点眼睛好不好！",
				"搞什么鬼，撞到我肩膀了！",
				"急着投胎啊？这是罪恶都市，慢点跑！",
				"嘿！你差点把我的墨镜撞掉了！"
			]
			say_overhead(bump_lines[absi(get_instance_id()) % bump_lines.size()], Color(1.0, 0.86, 0.34), 2.6)
			_play_voice("bump")
			if randf() < 0.14:
				ai_state = "driver_brawl"
				_state_timer = 7.0


func trigger_street_panic(origin: Vector3) -> void:
	if is_dead or role in ["police", "swat", "gang", "clerk"]:
		return
	_flee_origin = origin
	var away: Vector3 = global_position - origin
	away.y = 0.0
	var d_orig: float = away.length()
	if d_orig > 0.1:
		_wander_yaw = atan2(-away.x, -away.z) + randf_range(-0.35, 0.35)
	if ai_state != "flee":
		# 近处（<16m）突闻枪响/爆炸时先抱头惊愕 0.35~0.75s 再四散逃命，层次感远超全员同帧转身！
		if d_orig < 16.0:
			_ped_cower_timer = randf_range(0.32, 0.72)
		if randf() < 0.38:
			var panic_lines: Array[String] = ["开枪啦！！快跑啊！！", "救命！！有人火拼！！", "快躲起来！！", "我的妈呀快逃！！"]
			say_overhead(panic_lines[absi(get_instance_id()) % panic_lines.size()], Color(1.0, 0.72, 0.28), 2.8)
			_play_voice("panic")
	ai_state = "flee"
	_state_timer = maxf(_state_timer, 9.5)


func react_to_car_horn(veh_pos: Vector3, veh_fwd: Vector3) -> void:
	if is_dead or role != "civ" or _horn_react_cd > 0.0:
		return
	_horn_react_cd = 3.0
	var rel: Vector3 = global_position - veh_pos
	rel.y = 0.0
	var side_n: Vector3 = Vector3(-veh_fwd.z, 0.0, veh_fwd.x).normalized()
	if rel.dot(side_n) < 0.0:
		side_n = -side_n
	_dodge_vel = side_n * 3.8
	_dodge_timer = 0.65
	var horn_lines: Array[String] = ["按什么按！着急投胎啊！", "知道啦！我这就让开！", "喂！有本事你飞过去啊！"]
	say_overhead(horn_lines[absi(get_instance_id()) % horn_lines.size()], Color(1.0, 0.84, 0.32), 2.5)


func _try_shoot_target(delta: float, target_actor: Node3D) -> void:
	if _npc_reload_timer > 0.0:
		_npc_reload_timer -= delta
		if _npc_reload_timer <= 0.0:
			_npc_mag_ammo = _npc_mag_max
		return

	_fire_timer -= delta
	if _fire_timer > 0.0:
		return

	# 必须先真正转身面朝目标再扣动扳机（彻底杜绝背身/侧身诡异射出子弹！）
	var flat_to_t: Vector3 = target_actor.global_position - global_position
	flat_to_t.y = 0.0
	if flat_to_t.length() > 0.3:
		var facing_f: Vector3 = -Basis(Vector3.UP, visuals.rotation.y).z
		if facing_f.dot(flat_to_t.normalized()) < 0.90:
			return

	# 绝不隔墙开火：在真正开枪前校验枪口/胸口到目标的真实物理视线，且不射穿前排友军！
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var chest_n: Vector3 = global_position + Vector3(0.0, 1.32, 0.0)
	var t_aim_chk: Vector3 = target_actor.global_position + Vector3(0.0, 1.05, 0.0)
	if not GameState.has_clear_world_los(chest_n, t_aim_chk):
		_combat_los_ok = false
		return

	var wid: String = visuals._active_weapon_id if visuals != null else "pistol"
	if role == "swat":
		_fire_timer = randf_range(0.18, 0.34)
	elif role == "gang":
		_fire_timer = randf_range(0.38, 0.78) if wid != "smg" else randf_range(0.16, 0.30)
	elif wid == "shotgun":
		_fire_timer = randf_range(0.95, 1.45)
	else:
		_fire_timer = randf_range(0.55, 1.05)

	_npc_mag_ammo -= 1
	if _npc_mag_ammo <= 0:
		_npc_reload_max = 1.45 if wid in ["carbine", "shotgun"] else 1.15
		_npc_reload_timer = _npc_reload_max
		if role in ["police", "swat"] and randf() < 0.55:
			say_overhead("换弹！掩护我！！", Color(0.52, 0.88, 1.0), 1.8)
		AudioManager.play_sfx_3d("reload_rifle" if wid in ["carbine", "shotgun"] else "reload_pistol", global_position, -9.5, randf_range(0.95, 1.05), 42.0)

	visuals.trigger_fire_recoil(wid)
	visuals.snap_combat_aim(_combat_aim_pitch, _leg_cripple_timer > 0.0 or _tactical_crouch, false)
	var muzzle: Vector3 = visuals.get_muzzle_global_pos()
	var target: Vector3 = target_actor.global_position + Vector3(randf_range(-0.48, 0.48), randf_range(0.75, 1.42), randf_range(-0.48, 0.48))
	if role in ["police", "swat"] and GameState.wanted_level >= 2 and target_actor == GameState.player and target_actor.get("current_vehicle") != null:
		var p_car: VehicleActor = target_actor.get("current_vehicle") as VehicleActor
		if p_car != null and is_instance_valid(p_car) and p_car.domain == "land" and not p_car.is_destroyed and randf() < 0.32:
			var intact_wheels: Array[int] = []
			for wi: int in range(4):
				if not p_car.tire_blown[wi]:
					intact_wheels.append(wi)
			if not intact_wheels.is_empty():
				var pick_w: int = intact_wheels[randi() % intact_wheels.size()]
				target = p_car.get_wheel_world_pos(pick_w) + Vector3(randf_range(-0.18, 0.18), randf_range(-0.08, 0.10), randf_range(-0.18, 0.18))
	var shot_dir: Vector3 = (target - muzzle).normalized() if target.distance_to(muzzle) > 0.25 else visuals.get_muzzle_forward()
	var world_p: Node3D = get_parent() as Node3D
	WeaponSystem.spawn_muzzle_flash(world_p, muzzle, shot_dir, wid)
	WeaponSystem.spawn_shell_casing(world_p, visuals.get_breech_global_pos(), visuals.get_weapon_right_dir(), wid)

	var mw_q := PhysicsRayQueryParameters3D.create(chest_n, muzzle, 1 | 4 | 16)
	mw_q.exclude = [get_rid()]
	mw_q.hit_from_inside = true
	mw_q.hit_back_faces = true
	var mw_hit: Dictionary = space.intersect_ray(mw_q)
	var ray_orig_n: Vector3 = chest_n if not mw_hit.is_empty() else muzzle
	var q := PhysicsRayQueryParameters3D.create(ray_orig_n, ray_orig_n + shot_dir * 65.0, 1 | 2 | 4 | 8 | 16)
	q.exclude = [get_rid()]
	q.hit_from_inside = true
	q.hit_back_faces = true
	var hit: Dictionary = space.intersect_ray(q)
	var end_p: Vector3 = target
	if not hit.is_empty():
		end_p = hit["position"]
		var hit_n: Vector3 = hit.get("normal", -shot_dir)
		var col: Object = hit["collider"]
		var surf_t: String = "concrete"
		if col is CharacterBody3D:
			surf_t = "flesh"
		elif col is VehicleActor:
			surf_t = "metal"
		WeaponSystem.spawn_surface_impact(world_p, end_p, hit_n, surf_t)
		var same_team_ff: bool = (col is NpcActor and ((role in ["police", "swat"] and (col as NpcActor).role in ["police", "swat"]) or (role == "gang" and (col as NpcActor).role == "gang")))
		if col != null and not same_team_ff and col.has_method("apply_damage"):
			var dmg: float = 0.0
			if col is VehicleActor:
				dmg = 42.0 if wid == "shotgun" else (28.0 if wid == "carbine" else (18.0 if wid == "smg" else 22.0))
			else:
				dmg = 15.0 if wid == "shotgun" else (10.5 if role == "swat" else (7.5 if role == "police" else 8.5))
			col.call("apply_damage", dmg, end_p, self)
	WeaponSystem.spawn_tracer(world_p, muzzle + shot_dir * 0.08, end_p, Color(1.0, 0.84, 0.44), 205.0)
	var npc_gun_sfx: String = "shotgun" if wid == "shotgun" else ("m4" if wid == "carbine" else ("uzi" if wid == "smg" else "pistol"))
	AudioManager.play_sfx_3d(npc_gun_sfx, global_position, -6.5, randf_range(0.95, 1.06), 72.0)


func panic_nearby(origin: Vector3) -> void:
	if is_dead or role == "clerk":
		return
	if role == "civ" and ai_state != "driver_call_police" and global_position.distance_to(origin) < 32.0:
		ai_state = "flee"
		_state_timer = 7.0
	elif role == "gang" and global_position.distance_to(origin) < 38.0:
		ai_state = "combat"


func apply_vehicle_hit(from_pos: Vector3, veh_vel: Vector3, attacker: Node) -> void:
	if is_dead or _veh_hit_cd > 0.0:
		return
	var impact_spd: float = veh_vel.length()
	if impact_spd < 1.25:
		return
	var was_down: bool = (_knockdown_timer > 0.0)
	_veh_hit_cd = 0.75 if was_down else 1.15
	_last_hit_from_vehicle = true
	var away: Vector3 = (global_position - from_pos)
	away.y = 0.0
	if away.length() > 0.05:
		away = away.normalized()
	else:
		away = Vector3(1.0, 0.0, 0.0)
	var dmg: float = 0.0
	if was_down:
		velocity = Vector3(veh_vel.x * 0.45 + away.x * 1.6, 1.15, veh_vel.z * 0.45 + away.z * 1.6)
		dmg = clampf(22.0 + impact_spd * 2.5, 24.0, 56.0)
		_knockdown_timer = maxf(_knockdown_timer, 1.45)
	elif impact_spd < 3.8:
		# 低速蹭碰：侧向推开踉跄，轻伤不倒地
		_dodge_vel = away * clampf(impact_spd * 1.15, 2.0, 3.8)
		_dodge_timer = 0.45
		velocity = Vector3(veh_vel.x * 0.42 + away.x * 2.0, 1.1, veh_vel.z * 0.42 + away.z * 2.0)
		dmg = lerpf(4.0, 11.0, clampf((impact_spd - 1.25) / 2.55, 0.0, 1.0))
	else:
		var launch_y: float = clampf(impact_spd * 0.30, 2.0, 7.6)
		velocity = Vector3(veh_vel.x * 0.78 + away.x * 2.2, launch_y, veh_vel.z * 0.78 + away.z * 2.2)
		if impact_spd < 11.5:
			# 市区常规车速撞击：撞翻在地（14~36 HP），爬起后逃跑或叫骂，绝不一碰即死
			dmg = lerpf(14.0, 36.0, clampf((impact_spd - 3.8) / 7.7, 0.0, 1.0))
			_knockdown_timer = 1.85
		elif impact_spd < 22.0:
			dmg = lerpf(36.0, 88.0, clampf((impact_spd - 11.5) / 10.5, 0.0, 1.0))
			_knockdown_timer = 2.20
		else:
			dmg = 88.0 + (impact_spd - 22.0) * 5.2
			_knockdown_timer = 2.40
		collision_layer = 0
		if visuals != null and is_instance_valid(visuals):
			visuals.start_knockdown(velocity, _knockdown_timer, int(get_instance_id()), false)
	var world_fx: Node = get_parent()
	if world_fx != null and impact_spd >= 4.2:
		WeaponSystem.spawn_impact_sparks(world_fx, global_position + Vector3(0.0, 0.95, 0.0), Color(0.88, 0.08, 0.12))
	AudioManager.play_sfx_3d("ped_hit_car", global_position, -6.5 if impact_spd < 4.0 else -3.5, randf_range(0.94, 1.06), 45.0)
	if randf() < 0.72:
		_play_voice("grunt", true)
	apply_damage(dmg, global_position + Vector3(0.0, 0.9, 0.0), attacker)
	_last_hit_from_vehicle = false


func apply_melee_damage(amount: float, hit_pos: Vector3, attacker: Node = null, force_knockdown: bool = false) -> void:
	_in_melee_hit = true
	_force_melee_knockdown = force_knockdown
	apply_damage(amount, hit_pos, attacker)
	_in_melee_hit = false
	_force_melee_knockdown = false


func apply_damage(amount: float, hit_pos: Vector3, attacker: Node = null) -> void:
	if is_dead:
		return
	var was_calling_911: bool = (ai_state == "driver_call_police")
	visuals.set_phone_visible(false)

	# 部位命中判定：仅远程枪械可触发头部爆头暴击，徒手与冷兵器按真实连招结算
	var rel_y: float = hit_pos.y - global_position.y
	var is_headshot: bool = (not _in_melee_hit and not _last_hit_from_vehicle and rel_y >= 1.44 and amount < 180.0)
	var final_dmg: float = amount * (2.65 if is_headshot else 1.0)
	if rel_y < 0.78 and not is_headshot and not _in_melee_hit:
		_leg_cripple_timer = 3.5

	hp -= final_dmg
	if hp > 0.0 and not _last_hit_from_vehicle:
		_play_voice("grunt")

	# 真实方向性 + 分部位受击硬直踉跄反馈（头部后仰护面 / 腹部弯腰收臂 / 侧肩扭转 / 腿部弯膝失衡！）
	if visuals != null and is_instance_valid(visuals):
		var hit_zone: String = "torso"
		if is_headshot:
			hit_zone = "head"
		elif rel_y < 0.78 and not _in_melee_hit:
			hit_zone = "legs"
		elif _in_melee_hit or (attacker != null and attacker is Node3D and global_position.distance_to((attacker as Node3D).global_position) < 2.3 and amount < 65.0):
			hit_zone = "melee"
		else:
			var local_hit: Vector3 = visuals.global_transform.basis.orthonormalized().transposed() * (hit_pos - global_position)
			if absf(local_hit.x) > 0.16:
				hit_zone = "left" if local_hit.x < 0.0 else "right"
		visuals.trigger_hit_flinch(hit_pos, 1.45 if is_headshot else clampf(0.85 + amount * 0.012, 0.85, 1.35), hit_zone)
		# 连招终结重击、钝器重挥或爆炸冲击击倒未死 NPC（撑地起身再战或逃跑）
		if hp > 0.0 and not _last_hit_from_vehicle and _knockdown_timer <= 0.0 and (_force_melee_knockdown or amount >= 68.0):
			_knockdown_timer = 1.85
			collision_layer = 0
			var kd_push := Vector3.ZERO
			if attacker is Node3D:
				var pd: Vector3 = global_position - (attacker as Node3D).global_position
				pd.y = 0.0
				if pd.length() > 0.05:
					kd_push = pd.normalized() * 2.8
			visuals.start_knockdown(velocity + kd_push + Vector3(0.0, 2.0, 0.0), _knockdown_timer, int(get_instance_id()), false)

	# 受击物理冲量反馈
	if attacker is Node3D and velocity.length() < 3.0:
		var push_dir: Vector3 = (global_position - (attacker as Node3D).global_position)
		push_dir.y = 0.0
		if push_dir.length() > 0.05:
			push_dir = push_dir.normalized()
			var knock_scale: float = 5.5 if amount > 90.0 else (3.2 if hp <= 0.0 else 1.4)
			velocity += Vector3(push_dir.x * knock_scale, 2.8 if amount > 90.0 else 1.1, push_dir.z * knock_scale)

	if role == "civ":
		if was_calling_911 and hp > 0.0:
			say_overhead("别动手！！我不报警了还不行吗！！", Color(1.0, 0.84, 0.30), 2.8)
			GameState.push_feed("事故车主", "车主受惊中断了 911 报警电话，落荒而逃！", Color(1.0, 0.82, 0.32))
		ai_state = "flee"
		_state_timer = 8.0
	elif role != "clerk":
		ai_state = "combat"

	for n: Node in get_tree().get_nodes_in_group("npcs"):
		if n != self and n.has_method("panic_nearby"):
			n.call("panic_nearby", hit_pos)

	var killed: bool = hp <= 0.0
	var from_player_team: bool = (attacker == GameState.player or (attacker != null and attacker.is_in_group("player_allies")))
	if from_player_team:
		GameState.notify_hit(killed, is_headshot)
		var used_gun: bool = (not _last_hit_from_vehicle) and (attacker == GameState.player and int(attacker.get("weapon_index")) > 0)
		if role in ["police", "swat"]:
			if killed:
				GameState.evaluate_crime("kill_police", global_position, {"exclude_npc": self})
			elif _last_hit_from_vehicle:
				GameState.evaluate_crime("hit_police_veh", global_position, {"exclude_npc": self})
			elif used_gun:
				GameState.evaluate_crime("shoot_police", global_position, {"exclude_npc": self})
			else:
				GameState.evaluate_crime("assault_police", global_position, {"exclude_npc": self})
		elif role in ["civ", "clerk"]:
			if _last_hit_from_vehicle:
				GameState.evaluate_crime("hit_civ_veh", global_position, {"fatal": killed, "exclude_npc": self})
			elif killed:
				GameState.evaluate_crime("kill_civ_gun" if used_gun else "kill_civ_melee", global_position, {"exclude_npc": self})
			else:
				GameState.evaluate_crime("assault_civ", global_position, {"exclude_npc": self})
		elif role == "gang" and killed:
			GameState.evaluate_crime("kill_gang", global_position, {"exclude_npc": self})

	if killed:
		_die(is_headshot)


func _die(was_headshot: bool = false) -> void:
	is_dead = true
	collision_layer = 0
	collision_mask = 1
	visuals.set_phone_visible(false)
	if was_headshot:
		say_overhead("★ HEADSHOT", Color(1.0, 0.84, 0.22), 1.0)
	elif _speech_label != null and is_instance_valid(_speech_label):
		_speech_label.visible = false

	visuals.start_ragdoll(velocity, get_instance_id())
	_play_voice("death", true)

	if GameState.spawner != null and GameState.spawner.has_method("spawn_loot_drop"):
		var cash_amt: int = 320 if role == "clerk" else (240 if role == "gang" else (160 if role in ["police", "swat"] else 55))
		GameState.spawner.call("spawn_loot_drop", global_position + Vector3(0.0, 0.35, 0.0), cash_amt, role not in ["civ", "clerk"])

	var tw: Tween = create_tween()
	tw.tween_interval(4.8)
	tw.tween_callback(queue_free)

extends CharacterBody3D
class_name PlayerController
## 玩家主控制器：第三人称步行/冲刺/跳跃、过肩瞄准、5 种武器射击与车载射击、随时拦车抢夺与多档追尾镜头

const STROLL_SPEED: float = 1.85 # ~6.7 km/h 街头漫步 (Alt)
const WALK_SPEED: float = 4.15   # ~14.9 km/h GTA 标准慢跑 (WASD)
const SPRINT_SPEED: float = 6.45 # ~23.2 km/h 全力战术冲刺 (Shift)
const CROUCH_SPEED: float = 2.45 # ~8.8 km/h 蹲伏潜行 (C)
const ADS_SPEED: float = 2.35    # ~8.5 km/h 越肩举枪沉稳横移
const JUMP_VELOCITY: float = 5.15
const GRAVITY: float = 17.5
const MOUSE_SENS: float = 0.0022

var max_hp: float = 150.0
var hp: float = 150.0
var max_armor: float = 100.0
var armor: float = 35.0
var is_wasted: bool = false

var current_vehicle: VehicleActor = null
var nearest_vehicle: VehicleActor = null
var nearest_trunk_vehicle: VehicleActor = null
var trunk_menu_open: bool = false
var nearest_shop: Dictionary = {}
var nearest_interior_prompt: Dictionary = {}

## 《罪恶都市 (1986)》汤米·维尔切蒂控制器：完整6格经典武器库、实时键盘作弊码输入、产业收购、步入式室内交互与全栖驾驶
var _cheat_buffer: String = ""
var weapon_index: int = 0
var clip_ammo: Array[int] = [0, 17, 30, 30, 7, 1, 0, 200]
var reserve_ammo: Array[int] = [0, 170, 300, 240, 64, 8, 0, 600]
var fire_cooldown: float = 0.0
var reload_timer: float = 0.0
var is_reloading: bool = false
var _aim_hold_timer: float = 0.0
var aim_target_locked: bool = false
var is_crouching: bool = false
var in_cover: bool = false
var _shoulder_side: float = 1.0
var _melee_combo: int = 0
var _melee_combo_reset: float = 0.0
var _boarding_vehicle: VehicleActor = null
var _boarding_timer: float = 0.0
var _boarding_door_pos: Vector3 = Vector3.ZERO
var _boarding_side: float = -1.0 # -1 左侧驾驶门, +1 右侧副驾门滑入驾驶位
var _boarding_duration: float = 0.62
var _boarding_is_bike: bool = false
var _player_knockdown_timer: float = 0.0
var _was_on_floor: bool = true
var _prev_vert_vel: float = 0.0
var _cover_normal: Vector3 = Vector3.ZERO
var _cover_is_high: bool = false
var _tab_hold_timer: float = 0.0
var _tab_was_held: bool = false

## 摄像机组件与状态
var cam_yaw_pivot: Node3D = null
var cam_pitch_pivot: Node3D = null
var spring_arm: SpringArm3D = null
var camera: Camera3D = null
var visuals: CharacterVisuals = null
var night_fill_light: OmniLight3D = null

var cam_yaw: float = 0.0
var cam_pitch: float = -0.14
var cam_mode: int = 0 # 0 = 标准追尾, 1 = 车内第一人称驾驶舱 (步行近景), 2 = 近景动作, 3 = 广角全景
var _last_fp_vehicle: VehicleActor = null
var _mouse_look_idle: float = 2.0
var _shake_strength: float = 0.0
var _cam_recoil_pitch: float = 0.0
var _cam_recoil_yaw: float = 0.0
var _crosshair_bloom: float = 0.0
var _delayed_reload_timer: float = 0.0
var _wasted_timer: float = 0.0
var _pivot_brake_timer: float = 0.0
var _turn_bank: float = 0.0
var _exit_vehicle_grace: float = 0.0
var _greet_cooldown: float = 0.0
var _surrender_timer: float = 0.0
var nearest_property: Dictionary = {}
var is_swimming: bool = false
var is_parachuting: bool = false
var _parachute_rig: Node3D = null
var _swim_splash_timer: float = 0.0

## 车内第一人称单手探窗射击组件与状态
var _fp_driveby_rig: Node3D = null
var _fp_arm_holder: Node3D = null
var _fp_pistol_node: Node3D = null
var _fp_pistol_slide: Node3D = null
var _fp_smg_node: Node3D = null
var _fp_smg_bolt: Node3D = null
var _fp_muzzle_marker: Marker3D = null
var _fp_muzzle_flash: Node3D = null
var _fp_muzzle_light: OmniLight3D = null
var _fp_lean_blend: float = 0.0
var _fp_lean_side: int = -1
var _fp_eye_offset_cur: Vector3 = Vector3.ZERO
var _fp_recoil: float = 0.0
var _fp_slide_kick: float = 0.0
var _fp_flash_timer: float = 0.0
var _fp_sway_phase: float = 0.0

## 高架特技飞跃慢动作电影镜头状态
var _stunt_cam_was_active: bool = false
var _stunt_force_fp: bool = false
var _stunt_orbit_prog: float = 0.0
var _stunt_cam_pos_smooth: Vector3 = Vector3.ZERO


func _ready() -> void:
	GameState.player = self
	collision_layer = 2
	collision_mask = 1 | 4 | 8 | 16
	add_to_group("player")
	add_to_group("damageable")

	_build_player_nodes()
	_equip_weapon(weapon_index)

	if DisplayServer.get_name() != "headless":
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _build_player_nodes() -> void:
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.38
	cap.height = 1.78
	cs.shape = cap
	cs.position = Vector3(0.0, 0.89, 0.0)
	add_child(cs)

	visuals = CharacterVisuals.new()
	visuals.name = "PlayerVisuals"
	add_child(visuals)
	refresh_protagonist_appearance()

	_parachute_rig = _build_parachute_canopy()
	_parachute_rig.visible = false
	visuals.add_child(_parachute_rig)

	# 独立顶层跟随的第三人称弹簧臂摄像机架，避免角色转身拉扯视角
	cam_yaw_pivot = Node3D.new()
	cam_yaw_pivot.name = "CamYawPivot"
	cam_yaw_pivot.top_level = true
	add_child(cam_yaw_pivot)

	cam_pitch_pivot = Node3D.new()
	cam_pitch_pivot.name = "CamPitchPivot"
	cam_yaw_pivot.add_child(cam_pitch_pivot)

	spring_arm = SpringArm3D.new()
	spring_arm.collision_mask = 1
	spring_arm.spring_length = 4.6
	spring_arm.margin = 0.25
	cam_pitch_pivot.add_child(spring_arm)

	camera = Camera3D.new()
	camera.current = true
	camera.fov = 68.0
	camera.far = 950.0
	spring_arm.add_child(camera)

	_fp_driveby_rig = _build_fp_driveby_rig()
	_fp_driveby_rig.visible = false
	camera.add_child(_fp_driveby_rig)

	# 夜间主角与近景柔和轮廓补光（无阴影大范围月色漫补光，确保在任何背光小巷或沙滩都清晰看清主角与脚下路面）
	night_fill_light = OmniLight3D.new()
	night_fill_light.name = "PlayerNightFill"
	night_fill_light.light_color = Color(0.88, 0.92, 1.0)
	night_fill_light.omni_range = 16.5
	night_fill_light.omni_attenuation = 1.35
	night_fill_light.shadow_enabled = false
	night_fill_light.position = Vector3(0.0, 3.2, 0.0)
	night_fill_light.visible = false
	add_child(night_fill_light)

	cam_yaw = rotation.y


func _unhandled_input(event: InputEvent) -> void:
	if is_wasted:
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if trunk_menu_open:
			_close_trunk_menu()
		elif GameState.weapon_wheel_open:
			GameState.weapon_wheel_open = false
		elif GameState.phone_open or GameState.world_map_open:
			# 交由 HudController 统一收起面板、恢复鼠标捕获与时间缩放，避免界面残留
			return
		elif DisplayServer.get_name() != "headless":
			var cur_mode: Input.MouseMode = Input.get_mouse_mode()
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if cur_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED)
		return

	if GameState.is_ui_blocking_input() or trunk_menu_open:
		return

	# 键盘 6 键快捷切 RPG-7 火箭筒（14 条原版罪恶都市作弊码已由 GameState 全局监听，避免重复触发）
	if event is InputEventKey and event.pressed and not event.echo:
		var kc: int = (event as InputEventKey).keycode
		if kc == KEY_6:
			if not is_swimming and current_vehicle == null:
				_equip_weapon(5)
				GameState.weapon_wheel_open = false

	if event is InputEventMouseButton and event.pressed:
		if DisplayServer.get_name() != "headless" and Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_cycle_carried_weapon(-1)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_cycle_carried_weapon(1)

	if event is InputEventMouseMotion and (Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED or DisplayServer.get_name() == "headless"):
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		cam_yaw -= mm.relative.x * MOUSE_SENS
		cam_pitch = clampf(cam_pitch - mm.relative.y * MOUSE_SENS, -1.15, 0.48)
		_mouse_look_idle = 0.0


func _physics_process(delta: float) -> void:
	_mouse_look_idle += delta
	if _exit_vehicle_grace > 0.0:
		_exit_vehicle_grace = maxf(0.0, _exit_vehicle_grace - delta)
	if _greet_cooldown > 0.0:
		_greet_cooldown = maxf(0.0, _greet_cooldown - delta)
	if _surrender_timer > 0.0:
		_surrender_timer = maxf(0.0, _surrender_timer - delta)
		velocity.x = move_toward(velocity.x, 0.0, delta * 14.0)
		velocity.z = move_toward(velocity.z, 0.0, delta * 14.0)
		if not is_on_floor():
			velocity.y -= GRAVITY * delta
		else:
			velocity.y = -0.4
		move_and_slide()
		if visuals != null and is_instance_valid(visuals):
			visuals.animate(delta, 0.0, false, 0.0, 0.0, 0.0, false, "hands_up")
		_update_camera(delta)
		if _surrender_timer <= 0.0:
			_finish_surrender_citation()
		return

	if is_wasted:
		_wasted_timer -= delta
		if visuals != null and is_instance_valid(visuals):
			var wf: bool = is_on_floor()
			velocity.x = move_toward(velocity.x, 0.0, delta * (10.5 if wf else 2.0))
			velocity.z = move_toward(velocity.z, 0.0, delta * (10.5 if wf else 2.0))
			if not wf:
				velocity.y -= GRAVITY * delta
			else:
				velocity.y = -0.4
			move_and_slide()
			visuals.update_ragdoll(delta, velocity, is_on_floor())
		_update_camera(delta)
		if _wasted_timer <= 0.0:
			_respawn_at_clinic()
		return

	if _player_knockdown_timer > 0.0:
		_player_knockdown_timer = maxf(0.0, _player_knockdown_timer - delta)
		var kf_p: bool = is_on_floor()
		var kdrag_p: float = 8.5 if kf_p else 1.4
		velocity.x = move_toward(velocity.x, 0.0, delta * kdrag_p)
		velocity.z = move_toward(velocity.z, 0.0, delta * kdrag_p)
		if not kf_p:
			velocity.y -= GRAVITY * delta
		elif velocity.y < -2.2:
			velocity.y = -velocity.y * 0.22
		else:
			velocity.y = -0.4
		move_and_slide()
		if visuals != null and is_instance_valid(visuals):
			var still_down: bool = visuals.update_knockdown(delta, velocity, is_on_floor())
			if not still_down:
				_player_knockdown_timer = 0.0
		_update_camera(delta)
		return

	_handle_hotkeys()
	_scan_nearby_interactables()
	_update_timers(delta)
	if night_fill_light != null:
		var nf: float = maxf(GameState.night_factor, GameState.rain_intensity * 0.45)
		night_fill_light.visible = nf > 0.04
		if night_fill_light.visible:
			night_fill_light.light_energy = (0.20 if current_vehicle != null else 0.44) * nf

	if current_vehicle != null and is_instance_valid(current_vehicle):
		if trunk_menu_open:
			_close_trunk_menu()
		_process_driving_state(delta)
	elif _boarding_vehicle != null:
		_process_boarding_vehicle(delta)
	else:
		if _last_fp_vehicle != null and is_instance_valid(_last_fp_vehicle):
			_last_fp_vehicle.set_first_person_interior_mode(false)
			_last_fp_vehicle = null
		current_vehicle = null
		AudioManager.update_radio_playback(false, "")
		_process_on_foot_state(delta)

	_update_camera(delta)
	_update_aim_target_lock()


func is_in_first_person_vehicle() -> bool:
	return current_vehicle != null and is_instance_valid(current_vehicle) and cam_mode == 1


func _handle_hotkeys() -> void:
	if Input.is_action_just_pressed("camera_toggle"):
		if current_vehicle != null and is_instance_valid(current_vehicle) and current_vehicle.is_stunt_jumping:
			_stunt_force_fp = not _stunt_force_fp
			var s_label: String = "车内第一人称慢动作视角" if _stunt_force_fp else "高架特技飞跃电影慢动作镜头"
			GameState.push_feed("特技摄像机", "已切换至：%s" % s_label, Color(0.18, 0.96, 0.90))
			return
		cam_mode = (cam_mode + 1) % 4
		if current_vehicle != null and is_instance_valid(current_vehicle):
			if cam_mode == 1:
				cam_yaw = current_vehicle.rotation.y
				cam_pitch = -0.055
			var veh_names: Array[String] = ["标准追尾视角", "车内第一人称驾驶舱视角", "近景动作视角", "广角全景视角"]
			GameState.push_feed("摄像机", "已切换至：%s" % veh_names[cam_mode], Color(0.55, 0.88, 1.0))
		else:
			var foot_names: Array[String] = ["标准追尾视角", "近景越肩视角", "紧凑动作视角", "广角全景视角"]
			GameState.push_feed("摄像机", "已切换至：%s" % foot_names[cam_mode], Color(0.55, 0.88, 1.0))

	if Input.is_action_just_pressed("wanted_boost") and not GameState.is_ui_blocking_input():
		GameState.trigger_helicopter_wanted_pursuit()

	if Input.is_action_just_pressed("roadblock_trigger") and not GameState.is_ui_blocking_input():
		GameState.trigger_police_roadblock_pursuit()

	if Input.is_action_just_pressed("stunt_lineup") and not GameState.is_ui_blocking_input():
		teleport_to_next_stunt_runway()

	if Input.is_action_just_pressed("drop_car") and not GameState.is_ui_blocking_input():
		if GameState.spawner != null and GameState.spawner.has_method("spawn_player_supercar_drop"):
			GameState.spawner.call("spawn_player_supercar_drop")
	if Input.is_action_just_pressed("drop_heli") and not GameState.is_ui_blocking_input():
		if GameState.spawner != null and GameState.spawner.has_method("spawn_player_heli_drop"):
			GameState.spawner.call("spawn_player_heli_drop")
	if Input.is_action_just_pressed("drop_boat") and not GameState.is_ui_blocking_input():
		if GameState.spawner != null and GameState.spawner.has_method("spawn_player_boat_drop"):
			GameState.spawner.call("spawn_player_boat_drop")

	if Input.is_action_just_pressed("help_toggle"):
		GameState.help_overlay_expanded = not GameState.help_overlay_expanded

	if Input.is_action_just_pressed("char_switch") and not GameState.is_ui_blocking_input() and _boarding_vehicle == null:
		if trunk_menu_open:
			_close_trunk_menu()
		GameState.switch_protagonist()
		return

	if Input.is_action_just_pressed("focus_toggle") and not GameState.is_ui_blocking_input():
		GameState.set_focus_mode(not GameState.focus_active)

	if trunk_menu_open:
		_handle_trunk_menu_hotkeys()
		return

	if GameState.is_ui_blocking_input():
		return

	# 徒手时按住右键越肩瞄准：自动快速拔出随身副武器进入 GTA 越肩瞄准姿态
	if Input.is_action_just_pressed("aim"):
		var side_idx: int = _get_carried_sidearm_index()
		if weapon_index == 0:
			_equip_weapon(side_idx)
		elif (current_vehicle != null or is_swimming) and not bool(WeaponSystem.WEAPONS[weapon_index]["drive_by"]):
			_equip_weapon(side_idx)

	if Input.is_action_just_pressed("weapon_1"):
		_equip_weapon(0)
		GameState.weapon_wheel_open = false
	elif Input.is_action_just_pressed("weapon_2"):
		_equip_weapon(1)
		GameState.weapon_wheel_open = false
	elif Input.is_action_just_pressed("weapon_3"):
		_equip_weapon(2)
		GameState.weapon_wheel_open = false
	elif Input.is_action_just_pressed("weapon_4"):
		if not is_swimming and current_vehicle == null:
			_equip_weapon(3)
		else:
			_equip_weapon(2)
		GameState.weapon_wheel_open = false
	elif Input.is_action_just_pressed("weapon_5"):
		if current_vehicle != null and current_vehicle.vehicle_type == "buzzard_heli":
			weapon_index = 4 if weapon_index != 4 else 1
		elif not is_swimming and current_vehicle == null:
			_equip_weapon(4)
		else:
			GameState.weapon_wheel_open = not GameState.weapon_wheel_open
	elif Input.is_action_just_pressed("weapon_6"):
		if not is_swimming and current_vehicle == null:
			_equip_weapon(5)
		else:
			_equip_weapon(2)
		GameState.weapon_wheel_open = false
	elif Input.is_action_just_pressed("weapon_7"):
		if not is_swimming and current_vehicle == null:
			_equip_weapon(6)
		GameState.weapon_wheel_open = false
	elif Input.is_action_just_pressed("weapon_8"):
		if not is_swimming and current_vehicle == null:
			_equip_weapon(7)
		else:
			_equip_weapon(2)
		GameState.weapon_wheel_open = false

	# C 键步行切换战术蹲伏潜行（缩小受弹与脚步动静）
	if current_vehicle == null and not is_swimming and not is_parachuting and Input.is_action_just_pressed("crouch_toggle"):
		is_crouching = not is_crouching
		if not is_crouching:
			in_cover = false

	# Q 键：举枪瞄准时左右切肩视角；未瞄准时靠近掩体切换贴墙掩护
	if current_vehicle == null and Input.is_action_just_pressed("cover_shoulder"):
		if is_reticle_visible():
			_shoulder_side = -_shoulder_side
		else:
			_toggle_cover_stance()

	# H 键：步行徒手时朝附近市民打招呼或安抚路怒车主
	if current_vehicle == null and Input.is_action_just_pressed("horn"):
		_try_street_greet_or_defuse()

	# X 键：步行 1 星非暴力通缉时可举手投降缴纳罚单免于交火；驾车时仍为切换下一电台
	if Input.is_action_just_pressed("radio_next"):
		if current_vehicle != null:
			GameState.cycle_radio_station(1, true)
			current_vehicle.radio_station_idx = GameState.radio_station_index
		elif GameState.wanted_level == 1 and not GameState.violent_crime_committed:
			_surrender_minor_offense()
		else:
			GameState.push_feed("1986 车载电台", "登上跑车、游艇或直升机即可收听 Flash FM / Fever 105 / V-Rock 等经典电台！", Color(1.0, 0.42, 0.82))
	elif Input.is_action_just_pressed("radio_prev") and current_vehicle != null:
		GameState.cycle_radio_station(-1, true)
		current_vehicle.radio_station_idx = GameState.radio_station_index

	if Input.is_action_just_pressed("reload"):
		if current_vehicle != null and not Input.is_action_pressed("aim"):
			GameState.cycle_radio_station(1, true)
			current_vehicle.radio_station_idx = GameState.radio_station_index
		else:
			_start_reload()

	if Input.is_action_just_pressed("interact"):
		if _boarding_vehicle != null:
			cancel_boarding_vehicle()
		elif current_vehicle != null:
			if not GameState.pay_n_spray_busy:
				exit_current_vehicle()
		elif nearest_vehicle != null:
			start_boarding_vehicle(nearest_vehicle)

	if Input.is_action_just_pressed("shop_buy"):
		execute_primary_b_interaction()


func _process_on_foot_state(delta: float) -> void:
	AudioManager.update_vehicle_engine(false, 0.0, false)
	visuals.visible = true
	collision_layer = 2

	var in_vec := Vector2.ZERO
	if not GameState.is_ui_blocking_input():
		in_vec.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
		in_vec.y = Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	if in_vec.length() > 1.0:
		in_vec = in_vec.normalized()

	var gun_aiming: bool = is_reticle_visible() and not is_parachuting
	var sprinting: bool = Input.is_action_pressed("sprint") and not gun_aiming and not Input.is_action_pressed("walk_slow")
	if sprinting and is_crouching:
		is_crouching = false
		in_cover = false
	var strolling: bool = Input.is_action_pressed("walk_slow") and not gun_aiming
	var target_spd: float = WALK_SPEED
	if is_swimming:
		target_spd = (2.8 if gun_aiming else (5.8 if sprinting else 4.0))
	elif is_parachuting:
		target_spd = 15.5
	elif gun_aiming:
		target_spd = ADS_SPEED * (0.82 if is_crouching else 1.0)
	elif is_crouching:
		target_spd = CROUCH_SPEED
	elif sprinting:
		target_spd = SPRINT_SPEED
	elif strolling:
		target_spd = STROLL_SPEED

	var cam_basis := Basis(Vector3.UP, cam_yaw)
	var move_dir: Vector3 = (cam_basis * Vector3(in_vec.x, 0.0, in_vec.y))
	move_dir.y = 0.0
	if move_dir.length() > 0.001:
		move_dir = move_dir.normalized()

	# 检测深水游泳状态：水深超过胸口 (y < -1.12) 进入水平蛙泳/踩水；游向浅滩 (水底 > -1.02) 自然站起涉水上岸
	var was_swimming: bool = is_swimming
	var space_w: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var w_floor_q := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 1.4, 0.0), global_position + Vector3(0.0, -3.5, 0.0), 1)
	var w_floor_hit: Dictionary = space_w.intersect_ray(w_floor_q)
	var floor_y_below: float = float(w_floor_hit["position"].y) if not w_floor_hit.is_empty() else -8.5

	if not is_parachuting:
		if not is_swimming and global_position.y < -1.10 and floor_y_below < -1.08:
			is_swimming = true
		elif is_swimming and floor_y_below > -1.00:
			is_swimming = false
			global_position.y = maxf(global_position.y, floor_y_below + 0.06)
	else:
		is_swimming = false

	if was_swimming != is_swimming:
		if is_swimming:
			is_crouching = false
			in_cover = false
			if weapon_index > 0 and not bool(WeaponSystem.WEAPONS[weapon_index]["swim_fire"]):
				weapon_index = 0
		_refresh_carried_visuals()

	var cur_horiz := Vector3(velocity.x, 0.0, velocity.z)
	var cur_spd: float = cur_horiz.length()
	if _pivot_brake_timer > 0.0:
		_pivot_brake_timer = maxf(0.0, _pivot_brake_timer - delta)
	elif is_on_floor() and not is_swimming and cur_spd > 3.1 and move_dir.length() > 0.2:
		if cur_horiz.normalized().dot(move_dir) < -0.42:
			_pivot_brake_timer = 0.14

	if is_parachuting:
		var glide_fwd: Vector3 = -Basis(Vector3.UP, visuals.rotation.y).z
		var desired_glide: Vector3 = (move_dir if move_dir.length() > 0.1 else glide_fwd * 0.55) * target_spd
		velocity.x = move_toward(velocity.x, desired_glide.x, 11.0 * delta)
		velocity.z = move_toward(velocity.z, desired_glide.z, 11.0 * delta)
	elif is_swimming:
		velocity.x = move_toward(velocity.x, move_dir.x * target_spd, 10.5 * delta)
		velocity.z = move_toward(velocity.z, move_dir.z * target_spd, 10.5 * delta)
	elif not is_on_floor():
		velocity.x = move_toward(velocity.x, move_dir.x * target_spd, 4.2 * delta)
		velocity.z = move_toward(velocity.z, move_dir.z * target_spd, 4.2 * delta)
	elif _pivot_brake_timer > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, 22.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 22.0 * delta)
	elif move_dir.length() > 0.02:
		var accel_step: float = 9.5 if sprinting else 14.2
		velocity.x = move_toward(velocity.x, move_dir.x * target_spd, accel_step * delta)
		velocity.z = move_toward(velocity.z, move_dir.z * target_spd, accel_step * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 18.5 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 18.5 * delta)

	if is_swimming:
		is_parachuting = false
		var target_swim_y: float = -1.10 + sin(Time.get_ticks_msec() * 0.0036) * 0.03
		velocity.y = (target_swim_y - global_position.y) * 9.5
		if not GameState.is_ui_blocking_input() and Input.is_action_just_pressed("jump_handbrake"):
			# 检测面前或身旁 2.5m 是否有码头或堤岸可供攀爬上岸
			var fwd_chk: Vector3 = -Basis(Vector3.UP, visuals.rotation.y).z
			for chk_dir: Vector3 in [fwd_chk, move_dir, Vector3(1, 0, 0), Vector3(-1, 0, 0)]:
				if chk_dir.length() < 0.1:
					continue
				var ledge_p: Vector3 = global_position + chk_dir.normalized() * 2.1 + Vector3(0.0, 2.2, 0.0)
				var lq := PhysicsRayQueryParameters3D.create(ledge_p, ledge_p + Vector3(0.0, -2.5, 0.0), 1)
				var lhit: Dictionary = space_w.intersect_ray(lq)
				if not lhit.is_empty() and float(lhit["position"].y) >= -0.22 and float(lhit["position"].y) <= 0.65:
					global_position = Vector3(ledge_p.x, float(lhit["position"].y) + 0.25, ledge_p.z)
					velocity.y = 2.0
					is_swimming = false
					break
	elif is_on_floor():
		if is_parachuting:
			is_parachuting = false
			GameState.push_feed("高空跳伞", "滑翔翼伞已安全收拢着陆！", Color(0.14, 0.96, 0.88))
		if not GameState.is_ui_blocking_input() and Input.is_action_just_pressed("jump_handbrake"):
			velocity.y = JUMP_VELOCITY
		else:
			velocity.y = -0.5
	else:
		# 摩天大楼纵身跃下或高空跳机时，按空格展开霓虹翼伞！
		if not is_parachuting and global_position.y > 11.0 and velocity.y < -2.5 and not GameState.is_ui_blocking_input() and Input.is_action_just_pressed("jump_handbrake"):
			is_parachuting = true
			AudioManager.play_sfx("car_door", -4.0, 1.35)
			GameState.push_feed("高空跳伞", "已展开罪恶霓虹滑翔翼伞！WASD 操控滑翔方向", Color(1.0, 0.34, 0.78))
		if is_parachuting:
			var sink_rate: float = -3.4 if Input.is_action_pressed("move_back") else (-7.2 if Input.is_action_pressed("sprint") else -4.8)
			velocity.y = move_toward(velocity.y, sink_rate, 26.0 * delta)
		else:
			velocity.y -= GRAVITY * delta

	if _parachute_rig != null:
		_parachute_rig.visible = is_parachuting
	if is_swimming and cur_spd > 0.4:
		_swim_splash_timer -= delta
		if _swim_splash_timer <= 0.0:
			_swim_splash_timer = 0.14
			_spawn_swim_foam_drop()

	var pre_slide_vy: float = velocity.y
	move_and_slide()
	var on_floor_now: bool = is_on_floor()
	if not _was_on_floor and on_floor_now and not is_swimming:
		var impact_v: float = maxf(absf(pre_slide_vy), absf(_prev_vert_vel))
		if impact_v >= 2.4:
			visuals.trigger_landing(impact_v)
			if impact_v > 7.5:
				add_camera_shake(clampf((impact_v - 7.0) * 0.025, 0.04, 0.22))
				AudioManager.play_sfx("melee", -11.0, 0.72)
	_was_on_floor = on_floor_now
	_prev_vert_vel = velocity.y
	visuals.set_airborne_state(not on_floor_now and not is_swimming, velocity.y, is_parachuting)

	# 角色朝向与身体跑动倾侧 (Banking & Lean)
	var prev_vis_yaw: float = visuals.rotation.y
	var active_cat_m: String = String(WeaponSystem.WEAPONS[weapon_index]["category"])
	var melee_fighting: bool = (not GameState.is_ui_blocking_input() and active_cat_m == "melee" and Input.is_action_pressed("fire"))
	if gun_aiming or melee_fighting:
		visuals.rotation.y = lerp_angle(visuals.rotation.y, cam_yaw, clampf(delta * 20.0, 0.0, 1.0))
	elif move_dir.length() > 0.08:
		var move_yaw: float = atan2(-move_dir.x, -move_dir.z)
		var turn_spd: float = 7.8 if sprinting else 10.5
		visuals.rotation.y = lerp_angle(visuals.rotation.y, move_yaw, clampf(delta * turn_spd, 0.0, 1.0))

	if in_cover and (move_dir.length() > 0.78 or sprinting or is_swimming):
		in_cover = false

	if in_cover:
		if gun_aiming:
			visuals.set_cover_state("peek_side" if _cover_is_high else "peek_over", _shoulder_side)
		else:
			if _cover_normal.length() > 0.1:
				visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-_cover_normal.x, -_cover_normal.z), clampf(delta * 14.0, 0.0, 1.0))
			visuals.set_cover_state("hug_high" if _cover_is_high else "hug_low", _shoulder_side)
	else:
		visuals.set_cover_state("", _shoulder_side)

	var yaw_delta: float = wrapf(visuals.rotation.y - prev_vis_yaw, -PI, PI) / maxf(delta, 0.001)
	var horiz_spd: float = Vector2(velocity.x, velocity.z).length()
	var target_bank: float = 0.0 if gun_aiming else clampf(-yaw_delta * (horiz_spd / SPRINT_SPEED) * 0.032, -0.14, 0.14)
	_turn_bank = lerpf(_turn_bank, target_bank, clampf(delta * 9.0, 0.0, 1.0))
	var fwd_lean: float = -0.085 if (sprinting and horiz_spd > 4.5) else (-0.03 if horiz_spd > 2.0 and not gun_aiming else 0.0)
	var r_time_max: float = maxf(0.05, float(WeaponSystem.WEAPONS[weapon_index]["reload_time"]))
	var r_prog: float = clampf(1.0 - reload_timer / r_time_max, 0.0, 1.0) if is_reloading else 0.0

	# 近墙枪管防穿墙检测：朝人物正前/瞄准方向做近距射线，靠近墙面/立柱时平滑触发 CQB 贴胸收枪
	var wall_obs: float = 0.0
	var active_wid_w: String = String(WeaponSystem.WEAPONS[weapon_index]["id"])
	if not is_swimming and not is_parachuting and not in_cover and active_wid_w not in ["fists", "katana", ""]:
		var barrel_reach: float = 0.72 if active_wid_w in ["pistol", "smg"] else (1.24 if active_wid_w in ["rpg", "minigun"] else 1.08)
		var sh_origin: Vector3 = global_position + Vector3(0.0, 1.02 if is_crouching else 1.38, 0.0)
		var fwd_w: Vector3 = -Basis(Vector3.UP, visuals.rotation.y).z.normalized()
		var wq := PhysicsRayQueryParameters3D.create(sh_origin, sh_origin + fwd_w * barrel_reach, 1 | 4 | 16)
		wq.exclude = [get_rid()]
		wq.hit_from_inside = true
		wq.hit_back_faces = true
		var wh: Dictionary = get_world_3d().direct_space_state.intersect_ray(wq)
		if not wh.is_empty():
			var wd: float = sh_origin.distance_to(wh["position"])
			wall_obs = clampf((barrel_reach - wd) / maxf(0.42, barrel_reach - 0.36), 0.0, 1.0)
	visuals.set_wall_obstruct(wall_obs)
	visuals.animate(delta, horiz_spd, gun_aiming, cam_pitch, _turn_bank, fwd_lean, is_swimming, "", is_crouching, in_cover, is_reloading, r_prog)

	# 射击输入处理（支持水上单手副武器踩水射击；跳伞中不可开枪）
	if not GameState.is_ui_blocking_input() and not trunk_menu_open and not is_parachuting:
		var wcfg: Dictionary = WeaponSystem.WEAPONS[weapon_index]
		if not is_swimming or bool(wcfg["swim_fire"]):
			var want_fire: bool = Input.is_action_pressed("fire") if bool(wcfg["auto"]) else Input.is_action_just_pressed("fire")
			if want_fire:
				fire_active_weapon(false)
	_check_interior_robbery_aim()


func _process_driving_state(delta: float) -> void:
	is_parachuting = false
	is_swimming = false
	if _parachute_rig != null:
		_parachute_rig.visible = false
	collision_layer = 0
	velocity = Vector3.ZERO
	global_position = current_vehicle.global_position + Vector3(0.0, 0.5, 0.0)

	var open_cockpit: bool = current_vehicle.has_method("has_open_cockpit") and bool(current_vehicle.call("has_open_cockpit"))
	var show_driver: bool = open_cockpit and not is_in_first_person_vehicle()
	visuals.visible = show_driver
	if show_driver:
		var seat_info: Dictionary = current_vehicle.call("get_seat_local_pose", false) if current_vehicle.has_method("get_seat_local_pose") else {"pos": Vector3(-0.42, 0.56, 0.25), "scale": 0.80}
		var seat_local: Vector3 = seat_info["pos"]
		var seat_scale: float = float(seat_info["scale"])
		var ref_xf: Transform3D = current_vehicle.visual_root.global_transform if (current_vehicle.visual_root != null and is_instance_valid(current_vehicle.visual_root)) else current_vehicle.global_transform
		var seat_world: Vector3 = ref_xf * seat_local
		visuals.global_transform = Transform3D(ref_xf.basis.orthonormalized(), seat_world)
		visuals.set_seated_scale(seat_scale)
		if current_vehicle.has_method("get_steering_grip_world_targets"):
			var grips: Dictionary = current_vehicle.call("get_steering_grip_world_targets")
			visuals.set_steering_ik_targets(true, grips["left"], grips["right"], float(grips["recline"]))
		var drive_gesture: String = "riding_bike" if (current_vehicle.has_method("is_motorcycle") and bool(current_vehicle.call("is_motorcycle"))) else "sitting_driver"
		var veh_spd_norm: float = clampf(absf(current_vehicle.current_speed) / maxf(12.0, current_vehicle.max_speed), 0.0, 1.0)
		var is_rev: bool = current_vehicle.current_speed < -0.65
		var db_active: bool = (_aim_hold_timer > 0.0 or Input.is_action_pressed("aim")) and bool(WeaponSystem.WEAPONS[weapon_index]["drive_by"])
		var rel_db_yaw: float = wrapf(cam_yaw - current_vehicle.rotation.y, -PI, PI)
		visuals.set_vehicle_drive_state(veh_spd_norm, current_vehicle.steer_input, is_rev, rel_db_yaw, db_active)
		visuals.animate(delta, 0.0, db_active, cam_pitch, current_vehicle.steer_input, 0.0, false, drive_gesture)
	else:
		visuals.set_steering_ik_targets(false)
		visuals.position = Vector3.ZERO
		visuals.set_seated_scale(1.0)

	var spd_ratio: float = absf(current_vehicle.current_speed) / maxf(1.0, current_vehicle.max_speed)
	var throttle_load: float = Input.get_action_strength("move_forward") if (not GameState.is_ui_blocking_input() and not GameState.pay_n_spray_busy) else 0.0
	AudioManager.update_vehicle_engine(true, current_vehicle.engine_rpm, throttle_load, spd_ratio, current_vehicle.domain)
	AudioManager.update_radio_playback(true, String(GameState.get_current_radio()["id"]))

	# Rhino 重型坦克 120mm 主炮发射（鼠标左键）
	if not GameState.is_ui_blocking_input() and not GameState.pay_n_spray_busy and current_vehicle.vehicle_type == "rhino_tank":
		if Input.is_action_just_pressed("fire"):
			current_vehicle.call("fire_tank_cannon", get_parent())
	# 车载/艇载/摩托瞄准与探窗射击（自动快速拔出随身副武器）
	elif not GameState.is_ui_blocking_input() and not GameState.pay_n_spray_busy and current_vehicle.vehicle_type != "buzzard_heli":
		if (Input.is_action_pressed("aim") or Input.is_action_just_pressed("fire")) and not bool(WeaponSystem.WEAPONS[weapon_index]["drive_by"]):
			_equip_weapon(_get_carried_sidearm_index())
		var wcfg: Dictionary = WeaponSystem.WEAPONS[weapon_index]
		if bool(wcfg["drive_by"]):
			if Input.is_action_pressed("aim"):
				_aim_hold_timer = 0.22
			var want_shot: bool = Input.is_action_pressed("fire") if bool(wcfg["auto"]) else (Input.is_action_just_pressed("fire") or (Input.is_action_pressed("fire") and Input.is_action_pressed("aim")))
			if want_shot:
				fire_active_weapon(true)


func start_boarding_vehicle(veh: VehicleActor) -> void:
	if veh == null or not is_instance_valid(veh) or not veh.can_be_hijacked():
		return
	is_crouching = false
	in_cover = false
	if trunk_menu_open:
		_close_trunk_menu()
	# 水上船只与直升机直接登乘；陆地汽车与摩托执行真实拉门/低头迈腿/跨骑过渡动画
	if veh.domain != "land" or is_swimming:
		enter_vehicle(veh)
		return
	_boarding_vehicle = veh
	_boarding_is_bike = veh.has_method("is_motorcycle") and bool(veh.call("is_motorcycle"))
	_boarding_duration = 0.48 if _boarding_is_bike else 0.62
	_boarding_timer = _boarding_duration
	# 上车过渡期间立即关闭玩家碰撞层，避免胶囊体顶推车身导致“一上车就横向漂移”
	collision_layer = 0
	velocity = Vector3.ZERO
	var side_dot: float = (global_position - veh.global_position).dot(veh.global_transform.basis.x)
	_boarding_side = 1.0 if side_dot > 0.25 else -1.0
	var door_world: Vector3 = veh.global_position + veh.global_transform.basis.x * (_boarding_side * (veh.get_half_width() + 0.55))
	_boarding_door_pos = Vector3(door_world.x, global_position.y, door_world.z)
	if not _boarding_is_bike and veh.has_method("pulse_door_open"):
		veh.call("pulse_door_open", 1 if _boarding_side > 0.0 else 0)
	if veh.has_ai_driver and veh.has_method("eject_driver_for_carjack"):
		veh.call("eject_driver_for_carjack")
	if not _boarding_is_bike:
		AudioManager.play_sfx("car_door", -4.0, 1.04)


func cancel_boarding_vehicle() -> void:
	if _boarding_vehicle == null:
		return
	_boarding_vehicle = null
	_boarding_timer = 0.0
	collision_layer = 2
	if visuals != null and is_instance_valid(visuals):
		visuals.set_vehicle_transition("", 0.0, -1.0)


func _process_boarding_vehicle(delta: float) -> void:
	if _boarding_vehicle == null or not is_instance_valid(_boarding_vehicle) or not _boarding_vehicle.can_be_hijacked():
		cancel_boarding_vehicle()
		return
	collision_layer = 0
	var prog_before: float = clampf(1.0 - (_boarding_timer / maxf(0.12, _boarding_duration)), 0.0, 1.0)
	# 经典罪恶都市手感：上车前半段按 WASD 可立刻中途取消上车转身走开，不强行锁死动作
	if prog_before < 0.62 and not GameState.is_ui_blocking_input():
		var move_cancel := Vector2(
			Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
			Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
		)
		if move_cancel.length() > 0.35:
			cancel_boarding_vehicle()
			return
	_boarding_timer -= delta
	var prog: float = clampf(1.0 - (_boarding_timer / maxf(0.12, _boarding_duration)), 0.0, 1.0)
	var door_off: float = _boarding_vehicle.get_half_width() + (0.34 if _boarding_is_bike else 0.46)
	var door_world: Vector3 = _boarding_vehicle.global_position + _boarding_vehicle.global_transform.basis.x * (_boarding_side * door_off)
	var seat_world: Vector3 = _boarding_vehicle.global_position + Vector3(0.0, 0.22, 0.0)
	if _boarding_vehicle.has_method("get_seat_local_pose"):
		var sinfo: Dictionary = _boarding_vehicle.call("get_seat_local_pose", false)
		var ref_xf: Transform3D = _boarding_vehicle.visual_root.global_transform if (_boarding_vehicle.visual_root != null and is_instance_valid(_boarding_vehicle.visual_root)) else _boarding_vehicle.global_transform
		seat_world = ref_xf * (sinfo["pos"] as Vector3)
	var slide_t: float = clampf((prog - 0.68) / 0.32, 0.0, 1.0) if not _boarding_is_bike else clampf((prog - 0.40) / 0.60, 0.0, 1.0)
	slide_t = slide_t * slide_t * (3.0 - 2.0 * slide_t)
	var target_pos: Vector3 = Vector3(door_world.x, maxf(0.18, _boarding_vehicle.global_position.y + 0.12), door_world.z).lerp(Vector3(seat_world.x, maxf(0.18, _boarding_vehicle.global_position.y + 0.14), seat_world.z), slide_t)
	global_position = global_position.lerp(target_pos, clampf(delta * 14.0, 0.0, 1.0))
	var to_car: Vector3 = _boarding_vehicle.global_position - global_position
	var face_door_yaw: float = atan2(-to_car.x, -to_car.z) if Vector2(to_car.x, to_car.z).length() > 0.1 else visuals.rotation.y
	var desired_yaw: float = lerp_angle(face_door_yaw, _boarding_vehicle.rotation.y, slide_t)
	visuals.rotation.y = lerp_angle(visuals.rotation.y, desired_yaw, delta * 15.0)
	var mode_str: String = "entering_bike" if _boarding_is_bike else "entering_car"
	visuals.set_vehicle_transition(mode_str, prog, _boarding_side)
	visuals.animate(delta, 0.0, false, 0.0, 0.0, 0.0, false, mode_str)
	if _boarding_timer <= 0.0:
		var target_v: VehicleActor = _boarding_vehicle
		_boarding_vehicle = null
		visuals.set_vehicle_transition("", 0.0, -1.0)
		enter_vehicle(target_v)


func enter_vehicle(veh: VehicleActor) -> void:
	if veh == null or not is_instance_valid(veh) or not veh.can_be_hijacked():
		collision_layer = 2
		return
	_boarding_vehicle = null
	is_crouching = false
	in_cover = false
	collision_layer = 0
	velocity = Vector3.ZERO
	current_vehicle = veh
	is_parachuting = false
	is_swimming = false
	veh.hijack_by_player(self)
	cam_yaw = veh.rotation.y
	if cam_mode == 1:
		cam_pitch = -0.055
	GameState.set_radio_station(veh.radio_station_idx, true, true)
	AudioManager.update_radio_playback(true, String(GameState.get_current_radio()["id"]))
	if veh.domain == "air":
		var w_hint: String = " · 左键机炮 / Q 火箭弹" if veh.vehicle_type == "buzzard_heli" else (" · 鼠标瞄准炮塔 / 左键 120mm 主炮" if veh.vehicle_type == "rhino_tank" else "")
		GameState.push_feed("航空驾驶", "已登机：%s（V 驾驶舱视角 / 空格爬升 / Shift·C 下降%s）" % [veh.display_name, w_hint], Color(0.18, 0.94, 0.98))
	elif veh.domain == "water":
		GameState.push_feed("航海驾驶", "已掌舵：%s（V 驾驶舱视角 / WASD 航行 / 靠岸按 F 登岸）" % veh.display_name, Color(0.10, 0.96, 0.86))
	elif veh.vehicle_type == "vice_taxi":
		GameState.push_feed("考夫曼出租车", "已驾驶考夫曼出租车！按 [B] 开启【出租车拉客赚外快】· 按 Q 切 1986 电台", Color(1.0, 0.84, 0.22))
	elif veh.vehicle_type == "vcpd_cruiser":
		GameState.push_feed("VCPD 巡逻警车", "已驾驶警车！按 [B] 开启【罪恶都市义警追缉】· 左键可探窗扫射", Color(0.28, 0.72, 1.0))
	else:
		GameState.push_feed("1986 罪恶都市驾驶", "已驾驶：%s（Q/R 切电台 · 左键探窗扫射 · V 切车内视角 · 高速按 F 跳车）" % veh.display_name, Color(1.0, 0.48, 0.82))


func exit_current_vehicle() -> void:
	GameState.set_stunt_slowmo(false)
	if _fp_driveby_rig != null:
		_fp_driveby_rig.visible = false
	if current_vehicle == null or not is_instance_valid(current_vehicle):
		current_vehicle = null
		return
	var car_vel: Vector3 = current_vehicle.velocity
	var was_bike: bool = current_vehicle.has_method("is_motorcycle") and bool(current_vehicle.call("is_motorcycle"))
	if not was_bike and current_vehicle.has_method("pulse_door_open"):
		current_vehicle.call("pulse_door_open", 0)
	var exit_pos: Vector3 = current_vehicle.release_player()
	current_vehicle = null
	_exit_vehicle_grace = 0.9
	global_position = exit_pos
	collision_layer = 2
	visuals.visible = true
	visuals.set_steering_ik_targets(false)
	visuals.position = Vector3.ZERO
	visuals.rotation = Vector3(0.0, cam_yaw, 0.0)
	visuals.set_seated_scale(1.0)
	_refresh_carried_visuals()
	var car_spd: float = car_vel.length()
	if car_spd > 10.5:
		# 经典罪恶都市高速跳车团身肩滚翻 (Bail Out Roll -> 单膝撑地起身)
		velocity = Vector3(car_vel.x * 0.65, 3.2, car_vel.z * 0.65)
		if Vector2(car_vel.x, car_vel.z).length() > 0.5:
			visuals.rotation.y = atan2(-car_vel.x, -car_vel.z)
		_player_knockdown_timer = 1.28
		visuals.start_knockdown(velocity, 1.28, randi(), true)
		apply_damage(clampf((car_spd - 9.0) * 0.65, 5.0, 16.0), global_position, null)
		AudioManager.play_sfx("melee", -6.0, 0.82)
		GameState.push_feed("高速跳车翻滚", "汤米从疾驰的车辆中纵身跃出团身翻滚着地！", Color(1.0, 0.78, 0.30))
	else:
		velocity = car_vel * 0.35
		visuals.trigger_vehicle_exit(was_bike, -1.0)
	AudioManager.update_vehicle_engine(false, 0.0, false)
	AudioManager.update_radio_playback(false, "")


func force_eject_from_explosion() -> void:
	if current_vehicle != null:
		global_position = current_vehicle.global_position + Vector3(-2.6, 1.2, 0.0)
		current_vehicle = null
	collision_layer = 2
	visuals.visible = true
	visuals.position = Vector3.ZERO
	visuals.rotation = Vector3(0.0, cam_yaw, 0.0)
	visuals.set_seated_scale(1.0)
	AudioManager.update_radio_playback(false, "")
	apply_damage(55.0, global_position, null)


func force_eject_into_water(surface_pos: Vector3) -> void:
	current_vehicle = null
	_exit_vehicle_grace = 1.0
	global_position = Vector3(surface_pos.x, -1.10, surface_pos.z)
	velocity = Vector3(0.0, 0.2, 0.0)
	collision_layer = 2
	visuals.visible = true
	visuals.position = Vector3.ZERO
	visuals.rotation = Vector3(0.0, cam_yaw, 0.0)
	visuals.set_seated_scale(1.0)
	is_swimming = true
	visuals.set_visible_weapon("fists")
	AudioManager.update_vehicle_engine(false, 0.0, 0.0, 0.0)
	AudioManager.update_radio_playback(false, "")
	GameState.push_feed("载具进水熄火", "车辆落海沉没！已自动弃车浮出水面（WASD 游向沙滩或码头，或按 K 呼叫快艇）", Color(0.22, 0.88, 1.0))


func _get_carried_sidearm_index() -> int:
	var prof: Dictionary = GameState.get_active_profile()
	var idx: int = WeaponSystem.find_index(String(prof["sidearm_id"]))
	return idx if idx > 0 else 1


func _get_carried_long_gun_index() -> int:
	var prof: Dictionary = GameState.get_active_profile()
	var idx: int = WeaponSystem.find_index(String(prof["long_gun_id"]))
	return idx if idx > 0 else 3


func _cycle_carried_weapon(step: int) -> void:
	var slots: Array[int] = [0, 1, 2]
	if current_vehicle == null and not is_swimming:
		slots = [0, 6, 1, 2, 3, 4, 7, 5]
	var cur_pos: int = slots.find(weapon_index)
	if cur_pos < 0:
		cur_pos = 0
	var next_pos: int = ((cur_pos + step) % slots.size() + slots.size()) % slots.size()
	_equip_weapon(slots[next_pos])


func refill_all_ammo() -> void:
	for i: int in range(1, WeaponSystem.WEAPONS.size()):
		var w: Dictionary = WeaponSystem.WEAPONS[i]
		clip_ammo[i] = int(w["clip_size"])
		reserve_ammo[i] = int(w["reserve_max"])


func _refresh_carried_visuals() -> void:
	if visuals == null:
		return
	var prof: Dictionary = GameState.get_active_profile()
	var active_wid: String = String(WeaponSystem.WEAPONS[weapon_index]["id"])
	if is_swimming and not bool(WeaponSystem.WEAPONS[weapon_index]["swim_fire"]):
		active_wid = "fists"
	visuals.set_loadout_visuals(active_wid, String(prof["long_gun_id"]), String(prof["sidearm_id"]))


func refresh_protagonist_appearance() -> void:
	if visuals == null:
		return
	var prof: Dictionary = GameState.get_active_profile()
	visuals.setup_style(GameState.active_protagonist, 2026, int(prof["outfit_idx"]))
	_refresh_carried_visuals()


func apply_protagonist_switch(swapped_on_foot: bool) -> void:
	var prof: Dictionary = GameState.get_active_profile()
	hp = clampf(float(prof["hp"]), 25.0, max_hp)
	armor = clampf(float(prof["armor"]), 0.0, max_armor)
	refresh_protagonist_appearance()
	if weapon_index > 0:
		var cat: String = String(WeaponSystem.WEAPONS[weapon_index]["category"])
		if cat == "sidearm":
			_equip_weapon(_get_carried_sidearm_index())
		elif cat == "long_gun":
			_equip_weapon(_get_carried_long_gun_index())
	if swapped_on_foot:
		add_camera_shake(0.14)


func sync_loadout_from_profile(equip_long_gun: bool) -> void:
	_equip_weapon(_get_carried_long_gun_index() if equip_long_gun else _get_carried_sidearm_index())


func use_trauma_kit() -> void:
	var prof: Dictionary = GameState.get_active_profile()
	var kits: int = int(prof["trauma_kits"])
	if kits <= 0:
		GameState.push_feed("随身急救包耗尽", "可在 Well Stacked 披萨店、军火店或汽车后备箱补充急救包", Color(1.0, 0.45, 0.36))
		return
	if hp >= max_hp - 1.0:
		GameState.push_feed("生命值已满", "当前无需使用急救包（剩余 %d 个）" % kits, Color(0.45, 0.94, 1.0))
		return
	prof["trauma_kits"] = kits - 1
	hp = minf(max_hp, hp + 65.0)
	AudioManager.play_sfx("cash", -4.5, 1.25)
	GameState.push_feed("注射战术急救针", "恢复 +65 生命值（剩余急救包 %d 个）" % int(prof["trauma_kits"]), Color(0.32, 1.0, 0.68))


func _equip_weapon(idx: int) -> void:
	weapon_index = clampi(idx, 0, WeaponSystem.WEAPONS.size() - 1)
	is_reloading = false
	reload_timer = 0.0
	_refresh_carried_visuals()


func _start_reload() -> void:
	if is_reloading or String(WeaponSystem.WEAPONS[weapon_index]["category"]) == "melee":
		return
	var wcfg: Dictionary = WeaponSystem.WEAPONS[weapon_index]
	var max_clip: int = int(wcfg["clip_size"])
	if clip_ammo[weapon_index] >= max_clip or reserve_ammo[weapon_index] <= 0:
		return
	is_reloading = true
	reload_timer = float(wcfg["reload_time"])
	AudioManager.play_sfx("reload", -6.5, randf_range(0.96, 1.04))


func _update_timers(delta: float) -> void:
	if fire_cooldown > 0.0:
		fire_cooldown -= delta
	_cam_recoil_pitch = move_toward(_cam_recoil_pitch, 0.0, delta * 0.24)
	_cam_recoil_yaw = move_toward(_cam_recoil_yaw, 0.0, delta * 0.16)
	_crosshair_bloom = move_toward(_crosshair_bloom, 0.0, delta * 18.0)
	if _aim_hold_timer > 0.0:
		_aim_hold_timer = maxf(0.0, _aim_hold_timer - delta)
	if _melee_combo_reset > 0.0:
		_melee_combo_reset = maxf(0.0, _melee_combo_reset - delta)
		if _melee_combo_reset <= 0.0:
			_melee_combo = 0
	if not GameState.is_ui_blocking_input() and weapon_index > 0 and Input.is_action_pressed("aim"):
		if (current_vehicle == null and not is_swimming) or bool(WeaponSystem.WEAPONS[weapon_index]["drive_by"]):
			_aim_hold_timer = 0.18
	if _delayed_reload_timer > 0.0:
		_delayed_reload_timer -= delta
		if _delayed_reload_timer <= 0.0 and not is_reloading and weapon_index > 0 and clip_ammo[weapon_index] <= 0 and reserve_ammo[weapon_index] > 0:
			_start_reload()
	if is_reloading:
		reload_timer -= delta
		if reload_timer <= 0.0:
			is_reloading = false
			var wcfg: Dictionary = WeaponSystem.WEAPONS[weapon_index]
			var needed: int = int(wcfg["clip_size"]) - clip_ammo[weapon_index]
			var take: int = mini(needed, reserve_ammo[weapon_index])
			clip_ammo[weapon_index] += take
			reserve_ammo[weapon_index] -= take
			AudioManager.play_sfx("reload", -7.5, 1.18)


func fire_active_weapon(from_vehicle: bool) -> bool:
	if fire_cooldown > 0.0 or is_reloading:
		return false
	var wcfg: Dictionary = WeaponSystem.WEAPONS[weapon_index]
	var wid: String = String(wcfg["id"])

	var is_melee_w: bool = String(wcfg["category"]) == "melee"
	if not is_melee_w:
		if clip_ammo[weapon_index] <= 0:
			_start_reload()
			return false
		clip_ammo[weapon_index] -= 1
		if clip_ammo[weapon_index] <= 0 and reserve_ammo[weapon_index] > 0:
			if wid == "rpg":
				_delayed_reload_timer = 0.45
			else:
				_start_reload()

	fire_cooldown = float(wcfg["fire_rate"])
	if not is_melee_w:
		_aim_hold_timer = 0.65
	AudioManager.play_sfx(String(wcfg["sfx"]), -4.5, randf_range(0.95, 1.06))
	add_camera_shake(0.14 if wid != "rpg" else 0.35)

	var world_root: Node3D = get_parent() as Node3D
	var cam_origin: Vector3 = camera.global_position
	var cam_fwd: Vector3 = -camera.global_transform.basis.z.normalized()

	if is_melee_w:
		visuals.trigger_melee_swing(_melee_combo)
		var combo_dmg: float = float(wcfg["damage"]) * (1.35 if _melee_combo == 2 else 1.0)
		var punch_origin: Vector3 = global_position + Vector3(0.0, 1.15, 0.0)
		var punch_fwd: Vector3 = -Basis(Vector3.UP, visuals.rotation.y).z
		if is_on_floor() and current_vehicle == null:
			var step_imp: float = 2.4 if _melee_combo == 2 else 1.35
			velocity.x += punch_fwd.x * step_imp
			velocity.z += punch_fwd.z * step_imp
		_melee_combo = (_melee_combo + 1) % 3
		_melee_combo_reset = 1.25
		_melee_hit_scan(punch_origin, punch_fwd, float(wcfg["range"]), combo_dmg)
		return true

	# 开枪声响会惊动室内便利店店员加速装钱，并在街头引发枪击犯罪报警
	_notify_nearby_gunshot()

	# 物理镜头后坐力与准星扩散 + 首发射击瞬间抬枪校准，彻底消除“第一枪从胯下歪射”！
	var ads_mult: float = 0.62 if Input.is_action_pressed("aim") else 1.0
	var r_pitch: float = float(wcfg.get("recoil_pitch", 0.015)) * ads_mult
	var r_yaw: float = float(wcfg.get("recoil_yaw", 0.006)) * ads_mult
	_cam_recoil_pitch = clampf(_cam_recoil_pitch + r_pitch, 0.0, 0.12)
	_cam_recoil_yaw = clampf(_cam_recoil_yaw + randf_range(-r_yaw, r_yaw), -0.055, 0.055)
	_crosshair_bloom = clampf(_crosshair_bloom + (6.5 if wid == "shotgun" else (3.6 if wid == "pistol" else 2.6)), 0.0, 14.0)

	if not from_vehicle:
		visuals.rotation.y = cam_yaw
		visuals.trigger_fire_recoil(wid)
		visuals.snap_combat_aim(cam_pitch, is_crouching, is_swimming)

	var muzzle_pos: Vector3 = visuals.get_muzzle_global_pos()
	var used_fp_muzzle: bool = false
	if from_vehicle and current_vehicle != null:
		if is_in_first_person_vehicle() and _fp_driveby_rig != null and _fp_muzzle_marker != null and not (current_vehicle.is_stunt_jumping and not _stunt_force_fp):
			_update_camera(0.0)
			_update_fp_driveby_viewmodel(0.0, true)
			muzzle_pos = _fp_muzzle_marker.global_position
			used_fp_muzzle = true
		else:
			var car_right_m := Vector3(cos(current_vehicle.rotation.y), 0.0, -sin(current_vehicle.rotation.y))
			var side_m: float = -0.92 if wrapf(cam_yaw - current_vehicle.rotation.y, -PI, PI) >= -0.18 else 0.92
			muzzle_pos = current_vehicle.global_position + car_right_m * side_m + Vector3(0.0, 1.18, 0.0)

	if used_fp_muzzle:
		_trigger_fp_gun_shot_fx()

	# 先沿屏幕中心准星求瞄准落点（开启 hit_from_inside / hit_back_faces 彻底防穿薄墙）
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var max_range: float = float(wcfg["range"])
	var aim_end: Vector3 = cam_origin + cam_fwd * max_range
	var aim_q := PhysicsRayQueryParameters3D.create(cam_origin, aim_end, 1 | 4 | 8 | 16)
	var exclude_rids: Array[RID] = [get_rid()]
	if current_vehicle != null:
		exclude_rids.append(current_vehicle.get_rid())
	aim_q.exclude = exclude_rids
	aim_q.hit_from_inside = true
	aim_q.hit_back_faces = true
	var aim_hit: Dictionary = space.intersect_ray(aim_q)
	var target_point: Vector3 = aim_hit["position"] if not aim_hit.is_empty() else aim_end

	# 胸口安全点 -> 枪口防穿墙校验：杜绝贴墙时枪口探进墙体另一侧导致子弹/RPG 直接穿墙！
	var safe_origin: Vector3 = global_position + Vector3(0.0, 0.98 if is_crouching else 1.38, 0.0)
	if from_vehicle and current_vehicle != null:
		safe_origin = current_vehicle.global_position + Vector3(0.0, 1.14, 0.0)
	var m_check := PhysicsRayQueryParameters3D.create(safe_origin, muzzle_pos, 1 | 4 | 16)
	m_check.exclude = exclude_rids
	m_check.hit_from_inside = true
	m_check.hit_back_faces = true
	var m_wall_hit: Dictionary = space.intersect_ray(m_check)
	var muzzle_blocked: bool = not m_wall_hit.is_empty()
	if muzzle_blocked:
		var m_to_w: Vector3 = (m_wall_hit["position"] - safe_origin)
		var m_dir_w: Vector3 = m_to_w.normalized() if m_to_w.length() > 0.01 else cam_fwd
		muzzle_pos = m_wall_hit["position"] - m_dir_w * 0.06
	var aim_dir_m: Vector3 = (target_point - muzzle_pos).normalized() if target_point.distance_to(muzzle_pos) > 0.35 else cam_fwd

	# 3D 枪口星芒火焰 + 瞬间照亮周围的火光 + 枪口硝烟 + 右侧旋转抛壳
	if not used_fp_muzzle:
		WeaponSystem.spawn_muzzle_flash(world_root, muzzle_pos, aim_dir_m, wid)
		WeaponSystem.spawn_shell_casing(world_root, visuals.get_breech_global_pos(), visuals.get_weapon_right_dir(), wid)

	if wid == "rpg":
		if muzzle_blocked:
			WeaponSystem.spawn_explosion(world_root, m_wall_hit["position"] + m_wall_hit.get("normal", -aim_dir_m) * 0.25, 9.5, 260.0, self)
			return true
		var rocket_dir: Vector3 = aim_dir_m
		WeaponSystem.spawn_rocket(world_root, muzzle_pos, rocket_dir, self)
		return true

	var pellets: int = int(wcfg["pellets"])
	var spread: float = float(wcfg["spread"]) * (0.45 if Input.is_action_pressed("aim") else 1.0)
	var dmg: float = float(wcfg["damage"])
	var ray_start: Vector3 = safe_origin if muzzle_blocked else muzzle_pos

	for _p: int in range(pellets):
		var base_dir: Vector3 = aim_dir_m
		var jitter := Vector3(
			randf_range(-spread, spread),
			randf_range(-spread, spread),
			randf_range(-spread, spread)
		)
		var shot_dir: Vector3 = (base_dir + jitter).normalized()
		var shot_end: Vector3 = ray_start + shot_dir * max_range
		var sq := PhysicsRayQueryParameters3D.create(ray_start, shot_end, 1 | 4 | 8 | 16)
		sq.exclude = exclude_rids
		sq.hit_from_inside = true
		sq.hit_back_faces = true
		var hit: Dictionary = space.intersect_ray(sq)
		var tracer_start: Vector3 = muzzle_pos + shot_dir * (0.28 if used_fp_muzzle else 0.04)
		if not hit.is_empty():
			var hit_p: Vector3 = hit["position"]
			var hit_n: Vector3 = hit.get("normal", -shot_dir)
			var collider: Object = hit["collider"]
			WeaponSystem.spawn_tracer(world_root, tracer_start, hit_p, Color(1.0, 0.90, 0.48), 235.0)
			var surf_type: String = "concrete"
			if collider is NpcActor:
				surf_type = "flesh"
			elif collider is VehicleActor or (collider is Node and (collider as Node).is_in_group("breakable_props")):
				surf_type = "metal"
			elif hit_p.y <= 0.05 and GameState.is_water_xz(hit_p.x, hit_p.z):
				surf_type = "water"
			WeaponSystem.spawn_surface_impact(world_root, hit_p, hit_n, surf_type)
			if collider != null and collider.has_method("apply_damage"):
				collider.call("apply_damage", dmg, hit_p, self)
			else:
				_check_ray_wheel_grazes(muzzle_pos, hit_p)
		else:
			_check_ray_wheel_grazes(muzzle_pos, shot_end)
			WeaponSystem.spawn_tracer(world_root, tracer_start, shot_end, Color(1.0, 0.88, 0.42), 235.0)

	return true


func _check_ray_wheel_grazes(ray_from: Vector3, ray_to: Vector3) -> void:
	for v_node: Node in get_tree().get_nodes_in_group("vehicles"):
		var v: VehicleActor = v_node as VehicleActor
		if v == null or not is_instance_valid(v) or v == current_vehicle or v.domain != "land" or v.is_destroyed:
			continue
		var close_car: Vector3 = Geometry3D.get_closest_point_to_segment(v.global_position, ray_from, ray_to)
		if close_car.distance_to(v.global_position) <= 3.6:
			v.try_puncture_wheel_near(ray_to, ray_from, self)


func _melee_hit_scan(origin: Vector3, fwd: Vector3, reach: float, dmg: float) -> void:
	var space_m: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	for node: Node in get_tree().get_nodes_in_group("damageable"):
		if node == self or not (node is Node3D):
			continue
		var n3: Node3D = node as Node3D
		var target_pt: Vector3 = n3.global_position + Vector3(0.0, 0.9, 0.0)
		var diff: Vector3 = target_pt - origin
		if diff.length() <= reach and diff.normalized().dot(fwd) > 0.35:
			var mq := PhysicsRayQueryParameters3D.create(origin, target_pt, 1)
			mq.exclude = [get_rid()]
			mq.hit_from_inside = true
			mq.hit_back_faces = true
			if not space_m.intersect_ray(mq).is_empty():
				continue
			node.call("apply_damage", dmg, n3.global_position + Vector3(0.0, 1.0, 0.0), self)


func _vehicle_has_trunk(v: VehicleActor) -> bool:
	if v == null or not is_instance_valid(v):
		return false
	if v.domain != "land" or v.is_destroyed or v.is_submerged:
		return false
	if v.vehicle_type == "rhino_tank":
		return false
	if v.has_method("is_motorcycle") and bool(v.call("is_motorcycle")):
		return false
	return true


func _scan_nearby_interactables() -> void:
	nearest_vehicle = null
	nearest_trunk_vehicle = null
	nearest_property = {}
	if current_vehicle == null and _boarding_vehicle == null:
		var best_score: float = 999.0
		var best_trunk_d: float = 3.15
		for v_node: Node in get_tree().get_nodes_in_group("vehicles"):
			var v: VehicleActor = v_node as VehicleActor
			if v == null or not is_instance_valid(v):
				continue
			if _vehicle_has_trunk(v) and absf(v.current_speed) < 2.0:
				var rear_pt: Vector3 = v.get_trunk_world_pos() if v.has_method("get_trunk_world_pos") else (v.global_position + v.global_transform.basis.z * 2.45)
				var td: float = global_position.distance_to(rear_pt)
				if td < best_trunk_d:
					best_trunk_d = td
					nearest_trunk_vehicle = v
			if v.can_be_hijacked():
				var max_r: float = 8.6 if v.domain != "land" else 5.4
				var d: float = global_position.distance_to(v.global_position)
				if d < max_r and d < best_score:
					best_score = d
					nearest_vehicle = v
	if trunk_menu_open and (nearest_trunk_vehicle == null or not is_instance_valid(nearest_trunk_vehicle)):
		_close_trunk_menu()

	nearest_interior_prompt = {}
	if current_vehicle == null:
		for ib: Node3D in GameState.interior_buildings:
			if ib != null and is_instance_valid(ib) and ib.has_method("get_interaction_prompt"):
				var pr: Dictionary = ib.call("get_interaction_prompt", global_position)
				if not pr.is_empty():
					nearest_interior_prompt = pr
					break

	nearest_shop = {}
	var check_pos: Vector3 = current_vehicle.global_position if current_vehicle != null else global_position
	for s: Dictionary in GameState.shop_markers:
		if String(s["id"]) == "sky_elevator" and current_vehicle != null:
			continue
		var spos: Vector3 = s["pos"]
		if absf(check_pos.y - spos.y) <= 4.5 and Vector2(check_pos.x - spos.x, check_pos.z - spos.z).length() <= float(s["radius"]):
			nearest_shop = s
			break
	if current_vehicle == null:
		for prop: Dictionary in GameState.properties:
			if String(prop["id"]) == "ocean_view_hotel" or int(prop["price"]) <= 0:
				continue
			var ppos: Vector3 = prop["pos"]
			if Vector2(check_pos.x - ppos.x, check_pos.z - ppos.z).length() <= 6.8:
				var is_owned: bool = bool(prop["owned"])
				var pend: int = int(prop["pending_income"])
				if (not is_owned) or pend > 0:
					nearest_property = prop
					break


func get_primary_b_interaction() -> Dictionary:
	# 统一 B 键交互优先级：HUD 提示条与实际按键执行共用同一裁决器，彻底杜绝“提示和执行打架”！
	if trunk_menu_open:
		return {"kind": "trunk_open", "text": "【后备箱军火库】[1] 换长枪  [2] 换副武器  [3] 满甲满弹($160)  [4] 换装  [B/Esc] 关闭"}
	if not nearest_interior_prompt.is_empty():
		return {"kind": "interior", "data": nearest_interior_prompt, "text": String(nearest_interior_prompt.get("text", ""))}
	if not nearest_property.is_empty():
		var pname: String = String(nearest_property["name"]).split(" (")[0]
		if not bool(nearest_property["owned"]):
			return {"kind": "property", "data": nearest_property, "text": "按 [B] 收购【%s】($%d · 每日分红 $%d)" % [pname, int(nearest_property["price"]), int(nearest_property["daily_income"])]}
		return {"kind": "property", "data": nearest_property, "text": "按 [B] 收取【%s】产业分红 (+$%d)" % [pname, int(nearest_property["pending_income"])]}
	if not nearest_shop.is_empty():
		var sid_p: String = String(nearest_shop["id"])
		var cost_i: int = int(nearest_shop["cost"])
		var cost_str: String = "免费" if cost_i <= 0 else ("$%d" % cost_i)
		if sid_p == "pay_n_spray":
			if GameState.pay_n_spray_busy:
				return {"kind": "info", "text": "Pay 'n' Spray 正在喷漆修复并更换牌照…"}
			if current_vehicle != null and is_instance_valid(current_vehicle) and current_vehicle.domain == "land":
				if not PayNSprayGarage.is_vehicle_eligible(current_vehicle):
					return {"kind": "shop", "data": nearest_shop, "text": "Pay 'n' Spray 不承接警车/军用坦克喷漆 — 请换乘民用车辆！"}
				return {"kind": "shop", "data": nearest_shop, "text": "驶入 Pay 'n' Spray 自动喷漆修车消星，或按 [B] 立即喷漆 (%s)" % cost_str}
			return {"kind": "shop", "data": nearest_shop, "text": "驾车驶入【%s】即可修车改色并清除 VCPD 通缉 (%s)" % [String(nearest_shop["name"]), cost_str]}
		return {"kind": "shop", "data": nearest_shop, "text": "按 [B] %s (%s)" % [String(nearest_shop["name"]), cost_str]}
	if current_vehicle != null and is_instance_valid(current_vehicle):
		var vtype: String = current_vehicle.vehicle_type
		if GameState.active_mission_id in ["side_taxi", "side_vigilante"]:
			var sj_lbl: String = "出租车拉客" if GameState.active_mission_id == "side_taxi" else "VCPD 义警追缉"
			return {"kind": "side_job", "text": "按 [B] 结束当前【%s】副业执勤" % sj_lbl}
		if GameState.active_mission_id == "" and vtype == "vice_taxi":
			return {"kind": "side_job", "text": "按 [B] 开启【考夫曼出租车拉客赚钱】  |  按 [X/R] 切 1986 电台"}
		if GameState.active_mission_id == "" and vtype in ["vcpd_cruiser", "buzzard_heli", "vcpd_heli"]:
			return {"kind": "side_job", "text": "按 [B] 开启【VCPD 罪恶都市义警追缉】  |  按 [X/R] 切 1986 电台"}
	if current_vehicle == null and nearest_trunk_vehicle != null and is_instance_valid(nearest_trunk_vehicle):
		return {"kind": "trunk", "data": nearest_trunk_vehicle, "text": "按 [B] 打开 %s 后备箱军火库（换枪 / 补满护甲弹药 / 换装）" % nearest_trunk_vehicle.display_name}
	return {}


func execute_primary_b_interaction() -> void:
	var act: Dictionary = get_primary_b_interaction()
	if act.is_empty():
		return
	match String(act.get("kind", "")):
		"interior":
			_trigger_interior_interaction(act["data"] as Dictionary)
		"property":
			var prop: Dictionary = act["data"] as Dictionary
			var pid: String = String(prop.get("id", ""))
			if bool(prop.get("owned", false)):
				GameState.collect_property_income(pid)
			else:
				GameState.buy_property(pid)
		"shop":
			_trigger_shop_service(act["data"] as Dictionary)
		"side_job":
			if current_vehicle != null and is_instance_valid(current_vehicle) and GameState.mission_manager != null and GameState.mission_manager.has_method("try_toggle_vehicle_side_job"):
				GameState.mission_manager.call("try_toggle_vehicle_side_job", current_vehicle)
		"trunk":
			var tv: VehicleActor = act["data"] as VehicleActor
			if tv != null and is_instance_valid(tv):
				_open_trunk_menu(tv)


func _trigger_shop_service(shop: Dictionary) -> void:
	var sid: String = String(shop["id"])
	var cost: int = int(shop["cost"])
	if sid == "property_asset":
		var pid: String = String(shop.get("prop_id", ""))
		var prop: Dictionary = GameState.get_property_by_id(pid)
		if not prop.is_empty():
			if bool(prop["owned"]):
				if int(prop["pending_income"]) > 0:
					GameState.collect_property_income(pid)
				else:
					GameState.push_feed("产业帝国", "%s 正在持续创收，当前收益池尚未累积新现金" % String(prop["name"]), Color(0.32, 0.96, 0.72))
			else:
				GameState.buy_property(pid)
		return
	if sid == "sky_elevator":
		var tpos: Vector3 = shop["target_pos"]
		GameState.trigger_screen_fade(0.38, Color(0.03, 0.02, 0.06, 0.90))
		global_position = tpos
		velocity = Vector3.ZERO
		AudioManager.play_sfx("elevator_ding", -3.5, 1.0)
		GameState.push_feed("摩天观景高速电梯", "叮！已直达：%s" % String(shop["name"]), Color(0.14, 0.96, 0.90))
		return
	if sid.begins_with("ammu_nation"):
		var need_refill: bool = (armor < max_armor - 0.5) or (hp < max_hp - 0.5)
		if not need_refill:
			for i_chk: int in range(1, WeaponSystem.WEAPONS.size()):
				var w_chk: Dictionary = WeaponSystem.WEAPONS[i_chk]
				if String(w_chk["category"]) == "melee":
					continue
				if clip_ammo[i_chk] < int(w_chk["clip_size"]) or reserve_ammo[i_chk] < int(w_chk["reserve_max"]):
					need_refill = true
					break
		if not need_refill:
			AudioManager.play_sfx("buzzer_deny", -6.0, 1.08)
			GameState.push_feed("Ammu-Nation 军火店", "防弹衣、生命值与所有枪械弹药均已满载，无需重复购买。", Color(0.56, 0.92, 1.0))
			return
		if not GameState.spend_cash(cost):
			return
		armor = max_armor
		hp = max_hp
		for i: int in range(1, WeaponSystem.WEAPONS.size()):
			var w: Dictionary = WeaponSystem.WEAPONS[i]
			clip_ammo[i] = int(w["clip_size"])
			reserve_ammo[i] = int(w["reserve_max"])
		AudioManager.play_sfx("reload", -3.5, 1.04)
		AudioManager.play_sfx("cash", -4.5, 1.05)
		GameState.push_feed("Ammu-Nation 军火店", "防弹衣、生命值与全武器弹药已补满 (-$%d)" % cost, Color(1.0, 0.42, 0.36))
	elif sid == "pay_n_spray" or sid == "vice_customs":
		if current_vehicle == null or not is_instance_valid(current_vehicle) or current_vehicle.domain != "land":
			GameState.push_feed("Pay 'n' Spray", "请驾驶任意汽车驶入车间即可自动修复、换色并消除通缉星级！", Color(0.12, 0.96, 0.88))
			return
		# 交由最近的实景可驶入喷漆车库执行卷帘门与彩漆雾化仪式
		for g_node: Node in get_tree().get_nodes_in_group("pay_n_spray_garages"):
			if g_node is Node3D and (g_node as Node3D).global_position.distance_to(current_vehicle.global_position) < 16.0:
				g_node.call("trigger_respray_now", current_vehicle)
				return


func is_reticle_visible() -> bool:
	if is_wasted or GameState.is_ui_blocking_input() or GameState.pay_n_spray_busy:
		return false
	if current_vehicle != null and is_instance_valid(current_vehicle) and (current_vehicle.vehicle_type == "buzzard_heli" or current_vehicle.vehicle_type == "rhino_tank"):
		return true if current_vehicle.vehicle_type == "rhino_tank" else (Input.is_action_pressed("aim") or Input.is_action_pressed("fire") or Input.is_action_pressed("aircraft_rocket"))
	if weapon_index <= 0 or String(WeaponSystem.WEAPONS[weapon_index]["category"]) == "melee":
		return false
	if current_vehicle != null and not bool(WeaponSystem.WEAPONS[weapon_index]["drive_by"]):
		return false
	if is_swimming and not bool(WeaponSystem.WEAPONS[weapon_index]["swim_fire"]):
		return false
	return Input.is_action_pressed("aim") or _aim_hold_timer > 0.0


func _update_aim_target_lock() -> void:
	aim_target_locked = false
	if not is_reticle_visible() or camera == null:
		return
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var cam_origin: Vector3 = camera.global_position
	var cam_fwd: Vector3 = -camera.global_transform.basis.z.normalized()
	var max_r: float = float(WeaponSystem.WEAPONS[weapon_index]["range"])
	var q := PhysicsRayQueryParameters3D.create(cam_origin, cam_origin + cam_fwd * max_r, 1 | 4 | 8 | 16)
	var ex: Array[RID] = [get_rid()]
	if current_vehicle != null:
		ex.append(current_vehicle.get_rid())
	q.exclude = ex
	var hit: Dictionary = space.intersect_ray(q)
	if not hit.is_empty():
		var col: Object = hit["collider"]
		if col is NpcActor or col is VehicleActor:
			aim_target_locked = true


func _update_camera(delta: float) -> void:
	var real_dt: float = delta / maxf(Engine.time_scale, 0.05)
	var gun_aiming: bool = is_reticle_visible()
	var stunt_active_now: bool = (
		current_vehicle != null
		and is_instance_valid(current_vehicle)
		and current_vehicle.is_stunt_jumping
	)
	if stunt_active_now and not _stunt_cam_was_active:
		_stunt_force_fp = false
		_stunt_orbit_prog = 0.0
		var init_right := Vector3(cos(current_vehicle.rotation.y), 0.0, -sin(current_vehicle.rotation.y))
		var init_fwd := Vector3(-sin(current_vehicle.rotation.y), 0.0, -cos(current_vehicle.rotation.y))
		_stunt_cam_pos_smooth = current_vehicle.global_position + init_right * (current_vehicle.stunt_cam_side * 6.4) + init_fwd * 3.0 + Vector3(0.0, 0.4, 0.0)
	_stunt_cam_was_active = stunt_active_now

	# 1. 高架特技飞跃慢动作电影英雄镜头（侧面低机位广角仰拍跑车腾空抛物线与棕榈霓虹天际线）
	if stunt_active_now and not _stunt_force_fp:
		if _last_fp_vehicle != null and is_instance_valid(_last_fp_vehicle):
			_last_fp_vehicle.set_first_person_interior_mode(false)
			_last_fp_vehicle = null
		if _fp_driveby_rig != null:
			_fp_driveby_rig.visible = false

		_stunt_orbit_prog = clampf(_stunt_orbit_prog + real_dt * 0.42, 0.0, 1.0)
		var c_pos: Vector3 = current_vehicle.global_position
		var c_fwd := Vector3(-sin(current_vehicle.rotation.y), 0.0, -cos(current_vehicle.rotation.y))
		var c_right := Vector3(cos(current_vehicle.rotation.y), 0.0, -sin(current_vehicle.rotation.y))
		var s_side: float = current_vehicle.stunt_cam_side
		var desired_stunt_pos: Vector3 = (
			c_pos
			+ c_right * (s_side * 7.6)
			+ c_fwd * lerpf(3.6, -2.6, _stunt_orbit_prog)
			+ Vector3(0.0, -0.85, 0.0)
		)

		var space_st: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
		var g_ray := PhysicsRayQueryParameters3D.create(
			Vector3(desired_stunt_pos.x, c_pos.y + 5.0, desired_stunt_pos.z),
			Vector3(desired_stunt_pos.x, -12.0, desired_stunt_pos.z),
			1
		)
		var g_hit: Dictionary = space_st.intersect_ray(g_ray)
		if not g_hit.is_empty():
			desired_stunt_pos.y = maxf(desired_stunt_pos.y, float(g_hit["position"].y) + 1.08)

		var los_from: Vector3 = c_pos + Vector3(0.0, 0.75, 0.0)
		var los_ray := PhysicsRayQueryParameters3D.create(los_from, desired_stunt_pos, 1)
		var los_hit: Dictionary = space_st.intersect_ray(los_ray)
		if not los_hit.is_empty():
			desired_stunt_pos = (los_hit["position"] as Vector3) + (los_hit["normal"] as Vector3) * 0.45

		_stunt_cam_pos_smooth = _stunt_cam_pos_smooth.lerp(desired_stunt_pos, clampf(real_dt * 9.5, 0.0, 1.0))
		var look_focus: Vector3 = c_pos + c_fwd * 0.35 + Vector3(0.0, 0.46, 0.0)
		if _stunt_cam_pos_smooth.distance_to(look_focus) < 0.5:
			_stunt_cam_pos_smooth = look_focus + c_right * (s_side * 5.0)
		var stunt_xf := Transform3D.IDENTITY.looking_at(look_focus - _stunt_cam_pos_smooth, Vector3.UP)
		stunt_xf.origin = _stunt_cam_pos_smooth
		camera.near = 0.08
		cam_yaw_pivot.global_transform = stunt_xf
		cam_pitch_pivot.position = Vector3.ZERO
		cam_pitch_pivot.rotation = Vector3(0.0, 0.0, -0.045 * s_side)
		spring_arm.spring_length = 0.0
		camera.fov = lerpf(camera.fov, 56.0, clampf(real_dt * 8.0, 0.0, 1.0))
		camera.h_offset = 0.0
		camera.v_offset = 0.0
		return

	var fp_veh: bool = is_in_first_person_vehicle()
	if _last_fp_vehicle != null and is_instance_valid(_last_fp_vehicle) and (_last_fp_vehicle != current_vehicle or not fp_veh):
		_last_fp_vehicle.set_first_person_interior_mode(false)
		_last_fp_vehicle = null

	# 2. 车内第一人称驾驶舱视角 + 单手握方向盘探窗射击姿态
	if fp_veh:
		current_vehicle.set_first_person_interior_mode(true)
		_last_fp_vehicle = current_vehicle

		var eye_xf: Transform3D = current_vehicle.get_cockpit_eye_world_transform()
		var head_rel_yaw: float = wrapf(cam_yaw - current_vehicle.rotation.y, -PI, PI)
		var drive_by_aiming: bool = gun_aiming and current_vehicle.vehicle_type != "buzzard_heli"

		if drive_by_aiming:
			if head_rel_yaw >= -0.14:
				_fp_lean_side = -1
			elif head_rel_yaw < -0.24:
				_fp_lean_side = 1
		_fp_lean_blend = move_toward(_fp_lean_blend, 1.0 if drive_by_aiming else 0.0, real_dt * 7.8)
		current_vehicle.fp_drive_by_side = _fp_lean_side if _fp_lean_blend > 0.22 else 0

		if _mouse_look_idle > 0.55 and not gun_aiming:
			var apex_look: float = current_vehicle.steer_input * 0.11
			head_rel_yaw = lerpf(head_rel_yaw, apex_look, clampf(real_dt * 6.5, 0.0, 1.0))
			cam_yaw = current_vehicle.rotation.y + head_rel_yaw
			cam_pitch = lerpf(cam_pitch, -0.055, clampf(real_dt * 5.5, 0.0, 1.0))
		else:
			var min_yaw: float = -1.65 if drive_by_aiming else -1.35
			var max_yaw: float = (2.88 if _fp_lean_side == -1 else 1.55) if drive_by_aiming else 1.35
			var max_up_pitch: float = 0.72 if drive_by_aiming else 0.44
			head_rel_yaw = clampf(head_rel_yaw, min_yaw, max_yaw)
			cam_pitch = clampf(cam_pitch, -0.58, max_up_pitch)
			cam_yaw = current_vehicle.rotation.y + head_rel_yaw

		# 单手探窗射击时：前向/微偏左瞄准保留右侧单手扶方向盘同框入镜；大幅向左侧/后方瞄准时平滑将头与枪臂探出左车窗外！
		var target_lean_local := Vector3.ZERO
		if _fp_lean_blend > 0.001 and current_vehicle.domain != "air":
			if _fp_lean_side == -1:
				var full_window_out: float = clampf((head_rel_yaw - 0.34) / 0.48, 0.0, 1.0)
				var lean_x: float = lerpf(-0.15, -0.52, full_window_out)
				var lean_y: float = lerpf(0.025, 0.068, full_window_out)
				var lean_z: float = lerpf(0.065, 0.030, full_window_out)
				target_lean_local = Vector3(lean_x, lean_y, lean_z) * _fp_lean_blend
			else:
				target_lean_local = Vector3(0.18, 0.048, 0.045) * _fp_lean_blend
		_fp_eye_offset_cur = _fp_eye_offset_cur.lerp(target_lean_local, clampf(real_dt * 12.0, 0.0, 1.0))
		eye_xf.origin += eye_xf.basis * _fp_eye_offset_cur

		var spd_norm_fp: float = clampf(absf(current_vehicle.current_speed) / maxf(current_vehicle.max_speed, 1.0), 0.0, 1.0)
		camera.near = 0.042
		cam_yaw_pivot.global_transform = Transform3D(eye_xf.basis * Basis(Vector3.UP, head_rel_yaw), eye_xf.origin)
		cam_pitch_pivot.position = Vector3.ZERO
		var lean_roll: float = (0.046 if _fp_lean_side == -1 else -0.034) * _fp_lean_blend
		cam_pitch_pivot.rotation = Vector3(cam_pitch, 0.0, lean_roll)
		spring_arm.spring_length = 0.0
		var target_fp_fov: float = 70.0 if (drive_by_aiming and Input.is_action_pressed("aim")) else (76.0 + spd_norm_fp * 7.5)
		camera.fov = lerpf(camera.fov, target_fp_fov, clampf(real_dt * 10.0, 0.0, 1.0))
		_update_fp_driveby_viewmodel(real_dt, _fp_lean_blend > 0.06)

		if _shake_strength > 0.002:
			_shake_strength = move_toward(_shake_strength, 0.0, real_dt * 2.4)
			camera.h_offset = randf_range(-_shake_strength, _shake_strength) * 0.05
			camera.v_offset = randf_range(-_shake_strength, _shake_strength) * 0.05
		else:
			camera.h_offset = 0.0
			camera.v_offset = 0.0
		return

	_fp_lean_blend = 0.0
	_fp_eye_offset_cur = Vector3.ZERO
	if _fp_driveby_rig != null:
		_fp_driveby_rig.visible = false

	camera.near = 0.08
	# 日常视角抬高至头顶上方 1.84m 并微偏右侧，视野通透不怼后脑勺；瞄准时切到右肩外侧 0.78m 彻底避开人物头部
	var anchor: Vector3 = global_position + Vector3(0.0, 1.84, 0.0)
	var desired_len: float = 4.6
	var desired_fov: float = 68.0
	var shoulder_x: float = 0.22

	if current_vehicle != null and is_instance_valid(current_vehicle):
		var car_fwd := Vector3(-sin(current_vehicle.rotation.y), 0.0, -cos(current_vehicle.rotation.y))
		var v_dom: String = current_vehicle.domain
		if v_dom == "air":
			anchor = current_vehicle.global_position + car_fwd * 1.1 + Vector3(0.0, 2.25, 0.0)
			var lengths_air: Array[float] = [9.8, 7.2, 7.2, 13.8]
			desired_len = lengths_air[cam_mode]
			shoulder_x = 0.0
			var air_spd_norm: float = clampf(absf(current_vehicle.current_speed) / current_vehicle.max_speed, 0.0, 1.0)
			desired_fov = 68.0 + air_spd_norm * 10.0
			if _mouse_look_idle > 1.15 and (absf(current_vehicle.current_speed) > 1.8 or absf(current_vehicle.steer_input) > 0.1):
				cam_yaw = lerp_angle(cam_yaw, current_vehicle.rotation.y, clampf(delta * 3.0, 0.0, 1.0))
				cam_pitch = lerpf(cam_pitch, -0.18, clampf(delta * 2.6, 0.0, 1.0))
		elif v_dom == "water":
			var is_yacht: bool = (current_vehicle.vehicle_type == "luxury_yacht")
			anchor = current_vehicle.global_position + car_fwd * 1.4 + Vector3(0.0, 2.55 if is_yacht else 1.65, 0.0)
			var lengths_yacht: Array[float] = [11.8, 8.8, 8.8, 15.6]
			var lengths_spd: Array[float] = [7.8, 5.8, 5.8, 10.8]
			desired_len = lengths_yacht[cam_mode] if is_yacht else lengths_spd[cam_mode]
			shoulder_x = 0.0
			var w_spd_norm: float = clampf(absf(current_vehicle.current_speed) / current_vehicle.max_speed, 0.0, 1.0)
			desired_fov = 66.0 + w_spd_norm * 11.5
			if not gun_aiming and _mouse_look_idle > 0.95 and absf(current_vehicle.current_speed) > 1.2:
				cam_yaw = lerp_angle(cam_yaw, current_vehicle.rotation.y + (PI if current_vehicle.current_speed < -1.5 else 0.0), clampf(delta * 3.2, 0.0, 1.0))
				cam_pitch = lerpf(cam_pitch, -0.15, clampf(delta * 3.0, 0.0, 1.0))
		else:
			anchor = current_vehicle.global_position + car_fwd * 1.35 + Vector3(0.0, 1.92 if gun_aiming else 1.42, 0.0)
			var lengths_car: Array[float] = [6.8, 5.2, 5.2, 9.8]
			var g_pullback: float = clampf(current_vehicle.longitudinal_g * 0.42, -0.35, 0.68)
			desired_len = 5.2 if gun_aiming else (lengths_car[cam_mode] + g_pullback)
			shoulder_x = 0.55 if gun_aiming else 0.0
			var spd_norm: float = clampf(absf(current_vehicle.current_speed) / current_vehicle.max_speed, 0.0, 1.0)
			desired_fov = 62.0 if gun_aiming else (65.0 + spd_norm * 13.5)
			if not gun_aiming and _mouse_look_idle > 0.95 and absf(current_vehicle.current_speed) > 1.5:
				var vel_horiz := Vector2(current_vehicle.velocity.x, current_vehicle.velocity.z)
				var target_yaw: float = current_vehicle.rotation.y + (PI if current_vehicle.current_speed < -1.5 else 0.0)
				if vel_horiz.length() > 4.5 and current_vehicle.current_speed > 1.0:
					var vel_yaw: float = atan2(-vel_horiz.x, -vel_horiz.y)
					target_yaw = lerp_angle(current_vehicle.rotation.y, vel_yaw, 0.62)
				var align_rate: float = lerpf(2.8, 4.6, spd_norm)
				cam_yaw = lerp_angle(cam_yaw, target_yaw, clampf(delta * align_rate, 0.0, 1.0))
				cam_pitch = lerpf(cam_pitch, -0.12, clampf(delta * 3.2, 0.0, 1.0))
	else:
		var lengths_foot: Array[float] = [4.6, 3.4, 2.9, 6.6]
		desired_len = lengths_foot[cam_mode]
		if is_swimming:
			anchor = Vector3(global_position.x, GameState.WATER_SURFACE_Y + 0.42, global_position.z)
			desired_len = 4.2
		elif gun_aiming:
			anchor = global_position + Vector3(0.0, 1.24 if is_crouching else 1.60, 0.0)
			shoulder_x = 0.78 * _shoulder_side
			if Input.is_action_pressed("aim"):
				desired_len = 2.45
				desired_fov = 53.0
			else:
				desired_len = 3.25
				desired_fov = 63.0
		elif is_crouching or in_cover:
			anchor = global_position + Vector3(0.0, 1.38, 0.0)
			desired_len = 3.85
			shoulder_x = 0.34 * _shoulder_side
		elif Input.is_action_pressed("sprint"):
			desired_fov = 73.0

	cam_yaw_pivot.global_position = cam_yaw_pivot.global_position.lerp(anchor, clampf(delta * 18.0, 0.0, 1.0))
	cam_yaw_pivot.rotation = Vector3(0.0, cam_yaw + _cam_recoil_yaw, 0.0)
	cam_pitch_pivot.rotation = Vector3(clampf(cam_pitch + _cam_recoil_pitch, -1.05, 0.92), 0.0, 0.0)
	cam_pitch_pivot.position.x = lerpf(cam_pitch_pivot.position.x, shoulder_x, clampf(delta * 12.0, 0.0, 1.0))
	spring_arm.spring_length = lerpf(spring_arm.spring_length, desired_len, clampf(delta * 10.0, 0.0, 1.0))
	camera.fov = lerpf(camera.fov, desired_fov, clampf(delta * 8.0, 0.0, 1.0))

	if _shake_strength > 0.002:
		_shake_strength = move_toward(_shake_strength, 0.0, delta * 2.2)
		camera.h_offset = randf_range(-_shake_strength, _shake_strength) * 0.35
		camera.v_offset = randf_range(-_shake_strength, _shake_strength) * 0.35
	else:
		camera.h_offset = 0.0
		camera.v_offset = 0.0


func add_camera_shake(amount: float) -> void:
	_shake_strength = clampf(_shake_strength + amount, 0.0, 1.2)


func apply_vehicle_hit(_from_pos: Vector3, veh_vel: Vector3, _attacker: Node) -> void:
	if current_vehicle != null or is_wasted or _exit_vehicle_grace > 0.0:
		return
	velocity += Vector3(veh_vel.x * 0.55, 5.2, veh_vel.z * 0.55)
	if veh_vel.length() >= 4.2 and visuals != null and is_instance_valid(visuals):
		_player_knockdown_timer = 1.55
		visuals.start_knockdown(velocity, 1.55, randi(), false)
	apply_damage(veh_vel.length() * 1.15, global_position, null)


func apply_damage(amount: float, _hit_pos: Vector3, _attacker: Node = null) -> void:
	if is_wasted:
		return
	var remain: float = amount
	if armor > 0.0:
		var absorbed: float = minf(armor, remain * 0.75)
		armor -= absorbed
		remain -= absorbed
	hp = maxf(0.0, hp - remain)
	add_camera_shake(0.22)
	if visuals != null and is_instance_valid(visuals) and current_vehicle == null:
		var rel_y: float = _hit_pos.y - global_position.y
		var zone: String = "torso"
		if rel_y >= 1.45:
			zone = "head"
		elif rel_y > 0.05 and rel_y < 0.78:
			zone = "legs"
		elif _attacker != null and _attacker is Node3D and global_position.distance_to((_attacker as Node3D).global_position) < 2.2:
			zone = "melee"
		visuals.trigger_hit_flinch(_hit_pos, clampf(0.75 + amount * 0.02, 0.75, 1.45), zone)
	if hp <= 0.0:
		_trigger_wasted()


func _trigger_wasted() -> void:
	is_wasted = true
	_wasted_timer = 2.6
	_player_knockdown_timer = 0.0
	GameState.set_focus_mode(false)
	if trunk_menu_open:
		_close_trunk_menu()
	if current_vehicle != null:
		exit_current_vehicle()
	if visuals != null and is_instance_valid(visuals):
		visuals.start_ragdoll(velocity + Vector3(0.0, 1.5, 0.0), randi())
	AudioManager.update_vehicle_engine(false, 0.0, false)
	var lost_fee: int = GameState.apply_hospital_or_busted_fee(false)
	GameState.show_banner("WASTED", "重伤送往海滩医院 (Ocean View Hospital) · 医疗费 -$%d" % lost_fee, Color(1.0, 0.24, 0.58))


func _respawn_at_clinic() -> void:
	is_wasted = false
	_player_knockdown_timer = 0.0
	hp = max_hp
	armor = 50.0
	is_crouching = false
	in_cover = false
	if visuals != null and is_instance_valid(visuals):
		visuals.stop_ragdoll_and_knockdown()
	GameState.clear_wanted(false)
	# 经典罪恶都市：重伤后自动送往距离最近的三大医院门前！
	var hospitals: Array[Dictionary] = [
		{"name": "海滩医院 (Ocean View Medical)", "pos": Vector3(266.0, 0.25, 215.0)},
		{"name": "罪恶角林荫医院 (Shady Palms Hospital)", "pos": Vector3(268.0, 0.25, -245.0)},
		{"name": "市中心舒曼医院 (Schuman Health Care)", "pos": Vector3(-265.0, 0.25, -245.0)}
	]
	var best_h: Dictionary = hospitals[0]
	var best_d: float = global_position.distance_to(best_h["pos"])
	for h: Dictionary in hospitals:
		var d: float = global_position.distance_to(h["pos"])
		if d < best_d:
			best_d = d
			best_h = h
	global_position = best_h["pos"]
	velocity = Vector3.ZERO
	_refresh_carried_visuals()
	GameState.push_feed(String(best_h["name"]), "汤米已康复出院并走出医院大门", Color(0.35, 0.96, 0.72))


func trigger_busted() -> void:
	if is_wasted:
		return
	is_wasted = true
	_wasted_timer = 2.4
	GameState.set_focus_mode(false)
	if trunk_menu_open:
		_close_trunk_menu()
	if current_vehicle != null:
		exit_current_vehicle()
	var lost_fee: int = GameState.apply_hospital_or_busted_fee(true)
	AudioManager.play_sfx("phone", -4.0, 0.65)
	GameState.show_banner("BUSTED · 被捕", "已被 VCPD 押送至华盛顿海滩警局 · 保释金 -$%d" % lost_fee, Color(0.28, 0.74, 1.0))
	GameState.clear_wanted(false)
	# 2.4 秒后直接从华盛顿海滩警局门前释放
	global_position = Vector3(260.0, 0.25, -65.0)
	velocity = Vector3.ZERO


func _open_trunk_menu(veh: VehicleActor) -> void:
	trunk_menu_open = true
	nearest_trunk_vehicle = veh
	if veh.has_method("set_trunk_open"):
		veh.call("set_trunk_open", true)
	AudioManager.play_sfx("car_door", -4.0, 0.86)
	GameState.push_feed("汽车后备箱军火库", "按 [1] 换主长枪  [2] 换副武器  [3] 补满弹药与护甲($160)  [4] 伪装换装  [B/Esc] 关箱盖", Color(1.0, 0.78, 0.28))


func _close_trunk_menu() -> void:
	trunk_menu_open = false
	if nearest_trunk_vehicle != null and is_instance_valid(nearest_trunk_vehicle) and nearest_trunk_vehicle.has_method("set_trunk_open"):
		nearest_trunk_vehicle.call("set_trunk_open", false)
	for v_node: Node in get_tree().get_nodes_in_group("vehicles"):
		if v_node is VehicleActor and is_instance_valid(v_node) and v_node.has_method("set_trunk_open"):
			v_node.call("set_trunk_open", false)
	AudioManager.play_sfx("car_door", -5.5, 0.92)


func _handle_trunk_menu_hotkeys() -> void:
	if Input.is_action_just_pressed("shop_buy") or Input.is_action_just_pressed("interact"):
		_close_trunk_menu()
		return
	if Input.is_action_just_pressed("weapon_1"):
		var new_lg: String = GameState.cycle_trunk_long_gun()
		var w_info: Dictionary = WeaponSystem.get_by_id(new_lg)
		AudioManager.play_sfx("reload", -4.0, 1.0)
		GameState.push_feed("后备箱取出主长枪", "已背负：%s（按 3 键拔枪）" % String(w_info["name"]), Color(0.36, 0.96, 1.0))
	elif Input.is_action_just_pressed("weapon_2"):
		var new_sa: String = GameState.cycle_trunk_sidearm()
		var s_info: Dictionary = WeaponSystem.get_by_id(new_sa)
		AudioManager.play_sfx("reload", -4.0, 1.12)
		GameState.push_feed("后备箱更换副武器", "已收入腰间枪套：%s（按 2 键拔枪）" % String(s_info["name"]), Color(1.0, 0.62, 0.86))
	elif Input.is_action_just_pressed("weapon_3"):
		if GameState.spend_cash(160):
			armor = max_armor
			GameState.get_active_profile()["trauma_kits"] = 3
			for i: int in range(1, WeaponSystem.WEAPONS.size()):
				var w: Dictionary = WeaponSystem.WEAPONS[i]
				clip_ammo[i] = int(w["clip_size"])
				reserve_ammo[i] = int(w["reserve_max"])
			AudioManager.play_sfx("cash", -4.0, 1.08)
			GameState.push_feed("后备箱战术补给", "重型防弹衣、3 个急救包与全枪械弹匣已补满 (-$160)", Color(0.32, 1.0, 0.68))
	elif Input.is_action_just_pressed("weapon_4"):
		GameState.cycle_active_outfit(true)


func _toggle_cover_stance() -> void:
	if in_cover:
		in_cover = false
		return
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var origin: Vector3 = global_position + Vector3(0.0, 0.95, 0.0)
	var best_n := Vector3.ZERO
	var best_d: float = 1.65
	for ang_i: int in range(8):
		var a: float = float(ang_i) * TAU / 8.0
		var dir := Vector3(cos(a), 0.0, sin(a))
		var q := PhysicsRayQueryParameters3D.create(origin, origin + dir * 1.65, 1 | 4)
		q.exclude = [get_rid()]
		var h: Dictionary = space.intersect_ray(q)
		if not h.is_empty():
			var d: float = origin.distance_to(h["position"])
			var n: Vector3 = h["normal"]
			if absf(n.y) < 0.35 and d < best_d:
				best_d = d
				best_n = n
	if best_n != Vector3.ZERO:
		in_cover = true
		_cover_normal = best_n.normalized()
		# 检测上方 1.52m 处是否仍有墙体以区分高掩体（墙角侧探）与低掩体（车盖/矮墙抬头探射）
		var hi_origin: Vector3 = global_position + Vector3(0.0, 1.52, 0.0)
		var hi_q := PhysicsRayQueryParameters3D.create(hi_origin, hi_origin - _cover_normal * 1.75, 1 | 4)
		hi_q.exclude = [get_rid()]
		_cover_is_high = not space.intersect_ray(hi_q).is_empty()
		is_crouching = not _cover_is_high
		visuals.rotation.y = atan2(-_cover_normal.x, -_cover_normal.z)
		visuals.set_cover_state("hug_high" if _cover_is_high else "hug_low", _shoulder_side)
		GameState.push_feed("战术掩体", "已贴靠%s（按住右键探身射击 · Q 脱离掩体）" % ("墙角高掩体" if _cover_is_high else "车体/矮墙低掩体"), Color(0.45, 0.94, 1.0))
	else:
		is_crouching = not is_crouching


func _try_street_greet_or_defuse() -> void:
	if _greet_cooldown > 0.0:
		return
	var best_npc: NpcActor = null
	var best_d: float = 6.5
	for n: Node in get_tree().get_nodes_in_group("npcs"):
		if n is NpcActor and is_instance_valid(n) and not (n as NpcActor).is_dead:
			var d: float = global_position.distance_to((n as Node3D).global_position)
			if d < best_d:
				best_d = d
				best_npc = n as NpcActor
	if best_npc != null:
		_greet_cooldown = 0.72
		# 双方自然转身面对彼此，再发出街头寒暄/安抚反应
		var to_npc: Vector3 = best_npc.global_position - global_position
		if Vector2(to_npc.x, to_npc.z).length() > 0.25 and visuals != null and is_instance_valid(visuals):
			visuals.rotation.y = atan2(-to_npc.x, -to_npc.z)
		if best_npc.visuals != null and is_instance_valid(best_npc.visuals) and Vector2(to_npc.x, to_npc.z).length() > 0.25:
			best_npc.visuals.rotation.y = atan2(to_npc.x, to_npc.z)
		AudioManager.play_sfx("ui_click", -7.0, 1.15)
		best_npc.interact_dialogue(GameState.active_protagonist)
	else:
		_greet_cooldown = 0.45
		GameState.push_feed("街头互动", "附近没有市民或警员可搭话（走近路人或路怒车主按 [H] 打招呼/安抚）", Color(0.68, 0.76, 0.88))


func _surrender_minor_offense() -> void:
	if _surrender_timer > 0.0:
		return
	weapon_index = 0
	is_crouching = false
	in_cover = false
	_refresh_carried_visuals()
	_surrender_timer = 0.85
	AudioManager.play_sfx("shout", -5.5, 1.02)
	GameState.push_feed("配合 VCPD 执法", "汤米收起武器高举双手配合检查，准备当场缴纳轻罪罚金…", Color(0.42, 0.92, 1.0))


func _finish_surrender_citation() -> void:
	var lost: int = GameState.apply_hospital_or_busted_fee(true)
	GameState.clear_wanted(false)
	AudioManager.play_sfx("cash", -4.5, 0.94)
	GameState.show_banner("CITATION PAID", "已向 VCPD 巡警举手配合缴纳违章罚金 -$%d · 免于交火" % lost, Color(0.38, 0.92, 1.0))


func _notify_nearby_gunshot() -> void:
	for ib: Node3D in GameState.interior_buildings:
		if ib != null and is_instance_valid(ib) and ib.has_method("on_player_gunshot_near"):
			ib.call("on_player_gunshot_near", global_position)
	for n: Node in get_tree().get_nodes_in_group("npcs"):
		if n != null and is_instance_valid(n) and n.has_method("panic_nearby"):
			n.call("panic_nearby", global_position)
	GameState.evaluate_crime("gunshot_public", global_position, {"is_loud": true})


func _check_interior_robbery_aim() -> void:
	if not is_reticle_visible() or weapon_index <= 0 or camera == null:
		return
	for ib: Node3D in GameState.interior_buildings:
		if ib != null and is_instance_valid(ib) and ib.has_method("on_player_aim_check"):
			ib.call("on_player_aim_check", global_position, camera.global_position, -camera.global_transform.basis.z.normalized())


func _trigger_interior_interaction(prompt_info: Dictionary) -> void:
	var ib: Object = prompt_info.get("building")
	if ib != null and is_instance_valid(ib) and ib.has_method("execute_interaction"):
		ib.call("execute_interaction", String(prompt_info.get("action", "")), self)


func cash_deduct_safe(fee: int) -> void:
	GameState.cash = maxi(0, GameState.cash - fee)
	GameState.cash_changed.emit(GameState.cash, -fee)


func get_camera_yaw() -> float:
	return cam_yaw


func _spawn_swim_foam_drop() -> void:
	var parent_n: Node = get_parent()
	if parent_n == null:
		return
	var foam := MeshInstance3D.new()
	foam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sm := SphereMesh.new()
	sm.radius = 0.11
	sm.height = 0.05
	foam.mesh = sm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.90, 0.98, 1.0, 0.34)
	foam.material_override = m
	parent_n.add_child(foam)
	var back_dir: Vector3 = Basis(Vector3.UP, visuals.rotation.y).z
	foam.global_position = Vector3(
		global_position.x + back_dir.x * 0.45 + randf_range(-0.28, 0.28),
		GameState.WATER_SURFACE_Y + 0.02,
		global_position.z + back_dir.z * 0.45 + randf_range(-0.28, 0.28)
	)
	var tw: Tween = parent_n.create_tween()
	tw.set_parallel(true)
	tw.tween_property(foam, "scale", Vector3(2.4, 1.0, 2.4), 0.55)
	tw.tween_property(m, "albedo_color", Color(0.90, 0.98, 1.0, 0.0), 0.55)
	tw.chain().tween_callback(foam.queue_free)


func _build_parachute_canopy() -> Node3D:
	var rig := Node3D.new()
	rig.name = "NeonParachuteRig"
	var pink_m := StandardMaterial3D.new()
	pink_m.albedo_color = Color(1.0, 0.24, 0.72)
	pink_m.emission_enabled = true
	pink_m.emission = Color(1.0, 0.20, 0.68)
	pink_m.emission_energy_multiplier = 1.4
	var cyan_m := StandardMaterial3D.new()
	cyan_m.albedo_color = Color(0.08, 0.94, 0.90)
	cyan_m.emission_enabled = true
	cyan_m.emission = Color(0.06, 0.92, 0.88)
	cyan_m.emission_energy_multiplier = 1.4
	var cord_m := StandardMaterial3D.new()
	cord_m.albedo_color = Color(0.88, 0.90, 0.95)

	for i: int in range(-2, 3):
		var cell := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.55
		sm.height = 0.26
		cell.mesh = sm
		cell.scale = Vector3(1.0, 1.0, 1.9)
		var ang: float = float(i) * 0.16
		cell.position = Vector3(float(i) * 0.66, 3.25 - absf(float(i)) * 0.14, 0.0)
		cell.rotation.z = -ang
		cell.material_override = pink_m if absi(i) % 2 == 0 else cyan_m
		rig.add_child(cell)

	for side_x: float in [-1.25, 1.25]:
		for z_off: float in [-0.45, 0.45]:
			var line := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.012
			cm.bottom_radius = 0.012
			cm.height = 2.25
			line.mesh = cm
			line.material_override = cord_m
			line.position = Vector3(side_x * 0.55, 2.15, z_off * 0.5)
			line.rotation.z = -side_x * 0.34
			rig.add_child(line)
	return rig


func teleport_to_next_stunt_runway() -> void:
	if GameState.stunt_ramps.is_empty():
		return
	GameState.set_stunt_slowmo(false)
	var idx: int = GameState.stunt_lineup_index % GameState.stunt_ramps.size()
	GameState.stunt_lineup_index = (idx + 1) % GameState.stunt_ramps.size()
	var sr: Dictionary = GameState.stunt_ramps[idx]
	var r_pos: Vector3 = sr["runway_pos"]
	var r_yaw: float = float(sr["yaw"])
	var fwd_v := Vector3(-sin(r_yaw), 0.0, -cos(r_yaw))

	if current_vehicle != null and is_instance_valid(current_vehicle) and current_vehicle.domain != "land":
		exit_current_vehicle()

	if current_vehicle == null or not is_instance_valid(current_vehicle):
		if GameState.spawner != null and GameState.spawner.has_method("spawn_vehicle"):
			var spawned: VehicleActor = GameState.spawner.call("spawn_vehicle", "vipera_gt", r_pos, r_yaw, "PARKED", Color(1.0, 0.18, 0.62)) as VehicleActor
			if spawned != null:
				enter_vehicle(spawned)

	if current_vehicle != null and is_instance_valid(current_vehicle):
		current_vehicle.is_stunt_jumping = false
		current_vehicle.hp = current_vehicle.max_hp
		current_vehicle.global_position = r_pos
		current_vehicle.rotation = Vector3(0.0, r_yaw, 0.0)
		current_vehicle.steer_input = 0.0
		current_vehicle.current_speed = 18.0
		current_vehicle.velocity = fwd_v * 18.0
	else:
		global_position = r_pos
		rotation.y = r_yaw

	cam_yaw = r_yaw
	cam_pitch = -0.06 if cam_mode == 1 else -0.11
	AudioManager.play_sfx("phone", -4.5, 1.22)
	GameState.push_feed(
		"高架特技飞跃",
		"已对准【%s】引道！按住 W 全油门冲坡即可触发 0.28x 电影慢动作飞跃镜头（再按 Y 切换下一处跳台）" % String(sr["name"]),
		Color(0.14, 0.98, 0.90)
	)


func _build_fp_driveby_rig() -> Node3D:
	var root := Node3D.new()
	root.name = "FpDriveByRig"

	var glove_mat := StandardMaterial3D.new()
	glove_mat.albedo_color = Color(0.10, 0.11, 0.15)
	glove_mat.roughness = 0.58
	glove_mat.metallic = 0.12

	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color(0.84, 0.63, 0.50)
	skin_mat.roughness = 0.54

	var sleeve_mat := StandardMaterial3D.new()
	sleeve_mat.albedo_color = Color(0.11, 0.13, 0.20)
	sleeve_mat.roughness = 0.62
	sleeve_mat.metallic = 0.08

	var neon_pipe_mat := StandardMaterial3D.new()
	neon_pipe_mat.albedo_color = Color(1.0, 0.24, 0.72)
	neon_pipe_mat.emission_enabled = true
	neon_pipe_mat.emission = Color(1.0, 0.22, 0.68)
	neon_pipe_mat.emission_energy_multiplier = 2.1

	var dark_poly_mat := StandardMaterial3D.new()
	dark_poly_mat.albedo_color = Color(0.11, 0.12, 0.15)
	dark_poly_mat.roughness = 0.44
	dark_poly_mat.metallic = 0.35

	var chrome_slide_mat := StandardMaterial3D.new()
	chrome_slide_mat.albedo_color = Color(0.84, 0.88, 0.94)
	chrome_slide_mat.roughness = 0.16
	chrome_slide_mat.metallic = 0.92

	var gunmetal_mat := StandardMaterial3D.new()
	gunmetal_mat.albedo_color = Color(0.17, 0.19, 0.24)
	gunmetal_mat.roughness = 0.28
	gunmetal_mat.metallic = 0.82

	var tritium_mat := StandardMaterial3D.new()
	tritium_mat.albedo_color = Color(0.18, 1.0, 0.46)
	tritium_mat.emission_enabled = true
	tritium_mat.emission = Color(0.15, 1.0, 0.42)
	tritium_mat.emission_energy_multiplier = 3.4

	var holo_cyan_mat := StandardMaterial3D.new()
	holo_cyan_mat.albedo_color = Color(0.12, 0.96, 0.98)
	holo_cyan_mat.emission_enabled = true
	holo_cyan_mat.emission = Color(0.10, 0.94, 0.98)
	holo_cyan_mat.emission_energy_multiplier = 3.2

	# 1. 半指赛车手套手掌 + 裸露指节 + 小臂夹克袖口
	_fp_arm_holder = Node3D.new()
	_fp_arm_holder.name = "ArmHolder"
	root.add_child(_fp_arm_holder)

	var palm := MeshInstance3D.new()
	var palm_sm := SphereMesh.new()
	palm_sm.radius = 0.030
	palm_sm.height = 0.062
	palm.mesh = palm_sm
	palm.scale = Vector3(0.92, 1.08, 1.15)
	palm.position = Vector3(0.0, -0.028, 0.025)
	palm.material_override = glove_mat
	_fp_arm_holder.add_child(palm)

	var fingers := MeshInstance3D.new()
	var fg_sm := SphereMesh.new()
	fg_sm.radius = 0.024
	fg_sm.height = 0.048
	fingers.mesh = fg_sm
	fingers.position = Vector3(0.0, -0.022, -0.008)
	fingers.material_override = skin_mat
	_fp_arm_holder.add_child(fingers)

	var forearm := MeshInstance3D.new()
	forearm.name = "SleeveForearm"
	var fa_cyl := CylinderMesh.new()
	fa_cyl.top_radius = 0.032
	fa_cyl.bottom_radius = 0.044
	fa_cyl.height = 0.34
	fa_cyl.radial_segments = 14
	forearm.mesh = fa_cyl
	forearm.position = Vector3(-0.055, -0.095, 0.175)
	forearm.rotation_degrees = Vector3(68.0, -16.0, 14.0)
	forearm.material_override = sleeve_mat
	_fp_arm_holder.add_child(forearm)

	var cuff_ring := MeshInstance3D.new()
	cuff_ring.name = "SleeveCuffRing"
	var cr_cyl := CylinderMesh.new()
	cr_cyl.top_radius = 0.035
	cr_cyl.bottom_radius = 0.036
	cr_cyl.height = 0.024
	cr_cyl.radial_segments = 14
	cuff_ring.mesh = cr_cyl
	cuff_ring.position = Vector3(0.0, 0.145, 0.0)
	cuff_ring.material_override = neon_pipe_mat
	forearm.add_child(cuff_ring)

	# 2. 9mm 战术手枪高精度第一人称模型（双色拉丝镀铬往复套筒 + 氚光三点式夜视机械瞄具）
	_fp_pistol_node = Node3D.new()
	_fp_pistol_node.name = "FpPistol9mm"
	root.add_child(_fp_pistol_node)

	var p_grip := MeshInstance3D.new()
	var pg_box := BoxMesh.new()
	pg_box.size = Vector3(0.028, 0.095, 0.044)
	p_grip.mesh = pg_box
	p_grip.position = Vector3(0.0, -0.042, 0.022)
	p_grip.rotation_degrees.x = 16.0
	p_grip.material_override = dark_poly_mat
	_fp_pistol_node.add_child(p_grip)

	var p_frame := MeshInstance3D.new()
	var pf_box := BoxMesh.new()
	pf_box.size = Vector3(0.030, 0.024, 0.185)
	p_frame.mesh = pf_box
	p_frame.position = Vector3(0.0, 0.006, -0.048)
	p_frame.material_override = dark_poly_mat
	_fp_pistol_node.add_child(p_frame)

	var p_barrel := MeshInstance3D.new()
	var pb_cyl := CylinderMesh.new()
	pb_cyl.top_radius = 0.0085
	pb_cyl.bottom_radius = 0.0085
	pb_cyl.height = 0.19
	p_barrel.mesh = pb_cyl
	p_barrel.rotation_degrees.x = 90.0
	p_barrel.position = Vector3(0.0, 0.024, -0.058)
	p_barrel.material_override = gunmetal_mat
	_fp_pistol_node.add_child(p_barrel)

	_fp_pistol_slide = Node3D.new()
	_fp_pistol_slide.name = "PistolSlide"
	_fp_pistol_node.add_child(_fp_pistol_slide)

	var slide_body := MeshInstance3D.new()
	var sb_box := BoxMesh.new()
	sb_box.size = Vector3(0.031, 0.028, 0.192)
	slide_body.mesh = sb_box
	slide_body.position = Vector3(0.0, 0.026, -0.048)
	slide_body.material_override = chrome_slide_mat
	_fp_pistol_slide.add_child(slide_body)

	# 氚光三点夜视准星（后照门双绿点 + 前准星单绿点）
	for sx: float in [-0.008, 0.008]:
		var rs_dot := MeshInstance3D.new()
		var rs_sm := SphereMesh.new()
		rs_sm.radius = 0.0028
		rs_sm.height = 0.0056
		rs_dot.mesh = rs_sm
		rs_dot.position = Vector3(sx, 0.043, 0.038)
		rs_dot.material_override = tritium_mat
		_fp_pistol_slide.add_child(rs_dot)
	var fs_dot := MeshInstance3D.new()
	var fs_sm := SphereMesh.new()
	fs_sm.radius = 0.0030
	fs_sm.height = 0.0060
	fs_dot.mesh = fs_sm
	fs_dot.position = Vector3(0.0, 0.043, -0.134)
	fs_dot.material_override = tritium_mat
	_fp_pistol_slide.add_child(fs_dot)

	# 3. Vice 微型冲锋枪高精度第一人称模型（加长弹匣 + 散热孔护筒 + 霓虹全息瞄具 + 往复枪机拉柄）
	_fp_smg_node = Node3D.new()
	_fp_smg_node.name = "FpMicroSmg"
	_fp_smg_node.visible = false
	root.add_child(_fp_smg_node)

	var s_recv := MeshInstance3D.new()
	var sr_box := BoxMesh.new()
	sr_box.size = Vector3(0.038, 0.052, 0.235)
	s_recv.mesh = sr_box
	s_recv.position = Vector3(0.0, 0.020, -0.055)
	s_recv.material_override = gunmetal_mat
	_fp_smg_node.add_child(s_recv)

	var s_grip := MeshInstance3D.new()
	s_grip.mesh = pg_box
	s_grip.position = Vector3(0.0, -0.042, 0.015)
	s_grip.rotation_degrees.x = 14.0
	s_grip.material_override = dark_poly_mat
	_fp_smg_node.add_child(s_grip)

	var s_mag := MeshInstance3D.new()
	var sm_box := BoxMesh.new()
	sm_box.size = Vector3(0.024, 0.145, 0.034)
	s_mag.mesh = sm_box
	s_mag.position = Vector3(0.0, -0.068, -0.088)
	s_mag.rotation_degrees.x = -8.0
	s_mag.material_override = dark_poly_mat
	_fp_smg_node.add_child(s_mag)

	var s_shroud := MeshInstance3D.new()
	var sh_cyl := CylinderMesh.new()
	sh_cyl.top_radius = 0.016
	sh_cyl.bottom_radius = 0.018
	sh_cyl.height = 0.12
	s_shroud.mesh = sh_cyl
	s_shroud.rotation_degrees.x = 90.0
	s_shroud.position = Vector3(0.0, 0.022, -0.215)
	s_shroud.material_override = dark_poly_mat
	_fp_smg_node.add_child(s_shroud)

	var holo_ring := MeshInstance3D.new()
	var hr_tor := TorusMesh.new()
	hr_tor.inner_radius = 0.014
	hr_tor.outer_radius = 0.0175
	holo_ring.mesh = hr_tor
	holo_ring.rotation_degrees.x = 90.0
	holo_ring.position = Vector3(0.0, 0.062, -0.035)
	holo_ring.material_override = holo_cyan_mat
	_fp_smg_node.add_child(holo_ring)

	_fp_smg_bolt = Node3D.new()
	_fp_smg_bolt.name = "SmgBolt"
	_fp_smg_node.add_child(_fp_smg_bolt)
	var bolt_knob := MeshInstance3D.new()
	var bk_cyl := CylinderMesh.new()
	bk_cyl.top_radius = 0.006
	bk_cyl.bottom_radius = 0.006
	bk_cyl.height = 0.028
	bolt_knob.mesh = bk_cyl
	bolt_knob.rotation_degrees.z = 90.0
	bolt_knob.position = Vector3(0.024, 0.032, -0.085)
	bolt_knob.material_override = chrome_slide_mat
	_fp_smg_bolt.add_child(bolt_knob)

	# 4. 枪口标记点 + 3D 十字星芒枪口焰 + 瞬态暖橙枪口火光
	_fp_muzzle_marker = Marker3D.new()
	_fp_muzzle_marker.name = "FpMuzzleMarker"
	_fp_muzzle_marker.position = Vector3(0.0, 0.026, -0.165)
	root.add_child(_fp_muzzle_marker)

	_fp_muzzle_flash = Node3D.new()
	_fp_muzzle_flash.name = "FpMuzzleFlash"
	_fp_muzzle_flash.visible = false
	_fp_muzzle_marker.add_child(_fp_muzzle_flash)

	var flash_mat := StandardMaterial3D.new()
	flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flash_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	flash_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	flash_mat.albedo_color = Color(1.0, 0.78, 0.28, 0.92)

	for fin_i: int in range(3):
		var fin := MeshInstance3D.new()
		fin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var f_bm := BoxMesh.new()
		f_bm.size = Vector3(0.13, 0.024, 0.09)
		fin.mesh = f_bm
		fin.rotation_degrees.z = float(fin_i) * 60.0
		fin.position = Vector3(0.0, 0.0, -0.035)
		fin.material_override = flash_mat
		_fp_muzzle_flash.add_child(fin)

	_fp_muzzle_light = OmniLight3D.new()
	_fp_muzzle_light.light_color = Color(1.0, 0.74, 0.32)
	_fp_muzzle_light.light_energy = 2.8
	_fp_muzzle_light.omni_range = 6.5
	_fp_muzzle_light.shadow_enabled = false
	_fp_muzzle_light.visible = false
	_fp_muzzle_marker.add_child(_fp_muzzle_light)

	return root


func _update_fp_driveby_viewmodel(real_dt: float, show_rig: bool) -> void:
	if _fp_driveby_rig == null:
		return
	_fp_driveby_rig.visible = show_rig
	if not show_rig:
		if _fp_muzzle_flash != null:
			_fp_muzzle_flash.visible = false
		if _fp_muzzle_light != null:
			_fp_muzzle_light.visible = false
		return

	var wid: String = String(WeaponSystem.WEAPONS[weapon_index]["id"])
	var is_smg: bool = (wid == "smg")
	if _fp_pistol_node != null:
		_fp_pistol_node.visible = not is_smg
	if _fp_smg_node != null:
		_fp_smg_node.visible = is_smg
	if _fp_muzzle_marker != null:
		_fp_muzzle_marker.position = Vector3(0.0, 0.024, -0.285 if is_smg else -0.165)

	_fp_recoil = move_toward(_fp_recoil, 0.0, real_dt * 11.5)
	_fp_slide_kick = move_toward(_fp_slide_kick, 0.0, real_dt * 16.0)
	if _fp_pistol_slide != null:
		_fp_pistol_slide.position.z = _fp_slide_kick * 0.040
	if _fp_smg_bolt != null:
		_fp_smg_bolt.position.z = _fp_slide_kick * 0.044

	if _fp_flash_timer > 0.0:
		_fp_flash_timer = maxf(0.0, _fp_flash_timer - real_dt)
		var f_on: bool = _fp_flash_timer > 0.0
		if _fp_muzzle_flash != null:
			_fp_muzzle_flash.visible = f_on
		if _fp_muzzle_light != null:
			_fp_muzzle_light.visible = f_on

	var veh_spd: float = absf(current_vehicle.current_speed) if current_vehicle != null else 0.0
	_fp_sway_phase += real_dt * (4.0 + veh_spd * 0.22)
	var sway_x: float = sin(_fp_sway_phase) * 0.0035
	var sway_y: float = cos(_fp_sway_phase * 2.0) * 0.0028
	var lower_holster: float = (1.0 - _fp_lean_blend) * 0.18

	var side_f: float = float(_fp_lean_side)
	if _fp_arm_holder != null:
		var fa: MeshInstance3D = _fp_arm_holder.get_node_or_null("SleeveForearm") as MeshInstance3D
		if fa != null:
			fa.position = Vector3(0.055 * side_f, -0.095, 0.175)
			fa.rotation_degrees = Vector3(68.0, 16.0 * side_f, -14.0 * side_f)
	var base_x: float = -0.185 if _fp_lean_side == -1 else 0.195
	var ads_tight: float = 0.032 if Input.is_action_pressed("aim") else 0.0
	_fp_driveby_rig.position = Vector3(
		base_x - signf(base_x) * ads_tight + sway_x,
		-0.140 - lower_holster + sway_y + _fp_recoil * 0.016,
		-0.385 + _fp_recoil * 0.048
	)
	var conv_yaw: float = -0.046 if _fp_lean_side == -1 else 0.048
	var cant_roll: float = 0.12 if _fp_lean_side == -1 else -0.10
	_fp_driveby_rig.rotation = Vector3(
		0.024 + _fp_recoil * 0.17 - lower_holster * 0.9,
		conv_yaw,
		cant_roll
	)


func _trigger_fp_gun_shot_fx() -> void:
	_fp_recoil = 1.0
	_fp_slide_kick = 1.0
	_fp_flash_timer = 0.052
	if _fp_muzzle_flash != null:
		_fp_muzzle_flash.visible = true
		_fp_muzzle_flash.rotation.z = randf() * TAU
		_fp_muzzle_flash.scale = Vector3.ONE * randf_range(0.88, 1.24)
	if _fp_muzzle_light != null:
		_fp_muzzle_light.visible = true

	var world_n: Node3D = get_parent() as Node3D
	if world_n == null or _fp_driveby_rig == null:
		return
	var shell := MeshInstance3D.new()
	shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sc := CylinderMesh.new()
	sc.top_radius = 0.0055
	sc.bottom_radius = 0.0055
	sc.height = 0.022
	sc.radial_segments = 8
	shell.mesh = sc
	var brass_m := StandardMaterial3D.new()
	brass_m.albedo_color = Color(0.95, 0.78, 0.30)
	brass_m.metallic = 0.92
	brass_m.roughness = 0.18
	brass_m.emission_enabled = true
	brass_m.emission = Color(0.95, 0.72, 0.22)
	brass_m.emission_energy_multiplier = 0.65
	shell.material_override = brass_m
	world_n.add_child(shell)

	var eject_origin: Vector3 = _fp_driveby_rig.global_position + camera.global_transform.basis * Vector3(0.02, 0.035, -0.05)
	shell.global_position = eject_origin
	var side_eject: float = 1.0 if _fp_lean_side == -1 else -1.0
	var eject_vel: Vector3 = (
		camera.global_transform.basis.x * (side_eject * randf_range(1.6, 2.4))
		+ camera.global_transform.basis.y * randf_range(1.3, 1.9)
		+ (current_vehicle.velocity if current_vehicle != null else Vector3.ZERO)
	)
	var peak_pos: Vector3 = eject_origin + eject_vel * 0.16 + Vector3(0.0, -0.12, 0.0)
	var end_pos: Vector3 = eject_origin + eject_vel * 0.34 + Vector3(0.0, -0.68, 0.0)
	var tw: Tween = world_n.create_tween()
	tw.tween_property(shell, "global_position", peak_pos, 0.14)
	tw.parallel().tween_property(shell, "rotation_degrees", Vector3(260.0, 180.0, 310.0), 0.14)
	tw.tween_property(shell, "global_position", end_pos, 0.18)
	tw.parallel().tween_property(shell, "rotation_degrees", Vector3(620.0, 410.0, 680.0), 0.18)
	tw.tween_callback(shell.queue_free)

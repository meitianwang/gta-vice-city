extends CharacterBody3D
class_name PlayerController
## 玩家主控制器：第三人称步行/冲刺/跳跃、过肩瞄准、5 种武器射击与车载射击、随时拦车抢夺与多档追尾镜头

const STROLL_SPEED: float = 1.65 # 街头慢走 (Alt)
const WALK_SPEED: float = 6.10   # 加速走至常规跑满速 (WASD)
const SPRINT_SPEED: float = 8.85 # 全力冲刺 (Shift)
const ADS_SPEED: float = 2.45    # 瞄准横移
const JUMP_VELOCITY: float = 6.07
const GRAVITY: float = 20.0
const JUMP_LAUNCH_DURATION: float = 0.133
const JUMP_LAND_DURATION: float = 0.300
const MOUSE_SENS: float = 0.0022

var max_hp: float = 100.0
var hp: float = 100.0
var max_armor: float = 100.0
var armor: float = 0.0
var is_wasted: bool = false

var current_vehicle: VehicleActor = null
var nearest_vehicle: VehicleActor = null
var nearest_shop: Dictionary = {}
var pending_weapon_swap: Dictionary = {}
var _last_weapon_swap_msec: int = -5000
static var _swim_foam_sphere_mesh: SphereMesh = null


static func clear_cache() -> void:
	_swim_foam_sphere_mesh = null
var _store_item_cursor: int = 0
var _last_store_id: String = ""

## 主角控制器：10 槽位 33 款武器库、产业收购、步入式室内交互与全栖驾驶
var weapon_index: int = 0
var clip_ammo: Array[int] = []
var reserve_ammo: Array[int] = []
var owned_weapons: Array[bool] = []
var stamina: float = 100.0
var infinite_sprint: bool = false
var sniper_zoom_fov: float = 24.0
var _fp_aim_elapsed: float = 0.0
var _camera_shutter_flash: float = 0.0
var _throw_charging: bool = false
var _throw_charge_time: float = 0.0
var _pre_vehicle_weapon_index: int = -1
var _vehicle_weapon_manual_changed: bool = false
var _vehicle_look_side: int = 0
var _was_vehicle_side_looking: bool = false
var _debug_force_aim: bool = false
var is_busted: bool = false
var fire_cooldown: float = 0.0
var reload_timer: float = 0.0
var is_reloading: bool = false
var _aim_hold_timer: float = 0.0
var aim_target_locked: bool = false
var aim_locked_target: Node3D = null
var is_crouching: bool = false
var _shoulder_side: float = 1.0
var _melee_combo: int = 0
var _melee_combo_reset: float = 0.0
var _boarding_vehicle: VehicleActor = null
var _boarding_timer: float = 0.0
var _boarding_side: float = -1.0 # -1 左侧驾驶门, +1 右侧副驾门滑入驾驶位
var _boarding_duration: float = 0.62
var _boarding_is_bike: bool = false
var _boarding_pullout_pending: bool = false
var _boarding_quick_jack: bool = false
var _boarding_align_mode: String = ""
var _bomber_anim_timer: float = 0.0
var _player_knockdown_timer: float = 0.0
var _cough_slow_timer: float = 0.0
var _cough_sfx_cd: float = 0.0
var _rc_return_pos: Vector3 = Vector3.ZERO
var _rc_return_yaw: float = 0.0
var _was_on_floor: bool = true
var _prev_vert_vel: float = 0.0

## 地面四档步态包络、耐力与三段式跳跃状态
var _loco_move_ratio: float = 0.0
var _loco_sprint_blend: float = 0.0
var _sprint_exhausted: bool = false
var _idle_playidle_timer: float = 0.0
var _sprint_tap_boost: float = 0.0
var _loco_transient_clip: String = ""
var _loco_transient_timer: float = 0.0
var _loco_transient_dur: float = 0.28
var _loco_was_fast_ground: bool = false
var _jump_stage: String = ""
var _jump_timer: float = 0.0
var _jump_stage_dur: float = 0.133
var _jump_air_elapsed: float = 0.0
var _jump_had_move_input: bool = false
var _jump_pre_ratio: float = 0.0
var _jump_pre_sprint: float = 0.0
var _jump_launch_dir: Vector3 = Vector3.FORWARD

## 摄像机组件与状态
var cam_yaw_pivot: Node3D = null
var cam_pitch_pivot: Node3D = null
var spring_arm: SpringArm3D = null
var camera: Camera3D = null
var visuals: CharacterVisuals = null
var night_fill_light: OmniLight3D = null

var cam_yaw: float = 0.0
var cam_pitch: float = -0.14
var cam_mode: int = 0 # 0 = 标准追尾, 1 = 近景追尾, 2 = 远景追尾, 3 = 高空俯视全景
var _mouse_look_idle: float = 2.0
var _shake_strength: float = 0.0
var _cam_recoil_pitch: float = 0.0
var _cam_recoil_yaw: float = 0.0
var _crosshair_bloom: float = 0.0
var _delayed_reload_timer: float = 0.0
var _wasted_timer: float = 0.0
var _wasted_duration: float = 3.4
var _wasted_prior_wanted: int = 0
var _respawn_fade_timer: float = 0.0
var _pivot_brake_timer: float = 0.0
var _turn_bank: float = 0.0
var _exit_vehicle_grace: float = 0.0
var _greet_cooldown: float = 0.0
var nearest_property: Dictionary = {}
var is_swimming: bool = false
var is_drowning: bool = false
var _drown_voice_cd: float = 0.0
var _swim_splash_timer: float = 0.0

## 高架特技飞跃慢动作电影镜头状态
var _stunt_cam_was_active: bool = false
var _stunt_orbit_prog: float = 0.0
var _stunt_cam_pos_smooth: Vector3 = Vector3.ZERO
var _prev_focus_pos: Vector3 = Vector3.ZERO
var _curr_focus_pos: Vector3 = Vector3.ZERO
var _prev_veh_yaw: float = 0.0
var _curr_veh_yaw: float = 0.0
var _focus_interp_ready: bool = false


func _ready() -> void:
	GameState.player = self
	collision_layer = 2
	collision_mask = 1 | 4 | 8 | 16
	add_to_group("player")
	add_to_group("damageable")

	_init_arsenal()
	_build_player_nodes()
	set_facing_yaw(GameState.NEW_GAME_SPAWN_YAW)
	sync_completion_perks()
	_equip_weapon(weapon_index)
	GameState.apply_pending_save_if_any()
	sync_completion_perks()

	if DisplayServer.get_name() != "headless" and not (GameState.frontend_active or GameState.pause_menu_open or GameState.world_map_open):
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _init_arsenal() -> void:
	var n: int = WeaponSystem.WEAPONS.size()
	clip_ammo.resize(n)
	reserve_ammo.resize(n)
	owned_weapons.resize(n)
	var starter_ids: Array[String] = ["fists"]
	for i: int in range(n):
		var w: Dictionary = WeaponSystem.WEAPONS[i]
		var wid: String = String(w["id"])
		var has_it: bool = wid in starter_ids
		owned_weapons[i] = has_it
		clip_ammo[i] = int(w["clip_size"]) if has_it else 0
		reserve_ammo[i] = int(w["reserve_max"]) if has_it else 0
	weapon_index = 0


func set_facing_yaw(target_yaw: float) -> void:
	rotation = Vector3.ZERO
	cam_yaw = target_yaw
	if visuals != null and is_instance_valid(visuals):
		visuals.rotation = Vector3(0.0, target_yaw, 0.0)
	if cam_yaw_pivot != null and is_instance_valid(cam_yaw_pivot):
		cam_yaw_pivot.rotation = Vector3(0.0, target_yaw, 0.0)


func give_weapon(weapon_id: String, equip_now: bool = false) -> void:
	var idx: int = WeaponSystem.find_index(weapon_id)
	if idx < 0 or idx >= WeaponSystem.WEAPONS.size():
		return
	var w: Dictionary = WeaponSystem.WEAPONS[idx]
	owned_weapons[idx] = true
	var cmax: int = int(w["clip_size"])
	var rmax: int = int(w["reserve_max"])
	if cmax > 0:
		var grant_total: int = int(PickupCatalog.STREET_DEFAULT_AMMO.get(weapon_id, maxi(cmax * 3, 12)))
		clip_ammo[idx] = cmax
		reserve_ammo[idx] = mini(rmax, reserve_ammo[idx] + maxi(0, grant_total - cmax))
	if weapon_id == "remote_grenade":
		var det_i: int = WeaponSystem.find_index("detonator")
		if det_i > 0 and det_i < owned_weapons.size():
			owned_weapons[det_i] = true
	if equip_now:
		_equip_weapon(idx)


func _weapon_index_has_usable_ammo(idx: int) -> bool:
	if idx < 0 or idx >= WeaponSystem.WEAPONS.size():
		return false
	var w: Dictionary = WeaponSystem.WEAPONS[idx]
	var cmax: int = int(w.get("clip_size", 0))
	if cmax <= 0 and String(w.get("category", "melee")) == "melee":
		return true
	return (clip_ammo[idx] + reserve_ammo[idx]) > 0


func get_slot_owned_weapon_index(slot_idx: int, preferred_idx: int = -1) -> int:
	if preferred_idx > 0 and preferred_idx < owned_weapons.size():
		if int(WeaponSystem.WEAPONS[preferred_idx]["slot"]) == slot_idx and owned_weapons[preferred_idx] and _weapon_index_has_usable_ammo(preferred_idx):
			return preferred_idx
	if weapon_index > 0 and weapon_index < owned_weapons.size():
		if int(WeaponSystem.WEAPONS[weapon_index]["slot"]) == slot_idx and owned_weapons[weapon_index] and _weapon_index_has_usable_ammo(weapon_index):
			return weapon_index
	var slot_list: Array[int] = WeaponCatalog.get_slot_weapons(slot_idx)
	for idx: int in slot_list:
		if idx == 0:
			continue
		if idx < owned_weapons.size() and owned_weapons[idx] and _weapon_index_has_usable_ammo(idx):
			return idx
	return -1


func add_ammo_to_weapon_index(idx: int, add_total: int) -> void:
	if idx <= 0 or idx >= WeaponSystem.WEAPONS.size() or add_total <= 0:
		return
	var cmax: int = int(WeaponSystem.WEAPONS[idx].get("clip_size", 0))
	if cmax <= 0:
		return
	var rem: int = add_total
	if clip_ammo[idx] < cmax:
		var fill: int = mini(cmax - clip_ammo[idx], rem)
		clip_ammo[idx] += fill
		rem -= fill
	if rem > 0:
		reserve_ammo[idx] = clampi(reserve_ammo[idx] + rem, 0, 9999)


func try_collect_dropped_weapon(weapon_id: String, drop_ammo: int, force_replace: bool = false) -> Dictionary:
	var idx: int = WeaponSystem.find_index(weapon_id)
	if idx <= 0 or idx >= WeaponSystem.WEAPONS.size():
		return {"collected": false, "extracted_ammo": 0}
	var w: Dictionary = WeaponSystem.WEAPONS[idx]
	var slot_idx: int = int(w.get("slot", 0))
	var cmax: int = int(w.get("clip_size", 0))
	var cur_idx: int = get_slot_owned_weapon_index(slot_idx, idx)

	if cur_idx == -1:
		for s_i: int in WeaponCatalog.get_slot_weapons(slot_idx):
			if s_i > 0 and s_i < owned_weapons.size():
				owned_weapons[s_i] = false
				clip_ammo[s_i] = 0
				reserve_ammo[s_i] = 0
		owned_weapons[idx] = true
		if cmax > 0:
			var grant_total: int = maxi(1, drop_ammo)
			clip_ammo[idx] = mini(cmax, grant_total)
			reserve_ammo[idx] = clampi(grant_total - clip_ammo[idx], 0, 9999)
		if weapon_index == 0:
			_equip_weapon(idx)
		else:
			_refresh_carried_visuals()
		return {"collected": true, "extracted_ammo": 0}

	if cur_idx == idx:
		if cmax > 0 and drop_ammo > 0:
			add_ammo_to_weapon_index(idx, drop_ammo)
		return {"collected": true, "extracted_ammo": 0}

	if force_replace:
		var now_ms: int = Time.get_ticks_msec()
		if now_ms - _last_weapon_swap_msec < 1500:
			return {"collected": false, "extracted_ammo": 0}
		var total_for_new: int = maxi(1, drop_ammo)
		if WeaponCatalog.is_shared_slot_caliber(slot_idx):
			var pooled: int = 0
			for s_i: int in WeaponCatalog.get_slot_weapons(slot_idx):
				if s_i > 0 and s_i < owned_weapons.size() and owned_weapons[s_i]:
					pooled = maxi(pooled, clip_ammo[s_i] + reserve_ammo[s_i])
			total_for_new = maxi(1, pooled + maxi(0, drop_ammo))
		var was_slot_equipped: bool = (weapon_index == 0 or int(WeaponSystem.WEAPONS[weapon_index].get("slot", -1)) == slot_idx)
		for s_i: int in WeaponCatalog.get_slot_weapons(slot_idx):
			if s_i > 0 and s_i < owned_weapons.size():
				owned_weapons[s_i] = false
				clip_ammo[s_i] = 0
				reserve_ammo[s_i] = 0
		owned_weapons[idx] = true
		if cmax > 0:
			clip_ammo[idx] = mini(cmax, total_for_new)
			reserve_ammo[idx] = clampi(total_for_new - clip_ammo[idx], 0, 9999)
		_last_weapon_swap_msec = now_ms
		if was_slot_equipped:
			_equip_weapon(idx)
		else:
			_refresh_carried_visuals()
		return {"collected": true, "extracted_ammo": 0}

	if drop_ammo > 0 and WeaponCatalog.is_shared_slot_caliber(slot_idx):
		add_ammo_to_weapon_index(cur_idx, drop_ammo)
		return {"collected": false, "extracted_ammo": drop_ammo}

	return {"collected": false, "extracted_ammo": 0}


func has_pending_weapon_swap() -> bool:
	if current_vehicle != null or is_wasted or is_busted or pending_weapon_swap.is_empty():
		return false
	var p_node: Variant = pending_weapon_swap.get("node", null)
	return p_node != null and is_instance_valid(p_node)


func confirm_pending_weapon_swap() -> bool:
	if not has_pending_weapon_swap():
		return false
	if GameState.spawner != null and GameState.spawner.has_method("consume_weapon_swap_pickup"):
		return bool(GameState.spawner.call("consume_weapon_swap_pickup", pending_weapon_swap.get("node")))
	return false


func grant_weapon_pack(pack_spec: Variant) -> void:
	var weapon_ids: Array = []
	var ammo_map: Dictionary = {}
	if typeof(pack_spec) == TYPE_STRING:
		var pkey: String = String(pack_spec).to_upper()
		weapon_ids = WeaponCatalog.CHEAT_PACKS.get(pkey, []) as Array
		ammo_map = WeaponCatalog.CHEAT_PACK_AMMO.get(pkey, {}) as Dictionary
	elif typeof(pack_spec) == TYPE_DICTIONARY:
		ammo_map = pack_spec as Dictionary
		weapon_ids = ammo_map.keys()
	elif typeof(pack_spec) == TYPE_ARRAY:
		weapon_ids = pack_spec as Array

	var last_granted_idx: int = -1
	var driveby_smg_idx: int = -1
	for wid_v: Variant in weapon_ids:
		var wid: String = String(wid_v)
		var idx: int = WeaponSystem.find_index(wid)
		if idx <= 0 or idx >= WeaponSystem.WEAPONS.size():
			continue
		var w: Dictionary = WeaponSystem.WEAPONS[idx]
		var slot_idx: int = int(w.get("slot", 0))
		var cmax: int = int(w.get("clip_size", 0))
		var grant_total: int = int(ammo_map.get(wid, ammo_map.get(String(w.get("id", "")), 0)))
		var already_had: bool = owned_weapons[idx]
		for s_i: int in WeaponCatalog.get_slot_weapons(slot_idx):
			if s_i == 0 or s_i == idx:
				continue
			if s_i < owned_weapons.size():
				owned_weapons[s_i] = false
				clip_ammo[s_i] = 0
				reserve_ammo[s_i] = 0
		owned_weapons[idx] = true
		if cmax > 0:
			if grant_total > 0:
				if already_had:
					add_ammo_to_weapon_index(idx, grant_total)
				else:
					clip_ammo[idx] = mini(cmax, grant_total)
					reserve_ammo[idx] = clampi(grant_total - clip_ammo[idx], 0, 9999)
			else:
				var rmax: int = int(w.get("reserve_max", cmax))
				clip_ammo[idx] = cmax
				reserve_ammo[idx] = mini(rmax, maxi(reserve_ammo[idx] + cmax * 2, rmax))
		if wid == "remote_grenade":
			var det_idx_p: int = WeaponSystem.find_index("detonator")
			if det_idx_p > 0 and det_idx_p < owned_weapons.size():
				owned_weapons[det_idx_p] = true
		if slot_idx == 5:
			driveby_smg_idx = idx
		last_granted_idx = idx

	if current_vehicle != null and is_instance_valid(current_vehicle):
		if driveby_smg_idx > 0:
			weapon_index = driveby_smg_idx
		_refresh_carried_visuals()
	elif last_granted_idx > 0:
		_equip_weapon(last_granted_idx)
	GameState.loadout_changed.emit()


func export_save_dict() -> Dictionary:
	var save_pos: Vector3 = global_position
	if current_vehicle != null and is_instance_valid(current_vehicle):
		save_pos = current_vehicle.global_position + Vector3(2.4, 0.8, 0.0)
	var t_prof: Dictionary = GameState.protagonist_profiles["tommy"]
	return {
		"pos": [save_pos.x, save_pos.y, save_pos.z],
		"yaw": get_facing_yaw(),
		"cam_yaw": cam_yaw,
		"cam_pitch": cam_pitch,
		"hp": hp,
		"armor": armor,
		"outfit_idx": int(t_prof.get("outfit_idx", 0)),
		"weapon_index": weapon_index,
		"owned_weapons": owned_weapons.duplicate(),
		"clip_ammo": clip_ammo.duplicate(),
		"reserve_ammo": reserve_ammo.duplicate()
	}


func sync_completion_perks() -> void:
	max_hp = 200.0 if GameState.hundred_percent_unlocked else (150.0 if GameState.max_hp_bonus_unlocked else 100.0)
	max_armor = 200.0 if GameState.hundred_percent_unlocked else (150.0 if GameState.max_armor_bonus_unlocked else 100.0)
	infinite_sprint = GameState.infinite_sprint_unlocked
	hp = minf(hp, max_hp)
	armor = minf(armor, max_armor)


func apply_save_dict(d: Dictionary) -> void:
	sync_completion_perks()
	var pos_arr: Array = d.get("pos", [GameState.NEW_GAME_SPAWN_POS.x, GameState.NEW_GAME_SPAWN_POS.y, GameState.NEW_GAME_SPAWN_POS.z]) as Array
	if pos_arr.size() >= 3:
		global_position = Vector3(float(pos_arr[0]), float(pos_arr[1]), float(pos_arr[2]))
	velocity = Vector3.ZERO
	rotation = Vector3.ZERO
	var saved_yaw: float = float(d.get("yaw", cam_yaw))
	if visuals != null and is_instance_valid(visuals):
		visuals.rotation = Vector3(0.0, saved_yaw, 0.0)
	cam_yaw = float(d.get("cam_yaw", saved_yaw))
	cam_pitch = float(d.get("cam_pitch", -0.14))
	hp = clampf(float(d.get("hp", 100.0)), 1.0, max_hp)
	armor = clampf(float(d.get("armor", 0.0)), 0.0, max_armor)
	var ow: Array = d.get("owned_weapons", []) as Array
	var ca: Array = d.get("clip_ammo", []) as Array
	var ra: Array = d.get("reserve_ammo", []) as Array
	for i: int in range(mini(owned_weapons.size(), ow.size())):
		owned_weapons[i] = bool(ow[i])
	for i: int in range(mini(clip_ammo.size(), ca.size())):
		clip_ammo[i] = int(ca[i])
	for i: int in range(mini(reserve_ammo.size(), ra.size())):
		reserve_ammo[i] = int(ra[i])
	if has_method("refresh_protagonist_appearance"):
		call("refresh_protagonist_appearance")
	var w_idx: int = clampi(int(d.get("weapon_index", 0)), 0, owned_weapons.size() - 1)
	if not owned_weapons[w_idx]:
		w_idx = 0
	_equip_weapon(w_idx)
	_focus_interp_ready = false


func _equip_slot(slot_idx: int) -> void:
	var slot_list: Array[int] = WeaponCatalog.get_slot_weapons(slot_idx)
	var owned_in_slot: Array[int] = []
	for idx: int in slot_list:
		if idx < owned_weapons.size() and owned_weapons[idx]:
			if current_vehicle != null and idx > 0 and not bool(WeaponSystem.WEAPONS[idx]["drive_by"]):
				continue
			if is_drowning and idx > 0:
				continue
			owned_in_slot.append(idx)
	if owned_in_slot.is_empty():
		if slot_idx == 0:
			if current_vehicle != null:
				_vehicle_weapon_manual_changed = true
			_equip_weapon(0)
		return
	var cur_p: int = owned_in_slot.find(weapon_index)
	var next_idx: int = owned_in_slot[(cur_p + 1) % owned_in_slot.size()] if cur_p >= 0 else owned_in_slot[0]
	if current_vehicle != null:
		_vehicle_weapon_manual_changed = true
	_equip_weapon(next_idx)


func _build_player_nodes() -> void:
	safe_margin = 0.02
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.42
	cap.height = 1.80
	cs.shape = cap
	cs.position = Vector3(0.0, 0.90, 0.0)
	add_child(cs)

	visuals = CharacterVisuals.new()
	visuals.name = "PlayerVisuals"
	add_child(visuals)
	refresh_protagonist_appearance()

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
	spring_arm.margin = 0.22
	var cam_sph := SphereShape3D.new()
	cam_sph.radius = 0.18
	spring_arm.shape = cam_sph
	spring_arm.add_excluded_object(get_rid())
	cam_pitch_pivot.add_child(spring_arm)

	camera = Camera3D.new()
	camera.current = true
	camera.fov = 68.0
	camera.far = 950.0
	spring_arm.add_child(camera)

	# 夜间主角与近景柔和轮廓补光（无阴影大范围月色漫补光，确保在任何背光小巷或沙滩都清晰看清主角与脚下路面）
	night_fill_light = OmniLight3D.new()
	night_fill_light.name = "PlayerNightFill"
	night_fill_light.light_color = Color(0.88, 0.92, 1.0)
	night_fill_light.omni_range = 16.5
	night_fill_light.omni_attenuation = 1.35
	night_fill_light.light_specular = 0.0
	night_fill_light.shadow_enabled = false
	night_fill_light.position = Vector3(0.0, 3.2, 0.0)
	night_fill_light.visible = false
	add_child(night_fill_light)

	cam_yaw = rotation.y


func _unhandled_input(event: InputEvent) -> void:
	if is_wasted:
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		return

	if GameState.is_ui_blocking_input():
		return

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
		var fp_zoom_scale: float = clampf(sniper_zoom_fov / 52.0, 0.25, 1.0) if get_active_sight_mode() in ["sniper", "laserscope", "camera"] else 1.0
		var aim_mult: float = (float(GameState.user_settings.get("aim_sens", 1.0)) * fp_zoom_scale) if _is_aim_held() else 1.0
		var sx: float = MOUSE_SENS * float(GameState.user_settings.get("mouse_sens_x", 1.0)) * aim_mult
		var sy: float = MOUSE_SENS * float(GameState.user_settings.get("mouse_sens_y", 1.0)) * aim_mult
		if bool(GameState.user_settings.get("invert_y", false)):
			sy = -sy
		cam_yaw -= mm.relative.x * sx
		var max_pitch_up: float = 0.88 if is_first_person_aiming() else 0.48
		cam_pitch = clampf(cam_pitch - mm.relative.y * sy, -1.15, max_pitch_up)
		_mouse_look_idle = 0.0


func _get_raw_focus_pos() -> Vector3:
	if current_vehicle != null and is_instance_valid(current_vehicle):
		return current_vehicle.global_position
	return global_position


func _begin_focus_physics_step() -> void:
	var cur_raw: Vector3 = _get_raw_focus_pos()
	var cur_vy: float = current_vehicle.rotation.y if (current_vehicle != null and is_instance_valid(current_vehicle)) else rotation.y
	if not _focus_interp_ready or _curr_focus_pos.distance_to(cur_raw) > 12.0:
		_prev_focus_pos = cur_raw
		_curr_focus_pos = cur_raw
		_prev_veh_yaw = cur_vy
		_curr_veh_yaw = cur_vy
		_focus_interp_ready = true
	else:
		_prev_focus_pos = _curr_focus_pos
		_prev_veh_yaw = _curr_veh_yaw


func _end_focus_physics_step() -> void:
	var new_raw: Vector3 = _get_raw_focus_pos()
	var new_vy: float = current_vehicle.rotation.y if (current_vehicle != null and is_instance_valid(current_vehicle)) else rotation.y
	if _prev_focus_pos.distance_to(new_raw) > 12.0:
		_prev_focus_pos = new_raw
		_prev_veh_yaw = new_vy
	_curr_focus_pos = new_raw
	_curr_veh_yaw = new_vy


func get_visual_focus_pos() -> Vector3:
	if not _focus_interp_ready:
		return _get_raw_focus_pos()
	var raw_now: Vector3 = _get_raw_focus_pos()
	if raw_now.distance_to(_curr_focus_pos) > 12.0:
		return raw_now
	var f: float = clampf(Engine.get_physics_interpolation_fraction(), 0.0, 1.0)
	return _prev_focus_pos.lerp(_curr_focus_pos, f)


func get_facing_yaw() -> float:
	if current_vehicle != null and is_instance_valid(current_vehicle):
		return current_vehicle.rotation.y
	if visuals != null and is_instance_valid(visuals):
		return visuals.rotation.y
	return cam_yaw


func get_screen_blackout_alpha() -> float:
	if is_wasted:
		if _wasted_timer <= 1.05:
			return clampf(1.0 - (_wasted_timer / 1.05), 0.0, 1.0)
		return 0.0
	if _respawn_fade_timer > 0.0:
		return clampf(_respawn_fade_timer / 0.95, 0.0, 1.0)
	return 0.0


func get_visual_vehicle_yaw() -> float:
	if current_vehicle == null or not is_instance_valid(current_vehicle):
		return get_facing_yaw()
	if not _focus_interp_ready:
		return current_vehicle.rotation.y
	var f: float = clampf(Engine.get_physics_interpolation_fraction(), 0.0, 1.0)
	return lerp_angle(_prev_veh_yaw, _curr_veh_yaw, f)


func _process(delta: float) -> void:
	if _respawn_fade_timer > 0.0:
		var ts_f: float = maxf(Engine.time_scale, 0.05)
		_respawn_fade_timer = maxf(0.0, _respawn_fade_timer - (delta / ts_f))
	_update_camera(delta)


func _physics_process(delta: float) -> void:
	if GameState.streaming_boot_holds_physics:
		velocity = Vector3.ZERO
		return
	_begin_focus_physics_step()
	_mouse_look_idle += delta
	if _exit_vehicle_grace > 0.0:
		_exit_vehicle_grace = maxf(0.0, _exit_vehicle_grace - delta)
	if _greet_cooldown > 0.0:
		_greet_cooldown = maxf(0.0, _greet_cooldown - delta)
	if _cough_slow_timer > 0.0:
		_cough_slow_timer = maxf(0.0, _cough_slow_timer - delta)
	if _cough_sfx_cd > 0.0:
		_cough_sfx_cd = maxf(0.0, _cough_sfx_cd - delta)
	if _bomber_anim_timer > 0.0:
		_bomber_anim_timer = maxf(0.0, _bomber_anim_timer - delta)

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
			if not is_busted:
				_push_prone_from_wall(delta)
			move_and_slide()
			if is_busted:
				visuals.animate(delta, 0.0, false, 0.0, 0.0, 0.0, false, "busted_arrest")
			else:
				visuals.update_ragdoll(delta, velocity, is_on_floor())
		_end_focus_physics_step()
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
		_push_prone_from_wall(delta)
		move_and_slide()
		if visuals != null and is_instance_valid(visuals):
			var still_down: bool = visuals.update_knockdown(delta, velocity, is_on_floor())
			if not still_down:
				_player_knockdown_timer = 0.0
		_end_focus_physics_step()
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
		_process_driving_state(delta)
	elif _boarding_vehicle != null:
		_process_boarding_vehicle(delta)
	else:
		current_vehicle = null
		AudioManager.update_radio_playback(false, "")
		_process_on_foot_state(delta)

	_end_focus_physics_step()
	_update_aim_target_lock()


func _handle_hotkeys() -> void:
	if Input.is_action_just_pressed("camera_toggle"):
		cam_mode = (cam_mode + 1) % 4

	if GameState.is_ui_blocking_input():
		return

	if Input.is_action_just_pressed("weapon_1"):
		_equip_slot(0)
	elif Input.is_action_just_pressed("weapon_2"):
		_equip_slot(1)
	elif Input.is_action_just_pressed("weapon_3"):
		_equip_slot(2)
	elif Input.is_action_just_pressed("weapon_4"):
		_equip_slot(3)
	elif Input.is_action_just_pressed("weapon_5"):
		_equip_slot(4)
	elif Input.is_action_just_pressed("weapon_6"):
		_equip_slot(5)
	elif Input.is_action_just_pressed("weapon_7"):
		_equip_slot(6)
	elif Input.is_action_just_pressed("weapon_8"):
		_equip_slot(7)
	elif Input.is_key_pressed(KEY_9):
		_equip_slot(8)
	elif Input.is_key_pressed(KEY_0):
		_equip_slot(9)

	# 步行 Q / E 在军火店与五金店内切换货架商品，店外快速切换随身武器；C 键切换蹲伏
	if current_vehicle == null and not is_drowning and GameState.active_showcase_store_id == "":
		var in_catalog_store: bool = (not nearest_shop.is_empty() and PickupCatalog.STORE_CATALOGS.has(String(nearest_shop.get("id", ""))))
		if Input.is_action_just_pressed("vehicle_look_left"):
			if in_catalog_store:
				_cycle_store_item(-1)
			else:
				_cycle_carried_weapon(-1)
		elif Input.is_action_just_pressed("vehicle_look_right"):
			if in_catalog_store:
				_cycle_store_item(1)
			else:
				_cycle_carried_weapon(1)
		if Input.is_action_just_pressed("crouch_toggle"):
			var wcfg_cr: Dictionary = WeaponSystem.WEAPONS[weapon_index]
			var w_grp_cr: String = CharacterVisuals.resolve_weapon_motion_group(String(wcfg_cr["id"]))
			var can_crouch_fire_now: bool = bool(wcfg_cr.get("crouch_fire", false))
			if is_crouching:
				is_crouching = false
			elif w_grp_cr not in ["heavy", "chainsaw"] and (not _is_aim_held() or can_crouch_fire_now):
				is_crouching = true

	# 驾车时 CapsLock / 小键盘加号切换特种载具职责支线
	if current_vehicle != null and Input.is_action_just_pressed("sub_mission"):
		if GameState.mission_manager != null and GameState.mission_manager.has_method("try_toggle_vehicle_side_job"):
			GameState.show_help_message("", 0.0)
			GameState.mission_manager.call("try_toggle_vehicle_side_job", current_vehicle)

	# 驾车时切换车载电台（执法/消防/救护/军用载具仅配备专用调度电台，不播放音乐台）
	var can_tune_music_radio: bool = current_vehicle != null and not current_vehicle.has_no_music_radio()
	if Input.is_action_just_pressed("radio_next"):
		if can_tune_music_radio:
			GameState.cycle_radio_station(1, true)
			current_vehicle.radio_station_idx = GameState.radio_station_index
	elif Input.is_action_just_pressed("radio_prev") and can_tune_music_radio:
		GameState.cycle_radio_station(-1, true)
		current_vehicle.radio_station_idx = GameState.radio_station_index

	if Input.is_action_just_pressed("reload"):
		if current_vehicle != null and not Input.is_action_pressed("aim"):
			if can_tune_music_radio:
				GameState.cycle_radio_station(1, true)
				current_vehicle.radio_station_idx = GameState.radio_station_index
		else:
			_start_reload()

	if Input.is_action_just_pressed("interact"):
		if _boarding_vehicle != null:
			cancel_boarding_vehicle()
		elif current_vehicle != null:
			if GameState.rc_remote_active:
				current_vehicle.apply_damage(9999.0, current_vehicle.global_position, null)
			elif not GameState.pay_n_spray_busy:
				exit_current_vehicle()
		elif nearest_vehicle != null and not GameState.rail_shooter_active:
			start_boarding_vehicle(nearest_vehicle)

	if Input.is_action_just_pressed("shop_buy"):
		execute_primary_b_interaction()


func _reset_locomotion_state() -> void:
	_loco_move_ratio = 0.0
	_loco_sprint_blend = 0.0
	_sprint_tap_boost = 0.0
	_loco_transient_clip = ""
	_loco_transient_timer = 0.0
	_loco_was_fast_ground = false
	_jump_stage = ""
	_jump_timer = 0.0
	_jump_air_elapsed = 0.0


func _process_on_foot_state(delta: float) -> void:
	if rotation != Vector3.ZERO:
		rotation = Vector3.ZERO
	AudioManager.update_vehicle_engine(false, 0.0, false)
	var fp_aim_now: bool = is_first_person_aiming()
	visuals.visible = not fp_aim_now
	collision_layer = 2

	var in_vec := Vector2.ZERO
	if not GameState.is_ui_blocking_input() and not fp_aim_now:
		in_vec.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
		in_vec.y = Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	if in_vec.length() > 1.0:
		in_vec = in_vec.normalized()

	var cam_basis := Basis(Vector3.UP, cam_yaw)
	var move_dir: Vector3 = (cam_basis * Vector3(in_vec.x, 0.0, in_vec.y))
	move_dir.y = 0.0
	var has_move_input: bool = move_dir.length() > 0.04
	if has_move_input:
		move_dir = move_dir.normalized()
	else:
		move_dir = Vector3.ZERO

	var wcfg_foot: Dictionary = WeaponSystem.WEAPONS[weapon_index]
	var active_wid_foot: String = String(wcfg_foot["id"])
	var w_group: String = CharacterVisuals.resolve_weapon_motion_group(active_wid_foot)
	var can_sprint_group: bool = w_group in ["unarmed", "one_armed"]
	var can_jump_group: bool = (w_group != "heavy")
	var group_run_spd: float = WALK_SPEED
	if w_group == "two_armed_gun":
		group_run_spd = 5.05
	elif w_group == "chainsaw":
		group_run_spd = 4.55
	elif w_group == "heavy":
		group_run_spd = 5.55

	var gun_aiming: bool = is_reticle_visible() and not is_drowning
	var can_move_aim: bool = bool(wcfg_foot.get("move_aim", wcfg_foot.get("aim_move", false)))
	var can_move_fire: bool = bool(wcfg_foot.get("move_fire", false))
	var firing_now: bool = fire_cooldown > 0.0 or Input.is_action_pressed("fire")
	var can_aim_move: bool = can_move_fire if firing_now else (can_move_aim or can_move_fire)
	var can_crouch_fire: bool = bool(wcfg_foot.get("crouch_fire", false))
	if is_crouching:
		if has_move_input or w_group in ["heavy", "chainsaw"]:
			is_crouching = false
		elif not can_crouch_fire and (_is_aim_held() or _aim_hold_timer > 0.0 or Input.is_action_pressed("fire")):
			is_crouching = false
	var tap_sprint_cfg: bool = bool(GameState.user_settings.get("tap_to_sprint", false))
	if tap_sprint_cfg and not GameState.is_ui_blocking_input() and Input.is_action_just_pressed("sprint"):
		_sprint_tap_boost = clampf(_sprint_tap_boost + 0.42, 0.0, 1.0)
	else:
		_sprint_tap_boost = move_toward(_sprint_tap_boost, 0.0, delta * 0.85)

	var sprint_key_active: bool = Input.is_action_pressed("sprint") or (tap_sprint_cfg and _sprint_tap_boost > 0.12)
	var strolling: bool = Input.is_action_pressed("walk_slow") and not gun_aiming
	var sprinting: bool = sprint_key_active and can_sprint_group and not _sprint_exhausted and not gun_aiming and not strolling and has_move_input
	if sprinting and is_crouching:
		is_crouching = false

	# 耐力消耗与透支喘息恢复
	if sprinting and is_on_floor() and not is_drowning and not infinite_sprint:
		stamina = maxf(-30.0, stamina - 10.0 * delta)
		if stamina <= -29.5:
			_sprint_exhausted = true
			sprinting = false
	else:
		var cur_h_for_stam: float = Vector2(velocity.x, velocity.z).length()
		var rec_rate: float = 7.5 if cur_h_for_stam < 2.2 else 3.0
		stamina = minf(100.0, stamina + rec_rate * delta)
		if _sprint_exhausted and stamina >= 15.0:
			_sprint_exhausted = false

	# 四档步态包络推进：静止 (0.0) -> 慢走 (0.85) -> 加速走过渡 (1.0..2.0) -> 常规跑 (2.0) + 冲刺混合 (0..1)
	var prev_ratio: float = _loco_move_ratio
	if is_drowning or fp_aim_now:
		_loco_move_ratio = 0.0
		_loco_sprint_blend = 0.0
	elif gun_aiming:
		var aim_target_r: float = 1.15 if (has_move_input and can_aim_move and not is_crouching) else 0.0
		_loco_move_ratio = move_toward(_loco_move_ratio, aim_target_r, delta * 6.5)
		_loco_sprint_blend = move_toward(_loco_sprint_blend, 0.0, delta * 5.0)
	elif is_crouching:
		_loco_move_ratio = move_toward(_loco_move_ratio, 0.0, delta * 6.5)
		_loco_sprint_blend = move_toward(_loco_sprint_blend, 0.0, delta * 5.0)
	elif has_move_input:
		if strolling:
			_loco_move_ratio = move_toward(_loco_move_ratio, 0.85, delta * (4.8 if _loco_move_ratio < 0.85 else 5.2))
			_loco_sprint_blend = move_toward(_loco_sprint_blend, 0.0, delta * 4.2)
		else:
			var ramp_up: float = 4.8 if _loco_move_ratio < 1.0 else (3.3 if not sprinting else 5.0)
			_loco_move_ratio = move_toward(_loco_move_ratio, 2.0, delta * ramp_up)
			if sprinting and _loco_move_ratio >= 1.25:
				_loco_sprint_blend = move_toward(_loco_sprint_blend, 1.0, delta * 2.2)
			else:
				_loco_sprint_blend = move_toward(_loco_sprint_blend, 0.0, delta * 3.6)
	else:
		_loco_move_ratio = move_toward(_loco_move_ratio, 0.0, delta * 6.8)
		_loco_sprint_blend = move_toward(_loco_sprint_blend, 0.0, delta * 4.8)

	if _loco_transient_timer > 0.0:
		_loco_transient_timer = maxf(0.0, _loco_transient_timer - delta)
		if _loco_transient_timer <= 0.0:
			_loco_transient_clip = ""

	# 检测深水落水溺水状态：水深没过胸口 (y < -1.04) 进入水面挣扎扑腾并持续扣血直至溺亡
	var was_drowning: bool = is_drowning
	var space_w: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var w_floor_q := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 1.4, 0.0), global_position + Vector3(0.0, -4.5, 0.0), 1)
	var w_floor_hit: Dictionary = space_w.intersect_ray(w_floor_q)
	var floor_y_below: float = float(w_floor_hit["position"].y) if not w_floor_hit.is_empty() else -8.5

	var over_water_cell: bool = GameState.has_water_cell_xz(global_position.x, global_position.z)
	if GameState.rail_shooter_active:
		is_drowning = false
	elif not over_water_cell:
		is_drowning = false
	elif not is_drowning and global_position.y < -1.04 and floor_y_below < -1.06:
		is_drowning = true
	elif is_drowning and floor_y_below > -0.96:
		is_drowning = false
		global_position.y = maxf(global_position.y, floor_y_below + 0.06)
	is_swimming = is_drowning

	if was_drowning != is_drowning:
		_reset_locomotion_state()
		if is_drowning:
			is_crouching = false
			_drown_voice_cd = 0.08
			AudioManager.play_sfx_3d("water_splash", global_position, -2.5, randf_range(0.92, 1.06), 45.0)
			if weapon_index > 0:
				weapon_index = 0
		_refresh_carried_visuals()

	var cur_horiz := Vector3(velocity.x, 0.0, velocity.z)
	var cur_spd: float = cur_horiz.length()

	# 起步迈步与快跑急停缓冲触发
	if is_on_floor() and not is_drowning and _jump_stage == "":
		if prev_ratio < 0.06 and has_move_input and not gun_aiming and not is_crouching:
			_loco_transient_clip = "walk_start_armed" if w_group == "two_armed_gun" else ("walk_start_heavy" if w_group == "heavy" else ("walk_start_saw" if w_group == "chainsaw" else "walk_start"))
			_loco_transient_dur = 0.27
			_loco_transient_timer = _loco_transient_dur
		elif _loco_was_fast_ground and not has_move_input and not gun_aiming:
			_loco_transient_clip = "run_stop_left" if visuals._loco_cycle_phase < 0.5 else "run_stop_right"
			_loco_transient_dur = 0.54
			_loco_transient_timer = _loco_transient_dur
		elif (has_move_input or gun_aiming) and _loco_transient_clip.begins_with("run_stop"):
			_loco_transient_clip = ""
			_loco_transient_timer = 0.0
	_loco_was_fast_ground = is_on_floor() and not is_drowning and _jump_stage == "" and (prev_ratio > 1.65 and cur_spd > 4.2)

	var tap_spd_mult: float = 1.0 + (_sprint_tap_boost * 0.10 if tap_sprint_cfg else 0.0)
	var target_spd: float = 0.0
	if is_drowning:
		target_spd = 0.45
	elif fp_aim_now:
		target_spd = 0.0
	elif is_crouching:
		target_spd = 0.0
	elif gun_aiming:
		if can_aim_move:
			target_spd = ADS_SPEED * 1.25
		else:
			target_spd = 0.0 if fire_cooldown > 0.0 else 1.15
	elif _loco_move_ratio <= 0.02:
		target_spd = 0.0
	elif _loco_move_ratio <= 1.0:
		target_spd = lerpf(0.0, STROLL_SPEED, clampf(_loco_move_ratio / 0.85, 0.0, 1.08))
	elif _loco_move_ratio < 2.0:
		target_spd = lerpf(STROLL_SPEED, group_run_spd, _loco_move_ratio - 1.0)
	else:
		target_spd = lerpf(group_run_spd, SPRINT_SPEED * tap_spd_mult, _loco_sprint_blend)
	if _cough_slow_timer > 0.0:
		target_spd *= 0.44

	if _pivot_brake_timer > 0.0:
		_pivot_brake_timer = maxf(0.0, _pivot_brake_timer - delta)
	elif is_on_floor() and not is_drowning and _jump_stage == "" and cur_spd > 3.6 and has_move_input and not gun_aiming:
		if cur_horiz.normalized().dot(move_dir) < -0.48:
			_pivot_brake_timer = 0.24
			_loco_transient_clip = "turn_180"
			_loco_transient_dur = 0.34
			_loco_transient_timer = _loco_transient_dur

	# 三段式跳跃起跳蓄力与地面着地计时推进
	var launched_this_frame: bool = false
	if is_on_floor() and not is_drowning:
		if not GameState.is_ui_blocking_input() and can_jump_group and _jump_stage != "launch" and _jump_stage != "fall_collapse" and Input.is_action_just_pressed("jump_handbrake"):
			is_crouching = false
			_loco_transient_clip = ""
			_loco_transient_timer = 0.0
			_jump_stage = "launch"
			_jump_stage_dur = JUMP_LAUNCH_DURATION
			_jump_timer = JUMP_LAUNCH_DURATION
			_jump_had_move_input = has_move_input
			_jump_pre_ratio = maxf(_loco_move_ratio, 0.85 if strolling else (1.45 if has_move_input else 0.0))
			_jump_pre_sprint = _loco_sprint_blend
			if has_move_input and not gun_aiming:
				var j_yaw: float = atan2(-move_dir.x, -move_dir.z)
				visuals.rotation.y = j_yaw
				_jump_launch_dir = move_dir
			else:
				_jump_launch_dir = -Basis(Vector3.UP, visuals.rotation.y).z.normalized()

		if _jump_stage == "launch":
			_jump_timer -= delta
			if _jump_timer <= 0.0:
				launched_this_frame = true
				_jump_stage = "glide"
				_jump_air_elapsed = 0.0
				velocity.y = JUMP_VELOCITY
				var leap_dir: Vector3 = move_dir if (has_move_input and not gun_aiming) else _jump_launch_dir
				var leap_spd: float = 1.85
				if _jump_had_move_input or has_move_input:
					if strolling or _jump_pre_ratio <= 1.02:
						leap_spd = 4.55
					else:
						var base_leap: float = lerpf(4.55, minf(7.45, group_run_spd + 1.25), clampf(_jump_pre_ratio - 1.0, 0.0, 1.0))
						leap_spd = lerpf(base_leap, 9.55, _jump_pre_sprint)
				leap_spd = maxf(leap_spd, cur_spd)
				velocity.x = leap_dir.x * leap_spd
				velocity.z = leap_dir.z * leap_spd
		elif _jump_stage in ["land", "fall_land", "fall_collapse"]:
			_jump_timer -= delta
			if _jump_timer <= 0.0 or (_jump_stage == "land" and has_move_input and _jump_timer < _jump_stage_dur * 0.35):
				_jump_stage = ""
				_jump_timer = 0.0

	if is_drowning:
		velocity.x = move_toward(velocity.x, move_dir.x * target_spd, 8.5 * delta)
		velocity.z = move_toward(velocity.z, move_dir.z * target_spd, 8.5 * delta)
	elif launched_this_frame:
		pass
	elif not is_on_floor():
		# 空中保持真实抛物线惯性，仅允许极小幅度方向微调
		if has_move_input:
			var air_cap: float = maxf(cur_spd, target_spd)
			velocity.x = move_toward(velocity.x, move_dir.x * air_cap, 2.0 * delta)
			velocity.z = move_toward(velocity.z, move_dir.z * air_cap, 2.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 0.65 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 0.65 * delta)
	elif _jump_stage == "launch":
		var prep_spd: float = target_spd * 0.82 if has_move_input else 0.75
		velocity.x = move_toward(velocity.x, _jump_launch_dir.x * prep_spd, 16.0 * delta)
		velocity.z = move_toward(velocity.z, _jump_launch_dir.z * prep_spd, 16.0 * delta)
	elif _jump_stage == "fall_collapse":
		velocity.x = move_toward(velocity.x, 0.0, 14.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 14.0 * delta)
	elif _jump_stage == "fall_land":
		var fl_spd: float = target_spd * 0.35 if has_move_input else 0.0
		velocity.x = move_toward(velocity.x, move_dir.x * fl_spd, 18.0 * delta)
		velocity.z = move_toward(velocity.z, move_dir.z * fl_spd, 18.0 * delta)
	elif _jump_stage == "land":
		if has_move_input:
			velocity.x = move_toward(velocity.x, move_dir.x * target_spd, 18.0 * delta)
			velocity.z = move_toward(velocity.z, move_dir.z * target_spd, 18.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, 19.5 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 19.5 * delta)
	elif _pivot_brake_timer > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, 24.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 24.0 * delta)
	elif has_move_input:
		var accel_step: float = 14.5 if sprinting else 18.5
		velocity.x = move_toward(velocity.x, move_dir.x * target_spd, accel_step * delta)
		velocity.z = move_toward(velocity.z, move_dir.z * target_spd, accel_step * delta)
	elif _loco_transient_clip.begins_with("run_stop"):
		velocity.x = move_toward(velocity.x, 0.0, 13.5 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 13.5 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 18.5 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 18.5 * delta)

	if is_drowning:
		var target_drown_y: float = -1.16 + sin(Time.get_ticks_msec() * 0.0085) * 0.075
		velocity.y = (target_drown_y - global_position.y) * 9.0
		_swim_splash_timer -= delta
		if _swim_splash_timer <= 0.0:
			_swim_splash_timer = 0.16
			_spawn_swim_foam_drop()
		_drown_voice_cd -= delta
		if _drown_voice_cd <= 0.0:
			_drown_voice_cd = 0.72
			AudioManager.play_sfx_3d("water_splash", global_position, -6.5, randf_range(0.95, 1.12), 36.0)
			AudioManager.play_tommy_voice("pain", false, 0.88)
		if not is_wasted:
			hp = maxf(0.0, hp - 38.0 * delta)
			GameState.protagonist_profiles["tommy"]["hp"] = hp
			if hp <= 0.0:
				GameState.times_drowned += 1
				_trigger_wasted()
				return
	elif is_on_floor():
		if not launched_this_frame:
			velocity.y = -0.5
	else:
		_jump_air_elapsed += delta
		velocity.y -= GRAVITY * delta
		var drop_clearance: float = global_position.y - floor_y_below
		if _jump_stage == "" and (_jump_air_elapsed > 0.14 or velocity.y < -3.6):
			_jump_stage = "fall" if (velocity.y < -5.2 and drop_clearance > 2.4) else "glide"
		elif _jump_stage == "glide" and _jump_air_elapsed > 0.60 and velocity.y < -5.2 and drop_clearance > 2.4:
			_jump_stage = "fall"

	var pre_slide_vy: float = velocity.y
	if GameState.rail_shooter_active and GameState.rail_carrier_node != null and is_instance_valid(GameState.rail_carrier_node):
		collision_layer = 0
		velocity = Vector3.ZERO
		global_position = (GameState.rail_carrier_node as Node3D).global_transform * GameState.rail_carrier_offset
		if weapon_index > 0 and weapon_index < reserve_ammo.size():
			reserve_ammo[weapon_index] = maxi(reserve_ammo[weapon_index], 300)
	else:
		move_and_slide()
	if not GameState.rail_shooter_active and not is_drowning and not over_water_cell and global_position.y < -2.2:
		_recover_from_under_map()
	var on_floor_now: bool = true if GameState.rail_shooter_active else is_on_floor()
	if not _was_on_floor and on_floor_now and not is_drowning:
		var impact_v: float = maxf(absf(pre_slide_vy), absf(_prev_vert_vel))
		_jump_air_elapsed = 0.0
		if impact_v >= 15.2:
			_jump_stage = "fall_collapse"
			_jump_stage_dur = 1.15
			_jump_timer = _jump_stage_dur
			apply_damage(clampf((impact_v - 14.0) * 4.2, 8.0, 65.0), global_position, null, true)
		elif impact_v >= 9.6 or (_jump_stage == "fall" and impact_v >= 6.8):
			_jump_stage = "fall_land"
			_jump_stage_dur = 0.34
			_jump_timer = _jump_stage_dur
		elif _jump_stage in ["glide", "fall"] or impact_v >= 2.8:
			_jump_stage = "land"
			_jump_stage_dur = JUMP_LAND_DURATION
			_jump_timer = _jump_stage_dur
			visuals._loco_cycle_phase = 0.02
		else:
			_jump_stage = ""
			_jump_timer = 0.0
		if impact_v >= 2.4:
			visuals.trigger_landing(impact_v)
			AudioManager.play_sfx("body_land", -11.5 if impact_v <= 7.5 else -5.5, randf_range(0.95, 1.08))
			if impact_v > 7.5:
				add_camera_shake(clampf((impact_v - 7.0) * 0.025, 0.04, 0.22))
				AudioManager.play_tommy_voice("hit_ground", false, 0.75)
	elif on_floor_now and not is_drowning:
		var step_h_spd: float = Vector2(velocity.x, velocity.z).length()
		if step_h_spd > 1.25:
			var surf_kind: String = "sand" if (GameState.use_real_vc_world and global_position.x > 292.0 and global_position.z > 850.0) else "concrete"
			AudioManager.play_footstep(surf_kind, _loco_sprint_blend > 0.35 and step_h_spd > 6.5)
			if WorldFxDecalManager.is_pos_in_blood_pool(global_position):
				set_meta("bloody_steps", 10)
			var rem_bp: int = int(get_meta("bloody_steps", 0))
			if rem_bp > 0:
				var acc_bp: float = float(get_meta("bloody_dist", 0.0)) + step_h_spd * delta
				if acc_bp >= 0.68:
					acc_bp = fmod(acc_bp, 0.68)
					var is_l_fp: bool = not bool(get_meta("bloody_left", false))
					set_meta("bloody_left", is_l_fp)
					set_meta("bloody_steps", rem_bp - 1)
					WorldFxDecalManager.drop_bloody_footprint(self, global_position, visuals.rotation.y, is_l_fp, float(rem_bp) / 10.0)
				set_meta("bloody_dist", acc_bp)
	_was_on_floor = on_floor_now
	_prev_vert_vel = velocity.y
	visuals.set_airborne_state(not on_floor_now and not is_drowning, velocity.y)

	# 角色朝向与身体跑动倾侧 (Banking)
	var prev_vis_yaw: float = visuals.rotation.y
	var active_cat_m: String = String(WeaponSystem.WEAPONS[weapon_index]["category"])
	var melee_fighting: bool = (not GameState.is_ui_blocking_input() and active_cat_m == "melee" and Input.is_action_pressed("fire"))
	if gun_aiming or melee_fighting:
		visuals.rotation.y = lerp_angle(visuals.rotation.y, cam_yaw, clampf(delta * 20.0, 0.0, 1.0))
	elif on_floor_now and _jump_stage != "launch" and _jump_stage != "fall_collapse" and has_move_input:
		var move_yaw: float = atan2(-move_dir.x, -move_dir.z)
		var turn_spd: float = 11.5 if _loco_sprint_blend > 0.4 else 15.2
		visuals.rotation.y = lerp_angle(visuals.rotation.y, move_yaw, clampf(delta * turn_spd, 0.0, 1.0))

	visuals.set_cover_state("", 1.0)

	var yaw_delta: float = wrapf(visuals.rotation.y - prev_vis_yaw, -PI, PI) / maxf(delta, 0.001)
	var horiz_spd: float = Vector2(velocity.x, velocity.z).length()
	var wall_contact: bool = is_on_wall()
	var target_bank: float = 0.0 if (gun_aiming or wall_contact or not on_floor_now) else clampf(-yaw_delta * (horiz_spd / SPRINT_SPEED) * 0.032, -0.14, 0.14)
	_turn_bank = lerpf(_turn_bank, target_bank, clampf(delta * 9.0, 0.0, 1.0))
	var fwd_lean: float = -0.085 if (_loco_sprint_blend > 0.4 and horiz_spd > 6.5) else (-0.03 if horiz_spd > 2.0 and not gun_aiming else 0.0)
	if wall_contact:
		fwd_lean *= 0.25
	var r_time_max: float = maxf(0.05, float(WeaponSystem.WEAPONS[weapon_index]["reload_time"]))
	var r_prog: float = clampf(1.0 - reload_timer / r_time_max, 0.0, 1.0) if is_reloading else 0.0

	var vis_basis := Basis(Vector3.UP, visuals.rotation.y)
	var vis_fwd: Vector3 = -vis_basis.z
	var vis_right: Vector3 = vis_basis.x
	var strafe_vec: Vector3 = move_dir if has_move_input else (cur_horiz.normalized() if horiz_spd > 0.25 else Vector3.ZERO)
	var strafe_local := Vector2(strafe_vec.dot(vis_right), strafe_vec.dot(vis_fwd))
	var eff_vis_ratio: float = _loco_move_ratio
	if not has_move_input and on_floor_now and _jump_stage == "" and _loco_transient_clip == "" and horiz_spd > 0.25:
		eff_vis_ratio = maxf(eff_vis_ratio, clampf(horiz_spd / 2.8, 0.0, 2.0))

	var j_prog_vis: float = 0.0
	if _jump_stage == "launch":
		j_prog_vis = clampf(1.0 - (_jump_timer / maxf(0.01, JUMP_LAUNCH_DURATION)), 0.0, 1.0)
	elif _jump_stage == "glide":
		j_prog_vis = clampf(_jump_air_elapsed / 0.60, 0.0, 1.0)
	elif _jump_stage == "fall":
		j_prog_vis = fposmod(_jump_air_elapsed / 0.80, 1.0)
	elif _jump_stage in ["land", "fall_land", "fall_collapse"]:
		j_prog_vis = clampf(1.0 - (_jump_timer / maxf(0.01, _jump_stage_dur)), 0.0, 1.0)
	var trans_prog_vis: float = clampf(1.0 - (_loco_transient_timer / maxf(0.01, _loco_transient_dur)), 0.0, 1.0) if _loco_transient_clip != "" else 0.0
	var is_tired_now: bool = (_sprint_exhausted or stamina < 0.0) and horiz_spd < 0.35

	visuals.set_locomotion_state(
		eff_vis_ratio,
		_loco_sprint_blend,
		is_tired_now,
		strafe_local,
		w_group,
		_jump_stage,
		j_prog_vis,
		_loco_transient_clip,
		trans_prog_vis
	)

	# 近墙武器防穿墙检测：朝人物正前与持握侧做近距射线，贴近墙面或立柱时平滑触发贴身收拢
	var wall_obs: float = 0.0
	var active_wid_w: String = String(WeaponSystem.WEAPONS[weapon_index]["id"])
	if not is_drowning and active_wid_w not in ["fists", "brass_knuckle", ""]:
		var barrel_reach: float = 1.08
		if active_wid_w in ["pistol", "python", "smg", "tec9", "uzi", "ingram", "knife", "screwdriver", "hammer", "cleaver", "grenade", "molotov", "teargas"]:
			barrel_reach = 0.74
		elif active_wid_w in ["rpg", "minigun", "chainsaw", "baseball_bat", "golf_club", "katana", "machete"]:
			barrel_reach = 1.18
		var sh_origin: Vector3 = global_position + Vector3(0.0, 1.02 if is_crouching else 1.38, 0.0)
		var space_wobs: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
		for yaw_off: float in [0.0, -0.30]:
			var fwd_w: Vector3 = -Basis(Vector3.UP, visuals.rotation.y + yaw_off).z.normalized()
			var wq := PhysicsRayQueryParameters3D.create(sh_origin, sh_origin + fwd_w * barrel_reach, 1 | 4 | 16)
			wq.exclude = [get_rid()]
			wq.hit_from_inside = true
			wq.hit_back_faces = true
			var wh: Dictionary = space_wobs.intersect_ray(wq)
			if not wh.is_empty():
				var wd: float = sh_origin.distance_to(wh["position"])
				var obs_i: float = clampf((barrel_reach - wd) / maxf(0.40, barrel_reach - 0.36), 0.0, 1.0)
				if obs_i > wall_obs:
					wall_obs = obs_i
	if horiz_spd < 0.12 and not gun_aiming and not is_crouching and not is_reloading and not _throw_charging and not is_drowning and current_vehicle == null and not GameState.is_ui_blocking_input():
		_idle_playidle_timer += delta
	else:
		_idle_playidle_timer = 0.0
	var idle_g_mode: String = "bomber" if _bomber_anim_timer > 0.0 else ("playidle" if (_idle_playidle_timer >= 6.0 and String(WeaponSystem.WEAPONS[weapon_index]["id"]) in ["fists", "brass_knuckle"]) else "")
	visuals.set_wall_obstruct(wall_obs)
	visuals.set_throw_charging(_throw_charging, clampf(_throw_charge_time / 0.62, 0.0, 1.0))
	visuals.animate(delta, horiz_spd, gun_aiming, cam_pitch, _turn_bank, fwd_lean, is_drowning, idle_g_mode, is_crouching, false, is_reloading, r_prog)

	# 步行武器开火输入：
	# - 狙击镜、火箭筒、照相机必须先按住右键进入第一人称瞄具后才允许左键开火/快门
	# - 投掷武器支持按住左键蓄力、松开投出，无屏幕准星
	if not GameState.is_ui_blocking_input() and not is_drowning:
		var wcfg: Dictionary = WeaponSystem.WEAPONS[weapon_index]
		var wid_f: String = String(wcfg["id"])
		var aim_mode_f: String = String(wcfg.get("aim_mode", "none"))
		if wid_f in ["grenade", "molotov", "teargas", "remote_grenade"]:
			if Input.is_action_pressed("fire") and fire_cooldown <= 0.0 and not is_reloading and _weapon_index_has_usable_ammo(weapon_index):
				_throw_charging = true
				_throw_charge_time = minf(_throw_charge_time + delta, 0.70)
				visuals.rotation.y = lerp_angle(visuals.rotation.y, cam_yaw, clampf(delta * 18.0, 0.0, 1.0))
			elif _throw_charging and not Input.is_action_pressed("fire"):
				var pwr_t: float = lerpf(0.55, 1.30, clampf(_throw_charge_time / 0.62, 0.0, 1.0))
				_throw_charging = false
				_throw_charge_time = 0.0
				fire_active_weapon(false, pwr_t)
		elif aim_mode_f in ["first_person_sniper", "first_person_rocket", "first_person_camera"]:
			if _is_aim_held():
				var want_scoped_fire: bool = Input.is_action_pressed("fire") if bool(wcfg["auto"]) else Input.is_action_just_pressed("fire")
				if want_scoped_fire:
					fire_active_weapon(false)
		else:
			var want_fire: bool = Input.is_action_pressed("fire") if bool(wcfg["auto"]) else Input.is_action_just_pressed("fire")
			if want_fire:
				fire_active_weapon(false)
	else:
		_throw_charging = false
		_throw_charge_time = 0.0
	_check_interior_robbery_aim()


func _process_driving_state(delta: float) -> void:
	is_drowning = false
	is_swimming = false
	_throw_charging = false
	_throw_charge_time = 0.0
	collision_layer = 0
	velocity = Vector3.ZERO
	global_position = current_vehicle.global_position + Vector3(0.0, 0.5, 0.0)

	var look_l: bool = not GameState.is_ui_blocking_input() and not GameState.pay_n_spray_busy and Input.is_action_pressed("vehicle_look_left")
	var look_r: bool = not GameState.is_ui_blocking_input() and not GameState.pay_n_spray_busy and Input.is_action_pressed("vehicle_look_right")
	if look_l and look_r:
		_vehicle_look_side = 2
	elif look_l:
		_vehicle_look_side = -1
	elif look_r:
		_vehicle_look_side = 1
	else:
		_vehicle_look_side = 0

	var is_bike_now: bool = current_vehicle.has_method("is_motorcycle") and bool(current_vehicle.call("is_motorcycle"))
	var has_driveby_gun: bool = bool(WeaponSystem.WEAPONS[weapon_index].get("drive_by", false)) and _weapon_index_has_usable_ammo(weapon_index)
	var can_side_fire: bool = (_vehicle_look_side == -1 or _vehicle_look_side == 1 or (_vehicle_look_side == 0 and is_bike_now))
	var firing_driveby_now: bool = (
		not GameState.is_ui_blocking_input()
		and not GameState.pay_n_spray_busy
		and not GameState.rc_remote_active
		and current_vehicle.domain != "air"
		and not current_vehicle.is_tank()
		and has_driveby_gun
		and can_side_fire
		and Input.is_action_pressed("fire")
	)

	var open_cockpit: bool = current_vehicle.has_method("has_open_cockpit") and bool(current_vehicle.call("has_open_cockpit"))
	var show_driver: bool = open_cockpit and not GameState.rc_remote_active
	visuals.visible = show_driver
	if show_driver:
		var seat_info: Dictionary = current_vehicle.call("get_seat_local_pose", false) if current_vehicle.has_method("get_seat_local_pose") else {"pos": Vector3(-0.42, 0.56, 0.25), "scale": 0.80}
		var seat_local: Vector3 = seat_info["pos"]
		var seat_scale: float = float(seat_info["scale"])
		var ref_xf: Transform3D = current_vehicle.visual_root.global_transform if (current_vehicle.visual_root != null and is_instance_valid(current_vehicle.visual_root)) else current_vehicle.global_transform
		var seat_world: Vector3 = ref_xf * seat_local
		visuals.global_transform = Transform3D(ref_xf.basis.orthonormalized(), seat_world)
		visuals.set_seated_scale(seat_scale)
		var drive_gesture: String = "riding_bike" if is_bike_now else "sitting_driver"
		var veh_spd_norm: float = clampf(absf(current_vehicle.current_speed) / maxf(12.0, current_vehicle.max_speed), 0.0, 1.0)
		var is_rev: bool = current_vehicle.current_speed < -0.65
		var rel_db_yaw: float = float(_vehicle_look_side) * (-PI * 0.5) if (_vehicle_look_side == -1 or _vehicle_look_side == 1) else 0.0
		var is_boat_now: bool = (current_vehicle.domain == "water" and not current_vehicle.is_sit_in_boat())
		var is_low_now: bool = current_vehicle.is_low_chassis() if current_vehicle.has_method("is_low_chassis") else false
		var is_conv_now: bool = current_vehicle.is_convertible_open_top() if current_vehicle.has_method("is_convertible_open_top") else false
		var anim_cls_now: String = current_vehicle.get_anim_vehicle_class() if current_vehicle.has_method("get_anim_vehicle_class") else ("biked" if is_bike_now else ("boat" if is_boat_now else ("low" if is_low_now else "car")))
		var bike_fallen_now: bool = current_vehicle.is_bike_fallen() if current_vehicle.has_method("is_bike_fallen") else false
		visuals.set_vehicle_drive_state(veh_spd_norm, current_vehicle.steer_input, is_rev, rel_db_yaw, firing_driveby_now, is_low_now, is_boat_now, is_conv_now, anim_cls_now, false, bike_fallen_now)
		visuals.animate(delta, 0.0, firing_driveby_now, 0.0, current_vehicle.steer_input, 0.0, false, drive_gesture)
	else:
		visuals.position = Vector3.ZERO
		visuals.set_seated_scale(1.0)

	var spd_ratio: float = absf(current_vehicle.current_speed) / maxf(1.0, current_vehicle.max_speed)
	var throttle_load: float = Input.get_action_strength("move_forward") if (not GameState.is_ui_blocking_input() and not GameState.pay_n_spray_busy) else 0.0
	AudioManager.update_vehicle_engine(true, current_vehicle.engine_rpm, throttle_load, spd_ratio, current_vehicle.domain, current_vehicle.vehicle_type)
	AudioManager.update_radio_playback(true, String(GameState.get_current_radio()["id"]), current_vehicle.vehicle_type)

	if not GameState.is_ui_blocking_input() and not GameState.pay_n_spray_busy:
		if GameState.drunk_sway_intensity > 0.001 and current_vehicle.domain == "land":
			var dt_sway: float = float(Time.get_ticks_msec()) * 0.001
			current_vehicle.steer_input = clampf(current_vehicle.steer_input + sin(dt_sway * 2.35) * 0.34 * GameState.drunk_sway_intensity, -1.0, 1.0)
		if current_vehicle.is_tank():
			if _vehicle_look_side == 0 and Input.is_action_just_pressed("fire"):
				current_vehicle.call("fire_tank_cannon", get_parent())
		elif firing_driveby_now:
			_fire_vehicle_driveby(_vehicle_look_side)
		elif is_bike_now and not has_driveby_gun and Input.is_action_just_pressed("fire"):
			var elbow_s: float = float(_vehicle_look_side) if _vehicle_look_side != 0 else (-1.0 if Input.is_action_pressed("move_left") else 1.0)
			var use_elbow_now: bool = (absf(current_vehicle.current_speed) < 5.5) or (_vehicle_look_side != 0)
			if visuals != null and is_instance_valid(visuals):
				visuals.trigger_bike_elbow(elbow_s, use_elbow_now)
			AudioManager.play_sfx("melee", -5.5, 1.08)
			_apply_bike_melee_hit(elbow_s, use_elbow_now)


func start_boarding_vehicle(veh: VehicleActor) -> void:
	if veh == null or not is_instance_valid(veh) or not veh.can_be_hijacked():
		return
	if veh.doors_locked and not veh.is_destroyed and not veh.has_ai_driver and veh.domain == "land" and not veh.is_motorcycle():
		AudioManager.play_sfx("reload", -5.0, 1.38)
		var lock_side_dot: float = (global_position - veh.global_position).dot(veh.global_transform.basis.x)
		var lock_side: float = 1.0 if lock_side_dot > 0.25 else -1.0
		if visuals != null and is_instance_valid(visuals):
			visuals.set_vehicle_transition("locked_door", 0.35, lock_side, false)
		GameState.show_help_message("车门已上锁！", 1.8)
		return
	is_crouching = false
	_reset_locomotion_state()
	# Boats and helicopters board immediately; land vehicles play the door/mount transition.
	if veh.domain != "land" or is_drowning:
		enter_vehicle(veh)
		return
	_boarding_vehicle = veh
	_boarding_is_bike = veh.has_method("is_motorcycle") and bool(veh.call("is_motorcycle"))
	var occupied_car: bool = (not _boarding_is_bike and veh.has_ai_driver)
	_boarding_duration = 0.48 if _boarding_is_bike else (0.84 if occupied_car else 0.62)
	_boarding_timer = _boarding_duration
	_boarding_pullout_pending = occupied_car
	_boarding_quick_jack = occupied_car and Input.is_action_pressed("sprint")
	var fwd_dot: float = absf((global_position - veh.global_position).dot(veh.global_transform.basis.z))
	var b_low_start: bool = veh.is_low_chassis() if veh.has_method("is_low_chassis") else false
	_boarding_align_mode = ("align_low" if b_low_start else "align_high") if (not _boarding_is_bike and fwd_dot > 0.95) else ""
	# 上车过渡期间立即关闭玩家碰撞层，避免胶囊体顶推车身导致“一上车就横向漂移”
	collision_layer = 0
	velocity = Vector3.ZERO
	var side_dot: float = (global_position - veh.global_position).dot(veh.global_transform.basis.x)
	_boarding_side = 1.0 if side_dot > 0.25 else -1.0
	if not _boarding_is_bike and not occupied_car and veh.has_method("pulse_door_open"):
		veh.call("pulse_door_open", 1 if _boarding_side > 0.0 else 0)
	if _boarding_is_bike and veh.has_ai_driver and veh.has_method("eject_driver_for_carjack"):
		veh.call("eject_driver_for_carjack", 1 if _boarding_side > 0.0 else 0, _boarding_quick_jack)
		AudioManager.play_tommy_voice("jacking", false, 0.88)
	if not _boarding_is_bike and not occupied_car:
		AudioManager.play_vehicle_door(veh.vehicle_type, true)


func cancel_boarding_vehicle() -> void:
	if _boarding_vehicle == null:
		return
	_boarding_vehicle = null
	_boarding_timer = 0.0
	_boarding_pullout_pending = false
	collision_layer = 2
	if visuals != null and is_instance_valid(visuals):
		visuals.set_vehicle_transition("", 0.0, -1.0)


func _process_boarding_vehicle(delta: float) -> void:
	if _boarding_vehicle == null or not is_instance_valid(_boarding_vehicle) or not _boarding_vehicle.can_be_hijacked():
		cancel_boarding_vehicle()
		return
	collision_layer = 0
	var prog_before: float = clampf(1.0 - (_boarding_timer / maxf(0.12, _boarding_duration)), 0.0, 1.0)
	# 上车前半段按 WASD 可立刻中途取消上车转身走开，不强行锁死动作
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
	if _boarding_pullout_pending and prog >= 0.26:
		_boarding_pullout_pending = false
		var door_idx_p: int = 1 if _boarding_side > 0.0 else 0
		if _boarding_vehicle.has_method("pulse_door_open"):
			_boarding_vehicle.call("pulse_door_open", door_idx_p, 0.92)
		AudioManager.play_vehicle_door(_boarding_vehicle.vehicle_type, true)
		if _boarding_vehicle.has_ai_driver and _boarding_vehicle.has_method("eject_driver_for_carjack"):
			_boarding_vehicle.call("eject_driver_for_carjack", door_idx_p, _boarding_quick_jack)
			AudioManager.play_tommy_voice("jacking", false, 0.88)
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
	var b_anim_cls: String = _boarding_vehicle.get_anim_vehicle_class() if _boarding_vehicle.has_method("get_anim_vehicle_class") else ("biked" if _boarding_is_bike else "car")
	var b_is_low: bool = _boarding_vehicle.is_low_chassis() if _boarding_vehicle.has_method("is_low_chassis") else false
	var b_is_conv: bool = _boarding_vehicle.is_convertible_open_top() if _boarding_vehicle.has_method("is_convertible_open_top") else false
	var b_bike_fallen: bool = _boarding_vehicle.is_bike_fallen() if _boarding_vehicle.has_method("is_bike_fallen") else false
	var trans_mode: String = mode_str
	var is_jack_now: bool = _boarding_duration > 0.72
	if not _boarding_is_bike:
		if _boarding_align_mode != "" and prog < 0.24:
			trans_mode = _boarding_align_mode
		elif _boarding_quick_jack and prog >= 0.20:
			trans_mode = "qjack"
		elif is_jack_now and absf(_boarding_vehicle.current_speed) > 2.2 and prog >= 0.24:
			trans_mode = "rolldoor"
		elif not is_jack_now and _boarding_side > 0.0 and b_anim_cls in ["car", "low"] and prog >= 0.62:
			trans_mode = "shuffle_alt" if (b_is_low and (absi(_boarding_vehicle.get_instance_id()) % 2 == 1)) else "shuffle"
	visuals.set_vehicle_drive_state(0.0, 0.0, false, 0.0, false, b_is_low, b_anim_cls == "boat" and not _boarding_vehicle.is_sit_in_boat(), b_is_conv, b_anim_cls, velocity.length() > 3.2, b_bike_fallen)
	visuals.set_vehicle_transition(trans_mode, prog, _boarding_side, is_jack_now)
	visuals.animate(delta, 0.0, false, 0.0, 0.0, 0.0, false, mode_str)
	if _boarding_timer <= 0.0:
		var target_v: VehicleActor = _boarding_vehicle
		_boarding_vehicle = null
		visuals.set_vehicle_transition("", 0.0, -1.0)
		enter_vehicle(target_v)


func _find_first_owned_driveby_weapon() -> int:
	if weapon_index > 0 and weapon_index < owned_weapons.size() and owned_weapons[weapon_index]:
		if bool(WeaponSystem.WEAPONS[weapon_index].get("drive_by", false)) and _weapon_index_has_usable_ammo(weapon_index):
			return weapon_index
	for idx: int in WeaponCatalog.get_slot_weapons(5):
		if idx > 0 and idx < owned_weapons.size() and owned_weapons[idx] and _weapon_index_has_usable_ammo(idx):
			return idx
	return 0


func enter_vehicle(veh: VehicleActor) -> void:
	if veh == null or not is_instance_valid(veh) or not veh.can_be_hijacked():
		collision_layer = 2
		return
	_boarding_vehicle = null
	is_crouching = false
	_fp_aim_elapsed = 0.0
	_aim_hold_timer = 0.0
	_throw_charging = false
	_throw_charge_time = 0.0
	_vehicle_look_side = 0
	_was_vehicle_side_looking = false
	_pre_vehicle_weapon_index = weapon_index
	_vehicle_weapon_manual_changed = false
	collision_layer = 0
	velocity = Vector3.ZERO
	current_vehicle = veh
	is_drowning = false
	is_swimming = false
	if not bool(WeaponSystem.WEAPONS[weapon_index].get("drive_by", false)) or not _weapon_index_has_usable_ammo(weapon_index):
		_equip_weapon(_find_first_owned_driveby_weapon())
	var was_stationary_parked: bool = (veh.domain == "land" and absf(veh.current_speed) < 0.8 and not veh.has_ai_driver)
	veh.hijack_by_player(self)
	if was_stationary_parked:
		AudioManager.play_sfx("car_starter", -7.5, randf_range(0.97, 1.04))
	if veh.domain == "land" and not (veh.has_method("is_motorcycle") and bool(veh.call("is_motorcycle"))):
		AudioManager.play_vehicle_door(veh.vehicle_type, false)
	cam_yaw = veh.rotation.y
	if cam_mode == 1:
		cam_pitch = -0.055
	if veh.has_no_music_radio():
		veh.radio_station_idx = 10
		GameState.set_radio_station(10, false, true)
	else:
		GameState.set_radio_station(veh.radio_station_idx, true, true)
	AudioManager.update_radio_playback(true, String(GameState.get_current_radio()["id"]), veh.vehicle_type)
	_apply_vehicle_entry_bonus(veh)
	GameState.show_vehicle_title(veh.display_name)
	if GameState.active_mission_id == "":
		if veh.is_taxi_vehicle():
			GameState.show_help_message("按 [color=#dbffdb][CapsLock][/color] 或 [color=#dbffdb][Num+][/color] 开启或关闭出租车任务。", 5.5)
		elif (veh.domain == "land" and (veh.is_police or veh.is_tank())) or veh.vehicle_type == "hunter":
			GameState.show_help_message("按 [color=#dbffdb][CapsLock][/color] 或 [color=#dbffdb][Num+][/color] 开启或关闭义警任务。", 5.5)
		elif veh.is_ambulance():
			GameState.show_help_message("按 [color=#dbffdb][CapsLock][/color] 或 [color=#dbffdb][Num+][/color] 开启或关闭医护任务。", 5.5)
		elif veh.is_firetruck():
			GameState.show_help_message("按 [color=#dbffdb][CapsLock][/color] 或 [color=#dbffdb][Num+][/color] 开启或关闭消防车任务。", 5.5)
		elif veh.is_pizza_scooter():
			GameState.show_help_message("按 [color=#dbffdb][CapsLock][/color] 或 [color=#dbffdb][Num+][/color] 开启或关闭披萨派送任务。", 5.5)


func _apply_vehicle_entry_bonus(veh: VehicleActor) -> void:
	if veh == null or not is_instance_valid(veh) or veh.entry_bonus_claimed:
		return
	veh.entry_bonus_claimed = true
	if veh.vehicle_type in ["police", "vcpd_cruiser"]:
		var sg_idx: int = get_slot_owned_weapon_index(4)
		if sg_idx <= 0:
			sg_idx = WeaponSystem.find_index("chromegun")
			if sg_idx > 0:
				owned_weapons[sg_idx] = true
				clip_ammo[sg_idx] = 1
				reserve_ammo[sg_idx] = 4
		else:
			var rmax_sg: int = int(WeaponSystem.WEAPONS[sg_idx].get("reserve_max", 9999))
			reserve_ammo[sg_idx] = mini(rmax_sg, reserve_ammo[sg_idx] + 5)
	elif veh.vehicle_type in ["enforcer", "swat_van"]:
		armor = maxf(armor, max_armor)
	elif veh.is_ambulance() or veh.vehicle_type == "ambulance":
		hp = minf(max_hp, hp + 20.0)
	elif veh.is_taxi_vehicle():
		GameState.add_cash(12)
	elif veh.vehicle_type == "caddy":
		var gc_idx: int = WeaponSystem.find_index("golf_club")
		if gc_idx > 0 and not owned_weapons[gc_idx]:
			owned_weapons[gc_idx] = true


func enter_rc_remote_vehicle(rc_veh: VehicleActor, return_pos: Vector3, return_yaw: float = 0.0) -> void:
	if rc_veh == null or not is_instance_valid(rc_veh):
		return
	if current_vehicle != null and is_instance_valid(current_vehicle):
		current_vehicle.release_player(false)
		current_vehicle = null
	_rc_return_pos = return_pos
	_rc_return_yaw = return_yaw
	GameState.rc_remote_active = true
	collision_layer = 0
	velocity = Vector3.ZERO
	current_vehicle = rc_veh
	rc_veh.hijack_by_player(self)
	rc_veh.radio_station_idx = 10
	visuals.visible = false
	cam_yaw = rc_veh.rotation.y
	AudioManager.update_radio_playback(false, "")


func end_rc_remote_session() -> void:
	if current_vehicle != null and is_instance_valid(current_vehicle):
		current_vehicle.driver_player = null
		current_vehicle = null
	GameState.rc_remote_active = false
	collision_layer = 2
	if visuals != null and is_instance_valid(visuals):
		visuals.visible = true
		visuals.position = Vector3.ZERO
		visuals.set_seated_scale(1.0)
	AudioManager.update_vehicle_engine(false, 0.0, 0.0)
	AudioManager.update_radio_playback(false, "")
	if _rc_return_pos != Vector3.ZERO:
		teleport_to_world_pos(_rc_return_pos, _rc_return_yaw)


func _apply_bike_melee_hit(side: float, is_elbow: bool) -> void:
	if current_vehicle == null or not is_instance_valid(current_vehicle):
		return
	var right_dir: Vector3 = current_vehicle.global_transform.basis.x * (1.0 if side >= 0.0 else -1.0)
	var hit_origin: Vector3 = current_vehicle.global_position + right_dir * 0.72 + Vector3(0.0, 0.9, 0.0)
	var reach: float = 2.05 if is_elbow else 2.35
	var dmg: float = 14.0 if is_elbow else 18.0
	var tree_bm: SceneTree = get_tree()
	if tree_bm == null:
		return
	for n_bm: Node in tree_bm.get_nodes_in_group("npcs"):
		if not (n_bm is NpcActor):
			continue
		var npc_bm := n_bm as NpcActor
		if not is_instance_valid(npc_bm) or npc_bm.is_dead or npc_bm.in_vehicle:
			continue
		var delta_bm: Vector3 = (npc_bm.global_position + Vector3(0.0, 0.9, 0.0)) - hit_origin
		var flat_d: float = Vector2(delta_bm.x, delta_bm.z).length()
		if flat_d > reach or absf(delta_bm.y) > 1.8:
			continue
		if flat_d > 0.08 and (delta_bm / maxf(0.08, delta_bm.length())).dot(right_dir) < -0.20:
			continue
		npc_bm.apply_melee_damage(dmg, hit_origin, self, not is_elbow)
		AudioManager.play_sfx("fist_hit", -3.0, randf_range(0.92, 1.08))
		GameState.evaluate_crime("assault", npc_bm.global_position)
		break


func trigger_bomber_gesture(dur: float = 0.60) -> void:
	_bomber_anim_timer = maxf(_bomber_anim_timer, dur)


func apply_teargas_cough(gas_center: Vector3) -> void:
	if is_wasted or current_vehicle != null:
		return
	_cough_slow_timer = maxf(_cough_slow_timer, 0.95)
	if _cough_sfx_cd <= 0.0:
		_cough_sfx_cd = 1.45
		AudioManager.play_tommy_voice("pain", false, 0.65)
	apply_damage(3.2, gas_center, null, true)


func exit_current_vehicle() -> void:
	GameState.set_stunt_slowmo(false)
	if current_vehicle == null or not is_instance_valid(current_vehicle):
		current_vehicle = null
		return
	var car_vel: Vector3 = current_vehicle.velocity
	var car_spd: float = car_vel.length()
	var high_speed_bailout: bool = (car_spd > 10.5 and current_vehicle.domain == "land")
	var was_bike: bool = current_vehicle.has_method("is_motorcycle") and bool(current_vehicle.call("is_motorcycle"))
	var was_low_car: bool = current_vehicle.is_low_chassis() if current_vehicle.has_method("is_low_chassis") else false
	var was_anim_cls: String = current_vehicle.get_anim_vehicle_class() if current_vehicle.has_method("get_anim_vehicle_class") else ("biked" if was_bike else ("low" if was_low_car else "car"))
	var veh_origin_ex: Vector3 = current_vehicle.global_position
	var veh_right_ex: Vector3 = current_vehicle.global_transform.basis.x
	var was_rolled: bool = (not was_bike and current_vehicle.has_method("get_rollover_abs_angle") and float(current_vehicle.call("get_rollover_abs_angle")) > 1.05)
	if not was_bike and current_vehicle.has_method("pulse_door_open"):
		current_vehicle.call("pulse_door_open", 0, 1.45 if high_speed_bailout else 0.76)
	var exit_pos: Vector3 = current_vehicle.release_player(high_speed_bailout)
	var exit_side_s: float = -1.0 if was_anim_cls == "coach" else (1.0 if (exit_pos - veh_origin_ex).dot(veh_right_ex) > 0.15 else -1.0)
	current_vehicle = null
	_vehicle_look_side = 0
	_was_vehicle_side_looking = false
	_exit_vehicle_grace = 0.9
	global_position = exit_pos
	collision_layer = 2
	visuals.visible = true
	visuals.position = Vector3.ZERO
	visuals.rotation = Vector3(0.0, cam_yaw, 0.0)
	visuals.set_seated_scale(1.0)
	if not _vehicle_weapon_manual_changed and _pre_vehicle_weapon_index >= 0 and _pre_vehicle_weapon_index < owned_weapons.size() and owned_weapons[_pre_vehicle_weapon_index]:
		_equip_weapon(_pre_vehicle_weapon_index)
	else:
		_refresh_carried_visuals()
	_pre_vehicle_weapon_index = -1
	if high_speed_bailout:
		# 高速跳车团身肩滚翻 (车辆无人滑行冲出，角色带侧向惯性翻滚扣血)
		velocity = Vector3(car_vel.x * 0.65, 3.2, car_vel.z * 0.65)
		if Vector2(car_vel.x, car_vel.z).length() > 0.5:
			visuals.rotation.y = atan2(-car_vel.x, -car_vel.z)
		if was_bike:
			visuals.trigger_vehicle_exit(true, exit_side_s, false, was_anim_cls, true)
		_player_knockdown_timer = 1.28
		visuals.start_knockdown(velocity, 1.28, randi(), true, was_bike)
		apply_damage(clampf((car_spd - 9.0) * 0.85, 6.0, 22.0), global_position, null, true)
		AudioManager.play_sfx("melee", -6.0, 0.82)
	else:
		velocity = car_vel * 0.35
		if was_rolled:
			visuals.set_vehicle_transition("crawlout", 0.35, 1.0, false)
			visuals.trigger_vehicle_exit(false, 1.0, was_low_car, was_anim_cls, false)
		else:
			visuals.trigger_vehicle_exit(was_bike, exit_side_s, was_low_car, was_anim_cls, false)
	AudioManager.update_vehicle_engine(false, 0.0, 0.0)
	AudioManager.update_radio_playback(false, "")


func knock_off_motorcycle(throw_vel: Vector3, scrape_dmg: float) -> void:
	if current_vehicle == null:
		return
	var bike_pos: Vector3 = current_vehicle.global_position
	current_vehicle.release_player()
	current_vehicle = null
	_vehicle_look_side = 0
	_was_vehicle_side_looking = false
	_exit_vehicle_grace = 1.15
	rotation = Vector3.ZERO
	var flat_throw := Vector3(throw_vel.x, 0.0, throw_vel.z)
	var offset_dir: Vector3 = flat_throw.normalized() if flat_throw.length_squared() > 0.04 else -Basis(Vector3.UP, cam_yaw).z
	global_position = bike_pos + Vector3(0.0, 0.95, 0.0) + offset_dir * 0.55
	collision_layer = 2
	visuals.visible = true
	visuals.position = Vector3.ZERO
	var fall_yaw: float = atan2(-flat_throw.x, -flat_throw.z) if flat_throw.length_squared() > 0.04 else cam_yaw
	visuals.rotation = Vector3(0.0, fall_yaw, 0.0)
	visuals.set_seated_scale(1.0)
	if not _vehicle_weapon_manual_changed and _pre_vehicle_weapon_index >= 0 and _pre_vehicle_weapon_index < owned_weapons.size() and owned_weapons[_pre_vehicle_weapon_index]:
		_equip_weapon(_pre_vehicle_weapon_index)
	else:
		_refresh_carried_visuals()
	_pre_vehicle_weapon_index = -1
	velocity = throw_vel
	_player_knockdown_timer = 1.32
	visuals.start_knockdown(velocity, 1.32, randi(), true, true)
	AudioManager.update_vehicle_engine(false, 0.0, 0.0)
	AudioManager.update_radio_playback(false, "")
	AudioManager.play_sfx("melee", -5.5, 0.84)
	if scrape_dmg > 0.5:
		apply_damage(scrape_dmg, global_position, null, true)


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
	if not GameState.fireproof_player:
		apply_damage(55.0, global_position, null)


func force_eject_into_water(surface_pos: Vector3) -> void:
	current_vehicle = null
	_exit_vehicle_grace = 1.0
	global_position = Vector3(surface_pos.x, -1.12, surface_pos.z)
	velocity = Vector3(0.0, 0.1, 0.0)
	collision_layer = 2
	visuals.visible = true
	visuals.position = Vector3.ZERO
	visuals.rotation = Vector3(0.0, cam_yaw, 0.0)
	visuals.set_seated_scale(1.0)
	is_drowning = true
	is_swimming = true
	_drown_voice_cd = 0.08
	weapon_index = 0
	visuals.set_visible_weapon("fists")
	AudioManager.play_sfx_3d("water_splash", global_position, -2.0, 0.96, 45.0)
	AudioManager.update_vehicle_engine(false, 0.0, 0.0, 0.0)
	AudioManager.update_radio_playback(false, "")


func _cycle_carried_weapon(step: int) -> void:
	if get_active_sight_mode() in ["sniper", "laserscope", "camera"]:
		var prev_zfov: float = sniper_zoom_fov
		sniper_zoom_fov = clampf(sniper_zoom_fov - float(step) * 4.5, 11.0, 52.0)
		if not is_equal_approx(prev_zfov, sniper_zoom_fov):
			AudioManager.play_sfx("sniper_zoom", -7.5, 1.04 if step > 0 else 0.94)
		return
	if GameState.mission_manager != null and is_instance_valid(GameState.mission_manager) and GameState.mission_manager.has_method("is_rampage_weapon_locked"):
		if bool(GameState.mission_manager.call("is_rampage_weapon_locked")):
			return
	var slots: Array[int] = []
	for i: int in range(WeaponSystem.WEAPONS.size()):
		if i < owned_weapons.size() and owned_weapons[i]:
			if current_vehicle != null and i > 0 and (not bool(WeaponSystem.WEAPONS[i]["drive_by"]) or not _weapon_index_has_usable_ammo(i)):
				continue
			if is_drowning and i > 0:
				continue
			slots.append(i)
	if slots.is_empty():
		slots = [0]
	var cur_pos: int = slots.find(weapon_index)
	if cur_pos < 0:
		cur_pos = 0
	var next_pos: int = ((cur_pos + step) % slots.size() + slots.size()) % slots.size()
	if current_vehicle != null:
		_vehicle_weapon_manual_changed = true
	_equip_weapon(slots[next_pos])


func refill_all_ammo() -> void:
	for i: int in range(1, WeaponSystem.WEAPONS.size()):
		var w: Dictionary = WeaponSystem.WEAPONS[i]
		var cmax_r: int = int(w["clip_size"])
		var rmax_r: int = int(w["reserve_max"])
		clip_ammo[i] = cmax_r
		var base_r: int = int(PickupCatalog.STREET_DEFAULT_AMMO.get(String(w["id"]), maxi(cmax_r * 4, 24))) * 4
		reserve_ammo[i] = mini(rmax_r, maxi(reserve_ammo[i], base_r))


func _refresh_carried_visuals() -> void:
	if visuals == null:
		return
	var active_wid: String = String(WeaponSystem.WEAPONS[weapon_index]["id"])
	if is_drowning:
		active_wid = "fists"
	visuals.set_loadout_visuals(active_wid, "", "")


func refresh_protagonist_appearance() -> void:
	if visuals == null:
		return
	var prev_yaw: float = visuals.rotation.y
	var prof: Dictionary = GameState.get_active_profile()
	if GameState.player_skin_override_preset != "":
		visuals.setup_style(GameState.player_skin_override_preset, GameState.player_skin_override_seed, int(prof["outfit_idx"]))
	else:
		visuals.setup_style(GameState.active_protagonist, 2026, int(prof["outfit_idx"]))
	visuals.rotation = Vector3(0.0, prev_yaw, 0.0)
	_refresh_carried_visuals()


func set_outfit_by_index(idx: int) -> void:
	var prof: Dictionary = GameState.get_active_profile()
	GameState.player_skin_override_id = ""
	GameState.player_skin_override_preset = ""
	prof["outfit_idx"] = posmod(idx, CharacterVisuals.TOMMY_OUTFITS.size())
	refresh_protagonist_appearance()


func _equip_weapon(idx: int) -> void:
	weapon_index = clampi(idx, 0, WeaponSystem.WEAPONS.size() - 1)
	is_reloading = false
	reload_timer = 0.0
	_aim_hold_timer = 0.0
	_throw_charging = false
	_throw_charge_time = 0.0
	var wid_eq: String = String(WeaponSystem.WEAPONS[weapon_index]["id"])
	if wid_eq == "camera":
		sniper_zoom_fov = 34.0
	elif wid_eq in ["sniper", "laserscope"]:
		sniper_zoom_fov = 24.0
	_refresh_carried_visuals()


func _start_reload() -> void:
	if is_reloading or String(WeaponSystem.WEAPONS[weapon_index]["category"]) == "melee":
		return
	var wcfg: Dictionary = WeaponSystem.WEAPONS[weapon_index]
	var max_clip: int = int(wcfg["clip_size"])
	if clip_ammo[weapon_index] >= max_clip or reserve_ammo[weapon_index] <= 0:
		return
	if GameState.fast_reload_unlocked:
		is_reloading = false
		reload_timer = 0.0
		var needed_fast: int = max_clip - clip_ammo[weapon_index]
		var take_fast: int = needed_fast if GameState.hundred_percent_unlocked else mini(needed_fast, reserve_ammo[weapon_index])
		clip_ammo[weapon_index] += take_fast
		if not GameState.hundred_percent_unlocked:
			reserve_ammo[weapon_index] -= take_fast
		AudioManager.play_sfx("reload", -7.5, 1.24)
		return
	is_reloading = true
	reload_timer = float(wcfg["reload_time"])
	var r_cat: String = String(wcfg["category"])
	var r_sfx: String = "reload_rocket" if String(wcfg["id"]) == "rpg" else ("reload_rifle" if r_cat in ["long_gun", "heavy", "sniper"] else "reload_pistol")
	AudioManager.play_sfx(r_sfx, -5.5, randf_range(0.97, 1.04))


func _update_timers(delta: float) -> void:
	if fire_cooldown > 0.0:
		fire_cooldown -= delta
	_cam_recoil_pitch = move_toward(_cam_recoil_pitch, 0.0, delta * 0.24)
	_cam_recoil_yaw = move_toward(_cam_recoil_yaw, 0.0, delta * 0.16)
	_crosshair_bloom = move_toward(_crosshair_bloom, 0.0, delta * 18.0)
	if _camera_shutter_flash > 0.0:
		_camera_shutter_flash = maxf(0.0, _camera_shutter_flash - delta * 3.8)
	if _aim_hold_timer > 0.0:
		_aim_hold_timer = maxf(0.0, _aim_hold_timer - delta)
	if _melee_combo_reset > 0.0:
		_melee_combo_reset = maxf(0.0, _melee_combo_reset - delta)
		if _melee_combo_reset <= 0.0:
			_melee_combo = 0
	if is_first_person_aiming():
		_fp_aim_elapsed += delta
	else:
		_fp_aim_elapsed = 0.0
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
			var take: int = needed if GameState.hundred_percent_unlocked else mini(needed, reserve_ammo[weapon_index])
			clip_ammo[weapon_index] += take
			if not GameState.hundred_percent_unlocked:
				reserve_ammo[weapon_index] -= take
			AudioManager.play_sfx("reload", -7.5, 1.18)


func fire_active_weapon(from_vehicle: bool, throw_power_scale: float = 1.0) -> bool:
	if fire_cooldown > 0.0 or is_reloading:
		return false
	var wcfg: Dictionary = WeaponSystem.WEAPONS[weapon_index]
	if is_crouching and not from_vehicle and not bool(wcfg.get("crouch_fire", false)):
		is_crouching = false
	var wid: String = String(wcfg["id"])

	var fire_type: String = String(wcfg.get("fire_type", "INSTANT_HIT"))
	var aim_mode: String = String(wcfg.get("aim_mode", "none"))
	var is_melee_w: bool = String(wcfg["category"]) == "melee"
	if fire_type == "CAMERA":
		fire_cooldown = float(wcfg["fire_rate"])
		_camera_shutter_flash = 0.92
		AudioManager.play_sfx("camera_shutter", -2.2, 1.0)
		clip_ammo[weapon_index] = maxi(0, clip_ammo[weapon_index] - 1)
		GameState.photographs_taken += 1
		return true
	if fire_type == "DETONATOR":
		fire_cooldown = float(wcfg["fire_rate"])
		AudioManager.play_sfx("ui_click", -2.5, 1.18)
		var wr_det: Node3D = get_parent() as Node3D
		var det_count: int = WeaponSystem.detonate_all_remote_charges(wr_det, self)
		if det_count > 0:
			add_camera_shake(0.32)
		var rem_idx: int = WeaponCatalog.find_index("remote_grenade")
		var has_more_rem: bool = (rem_idx >= 0 and owned_weapons[rem_idx] and (clip_ammo[rem_idx] + reserve_ammo[rem_idx]) > 0)
		if not has_more_rem:
			owned_weapons[weapon_index] = false
			weapon_index = rem_idx if (rem_idx >= 0 and owned_weapons[rem_idx]) else 0
			visuals.set_active_weapon(String(WeaponSystem.WEAPONS[weapon_index]["id"]))
		return true
	if not is_melee_w:
		if clip_ammo[weapon_index] <= 0:
			if GameState.hundred_percent_unlocked:
				clip_ammo[weapon_index] = maxi(1, int(wcfg.get("clip_size", 1)))
			else:
				_start_reload()
				return false
		if not GameState.hundred_percent_unlocked:
			clip_ammo[weapon_index] -= 1
			if clip_ammo[weapon_index] <= 0 and reserve_ammo[weapon_index] > 0:
				if wid == "rpg" or fire_type == "PROJECTILE":
					_delayed_reload_timer = 0.40
				else:
					_start_reload()

	fire_cooldown = 0.11 if wid == "chainsaw" else float(wcfg["fire_rate"])
	if not is_melee_w and fire_type in ["INSTANT_HIT", "AREA_EFFECT", "PROJECTILE"] and wid not in ["flamethrower", "molotov", "grenade", "teargas", "remote_grenade"]:
		GameState.bullets_fired += int(wcfg.get("pellets", 1))
	if not is_melee_w and not from_vehicle and aim_mode in ["third_person", "first_person_rifle"]:
		_aim_hold_timer = 0.36
	AudioManager.play_sfx(String(wcfg["sfx"]), -4.2, randf_range(0.96, 1.04))
	add_camera_shake(0.10 if is_melee_w else (0.14 if wid != "rpg" else 0.35))

	var world_root: Node3D = get_parent() as Node3D
	var aim_ray: Dictionary = get_aim_ray()
	var cam_origin: Vector3 = aim_ray["origin"]
	var cam_fwd: Vector3 = aim_ray["dir"]

	if is_melee_w:
		var flat_cam_f := Vector3(cam_fwd.x, 0.0, cam_fwd.z)
		if flat_cam_f.length_squared() > 0.001:
			flat_cam_f = flat_cam_f.normalized()
		else:
			flat_cam_f = -Basis(Vector3.UP, visuals.rotation.y).z
		var tgt_info: Dictionary = _find_melee_engagement_target(flat_cam_f)
		var engage_npc: NpcActor = tgt_info.get("target", null) as NpcActor
		var engage_downed: bool = bool(tgt_info.get("downed", false))
		var engage_dist: float = float(tgt_info.get("dist", 99.0))
		if engage_npc != null and is_instance_valid(engage_npc):
			var to_eng := Vector3(engage_npc.global_position.x - global_position.x, 0.0, engage_npc.global_position.z - global_position.z)
			if to_eng.length() > 0.12:
				visuals.rotation.y = atan2(-to_eng.x, -to_eng.z)
		elif Input.is_action_pressed("aim"):
			visuals.rotation.y = cam_yaw

		var horiz_spd_m: float = Vector2(velocity.x, velocity.z).length()
		var is_unarmed_slot: bool = wid in ["fists", "brass_knuckle"]
		var use_ground_move: bool = (engage_npc != null and engage_downed and wid != "chainsaw")
		var use_run_punch: bool = (not use_ground_move and horiz_spd_m > 4.4 and is_unarmed_slot and is_on_floor())
		var raw_move_in := Vector2(
			Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
			Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
		)
		var basis_f := Vector2(-sin(visuals.rotation.y), -cos(visuals.rotation.y))
		var basis_r := Vector2(cos(visuals.rotation.y), -sin(visuals.rotation.y))
		var cam_f2 := Vector2(-sin(cam_yaw), -cos(cam_yaw))
		var cam_r2 := Vector2(cos(cam_yaw), -sin(cam_yaw))
		var world_in2: Vector2 = cam_r2 * raw_move_in.x + cam_f2 * raw_move_in.y
		var local_in := Vector2(world_in2.dot(basis_r), world_in2.dot(basis_f))
		var local_tgt := Vector2(0.0, 1.0)
		var has_live_tgt: bool = (engage_npc != null and is_instance_valid(engage_npc))
		if has_live_tgt:
			var t_vec := Vector2(engage_npc.global_position.x - global_position.x, engage_npc.global_position.z - global_position.z)
			if t_vec.length_squared() > 0.01:
				t_vec = t_vec.normalized()
				local_tgt = Vector2(t_vec.dot(basis_r), t_vec.dot(basis_f))
		var move_def: Dictionary = WeaponCatalog.select_fistfite_move(
			_melee_combo, local_in, has_live_tgt, local_tgt, engage_dist, use_ground_move, use_run_punch
		)
		var move_name: String = String(move_def.get("name", "Jab"))
		var explicit_clip: String = String(move_def.get("anim_clip", "")) if is_unarmed_slot else ""
		if has_live_tgt and not use_ground_move and move_name in WeaponCatalog.DIRECTIONAL_FIST_MOVES and is_unarmed_slot:
			var to_dir_t := Vector3(engage_npc.global_position.x - global_position.x, 0.0, engage_npc.global_position.z - global_position.z)
			if to_dir_t.length() > 0.12 and move_name in ["FwdLeft", "FwdRight", "RightSweep"]:
				visuals.rotation.y = atan2(-to_dir_t.x, -to_dir_t.z)
		elif has_live_tgt and not (move_name in ["BackKick", "BackFlip", "BackLeft", "BackRight"]):
			var to_eng2 := Vector3(engage_npc.global_position.x - global_position.x, 0.0, engage_npc.global_position.z - global_position.z)
			if to_eng2.length() > 0.12:
				visuals.rotation.y = atan2(-to_eng2.x, -to_eng2.z)
		var swing_style: String = move_name.to_snake_case()
		var swing_idx: int = _melee_combo % 5
		if use_ground_move:
			swing_idx = 3
			swing_style = "ground_kick" if is_unarmed_slot else "ground_smash"
			fire_cooldown = maxf(fire_cooldown, float(move_def.get("end_sec", 0.50)))
		elif use_run_punch:
			swing_idx = 1
			swing_style = "run_punch"
			fire_cooldown = maxf(0.28, float(move_def.get("end_sec", 0.27)) + 0.08)
		elif wid in ["baseball_bat", "golf_club"]:
			swing_style = "bat"
		elif wid in ["nightstick", "hammer"]:
			swing_style = "club"
		elif wid in ["knife", "screwdriver"]:
			swing_style = "stab"
		elif wid in ["cleaver", "machete"]:
			swing_style = "chop"
		elif wid == "katana":
			swing_style = "katana"
		elif wid == "chainsaw":
			swing_style = "chainsaw"

		var combo_knockdown: bool = (not use_ground_move) and (bool(move_def.get("knockdown", false)) or (wid in ["baseball_bat", "golf_club", "nightstick", "hammer"] and (swing_idx % 3 == 2)))
		visuals.trigger_melee_swing(swing_idx, swing_style, explicit_clip)
		var adren_active: bool = (GameState.adrenaline_timer > 0.0)
		var combo_dmg: float = float(wcfg["damage"]) * (float(move_def.get("dmg_mult", 1.0)) if is_unarmed_slot else 1.0)
		if use_ground_move and is_unarmed_slot:
			combo_dmg = float(wcfg["damage"]) * float(WeaponCatalog.MELEE_GROUND_KICK.get("damage", 3))
		if adren_active:
			combo_dmg = maxf(combo_dmg * 4.5, 150.0)
			combo_knockdown = true
		var reach_m: float = (
			float(wcfg["range"]) * float(move_def.get("reach_mult", 1.0))
			if (is_unarmed_slot or use_ground_move)
			else float(wcfg["range"]) * WeaponCatalog.MELEE_WEAPON_RANGE_FACTOR
		)
		var strike_rad: float = float(move_def.get("radius", 0.35)) if (is_unarmed_slot or use_ground_move) else 0.42
		var punch_origin: Vector3 = global_position + Vector3(0.0, 1.05, 0.0)
		var punch_fwd: Vector3 = -Basis(Vector3.UP, visuals.rotation.y).z
		if move_name in ["BackKick", "BackFlip"] and is_unarmed_slot:
			punch_fwd = -punch_fwd
		elif move_name == "BackLeft" and is_unarmed_slot:
			punch_fwd = (-punch_fwd - Basis(Vector3.UP, visuals.rotation.y).x).normalized()
		elif move_name == "BackRight" and is_unarmed_slot:
			punch_fwd = (-punch_fwd + Basis(Vector3.UP, visuals.rotation.y).x).normalized()
		if is_on_floor() and current_vehicle == null and not use_run_punch:
			var step_imp: float = 0.75
			if use_ground_move or move_name in ["BackKick", "BackFlip", "BackLeft", "BackRight"]:
				step_imp = 0.22
			elif engage_npc != null:
				var desired_gap: float = maxf(0.85, reach_m - 0.32)
				step_imp = clampf((engage_dist - desired_gap) * 4.0, 0.0, 2.2)
			else:
				step_imp = 1.15 if bool(move_def.get("knockdown", false)) else 0.72
			velocity.x += punch_fwd.x * step_imp
			velocity.z += punch_fwd.z * step_imp
		if wid == "chainsaw":
			WeaponSystem.spawn_impact_sparks(world_root, punch_origin + punch_fwd * 0.95, Color(1.0, 0.78, 0.25))
		if not use_ground_move:
			_melee_combo = 1 if use_run_punch else ((_melee_combo + 1) % WeaponCatalog.FRONTAL_FIST_CHAIN.size())
		_melee_combo_reset = 1.25
		_melee_hit_scan(punch_origin, punch_fwd, reach_m, combo_dmg, combo_knockdown, use_ground_move, strike_rad)
		return true

	if fire_type == "PROJECTILE" and wid in ["grenade", "molotov", "teargas", "remote_grenade"]:
		visuals.rotation.y = cam_yaw
		visuals.trigger_melee_swing(1, "throw")
		var flat_throw := Vector3(-sin(cam_yaw), 0.14, -cos(cam_yaw)).normalized()
		var throw_origin: Vector3 = global_position + Vector3(0.0, 1.48, 0.0) + flat_throw * 0.65
		WeaponSystem.spawn_thrown_projectile(world_root, throw_origin, flat_throw, wid, self, throw_power_scale)
		if wid == "remote_grenade":
			var out_of_rem: bool = (clip_ammo[weapon_index] <= 0 and reserve_ammo[weapon_index] <= 0)
			give_weapon("detonator", out_of_rem)
		else:
			GameState.evaluate_crime("explosion", global_position)
		return true

	if fire_type == "AREA_EFFECT" and wid == "flamethrower":
		visuals.rotation.y = cam_yaw
		visuals.snap_combat_aim(cam_pitch, is_crouching, is_drowning)
		var flame_origin: Vector3 = visuals.get_muzzle_global_pos()
		WeaponSystem.spawn_flame_stream(world_root, flame_origin, cam_fwd, self)
		GameState.evaluate_crime("gunshot_public", global_position, {"is_loud": true})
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
		visuals.snap_combat_aim(cam_pitch, is_crouching, is_drowning)

	var muzzle_pos: Vector3 = visuals.get_muzzle_global_pos()
	if from_vehicle and current_vehicle != null:
		var car_right_m := Vector3(cos(current_vehicle.rotation.y), 0.0, -sin(current_vehicle.rotation.y))
		var side_m: float = -0.92 if wrapf(cam_yaw - current_vehicle.rotation.y, -PI, PI) >= -0.18 else 0.92
		muzzle_pos = current_vehicle.global_position + car_right_m * side_m + Vector3(0.0, 1.18, 0.0)

	# 先沿屏幕中心准星求瞄准落点（开启 hit_from_inside / hit_back_faces 彻底防穿薄墙）
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var max_range: float = float(wcfg["range"])
	var aim_end: Vector3 = cam_origin + cam_fwd * max_range
	var aim_q := PhysicsRayQueryParameters3D.create(cam_origin, aim_end, 1 | 4 | 8 | 16)
	var exclude_rids: Array[RID] = [get_rid()]
	if current_vehicle != null:
		exclude_rids.append(current_vehicle.get_rid())
	if GameState.rail_carrier_node is CollisionObject3D and is_instance_valid(GameState.rail_carrier_node):
		exclude_rids.append((GameState.rail_carrier_node as CollisionObject3D).get_rid())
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
	# 徒步辅助瞄准（targeting_mode == 0）：对锁定目标施加温和弹道吸附，区别于经典锁敌镜头牵引(1)与自由准星(2)
	if not from_vehicle and int(GameState.user_settings.get("targeting_mode", 0)) == 0 and aim_mode != "first_person_rifle":
		aim_dir_m = apply_assisted_ballistic_pull(muzzle_pos, aim_dir_m, max_range)

	# 3D 枪口星芒火焰 + 瞬间照亮周围的火光 + 枪口硝烟 + 右侧旋转抛壳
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
		var tracer_start: Vector3 = muzzle_pos + shot_dir * 0.04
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
			if _p == 0:
				var imp_sfx: String = "bullet_ped" if surf_type == "flesh" else ("bullet_car" if surf_type == "metal" else ("water_splash" if surf_type == "water" else "bullet_wall"))
				AudioManager.play_sfx_3d(imp_sfx, hit_p, -6.2, randf_range(0.95, 1.08), 62.0)
			if collider is VehicleActor:
				(collider as VehicleActor).apply_ballistic_damage(dmg, hit_p, ray_start, self)
			elif collider != null and collider.has_method("apply_damage"):
				var was_dead_before: bool = (collider is NpcActor) and (collider as NpcActor).is_dead
				collider.call("apply_damage", dmg, hit_p, self)
				if collider is NpcActor and not was_dead_before and (collider as NpcActor).is_dead:
					AudioManager.play_tommy_voice("shoot", false, 0.34)
			else:
				_check_ray_wheel_grazes(muzzle_pos, hit_p)
		else:
			if wid in ["sniper", "laserscope"]:
				var dn_ctrl: Node = get_tree().current_scene.find_child("DayNightController", true, false) if get_tree().current_scene != null else null
				if dn_ctrl != null and dn_ctrl.has_method("try_shoot_moon"):
					dn_ctrl.call("try_shoot_moon", shot_dir)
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


func _find_melee_engagement_target(pref_fwd: Vector3) -> Dictionary:
	var best_standing: NpcActor = null
	var best_standing_score: float = 999.0
	var best_standing_dist: float = 999.0
	var best_downed: NpcActor = null
	var best_downed_dist: float = 999.0
	var vis_fwd: Vector3 = -Basis(Vector3.UP, visuals.rotation.y).z
	vis_fwd.y = 0.0
	if vis_fwd.length_squared() > 0.001:
		vis_fwd = vis_fwd.normalized()
	else:
		vis_fwd = pref_fwd

	for n_node: Node in get_tree().get_nodes_in_group("npcs"):
		var npc: NpcActor = n_node as NpcActor
		if npc == null or not is_instance_valid(npc) or npc.is_dead:
			continue
		if absf(npc.global_position.y - global_position.y) > 1.45:
			continue
		var to_n := Vector3(npc.global_position.x - global_position.x, 0.0, npc.global_position.z - global_position.z)
		var d_flat: float = to_n.length()
		if d_flat > 1.95 or d_flat < 0.05:
			continue
		var dir_n: Vector3 = to_n / d_flat
		var dot_vis: float = dir_n.dot(vis_fwd)
		var dot_cam: float = dir_n.dot(pref_fwd)
		var best_dot: float = maxf(dot_vis, dot_cam)
		if npc._knockdown_timer > 0.0:
			if d_flat <= 1.26 and (d_flat < 0.45 or best_dot >= 0.35) and d_flat < best_downed_dist:
				best_downed = npc
				best_downed_dist = d_flat
		else:
			if d_flat < 0.55 or best_dot >= 0.42:
				var hostile_bias: float = -0.35 if npc.ai_state in ["combat", "brawl", "driver_brawl"] else 0.0
				var score: float = d_flat - best_dot * 0.45 + hostile_bias
				if score < best_standing_score:
					best_standing_score = score
					best_standing = npc
					best_standing_dist = d_flat

	if best_standing != null:
		return {"target": best_standing, "downed": false, "dist": best_standing_dist}
	if best_downed != null:
		return {"target": best_downed, "downed": true, "dist": best_downed_dist}
	return {}


func _melee_hit_scan(origin: Vector3, fwd: Vector3, reach: float, dmg: float, combo_knockdown: bool = false, ground_only: bool = false, strike_radius: float = 0.36) -> void:
	var space_m: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var wid_m: String = String(WeaponSystem.WEAPONS[weapon_index]["id"])
	var fwd_flat := Vector3(fwd.x, 0.0, fwd.z)
	if fwd_flat.length_squared() > 0.001:
		fwd_flat = fwd_flat.normalized()
	else:
		fwd_flat = Vector3.FORWARD

	var best_npc: NpcActor = null
	var best_npc_dist: float = 999.0
	var best_npc_pt := Vector3.ZERO
	var best_other: Node3D = null
	var best_other_dist: float = 999.0
	var best_other_pt := Vector3.ZERO

	for node: Node in get_tree().get_nodes_in_group("damageable"):
		if node == self or not (node is Node3D):
			continue
		if node is NpcActor:
			var npc_t: NpcActor = node as NpcActor
			if npc_t.is_dead:
				continue
			var is_downed_npc: bool = (npc_t._knockdown_timer > 0.0)
			if ground_only and not is_downed_npc:
				continue
			if absf(npc_t.global_position.y - global_position.y) > 1.38:
				continue
			var flat_v := Vector3(npc_t.global_position.x - global_position.x, 0.0, npc_t.global_position.z - global_position.z)
			var flat_d: float = flat_v.length()
			var max_d: float = minf(reach + strike_radius, 1.35) if is_downed_npc else (reach + strike_radius * 0.35)
			if flat_d > max_d:
				continue
			var cone_ok: bool = (flat_d < maxf(0.42, strike_radius * 1.15)) or ((flat_v / flat_d).dot(fwd_flat) >= (0.38 if is_downed_npc else 0.48))
			if not cone_ok:
				continue
			var hit_pt: Vector3 = npc_t.global_position + Vector3(0.0, 0.28 if is_downed_npc else 0.96, 0.0)
			var mq := PhysicsRayQueryParameters3D.create(origin, hit_pt, 1)
			mq.exclude = [get_rid()]
			mq.hit_from_inside = true
			mq.hit_back_faces = true
			if not space_m.intersect_ray(mq).is_empty():
				continue
			if flat_d < best_npc_dist:
				best_npc_dist = flat_d
				best_npc = npc_t
				best_npc_pt = hit_pt
		elif not ground_only:
			var n3: Node3D = node as Node3D
			var target_pt: Vector3 = n3.global_position + Vector3(0.0, 0.9, 0.0)
			var eff_reach: float = reach
			if node is VehicleActor:
				var va: VehicleActor = node as VehicleActor
				var loc_p: Vector3 = va.to_local(origin)
				var vsz: Vector3 = VehicleCatalog.get_spec(va.vehicle_type).get("size", Vector3(2.0, 1.5, 4.6))
				var clamped_loc := Vector3(
					clampf(loc_p.x, -vsz.x * 0.5, vsz.x * 0.5),
					clampf(loc_p.y, 0.1, vsz.y),
					clampf(loc_p.z, -vsz.z * 0.5, vsz.z * 0.5)
				)
				target_pt = va.to_global(clamped_loc)
				eff_reach = maxf(0.95, reach - 0.18)
			var diff: Vector3 = target_pt - origin
			var flat_diff := Vector3(diff.x, 0.0, diff.z)
			var flat_len: float = flat_diff.length()
			if diff.length() <= eff_reach and ((flat_len < 0.35) or ((flat_diff / flat_len).dot(fwd_flat) >= 0.50)):
				var mq2 := PhysicsRayQueryParameters3D.create(origin, target_pt, 1)
				mq2.exclude = [get_rid()]
				mq2.hit_from_inside = true
				mq2.hit_back_faces = true
				if not space_m.intersect_ray(mq2).is_empty():
					continue
				if diff.length() < best_other_dist:
					best_other_dist = diff.length()
					best_other = n3
					best_other_pt = target_pt

	var chosen: Node3D = best_npc if best_npc != null else best_other
	if chosen == null:
		return
	var chosen_pt: Vector3 = best_npc_pt if best_npc != null else best_other_pt
	if chosen is VehicleActor:
		AudioManager.play_sfx("crash_light", -5.5, randf_range(0.95, 1.08))
		var car_dent_dmg: float = 16.0 if wid_m == "fists" else (28.0 if wid_m == "brass_knuckle" else dmg * 1.85)
		var is_sharp_blade: bool = wid_m in ["knife", "cleaver", "machete", "katana", "screwdriver", "chainsaw"]
		(chosen as VehicleActor).apply_melee_vehicle_damage(car_dent_dmg, chosen_pt, self, is_sharp_blade)
	elif chosen is NpcActor:
		var hit_npc: NpcActor = chosen as NpcActor
		var was_downed: bool = hit_npc._knockdown_timer > 0.0
		if wid_m in ["knife", "cleaver", "machete", "katana", "screwdriver"]:
			AudioManager.play_sfx("blade_hit", -3.2, randf_range(0.95, 1.06))
		elif wid_m == "hammer":
			AudioManager.play_sfx("hammer_hit", -3.2, randf_range(0.95, 1.05))
		elif wid_m == "golf_club":
			AudioManager.play_sfx("golf_hit", -3.0, randf_range(0.95, 1.06))
		elif wid_m in ["baseball_bat", "nightstick"]:
			AudioManager.play_sfx("bat_hit", -3.2, randf_range(0.95, 1.06))
		elif wid_m == "chainsaw":
			AudioManager.play_sfx("blade_hit", -3.4, randf_range(0.92, 1.08))
			GameState.headshot_triggered.emit()
		else:
			AudioManager.play_sfx("fist_hit", -2.8, randf_range(0.95, 1.06))
		var final_melee_dmg: float = maxf(dmg, 16.0) if was_downed else dmg
		hit_npc.apply_melee_damage(final_melee_dmg, chosen_pt, self, combo_knockdown and not was_downed)
		if GameState.adrenaline_timer > 0.0:
			var push_d: Vector3 = (hit_npc.global_position - global_position)
			push_d.y = 0.0
			if push_d.length_squared() < 0.01:
				push_d = -Basis(Vector3.UP, visuals.rotation.y).z
			hit_npc.velocity += push_d.normalized() * 11.5 + Vector3(0.0, 3.6, 0.0)
		if hit_npc.is_dead or combo_knockdown or was_downed:
			AudioManager.play_tommy_voice("fight", false, 0.45)
	else:
		if wid_m != "chainsaw":
			AudioManager.play_sfx("fist_hit", -3.6, randf_range(0.95, 1.06))
		chosen.call("apply_damage", dmg, chosen_pt, self)


func _scan_nearby_interactables() -> void:
	nearest_vehicle = null
	nearest_property = {}
	if current_vehicle == null and _boarding_vehicle == null:
		var best_score: float = 999.0
		for v_node: Node in get_tree().get_nodes_in_group("vehicles"):
			var v: VehicleActor = v_node as VehicleActor
			if v == null or not is_instance_valid(v):
				continue
			if v.can_be_hijacked():
				var max_r: float = 8.6 if v.domain != "land" else 5.4
				var d: float = global_position.distance_to(v.global_position)
				if d < max_r and d < best_score:
					best_score = d
					nearest_vehicle = v

	nearest_shop = {}
	var check_pos: Vector3 = current_vehicle.global_position if current_vehicle != null else global_position
	for s: Dictionary in GameState.shop_markers:
		var spos: Vector3 = s["pos"]
		if absf(check_pos.y - spos.y) <= 4.5 and Vector2(check_pos.x - spos.x, check_pos.z - spos.z).length() <= float(s.get("radius", 4.5)):
			nearest_shop = s
			break
	nearest_property = {}
	if current_vehicle == null:
		for prop: Dictionary in GameState.properties:
			var pid_chk: String = String(prop["id"])
			if pid_chk == "ocean_view_hotel" or pid_chk == "vercetti_estate" or int(prop["price"]) <= 0 or bool(prop["owned"]):
				continue
			var ppos: Vector3 = prop["pos"]
			if absf(check_pos.y - ppos.y) <= 2.4 and Vector2(check_pos.x - ppos.x, check_pos.z - ppos.z).length() <= 2.2:
				nearest_property = prop
				break


func _cycle_store_item(step: int) -> void:
	var sid_c: String = String(nearest_shop.get("id", ""))
	if not PickupCatalog.STORE_CATALOGS.has(sid_c):
		return
	var cat: Array = PickupCatalog.get_available_store_catalog(sid_c, GameState.completed_missions)
	if cat.is_empty():
		return
	if _last_store_id != sid_c:
		_last_store_id = sid_c
		_store_item_cursor = 0
	_store_item_cursor = posmod(_store_item_cursor + step, cat.size())
	AudioManager.play_sfx("ui_move", -6.0, 1.04)


func get_primary_b_interaction() -> Dictionary:
	# Shared priority resolver for contextual B-key actions and top-left pickup help text.
	if GameState.active_showcase_store_id != "":
		return {}
	if has_pending_weapon_swap():
		var sw_id: String = String(pending_weapon_swap.get("weapon_id", ""))
		var sw_cfg: Dictionary = WeaponCatalog.get_by_id(sw_id)
		var sw_label: String = String(sw_cfg.get("short", sw_id))
		var sw_price: int = int(pending_weapon_swap.get("price", 0))
		var sw_ammo: int = int(pending_weapon_swap.get("ammo", 0))
		if sw_price > 0:
			if GameState.cash < sw_price:
				return {"kind": "info", "text": "您没有足够的现金购买 %s（需 $%d）" % [sw_label, sw_price]}
			return {"kind": "weapon_swap", "data": pending_weapon_swap, "text": "按 [color=#dbffdb][Tab][/color] 或 [color=#dbffdb][B][/color] 以 $%d 购买 %s（%d 发）" % [sw_price, sw_label, maxi(1, sw_ammo)]}
		return {"kind": "weapon_swap", "data": pending_weapon_swap, "text": "按 [color=#dbffdb][Tab][/color] 或 [color=#dbffdb][B][/color] 替换当前槽位武器（%s）" % sw_label}
	if not nearest_property.is_empty():
		var pname: String = String(nearest_property["name"]).split(" (")[0]
		var price: int = int(nearest_property["price"])
		if bool(nearest_property.get("requires_shakedown", false)) and not GameState.completed_missions.has("shakedown"):
			return {"kind": "info", "text": "此处商业资产当前尚未对外挂牌出售"}
		if GameState.active_mission_id != "":
			return {"kind": "info", "text": "您在执行任务时无法购买资产"}
		if GameState.cash < price:
			return {"kind": "info", "text": "您没有足够的现金购买此处资产"}
		return {"kind": "property", "data": nearest_property, "text": "按 [color=#dbffdb][Tab][/color] 或 [color=#dbffdb][B][/color] 以 $%d 购买%s" % [price, pname]}
	if not nearest_shop.is_empty():
		var sid_p: String = String(nearest_shop["id"])
		var cost_i: int = int(nearest_shop.get("cost", 0))
		var cost_str: String = "免费" if cost_i <= 0 else ("$%d" % cost_i)
		if PickupCatalog.STORE_CATALOGS.has(sid_p):
			if current_vehicle != null:
				return {}
			var cat_p: Array = PickupCatalog.get_available_store_catalog(sid_p, GameState.completed_missions)
			if cat_p.is_empty():
				return {}
			if _last_store_id != sid_p:
				_last_store_id = sid_p
				_store_item_cursor = 0
			var cur_idx: int = posmod(_store_item_cursor, cat_p.size())
			var entry_p: Dictionary = cat_p[cur_idx] as Dictionary
			var item_id: String = String(entry_p.get("id", "pistol"))
			var item_price: int = int(entry_p.get("price", 100))
			var item_ammo: int = int(entry_p.get("ammo", 1))
			var item_title: String = "防弹背心 (Body Armor)" if item_id == "armor" else String(WeaponCatalog.get_by_id(item_id).get("short", item_id))
			var ammo_tag: String = "" if (item_id == "armor" or item_ammo <= 1) else (" · %d发" % item_ammo)
			return {
				"kind": "shop",
				"data": nearest_shop,
				"text": "[%d/%d] %s%s ($%d) · 按 [color=#dbffdb][Q]/[E][/color] 选货，按 [color=#dbffdb][B][/color] 或 [color=#dbffdb][Tab][/color] 购买" % [cur_idx + 1, cat_p.size(), item_title, ammo_tag, item_price]
			}
		if sid_p == "phils_place":
			return {}
		if sid_p == "safehouse":
			if current_vehicle != null:
				return {}
			if GameState.active_mission_id != "":
				return {"kind": "info", "text": "任务中无法保存游戏。"}
			return {"kind": "shop", "data": nearest_shop, "text": "按 [color=#dbffdb][B][/color] 保存游戏并恢复生命值"}
		if current_vehicle != null:
			return {}
		return {"kind": "shop", "data": nearest_shop, "text": "按 [color=#dbffdb][B][/color] %s (%s)" % [String(nearest_shop["name"]), cost_str]}
	return {}


func execute_primary_b_interaction() -> void:
	var act: Dictionary = get_primary_b_interaction()
	if act.is_empty():
		return
	match String(act.get("kind", "")):
		"weapon_swap":
			confirm_pending_weapon_swap()
		"property":
			var prop: Dictionary = act["data"] as Dictionary
			var pid: String = String(prop.get("id", ""))
			if bool(prop.get("owned", false)):
				GameState.collect_property_income(pid)
			else:
				GameState.buy_property(pid)
		"shop":
			_trigger_shop_service(act["data"] as Dictionary)


func _trigger_shop_service(shop: Dictionary) -> void:
	var sid: String = String(shop["id"])
	var cost: int = int(shop.get("cost", 0))
	if sid == "property_asset":
		var pid: String = String(shop.get("prop_id", ""))
		var prop: Dictionary = GameState.get_property_by_id(pid)
		if not prop.is_empty():
			if bool(prop["owned"]):
				if int(prop["pending_income"]) > 0:
					GameState.collect_property_income(pid)
			else:
				GameState.buy_property(pid)
			return
	if PickupCatalog.STORE_CATALOGS.has(sid):
		var cat_s: Array = PickupCatalog.get_available_store_catalog(sid, GameState.completed_missions)
		if cat_s.is_empty():
			return
		if _last_store_id != sid:
			_last_store_id = sid
			_store_item_cursor = 0
		var s_entry: Dictionary = cat_s[posmod(_store_item_cursor, cat_s.size())] as Dictionary
		var s_wid: String = String(s_entry.get("id", "pistol"))
		var s_price: int = int(s_entry.get("price", 100))
		var s_ammo: int = int(s_entry.get("ammo", 1))
		if s_wid == "armor":
			if armor >= max_armor - 0.2:
				AudioManager.play_sfx("buzzer_deny", -6.0, 1.08)
				GameState.show_help_message("当前防弹护甲已满，无需重复购买。", 3.0)
				return
			if not GameState.spend_cash(s_price):
				return
			GameState.weapon_budget_spent += s_price
			armor = max_armor
			AudioManager.play_sfx("pickup_armor", -3.8, 1.0)
			AudioManager.play_sfx("cash", -4.5, 1.04)
			return
		var w_idx_s: int = WeaponCatalog.find_index(s_wid)
		if w_idx_s <= 0:
			return
		var w_cfg_s: Dictionary = WeaponCatalog.WEAPONS[w_idx_s]
		var is_melee_s: bool = (int(w_cfg_s.get("clip_size", 0)) <= 0 and String(w_cfg_s.get("category", "melee")) == "melee")
		if is_melee_s and owned_weapons[w_idx_s]:
			AudioManager.play_sfx("buzzer_deny", -6.0, 1.08)
			GameState.show_help_message("您已拥有此款冷兵器。", 2.8)
			return
		if not GameState.spend_cash(s_price):
			return
		GameState.weapon_budget_spent += s_price
		try_collect_dropped_weapon(s_wid, maxi(1, s_ammo), true)
		AudioManager.play_sfx("weapon_pickup", -3.6, 1.02)
		AudioManager.play_sfx("cash", -4.5, 1.04)
		return
	if sid == "safehouse":
		if GameState.active_mission_id != "":
			AudioManager.play_sfx("ui_error", -4.5, 1.0)
			GameState.show_help_message("任务中无法保存游戏。", 3.8)
			return
		AudioManager.play_sfx("ui_select", -4.5, 1.0)
		var fe: Node = get_node_or_null("/root/FrontendMenu")
		if fe != null and fe.has_method("open_pause_menu"):
			fe.call("open_pause_menu", "save")
		else:
			hp = max_hp
			GameState.time_of_day = GameState.time_of_day + 6.0
			GameState.clear_wanted(false)
			GameState.save_game_to_slot(1)
			GameState.show_help_message("游戏进度已保存，生命值已恢复。", 4.2)


func _is_aim_held() -> bool:
	return _debug_force_aim or Input.is_action_pressed("aim")


func get_camera_shutter_flash() -> float:
	return _camera_shutter_flash


func get_first_person_aim_blend() -> float:
	return clampf(_fp_aim_elapsed / 0.50, 0.0, 1.0)


func get_active_sight_mode() -> String:
	if is_wasted or is_busted or GameState.is_ui_blocking_input() or GameState.pay_n_spray_busy or is_drowning:
		return ""
	if current_vehicle != null or _boarding_vehicle != null:
		return ""
	if weapon_index <= 0 or weapon_index >= WeaponSystem.WEAPONS.size():
		return ""
	var wcfg: Dictionary = WeaponSystem.WEAPONS[weapon_index]
	var aim_mode: String = String(wcfg.get("aim_mode", "none"))
	var sight_kind: String = String(wcfg.get("sight_kind", "none"))
	if aim_mode == "none" or sight_kind == "none" or String(wcfg.get("category", "")) == "melee":
		return ""
	var rmb: bool = _is_aim_held()
	match aim_mode:
		"first_person_sniper":
			return sight_kind if rmb else ""
		"first_person_rocket":
			return "rocket" if rmb else ""
		"first_person_camera":
			return "camera" if rmb else ""
		"first_person_rifle":
			if rmb:
				return "ring_fp"
			return "ring_lg_3p" if _aim_hold_timer > 0.0 else ""
		"third_person":
			return "ring_sm" if (rmb or _aim_hold_timer > 0.0) else ""
	return ""


func is_first_person_aiming() -> bool:
	return get_active_sight_mode() in ["ring_fp", "rocket", "sniper", "laserscope", "camera"]


func get_reticle_screen_pos(vp_size: Vector2) -> Vector2:
	if is_first_person_aiming():
		return vp_size * 0.5
	var x_ratio: float = 0.53 if _shoulder_side >= 0.0 else 0.47
	return Vector2(vp_size.x * x_ratio, vp_size.y * 0.40)


func get_aim_ray() -> Dictionary:
	if camera == null or not is_instance_valid(camera):
		var fb_dir: Vector3 = -Basis(Vector3.UP, cam_yaw).z.normalized()
		return {"origin": global_position + Vector3(0.0, 1.45, 0.0), "dir": fb_dir}
	var vp: Viewport = get_viewport()
	if vp != null:
		var vp_sz: Vector2 = vp.get_visible_rect().size
		if vp_sz.x > 16.0 and vp_sz.y > 16.0:
			var sp: Vector2 = get_reticle_screen_pos(vp_sz)
			return {
				"origin": camera.project_ray_origin(sp),
				"dir": camera.project_ray_normal(sp).normalized(),
			}
	return {
		"origin": camera.global_position,
		"dir": -camera.global_transform.basis.z.normalized(),
	}


func _fire_vehicle_driveby(side_mode: int) -> bool:
	if current_vehicle == null or not is_instance_valid(current_vehicle):
		return false
	if fire_cooldown > 0.0 or is_reloading:
		return false
	var wcfg: Dictionary = WeaponSystem.WEAPONS[weapon_index]
	if not bool(wcfg.get("drive_by", false)):
		return false
	if clip_ammo[weapon_index] <= 0:
		if GameState.hundred_percent_unlocked:
			clip_ammo[weapon_index] = maxi(1, int(wcfg.get("clip_size", 1)))
		else:
			_start_reload()
			return false
	if not GameState.hundred_percent_unlocked:
		clip_ammo[weapon_index] -= 1
		if clip_ammo[weapon_index] <= 0 and reserve_ammo[weapon_index] > 0:
			_start_reload()
	var wid: String = String(wcfg["id"])
	fire_cooldown = float(wcfg["fire_rate"])
	AudioManager.play_sfx(String(wcfg["sfx"]), -4.2, randf_range(0.96, 1.04))
	add_camera_shake(0.08)
	_notify_nearby_gunshot()

	var world_root: Node3D = get_parent() as Node3D
	var vy: float = current_vehicle.rotation.y
	var car_fwd := Vector3(-sin(vy), 0.0, -cos(vy))
	var car_right := Vector3(cos(vy), 0.0, -sin(vy))
	var half_w: float = current_vehicle.get_half_width() if current_vehicle.has_method("get_half_width") else 0.92
	var base_dir: Vector3 = car_fwd
	var muzzle_pos: Vector3 = current_vehicle.global_position + car_fwd * 1.05 + Vector3(0.0, 1.12, 0.0)
	var eject_dir: Vector3 = car_right
	if side_mode < 0:
		base_dir = -car_right
		muzzle_pos = current_vehicle.global_position - car_right * (half_w + 0.16) + car_fwd * 0.22 + Vector3(0.0, 1.10, 0.0)
		eject_dir = -car_fwd
	elif side_mode > 0:
		base_dir = car_right
		muzzle_pos = current_vehicle.global_position + car_right * (half_w + 0.16) + car_fwd * 0.22 + Vector3(0.0, 1.10, 0.0)
		eject_dir = car_fwd

	var max_range: float = float(wcfg["range"])
	var aim_dir: Vector3 = base_dir
	var t_mode_db: int = int(GameState.user_settings.get("targeting_mode", 0))
	if t_mode_db != 2:
		var cone_min: float = 0.88 if t_mode_db == 1 else 0.92
		var best_score: float = 999.0
		for node: Node in get_tree().get_nodes_in_group("damageable"):
			if node == self or node == current_vehicle or not (node is Node3D):
				continue
			if node is NpcActor and (node as NpcActor).is_dead:
				continue
			if node is VehicleActor and (node as VehicleActor).is_destroyed:
				continue
			var tgt_p: Vector3 = (node as Node3D).global_position + Vector3(0.0, 0.95, 0.0)
			var to_t: Vector3 = tgt_p - muzzle_pos
			var d_t: float = to_t.length()
			if d_t < 0.8 or d_t > max_range:
				continue
			var dir_t: Vector3 = to_t / d_t
			var flat_dot: float = Vector3(dir_t.x, 0.0, dir_t.z).normalized().dot(base_dir) if Vector2(dir_t.x, dir_t.z).length() > 0.05 else -1.0
			if flat_dot < cone_min or absf(dir_t.y) > 0.36:
				continue
			var score_t: float = d_t * (1.35 - flat_dot)
			if score_t < best_score:
				best_score = score_t
				aim_dir = dir_t

	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var exclude_rids: Array[RID] = [get_rid(), current_vehicle.get_rid()]
	var safe_origin: Vector3 = current_vehicle.global_position + Vector3(0.0, 1.10, 0.0)
	var m_check := PhysicsRayQueryParameters3D.create(safe_origin, muzzle_pos, 1 | 4 | 16)
	m_check.exclude = exclude_rids
	m_check.hit_from_inside = true
	m_check.hit_back_faces = true
	var m_wall_hit: Dictionary = space.intersect_ray(m_check)
	var muzzle_blocked: bool = not m_wall_hit.is_empty()
	if muzzle_blocked:
		muzzle_pos = (m_wall_hit["position"] as Vector3) - aim_dir * 0.06

	WeaponSystem.spawn_muzzle_flash(world_root, muzzle_pos, aim_dir, wid)
	WeaponSystem.spawn_shell_casing(world_root, muzzle_pos - aim_dir * 0.12, eject_dir, wid)

	var spread: float = float(wcfg["spread"])
	var dmg: float = float(wcfg["damage"])
	var jitter := Vector3(randf_range(-spread, spread), randf_range(-spread * 0.65, spread * 0.65), randf_range(-spread, spread))
	var shot_dir: Vector3 = (aim_dir + jitter).normalized()
	var ray_start: Vector3 = safe_origin if muzzle_blocked else muzzle_pos
	var shot_end: Vector3 = ray_start + shot_dir * max_range
	var sq := PhysicsRayQueryParameters3D.create(ray_start, shot_end, 1 | 4 | 8 | 16)
	sq.exclude = exclude_rids
	sq.hit_from_inside = true
	sq.hit_back_faces = true
	var hit: Dictionary = space.intersect_ray(sq)
	var tracer_start: Vector3 = muzzle_pos + shot_dir * 0.05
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
		var imp_sfx: String = "bullet_ped" if surf_type == "flesh" else ("bullet_car" if surf_type == "metal" else ("water_splash" if surf_type == "water" else "bullet_wall"))
		AudioManager.play_sfx_3d(imp_sfx, hit_p, -6.2, randf_range(0.95, 1.08), 62.0)
		if collider is VehicleActor:
			(collider as VehicleActor).apply_ballistic_damage(dmg, hit_p, ray_start, self)
		elif collider != null and collider.has_method("apply_damage"):
			var was_dead_before: bool = (collider is NpcActor) and (collider as NpcActor).is_dead
			collider.call("apply_damage", dmg, hit_p, self)
			if collider is NpcActor and not was_dead_before and (collider as NpcActor).is_dead:
				AudioManager.play_tommy_voice("shoot", false, 0.34)
		else:
			_check_ray_wheel_grazes(muzzle_pos, hit_p)
	else:
		_check_ray_wheel_grazes(muzzle_pos, shot_end)
		WeaponSystem.spawn_tracer(world_root, tracer_start, shot_end, Color(1.0, 0.88, 0.42), 235.0)
	return true


func is_reticle_visible() -> bool:
	return get_active_sight_mode() != ""


func apply_assisted_ballistic_pull(muzzle_pos: Vector3, base_dir: Vector3, max_range: float) -> Vector3:
	if not aim_target_locked or aim_locked_target == null or not is_instance_valid(aim_locked_target):
		return base_dir
	var tgt_p: Vector3 = aim_locked_target.global_position + Vector3(0.0, 1.05, 0.0)
	var to_t: Vector3 = tgt_p - muzzle_pos
	var d_t: float = to_t.length()
	if d_t < 0.8 or d_t > max_range:
		return base_dir
	var dir_t: Vector3 = to_t / d_t
	var alignment: float = base_dir.dot(dir_t)
	if alignment < 0.92:
		return base_dir
	return base_dir.slerp(dir_t, 0.55).normalized()


func _update_aim_target_lock() -> void:
	aim_target_locked = false
	aim_locked_target = null
	var target_mode: int = int(GameState.user_settings.get("targeting_mode", 0))
	if target_mode == 2:
		return
	var sight_m: String = get_active_sight_mode()
	if sight_m == "" or sight_m == "camera" or camera == null:
		return
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var ray: Dictionary = get_aim_ray()
	var cam_origin: Vector3 = ray["origin"]
	var cam_fwd: Vector3 = ray["dir"]
	var max_r: float = float(WeaponSystem.WEAPONS[weapon_index]["range"])
	var q := PhysicsRayQueryParameters3D.create(cam_origin, cam_origin + cam_fwd * max_r, 1 | 4 | 8 | 16)
	var ex: Array[RID] = [get_rid()]
	if current_vehicle != null:
		ex.append(current_vehicle.get_rid())
	if GameState.rail_carrier_node is CollisionObject3D and is_instance_valid(GameState.rail_carrier_node):
		ex.append((GameState.rail_carrier_node as CollisionObject3D).get_rid())
	q.exclude = ex
	var hit: Dictionary = space.intersect_ray(q)
	if not hit.is_empty():
		var col: Object = hit["collider"]
		if col is NpcActor and not (col as NpcActor).is_dead:
			aim_target_locked = true
			aim_locked_target = col as Node3D
		elif col is VehicleActor and not (col as VehicleActor).is_destroyed:
			aim_target_locked = true
			aim_locked_target = col as Node3D
	if not aim_target_locked:
		var min_dot: float = 0.90 if target_mode == 1 else 0.965
		var best_score: float = 1e9
		for node: Node in get_tree().get_nodes_in_group("damageable"):
			if node == self or node == current_vehicle or not (node is Node3D):
				continue
			if node is NpcActor and (node as NpcActor).is_dead:
				continue
			if node is VehicleActor and (node as VehicleActor).is_destroyed:
				continue
			var tgt_n := node as Node3D
			var tgt_p: Vector3 = tgt_n.global_position + Vector3(0.0, 1.05, 0.0)
			var to_t: Vector3 = tgt_p - cam_origin
			var d_t: float = to_t.length()
			if d_t < 1.2 or d_t > max_r:
				continue
			var dt: float = (to_t / d_t).dot(cam_fwd)
			if dt < min_dot:
				continue
			var score: float = d_t * (1.25 - dt)
			if score < best_score:
				best_score = score
				aim_target_locked = true
				aim_locked_target = tgt_n
	if target_mode == 1 and aim_target_locked and aim_locked_target != null and is_instance_valid(aim_locked_target) and current_vehicle == null:
		var to_l: Vector3 = aim_locked_target.global_position - global_position
		if Vector2(to_l.x, to_l.z).length_squared() > 0.25 and Input.is_action_pressed("aim"):
			var lock_yaw: float = atan2(-to_l.x, -to_l.z)
			cam_yaw = lerp_angle(cam_yaw, lock_yaw, 0.16)
			if visuals != null and is_instance_valid(visuals):
				visuals.rotation.y = cam_yaw


func _update_camera(delta: float) -> void:
	if GameState.cutscene_cam_active and camera != null and is_instance_valid(camera):
		var cut_xf := Transform3D.IDENTITY
		cut_xf.origin = GameState.cutscene_cam_pos
		var look_dir: Vector3 = GameState.cutscene_cam_look - GameState.cutscene_cam_pos
		if look_dir.length_squared() > 0.0004:
			cut_xf = cut_xf.looking_at(GameState.cutscene_cam_look, Vector3.UP)
		cam_yaw_pivot.global_transform = cut_xf
		cam_pitch_pivot.position = Vector3.ZERO
		cam_pitch_pivot.rotation = Vector3.ZERO
		spring_arm.spring_length = 0.0
		camera.near = 0.09
		camera.rotation = Vector3(0.0, 0.0, GameState.cutscene_cam_roll)
		camera.fov = GameState.cutscene_cam_fov
		return
	if camera != null and is_instance_valid(camera) and camera.near < 0.05:
		camera.near = 0.08
	var real_dt: float = delta / maxf(Engine.time_scale, 0.05)
	var gun_aiming: bool = is_reticle_visible()
	var stunt_active_now: bool = (
		current_vehicle != null
		and is_instance_valid(current_vehicle)
		and current_vehicle.is_stunt_jumping
	)
	if stunt_active_now and not _stunt_cam_was_active:
		_stunt_orbit_prog = 0.0
		var init_right := Vector3(cos(current_vehicle.rotation.y), 0.0, -sin(current_vehicle.rotation.y))
		var init_fwd := Vector3(-sin(current_vehicle.rotation.y), 0.0, -cos(current_vehicle.rotation.y))
		_stunt_cam_pos_smooth = current_vehicle.global_position + init_right * (current_vehicle.stunt_cam_side * 6.4) + init_fwd * 3.0 + Vector3(0.0, 0.4, 0.0)
	_stunt_cam_was_active = stunt_active_now

	# 1. 独特特技飞跃慢动作固定机位镜头（36 处飞跃台采用专属固定仰拍机位，其余高坡飞跃采用侧向跟随仰拍）
	if stunt_active_now:
		_stunt_orbit_prog = clampf(_stunt_orbit_prog + real_dt * 0.42, 0.0, 1.0)
		var c_pos: Vector3 = current_vehicle.global_position
		var c_fwd := Vector3(-sin(current_vehicle.rotation.y), 0.0, -cos(current_vehicle.rotation.y))
		var c_right := Vector3(cos(current_vehicle.rotation.y), 0.0, -sin(current_vehicle.rotation.y))
		var s_side: float = current_vehicle.stunt_cam_side
		if current_vehicle.usj_fixed_cam_active:
			_stunt_cam_pos_smooth = current_vehicle.usj_cam_pos
			s_side = 0.0
		else:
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
			_stunt_cam_pos_smooth = look_focus + c_right * 5.0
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

	camera.near = 0.08
	# 日常视角抬高至头顶上方 1.84m 并微偏右侧，视野通透不怼后脑勺；瞄准时切到右肩外侧 0.78m 彻底避开人物头部
	var vis_pos: Vector3 = get_visual_focus_pos()
	var is_indoors_cam: bool = (GameState.active_interior_id != "")
	var anchor: Vector3 = vis_pos + Vector3(0.0, 1.46 if is_indoors_cam else 1.84, 0.0)
	var desired_len: float = 2.45 if is_indoors_cam else 4.6
	var desired_fov: float = 68.0
	var shoulder_x: float = 0.22

	if current_vehicle != null and is_instance_valid(current_vehicle):
		var vis_vy: float = get_visual_vehicle_yaw()
		var car_fwd := Vector3(-sin(vis_vy), 0.0, -cos(vis_vy))
		var v_dom: String = current_vehicle.domain
		var side_glance_active: bool = (_vehicle_look_side != 0 and v_dom != "air")
		var side_target_yaw: float = vis_vy
		if _vehicle_look_side == -1:
			side_target_yaw = vis_vy + PI * 0.5
		elif _vehicle_look_side == 1:
			side_target_yaw = vis_vy - PI * 0.5
		elif _vehicle_look_side == 2:
			side_target_yaw = vis_vy + PI

		if side_glance_active:
			cam_yaw = side_target_yaw
			cam_pitch = -0.09
			_was_vehicle_side_looking = true
		elif _was_vehicle_side_looking:
			cam_yaw = vis_vy + (PI if current_vehicle.current_speed < -1.5 else 0.0)
			cam_pitch = -0.12
			_was_vehicle_side_looking = false

		if v_dom == "air":
			anchor = vis_pos + car_fwd * 1.1 + Vector3(0.0, 2.25, 0.0)
			var lengths_air: Array[float] = [9.8, 7.2, 7.2, 13.8]
			desired_len = lengths_air[cam_mode]
			shoulder_x = 0.0
			var air_spd_norm: float = clampf(absf(current_vehicle.current_speed) / current_vehicle.max_speed, 0.0, 1.0)
			desired_fov = 68.0 + air_spd_norm * 10.0
			if _mouse_look_idle > 1.15 and (absf(current_vehicle.current_speed) > 1.8 or absf(current_vehicle.steer_input) > 0.1):
				cam_yaw = lerp_angle(cam_yaw, vis_vy, clampf(delta * 3.0, 0.0, 1.0))
				cam_pitch = lerpf(cam_pitch, -0.18, clampf(delta * 2.6, 0.0, 1.0))
		elif v_dom == "water":
			var is_yacht: bool = (current_vehicle.visual_class == "yacht" or current_vehicle.vehicle_type in ["marquis", "rio", "reefer"])
			var boat_look_h: float = float(current_vehicle.get_meta("look_lr_behind_cam_h", 0.0)) if side_glance_active else 0.0
			anchor = vis_pos + (Vector3.ZERO if side_glance_active else car_fwd * 1.4) + Vector3(0.0, (2.55 if is_yacht else 1.65) + boat_look_h * 0.25, 0.0)
			var lengths_yacht: Array[float] = [11.8, 8.8, 8.8, 15.6]
			var lengths_spd: Array[float] = [7.8, 5.8, 5.8, 10.8]
			desired_len = lengths_yacht[cam_mode] if is_yacht else lengths_spd[cam_mode]
			shoulder_x = 0.0
			var w_spd_norm: float = clampf(absf(current_vehicle.current_speed) / current_vehicle.max_speed, 0.0, 1.0)
			desired_fov = 66.0 + w_spd_norm * 11.5
			if not side_glance_active and _mouse_look_idle > 0.95 and absf(current_vehicle.current_speed) > 1.2:
				cam_yaw = lerp_angle(cam_yaw, vis_vy + (PI if current_vehicle.current_speed < -1.5 else 0.0), clampf(delta * 3.2, 0.0, 1.0))
				cam_pitch = lerpf(cam_pitch, -0.15, clampf(delta * 3.0, 0.0, 1.0))
		else:
			var veh_high: bool = (int(GameState.user_settings.get("veh_cam_height", 1)) == 1)
			var base_car_y: float = 1.56 if veh_high else 1.28
			anchor = vis_pos + (car_fwd * 0.20 if side_glance_active else car_fwd * 1.35) + Vector3(0.0, base_car_y, 0.0)
			var lengths_car: Array[float] = [6.8, 5.1, 9.6, 15.6]
			var g_pullback: float = clampf(current_vehicle.longitudinal_g * 0.42, -0.35, 0.68)
			var cflags_car: int = GameState.active_cull_zone_flags
			var cull_car_scale: float = 0.72 if ((cflags_car & 1) != 0) else (0.76 if ((cflags_car & 4) != 0) else 1.0)
			desired_len = 5.6 if (_vehicle_look_side == -1 or _vehicle_look_side == 1) else ((lengths_car[cam_mode] + g_pullback) * cull_car_scale)
			if (cflags_car & 256) != 0:
				desired_len = minf(desired_len, 5.2)
			if (cflags_car & 1024) != 0:
				desired_len = minf(desired_len, lengths_car[0])
			if (cflags_car & 4) != 0:
				cam_pitch = clampf(cam_pitch, -0.58, 0.22)
			shoulder_x = 0.0
			var spd_norm: float = clampf(absf(current_vehicle.current_speed) / current_vehicle.max_speed, 0.0, 1.0)
			desired_fov = 65.0 if side_glance_active else (65.0 + spd_norm * 13.5)
			if not side_glance_active and cam_mode == 3:
				cam_pitch = lerpf(cam_pitch, -0.78, clampf(delta * 4.5, 0.0, 1.0))
			var classic_ctrl: bool = (int(GameState.user_settings.get("control_scheme", 0)) == 1)
			if not side_glance_active and _mouse_look_idle > (0.45 if classic_ctrl else 0.95) and absf(current_vehicle.current_speed) > 1.5:
				var vel_horiz := Vector2(current_vehicle.velocity.x, current_vehicle.velocity.z)
				var target_yaw: float = vis_vy + (PI if current_vehicle.current_speed < -1.5 else 0.0)
				if vel_horiz.length() > 4.5 and current_vehicle.current_speed > 1.0:
					var vel_yaw: float = atan2(-vel_horiz.x, -vel_horiz.y)
					target_yaw = lerp_angle(vis_vy, vel_yaw, 0.62)
				var align_rate: float = lerpf(2.8, 4.6, spd_norm) * (1.45 if classic_ctrl else 1.0)
				cam_yaw = lerp_angle(cam_yaw, target_yaw, clampf(delta * align_rate, 0.0, 1.0))
				cam_pitch = lerpf(cam_pitch, -0.78 if cam_mode == 3 else -0.12, clampf(delta * 3.2, 0.0, 1.0))
	else:
		var lengths_foot: Array[float] = [4.6, 3.2, 6.4, 11.5]
		var cflags_foot: int = GameState.active_cull_zone_flags
		var cull_foot_scale: float = 0.62 if ((cflags_foot & 1) != 0) else (0.68 if ((cflags_foot & 4) != 0) else (0.78 if ((cflags_foot & 2) != 0) else 1.0))
		desired_len = lengths_foot[cam_mode] * cull_foot_scale
		if (cflags_foot & 256) != 0:
			desired_len = minf(desired_len, 4.0)
		if (cflags_foot & 1024) != 0:
			desired_len = minf(desired_len, lengths_foot[0])
		if (cflags_foot & 2) != 0 and _mouse_look_idle > 0.85:
			cam_pitch = lerpf(cam_pitch, -0.26, clampf(delta * 2.5, 0.0, 1.0))
		if (cflags_foot & 4) != 0:
			cam_pitch = clampf(cam_pitch, -0.58, 0.22)
		var sight_now_c: String = get_active_sight_mode()
		var fp_aim_c: bool = sight_now_c in ["ring_fp", "rocket", "sniper", "laserscope", "camera"]
		if visuals != null:
			visuals.visible = not fp_aim_c
		if is_wasted:
			fp_aim_c = false
			if visuals != null:
				visuals.visible = true
			shoulder_x = 0.0
			desired_fov = 62.0
			if is_busted:
				anchor = vis_pos + Vector3(0.0, 1.50, 0.0)
				desired_len = 3.8
				cam_pitch = lerpf(cam_pitch, -0.18, clampf(real_dt * 2.4, 0.0, 1.0))
			else:
				anchor = vis_pos + Vector3(0.0, 1.35, 0.0)
				desired_len = 7.4
				cam_pitch = lerpf(cam_pitch, -0.92, clampf(real_dt * 1.85, 0.0, 1.0))
				cam_yaw += real_dt * 0.22
		elif is_drowning:
			anchor = Vector3(vis_pos.x, GameState.WATER_SURFACE_Y + 0.55, vis_pos.z)
			desired_len = 4.6
		elif fp_aim_c:
			anchor = vis_pos + Vector3(0.0, 1.56 if not is_crouching else 1.18, 0.0)
			shoulder_x = 0.0
			desired_len = 0.08
			if sight_now_c in ["sniper", "laserscope", "camera"]:
				desired_fov = sniper_zoom_fov
			elif sight_now_c == "rocket":
				desired_fov = 40.0
			else:
				desired_fov = 38.0
		elif gun_aiming:
			anchor = vis_pos + Vector3(0.0, 1.32 if is_crouching else 1.66, 0.0)
			shoulder_x = 0.62 * _shoulder_side
			if _is_aim_held():
				desired_len = 2.75
				desired_fov = 56.0
			else:
				desired_len = 3.35
				desired_fov = 63.0
		elif is_crouching:
			anchor = vis_pos + Vector3(0.0, 1.38, 0.0)
			desired_len = 3.85
			shoulder_x = 0.34 * _shoulder_side
		elif Input.is_action_pressed("sprint"):
			desired_fov = 73.0

	var snap_cam_now: bool = is_first_person_aiming() or (current_vehicle != null and _vehicle_look_side != 0)
	if current_vehicle == null and not is_drowning and not snap_cam_now and get_world_3d() != null:
		var cam_space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
		var safe_core: Vector3 = vis_pos + Vector3(0.0, 1.06 if is_crouching else 1.42, 0.0)
		var up_vec: Vector3 = anchor - safe_core
		var up_len: float = up_vec.length()
		if up_len > 0.04:
			var aq := PhysicsRayQueryParameters3D.create(safe_core, anchor + (up_vec / up_len) * 0.20, 1)
			aq.exclude = [get_rid()]
			aq.hit_back_faces = true
			var ah: Dictionary = cam_space.intersect_ray(aq)
			if not ah.is_empty():
				var avail_up: float = maxf(0.0, safe_core.distance_to(ah["position"]) - 0.22)
				anchor = safe_core + (up_vec / up_len) * minf(up_len, avail_up)
		if absf(shoulder_x) > 0.01:
			var cam_right: Vector3 = Basis(Vector3.UP, cam_yaw + _cam_recoil_yaw).x
			var sh_sgn: float = signf(shoulder_x)
			var sh_abs: float = absf(shoulder_x)
			var sq := PhysicsRayQueryParameters3D.create(anchor, anchor + cam_right * sh_sgn * (sh_abs + 0.26), 1)
			sq.exclude = [get_rid()]
			sq.hit_back_faces = true
			var sh_hit: Dictionary = cam_space.intersect_ray(sq)
			if not sh_hit.is_empty():
				shoulder_x = sh_sgn * clampf(anchor.distance_to(sh_hit["position"]) - 0.26, 0.0, sh_abs)

	if cam_yaw_pivot.global_position.distance_to(anchor) > 12.0 or snap_cam_now:
		cam_yaw_pivot.global_position = anchor
	else:
		cam_yaw_pivot.global_position = cam_yaw_pivot.global_position.lerp(anchor, 1.0 - exp(-24.0 * real_dt))
	cam_yaw_pivot.rotation = Vector3(0.0, cam_yaw + _cam_recoil_yaw, 0.0)
	cam_pitch_pivot.rotation = Vector3(clampf(cam_pitch + _cam_recoil_pitch, -1.05, 0.92), 0.0, 0.0)
	cam_pitch_pivot.position.x = shoulder_x if snap_cam_now else lerpf(cam_pitch_pivot.position.x, shoulder_x, clampf(delta * 14.0, 0.0, 1.0))
	spring_arm.spring_length = desired_len if snap_cam_now else lerpf(spring_arm.spring_length, desired_len, clampf(delta * 10.0, 0.0, 1.0))
	camera.fov = lerpf(camera.fov, desired_fov, clampf(delta * (18.0 if snap_cam_now else 8.0), 0.0, 1.0))

	if _shake_strength > 0.002:
		_shake_strength = move_toward(_shake_strength, 0.0, delta * 2.2)
		camera.h_offset = randf_range(-_shake_strength, _shake_strength) * 0.35
		camera.v_offset = randf_range(-_shake_strength, _shake_strength) * 0.35
	else:
		camera.h_offset = 0.0
		camera.v_offset = 0.0
	if GameState.drunk_sway_intensity > 0.001:
		var dt_drunk: float = float(Time.get_ticks_msec()) * 0.001
		var dw: float = clampf(GameState.drunk_sway_intensity, 0.0, 1.4)
		camera.rotation = Vector3(sin(dt_drunk * 1.95) * 0.035 * dw, cos(dt_drunk * 1.45) * 0.030 * dw, sin(dt_drunk * 2.40) * 0.135 * dw)
	elif not GameState.cutscene_cam_active:
		camera.rotation = Vector3.ZERO


func _push_prone_from_wall(delta: float) -> void:
	if visuals == null or not is_instance_valid(visuals):
		return
	var space_p: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var orig_p: Vector3 = global_position + Vector3(0.0, 0.36, 0.0)
	var axis_p: Vector3 = Basis(Vector3.UP, visuals.rotation.y).z.normalized()
	for sgn: float in [1.0, -1.0]:
		var dir_p: Vector3 = axis_p * sgn
		var pq := PhysicsRayQueryParameters3D.create(orig_p, orig_p + dir_p * 0.92, 1)
		pq.exclude = [get_rid()]
		var ph: Dictionary = space_p.intersect_ray(pq)
		if not ph.is_empty():
			var pen: float = 0.92 - orig_p.distance_to(ph["position"])
			if pen > 0.01:
				velocity -= dir_p * minf(pen * 12.0, 3.4) * clampf(delta * 18.0, 0.15, 1.0)


func add_camera_shake(amount: float) -> void:
	if not bool(GameState.user_settings.get("screen_shake", true)):
		return
	_shake_strength = clampf(_shake_strength + amount, 0.0, 1.2)


func apply_vehicle_hit(_from_pos: Vector3, veh_vel: Vector3, _attacker: Node) -> void:
	if current_vehicle != null or is_wasted or _exit_vehicle_grace > 0.0:
		return
	var v_spd: float = veh_vel.length()
	if v_spd < 1.5:
		return
	_exit_vehicle_grace = 1.05
	velocity += Vector3(veh_vel.x * 0.48, clampf(v_spd * 0.35, 2.2, 5.4), veh_vel.z * 0.48)
	if v_spd >= 4.2 and visuals != null and is_instance_valid(visuals):
		_player_knockdown_timer = 1.45
		visuals.start_knockdown(velocity, 1.45, randi(), false)
	var bump_dmg: float = clampf(4.0 + (v_spd - 1.5) * 1.65, 4.0, 42.0)
	apply_damage(bump_dmg, global_position + Vector3(0.0, 0.9, 0.0), null)


func apply_damage(amount: float, _hit_pos: Vector3, _attacker: Node = null, bypass_armor: bool = false) -> void:
	if is_wasted:
		return
	var remain: float = amount
	if not bypass_armor and armor > 0.0:
		var absorbed: float = minf(armor, remain)
		armor -= absorbed
		remain -= absorbed
	hp = maxf(0.0, hp - remain)
	add_camera_shake(0.22)
	if hp > 0.0:
		AudioManager.play_tommy_voice("pain_high" if amount >= 28.0 else "pain_low", false, 0.85)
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


func trigger_suicide() -> void:
	if is_wasted or is_busted:
		return
	hp = 0.0
	_trigger_wasted()


func _trigger_wasted() -> void:
	if is_wasted:
		return
	cancel_boarding_vehicle()
	is_wasted = true
	is_busted = false
	_fp_aim_elapsed = 0.0
	_camera_shutter_flash = 0.0
	_throw_charging = false
	_throw_charge_time = 0.0
	_vehicle_look_side = 0
	_was_vehicle_side_looking = false
	is_reloading = false
	reload_timer = 0.0
	_delayed_reload_timer = 0.0
	_aim_hold_timer = 0.0
	_melee_combo = 0
	_melee_combo_reset = 0.0
	is_crouching = false
	_wasted_duration = 3.4
	_wasted_timer = _wasted_duration
	_wasted_prior_wanted = GameState.wanted_level
	_player_knockdown_timer = 0.0
	GameState.set_stunt_slowmo(false)
	if current_vehicle != null:
		exit_current_vehicle()
	if visuals != null and is_instance_valid(visuals):
		visuals.visible = true
		visuals.start_ragdoll(velocity + Vector3(0.0, 1.5, 0.0), randi())
	AudioManager.update_vehicle_engine(false, 0.0, 0.0)
	AudioManager.play_tommy_voice("death", true)


func _confiscate_weapons_to_unarmed() -> void:
	for i: int in range(owned_weapons.size()):
		owned_weapons[i] = (i == 0)
	for i: int in range(clip_ammo.size()):
		clip_ammo[i] = 0
	for i: int in range(reserve_ammo.size()):
		reserve_ammo[i] = 0
	_equip_weapon(0)


func _respawn_at_clinic() -> void:
	var was_busted: bool = is_busted
	var prior_stars: int = _wasted_prior_wanted
	if current_vehicle != null:
		exit_current_vehicle()
	var failed_for_retry_taxi: bool = false
	if GameState.mission_manager != null and is_instance_valid(GameState.mission_manager):
		if String(GameState.mission_manager.get("active_id")) != "":
			failed_for_retry_taxi = true
			if GameState.mission_manager.has_method("record_failed_mission_for_retry_taxi"):
				GameState.mission_manager.call("record_failed_mission_for_retry_taxi")
			if GameState.mission_manager.has_method("_fail_mission"):
				GameState.mission_manager.call("_fail_mission", "汤米失去行动能力，任务失败")
		elif GameState.mission_manager.has_method("has_pending_retry_taxi") and bool(GameState.mission_manager.call("has_pending_retry_taxi")):
			failed_for_retry_taxi = true
		if String(GameState.mission_manager.get("_side_job_type")) != "" and GameState.mission_manager.has_method("stop_vehicle_side_job"):
			GameState.mission_manager.call("stop_vehicle_side_job", false)
	AudioManager.flush_world_audio_for_respawn()
	is_wasted = false
	is_busted = false
	is_reloading = false
	reload_timer = 0.0
	_delayed_reload_timer = 0.0
	_aim_hold_timer = 0.0
	fire_cooldown = 0.0
	_melee_combo = 0
	_melee_combo_reset = 0.0
	_player_knockdown_timer = 0.0
	_shake_strength = 0.0
	_cam_recoil_pitch = 0.0
	_cam_recoil_yaw = 0.0
	_turn_bank = 0.0
	_pivot_brake_timer = 0.0
	_respawn_fade_timer = 0.95
	sync_completion_perks()
	hp = max_hp
	armor = 0.0
	stamina = 100.0
	_sprint_exhausted = false
	_reset_locomotion_state()
	is_crouching = false
	var prof: Dictionary = GameState.get_active_profile()
	prof["hp"] = max_hp
	prof["armor"] = 0.0
	GameState.apply_hospital_or_busted_fee(was_busted, prior_stars)
	GameState.clear_wanted(false)
	GameState.clear_subtitle()
	_confiscate_weapons_to_unarmed()
	if visuals != null and is_instance_valid(visuals):
		visuals.visible = true
		visuals.stop_ragdoll_and_knockdown()
	var best_h: Dictionary = GameState.pick_nearest_respawn_site(global_position, was_busted)
	var respawn_yaw: float = float(best_h["yaw"]) if best_h.has("yaw") else NAN
	teleport_to_world_pos(best_h["pos"], respawn_yaw)
	if GameState.spawner != null and is_instance_valid(GameState.spawner) and GameState.spawner.has_method("reset_world_for_respawn"):
		GameState.spawner.call("reset_world_for_respawn", global_position)
	if failed_for_retry_taxi and GameState.mission_manager != null and is_instance_valid(GameState.mission_manager) and GameState.mission_manager.has_method("spawn_hospital_retry_taxi"):
		var taxi_yaw: float = 0.0 if is_nan(respawn_yaw) else respawn_yaw
		GameState.mission_manager.call("spawn_hospital_retry_taxi", global_position, taxi_yaw)
	AudioManager.flush_world_audio_for_respawn()
	if was_busted:
		AudioManager.play_busted_release_bark()
	_refresh_carried_visuals()


func teleport_to_world_pos(target_pos: Vector3, target_yaw: float = NAN, preserve_interior: bool = false) -> void:
	if GameState.use_real_vc_world and GameState.city_root is ViceCityWorld:
		var vc_w := GameState.city_root as ViceCityWorld
		if not preserve_interior and GameState.active_interior_id != "":
			vc_w.set_active_interior("")
		vc_w.force_load_around(target_pos, 180.0)
	is_drowning = false
	is_swimming = false
	is_crouching = false
	velocity = Vector3.ZERO
	rotation = Vector3.ZERO
	_was_on_floor = false
	_prev_vert_vel = 0.0
	_turn_bank = 0.0
	_pivot_brake_timer = 0.0
	_focus_interp_ready = false
	var snapped_pos: Vector3 = target_pos
	var w3d: World3D = get_world_3d()
	if w3d != null:
		var sp: PhysicsDirectSpaceState3D = w3d.direct_space_state
		var rq := PhysicsRayQueryParameters3D.create(
			target_pos + Vector3(0.0, 1.35, 0.0),
			target_pos + Vector3(0.0, -4.0, 0.0),
			1
		)
		var rhit: Dictionary = sp.intersect_ray(rq)
		if not rhit.is_empty() and Vector3(rhit["normal"]).y >= 0.65:
			snapped_pos.y = float(rhit["position"].y) + 0.08
	global_position = snapped_pos
	if not is_nan(target_yaw):
		cam_yaw = target_yaw
		cam_pitch = -0.12
		_cam_recoil_pitch = 0.0
		_cam_recoil_yaw = 0.0
		if visuals != null and is_instance_valid(visuals):
			visuals.rotation = Vector3(0.0, target_yaw, 0.0)
	if cam_yaw_pivot != null and is_instance_valid(cam_yaw_pivot):
		cam_yaw_pivot.global_position = global_position + Vector3(0.0, 1.84, 0.0)
		cam_yaw_pivot.rotation = Vector3(0.0, cam_yaw, 0.0)
	if cam_pitch_pivot != null and is_instance_valid(cam_pitch_pivot):
		cam_pitch_pivot.rotation = Vector3(cam_pitch, 0.0, 0.0)
		cam_pitch_pivot.position.x = 0.22
	if spring_arm != null and is_instance_valid(spring_arm):
		spring_arm.spring_length = 4.6
	if camera != null and is_instance_valid(camera):
		camera.rotation = Vector3.ZERO


func _recover_from_under_map() -> void:
	is_drowning = false
	is_swimming = false
	velocity = Vector3.ZERO
	if GameState.use_real_vc_world and GameState.city_root is ViceCityWorld:
		global_position = (GameState.city_root as ViceCityWorld).find_safe_surface_pos(global_position, false)
	else:
		var w3d: World3D = get_world_3d()
		if w3d != null:
			var rq := PhysicsRayQueryParameters3D.create(
				Vector3(global_position.x, 16.0, global_position.z),
				Vector3(global_position.x, -1.5, global_position.z),
				1
			)
			var rhit: Dictionary = w3d.direct_space_state.intersect_ray(rq)
			if not rhit.is_empty():
				global_position.y = float(rhit["position"].y) + 0.12
				return
		global_position.y = 0.30


func trigger_busted() -> void:
	if is_wasted:
		return
	cancel_boarding_vehicle()
	_wasted_prior_wanted = maxi(1, GameState.wanted_level)
	is_wasted = true
	is_busted = true
	is_reloading = false
	reload_timer = 0.0
	_delayed_reload_timer = 0.0
	_aim_hold_timer = 0.0
	_melee_combo = 0
	_melee_combo_reset = 0.0
	is_crouching = false
	_wasted_duration = 3.2
	_wasted_timer = _wasted_duration
	GameState.set_stunt_slowmo(false)
	if current_vehicle != null:
		exit_current_vehicle()
	AudioManager.update_vehicle_engine(false, 0.0, 0.0)
	AudioManager.play_sfx("phone", -4.0, 0.65)
	GameState.clear_wanted(false)
	velocity = Vector3.ZERO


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
	var ray_r: Dictionary = get_aim_ray()
	for ib: Node3D in GameState.interior_buildings:
		if ib != null and is_instance_valid(ib) and ib.has_method("on_player_aim_check"):
			ib.call("on_player_aim_check", global_position, ray_r["origin"], ray_r["dir"])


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
	if _swim_foam_sphere_mesh == null:
		_swim_foam_sphere_mesh = SphereMesh.new()
		_swim_foam_sphere_mesh.radius = 0.11
		_swim_foam_sphere_mesh.height = 0.05
	foam.mesh = _swim_foam_sphere_mesh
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

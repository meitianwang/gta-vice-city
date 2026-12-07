extends CharacterBody3D
class_name VehicleActor
## 1986 罪恶都市全系 79 款陆海空载具物理演员：数据驱动动力/驱动形式/悬挂、全地形轮胎附着力、多级机损起火与特种载具功能

const GEAR_RATIOS: Array[float] = [0.18, 0.34, 0.51, 0.68, 0.85, 1.04]
const WATER_LEVEL_Y: float = -0.26

const ARCHETYPES: Dictionary = VehicleCatalog.VEHICLES

var vehicle_type: String = "infernus"
var domain: String = "land" # land, water, air
var visual_class: String = "supercar"
var drive_type: String = "R" # R / F / 4
var vehicle_mass: float = 1600.0
var has_siren: bool = false
var _water_cannon_cd: float = 0.0
var _wheelie_pitch: float = 0.0
var display_name: String = "Infernus 地狱火"
var ai_mode: String = "TRAFFIC" # PARKED, TRAFFIC, POLICE_PURSUIT, CONVOY, MARINE_CRUISE, PLAYER
var has_ai_driver: bool = true
var driver_player: CharacterBody3D = null
var mission_tag: String = ""

var max_speed: float = 54.0
var accel_rate: float = 8.6
var brake_rate: float = 19.0
var wheelbase: float = 2.70
var max_lat_g: float = 12.5
var normal_grip: float = 9.5
var drift_grip: float = 1.75
var roll_factor: float = 0.09
var max_hp: float = 1000.0
var hp: float = 1000.0
var collision_damage_mult: float = 0.50
var is_destroyed: bool = false
var is_police: bool = false
var fuel_pct: float = 100.0
var front_crumple: float = 0.0
var dmg_front: float = 0.0
var dmg_rear: float = 0.0
var dmg_left: float = 0.0
var dmg_right: float = 0.0
var headlight_broken: Array[bool] = [false, false]
var _headlight_flicker_phase: float = 0.0
var _impact_pitch: float = 0.0
var _impact_roll: float = 0.0
var _impact_pitch_vel: float = 0.0
var _impact_roll_vel: float = 0.0
var _scrape_fx_cd: float = 0.0
var _engine_spark_cd: float = 0.0
var _engine_sputter_timer: float = 0.0
var _wreck_smoke_timer: float = 0.0
var _damage_fx_root: Node3D = null
var _windshield_crack_mi: MeshInstance3D = null
var _windshield_crack_mat: StandardMaterial3D = null
var _hood_scorch_mi: MeshInstance3D = null
var _hood_scorch_mat: StandardMaterial3D = null
var _bumper_sag_mi: MeshInstance3D = null
var _bumper_sag_mat: StandardMaterial3D = null
var _last_applied_dmg_tier: float = -1.0
var _body_paint_base_rough: float = 0.13
var _body_paint_base_metal: float = 0.78
static var _cracked_glass_tex: Texture2D = null
static var _scorch_scuff_tex: Texture2D = null


static func clear_cache() -> void:
	_cracked_glass_tex = null
	_scorch_scuff_tex = null
	_soft_mist_tex = null
var trunk_open: bool = false
var _door_l_timer: float = 0.0
var _door_r_timer: float = 0.0
var _carjack_ejected: bool = false
var door_left_pivot: Node3D = null
var door_right_pivot: Node3D = null
var trunk_pivot: Node3D = null
var trunk_bay: Node3D = null
var hood_pivot: Node3D = null
var turret_pivot: Node3D = null
var cannon_muzzle: Marker3D = null
var _cannon_cd: float = 0.0
var _ai_obs_dist: float = 999.0
var _ai_wall_close: bool = false
var _ai_obs_ready: bool = false

var paint_color: Color = Color(1.0, 0.22, 0.62)
var current_speed: float = 0.0
var steer_input: float = 0.0
var current_gear: int = 1
var engine_rpm: float = 0.25
var rotor_rpm: float = 0.0
var longitudinal_g: float = 0.0
var lateral_g: float = 0.0
var is_braking: bool = false

var visual_root: Node3D = null
var body_paint_mat: StandardMaterial3D = null
var head_light_mat: StandardMaterial3D = null
var blinker_mat: StandardMaterial3D = null
var tail_light_mat: StandardMaterial3D = null
var siren_left_mat: StandardMaterial3D = null
var siren_right_mat: StandardMaterial3D = null
var fl_pivot: Node3D = null
var fr_pivot: Node3D = null
var main_rotor_pivot: Node3D = null
var tail_rotor_pivot: Node3D = null
var rotor_blur_mat: StandardMaterial3D = null
var prop_pivots: Array[Node3D] = []
var rudder_pivots: Array[Node3D] = []
var wheel_meshes: Array[MeshInstance3D] = []
var wheel_spin_pivots: Array[Node3D] = []
var headlight_spots: Array[SpotLight3D] = []
var headlight_cones: Array[MeshInstance3D] = []
var tail_omni: OmniLight3D = null
var underglow_omni: OmniLight3D = null
var underglow_mat: StandardMaterial3D = null
var siren_omni: OmniLight3D = null
var glass_mesh_inst: Node3D = null
var glb_paint_mats: Array[StandardMaterial3D] = []
var glb_all_mats: Array[Dictionary] = []
var cockpit_root: Node3D = null
var steering_wheel_pivot: Node3D = null
var driver_hands_node: Node3D = null
var rpm_bar_mesh: MeshInstance3D = null
var center_screen_mat: StandardMaterial3D = null
var cockpit_eye_local: Vector3 = Vector3(-0.37, 1.04, 0.05)

var searchlight_gimbal: Node3D = null
var searchlight_spot: SpotLight3D = null
var searchlight_beam_pivot: Node3D = null
var searchlight_beam_mat: StandardMaterial3D = null
var searchlight_ground_disc: MeshInstance3D = null
var searchlight_disc_mat: StandardMaterial3D = null
var searchlight_active: bool = false
var searchlight_locked_on_player: bool = false
var searchlight_ground_pos: Vector3 = Vector3.ZERO
var _searchlight_aim_world: Vector3 = Vector3.ZERO
var _heli_orbit_angle: float = 0.0
var _heli_orbit_dir: float = 1.0
var _heli_burst_cd: float = 1.5

var wheel_spray_emitters: Array[CPUParticles3D] = []
var _puddle_splash_cd: float = 0.0

var _smoke_timer: float = 0.0
var _siren_phase: float = 0.0
var _air_time: float = 0.0
var _turn_cooldown: float = 0.0
var _stuck_timer: float = 0.0
var _convoy_dir: float = 1.0
var _reverse_delay: float = 0.0
var _shift_cut_timer: float = 0.0
var _wave_phase: float = 0.0
var _heli_gun_cd: float = 0.0
var _heli_rocket_cd: float = 0.0
var _gun_side_toggle: float = 1.0
var is_submerged: bool = false
var cop_crew: int = 0
var preferred_lane_offset: float = 2.45
var _last_turned_junction: Vector2 = Vector2(99999.0, 99999.0)

# 撞车刮擦事故响应与双闪警示灯状态
var _collision_fx_cd: float = 0.0
var _incident_triggered: bool = false
var _incident_exit_delay: float = 0.0
var _incident_impact_spd: float = 0.0
var _incident_from_attack: bool = false
var _hazard_timer: float = 0.0
var _hazard_phase: float = 0.0
var driver_personality: String = "auto" # auto, argue, call_police
var radio_station_idx: int = 0

# 车内第一人称单手探窗射击状态 (-1 = 左手探窗射击+右手单手握盘, 1 = 右侧射击+左手单手握盘, 0 = 双手握盘)
var fp_drive_by_side: int = 0

# 高架特技飞跃坡道发射物理与慢动作镜头追踪状态
var is_stunt_jumping: bool = false
var _stunt_reward_pending: bool = false
var stunt_cam_side: float = 1.0
var _ground_slope_pitch: float = 0.0
var _recent_ramp_vy: float = 0.0
var _recent_ramp_timer: float = 0.0
var _was_on_floor_prev: bool = true
var _jump_start_pos: Vector3 = Vector3.ZERO
var _jump_peak_y: float = 0.0
var _stunt_real_elapsed: float = 0.0
var _landing_jounce: float = 0.0

# 四轮独立爆胎物理（0=左前, 1=右前, 2=左后, 3=右后）、钢圈倾斜塌陷与飞溅火星发射器
const WHEEL_LABELS: Array[String] = ["左前轮", "右前轮", "左后轮", "右后轮"]
var tire_blown: Array[bool] = [false, false, false, false]
var rim_spark_emitters: Array[CPUParticles3D] = []
var rim_spark_light: OmniLight3D = null
var _rim_grind_phase: float = 0.0
var _rim_streak_cd: float = 0.0
var _spike_banner_cd: float = 0.0
var _light_update_cd: float = 0.0
var _parked_settle_frames: int = 0
var _ai_driver_visuals: CharacterVisuals = null
var _ai_driver_seed: int = 0
var _ai_driver_role: String = "civ"
var _ai_driver_anim_cd: float = 0.0
var is_on_fire: bool = false
var _fire_countdown: float = 0.0
var _fire_fx_cd: float = 0.0
var _flip_timer: float = 0.0
var _fire_light: OmniLight3D = null
var _fire_attacker: Node = null
var _ped_thud_cd: float = 0.0
var _panic_timer: float = 0.0
var _blocked_horn_timer: float = 0.0
var _blocked_horn_cd: float = 0.0
var _turn_target_yaw: float = 0.0
var _turning_active: bool = false
var _turn_target_axis: String = ""
var _turn_target_coord: float = 0.0
var _cop_reverse_timer: float = 0.0
var _cop_reverse_steer: float = 0.0
var _cop_siren_yield_cd: float = 0.0
var _cop_ram_side: float = 1.0
var _vc_nav_cur: int = -1
var _vc_nav_next: int = -1
var _vc_nav_lanes: int = 1
var _vc_nav_median: float = 0.0
var _vc_nav_cross: int = 0
var _vc_nav_lane_idx: int = 0
var _vc_reverse_timer: float = 0.0
var _vc_reverse_steer: float = 0.0


func bind_vc_road_link(cur_id: int, next_id: int, lanes_f: int, median_h: float, cross_flag: int, lane_i: int) -> void:
	_vc_nav_cur = cur_id
	_vc_nav_next = next_id
	_vc_nav_lanes = maxi(1, lanes_f)
	_vc_nav_median = median_h
	_vc_nav_cross = cross_flag
	_vc_nav_lane_idx = clampi(lane_i, 0, _vc_nav_lanes - 1)


func setup_vehicle(arch_id: String, color_override: Color = Color(0, 0, 0, 0), mode: String = "TRAFFIC") -> void:
	vehicle_type = VehicleCatalog.resolve_id(arch_id)
	var cfg: Dictionary = VehicleCatalog.get_spec(vehicle_type)
	domain = String(cfg["domain"])
	visual_class = String(cfg.get("visual_class", "sedan"))
	drive_type = String(cfg.get("drive_type", "R"))
	vehicle_mass = float(cfg.get("mass", 1500.0))
	has_siren = bool(cfg.get("has_siren", false))
	display_name = String(cfg["name"])
	max_speed = float(cfg["max_speed"])
	accel_rate = float(cfg["accel"])
	brake_rate = float(cfg["brake"])
	wheelbase = float(cfg["wheelbase"])
	max_lat_g = float(cfg["max_lat_g"])
	normal_grip = float(cfg["grip"])
	drift_grip = float(cfg["drift_grip"])
	roll_factor = float(cfg["roll_factor"])
	max_hp = float(cfg["max_hp"])
	hp = max_hp
	collision_damage_mult = float(cfg.get("damage_mult", 0.50))
	ai_mode = mode
	has_ai_driver = (mode != "PARKED" and mode != "POLICE_ROADBLOCK")
	is_submerged = false
	is_police = (visual_class in ["police", "vice_police", "swat_van", "fbi_suv", "fbi_car", "police_heli", "police_boat", "military_truck", "tank"]) or (mode in ["POLICE_PURSUIT", "POLICE_ROADBLOCK", "POLICE_HELI", "POLICE_MARINE"])
	_ai_driver_seed = randi_range(1000, 999999)
	_ai_driver_role = "police" if is_police else ("gang" if mode == "CONVOY" else "civ")
	fuel_pct = randf_range(72.0, 100.0) if mode != "PLAYER" else 100.0
	front_crumple = 0.0
	trunk_open = false
	_carjack_ejected = false
	cop_crew = 2 if (mode == "POLICE_PURSUIT" or (is_police and mode == "TRAFFIC")) else (1 if mode == "POLICE_ROADBLOCK" else 0)
	tire_blown = [false, false, false, false]
	if mode == "POLICE_HELI" or visual_class == "police_heli":
		add_to_group("police_helicopters")
	if mode == "POLICE_HELI":
		rotor_rpm = 1.0
		engine_rpm = 1.0
		_heli_orbit_angle = randf() * TAU
		_heli_orbit_dir = 1.0 if (randi() % 2 == 0) else -1.0
	_cop_ram_side = 1.0 if (randi() % 2 == 0) else -1.0
	preferred_lane_offset = 2.45 if (randi() % 2 == 0) else 7.15
	_wave_phase = randf() * TAU
	radio_station_idx = randi() % maxi(1, GameState.RADIO_STATIONS.size())

	if color_override.a > 0.01:
		paint_color = color_override
	else:
		paint_color = VehicleCatalog.pick_authentic_color(vehicle_type, _ai_driver_seed)

	collision_layer = 4
	collision_mask = (1 | 2 | 4 | 8) if domain != "land" else (1 | 2 | 4 | 8 | 16)
	floor_max_angle = deg_to_rad(46.0)
	floor_snap_length = 0.0 if domain != "land" else 0.32
	safe_margin = 0.06
	add_to_group("vehicles")
	add_to_group("damageable")

	_build_collision_and_model(cfg)


func _pick_default_color(vtype: String) -> Color:
	if vtype in ["vcpd_cruiser", "vcpd_heli"]:
		return Color(0.95, 0.97, 1.0)
	if vtype == "buzzard_heli":
		return Color(0.14, 0.16, 0.20)
	if vtype == "luxury_yacht":
		return Color(0.06, 0.88, 0.92)
	if vtype == "rhino_tank":
		return Color(0.28, 0.34, 0.22)
	if vtype == "faggio":
		return Color(0.54, 0.92, 0.86)
	if vtype == "pcj_600":
		return Color(0.96, 0.16, 0.28)
	if vtype == "swamp_airboat":
		return Color(0.28, 0.42, 0.24)
	var palette: Array[Color] = [
		Color(1.0, 0.18, 0.58),
		Color(0.06, 0.92, 0.86),
		Color(1.0, 0.72, 0.14),
		Color(0.96, 0.96, 0.98),
		Color(0.54, 0.24, 0.98),
		Color(1.0, 0.34, 0.22),
		Color(0.14, 0.62, 1.0)
	]
	return palette[randi() % palette.size()]


func _build_collision_and_model(cfg: Dictionary) -> void:
	for c: Node in get_children():
		c.queue_free()
	wheel_meshes.clear()
	prop_pivots.clear()
	headlight_spots.clear()
	headlight_cones.clear()
	wheel_spray_emitters.clear()
	rim_spark_emitters.clear()

	var sz: Vector3 = cfg["size"]
	var vc_rig: Dictionary = CarMeshBuilder.get_vc_vehicle_rig(vehicle_type)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	if domain == "water":
		bs.size = Vector3(sz.x * 0.88, sz.y * 0.85, sz.z * 0.90)
		cs.position = Vector3(0.0, sz.y * 0.45 + 0.15, 0.0)
	elif domain == "air":
		bs.size = Vector3(sz.x * 0.96, sz.y * 0.88, sz.z * 0.82)
		cs.position = Vector3(0.0, sz.y * 0.44 + 0.06, -0.15)
	elif vc_rig.has("col_bounds") and vc_rig["col_bounds"] != null:
		var cb: Dictionary = vc_rig["col_bounds"] as Dictionary
		var cb_min: Array = cb["min"] as Array
		var cb_max: Array = cb["max"] as Array
		var cw: float = maxf(0.55, float(cb_max[0]) - float(cb_min[0]) - 0.08)
		var cl: float = maxf(1.40, float(cb_max[2]) - float(cb_min[2]) - 0.10)
		var w_r: float = float(vc_rig.get("wheel_r", 0.35))
		var socks: Dictionary = vc_rig.get("sockets", {}) as Dictionary if vc_rig.has("sockets") else {}
		var lift_y: float = w_r + 0.28
		if socks.has("wheel_lf"):
			lift_y = w_r - float((socks["wheel_lf"] as Array)[1])
		var bottom_y: float = maxf(0.22, w_r * 0.68)
		var top_y: float = maxf(bottom_y + 0.65, float(cb_max[1]) + lift_y)
		bs.size = Vector3(cw, top_y - bottom_y, cl)
		cs.position = Vector3(
			(float(cb_min[0]) + float(cb_max[0])) * 0.5,
			(bottom_y + top_y) * 0.5,
			(float(cb_min[2]) + float(cb_max[2])) * 0.5
		)
	else:
		bs.size = Vector3(sz.x, sz.y, sz.z)
		cs.position = Vector3(0.0, maxf(0.24, sz.y * 0.5 + 0.16), 0.0)
	cs.shape = bs
	add_child(cs)

	visual_root = Node3D.new()
	visual_root.name = "VisualChassis"
	add_child(visual_root)

	body_paint_mat = StandardMaterial3D.new()
	tail_light_mat = _mat(Color(0.96, 0.10, 0.18), 0.16, 0.0, Color(1.0, 0.10, 0.18), 2.4)

	var built: Dictionary = CarMeshBuilder.build_vehicle_visuals(
		visual_root,
		vehicle_type,
		sz,
		body_paint_mat,
		tail_light_mat,
		paint_color,
		bool(cfg["underglow"])
	)
	fl_pivot = built["fl_pivot"]
	fr_pivot = built["fr_pivot"]
	siren_left_mat = built["siren_left_mat"]
	siren_right_mat = built["siren_right_mat"]
	main_rotor_pivot = built["main_rotor"]
	tail_rotor_pivot = built["tail_rotor"]
	rotor_blur_mat = built["rotor_blur_mat"]
	for wm: MeshInstance3D in built["wheels"]:
		wheel_meshes.append(wm)
	wheel_spin_pivots.clear()
	for wsp: Node3D in built.get("wheel_spin_pivots", []):
		wheel_spin_pivots.append(wsp)
	for pp: Node3D in built["prop_pivots"]:
		prop_pivots.append(pp)
	rudder_pivots.clear()
	for rp: Node3D in built.get("rudder_pivots", []):
		rudder_pivots.append(rp)
	head_light_mat = built.get("head_mat", null)
	blinker_mat = built.get("blinker_mat", null)
	tail_omni = built.get("tail_omni", null)
	underglow_omni = built.get("underglow_omni", null)
	underglow_mat = built.get("underglow_mat", null)
	siren_omni = built.get("siren_omni", null)
	glass_mesh_inst = built.get("glass_inst", null)
	glb_paint_mats.clear()
	for pm: StandardMaterial3D in built.get("glb_paint_mats", []):
		glb_paint_mats.append(pm)
	glb_all_mats.clear()
	for am: Dictionary in built.get("glb_all_mats", []):
		glb_all_mats.append(am)
	if body_paint_mat != null:
		_body_paint_base_rough = body_paint_mat.roughness
		_body_paint_base_metal = body_paint_mat.metallic
	dmg_front = 0.0
	dmg_rear = 0.0
	dmg_left = 0.0
	dmg_right = 0.0
	headlight_broken = [false, false]
	_damage_fx_root = null
	_windshield_crack_mi = null
	_windshield_crack_mat = null
	_hood_scorch_mi = null
	_hood_scorch_mat = null
	_bumper_sag_mi = null
	_bumper_sag_mat = null
	_last_applied_dmg_tier = -1.0
	cockpit_root = built.get("cockpit_root", null)
	steering_wheel_pivot = built.get("steering_wheel_pivot", null)
	driver_hands_node = built.get("driver_hands", null)
	rpm_bar_mesh = built.get("rpm_bar_mesh", null)
	turret_pivot = built.get("turret_pivot", null)
	cannon_muzzle = built.get("cannon_muzzle", null)
	center_screen_mat = built.get("center_screen_mat", null)
	cockpit_eye_local = built.get("cockpit_eye", Vector3(0.0, 1.15, 0.0))
	searchlight_gimbal = built.get("searchlight_gimbal", null)
	searchlight_spot = built.get("searchlight_spot", null)
	searchlight_beam_pivot = built.get("searchlight_beam_pivot", null)
	searchlight_beam_mat = built.get("searchlight_beam_mat", null)
	searchlight_ground_disc = built.get("searchlight_ground_disc", null)
	searchlight_disc_mat = built.get("searchlight_disc_mat", null)
	door_left_pivot = built.get("door_left_pivot", null)
	door_right_pivot = built.get("door_right_pivot", null)
	trunk_pivot = built.get("trunk_pivot", null)
	trunk_bay = built.get("trunk_bay", null)
	hood_pivot = built.get("hood_pivot", null)
	for hs: SpotLight3D in built.get("headlight_spots", []):
		headlight_spots.append(hs)
	for hc: MeshInstance3D in built.get("headlight_cones", []):
		headlight_cones.append(hc)
	if domain == "land":
		_setup_wheel_water_spray(sz)
		_setup_rim_spark_emitters(sz)
	var vis_dist: float = 320.0 if (domain == "air" or vehicle_type == "luxury_yacht") else 185.0
	AssetLibrary.apply_visibility_range(visual_root, vis_dist)
	_light_update_cd = randf_range(0.0, 0.22)
	_ai_driver_visuals = null
	_sync_ai_driver_visual()


func _physics_process(delta: float) -> void:
	_wave_phase += delta * 2.4
	if _heli_gun_cd > 0.0:
		_heli_gun_cd -= delta
	if _heli_rocket_cd > 0.0:
		_heli_rocket_cd -= delta
	if _collision_fx_cd > 0.0:
		_collision_fx_cd -= delta
	if _puddle_splash_cd > 0.0:
		_puddle_splash_cd -= delta
	if _rim_streak_cd > 0.0:
		_rim_streak_cd -= delta
	if _spike_banner_cd > 0.0:
		_spike_banner_cd -= delta
	if _hazard_timer > 0.0:
		_hazard_timer = maxf(0.0, _hazard_timer - delta)
		_hazard_phase += delta * 14.0
	if _door_l_timer > 0.0:
		_door_l_timer = maxf(0.0, _door_l_timer - delta)
	if _door_r_timer > 0.0:
		_door_r_timer = maxf(0.0, _door_r_timer - delta)
	if _ped_thud_cd > 0.0:
		_ped_thud_cd -= delta
	if _scrape_fx_cd > 0.0:
		_scrape_fx_cd -= delta
	if _engine_spark_cd > 0.0:
		_engine_spark_cd -= delta
	if _engine_sputter_timer > 0.0:
		_engine_sputter_timer -= delta
	_headlight_flicker_phase += delta * 26.0
	_step_impact_springs(delta)
	_animate_articulated_panels(delta)
	_update_vehicle_fire_state(delta)
	if not is_destroyed and driver_player != null and is_instance_valid(driver_player) and absf(current_speed) > 1.0:
		fuel_pct = maxf(0.0, fuel_pct - delta * (0.06 + clampf(absf(current_speed) / max_speed, 0.0, 1.0) * 0.14))

	if is_submerged and domain == "land":
		current_speed = move_toward(current_speed, 0.0, delta * 18.0)
		velocity.x = move_toward(velocity.x, 0.0, delta * 9.0)
		velocity.z = move_toward(velocity.z, 0.0, delta * 9.0)
		if not is_on_floor():
			velocity.y = move_toward(velocity.y, -2.8, delta * 7.5)
			if visual_root != null:
				visual_root.rotation.x = lerpf(visual_root.rotation.x, -0.26, clampf(delta * 2.2, 0.0, 1.0))
		else:
			velocity.y = -0.5
			if visual_root != null:
				visual_root.rotation.x = lerpf(visual_root.rotation.x, -0.08, clampf(delta * 2.5, 0.0, 1.0))
		_smoke_timer -= delta
		if _smoke_timer <= 0.0 and global_position.y > -6.8:
			_smoke_timer = 0.34
			_spawn_puff(
				Vector3(global_position.x + randf_range(-0.5, 0.5), minf(-0.38, global_position.y + 0.9), global_position.z + randf_range(-0.7, 0.7)),
				Color(0.86, 0.97, 1.0, 0.28),
				0.24
			)
		move_and_slide()
		if GameState.player != null and is_instance_valid(GameState.player) and global_position.distance_to(GameState.player.global_position) > 95.0:
			queue_free()
		return

	if is_destroyed:
		var ground_drag: float = 11.5 if is_on_floor() else 1.8
		velocity.x = move_toward(velocity.x, 0.0, delta * ground_drag)
		velocity.z = move_toward(velocity.z, 0.0, delta * ground_drag)
		current_speed = move_toward(current_speed, 0.0, delta * ground_drag)
		if domain == "water":
			global_position.y = lerpf(global_position.y, WATER_LEVEL_Y - 0.38, delta * 1.8)
			velocity.y = 0.0
		elif not is_on_floor():
			velocity.y -= 22.0 * delta
		else:
			velocity.y = -0.8
		if visual_root != null:
			visual_root.rotation.x = lerpf(visual_root.rotation.x, _impact_pitch - 0.035, clampf(delta * 5.0, 0.0, 1.0))
			visual_root.rotation.z = lerpf(visual_root.rotation.z, _impact_roll + 0.025, clampf(delta * 5.0, 0.0, 1.0))
		if _wreck_smoke_timer > 0.0:
			_wreck_smoke_timer -= delta
			_smoke_timer -= delta
			if _smoke_timer <= 0.0:
				_smoke_timer = 0.24
				var sm_pos: Vector3 = _get_engine_smoke_world_pos() + Vector3(randf_range(-0.28, 0.28), 0.15, randf_range(-0.28, 0.28))
				var alpha_w: float = clampf(_wreck_smoke_timer / 18.0, 0.15, 0.56)
				_spawn_puff(sm_pos, Color(0.14, 0.14, 0.16, alpha_w), randf_range(0.75, 1.20))
		move_and_slide()
		return

	var is_player_driven: bool = (driver_player != null and is_instance_valid(driver_player))
	if not is_player_driven and not has_ai_driver and not is_on_fire and ai_mode == "PARKED" and absf(current_speed) < 0.15 and velocity.length_squared() < 0.04 and _hazard_timer <= 0.0:
		var far_from_player: bool = false
		if GameState.player != null and is_instance_valid(GameState.player):
			far_from_player = global_position.distance_squared_to(GameState.player.global_position) > 16.0 * 16.0
		if far_from_player and (_parked_settle_frames > 14):
			_light_update_cd -= delta
			if _light_update_cd <= 0.0:
				_light_update_cd = 0.35
				_update_vehicle_lights()
			return
		_parked_settle_frames += 1
	else:
		_parked_settle_frames = 0

	var do_lights: bool = is_player_driven
	if not do_lights:
		_light_update_cd -= delta
		if _light_update_cd <= 0.0:
			_light_update_cd = 0.20
			do_lights = true

	if domain == "water":
		_process_water_physics(delta)
		_update_ai_driver_visual(delta)
		if is_player_driven:
			_update_cockpit_instruments()
		if do_lights:
			_update_vehicle_lights()
		return
	if domain == "air":
		_process_air_physics(delta)
		_update_ai_driver_visual(delta)
		if is_player_driven:
			_update_cockpit_instruments()
		_update_police_heli_searchlight(delta)
		if do_lights:
			_update_vehicle_lights()
		return

	_process_land_physics(delta)
	_update_ai_driver_visual(delta)
	if is_player_driven:
		_update_cockpit_instruments()
	if do_lights:
		_update_vehicle_lights()


func _process_water_physics(delta: float) -> void:
	var throttle: float = 0.0
	var steer: float = 0.0
	var handbrake: bool = false

	if driver_player != null and is_instance_valid(driver_player):
		ai_mode = "PLAYER"
		if not GameState.is_ui_blocking_input() and not GameState.pay_n_spray_busy:
			throttle = Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
			steer = Input.get_action_strength("move_left") - Input.get_action_strength("move_right")
			handbrake = Input.is_action_pressed("jump_handbrake")
			if Input.is_action_just_pressed("horn"):
				AudioManager.play_sfx("horn", -4.0, 0.62 if vehicle_type == "luxury_yacht" else 0.85)
	elif ai_mode == "MARINE_CRUISE" and has_ai_driver:
		var m_cmd: Vector2 = _compute_marine_ai(delta)
		throttle = m_cmd.x
		steer = m_cmd.y
	elif ai_mode == "POLICE_MARINE" and has_ai_driver:
		var pm_cmd: Vector2 = _compute_police_marine_ai()
		throttle = pm_cmd.x
		steer = pm_cmd.y

	var fwd := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
	var right := Vector3(cos(rotation.y), 0.0, -sin(rotation.y))
	var horiz_vel := Vector3(velocity.x, 0.0, velocity.z)
	var v_fwd: float = horiz_vel.dot(fwd)
	var v_lat: float = horiz_vel.dot(right)
	var spd_ratio: float = clampf(absf(v_fwd) / max_speed, 0.0, 1.1)

	steer_input = move_toward(steer_input, steer, (3.8 if absf(steer) > 0.02 else 4.8) * delta)

	# 探测船头正下方是否为浅滩或陆地（射线从 y=1.35 向下，避开 y>=3.5m 的跨海拱桥桥面！）
	var bow_check_pos: Vector3 = global_position + fwd * (ARCHETYPES[vehicle_type]["size"].z * 0.36)
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var gq := PhysicsRayQueryParameters3D.create(
		Vector3(bow_check_pos.x, 1.35, bow_check_pos.z),
		Vector3(bow_check_pos.x, -2.2, bow_check_pos.z),
		1
	)
	var ghit: Dictionary = space.intersect_ray(gq)
	var is_airboat: bool = (vehicle_type == "swamp_airboat")
	var beached_ahead: bool = (not is_airboat and not ghit.is_empty() and float(ghit["position"].y) > -0.30)
	if is_airboat and not ghit.is_empty() and float(ghit["position"].y) > 1.30:
		beached_ahead = true

	var water_drag: float = 2.6 + accel_rate * 0.52 * spd_ratio * spd_ratio
	if throttle > 0.05 and not beached_ahead:
		v_fwd += (accel_rate * throttle - accel_rate * 0.52 * spd_ratio * spd_ratio) * delta
	elif throttle < -0.05:
		if v_fwd > 1.2:
			v_fwd = move_toward(v_fwd, 0.0, brake_rate * absf(throttle) * delta)
		else:
			v_fwd = move_toward(v_fwd, -minf(11.0, max_speed * 0.28) * absf(throttle), accel_rate * 0.65 * delta)
	else:
		var drag_now: float = water_drag * (3.5 if beached_ahead and v_fwd > 0.0 else 1.0)
		v_fwd = move_toward(v_fwd, 0.0, drag_now * delta)

	if beached_ahead and v_fwd > 1.5:
		v_fwd = move_toward(v_fwd, 0.0, 28.0 * delta)
	if handbrake:
		v_fwd = move_toward(v_fwd, 0.0, brake_rate * 0.85 * delta)

	current_speed = v_fwd
	engine_rpm = lerpf(engine_rpm, clampf(0.24 + absf(throttle) * 0.52 + spd_ratio * 0.36, 0.22, 1.0), delta * 5.0)
	current_gear = 1 if v_fwd >= -0.2 else -1

	if absf(steer_input) > 0.02:
		# 支持原地/低速推进器微调转向（贴码头绝不卡死），高速时保持平滑压浪转向曲线
		var base_turn: float = lerpf(0.62, 1.48, clampf(absf(v_fwd) / 8.0, 0.0, 1.0))
		var hi_damp: float = lerpf(1.0, 0.68, clampf(spd_ratio, 0.0, 1.0))
		var hull_mult: float = 0.66 if vehicle_type == "luxury_yacht" else (1.12 if is_airboat else 1.0)
		var turn_rate: float = steer_input * base_turn * hi_damp * hull_mult
		var dir_sign: float = 1.0 if v_fwd >= -0.35 else -1.0
		rotation.y += turn_rate * dir_sign * delta
		if absf(v_fwd) > 6.5:
			# 高速压弯产生真实侧滑漂浪感（气垫船侧滑最强烈）
			var carve_slip: float = -steer_input * clampf(absf(v_fwd) * (0.28 if is_airboat else 0.12), 0.0, 6.5)
			v_lat = lerpf(v_lat, carve_slip, clampf(delta * 2.6, 0.0, 1.0))

	var new_fwd := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
	var new_right := Vector3(cos(rotation.y), 0.0, -sin(rotation.y))
	v_lat = move_toward(v_lat, 0.0, (2.2 if is_airboat else (3.0 if handbrake else 6.4)) * delta)
	var c_horiz: Vector3 = new_fwd * v_fwd + new_right * v_lat
	velocity.x = c_horiz.x
	velocity.z = c_horiz.z

	# 水面真实浮力波浪起伏（气垫船支持直接冲上泥滩与红树林岛屿水陆两栖滑行！）
	var base_water_y: float = -0.24 if is_airboat else (-0.28 if vehicle_type == "jet_speedboat" else -0.22)
	var bob: float = sin(_wave_phase + global_position.x * 0.12) * 0.065 + cos(_wave_phase * 0.8 + global_position.z * 0.10) * 0.045
	var target_y: float = base_water_y + bob
	if is_airboat:
		var c_gq := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 2.2, 0.0), global_position + Vector3(0.0, -2.2, 0.0), 1)
		var c_ghit: Dictionary = space.intersect_ray(c_gq)
		if not c_ghit.is_empty() and float(c_ghit["position"].y) > base_water_y:
			target_y = float(c_ghit["position"].y) + 0.08
	velocity.y = (target_y - global_position.y) * 10.5

	var pre_vel_w: Vector3 = velocity
	var pre_spd: float = absf(v_fwd)
	move_and_slide()
	# 外海与南侧大沼泽地远边界柔和限位
	if GameState.use_real_vc_world:
		global_position.x = clampf(global_position.x, -2100.0, 950.0)
		global_position.z = clampf(global_position.z, -1900.0, 2000.0)
	else:
		global_position.x = clampf(global_position.x, -610.0, 650.0)
		global_position.z = clampf(global_position.z, -505.0, 895.0)
	_handle_collisions(pre_spd, pre_vel_w, v_fwd)

	# V 型船体高速破浪昂首姿态 + 压舷向内切弯侧倾 + 气垫船双垂尾方向舵联动 + 螺旋桨与尾流浪花
	if visual_root != null:
		var bow_rise: float = clampf(v_fwd / max_speed, -0.12, 1.0) * (0.14 if vehicle_type == "jet_speedboat" else 0.065)
		var wave_pitch: float = cos(_wave_phase) * 0.022
		var carve_bank: float = steer_input * clampf(absf(v_fwd) / max_speed, 0.0, 1.0) * roll_factor
		visual_root.rotation.x = lerpf(visual_root.rotation.x, bow_rise + wave_pitch + _impact_pitch, clampf(delta * 6.5, 0.0, 1.0))
		visual_root.rotation.z = lerpf(visual_root.rotation.z, carve_bank + sin(_wave_phase * 0.9) * 0.02 + _impact_roll, clampf(delta * 6.5, 0.0, 1.0))

	for rp: Node3D in rudder_pivots:
		if rp != null and is_instance_valid(rp):
			rp.rotation.y = lerpf(rp.rotation.y, steer_input * deg_to_rad(28.0), clampf(delta * 10.0, 0.0, 1.0))

	for idx: int in range(prop_pivots.size()):
		var pp: Node3D = prop_pivots[idx]
		if pp != null and is_instance_valid(pp):
			if vehicle_type == "luxury_yacht" and idx == 0:
				pp.rotation.y += delta * 2.6 # 游艇飞桥海事雷达匀速旋转
			else:
				pp.rotation.z += (8.0 + absf(v_fwd) * 1.4) * delta

	_smoke_timer -= delta
	if absf(v_fwd) > 4.5 and _smoke_timer <= 0.0:
		_smoke_timer = 0.055
		var stern_z: float = float(ARCHETYPES[vehicle_type]["size"].z) * 0.48
		var wake_base: Vector3 = global_position + global_transform.basis.z * stern_z + Vector3(0.0, 0.05, 0.0)
		_spawn_puff(wake_base - global_transform.basis.x * 0.55, Color(0.88, 0.98, 1.0, 0.42), 0.72)
		_spawn_puff(wake_base + global_transform.basis.x * 0.55, Color(0.88, 0.98, 1.0, 0.42), 0.72)
	_emit_progressive_engine_smoke(delta)


func _process_air_physics(delta: float) -> void:
	var throttle: float = 0.0
	var yaw_in: float = 0.0
	var strafe_in: float = 0.0
	var lift_in: float = 0.0

	var ai_flying: bool = (ai_mode in ["POLICE_HELI", "POLICE_HELI_RETREAT"] and has_ai_driver and driver_player == null)
	var target_rotor: float = 1.0 if ((driver_player != null and is_instance_valid(driver_player)) or ai_flying) else 0.0
	rotor_rpm = move_toward(rotor_rpm, target_rotor, (1.25 if target_rotor > 0.5 else 0.45) * delta)
	engine_rpm = rotor_rpm

	if driver_player != null and is_instance_valid(driver_player):
		ai_mode = "PLAYER"
		if not GameState.is_ui_blocking_input() and not GameState.pay_n_spray_busy:
			throttle = Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
			var ad_axis: float = Input.get_action_strength("move_left") - Input.get_action_strength("move_right")
			if Input.is_action_pressed("walk_slow"):
				strafe_in = -ad_axis
			else:
				yaw_in = ad_axis
				strafe_in = -ad_axis * 0.22
			var up_amt: float = Input.get_action_strength("jump_handbrake")
			var down_amt: float = maxf(Input.get_action_strength("heli_descend"), Input.get_action_strength("sprint"))
			lift_in = up_amt - down_amt

			# Buzzard 武装直升机专属机载双联机炮 (鼠标左键) 与翼下火箭弹 (Q 键或切到 5 号槽开火)
			if vehicle_type == "buzzard_heli":
				if Input.is_action_pressed("fire"):
					if driver_player.get("weapon_index") == 4:
						_fire_buzzard_rockets()
					else:
						_fire_buzzard_miniguns()
				if Input.is_action_just_pressed("aircraft_rocket"):
					_fire_buzzard_rockets()
	elif ai_flying:
		var ai_flight: Vector4 = _compute_police_heli_ai(delta)
		throttle = ai_flight.x
		yaw_in = ai_flight.y
		strafe_in = ai_flight.z
		lift_in = ai_flight.w
		if is_queued_for_deletion():
			return

	steer_input = move_toward(steer_input, yaw_in, 4.5 * delta)
	if rotor_rpm > 0.35:
		rotation.y += steer_input * 1.65 * delta

	var fwd := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
	var right := Vector3(cos(rotation.y), 0.0, -sin(rotation.y))
	var horiz_vel := Vector3(velocity.x, 0.0, velocity.z)
	var v_fwd: float = horiz_vel.dot(fwd)
	var v_lat: float = horiz_vel.dot(right)

	var grounded_skids: bool = is_on_floor() and lift_in <= 0.02 and global_position.y >= -0.05
	if rotor_rpm > 0.45 and not grounded_skids:
		if absf(throttle) > 0.04:
			var lim_spd: float = max_speed if throttle > 0.0 else max_speed * 0.38
			v_fwd = move_toward(v_fwd, lim_spd * throttle, accel_rate * delta)
		else:
			v_fwd = move_toward(v_fwd, 0.0, brake_rate * 0.68 * delta)

		if absf(strafe_in) > 0.04:
			v_lat = move_toward(v_lat, strafe_in * 18.0, accel_rate * 0.85 * delta)
		else:
			v_lat = move_toward(v_lat, 0.0, 12.5 * delta)
	else:
		v_fwd = move_toward(v_fwd, 0.0, 18.0 * delta)
		v_lat = move_toward(v_lat, 0.0, 18.0 * delta)

	var climb_max: float = 17.5 if vehicle_type == "buzzard_heli" else 15.0
	if (driver_player != null or ai_flying) and rotor_rpm > 0.35:
		if absf(lift_in) > 0.04:
			velocity.y = move_toward(velocity.y, lift_in * climb_max, 24.0 * delta)
		elif is_on_floor() and horiz_vel.length() < 2.2:
			velocity.y = -0.8
		else:
			# 松开升降键自动稳高悬停，轻松降落摩天大楼屋顶停机坪！
			velocity.y = move_toward(velocity.y, 0.0, 19.0 * delta)
	else:
		if is_on_floor():
			velocity.y = -0.8
		else:
			velocity.y -= 16.5 * delta

	# 海面低空防落水气垫保护：飞越海湾低空时自动托住在浪尖之上
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var wq := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 1.2, 0.0), global_position + Vector3(0.0, -2.5, 0.0), 1)
	var whit: Dictionary = space.intersect_ray(wq)
	var over_open_water: bool = whit.is_empty() or float(whit["position"].y) < -0.45
	if over_open_water and global_position.y < 0.65 and velocity.y < 0.0:
		velocity.y = move_toward(velocity.y, 1.5, 28.0 * delta)

	var air_horiz: Vector3 = fwd * v_fwd + right * v_lat
	velocity.x = air_horiz.x
	velocity.z = air_horiz.z
	current_speed = Vector2(velocity.x, velocity.z).length() * (1.0 if v_fwd >= -0.5 else -1.0)
	current_gear = maxi(1, int(global_position.y))

	var pre_air_vel: Vector3 = velocity
	move_and_slide()
	_handle_air_collisions(pre_air_vel)
	if GameState.use_real_vc_world:
		global_position.x = clampf(global_position.x, -2100.0, 950.0)
		global_position.z = clampf(global_position.z, -1900.0, 2000.0)
	else:
		global_position.x = clampf(global_position.x, -610.0, 650.0)
		global_position.z = clampf(global_position.z, -505.0, 895.0)
	global_position.y = clampf(global_position.y, 0.0, 260.0)

	# 直升机前倾俯冲角 + 转弯压坡度 + 四叶主旋翼/尾桨高速旋转与半透明桨盘
	if visual_root != null:
		var target_pitch: float = -clampf(v_fwd / max_speed, -0.4, 1.0) * 0.24 + _impact_pitch
		var target_roll: float = clampf(steer_input * 0.30 - (v_lat / 22.0) * 0.22, -0.42, 0.42) + _impact_roll
		if is_on_floor() and absf(v_fwd) < 2.0:
			target_pitch = _impact_pitch * 0.4
			target_roll = _impact_roll * 0.4
		visual_root.position.y = _landing_jounce
		visual_root.rotation.x = lerpf(visual_root.rotation.x, target_pitch, clampf(delta * 6.5, 0.0, 1.0))
		visual_root.rotation.z = lerpf(visual_root.rotation.z, target_roll, clampf(delta * 6.5, 0.0, 1.0))

	if main_rotor_pivot != null:
		main_rotor_pivot.rotation.y += rotor_rpm * 34.0 * delta
	if tail_rotor_pivot != null:
		tail_rotor_pivot.rotation.x += rotor_rpm * 46.0 * delta
	if rotor_blur_mat != null:
		rotor_blur_mat.albedo_color.a = clampf((rotor_rpm - 0.35) * 0.16, 0.0, 0.10)
	_emit_progressive_engine_smoke(delta)


func _fire_buzzard_miniguns() -> void:
	if _heli_gun_cd > 0.0 or driver_player == null:
		return
	_heli_gun_cd = 0.085
	_gun_side_toggle = -_gun_side_toggle
	AudioManager.play_sfx("smg", -4.5, randf_range(0.84, 0.96))
	var world_root: Node3D = get_parent() as Node3D
	var muzzle: Vector3 = global_position + global_transform.basis.x * (1.28 * _gun_side_toggle) - global_transform.basis.z * 1.1 + Vector3(0.0, 0.72, 0.0)
	var aim_dir: Vector3 = _get_aircraft_aim_dir(muzzle)
	var end_pt: Vector3 = muzzle + aim_dir * 165.0
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(muzzle, end_pt, 1 | 4 | 8 | 16)
	q.exclude = [get_rid(), driver_player.get_rid()]
	var hit: Dictionary = space.intersect_ray(q)
	if not hit.is_empty():
		var hp_pos: Vector3 = hit["position"]
		WeaponSystem.spawn_tracer(world_root, muzzle, hp_pos, Color(1.0, 0.84, 0.28))
		WeaponSystem.spawn_impact_sparks(world_root, hp_pos)
		var col: Object = hit["collider"]
		if col != null and col.has_method("apply_damage"):
			col.call("apply_damage", 38.0, hp_pos, driver_player)
	else:
		WeaponSystem.spawn_tracer(world_root, muzzle, end_pt, Color(1.0, 0.84, 0.28))


func _fire_buzzard_rockets() -> void:
	if _heli_rocket_cd > 0.0 or driver_player == null:
		return
	_heli_rocket_cd = 0.78
	_gun_side_toggle = -_gun_side_toggle
	AudioManager.play_sfx("rocket", -3.0, randf_range(0.95, 1.05))
	var world_root: Node3D = get_parent() as Node3D
	var pod_pos: Vector3 = global_position + global_transform.basis.x * (1.55 * _gun_side_toggle) - global_transform.basis.z * 0.95 + Vector3(0.0, 0.68, 0.0)
	var aim_dir: Vector3 = _get_aircraft_aim_dir(pod_pos)
	WeaponSystem.spawn_rocket(world_root, pod_pos, aim_dir, driver_player)


func _get_aircraft_aim_dir(muzzle_pos: Vector3) -> Vector3:
	if driver_player != null and "camera" in driver_player:
		var cam: Camera3D = driver_player.get("camera") as Camera3D
		if cam != null:
			var c_orig: Vector3 = cam.global_position
			var c_fwd: Vector3 = -cam.global_transform.basis.z.normalized()
			var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
			var q := PhysicsRayQueryParameters3D.create(c_orig, c_orig + c_fwd * 220.0, 1 | 4 | 8 | 16)
			q.exclude = [get_rid(), driver_player.get_rid()]
			var h: Dictionary = space.intersect_ray(q)
			var tgt: Vector3 = h["position"] if not h.is_empty() else (c_orig + c_fwd * 180.0)
			return (tgt - muzzle_pos).normalized()
	return (-global_transform.basis.z + Vector3(0.0, -0.06, 0.0)).normalized()


func _process_land_physics(delta: float) -> void:
	var throttle: float = 0.0
	var steer: float = 0.0
	var handbrake: bool = false

	if driver_player != null and is_instance_valid(driver_player):
		ai_mode = "PLAYER"
		if not GameState.is_ui_blocking_input() and not GameState.pay_n_spray_busy:
			throttle = Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
			steer = Input.get_action_strength("move_left") - Input.get_action_strength("move_right")
			handbrake = Input.is_action_pressed("jump_handbrake")
			if Input.is_action_just_pressed("horn"):
				AudioManager.play_vehicle_horn(vehicle_type, -4.5)
				GameState.broadcast_car_horn(global_position, -global_transform.basis.z, self)
	elif ai_mode in ["TRAFFIC", "TRAFFIC_PANIC"] and has_ai_driver:
		if ai_mode == "TRAFFIC_PANIC":
			_panic_timer = maxf(0.0, _panic_timer - delta)
			if _panic_timer <= 0.0:
				ai_mode = "TRAFFIC"
		if is_police and GameState.wanted_level > 0:
			ai_mode = "POLICE_PURSUIT"
			cop_crew = maxi(cop_crew, 2)
			var cop_cmd_up: Vector2 = _compute_police_ai(delta)
			throttle = cop_cmd_up.x
			steer = cop_cmd_up.y
		else:
			is_braking = false
			var ai_cmd: Vector2 = _compute_traffic_ai(delta)
			throttle = ai_cmd.x
			steer = ai_cmd.y
	elif ai_mode == "POLICE_PURSUIT" and has_ai_driver:
		var cop_cmd: Vector2 = _compute_police_ai(delta)
		throttle = cop_cmd.x
		steer = cop_cmd.y
	elif ai_mode == "POLICE_ROADBLOCK":
		is_braking = true
		handbrake = true
		throttle = 0.0
		steer = 0.0
		# 若玩家高速冲过封锁线超过 46m 且封锁车仍完好，自动拉响引擎转入追击队列！
		if GameState.wanted_level > 0 and cop_crew > 0 and GameState.player != null and is_instance_valid(GameState.player):
			var d_rb: float = global_position.distance_to(GameState.player.global_position)
			if d_rb > 48.0 and d_rb < 95.0 and get_blown_tire_count() == 0:
				var cam_rb: Camera3D = get_viewport().get_camera_3d()
				if cam_rb != null and (-cam_rb.global_transform.basis.z).dot((global_position - cam_rb.global_position).normalized()) < -0.25:
					ai_mode = "POLICE_PURSUIT"
					has_ai_driver = true
	elif ai_mode == "CONVOY" and has_ai_driver:
		var conv_cmd: Vector2 = _compute_convoy_ai(delta)
		throttle = conv_cmd.x
		steer = conv_cmd.y
	elif ai_mode == "INCIDENT_STOP":
		is_braking = true
		throttle = -1.0 if absf(current_speed) > 0.15 else 0.0
		steer = 0.0
		_incident_exit_delay -= delta
		if _incident_exit_delay <= 0.0 and absf(current_speed) < 5.5:
			_exit_driver_for_incident()

	var fwd := Vector3(-global_transform.basis.z.x, 0.0, -global_transform.basis.z.z).normalized()
	var right := Vector3(global_transform.basis.x.x, 0.0, global_transform.basis.x.z).normalized()
	var horiz_vel := Vector3(velocity.x, 0.0, velocity.z)
	var v_fwd: float = horiz_vel.dot(fwd)
	var v_lat: float = horiz_vel.dot(right)
	var prev_v_fwd: float = v_fwd
	var spd_ratio: float = clampf(absf(v_fwd) / max_speed, 0.0, 1.15)

	# 爆胎失控物理参数：统计四轮状态 (0=左前, 1=右前, 2=左后, 3=右后)
	var blown_cnt: int = get_blown_tire_count()
	var left_blown: int = (1 if tire_blown[0] else 0) + (1 if tire_blown[2] else 0)
	var right_blown: int = (1 if tire_blown[1] else 0) + (1 if tire_blown[3] else 0)
	var front_blown: int = (1 if tire_blown[0] else 0) + (1 if tire_blown[1] else 0)
	var rear_blown: int = (1 if tire_blown[2] else 0) + (1 if tire_blown[3] else 0)
	var eff_max_speed: float = max_speed * clampf(1.0 - float(blown_cnt) * 0.14 - front_crumple * 0.16, 0.38, 1.0)
	if fuel_pct <= 0.1:
		eff_max_speed = minf(eff_max_speed, 6.5)
	var tire_accel_mult: float = clampf(1.0 - float(blown_cnt) * 0.15, 0.36, 1.0)

	if blown_cnt > 0 and is_on_floor() and absf(v_fwd) > 0.8:
		_rim_grind_phase += delta * clampf(absf(v_fwd) * 0.92, 3.2, 24.0)
		# 裸钢圈偏磨拖拽力矩：左侧爆胎强烈向左拉扯方向，右侧爆胎向右拉扯，并叠加钢圈高频打摆抖动
		var pull_bias: float = float(left_blown - right_blown) * 0.36
		var shimmy: float = sin(_rim_grind_phase * 1.85) * (0.15 * float(blown_cnt)) * clampf(absf(v_fwd) / 14.0, 0.25, 1.0)
		steer = clampf(steer + pull_bias + shimmy, -1.25, 1.25)

	if absf(steer) > 0.02:
		var is_counter_steer: bool = (steer * steer_input < -0.05) or (absf(v_lat) > 2.2 and steer * v_lat > 0.0)
		var rack_rate: float = 6.4 if is_counter_steer else lerpf(4.4, 2.2, clampf(spd_ratio, 0.0, 1.0))
		steer_input = move_toward(steer_input, steer, rack_rate * delta)
	else:
		var return_rate: float = lerpf(5.4, 6.8, clampf(spd_ratio, 0.0, 1.0))
		steer_input = move_toward(steer_input, 0.0, return_rate * delta)

	if _shift_cut_timer > 0.0:
		_shift_cut_timer = maxf(0.0, _shift_cut_timer - delta)

	var ai_holding_brake: bool = ((ai_mode == "TRAFFIC" or ai_mode == "POLICE_ROADBLOCK") and is_braking)
	is_braking = ai_holding_brake
	var aero_drag: float = accel_rate * 0.60 * spd_ratio * spd_ratio
	var rolling_drag: float = 1.55 + float(blown_cnt) * 2.45

	if throttle > 0.05:
		if v_fwd < -0.65:
			is_braking = true
			v_fwd = move_toward(v_fwd, 0.0, brake_rate * delta)
		else:
			_reverse_delay = 0.24
			var torque_mult: float = lerpf(1.18, 0.60, clampf(spd_ratio * spd_ratio, 0.0, 1.0))
			var shift_mult: float = 0.35 if _shift_cut_timer > 0.0 else 1.0
			# 引擎严重受损 (<34% HP) 时偶发缺缸顿挫抖动与回火
			var sputter_mult: float = 1.0
			if not is_tank() and hp < max_hp * 0.34 and absf(v_fwd) > 5.0:
				if _engine_sputter_timer > 0.0:
					sputter_mult = 0.25
				elif randf() < delta * 0.72:
					_engine_sputter_timer = randf_range(0.10, 0.20)
					_spawn_puff(global_position + global_transform.basis.z * (float(ARCHETYPES[vehicle_type]["size"].z) * 0.5) + Vector3(0.0, 0.34, 0.0), Color(0.18, 0.18, 0.20, 0.62), 0.42)
			var net_accel: float = (accel_rate * tire_accel_mult * torque_mult * throttle * shift_mult * sputter_mult) - aero_drag
			v_fwd += net_accel * delta
			if v_fwd > eff_max_speed:
				v_fwd = move_toward(v_fwd, eff_max_speed, (6.5 + float(blown_cnt) * 3.8) * delta)
	elif throttle < -0.05:
		if v_fwd > 0.65 or ai_mode == "TRAFFIC":
			is_braking = true
			_reverse_delay = 0.24
			v_fwd = move_toward(v_fwd, 0.0, brake_rate * absf(throttle) * delta)
		else:
			if _reverse_delay > 0.0:
				is_braking = true
				_reverse_delay -= delta
				v_fwd = move_toward(v_fwd, 0.0, brake_rate * delta)
			else:
				var rev_max: float = minf(12.2, max_speed * 0.26)
				v_fwd = move_toward(v_fwd, -rev_max * absf(throttle), accel_rate * 0.72 * delta)
	elif ai_holding_brake:
		v_fwd = move_toward(v_fwd, 0.0, brake_rate * delta)
	else:
		var coast_decel: float = rolling_drag + aero_drag
		v_fwd = move_toward(v_fwd, 0.0, coast_decel * delta)

	if handbrake:
		is_braking = true
		if absf(v_fwd) > 0.3:
			v_fwd = move_toward(v_fwd, 0.0, brake_rate * 0.42 * delta)
		else:
			v_fwd = 0.0

	current_speed = v_fwd
	longitudinal_g = clampf((v_fwd - prev_v_fwd) / maxf(delta, 0.001) / 9.81, -2.2, 1.8)
	_update_transmission(spd_ratio, absf(throttle))

	var abs_fwd: float = absf(v_fwd)
	var wet_slip: float = lerpf(1.0, 0.78, clampf(GameState.rain_intensity * 0.80 + GameState.road_wetness * 0.20, 0.0, 1.0))
	var front_turn_authority: float = clampf(1.0 - float(front_blown) * 0.22, 0.52, 1.0)
	var rear_spin_tendency: float = 1.0 + float(rear_blown) * 0.32
	var yaw_rate: float = 0.0
	if is_tank() and is_on_floor():
		# Rhino 重型履带坦克支持原地差速旋转（Neutral Pivot Steering）与重甲稳态转向
		var tank_turn_rate: float = lerpf(1.22, 0.78, clampf(spd_ratio, 0.0, 1.0))
		var tank_dir: float = 1.0 if v_fwd >= -0.35 else -1.0
		yaw_rate = steer_input * tank_turn_rate
		rotation.y += yaw_rate * tank_dir * delta
	elif abs_fwd > 0.22 and is_on_floor():
		var max_wheel_angle: float = deg_to_rad(lerpf(33.5, 11.5, clampf(spd_ratio, 0.0, 1.0))) * front_turn_authority
		var delta_wheel: float = steer_input * max_wheel_angle
		var kinematic_omega: float = (abs_fwd / wheelbase) * tan(delta_wheel) * rear_spin_tendency
		var grip_omega_limit: float = (max_lat_g * front_turn_authority * lerpf(1.0, 0.88, GameState.rain_intensity)) / maxf(abs_fwd, 4.2)
		if (handbrake or rear_blown > 0) and abs_fwd > 6.5:
			var oversteer_cap: float = 1.55 + float(rear_blown) * 0.30
			yaw_rate = clampf(kinematic_omega * (1.48 if handbrake else 1.24), -grip_omega_limit * oversteer_cap, grip_omega_limit * oversteer_cap)
		else:
			yaw_rate = clampf(kinematic_omega, -grip_omega_limit, grip_omega_limit)
		var dir_sign: float = 1.0 if v_fwd >= -0.15 else -1.0
		rotation.y += yaw_rate * dir_sign * delta
	elif not is_on_floor() and abs_fwd > 2.0:
		rotation.y += steer_input * 0.45 * delta

	lateral_g = clampf((yaw_rate * v_fwd) / 9.81, -2.0, 2.0)

	var new_fwd := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
	var new_right := Vector3(cos(rotation.y), 0.0, -sin(rotation.y))
	var surf_type: int = SurfacePhysics.sample_surface(global_position, GameState.road_wetness)
	var surf_prof: Dictionary = SurfacePhysics.get_profile(surf_type)
	var surf_grip: float = float(surf_prof["grip_mult"])
	if drive_type == "4":
		surf_grip = lerpf(surf_grip, 1.0, 0.45)
	var rwd_oversteer: float = 0.74 if (drive_type == "R" and visual_class in ["muscle", "flame_muscle", "supercar", "lowrider"] and throttle > 0.72 and absf(steer_input) > 0.52) else 1.0
	var tire_grip_mult: float = clampf(1.0 - float(rear_blown) * 0.38 - float(front_blown) * 0.16, 0.20, 1.0)
	var active_grip: float = (drift_grip * float(surf_prof["drift_mult"]) * wet_slip * tire_grip_mult) if (handbrake and abs_fwd > 5.5) else (normal_grip * surf_grip * rwd_oversteer * wet_slip * tire_grip_mult)
	if _water_cannon_cd > 0.0:
		_water_cannon_cd = maxf(0.0, _water_cannon_cd - delta)
	if driver_player != null and is_instance_valid(driver_player) and is_firetruck() and not GameState.is_ui_blocking_input():
		if Input.is_action_pressed("fire"):
			fire_water_cannon(get_parent())
	if is_motorcycle() and driver_player != null and is_instance_valid(driver_player):
		var want_wheelie: float = -0.26 if (Input.is_action_pressed("crouch_toggle") and v_fwd > 8.0) else (0.14 if (is_braking and v_fwd > 12.0) else 0.0)
		_wheelie_pitch = lerpf(_wheelie_pitch, want_wheelie, clampf(delta * 6.5, 0.0, 1.0))
		if visual_root != null:
			visual_root.rotation.x = _wheelie_pitch
	if blown_cnt > 0 and is_on_floor() and abs_fwd > 6.0:
		# 钢圈直接滑行于柏油路：持续产生侧向甩尾滑移脉冲，急加油或转向时极易横摆失控
		var slip_kick: float = (
			float(right_blown - left_blown) * 2.8
			+ sin(_rim_grind_phase * 1.42) * float(blown_cnt) * 3.8
			- steer_input * float(rear_blown) * 5.2 * clampf(absf(throttle) + 0.35, 0.35, 1.3)
		) * clampf(abs_fwd / 22.0, 0.22, 1.35)
		v_lat += slip_kick * delta
	v_lat = move_toward(v_lat, 0.0, active_grip * 2.35 * delta)

	var combined_horiz: Vector3 = new_fwd * v_fwd + new_right * v_lat
	velocity.x = combined_horiz.x
	velocity.z = combined_horiz.z

	if _recent_ramp_timer > 0.0:
		_recent_ramp_timer = maxf(0.0, _recent_ramp_timer - delta)
		if _recent_ramp_timer <= 0.0:
			_recent_ramp_vy = 0.0

	var space_land: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var half_wb: float = wheelbase * 0.48
	var f_probe: Vector3 = global_position + new_fwd * half_wb
	var r_probe: Vector3 = global_position - new_fwd * half_wb
	var fq := PhysicsRayQueryParameters3D.create(f_probe + Vector3(0.0, 1.45, 0.0), f_probe + Vector3(0.0, -2.5, 0.0), 1)
	var rq := PhysicsRayQueryParameters3D.create(r_probe + Vector3(0.0, 1.45, 0.0), r_probe + Vector3(0.0, -2.5, 0.0), 1)
	var cq := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 1.2, 0.0), global_position + Vector3(0.0, -85.0, 0.0), 1)
	var f_hit: Dictionary = space_land.intersect_ray(fq)
	var r_hit: Dictionary = space_land.intersect_ray(rq)
	var c_hit: Dictionary = space_land.intersect_ray(cq)
	var ground_below_y: float = float(c_hit["position"].y) if not c_hit.is_empty() else 0.0
	var height_above_ground: float = global_position.y - ground_below_y

	if is_on_floor():
		if (_stunt_reward_pending or is_stunt_jumping or _air_time > 0.65) and driver_player != null and is_instance_valid(driver_player):
			var jump_dist: float = Vector2(global_position.x - _jump_start_pos.x, global_position.z - _jump_start_pos.z).length()
			var apex_gain: float = maxf(1.2, _jump_peak_y - minf(_jump_start_pos.y, global_position.y))
			GameState.set_stunt_slowmo(false)
			is_stunt_jumping = false
			_stunt_reward_pending = false
			_landing_jounce = -0.15
			AudioManager.play_sfx("stunt_land", -3.0, 1.0)
			if driver_player.has_method("add_camera_shake"):
				driver_player.call("add_camera_shake", 0.30)
			var w_root: Node3D = get_parent() as Node3D
			if w_root != null:
				WeaponSystem.spawn_impact_sparks(w_root, global_position - new_right * 0.88 + Vector3(0.0, 0.18, 0.0))
				WeaponSystem.spawn_impact_sparks(w_root, global_position + new_right * 0.88 + Vector3(0.0, 0.18, 0.0))
			if jump_dist >= 12.0:
				var bonus: int = clampi(420 + int(jump_dist * 8.5), 500, 1600)
				GameState.stunts_completed += 1
				GameState.add_cash(bonus, "高架特技飞跃完美着陆")
				GameState.show_banner(
					"STUNT JUMP!",
					"飞跃距离 %.1f 米 · 峰值腾空 %.1f 米 · 奖励 +$%d" % [jump_dist, apex_gain, bonus],
					Color(0.14, 0.98, 0.90)
				)
		elif is_stunt_jumping:
			is_stunt_jumping = false
			GameState.set_stunt_slowmo(false)

		_air_time = 0.0
		var ramp_tan: float = 0.0
		if not f_hit.is_empty() and not r_hit.is_empty():
			var dy_ax: float = float(f_hit["position"].y) - float(r_hit["position"].y)
			ramp_tan = clampf(dy_ax / maxf(wheelbase * 0.96, 1.5), -0.58, 0.58)
		var fl_n: Vector3 = get_floor_normal()
		var norm_tan: float = -(new_fwd.x * fl_n.x + new_fwd.z * fl_n.z) / maxf(fl_n.y, 0.45)
		var eff_tan: float = maxf(ramp_tan, norm_tan) if v_fwd >= 0.0 else ramp_tan
		_ground_slope_pitch = atan(clampf(eff_tan, -0.55, 0.55))

		if eff_tan > 0.055 and v_fwd > 4.0:
			var climb_vy: float = v_fwd * eff_tan
			floor_snap_length = 0.0
			velocity.y = maxf(velocity.y, climb_vy)
			_recent_ramp_vy = maxf(_recent_ramp_vy, climb_vy)
			_recent_ramp_timer = 0.18
		else:
			floor_snap_length = 0.0 if absf(v_fwd) > 25.0 else 0.32
			velocity.y = -1.2
		_was_on_floor_prev = true
	else:
		if _was_on_floor_prev:
			_was_on_floor_prev = false
			_jump_start_pos = global_position
			_jump_peak_y = global_position.y
			_stunt_real_elapsed = 0.0
			if _recent_ramp_timer > 0.0 and _recent_ramp_vy > 1.6:
				velocity.y = maxf(velocity.y, _recent_ramp_vy * 1.08)

		_air_time += delta
		_jump_peak_y = maxf(_jump_peak_y, global_position.y)
		var air_grav: float = 17.6 if is_stunt_jumping else 22.8
		velocity.y -= air_grav * delta
		_ground_slope_pitch = move_toward(_ground_slope_pitch, 0.0, delta * 2.5)

		# 检测是否触发高架特技飞跃慢动作电影镜头（冲出高架特技坡唇或高速飞跃断桥高差）
		if driver_player != null and is_instance_valid(driver_player) and not is_stunt_jumping and not GameState.is_ui_blocking_input():
			var matched_ramp_name: String = ""
			for sr: Dictionary in GameState.stunt_ramps:
				var r_lip: Vector3 = sr["pos"]
				if Vector2(global_position.x - r_lip.x, global_position.z - r_lip.z).length() < 24.0 and absf(global_position.y - r_lip.y) < 5.5:
					matched_ramp_name = String(sr["name"])
					break
			var ramp_qualified: bool = (matched_ramp_name != "" and absf(v_fwd) > 13.0 and velocity.y > 2.0)
			var cliff_qualified: bool = (height_above_ground > 3.4 and absf(v_fwd) > 20.0 and velocity.y > 2.6)
			if ramp_qualified or cliff_qualified:
				is_stunt_jumping = true
				_stunt_reward_pending = true
				_stunt_real_elapsed = 0.0
				GameState.stunt_ramp_name = matched_ramp_name if matched_ramp_name != "" else "高空飞跃跳台"
				var origin_chk: Vector3 = global_position + Vector3(0.0, 1.5, 0.0)
				var l_q := PhysicsRayQueryParameters3D.create(origin_chk, origin_chk - new_right * 8.5, 1)
				var r_q := PhysicsRayQueryParameters3D.create(origin_chk, origin_chk + new_right * 8.5, 1)
				var l_blocked: bool = not space_land.intersect_ray(l_q).is_empty()
				var r_blocked: bool = not space_land.intersect_ray(r_q).is_empty()
				if l_blocked and not r_blocked:
					stunt_cam_side = 1.0
				elif r_blocked and not l_blocked:
					stunt_cam_side = -1.0
				else:
					stunt_cam_side = 1.0 if global_position.x < 100.0 else -1.0
				AudioManager.play_sfx("stunt_slowmo", -2.5, 1.0)

		if is_stunt_jumping:
			var real_dt: float = delta / maxf(Engine.time_scale, 0.05)
			_stunt_real_elapsed += real_dt
			GameState.stunt_air_dist = Vector2(global_position.x - _jump_start_pos.x, global_position.z - _jump_start_pos.z).length()
			GameState.stunt_air_height = maxf(0.4, height_above_ground)
			if _stunt_real_elapsed > 4.6 or driver_player == null or GameState.is_ui_blocking_input():
				is_stunt_jumping = false
				GameState.set_stunt_slowmo(false)
			else:
				var desired_ts: float = 0.28 if (velocity.y > -5.5 and _stunt_real_elapsed < 2.8) else 0.54
				var next_ts: float = move_toward(Engine.time_scale, desired_ts, real_dt * 3.2)
				GameState.set_stunt_slowmo(true, next_ts)

	var pre_vel: Vector3 = velocity
	var pre_fwd: float = v_fwd
	move_and_slide()

	# 陆地车辆冲入深海/内海湾时（仅在有效水域分块内且脚下无桥梁/码头陆地时触发）：开启 SEAWAYS 作弊码可在水面行驶，否则进水熄火并沉入海底
	var over_water_v: bool = GameState.has_water_cell_xz(global_position.x, global_position.z)
	if over_water_v and global_position.y < -0.55:
		var sp_w: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
		var w_rq := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 2.2, 0.0), global_position + Vector3(0.0, -3.5, 0.0), 1)
		var w_rh: Dictionary = sp_w.intersect_ray(w_rq)
		var solid_ground_above_sea: bool = (not w_rh.is_empty() and float(w_rh["position"].y) > -0.75)
		if not solid_ground_above_sea:
			if GameState.amphibious_cheat:
				global_position.y = -0.15
				velocity.y = maxf(velocity.y, 0.0)
			elif global_position.y < -0.92:
				_submerge_land_vehicle()
				return
	if not is_submerged and ((not over_water_v and global_position.y < -3.2) or global_position.y < -8.0):
		if GameState.use_real_vc_world and GameState.city_root is ViceCityWorld:
			global_position = (GameState.city_root as ViceCityWorld).find_safe_surface_pos(global_position, true) + Vector3(0.0, 0.28, 0.0)
		else:
			global_position.y = 0.28
		velocity.y = 0.0

	_handle_collisions(absf(pre_fwd), pre_vel, pre_fwd)
	_check_pedestrian_runover(pre_vel, absf(pre_fwd))
	_update_visuals(delta, throttle, handbrake, v_lat)


func _submerge_land_vehicle() -> void:
	if is_submerged:
		return
	if is_stunt_jumping:
		is_stunt_jumping = false
		GameState.set_stunt_slowmo(false)
	set_first_person_interior_mode(false)
	is_submerged = true
	has_ai_driver = false
	_sync_ai_driver_visual()
	ai_mode = "PARKED"
	# 隔离落水沉车的动态碰撞层，只与海底地形接触，防止与弃车游泳的玩家互相挤压顶飞！
	collision_layer = 0
	collision_mask = 1
	floor_snap_length = 0.0
	current_speed *= 0.30
	velocity.x *= 0.35
	velocity.z *= 0.35
	velocity.y = minf(velocity.y, -1.6)
	for _s: int in range(3):
		_spawn_puff(
			Vector3(global_position.x + randf_range(-0.8, 0.8), -0.34, global_position.z + randf_range(-1.0, 1.0)),
			Color(0.90, 0.98, 1.0, 0.42),
			0.45
		)
	if tail_light_mat != null:
		tail_light_mat.emission_energy_multiplier = 0.15
	_disable_all_dynamic_lights()
	if driver_player != null and is_instance_valid(driver_player):
		var p_eject: CharacterBody3D = driver_player
		var side_exit: Vector3 = global_position - global_transform.basis.x * 2.35
		driver_player = null
		if p_eject.has_method("force_eject_into_water"):
			p_eject.call("force_eject_into_water", side_exit)


func get_vehicle_mass() -> float:
	if is_tank():
		return 18.0
	return clampf(vehicle_mass / 1000.0, 0.25, 16.0)


func _step_impact_springs(delta: float) -> void:
	var dt: float = minf(delta, 0.05)
	_impact_pitch_vel += (-46.0 * _impact_pitch - 8.5 * _impact_pitch_vel) * dt
	_impact_pitch = clampf(_impact_pitch + _impact_pitch_vel * dt, -0.22, 0.22)
	_impact_roll_vel += (-42.0 * _impact_roll - 8.0 * _impact_roll_vel) * dt
	_impact_roll = clampf(_impact_roll + _impact_roll_vel * dt, -0.24, 0.24)
	if absf(_impact_pitch) < 0.0005 and absf(_impact_pitch_vel) < 0.002:
		_impact_pitch = 0.0
		_impact_pitch_vel = 0.0
	if absf(_impact_roll) < 0.0005 and absf(_impact_roll_vel) < 0.002:
		_impact_roll = 0.0
		_impact_roll_vel = 0.0


func _apply_impact_kick(local_hit: Vector3, intensity: float) -> void:
	var s: float = clampf(intensity, 0.0, 1.5)
	var pitch_sign: float = -1.0 if local_hit.z < 0.0 else 1.0
	var roll_sign: float = -1.0 if local_hit.x > 0.0 else 1.0
	_impact_pitch_vel = clampf(_impact_pitch_vel + pitch_sign * s * 1.45, -3.2, 3.2)
	_impact_roll_vel = clampf(_impact_roll_vel + roll_sign * s * 1.35, -3.2, 3.2)
	_landing_jounce = minf(_landing_jounce, -clampf(s * 0.08, 0.015, 0.14))


func _handle_air_collisions(pre_vel: Vector3) -> void:
	var count: int = get_slide_collision_count()
	if count <= 0:
		return
	for i: int in range(count):
		var col: KinematicCollision3D = get_slide_collision(i)
		var collider: Object = col.get_collider()
		if collider == null:
			continue
		var n: Vector3 = col.get_normal().normalized()
		var normal_spd: float = maxf(0.0, -pre_vel.dot(n))
		if n.y > 0.72 and normal_spd < 6.8:
			if normal_spd > 2.0 and _collision_fx_cd <= 0.0:
				_collision_fx_cd = 0.30
				_landing_jounce = minf(_landing_jounce, -clampf(normal_spd * 0.016, 0.02, 0.09))
				AudioManager.play_sfx("stunt_land", -10.5, 0.92)
			continue
		if normal_spd >= 3.8 and _collision_fx_cd <= 0.0:
			_collision_fx_cd = 0.32
			velocity += n * clampf(normal_spd * 0.36, 1.6, 8.5)
			var loc_hit: Vector3 = to_local(col.get_position())
			_apply_impact_kick(loc_hit, normal_spd / 14.0)
			AudioManager.play_sfx("crash", clampf(-11.0 + normal_spd * 0.42, -10.0, -2.0), randf_range(0.80, 1.05))
			var world_fx: Node = get_parent()
			if world_fx != null:
				WeaponSystem.spawn_impact_sparks(world_fx, col.get_position(), Color(1.0, 0.80, 0.34))
			if driver_player != null and driver_player.has_method("add_camera_shake"):
				driver_player.call("add_camera_shake", clampf(normal_spd * 0.022, 0.10, 0.38))
			if normal_spd > 7.0:
				apply_damage(normal_spd * 3.8 * collision_damage_mult, col.get_position(), driver_player)
			break


func _handle_collisions(speed_mag: float, pre_vel: Vector3, pre_fwd: float) -> void:
	var count: int = get_slide_collision_count()
	for i: int in range(count):
		var col: KinematicCollision3D = get_slide_collision(i)
		var collider: Object = col.get_collider()
		if collider == null:
			continue
		if collider.has_method("knock_down"):
			if speed_mag >= 3.2:
				collider.call("knock_down", col.get_position(), pre_vel)
				velocity.x = pre_vel.x * 0.92
				velocity.z = pre_vel.z * 0.92
				current_speed = pre_fwd * 0.92
			else:
				current_speed = 0.0
		elif collider is VehicleActor and collider != self:
			var other_veh: VehicleActor = collider as VehicleActor
			var hit_pos: Vector3 = col.get_position()
			var n_h: Vector3 = col.get_normal()
			n_h.y = 0.0
			if n_h.length_squared() < 0.001:
				n_h = global_position - other_veh.global_position
				n_h.y = 0.0
			n_h = n_h.normalized() if n_h.length_squared() > 0.001 else Vector3.FORWARD

			# 1986 经典 Rhino 坦克碾压一切车辆：直接将挡路民车/警车撞爆并轰飞让道！
			if vehicle_type == "rhino_tank" and other_veh.vehicle_type != "rhino_tank":
				if not other_veh.is_destroyed:
					other_veh.apply_damage(9999.0, hit_pos, driver_player)
					AudioManager.play_sfx("crash", -2.0, 0.72)
				var shove_dir: Vector3 = (-n_h + (-global_transform.basis.z) * 0.45).normalized()
				other_veh.velocity = shove_dir * maxf(14.5, speed_mag * 0.85) + Vector3(0.0, 4.4, 0.0)
				other_veh.current_speed = 0.0
				velocity.x = pre_vel.x * 0.94
				velocity.z = pre_vel.z * 0.94
				current_speed = pre_fwd * 0.94
				if driver_player != null and driver_player.has_method("add_camera_shake"):
					driver_player.call("add_camera_shake", 0.14)
				continue

			var rel_v: Vector3 = pre_vel - other_veh.velocity
			rel_v.y = 0.0
			var rel_vel: float = rel_v.length()
			var closing_spd: float = maxf(0.0, -rel_v.dot(n_h))
			var tan_spd: float = (rel_v - n_h * rel_v.dot(n_h)).length()
			if rel_vel > 1.65 and _collision_fx_cd <= 0.0:
				_collision_fx_cd = 0.28
				other_veh._collision_fx_cd = 0.28
				# 基于车重比的真实二维动量传递 + PIT 侧撞甩尾力矩
				var m1: float = get_vehicle_mass()
				var m2: float = other_veh.get_vehicle_mass()
				var inv_m1: float = 1.0 / m1
				var inv_m2: float = 1.0 / m2
				var eff_close: float = maxf(closing_spd, rel_vel * 0.35)
				var restitution: float = 0.22 if closing_spd > 5.0 else 0.10
				var j_imp: float = (1.0 + restitution) * eff_close / (inv_m1 + inv_m2)
				var new_v1: Vector3 = pre_vel + n_h * (j_imp * inv_m1)
				var new_v2: Vector3 = other_veh.velocity - n_h * (j_imp * inv_m2)
				velocity.x = new_v1.x
				velocity.z = new_v1.z
				other_veh.velocity.x = new_v2.x
				other_veh.velocity.z = new_v2.z
				var fwd1 := Vector3(-global_transform.basis.z.x, 0.0, -global_transform.basis.z.z).normalized()
				var fwd2 := Vector3(-other_veh.global_transform.basis.z.x, 0.0, -other_veh.global_transform.basis.z.z).normalized()
				current_speed = Vector3(velocity.x, 0.0, velocity.z).dot(fwd1)
				other_veh.current_speed = Vector3(other_veh.velocity.x, 0.0, other_veh.velocity.z).dot(fwd2)

				# 偏心撞击对方车尾/车头角时触发真实 PIT 旋转甩尾！
				var other_loc: Vector3 = other_veh.to_local(hit_pos)
				if absf(other_loc.z) > 0.85 and eff_close > 4.5 and not other_veh.is_tank():
					var push_local: Vector3 = other_veh.global_transform.basis.inverse() * (-n_h)
					var pit_torque: float = clampf((other_loc.z * push_local.x - other_loc.x * push_local.z) * eff_close * (m1 / (m1 + m2)) * 0.022, -0.38, 0.38)
					other_veh.rotation.y += pit_torque

				var self_loc: Vector3 = to_local(hit_pos)
				_apply_impact_kick(self_loc, eff_close / 12.0)
				other_veh._apply_impact_kick(other_loc, eff_close / 12.0)

				var is_scrape: bool = (closing_spd < 4.5 and tan_spd > 4.5)
				AudioManager.play_sfx(
					"rim_grind" if is_scrape else ("crash" if eff_close > 7.0 else "crash_light"),
					clampf(-12.5 + rel_vel * 0.38, -11.5, -2.5),
					randf_range(0.92, 1.08)
				)
				if eff_close > 9.5 and (driver_player != null or other_veh.driver_player != null):
					AudioManager.play_tommy_voice("crash", false, 0.55)
				var world_fx: Node = get_parent()
				if world_fx != null:
					WeaponSystem.spawn_impact_sparks(world_fx, hit_pos, Color(1.0, 0.84, 0.42))
				if eff_close > 5.8:
					var self_ratio: float = clampf(m2 / (m1 + m2) * 1.45, 0.35, 1.35)
					var other_ratio: float = clampf(m1 / (m1 + m2) * 1.45, 0.35, 1.35)
					_record_zone_damage(self_loc, eff_close * 0.018 * self_ratio)
					other_veh._record_zone_damage(other_loc, eff_close * 0.018 * other_ratio)
					if eff_close > 15.5 and (driver_player != null or other_veh.driver_player != null):
						GameState.trigger_impact_jolt(0.10)
					if eff_close > 7.0:
						apply_damage(eff_close * 4.2 * self_ratio * collision_damage_mult, hit_pos, other_veh.driver_player)
						other_veh.apply_damage(eff_close * 4.2 * other_ratio * other_veh.collision_damage_mult, hit_pos, driver_player)
				if driver_player != null and driver_player.has_method("add_camera_shake"):
					driver_player.call("add_camera_shake", clampf(rel_vel * 0.017, 0.07, 0.32))
				elif other_veh.driver_player != null and other_veh.driver_player.has_method("add_camera_shake"):
					other_veh.driver_player.call("add_camera_shake", clampf(rel_vel * 0.017, 0.07, 0.32))

				if driver_player != null and other_veh.driver_player == null:
					other_veh.trigger_player_crash_incident(rel_vel, hit_pos, false)
				elif other_veh.driver_player != null and driver_player == null:
					trigger_player_crash_incident(rel_vel, hit_pos, false)
		elif collider is CharacterBody3D and collider != driver_player and collider.has_method("apply_vehicle_hit"):
			if speed_mag >= 1.4:
				collider.call("apply_vehicle_hit", global_position, pre_vel, driver_player)
				# 汽车撞人保持冲量碾压穿过，不会被行人胶囊卡停
				velocity.x = pre_vel.x * 0.94
				velocity.z = pre_vel.z * 0.94
				current_speed = pre_fwd * 0.94
				if driver_player != null and _ped_thud_cd <= 0.0:
					_ped_thud_cd = 0.18
					AudioManager.play_sfx("ped_hit_car", clampf(-9.5 + speed_mag * 0.32, -9.0, -2.5), randf_range(0.92, 1.08))
					if driver_player.has_method("add_camera_shake"):
						driver_player.call("add_camera_shake", clampf(speed_mag * 0.012, 0.06, 0.22))
			elif speed_mag > 0.35:
				var push_away: Vector3 = (collider as Node3D).global_position - global_position
				push_away.y = 0.0
				if push_away.length() > 0.05:
					(collider as Node3D).global_position += push_away.normalized() * 0.25
		elif collider is StaticBody3D:
			var raw_n: Vector3 = col.get_normal()
			if absf(raw_n.y) < 0.35:
				var wall_n := Vector3(raw_n.x, 0.0, raw_n.z).normalized()
				var pre_h := Vector3(pre_vel.x, 0.0, pre_vel.z)
				var normal_spd: float = maxf(0.0, -pre_h.dot(wall_n))
				var tangent_v: Vector3 = pre_h - wall_n * pre_h.dot(wall_n)
				var tangent_spd: float = tangent_v.length()
				var hit_pos_w: Vector3 = col.get_position()
				var loc_w: Vector3 = to_local(hit_pos_w)
				var fwd_h := Vector3(-global_transform.basis.z.x, 0.0, -global_transform.basis.z.z).normalized()

				if normal_spd < 5.8 and tangent_spd > 3.8:
					# 侧面擦墙/护栏刮蹭：保留 ~88% 切向滑行速度不粘墙 + 连续金属火星 + 轻微车身抖动
					var slide_v: Vector3 = tangent_v * 0.88 + wall_n * 1.25
					velocity.x = slide_v.x
					velocity.z = slide_v.z
					current_speed = slide_v.dot(fwd_h)
					if _scrape_fx_cd <= 0.0:
						_scrape_fx_cd = 0.11
						_apply_impact_kick(loc_w, clampf(tangent_spd / 28.0, 0.18, 0.48))
						var world_s: Node = get_parent()
						if world_s != null:
							if domain == "water":
								_spawn_puff(hit_pos_w, Color(0.88, 0.96, 1.0, 0.45), 0.65)
							else:
								WeaponSystem.spawn_impact_sparks(world_s, hit_pos_w, Color(1.0, 0.86, 0.44))
						AudioManager.play_sfx("crash", clampf(-16.0 + tangent_spd * 0.24, -15.0, -8.0), randf_range(1.18, 1.42))
						if driver_player != null and driver_player.has_method("add_camera_shake"):
							driver_player.call("add_camera_shake", clampf(tangent_spd * 0.004, 0.03, 0.09))
						if tangent_spd > 13.5:
							_record_zone_damage(loc_w, tangent_spd * 0.0045 * collision_damage_mult)
							apply_damage(tangent_spd * 0.85 * collision_damage_mult, hit_pos_w, driver_player)
				elif normal_spd >= 4.0 and _collision_fx_cd <= 0.0:
					# 正面/大角度撞墙：真实回弹冲量 + 悬架下压反冲 + 方向性车损 + 火星与镜头震动
					_collision_fx_cd = 0.26
					var rebound_v: Vector3 = tangent_v * 0.68 + wall_n * clampf(normal_spd * 0.24, 1.2, 7.2)
					velocity.x = rebound_v.x
					velocity.z = rebound_v.z
					current_speed = rebound_v.dot(fwd_h)
					_apply_impact_kick(loc_w, clampf(normal_spd / 11.5, 0.35, 1.35))
					var world_c: Node = get_parent()
					if world_c != null:
						if domain == "water":
							_spawn_puff(hit_pos_w, Color(0.90, 0.98, 1.0, 0.58), 1.05)
						else:
							WeaponSystem.spawn_impact_sparks(world_c, hit_pos_w, Color(1.0, 0.80, 0.34))
							if normal_spd > 10.5:
								_spawn_puff(hit_pos_w + Vector3(0.0, 0.35, 0.0), Color(0.76, 0.72, 0.66, 0.44), 0.85)
					AudioManager.play_sfx(
						"crash",
						clampf(-13.0 + normal_spd * 0.46, -12.0, -1.8),
						randf_range(0.76, 1.02)
					)
					if driver_player != null and driver_player.has_method("add_camera_shake"):
						driver_player.call("add_camera_shake", clampf(normal_spd * 0.019, 0.09, 0.38))
					if normal_spd > 15.0 and driver_player != null:
						GameState.trigger_impact_jolt(0.11)
					if normal_spd > 6.5:
						var dmg_mult: float = 0.25 if is_tank() else collision_damage_mult
						_record_zone_damage(loc_w, normal_spd * 0.022 * dmg_mult)
						apply_damage(normal_spd * 5.2 * dmg_mult, hit_pos_w, driver_player)
				elif speed_mag < 4.0 and normal_spd > 0.6:
					current_speed *= 0.35


func _update_transmission(spd_ratio: float, throttle_amt: float) -> void:
	if current_speed < -0.5:
		current_gear = -1
		engine_rpm = clampf(0.28 + absf(current_speed) / 12.2 * 0.68, 0.24, 0.96)
		return
	if absf(current_speed) < 0.35 and throttle_amt < 0.05:
		current_gear = 0
		engine_rpm = lerpf(engine_rpm, 0.22, 0.15)
		return

	var new_gear: int = 6
	for g_idx: int in range(GEAR_RATIOS.size()):
		if spd_ratio < GEAR_RATIOS[g_idx]:
			new_gear = g_idx + 1
			break
	if new_gear > current_gear and current_gear >= 1 and throttle_amt > 0.2:
		_shift_cut_timer = 0.095
		if driver_player != null:
			AudioManager.play_sfx("gear_shift", -13.5, randf_range(0.95, 1.08))
	current_gear = new_gear

	var low_r: float = 0.0 if current_gear <= 1 else GEAR_RATIOS[current_gear - 2] * 0.78
	var high_r: float = GEAR_RATIOS[current_gear - 1]
	var gear_span: float = maxf(0.08, high_r - low_r)
	var raw_rpm: float = clampf((spd_ratio - low_r) / gear_span, 0.0, 1.02)
	var target_rpm: float = 0.26 + raw_rpm * 0.74
	if _shift_cut_timer > 0.0:
		target_rpm *= 0.76
	engine_rpm = lerpf(engine_rpm, target_rpm, 0.26)


func _update_visuals(delta: float, _throttle: float, handbrake: bool, v_lat: float) -> void:
	if visual_root == null:
		return
	_landing_jounce = move_toward(_landing_jounce, 0.0, delta * 1.15)
	var b_cnt: int = get_blown_tire_count()
	var l_b: int = (1 if tire_blown[0] else 0) + (1 if tire_blown[2] else 0)
	var r_b: int = (1 if tire_blown[1] else 0) + (1 if tire_blown[3] else 0)
	var f_b: int = (1 if tire_blown[0] else 0) + (1 if tire_blown[1] else 0)
	var rr_b: int = (1 if tire_blown[2] else 0) + (1 if tire_blown[3] else 0)

	# 爆胎车身塌陷与倾斜：左侧爆胎使左侧车身明显下榻 (+Z roll)，右侧爆胎使右侧下榻 (-Z roll)，钢圈滚动伴随高频颠簸
	var rim_sink_y: float = -0.035 * float(b_cnt)
	var rim_hop_y: float = (
		sin(_rim_grind_phase * 3.8) * 0.014 * float(b_cnt) * clampf(absf(current_speed) / 14.0, 0.0, 1.0)
		if (b_cnt > 0 and is_on_floor())
		else 0.0
	)
	visual_root.position.y = _landing_jounce + rim_sink_y + rim_hop_y

	var blown_tilt_roll: float = float(l_b - r_b) * 0.115
	if b_cnt >= 2 and l_b == r_b and is_on_floor() and absf(current_speed) > 2.0:
		blown_tilt_roll += sin(_rim_grind_phase * 2.4) * 0.042
	var blown_tilt_pitch: float = float(rr_b - f_b) * 0.044
	var dmg_tilt_roll: float = (dmg_left - dmg_right) * 0.032
	var dmg_tilt_pitch: float = -dmg_front * 0.026 + dmg_rear * 0.018

	# 汽车转弯受离心力向外侧倾 (-lateral_g)，加速车头微昂/刹车点头 (+longitudinal_g)，叠加碰撞悬架回弹与受损塌陷
	var target_roll: float = clampf(-lateral_g * roll_factor + blown_tilt_roll + dmg_tilt_roll + _impact_roll, -0.28, 0.28)
	var target_pitch: float = _ground_slope_pitch + blown_tilt_pitch + dmg_tilt_pitch + clampf(longitudinal_g * 0.038, -0.09, 0.09) + _impact_pitch
	if is_motorcycle():
		# 摩托车压弯向弯心倾斜 (+Z 左倾) + 急加速抬车头/急刹前叉下沉 (+longitudinal_g)
		var spd_f: float = clampf(absf(current_speed) / 18.0, 0.0, 1.0)
		target_roll = clampf(steer_input * 0.44 * spd_f + _impact_roll * 0.55, -0.46, 0.46)
		target_pitch = _ground_slope_pitch + clampf(longitudinal_g * 0.048, -0.18, 0.22) + _impact_pitch * 0.65
	if not is_on_floor():
		target_pitch = clampf(atan2(velocity.y, maxf(absf(current_speed), 11.0)) * 0.88, -0.40, 0.44)
		target_roll = clampf(steer_input * -0.10 + blown_tilt_roll * 0.5, -0.20, 0.20)
	visual_root.rotation.z = lerpf(visual_root.rotation.z, target_roll, clampf(delta * 9.0, 0.0, 1.0))
	visual_root.rotation.x = lerpf(visual_root.rotation.x, target_pitch, clampf(delta * 10.5, 0.0, 1.0))
	if not is_motorcycle() and not is_tank():
		var target_sz_z: float = 1.0 - clampf(dmg_front * 0.042 + dmg_rear * 0.022, 0.0, 0.055)
		visual_root.scale.z = lerpf(visual_root.scale.z, target_sz_z, clampf(delta * 8.0, 0.0, 1.0))

	if _cannon_cd > 0.0:
		_cannon_cd = maxf(0.0, _cannon_cd - delta)
	if turret_pivot != null and driver_player != null and is_instance_valid(driver_player):
		var cam_y_val = driver_player.get("cam_yaw")
		if cam_y_val != null:
			var desired_local_yaw: float = wrapf(float(cam_y_val) - global_rotation.y, -PI, PI)
			turret_pivot.rotation.y = lerp_angle(turret_pivot.rotation.y, desired_local_yaw, clampf(delta * 5.2, 0.0, 1.0))

	if fl_pivot != null and fr_pivot != null:
		var spd_r: float = clampf(absf(current_speed) / max_speed, 0.0, 1.0)
		var max_steer_deg: float = lerpf(24.0, 8.5, spd_r) if is_motorcycle() else lerpf(32.0, 14.0, spd_r)
		var drift_cs: float = 0.0
		if not is_motorcycle() and absf(v_lat) > 2.2 and is_on_floor():
			drift_cs = clampf(-v_lat * 0.032, -0.22, 0.22)
		var wheel_yaw: float = clampf(steer_input * deg_to_rad(max_steer_deg) + drift_cs, deg_to_rad(-34.0), deg_to_rad(34.0))
		fl_pivot.rotation.y = wheel_yaw
		if fr_pivot != fl_pivot:
			fr_pivot.rotation.y = wheel_yaw
		if is_motorcycle():
			fl_pivot.rotation.x = 0.0
			fl_pivot.rotation.z = 0.0

	if not wheel_spin_pivots.is_empty():
		for w_i: int in range(wheel_spin_pivots.size()):
			var wsp: Node3D = wheel_spin_pivots[w_i]
			if wsp != null and is_instance_valid(wsp):
				var eff_r: float = 0.23 if (w_i < tire_blown.size() and tire_blown[w_i]) else (0.42 if vehicle_type == "vice_suv" else 0.36)
				wsp.rotation.x -= (current_speed / eff_r) * delta
	else:
		for w_i: int in range(wheel_meshes.size()):
			var w: MeshInstance3D = wheel_meshes[w_i]
			if w != null and is_instance_valid(w):
				var eff_r: float = 0.23 if (w_i < tire_blown.size() and tire_blown[w_i]) else 0.36
				w.rotation.x -= (current_speed / eff_r) * delta

	if tail_light_mat != null:
		tail_light_mat.emission_energy_multiplier = 4.8 if is_braking else 1.5

	_smoke_timer -= delta
	var drifting: bool = ((handbrake and absf(current_speed) > 7.5) or absf(v_lat) > 3.6 or (is_braking and absf(current_speed) > 22.0 and longitudinal_g < -1.3)) and is_on_floor()
	if drifting:
		if driver_player != null:
			AudioManager.play_tire_screech()
		if _smoke_timer <= 0.0:
			_smoke_timer = 0.06
			var rear_base: Vector3 = global_position + global_transform.basis.z * 1.55 + Vector3(0.0, 0.16, 0.0)
			_spawn_puff(rear_base - global_transform.basis.x * 0.85, Color(0.90, 0.90, 0.94, 0.26), 0.55)
			_spawn_puff(rear_base + global_transform.basis.x * 0.85, Color(0.90, 0.90, 0.94, 0.26), 0.55)
	else:
		_emit_progressive_engine_smoke(delta)

	_update_wheel_water_spray(drifting, absf(_throttle))
	_update_rim_sparks(delta)

	if vehicle_type == "vcpd_cruiser" and siren_left_mat != null and siren_right_mat != null:
		var siren_on: bool = (ai_mode == "POLICE_PURSUIT" or ai_mode == "POLICE_ROADBLOCK") or (driver_player != null and GameState.wanted_level > 0)
		if siren_on:
			_siren_phase += delta * 11.0
			var left_bright: bool = sin(_siren_phase) > 0.0
			siren_left_mat.emission_energy_multiplier = 5.6 if left_bright else 0.4
			siren_right_mat.emission_energy_multiplier = 0.4 if left_bright else 5.6
			if siren_omni != null:
				siren_omni.visible = true
				siren_omni.light_color = Color(1.0, 0.12, 0.18) if left_bright else Color(0.14, 0.48, 1.0)
				siren_omni.light_energy = 3.4 if GameState.night_factor > 0.3 else 1.8
		else:
			siren_left_mat.emission_energy_multiplier = 0.35
			siren_right_mat.emission_energy_multiplier = 0.35
			if siren_omni != null:
				siren_omni.visible = false


func _disable_all_dynamic_lights() -> void:
	for ew: CPUParticles3D in wheel_spray_emitters:
		if ew != null and is_instance_valid(ew):
			ew.emitting = false
	for rs: CPUParticles3D in rim_spark_emitters:
		if rs != null and is_instance_valid(rs):
			rs.emitting = false
	if rim_spark_light != null and is_instance_valid(rim_spark_light):
		rim_spark_light.visible = false
	for sp: SpotLight3D in headlight_spots:
		if sp != null and is_instance_valid(sp):
			sp.visible = false
	for hc: MeshInstance3D in headlight_cones:
		if hc != null and is_instance_valid(hc):
			hc.visible = false
	if tail_omni != null and is_instance_valid(tail_omni):
		tail_omni.visible = false
	if underglow_omni != null and is_instance_valid(underglow_omni):
		underglow_omni.visible = false
	if siren_omni != null and is_instance_valid(siren_omni):
		siren_omni.visible = false
	if searchlight_spot != null and is_instance_valid(searchlight_spot):
		searchlight_spot.visible = false
	if searchlight_beam_pivot != null and is_instance_valid(searchlight_beam_pivot):
		searchlight_beam_pivot.visible = false
	if searchlight_ground_disc != null and is_instance_valid(searchlight_ground_disc):
		searchlight_ground_disc.visible = false
	searchlight_active = false
	searchlight_locked_on_player = false


func _update_vehicle_lights() -> void:
	if is_destroyed or is_submerged:
		_disable_all_dynamic_lights()
		return
	var nf: float = GameState.night_factor
	var is_player_veh: bool = (driver_player != null and is_instance_valid(driver_player))
	var dist_p: float = 0.0
	if not is_player_veh and GameState.player != null and is_instance_valid(GameState.player):
		dist_p = global_position.distance_to(GameState.player.global_position)

	var active_veh: bool = is_player_veh or has_ai_driver or ai_mode == "POLICE_ROADBLOCK" or _hazard_timer > 0.0
	var storm_dim: float = maxf(nf, GameState.rain_intensity * 0.72)
	var lights_on: bool = (storm_dim > 0.16) and active_veh and (is_player_veh or dist_p < 96.0)

	var both_hl_broken: bool = headlight_broken[0] and headlight_broken[1]
	var one_hl_broken: bool = headlight_broken[0] or headlight_broken[1]
	if head_light_mat != null:
		if both_hl_broken:
			head_light_mat.emission_energy_multiplier = 0.08
		elif one_hl_broken:
			head_light_mat.emission_energy_multiplier = ((3.4 if lights_on else 0.85) if active_veh else 0.20)
		else:
			head_light_mat.emission_energy_multiplier = (5.6 if lights_on else 1.4) if active_veh else 0.35

	var real_spot_ok: bool = lights_on and (is_player_veh or dist_p < 32.0)
	var flicker_on: bool = sin(_headlight_flicker_phase) * cos(_headlight_flicker_phase * 0.37) > 0.35
	for sp_i: int in range(headlight_spots.size()):
		var sp: SpotLight3D = headlight_spots[sp_i]
		if sp != null and is_instance_valid(sp):
			var hl_idx: int = clampi(sp_i, 0, 1)
			var broken_here: bool = headlight_broken[hl_idx]
			var show_this_hl: bool = real_spot_ok and (not broken_here or (dmg_front < 0.65 and hp > max_hp * 0.28 and flicker_on))
			sp.visible = show_this_hl
			if show_this_hl:
				var dmg_dim: float = 0.42 if broken_here else (0.72 if (hp < max_hp * 0.40 and not flicker_on) else 1.0)
				sp.light_energy = (4.6 if is_player_veh else 2.8) * clampf(storm_dim * 1.25, 0.35, 1.0) * dmg_dim
				sp.spot_range = 56.0 if is_player_veh else 26.0

	var show_cones: bool = lights_on and storm_dim > 0.28 and (is_player_veh or dist_p < 68.0)
	for hc: MeshInstance3D in headlight_cones:
		if hc != null and is_instance_valid(hc):
			hc.visible = show_cones

	if tail_omni != null and is_instance_valid(tail_omni):
		var show_tail: bool = active_veh and (is_player_veh or (is_braking and dist_p < 26.0))
		tail_omni.visible = show_tail
		if show_tail:
			tail_omni.light_energy = (2.85 if is_braking else 0.92 * nf)
			tail_omni.omni_range = 7.2 if is_braking else 5.0

	if underglow_omni != null and is_instance_valid(underglow_omni):
		var show_ug: bool = (nf > 0.42) and is_player_veh
		underglow_omni.visible = show_ug
		if show_ug:
			var ug_f: float = clampf((nf - 0.42) / 0.58, 0.0, 1.0)
			underglow_omni.light_energy = 1.45 * ug_f
	if underglow_mat != null:
		var ug_emit: float = clampf((nf - 0.42) / 0.58, 0.0, 1.0)
		underglow_mat.emission_enabled = ug_emit > 0.02
		underglow_mat.emission_energy_multiplier = 2.6 * ug_emit

	if blinker_mat != null:
		if _hazard_timer > 0.0:
			var blink_on: bool = sin(_hazard_phase) > 0.0
			blinker_mat.emission_energy_multiplier = 5.6 if blink_on else 0.12
		else:
			blinker_mat.emission_energy_multiplier = 2.4 if lights_on else 0.9


func trigger_player_crash_incident(impact_spd: float, _hit_pos: Vector3, from_attack: bool) -> void:
	if is_destroyed or is_submerged or domain != "land" or not has_ai_driver or driver_player != null or _incident_triggered:
		return
	if vehicle_type == "vcpd_cruiser" or is_police or ai_mode == "POLICE_PURSUIT":
		if from_attack:
			_incident_triggered = true
			ai_mode = "POLICE_PURSUIT"
			cop_crew = maxi(cop_crew, 2)
			GameState.evaluate_crime("shoot_police", global_position)
		else:
			var res: String = GameState.evaluate_crime("ram_police_car", global_position, {"impact_speed": impact_spd})
			if res == "police_direct":
				_incident_triggered = true
				ai_mode = "POLICE_PURSUIT"
				cop_crew = maxi(cop_crew, 2)
				AudioManager.play_sfx("horn", -4.0, 1.15)
		return

	# 原版罪恶都市真实交通反应：普通轻刮蹭 AI 司机会按喇叭大骂并猛踩油门开走，不再动不动把空车丢在快车道中央堵死整条路！
	if not from_attack and impact_spd < 9.5:
		trigger_traffic_panic(global_position)
		return

	_incident_triggered = true
	_incident_impact_spd = impact_spd
	_incident_from_attack = from_attack
	_hazard_timer = 22.0
	_hazard_phase = 0.0
	ai_mode = "INCIDENT_STOP"
	_incident_exit_delay = 0.30
	current_speed *= 0.25
	AudioManager.play_vehicle_horn(vehicle_type, -5.5)


func trigger_traffic_panic(_threat_pos: Vector3) -> void:
	if is_destroyed or is_submerged or domain != "land" or not has_ai_driver or driver_player != null:
		return
	if ai_mode in ["TRAFFIC", "TRAFFIC_PANIC"]:
		ai_mode = "TRAFFIC_PANIC"
		_panic_timer = maxf(_panic_timer, 12.0)
		if _blocked_horn_cd <= 0.0:
			_blocked_horn_cd = 2.6
			AudioManager.play_vehicle_horn(vehicle_type, -8.5)


func react_to_nearby_horn(_from_pos: Vector3) -> void:
	if is_destroyed or is_submerged or not has_ai_driver or driver_player != null:
		return
	if ai_mode == "TRAFFIC" and absf(current_speed) < 2.0 and _blocked_horn_cd <= 0.0:
		_blocked_horn_cd = 3.2
		AudioManager.play_vehicle_horn(vehicle_type, -9.5)


func _exit_driver_for_incident() -> void:
	if not has_ai_driver or driver_player != null or is_destroyed or is_submerged:
		ai_mode = "PARKED"
		return
	has_ai_driver = false
	_sync_ai_driver_visual()
	ai_mode = "PARKED"
	current_speed = 0.0
	velocity.x = 0.0
	velocity.z = 0.0
	AudioManager.play_vehicle_door(vehicle_type, true)

	if GameState.spawner == null or not GameState.spawner.has_method("spawn_npc"):
		return
	var exit_pos: Vector3 = _find_safe_exit_pos()
	if GameState.is_water_xz(exit_pos.x, exit_pos.z):
		return
	var driver_npc: NpcActor = GameState.spawner.call("spawn_npc", "civ", exit_pos, "", _ai_driver_seed) as NpcActor
	if driver_npc == null:
		return

	# 根据车型与车主性格决定：超跑/敞篷车或遭枪击倾向掏手机拍照报警，肌肉车/越野车倾向当街下车理论甚至挥拳路怒！
	var call_911: bool = _incident_from_attack
	if driver_personality == "argue":
		call_911 = false
	elif driver_personality == "call_police":
		call_911 = true
	elif not call_911:
		if vehicle_type in ["vipera_gt", "ocean_cabrio"]:
			call_911 = (absi(get_instance_id()) % 3 != 0)
		else:
			call_911 = (absi(get_instance_id()) % 3 == 0)
	var is_hothead: bool = vehicle_type in ["sabre_muscle", "vice_suv"]
	driver_npc.start_crash_driver_reaction("call_police" if call_911 else "argue", _incident_impact_spd, is_hothead)


func _spawn_puff(pos: Vector3, col: Color, end_scale: float) -> void:
	var world_p: Node = get_parent()
	if world_p == null:
		return
	var puff := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.55, 0.55)
	puff.mesh = qm
	puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.no_depth_test = false
	mat.albedo_texture = _get_soft_mist_tex()
	mat.albedo_color = Color(col.r, col.g, col.b, clampf(col.a * 1.45, 0.0, 0.96))
	puff.material_override = mat
	world_p.add_child(puff)
	puff.global_position = pos
	var dur: float = 0.52 if domain != "water" else 0.42
	var drift: Vector3 = Vector3(randf_range(-0.35, 0.35), 1.05 if domain == "water" else 1.55, randf_range(-0.35, 0.35))
	var tw: Tween = world_p.create_tween()
	tw.set_parallel(true)
	tw.tween_property(puff, "global_position", pos + drift, dur)
	tw.tween_property(puff, "scale", Vector3.ONE * end_scale * 2.4, dur)
	tw.tween_property(mat, "albedo_color", Color(col.r, col.g, col.b, 0.0), dur)
	tw.chain().tween_callback(puff.queue_free)


static var _soft_mist_tex: GradientTexture2D = null


static func _get_soft_mist_tex() -> GradientTexture2D:
	if _soft_mist_tex != null:
		return _soft_mist_tex
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.24, 0.52, 0.80, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.46),
		Color(1.0, 1.0, 1.0, 0.28),
		Color(1.0, 1.0, 1.0, 0.11),
		Color(1.0, 1.0, 1.0, 0.02),
		Color(1.0, 1.0, 1.0, 0.0),
	])
	_soft_mist_tex = GradientTexture2D.new()
	_soft_mist_tex.width = 64
	_soft_mist_tex.height = 64
	_soft_mist_tex.fill = GradientTexture2D.FILL_RADIAL
	_soft_mist_tex.fill_from = Vector2(0.5, 0.5)
	_soft_mist_tex.fill_to = Vector2(0.5, 0.0)
	_soft_mist_tex.gradient = grad
	return _soft_mist_tex


func _setup_wheel_water_spray(sz: Vector3) -> void:
	var wx: float = sz.x * 0.46
	var wz_f: float = -sz.z * 0.31 + 0.24
	var wz_r: float = sz.z * 0.31 + 0.28
	var offsets: Array[Vector3] = [
		Vector3(-wx, 0.16, wz_f),
		Vector3(wx, 0.16, wz_f),
		Vector3(-wx, 0.18, wz_r),
		Vector3(wx, 0.18, wz_r),
	]
	var spray_mat := StandardMaterial3D.new()
	spray_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spray_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	spray_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	spray_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	spray_mat.vertex_color_use_as_albedo = true
	spray_mat.albedo_texture = _get_soft_mist_tex()

	var quad := QuadMesh.new()
	quad.size = Vector2(0.88, 0.88)
	quad.material = spray_mat

	var mist_ramp := Gradient.new()
	mist_ramp.offsets = PackedFloat32Array([0.0, 0.20, 0.65, 1.0])
	mist_ramp.colors = PackedColorArray([
		Color(0.68, 0.86, 1.0, 0.12),
		Color(0.72, 0.89, 1.0, 0.40),
		Color(0.66, 0.84, 0.98, 0.18),
		Color(0.60, 0.80, 0.96, 0.0),
	])

	for idx: int in range(4):
		var cp := CPUParticles3D.new()
		cp.name = "WheelSpray_%d" % idx
		cp.position = offsets[idx]
		cp.emitting = false
		cp.amount = 30 if idx >= 2 else 18
		cp.lifetime = 0.34
		cp.local_coords = false
		cp.mesh = quad
		cp.color_ramp = mist_ramp
		cp.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		cp.emission_sphere_radius = 0.12
		var side_sign: float = -1.0 if (idx % 2 == 0) else 1.0
		cp.direction = Vector3(side_sign * 0.32, 0.36, 1.0).normalized()
		cp.spread = 20.0
		cp.gravity = Vector3(0.0, -11.5, 0.0)
		cp.initial_velocity_min = 4.5
		cp.initial_velocity_max = 8.5
		cp.damping_min = 3.0
		cp.damping_max = 5.2
		cp.scale_amount_min = 0.50
		cp.scale_amount_max = 1.65
		cp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(cp)
		wheel_spray_emitters.append(cp)


func _update_wheel_water_spray(drifting: bool, throttle_mag: float) -> void:
	if wheel_spray_emitters.is_empty():
		return
	var rain_amt: float = GameState.rain_intensity
	var wetness: float = GameState.road_wetness
	var abs_spd: float = absf(current_speed)
	var is_player_veh: bool = (driver_player != null and is_instance_valid(driver_player))
	var near_cam: bool = is_player_veh
	if not near_cam and GameState.player != null and is_instance_valid(GameState.player):
		near_cam = global_position.distance_squared_to(GameState.player.global_position) < 32.0 * 32.0

	var should_spray: bool = (
		not is_destroyed
		and not is_submerged
		and is_on_floor()
		and near_cam
		and abs_spd > 5.8
		and (rain_amt > 0.08 or wetness > 0.68)
	)
	var rev_sign: float = 1.0 if current_speed >= -0.2 else -1.0
	var wet_factor: float = clampf(rain_amt * 0.85 + wetness * 0.35, 0.25, 1.15)
	var speed_t: float = clampf((abs_spd - 5.8) / 28.0, 0.12, 1.0)

	for idx: int in range(wheel_spray_emitters.size()):
		var cp: CPUParticles3D = wheel_spray_emitters[idx]
		if cp == null or not is_instance_valid(cp):
			continue
		var wheel_on: bool = should_spray and (is_player_veh or idx >= 2)
		cp.emitting = wheel_on
		if wheel_on:
			var side_sign: float = -1.0 if (idx % 2 == 0) else 1.0
			var rear_boost: float = (1.35 if (drifting or throttle_mag > 0.65) else 1.08) if idx >= 2 else 0.85
			cp.direction = Vector3(side_sign * (0.44 if drifting else 0.30), 0.36, rev_sign).normalized()
			var base_v: float = clampf(abs_spd * 0.42 * rear_boost * wet_factor, 2.8, 16.0)
			cp.initial_velocity_min = base_v * 0.65
			cp.initial_velocity_max = base_v * 1.15
			cp.scale_amount_min = lerpf(0.32, 0.72, speed_t)
			cp.scale_amount_max = lerpf(0.65, 2.25, speed_t) * wet_factor

	# 碾压积水水洼时的双侧柔边扇形飞溅大水花与水浪声（仅玩家车辆触发，避免远景 AI 车高频生成临时网格）
	if is_player_veh and should_spray and abs_spd > 11.0 and (rain_amt > 0.15 or wetness > 0.78) and _puddle_splash_cd <= 0.0:
		var px: float = global_position.x
		var pz: float = global_position.z
		var puddle_wave: float = sin(px * 0.11 + 1.7) * cos(pz * 0.09 - 0.8) + 0.5 * sin((px + pz) * 0.23)
		if puddle_wave > 0.32:
			_puddle_splash_cd = clampf(0.24 - abs_spd * 0.003, 0.09, 0.24)
			_spawn_puddle_splash_fan(abs_spd, wet_factor)
			if is_player_veh and abs_spd > 12.0:
				AudioManager.play_water_splash(clampf(-15.0 + abs_spd * 0.16, -14.0, -7.5))


func _spawn_puddle_splash_fan(abs_spd: float, wet_factor: float) -> void:
	var world_p: Node = get_parent()
	if world_p == null:
		return
	var right_v: Vector3 = global_transform.basis.x
	var back_v: Vector3 = global_transform.basis.z * (1.0 if current_speed >= 0.0 else -1.0)
	var fan_scale: float = clampf((abs_spd / 22.0) * wet_factor, 0.55, 1.55)
	for side_s: float in [-1.0, 1.0]:
		for drop_i: int in range(3):
			var origin: Vector3 = global_position + right_v * (side_s * 1.04) - back_v * (0.65 - float(drop_i) * 0.75) + Vector3(0.0, 0.20, 0.0)
			var burst := MeshInstance3D.new()
			var qm := QuadMesh.new()
			qm.size = Vector2(0.85, 0.85)
			burst.mesh = qm
			var mat := StandardMaterial3D.new()
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			mat.albedo_texture = _get_soft_mist_tex()
			mat.albedo_color = Color(0.76, 0.92, 1.0, 0.52)
			burst.material_override = mat
			world_p.add_child(burst)
			burst.global_position = origin
			var spread_up: float = 1.15 + float(drop_i) * 0.32
			var target_p: Vector3 = origin + (right_v * side_s * (2.2 + float(drop_i) * 0.45) + back_v * 2.1 + Vector3(0.0, spread_up, 0.0)) * fan_scale
			var tw: Tween = world_p.create_tween()
			tw.set_parallel(true)
			tw.tween_property(burst, "global_position", target_p, 0.32)
			tw.tween_property(burst, "scale", Vector3.ONE * (2.1 * fan_scale), 0.32)
			tw.tween_property(mat, "albedo_color", Color(0.76, 0.92, 1.0, 0.0), 0.32)
			tw.chain().tween_callback(burst.queue_free)


func repair_full() -> void:
	hp = max_hp
	fuel_pct = 100.0
	front_crumple = 0.0
	dmg_front = 0.0
	dmg_rear = 0.0
	dmg_left = 0.0
	dmg_right = 0.0
	headlight_broken = [false, false]
	is_destroyed = false
	is_on_fire = false
	_wreck_smoke_timer = 0.0
	_impact_pitch = 0.0
	_impact_roll = 0.0
	_impact_pitch_vel = 0.0
	_impact_roll_vel = 0.0
	_incident_triggered = false
	_hazard_timer = 0.0
	if _fire_light != null and is_instance_valid(_fire_light):
		_fire_light.queue_free()
		_fire_light = null
	if visual_root != null and is_instance_valid(visual_root):
		visual_root.scale = Vector3.ONE
	if _damage_fx_root != null and is_instance_valid(_damage_fx_root):
		_damage_fx_root.visible = false
	if body_paint_mat != null:
		body_paint_mat.albedo_color = paint_color
		body_paint_mat.roughness = _body_paint_base_rough
		body_paint_mat.metallic = _body_paint_base_metal
		body_paint_mat.clearcoat_enabled = true
		body_paint_mat.clearcoat_roughness = 0.04
	if siren_left_mat != null:
		siren_left_mat.albedo_color = Color(1.0, 0.12, 0.18)
		siren_left_mat.emission_enabled = true
		siren_left_mat.emission_energy_multiplier = 2.2
	if siren_right_mat != null:
		siren_right_mat.albedo_color = Color(0.12, 0.48, 1.0)
		siren_right_mat.emission_enabled = true
		siren_right_mat.emission_energy_multiplier = 2.2
	for entry: Dictionary in glb_all_mats:
		var m: StandardMaterial3D = entry.get("mat", null) as StandardMaterial3D
		if m != null:
			m.albedo_color = entry["base_col"]
			m.roughness = float(entry["base_rough"])
			m.metallic = float(entry["base_metal"])
			m.clearcoat_enabled = bool(entry["base_cc"])
			m.clearcoat_roughness = float(entry["base_cc_rough"])
	_last_applied_dmg_tier = -1.0
	repair_all_tires()


func get_blown_tire_count() -> int:
	var c: int = 0
	for b: bool in tire_blown:
		if b:
			c += 1
	return c


func get_blown_tires_summary() -> String:
	var names: Array[String] = []
	for i: int in range(mini(tire_blown.size(), WHEEL_LABELS.size())):
		if tire_blown[i]:
			names.append(WHEEL_LABELS[i].replace("轮", ""))
	return "·".join(names)


func get_wheel_world_pos(idx: int) -> Vector3:
	if idx >= 0 and idx < wheel_meshes.size() and wheel_meshes[idx] != null and is_instance_valid(wheel_meshes[idx]):
		return wheel_meshes[idx].global_position
	var cfg_sz: Vector3 = ARCHETYPES[vehicle_type]["size"]
	var wx: float = cfg_sz.x * 0.46 * (-1.0 if idx % 2 == 0 else 1.0)
	var wz: float = cfg_sz.z * 0.31 * (-1.0 if idx < 2 else 1.0)
	return to_global(Vector3(wx, 0.36, wz))


func repair_all_tires() -> void:
	tire_blown = [false, false, false, false]
	for w: MeshInstance3D in wheel_meshes:
		if w == null or not is_instance_valid(w):
			continue
		var tr: Node3D = w.get_node_or_null("TireRubber") as Node3D
		if tr != null:
			tr.visible = true
		var ts: Node3D = w.get_node_or_null("TireShred") as Node3D
		if ts != null:
			ts.visible = false
	for rs: CPUParticles3D in rim_spark_emitters:
		if rs != null and is_instance_valid(rs):
			rs.emitting = false
	if rim_spark_light != null and is_instance_valid(rim_spark_light):
		rim_spark_light.visible = false


func _setup_rim_spark_emitters(sz: Vector3) -> void:
	var wx: float = sz.x * 0.47
	var wz_f: float = -sz.z * 0.31 + 0.08
	var wz_r: float = sz.z * 0.31 + 0.08
	var offsets: Array[Vector3] = [
		Vector3(-wx, 0.06, wz_f),
		Vector3(wx, 0.06, wz_f),
		Vector3(-wx, 0.06, wz_r),
		Vector3(wx, 0.06, wz_r),
	]

	var spark_mat := StandardMaterial3D.new()
	spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	spark_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	spark_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	spark_mat.vertex_color_use_as_albedo = true

	var spark_needle := CylinderMesh.new()
	spark_needle.top_radius = 0.004
	spark_needle.bottom_radius = 0.021
	spark_needle.height = 0.38
	spark_needle.radial_segments = 6
	spark_needle.rings = 1
	spark_needle.material = spark_mat

	var spark_ramp := Gradient.new()
	spark_ramp.offsets = PackedFloat32Array([0.0, 0.22, 0.65, 1.0])
	spark_ramp.colors = PackedColorArray([
		Color(1.0, 0.80, 0.22, 1.0),
		Color(1.0, 0.48, 0.06, 0.96),
		Color(0.98, 0.24, 0.02, 0.78),
		Color(0.88, 0.10, 0.01, 0.0),
	])

	for idx: int in range(4):
		var cp := CPUParticles3D.new()
		cp.name = "RimSpark_%d" % idx
		cp.position = offsets[idx]
		cp.emitting = false
		cp.amount = 64
		cp.lifetime = 0.32
		cp.local_coords = false
		cp.particle_flag_align_y = true
		cp.mesh = spark_needle
		cp.color_ramp = spark_ramp
		cp.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		cp.emission_sphere_radius = 0.05
		var side_sign: float = -1.0 if (idx % 2 == 0) else 1.0
		cp.direction = Vector3(side_sign * 0.28, 0.34, 1.0).normalized()
		cp.spread = 24.0
		cp.gravity = Vector3(0.0, -14.5, 0.0)
		cp.initial_velocity_min = 6.5
		cp.initial_velocity_max = 15.5
		cp.damping_min = 1.5
		cp.damping_max = 3.2
		cp.scale_amount_min = 0.55
		cp.scale_amount_max = 1.45
		cp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(cp)
		rim_spark_emitters.append(cp)

	rim_spark_light = OmniLight3D.new()
	rim_spark_light.light_color = Color(1.0, 0.56, 0.14)
	rim_spark_light.light_energy = 2.4
	rim_spark_light.light_specular = 1.45
	rim_spark_light.omni_range = 5.2
	rim_spark_light.omni_attenuation = 1.35
	rim_spark_light.shadow_enabled = false
	rim_spark_light.visible = false
	add_child(rim_spark_light)


func _update_rim_sparks(_delta: float) -> void:
	if rim_spark_emitters.is_empty():
		return
	var abs_spd: float = absf(current_speed)
	var is_player_veh: bool = (driver_player != null and is_instance_valid(driver_player))
	var near_cam: bool = is_player_veh
	if not near_cam and GameState.player != null and is_instance_valid(GameState.player):
		near_cam = global_position.distance_to(GameState.player.global_position) < 88.0

	var any_sparking: bool = false
	var spark_light_sum := Vector3.ZERO
	var spark_count: int = 0
	var rev_sign: float = 1.0 if current_speed >= -0.2 else -1.0

	for idx: int in range(mini(rim_spark_emitters.size(), tire_blown.size())):
		var cp: CPUParticles3D = rim_spark_emitters[idx]
		if cp == null or not is_instance_valid(cp):
			continue
		var active_rim: bool = (
			tire_blown[idx]
			and not is_destroyed
			and not is_submerged
			and is_on_floor()
			and near_cam
			and abs_spd > 2.2
		)
		cp.emitting = active_rim
		if active_rim:
			any_sparking = true
			spark_light_sum += cp.position
			spark_count += 1
			var side_sign: float = -1.0 if (idx % 2 == 0) else 1.0
			cp.direction = Vector3(side_sign * 0.34, 0.32, rev_sign).normalized()
			var base_v: float = clampf(abs_spd * 0.58, 5.2, 21.0)
			cp.initial_velocity_min = base_v * 0.62
			cp.initial_velocity_max = base_v * 1.25
			cp.scale_amount_max = lerpf(0.75, 1.55, clampf(abs_spd / 28.0, 0.0, 1.0))

	if rim_spark_light != null and is_instance_valid(rim_spark_light):
		rim_spark_light.visible = any_sparking
		if any_sparking and spark_count > 0:
			rim_spark_light.position = (spark_light_sum / float(spark_count)) + Vector3(0.0, 0.14, 0.0)
			rim_spark_light.light_energy = randf_range(1.65, 3.35) * clampf(abs_spd / 16.0, 0.45, 1.25)

	if any_sparking:
		if is_player_veh or (GameState.player != null and global_position.distance_to(GameState.player.global_position) < 28.0):
			AudioManager.play_rim_grind(lerpf(0.88, 1.26, clampf(abs_spd / 32.0, 0.0, 1.0)))
		if _rim_streak_cd <= 0.0 and abs_spd > 7.5:
			_rim_streak_cd = 0.075
			_spawn_rim_spark_streaks(rev_sign, abs_spd)


func _spawn_rim_spark_streaks(rev_sign: float, abs_spd: float) -> void:
	var world_p: Node3D = get_parent() as Node3D
	if world_p == null:
		return
	var back_dir: Vector3 = (global_transform.basis.z * rev_sign).normalized()
	var right_dir: Vector3 = global_transform.basis.x.normalized()
	for idx: int in range(tire_blown.size()):
		if not tire_blown[idx]:
			continue
		var w_pos: Vector3 = get_wheel_world_pos(idx)
		w_pos.y = maxf(global_position.y + 0.05, w_pos.y - 0.22)
		var side_s: float = -1.0 if (idx % 2 == 0) else 1.0
		for _s_i: int in range(2):
			var streak := MeshInstance3D.new()
			streak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var bm := BoxMesh.new()
			bm.size = Vector3(0.022, 0.022, randf_range(0.32, 0.62))
			streak.mesh = bm
			var smat := StandardMaterial3D.new()
			smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			smat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			smat.albedo_color = Color(1.0, randf_range(0.46, 0.74), 0.06, 0.98)
			streak.material_override = smat
			world_p.add_child(streak)
			streak.global_position = w_pos
			var fly_dir: Vector3 = (back_dir + right_dir * (side_s * randf_range(0.12, 0.55)) + Vector3(0.0, randf_range(0.14, 0.48), 0.0)).normalized()
			var end_p: Vector3 = w_pos + fly_dir * clampf(abs_spd * 0.14, 1.4, 3.8)
			end_p.y = maxf(global_position.y + 0.03, end_p.y - 0.35)
			streak.look_at_from_position(w_pos, w_pos + fly_dir, Vector3.UP)
			var tw: Tween = world_p.create_tween()
			tw.set_parallel(true)
			tw.tween_property(streak, "global_position", end_p, 0.16)
			tw.tween_property(smat, "albedo_color", Color(1.0, 0.28, 0.05, 0.0), 0.16)
			tw.chain().tween_callback(streak.queue_free)


func blow_tire(idx: int, attacker: Node = null, from_spike_strip: bool = false) -> bool:
	if domain != "land" or is_destroyed or idx < 0 or idx >= 4 or tire_blown[idx]:
		return false
	tire_blown[idx] = true
	if idx < wheel_meshes.size() and wheel_meshes[idx] != null and is_instance_valid(wheel_meshes[idx]):
		var w_node: MeshInstance3D = wheel_meshes[idx]
		var tr: Node3D = w_node.get_node_or_null("TireRubber") as Node3D
		if tr != null:
			tr.visible = false
		var ts: Node3D = w_node.get_node_or_null("TireShred") as Node3D
		if ts != null:
			ts.visible = true

	var w_pos: Vector3 = get_wheel_world_pos(idx)
	AudioManager.play_sfx("tire_pop", -2.2, randf_range(0.92, 1.12))
	_spawn_puff(w_pos, Color(0.92, 0.94, 0.98, 0.68), 0.92)

	var world_p: Node3D = get_parent() as Node3D
	if world_p != null:
		WeaponSystem.spawn_impact_sparks(world_p, Vector3(w_pos.x, maxf(global_position.y + 0.06, w_pos.y - 0.16), w_pos.z))
		var side_out: float = -1.0 if (idx % 2 == 0) else 1.0
		var r_basis: Vector3 = global_transform.basis.x.normalized()
		for ch_i: int in range(5):
			var chunk := MeshInstance3D.new()
			var cbox := BoxMesh.new()
			cbox.size = Vector3(0.08, 0.045, 0.14)
			chunk.mesh = cbox
			var cmat := StandardMaterial3D.new()
			cmat.albedo_color = Color(0.08, 0.08, 0.10)
			cmat.roughness = 0.88
			chunk.material_override = cmat
			world_p.add_child(chunk)
			chunk.global_position = w_pos
			var throw_v: Vector3 = (
				r_basis * (side_out * randf_range(1.8, 4.2))
				+ Vector3(randf_range(-1.4, 1.4), randf_range(2.2, 4.4), randf_range(-1.4, 1.4))
			)
			var mid_p: Vector3 = w_pos + throw_v * 0.22
			var land_p: Vector3 = Vector3(w_pos.x + throw_v.x * 0.46, global_position.y + 0.04, w_pos.z + throw_v.z * 0.46)
			var tw: Tween = world_p.create_tween()
			tw.tween_property(chunk, "global_position", mid_p, 0.16)
			tw.parallel().tween_property(chunk, "rotation_degrees", Vector3(240.0, 190.0, 310.0) * float(ch_i + 1) * 0.4, 0.16)
			tw.tween_property(chunk, "global_position", land_p, 0.22)
			tw.tween_interval(1.2)
			tw.tween_callback(chunk.queue_free)

	# 爆胎瞬间底盘猛烈下沉顿挫 + 高速行驶时产生明显侧向甩尾偏转冲击
	_landing_jounce = minf(_landing_jounce, -0.095)
	var side_s: float = -1.0 if (idx % 2 == 0) else 1.0
	if absf(current_speed) > 6.5:
		var kick_lat: float = side_s * clampf(absf(current_speed) * 0.26, 2.4, 8.2)
		velocity += global_transform.basis.x.normalized() * kick_lat
		rotation.y -= side_s * clampf(absf(current_speed) * 0.0045, 0.035, 0.15)

	if driver_player != null and is_instance_valid(driver_player):
		if driver_player.has_method("add_camera_shake"):
			driver_player.call("add_camera_shake", 0.28)
		var total_b: int = get_blown_tire_count()
		if from_spike_strip:
			GameState.show_banner(
				"SPIKE STRIP HIT!",
				"碾中 VCPD 破胎钉刺带！轮胎爆裂 (%d/4 · %s) · 钢圈着地冒火打滑" % [total_b, get_blown_tires_summary()],
				Color(1.0, 0.34, 0.24)
			)
			if _spike_banner_cd <= 0.0:
				_spike_banner_cd = 0.85
				GameState.push_feed(
					"VCPD 钉刺带破胎",
					"车轮碾过路障破胎钢钉爆裂！车身倾斜冒火星失控，可驶入 Pay 'n' Spray 修复换新胎",
					Color(1.0, 0.42, 0.26)
				)
		else:
			GameState.push_feed(
				"载具轮胎被打爆",
				"【%s】中弹爆裂 (%d/4)！车身向%s塌陷冒火星，抓地力大幅下降！" % [
					WHEEL_LABELS[idx],
					total_b,
					"左" if idx % 2 == 0 else "右"
				],
				Color(1.0, 0.52, 0.22)
			)
	elif attacker == GameState.player:
		GameState.notify_hit(false)
		GameState.push_feed(
			"精准破胎射击",
			"一枪打爆 %s 的【%s】！对方钢圈擦地冒火星失控甩尾！" % [display_name, WHEEL_LABELS[idx]],
			Color(1.0, 0.78, 0.22)
		)
		if vehicle_type == "vcpd_cruiser" or is_police:
			GameState.evaluate_crime("shoot_police", global_position)
	return true


func try_puncture_wheel_near(hit_pos: Vector3, seg_start: Vector3 = Vector3.INF, attacker: Node = null) -> int:
	if domain != "land" or is_destroyed or is_tank():
		return -1
	var best_idx: int = -1
	var best_score: float = 0.88
	for i: int in range(4):
		if tire_blown[i]:
			continue
		var wp: Vector3 = get_wheel_world_pos(i)
		var d_hit: float = wp.distance_to(hit_pos)
		var d_seg: float = 999.0
		if seg_start != Vector3.INF:
			var closest_pt: Vector3 = Geometry3D.get_closest_point_to_segment(wp, seg_start, hit_pos)
			d_seg = closest_pt.distance_to(wp)
		var score: float = minf(d_hit, d_seg + d_hit * 0.32)
		if (d_hit <= 0.70 or (d_seg <= 0.44 and d_hit <= 1.25)) and score < best_score:
			best_score = score
			best_idx = i
	if best_idx >= 0:
		blow_tire(best_idx, attacker, false)
	return best_idx


func set_paint_color(new_col: Color) -> void:
	paint_color = new_col
	if body_paint_mat != null:
		body_paint_mat.albedo_color = new_col
	for pm: StandardMaterial3D in glb_paint_mats:
		if pm != null:
			pm.albedo_color = Color.WHITE.lerp(new_col, 0.42)
	for entry: Dictionary in glb_all_mats:
		if bool(entry.get("is_paint", false)):
			entry["base_col"] = Color.WHITE.lerp(new_col, 0.42)
	var comp_glow: Color = Color(0.05, 0.96, 0.90) if (new_col.r > 0.65 and new_col.b > 0.35) else (
		Color(1.0, 0.20, 0.72) if new_col.g > 0.65 else Color(0.24, 0.88, 1.0)
	)
	if underglow_mat != null:
		underglow_mat.albedo_color = comp_glow
		underglow_mat.emission = comp_glow
	if underglow_omni != null and is_instance_valid(underglow_omni):
		underglow_omni.light_color = comp_glow


func _compute_marine_ai(delta: float) -> Vector2:
	if _turn_cooldown > 0.0:
		_turn_cooldown -= delta
	var fwd := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
	var probe_pt: Vector3 = global_position + fwd * 18.0
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var gq := PhysicsRayQueryParameters3D.create(Vector3(probe_pt.x, 1.3, probe_pt.z), Vector3(probe_pt.x, -2.0, probe_pt.z), 1)
	var hit_land: bool = not space.intersect_ray(gq).is_empty() and float(space.intersect_ray(gq)["position"].y) > -0.35
	if hit_land or absf(global_position.z) > 435.0:
		if _turn_cooldown <= 0.0:
			rotation.y += PI
			_turn_cooldown = 3.2
	var target_spd: float = 14.5 if vehicle_type == "jet_speedboat" else 10.5
	return Vector2(clampf((target_spd - current_speed) * 0.16, -0.3, 0.52), 0.0)


func _compute_police_marine_ai() -> Vector2:
	if GameState.player == null or not is_instance_valid(GameState.player) or GameState.wanted_level <= 0:
		ai_mode = "MARINE_CRUISE"
		return Vector2(0.35, 0.0)
	var to_p: Vector3 = GameState.player.global_position - global_position
	to_p.y = 0.0
	var dist: float = to_p.length()
	if dist < 12.0:
		return Vector2(-0.25, 0.0)
	var fwd := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
	var right := Vector3(cos(rotation.y), 0.0, -sin(rotation.y))
	var probe_pt: Vector3 = global_position + fwd * 16.0
	if not GameState.is_water_xz(probe_pt.x, probe_pt.z):
		return Vector2(-0.4, 0.85)
	var dir: Vector3 = to_p.normalized()
	var steer_cmd: float = clampf(-right.dot(dir) * 2.2, -1.0, 1.0)
	return Vector2(0.82 if fwd.dot(dir) > -0.15 else -0.45, steer_cmd)


func _compute_vc_real_traffic_ai(delta: float, fwd: Vector3, right: Vector3, space: PhysicsDirectSpaceState3D) -> Vector2:
	var vc_world: ViceCityWorld = GameState.city_root as ViceCityWorld
	if vc_world == null:
		return Vector2(0.25, 0.0)

	# 撞墙脱困短倒车转向，绝不原地掉头死锁在路中
	if _vc_reverse_timer > 0.0:
		_vc_reverse_timer -= delta
		return Vector2(-0.72, _vc_reverse_steer)

	if _vc_nav_cur < 0 or _vc_nav_next < 0:
		var snapped: Dictionary = vc_world.snap_vehicle_to_car_graph(global_position, fwd)
		if snapped.is_empty():
			return Vector2(0.25, 0.0)
		bind_vc_road_link(
			int(snapped["cur_id"]),
			int(snapped["next_id"]),
			int(snapped["lanes"]),
			float(snapped["median"]),
			int(snapped["cross"]),
			int(snapped["lane_idx"])
		)

	var p_cur: Vector3 = vc_world.get_car_node_pos(_vc_nav_cur)
	var p_nxt: Vector3 = vc_world.get_car_node_pos(_vc_nav_next)
	var target_lane_pt: Vector3 = vc_world.compute_lane_world_pos(p_nxt, p_nxt + (p_nxt - p_cur), _vc_nav_lane_idx, _vc_nav_lanes, _vc_nav_median)
	var to_target := Vector3(target_lane_pt.x - global_position.x, 0.0, target_lane_pt.z - global_position.z)
	var dist_to_nxt: float = to_target.length()

	# 驶近或越过当前路网目标节点时，无缝切换至下一段原版道路连接（含路口转向）
	var seg_vec := Vector3(p_nxt.x - p_cur.x, 0.0, p_nxt.z - p_cur.z)
	var passed_node: bool = false
	if seg_vec.length_squared() > 0.25:
		passed_node = Vector3(global_position.x - p_nxt.x, 0.0, global_position.z - p_nxt.z).dot(seg_vec.normalized()) > -1.5
	if dist_to_nxt < 8.5 or passed_node:
		var nxt_info: Dictionary = vc_world.pick_next_car_link(_vc_nav_next, _vc_nav_cur, _vc_nav_lane_idx)
		if not nxt_info.is_empty():
			bind_vc_road_link(
				_vc_nav_next,
				int(nxt_info["next_id"]),
				int(nxt_info["lanes"]),
				float(nxt_info["median"]),
				int(nxt_info["cross"]),
				int(nxt_info["lane_idx"])
			)
			p_cur = vc_world.get_car_node_pos(_vc_nav_cur)
			p_nxt = vc_world.get_car_node_pos(_vc_nav_next)
			seg_vec = Vector3(p_nxt.x - p_cur.x, 0.0, p_nxt.z - p_cur.z)

	# 沿着原版车道线前瞻 14m 瞄准点平滑转向
	var closest_on_center: Vector3 = Geometry3D.get_closest_point_to_segment(
		Vector3(global_position.x, 0.0, global_position.z),
		Vector3(p_cur.x, 0.0, p_cur.z),
		Vector3(p_nxt.x, 0.0, p_nxt.z)
	)
	var seg_dir: Vector3 = seg_vec.normalized() if seg_vec.length_squared() > 0.01 else fwd
	var look_center: Vector3 = closest_on_center + seg_dir * 14.5
	var aim_pt: Vector3 = vc_world.compute_lane_world_pos(look_center, look_center + seg_dir, _vc_nav_lane_idx, _vc_nav_lanes, _vc_nav_median)

	# 鸣笛警车逼近时靠右慢行礼让
	var yielding_siren: bool = false
	if not is_police and ai_mode == "TRAFFIC" and GameState.wanted_level > 0:
		for pv_raw: Variant in GameState.get_cached_vehicles():
			if not is_instance_valid(pv_raw):
				continue
			var pv_c: VehicleActor = pv_raw as VehicleActor
			if pv_c != null and pv_c != self and is_instance_valid(pv_c) and not pv_c.is_destroyed and pv_c.is_police:
				if pv_c.ai_mode == "POLICE_PURSUIT" or pv_c.driver_player != null:
					var d_cop: float = global_position.distance_to(pv_c.global_position)
					if d_cop < 26.0:
						yielding_siren = true
						aim_pt += right * 1.4
						break

	var aim_vec := Vector3(aim_pt.x - global_position.x, 0.0, aim_pt.z - global_position.z)
	var steer_cmd: float = 0.0
	if aim_vec.length_squared() > 0.05:
		var aim_dir: Vector3 = aim_vec.normalized()
		steer_cmd = clampf(-right.dot(aim_dir) * 2.35, -0.88, 0.88)
		if fwd.dot(aim_dir) < -0.25:
			steer_cmd = 0.88 if (-right.dot(aim_dir) >= 0.0) else -0.88

	var panic_mode: bool = (ai_mode == "TRAFFIC_PANIC")
	var road_spd: float = vc_world.get_car_node_speed_limit(_vc_nav_next)
	var turn_sharpness: float = absf(steer_cmd)
	var max_allowed_spd: float = 24.5 if panic_mode else (5.0 if yielding_siren else lerpf(road_spd, 8.2, clampf(turn_sharpness * 1.15, 0.0, 1.0)))

	if _blocked_horn_cd > 0.0:
		_blocked_horn_cd = maxf(0.0, _blocked_horn_cd - delta)

	# 前向三束避障雷达：识别前车排队、行人过街与墙体刮擦（按车体实例分帧轮询，保持 50ms 敏捷响应同时节省 66% 物理射线开销）
	var do_ray_scan: bool = (not _ai_obs_ready) or (((Engine.get_physics_frames() + absi(get_instance_id())) % 3) == 0)
	if do_ray_scan:
		_ai_obs_ready = true
		_ai_obs_dist = 999.0
		_ai_wall_close = false
		var nose_orig: Vector3 = global_position + fwd * 2.25 + Vector3(0.0, 0.72, 0.0)
		for lat_s: float in [-0.72, 0.0, 0.72]:
			var r_from: Vector3 = nose_orig + right * lat_s
			var q := PhysicsRayQueryParameters3D.create(r_from, r_from + fwd * 15.0, 1 | 2 | 4 | 8)
			q.exclude = [get_rid()]
			var hit: Dictionary = space.intersect_ray(q)
			if not hit.is_empty():
				var d_hit: float = r_from.distance_to(hit["position"])
				var col_obj: Object = hit["collider"]
				if col_obj is StaticBody3D:
					var hn: Vector3 = hit["normal"]
					if absf(hn.y) < 0.45 and d_hit < 4.5:
						_ai_wall_close = true
						_ai_obs_dist = minf(_ai_obs_dist, d_hit)
				else:
					_ai_obs_dist = minf(_ai_obs_dist, d_hit)
	var min_obs_dist: float = _ai_obs_dist
	var hit_wall_close: bool = _ai_wall_close

	if hit_wall_close:
		_stuck_timer += delta
		if _stuck_timer > 1.1:
			_stuck_timer = 0.0
			_vc_reverse_timer = 1.25
			_vc_reverse_steer = -signf(steer_cmd) * 0.78 if absf(steer_cmd) > 0.1 else 0.72
			return Vector2(-0.72, _vc_reverse_steer)
	else:
		_stuck_timer = maxf(0.0, _stuck_timer - delta)

	# 十字路口信号灯自动遵循（IsCrossRoad 标记路段）
	if not panic_mode and _vc_nav_cross > 0 and dist_to_nxt < 24.0 and dist_to_nxt > 7.5:
		var sig_dict: Dictionary = GameState.get_intersection_light(p_nxt.x, p_nxt.z)
		var use_ns_sig: bool = absf(seg_dir.z) >= absf(seg_dir.x)
		var sig_state: String = String(sig_dict["ns" if use_ns_sig else "ew"])
		if sig_state == "RED" or (sig_state == "YELLOW" and current_speed < 6.5):
			var stop_d: float = maxf(0.0, dist_to_nxt - 9.0)
			if stop_d <= 1.2:
				is_braking = true
				return Vector2(-1.0 if current_speed > 0.08 else 0.0, steer_cmd * 0.2)
			max_allowed_spd = minf(max_allowed_spd, stop_d * 0.95)

	if min_obs_dist < 14.5:
		if min_obs_dist <= 3.8:
			_blocked_horn_timer += delta
			if _blocked_horn_timer >= 2.2 and _blocked_horn_cd <= 0.0:
				_blocked_horn_cd = 4.5
				AudioManager.play_sfx("horn", -8.5, randf_range(0.88, 1.14))
			if _blocked_horn_timer >= 4.0:
				# 前方有停车或事故车阻挡时，自动变道或绕行，绝不永久死停在路中！
				if _vc_nav_lanes > 1:
					_vc_nav_lane_idx = (_vc_nav_lane_idx + 1) % _vc_nav_lanes
					_blocked_horn_timer = 1.5
				return Vector2(0.36, -0.68 if (get_instance_id() % 2 == 0) else 0.68)
			is_braking = true
			return Vector2(-1.0 if current_speed > 0.08 else 0.0, steer_cmd * 0.25)
		_blocked_horn_timer = maxf(0.0, _blocked_horn_timer - delta * 2.0)
		max_allowed_spd = minf(max_allowed_spd, maxf(0.0, (min_obs_dist - 3.8) * (1.5 if panic_mode else 1.1)))
	else:
		_blocked_horn_timer = 0.0

	if max_allowed_spd <= 0.15:
		is_braking = true
		return Vector2(-1.0 if current_speed > 0.18 else 0.0, steer_cmd * 0.25)

	var spd_err: float = max_allowed_spd - current_speed
	if spd_err < -0.45:
		is_braking = true
		return Vector2(clampf(spd_err * 0.52, -1.0, -0.20), steer_cmd)
	return Vector2(clampf(spd_err * 0.22, 0.14, 0.58), steer_cmd)


func _compute_traffic_ai(delta: float) -> Vector2:
	if _turn_cooldown > 0.0:
		_turn_cooldown -= delta
	if _cop_siren_yield_cd > 0.0:
		_cop_siren_yield_cd = maxf(0.0, _cop_siren_yield_cd - delta)
	var fwd := Vector3(-global_transform.basis.z.x, 0.0, -global_transform.basis.z.z).normalized()
	var right := Vector3(global_transform.basis.x.x, 0.0, global_transform.basis.x.z).normalized()
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state

	if GameState.use_real_vc_world and GameState.city_root is ViceCityWorld:
		return _compute_vc_real_traffic_ai(delta, fwd, right, space)

	# 平滑弯道右转执行状态（彻底消除路口 90° 瞬移折角！）
	if _turning_active:
		var yaw_diff: float = wrapf(_turn_target_yaw - rotation.y, -PI, PI)
		if absf(yaw_diff) < 0.09 or _turn_cooldown < 1.2:
			_turning_active = false
		else:
			var arc_steer: float = clampf(yaw_diff * 1.45, -0.88, 0.88)
			var turn_spd_err: float = 8.4 - current_speed
			var turn_thr: float = clampf(turn_spd_err * 0.25, -0.35, 0.42)
			return Vector2(turn_thr, arc_steer)

	var nearest_ns: float = GameState.all_avenue_x[0]
	var d_ns: float = absf(nearest_ns - global_position.x)
	for ax: float in GameState.all_avenue_x:
		var da: float = absf(ax - global_position.x)
		if da < d_ns:
			d_ns = da
			nearest_ns = ax
	var nearest_ew: float = GameState.road_z_coords[0]
	var d_ew: float = absf(nearest_ew - global_position.z)
	for az: float in GameState.road_z_coords:
		var dz: float = absf(az - global_position.z)
		if dz < d_ew:
			d_ew = dz
			nearest_ew = az

	# 按实际所在道路轴线锁定车道（防止车辆被撞偏角度后误切垂直道路、横着冲上人行道！）
	var is_ns: bool = absf(fwd.z) >= absf(fwd.x)
	if d_ns < 11.5 and d_ew > 14.5:
		is_ns = true
	elif d_ew < 11.5 and d_ns > 14.5:
		is_ns = false
	var steer_cmd: float = 0.0
	var cur_road_coord: float = 0.0
	var dir_sign_axis: float = 1.0

	# 鸣笛警车从后方逼近时：民车自动靠最外侧慢车道减速让行（原版罪恶都市街头礼让警笛感！）
	var yielding_to_siren: bool = false
	if not is_police and ai_mode == "TRAFFIC" and GameState.wanted_level > 0:
		for pv_n: Node in get_tree().get_nodes_in_group("vehicles"):
			var pv_c: VehicleActor = pv_n as VehicleActor
			if pv_c == null or pv_c == self or not is_instance_valid(pv_c) or pv_c.is_destroyed:
				continue
			if pv_c.is_police and (pv_c.ai_mode == "POLICE_PURSUIT" or pv_c.driver_player != null):
				var to_me_p: Vector3 = global_position - pv_c.global_position
				to_me_p.y = 0.0
				var d_cop_v: float = to_me_p.length()
				if d_cop_v < 28.0 and d_cop_v > 1.5:
					var cop_f := Vector3(-pv_c.global_transform.basis.z.x, 0.0, -pv_c.global_transform.basis.z.z).normalized()
					if cop_f.dot(to_me_p / d_cop_v) > 0.35:
						yielding_to_siren = true
						break

	if is_ns:
		cur_road_coord = nearest_ns
		dir_sign_axis = 1.0 if fwd.z >= 0.0 else -1.0 # +1 南行(+Z, 西半幅 -X), -1 北行(-Z, 东半幅 +X)
		var cur_off: float = absf(global_position.x - cur_road_coord)
		preferred_lane_offset = 7.85 if yielding_to_siren else (2.45 if cur_off < 4.8 else 7.15)
		var target_x: float = cur_road_coord + (-preferred_lane_offset if dir_sign_axis > 0.0 else preferred_lane_offset)
		var aim_pt := Vector3(target_x, global_position.y, global_position.z + dir_sign_axis * 15.0)
		var to_aim: Vector3 = (aim_pt - global_position).normalized()
		steer_cmd = clampf(-right.dot(to_aim) * 2.5, -0.72, 0.72)
	else:
		cur_road_coord = nearest_ew
		dir_sign_axis = 1.0 if fwd.x >= 0.0 else -1.0 # +1 东行(+X, 南半幅 +Z), -1 西行(-X, 北半幅 -Z)
		var cur_off_z: float = absf(global_position.z - cur_road_coord)
		preferred_lane_offset = 7.85 if yielding_to_siren else (2.45 if cur_off_z < 4.8 else 7.15)
		var target_z: float = cur_road_coord + (preferred_lane_offset if dir_sign_axis > 0.0 else -preferred_lane_offset)
		var aim_pt_ew := Vector3(global_position.x + dir_sign_axis * 15.0, global_position.y, target_z)
		var to_aim_ew: Vector3 = (aim_pt_ew - global_position).normalized()
		steer_cmd = clampf(-right.dot(to_aim_ew) * 2.5, -0.72, 0.72)

	var panic_mode: bool = (ai_mode == "TRAFFIC_PANIC")
	var max_allowed_spd: float = 23.5 if panic_mode else (4.2 if yielding_to_siren else 14.2)
	if _blocked_horn_cd > 0.0:
		_blocked_horn_cd = maxf(0.0, _blocked_horn_cd - delta)

	# 1. 前方同车道前车跟车排队 & 斑马线行人礼让检测（三束前向雷达射线覆盖整个车身宽度）
	var min_obs_dist: float = 999.0
	var hit_static_wall: bool = false
	var nose_orig: Vector3 = global_position + fwd * 2.15 + Vector3(0.0, 0.72, 0.0)
	for lat_s: float in [-0.78, 0.0, 0.78]:
		var r_from: Vector3 = nose_orig + right * lat_s
		var q := PhysicsRayQueryParameters3D.create(r_from, r_from + fwd * 15.5, 1 | 2 | 4 | 8)
		q.exclude = [get_rid()]
		var hit: Dictionary = space.intersect_ray(q)
		if not hit.is_empty():
			var d_hit: float = r_from.distance_to(hit["position"])
			var col_obj: Object = hit["collider"]
			if col_obj is StaticBody3D:
				var hn: Vector3 = hit["normal"]
				if absf(hn.y) < 0.45 and d_hit < 8.5:
					hit_static_wall = true
					min_obs_dist = minf(min_obs_dist, d_hit)
			else:
				min_obs_dist = minf(min_obs_dist, d_hit)

	if hit_static_wall:
		_stuck_timer += delta
		if _stuck_timer > 1.6 and _turn_cooldown <= 0.0:
			_stuck_timer = 0.0
			_turn_cooldown = 2.6
			rotation.y += PI
		return Vector2(-0.65, 0.0)
	_stuck_timer = 0.0

	if min_obs_dist < 15.5:
		# 前方有排队等红灯车辆或正在走斑马线的行人：保持 3.8m 安全车距平稳刹停；被堵超时会鸣笛并尝试绕开！
		if min_obs_dist <= 3.9:
			_blocked_horn_timer += delta
			if _blocked_horn_timer >= 2.3 and _blocked_horn_cd <= 0.0:
				_blocked_horn_cd = 4.2
				AudioManager.play_sfx("horn", -8.5, randf_range(0.88, 1.14))
			if _blocked_horn_timer >= 5.2 and not hit_static_wall:
				# 长时间被障碍车堵死时轻微变道绕行
				return Vector2(0.32, 0.55 if (get_instance_id() % 2 == 0) else -0.55)
			is_braking = true
			return Vector2(-1.0 if current_speed > 0.08 else 0.0, steer_cmd * 0.2)
		_blocked_horn_timer = maxf(0.0, _blocked_horn_timer - delta * 2.0)
		max_allowed_spd = minf(max_allowed_spd, maxf(0.0, (min_obs_dist - 3.9) * (1.45 if panic_mode else 1.05)))
	else:
		_blocked_horn_timer = 0.0

	# 2. 十字路口红黄绿交通信号灯识别 + 停止线精准停车（枪战/爆炸惊慌逃窜模式无视红灯！）
	if not panic_mode and is_ns:
		for rz_j: float in GameState.road_z_coords:
			if not GameState.has_intersection(cur_road_coord, rz_j):
				continue
			var dz_ahead: float = (rz_j - global_position.z) * dir_sign_axis
			# 停止线位于距路口中心 14.2m 处，车头前探 2.3m，因此车体中心停在 16.7m 处正好齐平白实停止线！
			var dist_stop: float = dz_ahead - 16.7
			if dz_ahead > 13.6 and dist_stop < 44.0:
				var sig_ns: String = String(GameState.get_intersection_light(cur_road_coord, rz_j)["ns"])
				var must_stop: bool = (sig_ns == "RED") or (sig_ns == "YELLOW" and (dist_stop > 6.0 or current_speed < 5.5))
				if must_stop:
					if dist_stop <= 1.65:
						is_braking = true
						return Vector2(-1.0 if current_speed > 0.08 else 0.0, steer_cmd * 0.15)
					var stop_curve: float = minf(maxf(0.0, dist_stop - 1.2) * 0.95, sqrt(maxf(0.0, dist_stop - 1.2) * 4.4))
					max_allowed_spd = minf(max_allowed_spd, stop_curve)
				elif sig_ns == "GREEN" and dz_ahead < 18.0 and _ped_on_crosswalk_near(Vector2(cur_road_coord, rz_j)):
					max_allowed_spd = minf(max_allowed_spd, 0.0)
			# 绿灯驶入路口时，20% 概率沿真实转弯半径平滑右转进入横向干道（不再瞬间 90° 跳角！）
			elif dz_ahead < 9.5 and dz_ahead > -2.5 and _turn_cooldown <= 0.0:
				var j_key := Vector2(cur_road_coord, rz_j)
				if _last_turned_junction.distance_to(j_key) > 5.0:
					_last_turned_junction = j_key
					if (get_instance_id() + int(absf(rz_j))) % 5 == 0:
						var right_test: Vector3 = global_position + right * 24.0
						if not GameState.is_water_xz(right_test.x, right_test.z) and right_test.x > -545.0 and right_test.x < 298.0:
							_turn_target_yaw = wrapf(rotation.y - PI * 0.5, -PI, PI)
							_turning_active = true
							_turn_cooldown = 4.2
	elif not panic_mode:
		for rx_j: float in GameState.all_avenue_x:
			if not GameState.has_intersection(rx_j, cur_road_coord):
				continue
			var dx_ahead: float = (rx_j - global_position.x) * dir_sign_axis
			var dist_stop_ew: float = dx_ahead - 16.7
			if dx_ahead > 13.6 and dist_stop_ew < 44.0:
				var sig_ew: String = String(GameState.get_intersection_light(rx_j, cur_road_coord)["ew"])
				var must_stop_ew: bool = (sig_ew == "RED") or (sig_ew == "YELLOW" and (dist_stop_ew > 6.0 or current_speed < 5.5))
				if must_stop_ew:
					if dist_stop_ew <= 1.65:
						is_braking = true
						return Vector2(-1.0 if current_speed > 0.08 else 0.0, steer_cmd * 0.15)
					var stop_curve_ew: float = minf(maxf(0.0, dist_stop_ew - 1.2) * 0.95, sqrt(maxf(0.0, dist_stop_ew - 1.2) * 4.4))
					max_allowed_spd = minf(max_allowed_spd, stop_curve_ew)
				elif sig_ew == "GREEN" and dx_ahead < 18.0 and _ped_on_crosswalk_near(Vector2(rx_j, cur_road_coord)):
					max_allowed_spd = minf(max_allowed_spd, 0.0)
			# 横向主干道绿灯驶入路口同样支持 20% 概率平滑右转进入南北大道！
			elif dx_ahead < 9.5 and dx_ahead > -2.5 and _turn_cooldown <= 0.0:
				var j_key_ew := Vector2(rx_j, cur_road_coord)
				if _last_turned_junction.distance_to(j_key_ew) > 5.0:
					_last_turned_junction = j_key_ew
					if (get_instance_id() + int(absf(rx_j))) % 5 == 0:
						var right_test_ew: Vector3 = global_position + right * 24.0
						if not GameState.is_water_xz(right_test_ew.x, right_test_ew.z) and absf(right_test_ew.z) < 435.0:
							_turn_target_yaw = wrapf(rotation.y - PI * 0.5, -PI, PI)
							_turning_active = true
							_turn_cooldown = 4.2

	# 3. 道路尽头或海岸线前安全掉头并切入对向合法右侧车道
	var ahead_pt: Vector3 = global_position + fwd * 16.5
	var ground_probe := PhysicsRayQueryParameters3D.create(
		ahead_pt + Vector3(0.0, 4.0, 0.0),
		ahead_pt + Vector3(0.0, -1.5, 0.0),
		1
	)
	var g_res: Dictionary = space.intersect_ray(ground_probe)
	var over_water_ahead: bool = GameState.is_water_xz(ahead_pt.x, ahead_pt.z)
	var no_road_ahead: bool = over_water_ahead or g_res.is_empty() or float(g_res["position"].y) < -0.15
	if no_road_ahead or global_position.x < -550.0 or global_position.x > 304.0 or global_position.z < -465.0 or global_position.z > 645.0:
		if _turn_cooldown <= 0.0:
			rotation.y += PI
			global_position += right * 9.6 # 掉头同时切入反向右侧车道
			_turn_cooldown = 2.8
		return Vector2(-0.5, 0.0)

	if max_allowed_spd <= 0.15:
		is_braking = true
		return Vector2(-1.0 if current_speed > 0.18 else 0.0, steer_cmd * 0.25)

	var spd_err: float = max_allowed_spd - current_speed
	if spd_err < -0.35:
		is_braking = true
		return Vector2(clampf(spd_err * 0.55, -1.0, -0.22), steer_cmd)
	return Vector2(clampf(spd_err * 0.18, -0.35, 0.45), steer_cmd)


func _ped_on_crosswalk_near(j_center: Vector2) -> bool:
	var fwd := Vector3(-global_transform.basis.z.x, 0.0, -global_transform.basis.z.z).normalized()
	for n_raw: Variant in GameState.get_cached_npcs():
		if not is_instance_valid(n_raw):
			continue
		var npc: Node3D = n_raw as Node3D
		if npc == null or not is_instance_valid(npc):
			continue
		var np2 := Vector2(npc.global_position.x, npc.global_position.z)
		# 检查是否有行人正在穿过机动车道范围内的斑马线 (|x - rx| < 9.5 且 |z - rz| < 13.6，或反之)
		var in_box: bool = (absf(np2.x - j_center.x) < 9.5 and absf(np2.y - j_center.y) < 13.5) or (absf(np2.y - j_center.y) < 9.5 and absf(np2.x - j_center.x) < 13.5)
		if in_box:
			var to_n: Vector3 = npc.global_position - global_position
			to_n.y = 0.0
			if to_n.length() < 16.5 and fwd.dot(to_n.normalized()) > 0.25:
				return true
	return false


func _compute_police_ai(delta: float) -> Vector2:
	if GameState.player == null or not is_instance_valid(GameState.player) or GameState.wanted_level <= 0:
		ai_mode = "TRAFFIC"
		cop_crew = 0
		return Vector2(0.35, 0.0)

	# 1. 脱离警方视野时，只前往最后目击点/惯性外推搜索区（不再隔墙开挂透视！）
	var in_sight: bool = GameState.in_police_sight
	var target_pos: Vector3 = GameState.get_police_search_target()
	var to_p: Vector3 = target_pos - global_position
	to_p.y = 0.0
	var dist: float = to_p.length()

	var p_vel_flat := Vector3(GameState.player.velocity.x, 0.0, GameState.player.velocity.z)
	var player_spd: float = p_vel_flat.length()
	var pv: VehicleActor = GameState.player.get("current_vehicle") as VehicleActor
	if pv != null and is_instance_valid(pv):
		p_vel_flat = Vector3(pv.velocity.x, 0.0, pv.velocity.z)
		player_spd = absf(pv.current_speed)

	# 脱离视野且已搜到最后目击区附近 -> 放缓巡逻拉网扫街
	if not in_sight and dist < 14.0:
		var search_ang: float = Time.get_ticks_msec() * 0.0005 + float(get_instance_id() % 7)
		target_pos = GameState.last_seen_crime_pos + Vector3(cos(search_ang) * 28.0, 0.0, sin(search_ang) * 28.0)
		to_p = target_pos - global_position
		to_p.y = 0.0
		dist = to_p.length()

	# 警车从远处赶到现场 (<= 24.5m 且玩家步行或低速) 时，甩尾斜停封路并打开车门派出警员下车作战（6★ 美军 Rhino 坦克不下车，直接碾压+炮击！）
	if is_tank() and in_sight and dist < 56.0:
		if turret_pivot != null and is_instance_valid(turret_pivot):
			var to_t_loc: Vector3 = global_transform.basis.inverse() * (target_pos - global_position)
			var des_ty: float = atan2(-to_t_loc.x, -to_t_loc.z)
			turret_pivot.rotation.y = lerp_angle(turret_pivot.rotation.y, des_ty, clampf(delta * 3.8, 0.0, 1.0))
			if absf(wrapf(des_ty - turret_pivot.rotation.y, -PI, PI)) < 0.24 and dist > 16.0 and _cannon_cd <= 0.0:
				if GameState.has_clear_world_los(global_position + Vector3(0.0, 2.2, 0.0), target_pos + Vector3(0.0, 1.1, 0.0)):
					fire_tank_cannon(get_parent())
					_cannon_cd = 4.2 # 军方坦克间隔 4.2s 开火，保持压迫感同时给玩家逃生窗口
	elif in_sight and cop_crew > 0 and ((dist < 24.5 and player_spd < 10.5) or (dist < 42.0 and _stuck_timer > 1.35)):
		_deploy_police_officers()
		return Vector2(-1.0, 0.45 * _cop_ram_side)

	if dist < 8.5 and player_spd < 4.0:
		return Vector2(-0.55, 0.0)

	var fwd := Vector3(-global_transform.basis.z.x, 0.0, -global_transform.basis.z.z).normalized()
	var right := Vector3(global_transform.basis.x.x, 0.0, global_transform.basis.x.z).normalized()

	# 严禁警车无脑冲下海堤掉进海湾：前方是水域时在岸边紧急刹停并派警员下车封锁海岸！
	var water_probe: Vector3 = global_position + fwd * 15.5
	if GameState.is_water_xz(water_probe.x, water_probe.z):
		if cop_crew > 0 and dist < 75.0:
			_deploy_police_officers()
		return Vector2(-0.9, 0.65)

	# 脱困倒车计时器（不再只倒一帧就立刻再撞回去，而是真实倒车 1.15s 反打方向绕开墙角！）
	if _cop_reverse_timer > 0.0:
		_cop_reverse_timer = maxf(0.0, _cop_reverse_timer - delta)
		return Vector2(-0.85, _cop_reverse_steer)

	# 2. 经典罪恶都市警车拦截预测 + PIT 战术别尾：
	#    高速飙车追捕时，瞄准玩家车尾斜后方或提前量截击点，而不是只盯着车中心傻撞！
	var aim_world: Vector3 = target_pos
	if in_sight and player_spd > 8.5 and pv != null and is_instance_valid(pv):
		var lead_t: float = clampf(dist / 36.0, 0.15, 0.95)
		var p_fwd_v: Vector3 = p_vel_flat.normalized()
		var p_right_v := Vector3(-p_fwd_v.z, 0.0, p_fwd_v.x)
		if dist < 24.0 and GameState.wanted_level >= 2:
			# 近距 PIT 贴尾别车：顶住对方后保险杠外侧把嫌犯撞横！
			aim_world = target_pos - p_fwd_v * 1.4 + p_right_v * (_cop_ram_side * 1.65)
		else:
			aim_world = target_pos + p_vel_flat * lead_t + p_right_v * (_cop_ram_side * 2.2)

	var to_aim: Vector3 = aim_world - global_position
	to_aim.y = 0.0
	var dir: Vector3 = to_aim.normalized() if to_aim.length() > 0.2 else fwd
	var cross_side: float = right.dot(dir)
	var steer_cmd: float = clampf(-cross_side * 2.35, -1.0, 1.0)

	# 3. 警车前向三射线避障：遇到建筑墙/树/民车提前平滑绕行，绝不傻愣愣顶死墙角！
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var nose_p: Vector3 = global_position + fwd * 2.25 + Vector3(0.0, 0.80, 0.0)
	var ray_len: float = clampf(10.0 + absf(current_speed) * 0.45, 11.0, 22.0)
	var hit_l: float = 999.0
	var hit_c: float = 999.0
	var hit_r: float = 999.0
	var probes: Array = [
		[(fwd - right * 0.42).normalized(), 0],
		[fwd, 1],
		[(fwd + right * 0.42).normalized(), 2],
	]
	for pr: Array in probes:
		var p_dir: Vector3 = pr[0]
		var p_idx: int = int(pr[1])
		var q := PhysicsRayQueryParameters3D.create(nose_p, nose_p + p_dir * ray_len, 1 | 4)
		q.exclude = [get_rid()]
		var h: Dictionary = space.intersect_ray(q)
		if not h.is_empty():
			var col_o: Object = h["collider"]
			if col_o == pv:
				continue # 允许主动撞击/PIT 玩家座驾，不把玩家当成要躲的障碍物
			if col_o is StaticBody3D and absf(Vector3(h["normal"]).y) > 0.55:
				continue # 忽略斜坡地面
			var dh: float = nose_p.distance_to(h["position"])
			if p_idx == 0:
				hit_l = dh
			elif p_idx == 1:
				hit_c = dh
			else:
				hit_r = dh

	if hit_c < 13.5 or hit_l < 7.5 or hit_r < 7.5:
		var avoid_dir: float = 1.0 if hit_l > hit_r else -1.0
		var urgency: float = clampf(1.0 - minf(hit_c, minf(hit_l, hit_r)) / 13.5, 0.25, 1.0)
		steer_cmd = clampf(lerpf(steer_cmd, avoid_dir, urgency * 0.95), -1.0, 1.0)

	# 4. 卡死检测：连续 1.15s 车速极低则触发完整 1.15s 倒车反打脱困
	if absf(current_speed) < 1.6:
		_stuck_timer += delta
		if _stuck_timer > 1.15:
			_stuck_timer = 0.0
			_cop_reverse_timer = 1.15
			_cop_reverse_steer = -1.0 if hit_r < hit_l else 1.0
			return Vector2(-0.85, _cop_reverse_steer)
	else:
		_stuck_timer = maxf(0.0, _stuck_timer - delta * 2.0)

	var thr_cap: float = 0.96 if in_sight else 0.58
	if hit_c < 6.2:
		thr_cap = minf(thr_cap, 0.35)
	return Vector2(thr_cap if fwd.dot(dir) > -0.2 else -0.68, steer_cmd)


func _deploy_police_officers() -> void:
	var count_to_spawn: int = cop_crew
	cop_crew = 0
	has_ai_driver = false
	_sync_ai_driver_visual()
	ai_mode = "PARKED"
	# 保留刹车惯性滑停（不再瞬间修改 rotation.y 跳角度！）
	velocity *= 0.35
	is_braking = true
	pulse_door_open(0)
	pulse_door_open(1)
	AudioManager.play_sfx("car_door", -4.0, 0.96)
	if GameState.spawner == null:
		return
	var right := Vector3(global_transform.basis.x.x, 0.0, global_transform.basis.x.z).normalized()
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var offsets: Array[Vector3] = [-right * 2.15, right * 2.15]
	var unit_role: String = "swat" if GameState.wanted_level >= 4 else "police"
	var first_shouted: bool = false
	for idx: int in range(mini(count_to_spawn, offsets.size())):
		var exit_pt: Vector3 = global_position + offsets[idx]
		if GameState.is_water_xz(exit_pt.x, exit_pt.z):
			continue
		var gq := PhysicsRayQueryParameters3D.create(exit_pt + Vector3(0.0, 2.5, 0.0), exit_pt + Vector3(0.0, -1.5, 0.0), 1)
		var ghit: Dictionary = space.intersect_ray(gq)
		if not ghit.is_empty() and float(ghit["position"].y) >= -0.10:
			var cop_pos := Vector3(exit_pt.x, float(ghit["position"].y) + 0.14, exit_pt.z)
			var officer: NpcActor = GameState.spawner.call("spawn_npc", unit_role, cop_pos) as NpcActor
			if officer != null:
				officer.ai_state = "combat"
				if not first_shouted:
					first_shouted = true
					var deploy_call: String = "SWAT 就位！封锁出口，自由开火！" if unit_role == "swat" else ("VCPD！放下武器原地抱头！" if GameState.wanted_level <= 1 else "VCPD 支援抵达！包抄嫌犯！")
					officer.say_overhead(deploy_call, Color(0.45, 0.88, 1.0), 2.8)


func _compute_convoy_ai(_delta: float) -> Vector2:
	if global_position.z > 410.0:
		_convoy_dir = -1.0
		rotation.y = 0.0
	elif global_position.z < -410.0:
		_convoy_dir = 1.0
		rotation.y = PI
	var desired_x: float = -250.0
	var err_x: float = (desired_x - global_position.x) * (-1.0 if _convoy_dir < 0.0 else 1.0)
	return Vector2(0.62, clampf(err_x * 0.12, -0.6, 0.6))


func get_half_width() -> float:
	var sz: Vector3 = ARCHETYPES[vehicle_type]["size"]
	return sz.x * 0.5


func get_trunk_world_pos() -> Vector3:
	var sz: Vector3 = ARCHETYPES[vehicle_type]["size"]
	return global_position + global_transform.basis.z * (sz.z * 0.54)


func pulse_door_open(side_idx: int, dur: float = 0.72) -> void:
	if side_idx <= 0:
		_door_l_timer = maxf(_door_l_timer, dur)
	else:
		_door_r_timer = maxf(_door_r_timer, dur)


func set_trunk_open(open_state: bool) -> void:
	trunk_open = open_state
	if trunk_bay != null and is_instance_valid(trunk_bay):
		trunk_bay.visible = open_state


func _animate_articulated_panels(delta: float) -> void:
	if door_left_pivot != null and is_instance_valid(door_left_pivot):
		var target_l: float = deg_to_rad(54.0) if _door_l_timer > 0.0 else 0.0
		door_left_pivot.rotation.y = lerpf(door_left_pivot.rotation.y, target_l, clampf(delta * 11.0, 0.0, 1.0))
	if door_right_pivot != null and is_instance_valid(door_right_pivot):
		var target_r: float = deg_to_rad(-54.0) if _door_r_timer > 0.0 else 0.0
		door_right_pivot.rotation.y = lerpf(door_right_pivot.rotation.y, target_r, clampf(delta * 11.0, 0.0, 1.0))
	if trunk_pivot != null and is_instance_valid(trunk_pivot):
		var target_t: float = deg_to_rad(52.0) if trunk_open else 0.0
		trunk_pivot.rotation.x = lerpf(trunk_pivot.rotation.x, target_t, clampf(delta * 10.0, 0.0, 1.0))
		if trunk_bay != null and is_instance_valid(trunk_bay):
			trunk_bay.visible = trunk_open or absf(trunk_pivot.rotation.x) > 0.08
	if hood_pivot != null and is_instance_valid(hood_pivot):
		var dmg_open: float = clampf(front_crumple * 0.34 + (1.0 - hp / maxf(max_hp, 1.0)) * 0.16, 0.0, 0.45)
		var flutter: float = 0.0
		if dmg_open > 0.10 and absf(current_speed) > 4.0:
			var spd_f_h: float = clampf(absf(current_speed) / 36.0, 0.0, 1.0)
			flutter = sin(Time.get_ticks_msec() * 0.022 * (1.0 + spd_f_h * 1.4)) * (0.045 + dmg_open * 0.12) * spd_f_h
		hood_pivot.rotation.x = lerpf(hood_pivot.rotation.x, -(dmg_open + flutter), clampf(delta * 10.0, 0.0, 1.0))
		hood_pivot.rotation.z = lerpf(hood_pivot.rotation.z, dmg_open * 0.14 + flutter * 0.35, clampf(delta * 10.0, 0.0, 1.0))


func is_motorcycle() -> bool:
	return bool(VehicleCatalog.get_spec(vehicle_type).get("is_bike", false))


func is_tank() -> bool:
	return vehicle_type == "rhino_tank"


func is_firetruck() -> bool:
	return vehicle_type == "fire_truck" or visual_class == "firetruck"


func is_ambulance() -> bool:
	return vehicle_type == "ambulance" or visual_class == "ambulance"


func is_taxi_vehicle() -> bool:
	return visual_class == "taxi" or vehicle_type in ["taxi", "cabbie", "kaufman_cab"]


func is_pizza_scooter() -> bool:
	return vehicle_type == "pizza_boy" or visual_class == "pizza_scooter"


func fire_water_cannon(world_node: Node) -> bool:
	if not is_firetruck() or _water_cannon_cd > 0.0 or is_destroyed:
		return false
	_water_cannon_cd = 0.09
	var aim_dir: Vector3 = -global_transform.basis.z.normalized()
	if driver_player != null and driver_player.get("camera") is Camera3D:
		var cam_p: Camera3D = driver_player.get("camera") as Camera3D
		aim_dir = (-cam_p.global_transform.basis.z + Vector3(0.0, 0.06, 0.0)).normalized()
	var nozzle_pos: Vector3 = global_position + Vector3(0.0, 2.35, 0.0) - global_transform.basis.z * 0.65
	if world_node is Node3D:
		WeaponSystem.spawn_water_jet(world_node as Node3D, nozzle_pos, aim_dir, self)
	return true


func extinguish_fire(amount: float = 1.0) -> void:
	if not is_on_fire or is_destroyed:
		return
	_fire_countdown += amount * 1.4
	if _fire_countdown >= 5.2:
		is_on_fire = false
		hp = maxf(hp, max_hp * 0.36)
		if _fire_light != null and is_instance_valid(_fire_light):
			_fire_light.queue_free()
			_fire_light = null
		if GameState.mission_manager != null and GameState.mission_manager.has_method("on_fire_extinguished"):
			GameState.mission_manager.call("on_fire_extinguished", self)


func fire_tank_cannon(world_node: Node) -> bool:
	if vehicle_type != "rhino_tank" or _cannon_cd > 0.0 or is_destroyed:
		return false
	_cannon_cd = 1.45
	AudioManager.play_sfx("tank_cannon", -0.5, randf_range(0.94, 1.05))
	var muzzle_pos: Vector3 = cannon_muzzle.global_position if (cannon_muzzle != null and is_instance_valid(cannon_muzzle)) else (global_position + Vector3(0.0, 2.05, 0.0) - global_transform.basis.z * 5.2)
	var aim_dir: Vector3 = -turret_pivot.global_transform.basis.z.normalized() if (turret_pivot != null and is_instance_valid(turret_pivot)) else -global_transform.basis.z.normalized()
	if driver_player != null and driver_player.get("camera") != null:
		var cam_p: Camera3D = driver_player.get("camera") as Camera3D
		if cam_p != null:
			var cam_dir: Vector3 = -cam_p.global_transform.basis.z.normalized()
			if cam_dir.dot(aim_dir) > 0.55:
				aim_dir = cam_dir
	# 炮口烈焰闪光 + 后坐力反冲
	if world_node != null:
		WeaponSystem.spawn_muzzle_flash(world_node, muzzle_pos, aim_dir, "rpg")
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(muzzle_pos, muzzle_pos + aim_dir * 135.0, 1 | 4 | 8 | 16)
	var ex: Array[RID] = [get_rid()]
	if driver_player != null:
		ex.append(driver_player.get_rid())
	q.exclude = ex
	var hit: Dictionary = space.intersect_ray(q)
	var hit_pos: Vector3 = hit["position"] if not hit.is_empty() else (muzzle_pos + aim_dir * 125.0)
	if world_node is Node3D:
		WeaponSystem.spawn_tracer(world_node, muzzle_pos, hit_pos, Color(1.0, 0.72, 0.20), 220.0)
		WeaponSystem.spawn_explosion(world_node as Node3D, hit_pos, 11.5, 240.0, driver_player)
	if driver_player != null and driver_player.has_method("add_camera_shake"):
		driver_player.call("add_camera_shake", 0.36)
	# 按炮塔实际指向施加底盘后坐反冲与履带悬架点头回弹
	var aim_local: Vector3 = global_transform.basis.inverse() * aim_dir
	_impact_pitch_vel = clampf(_impact_pitch_vel - aim_local.z * 1.35, -2.2, 2.2)
	_impact_roll_vel = clampf(_impact_roll_vel + aim_local.x * 0.95, -1.8, 1.8)
	_landing_jounce = minf(_landing_jounce, -0.068)
	velocity.x -= aim_dir.x * 2.4
	velocity.z -= aim_dir.z * 2.4
	var fwd_t := Vector3(-global_transform.basis.z.x, 0.0, -global_transform.basis.z.z).normalized()
	current_speed = Vector3(velocity.x, 0.0, velocity.z).dot(fwd_t)
	GameState.evaluate_crime("explosion", hit_pos)
	return true


func has_open_cockpit() -> bool:
	return vehicle_type in ["ocean_cabrio", "sabre_muscle", "jet_speedboat", "swamp_airboat", "pcj_600", "faggio"]


func get_seat_local_pose(is_passenger: bool) -> Dictionary:
	var side_sign: float = 1.0 if is_passenger else -1.0
	match vehicle_type:
		"pcj_600":
			return {
				"pos": Vector3(0.0, 0.58, 0.24 if not is_passenger else 0.58),
				"scale": 0.92,
				"recline": -16.0,
				"wheel_center": Vector3(0.0, 0.96, -0.66),
				"wheel_radius": 0.30,
				"wheel_tilt": 10.0,
			}
		"faggio":
			return {
				"pos": Vector3(0.0, 0.62, 0.30 if not is_passenger else 0.56),
				"scale": 0.90,
				"recline": 2.0,
				"wheel_center": Vector3(0.0, 0.98, -0.56),
				"wheel_radius": 0.26,
				"wheel_tilt": 8.0,
			}
		"ocean_cabrio":
			return {
				"pos": Vector3(side_sign * 0.43, 0.45, 0.42 if is_passenger else 0.34),
				"scale": 0.86,
				"recline": 16.0 if is_passenger else 13.0,
				"wheel_center": Vector3(-0.43, 0.79, -0.15),
				"wheel_radius": 0.145,
				"wheel_tilt": 20.0,
			}
		"sabre_muscle":
			return {
				"pos": Vector3(side_sign * 0.36, 0.43, 0.04 if is_passenger else 0.01),
				"scale": 0.82,
				"recline": 13.0 if is_passenger else 11.0,
				"wheel_center": Vector3(-0.36, 0.84, -0.37),
				"wheel_radius": 0.150,
				"wheel_tilt": 20.0,
			}
		"jet_speedboat":
			return {
				"pos": Vector3(side_sign * 0.46, 0.56, 0.34),
				"scale": 0.84,
				"recline": 12.0,
				"wheel_center": Vector3(-0.46, 0.90, -0.14),
				"wheel_radius": 0.150,
				"wheel_tilt": 24.0,
			}
		"swamp_airboat":
			return {
				"pos": Vector3(side_sign * 0.42, 1.08, 0.14),
				"scale": 0.84,
				"recline": 10.0,
				"wheel_center": Vector3(-0.42, 1.22, -0.30),
				"wheel_radius": 0.150,
				"wheel_tilt": 24.0,
			}
		_:
			return {
				"pos": Vector3(side_sign * 0.40, 0.44, 0.12),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.40, 0.84, -0.36),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}


func get_steering_grip_world_targets() -> Dictionary:
	var seat_info: Dictionary = get_seat_local_pose(false)
	var w_ctr: Vector3 = seat_info["wheel_center"]
	var w_rad: float = float(seat_info["wheel_radius"])
	var w_tilt: float = float(seat_info["wheel_tilt"])
	var l_local: Vector3
	var r_local: Vector3
	if is_motorcycle():
		# 摩托车手把绕竖直转向柱 (Y 轴) 旋转，而非像汽车方向盘那样绕 Z 轴翻滚！
		var spd_r_m: float = clampf(absf(current_speed) / maxf(10.0, max_speed), 0.0, 1.0)
		var bar_yaw: float = clampf(steer_input, -1.0, 1.0) * deg_to_rad(lerpf(24.0, 8.5, spd_r_m))
		var bar_basis := Basis(Vector3.UP, bar_yaw)
		l_local = w_ctr + bar_basis * Vector3(-w_rad * 0.96, 0.0, 0.05)
		r_local = w_ctr + bar_basis * Vector3(w_rad * 0.96, 0.0, 0.05)
	else:
		var steer_rad: float = clampf(steer_input, -1.0, 1.0) * deg_to_rad(50.0)
		var w_basis := Basis(Vector3.RIGHT, deg_to_rad(w_tilt)) * Basis(Vector3.BACK, steer_rad)
		# Wrist target offset +0.055m back from rim so curled palm & fingers wrap directly onto the 9:30 / 2:30 wheel rim
		l_local = w_ctr + w_basis * Vector3(-w_rad * 0.98, w_rad * 0.16, 0.055)
		r_local = w_ctr + w_basis * Vector3(w_rad * 0.98, w_rad * 0.16, 0.055)
	var ref_xf: Transform3D = visual_root.global_transform if (visual_root != null and is_instance_valid(visual_root)) else global_transform
	return {
		"left": ref_xf * l_local,
		"right": ref_xf * r_local,
		"recline": float(seat_info["recline"]),
	}


func _want_ai_driver_visual() -> bool:
	return has_ai_driver and driver_player == null and not is_destroyed and not is_submerged and has_open_cockpit()


func _sync_ai_driver_visual() -> void:
	var want: bool = _want_ai_driver_visual()
	if not want:
		if _ai_driver_visuals != null and is_instance_valid(_ai_driver_visuals):
			_ai_driver_visuals.queue_free()
		_ai_driver_visuals = null
		return
	if visual_root == null or not is_instance_valid(visual_root):
		return
	if _ai_driver_visuals == null or not is_instance_valid(_ai_driver_visuals):
		_ai_driver_visuals = CharacterVisuals.new()
		_ai_driver_visuals.name = "SeatedAiDriver"
		visual_root.add_child(_ai_driver_visuals)
		_ai_driver_visuals.setup_style(_ai_driver_role, _ai_driver_seed)
		var seat_info: Dictionary = get_seat_local_pose(false)
		_ai_driver_visuals.position = seat_info["pos"]
		_ai_driver_visuals.rotation = Vector3.ZERO
		_ai_driver_visuals.set_seated_scale(float(seat_info["scale"]))
		AssetLibrary.apply_visibility_range(_ai_driver_visuals, 115.0)
		var grips: Dictionary = get_steering_grip_world_targets()
		_ai_driver_visuals.set_steering_ik_targets(true, grips["left"], grips["right"], float(grips["recline"]))
		_ai_driver_visuals.animate(1.0, 0.0, false, 0.0, steer_input, 0.0, false, "sitting_driver")
	_ai_driver_visuals.visible = true


func _update_ai_driver_visual(delta: float) -> void:
	var want: bool = _want_ai_driver_visual()
	var has_vis: bool = (_ai_driver_visuals != null and is_instance_valid(_ai_driver_visuals))
	if want != has_vis:
		_sync_ai_driver_visual()
		has_vis = (_ai_driver_visuals != null and is_instance_valid(_ai_driver_visuals))
	if not has_vis or not _ai_driver_visuals.visible:
		return
	var dist_sq: float = 0.0
	if GameState.player != null and is_instance_valid(GameState.player):
		dist_sq = global_position.distance_squared_to(GameState.player.global_position)
	if dist_sq > 88.0 * 88.0:
		return
	_ai_driver_anim_cd -= delta
	if dist_sq > 42.0 * 42.0 and _ai_driver_anim_cd > 0.0:
		return
	_ai_driver_anim_cd = 0.065 if dist_sq > 42.0 * 42.0 else 0.0
	var grips: Dictionary = get_steering_grip_world_targets()
	_ai_driver_visuals.set_steering_ik_targets(true, grips["left"], grips["right"], float(grips["recline"]))
	_ai_driver_visuals.animate(delta, 0.0, false, 0.0, steer_input, 0.0, false, "sitting_driver")


func eject_driver_for_carjack() -> void:
	if not has_ai_driver or _carjack_ejected or domain != "land":
		return
	var was_police_veh: bool = is_police
	has_ai_driver = false
	_sync_ai_driver_visual()
	_carjack_ejected = true
	current_speed *= 0.15
	velocity.x *= 0.15
	velocity.z *= 0.15
	steer_input = 0.0
	pulse_door_open(0, 0.85)
	var ejected_npc: Node = null
	if GameState.spawner != null and GameState.spawner.has_method("spawn_ejected_driver"):
		var side_pos: Vector3 = _find_safe_exit_pos()
		var npc_out: Object = GameState.spawner.call("spawn_ejected_driver", side_pos, was_police_veh, _ai_driver_seed)
		if npc_out is NpcActor:
			ejected_npc = npc_out as NpcActor
			if (npc_out as NpcActor).has_method("start_carjacked_reaction"):
				var eject_dir := Vector3(side_pos.x - global_position.x, 0.0, side_pos.z - global_position.z)
				if eject_dir.length_squared() < 0.01:
					eject_dir = -global_transform.basis.x
				(npc_out as NpcActor).start_carjacked_reaction(eject_dir.normalized())
	if was_police_veh:
		GameState.evaluate_crime("steal_police_veh", global_position)
	else:
		GameState.evaluate_crime("carjack_civ", global_position, {"victim_npc": ejected_npc, "exclude_npc": ejected_npc})


func can_be_hijacked() -> bool:
	return not is_destroyed and not is_submerged and driver_player == null


func hijack_by_player(p: CharacterBody3D) -> void:
	var had_driver: bool = has_ai_driver
	var was_police_veh: bool = is_police
	has_ai_driver = false
	driver_player = p
	_sync_ai_driver_visual()
	ai_mode = "PLAYER"
	trunk_open = false
	_hazard_timer = 0.0
	steer_input = 0.0
	if domain == "land":
		var fwd_h := Vector3(-global_transform.basis.z.x, 0.0, -global_transform.basis.z.z).normalized()
		var keep_fwd: float = Vector3(velocity.x, 0.0, velocity.z).dot(fwd_h)
		velocity.x = fwd_h.x * keep_fwd
		velocity.z = fwd_h.z * keep_fwd
		current_speed = keep_fwd
	if domain == "air":
		rotor_rpm = maxf(rotor_rpm, 0.55)
	elif domain == "land" and not is_motorcycle():
		AudioManager.play_vehicle_door(vehicle_type, false)

	var ejected_npc: Node = null
	if had_driver and not _carjack_ejected and domain == "land" and GameState.spawner != null and GameState.spawner.has_method("spawn_ejected_driver"):
		var side_pos: Vector3 = _find_safe_exit_pos()
		var n_out: Object = GameState.spawner.call("spawn_ejected_driver", side_pos, was_police_veh, _ai_driver_seed)
		if n_out is Node:
			ejected_npc = n_out as Node

	if not _carjack_ejected:
		if was_police_veh:
			GameState.evaluate_crime("steal_police_veh", global_position)
		elif had_driver:
			GameState.evaluate_crime("carjack_civ", global_position, {"victim_npc": ejected_npc, "exclude_npc": ejected_npc})
		else:
			GameState.evaluate_crime("steal_parked_car", global_position)
	_carjack_ejected = false


func release_player() -> Vector3:
	if is_stunt_jumping:
		is_stunt_jumping = false
		GameState.set_stunt_slowmo(false)
	fp_drive_by_side = 0
	set_first_person_interior_mode(false)
	driver_player = null
	ai_mode = "PARKED"
	if domain == "land" and not is_motorcycle():
		AudioManager.play_vehicle_door(vehicle_type, true)
	return _find_safe_exit_pos()


func _find_safe_exit_pos() -> Vector3:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var origin: Vector3 = global_position + Vector3(0.0, 1.1, 0.0)

	# 水上载具优先寻找旁边 6m 内的游艇木码头或沙滩岸线，方便一键干爽登岸！
	if domain == "water":
		for dist_d: float in [3.2, 4.8, 6.4]:
			for ang_i: int in range(8):
				var ang: float = float(ang_i) * TAU / 8.0
				var cand := Vector3(global_position.x + cos(ang) * dist_d, 1.8, global_position.z + sin(ang) * dist_d)
				var dq := PhysicsRayQueryParameters3D.create(cand, cand + Vector3(0.0, -2.2, 0.0), 1)
				var dhit: Dictionary = space.intersect_ray(dq)
				if not dhit.is_empty() and float(dhit["position"].y) >= -0.18:
					return Vector3(cand.x, float(dhit["position"].y) + 0.25, cand.z)
		return global_position - global_transform.basis.x * 2.8 + Vector3(0.0, 0.1, 0.0)

	# 直升机在摩天大楼屋顶下机时，严格校验候选点脚下确有屋顶实心地板，绝不把玩家放到大楼悬崖外！
	var side_w: float = 2.65 if domain == "air" else 2.45
	var candidates: Array[Vector3] = [
		-global_transform.basis.x * side_w,
		global_transform.basis.x * side_w,
		(-global_transform.basis.x + global_transform.basis.z).normalized() * (side_w + 0.35),
		(global_transform.basis.x + global_transform.basis.z).normalized() * (side_w + 0.35),
		global_transform.basis.z * 3.4,
		-global_transform.basis.z * 3.4
	]
	for offset: Vector3 in candidates:
		var target: Vector3 = origin + offset
		var q := PhysicsRayQueryParameters3D.create(origin, target, 1 | 4 | 16)
		q.exclude = [get_rid()]
		if space.intersect_ray(q).is_empty():
			var fq := PhysicsRayQueryParameters3D.create(target + Vector3(0.0, 1.2, 0.0), target + Vector3(0.0, -3.2, 0.0), 1)
			var fhit: Dictionary = space.intersect_ray(fq)
			if not fhit.is_empty():
				return Vector3(target.x, float(fhit["position"].y) + 0.25, target.z)
			elif domain != "air":
				return Vector3(target.x, maxf(0.25, global_position.y + 0.25), target.z)
	if domain == "land":
		var fb_side: Vector3 = global_position - global_transform.basis.x * (get_half_width() + 0.95)
		return Vector3(fb_side.x, maxf(0.25, global_position.y + 0.25), fb_side.z)
	return global_position + Vector3(0.0, 1.85, 0.0)


func get_speed_kmh() -> float:
	return absf(current_speed) * 3.6


func apply_damage(amount: float, hit_pos: Vector3, attacker: Node = null) -> void:
	if is_destroyed:
		return
	# 犀牛重型坦克装甲对普通枪械与冷兵器免疫，仅受爆炸物、火焰与重撞损耗
	if is_tank() and amount < 180.0:
		return
	var punctured_wheel: int = -1
	if domain == "land" and hit_pos != Vector3.ZERO:
		var seg_through := Vector3.INF
		# 斜角射击车轮时，射线会先碰到车身矩形碰撞盒边角；若着弹高度位于轮拱下半区 (<0.76m)，沿弹道贯通投影 2.4m 精准判定目标车轮球体
		if to_local(hit_pos).y < 0.76 and attacker is Node3D:
			var att_n3: Node3D = attacker as Node3D
			var origin_est: Vector3 = att_n3.global_position + Vector3(0.0, 1.15, 0.0)
			if attacker.get("camera") is Camera3D:
				origin_est = (attacker.get("camera") as Camera3D).global_position
			var b_dir: Vector3 = (hit_pos - origin_est).normalized()
			if b_dir.length() > 0.1:
				seg_through = hit_pos + b_dir * 0.92
		punctured_wheel = try_puncture_wheel_near(hit_pos, seg_through, attacker)
	# 子弹直接命中轮胎橡胶时优先爆胎并折减车身结构伤害，避免想打轮胎射瘫车辆却直接把车打炸
	var chassis_dmg: float = amount * (0.28 if punctured_wheel >= 0 else 1.0)
	hp -= chassis_dmg
	if hit_pos != Vector3.ZERO and punctured_wheel < 0 and chassis_dmg > 2.0:
		var hit_loc_d: Vector3 = to_local(hit_pos)
		_record_zone_damage(hit_loc_d, clampf(chassis_dmg / maxf(max_hp, 1.0) * 1.25, 0.015, 0.45))
	else:
		_sync_damage_visuals()
	if attacker == GameState.player:
		GameState.notify_hit(hp <= 0.0)
		if hp > 0.0 and has_ai_driver and domain == "land" and punctured_wheel < 0:
			trigger_player_crash_incident(maxf(8.5, amount * 0.35), hit_pos, amount >= 22.0)
	if hp <= 0.0:
		_explode(attacker)
	elif hp <= max_hp * 0.25 and not is_on_fire:
		_ignite_fire(attacker)


func _ignite_fire(attacker: Node) -> void:
	if is_on_fire or is_destroyed or is_submerged:
		return
	is_on_fire = true
	_fire_countdown = 5.0
	_fire_attacker = attacker
	_fire_fx_cd = 0.0
	if _fire_light == null or not is_instance_valid(_fire_light):
		_fire_light = OmniLight3D.new()
		_fire_light.light_color = Color(1.0, 0.48, 0.12)
		_fire_light.light_energy = 4.2
		_fire_light.omni_range = 10.5
		_fire_light.shadow_enabled = false
		var sz_fl: Vector3 = ARCHETYPES.get(vehicle_type, ARCHETYPES["infernus"])["size"]
		if domain == "air":
			_fire_light.position = Vector3(0.0, sz_fl.y * 0.92, 0.25)
		elif domain == "water":
			_fire_light.position = Vector3(0.0, 1.05, sz_fl.z * 0.34)
		elif is_motorcycle():
			_fire_light.position = Vector3(0.0, 0.72, -0.15)
		else:
			_fire_light.position = Vector3(0.0, sz_fl.y * 0.78, -sz_fl.z * 0.34)
		add_child(_fire_light)
	AudioManager.play_sfx("crash", -4.5, 0.78)
	if driver_player != null and is_instance_valid(driver_player):
		GameState.push_feed("🔥 引擎起火警报", "车辆剧烈燃烧，3 秒后即将爆炸！立刻按 [F] 跳车逃生！", Color(1.0, 0.38, 0.14))


func _get_engine_smoke_world_pos() -> Vector3:
	var sz: Vector3 = ARCHETYPES.get(vehicle_type, ARCHETYPES["infernus"])["size"]
	var local_p: Vector3
	if domain == "air":
		local_p = Vector3(0.0, sz.y * 0.88, 0.30)
	elif domain == "water":
		local_p = Vector3(0.0, 0.88, sz.z * 0.36)
	elif is_motorcycle():
		local_p = Vector3(0.0, 0.56, -0.10)
	elif is_tank():
		local_p = Vector3(0.0, 1.72, sz.z * 0.28)
	else:
		local_p = Vector3(0.0, sz.y * 0.68, -sz.z * 0.36)
	return to_global(local_p)


func _emit_progressive_engine_smoke(delta: float) -> void:
	if is_destroyed or is_submerged or is_on_fire:
		return
	var hp_ratio: float = hp / maxf(max_hp, 1.0)
	var eff_dmg: float = maxf(1.0 - hp_ratio, dmg_front * 0.55)
	if eff_dmg < 0.28:
		return
	if _smoke_timer > 0.0:
		return
	var eng_pos: Vector3 = _get_engine_smoke_world_pos() + Vector3(randf_range(-0.22, 0.22), 0.0, randf_range(-0.22, 0.22))
	if hp_ratio < 0.34:
		# 阶段 3：重度黑油烟 + 机舱电火花
		_smoke_timer = 0.11
		_spawn_puff(eng_pos, Color(0.14, 0.14, 0.16, 0.72), randf_range(0.85, 1.25))
		if _engine_spark_cd <= 0.0:
			_engine_spark_cd = randf_range(0.65, 1.45)
			var w_n: Node = get_parent()
			if w_n != null:
				WeaponSystem.spawn_impact_sparks(w_n, eng_pos - Vector3(0.0, 0.22, 0.0), Color(0.65, 0.86, 1.0))
	elif hp_ratio < 0.54:
		# 阶段 2：浓灰机油烟
		_smoke_timer = 0.16
		_spawn_puff(eng_pos, Color(0.46, 0.47, 0.50, 0.50), randf_range(0.68, 0.98))
	else:
		# 阶段 1：散热器水箱白蒸汽
		_smoke_timer = 0.24
		_spawn_puff(eng_pos, Color(0.92, 0.94, 0.97, 0.30), randf_range(0.46, 0.72))


func _record_zone_damage(local_hit: Vector3, amount: float) -> void:
	if amount <= 0.001:
		return
	var sz: Vector3 = ARCHETYPES.get(vehicle_type, ARCHETYPES["infernus"])["size"]
	var hl: float = maxf(sz.z * 0.5, 1.0)
	if local_hit.z < -hl * 0.18:
		dmg_front = clampf(dmg_front + amount, 0.0, 1.0)
		front_crumple = dmg_front
		if domain == "land" and not is_tank():
			var broke_idx: int = -1
			if local_hit.x <= 0.16 and not headlight_broken[0] and (dmg_front >= 0.28 or amount >= 0.16):
				headlight_broken[0] = true
				broke_idx = 0
			elif local_hit.x >= -0.16 and not headlight_broken[1] and (dmg_front >= 0.32 or amount >= 0.16):
				headlight_broken[1] = true
				broke_idx = 1
			elif dmg_front >= 0.56:
				if not headlight_broken[0]:
					headlight_broken[0] = true
					broke_idx = 0
				elif not headlight_broken[1]:
					headlight_broken[1] = true
					broke_idx = 1
			if broke_idx >= 0 and get_parent() != null:
				var hl_w: Vector3 = to_global(Vector3((-1.0 if broke_idx == 0 else 1.0) * sz.x * 0.32, sz.y * 0.52, -hl))
				WeaponSystem.spawn_impact_sparks(get_parent(), hl_w, Color(0.94, 0.97, 1.0))
	elif local_hit.z > hl * 0.18:
		dmg_rear = clampf(dmg_rear + amount, 0.0, 1.0)
	if local_hit.x < -0.25:
		dmg_left = clampf(dmg_left + amount * 0.85, 0.0, 1.0)
	elif local_hit.x > 0.25:
		dmg_right = clampf(dmg_right + amount * 0.85, 0.0, 1.0)
	_sync_damage_visuals()


static func _get_cracked_glass_tex() -> Texture2D:
	if _cracked_glass_tex != null:
		return _cracked_glass_tex
	var sz_i: int = 256
	var img := Image.create(sz_i, sz_i, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var cx: float = float(sz_i) * 0.42
	var cy: float = float(sz_i) * 0.56
	var angles: Array[float] = [0.15, 0.62, 1.18, 1.72, 2.35, 2.88, 3.45, 4.02, 4.68, 5.22, 5.80]
	for ray_i: int in range(angles.size()):
		var ang: float = angles[ray_i]
		var max_r: float = 96.0 if (ray_i % 2 == 0) else 68.0
		for step: int in range(1, int(max_r)):
			var rf: float = float(step)
			var jitter: float = sin(rf * 0.14 + float(ray_i) * 1.9) * 0.06
			var px: int = int(round(cx + cos(ang + jitter) * rf))
			var py: int = int(round(cy + sin(ang + jitter) * rf))
			if px >= 1 and px < sz_i - 1 and py >= 1 and py < sz_i - 1:
				var a: float = clampf((1.0 - rf / max_r) * 0.95, 0.18, 0.95)
				img.set_pixel(px, py, Color(0.92, 0.96, 1.0, a))
				img.set_pixel(px + 1, py, Color(0.86, 0.92, 0.98, a * 0.55))
	for ring_r: float in [18.0, 36.0, 56.0]:
		var segs: int = 180
		for s: int in range(segs):
			var th: float = float(s) / float(segs) * TAU
			var rr: float = ring_r + sin(th * 5.0 + ring_r) * 2.5
			var px: int = int(round(cx + cos(th) * rr))
			var py: int = int(round(cy + sin(th) * rr))
			if px >= 1 and px < sz_i - 1 and py >= 1 and py < sz_i - 1:
				var a: float = clampf(0.82 - ring_r / 88.0, 0.24, 0.80)
				img.set_pixel(px, py, Color(0.94, 0.98, 1.0, a))
	for dy: int in range(-9, 10):
		for dx: int in range(-9, 10):
			var d: float = sqrt(float(dx * dx + dy * dy))
			if d <= 9.0:
				var px: int = int(cx) + dx
				var py: int = int(cy) + dy
				if px >= 0 and px < sz_i and py >= 0 and py < sz_i:
					img.set_pixel(px, py, Color(0.96, 0.98, 1.0, clampf((1.0 - d / 9.0) * 0.88, 0.0, 0.88)))
	_cracked_glass_tex = ImageTexture.create_from_image(img)
	return _cracked_glass_tex


static func _get_scorch_scuff_tex() -> Texture2D:
	if _scorch_scuff_tex != null:
		return _scorch_scuff_tex
	var sz_i: int = 128
	var img := Image.create(sz_i, sz_i, false, Image.FORMAT_RGBA8)
	var half: float = float(sz_i) * 0.5
	for y: int in range(sz_i):
		for x: int in range(sz_i):
			var nx: float = (float(x) - half) / half
			var ny: float = (float(y) - half) / half
			var d: float = sqrt(nx * nx * 1.1 + ny * ny * 1.6)
			var streak: float = 0.85 + 0.15 * sin(nx * 18.0 + ny * 9.0)
			var a: float = clampf((1.0 - smoothstep(0.18, 0.96, d)) * streak * 0.78, 0.0, 0.78)
			img.set_pixel(x, y, Color(0.06, 0.06, 0.07, a))
	_scorch_scuff_tex = ImageTexture.create_from_image(img)
	return _scorch_scuff_tex


func _ensure_damage_fx_nodes() -> void:
	if _damage_fx_root != null and is_instance_valid(_damage_fx_root):
		return
	if visual_root == null or domain != "land" or is_motorcycle() or is_tank():
		return
	var sz: Vector3 = ARCHETYPES.get(vehicle_type, ARCHETYPES["infernus"])["size"]
	_damage_fx_root = Node3D.new()
	_damage_fx_root.name = "DamageFXRoot"
	visual_root.add_child(_damage_fx_root)

	# 1. 前挡风玻璃蜘蛛网裂纹贴片（按各车型挡风玻璃倾角精确贴合）
	_windshield_crack_mat = StandardMaterial3D.new()
	_windshield_crack_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_windshield_crack_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_windshield_crack_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_windshield_crack_mat.albedo_texture = _get_cracked_glass_tex()
	_windshield_crack_mat.albedo_color = Color(1.0, 1.0, 1.0, 0.0)
	_windshield_crack_mat.no_depth_test = false
	_windshield_crack_mi = MeshInstance3D.new()
	var wq := QuadMesh.new()
	wq.size = Vector2(sz.x * 0.46, sz.y * 0.26)
	_windshield_crack_mi.mesh = wq
	_windshield_crack_mi.material_override = _windshield_crack_mat
	var ws_y: float = sz.y * (0.76 if vehicle_type == "vice_suv" else 0.73)
	var ws_z: float = -sz.z * (0.21 if vehicle_type == "vice_suv" else 0.26)
	var ws_tilt: float = -24.0 if vehicle_type == "vice_suv" else (-56.0 if vehicle_type in ["vipera_gt", "sabre_muscle", "ocean_cabrio"] else -42.0)
	_windshield_crack_mi.position = Vector3(0.0, ws_y, ws_z)
	_windshield_crack_mi.rotation_degrees = Vector3(ws_tilt, 0.0, 0.0)
	_windshield_crack_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_damage_fx_root.add_child(_windshield_crack_mi)

	# 2. 机盖接缝熏黑刮痕柔边贴片
	_hood_scorch_mat = StandardMaterial3D.new()
	_hood_scorch_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_hood_scorch_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_hood_scorch_mat.roughness = 0.92
	_hood_scorch_mat.albedo_texture = _get_scorch_scuff_tex()
	_hood_scorch_mat.albedo_color = Color(1.0, 1.0, 1.0, 0.0)
	_hood_scorch_mi = MeshInstance3D.new()
	var hq := QuadMesh.new()
	hq.size = Vector2(sz.x * 0.62, sz.z * 0.22)
	_hood_scorch_mi.mesh = hq
	_hood_scorch_mi.material_override = _hood_scorch_mat
	_hood_scorch_mi.position = Vector3(0.0, sz.y * (0.64 if vehicle_type == "vice_suv" else 0.58), -sz.z * 0.34)
	_hood_scorch_mi.rotation_degrees = Vector3(-84.0, 0.0, 0.0)
	_hood_scorch_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_damage_fx_root.add_child(_hood_scorch_mi)
	_bumper_sag_mi = null
	_bumper_sag_mat = null


func _sync_damage_visuals() -> void:
	var dmg_ratio: float = clampf(1.0 - hp / maxf(max_hp, 1.0), 0.0, 1.0)
	var wear: float = maxf(dmg_ratio, dmg_front * 0.65)
	if not is_destroyed and absf(wear - _last_applied_dmg_tier) >= 0.05:
		_last_applied_dmg_tier = wear
		var dull: float = clampf((wear - 0.18) / 0.72, 0.0, 1.0)
		if body_paint_mat != null:
			body_paint_mat.albedo_color = paint_color.darkened(dull * 0.16)
			body_paint_mat.roughness = lerpf(_body_paint_base_rough, minf(0.58, _body_paint_base_rough + 0.28), dull)
			body_paint_mat.clearcoat_roughness = lerpf(0.04, 0.36, dull)
		for entry: Dictionary in glb_all_mats:
			var m: StandardMaterial3D = entry.get("mat", null) as StandardMaterial3D
			if m != null:
				var bc: Color = entry["base_col"]
				m.albedo_color = bc.darkened(dull * 0.14)
				m.roughness = lerpf(float(entry["base_rough"]), minf(0.72, float(entry["base_rough"]) + 0.22), dull)
				if bool(entry["base_cc"]):
					m.clearcoat_roughness = lerpf(float(entry["base_cc_rough"]), 0.38, dull)

	if domain == "land" and not is_motorcycle() and not is_tank():
		if dmg_front >= 0.22 or dmg_ratio >= 0.22 or is_destroyed:
			_ensure_damage_fx_nodes()
			if _damage_fx_root != null and is_instance_valid(_damage_fx_root):
				var hide_fp: bool = (cockpit_root != null and is_instance_valid(cockpit_root) and cockpit_root.visible)
				_damage_fx_root.visible = not hide_fp
				if _windshield_crack_mat != null:
					var crack_a: float = clampf((maxf(dmg_front, dmg_ratio * 0.85) - 0.22) * 1.45, 0.0, 0.92)
					_windshield_crack_mat.albedo_color.a = crack_a
				if _hood_scorch_mat != null:
					var scorch_a: float = clampf((maxf(dmg_front, dmg_ratio) - 0.28) * 1.35, 0.0, 0.88)
					_hood_scorch_mat.albedo_color.a = scorch_a
				if _bumper_sag_mi != null:
					var show_sag: bool = dmg_front >= 0.50 or is_destroyed
					_bumper_sag_mi.visible = show_sag
					if show_sag:
						var sag_f: float = clampf((dmg_front - 0.45) * 1.6, 0.0, 1.0)
						var tilt_s: float = -1.0 if dmg_left >= dmg_right else 1.0
						_bumper_sag_mi.rotation_degrees = Vector3(6.0 * sag_f, tilt_s * 4.5 * sag_f, tilt_s * 7.5 * sag_f)
						_bumper_sag_mi.position.y = 0.22 - 0.05 * sag_f


func _update_vehicle_fire_state(delta: float) -> void:
	if is_destroyed or is_submerged:
		return
	# 原版罪恶都市经典机制：车辆底朝天翻车超过 2.0 秒自动引擎起火！
	if domain == "land" and global_transform.basis.y.y < 0.25:
		_flip_timer += delta
		if _flip_timer >= 2.0 and not is_on_fire:
			_ignite_fire(driver_player)
	else:
		_flip_timer = maxf(0.0, _flip_timer - delta * 2.0)

	if not is_on_fire:
		return
	_fire_countdown -= delta
	hp = maxf(1.0, hp - delta * (max_hp * 0.06))
	if _fire_light != null and is_instance_valid(_fire_light):
		_fire_light.light_energy = randf_range(3.2, 5.8)
	_fire_fx_cd -= delta
	if _fire_fx_cd <= 0.0:
		_fire_fx_cd = 0.09
		var eng_w: Vector3 = _get_engine_smoke_world_pos() + Vector3(randf_range(-0.32, 0.32), 0.0, randf_range(-0.32, 0.32))
		_spawn_puff(eng_w, Color(1.0, randf_range(0.32, 0.62), 0.08, 0.88), randf_range(0.75, 1.25))
		_spawn_puff(eng_w + Vector3(0.0, 0.62, 0.0), Color(0.14, 0.14, 0.16, 0.72), 1.08)
	if _fire_countdown <= 0.0:
		_explode(_fire_attacker)


func _check_pedestrian_runover(impact_vel: Vector3, spd: float) -> void:
	if spd < 2.2 or is_destroyed or is_submerged:
		return
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var cfg: Dictionary = ARCHETYPES.get(vehicle_type, ARCHETYPES["infernus"])
	var sz: Vector3 = cfg["size"]
	var half_w_stand: float = sz.x * 0.5 + 0.18
	var half_l_stand: float = sz.z * 0.5 + 0.20
	var half_w_down: float = sz.x * 0.44
	var half_l_down: float = sz.z * 0.40
	var check_vel: Vector3 = impact_vel
	if check_vel.length() < spd * 0.5:
		var fwd_dir: Vector3 = -global_transform.basis.z
		check_vel = fwd_dir * current_speed
	for n: Node in tree.get_nodes_in_group("npcs"):
		var npc: NpcActor = n as NpcActor
		if npc == null or not is_instance_valid(npc) or npc.is_dead or npc._veh_hit_cd > 0.0:
			continue
		if npc.global_position.distance_squared_to(global_position) > 18.5:
			continue
		var loc: Vector3 = to_local(npc.global_position)
		var is_down_now: bool = (npc._knockdown_timer > 0.0)
		var hw: float = half_w_down if is_down_now else half_w_stand
		var hl: float = half_l_down if is_down_now else half_l_stand
		if is_down_now and spd < 3.0:
			continue
		if absf(loc.x) <= hw and absf(loc.z) <= hl and loc.y >= -0.6 and loc.y <= 1.75:
			npc.apply_vehicle_hit(global_position, check_vel, driver_player)
			if driver_player != null and _ped_thud_cd <= 0.0:
				_ped_thud_cd = 0.24
				AudioManager.play_sfx("ped_hit_car", clampf(-9.5 + spd * 0.32, -9.0, -2.5), randf_range(0.92, 1.08))
				if driver_player.has_method("add_camera_shake"):
					driver_player.call("add_camera_shake", clampf(spd * 0.012, 0.06, 0.22))


func _explode(attacker: Node) -> void:
	if is_destroyed:
		return
	is_on_fire = false
	if _fire_light != null and is_instance_valid(_fire_light):
		_fire_light.queue_free()
		_fire_light = null
	if is_stunt_jumping:
		is_stunt_jumping = false
		GameState.set_stunt_slowmo(false)
	fp_drive_by_side = 0
	var was_police_heli: bool = (vehicle_type == "vcpd_heli" and ai_mode == "POLICE_HELI")
	set_first_person_interior_mode(false)
	is_destroyed = true
	has_ai_driver = false
	_sync_ai_driver_visual()
	hp = 0.0
	dmg_front = 1.0
	front_crumple = 1.0
	headlight_broken = [true, true]
	_wreck_smoke_timer = 18.0
	_disable_all_dynamic_lights()
	if body_paint_mat != null:
		body_paint_mat.albedo_color = Color(0.11, 0.10, 0.11)
		body_paint_mat.roughness = 0.94
		body_paint_mat.metallic = 0.08
		body_paint_mat.clearcoat_enabled = false
	if siren_left_mat != null:
		siren_left_mat.albedo_color = Color(0.12, 0.10, 0.10)
		siren_left_mat.emission_enabled = false
		siren_left_mat.emission_energy_multiplier = 0.0
	if siren_right_mat != null:
		siren_right_mat.albedo_color = Color(0.10, 0.10, 0.12)
		siren_right_mat.emission_enabled = false
		siren_right_mat.emission_energy_multiplier = 0.0
	for pm: StandardMaterial3D in glb_paint_mats:
		if pm != null:
			pm.albedo_color = Color(0.14, 0.13, 0.14)
			pm.roughness = 0.94
			pm.clearcoat_enabled = false
	for entry: Dictionary in glb_all_mats:
		var m: StandardMaterial3D = entry.get("mat", null) as StandardMaterial3D
		if m != null:
			var base_c: Color = entry["base_col"]
			m.albedo_color = base_c.darkened(0.84)
			m.roughness = 0.95
			m.metallic = 0.08
			m.clearcoat_enabled = false
			m.emission_enabled = false
	_sync_damage_visuals()
	if domain == "land" and is_on_floor():
		velocity.y = maxf(velocity.y, 2.8)
	_impact_pitch_vel += randf_range(-1.8, 1.8)
	_impact_roll_vel += randf_range(-1.8, 1.8)

	if driver_player != null and is_instance_valid(driver_player) and driver_player.has_method("force_eject_from_explosion"):
		driver_player.call("force_eject_from_explosion")
		driver_player = null

	if was_police_heli and attacker == GameState.player:
		GameState.ensure_min_wanted_stars(4, 110.0, "当空击落 VCPD 警用直升机", global_position, true)
		GameState.show_banner("CHOPPER DOWN!", "已击落 VCPD 猎鹰探照灯直升机！", Color(1.0, 0.52, 0.18))

	var world_n: Node3D = get_parent() as Node3D
	if world_n != null:
		WeaponSystem.spawn_explosion(world_n, global_position + Vector3(0.0, 1.0, 0.0), 12.8, 320.0, attacker)


func set_first_person_interior_mode(active: bool) -> void:
	if not active:
		fp_drive_by_side = 0
	if glass_mesh_inst != null and is_instance_valid(glass_mesh_inst):
		glass_mesh_inst.visible = not active
	if _damage_fx_root != null and is_instance_valid(_damage_fx_root):
		_damage_fx_root.visible = (not active) and (dmg_front >= 0.24 or hp < max_hp * 0.78)
	if cockpit_root != null and is_instance_valid(cockpit_root):
		cockpit_root.visible = active
	if driver_hands_node != null and is_instance_valid(driver_hands_node):
		var show_hands: bool = active and (driver_player != null and is_instance_valid(driver_player))
		driver_hands_node.visible = show_hands
		if show_hands:
			_update_cockpit_instruments()


func get_cockpit_eye_world_transform() -> Transform3D:
	if visual_root != null and is_instance_valid(visual_root):
		return visual_root.global_transform * Transform3D(Basis.IDENTITY, cockpit_eye_local)
	return global_transform * Transform3D(Basis.IDENTITY, cockpit_eye_local)


func _update_cockpit_instruments() -> void:
	if steering_wheel_pivot != null and is_instance_valid(steering_wheel_pivot) and not is_motorcycle():
		var max_sw_deg: float = 58.0 if domain == "land" else 38.0
		steering_wheel_pivot.rotation.z = steer_input * deg_to_rad(max_sw_deg)
	if rpm_bar_mesh != null and is_instance_valid(rpm_bar_mesh):
		var r_scale: float = clampf(engine_rpm, 0.14, 1.0)
		rpm_bar_mesh.scale.x = r_scale
		rpm_bar_mesh.position.x = -0.105 * (1.0 - r_scale)
	if center_screen_mat != null and driver_player != null and is_instance_valid(driver_player):
		var st_col: Color = GameState.get_current_radio()["color"]
		center_screen_mat.albedo_color = st_col.darkened(0.15)
		center_screen_mat.emission = st_col

	# 驾驶员双手与小臂 IK：日常双手握持 9 点与 3 点；单手探窗射击时腾出射击手，保留另一只手稳握方向盘上沿控车！
	if driver_hands_node != null and is_instance_valid(driver_hands_node) and driver_hands_node.visible and steering_wheel_pivot != null and cockpit_root != null:
		for arm_idx: int in range(2):
			var side_sign: float = -1.0 if arm_idx == 0 else 1.0
			var prefix: String = "Left" if arm_idx == 0 else "Right"
			var grip_sock: Node3D = steering_wheel_pivot.get_node_or_null(prefix + "GripSocket") as Node3D
			var hand_n: Node3D = driver_hands_node.get_node_or_null(prefix + "Hand") as Node3D
			var arm_mi: MeshInstance3D = driver_hands_node.get_node_or_null(prefix + "Forearm") as MeshInstance3D
			if grip_sock == null or hand_n == null or arm_mi == null:
				continue
			var arm_active: bool = true
			if fp_drive_by_side == -1 and arm_idx == 0:
				arm_active = false
			elif fp_drive_by_side == 1 and arm_idx == 1:
				arm_active = false
			hand_n.visible = arm_active
			arm_mi.visible = arm_active
			if not arm_active:
				continue
			var grip_world: Vector3 = grip_sock.global_position
			if fp_drive_by_side != 0:
				# 单手控盘时手掌上移至 10:30 / 1:30 发力位，视觉姿态更自然有力
				grip_world = steering_wheel_pivot.to_global(grip_sock.position + Vector3(-side_sign * 0.018, 0.048, 0.004))
			var grip_local: Vector3 = cockpit_root.to_local(grip_world)
			var shoulder_local: Vector3 = cockpit_eye_local + Vector3(side_sign * 0.21, -0.34, 0.09)
			hand_n.position = grip_local
			hand_n.basis = cockpit_root.global_transform.basis.inverse() * steering_wheel_pivot.global_transform.basis
			var diff: Vector3 = grip_local - shoulder_local
			var dist: float = diff.length()
			if dist > 0.02:
				var up_dir: Vector3 = diff / dist
				var ref_x := Vector3.RIGHT if absf(up_dir.dot(Vector3.RIGHT)) < 0.92 else Vector3.FORWARD
				var z_dir: Vector3 = ref_x.cross(up_dir).normalized()
				var x_dir: Vector3 = up_dir.cross(z_dir).normalized()
				arm_mi.transform = Transform3D(Basis(x_dir, up_dir * dist, z_dir), (shoulder_local + grip_local) * 0.5)


func _compute_police_heli_ai(delta: float) -> Vector4:
	if GameState.player == null or not is_instance_valid(GameState.player):
		return Vector4(0.0, 0.0, 0.0, 0.0)

	var p_pos: Vector3 = GameState.player.global_position
	if ai_mode == "POLICE_HELI" and GameState.wanted_level <= 0:
		ai_mode = "POLICE_HELI_RETREAT"

	if ai_mode == "POLICE_HELI_RETREAT":
		var away: Vector3 = global_position - p_pos
		away.y = 0.0
		if away.length() > 215.0 or global_position.y > 145.0:
			queue_free()
			return Vector4.ZERO
		var away_dir: Vector3 = away.normalized() if away.length() > 1.0 else Vector3(0.0, 0.0, -1.0)
		var fwd_r := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
		var right_r := Vector3(cos(rotation.y), 0.0, -sin(rotation.y))
		var yaw_cmd_r: float = clampf(-right_r.dot(away_dir) * 2.2, -1.0, 1.0)
		return Vector4(0.88, yaw_cmd_r, 0.0, 0.72)

	# 追踪玩家速度矢量：目视锁定期间压迫领航；脱离视野后在最后目击区域高空盘旋扫探照灯（不再穿楼透视死盯！）
	var p_vel: Vector3 = GameState.player.velocity
	var pv: VehicleActor = GameState.player.get("current_vehicle") as VehicleActor
	if pv != null and is_instance_valid(pv):
		p_vel = pv.velocity
	var p_horiz_vel := Vector3(p_vel.x, 0.0, p_vel.z)
	var p_spd: float = p_horiz_vel.length()
	var track_pos: Vector3 = p_pos if GameState.in_police_sight else GameState.get_police_search_target()

	_heli_orbit_angle = fmod(_heli_orbit_angle + delta * (0.42 if p_spd > 8.0 else 0.56) * _heli_orbit_dir, TAU)
	var desired_pt: Vector3
	if GameState.in_police_sight and p_spd > 5.0:
		var move_dir: Vector3 = p_horiz_vel / p_spd
		var side_dir := Vector3(-move_dir.z, 0.0, move_dir.x)
		desired_pt = track_pos + move_dir * clampf(38.0 + p_spd * 0.52, 42.0, 56.0) + side_dir * (sin(_heli_orbit_angle) * 12.5)
	else:
		var orbit_r: float = 34.0 if GameState.in_police_sight else 46.0
		desired_pt = track_pos + Vector3(cos(_heli_orbit_angle) * orbit_r, 0.0, sin(_heli_orbit_angle) * orbit_r)

	# 探测直升机下方与前方的摩天大楼屋顶高度，低空掠街追捕同时自动拉升规避高楼！
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var max_obs_y: float = p_pos.y
	for probe_xz: Vector3 in [
		global_position,
		global_position + Vector3(velocity.x, 0.0, velocity.z) * 0.75,
		desired_pt
	]:
		var rq := PhysicsRayQueryParameters3D.create(
			Vector3(probe_xz.x, 165.0, probe_xz.z),
			Vector3(probe_xz.x, -1.0, probe_xz.z),
			1
		)
		var rhit: Dictionary = space.intersect_ray(rq)
		if not rhit.is_empty():
			max_obs_y = maxf(max_obs_y, float(rhit["position"].y))

	var target_alt: float = clampf(maxf(p_pos.y + 18.0, max_obs_y + 14.5) + sin(_heli_orbit_angle * 1.7) * 1.6, 17.5, 165.0)
	var to_goal := Vector3(desired_pt.x - global_position.x, 0.0, desired_pt.z - global_position.z)
	var goal_dist: float = to_goal.length()
	var to_player_flat := Vector3(p_pos.x - global_position.x, 0.0, p_pos.z - global_position.z)
	var player_dist_flat: float = to_player_flat.length()

	var fwd := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
	var right := Vector3(cos(rotation.y), 0.0, -sin(rotation.y))

	# 远距离全速朝拦截点冲刺；抵近 62m 内时将机鼻转向玩家保持探照灯威慑姿态，同时靠横向/后退姿态伴飞领航！
	var look_vec: Vector3 = to_goal.normalized() if goal_dist > 36.0 else (
		to_player_flat.normalized() if player_dist_flat > 2.0 else fwd
	)
	var yaw_cmd: float = clampf(-right.dot(look_vec) * 2.35, -1.0, 1.0)

	var desired_horiz_vel: Vector3 = Vector3.ZERO
	if goal_dist > 2.5:
		var chase_spd: float = clampf(goal_dist * 1.45 + p_spd * 0.88, 8.0, max_speed)
		desired_horiz_vel = (to_goal / goal_dist) * chase_spd

	var thr_cmd: float = clampf((desired_horiz_vel.dot(fwd) / max_speed) * 1.35, -0.45, 1.0)
	var str_cmd: float = clampf(desired_horiz_vel.dot(right) / 18.0, -1.0, 1.0)
	var alt_err: float = target_alt - global_position.y
	var lift_cmd: float = clampf(alt_err * 0.16, -0.85, 1.0)

	# 3 星及以上通缉：舱门特警射手仅在真正目视锁定且视线无建筑遮挡时向地面目标发射可见曳光压制点射
	_heli_burst_cd -= delta
	if GameState.wanted_level >= 3 and GameState.in_police_sight and _heli_burst_cd <= 0.0 and player_dist_flat < 78.0:
		if GameState.has_clear_world_los(global_position - Vector3(0.0, 1.0, 0.0), p_pos + Vector3(0.0, 1.1, 0.0)):
			_heli_burst_cd = randf_range(1.25, 2.05) if GameState.wanted_level == 3 else randf_range(0.78, 1.35)
			_fire_police_heli_burst(p_pos + Vector3(0.0, 0.9, 0.0))

	return Vector4(thr_cmd, yaw_cmd, str_cmd, lift_cmd)


func _fire_police_heli_burst(target_world: Vector3) -> void:
	var world_root: Node3D = get_parent() as Node3D
	if world_root == null:
		return
	var muzzle: Vector3 = global_position + global_transform.basis.x * 1.15 + Vector3(0.0, 0.45, 0.0)
	var spread := Vector3(randf_range(-2.1, 2.1), randf_range(-1.1, 1.1), randf_range(-2.1, 2.1))
	var end_pt: Vector3 = target_world + spread
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(muzzle, end_pt + (end_pt - muzzle).normalized() * 14.0, 1 | 2 | 4)
	q.exclude = [get_rid()]
	var hit: Dictionary = space.intersect_ray(q)
	AudioManager.play_sfx("smg", -10.5, randf_range(0.90, 1.04))
	if not hit.is_empty():
		var hp_pt: Vector3 = hit["position"]
		WeaponSystem.spawn_tracer(world_root, muzzle, hp_pt, Color(1.0, 0.88, 0.42))
		var col_obj: Object = hit["collider"]
		if col_obj != null and col_obj.has_method("apply_damage"):
			col_obj.call("apply_damage", 4.5, hp_pt, self)
	else:
		WeaponSystem.spawn_tracer(world_root, muzzle, end_pt, Color(1.0, 0.88, 0.42))


func _update_police_heli_searchlight(delta: float) -> void:
	if is_destroyed:
		return

	# 1. 机腹红蓝高频警务爆闪灯
	if vehicle_type == "vcpd_heli" and siren_left_mat != null and siren_right_mat != null:
		var strobe_on: bool = (ai_mode == "POLICE_HELI") or (driver_player != null and GameState.wanted_level > 0)
		if strobe_on:
			_siren_phase += delta * 13.5
			var left_hi: bool = sin(_siren_phase) > 0.0
			siren_left_mat.emission_energy_multiplier = 6.2 if left_hi else 0.35
			siren_right_mat.emission_energy_multiplier = 0.35 if left_hi else 6.2
			if siren_omni != null:
				siren_omni.visible = true
				siren_omni.light_color = Color(1.0, 0.12, 0.20) if left_hi else Color(0.14, 0.52, 1.0)
				siren_omni.light_energy = 4.2 if GameState.night_factor > 0.25 else 2.2
		else:
			siren_left_mat.emission_energy_multiplier = 0.3
			siren_right_mat.emission_energy_multiplier = 0.3
			if siren_omni != null:
				siren_omni.visible = false

	# 2. 万向高能体积探照灯光束 + 地面实时追踪圆斑
	if searchlight_gimbal == null or searchlight_spot == null or searchlight_beam_pivot == null:
		return

	var beam_should_on: bool = (ai_mode == "POLICE_HELI") or (driver_player != null and vehicle_type == "vcpd_heli")
	searchlight_active = beam_should_on
	if not beam_should_on:
		searchlight_spot.visible = false
		searchlight_beam_pivot.visible = false
		if searchlight_ground_disc != null:
			searchlight_ground_disc.visible = false
		searchlight_locked_on_player = false
		return

	var desired_aim: Vector3 = global_position + Vector3(-sin(rotation.y), -0.85, -cos(rotation.y)) * 32.0
	var p_node: Node3D = GameState.player as Node3D
	if ai_mode == "POLICE_HELI" and p_node != null and is_instance_valid(p_node):
		var p_fwd_aim := Vector3(0.0, 0.0, -1.0)
		var pv_aim: VehicleActor = GameState.player.get("current_vehicle") as VehicleActor
		if pv_aim != null and is_instance_valid(pv_aim):
			p_fwd_aim = Vector3(-sin(pv_aim.rotation.y), 0.0, -cos(pv_aim.rotation.y))
		var p_right_aim := Vector3(-p_fwd_aim.z, 0.0, p_fwd_aim.x)
		# 探照灯光斑在玩家车头前方 11.5m 与左右路面间压迫式横扫搜索，既保持锁定，又让光锥从侧面呈现锐利斜切光束直落湿润沥青路面！
		var sweep_side: float = sin(_wave_phase * 1.15) * 4.5
		desired_aim = p_node.global_position + p_fwd_aim * 11.5 + p_right_aim * sweep_side + Vector3(0.0, 0.08, 0.0)
	elif driver_player != null and "camera" in driver_player:
		var p_cam: Camera3D = driver_player.get("camera") as Camera3D
		if p_cam != null:
			desired_aim = p_cam.global_position - p_cam.global_transform.basis.z.normalized() * 65.0

	if _searchlight_aim_world == Vector3.ZERO:
		_searchlight_aim_world = desired_aim
	else:
		_searchlight_aim_world = _searchlight_aim_world.lerp(desired_aim, clampf(delta * 7.2, 0.0, 1.0))

	var g_orig: Vector3 = searchlight_gimbal.global_position
	var to_aim: Vector3 = _searchlight_aim_world - g_orig
	if to_aim.length() < 1.0:
		to_aim = Vector3(0.0, -1.0, -0.2)
	var aim_dir: Vector3 = to_aim.normalized()
	if absf(aim_dir.dot(Vector3.UP)) > 0.985:
		aim_dir = (aim_dir + Vector3(0.08, 0.0, 0.0)).normalized()
	searchlight_gimbal.look_at(g_orig + aim_dir * 20.0, Vector3.UP)

	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var max_beam: float = 148.0
	var rq := PhysicsRayQueryParameters3D.create(g_orig, g_orig + aim_dir * max_beam, 1 | 2 | 4)
	rq.exclude = [get_rid()]
	var rhit: Dictionary = space.intersect_ray(rq)
	var hit_pt: Vector3 = g_orig + aim_dir * 46.0
	var has_surface_hit: bool = false
	if not rhit.is_empty():
		hit_pt = rhit["position"]
		has_surface_hit = true
	if aim_dir.y < -0.05:
		var t_water: float = (WATER_LEVEL_Y - g_orig.y) / aim_dir.y
		if t_water > 1.0 and t_water < max_beam:
			var w_pt: Vector3 = g_orig + aim_dir * t_water
			if not has_surface_hit or t_water < g_orig.distance_to(hit_pt):
				hit_pt = w_pt
				has_surface_hit = true

	var beam_len: float = clampf(g_orig.distance_to(hit_pt), 4.0, max_beam)
	var cone_w: float = clampf(beam_len / 48.0, 0.52, 1.25)

	var night_boost: float = lerpf(0.58, 1.0, clampf(maxf(GameState.night_factor, GameState.rain_intensity * 0.8), 0.0, 1.0))
	searchlight_spot.visible = true
	searchlight_spot.light_energy = lerpf(5.8, 11.2, night_boost)
	searchlight_spot.spot_range = beam_len + 22.0

	searchlight_beam_pivot.visible = true
	searchlight_beam_pivot.scale = Vector3(cone_w, cone_w, beam_len)
	if searchlight_beam_mat != null:
		searchlight_beam_mat.albedo_color = Color(0.86, 0.95, 1.0, lerpf(0.42, 0.88, night_boost))

	searchlight_ground_pos = hit_pt
	if searchlight_ground_disc != null:
		searchlight_ground_disc.visible = has_surface_hit
		if has_surface_hit:
			searchlight_ground_disc.global_position = hit_pt + Vector3(0.0, 0.10, 0.0)
			searchlight_ground_disc.global_rotation = Vector3.ZERO
			searchlight_ground_disc.scale = Vector3(cone_w * 0.85, 1.0, cone_w * 0.85)
			if searchlight_disc_mat != null:
				searchlight_disc_mat.albedo_color = Color(0.92, 0.98, 1.0, lerpf(0.48, 0.92, night_boost))

	# 探照灯光斑照中玩家周围搜索圈（且未被桥底/车库屋顶遮挡）时，持续锁定警方视野冷却计时！
	searchlight_locked_on_player = false
	if ai_mode == "POLICE_HELI" and p_node != null and is_instance_valid(p_node):
		if hit_pt.distance_to(p_node.global_position) < 20.0:
			searchlight_locked_on_player = true
			GameState.wanted_cooldown_timer = maxf(GameState.wanted_cooldown_timer, 5.5)


func _mat(col: Color, rough: float, metal: float = 0.1, emis: Color = Color.BLACK, emis_e: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if emis_e > 0.0:
		m.emission_enabled = true
		m.emission = emis
		m.emission_energy_multiplier = emis_e
	return m

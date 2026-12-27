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
var engine_type: String = "P" # P / D / E
var num_gears: int = 5
var gear_ratios: Array[float] = [0.22, 0.42, 0.62, 0.82, 1.04]
var steer_lock_deg: float = 30.0
var percent_submerged: int = 75
var traction_bias: float = 0.50
var brake_bias: float = 0.55
var has_abs: bool = false
var seat_offset_dist: float = 0.25
var handling_flags: int = 0
var bike_handling: Dictionary = {}
var boat_handling: Dictionary = {}
var flying_handling: Dictionary = {}
var _handling_com: Vector3 = Vector3.ZERO
var _traction_loss: float = 0.85
var _susp_anti_dive: float = 0.25
var _susp_bias: float = 0.50
var monetary_value: int = 12000
var handling_dim: Vector3 = Vector3(2.0, 1.5, 4.5)
var _front_lights_type: int = 0
var _rear_lights_type: int = 0
var _exhaust_puff_cd: float = 0.0
var _exhaust_local: Vector3 = Vector3.ZERO
var _has_exhaust_local: bool = false
var _last_wheel_surf: Dictionary = {}
var vehicle_mass: float = 1600.0
var has_siren: bool = false
var player_siren_active: bool = false
var _horn_hold_sec: float = 0.0
var _horn_was_down: bool = false
var _horn_airhorn_played: bool = false
var _water_cannon_cd: float = 0.0
var _wheelie_pitch: float = 0.0
var _wheelie_timer: float = 0.0
var _wheelie_dist: float = 0.0
var _stoppie_timer: float = 0.0
var _stoppie_dist: float = 0.0
var _heli_skel: Skeleton3D = null
var _heli_top_rotor_bone: int = -1
var _heli_rear_rotor_bone: int = -1
var _heli_prop_bone: int = -1
var _heli_top_rotor_rest: Quaternion = Quaternion.IDENTITY
var _heli_rear_rotor_rest: Quaternion = Quaternion.IDENTITY
var _heli_prop_rest: Quaternion = Quaternion.IDENTITY
var _heli_top_angle: float = 0.0
var _heli_rear_angle: float = 0.0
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
var _last_applied_dmg_tier: float = -1.0
var _body_paint_base_rough: float = 0.13
var _body_paint_base_metal: float = 0.78
static var _cracked_glass_tex: Texture2D = null
static var _scorch_scuff_tex: Texture2D = null
static var _plate_quad_mesh: QuadMesh = null
static var _plate_glow_mat: StandardMaterial3D = null
static var _domelight_sphere_mesh: SphereMesh = null
static var _domelight_mat: StandardMaterial3D = null
static var _puff_quad_mesh: QuadMesh = null
static var _splash_quad_mesh: QuadMesh = null
static var _wheel_spray_quad_mesh: QuadMesh = null
static var _wheel_spray_ramp: Gradient = null
static var _rim_spark_cyl_mesh: CylinderMesh = null
static var _rim_spark_ramp: Gradient = null
static var _damage_unit_quad_mesh: QuadMesh = null
static var _rappel_rope_cyl_mesh: CylinderMesh = null
static var _rappel_rope_mat: StandardMaterial3D = null


static func clear_cache() -> void:
	_cracked_glass_tex = null
	_scorch_scuff_tex = null
	_soft_mist_tex = null
	_plate_quad_mesh = null
	_plate_glow_mat = null
	_domelight_sphere_mesh = null
	_domelight_mat = null
	_puff_quad_mesh = null
	_splash_quad_mesh = null
	_wheel_spray_quad_mesh = null
	_wheel_spray_ramp = null
	_rim_spark_cyl_mesh = null
	_rim_spark_ramp = null
	_damage_unit_quad_mesh = null
	_rappel_rope_cyl_mesh = null
	_rappel_rope_mat = null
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
var _fw_pitch: float = 0.0
var _fw_bank: float = 0.0
var _fw_speed: float = 0.0
var _bailout_coast_timer: float = 0.0
var mr_whoopee_jingle_active: bool = false
var _deal_customer_cd: float = 0.0
var _ai_obs_dist: float = 999.0
var _ai_wall_close: bool = false
var _ai_obs_queued_traffic: bool = false
var _ai_obs_ready: bool = false

var paint_color: Color = Color(1.0, 0.22, 0.62)
var paint_color_2: Color = Color(0.92, 0.92, 0.95)
var secondary_paint_mat: StandardMaterial3D = null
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
var wheel_holders: Array[Node3D] = []
var wheel_rest_positions: Array[Vector3] = []
var _wheel_susp_offsets: Array[float] = []
var _wheel_ground_y: Array[float] = []
var _wheel_ground_valid: Array[bool] = []
var _vehicle_wheel_r: float = 0.35
var _susp_low: float = -0.15
var _susp_up: float = 0.25
var _susp_initialized: bool = false
var _bike_skel: Skeleton3D = null
var _bike_fork_bone: int = -1
var _bike_bar_bone: int = -1
var _bike_wf_bone: int = -1
var _bike_wr_bone: int = -1
var _bike_fork_rest: Quaternion = Quaternion.IDENTITY
var _bike_bar_rest: Quaternion = Quaternion.IDENTITY
var _bike_wf_rest: Quaternion = Quaternion.IDENTITY
var _bike_wr_rest: Quaternion = Quaternion.IDENTITY
var _bike_wheel_spin_x: float = 0.0
var _bike_wheel_locals: Array[Vector3] = []
var _tank_skel: Skeleton3D = null
var _tank_turret_bone: int = -1
var _tank_turret_rest: Quaternion = Quaternion.IDENTITY
var _damage_rig: Dictionary = {}
var _damage_skel: Skeleton3D = null
var _damage_mesh_inst: MeshInstance3D = null
var _has_skel_damage_rig: bool = false
var _part_damage_state: Dictionary = {}
var _part_hinge_angle: Dictionary = {}
var _part_hinge_vel: Dictionary = {}
var _last_throttle_cmd: float = 0.0
var headlight_spots: Array[SpotLight3D] = []
var headlight_cones: Array[MeshInstance3D] = []
var taillight_coronas: Array[MeshInstance3D] = []
var siren_coronas: Array[MeshInstance3D] = []
var underbody_shadow_mi: MeshInstance3D = null
var _ush_base_scale: Vector2 = Vector2.ONE
var tail_omni: OmniLight3D = null
var siren_omni: OmniLight3D = null
var glb_paint_mats: Array[StandardMaterial3D] = []
var glb_paint2_mats: Array[StandardMaterial3D] = []
var glb_all_mats: Array[Dictionary] = []
var cockpit_root: Node3D = null
var steering_wheel_pivot: Node3D = null
var rpm_bar_mesh: MeshInstance3D = null
var center_screen_mat: StandardMaterial3D = null
var cockpit_eye_local: Vector3 = Vector3(-0.37, 1.04, 0.05)

var searchlight_gimbal: Node3D = null
var searchlight_spot: SpotLight3D = null
var searchlight_beam_pivot: Node3D = null
var searchlight_beam_mat: StandardMaterial3D = null
var searchlight_ground_disc: MeshInstance3D = null
var searchlight_disc_mat: StandardMaterial3D = null
var _searchlight_aim_world: Vector3 = Vector3.ZERO
var _heli_orbit_angle: float = 0.0
var _heli_orbit_dir: float = 1.0
var _heli_burst_cd: float = 1.5
var _marine_burst_cd: float = 1.1
var _heli_rappel_cd: float = 12.0
var _heli_rappel_timer: float = 0.0
var _heli_rappel_anchor: Vector3 = Vector3.ZERO
var _heli_rappel_ground_y: float = 0.0
var _heli_rappel_ropes: Array[MeshInstance3D] = []
var _heli_rappellers: Array[Dictionary] = []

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

# 撞车刮擦事故响应与双闪警示灯状态
var _collision_fx_cd: float = 0.0
var _incident_triggered: bool = false
var _incident_exit_delay: float = 0.0
var _incident_impact_spd: float = 0.0
var _incident_from_attack: bool = false
var _hazard_timer: float = 0.0
var _hazard_phase: float = 0.0
var radio_station_idx: int = 10
var entry_bonus_claimed: bool = false
var has_car_alarm: bool = false
var doors_locked: bool = false
var _alarm_timer: float = 0.0
var _alarm_beep_cd: float = 0.0
var _hydraulics_offset: float = 0.0
var _hydraulics_vel: float = 0.0
var _hydraulics_cd: float = 0.0
var _bus_stop_cd: float = 0.0
var _bus_passenger_count: int = 0
var _last_alighted_stop_idx: int = -1
var _coach_boarding_ped: NpcActor = null
var _marine_path_idx: int = -99
var _marine_wp_idx: int = 0
var _marine_dir: int = 1
static var _sea_paths_cache: Dictionary = {}
static var _bus_stops_cache: Array = []
var _ai_passenger_seeds: Array[int] = []
var _ai_passenger_visuals: Array[CharacterVisuals] = []
var _passenger_npcs: Array[Node] = []
var _ai_driver_hp: float = 100.0
var _packer_ramp_body: StaticBody3D = null
var _rollover_angle: float = 0.0
var _rollover_ang_vel: float = 0.0
var _upside_down_timer: float = 0.0
var bomb_armed: bool = false
var bomb_primed: bool = false
var bomb_waiting_driver_entry: bool = false
var bomb_countdown: float = 0.0
var _bomb_beep_cd: float = 0.0
var dispatch_target_pos: Vector3 = Vector3.ZERO
var dispatch_target_veh: VehicleActor = null
var _dispatch_done: bool = false

# 高架特技飞跃坡道发射物理与慢动作镜头追踪状态
var is_stunt_jumping: bool = false
var _stunt_reward_pending: bool = false
var stunt_cam_side: float = 1.0
var usj_fixed_cam_active: bool = false
var usj_cam_pos: Vector3 = Vector3.ZERO
var _active_usj_id: int = 0
var _active_usj_target: Vector3 = Vector3.ZERO
var _usj_target_reached: bool = false
var _air_yaw_accum: float = 0.0
var _air_flip_accum: float = 0.0
var _prev_air_yaw: float = 0.0
var _ground_slope_pitch: float = 0.0
var _ground_slope_roll: float = 0.0
var _recent_ramp_vy: float = 0.0
var _recent_ramp_timer: float = 0.0
var _was_on_floor_prev: bool = true
var _jump_start_pos: Vector3 = Vector3.ZERO
var _jump_peak_y: float = 0.0
var _stunt_real_elapsed: float = 0.0
var _landing_jounce: float = 0.0

# 车轮独立破损物理与轮毂擦地火花状态
const WHEEL_LABELS: Array[String] = ["左前轮", "右前轮", "左后轮", "右后轮"]
const BIKE_WHEEL_LABELS: Array[String] = ["前轮", "后轮"]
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
var _extinguish_accum: float = 0.0
var _fire_fx_cd: float = 0.0
var _fire_light: OmniLight3D = null
var _fire_attacker: Node = null
var _ped_thud_cd: float = 0.0
var _panic_timer: float = 0.0
var _blocked_horn_timer: float = 0.0
var _blocked_horn_cd: float = 0.0
var _grip_hop_cd: float = 0.0
var _cheat_wheel_scaled: bool = false
var _cheat_invisible_chassis: bool = false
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
var _vc_nav_opp_lanes: int = 1
var _vc_reverse_timer: float = 0.0
var _vc_reverse_steer: float = 0.0


func bind_vc_road_link(cur_id: int, next_id: int, lanes_f: int, median_h: float, cross_flag: int, lane_i: int, opp_lanes_f: int = 1) -> void:
	_vc_nav_cur = cur_id
	_vc_nav_next = next_id
	_vc_nav_lanes = maxi(1, lanes_f)
	_vc_nav_median = median_h
	_vc_nav_cross = cross_flag
	_vc_nav_opp_lanes = maxi(0, opp_lanes_f)
	_vc_nav_lane_idx = clampi(lane_i, 0, _vc_nav_lanes - 1)


func setup_vehicle(arch_id: String, color_override: Color = Color(0, 0, 0, 0), mode: String = "TRAFFIC") -> void:
	vehicle_type = VehicleCatalog.resolve_id(arch_id)
	var cfg: Dictionary = VehicleCatalog.get_spec(vehicle_type)
	domain = String(cfg["domain"])
	visual_class = String(cfg.get("visual_class", "sedan"))
	var hfull: Dictionary = VehicleCatalog.get_full_handling(vehicle_type)
	drive_type = String(hfull.get("drive_type", cfg.get("drive_type", "R"))).to_upper()
	engine_type = String(hfull.get("engine_type", cfg.get("engine_type", "P"))).to_upper()
	num_gears = clampi(int(hfull.get("gears", cfg.get("gears", 5))), 1, 5)
	gear_ratios.clear()
	if num_gears <= 1:
		gear_ratios.append(1.04)
	else:
		for gi: int in range(num_gears):
			var frac: float = float(gi + 1) / float(num_gears)
			gear_ratios.append(lerpf(0.20, 1.04, pow(frac, 0.92)) if gi < num_gears - 1 else 1.04)
	steer_lock_deg = clampf(float(hfull.get("steering_lock", cfg.get("steer_lock", 30.0))), 10.0, 48.0)
	percent_submerged = clampi(int(hfull.get("percent_submerged", 75)), 10, 125)
	traction_bias = clampf(float(hfull.get("traction_bias", cfg.get("traction_bias", 0.50))), 0.15, 0.85)
	brake_bias = clampf(float(hfull.get("brake_bias", 0.55)), 0.15, 0.85)
	has_abs = bool(hfull.get("abs", false))
	seat_offset_dist = float(hfull.get("seat_offset_dist", 0.25))
	handling_flags = int(hfull.get("flags", 0))
	_susp_up = clampf(float(hfull.get("susp_upper_limit", 0.25)), 0.08, 0.55)
	_susp_low = clampf(float(hfull.get("susp_lower_limit", -0.15)), -0.45, -0.04)
	bike_handling = VehicleCatalog.get_bike_handling(vehicle_type)
	boat_handling = VehicleCatalog.get_boat_handling(vehicle_type)
	flying_handling = VehicleCatalog.get_flying_handling(vehicle_type)
	var com_a: Array = hfull.get("com", [0.0, 0.0, 0.0]) as Array
	if com_a.size() >= 3:
		_handling_com = Vector3(float(com_a[0]), float(com_a[2]), -float(com_a[1]))
	_traction_loss = clampf(float(hfull.get("traction_loss", 0.85)), 0.35, 1.35)
	_susp_anti_dive = clampf(float(hfull.get("susp_anti_dive", 0.25)), 0.0, 0.90)
	_susp_bias = clampf(float(hfull.get("susp_bias", 0.50)), 0.15, 0.85)
	monetary_value = maxi(500, int(hfull.get("monetary_value", 12000)))
	var hdim_a: Array = hfull.get("dim", []) as Array
	if hdim_a.size() >= 3:
		handling_dim = Vector3(float(hdim_a[0]), float(hdim_a[2]), float(hdim_a[1]))
	var h_max_vel_kmh: float = float(hfull.get("max_vel_kmh", 0.0))
	var h_engine_accel: float = float(hfull.get("engine_accel", 0.0))
	var h_brake_decel: float = float(hfull.get("brake_decel", 0.0))
	var h_traction_mult: float = float(hfull.get("traction_mult", 0.0))
	_front_lights_type = int(hfull.get("front_lights", 0))
	_rear_lights_type = int(hfull.get("rear_lights", 0))
	vehicle_mass = float(hfull.get("mass", cfg.get("mass", 1500.0)))
	has_siren = bool(cfg.get("has_siren", false))
	display_name = String(cfg["name"])
	max_speed = float(cfg["max_speed"])
	accel_rate = float(cfg["accel"])
	brake_rate = float(cfg["brake"])
	wheelbase = float(cfg["wheelbase"])
	max_lat_g = float(cfg["max_lat_g"])
	normal_grip = float(cfg["grip"])
	drift_grip = float(cfg["drift_grip"])
	if domain == "land":
		if is_motorcycle():
			# Use drag-adjusted archetype tiers rather than raw placeholder 190 km/h bike table rows
			var bike_id: String = VehicleCatalog.resolve_id(vehicle_type)
			match bike_id:
				"faggio":
					max_speed = 31.94
					accel_rate = 8.20
					brake_rate = 15.80
					normal_grip = 8.20
					drift_grip = 1.95
				"pizza_boy":
					max_speed = 33.33
					accel_rate = 8.80
					brake_rate = 16.40
					normal_grip = 8.40
					drift_grip = 1.98
				"freeway":
					max_speed = 42.22
					accel_rate = 11.40
					brake_rate = 17.20
					normal_grip = 8.60
					drift_grip = 1.90
				"angel":
					max_speed = 43.33
					accel_rate = 11.80
					brake_rate = 17.60
					normal_grip = 8.80
					drift_grip = 1.95
				"sanchez":
					max_speed = 43.89
					accel_rate = 12.60
					brake_rate = 19.20
					normal_grip = 10.60
					drift_grip = 2.40
				"pcj_600":
					max_speed = 52.22
					accel_rate = 14.20
					brake_rate = 20.40
					normal_grip = 11.40
					drift_grip = 2.05
		else:
			var land_id: String = VehicleCatalog.resolve_id(vehicle_type)
			match land_id:
				"caddy":
					max_speed = 20.83
					accel_rate = 5.40
					brake_rate = 11.20
					normal_grip = 7.40
					drift_grip = 1.65
				"baggage":
					max_speed = 19.44
					accel_rate = 4.90
					brake_rate = 10.60
					normal_grip = 7.60
					drift_grip = 1.60
				"ambulance":
					max_speed = 40.28
					accel_rate = 7.40
					brake_rate = 12.20
					normal_grip = 7.40
					drift_grip = 1.50
				"barracks_ol":
					max_speed = 34.72
					accel_rate = 4.60
					brake_rate = 11.80
					normal_grip = 6.50
					drift_grip = 1.25
				_:
					if h_max_vel_kmh > 10.0:
						var vel_ratio: float = clampf((h_max_vel_kmh / 3.6) / maxf(10.0, max_speed), 0.68, 1.35)
						max_speed *= vel_ratio
					if h_engine_accel > 1.0:
						var acc_ratio: float = clampf((h_engine_accel * 0.42) / maxf(2.0, accel_rate), 0.65, 1.45)
						accel_rate *= acc_ratio
					if h_brake_decel > 0.5:
						var brk_ratio: float = clampf((h_brake_decel * 1.9) / maxf(4.0, brake_rate), 0.70, 1.40)
						brake_rate *= brk_ratio
					if h_traction_mult > 0.1:
						var trac_mult: float = clampf(h_traction_mult, 0.70, 1.35)
						normal_grip *= trac_mult
						drift_grip *= lerpf(1.0, trac_mult, 0.85)
	elif domain == "air":
		var air_id: String = VehicleCatalog.resolve_id(vehicle_type)
		var f_thrust: float = float(flying_handling.get("thrust", 0.0))
		var f_roll: float = absf(float(flying_handling.get("roll", 0.006)))
		var f_pitch: float = absf(float(flying_handling.get("pitch", 0.006)))
		var f_falloff: float = float(flying_handling.get("thrust_falloff", 0.75))
		var f_form_lift: float = float(flying_handling.get("form_lift", 0.45))
		var f_move_res: float = float(flying_handling.get("move_res", 0.997))
		var air_mass_f: float = clampf(vehicle_mass / 5000.0, 0.2, 6.0)
		if air_id == "airtrain":
			max_speed = 46.0 + clampf((h_max_vel_kmh - 140.0) * 0.08, -4.0, 8.0)
			accel_rate = 6.80
			brake_rate = 8.40
			normal_grip = 3.20
			drift_grip = 1.15
		elif air_id == "deaddodo":
			max_speed = 38.89
			accel_rate = 8.60
			brake_rate = 10.50
			normal_grip = 4.90
			drift_grip = 1.45
		elif air_id == "rc_baron":
			max_speed = 24.50 + f_form_lift * 12.0
			accel_rate = 9.20 + (f_pitch * 400.0)
			brake_rate = 11.40
			normal_grip = 9.20 + f_roll * 80.0
			drift_grip = 1.75
		elif air_id in ["rc_goblin", "rc_raider"]:
			max_speed = 19.50 + f_thrust * 24.0
			accel_rate = 7.80 + f_thrust * 18.0
			brake_rate = 12.80 + (1.0 - f_falloff) * 14.0
			normal_grip = 8.80 + f_roll * 260.0
			drift_grip = 1.55 + f_pitch * 45.0
		elif not flying_handling.is_empty() and air_id != "skimmer":
			# Differentiate every helicopter using its real flying sub-table row
			var move_bonus: float = clampf((f_move_res - 0.995) * 1600.0, 0.0, 8.0)
			max_speed = clampf(40.0 + f_thrust * 36.0 + move_bonus + f_form_lift * 3.5, 42.0, 74.0)
			accel_rate = clampf(9.20 + f_thrust * 13.5 - log(maxf(0.5, air_mass_f)) * 0.9, 8.5, 20.5)
			brake_rate = clampf(12.20 + (1.0 - f_falloff) * 18.0 + f_roll * 220.0, 11.0, 21.5)
			normal_grip = clampf(5.10 + (f_roll + f_pitch) * 145.0, 4.8, 9.2)
			drift_grip = clampf(1.55 + f_falloff * 0.65, 1.5, 2.4)
		elif air_id == "chopper":
			max_speed = 49.50
			accel_rate = 10.60
			brake_rate = 13.80
			normal_grip = 5.45
			drift_grip = 1.72
	roll_factor = float(cfg["roll_factor"])
	if (handling_flags & VehicleCatalog.FLAG_IS_BIG) != 0:
		vehicle_mass = maxf(vehicle_mass, 2600.0)
		roll_factor *= 0.82
	if (handling_flags & VehicleCatalog.FLAG_NONPLAYER_STABILISER) != 0 and mode != "PARKED":
		roll_factor *= 0.72
	max_hp = float(cfg["max_hp"])
	hp = max_hp
	collision_damage_mult = clampf(float(hfull.get("collision_dmg_mult", cfg.get("damage_mult", 0.50))), 0.15, 1.25) if hfull.has("collision_dmg_mult") else float(cfg.get("damage_mult", 0.50))
	ai_mode = mode
	has_ai_driver = (mode != "PARKED" and mode != "POLICE_ROADBLOCK")
	is_submerged = false
	is_police = (visual_class in ["police", "vice_police", "swat_van", "fbi_suv", "fbi_car", "police_heli", "police_boat", "military_truck", "tank"]) or (mode in ["POLICE_PURSUIT", "POLICE_ROADBLOCK", "POLICE_HELI", "POLICE_MARINE"])
	_ai_driver_seed = randi_range(1000, 999999)
	_ai_driver_hp = 100.0
	var driver_fac: String = WorldSpawner.resolve_driver_faction_for_vehicle(vehicle_type, is_police)
	_ai_driver_role = driver_fac if driver_fac != "civ" else ("gang" if mode == "CONVOY" else "civ")
	front_crumple = 0.0
	trunk_open = false
	_carjack_ejected = false
	var is_four_seat_law: bool = VehicleCatalog.resolve_id(vehicle_type) in ["enforcer", "fbi_rancher", "fbi_washington", "barracks_ol"]
	cop_crew = (4 if is_four_seat_law else 2) if (mode == "POLICE_PURSUIT" or (is_police and mode == "TRAFFIC")) else (1 if mode == "POLICE_ROADBLOCK" else 0)
	tire_blown = [false, false, false, false]
	if mode == "POLICE_HELI" or visual_class == "police_heli":
		add_to_group("police_helicopters")
	if mode == "POLICE_HELI":
		rotor_rpm = 1.0
		engine_rpm = 1.0
		_heli_orbit_angle = randf() * TAU
		_heli_orbit_dir = 1.0 if (randi() % 2 == 0) else -1.0
	_cop_ram_side = 1.0 if (randi() % 2 == 0) else -1.0
	_wave_phase = randf() * TAU
	player_siren_active = false
	entry_bonus_claimed = false
	doors_locked = false
	_alarm_timer = 0.0
	_alarm_beep_cd = 0.0
	_hydraulics_offset = 0.0
	_hydraulics_vel = 0.0
	_hydraulics_cd = 0.0
	_bus_stop_cd = 0.0
	_bus_passenger_count = 0
	_last_alighted_stop_idx = -1
	_coach_boarding_ped = null
	_marine_path_idx = -99
	_marine_wp_idx = 0
	_marine_dir = 1
	_rollover_angle = 0.0
	_rollover_ang_vel = 0.0
	_upside_down_timer = 0.0
	bomb_armed = false
	bomb_primed = false
	bomb_waiting_driver_entry = false
	bomb_countdown = 0.0
	_ai_passenger_seeds.clear()
	_passenger_npcs.clear()
	has_car_alarm = (
		mode == "PARKED"
		and domain == "land"
		and not is_police
		and not is_motorcycle()
		and (
			visual_class in ["supercar", "cabrio", "sport"]
			or vehicle_type in ["infernus", "cheetah", "banshee", "stinger", "comet", "deluxo", "phoenix", "sabre_turbo", "sentinel_xs", "stretch"]
		)
		and randf() < 0.28
	)
	if has_ai_driver and mode == "TRAFFIC" and _supports_multi_passengers() and randf() < 0.32:
		var max_p: int = 3 if not (vehicle_type in ["stinger", "comet", "banshee", "infernus", "cheetah", "deluxo"]) else 1
		var p_cnt: int = 1 + (randi() % max_p)
		for _pi: int in range(p_cnt):
			_ai_passenger_seeds.append(randi_range(1000, 999999))
	radio_station_idx = _pick_authentic_radio_station()

	var auth_pair: Array = VehicleCatalog.pick_spawn_colors(vehicle_type, _ai_driver_seed)
	paint_color_2 = auth_pair[1] as Color if auth_pair.size() > 1 else (auth_pair[0] as Color)
	if color_override.a > 0.01:
		paint_color = color_override
	elif not is_police and GameState.pink_cars_cheat:
		paint_color = Color(0.98, 0.44, 0.78)
		paint_color_2 = Color(0.98, 0.62, 0.86)
	elif not is_police and GameState.black_cars_cheat:
		paint_color = Color(0.03, 0.03, 0.04)
		paint_color_2 = Color(0.05, 0.05, 0.06)
	else:
		paint_color = auth_pair[0] as Color

	collision_layer = 4
	collision_mask = (1 | 2 | 4 | 8) if domain != "land" else (1 | 2 | 4 | 8 | 16)
	floor_max_angle = deg_to_rad(46.0)
	floor_snap_length = 0.0 if domain != "land" else 0.28
	safe_margin = 0.012 if domain == "land" else 0.05
	add_to_group("vehicles")
	add_to_group("damageable")

	_build_collision_and_model(cfg)


func _pick_default_color(vtype: String) -> Color:
	if vtype in ["police", "vcpd_cruiser", "police_maverick"]:
		return Color(0.95, 0.97, 1.0)
	if vtype in ["hunter", "fbi_rancher", "fbi_washington"]:
		return Color(0.14, 0.16, 0.20)
	if vtype in ["marquis", "tropic"]:
		return Color(0.06, 0.88, 0.92)
	if vtype in ["rhino_tank", "barracks_ol"]:
		return Color(0.28, 0.34, 0.22)
	if vtype == "faggio":
		return Color(0.54, 0.92, 0.86)
	if vtype == "pcj_600":
		return Color(0.96, 0.16, 0.28)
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
	if _packer_ramp_body != null and is_instance_valid(_packer_ramp_body):
		remove_collision_exception_with(_packer_ramp_body)
		_packer_ramp_body = null
	_ai_passenger_visuals.clear()
	for c: Node in get_children():
		c.queue_free()
	wheel_meshes.clear()
	prop_pivots.clear()
	headlight_spots.clear()
	headlight_cones.clear()
	taillight_coronas.clear()
	siren_coronas.clear()
	underbody_shadow_mi = null
	wheel_spray_emitters.clear()
	rim_spark_emitters.clear()

	var sz: Vector3 = cfg["size"]
	if handling_dim.x > 0.4 and handling_dim.y > 0.4 and handling_dim.z > 0.8:
		sz = sz.lerp(handling_dim, 0.25)
	var vc_rig: Dictionary = CarMeshBuilder.get_vc_vehicle_rig(vehicle_type)
	var cs := CollisionShape3D.new()
	if domain == "water":
		var bs_w := BoxShape3D.new()
		bs_w.size = Vector3(sz.x * 0.88, sz.y * 0.85, sz.z * 0.90)
		cs.position = Vector3(0.0, sz.y * 0.45 + 0.15, 0.0)
		cs.shape = bs_w
	elif domain == "air":
		var bs_a := BoxShape3D.new()
		bs_a.size = Vector3(sz.x * 0.96, sz.y * 0.88, sz.z * 0.82)
		cs.position = Vector3(0.0, sz.y * 0.44 + 0.06, -0.15)
		cs.shape = bs_a
	elif vc_rig.has("col_bounds") and vc_rig["col_bounds"] != null:
		var cb: Dictionary = vc_rig["col_bounds"] as Dictionary
		var cb_min: Array = cb["min"] as Array
		var cb_max: Array = cb["max"] as Array
		var cx_mid: float = (float(cb_min[0]) + float(cb_max[0])) * 0.5
		var half_w: float = maxf(0.28, (float(cb_max[0]) - float(cb_min[0]) - 0.08) * 0.5)
		var x0: float = cx_mid - half_w
		var x1: float = cx_mid + half_w
		var z_front: float = float(cb_min[2]) + 0.05
		var z_rear: float = float(cb_max[2]) - 0.05
		if z_rear - z_front < 1.30:
			var cz_mid: float = (z_front + z_rear) * 0.5
			z_front = cz_mid - 0.65
			z_rear = cz_mid + 0.65
		var w_r: float = float(vc_rig.get("wheel_r", 0.35))
		var rest_off: float = float(vc_rig.get("rest_susp_offset", 0.0))
		var socks: Dictionary = vc_rig.get("sockets", {}) as Dictionary if vc_rig.has("sockets") else {}
		var min_ws_y: float = 1e6
		for wk: String in ["wheel_lf", "wheel_rf", "wheel_lm", "wheel_rm", "wheel_lb", "wheel_rb"]:
			if socks.has(wk):
				min_ws_y = minf(min_ws_y, float((socks[wk] as Array)[1]))
		var lift_y: float = (w_r - (min_ws_y + rest_off)) if min_ws_y < 1e5 else (w_r + 0.28)
		var z_af: float = z_front + minf(0.46, (z_rear - z_front) * 0.22)
		var z_ar: float = z_rear - minf(0.46, (z_rear - z_front) * 0.22)
		if socks.has("wheel_lf") and socks.has("wheel_lb"):
			z_af = clampf(float((socks["wheel_lf"] as Array)[2]), z_front + 0.14, -0.20)
			z_ar = clampf(float((socks["wheel_lb"] as Array)[2]), 0.20, z_rear - 0.14)
		var bevel_y: float = clampf(w_r * 0.82, 0.22, 0.46)
		var top_y: float = maxf(bevel_y + 0.55, float(cb_max[1]) + lift_y)
		var hull := ConvexPolygonShape3D.new()
		if vehicle_type == "packer":
			var cab_z_back: float = -1.85
			hull.points = PackedVector3Array([
				Vector3(x0, 0.0, z_af),
				Vector3(x1, 0.0, z_af),
				Vector3(x0, 0.0, z_ar),
				Vector3(x1, 0.0, z_ar),
				Vector3(x0, bevel_y, z_front),
				Vector3(x1, bevel_y, z_front),
				Vector3(x0, top_y, z_front),
				Vector3(x1, top_y, z_front),
				Vector3(x0, top_y, cab_z_back),
				Vector3(x1, top_y, cab_z_back),
				Vector3(x0, 1.18, 6.20),
				Vector3(x1, 1.18, 6.20),
				Vector3(x0, 0.22, z_rear),
				Vector3(x1, 0.22, z_rear),
			])
		else:
			hull.points = PackedVector3Array([
				Vector3(x0, 0.0, z_af),
				Vector3(x1, 0.0, z_af),
				Vector3(x0, 0.0, z_ar),
				Vector3(x1, 0.0, z_ar),
				Vector3(x0, bevel_y, z_front),
				Vector3(x1, bevel_y, z_front),
				Vector3(x0, bevel_y, z_rear),
				Vector3(x1, bevel_y, z_rear),
				Vector3(x0, top_y, z_front),
				Vector3(x1, top_y, z_front),
				Vector3(x0, top_y, z_rear),
				Vector3(x1, top_y, z_rear),
			])
		cs.position = Vector3.ZERO
		cs.shape = hull
		if vehicle_type == "packer":
			_packer_ramp_body = StaticBody3D.new()
			_packer_ramp_body.name = "PackerDrivableRamp"
			_packer_ramp_body.collision_layer = 1
			_packer_ramp_body.collision_mask = 0
			var ramp_cs := CollisionShape3D.new()
			var ramp_hull := ConvexPolygonShape3D.new()
			var rx0: float = x0 + 0.06
			var rx1: float = x1 - 0.06
			ramp_hull.points = PackedVector3Array([
				Vector3(rx0, 0.08, z_rear + 0.14),
				Vector3(rx1, 0.08, z_rear + 0.14),
				Vector3(rx0, 0.24, z_rear - 0.25),
				Vector3(rx1, 0.24, z_rear - 0.25),
				Vector3(rx0, 3.62, -1.95),
				Vector3(rx1, 3.62, -1.95),
				Vector3(rx0, 3.86, -2.35),
				Vector3(rx1, 3.86, -2.35),
				Vector3(rx0, 3.30, -2.35),
				Vector3(rx1, 3.30, -2.35),
			])
			ramp_cs.shape = ramp_hull
			_packer_ramp_body.add_child(ramp_cs)
			add_child(_packer_ramp_body)
			add_collision_exception_with(_packer_ramp_body)
	else:
		var hx: float = maxf(0.28, sz.x * 0.46)
		var hz: float = maxf(0.68, sz.z * 0.47)
		var z_af_f: float = -hz * 0.64
		var z_ar_f: float = hz * 0.64
		var bevel_f: float = 0.26
		var top_f: float = maxf(0.95, sz.y)
		var hull_f := ConvexPolygonShape3D.new()
		hull_f.points = PackedVector3Array([
			Vector3(-hx, 0.0, z_af_f),
			Vector3(hx, 0.0, z_af_f),
			Vector3(-hx, 0.0, z_ar_f),
			Vector3(hx, 0.0, z_ar_f),
			Vector3(-hx, bevel_f, -hz),
			Vector3(hx, bevel_f, -hz),
			Vector3(-hx, bevel_f, hz),
			Vector3(hx, bevel_f, hz),
			Vector3(-hx, top_f, -hz),
			Vector3(hx, top_f, -hz),
			Vector3(-hx, top_f, hz),
			Vector3(hx, top_f, hz),
		])
		cs.position = Vector3.ZERO
		cs.shape = hull_f
	add_child(cs)

	visual_root = Node3D.new()
	visual_root.name = "VisualChassis"
	add_child(visual_root)

	body_paint_mat = StandardMaterial3D.new()
	tail_light_mat = _mat(Color(0.96, 0.10, 0.18), 0.16, 0.0, Color(1.0, 0.10, 0.18), 2.4)

	var req_extra_idx: int = int(get_meta("extra_variant_idx", -2))
	var built: Dictionary = CarMeshBuilder.build_vehicle_visuals(
		visual_root,
		vehicle_type,
		sz,
		body_paint_mat,
		tail_light_mat,
		paint_color,
		false,
		paint_color_2,
		req_extra_idx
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
	wheel_holders.clear()
	for wh: Node3D in built.get("wheel_holders", []):
		wheel_holders.append(wh)
	wheel_rest_positions.clear()
	for wrp: Vector3 in built.get("wheel_rest_positions", []):
		wheel_rest_positions.append(wrp)
	_wheel_susp_offsets.resize(wheel_holders.size())
	_wheel_susp_offsets.fill(0.0)
	_wheel_ground_y.resize(wheel_holders.size())
	_wheel_ground_y.fill(0.0)
	_wheel_ground_valid.resize(wheel_holders.size())
	_wheel_ground_valid.fill(false)
	_vehicle_wheel_r = float(built.get("wheel_r", vc_rig.get("wheel_r", 0.35)))
	_susp_low = float(built.get("susp_low", vc_rig.get("susp_low", -0.15)))
	_susp_up = float(built.get("susp_up", vc_rig.get("susp_up", 0.25)))
	_susp_initialized = false
	_ground_slope_roll = 0.0
	_bike_skel = built.get("bike_skel", null) as Skeleton3D
	_bike_fork_bone = int(built.get("bike_fork_bone", -1))
	_bike_bar_bone = int(built.get("bike_bar_bone", -1))
	_bike_wf_bone = int(built.get("bike_wf_bone", -1))
	_bike_wr_bone = int(built.get("bike_wr_bone", -1))
	_bike_wheel_spin_x = 0.0
	_bike_wheel_locals.clear()
	for bwl: Vector3 in built.get("bike_wheel_locals", []):
		_bike_wheel_locals.append(bwl)
	if _bike_skel != null:
		if _bike_fork_bone >= 0:
			_bike_fork_rest = _bike_skel.get_bone_rest(_bike_fork_bone).basis.get_rotation_quaternion()
		if _bike_bar_bone >= 0:
			_bike_bar_rest = _bike_skel.get_bone_rest(_bike_bar_bone).basis.get_rotation_quaternion()
		if _bike_wf_bone >= 0:
			_bike_wf_rest = _bike_skel.get_bone_rest(_bike_wf_bone).basis.get_rotation_quaternion()
		if _bike_wr_bone >= 0:
			_bike_wr_rest = _bike_skel.get_bone_rest(_bike_wr_bone).basis.get_rotation_quaternion()
	_tank_skel = built.get("tank_skel", null) as Skeleton3D
	_tank_turret_bone = int(built.get("tank_turret_bone", -1))
	if _tank_skel != null and _tank_turret_bone >= 0:
		_tank_turret_rest = _tank_skel.get_bone_rest(_tank_turret_bone).basis.get_rotation_quaternion()
	_heli_skel = built.get("heli_skel", null) as Skeleton3D
	_heli_top_rotor_bone = int(built.get("heli_top_rotor_bone", -1))
	_heli_rear_rotor_bone = int(built.get("heli_rear_rotor_bone", -1))
	_heli_prop_bone = int(built.get("heli_prop_bone", -1))
	if _heli_skel != null:
		if _heli_top_rotor_bone >= 0:
			_heli_top_rotor_rest = _heli_skel.get_bone_rest(_heli_top_rotor_bone).basis.get_rotation_quaternion()
		if _heli_rear_rotor_bone >= 0:
			_heli_rear_rotor_rest = _heli_skel.get_bone_rest(_heli_rear_rotor_bone).basis.get_rotation_quaternion()
		if _heli_prop_bone >= 0:
			_heli_prop_rest = _heli_skel.get_bone_rest(_heli_prop_bone).basis.get_rotation_quaternion()
	_damage_rig = built.get("damage_rig", {}) as Dictionary if built.has("damage_rig") else {}
	_damage_skel = _damage_rig.get("skel", null) as Skeleton3D
	_damage_mesh_inst = _damage_rig.get("mesh_inst", null) as MeshInstance3D
	set_meta("extra_variant_idx", int(_damage_rig.get("chosen_extra_idx", -1)))
	_has_skel_damage_rig = (
		_damage_skel != null
		and _damage_mesh_inst != null
		and bool(_damage_rig.get("has_dam_parts", false))
		and not is_motorcycle()
		and not is_tank()
	)
	_reset_component_damage_states()
	for pp: Node3D in built["prop_pivots"]:
		prop_pivots.append(pp)
	rudder_pivots.clear()
	for rp: Node3D in built.get("rudder_pivots", []):
		rudder_pivots.append(rp)
	head_light_mat = built.get("head_mat", null)
	blinker_mat = built.get("blinker_mat", null)
	tail_omni = built.get("tail_omni", null)
	siren_omni = built.get("siren_omni", null)
	glb_paint_mats.clear()
	for pm: StandardMaterial3D in built.get("glb_paint_mats", []):
		glb_paint_mats.append(pm)
	glb_paint2_mats.clear()
	for pm2: StandardMaterial3D in built.get("glb_paint2_mats", []):
		glb_paint2_mats.append(pm2)
	secondary_paint_mat = glb_paint2_mats[0] if not glb_paint2_mats.is_empty() else null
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
	_last_applied_dmg_tier = -1.0
	cockpit_root = built.get("cockpit_root", null)
	steering_wheel_pivot = built.get("steering_wheel_pivot", null)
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
	for tc: MeshInstance3D in built.get("taillight_coronas", []):
		taillight_coronas.append(tc)
	for sc: MeshInstance3D in built.get("siren_coronas", []):
		siren_coronas.append(sc)
	underbody_shadow_mi = built.get("underbody_shadow_mi", null) as MeshInstance3D
	if underbody_shadow_mi != null:
		_ush_base_scale = Vector2(underbody_shadow_mi.scale.x, underbody_shadow_mi.scale.z)
	else:
		_ush_base_scale = Vector2.ONE
	_has_exhaust_local = built.has("exhaust_local")
	if _has_exhaust_local:
		_exhaust_local = built.get("exhaust_local", Vector3.ZERO) as Vector3
	if bool(built.get("has_plate_socket", false)) and visual_root != null:
		var pl_pos: Vector3 = built.get("plate_local", Vector3.ZERO) as Vector3
		if pl_pos.length_squared() > 0.01:
			if _plate_quad_mesh == null:
				_plate_quad_mesh = QuadMesh.new()
				_plate_quad_mesh.size = Vector2(0.28, 0.09)
			if _plate_glow_mat == null:
				_plate_glow_mat = StandardMaterial3D.new()
				_plate_glow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				_plate_glow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				_plate_glow_mat.albedo_color = Color(1.0, 0.94, 0.78, 0.34)
			var pl_mi := MeshInstance3D.new()
			pl_mi.mesh = _plate_quad_mesh
			pl_mi.position = pl_pos + Vector3(0.0, 0.02, 0.025)
			pl_mi.material_override = _plate_glow_mat
			pl_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pl_mi.visible = false
			visual_root.add_child(pl_mi)
			taillight_coronas.append(pl_mi)
	if visual_root != null and domain == "land":
		var dl_pos: Vector3 = built.get("domelight_local", Vector3.ZERO) as Vector3
		if dl_pos.length_squared() > 0.01:
			if _domelight_sphere_mesh == null:
				_domelight_sphere_mesh = SphereMesh.new()
				_domelight_sphere_mesh.radius = 0.06
				_domelight_sphere_mesh.height = 0.05
			if _domelight_mat == null:
				_domelight_mat = StandardMaterial3D.new()
				_domelight_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				_domelight_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				_domelight_mat.albedo_color = Color(1.0, 0.92, 0.70, 0.42)
			var dl_mi := MeshInstance3D.new()
			dl_mi.mesh = _domelight_sphere_mesh
			dl_mi.position = dl_pos
			dl_mi.material_override = _domelight_mat
			dl_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			dl_mi.visible = false
			visual_root.add_child(dl_mi)
			headlight_cones.append(dl_mi)
	if domain == "land":
		_setup_wheel_water_spray(sz)
		_setup_rim_spark_emitters(sz)
	var vis_dist: float = 320.0 if (domain == "air" or vehicle_type in ["marquis", "tropic"]) else 185.0
	AssetLibrary.apply_visibility_range(visual_root, vis_dist)
	_light_update_cd = randf_range(0.0, 0.22)
	_ai_driver_visuals = null
	_sync_ai_driver_visual()
	if domain == "land" and is_inside_tree():
		_snap_land_vehicle_to_ground_immediate()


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
	_step_hydraulics_and_alarms(delta)
	_animate_articulated_panels(delta)
	_update_vehicle_fire_state(delta)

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
	if not is_player_driven and not has_ai_driver and not is_on_fire and _alarm_timer <= 0.0 and not bomb_primed and absf(_rollover_angle) < 0.15 and ai_mode == "PARKED" and is_on_floor() and absf(current_speed) < 0.15 and velocity.length_squared() < 0.04 and _hazard_timer <= 0.0:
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
		if do_lights:
			_update_vehicle_lights()
		return
	if domain == "air":
		_process_air_physics(delta)
		_update_ai_driver_visual(delta)
		_update_police_heli_searchlight(delta)
		if do_lights:
			_update_vehicle_lights()
		return

	_process_land_physics(delta)
	_update_ai_driver_visual(delta)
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
			_handle_player_horn_input(delta)
			if vehicle_type == "predator" and Input.is_action_pressed("fire"):
				_fire_predator_bow_guns()
	elif ai_mode == "MARINE_CRUISE" and has_ai_driver:
		var m_cmd: Vector2 = _compute_marine_ai(delta)
		throttle = m_cmd.x
		steer = m_cmd.y
	elif ai_mode == "POLICE_MARINE" and has_ai_driver:
		var pm_cmd: Vector2 = _compute_police_marine_ai(delta)
		throttle = pm_cmd.x
		steer = pm_cmd.y

	var fwd := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
	var right := Vector3(cos(rotation.y), 0.0, -sin(rotation.y))
	var horiz_vel := Vector3(velocity.x, 0.0, velocity.z)
	var v_fwd: float = horiz_vel.dot(fwd)
	var v_lat: float = horiz_vel.dot(right)
	var raw_spd_ratio: float = absf(v_fwd) / maxf(1.0, max_speed)
	var spd_ratio: float = clampf(raw_spd_ratio, 0.0, 1.1)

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
	var is_airboat: bool = false
	var beached_ahead: bool = (not ghit.is_empty() and float(ghit["position"].y) > -0.30)
	if is_airboat and not ghit.is_empty() and float(ghit["position"].y) > 1.30:
		beached_ahead = true

	var boat_move_res: Array = boat_handling.get("move_res", [0.9, 0.9, 0.9]) as Array
	var boat_thrust_y: float = float(boat_handling.get("thrust_y", 0.65))
	var boat_thrust_z: float = float(boat_handling.get("thrust_z", 0.20))
	var boat_thrust_app_z: float = float(boat_handling.get("thrust_app_z", 0.0))
	var boat_aq_force: float = float(boat_handling.get("aq_plane_force", 3.0))
	var boat_aq_offset: float = float(boat_handling.get("aq_plane_offset", 0.0))
	var boat_wave_audio: float = clampf(float(boat_handling.get("wave_audio_mult", 1.0)), 0.5, 5.0)
	var boat_drag_scale: float = clampf(1.35 - float(boat_move_res[1] if boat_move_res.size() > 1 else 0.9) * 0.38, 0.72, 1.45)
	var water_drag: float = (2.4 + accel_rate * 0.85 * raw_spd_ratio * raw_spd_ratio) * boat_drag_scale
	if throttle > 0.05 and not beached_ahead:
		var thrust_scale: float = clampf(0.82 + boat_thrust_y * 0.28 + absf(boat_thrust_z) * 0.06, 0.72, 1.28)
		var hydro_drag: float = accel_rate * thrust_scale * pow(maxf(0.0, raw_spd_ratio), 1.0 + boat_drag_scale)
		v_fwd += (accel_rate * throttle * thrust_scale - hydro_drag) * delta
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
		var boat_turn_res: Array = boat_handling.get("turn_res", [0.9, 0.9, 0.75]) as Array
		var hull_mult: float = clampf(float(boat_turn_res[2] if boat_turn_res.size() > 2 else 0.82), 0.52, 1.15) if not boat_handling.is_empty() else (0.68 if vehicle_type in ["marquis", "tropic", "reefer"] else 1.0)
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

	# 水面真实浮力波浪起伏（随晴朗/阴雨/飓风海况动态缩放波幅）
	var wave_sc: float = GameState.get_weather_wave_scale()
	var w_surf_y: float = GameState.get_water_level_at(global_position.x, global_position.z)
	var base_water_y: float = w_surf_y + (-0.28 if vehicle_type in ["squalo", "jetmax", "speeder"] else -0.22)
	var plane_lift: float = clampf((absf(v_fwd) / maxf(1.0, max_speed)) * (boat_aq_force * 0.025) - boat_aq_offset * 0.02, -0.08, 0.26)
	var bob: float = (sin(_wave_phase + global_position.x * 0.12) * 0.065 + cos(_wave_phase * 0.8 + global_position.z * 0.10) * 0.045) * wave_sc * lerpf(0.85, 1.25, clampf((boat_wave_audio - 1.0) / 3.0, 0.0, 1.0))
	var target_y: float = base_water_y + plane_lift + bob
	if is_airboat:
		var c_gq := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 2.2, 0.0), global_position + Vector3(0.0, -2.2, 0.0), 1)
		var c_ghit: Dictionary = space.intersect_ray(c_gq)
		if not c_ghit.is_empty() and float(c_ghit["position"].y) > base_water_y:
			target_y = float(c_ghit["position"].y) + 0.08
	if driver_player != null and is_instance_valid(driver_player) and GameState.flying_boats_cheat and absf(v_fwd) > 13.5:
		var lift_boat: float = clampf((absf(v_fwd) - 13.5) * 0.52, 0.0, 9.5) * (1.0 if throttle >= -0.05 else -0.45)
		if global_position.y > 42.0 and lift_boat > 0.0:
			lift_boat = 0.0
		velocity.y = move_toward(velocity.y, lift_boat, 12.0 * delta)
	elif global_position.y > target_y + 0.35 and GameState.flying_boats_cheat:
		velocity.y = maxf(velocity.y - 9.8 * delta, -6.5)
	else:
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
		var aq_lim_deg: float = clampf(float(boat_handling.get("aq_plane_limit", 7.0 if vehicle_type in ["squalo", "jetmax", "speeder"] else 3.8)), 1.5, 14.0)
		var bow_torque: float = clampf(1.0 + boat_thrust_app_z * 0.18, 0.75, 1.28)
		var look_cam_h: float = float(boat_handling.get("look_lr_behind_cam_h", 0.0))
		if look_cam_h > 0.01:
			set_meta("look_lr_behind_cam_h", look_cam_h)
		var bow_rise: float = clampf(v_fwd / max_speed, -0.12, 1.0) * deg_to_rad(aq_lim_deg) * bow_torque
		var wave_pitch: float = cos(_wave_phase) * 0.022 * wave_sc
		var carve_bank: float = steer_input * clampf(absf(v_fwd) / max_speed, 0.0, 1.0) * roll_factor
		visual_root.rotation.x = lerpf(visual_root.rotation.x, bow_rise + wave_pitch + _impact_pitch, clampf(delta * 6.5, 0.0, 1.0))
		visual_root.rotation.z = lerpf(visual_root.rotation.z, carve_bank + sin(_wave_phase * 0.9) * 0.02 * wave_sc + _impact_roll, clampf(delta * 6.5, 0.0, 1.0))

	for rp: Node3D in rudder_pivots:
		if rp != null and is_instance_valid(rp):
			rp.rotation.y = lerpf(rp.rotation.y, steer_input * deg_to_rad(28.0), clampf(delta * 10.0, 0.0, 1.0))

	for idx: int in range(prop_pivots.size()):
		var pp: Node3D = prop_pivots[idx]
		if pp != null and is_instance_valid(pp):
			if vehicle_type == "marquis" and idx == 0:
				pp.rotation.y += delta * 2.6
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
	_update_siren_strobe(delta)


func is_fixed_wing() -> bool:
	return vehicle_type in ["skimmer", "rc_baron"]


func is_amphibious_aircraft() -> bool:
	return vehicle_type in ["skimmer", "sea_sparrow"]


func _fire_predator_bow_guns() -> void:
	if _heli_gun_cd > 0.0 or driver_player == null:
		return
	_heli_gun_cd = 0.08
	_gun_side_toggle = -_gun_side_toggle
	AudioManager.play_sfx_3d("m60", global_position, -4.2, randf_range(0.94, 1.05), 110.0, 12.0)
	var world_root: Node3D = get_parent() as Node3D
	var muzzle: Vector3 = global_position + global_transform.basis.x * (0.62 * _gun_side_toggle) - global_transform.basis.z * 2.55 + Vector3(0.0, 0.85, 0.0)
	var aim_dir: Vector3 = (-global_transform.basis.z + Vector3(0.0, 0.015, 0.0)).normalized()
	if driver_player.get("camera") is Camera3D:
		var cam_b: Camera3D = driver_player.get("camera") as Camera3D
		var cam_f: Vector3 = -cam_b.global_transform.basis.z.normalized()
		if cam_f.dot(-global_transform.basis.z) > 0.35:
			aim_dir = cam_f
	var end_pt: Vector3 = muzzle + aim_dir * 145.0
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(muzzle, end_pt, 1 | 4 | 8 | 16)
	q.exclude = [get_rid(), driver_player.get_rid()]
	var hit: Dictionary = space.intersect_ray(q)
	if not hit.is_empty():
		var hp_pos: Vector3 = hit["position"]
		WeaponSystem.spawn_tracer(world_root, muzzle, hp_pos, Color(1.0, 0.86, 0.32))
		WeaponSystem.spawn_impact_sparks(world_root, hp_pos)
		var col: Object = hit["collider"]
		if col is VehicleActor:
			(col as VehicleActor).apply_ballistic_damage(38.0, hp_pos, muzzle, driver_player)
		elif col != null and col.has_method("apply_damage"):
			col.call("apply_damage", 38.0, hp_pos, driver_player)
	else:
		WeaponSystem.spawn_tracer(world_root, muzzle, end_pt, Color(1.0, 0.86, 0.32))


func _process_fixed_wing_physics(delta: float) -> void:
	var has_pilot: bool = (driver_player != null and is_instance_valid(driver_player))
	var thr_in: float = 0.0
	var roll_in: float = 0.0
	var pitch_in: float = 0.0
	if has_pilot:
		ai_mode = "PLAYER"
		if not GameState.is_ui_blocking_input() and not GameState.pay_n_spray_busy:
			thr_in = Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
			roll_in = Input.get_action_strength("move_left") - Input.get_action_strength("move_right")
			var pitch_up: float = Input.get_action_strength("jump_handbrake")
			var pitch_dn: float = maxf(Input.get_action_strength("heli_descend"), Input.get_action_strength("sprint"))
			pitch_in = pitch_up - pitch_dn
			_handle_player_horn_input(delta)

	var target_prop: float = clampf(0.35 + maxf(0.0, thr_in) * 0.65, 0.35, 1.0) if has_pilot else 0.0
	rotor_rpm = move_toward(rotor_rpm, target_prop, 1.6 * delta)
	engine_rpm = rotor_rpm

	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var wq := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 1.4, 0.0), global_position + Vector3(0.0, -2.5, 0.0), 1)
	var whit: Dictionary = space.intersect_ray(wq)
	var over_open_water: bool = whit.is_empty() or float(whit["position"].y) < -0.40
	var water_float_y: float = -0.06 + sin(_wave_phase + global_position.x * 0.10) * 0.04
	var on_water_surface: bool = (vehicle_type == "skimmer" and over_open_water and global_position.y <= water_float_y + 0.24)
	var on_runway: bool = is_on_floor() and global_position.y >= -0.15

	if vehicle_type == "rc_baron" and over_open_water and global_position.y < -0.15:
		_submerge_land_vehicle()
		return

	var is_rc: bool = (vehicle_type == "rc_baron")
	var stall_spd: float = 6.8 if is_rc else 13.5
	var takeoff_spd: float = 10.5 if is_rc else 19.0
	var cruise_max: float = maxf(24.0, max_speed * (0.85 if is_rc else 1.05))

	var fwd_h := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
	_fw_speed = maxf(0.0, Vector3(velocity.x, 0.0, velocity.z).dot(fwd_h))

	if has_pilot:
		if thr_in > 0.04:
			var dive_boost: float = clampf(-_fw_pitch * 9.0, -4.0, 7.5)
			_fw_speed = move_toward(_fw_speed, cruise_max + maxf(0.0, dive_boost), (accel_rate * 0.88 + maxf(0.0, dive_boost)) * thr_in * delta)
		elif thr_in < -0.04:
			var brake_d: float = (14.0 if (on_runway or on_water_surface) else 6.8) * absf(thr_in)
			_fw_speed = move_toward(_fw_speed, 0.0, brake_d * delta)
		else:
			var drag_d: float = 3.6 if (on_runway or on_water_surface) else 2.2
			_fw_speed = move_toward(_fw_speed, 0.0, drag_d * delta)
	else:
		_fw_speed = move_toward(_fw_speed, 0.0, (8.5 if (on_runway or on_water_surface) else 3.2) * delta)

	var air_authority: float = clampf(_fw_speed / maxf(takeoff_spd, 1.0), 0.12, 1.0)
	_fw_bank = lerpf(_fw_bank, roll_in * 0.62 * air_authority, clampf(delta * 4.4, 0.0, 1.0))
	if on_runway or on_water_surface:
		_fw_bank = lerpf(_fw_bank, 0.0, clampf(delta * 8.0, 0.0, 1.0))
		rotation.y += roll_in * clampf(_fw_speed / 9.0, 0.15, 1.0) * (1.35 if is_rc else 0.92) * delta
	else:
		rotation.y += sin(_fw_bank) * (1.95 if is_rc else 1.28) * delta

	var max_pitch_up: float = 0.42 if _fw_speed >= stall_spd else 0.12
	var desired_pitch: float = clampf(pitch_in * 0.40, -0.45, max_pitch_up)
	if not (on_runway or on_water_surface) and _fw_speed < stall_spd:
		desired_pitch = minf(desired_pitch, -0.22)
	_fw_pitch = lerpf(_fw_pitch, desired_pitch, clampf(delta * 3.8, 0.0, 1.0))

	var lift_ratio: float = clampf((_fw_speed - stall_spd) / maxf(takeoff_spd - stall_spd, 1.0), 0.0, 1.35)
	if on_water_surface:
		var target_vy: float = (water_float_y - global_position.y) * 9.5
		if lift_ratio >= 0.85 and _fw_pitch > 0.06:
			target_vy = maxf(target_vy, _fw_speed * sin(_fw_pitch) * lift_ratio)
		velocity.y = move_toward(velocity.y, target_vy, 20.0 * delta)
		if _fw_speed > 4.0:
			_smoke_timer -= delta
			if _smoke_timer <= 0.0:
				_smoke_timer = 0.06
				_spawn_puff(global_position - global_transform.basis.x * 1.15 + Vector3(0.0, 0.08, 0.0), Color(0.90, 0.98, 1.0, 0.40), 0.65)
				_spawn_puff(global_position + global_transform.basis.x * 1.15 + Vector3(0.0, 0.08, 0.0), Color(0.90, 0.98, 1.0, 0.40), 0.65)
	elif on_runway and (lift_ratio < 0.85 or _fw_pitch <= 0.04):
		velocity.y = -0.6
	else:
		var climb_vy: float = _fw_speed * sin(_fw_pitch) * clampf(lift_ratio, 0.25, 1.2)
		var stall_sink: float = (1.0 - clampf(lift_ratio, 0.0, 1.0)) * 12.5
		velocity.y = move_toward(velocity.y, climb_vy - stall_sink, 16.5 * delta)

	var new_fwd := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
	velocity.x = new_fwd.x * _fw_speed
	velocity.z = new_fwd.z * _fw_speed
	current_speed = _fw_speed
	current_gear = maxi(1, int(global_position.y))

	var pre_fw_vel: Vector3 = velocity
	move_and_slide()
	_handle_air_collisions(pre_fw_vel)
	global_position.x = clampf(global_position.x, -2100.0, 950.0)
	global_position.z = clampf(global_position.z, -1900.0, 2000.0)
	global_position.y = clampf(global_position.y, -0.35, 260.0)

	if visual_root != null:
		visual_root.position.y = _landing_jounce
		visual_root.rotation.x = lerpf(visual_root.rotation.x, _fw_pitch + _impact_pitch, clampf(delta * 6.5, 0.0, 1.0))
		visual_root.rotation.z = lerpf(visual_root.rotation.z, _fw_bank + _impact_roll, clampf(delta * 6.5, 0.0, 1.0))
	if main_rotor_pivot != null:
		main_rotor_pivot.rotation.z += rotor_rpm * 44.0 * delta
	if _heli_skel != null and is_instance_valid(_heli_skel) and _heli_prop_bone >= 0:
		_heli_rear_angle = fposmod(_heli_rear_angle + rotor_rpm * 48.0 * delta, TAU)
		_heli_skel.set_bone_pose_rotation(_heli_prop_bone, _heli_prop_rest * Quaternion(Vector3.FORWARD, _heli_rear_angle))
	_emit_progressive_engine_smoke(delta)


func _process_air_physics(delta: float) -> void:
	if is_fixed_wing():
		_process_fixed_wing_physics(delta)
		return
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

			# 武装直升机与水上麻雀机鼻重机枪及翼下火箭弹
			if vehicle_type == "hunter":
				if Input.is_action_pressed("fire") or Input.is_action_just_pressed("aircraft_rocket"):
					_fire_heli_rockets()
				if Input.is_action_pressed("aim"):
					_fire_heli_cannon()
			elif vehicle_type == "sea_sparrow":
				if Input.is_action_pressed("fire"):
					_fire_heli_cannon()
	elif ai_flying:
		var ai_flight: Vector4 = _compute_police_heli_ai(delta)
		throttle = ai_flight.x
		yaw_in = ai_flight.y
		strafe_in = ai_flight.z
		lift_in = ai_flight.w
		if is_queued_for_deletion():
			return

	steer_input = move_toward(steer_input, yaw_in, 4.5 * delta)
	var fly_yaw_scale: float = clampf(absf(float(flying_handling.get("yaw", -0.0025))) * 620.0, 0.72, 1.45) if not flying_handling.is_empty() else 1.0
	var fly_yaw_stab: float = clampf(float(flying_handling.get("yaw_stab", 0.0)), -0.05, 0.05)
	var fly_side_slip: float = clampf(float(flying_handling.get("side_slip", 0.1)), 0.02, 0.5)
	var fly_roll_stab: float = clampf(absf(float(flying_handling.get("roll_stab", 0.007))), 0.001, 0.05)
	var fly_pitch_stab: float = clampf(absf(float(flying_handling.get("pitch_stab", 0.008))), 0.001, 0.05)
	var fly_form_lift: float = clampf(float(flying_handling.get("form_lift", 0.012)), 0.0, 0.08)
	var fly_attack_lift: float = clampf(float(flying_handling.get("attack_lift", 0.15)), 0.0, 0.5)
	var fly_thrust_falloff: float = clampf(float(flying_handling.get("thrust_falloff", 0.97)), 0.75, 1.0)
	var fly_speed_res_a: Array = flying_handling.get("speed_res", [0.0, 200.0, 0.0]) as Array
	var fly_speed_res_y: float = float(fly_speed_res_a[1] if fly_speed_res_a.size() > 1 else 200.0)
	if rotor_rpm > 0.35:
		rotation.y += steer_input * 1.65 * fly_yaw_scale * clampf(1.0 - absf(fly_yaw_stab) * 4.0, 0.72, 1.15) * delta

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
			v_lat = move_toward(v_lat, strafe_in * (18.0 + fly_side_slip * 12.0), accel_rate * 0.85 * delta)
		else:
			v_lat = move_toward(v_lat, 0.0, (12.5 + (fly_roll_stab + fly_pitch_stab) * 180.0) * delta)
	else:
		v_fwd = move_toward(v_fwd, 0.0, 18.0 * delta)
		v_lat = move_toward(v_lat, 0.0, 18.0 * delta)

	var alt_falloff: float = pow(fly_thrust_falloff, clampf(maxf(0.0, global_position.y - 45.0) / 35.0, 0.0, 4.0))
	var aero_lift_bonus: float = 1.0 + clampf((absf(v_fwd) / maxf(1.0, max_speed)) * (fly_form_lift * 6.0 + fly_attack_lift * 0.35), 0.0, 0.25)
	var spd_res_damp: float = clampf(200.0 / maxf(120.0, fly_speed_res_y), 0.65, 1.15)
	var fly_thrust_scale: float = clampf(float(flying_handling.get("thrust", 0.35)) / 0.35, 0.78, 1.38) if not flying_handling.is_empty() else 1.0
	var climb_max: float = (17.5 if vehicle_type == "hunter" else 15.0) * fly_thrust_scale * alt_falloff * aero_lift_bonus * spd_res_damp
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

	# 水上两栖飞机/水上麻雀浮筒水面停泊与普通直升机落水沉没判定
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var wq := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 1.2, 0.0), global_position + Vector3(0.0, -2.5, 0.0), 1)
	var whit: Dictionary = space.intersect_ray(wq)
	var over_open_water: bool = whit.is_empty() or float(whit["position"].y) < -0.45
	if over_open_water:
		if is_amphibious_aircraft():
			var pontoon_y: float = 0.06 + sin(_wave_phase + global_position.x * 0.12) * 0.04
			if global_position.y <= pontoon_y + 0.08 and lift_in <= 0.05:
				global_position.y = move_toward(global_position.y, pontoon_y, 4.0 * delta)
				velocity.y = maxf(velocity.y, 0.0)
		elif global_position.y < -0.18:
			_submerge_land_vehicle()
			return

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
		var fly_pitch_scale: float = clampf(absf(float(flying_handling.get("pitch", 0.0022))) / 0.0022, 0.55, 1.65) if not flying_handling.is_empty() else 1.0
		var fly_roll_scale: float = clampf(absf(float(flying_handling.get("roll", 0.0038))) / 0.0038, 0.55, 1.65) if not flying_handling.is_empty() else 1.0
		var target_pitch: float = -clampf(v_fwd / max_speed, -0.4, 1.0) * 0.24 * fly_pitch_scale + _impact_pitch
		var target_roll: float = clampf(steer_input * 0.30 * fly_roll_scale - (v_lat / 22.0) * 0.22, -0.48, 0.48) + _impact_roll
		if is_on_floor() and absf(v_fwd) < 2.0:
			target_pitch = _impact_pitch * 0.4
			target_roll = _impact_roll * 0.4
		visual_root.position.y = _landing_jounce
		visual_root.rotation.x = lerpf(visual_root.rotation.x, target_pitch, clampf(delta * 6.5 * fly_pitch_scale, 0.0, 1.0))
		visual_root.rotation.z = lerpf(visual_root.rotation.z, target_roll, clampf(delta * 6.5 * fly_roll_scale, 0.0, 1.0))

	if main_rotor_pivot != null:
		main_rotor_pivot.rotation.y += rotor_rpm * 34.0 * delta
	if tail_rotor_pivot != null:
		tail_rotor_pivot.rotation.x += rotor_rpm * 46.0 * delta
	if _heli_skel != null and is_instance_valid(_heli_skel):
		_heli_top_angle = fposmod(_heli_top_angle + rotor_rpm * 34.0 * delta, TAU)
		_heli_rear_angle = fposmod(_heli_rear_angle + rotor_rpm * 48.0 * delta, TAU)
		if _heli_top_rotor_bone >= 0:
			_heli_skel.set_bone_pose_rotation(_heli_top_rotor_bone, _heli_top_rotor_rest * Quaternion(Vector3.UP, _heli_top_angle))
		if _heli_rear_rotor_bone >= 0:
			_heli_skel.set_bone_pose_rotation(_heli_rear_rotor_bone, _heli_rear_rotor_rest * Quaternion(Vector3.RIGHT, _heli_rear_angle))
		if _heli_prop_bone >= 0:
			_heli_skel.set_bone_pose_rotation(_heli_prop_bone, _heli_prop_rest * Quaternion(Vector3.FORWARD, _heli_rear_angle))
	if rotor_blur_mat != null:
		rotor_blur_mat.albedo_color.a = clampf((rotor_rpm - 0.35) * 0.16, 0.0, 0.10)
	if driver_player != null and is_instance_valid(driver_player) and not GameState.is_ui_blocking_input():
		_handle_player_horn_input(delta)
	_emit_progressive_engine_smoke(delta)


func _fire_heli_cannon() -> void:
	if _heli_gun_cd > 0.0 or driver_player == null:
		return
	_heli_gun_cd = 0.075
	_gun_side_toggle = -_gun_side_toggle
	AudioManager.play_sfx_3d("m60", global_position, -4.0, randf_range(0.92, 1.04), 115.0, 12.0)
	var world_root: Node3D = get_parent() as Node3D
	var lat_off: float = (0.18 * _gun_side_toggle) if vehicle_type == "sea_sparrow" else 0.0
	var muzzle: Vector3 = global_position + global_transform.basis.x * lat_off - global_transform.basis.z * 2.15 + Vector3(0.0, 0.45, 0.0)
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
		if col is VehicleActor:
			(col as VehicleActor).apply_ballistic_damage(42.0, hp_pos, muzzle, driver_player)
		elif col != null and col.has_method("apply_damage"):
			col.call("apply_damage", 42.0, hp_pos, driver_player)
	else:
		WeaponSystem.spawn_tracer(world_root, muzzle, end_pt, Color(1.0, 0.84, 0.28))


func _fire_heli_rockets() -> void:
	if _heli_rocket_cd > 0.0 or driver_player == null:
		return
	_heli_rocket_cd = 0.78
	_gun_side_toggle = -_gun_side_toggle
	AudioManager.play_sfx_3d("rocket", global_position, -3.0, randf_range(0.95, 1.05), 125.0, 14.0)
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
		if _grip_hop_cd > 0.0:
			_grip_hop_cd = maxf(0.0, _grip_hop_cd - delta)
		if not GameState.is_ui_blocking_input() and not GameState.pay_n_spray_busy:
			throttle = Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
			steer = Input.get_action_strength("move_left") - Input.get_action_strength("move_right")
			handbrake = Input.is_action_pressed("jump_handbrake")
			_handle_player_horn_input(delta)
			if is_tank() and Input.is_action_pressed("fire"):
				fire_tank_cannon(get_parent())
			elif bomb_armed and not bomb_primed and Input.is_action_just_pressed("fire"):
				prime_timed_car_bomb()
		if vehicle_type == "mr_whoopee":
			_tick_mr_whoopee_deals(delta)
		elif vehicle_type == "coach" and driver_player != null and is_instance_valid(driver_player):
			_tick_bus_stops(delta)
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
	elif ai_mode in ["FIRE_DISPATCH", "AMBULANCE_DISPATCH"] and has_ai_driver:
		var d_cmd: Vector2 = _compute_emergency_dispatch_ai(delta)
		throttle = d_cmd.x
		steer = d_cmd.y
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

	# 车轮破损操控参数：区分两轮摩托（0=前轮, 1=后轮）与四轮汽车（0=左前, 1=右前, 2=左后, 3=右后）
	_last_throttle_cmd = throttle
	var blown_cnt: int = get_blown_tire_count()
	var left_blown: int = 0
	var right_blown: int = 0
	var front_blown: int = 0
	var rear_blown: int = 0
	if is_motorcycle():
		front_blown = 1 if tire_blown[0] else 0
		rear_blown = 1 if tire_blown[1] else 0
	else:
		left_blown = (1 if tire_blown[0] else 0) + (1 if tire_blown[2] else 0)
		right_blown = (1 if tire_blown[1] else 0) + (1 if tire_blown[3] else 0)
		front_blown = (1 if tire_blown[0] else 0) + (1 if tire_blown[1] else 0)
		rear_blown = (1 if tire_blown[2] else 0) + (1 if tire_blown[3] else 0)
	var eff_max_speed: float = max_speed * clampf(1.0 - float(blown_cnt) * 0.14 - front_crumple * 0.16, 0.38, 1.0)
	var tire_accel_mult: float = clampf(1.0 - float(blown_cnt) * 0.15, 0.36, 1.0)

	if blown_cnt > 0 and is_on_floor() and absf(v_fwd) > 0.8:
		_rim_grind_phase += delta * clampf(absf(v_fwd) * 0.92, 3.2, 24.0)
		# 裸钢圈偏磨拖拽力矩：左侧爆胎强烈向左拉扯方向，右侧爆胎向右拉扯，并叠加钢圈高频打摆抖动
		var pull_bias: float = float(left_blown - right_blown) * 0.36
		var shimmy: float = sin(_rim_grind_phase * 1.85) * (0.15 * float(blown_cnt)) * clampf(absf(v_fwd) / 14.0, 0.25, 1.0)
		steer = clampf(steer + pull_bias + shimmy, -1.25, 1.25)

	var steer_sens: float = clampf(float(GameState.user_settings.get("steer_sens", 1.0)), 0.5, 1.8) if driver_player != null else 1.0
	if absf(steer) > 0.02:
		var is_counter_steer: bool = (steer * steer_input < -0.05) or (absf(v_lat) > 2.2 and steer * v_lat > 0.0)
		var rack_rate: float = (6.4 if is_counter_steer else lerpf(4.4, 2.2, clampf(spd_ratio, 0.0, 1.0))) * steer_sens
		steer_input = move_toward(steer_input, steer, rack_rate * delta)
	else:
		var return_rate: float = lerpf(5.4, 6.8, clampf(spd_ratio, 0.0, 1.0)) * lerpf(1.0, steer_sens, 0.5)
		steer_input = move_toward(steer_input, 0.0, return_rate * delta)

	if _shift_cut_timer > 0.0:
		_shift_cut_timer = maxf(0.0, _shift_cut_timer - delta)

	var ai_holding_brake: bool = ((ai_mode == "TRAFFIC" or ai_mode == "POLICE_ROADBLOCK") and is_braking)
	is_braking = ai_holding_brake
	var surf_prof: Dictionary = SurfacePhysics.sample_wheel_surface(global_position, GameState.road_wetness)
	_last_wheel_surf = surf_prof
	var surf_type: int = int(surf_prof.get("surface_type", SurfacePhysics.SurfaceType.ROAD))
	var has_offroad: bool = VehicleCatalog.has_offroad_ability(vehicle_type) or (handling_flags & VehicleCatalog.FLAG_GOOD_INSAND) != 0
	var is_loose_surface: bool = int(surf_prof.get("group", SurfacePhysics.AdhesiveGroup.ROAD)) in [SurfacePhysics.AdhesiveGroup.SAND, SurfacePhysics.AdhesiveGroup.LOOSE]
	var surf_drag_mult: float = 1.0 if (has_offroad and is_loose_surface) else float(surf_prof.get("rolling_drag", 1.0))
	var surf_accel_mult: float = 1.0 if (has_offroad and is_loose_surface) else lerpf(1.0, float(surf_prof.get("grip_mult", 1.0)), 0.32)
	var aero_drag: float = accel_rate * 0.60 * spd_ratio * spd_ratio
	var rolling_drag: float = (1.55 * surf_drag_mult) + float(blown_cnt) * 2.45

	if throttle > 0.05:
		if v_fwd < -0.65:
			is_braking = true
			v_fwd = move_toward(v_fwd, 0.0, brake_rate * delta)
		else:
			_reverse_delay = 0.24
			var torque_mult: float = lerpf(1.18, 0.60, clampf(spd_ratio * spd_ratio, 0.0, 1.0))
			if (handling_flags & VehicleCatalog.FLAG_1G_BOOST) != 0 and current_gear <= 1:
				torque_mult *= 1.24
			elif (handling_flags & VehicleCatalog.FLAG_2G_BOOST) != 0 and current_gear in [2, 3]:
				torque_mult *= 1.18
			if (handling_flags & VehicleCatalog.FLAG_REARWHEEL_1ST) != 0 and current_gear <= 1:
				torque_mult *= 1.12
			var shift_mult: float = 0.35 if _shift_cut_timer > 0.0 else 1.0
			# 引擎严重受损 (<34% HP) 时偶发缺缸顿挫抖动与回火
			var sputter_mult: float = 1.0
			if not is_tank() and hp < max_hp * 0.34 and absf(v_fwd) > 5.0:
				if _engine_sputter_timer > 0.0:
					sputter_mult = 0.25
				elif randf() < delta * 0.72:
					_engine_sputter_timer = randf_range(0.10, 0.20)
					_spawn_puff(global_position + global_transform.basis.z * (float(ARCHETYPES[vehicle_type]["size"].z) * 0.5) + Vector3(0.0, 0.34, 0.0), Color(0.18, 0.18, 0.20, 0.62), 0.42)
			var net_accel: float = (accel_rate * tire_accel_mult * surf_accel_mult * torque_mult * throttle * shift_mult * sputter_mult) - aero_drag
			v_fwd += net_accel * delta
			if v_fwd > eff_max_speed:
				var over_bleed: float = 2.8 if is_tank() else (6.5 + float(blown_cnt) * 3.8)
				v_fwd = move_toward(v_fwd, eff_max_speed, over_bleed * delta)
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
		if _bailout_coast_timer > 0.0:
			_bailout_coast_timer = maxf(0.0, _bailout_coast_timer - delta)
			v_fwd = move_toward(v_fwd, 0.0, 2.6 * delta)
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

	var player_grip_boost: bool = (driver_player != null and is_instance_valid(driver_player) and GameState.grip_cheat)
	var eff_brake_rate: float = brake_rate * (2.15 if player_grip_boost else 1.0)
	var over_water_amphib: bool = (GameState.amphibious_cheat and GameState.has_water_cell_xz(global_position.x, global_position.z) and global_position.y <= -0.08)
	var grounded_or_water: bool = is_on_floor() or over_water_amphib
	var abs_fwd: float = absf(v_fwd)
	if player_grip_boost and is_braking and abs_fwd > 0.2:
		v_fwd = move_toward(v_fwd, 0.0, (eff_brake_rate - brake_rate) * delta)
		current_speed = v_fwd
		abs_fwd = absf(v_fwd)
	var abs_lock_factor: float = 1.0 if (has_abs or not is_braking or abs_fwd < 9.0) else lerpf(0.84, 0.96, brake_bias)
	var front_turn_authority: float = (1.38 if player_grip_boost else 1.0) * abs_lock_factor * lerpf(0.90, 1.10, traction_bias) * clampf(1.0 - float(front_blown) * 0.22, 0.52, 1.0)
	var rear_spin_tendency: float = (1.0 + float(rear_blown) * 0.32) * lerpf(1.10, 0.92, 1.0 - traction_bias)
	var yaw_rate: float = 0.0
	if is_tank() and grounded_or_water:
		# Rhino 重型履带坦克支持原地差速旋转与重甲稳态转向
		var tank_turn_rate: float = lerpf(1.22, 0.78, clampf(spd_ratio, 0.0, 1.0))
		var tank_dir: float = 1.0 if v_fwd >= -0.35 else -1.0
		yaw_rate = steer_input * tank_turn_rate
		rotation.y += yaw_rate * tank_dir * delta
	elif abs_fwd > 0.22 and grounded_or_water:
		var hi_spd_steer_ratio: float = clampf(float(bike_handling.get("speed_steer", 0.34)), 0.20, 0.75) if (is_motorcycle() and not bike_handling.is_empty()) else 0.34
		var max_wheel_angle: float = deg_to_rad(lerpf(steer_lock_deg, maxf(8.5, steer_lock_deg * hi_spd_steer_ratio), clampf(spd_ratio, 0.0, 1.0))) * front_turn_authority
		var delta_wheel: float = steer_input * max_wheel_angle
		var kinematic_omega: float = (abs_fwd / wheelbase) * tan(delta_wheel) * rear_spin_tendency
		var surf_turn_grip: float = 1.0 if (has_offroad and is_loose_surface) else float(surf_prof.get("grip_mult", 1.0))
		var grip_mult_turn: float = 2.85 if player_grip_boost else surf_turn_grip
		var grip_omega_limit: float = (max_lat_g * grip_mult_turn * front_turn_authority) / maxf(abs_fwd, 4.2)
		if (handbrake or rear_blown > 0 or (is_braking and not has_abs and brake_bias < 0.48)) and abs_fwd > 6.5:
			var oversteer_cap: float = 1.55 + float(rear_blown) * 0.30
			yaw_rate = clampf(kinematic_omega * (1.48 if handbrake else 1.24), -grip_omega_limit * oversteer_cap, grip_omega_limit * oversteer_cap)
		else:
			yaw_rate = clampf(kinematic_omega, -grip_omega_limit, grip_omega_limit)
		var dir_sign: float = 1.0 if v_fwd >= -0.15 else -1.0
		rotation.y += yaw_rate * dir_sign * delta
	elif not grounded_or_water and abs_fwd > 2.0:
		var air_yaw_mult: float = 0.92 if (driver_player != null and GameState.flying_cars_cheat) else 0.45
		rotation.y += steer_input * air_yaw_mult * delta

	lateral_g = clampf((yaw_rate * v_fwd) / 9.81, -2.0, 2.0)

	var new_fwd := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
	var new_right := Vector3(cos(rotation.y), 0.0, -sin(rotation.y))
	var surf_grip: float = 1.0 if (has_offroad and is_loose_surface) else float(surf_prof["grip_mult"])
	if drive_type == "4":
		surf_grip = lerpf(surf_grip, 1.0, 0.45)
	var rwd_oversteer: float = 0.74 if (drive_type == "R" and (handling_flags & VehicleCatalog.FLAG_NEUTRALHANDLING) == 0 and visual_class in ["muscle", "flame_muscle", "supercar", "lowrider"] and throttle > 0.72 and absf(steer_input) > 0.52) else 1.0
	var tire_grip_mult: float = clampf(1.0 - float(rear_blown) * 0.38 - float(front_blown) * 0.16, 0.20, 1.0)
	var surf_drift: float = 1.0 if (has_offroad and is_loose_surface) else float(surf_prof["drift_mult"])
	var tract_loss_mult: float = clampf(lerpf(1.12, 0.82, (_traction_loss - 0.5) / 0.5), 0.72, 1.25)
	var hb_tyre_mult: float = 0.76 if ((handling_flags & VehicleCatalog.FLAG_HANDBRAKE_TYRE) != 0 and handbrake) else 1.0
	var active_grip: float = (drift_grip * surf_drift * tract_loss_mult * tire_grip_mult * hb_tyre_mult) if (handbrake and abs_fwd > 5.5) else (normal_grip * surf_grip * rwd_oversteer * tire_grip_mult)
	if player_grip_boost:
		active_grip *= 2.85
	if _water_cannon_cd > 0.0:
		_water_cannon_cd = maxf(0.0, _water_cannon_cd - delta)
	if absf(_rollover_angle) > 1.25 and domain == "land" and not is_motorcycle():
		v_fwd = move_toward(v_fwd, 0.0, 14.5 * delta)
		current_speed = v_fwd
		if driver_player != null and absf(steer) > 0.15 and absf(_rollover_angle) < 2.25:
			_rollover_ang_vel += steer * 2.4 * delta
	if driver_player != null and is_instance_valid(driver_player) and is_firetruck() and not GameState.is_ui_blocking_input():
		if Input.is_action_pressed("fire"):
			fire_water_cannon(get_parent())
	if is_motorcycle() and driver_player != null and is_instance_valid(driver_player):
		var max_wh_rad: float = -deg_to_rad(clampf(float(bike_handling.get("wheelie_ang_deg", 35.0)) * 0.62, 14.0, 32.0))
		var max_st_rad: float = deg_to_rad(clampf(absf(float(bike_handling.get("stoppie_ang_deg", -40.0))) * 0.58, 10.0, 26.0))
		var lean_fwd_f: float = clampf(float(bike_handling.get("lean_fwd_force", 0.15)) + float(bike_handling.get("lean_fwd_com", 0.25)) * 0.25, 0.08, 0.65)
		var lean_bak_f: float = clampf(float(bike_handling.get("lean_bak_force", 0.15)) + float(bike_handling.get("lean_bak_com", 0.25)) * 0.25, 0.08, 0.65)
		var wh_stab: float = clampf(float(bike_handling.get("wheelie_stab_mult", 0.7)), 0.4, 1.3)
		var st_stab: float = clampf(float(bike_handling.get("stoppie_stab_mult", 0.6)), 0.4, 1.3)
		var want_wheelie: float = max_wh_rad if (Input.is_action_pressed("crouch_toggle") and v_fwd > 7.5 and is_on_floor()) else (max_st_rad if (is_braking and v_fwd > 10.5 and is_on_floor()) else 0.0)
		var pitch_rate_b: float = (18.0 * lean_bak_f * wh_stab) if want_wheelie < 0.0 else ((18.0 * lean_fwd_f * st_stab) if want_wheelie > 0.0 else 6.5)
		_wheelie_pitch = lerpf(_wheelie_pitch, want_wheelie, clampf(delta * clampf(pitch_rate_b, 4.0, 12.0), 0.0, 1.0))
		if absf(_wheelie_pitch) > 0.12 and absf(steer_input) > 0.05:
			rotation.y += steer_input * float(bike_handling.get("wheelie_steer", -0.009)) * 18.0 * delta
		if absf(v_lat) > 1.5:
			rotation.y += clampf(v_lat, -6.0, 6.0) * float(bike_handling.get("slip_steer", 0.5)) * 0.04 * delta
		if visual_root != null:
			visual_root.rotation.x = _wheelie_pitch
		if _wheelie_pitch < -0.20 and is_on_floor() and v_fwd > 7.0:
			_wheelie_timer += delta
			_wheelie_dist += v_fwd * delta
		elif _wheelie_timer > 0.0:
			if _wheelie_timer >= 5.0:
				var w_sec: int = int(floor(_wheelie_timer))
				var w_bonus: int = maxi(25, (w_sec / 5) * 25 + int(_wheelie_dist * 0.25))
				GameState.add_cash(w_bonus)
				GameState.show_help_message("摩托翘头特技：%d 秒 (%.0f 米)  奖金 $%d" % [w_sec, _wheelie_dist, w_bonus], 4.0)
			_wheelie_timer = 0.0
			_wheelie_dist = 0.0
		if _wheelie_pitch > 0.14 and is_on_floor() and v_fwd > 6.0:
			_stoppie_timer += delta
			_stoppie_dist += v_fwd * delta
		elif _stoppie_timer > 0.0:
			if _stoppie_timer >= 2.0:
				var s_sec: int = int(floor(_stoppie_timer))
				var s_bonus: int = maxi(10, s_sec * 10 + int(_stoppie_dist * 0.35))
				GameState.add_cash(s_bonus)
				GameState.show_help_message("前轮滑行特技：%d 秒 (%.0f 米)  奖金 $%d" % [s_sec, _stoppie_dist, s_bonus], 4.0)
			_stoppie_timer = 0.0
			_stoppie_dist = 0.0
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

	var f_hit: Dictionary = {}
	var r_hit: Dictionary = {}
	var height_above_ground: float = 0.0
	var need_player_rays: bool = (driver_player != null and is_instance_valid(driver_player))
	if need_player_rays or not is_on_floor():
		var space_land: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
		var ex_rids: Array[RID] = []
		if _packer_ramp_body != null and is_instance_valid(_packer_ramp_body):
			ex_rids = [_packer_ramp_body.get_rid()]
		if need_player_rays:
			var half_wb: float = wheelbase * 0.48
			var f_probe: Vector3 = global_position + new_fwd * half_wb
			var r_probe: Vector3 = global_position - new_fwd * half_wb
			var fq := PhysicsRayQueryParameters3D.create(f_probe + Vector3(0.0, 1.45, 0.0), f_probe + Vector3(0.0, -2.5, 0.0), 1)
			var rq := PhysicsRayQueryParameters3D.create(r_probe + Vector3(0.0, 1.45, 0.0), r_probe + Vector3(0.0, -2.5, 0.0), 1)
			if not ex_rids.is_empty():
				fq.exclude = ex_rids
				rq.exclude = ex_rids
			f_hit = space_land.intersect_ray(fq)
			r_hit = space_land.intersect_ray(rq)
		if not is_on_floor():
			var cq := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 1.2, 0.0), global_position + Vector3(0.0, -85.0, 0.0), 1)
			if not ex_rids.is_empty():
				cq.exclude = ex_rids
			var c_hit: Dictionary = space_land.intersect_ray(cq)
			var ground_below_y: float = float(c_hit["position"].y) if not c_hit.is_empty() else 0.0
			height_above_ground = global_position.y - ground_below_y

	if is_on_floor():
		if (_stunt_reward_pending or is_stunt_jumping or _air_time > 0.65) and driver_player != null and is_instance_valid(driver_player):
			var jump_dist: float = Vector2(global_position.x - _jump_start_pos.x, global_position.z - _jump_start_pos.z).length()
			var apex_gain: float = maxf(1.2, _jump_peak_y - minf(_jump_start_pos.y, global_position.y))
			GameState.set_stunt_slowmo(false)
			is_stunt_jumping = false
			usj_fixed_cam_active = false
			_stunt_reward_pending = false
			_landing_jounce = -0.15
			AudioManager.play_sfx("stunt_land", -3.0, 1.0)
			if driver_player.has_method("add_camera_shake"):
				driver_player.call("add_camera_shake", 0.30)
			var w_root: Node3D = get_parent() as Node3D
			if w_root != null:
				WeaponSystem.spawn_impact_sparks(w_root, global_position - new_right * 0.88 + Vector3(0.0, 0.18, 0.0))
				WeaponSystem.spawn_impact_sparks(w_root, global_position + new_right * 0.88 + Vector3(0.0, 0.18, 0.0))
			var hit_usj: bool = (
				_active_usj_id > 0
				and (
					_usj_target_reached
					or (
						absf(global_position.x - _active_usj_target.x) <= 10.0
						and absf(global_position.y - _active_usj_target.y) <= 10.0
						and absf(global_position.z - _active_usj_target.z) <= 10.0
					)
				)
				and jump_dist >= 11.0
			)
			var flips_all: int = int(floorf((_air_flip_accum + 0.45) / TAU))
			var rot_all: int = int(roundf(rad_to_deg(_air_yaw_accum)))
			if jump_dist >= 8.0:
				GameState.insane_jump_max_dist_m = maxf(GameState.insane_jump_max_dist_m, jump_dist)
				GameState.insane_jump_max_height_m = maxf(GameState.insane_jump_max_height_m, apex_gain)
				GameState.insane_jump_max_flips = maxi(GameState.insane_jump_max_flips, flips_all)
				GameState.insane_jump_max_rotation_deg = maxi(GameState.insane_jump_max_rotation_deg, rot_all)
			if hit_usj:
				GameState.register_unique_stunt(_active_usj_id)
			elif jump_dist >= 14.0:
				var flips_cnt: int = flips_all
				var rot_deg: int = rot_all
				var dist_thresh: float = 25.0 if is_motorcycle() else 40.0
				var h_thresh: float = 4.0 if is_motorcycle() else 6.0
				var insane_tier: int = 0
				if jump_dist >= dist_thresh:
					insane_tier += 1
				if apex_gain >= h_thresh:
					insane_tier += 1
				if flips_cnt >= 1:
					insane_tier += 1
				if rot_deg >= 300:
					insane_tier += 1
				insane_tier = maxi(1, insane_tier)
				GameState.best_insane_stunt_level = maxi(GameState.best_insane_stunt_level, insane_tier)
				var tier_titles: Array[String] = ["疯狂特技奖", "双重疯狂特技奖", "三重疯狂特技奖", "四重完美疯狂特技奖"]
				var t_title: String = tier_titles[clampi(insane_tier - 1, 0, 3)]
				var bonus: int = clampi((60 + int(jump_dist * 3.0) + flips_cnt * 120 + int(float(rot_deg) * 0.35)) * insane_tier, 100, 2500)
				GameState.add_cash(bonus, t_title)
				GameState.show_help_message("%s：$%d  距离：%.1fm  高度：%.1fm  空翻：%d  旋转：%d°" % [t_title, bonus, jump_dist, apex_gain, flips_cnt, rot_deg], 3.8)
			_air_yaw_accum = 0.0
			_air_flip_accum = 0.0
			_active_usj_id = 0
			_usj_target_reached = false
		elif is_stunt_jumping:
			is_stunt_jumping = false
			usj_fixed_cam_active = false
			_active_usj_id = 0
			_usj_target_reached = false
			GameState.set_stunt_slowmo(false)

		_air_time = 0.0
		var ramp_tan: float = 0.0
		if not f_hit.is_empty() and not r_hit.is_empty():
			var dy_ax: float = float(f_hit["position"].y) - float(r_hit["position"].y)
			ramp_tan = clampf(dy_ax / maxf(wheelbase * 0.96, 1.5), -0.58, 0.58)
		var fl_n: Vector3 = get_floor_normal()
		var norm_tan: float = -(new_fwd.x * fl_n.x + new_fwd.z * fl_n.z) / maxf(fl_n.y, 0.45)
		var eff_tan: float = norm_tan if not need_player_rays else (maxf(ramp_tan, norm_tan) if v_fwd >= 0.0 else ramp_tan)
		_ground_slope_pitch = atan(clampf(eff_tan, -0.55, 0.55))

		if _grip_hop_cd > 0.32:
			floor_snap_length = 0.0
		elif driver_player != null and is_instance_valid(driver_player) and GameState.flying_cars_cheat and not is_tank() and v_fwd > 16.5 and throttle > 0.1:
			floor_snap_length = 0.0
			velocity.y = maxf(velocity.y, minf((v_fwd - 16.5) * 0.55, 9.5))
		elif eff_tan > 0.055 and v_fwd > 4.0:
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
			_air_yaw_accum = 0.0
			_air_flip_accum = 0.0
			_prev_air_yaw = rotation.y
			if _recent_ramp_timer > 0.0 and _recent_ramp_vy > 1.6:
				velocity.y = maxf(velocity.y, _recent_ramp_vy * 1.08)
			if not is_motorcycle() and not is_tank() and (absf(_ground_slope_roll) > 0.16 or absf(lateral_g) > max_lat_g * 0.92):
				_rollover_ang_vel += clampf(_ground_slope_roll * 3.4 - lateral_g * 0.14, -3.6, 3.6)

		_air_time += delta
		_jump_peak_y = maxf(_jump_peak_y, global_position.y)
		_air_yaw_accum += absf(wrapf(rotation.y - _prev_air_yaw, -PI, PI))
		_prev_air_yaw = rotation.y
		_air_flip_accum += absf(_rollover_ang_vel) * delta
		if driver_player != null and is_instance_valid(driver_player) and GameState.flying_cars_cheat and not is_tank() and abs_fwd > 12.0:
			var target_fly_vy: float = -3.8
			if throttle > 0.05 and v_fwd > 15.0:
				target_fly_vy = clampf((v_fwd - 15.0) * 0.48, 0.8, 9.2)
				if global_position.y > 88.0:
					target_fly_vy = 0.0
			elif throttle < -0.05 or handbrake:
				target_fly_vy = -8.5
			velocity.y = move_toward(velocity.y, target_fly_vy, 13.5 * delta)
			_ground_slope_pitch = move_toward(_ground_slope_pitch, clampf(velocity.y * 0.032, -0.26, 0.28), delta * 2.4)
		else:
			var air_grav: float = 17.6 if is_stunt_jumping else 22.8
			velocity.y -= air_grav * delta
			_ground_slope_pitch = move_toward(_ground_slope_pitch, 0.0, delta * 2.5)
			_ground_slope_roll = move_toward(_ground_slope_roll, 0.0, delta * 2.5)

		# 检测是否触发高架特技飞跃慢动作电影镜头（冲出高架特技坡唇或高速飞跃断桥高差）
		if driver_player != null and is_instance_valid(driver_player) and not is_stunt_jumping and not GameState.is_ui_blocking_input():
			var matched_usj: Dictionary = {}
			for sr: Dictionary in GameState.stunt_ramps:
				var r_lip: Vector3 = sr["pos"] as Vector3
				var r_ext: Vector3 = sr.get("ext", Vector3(6.5, 4.5, 6.5)) as Vector3
				if (
					absf(global_position.x - r_lip.x) <= r_ext.x + 2.8
					and absf(global_position.y - r_lip.y) <= r_ext.y + 3.2
					and absf(global_position.z - r_lip.z) <= r_ext.z + 2.8
				):
					matched_usj = sr
					break
			var ramp_qualified: bool = (not matched_usj.is_empty() and absf(v_fwd) >= 25.0 and velocity.y > 1.6)
			if ramp_qualified:
				is_stunt_jumping = true
				_stunt_reward_pending = true
				_stunt_real_elapsed = 0.0
				_active_usj_id = int(matched_usj.get("id", 0))
				_usj_target_reached = false
				if matched_usj.has("cam") and matched_usj.has("target"):
					usj_fixed_cam_active = true
					usj_cam_pos = matched_usj["cam"] as Vector3
					_active_usj_target = matched_usj["target"] as Vector3
				else:
					usj_fixed_cam_active = false
				GameState.stunt_ramp_name = "独特特技飞跃 #%d" % _active_usj_id if _active_usj_id > 0 else "高空飞跃跳台"
				stunt_cam_side = 1.0 if global_position.x < 100.0 else -1.0
				AudioManager.play_sfx("stunt_slowmo", -2.5, 1.0)

		if is_stunt_jumping:
			if _active_usj_id > 0 and not _usj_target_reached:
				if (
					absf(global_position.x - _active_usj_target.x) <= 10.0
					and absf(global_position.y - _active_usj_target.y) <= 10.0
					and absf(global_position.z - _active_usj_target.z) <= 10.0
				):
					_usj_target_reached = true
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
	if over_water_v and (global_position.y < -0.55 or (GameState.amphibious_cheat and global_position.y < -0.14)):
		var sp_w: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
		var w_rq := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 2.2, 0.0), global_position + Vector3(0.0, -3.5, 0.0), 1)
		var w_rh: Dictionary = sp_w.intersect_ray(w_rq)
		var solid_ground_above_sea: bool = (not w_rh.is_empty() and float(w_rh["position"].y) > -0.75)
		if not solid_ground_above_sea:
			if GameState.amphibious_cheat:
				global_position.y = -0.15
				velocity.y = maxf(velocity.y, 0.0)
			else:
				var veh_h_m: float = maxf(1.15, float(ARCHETYPES.get(vehicle_type, ARCHETYPES["infernus"])["size"].y))
				var submerge_y: float = -clampf(veh_h_m * (float(percent_submerged) / 100.0) * 0.78, 0.48, 1.85)
				if global_position.y < submerge_y:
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
				AudioManager.play_sfx_3d("stunt_land", col.get_position(), -10.5, 0.92, 42.0, 8.0)
			continue
		if normal_spd >= 3.8 and _collision_fx_cd <= 0.0:
			_collision_fx_cd = 0.32
			velocity += n * clampf(normal_spd * 0.36, 1.6, 8.5)
			var loc_hit: Vector3 = to_local(col.get_position())
			_apply_impact_kick(loc_hit, normal_spd / 14.0)
			if domain == "land" and not is_motorcycle() and not is_tank() and absf(loc_hit.x) > 0.35:
				_rollover_ang_vel = clampf(_rollover_ang_vel + signf(-loc_hit.x) * normal_spd * 0.28, -5.2, 5.2)
			AudioManager.play_sfx_3d("crash", col.get_position(), clampf(-11.0 + normal_spd * 0.42, -10.0, -2.0), randf_range(0.80, 1.05), 65.0, 10.0)
			var world_fx: Node = get_parent()
			if world_fx != null:
				WeaponSystem.spawn_impact_sparks(world_fx, col.get_position(), Color(1.0, 0.80, 0.34))
			if driver_player != null and driver_player.has_method("add_camera_shake"):
				driver_player.call("add_camera_shake", clampf(normal_spd * 0.022, 0.10, 0.38))
			if normal_spd > 5.2:
				apply_collision_damage(normal_spd, col.get_position(), null, false, n, pre_vel)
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

			if (is_tank() and not other_veh.is_tank()) or (not is_tank() and other_veh.is_tank()):
				var tank_v: VehicleActor = self if is_tank() else other_veh
				var victim_v: VehicleActor = other_veh if is_tank() else self
				if not victim_v.is_destroyed:
					victim_v.dmg_front = 1.0
					victim_v.dmg_rear = 1.0
					victim_v.dmg_left = 1.0
					victim_v.dmg_right = 1.0
					victim_v.front_crumple = 1.0
					victim_v._sync_damage_visuals()
					victim_v.apply_damage(9999.0, hit_pos, tank_v.driver_player)
					AudioManager.play_sfx_3d("crash", hit_pos, -1.8, 0.70, 75.0, 12.0)
				var t_n: Vector3 = (victim_v.global_position - tank_v.global_position)
				t_n.y = 0.0
				t_n = t_n.normalized() if t_n.length_squared() > 0.001 else Vector3.FORWARD
				var shove_dir: Vector3 = (t_n + (-tank_v.global_transform.basis.z) * 0.45).normalized()
				victim_v.velocity = shove_dir * maxf(13.5, tank_v.velocity.length() * 0.85) + Vector3(0.0, 4.2, 0.0)
				victim_v.current_speed = 0.0
				if tank_v == self:
					velocity.x = pre_vel.x * 0.96
					velocity.z = pre_vel.z * 0.96
					current_speed = pre_fwd * 0.96
				if tank_v.driver_player != null and tank_v.driver_player.has_method("add_camera_shake"):
					tank_v.driver_player.call("add_camera_shake", 0.14)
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
				if eff_close > 13.5 and absf(other_loc.x) > 0.45 and not other_veh.is_motorcycle() and not other_veh.is_tank():
					other_veh._rollover_ang_vel = clampf(other_veh._rollover_ang_vel + signf(other_loc.x) * (eff_close * 0.22), -5.0, 5.0)

				var is_scrape: bool = (closing_spd < 4.5 and tan_spd > 4.5)
				var crash_range: float = 40.0 if is_scrape else (68.0 if eff_close > 7.0 else 52.0)
				AudioManager.play_sfx_3d(
					"rim_grind" if is_scrape else ("crash" if eff_close > 7.0 else "crash_light"),
					hit_pos,
					clampf(-12.5 + rel_vel * 0.38, -11.5, -2.5),
					randf_range(0.92, 1.08),
					crash_range,
					10.0
				)
				if eff_close > 9.5 and (driver_player != null or other_veh.driver_player != null):
					AudioManager.play_tommy_voice("crash", false, 0.55)
				var world_fx: Node = get_parent()
				if world_fx != null:
					WeaponSystem.spawn_impact_sparks(world_fx, hit_pos, Color(1.0, 0.84, 0.42))
				if eff_close > 3.8:
					var self_ratio: float = clampf(m2 / (m1 + m2) * 1.45, 0.35, 1.35)
					var other_ratio: float = clampf(m1 / (m1 + m2) * 1.45, 0.35, 1.35)
					if eff_close > 15.5 and (driver_player != null or other_veh.driver_player != null):
						AudioManager.play_tommy_voice("crash", false, 0.55)
					var other_pre_vel: Vector3 = other_veh.velocity + n_h * (j_imp * inv_m2)
					apply_collision_damage(eff_close * self_ratio, hit_pos, other_veh, is_scrape, n_h, pre_vel)
					other_veh.apply_collision_damage(eff_close * other_ratio, hit_pos, self, is_scrape, -n_h, other_pre_vel)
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
					AudioManager.play_sfx_3d("ped_hit_car", global_position, clampf(-9.5 + speed_mag * 0.32, -9.0, -2.5), randf_range(0.92, 1.08), 46.0, 9.0)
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
						AudioManager.play_sfx_3d("crash", hit_pos_w, clampf(-16.0 + tangent_spd * 0.24, -15.0, -8.0), randf_range(1.18, 1.42), 40.0, 8.0)
						if driver_player != null and driver_player.has_method("add_camera_shake"):
							driver_player.call("add_camera_shake", clampf(tangent_spd * 0.004, 0.03, 0.09))
						if tangent_spd > 11.5:
							apply_collision_damage(tangent_spd * 0.38, hit_pos_w, null, true, wall_n, pre_vel)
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
					AudioManager.play_sfx_3d(
						"crash",
						hit_pos_w,
						clampf(-13.0 + normal_spd * 0.46, -12.0, -1.8),
						randf_range(0.76, 1.02),
						66.0,
						10.0
					)
					if driver_player != null and driver_player.has_method("add_camera_shake"):
						driver_player.call("add_camera_shake", clampf(normal_spd * 0.019, 0.09, 0.38))
					if normal_spd > 15.0 and driver_player != null:
						AudioManager.play_tommy_voice("crash", false, 0.55)
					if normal_spd > 4.2:
						apply_collision_damage(normal_spd, hit_pos_w, null, false, wall_n, pre_vel)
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

	var active_ratios: Array[float] = gear_ratios if not gear_ratios.is_empty() else GEAR_RATIOS
	var new_gear: int = active_ratios.size()
	for g_idx: int in range(active_ratios.size()):
		if spd_ratio < active_ratios[g_idx]:
			new_gear = g_idx + 1
			break
	if new_gear > current_gear and current_gear >= 1 and throttle_amt > 0.2:
		_shift_cut_timer = 0.095
		if driver_player != null:
			AudioManager.play_sfx("gear_shift", -13.5, randf_range(0.95, 1.08))
	current_gear = clampi(new_gear, 1, active_ratios.size())

	var low_r: float = 0.0 if current_gear <= 1 else active_ratios[current_gear - 2] * 0.78
	var high_r: float = active_ratios[current_gear - 1]
	var gear_span: float = maxf(0.08, high_r - low_r)
	var raw_rpm: float = clampf((spd_ratio - low_r) / gear_span, 0.0, 1.02)
	var target_rpm: float = 0.26 + raw_rpm * 0.74
	if _shift_cut_timer > 0.0:
		target_rpm *= 0.76
	engine_rpm = lerpf(engine_rpm, target_rpm, 0.26)


func _get_funny_wheel_scale_vec() -> Vector3:
	if _cheat_wheel_scaled and domain == "land" and not is_motorcycle() and not is_tank():
		if visual_class in ["supercar", "cabrio", "muscle", "flame_muscle"]:
			return Vector3(1.45, 1.58, 1.58)
		if vehicle_type in ["caddy", "blista_compact", "taxi", "cabbie", "kaufman_cab"]:
			return Vector3(0.68, 0.58, 0.58)
		return Vector3(1.28, 1.38, 1.38)
	return Vector3.ONE


func _snap_land_vehicle_to_ground_immediate() -> void:
	var w3d: World3D = get_world_3d()
	if w3d == null or w3d.direct_space_state == null:
		return
	var space: PhysicsDirectSpaceState3D = w3d.direct_space_state
	var c_q := PhysicsRayQueryParameters3D.create(
		global_position + Vector3(0.0, 0.85, 0.0),
		global_position + Vector3(0.0, -0.85, 0.0),
		1
	)
	var c_hit: Dictionary = space.intersect_ray(c_q)
	if not c_hit.is_empty():
		var gy: float = float((c_hit["position"] as Vector3).y)
		if absf(global_position.y - gy) < 0.55:
			global_position.y = gy
	_sample_wheel_ground_rays(true)
	if visual_root != null:
		visual_root.rotation.x = _ground_slope_pitch
		visual_root.rotation.z = _ground_slope_roll
		_apply_wheel_holder_suspension(0.0, true)


func _sample_wheel_ground_rays(force_now: bool = false) -> void:
	if domain != "land" or wheel_holders.is_empty() or not is_inside_tree():
		return
	if not force_now and not is_on_floor():
		for wi: int in range(_wheel_ground_valid.size()):
			_wheel_ground_valid[wi] = false
		return
	var do_cast: bool = force_now or not _susp_initialized or (driver_player != null and is_instance_valid(driver_player))
	if not do_cast and ai_mode == "PARKED" and _parked_settle_frames <= 14:
		do_cast = true
	if not do_cast:
		var near_p: bool = true
		if GameState.player != null and is_instance_valid(GameState.player):
			near_p = global_position.distance_squared_to(GameState.player.global_position) < 42.0 * 42.0
		do_cast = near_p or (((get_instance_id() + Engine.get_physics_frames()) % 3) == 0)
	if not do_cast:
		return

	var w3d: World3D = get_world_3d()
	if w3d == null or w3d.direct_space_state == null:
		return
	var space: PhysicsDirectSpaceState3D = w3d.direct_space_state
	var ray_top: float = _vehicle_wheel_r + 0.85
	var ray_bot: float = -0.85
	for i: int in range(wheel_holders.size()):
		var rp: Vector3 = wheel_rest_positions[i]
		var wxz: Vector3 = to_global(Vector3(rp.x, 0.0, rp.z))
		var rq := PhysicsRayQueryParameters3D.create(
			Vector3(wxz.x, global_position.y + ray_top, wxz.z),
			Vector3(wxz.x, global_position.y + ray_bot, wxz.z),
			1
		)
		if _packer_ramp_body != null and is_instance_valid(_packer_ramp_body):
			rq.exclude = [_packer_ramp_body.get_rid()]
		var rhit: Dictionary = space.intersect_ray(rq)
		if not rhit.is_empty():
			_wheel_ground_y[i] = float((rhit["position"] as Vector3).y)
			_wheel_ground_valid[i] = true
		else:
			_wheel_ground_y[i] = global_position.y
			_wheel_ground_valid[i] = false

	if wheel_holders.size() >= 4 and _wheel_ground_valid[0] and _wheel_ground_valid[1] and _wheel_ground_valid[2] and _wheel_ground_valid[3]:
		var y_left: float = (_wheel_ground_y[0] + _wheel_ground_y[2]) * 0.5
		var y_right: float = (_wheel_ground_y[1] + _wheel_ground_y[3]) * 0.5
		var track_w: float = maxf(0.95, absf(wheel_rest_positions[1].x - wheel_rest_positions[0].x))
		_ground_slope_roll = atan(clampf((y_right - y_left) / track_w, -0.36, 0.36))
		var y_front: float = (_wheel_ground_y[0] + _wheel_ground_y[1]) * 0.5
		var y_rear: float = (_wheel_ground_y[2] + _wheel_ground_y[3]) * 0.5
		var wb_len: float = maxf(1.4, absf(wheel_rest_positions[2].z - wheel_rest_positions[0].z))
		var wheel_pitch: float = atan(clampf((y_front - y_rear) / wb_len, -0.55, 0.55))
		if absf(current_speed) < 1.5 or force_now:
			_ground_slope_pitch = wheel_pitch
		else:
			_ground_slope_pitch = lerpf(_ground_slope_pitch, wheel_pitch, 0.45)


func _apply_wheel_holder_suspension(delta: float, instant: bool = false) -> void:
	if wheel_holders.is_empty() or visual_root == null:
		return
	var fw_y_scale: float = _get_funny_wheel_scale_vec().y
	var grounded_now: bool = is_on_floor() or instant
	var up_y: float = maxf(0.55, visual_root.global_transform.basis.y.y)
	for i: int in range(wheel_holders.size()):
		var holder: Node3D = wheel_holders[i]
		if holder == null or not is_instance_valid(holder):
			continue
		var rp: Vector3 = wheel_rest_positions[i]
		var is_blown_i: bool = (i < tire_blown.size() and tire_blown[i])
		var eff_r: float = _vehicle_wheel_r * (0.68 if is_blown_i else 1.0) * fw_y_scale
		var target_dy: float = 0.0
		if grounded_now:
			var gy_i: float = _wheel_ground_y[i] if (i < _wheel_ground_valid.size() and _wheel_ground_valid[i]) else global_position.y
			var rest_w: Vector3 = visual_root.to_global(rp)
			target_dy = clampf((gy_i + eff_r - rest_w.y) / up_y, _susp_low, maxf(_susp_up, 0.42))
		else:
			target_dy = _susp_low * 0.65
		if instant or not _susp_initialized or target_dy > _wheel_susp_offsets[i]:
			_wheel_susp_offsets[i] = target_dy
		else:
			_wheel_susp_offsets[i] = lerpf(_wheel_susp_offsets[i], target_dy, clampf(delta * 18.0, 0.0, 1.0))
		holder.position = Vector3(rp.x, rp.y + _wheel_susp_offsets[i], rp.z)
	_susp_initialized = true


func _update_visuals(delta: float, _throttle: float, handbrake: bool, v_lat: float) -> void:
	if visual_root == null:
		return
	_landing_jounce = move_toward(_landing_jounce, 0.0, delta * 1.15)
	var b_cnt: int = get_blown_tire_count()
	var l_b: int = 0
	var r_b: int = 0
	var f_b: int = 0
	var rr_b: int = 0
	if is_motorcycle():
		f_b = 1 if tire_blown[0] else 0
		rr_b = 1 if tire_blown[1] else 0
	else:
		l_b = (1 if tire_blown[0] else 0) + (1 if tire_blown[2] else 0)
		r_b = (1 if tire_blown[1] else 0) + (1 if tire_blown[3] else 0)
		f_b = (1 if tire_blown[0] else 0) + (1 if tire_blown[1] else 0)
		rr_b = (1 if tire_blown[2] else 0) + (1 if tire_blown[3] else 0)

	_sample_wheel_ground_rays(false)

	if not is_motorcycle() and not is_tank():
		if is_on_floor():
			if absf(_rollover_angle) < 1.02:
				var balancing_two_wheels: bool = (driver_player != null and absf(_rollover_angle) >= 0.28 and absf(current_speed) > 4.0 and (steer_input * signf(_rollover_angle) < -0.10 or absf(lateral_g) > 0.52))
				var spring_k: float = -4.2 if balancing_two_wheels else -22.0
				var damp_k: float = -4.5 if balancing_two_wheels else -7.5
				_rollover_ang_vel += (spring_k * _rollover_angle + damp_k * _rollover_ang_vel) * minf(delta, 0.05)
				_rollover_angle += _rollover_ang_vel * minf(delta, 0.05)
				if absf(_rollover_angle) < 0.015 and absf(_rollover_ang_vel) < 0.05:
					_rollover_angle = 0.0
					_rollover_ang_vel = 0.0
			else:
				var eq_ang: float = signf(_rollover_angle) * (PI if absf(_rollover_angle) > 1.68 else (PI * 0.52))
				_rollover_ang_vel += (14.0 * (eq_ang - _rollover_angle) - 6.2 * _rollover_ang_vel) * minf(delta, 0.05)
				_rollover_angle = clampf(_rollover_angle + _rollover_ang_vel * minf(delta, 0.05), -PI, PI)
		else:
			_rollover_angle = wrapf(_rollover_angle + _rollover_ang_vel * minf(delta, 0.05), -PI, PI)
			_rollover_ang_vel = move_toward(_rollover_ang_vel, 0.0, 0.65 * delta)

	var rim_sink_y: float = (-0.018 if not wheel_holders.is_empty() else -0.028) * float(b_cnt)
	var rim_hop_y: float = (
		sin(_rim_grind_phase * 3.8) * 0.010 * float(b_cnt) * clampf(absf(current_speed) / 14.0, 0.0, 1.0)
		if (b_cnt > 0 and is_on_floor())
		else 0.0
	)
	var rollover_lift_y: float = 0.0
	if absf(_rollover_angle) > 0.35 and not is_motorcycle():
		var cfg_r: Dictionary = ARCHETYPES.get(vehicle_type, ARCHETYPES["infernus"])
		var h_r: float = float((cfg_r["size"] as Vector3).y)
		rollover_lift_y = maxf(0.0, (1.0 - cos(_rollover_angle)) * 0.5 * h_r * 0.86)
	visual_root.position.y = _landing_jounce + rim_sink_y + rim_hop_y + _hydraulics_offset + rollover_lift_y

	var blown_tilt_roll: float = float(l_b - r_b) * (0.068 if not wheel_holders.is_empty() else 0.115)
	if not is_motorcycle() and b_cnt >= 2 and l_b == r_b and is_on_floor() and absf(current_speed) > 2.0:
		blown_tilt_roll += sin(_rim_grind_phase * 2.4) * 0.024
	var blown_tilt_pitch: float = float(rr_b - f_b) * 0.032
	var dmg_tilt_roll: float = (dmg_left - dmg_right) * (0.010 if _has_skel_damage_rig else 0.032)
	var dmg_tilt_pitch: float = (-dmg_front * 0.010 + dmg_rear * 0.008) if _has_skel_damage_rig else (-dmg_front * 0.026 + dmg_rear * 0.018)

	var base_susp_roll: float = _ground_slope_roll + clampf(-lateral_g * roll_factor + blown_tilt_roll + dmg_tilt_roll + _impact_roll, -0.34, 0.34)
	var target_roll: float = base_susp_roll + _rollover_angle
	var anti_dive_scale: float = clampf(1.0 - _susp_anti_dive * 0.65, 0.35, 1.0)
	var susp_bias_pitch: float = clampf((0.50 - _susp_bias) * 0.08, -0.04, 0.04)
	var com_pitch_bias: float = clampf(_handling_com.z * 0.02, -0.03, 0.03) + susp_bias_pitch
	var target_pitch: float = _ground_slope_pitch + blown_tilt_pitch + dmg_tilt_pitch + com_pitch_bias + clampf(longitudinal_g * 0.038 * anti_dive_scale, -0.09, 0.09) + _impact_pitch
	if is_motorcycle():
		var spd_f: float = clampf(absf(current_speed) / 18.0, 0.0, 1.0)
		var max_lean_r: float = deg_to_rad(clampf(float(bike_handling.get("max_lean_deg", 45.0)), 18.0, 48.0))
		var anim_lean_r: float = deg_to_rad(clampf(float(bike_handling.get("full_anim_lean_deg", 38.0)), 16.0, 45.0))
		var des_lean_f: float = clampf(float(bike_handling.get("des_lean", 0.93)), 0.5, 1.15)
		var parked_com_lean: float = (float(bike_handling.get("no_player_com_z", 0.1)) * 0.35) if driver_player == null else 0.0
		var eff_lean_r: float = minf(max_lean_r, anim_lean_r * des_lean_f * 1.15)
		target_roll = clampf(steer_input * eff_lean_r * spd_f + parked_com_lean + _impact_roll * 0.55, -max_lean_r, max_lean_r)
		target_pitch = _ground_slope_pitch + blown_tilt_pitch + clampf(longitudinal_g * 0.048 * anti_dive_scale, -0.18, 0.22) + _impact_pitch * 0.65
	if not is_on_floor():
		target_pitch = clampf(atan2(velocity.y, maxf(absf(current_speed), 11.0)) * 0.88, -0.48, 0.52)
		target_roll = _rollover_angle + clampf(steer_input * -0.14 + blown_tilt_roll * 0.5, -0.36, 0.36)
	visual_root.rotation.z = lerp_angle(visual_root.rotation.z, target_roll, clampf(delta * 11.0, 0.0, 1.0))
	visual_root.rotation.x = lerpf(visual_root.rotation.x, target_pitch, clampf(delta * 10.5, 0.0, 1.0))
	if is_motorcycle():
		visual_root.position.y += absf(sin(visual_root.rotation.z)) * 0.055
	if not is_motorcycle() and not is_tank() and not _has_skel_damage_rig:
		var target_sz_z: float = 1.0 - clampf(dmg_front * 0.042 + dmg_rear * 0.022, 0.0, 0.055)
		visual_root.scale.z = lerpf(visual_root.scale.z, target_sz_z, clampf(delta * 8.0, 0.0, 1.0))

	_apply_wheel_holder_suspension(delta, false)

	if _cannon_cd > 0.0:
		_cannon_cd = maxf(0.0, _cannon_cd - delta)
	if turret_pivot != null and driver_player != null and is_instance_valid(driver_player):
		var cam_y_val = driver_player.get("cam_yaw")
		if cam_y_val != null:
			var desired_local_yaw: float = wrapf(float(cam_y_val) - global_rotation.y, -PI, PI)
			turret_pivot.rotation.y = lerp_angle(turret_pivot.rotation.y, desired_local_yaw, clampf(delta * 5.2, 0.0, 1.0))
	if _tank_skel != null and is_instance_valid(_tank_skel) and _tank_turret_bone >= 0 and turret_pivot != null:
		_tank_skel.set_bone_pose_rotation(_tank_turret_bone, _tank_turret_rest * Quaternion(Vector3.UP, turret_pivot.rotation.y))

	var spd_r: float = clampf(absf(current_speed) / maxf(1.0, max_speed), 0.0, 1.0)
	var max_steer_deg: float = lerpf(steer_lock_deg, maxf(8.5, steer_lock_deg * 0.36), spd_r) if is_motorcycle() else lerpf(steer_lock_deg, maxf(11.0, steer_lock_deg * 0.44), spd_r)
	var drift_cs: float = 0.0
	if not is_motorcycle() and absf(v_lat) > 2.2 and is_on_floor():
		drift_cs = clampf(-v_lat * 0.032, -0.22, 0.22)
	var wheel_yaw: float = clampf(steer_input * deg_to_rad(max_steer_deg) + drift_cs, deg_to_rad(-steer_lock_deg - 4.0), deg_to_rad(steer_lock_deg + 4.0))

	if fl_pivot != null and fr_pivot != null:
		if fr_pivot == fl_pivot or is_motorcycle():
			fl_pivot.rotation.y = wheel_yaw
			fl_pivot.rotation.x = 0.0
			fl_pivot.rotation.z = 0.0
		elif wheel_yaw > 0.001:
			fl_pivot.rotation.y = wheel_yaw
			fr_pivot.rotation.y = wheel_yaw * 0.65
		elif wheel_yaw < -0.001:
			fl_pivot.rotation.y = wheel_yaw * 0.65
			fr_pivot.rotation.y = wheel_yaw
		else:
			fl_pivot.rotation.y = 0.0
			fr_pivot.rotation.y = 0.0

	if _bike_skel != null and is_instance_valid(_bike_skel):
		var steer_q := Quaternion(Vector3.UP, wheel_yaw)
		if _bike_fork_bone >= 0:
			_bike_skel.set_bone_pose_rotation(_bike_fork_bone, _bike_fork_rest * steer_q)
		if _bike_bar_bone >= 0:
			_bike_skel.set_bone_pose_rotation(_bike_bar_bone, _bike_bar_rest * steer_q)
		_bike_wheel_spin_x = wrapf(_bike_wheel_spin_x - (current_speed / maxf(0.18, _vehicle_wheel_r)) * delta, -TAU, TAU)
		var spin_q := Quaternion(Vector3.RIGHT, _bike_wheel_spin_x)
		if _bike_wf_bone >= 0:
			_bike_skel.set_bone_pose_rotation(_bike_wf_bone, _bike_wf_rest * spin_q)
		if _bike_wr_bone >= 0:
			_bike_skel.set_bone_pose_rotation(_bike_wr_bone, _bike_wr_rest * spin_q)

	if _cheat_wheel_scaled != GameState.funny_wheels_cheat:
		sync_cheat_wheel_scale()
	if _cheat_invisible_chassis != GameState.invisible_cars_cheat:
		sync_cheat_chassis_visibility()
	var fw_y_sc: float = _get_funny_wheel_scale_vec().y
	if not wheel_spin_pivots.is_empty():
		for w_i: int in range(wheel_spin_pivots.size()):
			var wsp: Node3D = wheel_spin_pivots[w_i]
			if wsp != null and is_instance_valid(wsp):
				var base_r: float = maxf(0.16, float(wsp.get_meta("wheel_r", _vehicle_wheel_r))) * fw_y_sc
				var eff_r: float = base_r * 0.68 if (w_i < tire_blown.size() and tire_blown[w_i]) else base_r
				wsp.rotation.x -= (current_speed / eff_r) * delta
	else:
		for w_i: int in range(wheel_meshes.size()):
			var w: MeshInstance3D = wheel_meshes[w_i]
			if w != null and is_instance_valid(w):
				var eff_r: float = 0.23 if (w_i < tire_blown.size() and tire_blown[w_i]) else maxf(0.20, _vehicle_wheel_r)
				w.rotation.x -= (current_speed / eff_r) * delta

	if tail_light_mat != null:
		var r_scale: float = 1.25 if _rear_lights_type >= 2 else (0.90 if _rear_lights_type == 0 else 1.0)
		tail_light_mat.emission_energy_multiplier = (4.8 if is_braking else 1.5) * r_scale

	_smoke_timer -= delta
	var drifting: bool = ((handbrake and absf(current_speed) > 7.5) or absf(v_lat) > 3.6 or (is_braking and not has_abs and absf(current_speed) > 19.0 and longitudinal_g < -1.2)) and is_on_floor()
	if drifting:
		AudioManager.play_tire_screech_3d(global_position, 44.0)
		if _smoke_timer <= 0.0:
			_smoke_timer = 0.06
			var p_kind: String = String(_last_wheel_surf.get("particle", "rubber"))
			var p_key: String = "WHEEL_DIRT" if p_kind == "sand" else ("WHEEL_MUD" if p_kind in ["mud", "grass", "gravel"] else ("WHEEL_WATER" if p_kind == "water" else "RUBBER_SMOKE"))
			var puff_col: Color = ParticleCatalog.get_color(p_key, Color(0.90, 0.90, 0.94, 0.30))
			var puff_sz: float = clampf(ParticleCatalog.get_default_size(p_key, 0.50) * 1.15, 0.38, 1.05)
			var rear_base: Vector3 = global_position + global_transform.basis.z * 1.55 + Vector3(0.0, 0.16, 0.0)
			_spawn_puff(rear_base - global_transform.basis.x * 0.85, puff_col, puff_sz)
			if not is_motorcycle():
				_spawn_puff(rear_base + global_transform.basis.x * 0.85, puff_col, puff_sz)
	else:
		_emit_progressive_engine_smoke(delta)
	_emit_tailpipe_exhaust(delta)

	_update_wheel_water_spray(drifting, absf(_last_throttle_cmd))
	_update_rim_sparks(delta)
	if domain == "land" and is_on_floor() and absf(current_speed) > 1.8:
		var near_cam: bool = (driver_player != null) or (GameState.player != null and is_instance_valid(GameState.player) and global_position.distance_squared_to(GameState.player.global_position) < 7225.0)
		if near_cam:
			var vid_k: String = str(get_instance_id())
			var rear_c: Vector3 = global_position + global_transform.basis.z * (wheelbase * 0.48)
			if is_motorcycle():
				WorldFxDecalManager.record_skid_point(self, vid_k + "_r", rear_c, _last_wheel_surf, drifting)
			else:
				var lat_x: Vector3 = global_transform.basis.x * 0.82
				WorldFxDecalManager.record_skid_point(self, vid_k + "_rl", rear_c - lat_x, _last_wheel_surf, drifting)
				WorldFxDecalManager.record_skid_point(self, vid_k + "_rr", rear_c + lat_x, _last_wheel_surf, drifting)
				if (is_braking and drifting) or String(_last_wheel_surf.get("particle", "")) in ["sand", "mud", "grass", "gravel"]:
					var front_c: Vector3 = global_position - global_transform.basis.z * (wheelbase * 0.48)
					WorldFxDecalManager.record_skid_point(self, vid_k + "_fl", front_c - lat_x, _last_wheel_surf, drifting)
					WorldFxDecalManager.record_skid_point(self, vid_k + "_fr", front_c + lat_x, _last_wheel_surf, drifting)

	_update_siren_strobe(delta)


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
	for tc: MeshInstance3D in taillight_coronas:
		if tc != null and is_instance_valid(tc):
			tc.visible = false
	for sc: MeshInstance3D in siren_coronas:
		if sc != null and is_instance_valid(sc):
			sc.visible = false
	if tail_omni != null and is_instance_valid(tail_omni):
		tail_omni.visible = false
	if siren_omni != null and is_instance_valid(siren_omni):
		siren_omni.visible = false
	if searchlight_spot != null and is_instance_valid(searchlight_spot):
		searchlight_spot.visible = false
	if searchlight_beam_pivot != null and is_instance_valid(searchlight_beam_pivot):
		searchlight_beam_pivot.visible = false
	if searchlight_ground_disc != null and is_instance_valid(searchlight_ground_disc):
		searchlight_ground_disc.visible = false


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
				var fl_mult: float = 1.18 if _front_lights_type >= 2 else (0.88 if _front_lights_type == 0 else 1.0)
				var is_halogen: bool = (handling_flags & VehicleCatalog.FLAG_HALOGEN_LIGHTS) != 0
				if is_halogen:
					sp.light_color = Color(0.88, 0.96, 1.0)
					fl_mult *= 1.24
				sp.light_energy = (4.6 if is_player_veh else 2.8) * clampf(storm_dim * 1.25, 0.35, 1.0) * dmg_dim * fl_mult
				sp.spot_range = (56.0 if is_player_veh else 26.0) * (1.12 if _front_lights_type >= 2 or is_halogen else 1.0)

	var show_cones: bool = lights_on and storm_dim > 0.22 and (is_player_veh or dist_p < 76.0)
	var cam_flare: float = 1.0
	var vp_cam: Camera3D = get_viewport().get_camera_3d() if get_viewport() != null else null
	if vp_cam != null:
		var to_cam: Vector3 = (vp_cam.global_position - global_position).normalized()
		var fwd_dot: float = clampf((-global_transform.basis.z).dot(to_cam), 0.0, 1.0)
		cam_flare = lerpf(0.68, 1.42, fwd_dot * fwd_dot)
	for hc_i: int in range(headlight_cones.size()):
		var hc: MeshInstance3D = headlight_cones[hc_i]
		if hc != null and is_instance_valid(hc):
			var is_ground_proj: bool = (hc.mesh is PlaneMesh)
			if is_ground_proj:
				hc.visible = show_cones and is_on_floor() and not both_hl_broken
			else:
				var b_idx: int = clampi(hc_i, 0, 1)
				hc.visible = show_cones and not headlight_broken[b_idx]
				if hc.visible:
					hc.scale = Vector3.ONE * cam_flare

	var show_tail_coronas: bool = active_veh and (lights_on or is_braking) and (is_player_veh or dist_p < 72.0)
	var tail_sc: float = 1.28 if is_braking else 0.86
	for tc: MeshInstance3D in taillight_coronas:
		if tc != null and is_instance_valid(tc):
			tc.visible = show_tail_coronas
			if show_tail_coronas:
				tc.scale = Vector3.ONE * tail_sc

	if domain == "air" and underbody_shadow_mi != null and is_instance_valid(underbody_shadow_mi):
		var alt_est: float = clampf(global_position.y, 0.0, 26.0)
		underbody_shadow_mi.visible = alt_est < 22.0
		if underbody_shadow_mi.visible:
			underbody_shadow_mi.position.y = -alt_est + 0.05
			var a_sc: float = lerpf(1.0, 1.65, clampf(alt_est / 22.0, 0.0, 1.0))
			underbody_shadow_mi.scale = Vector3(_ush_base_scale.x * a_sc, 1.0, _ush_base_scale.y * a_sc)

	if tail_omni != null and is_instance_valid(tail_omni):
		var show_tail: bool = active_veh and (is_player_veh or (is_braking and dist_p < 26.0))
		tail_omni.visible = show_tail
		if show_tail:
			tail_omni.light_energy = (2.85 if is_braking else 0.92 * nf)
			tail_omni.omni_range = 7.2 if is_braking else 5.0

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
				AudioManager.play_vehicle_horn_3d(vehicle_type, global_position, -4.0, 50.0)
		return

	# 普通轻刮蹭 AI 司机会按喇叭加速驶离，不在快车道中央弃车堵路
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
	AudioManager.play_vehicle_horn_3d(vehicle_type, global_position, -5.5, 50.0)


func trigger_traffic_panic(_threat_pos: Vector3) -> void:
	if is_destroyed or is_submerged or domain != "land" or not has_ai_driver or driver_player != null:
		return
	if ai_mode in ["TRAFFIC", "TRAFFIC_PANIC"]:
		ai_mode = "TRAFFIC_PANIC"
		_panic_timer = maxf(_panic_timer, 12.0)
		if _blocked_horn_cd <= 0.0:
			_blocked_horn_cd = 2.6
			AudioManager.play_vehicle_horn_3d(vehicle_type, global_position, -8.5, 50.0)


func react_to_nearby_horn(_from_pos: Vector3) -> void:
	if is_destroyed or is_submerged or not has_ai_driver or driver_player != null:
		return
	if ai_mode == "TRAFFIC" and absf(current_speed) < 2.0 and _blocked_horn_cd <= 0.0:
		_blocked_horn_cd = 3.2
		AudioManager.play_vehicle_horn_3d(vehicle_type, global_position, -9.5, 50.0)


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
	AudioManager.play_vehicle_door_3d(vehicle_type, global_position, true, 28.0)

	if GameState.spawner == null or not GameState.spawner.has_method("spawn_npc"):
		return
	var exit_pos: Vector3 = _find_safe_exit_pos()
	if GameState.is_water_xz(exit_pos.x, exit_pos.z):
		return
	var driver_npc: NpcActor = GameState.spawner.call("spawn_npc", "civ", exit_pos, "", _ai_driver_seed) as NpcActor
	if driver_npc == null:
		return

	if driver_npc.has_method("configure_driver_profile"):
		driver_npc.call("configure_driver_profile", vehicle_type)
		driver_npc.call("start_crash_driver_reaction", _incident_impact_spd, vehicle_type, _incident_from_attack)
	elif driver_npc.has_method("start_crash_driver_reaction"):
		driver_npc.call("start_crash_driver_reaction", "argue", _incident_impact_spd, vehicle_type in ["sabre_muscle", "vice_suv"])


func _emit_tailpipe_exhaust(delta: float) -> void:
	if is_destroyed or is_submerged or domain != "land":
		return
	if engine_type == "E" or (handling_flags & VehicleCatalog.FLAG_NO_EXHAUST) != 0:
		return
	if driver_player == null and not has_ai_driver:
		return
	var pl_p: Node3D = GameState.player as Node3D
	if pl_p != null and is_instance_valid(pl_p) and global_position.distance_squared_to(pl_p.global_position) > 42.0 * 42.0:
		return
	_exhaust_puff_cd -= delta
	if _exhaust_puff_cd > 0.0:
		return
	var thr: float = absf(_last_throttle_cmd)
	_exhaust_puff_cd = lerpf(0.24, 0.08, clampf(thr, 0.0, 1.0)) if engine_type == "D" else lerpf(0.34, 0.13, clampf(thr, 0.0, 1.0))
	var ex_col: Color = ParticleCatalog.get_color("EXHAUST_FUMES", Color(0.62, 0.62, 0.66, 0.24))
	if engine_type == "D":
		ex_col = Color(ex_col.r * 0.52, ex_col.g * 0.50, ex_col.b * 0.48, clampf(ex_col.a * 1.45, 0.18, 0.52))
	var half_sz: Vector3 = (ARCHETYPES.get(vehicle_type, ARCHETYPES["infernus"])["size"] as Vector3) * 0.5
	var back_pos: Vector3 = global_transform * _exhaust_local if _has_exhaust_local else (global_position + global_transform.basis.z * (half_sz.z * 0.94) + Vector3(0.0, 0.28, 0.0))
	var lat_off: float = half_sz.x * (0.18 if is_motorcycle() else 0.54)
	if _has_exhaust_local:
		_spawn_puff(back_pos, ex_col, 0.42 if engine_type == "D" else 0.30)
		if (handling_flags & VehicleCatalog.FLAG_DBL_EXHAUST) != 0 and not is_motorcycle():
			var mir_ex := Vector3(-_exhaust_local.x, _exhaust_local.y, _exhaust_local.z)
			_spawn_puff(global_transform * mir_ex, ex_col, 0.42 if engine_type == "D" else 0.30)
	else:
		_spawn_puff(back_pos - global_transform.basis.x * lat_off, ex_col, 0.42 if engine_type == "D" else 0.30)
		if (handling_flags & VehicleCatalog.FLAG_DBL_EXHAUST) != 0 and not is_motorcycle():
			_spawn_puff(back_pos + global_transform.basis.x * lat_off, ex_col, 0.42 if engine_type == "D" else 0.30)


func is_sit_in_boat() -> bool:
	return domain == "water" and (handling_flags & VehicleCatalog.FLAG_SIT_IN_BOAT) != 0


func _spawn_puff(pos: Vector3, col: Color, end_scale: float) -> void:
	var world_p: Node = get_parent()
	if world_p == null:
		return
	var puff := MeshInstance3D.new()
	if _puff_quad_mesh == null:
		_puff_quad_mesh = QuadMesh.new()
		_puff_quad_mesh.size = Vector2(0.55, 0.55)
	puff.mesh = _puff_quad_mesh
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
	var offsets: Array[Vector3] = []
	var is_bike_w: bool = is_motorcycle()
	if is_bike_w:
		if _bike_wheel_locals.size() >= 2:
			offsets.append(Vector3(0.0, 0.14, _bike_wheel_locals[0].z + 0.18))
			offsets.append(Vector3(0.0, 0.16, _bike_wheel_locals[1].z + 0.22))
		else:
			offsets.append(Vector3(0.0, 0.14, -sz.z * 0.34 + 0.18))
			offsets.append(Vector3(0.0, 0.16, sz.z * 0.34 + 0.22))
	else:
		var wx: float = sz.x * 0.46
		var wz_f: float = -sz.z * 0.31 + 0.24
		var wz_r: float = sz.z * 0.31 + 0.28
		offsets = [
			Vector3(-wx, 0.16, wz_f),
			Vector3(wx, 0.16, wz_f),
			Vector3(-wx, 0.18, wz_r),
			Vector3(wx, 0.18, wz_r),
		]
	if _wheel_spray_quad_mesh == null:
		var spray_mat := StandardMaterial3D.new()
		spray_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		spray_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		spray_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		spray_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		spray_mat.vertex_color_use_as_albedo = true
		spray_mat.albedo_texture = _get_soft_mist_tex()
		_wheel_spray_quad_mesh = QuadMesh.new()
		_wheel_spray_quad_mesh.size = Vector2(0.88, 0.88)
		_wheel_spray_quad_mesh.material = spray_mat
	if _wheel_spray_ramp == null:
		_wheel_spray_ramp = Gradient.new()
		_wheel_spray_ramp.offsets = PackedFloat32Array([0.0, 0.20, 0.65, 1.0])
		_wheel_spray_ramp.colors = PackedColorArray([
			Color(0.68, 0.86, 1.0, 0.12),
			Color(0.72, 0.89, 1.0, 0.40),
			Color(0.66, 0.84, 0.98, 0.18),
			Color(0.60, 0.80, 0.96, 0.0),
		])
	var quad: QuadMesh = _wheel_spray_quad_mesh
	var mist_ramp: Gradient = _wheel_spray_ramp

	for idx: int in range(offsets.size()):
		var cp := CPUParticles3D.new()
		cp.name = "WheelSpray_%d" % idx
		cp.position = offsets[idx]
		cp.emitting = false
		var is_rear_w: bool = (idx == 1) if is_bike_w else (idx >= 2)
		cp.amount = 26 if is_rear_w else 16
		cp.lifetime = 0.34
		cp.local_coords = false
		cp.mesh = quad
		cp.color_ramp = mist_ramp
		cp.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		cp.emission_sphere_radius = 0.10
		var side_sign: float = 0.0 if is_bike_w else (-1.0 if (idx % 2 == 0) else 1.0)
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

	var is_bike_sp: bool = is_motorcycle()
	for idx: int in range(wheel_spray_emitters.size()):
		var cp: CPUParticles3D = wheel_spray_emitters[idx]
		if cp == null or not is_instance_valid(cp):
			continue
		var is_rear_sp: bool = (idx == 1) if is_bike_sp else (idx >= 2)
		var wheel_on: bool = should_spray and (is_player_veh or is_rear_sp)
		cp.emitting = wheel_on
		if wheel_on:
			var side_sign: float = 0.0 if is_bike_sp else (-1.0 if (idx % 2 == 0) else 1.0)
			var rear_boost: float = (1.35 if (drifting or throttle_mag > 0.65) else 1.08) if is_rear_sp else 0.85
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
				AudioManager.play_water_splash_3d(global_position, clampf(-15.0 + abs_spd * 0.16, -14.0, -7.5), 44.0)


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
			if _splash_quad_mesh == null:
				_splash_quad_mesh = QuadMesh.new()
				_splash_quad_mesh.size = Vector2(0.85, 0.85)
			burst.mesh = _splash_quad_mesh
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


func sync_cheat_wheel_scale() -> void:
	_cheat_wheel_scaled = GameState.funny_wheels_cheat
	var w_scale: Vector3 = _get_funny_wheel_scale_vec()
	if not wheel_spin_pivots.is_empty():
		for wsp: Node3D in wheel_spin_pivots:
			if wsp != null and is_instance_valid(wsp):
				wsp.scale = w_scale
	else:
		for wm: MeshInstance3D in wheel_meshes:
			if wm != null and is_instance_valid(wm):
				wm.scale = w_scale
	_apply_wheel_holder_suspension(0.0, true)


func _is_wheel_or_occupant_node(n: Node) -> bool:
	var cur: Node = n
	while cur != null and cur != visual_root and cur != self:
		if cur is CharacterVisuals:
			return true
		if (cur is Node3D and (wheel_holders.has(cur) or wheel_spin_pivots.has(cur))) or (cur is MeshInstance3D and wheel_meshes.has(cur)):
			return true
		var nm_l: String = cur.name.to_lower()
		if nm_l.begins_with("wheel_") or nm_l.contains("_wheel"):
			return true
		cur = cur.get_parent()
	return false


func sync_cheat_chassis_visibility() -> void:
	_cheat_invisible_chassis = GameState.invisible_cars_cheat
	if visual_root == null or not is_instance_valid(visual_root):
		return
	var stack: Array[Node] = [visual_root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if _is_wheel_or_occupant_node(cur):
			continue
		if cur is MeshInstance3D:
			var mi: MeshInstance3D = cur as MeshInstance3D
			if _cheat_invisible_chassis:
				if not mi.has_meta("pre_invis_vis"):
					mi.set_meta("pre_invis_vis", mi.visible)
				mi.visible = false
			elif mi.has_meta("pre_invis_vis"):
				mi.visible = bool(mi.get_meta("pre_invis_vis"))
				mi.remove_meta("pre_invis_vis")
		for ch: Node in cur.get_children():
			stack.append(ch)


func get_passenger_capacity() -> int:
	if domain != "land" or is_tank():
		return 0
	if is_motorcycle():
		return 1
	if vehicle_type in ["stretch", "love_fist", "kaufman_cab", "taxi", "cabbie", "sentinel", "sentinel_xs", "admiral", "washington", "greenwood", "regina", "perennial", "moonbeam", "rancher", "landstalker", "hermes", "cuban_hermes", "voodoo", "glendale", "oceanic"]:
		return 3
	return 1


func get_active_passenger_npc_count() -> int:
	var cnt: int = 0
	for idx_i: int in range(_passenger_npcs.size() - 1, -1, -1):
		var pn: Node = _passenger_npcs[idx_i]
		if pn == null or not is_instance_valid(pn) or bool(pn.get("is_dead")) or not bool(pn.get("in_vehicle")):
			_passenger_npcs.remove_at(idx_i)
		else:
			cnt += 1
	return cnt


func register_passenger_npc(npc_node: Node) -> int:
	get_active_passenger_npc_count()
	if not _passenger_npcs.has(npc_node):
		_passenger_npcs.append(npc_node)
	return clampi(_passenger_npcs.find(npc_node) + 1, 1, maxi(1, get_passenger_capacity()))


func unregister_passenger_npc(npc_node: Node) -> void:
	_passenger_npcs.erase(npc_node)


func get_passenger_seat_local_pose(seat_idx: int = 1) -> Dictionary:
	var base: Dictionary = get_seat_local_pose(true).duplicate()
	var bp: Vector3 = base["pos"] as Vector3
	if seat_idx == 2:
		bp.x = -absf(bp.x)
		bp.z += 1.28 if vehicle_type in ["stretch", "love_fist"] else 0.84
	elif seat_idx >= 3:
		bp.x = absf(bp.x)
		bp.z += 1.28 if vehicle_type in ["stretch", "love_fist"] else 0.84
	base["pos"] = bp
	return base


func apply_cheat_paint(col: Color) -> void:
	if is_police or is_destroyed:
		return
	paint_color = col
	if body_paint_mat != null:
		body_paint_mat.albedo_color = col
	for pm: StandardMaterial3D in glb_paint_mats:
		if pm != null:
			pm.albedo_color = col
	for entry: Dictionary in glb_all_mats:
		var m: StandardMaterial3D = entry.get("mat", null) as StandardMaterial3D
		if m != null and glb_paint_mats.has(m):
			entry["base_col"] = col


func explode_from_cheat(instigator: Node = null) -> void:
	if is_destroyed or is_submerged:
		return
	hp = 0.0
	_explode(instigator)


func repair_full() -> void:
	hp = max_hp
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
	_reset_component_damage_states()
	repair_all_tires()


func get_wheel_count() -> int:
	if domain != "land" or is_tank():
		return 0
	return 2 if is_motorcycle() else 4


func get_wheel_label(idx: int) -> String:
	if is_motorcycle():
		return BIKE_WHEEL_LABELS[clampi(idx, 0, 1)]
	return WHEEL_LABELS[clampi(idx, 0, 3)]


func get_blown_tire_count() -> int:
	var c: int = 0
	var wc: int = get_wheel_count()
	for i: int in range(mini(wc, tire_blown.size())):
		if tire_blown[i]:
			c += 1
	return c


func get_blown_tires_summary() -> String:
	var names: Array[String] = []
	var wc: int = get_wheel_count()
	for i: int in range(mini(wc, tire_blown.size())):
		if tire_blown[i]:
			names.append(get_wheel_label(i).replace("轮", ""))
	return "·".join(names)


func get_wheel_world_pos(idx: int) -> Vector3:
	if is_motorcycle():
		var b_idx: int = clampi(idx, 0, 1)
		if _bike_skel != null and is_instance_valid(_bike_skel):
			var bone_id: int = _bike_wf_bone if b_idx == 0 else _bike_wr_bone
			if bone_id >= 0:
				return _bike_skel.global_transform * _bike_skel.get_bone_global_pose(bone_id).origin
		if b_idx < _bike_wheel_locals.size():
			if visual_root != null and is_instance_valid(visual_root):
				return visual_root.to_global(_bike_wheel_locals[b_idx])
			return to_global(_bike_wheel_locals[b_idx])
		var cfg_b: Vector3 = ARCHETYPES[vehicle_type]["size"]
		return to_global(Vector3(0.0, _vehicle_wheel_r, (-0.34 if b_idx == 0 else 0.34) * cfg_b.z))
	if idx >= 0 and idx < wheel_meshes.size() and wheel_meshes[idx] != null and is_instance_valid(wheel_meshes[idx]):
		return wheel_meshes[idx].global_position
	var cfg_sz: Vector3 = ARCHETYPES[vehicle_type]["size"]
	var wx: float = cfg_sz.x * 0.46 * (-1.0 if idx % 2 == 0 else 1.0)
	var wz: float = cfg_sz.z * 0.31 * (-1.0 if idx < 2 else 1.0)
	return to_global(Vector3(wx, 0.36, wz))


func repair_all_tires() -> void:
	tire_blown = [false, false, false, false]
	if is_motorcycle() and _bike_skel != null and is_instance_valid(_bike_skel):
		if _bike_wf_bone >= 0:
			_bike_skel.set_bone_pose_scale(_bike_wf_bone, Vector3.ONE)
		if _bike_wr_bone >= 0:
			_bike_skel.set_bone_pose_scale(_bike_wr_bone, Vector3.ONE)
	for wsp: Node3D in wheel_spin_pivots:
		if wsp == null or not is_instance_valid(wsp):
			continue
		if wsp.has_meta("wheel_mi") and wsp.has_meta("tread_surf_idx"):
			var w_mi: MeshInstance3D = wsp.get_meta("wheel_mi") as MeshInstance3D
			var ts_idx: int = int(wsp.get_meta("tread_surf_idx"))
			if w_mi != null and is_instance_valid(w_mi) and ts_idx >= 0:
				w_mi.set_surface_override_material(ts_idx, null)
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
	var wc: int = get_wheel_count()
	if wc <= 0:
		return
	var is_bike_r: bool = is_motorcycle()
	var offsets: Array[Vector3] = []
	if is_bike_r:
		if _bike_wheel_locals.size() >= 2:
			offsets.append(Vector3(0.0, 0.04, _bike_wheel_locals[0].z + 0.06))
			offsets.append(Vector3(0.0, 0.04, _bike_wheel_locals[1].z + 0.06))
		else:
			offsets.append(Vector3(0.0, 0.04, -sz.z * 0.34 + 0.06))
			offsets.append(Vector3(0.0, 0.04, sz.z * 0.34 + 0.06))
	elif wheel_rest_positions.size() >= 4:
		for wi: int in range(4):
			var rp: Vector3 = wheel_rest_positions[wi]
			offsets.append(Vector3(rp.x, 0.05, rp.z + 0.06))
	else:
		var wx: float = sz.x * 0.44
		var wz_f: float = -sz.z * 0.31 + 0.06
		var wz_r: float = sz.z * 0.31 + 0.06
		offsets = [
			Vector3(-wx, 0.05, wz_f),
			Vector3(wx, 0.05, wz_f),
			Vector3(-wx, 0.05, wz_r),
			Vector3(wx, 0.05, wz_r),
		]

	if _rim_spark_cyl_mesh == null:
		var spark_mat := StandardMaterial3D.new()
		spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		spark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		spark_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		spark_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		spark_mat.vertex_color_use_as_albedo = true
		_rim_spark_cyl_mesh = CylinderMesh.new()
		_rim_spark_cyl_mesh.top_radius = 0.0025
		_rim_spark_cyl_mesh.bottom_radius = 0.009
		_rim_spark_cyl_mesh.height = 0.14
		_rim_spark_cyl_mesh.radial_segments = 5
		_rim_spark_cyl_mesh.rings = 1
		_rim_spark_cyl_mesh.material = spark_mat
	if _rim_spark_ramp == null:
		_rim_spark_ramp = Gradient.new()
		_rim_spark_ramp.offsets = PackedFloat32Array([0.0, 0.35, 0.75, 1.0])
		_rim_spark_ramp.colors = PackedColorArray([
			Color(1.0, 0.86, 0.38, 0.92),
			Color(1.0, 0.56, 0.12, 0.82),
			Color(0.96, 0.28, 0.04, 0.46),
			Color(0.84, 0.12, 0.02, 0.0),
		])
	var spark_needle: CylinderMesh = _rim_spark_cyl_mesh
	var spark_ramp: Gradient = _rim_spark_ramp

	for idx: int in range(offsets.size()):
		var cp := CPUParticles3D.new()
		cp.name = "RimSpark_%d" % idx
		cp.position = offsets[idx]
		cp.emitting = false
		cp.amount = 18
		cp.lifetime = 0.19
		cp.local_coords = false
		cp.particle_flag_align_y = true
		cp.mesh = spark_needle
		cp.color_ramp = spark_ramp
		cp.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		cp.emission_sphere_radius = 0.025
		var side_sign: float = 0.0 if is_bike_r else (-1.0 if (idx % 2 == 0) else 1.0)
		cp.direction = Vector3(side_sign * 0.14, 0.18, 1.0).normalized()
		cp.spread = 15.0
		cp.gravity = Vector3(0.0, -16.5, 0.0)
		cp.initial_velocity_min = 3.2
		cp.initial_velocity_max = 7.4
		cp.damping_min = 2.0
		cp.damping_max = 3.8
		cp.scale_amount_min = 0.45
		cp.scale_amount_max = 0.95
		cp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(cp)
		rim_spark_emitters.append(cp)


func _update_rim_sparks(_delta: float) -> void:
	if rim_spark_emitters.is_empty():
		return
	var wc: int = get_wheel_count()
	var abs_spd: float = absf(current_speed)
	var is_player_veh: bool = (driver_player != null and is_instance_valid(driver_player))
	var near_cam: bool = is_player_veh
	if not near_cam and GameState.player != null and is_instance_valid(GameState.player):
		near_cam = global_position.distance_squared_to(GameState.player.global_position) < 72.0 * 72.0

	var any_sparking: bool = false
	var rev_sign: float = 1.0 if current_speed >= -0.2 else -1.0
	var is_bike_u: bool = is_motorcycle()
	var burnout_spin: bool = (absf(_last_throttle_cmd) > 0.65 and is_braking)

	for idx: int in range(mini(rim_spark_emitters.size(), wc)):
		var cp: CPUParticles3D = rim_spark_emitters[idx]
		if cp == null or not is_instance_valid(cp):
			continue
		var is_driven_w: bool = (idx == 1) if is_bike_u else (
			true if drive_type == "4" else ((idx < 2) if drive_type == "F" else (idx >= 2))
		)
		var wheel_sliding: bool = (abs_spd > 4.8) or (burnout_spin and is_driven_w)
		var active_rim: bool = (
			tire_blown[idx]
			and not is_destroyed
			and not is_submerged
			and is_on_floor()
			and near_cam
			and wheel_sliding
		)
		cp.emitting = active_rim
		if active_rim:
			any_sparking = true
			if is_bike_u:
				var w_loc: Vector3 = to_local(get_wheel_world_pos(idx))
				cp.position = Vector3(w_loc.x, 0.04, w_loc.z + 0.05 * rev_sign)
			var side_sign: float = 0.0 if is_bike_u else (-1.0 if (idx % 2 == 0) else 1.0)
			cp.direction = Vector3(side_sign * 0.16, 0.16, rev_sign).normalized()
			var base_v: float = clampf(maxf(abs_spd, 6.0) * 0.42, 3.0, 11.5)
			cp.initial_velocity_min = base_v * 0.65
			cp.initial_velocity_max = base_v * 1.15
			cp.scale_amount_max = lerpf(0.60, 1.05, clampf(abs_spd / 28.0, 0.0, 1.0))

	if any_sparking:
		AudioManager.play_rim_grind_3d(global_position, lerpf(0.90, 1.22, clampf(abs_spd / 32.0, 0.0, 1.0)), 34.0)


func blow_tire(idx: int, attacker: Node = null, _from_spike_strip: bool = false) -> bool:
	var wc: int = get_wheel_count()
	if domain != "land" or is_destroyed or idx < 0 or idx >= wc or tire_blown[idx]:
		return false
	tire_blown[idx] = true
	if attacker == GameState.player or _from_spike_strip or driver_player != null:
		GameState.tires_popped += 1
	if is_motorcycle() and _bike_skel != null and is_instance_valid(_bike_skel):
		var b_id: int = _bike_wf_bone if idx == 0 else _bike_wr_bone
		if b_id >= 0:
			_bike_skel.set_bone_pose_scale(b_id, Vector3(0.92, 0.84, 0.84))
	if idx < wheel_spin_pivots.size() and wheel_spin_pivots[idx] != null and is_instance_valid(wheel_spin_pivots[idx]):
		var wsp_b: Node3D = wheel_spin_pivots[idx]
		if wsp_b.has_meta("wheel_mi") and wsp_b.has_meta("tread_surf_idx"):
			var w_mi_b: MeshInstance3D = wsp_b.get_meta("wheel_mi") as MeshInstance3D
			var ts_idx_b: int = int(wsp_b.get_meta("tread_surf_idx"))
			if w_mi_b != null and is_instance_valid(w_mi_b) and ts_idx_b >= 0:
				w_mi_b.set_surface_override_material(ts_idx_b, CarMeshBuilder.get_transparent_tread_mat())
	if idx < wheel_meshes.size() and wheel_meshes[idx] != null and is_instance_valid(wheel_meshes[idx]):
		var w_node: MeshInstance3D = wheel_meshes[idx]
		var tr: Node3D = w_node.get_node_or_null("TireRubber") as Node3D
		if tr != null:
			tr.visible = false
		var ts: Node3D = w_node.get_node_or_null("TireShred") as Node3D
		if ts != null:
			ts.visible = true

	var w_pos: Vector3 = get_wheel_world_pos(idx)
	AudioManager.play_sfx_3d("tire_pop", w_pos, -2.6, randf_range(0.94, 1.10), 44.0, 8.0)
	_spawn_puff(w_pos, Color(0.86, 0.88, 0.92, 0.52), 0.62)

	_landing_jounce = minf(_landing_jounce, -0.065)
	if not is_motorcycle() and absf(current_speed) > 7.5:
		var side_s: float = -1.0 if (idx % 2 == 0) else 1.0
		var kick_lat: float = side_s * clampf(absf(current_speed) * 0.20, 1.8, 6.2)
		velocity += global_transform.basis.x.normalized() * kick_lat
		rotation.y -= side_s * clampf(absf(current_speed) * 0.0035, 0.025, 0.11)

	if driver_player != null and is_instance_valid(driver_player):
		if driver_player.has_method("add_camera_shake"):
			driver_player.call("add_camera_shake", 0.16)
	elif attacker == GameState.player:
		GameState.notify_hit(false)
		if vehicle_type == "vcpd_cruiser" or is_police:
			GameState.evaluate_crime("shoot_police", global_position)
	return true


func try_puncture_wheel_near(hit_pos: Vector3, seg_start: Vector3 = Vector3.INF, attacker: Node = null) -> int:
	var wc: int = get_wheel_count()
	if wc <= 0 or is_destroyed:
		return -1
	var hit_r: float = clampf(_vehicle_wheel_r * 1.18, 0.30, 0.54)
	var seg_r: float = clampf(_vehicle_wheel_r * 0.98, 0.24, 0.44)
	var best_idx: int = -1
	var best_score: float = 0.72
	for i: int in range(wc):
		if tire_blown[i]:
			continue
		var wp: Vector3 = get_wheel_world_pos(i)
		var d_hit: float = wp.distance_to(hit_pos)
		var d_seg: float = 999.0
		if seg_start != Vector3.INF:
			var closest_pt: Vector3 = Geometry3D.get_closest_point_to_segment(wp, seg_start, hit_pos)
			d_seg = closest_pt.distance_to(wp)
		var score: float = minf(d_hit, d_seg + d_hit * 0.25)
		if (d_hit <= hit_r or (d_seg <= seg_r and d_hit <= 1.25)) and score < best_score:
			best_score = score
			best_idx = i
	if best_idx >= 0:
		blow_tire(best_idx, attacker, false)
	return best_idx


func apply_extra_variant(extra_idx: int) -> void:
	set_meta("extra_variant_idx", extra_idx)
	if _damage_skel == null or not _damage_rig.has("extra_bones"):
		return
	var ebones: PackedInt32Array = _damage_rig["extra_bones"] as PackedInt32Array
	if ebones.is_empty():
		return
	var use_idx: int = clampi(extra_idx, -1, ebones.size() - 1)
	_damage_rig["chosen_extra_idx"] = use_idx
	for ei: int in range(ebones.size()):
		_damage_skel.set_bone_pose_scale(ebones[ei], Vector3.ONE if ei == use_idx else CarMeshBuilder.HIDDEN_PART_BONE_SCALE)


func set_paint_color(new_col: Color, new_col_2: Color = Color(-1.0, -1.0, -1.0, -1.0)) -> void:
	paint_color = new_col
	if new_col_2.r >= 0.0:
		paint_color_2 = new_col_2
		if secondary_paint_mat != null:
			secondary_paint_mat.albedo_color = new_col_2
		for pm2: StandardMaterial3D in glb_paint2_mats:
			if pm2 != null:
				pm2.albedo_color = new_col_2
	if body_paint_mat != null:
		body_paint_mat.albedo_color = new_col
	for pm: StandardMaterial3D in glb_paint_mats:
		if pm != null:
			pm.albedo_color = new_col
	for entry: Dictionary in glb_all_mats:
		if bool(entry.get("is_paint", false)):
			entry["base_col"] = new_col


static func _get_sea_paths() -> Dictionary:
	if _sea_paths_cache.is_empty():
		var raw_sp: String = FileAccess.get_file_as_string("res://scripts/data/vc_sea_paths.json")
		if raw_sp != "":
			var parsed_sp: Variant = JSON.parse_string(raw_sp)
			if parsed_sp is Dictionary:
				_sea_paths_cache = parsed_sp as Dictionary
	return _sea_paths_cache


func _compute_marine_ai(delta: float) -> Vector2:
	if _turn_cooldown > 0.0:
		_turn_cooldown -= delta
	var fwd := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
	var right := Vector3(cos(rotation.y), 0.0, -sin(rotation.y))
	var sp_data: Dictionary = _get_sea_paths()
	var loop_pts: Array = sp_data.get("spath0_loop", []) as Array
	var segs: Array = sp_data.get("boat_segments", []) as Array
	if _marine_path_idx == -99 and (not loop_pts.is_empty() or not segs.is_empty()):
		var best_d2: float = INF
		var best_pidx: int = -1
		var best_widx: int = 0
		for li: int in range(loop_pts.size()):
			var lp: Array = loop_pts[li] as Array
			if lp.size() >= 3:
				var d2_l: float = Vector2(global_position.x - float(lp[0]), global_position.z - float(lp[2])).length_squared()
				if d2_l < best_d2:
					best_d2 = d2_l
					best_pidx = -1
					best_widx = li
		for si: int in range(segs.size()):
			var seg_a: Array = segs[si] as Array
			if seg_a.size() < 3:
				continue
			for wi: int in range(seg_a.size()):
				var wp_a: Array = seg_a[wi] as Array
				if wp_a.size() >= 3:
					var d2_s: float = Vector2(global_position.x - float(wp_a[0]), global_position.z - float(wp_a[2])).length_squared()
					if d2_s < best_d2:
						best_d2 = d2_s
						best_pidx = si
						best_widx = wi
		_marine_path_idx = best_pidx
		_marine_wp_idx = best_widx
		_marine_dir = 1 if randf() < 0.5 else -1

	var steer_cmd: float = 0.0
	var active_poly: Array = loop_pts if _marine_path_idx == -1 else (segs[_marine_path_idx] as Array if (_marine_path_idx >= 0 and _marine_path_idx < segs.size()) else [])
	if active_poly.size() >= 2:
		_marine_wp_idx = clampi(_marine_wp_idx, 0, active_poly.size() - 1)
		var cur_a: Array = active_poly[_marine_wp_idx] as Array
		var wp_v := Vector3(float(cur_a[0]), 0.0, float(cur_a[2]))
		var to_wp := Vector3(wp_v.x - global_position.x, 0.0, wp_v.z - global_position.z)
		if to_wp.length() < 18.0:
			var nxt_i: int = _marine_wp_idx + _marine_dir
			if _marine_path_idx == -1:
				_marine_wp_idx = posmod(nxt_i, active_poly.size())
			else:
				if nxt_i >= active_poly.size() or nxt_i < 0:
					_marine_dir = -_marine_dir
					nxt_i = clampi(_marine_wp_idx + _marine_dir, 0, active_poly.size() - 1)
				_marine_wp_idx = nxt_i
			cur_a = active_poly[_marine_wp_idx] as Array
			wp_v = Vector3(float(cur_a[0]), 0.0, float(cur_a[2]))
			to_wp = Vector3(wp_v.x - global_position.x, 0.0, wp_v.z - global_position.z)
		if to_wp.length_squared() > 0.25:
			steer_cmd = clampf(-right.dot(to_wp.normalized()) * 2.1, -1.0, 1.0)

	var probe_pt: Vector3 = global_position + fwd * 18.0
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var gq := PhysicsRayQueryParameters3D.create(Vector3(probe_pt.x, 1.3, probe_pt.z), Vector3(probe_pt.x, -2.0, probe_pt.z), 1)
	var rhit: Dictionary = space.intersect_ray(gq)
	var hit_land: bool = (not rhit.is_empty() and float(rhit["position"].y) > -0.35) or not GameState.is_water_xz(probe_pt.x, probe_pt.z)
	if hit_land or absf(global_position.z) > 1880.0 or absf(global_position.x) > 1950.0:
		if _turn_cooldown <= 0.0:
			_marine_dir = -_marine_dir
			rotation.y += PI * (0.65 + randf() * 0.45)
			_turn_cooldown = 3.2
	var target_spd: float = 14.5 if vehicle_type in ["squalo", "jetmax", "speeder"] else 10.5
	return Vector2(clampf((target_spd - current_speed) * 0.16, -0.3, 0.52), steer_cmd)


func _compute_police_marine_ai(delta: float = 0.016) -> Vector2:
	if GameState.player == null or not is_instance_valid(GameState.player) or GameState.wanted_level <= 0:
		ai_mode = "MARINE_CRUISE"
		return Vector2(0.35, 0.0)
	var p_pos: Vector3 = GameState.player.global_position
	var to_p: Vector3 = p_pos - global_position
	to_p.y = 0.0
	var dist: float = to_p.length()
	var fwd := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
	var right := Vector3(cos(rotation.y), 0.0, -sin(rotation.y))
	_marine_burst_cd -= delta
	if GameState.wanted_level >= 2 and _marine_burst_cd <= 0.0 and dist < 74.0:
		var bow_muzzle: Vector3 = global_position + fwd * 2.8 + Vector3(0.0, 1.35, 0.0)
		if GameState.has_clear_world_los(bow_muzzle, p_pos + Vector3(0.0, 1.0, 0.0)):
			_marine_burst_cd = randf_range(0.55, 1.05)
			_fire_police_heli_burst(p_pos + Vector3(0.0, 0.85, 0.0))
	if dist < 13.0:
		return Vector2(-0.25, clampf(-right.dot(to_p.normalized() if dist > 0.1 else fwd) * 1.8, -1.0, 1.0))
	var probe_pt: Vector3 = global_position + fwd * 16.0
	if not GameState.is_water_xz(probe_pt.x, probe_pt.z):
		return Vector2(-0.4, 0.85)
	var dir: Vector3 = to_p.normalized()
	var steer_cmd: float = clampf(-right.dot(dir) * 2.2, -1.0, 1.0)
	return Vector2(0.88 if fwd.dot(dir) > -0.15 else -0.45, steer_cmd)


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
			int(snapped["lane_idx"]),
			int(snapped.get("opp_lanes", 1))
		)

	var p_cur: Vector3 = vc_world.get_car_node_pos(_vc_nav_cur)
	var p_nxt: Vector3 = vc_world.get_car_node_pos(_vc_nav_next)
	var flat_here := Vector3(global_position.x, 0.0, global_position.z)
	var pre_closest: Vector3 = Geometry3D.get_closest_point_to_segment(
		flat_here,
		Vector3(p_cur.x, 0.0, p_cur.z),
		Vector3(p_nxt.x, 0.0, p_nxt.z)
	)
	var max_drift: float = 18.0 + _vc_nav_median + float(_vc_nav_lanes) * 3.85
	if pre_closest.distance_to(flat_here) > max_drift:
		var resnapped: Dictionary = vc_world.snap_vehicle_to_car_graph(global_position, fwd)
		if not resnapped.is_empty():
			bind_vc_road_link(
				int(resnapped["cur_id"]),
				int(resnapped["next_id"]),
				int(resnapped["lanes"]),
				float(resnapped["median"]),
				int(resnapped["cross"]),
				int(resnapped["lane_idx"]),
				int(resnapped.get("opp_lanes", 1))
			)
			p_cur = vc_world.get_car_node_pos(_vc_nav_cur)
			p_nxt = vc_world.get_car_node_pos(_vc_nav_next)

	var target_lane_pt: Vector3 = vc_world.compute_lane_world_pos(p_nxt, p_nxt + (p_nxt - p_cur), _vc_nav_lane_idx, _vc_nav_lanes, _vc_nav_median, _vc_nav_opp_lanes)
	var to_target := Vector3(target_lane_pt.x - global_position.x, 0.0, target_lane_pt.z - global_position.z)
	var dist_to_nxt: float = to_target.length()

	# 驶近或越过当前路网目标节点时，无缝切换至下一段道路连接（含路口转向）
	var seg_vec := Vector3(p_nxt.x - p_cur.x, 0.0, p_nxt.z - p_cur.z)
	var passed_node: bool = false
	if seg_vec.length_squared() > 0.25:
		passed_node = Vector3(global_position.x - p_nxt.x, 0.0, global_position.z - p_nxt.z).dot(seg_vec.normalized()) > -1.5
	if dist_to_nxt < 9.5 or passed_node:
		var nxt_info: Dictionary = vc_world.pick_next_car_link(_vc_nav_next, _vc_nav_cur, _vc_nav_lane_idx)
		if not nxt_info.is_empty():
			bind_vc_road_link(
				_vc_nav_next,
				int(nxt_info["next_id"]),
				int(nxt_info["lanes"]),
				float(nxt_info["median"]),
				int(nxt_info["cross"]),
				int(nxt_info["lane_idx"]),
				int(nxt_info.get("opp_lanes", 1))
			)
			p_cur = vc_world.get_car_node_pos(_vc_nav_cur)
			p_nxt = vc_world.get_car_node_pos(_vc_nav_next)
			seg_vec = Vector3(p_nxt.x - p_cur.x, 0.0, p_nxt.z - p_cur.z)

	var closest_on_center: Vector3 = Geometry3D.get_closest_point_to_segment(
		flat_here,
		Vector3(p_cur.x, 0.0, p_cur.z),
		Vector3(p_nxt.x, 0.0, p_nxt.z)
	)
	var seg_dir: Vector3 = seg_vec.normalized() if seg_vec.length_squared() > 0.01 else fwd
	var rem_on_seg: float = maxf(0.0, Vector3(p_nxt.x - closest_on_center.x, 0.0, p_nxt.z - closest_on_center.z).dot(seg_dir))
	var look_dist: float = clampf(6.0 + absf(current_speed) * 0.52, 6.5, 14.0)
	var look_center: Vector3 = closest_on_center + seg_dir * minf(rem_on_seg, look_dist)
	var aim_pt: Vector3 = vc_world.compute_lane_world_pos(look_center, look_center + seg_dir, _vc_nav_lane_idx, _vc_nav_lanes, _vc_nav_median, _vc_nav_opp_lanes)

	# 鸣笛应急车辆逼近时靠右慢行礼让
	var yielding_siren: bool = false
	if not is_police and ai_mode == "TRAFFIC":
		for pv_raw: Variant in GameState.get_cached_vehicles():
			if not is_instance_valid(pv_raw):
				continue
			var pv_c: VehicleActor = pv_raw as VehicleActor
			if pv_c != null and pv_c != self and is_instance_valid(pv_c) and pv_c.is_siren_active():
				var d_cop: float = global_position.distance_to(pv_c.global_position)
				if d_cop < 28.0:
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

	var panic_mode: bool = (ai_mode == "TRAFFIC_PANIC") or GameState.mad_drivers_cheat
	var road_spd: float = vc_world.get_car_node_speed_limit(_vc_nav_next) * (1.42 if GameState.mad_drivers_cheat else 1.0)
	var turn_sharpness: float = absf(steer_cmd)
	var straight_cap: float = (26.0 if GameState.mad_drivers_cheat else 20.5) if panic_mode else road_spd
	var corner_cap: float = 10.5 if panic_mode else 7.8
	var max_allowed_spd: float = 5.0 if (yielding_siren and not panic_mode) else lerpf(straight_cap, corner_cap, clampf(turn_sharpness * 1.25, 0.0, 1.0))

	if _blocked_horn_cd > 0.0:
		_blocked_horn_cd = maxf(0.0, _blocked_horn_cd - delta)

	# 前向三束避障雷达：识别前车排队、行人过街与墙体刮擦（按车体实例分帧轮询，保持 50ms 敏捷响应同时节省 66% 物理射线开销）
	var do_ray_scan: bool = (not _ai_obs_ready) or (((Engine.get_physics_frames() + absi(get_instance_id())) % 3) == 0)
	if do_ray_scan:
		_ai_obs_ready = true
		_ai_obs_dist = 999.0
		_ai_wall_close = false
		_ai_obs_queued_traffic = false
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
						if d_hit < _ai_obs_dist:
							_ai_obs_dist = d_hit
							_ai_obs_queued_traffic = false
				elif d_hit < _ai_obs_dist:
					_ai_obs_dist = d_hit
					if col_obj is VehicleActor:
						var front_v: VehicleActor = col_obj as VehicleActor
						_ai_obs_queued_traffic = (
							front_v.has_ai_driver
							and front_v.driver_player == null
							and front_v.ai_mode == "TRAFFIC"
							and not front_v.is_destroyed
							and not front_v.is_on_fire
						)
					else:
						_ai_obs_queued_traffic = false
	var min_obs_dist: float = _ai_obs_dist
	var hit_wall_close: bool = _ai_wall_close
	var stopped_for_red_light: bool = false
	if not panic_mode and not is_police and ai_mode == "TRAFFIC" and vc_world != null and vc_world.has_method("get_red_light_stop_distance"):
		var rl_dist: float = vc_world.get_red_light_stop_distance(global_position, fwd)
		if rl_dist >= 0.0 and rl_dist < min_obs_dist:
			min_obs_dist = rl_dist
			stopped_for_red_light = true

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
			if (_ai_obs_queued_traffic or stopped_for_red_light) and not panic_mode:
				_blocked_horn_timer = 0.0
				is_braking = true
				return Vector2(-1.0 if current_speed > 0.08 else 0.0, steer_cmd * 0.25)
			var player_wasted_now: bool = (GameState.player != null and is_instance_valid(GameState.player) and bool(GameState.player.get("is_wasted")))
			_blocked_horn_timer += delta
			if not player_wasted_now and _blocked_horn_timer >= 2.2 and _blocked_horn_cd <= 0.0:
				_blocked_horn_cd = 4.5
				AudioManager.play_vehicle_horn_3d(vehicle_type, global_position, -8.5, 50.0)
			if not player_wasted_now and _blocked_horn_timer >= 4.0:
				if _vc_nav_lanes > 1:
					_vc_nav_lane_idx = (_vc_nav_lane_idx + 1) % _vc_nav_lanes
					_blocked_horn_timer = 1.0
					var shift_pt: Vector3 = vc_world.compute_lane_world_pos(look_center, look_center + seg_dir, _vc_nav_lane_idx, _vc_nav_lanes, _vc_nav_median, _vc_nav_opp_lanes)
					var shift_v := Vector3(shift_pt.x - global_position.x, 0.0, shift_pt.z - global_position.z)
					var shift_st: float = clampf(-right.dot(shift_v.normalized()) * 2.1, -0.58, 0.58) if shift_v.length_squared() > 0.05 else steer_cmd
					return Vector2(0.32, shift_st)
				elif not _ai_obs_queued_traffic and _blocked_horn_timer >= 5.5:
					var pass_s: float = -1.0 if (_vc_nav_opp_lanes > 0) else (1.0 if (get_instance_id() % 2 == 0) else -1.0)
					var pass_dir: Vector3 = (fwd + right * (0.34 * pass_s)).normalized()
					var pq := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 0.75, 0.0), global_position + Vector3(0.0, 0.75, 0.0) + pass_dir * 8.5, 1 | 4)
					pq.exclude = [get_rid()]
					if space.intersect_ray(pq).is_empty():
						return Vector2(0.24, -0.44 * pass_s)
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

	if GameState.city_root is ViceCityWorld:
		return _compute_vc_real_traffic_ai(delta, fwd, right, space)
	return Vector2.ZERO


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

	# 2. 中远距离或无同层直视通道时沿道路拓扑高速追击，近距直视时切入拦截预测与 PIT 别尾
	var vc_world_pol: ViceCityWorld = GameState.city_root as ViceCityWorld if GameState.use_real_vc_world else null
	var same_level_pol: bool = absf(target_pos.y - global_position.y) < 3.2
	var direct_engage: bool = same_level_pol and in_sight and dist < 34.0 and GameState.has_clear_world_los(global_position + Vector3(0.0, 1.1, 0.0), target_pos + Vector3(0.0, 1.0, 0.0))
	var using_road_pursuit: bool = (vc_world_pol != null and not direct_engage)
	var aim_world: Vector3 = target_pos
	if using_road_pursuit:
		if _vc_nav_cur < 0 or _vc_nav_next < 0:
			var snap_p: Dictionary = vc_world_pol.snap_vehicle_to_car_graph(global_position, fwd, true)
			if not snap_p.is_empty():
				bind_vc_road_link(
					int(snap_p["cur_id"]),
					int(snap_p["next_id"]),
					int(snap_p["lanes"]),
					float(snap_p["median"]),
					int(snap_p["cross"]),
					int(snap_p["lane_idx"]),
					int(snap_p.get("opp_lanes", 1))
				)
		if _vc_nav_cur >= 0 and _vc_nav_next >= 0:
			var cp_cur: Vector3 = vc_world_pol.get_car_node_pos(_vc_nav_cur)
			var cp_nxt: Vector3 = vc_world_pol.get_car_node_pos(_vc_nav_next)
			var cop_flat := Vector3(global_position.x, 0.0, global_position.z)
			var cop_closest: Vector3 = Geometry3D.get_closest_point_to_segment(
				cop_flat,
				Vector3(cp_cur.x, 0.0, cp_cur.z),
				Vector3(cp_nxt.x, 0.0, cp_nxt.z)
			)
			if cop_closest.distance_to(cop_flat) > 22.0 + _vc_nav_median + float(_vc_nav_lanes) * 3.85:
				var resnap_p: Dictionary = vc_world_pol.snap_vehicle_to_car_graph(global_position, fwd, true)
				if not resnap_p.is_empty():
					bind_vc_road_link(
						int(resnap_p["cur_id"]),
						int(resnap_p["next_id"]),
						int(resnap_p["lanes"]),
						float(resnap_p["median"]),
						int(resnap_p["cross"]),
						int(resnap_p["lane_idx"]),
						int(resnap_p.get("opp_lanes", 1))
					)
					cp_cur = vc_world_pol.get_car_node_pos(_vc_nav_cur)
					cp_nxt = vc_world_pol.get_car_node_pos(_vc_nav_next)
			var cop_seg := Vector3(cp_nxt.x - cp_cur.x, 0.0, cp_nxt.z - cp_cur.z)
			var cop_lane_end: Vector3 = vc_world_pol.compute_lane_world_pos(cp_nxt, cp_nxt + cop_seg, _vc_nav_lane_idx, _vc_nav_lanes, _vc_nav_median, _vc_nav_opp_lanes)
			var cop_dist_nxt: float = Vector2(cop_lane_end.x - global_position.x, cop_lane_end.z - global_position.z).length()
			var cop_passed: bool = cop_seg.length_squared() > 0.25 and Vector3(global_position.x - cp_nxt.x, 0.0, global_position.z - cp_nxt.z).dot(cop_seg.normalized()) > -1.5
			if cop_dist_nxt < 10.5 or cop_passed:
				var chase_lk: Dictionary = vc_world_pol.pick_next_car_link_toward(_vc_nav_next, _vc_nav_cur, target_pos, _vc_nav_lane_idx)
				if not chase_lk.is_empty():
					bind_vc_road_link(
						_vc_nav_next,
						int(chase_lk["next_id"]),
						int(chase_lk["lanes"]),
						float(chase_lk["median"]),
						int(chase_lk["cross"]),
						int(chase_lk["lane_idx"]),
						int(chase_lk.get("opp_lanes", 1))
					)
					cp_cur = vc_world_pol.get_car_node_pos(_vc_nav_cur)
					cp_nxt = vc_world_pol.get_car_node_pos(_vc_nav_next)
					cop_seg = Vector3(cp_nxt.x - cp_cur.x, 0.0, cp_nxt.z - cp_cur.z)
			var c_on_seg: Vector3 = Geometry3D.get_closest_point_to_segment(
				cop_flat,
				Vector3(cp_cur.x, 0.0, cp_cur.z),
				Vector3(cp_nxt.x, 0.0, cp_nxt.z)
			)
			var c_dir: Vector3 = cop_seg.normalized() if cop_seg.length_squared() > 0.01 else fwd
			var c_rem: float = maxf(0.0, Vector3(cp_nxt.x - c_on_seg.x, 0.0, cp_nxt.z - c_on_seg.z).dot(c_dir))
			var c_look: float = clampf(7.0 + absf(current_speed) * 0.52, 7.5, 15.5)
			var c_center: Vector3 = c_on_seg + c_dir * minf(c_rem, c_look)
			aim_world = vc_world_pol.compute_lane_world_pos(c_center, c_center + c_dir, _vc_nav_lane_idx, _vc_nav_lanes, _vc_nav_median, _vc_nav_opp_lanes)
	elif in_sight and player_spd > 8.5 and pv != null and is_instance_valid(pv):
		var lead_t: float = clampf(dist / 36.0, 0.15, 0.95)
		var p_fwd_v: Vector3 = p_vel_flat.normalized()
		var p_right_v := Vector3(-p_fwd_v.z, 0.0, p_fwd_v.x)
		if dist < 24.0 and GameState.wanted_level >= 2:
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
	if using_road_pursuit:
		var cop_road_max: float = lerpf(25.5 if in_sight else 17.5, 10.6, clampf(absf(steer_cmd) * 1.25, 0.0, 1.0))
		if current_speed > cop_road_max + 0.6:
			is_braking = true
			return Vector2(clampf((cop_road_max - current_speed) * 0.45, -0.95, -0.18), steer_cmd)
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
	AudioManager.play_vehicle_door_3d(vehicle_type, global_position, true, 28.0)
	if GameState.spawner == null:
		return
	var right := Vector3(global_transform.basis.x.x, 0.0, global_transform.basis.x.z).normalized()
	var fwd_d := Vector3(-global_transform.basis.z.x, 0.0, -global_transform.basis.z.z).normalized()
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var offsets: Array[Vector3] = [
		-right * 2.15 + fwd_d * 0.65,
		right * 2.15 + fwd_d * 0.65,
		-right * 2.25 - fwd_d * 1.15,
		right * 2.25 - fwd_d * 1.15,
	]
	var veh_fac: String = WorldSpawner.resolve_driver_faction_for_vehicle(vehicle_type, true)
	var unit_role: String = "police_patrol"
	match veh_fac:
		"vice_squad":
			unit_role = "vice_squad"
		"swat":
			unit_role = "swat_unit"
		"fbi":
			unit_role = "fbi"
		"army":
			unit_role = "army"
		_:
			unit_role = "police_patrol"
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
					officer._play_voice("chase")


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


func get_two_wheel_tilt_rad() -> float:
	if domain != "land" or is_motorcycle() or is_tank():
		return 0.0
	var vis_z: float = absf(visual_root.rotation.z) if visual_root != null else 0.0
	return maxf(vis_z, absf(_rollover_angle))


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
	if _has_skel_damage_rig and _damage_skel != null and is_instance_valid(_damage_skel):
		_animate_skeletal_damage_panels(delta)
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


func is_low_chassis() -> bool:
	return domain == "land" and not is_motorcycle() and VehicleCatalog.has_handling_flag(vehicle_type, VehicleCatalog.FLAG_IS_LOW)


func is_convertible_open_top() -> bool:
	if domain != "land" or is_motorcycle():
		return false
	if VehicleCatalog.has_handling_flag(vehicle_type, VehicleCatalog.FLAG_IS_VAN | VehicleCatalog.FLAG_IS_BUS):
		return false
	return VehicleCatalog.has_handling_flag(vehicle_type, VehicleCatalog.FLAG_HAS_NO_ROOF)


func is_bike_fallen() -> bool:
	if not is_motorcycle():
		return false
	if absf(_rollover_angle) > 0.72:
		return true
	return (not has_ai_driver and driver_player == null and visual_root != null and is_instance_valid(visual_root) and absf(visual_root.rotation.z) > 0.58)


func get_rollover_abs_angle() -> float:
	return absf(_rollover_angle)


func get_anim_vehicle_class() -> String:
	if domain == "water":
		return "boat"
	if domain == "air":
		return "heli" if VehicleCatalog.has_handling_flag(vehicle_type, VehicleCatalog.FLAG_IS_HELI) else "plane"
	var vc: String = visual_class
	if vc == "":
		vc = String(VehicleCatalog.get_spec(vehicle_type).get("visual_class", ""))
	if is_motorcycle():
		if vehicle_type == "sanchez" or vc == "dirt_bike":
			return "biked"
		if vehicle_type in ["freeway", "angel"] or vc == "chopper_bike":
			return "bikeh"
		if vehicle_type in ["faggio", "pizza_boy"] or vc in ["scooter", "pizza_scooter"]:
			return "bikev"
		return "bikes"
	if VehicleCatalog.has_handling_flag(vehicle_type, VehicleCatalog.FLAG_IS_BUS) or vehicle_type in ["bus", "coach"]:
		return "coach"
	if VehicleCatalog.has_handling_flag(vehicle_type, VehicleCatalog.FLAG_IS_VAN):
		return "van"
	if VehicleCatalog.has_handling_flag(vehicle_type, VehicleCatalog.FLAG_IS_LOW):
		return "low"
	return "car"


func is_tank() -> bool:
	return vehicle_type == "rhino_tank"


func is_firetruck() -> bool:
	return vehicle_type == "fire_truck" or visual_class == "firetruck"


func is_ambulance() -> bool:
	return vehicle_type == "ambulance" or visual_class == "ambulance"


func is_taxi_vehicle() -> bool:
	return visual_class == "taxi" or vehicle_type in ["taxi", "cabbie", "kaufman_cab", "zebra", "zebra_cab"]


func has_no_music_radio() -> bool:
	return vehicle_type in [
		"police", "enforcer", "swat_van",
		"fbi_rancher", "fbi_washington", "ambulance", "fire_truck",
		"barracks_ol", "rhino_tank", "police_maverick", "chopper",
		"hunter", "predator", "coastguard",
	]


func is_siren_active() -> bool:
	if is_destroyed or is_submerged or not has_siren:
		return false
	if ai_mode in ["POLICE_PURSUIT", "POLICE_ROADBLOCK", "POLICE_HELI", "POLICE_MARINE", "AMBULANCE_DISPATCH", "FIRE_DISPATCH"]:
		return true
	return driver_player != null and is_instance_valid(driver_player) and player_siren_active


func _handle_player_horn_input(delta: float) -> void:
	var horn_down: bool = Input.is_action_pressed("horn")
	var can_taxi_boost: bool = is_taxi_vehicle() and (bool(GameState.taxi_boost_unlocked) or bool(GameState.taxi_boost_jump_unlocked))
	if has_siren:
		if horn_down:
			if not _horn_was_down:
				_horn_hold_sec = 0.0
				_horn_airhorn_played = false
			_horn_hold_sec += delta
			if _horn_hold_sec >= 0.24 and not _horn_airhorn_played:
				_horn_airhorn_played = true
				AudioManager.play_vehicle_horn(vehicle_type, -4.0)
				GameState.broadcast_car_horn(global_position, -global_transform.basis.z, self)
		elif _horn_was_down:
			if _horn_hold_sec < 0.24:
				player_siren_active = not player_siren_active
				AudioManager.play_sfx("horn", -8.0, 1.32 if player_siren_active else 0.92)
				if player_siren_active:
					GameState.broadcast_car_horn(global_position, -global_transform.basis.z, self)
			_horn_hold_sec = 0.0
			_horn_airhorn_played = false
		_horn_was_down = horn_down
	else:
		_horn_was_down = horn_down
		if Input.is_action_just_pressed("horn"):
			if vehicle_type == "mr_whoopee":
				toggle_mr_whoopee_jingle()
				return
			if domain == "water":
				AudioManager.play_sfx("horn", -4.0, 0.62 if vehicle_type in ["marquis", "rio"] else 0.85)
			elif vehicle_type == "voodoo":
				_trigger_voodoo_hydraulics()
			else:
				AudioManager.play_vehicle_horn(vehicle_type, -4.5)
				GameState.broadcast_car_horn(global_position, -global_transform.basis.z, self)
			if domain == "land" and (GameState.grip_cheat or can_taxi_boost) and (is_on_floor() or (GameState.amphibious_cheat and global_position.y <= -0.10)) and _grip_hop_cd <= 0.0:
				_grip_hop_cd = 0.48
				floor_snap_length = 0.0
				velocity.y = 8.8
				if can_taxi_boost and absf(current_speed) > 1.0:
					current_speed = clampf(current_speed * 1.12, -max_speed * 1.15, max_speed * 1.15)


func _trigger_voodoo_hydraulics() -> void:
	if _hydraulics_cd > 0.0 or not is_on_floor():
		return
	_hydraulics_cd = 0.26
	_hydraulics_vel = 3.35
	var thr_now: float = Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
	var str_now: float = Input.get_action_strength("move_left") - Input.get_action_strength("move_right")
	_impact_pitch_vel = clampf(_impact_pitch_vel - thr_now * 2.1, -3.2, 3.2)
	_impact_roll_vel = clampf(_impact_roll_vel + str_now * 2.2, -3.2, 3.2)
	if absf(current_speed) < 18.0:
		floor_snap_length = 0.0
		velocity.y = maxf(velocity.y, 2.85)
	AudioManager.play_sfx_3d("stunt_land", global_position, -7.5, randf_range(1.25, 1.42), 34.0, 6.0)


func _step_hydraulics_and_alarms(delta: float) -> void:
	if _hydraulics_cd > 0.0:
		_hydraulics_cd = maxf(0.0, _hydraulics_cd - delta)
	if absf(_hydraulics_offset) > 0.0005 or absf(_hydraulics_vel) > 0.002:
		var dt_h: float = minf(delta, 0.05)
		_hydraulics_vel += (-54.0 * _hydraulics_offset - 8.2 * _hydraulics_vel) * dt_h
		_hydraulics_offset = clampf(_hydraulics_offset + _hydraulics_vel * dt_h, -0.08, 0.34)
		if absf(_hydraulics_offset) < 0.0008 and absf(_hydraulics_vel) < 0.004:
			_hydraulics_offset = 0.0
			_hydraulics_vel = 0.0
	if _alarm_timer > 0.0 and not is_destroyed and not is_submerged:
		_alarm_timer = maxf(0.0, _alarm_timer - delta)
		_hazard_timer = maxf(_hazard_timer, 0.45)
		_alarm_beep_cd -= delta
		if _alarm_beep_cd <= 0.0:
			_alarm_beep_cd = 0.42
			AudioManager.play_sfx_3d("horn", global_position, -4.8, 1.28, 62.0, 10.0)
			GameState.broadcast_car_horn(global_position, -global_transform.basis.z, self)
	if bomb_primed and bomb_countdown > 0.0 and not is_destroyed and not is_submerged:
		bomb_countdown -= delta
		_bomb_beep_cd -= delta
		if _bomb_beep_cd <= 0.0:
			_bomb_beep_cd = maxf(0.08, clampf(bomb_countdown * 0.25, 0.08, 0.50))
			AudioManager.play_sfx_3d("pickup", global_position, -7.0, 1.55, 28.0, 5.0)
		if bomb_countdown <= 0.0:
			bomb_primed = false
			bomb_armed = false
			bomb_waiting_driver_entry = false
			set_meta("car_bomb_armed", false)
			_explode(driver_player if driver_player != null else GameState.player)


func arm_ignition_bomb() -> void:
	bomb_armed = true
	bomb_primed = false
	bomb_waiting_driver_entry = false
	bomb_countdown = 0.0


func prime_timed_car_bomb() -> void:
	if not bomb_armed or bomb_primed or is_destroyed:
		return
	bomb_primed = true
	bomb_waiting_driver_entry = false
	bomb_countdown = 0.0
	AudioManager.play_sfx("pickup", -4.5, 1.35)
	GameState.show_help_message("车载点火炸弹已上膛！请下车撤离，下次有人拉开车门启动引擎即刻引爆。", 4.0)


static func _get_bus_stops() -> Array:
	if _bus_stops_cache.is_empty():
		var raw_bs: String = FileAccess.get_file_as_string("res://scripts/data/vc_bus_stops.json")
		if raw_bs != "":
			var parsed_bs: Variant = JSON.parse_string(raw_bs)
			if parsed_bs is Dictionary:
				_bus_stops_cache = (parsed_bs as Dictionary).get("stops", []) as Array
	return _bus_stops_cache


func _tick_bus_stops(delta: float) -> void:
	if _bus_stop_cd > 0.0:
		_bus_stop_cd = maxf(0.0, _bus_stop_cd - delta)
	if absf(current_speed) > 0.85 or is_destroyed or is_submerged or get_tree() == null:
		_coach_boarding_ped = null
		return
	var stops_arr: Array = _get_bus_stops()
	var near_stop_idx: int = -1
	var near_stop_pos := Vector3.ZERO
	var best_sd: float = 12.0
	for si_b: int in range(stops_arr.size()):
		var sd: Dictionary = stops_arr[si_b] as Dictionary
		var pa: Array = sd.get("pos", []) as Array
		if pa.size() >= 3:
			var sp_v := Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
			var d_s: float = Vector2(global_position.x - sp_v.x, global_position.z - sp_v.z).length()
			if d_s < best_sd:
				best_sd = d_s
				near_stop_idx = si_b
				near_stop_pos = sp_v
	if near_stop_idx < 0:
		_coach_boarding_ped = null
		return
	var door_w: Vector3 = global_position + global_transform.basis.x * 1.65 - global_transform.basis.z * 1.85
	if _bus_passenger_count > 0 and _last_alighted_stop_idx != near_stop_idx and _bus_stop_cd <= 0.0:
		_last_alighted_stop_idx = near_stop_idx
		_bus_passenger_count = maxi(0, _bus_passenger_count - 1)
		_bus_stop_cd = 1.6
		pulse_door_open(1, 0.95)
		AudioManager.play_vehicle_door_3d(vehicle_type, door_w, false, 22.0)
		var root_sc: Node = get_tree().current_scene
		var spw: WorldSpawner = root_sc.find_child("WorldSpawner", true, false) as WorldSpawner if root_sc != null else null
		if spw != null:
			var alight_ped: NpcActor = spw.spawn_npc("civ", Vector3(door_w.x, global_position.y + 0.08, door_w.z))
			if alight_ped != null:
				var walk_away: Vector3 = (near_stop_pos - door_w)
				walk_away.y = 0.0
				if walk_away.length_squared() > 0.05:
					alight_ped.rotation.y = atan2(-walk_away.x, -walk_away.z)
		return
	if _coach_boarding_ped == null or not is_instance_valid(_coach_boarding_ped) or _coach_boarding_ped.is_dead or _coach_boarding_ped.in_vehicle:
		_coach_boarding_ped = null
		if _bus_stop_cd > 0.0:
			return
		var best_pd: float = 16.5
		for n: Node in get_tree().get_nodes_in_group("npcs"):
			var ped: NpcActor = n as NpcActor
			if ped == null or not is_instance_valid(ped) or ped.is_dead or ped.in_vehicle:
				continue
			if ped.role != "civ" or ped.mission_tag != "" or ped.ai_state in ["flee", "combat", "brawl"]:
				continue
			var d_bus: float = ped.global_position.distance_to(door_w)
			if d_bus < best_pd:
				best_pd = d_bus
				_coach_boarding_ped = ped
	if _coach_boarding_ped != null and is_instance_valid(_coach_boarding_ped):
		var to_door: Vector3 = door_w - _coach_boarding_ped.global_position
		var dist_xz: float = Vector2(to_door.x, to_door.z).length()
		if dist_xz > 18.5:
			_coach_boarding_ped = null
			return
		if dist_xz > 1.55:
			var step_dir: Vector3 = Vector3(to_door.x, 0.0, to_door.z).normalized()
			_coach_boarding_ped.rotation.y = atan2(-step_dir.x, -step_dir.z)
			_coach_boarding_ped.global_position += step_dir * (1.75 * delta)
			if _coach_boarding_ped.visuals != null:
				_coach_boarding_ped.visuals.animate(delta, 1.75, false)
		elif _bus_stop_cd <= 0.0:
			_bus_stop_cd = 2.0
			_bus_passenger_count += 1
			_last_alighted_stop_idx = near_stop_idx
			pulse_door_open(1, 0.95)
			AudioManager.play_vehicle_door_3d(vehicle_type, door_w, false, 22.0)
			_coach_boarding_ped.queue_free()
			_coach_boarding_ped = null
			GameState.add_cash(5)
			GameState.show_help_message("长途巴士站乘客登车：车费 +$5（当前载客 %d 人）" % _bus_passenger_count, 2.8)


func _compute_emergency_dispatch_ai(_delta: float) -> Vector2:
	if ai_mode == "FIRE_DISPATCH":
		if dispatch_target_veh != null and is_instance_valid(dispatch_target_veh) and dispatch_target_veh.is_on_fire and not dispatch_target_veh.is_destroyed:
			dispatch_target_pos = dispatch_target_veh.global_position
		else:
			ai_mode = "TRAFFIC"
			return Vector2(0.45, 0.0)
	var to_t: Vector3 = dispatch_target_pos - global_position
	to_t.y = 0.0
	var dist_d: float = to_t.length()
	var stop_r: float = 14.0 if ai_mode == "FIRE_DISPATCH" else 8.5
	var desired_yaw: float = atan2(-to_t.x, -to_t.z) if dist_d > 0.2 else rotation.y
	var yaw_err: float = wrapf(desired_yaw - rotation.y, -PI, PI)
	var st_cmd: float = clampf(yaw_err * 1.45, -1.0, 1.0)
	if dist_d <= stop_r:
		is_braking = true
		if ai_mode == "FIRE_DISPATCH":
			if absf(yaw_err) < 0.45:
				fire_water_cannon(get_parent())
		elif ai_mode == "AMBULANCE_DISPATCH" and not _dispatch_done and absf(current_speed) < 1.2:
			_dispatch_done = true
			if GameState.spawner != null and GameState.spawner.has_method("spawn_medic_from_ambulance"):
				GameState.spawner.call("spawn_medic_from_ambulance", self, dispatch_target_pos)
			ai_mode = "TRAFFIC"
		return Vector2(-1.0 if current_speed > 0.4 else 0.0, st_cmd)
	return Vector2(0.78 if absf(yaw_err) < 0.8 else 0.38, st_cmd)


func _supports_multi_passengers() -> bool:
	if domain != "land" or is_motorcycle() or is_tank():
		return false
	return visual_class in ["sedan", "suv", "van", "taxi", "luxury", "limo", "wagon"] or vehicle_type in [
		"admiral", "washington", "sentinel", "sentinel_xs", "esperanto", "greenwood",
		"glendale", "oceanic", "perennial", "regina", "taxi", "cabbie", "kaufman_cab",
		"zebra", "stretch", "love_fist", "landstalker", "rancher", "fbi_rancher", "fbi_washington",
		"moonbeam", "pony", "rumpo", "burrito", "gang_burrito", "mesa_grande",
	]


func _pick_authentic_radio_station() -> int:
	if has_no_music_radio() or vehicle_type in ["rc_bandit", "rc_baron", "rc_raider", "rc_goblin"]:
		return 10
	if vehicle_type in ["cuban_hermes", "taxi", "cabbie", "kaufman_cab", "zebra"] and randf() < 0.65:
		return 6
	if vehicle_type in ["voodoo", "romero"] and randf() < 0.65:
		return 5 if (randi() % 2 == 0) else 1
	if vehicle_type in ["angel", "freeway", "gang_burrito", "love_fist", "sabre", "sabre_turbo", "phoenix", "stallion", "bloodring", "bloodring_b", "hotring", "hotring_a", "hotring_b", "bobcat", "walton", "trashmaster", "flatbed", "linerunner", "packer", "yankee"] and randf() < 0.62:
		return 2
	if vehicle_type in ["infernus", "cheetah", "stinger", "comet", "banshee", "deluxo", "pcj_600", "squalo", "jetmax", "speeder"] and randf() < 0.62:
		return 0 if (randi() % 2 == 0) else 3
	if vehicle_type in ["stretch", "sentinel", "sentinel_xs", "admiral", "washington", "virgo", "esperanto", "oceanic", "hermes", "idaho", "marquis", "tropic", "rio"] and randf() < 0.58:
		return 1 if (randi() % 2 == 0) else 4
	if vehicle_type in ["caddy", "perennial", "regina", "glendale", "manana", "coach", "bus", "baggage"] and randf() < 0.55:
		return 7 if (randi() % 2 == 0) else 8
	if vehicle_type in ["rancher", "landstalker", "sandking", "sanchez", "bf_injection", "mesa_grande", "patriot"] and randf() < 0.55:
		return 2 if (randi() % 2 == 0) else 7
	return randi() % 9


func _update_siren_strobe(delta: float) -> void:
	if not has_siren or siren_left_mat == null or siren_right_mat == null:
		return
	var siren_on: bool = is_siren_active()
	if siren_on:
		_siren_phase += delta * 12.0
		var left_bright: bool = sin(_siren_phase) > 0.0
		siren_left_mat.emission_energy_multiplier = 5.8 if left_bright else 0.35
		siren_right_mat.emission_energy_multiplier = 0.35 if left_bright else 5.8
		if siren_omni != null:
			siren_omni.visible = true
			siren_omni.light_color = siren_left_mat.emission if left_bright else siren_right_mat.emission
			siren_omni.light_energy = 3.6 if GameState.night_factor > 0.3 else 1.8
		if siren_coronas.size() >= 2:
			if siren_coronas[0] != null and is_instance_valid(siren_coronas[0]):
				siren_coronas[0].visible = left_bright
			if siren_coronas[1] != null and is_instance_valid(siren_coronas[1]):
				siren_coronas[1].visible = not left_bright
	else:
		siren_left_mat.emission_energy_multiplier = 0.25
		siren_right_mat.emission_energy_multiplier = 0.25
		if siren_omni != null:
			siren_omni.visible = false
		for sc: MeshInstance3D in siren_coronas:
			if sc != null and is_instance_valid(sc):
				sc.visible = false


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
	_extinguish_accum += amount * 1.4
	_fire_countdown += amount * 1.4
	if _extinguish_accum >= 4.2:
		_extinguish_accum = 0.0
		is_on_fire = false
		hp = maxf(hp, max_hp * 0.36)
		if _fire_light != null and is_instance_valid(_fire_light):
			_fire_light.queue_free()
			_fire_light = null
		if GameState.mission_manager != null and GameState.mission_manager.has_method("on_burning_occupant_extinguished"):
			GameState.mission_manager.call("on_burning_occupant_extinguished", self)


func toggle_mr_whoopee_jingle() -> void:
	mr_whoopee_jingle_active = not mr_whoopee_jingle_active
	_deal_customer_cd = 1.1
	AudioManager.update_icecream_jingle(mr_whoopee_jingle_active)
	if mr_whoopee_jingle_active:
		if GameState.active_mission_id == "":
			GameState.active_mission_counter_label = "DEALS"
			GameState.active_mission_counter_text = "%d" % GameState.ice_cream_deals_session
		GameState.show_help_message("雪糕车售卖音乐 (icecream_tune) 已开启：在街边停稳即可招揽路人上前交易，满 50 单后安全下车即可激活雪糕厂资产。", 4.0)
	else:
		if GameState.active_mission_id == "" and GameState.active_mission_counter_label == "DEALS":
			GameState.active_mission_counter_label = ""
			GameState.active_mission_counter_text = ""
		GameState.show_help_message("雪糕车售卖音乐已关闭。", 2.8)


func _tick_mr_whoopee_deals(delta: float) -> void:
	if not mr_whoopee_jingle_active:
		AudioManager.update_icecream_jingle(false)
		return
	AudioManager.update_icecream_jingle(true)
	if GameState.active_mission_id == "":
		GameState.active_mission_counter_label = "DEALS"
		GameState.active_mission_counter_text = "%d" % GameState.ice_cream_deals_session
	if absf(current_speed) > 1.8:
		return
	_deal_customer_cd -= delta
	if _deal_customer_cd > 0.0:
		return
	_deal_customer_cd = 2.0
	var best_ped: NpcActor = null
	var best_d: float = 26.0
	for n: Node in get_tree().get_nodes_in_group("npcs"):
		var ped: NpcActor = n as NpcActor
		if ped == null or not is_instance_valid(ped) or ped.is_dead or ped.in_vehicle or ped.role in ["police", "swat", "clerk"]:
			continue
		if ped.has_meta("bought_icecream"):
			continue
		var d: float = ped.global_position.distance_to(global_position)
		if d < best_d:
			best_d = d
			best_ped = ped
	if best_ped != null:
		if best_ped.role == "gang" and driver_player != null and is_instance_valid(driver_player) and randf() < 0.45:
			best_ped.ai_state = "combat"
			best_ped._combat_enemy = driver_player
			_deal_customer_cd = 1.4
			return
		var side_win: Vector3 = global_position + global_transform.basis.x * 1.95
		var to_van: Vector3 = side_win - best_ped.global_position
		to_van.y = 0.0
		if to_van.length() > 2.8:
			best_ped.ai_state = "wander"
			best_ped._wander_yaw = atan2(-to_van.x, -to_van.z)
			_deal_customer_cd = 0.75
			return
		best_ped.set_meta("bought_icecream", true)
		GameState.ice_cream_deals_session += 1
		GameState.ice_cream_deals_total += 1
		var sale_price: int = 12 + (randi() % 9)
		GameState.add_cash(sale_price)
		AudioManager.play_sfx("cash", -4.8, 1.14)
		if GameState.active_mission_id == "":
			GameState.active_mission_counter_label = "DEALS"
			GameState.active_mission_counter_text = "%d" % GameState.ice_cream_deals_session
		if GameState.ice_cream_deals_session % 4 == 0:
			GameState.ensure_min_wanted_stars(mini(3, 1 + GameState.ice_cream_deals_session / 16), 45.0, "雪糕车街头违禁交易", global_position, false)
		if GameState.ice_cream_deals_session == 50 and GameState.is_property_owned("cherry_popper") and not GameState.completed_assets.has("cherry_popper"):
			GameState.show_subtitle("已连续达成 50 单街头交易！安全驶离警方追捕并下车即可正式激活樱桃波普雪糕厂资产！", 5.5)


func fire_tank_cannon(world_node: Node) -> bool:
	if not is_tank() or _cannon_cd > 0.0 or is_destroyed:
		return false
	_cannon_cd = 1.45
	AudioManager.play_sfx_3d("tank_cannon", global_position, -0.5, randf_range(0.94, 1.05), 135.0, 15.0)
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
	velocity.x -= aim_dir.x * 8.2
	velocity.z -= aim_dir.z * 8.2
	var fwd_t := Vector3(-global_transform.basis.z.x, 0.0, -global_transform.basis.z.z).normalized()
	current_speed = Vector3(velocity.x, 0.0, velocity.z).dot(fwd_t)
	GameState.evaluate_crime("explosion", hit_pos)
	return true


func has_open_cockpit() -> bool:
	if vehicle_type in ["coach", "rc_bandit", "rc_baron", "rc_goblin", "rc_raider", "airtrain"]:
		return false
	return true


func get_seat_local_pose(is_passenger: bool) -> Dictionary:
	var side_sign: float = 1.0 if is_passenger else -1.0
	match vehicle_type:
		"pcj_600":
			return {
				"pos": Vector3(0.0, 0.78, 0.44 if not is_passenger else 0.70),
				"scale": 0.92,
				"recline": -8.0,
				"wheel_center": Vector3(0.0, 1.02, -0.50),
				"wheel_radius": 0.28,
				"wheel_tilt": 10.0,
			}
		"sanchez":
			return {
				"pos": Vector3(0.0, 0.78, 0.28 if not is_passenger else 0.60),
				"scale": 0.92,
				"recline": -8.0,
				"wheel_center": Vector3(0.0, 1.04, -0.56),
				"wheel_radius": 0.32,
				"wheel_tilt": 8.0,
			}
		"freeway", "angel":
			return {
				"pos": Vector3(0.0, 0.58, 0.28 if not is_passenger else 0.60),
				"scale": 0.92,
				"recline": -6.0,
				"wheel_center": Vector3(0.0, 1.06, -0.58),
				"wheel_radius": 0.31,
				"wheel_tilt": 10.0,
			}
		"faggio", "pizza_boy":
			return {
				"pos": Vector3(0.0, 0.64, 0.25 if not is_passenger else 0.56),
				"scale": 0.90,
				"recline": 2.0,
				"wheel_center": Vector3(0.0, 0.98, -0.56),
				"wheel_radius": 0.26,
				"wheel_tilt": 8.0,
			}
		"hunter":
			return {
				"pos": Vector3(0.0, 1.98, -1.95 if not is_passenger else -1.10),
				"scale": 0.82,
				"recline": 10.0,
				"wheel_center": Vector3(0.0, 2.28, -2.30),
				"wheel_radius": 0.145,
				"wheel_tilt": 16.0,
			}
		"squalo":
			return {
				"pos": Vector3(-side_sign * 0.691, 2.180, -0.390),
				"scale": 0.86,
				"recline": 10.0,
				"wheel_center": Vector3(0.691, 2.587, -0.716),
				"wheel_radius": 0.180,
				"wheel_tilt": 22.7,
			}
		"speeder":
			return {
				"pos": Vector3(-side_sign * 0.52, 0.96, -2.95),
				"scale": 0.84,
				"recline": 6.0,
				"wheel_center": Vector3(0.53, 1.41, -3.43),
				"wheel_radius": 0.155,
				"wheel_tilt": 20.0,
			}
		"jetmax":
			return {
				"pos": Vector3(side_sign * 0.674, 1.560, -0.680),
				"scale": 0.86,
				"recline": 10.0,
				"wheel_center": Vector3(-0.674, 1.932, -0.998),
				"wheel_radius": 0.143,
				"wheel_tilt": -18.7,
			}
		"predator":
			return {
				"pos": Vector3(side_sign * 0.48, 0.88, 0.24),
				"scale": 0.84,
				"recline": 6.0,
				"wheel_center": Vector3(-0.48, 1.66, -0.20),
				"wheel_radius": 0.150,
				"wheel_tilt": 24.0,
			}
		"tropic":
			return {
				"pos": Vector3(side_sign * 0.56, 4.08, -2.60),
				"scale": 0.80,
				"recline": 6.0,
				"wheel_center": Vector3(-0.56, 4.50, -3.09),
				"wheel_radius": 0.150,
				"wheel_tilt": 20.0,
			}
		"reefer":
			return {
				"pos": Vector3(-side_sign * 0.41, 1.24, -1.68),
				"scale": 0.84,
				"recline": 6.0,
				"wheel_center": Vector3(0.41, 2.18, -2.22),
				"wheel_radius": 0.150,
				"wheel_tilt": 24.0,
			}
		"rio":
			return {
				"pos": Vector3(side_sign * 0.46, 1.76, 1.35),
				"scale": 0.84,
				"recline": 6.0,
				"wheel_center": Vector3(-0.46, 2.52, 0.90),
				"wheel_radius": 0.150,
				"wheel_tilt": 24.0,
			}
		"marquis":
			return {
				"pos": Vector3(0.0 if not is_passenger else 0.56, 2.18, 4.70),
				"scale": 0.98,
				"recline": 6.0,
				"wheel_center": Vector3(0.0, 3.16, 4.38),
				"wheel_radius": 0.165,
				"wheel_tilt": 15.0,
			}
		"coastguard":
			return {
				"pos": Vector3(side_sign * 0.42, 0.74, 0.10),
				"scale": 0.84,
				"recline": 6.0,
				"wheel_center": Vector3(-0.42, 1.52, -0.35),
				"wheel_radius": 0.150,
				"wheel_tilt": 24.0,
			}
		"dinghy":
			return {
				"pos": Vector3(side_sign * 0.38, 0.29, 0.45),
				"scale": 0.82,
				"recline": 6.0,
				"wheel_center": Vector3(-0.38, 1.04, 0.05),
				"wheel_radius": 0.140,
				"wheel_tilt": 22.0,
			}
		"admiral":
			return {
				"pos": Vector3(side_sign * 0.478, 0.738, -0.360),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.478, 1.078, -0.770),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"ambulance":
			return {
				"pos": Vector3(side_sign * 0.418, 1.331, -1.002),
				"scale": 0.82,
				"recline": 10.0,
				"wheel_center": Vector3(-0.418, 1.671, -1.412),
				"wheel_radius": 0.175,
				"wheel_tilt": 26.0,
			}
		"baggage":
			return {
				"pos": Vector3(side_sign * 0.360, 0.820, 0.120),
				"scale": 0.80,
				"recline": 10.0,
				"wheel_center": Vector3(-0.360, 1.080, -0.320),
				"wheel_radius": 0.145,
				"wheel_tilt": 20.0,
			}
		"banshee":
			return {
				"pos": Vector3(side_sign * 0.437, 0.626, 0.491),
				"scale": 0.86,
				"recline": 16.0,
				"wheel_center": Vector3(-0.437, 0.983, 0.061),
				"wheel_radius": 0.145,
				"wheel_tilt": 20.0,
			}
		"barracks_ol":
			return {
				"pos": Vector3(side_sign * 0.500, 2.020, -1.350),
				"scale": 0.84,
				"recline": 10.0,
				"wheel_center": Vector3(-0.500, 2.340, -1.780),
				"wheel_radius": 0.185,
				"wheel_tilt": 28.0,
			}
		"benson":
			return {
				"pos": Vector3(side_sign * 0.440, 1.060, -0.340),
				"scale": 0.80,
				"recline": 10.0,
				"wheel_center": Vector3(-0.440, 1.240, -0.720),
				"wheel_radius": 0.175,
				"wheel_tilt": 26.0,
			}
		"bf_injection":
			return {
				"pos": Vector3(side_sign * 0.400, 0.910, 0.200),
				"scale": 0.82,
				"recline": 10.0,
				"wheel_center": Vector3(-0.400, 1.260, -0.220),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"blista_compact":
			return {
				"pos": Vector3(side_sign * 0.451, 0.622, 0.079),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.451, 0.962, -0.331),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"bloodring":
			return {
				"pos": Vector3(side_sign * 0.463, 0.700, -0.120),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.463, 1.040, -0.530),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"bloodring_b":
			return {
				"pos": Vector3(side_sign * 0.463, 0.595, -0.580),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.463, 0.935, -0.990),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"bobcat":
			return {
				"pos": Vector3(side_sign * 0.419, 0.944, -0.255),
				"scale": 0.82,
				"recline": 12.0,
				"wheel_center": Vector3(-0.419, 1.284, -0.665),
				"wheel_radius": 0.160,
				"wheel_tilt": 24.0,
			}
		"boxville":
			return {
				"pos": Vector3(side_sign * 0.670, 1.440, -1.520),
				"scale": 0.84,
				"recline": 8.0,
				"wheel_center": Vector3(-0.670, 1.740, -1.970),
				"wheel_radius": 0.175,
				"wheel_tilt": 26.0,
			}
		"burrito", "pony", "rumpo", "top_fun":
			return {
				"pos": Vector3(side_sign * 0.480, 1.180, -0.950),
				"scale": 0.84,
				"recline": 10.0,
				"wheel_center": Vector3(-0.480, 1.340, -1.360),
				"wheel_radius": 0.175,
				"wheel_tilt": 26.0,
			}
		"bus":
			return {
				"pos": Vector3(side_sign * 0.477, 1.385, -2.742),
				"scale": 0.82,
				"recline": 10.0,
				"wheel_center": Vector3(-0.477, 1.725, -3.152),
				"wheel_radius": 0.195,
				"wheel_tilt": 30.0,
			}
		"cabbie":
			return {
				"pos": Vector3(side_sign * 0.514, 0.795, -0.424),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.514, 1.135, -0.834),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"caddy":
			return {
				"pos": Vector3(side_sign * 0.360, 0.780, 0.100),
				"scale": 0.82,
				"recline": 10.0,
				"wheel_center": Vector3(-0.360, 1.060, -0.300),
				"wheel_radius": 0.145,
				"wheel_tilt": 20.0,
			}
		"cheetah":
			return {
				"pos": Vector3(side_sign * 0.420, 0.575, -0.030),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.420, 0.915, -0.440),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"chopper":
			return {
				"pos": Vector3(side_sign * 0.460, 1.000, -1.580),
				"scale": 0.82,
				"recline": 8.0,
				"wheel_center": Vector3(-0.460, 1.300, -1.960),
				"wheel_radius": 0.145,
				"wheel_tilt": 16.0,
			}
		"comet":
			return {
				"pos": Vector3(side_sign * 0.412, 0.629, 0.251),
				"scale": 0.86,
				"recline": 16.0,
				"wheel_center": Vector3(-0.412, 0.986, -0.179),
				"wheel_radius": 0.145,
				"wheel_tilt": 20.0,
			}
		"cuban_hermes":
			return {
				"pos": Vector3(side_sign * 0.493, 0.755, 0.150),
				"scale": 0.74,
				"recline": 14.0,
				"wheel_center": Vector3(-0.493, 1.095, -0.260),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"deaddodo":
			return {
				"pos": Vector3(side_sign * 0.440, 1.540, -0.350),
				"scale": 0.82,
				"recline": 10.0,
				"wheel_center": Vector3(-0.440, 1.860, -0.740),
				"wheel_radius": 0.145,
				"wheel_tilt": 16.0,
			}
		"deluxo":
			return {
				"pos": Vector3(side_sign * 0.448, 0.583, 0.161),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.448, 0.923, -0.249),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"enforcer":
			return {
				"pos": Vector3(side_sign * 0.398, 1.344, -0.907),
				"scale": 0.82,
				"recline": 10.0,
				"wheel_center": Vector3(-0.398, 1.684, -1.317),
				"wheel_radius": 0.175,
				"wheel_tilt": 26.0,
			}
		"esperanto":
			return {
				"pos": Vector3(side_sign * 0.405, 0.575, 0.154),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.405, 0.915, -0.256),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"fbi_rancher":
			return {
				"pos": Vector3(side_sign * 0.499, 1.157, -0.569),
				"scale": 0.82,
				"recline": 12.0,
				"wheel_center": Vector3(-0.499, 1.497, -0.979),
				"wheel_radius": 0.160,
				"wheel_tilt": 24.0,
			}
		"fbi_washington":
			return {
				"pos": Vector3(side_sign * 0.431, 0.704, -0.088),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.431, 1.044, -0.498),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"fire_truck":
			return {
				"pos": Vector3(side_sign * 0.600, 1.440, -3.120),
				"scale": 0.82,
				"recline": 8.0,
				"wheel_center": Vector3(-0.600, 1.720, -3.520),
				"wheel_radius": 0.185,
				"wheel_tilt": 28.0,
			}
		"flatbed":
			return {
				"pos": Vector3(side_sign * 0.500, 2.120, -1.250),
				"scale": 0.84,
				"recline": 8.0,
				"wheel_center": Vector3(-0.500, 2.220, -1.630),
				"wheel_radius": 0.175,
				"wheel_tilt": 28.0,
			}
		"gang_burrito":
			return {
				"pos": Vector3(side_sign * 0.484, 1.027, -0.660),
				"scale": 0.82,
				"recline": 10.0,
				"wheel_center": Vector3(-0.484, 1.367, -1.070),
				"wheel_radius": 0.175,
				"wheel_tilt": 26.0,
			}
		"glendale":
			return {
				"pos": Vector3(side_sign * 0.463, 0.599, -0.230),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.463, 0.939, -0.640),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"greenwood":
			return {
				"pos": Vector3(side_sign * 0.463, 0.665, -0.190),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.463, 1.005, -0.600),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"hermes":
			return {
				"pos": Vector3(side_sign * 0.493, 0.735, 0.150),
				"scale": 0.72,
				"recline": 14.0,
				"wheel_center": Vector3(-0.493, 1.075, -0.260),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"hotring":
			return {
				"pos": Vector3(side_sign * 0.431, 0.660, 0.191),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.431, 1.000, -0.219),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"hotring_a":
			return {
				"pos": Vector3(side_sign * 0.431, 0.749, -0.227),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.431, 1.089, -0.637),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"hotring_b":
			return {
				"pos": Vector3(side_sign * 0.431, 0.734, -0.245),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.431, 1.074, -0.655),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"idaho":
			return {
				"pos": Vector3(side_sign * 0.445, 0.577, 0.038),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.445, 0.917, -0.372),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"infernus":
			return {
				"pos": Vector3(side_sign * 0.458, 0.588, -0.163),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.458, 0.928, -0.573),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"kaufman_cab":
			return {
				"pos": Vector3(side_sign * 0.465, 0.813, -0.424),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.465, 1.153, -0.834),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"landstalker":
			return {
				"pos": Vector3(side_sign * 0.436, 0.963, -0.130),
				"scale": 0.82,
				"recline": 12.0,
				"wheel_center": Vector3(-0.436, 1.303, -0.540),
				"wheel_radius": 0.160,
				"wheel_tilt": 24.0,
			}
		"linerunner":
			return {
				"pos": Vector3(side_sign * 0.446, 1.958, -1.744),
				"scale": 0.82,
				"recline": 8.0,
				"wheel_center": Vector3(-0.446, 2.298, -2.154),
				"wheel_radius": 0.185,
				"wheel_tilt": 28.0,
			}
		"love_fist":
			return {
				"pos": Vector3(side_sign * 0.457, 0.644, -0.764),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.457, 0.984, -1.174),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"manana":
			return {
				"pos": Vector3(side_sign * 0.417, 0.632, 0.117),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.417, 0.972, -0.293),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"maverick":
			return {
				"pos": Vector3(side_sign * 0.440, 1.240, -1.800),
				"scale": 0.84,
				"recline": 10.0,
				"wheel_center": Vector3(-0.440, 1.380, -2.150),
				"wheel_radius": 0.145,
				"wheel_tilt": 16.0,
			}
		"mesa_grande":
			return {
				"pos": Vector3(side_sign * 0.430, 0.994, 0.128),
				"scale": 0.82,
				"recline": 12.0,
				"wheel_center": Vector3(-0.430, 1.334, -0.282),
				"wheel_radius": 0.160,
				"wheel_tilt": 24.0,
			}
		"moonbeam":
			return {
				"pos": Vector3(side_sign * 0.506, 1.019, -0.550),
				"scale": 0.82,
				"recline": 12.0,
				"wheel_center": Vector3(-0.506, 1.359, -0.960),
				"wheel_radius": 0.160,
				"wheel_tilt": 24.0,
			}
		"mr_whoopee":
			return {
				"pos": Vector3(side_sign * 0.581, 1.187, -0.800),
				"scale": 0.82,
				"recline": 10.0,
				"wheel_center": Vector3(-0.581, 1.527, -1.210),
				"wheel_radius": 0.175,
				"wheel_tilt": 26.0,
			}
		"mule":
			return {
				"pos": Vector3(side_sign * 0.418, 1.311, -1.072),
				"scale": 0.82,
				"recline": 10.0,
				"wheel_center": Vector3(-0.418, 1.651, -1.482),
				"wheel_radius": 0.175,
				"wheel_tilt": 26.0,
			}
		"oceanic":
			return {
				"pos": Vector3(side_sign * 0.463, 0.630, -0.181),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.463, 0.970, -0.591),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"packer":
			return {
				"pos": Vector3(side_sign * 0.420, 1.960, -3.140),
				"scale": 0.84,
				"recline": 8.0,
				"wheel_center": Vector3(-0.400, 2.240, -3.570),
				"wheel_radius": 0.185,
				"wheel_tilt": 28.0,
			}
		"patriot":
			return {
				"pos": Vector3(side_sign * 0.504, 1.095, -0.440),
				"scale": 0.82,
				"recline": 12.0,
				"wheel_center": Vector3(-0.504, 1.435, -0.850),
				"wheel_radius": 0.160,
				"wheel_tilt": 24.0,
			}
		"perennial":
			return {
				"pos": Vector3(side_sign * 0.469, 0.695, 0.119),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.469, 1.035, -0.291),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"phoenix":
			return {
				"pos": Vector3(side_sign * 0.582, 0.637, 0.302),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.582, 0.977, -0.108),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"police":
			return {
				"pos": Vector3(side_sign * 0.463, 0.677, -0.036),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.463, 1.017, -0.446),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"police_maverick":
			return {
				"pos": Vector3(side_sign * 0.460, 0.920, -1.580),
				"scale": 0.82,
				"recline": 8.0,
				"wheel_center": Vector3(-0.460, 1.240, -1.960),
				"wheel_radius": 0.145,
				"wheel_tilt": 16.0,
			}
		"rancher":
			return {
				"pos": Vector3(side_sign * 0.532, 1.239, -0.057),
				"scale": 0.82,
				"recline": 12.0,
				"wheel_center": Vector3(-0.532, 1.579, -0.467),
				"wheel_radius": 0.160,
				"wheel_tilt": 24.0,
			}
		"regina":
			return {
				"pos": Vector3(side_sign * 0.482, 0.787, -0.089),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.482, 1.127, -0.499),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"rhino_tank":
			return {
				"pos": Vector3(side_sign * 0.511, 1.102, -0.819),
				"scale": 0.82,
				"recline": 10.0,
				"wheel_center": Vector3(-0.511, 1.442, -1.229),
				"wheel_radius": 0.160,
				"wheel_tilt": 22.0,
			}
		"romero":
			return {
				"pos": Vector3(side_sign * 0.457, 0.680, -1.380),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.457, 1.020, -1.790),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"sabre":
			return {
				"pos": Vector3(side_sign * 0.420, 0.590, 0.056),
				"scale": 0.82,
				"recline": 13.0,
				"wheel_center": Vector3(-0.420, 0.930, -0.354),
				"wheel_radius": 0.150,
				"wheel_tilt": 20.0,
			}
		"sabre_turbo":
			return {
				"pos": Vector3(side_sign * 0.420, 0.620, 0.106),
				"scale": 0.82,
				"recline": 13.0,
				"wheel_center": Vector3(-0.420, 0.960, -0.304),
				"wheel_radius": 0.150,
				"wheel_tilt": 20.0,
			}
		"sandking":
			return {
				"pos": Vector3(side_sign * 0.498, 1.504, -0.050),
				"scale": 0.82,
				"recline": 12.0,
				"wheel_center": Vector3(-0.498, 1.844, -0.460),
				"wheel_radius": 0.160,
				"wheel_tilt": 24.0,
			}
		"sea_sparrow":
			return {
				"pos": Vector3(side_sign * 0.417, 0.991, -1.003),
				"scale": 0.82,
				"recline": 10.0,
				"wheel_center": Vector3(-0.417, 1.291, -1.383),
				"wheel_radius": 0.145,
				"wheel_tilt": 16.0,
			}
		"securicar":
			return {
				"pos": Vector3(side_sign * 0.485, 1.375, -0.966),
				"scale": 0.82,
				"recline": 10.0,
				"wheel_center": Vector3(-0.485, 1.715, -1.376),
				"wheel_radius": 0.175,
				"wheel_tilt": 26.0,
			}
		"sentinel":
			return {
				"pos": Vector3(side_sign * 0.402, 0.673, -0.080),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.402, 1.013, -0.490),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"sentinel_xs":
			return {
				"pos": Vector3(side_sign * 0.402, 0.699, -0.030),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.402, 1.039, -0.440),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"skimmer":
			return {
				"pos": Vector3(side_sign * 0.440, 2.180, -0.350),
				"scale": 0.82,
				"recline": 10.0,
				"wheel_center": Vector3(-0.440, 2.480, -0.740),
				"wheel_radius": 0.145,
				"wheel_tilt": 16.0,
			}
		"spand_express":
			return {
				"pos": Vector3(side_sign * 0.420, 1.380, -1.180),
				"scale": 0.82,
				"recline": 8.0,
				"wheel_center": Vector3(-0.410, 1.570, -1.640),
				"wheel_radius": 0.175,
				"wheel_tilt": 26.0,
			}
		"sparrow":
			return {
				"pos": Vector3(side_sign * 0.417, 0.798, -1.003),
				"scale": 0.82,
				"recline": 10.0,
				"wheel_center": Vector3(-0.417, 1.098, -1.383),
				"wheel_radius": 0.145,
				"wheel_tilt": 16.0,
			}
		"stallion":
			return {
				"pos": Vector3(side_sign * 0.449, 0.717, 0.310),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.449, 1.057, -0.100),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"stinger":
			return {
				"pos": Vector3(side_sign * 0.437, 0.583, 0.376),
				"scale": 0.86,
				"recline": 16.0,
				"wheel_center": Vector3(-0.437, 0.940, -0.054),
				"wheel_radius": 0.145,
				"wheel_tilt": 20.0,
			}
		"stretch":
			return {
				"pos": Vector3(side_sign * 0.457, 0.640, -1.330),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.457, 0.980, -1.740),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"taxi":
			return {
				"pos": Vector3(side_sign * 0.463, 0.642, -0.071),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.463, 0.982, -0.481),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"trashmaster":
			return {
				"pos": Vector3(side_sign * 0.445, 1.502, -2.905),
				"scale": 0.82,
				"recline": 10.0,
				"wheel_center": Vector3(-0.445, 1.842, -3.315),
				"wheel_radius": 0.185,
				"wheel_tilt": 28.0,
			}
		"vcn_maverick":
			return {
				"pos": Vector3(side_sign * 0.407, 1.009, -0.710),
				"scale": 0.82,
				"recline": 10.0,
				"wheel_center": Vector3(-0.407, 1.309, -1.090),
				"wheel_radius": 0.145,
				"wheel_tilt": 16.0,
			}
		"vice_cheetah":
			return {
				"pos": Vector3(side_sign * 0.420, 0.575, -0.030),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.420, 0.915, -0.440),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"virgo":
			return {
				"pos": Vector3(side_sign * 0.431, 0.652, 0.200),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.431, 0.992, -0.210),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"voodoo":
			return {
				"pos": Vector3(side_sign * 0.464, 0.639, 0.044),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.464, 0.979, -0.366),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"walton":
			return {
				"pos": Vector3(side_sign * 0.449, 0.933, -0.265),
				"scale": 0.82,
				"recline": 12.0,
				"wheel_center": Vector3(-0.449, 1.273, -0.675),
				"wheel_radius": 0.160,
				"wheel_tilt": 24.0,
			}
		"washington":
			return {
				"pos": Vector3(side_sign * 0.431, 0.706, -0.088),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.431, 1.046, -0.498),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		"yankee":
			return {
				"pos": Vector3(side_sign * 0.352, 1.362, -1.504),
				"scale": 0.82,
				"recline": 10.0,
				"wheel_center": Vector3(-0.352, 1.702, -1.914),
				"wheel_radius": 0.175,
				"wheel_tilt": 26.0,
			}
		"zebra":
			return {
				"pos": Vector3(side_sign * 0.465, 0.826, -0.424),
				"scale": 0.82,
				"recline": 14.0,
				"wheel_center": Vector3(-0.465, 1.166, -0.834),
				"wheel_radius": 0.150,
				"wheel_tilt": 22.0,
			}
		_:
			return {
				"pos": Vector3(side_sign * 0.44, 0.65, clampf(seat_offset_dist - 0.13, -0.20, 0.30)),
				"scale": 0.82,
				"recline": 12.0,
				"wheel_center": Vector3(-0.44, 0.99, -0.40),
				"wheel_radius": 0.155,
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
	var want_passengers: bool = (has_ai_driver and driver_player == null and not is_destroyed and not is_submerged and not _ai_passenger_seeds.is_empty())
	if not want_passengers and not _ai_passenger_visuals.is_empty():
		for pv: CharacterVisuals in _ai_passenger_visuals:
			if pv != null and is_instance_valid(pv):
				pv.queue_free()
		_ai_passenger_visuals.clear()
	if not want:
		if _ai_driver_visuals != null and is_instance_valid(_ai_driver_visuals):
			_ai_driver_visuals.queue_free()
		_ai_driver_visuals = null
	elif visual_root != null and is_instance_valid(visual_root):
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
			_ai_driver_visuals.set_vehicle_drive_state(clampf(absf(current_speed) / maxf(12.0, max_speed), 0.0, 1.0), steer_input, current_speed < -0.65, 0.0, false, is_low_chassis(), domain == "water" and not is_sit_in_boat(), is_convertible_open_top(), get_anim_vehicle_class(), false, is_bike_fallen())
			_ai_driver_visuals.animate(1.0, 0.0, false, 0.0, steer_input, 0.0, false, "riding_bike" if is_motorcycle() else "sitting_driver")
		_ai_driver_visuals.visible = true
	if want_passengers and visual_root != null and is_instance_valid(visual_root) and _ai_passenger_visuals.is_empty():
		var pass_pose: Dictionary = get_seat_local_pose(true)
		var base_p: Vector3 = pass_pose["pos"]
		var p_scale: float = float(pass_pose["scale"])
		var seat_offsets: Array[Vector3] = [
			base_p,
			Vector3(-absf(base_p.x), base_p.y, base_p.z + 0.84),
			Vector3(absf(base_p.x), base_p.y, base_p.z + 0.84),
		]
		for pi: int in range(mini(_ai_passenger_seeds.size(), seat_offsets.size())):
			var pvis := CharacterVisuals.new()
			pvis.name = "SeatedAiPassenger_%d" % pi
			visual_root.add_child(pvis)
			pvis.setup_style("civ", _ai_passenger_seeds[pi])
			pvis.position = seat_offsets[pi]
			pvis.rotation = Vector3.ZERO
			pvis.set_seated_scale(p_scale)
			AssetLibrary.apply_visibility_range(pvis, 95.0)
			pvis.set_vehicle_drive_state(clampf(absf(current_speed) / maxf(12.0, max_speed), 0.0, 1.0), 0.0, false, 0.0, false, is_low_chassis(), domain == "water" and not is_sit_in_boat(), is_convertible_open_top(), get_anim_vehicle_class(), false, is_bike_fallen())
			pvis.animate(1.0, 0.0, false, 0.0, 0.0, 0.0, false, "sitting_passenger")
			_ai_passenger_visuals.append(pvis)


func _eject_ai_passengers() -> void:
	if _ai_passenger_seeds.is_empty():
		return
	var seeds_copy: Array[int] = _ai_passenger_seeds.duplicate()
	_ai_passenger_seeds.clear()
	_sync_ai_driver_visual()
	if domain != "land" or GameState.spawner == null or not GameState.spawner.has_method("spawn_ejected_driver"):
		return
	pulse_door_open(1, 0.90)
	for i: int in range(seeds_copy.size()):
		var side_s: float = 1.0 if (i % 2 == 0) else -1.0
		var z_back: float = 0.0 if i == 0 else 0.95
		var out_p: Vector3 = global_position + global_transform.basis.x * (side_s * (get_half_width() + 0.82)) + global_transform.basis.z * z_back
		var p_out: Object = GameState.spawner.call("spawn_ejected_driver", out_p, false, seeds_copy[i], vehicle_type)
		if p_out is NpcActor:
			_passenger_npcs.append(p_out as Node)
			(p_out as NpcActor).ai_state = "flee"
			(p_out as NpcActor)._state_timer = 6.5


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
	_ai_driver_visuals.set_vehicle_drive_state(clampf(absf(current_speed) / maxf(12.0, max_speed), 0.0, 1.0), steer_input, current_speed < -0.65, 0.0, false, is_low_chassis(), domain == "water" and not is_sit_in_boat(), is_convertible_open_top(), get_anim_vehicle_class(), false, is_bike_fallen())
	_ai_driver_visuals.animate(delta, 0.0, false, 0.0, steer_input, 0.0, false, "riding_bike" if is_motorcycle() else "sitting_driver")


func eject_driver_for_carjack(door_idx: int = 0, is_quick: bool = false) -> void:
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
	pulse_door_open(door_idx, 0.85)
	var ejected_npc: Node = null
	if GameState.spawner != null and GameState.spawner.has_method("spawn_ejected_driver"):
		var side_sign: float = 1.0 if door_idx == 1 else -1.0
		var side_pos: Vector3 = global_position + global_transform.basis.x * (side_sign * (get_half_width() + 0.78))
		var space_ej: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
		var hit_ej: Dictionary = space_ej.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 0.8, 0.0), side_pos + Vector3(0.0, 0.8, 0.0), 1))
		if not hit_ej.is_empty():
			side_pos = _find_safe_exit_pos()
		var npc_out: Object = GameState.spawner.call("spawn_ejected_driver", side_pos, was_police_veh, _ai_driver_seed, vehicle_type)
		if npc_out is NpcActor:
			ejected_npc = npc_out as NpcActor
			if (npc_out as NpcActor).has_method("start_carjacked_reaction"):
				var eject_dir := Vector3(side_pos.x - global_position.x, 0.0, side_pos.z - global_position.z)
				if eject_dir.length_squared() < 0.01:
					eject_dir = -global_transform.basis.x
				if (npc_out as NpcActor).has_method("configure_driver_profile"):
					(npc_out as NpcActor).call("start_carjacked_reaction", eject_dir.normalized(), vehicle_type, door_idx == 1, is_low_chassis(), is_quick)
				else:
					(npc_out as NpcActor).call("start_carjacked_reaction", eject_dir.normalized())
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
	if bomb_primed and bomb_waiting_driver_entry and bomb_countdown <= 0.0:
		bomb_countdown = 0.65
		_bomb_beep_cd = 0.05
	_eject_ai_passengers()
	_sync_ai_driver_visual()
	ai_mode = "PLAYER"
	trunk_open = false
	_hazard_timer = 0.0
	if not had_driver and has_car_alarm:
		has_car_alarm = false
		_alarm_timer = 12.0
		_alarm_beep_cd = 0.04
		_hazard_timer = 12.0
		GameState.evaluate_crime("carjack", global_position)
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
		AudioManager.play_vehicle_door_3d(vehicle_type, global_position, false, 28.0)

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


func release_player(high_speed_bailout: bool = false) -> Vector3:
	if is_stunt_jumping:
		is_stunt_jumping = false
		GameState.set_stunt_slowmo(false)
	if vehicle_type == "mr_whoopee":
		var deals_done: int = GameState.ice_cream_deals_session
		var alive_exit: bool = (driver_player != null and is_instance_valid(driver_player) and not bool(driver_player.get("is_wasted")) and not bool(driver_player.get("is_busted")))
		mr_whoopee_jingle_active = false
		AudioManager.update_icecream_jingle(false)
		if GameState.active_mission_id == "" and GameState.active_mission_counter_label == "DEALS":
			GameState.active_mission_counter_label = ""
			GameState.active_mission_counter_text = ""
		GameState.ice_cream_deals_session = 0
		if alive_exit and deals_done >= 50:
			if not GameState.side_jobs_completed.has("distribution"):
				GameState.side_jobs_completed.append("distribution")
			if not GameState.completed_missions.has("distribution"):
				GameState.completed_missions.append("distribution")
			if GameState.is_property_owned("cherry_popper") and not GameState.completed_assets.has("cherry_popper"):
				GameState.complete_property_asset("cherry_popper")
	if bomb_primed:
		bomb_waiting_driver_entry = true
	driver_player = null
	ai_mode = "PARKED"
	if high_speed_bailout:
		_bailout_coast_timer = 3.6
	if domain == "land" and not is_motorcycle():
		AudioManager.play_vehicle_door_3d(vehicle_type, global_position, true, 28.0)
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
		var dir_out: Vector3 = offset.normalized()
		var clear_end: Vector3 = target + dir_out * 0.48
		var q := PhysicsRayQueryParameters3D.create(origin, clear_end, 1 | 4 | 16)
		q.exclude = [get_rid()]
		var q_hi := PhysicsRayQueryParameters3D.create(origin + Vector3(0.0, 0.52, 0.0), clear_end + Vector3(0.0, 0.52, 0.0), 1 | 4 | 16)
		q_hi.exclude = [get_rid()]
		if space.intersect_ray(q).is_empty() and space.intersect_ray(q_hi).is_empty():
			var fq := PhysicsRayQueryParameters3D.create(target + Vector3(0.0, 1.2, 0.0), target + Vector3(0.0, -3.2, 0.0), 1)
			var fhit: Dictionary = space.intersect_ray(fq)
			if not fhit.is_empty():
				return Vector3(target.x, float(fhit["position"].y) + 0.25, target.z)
			elif domain != "air":
				return Vector3(target.x, maxf(0.25, global_position.y + 0.25), target.z)
	return global_position + Vector3(0.0, 1.85, 0.0)


func get_speed_kmh() -> float:
	return absf(current_speed) * 3.6


func apply_collision_damage(
	impact_speed: float,
	hit_pos: Vector3,
	other_veh: VehicleActor = null,
	is_scrape: bool = false,
	hit_normal: Vector3 = Vector3.UP,
	pre_vel: Vector3 = Vector3.ZERO
) -> void:
	if is_destroyed:
		return
	if bool(get_meta("damage_proof", false)):
		return
	var local_hit: Vector3 = to_local(hit_pos) if hit_pos != Vector3.ZERO else Vector3.ZERO
	if is_motorcycle() and not is_scrape:
		_check_motorcycle_rider_knockoff(impact_speed, hit_normal, pre_vel)
	var dmg_mult: float = 0.20 if is_tank() else collision_damage_mult
	var eff_spd: float = impact_speed * lerpf(0.75, 1.15, clampf(dmg_mult, 0.15, 1.0))
	if domain == "land" and not is_tank() and not is_motorcycle():
		_apply_zone_component_damage(local_hit, eff_spd, is_scrape)
	var zone_amt: float = (impact_speed * 0.0042 if is_scrape else impact_speed * 0.020) * dmg_mult
	if zone_amt > 0.002:
		_record_zone_damage(local_hit, zone_amt)
	var min_hp_spd: float = 10.5 if is_scrape else 6.2
	if impact_speed <= min_hp_spd or is_tank():
		return
	var owner_scale: float = 0.28
	if driver_player != null:
		owner_scale = 0.50
	elif other_veh != null and other_veh.driver_player != null:
		owner_scale = 0.67
	var hp_loss: float = (impact_speed - min_hp_spd) * (1.85 if is_scrape else 6.4) * dmg_mult * owner_scale
	if driver_player != null and GameState.hundred_percent_unlocked:
		hp_loss *= 0.5
	if hp_loss <= 0.1:
		return
	var instigator: Node = other_veh.driver_player if (other_veh != null and other_veh.driver_player != null) else driver_player
	hp = maxf(1.0, hp - hp_loss)
	_sync_damage_visuals()
	if hp <= max_hp * 0.25 and not is_on_fire:
		_ignite_fire(instigator)


func _try_ballistic_cabin_occupant_hit(amount: float, hit_pos: Vector3, ray_origin: Vector3, attacker: Node) -> bool:
	if domain != "land" or is_tank() or hit_pos == Vector3.ZERO:
		return false
	if not has_ai_driver and _passenger_npcs.is_empty():
		return false
	var cfg_c: Dictionary = ARCHETYPES.get(vehicle_type, ARCHETYPES["infernus"])
	var sz: Vector3 = cfg_c.get("size", Vector3(1.9, 1.4, 4.6)) as Vector3
	var hit_loc: Vector3 = to_local(hit_pos)
	var b_dir: Vector3 = hit_pos - ray_origin
	if b_dir.length_squared() > 0.01:
		var inner_pt: Vector3 = to_local(hit_pos + b_dir.normalized() * 0.55)
		if inner_pt.y > hit_loc.y:
			hit_loc = hit_loc.lerp(inner_pt, 0.5)
	var y_min: float = sz.y * (0.28 if is_motorcycle() else 0.34)
	var y_max: float = sz.y * (1.28 if is_motorcycle() else 1.06)
	var x_half: float = sz.x * (0.65 if is_motorcycle() else 0.48)
	var z_half: float = sz.z * 0.40
	if hit_loc.y < y_min or hit_loc.y > y_max or absf(hit_loc.x) > x_half or absf(hit_loc.z) > z_half:
		return false
	var is_head_band: bool = hit_loc.y >= sz.y * (0.72 if is_motorcycle() else 0.55)
	if has_ai_driver and (is_motorcycle() or hit_loc.x <= 0.22):
		var occ_dmg: float = amount * (2.6 if is_head_band else 1.0)
		_ai_driver_hp -= occ_dmg
		dmg_front = maxf(dmg_front, 0.36)
		_sync_damage_visuals()
		if _ai_driver_hp <= 0.0:
			_kill_cabin_ai_driver(attacker, is_head_band)
		elif attacker == GameState.player:
			GameState.notify_hit(false, is_head_band)
		return true
	for raw_p: Variant in _passenger_npcs:
		if raw_p is NpcActor and is_instance_valid(raw_p):
			var p_npc: NpcActor = raw_p as NpcActor
			if not p_npc.is_dead:
				p_npc.apply_damage(amount, p_npc.global_position + Vector3(0.0, 1.52 if is_head_band else 1.05, 0.0), attacker)
				return true
	return false


func _kill_cabin_ai_driver(attacker: Node, was_headshot: bool) -> void:
	if not has_ai_driver:
		return
	var was_police_drv: bool = is_police
	has_ai_driver = false
	doors_locked = false
	cop_crew = maxi(0, cop_crew - 1)
	is_braking = true
	if ai_mode in ["TRAFFIC", "POLICE_PURSUIT"]:
		ai_mode = "PARKED"
	_sync_ai_driver_visual()
	if GameState.spawner != null and GameState.spawner.has_method("spawn_ejected_driver"):
		var left_vec: Vector3 = -Vector3(global_transform.basis.x.x, 0.0, global_transform.basis.x.z).normalized()
		var out_pos: Vector3 = global_position + left_vec * (get_half_width() + 0.62) + Vector3(0.0, 0.22, 0.0)
		var spawned_drv: Object = GameState.spawner.call("spawn_ejected_driver", out_pos, was_police_drv, _ai_driver_seed, vehicle_type)
		if spawned_drv is NpcActor:
			var d_npc: NpcActor = spawned_drv as NpcActor
			pulse_door_open(0, 1.1)
			var hit_y: float = 1.56 if was_headshot else 1.05
			d_npc.apply_damage(maxf(d_npc.hp + d_npc.armor + 50.0, 250.0), d_npc.global_position + Vector3(0.0, hit_y, 0.0), attacker)
			return
	if attacker == GameState.player:
		GameState.notify_hit(true, was_headshot)
		if was_police_drv:
			GameState.law_killed += 1
			GameState.evaluate_crime("kill_police", global_position)
		else:
			GameState.evaluate_crime("kill_ped", global_position)


func _is_proof_against(kind: String) -> bool:
	if bool(get_meta("damage_proof", false)):
		return true
	match kind:
		"bullet":
			return bool(get_meta("bullet_proof", false))
		"fire":
			return bool(get_meta("fire_proof", false))
		"explosion":
			return bool(get_meta("explosion_proof", false))
	return false


func is_fuel_tank_hit(hit_pos: Vector3) -> bool:
	if domain != "land" or is_tank() or is_motorcycle():
		return false
	if bool(get_meta("bullet_proof", false)) or bool(get_meta("explosion_proof", false)) or bool(get_meta("damage_proof", false)):
		return false
	if is_destroyed or hit_pos == Vector3.ZERO:
		return false
	var cfg_sz: Vector3 = (ARCHETYPES.get(vehicle_type, ARCHETYPES["infernus"])["size"] as Vector3)
	var half_w: float = maxf(0.85, cfg_sz.x * 0.5)
	var half_h: float = maxf(0.65, cfg_sz.y * 0.5)
	var half_l: float = maxf(1.65, cfg_sz.z * 0.5)
	var loc: Vector3 = to_local(hit_pos)
	return loc.x <= -half_w * 0.65 and loc.x >= -half_w * 1.15 and loc.z >= half_l * 0.42 and loc.z <= half_l * 0.78 and loc.y >= half_h * 0.25 and loc.y <= half_h * 0.90


func apply_ballistic_damage(amount: float, hit_pos: Vector3, ray_origin: Vector3, attacker: Node = null) -> void:
	if is_destroyed:
		return
	if _is_proof_against("bullet"):
		return
	if is_tank() and amount < 180.0:
		return
	if doors_locked and amount >= 6.0:
		doors_locked = false
	if amount >= 8.0 and is_fuel_tank_hit(hit_pos):
		hp = 0.0
		if attacker == GameState.player:
			GameState.notify_hit(true)
		_explode(attacker)
		return
	var hit_cabin_occupant: bool = _try_ballistic_cabin_occupant_hit(amount, hit_pos, ray_origin, attacker)
	var punctured_wheel: int = -1
	if not hit_cabin_occupant and domain == "land" and hit_pos != Vector3.ZERO and get_wheel_count() > 0:
		var seg_end: Vector3 = hit_pos
		var b_dir: Vector3 = (hit_pos - ray_origin)
		if b_dir.length_squared() > 0.01:
			seg_end = hit_pos + b_dir.normalized() * 0.95
		punctured_wheel = try_puncture_wheel_near(seg_end, ray_origin, attacker)
	var chassis_dmg: float = amount * (0.20 if hit_cabin_occupant else (0.28 if punctured_wheel >= 0 else 1.0))
	if driver_player != null and GameState.hundred_percent_unlocked:
		chassis_dmg *= 0.5
	hp -= chassis_dmg
	if hit_pos != Vector3.ZERO and punctured_wheel < 0 and chassis_dmg > 2.0:
		var hit_loc_b: Vector3 = to_local(hit_pos)
		_record_zone_damage(hit_loc_b, clampf(chassis_dmg / maxf(max_hp, 1.0) * 1.15, 0.012, 0.35))
		_apply_ballistic_component_wear(hit_loc_b, chassis_dmg)
	else:
		_sync_damage_visuals()
	if attacker == GameState.player:
		GameState.notify_hit(hp <= 0.0)
		if hp > 0.0 and has_ai_driver and domain == "land" and punctured_wheel < 0:
			trigger_player_crash_incident(maxf(8.5, amount * 0.35), hit_pos, amount >= 18.0)
	if hp <= 0.0:
		_explode(attacker)
	elif hp <= max_hp * 0.25 and not is_on_fire:
		_ignite_fire(attacker)


func apply_melee_vehicle_damage(amount: float, hit_pos: Vector3, attacker: Node = null, can_cut_tire: bool = false) -> void:
	if is_destroyed:
		return
	if _is_proof_against("melee"):
		return
	if is_tank():
		return
	if doors_locked and amount >= 8.0:
		doors_locked = false
	var punctured_wheel: int = -1
	if can_cut_tire and domain == "land" and hit_pos != Vector3.ZERO and get_wheel_count() > 0:
		punctured_wheel = try_puncture_wheel_near(hit_pos, Vector3.INF, attacker)
	var chassis_dmg: float = amount * (0.25 if punctured_wheel >= 0 else 0.75)
	if driver_player != null and GameState.hundred_percent_unlocked:
		chassis_dmg *= 0.5
	hp -= chassis_dmg
	if hit_pos != Vector3.ZERO and punctured_wheel < 0:
		var hit_loc_m: Vector3 = to_local(hit_pos)
		_record_zone_damage(hit_loc_m, clampf(chassis_dmg / maxf(max_hp, 1.0) * 1.35, 0.02, 0.28))
		if _has_skel_damage_rig:
			_apply_zone_component_damage(hit_loc_m, clampf(amount * 0.24, 5.5, 11.5), false)
	else:
		_sync_damage_visuals()
	if attacker == GameState.player:
		GameState.notify_hit(hp <= 0.0)
		if hp > 0.0 and has_ai_driver and domain == "land" and punctured_wheel < 0:
			trigger_player_crash_incident(9.0, hit_pos, true)
	if hp <= 0.0:
		_explode(attacker)
	elif hp <= max_hp * 0.25 and not is_on_fire:
		_ignite_fire(attacker)


func apply_damage(amount: float, hit_pos: Vector3, attacker: Node = null, damage_kind: String = "explosion") -> void:
	if is_destroyed:
		return
	if _is_proof_against(damage_kind):
		return
	if is_tank() and amount < 180.0:
		return
	if GameState.hundred_percent_unlocked and GameState.player != null and is_instance_valid(GameState.player) and GameState.player.get("current_vehicle") == self:
		amount *= 0.5
	hp -= amount
	if hit_pos != Vector3.ZERO and amount > 4.0:
		var hit_loc_d: Vector3 = to_local(hit_pos)
		_record_zone_damage(hit_loc_d, clampf(amount / maxf(max_hp, 1.0) * 1.25, 0.015, 0.48))
		if _has_skel_damage_rig and amount >= 45.0:
			_apply_zone_component_damage(hit_loc_d, clampf(amount * 0.12, 7.5, 18.0), false)
	else:
		_sync_damage_visuals()
	if attacker == GameState.player:
		GameState.notify_hit(hp <= 0.0)
		if hp > 0.0 and has_ai_driver and domain == "land":
			trigger_player_crash_incident(maxf(8.5, amount * 0.35), hit_pos, amount >= 22.0)
	if hp <= 0.0:
		_explode(attacker)
	elif hp <= max_hp * 0.25 and not is_on_fire:
		_ignite_fire(attacker)


func _ignite_fire(attacker: Node) -> void:
	if is_on_fire or is_destroyed or is_submerged or _is_proof_against("fire"):
		return
	is_on_fire = true
	_eject_ai_passengers()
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
	AudioManager.play_sfx_3d("crash", global_position, -4.5, 0.78, 62.0, 10.0)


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


func _emit_progressive_engine_smoke(_delta: float) -> void:
	if is_destroyed or is_submerged or is_on_fire:
		return
	var hp_ratio: float = hp / maxf(max_hp, 1.0)
	if hp_ratio >= 0.65:
		return
	if _smoke_timer > 0.0:
		return
	var eng_pos: Vector3 = _get_engine_smoke_world_pos() + Vector3(randf_range(-0.22, 0.22), 0.0, randf_range(-0.22, 0.22))
	if hp_ratio < 0.34:
		_smoke_timer = 0.11
		_spawn_puff(eng_pos, Color(0.14, 0.14, 0.16, 0.72), randf_range(0.85, 1.25))
		if _engine_spark_cd <= 0.0:
			_engine_spark_cd = randf_range(0.65, 1.45)
			var w_n: Node = get_parent()
			if w_n != null:
				WeaponSystem.spawn_impact_sparks(w_n, eng_pos - Vector3(0.0, 0.22, 0.0), Color(0.65, 0.86, 1.0))
	elif hp_ratio < 0.50:
		_smoke_timer = 0.16
		_spawn_puff(eng_pos, Color(0.46, 0.47, 0.50, 0.50), randf_range(0.68, 0.98))
	else:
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
	var wc_tex: Texture2D = VCAssetLoader.load_texture("res://assets/vc/fx/wincrack_32.png")
	if wc_tex != null:
		_cracked_glass_tex = wc_tex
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
	if _damage_unit_quad_mesh == null:
		_damage_unit_quad_mesh = QuadMesh.new()
		_damage_unit_quad_mesh.size = Vector2.ONE
	_windshield_crack_mi.mesh = _damage_unit_quad_mesh
	_windshield_crack_mi.scale = Vector3(sz.x * 0.46, sz.y * 0.26, 1.0)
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
	_hood_scorch_mi.mesh = _damage_unit_quad_mesh
	_hood_scorch_mi.scale = Vector3(sz.x * 0.62, sz.z * 0.22, 1.0)
	_hood_scorch_mi.material_override = _hood_scorch_mat
	_hood_scorch_mi.position = Vector3(0.0, sz.y * (0.64 if vehicle_type == "vice_suv" else 0.58), -sz.z * 0.34)
	_hood_scorch_mi.rotation_degrees = Vector3(-84.0, 0.0, 0.0)
	_hood_scorch_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_damage_fx_root.add_child(_hood_scorch_mi)
	_bumper_sag_mi = null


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

	if domain == "land" and not is_motorcycle() and not is_tank() and not _has_skel_damage_rig:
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
	# 车辆底朝天翻车超过 2.0 秒自动引擎起火
	var eff_up_y: float = visual_root.global_transform.basis.y.y if (visual_root != null and is_instance_valid(visual_root)) else global_transform.basis.y.y
	if domain == "land" and not is_motorcycle() and (eff_up_y < 0.20 or absf(_rollover_angle) > 2.22) and absf(current_speed) < 3.5:
		_upside_down_timer += delta
		if has_ai_driver:
			eject_driver_for_carjack(0)
			_eject_ai_passengers()
		if _upside_down_timer >= 2.0 and not is_on_fire:
			_ignite_fire(driver_player)
	else:
		_upside_down_timer = maxf(0.0, _upside_down_timer - delta * 2.0)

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
				AudioManager.play_sfx_3d("ped_hit_car", global_position, clampf(-9.5 + spd * 0.32, -9.0, -2.5), randf_range(0.92, 1.08), 46.0, 9.0)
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
	var was_police_heli: bool = (vehicle_type in ["police_maverick", "vcpd_heli"] and ai_mode == "POLICE_HELI")
	if vehicle_type == "mr_whoopee":
		mr_whoopee_jingle_active = false
		AudioManager.update_icecream_jingle(false)
		GameState.ice_cream_deals_session = 0
	is_destroyed = true
	if GameState.mission_manager != null and is_instance_valid(GameState.mission_manager) and GameState.mission_manager.has_method("notify_rampage_vehicle_destroyed"):
		GameState.mission_manager.call("notify_rampage_vehicle_destroyed", self, attacker)
	if domain == "air":
		GameState.aircraft_destroyed += 1
		GameState.property_destroyed_value += monetary_value
	elif domain == "water":
		GameState.boats_destroyed += 1
		GameState.property_destroyed_value += monetary_value
	else:
		GameState.road_vehicles_destroyed += 1
		GameState.property_destroyed_value += monetary_value
	has_ai_driver = false
	_sync_ai_driver_visual()
	hp = 0.0
	dmg_front = 1.0
	front_crumple = 1.0
	headlight_broken = [true, true]
	if _has_skel_damage_rig:
		_crumple_all_components_on_explosion()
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

	if driver_player != null and is_instance_valid(driver_player):
		if vehicle_type in ["rc_bandit", "rc_baron", "rc_goblin", "rc_raider"] and driver_player.has_method("end_rc_remote_session"):
			driver_player.call("end_rc_remote_session")
			driver_player = null
		elif driver_player.has_method("force_eject_from_explosion"):
			driver_player.call("force_eject_from_explosion")
			driver_player = null

	if was_police_heli and attacker == GameState.player:
		GameState.ensure_min_wanted_stars(4, 110.0, "当空击落 VCPD 警用直升机", global_position, true)
		GameState.show_banner("CHOPPER DOWN!", "已击落 VCPD 猎鹰探照灯直升机！", Color(1.0, 0.52, 0.18))

	var world_n: Node3D = get_parent() as Node3D
	if world_n != null:
		WeaponSystem.spawn_explosion(world_n, global_position + Vector3(0.0, 1.0, 0.0), 12.8, 320.0, attacker)


func get_cockpit_eye_world_transform() -> Transform3D:
	if visual_root != null and is_instance_valid(visual_root):
		return visual_root.global_transform * Transform3D(Basis.IDENTITY, cockpit_eye_local)
	return global_transform * Transform3D(Basis.IDENTITY, cockpit_eye_local)


func _compute_police_heli_ai(delta: float) -> Vector4:
	if GameState.player == null or not is_instance_valid(GameState.player):
		return Vector4(0.0, 0.0, 0.0, 0.0)

	var p_pos: Vector3 = GameState.player.global_position
	if ai_mode == "POLICE_HELI" and GameState.wanted_level <= 0:
		_cleanup_heli_rappel()
		ai_mode = "POLICE_HELI_RETREAT"

	if _heli_rappel_cd > 0.0:
		_heli_rappel_cd = maxf(0.0, _heli_rappel_cd - delta)
	if _heli_rappel_timer > 0.0:
		return _tick_heli_swat_rappel(delta, p_pos)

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

	# 4 星及以上通缉：猎鹰警直在玩家低速/步行且下方为干燥街面时悬停投放 4 名特警沿绳索滑降包抄！
	if (
		GameState.wanted_level >= 4
		and vehicle_type in ["police_maverick", "vcpd_heli"]
		and _heli_rappel_cd <= 0.0
		and GameState.in_police_sight
		and p_spd < 9.5
		and player_dist_flat < 36.0
		and not GameState.is_water_xz(global_position.x, global_position.z)
	):
		var active_pol: int = get_tree().get_nodes_in_group("police_units").size()
		if active_pol < 14:
			var ground_hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(global_position - Vector3(0.0, 1.2, 0.0), Vector3(global_position.x, -4.0, global_position.z), 1))
			if not ground_hit.is_empty():
				var gy_drop: float = float((ground_hit["position"] as Vector3).y)
				var drop_h: float = global_position.y - gy_drop
				if gy_drop > -0.2 and drop_h >= 10.5 and drop_h <= 30.0:
					_begin_heli_swat_rappel(gy_drop)

	# 3 星及以上通缉：舱门特警射手仅在真正目视锁定且视线无建筑遮挡时向地面目标发射可见曳光压制点射
	_heli_burst_cd -= delta
	if GameState.wanted_level >= 3 and vehicle_type in ["police_maverick", "vcpd_heli"] and GameState.in_police_sight and _heli_burst_cd <= 0.0 and player_dist_flat < 78.0:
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
	AudioManager.play_sfx_3d("smg", muzzle, -7.5, randf_range(0.90, 1.04), 110.0, 16.0)
	if not hit.is_empty():
		var hp_pt: Vector3 = hit["position"]
		WeaponSystem.spawn_tracer(world_root, muzzle, hp_pt, Color(1.0, 0.88, 0.42))
		var col_obj: Object = hit["collider"]
		if col_obj is VehicleActor:
			(col_obj as VehicleActor).apply_ballistic_damage(4.5, hp_pt, muzzle, self)
		elif col_obj != null and col_obj.has_method("apply_damage"):
			col_obj.call("apply_damage", 4.5, hp_pt, self)
	else:
		WeaponSystem.spawn_tracer(world_root, muzzle, end_pt, Color(1.0, 0.88, 0.42))


func _begin_heli_swat_rappel(ground_y: float) -> void:
	_cleanup_heli_rappel()
	_heli_rappel_cd = 28.0
	_heli_rappel_timer = 3.2
	_heli_rappel_ground_y = ground_y
	_heli_rappel_anchor = Vector3(global_position.x, maxf(ground_y + 15.5, global_position.y), global_position.z)
	if _rappel_rope_mat == null:
		_rappel_rope_mat = StandardMaterial3D.new()
		_rappel_rope_mat.albedo_color = Color(0.09, 0.09, 0.11)
		_rappel_rope_mat.roughness = 0.85
	if _rappel_rope_cyl_mesh == null:
		_rappel_rope_cyl_mesh = CylinderMesh.new()
		_rappel_rope_cyl_mesh.top_radius = 0.028
		_rappel_rope_cyl_mesh.bottom_radius = 0.028
		_rappel_rope_cyl_mesh.height = 1.0
		_rappel_rope_cyl_mesh.radial_segments = 6
	for side_s: float in [-1.05, 1.05]:
		var rope_mi := MeshInstance3D.new()
		rope_mi.mesh = _rappel_rope_cyl_mesh
		rope_mi.material_override = _rappel_rope_mat
		rope_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(rope_mi)
		_heli_rappel_ropes.append(rope_mi)
	if GameState.spawner != null and GameState.spawner.has_method("spawn_npc"):
		for idx_s: int in range(4):
			var side_i: int = idx_s % 2
			var delay_t: float = 0.55 * float(idx_s >> 1) + 0.12 * float(side_i)
			var swat_u: Object = GameState.spawner.call("spawn_npc", "swat", global_position + global_transform.basis.x * (-1.05 if side_i == 0 else 1.05) - Vector3(0.0, 1.2, 0.0))
			if swat_u is NpcActor:
				var sn := swat_u as NpcActor
				sn.collision_layer = 0
				sn.velocity = Vector3.ZERO
				sn.ai_state = "combat"
				if GameState.player != null and is_instance_valid(GameState.player):
					sn._combat_enemy = GameState.player
				_heli_rappellers.append({
					"npc": sn,
					"side": -1.05 if side_i == 0 else 1.05,
					"delay": delay_t,
					"prog": 0.0,
					"landed": false,
				})


func _tick_heli_swat_rappel(delta: float, p_pos: Vector3) -> Vector4:
	if is_destroyed:
		_cleanup_heli_rappel()
		return Vector4.ZERO
	_heli_rappel_timer -= delta
	var skid_y: float = global_position.y - 1.15
	var rope_len: float = maxf(2.0, skid_y - _heli_rappel_ground_y)
	for r_i: int in range(_heli_rappel_ropes.size()):
		var r_mi: MeshInstance3D = _heli_rappel_ropes[r_i]
		if r_mi != null and is_instance_valid(r_mi):
			var side_x: float = -1.05 if r_i == 0 else 1.05
			var top_w: Vector3 = global_position + global_transform.basis.x * side_x - Vector3(0.0, 1.15, 0.0)
			var bot_w := Vector3(top_w.x, _heli_rappel_ground_y, top_w.z)
			r_mi.global_position = (top_w + bot_w) * 0.5
			r_mi.global_rotation = Vector3.ZERO
			r_mi.scale = Vector3(1.0, rope_len, 1.0)
	var all_landed: bool = true
	for entry: Dictionary in _heli_rappellers:
		if bool(entry["landed"]):
			continue
		var sn: NpcActor = entry["npc"] as NpcActor
		if sn == null or not is_instance_valid(sn) or sn.is_dead:
			entry["landed"] = true
			continue
		all_landed = false
		var d_rem: float = float(entry["delay"]) - delta
		entry["delay"] = d_rem
		var side_x2: float = float(entry["side"])
		var top_p: Vector3 = global_position + global_transform.basis.x * side_x2 - Vector3(0.0, 1.25, 0.0)
		if d_rem > 0.0:
			sn.global_position = top_p
			sn.velocity = Vector3.ZERO
			continue
		var pr: float = clampf(float(entry["prog"]) + delta * 0.58, 0.0, 1.0)
		entry["prog"] = pr
		var cur_y: float = lerpf(top_p.y, _heli_rappel_ground_y + 0.12, pr)
		sn.global_position = Vector3(top_p.x, cur_y, top_p.z)
		sn.velocity = Vector3.ZERO
		if sn.visuals != null and is_instance_valid(sn.visuals):
			sn.visuals.animate(delta, 0.0, false, 0.0, 0.0, 0.0, false, "abseil")
		if pr >= 1.0:
			entry["landed"] = true
			sn.collision_layer = 8
			sn.ai_state = "combat"
			if GameState.player != null and is_instance_valid(GameState.player):
				sn._combat_enemy = GameState.player
	if all_landed or _heli_rappel_timer <= 0.0:
		_cleanup_heli_rappel()
	var fwd := Vector3(-sin(rotation.y), 0.0, -cos(rotation.y))
	var right := Vector3(cos(rotation.y), 0.0, -sin(rotation.y))
	var to_anchor := Vector3(_heli_rappel_anchor.x - global_position.x, 0.0, _heli_rappel_anchor.z - global_position.z)
	var to_p := Vector3(p_pos.x - global_position.x, 0.0, p_pos.z - global_position.z)
	var yaw_cmd: float = clampf(-right.dot(to_p.normalized() if to_p.length() > 1.0 else fwd) * 1.8, -0.7, 0.7)
	var thr_cmd: float = clampf(to_anchor.dot(fwd) * 0.08, -0.35, 0.35)
	var str_cmd: float = clampf(to_anchor.dot(right) * 0.08, -0.35, 0.35)
	var lift_cmd: float = clampf((_heli_rappel_anchor.y - global_position.y) * 0.22, -0.65, 0.85)
	return Vector4(thr_cmd, yaw_cmd, str_cmd, lift_cmd)


func _cleanup_heli_rappel() -> void:
	_heli_rappel_timer = 0.0
	for r_mi: MeshInstance3D in _heli_rappel_ropes:
		if r_mi != null and is_instance_valid(r_mi):
			r_mi.queue_free()
	_heli_rappel_ropes.clear()
	for entry: Dictionary in _heli_rappellers:
		var sn: NpcActor = entry.get("npc") as NpcActor
		if sn != null and is_instance_valid(sn) and not sn.is_dead:
			sn.collision_layer = 8
	_heli_rappellers.clear()


func _update_police_heli_searchlight(delta: float) -> void:
	if is_destroyed:
		return

	# 1. 机腹红蓝高频警务爆闪灯
	_update_siren_strobe(delta)

	# 2. 万向高能体积探照灯光束 + 地面实时追踪圆斑
	if searchlight_gimbal == null or searchlight_spot == null or searchlight_beam_pivot == null:
		return

	var beam_should_on: bool = ((ai_mode == "POLICE_HELI" and vehicle_type in ["police_maverick", "vcpd_heli"]) or (driver_player != null and vehicle_type in ["police_maverick", "chopper", "vcpd_heli"] and (player_siren_active or GameState.night_factor > 0.25)))
	if not beam_should_on:
		searchlight_spot.visible = false
		searchlight_beam_pivot.visible = false
		if searchlight_ground_disc != null:
			searchlight_ground_disc.visible = false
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

	if searchlight_ground_disc != null:
		searchlight_ground_disc.visible = has_surface_hit
		if has_surface_hit:
			searchlight_ground_disc.global_position = hit_pt + Vector3(0.0, 0.10, 0.0)
			searchlight_ground_disc.global_rotation = Vector3.ZERO
			searchlight_ground_disc.scale = Vector3(cone_w * 0.85, 1.0, cone_w * 0.85)
			if searchlight_disc_mat != null:
				searchlight_disc_mat.albedo_color = Color(0.92, 0.98, 1.0, lerpf(0.48, 0.92, night_boost))

	# 探照灯光斑照中玩家周围搜索圈（且未被桥底/车库屋顶遮挡）时，持续锁定警方视野冷却计时！
	if ai_mode == "POLICE_HELI" and p_node != null and is_instance_valid(p_node):
		if hit_pt.distance_to(p_node.global_position) < 20.0:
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


func get_part_damage_state(slot_id: String) -> int:
	return int(_part_damage_state.get(slot_id, 0))


func _get_part_max_state(slot_id: String) -> int:
	if slot_id in ["bonnet", "boot", "door_lf", "door_rf", "door_lr", "door_rr"]:
		return 3
	if slot_id in ["bump_front", "bump_rear", "windscreen"]:
		return 2
	return 1


func _reset_component_damage_states() -> void:
	_part_damage_state.clear()
	_part_hinge_angle.clear()
	_part_hinge_vel.clear()
	if not _has_skel_damage_rig or _damage_skel == null or not is_instance_valid(_damage_skel):
		return
	var parts: Dictionary = _damage_rig.get("parts", {}) as Dictionary
	for slot_k: Variant in parts.keys():
		var slot_id: String = String(slot_k)
		_part_damage_state[slot_id] = 0
		_part_hinge_angle[slot_id] = 0.0
		_part_hinge_vel[slot_id] = 0.0
		var info: Dictionary = parts[slot_id] as Dictionary
		var h_bone: int = int(info.get("hinge_bone", -1))
		if h_bone >= 0:
			var rest_xf: Transform3D = info.get("rest_xf", Transform3D.IDENTITY) as Transform3D
			_damage_skel.set_bone_pose_position(h_bone, rest_xf.origin)
			_damage_skel.set_bone_pose_rotation(h_bone, rest_xf.basis.get_rotation_quaternion())
			_damage_skel.set_bone_pose_scale(h_bone, Vector3.ONE)
		var ok_bones_r: PackedInt32Array = info.get("ok_bones", PackedInt32Array())
		var dam_bones_r: PackedInt32Array = info.get("dam_bones", PackedInt32Array())
		for ob: int in ok_bones_r:
			_damage_skel.set_bone_pose_scale(ob, Vector3.ONE)
		for db: int in dam_bones_r:
			_damage_skel.set_bone_pose_scale(db, CarMeshBuilder.HIDDEN_PART_BONE_SCALE)


func _set_part_damage_state(slot_id: String, target_state: int, spawn_debris: bool = true, impact_speed: float = 10.0) -> void:
	if not _has_skel_damage_rig or _damage_skel == null or not is_instance_valid(_damage_skel):
		return
	var parts: Dictionary = _damage_rig.get("parts", {}) as Dictionary
	if not parts.has(slot_id):
		return
	var max_st: int = _get_part_max_state(slot_id)
	var clamped: int = clampi(target_state, 0, max_st)
	var cur_st: int = int(_part_damage_state.get(slot_id, 0))
	if clamped <= cur_st:
		return
	var info: Dictionary = parts[slot_id] as Dictionary
	var ok_bones: PackedInt32Array = info.get("ok_bones", PackedInt32Array())
	var dam_bones: PackedInt32Array = info.get("dam_bones", PackedInt32Array())
	_part_damage_state[slot_id] = clamped

	if clamped == max_st and slot_id not in ["wing_lf", "wing_rf", "wing_lr", "wing_rr"]:
		if spawn_debris and slot_id != "windscreen":
			_spawn_detached_flying_part(slot_id, info, cur_st, impact_speed)
		elif spawn_debris and slot_id == "windscreen" and get_parent() != null:
			var ws_p: Vector3 = to_global(Vector3(0.0, 0.92, -0.55))
			WeaponSystem.spawn_impact_sparks(get_parent(), ws_p, Color(0.90, 0.96, 1.0))
			AudioManager.play_sfx_3d("glass_break", ws_p, -3.5, randf_range(0.95, 1.12), 42.0, 8.0)
		for ob: int in ok_bones:
			_damage_skel.set_bone_pose_scale(int(ob), CarMeshBuilder.HIDDEN_PART_BONE_SCALE)
		for db: int in dam_bones:
			_damage_skel.set_bone_pose_scale(int(db), CarMeshBuilder.HIDDEN_PART_BONE_SCALE)
		return

	var use_dam_mesh: bool = false
	if slot_id in ["bonnet", "boot", "door_lf", "door_rf", "door_lr", "door_rr"]:
		use_dam_mesh = (clamped >= 2) and not dam_bones.is_empty()
		var kick_vel: float = clampf(impact_speed * 0.16, 1.4, 4.2)
		_part_hinge_vel[slot_id] = float(_part_hinge_vel.get(slot_id, 0.0)) + kick_vel
	else:
		use_dam_mesh = (clamped >= 1) and not dam_bones.is_empty()
		if slot_id in ["bump_front", "bump_rear"]:
			_part_hinge_vel[slot_id] = float(_part_hinge_vel.get(slot_id, 0.0)) + clampf(impact_speed * 0.12, 0.9, 2.8)
		elif slot_id == "windscreen" and spawn_debris:
			AudioManager.play_sfx_3d("glass_break", global_position + Vector3(0.0, 0.9, 0.0), -5.5, randf_range(0.92, 1.08), 36.0, 7.0)

	for ob2: int in ok_bones:
		_damage_skel.set_bone_pose_scale(int(ob2), CarMeshBuilder.HIDDEN_PART_BONE_SCALE if use_dam_mesh else Vector3.ONE)
	for db2: int in dam_bones:
		_damage_skel.set_bone_pose_scale(int(db2), Vector3.ONE if use_dam_mesh else CarMeshBuilder.HIDDEN_PART_BONE_SCALE)


func _advance_part_damage(slot_id: String, step: int, min_target: int, impact_speed: float) -> void:
	var cur_st: int = int(_part_damage_state.get(slot_id, 0))
	var next_st: int = maxi(cur_st + step, min_target)
	_set_part_damage_state(slot_id, next_st, true, impact_speed)


func _apply_zone_component_damage(local_hit: Vector3, eff_speed: float, is_scrape: bool) -> void:
	if not _has_skel_damage_rig:
		return
	var min_spd: float = 10.5 if is_scrape else 4.8
	if eff_speed < min_spd:
		return
	var sz: Vector3 = ARCHETYPES.get(vehicle_type, ARCHETYPES["infernus"])["size"]
	var hx: float = maxf(sz.x * 0.5, 0.75)
	var hz: float = maxf(sz.z * 0.5, 1.40)
	var parts: Dictionary = _damage_rig.get("parts", {}) as Dictionary
	var is_left: bool = local_hit.x <= 0.0
	var abs_x: float = absf(local_hit.x)

	# 1. 前向与前角碰撞
	if local_hit.z < -hz * 0.42:
		if not is_scrape:
			var bump_step: int = 2 if eff_speed >= 19.5 else 1
			_advance_part_damage("bump_front", bump_step, 1, eff_speed)
		if abs_x >= hx * 0.22:
			_set_part_damage_state("wing_lf" if is_left else "wing_rf", 1, true, eff_speed)
		elif eff_speed >= 11.5:
			_set_part_damage_state("wing_lf", 1, true, eff_speed)
			_set_part_damage_state("wing_rf", 1, true, eff_speed)
		if not is_scrape and eff_speed >= 7.2:
			var hood_cur: int = get_part_damage_state("bonnet")
			if eff_speed >= 21.0 or (hood_cur >= 2 and eff_speed >= 13.2):
				_set_part_damage_state("bonnet", 3, true, eff_speed)
			elif eff_speed >= 10.2 or hood_cur >= 1:
				_set_part_damage_state("bonnet", 2, true, eff_speed)
			else:
				_set_part_damage_state("bonnet", 1, true, eff_speed)
		if not is_scrape and eff_speed >= 12.8:
			var ws_cur: int = get_part_damage_state("windscreen")
			if ws_cur >= 1 and eff_speed >= 16.5:
				_set_part_damage_state("windscreen", 2, true, eff_speed)
			else:
				_set_part_damage_state("windscreen", 1, true, eff_speed)
		return

	# 2. 后向与后角碰撞
	if local_hit.z > hz * 0.42:
		if not is_scrape:
			var rb_step: int = 2 if eff_speed >= 19.5 else 1
			_advance_part_damage("bump_rear", rb_step, 1, eff_speed)
		if abs_x >= hx * 0.22:
			_set_part_damage_state("wing_lr" if is_left else "wing_rr", 1, true, eff_speed)
		elif eff_speed >= 11.5:
			_set_part_damage_state("wing_lr", 1, true, eff_speed)
			_set_part_damage_state("wing_rr", 1, true, eff_speed)
		if not is_scrape and eff_speed >= 7.5:
			var boot_cur: int = get_part_damage_state("boot")
			if eff_speed >= 21.0 or (boot_cur >= 2 and eff_speed >= 13.5):
				_set_part_damage_state("boot", 3, true, eff_speed)
			elif eff_speed >= 10.5 or boot_cur >= 1:
				_set_part_damage_state("boot", 2, true, eff_speed)
			else:
				_set_part_damage_state("boot", 1, true, eff_speed)
		return

	# 3. 车门与侧翼子板碰撞/擦挂
	var door_slot: String = ""
	if local_hit.z > 0.16:
		var cand_r: String = "door_lr" if is_left else "door_rr"
		door_slot = cand_r if parts.has(cand_r) else ("door_lf" if is_left else "door_rf")
	else:
		door_slot = "door_lf" if is_left else "door_rf"
	var d_cur: int = get_part_damage_state(door_slot)
	if not is_scrape and (eff_speed >= 20.5 or (d_cur >= 2 and eff_speed >= 13.0)):
		_set_part_damage_state(door_slot, 3, true, eff_speed)
	elif eff_speed >= 8.2 or d_cur >= 1:
		_set_part_damage_state(door_slot, 2, true, eff_speed)
	else:
		_set_part_damage_state(door_slot, 1, true, eff_speed)
	if local_hit.z < -hz * 0.18:
		_set_part_damage_state("wing_lf" if is_left else "wing_rf", 1, true, eff_speed)
	elif local_hit.z > hz * 0.18:
		_set_part_damage_state("wing_lr" if is_left else "wing_rr", 1, true, eff_speed)


func _apply_ballistic_component_wear(local_hit: Vector3, dmg_amt: float) -> void:
	if not _has_skel_damage_rig:
		return
	var sz: Vector3 = ARCHETYPES.get(vehicle_type, ARCHETYPES["infernus"])["size"]
	var hz: float = maxf(sz.z * 0.5, 1.4)
	if local_hit.y >= sz.y * 0.50 and local_hit.z >= -hz * 0.52 and local_hit.z <= 0.05:
		var ws_st: int = get_part_damage_state("windscreen")
		if ws_st == 0 and dmg_amt >= 12.0:
			_set_part_damage_state("windscreen", 1, true, 9.0)
		elif ws_st == 1 and dmg_amt >= 42.0:
			_set_part_damage_state("windscreen", 2, true, 14.0)
	if hp < max_hp * 0.62 and dmg_amt >= 22.0:
		_apply_zone_component_damage(local_hit, clampf(dmg_amt * 0.22, 6.5, 12.0), false)


func _crumple_all_components_on_explosion() -> void:
	if not _has_skel_damage_rig:
		return
	var parts: Dictionary = _damage_rig.get("parts", {}) as Dictionary
	for slot_k: Variant in parts.keys():
		var slot_id: String = String(slot_k)
		var cur_st: int = get_part_damage_state(slot_id)
		var max_st: int = _get_part_max_state(slot_id)
		if cur_st >= max_st:
			continue
		if slot_id == "bonnet" and cur_st < 3:
			_set_part_damage_state("bonnet", 3, true, 16.0)
		elif slot_id in ["boot", "door_lf", "door_rf", "door_lr", "door_rr"]:
			_set_part_damage_state(slot_id, 2, false, 10.0)
		elif slot_id == "windscreen":
			_set_part_damage_state("windscreen", 2, false, 10.0)
		else:
			_set_part_damage_state(slot_id, 1, false, 10.0)


func _animate_skeletal_damage_panels(delta: float) -> void:
	var parts: Dictionary = _damage_rig.get("parts", {}) as Dictionary
	var abs_spd: float = absf(current_speed)
	var spd_norm: float = clampf(abs_spd / 32.0, 0.0, 1.0)
	var t_sec: float = float(Time.get_ticks_msec()) * 0.001

	for slot_id: String in ["door_lf", "door_rf", "door_lr", "door_rr", "bonnet", "boot", "bump_front", "bump_rear"]:
		if not parts.has(slot_id):
			continue
		var info: Dictionary = parts[slot_id] as Dictionary
		var h_bone: int = int(info.get("hinge_bone", -1))
		if h_bone < 0:
			continue
		var st: int = int(_part_damage_state.get(slot_id, 0))
		var max_st: int = _get_part_max_state(slot_id)
		if st >= max_st:
			continue
		var rest_xf: Transform3D = info.get("rest_xf", Transform3D.IDENTITY) as Transform3D
		var rest_q: Quaternion = rest_xf.basis.get_rotation_quaternion()

		if slot_id.begins_with("door_"):
			if (handling_flags & VehicleCatalog.FLAG_NO_DOORS) != 0:
				continue
			var is_left_d: bool = slot_id.ends_with("_lf") or slot_id.ends_with("_lr")
			var is_front_d: bool = slot_id.ends_with("_lf") or slot_id.ends_with("_rf")
			var open_sign: float = -1.0 if is_left_d else 1.0
			var cur_ang: float = float(_part_hinge_angle.get(slot_id, 0.0))
			var cur_vel: float = float(_part_hinge_vel.get(slot_id, 0.0))
			var entry_open: bool = is_front_d and ((_door_l_timer > 0.0) if is_left_d else (_door_r_timer > 0.0))
			if entry_open:
				cur_ang = lerpf(cur_ang, deg_to_rad(52.0), clampf(delta * 11.0, 0.0, 1.0))
				cur_vel = 0.0
			elif st == 0:
				cur_ang = lerpf(cur_ang, 0.0, clampf(delta * 12.0, 0.0, 1.0))
				cur_vel = 0.0
			else:
				var max_open: float = deg_to_rad(18.0 if st == 1 else 38.0)
				var rest_ajar: float = deg_to_rad(3.5 if st == 1 else 8.5)
				var lat_force: float = (-lateral_g if is_left_d else lateral_g) * 5.6
				var brake_force: float = (-longitudinal_g) * 2.4
				var spring_f: float = (rest_ajar - cur_ang) * 9.5
				cur_vel = (cur_vel + (lat_force + brake_force + spring_f) * delta) * exp(-4.2 * delta)
				cur_ang += cur_vel * delta
				if cur_ang < 0.0:
					cur_ang = 0.0
					cur_vel = absf(cur_vel) * 0.28
				elif cur_ang > max_open:
					cur_ang = max_open
					cur_vel = -absf(cur_vel) * 0.32
			_part_hinge_angle[slot_id] = cur_ang
			_part_hinge_vel[slot_id] = cur_vel
			_damage_skel.set_bone_pose_rotation(h_bone, rest_q * Quaternion(Vector3.UP, open_sign * cur_ang))

		elif slot_id == "bonnet" or slot_id == "boot":
			var lift_sign: float = float(info.get("lift_sign", 1.0))
			if slot_id == "bonnet" and (handling_flags & VehicleCatalog.FLAG_REV_BONNET) != 0:
				lift_sign = -lift_sign
			elif slot_id == "boot" and (handling_flags & (VehicleCatalog.FLAG_TAILGATE_BOOT | VehicleCatalog.FLAG_HANGING_BOOT)) != 0:
				lift_sign = -lift_sign
			var cur_h: float = float(_part_hinge_angle.get(slot_id, 0.0))
			var vel_h: float = float(_part_hinge_vel.get(slot_id, 0.0))
			if slot_id == "boot" and trunk_open:
				cur_h = lerpf(cur_h, deg_to_rad(48.0), clampf(delta * 10.0, 0.0, 1.0))
				vel_h = 0.0
			elif st == 0 or (slot_id == "boot" and (handling_flags & VehicleCatalog.FLAG_NOSWING_BOOT) != 0):
				cur_h = lerpf(cur_h, 0.0, clampf(delta * 12.0, 0.0, 1.0))
				vel_h = 0.0
			else:
				var max_lift: float = deg_to_rad(15.0 if st == 1 else 34.0)
				var base_ajar: float = deg_to_rad(4.0 if st == 1 else 10.5)
				var wind_lift: float = (
					spd_norm * deg_to_rad(9.0 if st == 1 else 18.0) + sin(t_sec * (11.0 + spd_norm * 9.0)) * deg_to_rad(3.2) * spd_norm
					if (slot_id == "bonnet" and current_speed > 2.5)
					else (spd_norm * deg_to_rad(6.0) if (slot_id == "boot" and abs_spd > 4.0) else 0.0)
				)
				var bump_drive: float = absf(_impact_pitch_vel) * 0.45
				var target_h: float = clampf(base_ajar + wind_lift, 0.0, max_lift)
				vel_h = (vel_h + ((target_h - cur_h) * 26.0 + bump_drive) * delta) * exp(-5.4 * delta)
				cur_h = clampf(cur_h + vel_h * delta, 0.0, max_lift)
			_part_hinge_angle[slot_id] = cur_h
			_part_hinge_vel[slot_id] = vel_h
			_damage_skel.set_bone_pose_rotation(h_bone, rest_q * Quaternion(Vector3.RIGHT, lift_sign * cur_h))

		elif slot_id == "bump_front" or slot_id == "bump_rear":
			if st == 0:
				_damage_skel.set_bone_pose_position(h_bone, rest_xf.origin)
				_damage_skel.set_bone_pose_rotation(h_bone, rest_q)
			else:
				var wobble_v: float = float(_part_hinge_vel.get(slot_id, 0.0))
				wobble_v = move_toward(wobble_v, 0.0, delta * 4.5)
				_part_hinge_vel[slot_id] = wobble_v
				var tilt_side: float = -1.0 if dmg_left >= dmg_right else 1.0
				var bounce: float = sin(t_sec * 16.0) * (0.018 * spd_norm + wobble_v * 0.012)
				var sag_rot := Quaternion.from_euler(Vector3(
					deg_to_rad((5.5 if slot_id == "bump_front" else -5.5)) + bounce,
					deg_to_rad(2.5 * tilt_side),
					deg_to_rad(5.2 * tilt_side) + bounce * 0.6
				))
				_damage_skel.set_bone_pose_position(h_bone, rest_xf.origin + Vector3(0.0, -0.045 - absf(bounce) * 0.3, 0.0))
				_damage_skel.set_bone_pose_rotation(h_bone, rest_q * sag_rot)


func _spawn_detached_flying_part(slot_id: String, info: Dictionary, prev_state: int, impact_speed: float) -> void:
	if _damage_mesh_inst == null or not is_instance_valid(_damage_mesh_inst):
		return
	var world_parent: Node3D = get_parent() as Node3D
	if world_parent == null:
		return
	var dam_bones: PackedInt32Array = info.get("dam_bones", PackedInt32Array())
	var ok_bones: PackedInt32Array = info.get("ok_bones", PackedInt32Array())
	var target_bones: PackedInt32Array = dam_bones if (not dam_bones.is_empty() and (prev_state >= 1 or slot_id in ["bump_front", "bump_rear"])) else ok_bones
	if target_bones.is_empty():
		target_bones = dam_bones if not dam_bones.is_empty() else ok_bones
	if target_bones.is_empty():
		return
	var detached_res: Dictionary = CarMeshBuilder.build_detached_part_mesh_instance(_damage_mesh_inst, target_bones)
	var part_mi: MeshInstance3D = detached_res.get("mesh_inst", null) as MeshInstance3D
	if part_mi == null or part_mi.mesh == null:
		return

	var local_center: Vector3 = detached_res.get("centroid", Vector3.ZERO) as Vector3
	var wrapper := DetachedVehiclePart.new()
	wrapper.add_to_group("transient_world_hazards")
	wrapper.add_child(part_mi)
	world_parent.add_child(wrapper)
	var mesh_xf: Transform3D = _damage_mesh_inst.global_transform
	wrapper.global_transform = Transform3D(mesh_xf.basis, mesh_xf * local_center)

	var out_local := Vector3(0.0, 0.65, 0.0)
	if slot_id == "bump_front":
		out_local = Vector3(randf_range(-0.35, 0.35), 0.45, -1.0)
	elif slot_id == "bump_rear":
		out_local = Vector3(randf_range(-0.35, 0.35), 0.45, 1.0)
	elif slot_id == "bonnet":
		out_local = Vector3(randf_range(-0.25, 0.25), 1.05, 0.35)
	elif slot_id == "boot":
		out_local = Vector3(randf_range(-0.25, 0.25), 0.95, 0.45)
	elif slot_id.ends_with("_lf") or slot_id.ends_with("_lr"):
		out_local = Vector3(-1.0, 0.55, randf_range(-0.2, 0.2))
	elif slot_id.ends_with("_rf") or slot_id.ends_with("_rr"):
		out_local = Vector3(1.0, 0.55, randf_range(-0.2, 0.2))

	var launch_spd: float = clampf(impact_speed * 0.38, 3.2, 10.5)
	var world_out: Vector3 = (global_transform.basis * out_local).normalized()
	wrapper.linear_vel = velocity * 0.55 + world_out * launch_spd + Vector3(0.0, randf_range(1.6, 3.4), 0.0)
	wrapper.angular_vel = Vector3(
		randf_range(-6.5, 6.5),
		randf_range(-5.2, 5.2),
		randf_range(-6.5, 6.5)
	)
	wrapper.floor_y = global_position.y + 0.05
	AudioManager.play_sfx_3d("crash_light", wrapper.global_position, -4.5, randf_range(0.88, 1.12), 46.0, 8.0)


func _check_motorcycle_rider_knockoff(impact_speed: float, hit_normal: Vector3, pre_vel: Vector3) -> void:
	if not is_motorcycle() or is_destroyed:
		return
	var is_scooter: bool = vehicle_type in ["faggio", "pizza_boy"]
	var fwd_h := Vector3(-global_transform.basis.z.x, 0.0, -global_transform.basis.z.z).normalized()
	var n_flat := Vector3(hit_normal.x, 0.0, hit_normal.z)
	var frontal_align: float = 0.75
	if n_flat.length_squared() > 0.01:
		frontal_align = clampf(absf(fwd_h.dot(n_flat.normalized())), 0.55, 1.0)
	var eff_impact: float = impact_speed * lerpf(0.76, 1.0, frontal_align) * (0.86 if is_scooter else 1.0)

	if driver_player != null and is_instance_valid(driver_player):
		if eff_impact < 15.2:
			if eff_impact >= 6.5:
				var rv: CharacterVisuals = driver_player.get("visuals") as CharacterVisuals
				if rv != null and is_instance_valid(rv):
					rv.trigger_bike_hit()
			return
		var rider: CharacterBody3D = driver_player
		var throw_dir: Vector3 = pre_vel
		throw_dir.y = 0.0
		if throw_dir.length_squared() < 1.0:
			throw_dir = fwd_h * impact_speed
		var throw_vel: Vector3 = throw_dir.normalized() * clampf(impact_speed * 0.62, 6.8, 15.5) + Vector3(0.0, clampf(impact_speed * 0.18, 2.6, 4.4), 0.0)
		var scrape_dmg: float = clampf((eff_impact - 13.5) * 0.75, 4.0, 16.0)
		if rider.has_method("knock_off_motorcycle"):
			rider.call("knock_off_motorcycle", throw_vel, scrape_dmg)
	elif has_ai_driver and not _carjack_ejected and eff_impact >= 12.2:
		var was_police_b: bool = is_police
		has_ai_driver = false
		_carjack_ejected = true
		_sync_ai_driver_visual()
		if GameState.spawner != null and GameState.spawner.has_method("spawn_ejected_driver"):
			var eject_pos: Vector3 = global_position + Vector3(0.0, 0.85, 0.0) + n_flat * 0.9
			var npc_out: Object = GameState.spawner.call("spawn_ejected_driver", eject_pos, was_police_b, _ai_driver_seed, vehicle_type)
			if npc_out is NpcActor:
				var biker: NpcActor = npc_out as NpcActor
				var push_dir: Vector3 = pre_vel.normalized() if pre_vel.length_squared() > 0.5 else fwd_h
				if biker.has_method("apply_vehicle_hit"):
					biker.apply_vehicle_hit(global_position - push_dir, push_dir * clampf(impact_speed * 0.45, 5.5, 11.0), null)


class DetachedVehiclePart extends Node3D:
	var linear_vel: Vector3 = Vector3.ZERO
	var angular_vel: Vector3 = Vector3.ZERO
	var floor_y: float = 0.05
	var age: float = 0.0
	var bounce_count: int = 0
	var settled: bool = false

	func _process(delta: float) -> void:
		age += delta
		if age >= 8.5:
			queue_free()
			return
		if settled:
			return
		linear_vel.y -= 17.5 * delta
		global_position += linear_vel * delta
		var ang_spd: float = angular_vel.length()
		if ang_spd > 0.01:
			rotate(angular_vel / ang_spd, ang_spd * delta)
		if age < 1.6 and bounce_count < 3 and get_world_3d() != null:
			var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
			var rq := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 0.65, 0.0), global_position + Vector3(0.0, -1.2, 0.0), 1)
			var rhit: Dictionary = space.intersect_ray(rq)
			if not rhit.is_empty():
				floor_y = float(rhit["position"].y) + 0.06
		if global_position.y <= floor_y:
			global_position.y = floor_y
			if absf(linear_vel.y) > 1.35 and bounce_count < 3:
				linear_vel.y = absf(linear_vel.y) * 0.34
				linear_vel.x *= 0.64
				linear_vel.z *= 0.64
				angular_vel *= 0.58
				bounce_count += 1
				if bounce_count == 1:
					AudioManager.play_sfx_3d("crash_light", global_position, -10.5, randf_range(1.05, 1.28), 32.0, 6.0)
			else:
				linear_vel.y = 0.0
				linear_vel.x = move_toward(linear_vel.x, 0.0, 14.0 * delta)
				linear_vel.z = move_toward(linear_vel.z, 0.0, 14.0 * delta)
				angular_vel = angular_vel.move_toward(Vector3.ZERO, 18.0 * delta)
				if Vector2(linear_vel.x, linear_vel.z).length_squared() < 0.02:
					var flat_yaw: float = rotation.y
					rotation = Vector3(0.0, flat_yaw, 0.0)
					settled = true


extends Node3D
class_name CharacterVisuals
## 写实 3D 骨骼蒙皮人物系统
## 汤米·维尔切蒂（夏威夷棕榈花衬衫、水洗牛仔裤及多套替换服装）、兰斯·万斯（白色休闲西装）、肯·罗森伯格与各街区帮派警力角色

const TOMMY_OUTFITS: Array[Dictionary] = [
	{"name": "街头夏威夷花衬衫 (Street)", "shirt": Color(0.08, 0.72, 0.86), "jacket": Color(0.08, 0.72, 0.86), "pants": Color(0.18, 0.30, 0.50), "shoe": Color(0.95, 0.95, 0.96), "accent": Color(1.0, 0.34, 0.74), "has_jacket": false, "hawaiian": true},
	{"name": "蓝紫休闲西装 (Soirée)", "shirt": Color(0.46, 0.42, 0.82), "jacket": Color(0.44, 0.48, 0.86), "pants": Color(0.42, 0.46, 0.80), "shoe": Color(0.16, 0.14, 0.14), "accent": Color(0.98, 0.88, 0.76), "has_jacket": true, "hawaiian": false},
	{"name": "五金工装连体服 (Coveralls)", "shirt": Color(0.24, 0.38, 0.54), "jacket": Color(0.22, 0.34, 0.48), "pants": Color(0.22, 0.34, 0.48), "shoe": Color(0.26, 0.18, 0.12), "accent": Color(0.96, 0.72, 0.18), "has_jacket": false, "hawaiian": false},
	{"name": "绿叶高尔夫装 (Country Club)", "shirt": Color(0.94, 0.88, 0.64), "jacket": Color(0.16, 0.62, 0.44), "pants": Color(0.84, 0.78, 0.64), "shoe": Color(0.96, 0.96, 0.96), "accent": Color(0.98, 0.42, 0.28), "has_jacket": true, "hawaiian": false},
	{"name": "小哈瓦那古巴衫 (Havana)", "shirt": Color(0.96, 0.94, 0.90), "jacket": Color(0.92, 0.90, 0.86), "pants": Color(0.20, 0.22, 0.26), "shoe": Color(0.18, 0.16, 0.16), "accent": Color(0.92, 0.16, 0.18), "has_jacket": false, "hawaiian": false},
	{"name": "VCPD 罪恶警服 (Cop Uniform)", "shirt": Color(0.68, 0.60, 0.44), "jacket": Color(0.68, 0.60, 0.44), "pants": Color(0.24, 0.22, 0.18), "shoe": Color(0.10, 0.10, 0.12), "accent": Color(0.96, 0.78, 0.22), "has_jacket": false, "hawaiian": false, "is_cop": true},
	{"name": "马里布迪斯科西装 (Mr. Vercetti)", "shirt": Color(0.14, 0.16, 0.22), "jacket": Color(0.10, 0.56, 0.66), "pants": Color(0.12, 0.14, 0.18), "shoe": Color(0.12, 0.12, 0.14), "accent": Color(1.0, 0.28, 0.74), "has_jacket": true, "hawaiian": false},
	{"name": "街头红运动服 (Red Tracksuit)", "shirt": Color(0.76, 0.14, 0.18), "jacket": Color(0.78, 0.14, 0.18), "pants": Color(0.72, 0.12, 0.16), "shoe": Color(0.95, 0.95, 0.96), "accent": Color(0.96, 0.96, 0.98), "has_jacket": true, "hawaiian": false},
	{"name": "银行劫案战术服 (The Job)", "shirt": Color(0.24, 0.30, 0.22), "jacket": Color(0.22, 0.28, 0.20), "pants": Color(0.20, 0.24, 0.18), "shoe": Color(0.12, 0.12, 0.14), "accent": Color(0.92, 0.92, 0.94), "has_jacket": true, "hawaiian": false},
	{"name": "迈阿密休闲装 (Casual)", "shirt": Color(0.92, 0.92, 0.94), "jacket": Color(0.22, 0.28, 0.38), "pants": Color(0.18, 0.24, 0.38), "shoe": Color(0.92, 0.92, 0.94), "accent": Color(0.98, 0.68, 0.22), "has_jacket": false, "hawaiian": false},
	{"name": "罪恶传奇纪念衫 (Frankie)", "shirt": Color(0.94, 0.94, 0.96), "jacket": Color(0.94, 0.94, 0.96), "pants": Color(0.18, 0.28, 0.46), "shoe": Color(0.96, 0.96, 0.96), "accent": Color(1.0, 0.22, 0.68), "has_jacket": false, "hawaiian": false},
	{"name": "街头黑运动服 (Black Tracksuit)", "shirt": Color(0.14, 0.14, 0.16), "jacket": Color(0.16, 0.16, 0.18), "pants": Color(0.14, 0.14, 0.16), "shoe": Color(0.95, 0.95, 0.96), "accent": Color(0.92, 0.92, 0.96), "has_jacket": true, "hawaiian": false},
]

const LANCE_OUTFITS: Array[Dictionary] = [
	{"name": "兰斯·万斯白色西装", "shirt": Color(0.82, 0.68, 0.92), "jacket": Color(0.94, 0.94, 0.96), "pants": Color(0.92, 0.92, 0.95), "shoe": Color(0.18, 0.16, 0.16), "accent": Color(0.86, 0.62, 0.96), "has_jacket": true, "hawaiian": false}
]

static var _hawaiian_shirt_tex: Texture2D = null
static var _tommy_head_tex: Texture2D = null
static var _tommy_body_tex: Texture2D = null
static var _tommy_jeans_tex: Texture2D = null
static var _lance_head_tex: Texture2D = null
static var _lance_body_tex: Texture2D = null
static var _char_shadow_mat: StandardMaterial3D = null

const MOTION_BANK_PATH: String = "res://assets/vc/characters/humanoid_motion.bin"
static var _motion_bank_loaded: bool = false
static var _motion_bone_names: PackedStringArray = PackedStringArray()
static var _motion_clips: Dictionary = {}


static func clear_cache() -> void:
	_hawaiian_shirt_tex = null
	_tommy_head_tex = null
	_tommy_body_tex = null
	_tommy_jeans_tex = null
	_lance_head_tex = null
	_lance_body_tex = null
	_char_shadow_mat = null
	_motion_bank_loaded = false
	_motion_bone_names = PackedStringArray()
	_motion_clips.clear()

var _contact_shadow_mi: MeshInstance3D = null


static func _get_char_shadow_mat() -> StandardMaterial3D:
	if _char_shadow_mat != null:
		return _char_shadow_mat
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for py: int in range(64):
		var dy: float = (float(py) - 31.5) / 31.5
		for px: int in range(64):
			var dx: float = (float(px) - 31.5) / 31.5
			var r2: float = dx * dx + dy * dy
			var a: float = clampf(pow(maxf(0.0, 1.0 - r2), 2.1) * 0.56, 0.0, 0.56)
			img.set_pixel(px, py, Color(0.0, 0.0, 0.0, a))
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_char_shadow_mat = m
	return m
var _minigun_barrels: Node3D = null
var _minigun_spin_speed: float = 0.0

const VC_CHAR_DIR: String = "res://assets/vc/characters/"
const VC_WEAPON_DIR: String = "res://assets/vc/weapons/"
const CHAR_GLB_FEMALE: String = "res://assets/vc/characters/civ_f1.glb"
const CHAR_GLB_FEMALE_CASUAL: String = "res://assets/vc/characters/civ_f2.glb"
const CHAR_GLB_MALE: String = "res://assets/vc/characters/civ_m1.glb"
const CHAR_GLB_WOMAN_HD: String = "res://assets/vc/characters/civ_f3.glb"

const VC_TOMMY_OUTFIT_FILES: Array[String] = [
	"tommy.glb", "tommy_soiree.glb", "tommy_coveralls.glb", "tommy_golf.glb",
	"tommy_havana.glb", "tommy_cop.glb", "tommy_vercetti.glb", "tommy_track_red.glb",
	"tommy_bank.glb", "tommy_casual.glb", "tommy_frankie.glb", "tommy_track_black.glb"
]

const VC_BONE_ALIASES: Dictionary = {
	"Hips": "Pelvis",
	"Spine": "Spine",
	"Spine1": "Spine1",
	"Spine2": "Spine1",
	"Neck": "Neck",
	"Head": "Head",
	"LeftShoulder": "Bip01_L_Clavicle",
	"LeftArm": "L_UpperArm",
	"LeftForeArm": "L_Forearm",
	"LeftHand": "L_Hand",
	"RightShoulder": "Bip01_R_Clavicle",
	"RightArm": "R_UpperArm",
	"RightForeArm": "R_Forearm",
	"RightHand": "R_Hand",
	"LeftUpLeg": "L_Thigh",
	"LeftLeg": "L_Calf",
	"LeftFoot": "L_Foot",
	"RightUpLeg": "R_Thigh",
	"RightLeg": "R_Calf",
	"RightFoot": "R_Foot",
}

const MOTION_BONE_ALIASES: Dictionary = {
	"Bip01_L_Clavicle": ["Root_Bip01_L_Clavicle", "Root_L_Clavicle", "L_Clavicle"],
	"Bip01_R_Clavicle": ["Root_Bip01_R_Clavicle", "Root_R_Clavicle", "R_Clavicle"],
	"L_Finger": ["Root_L_Finger", "Root_L_Finger0", "L_Finger0", "L_Fingers"],
	"R_Finger": ["Root_R_Finger", "Root_R_Finger0", "R_Finger0", "R_Fingers"],
}

const PED_IFP_GESTURE_CLIPS: Dictionary = {
	"cower_enter": "cower_hands",
	"cower_hold": "cower_loop",
	"hands_up": "hands_up_pose",
	"idle_chat": "idle_chat",
	"idle_taxi": "idle_taxi",
	"idle_time": "idle_time",
	"idle_cam": "idle_cam",
	"idle_hbhb": "idle_hbhb",
	"phone_out": "phone_out",
	"atm": "atm",
	"roadcross": "roadcross",
	"hookertalk": "car_hookertalk",
	"fucku": "fucku",
	"slaps_a": "slaps_a",
	"slaps_b": "slaps_b",
	"pounds_a": "pounds_a",
	"pounds_b": "pounds_b",
	"scratch": "xpressscratch",
	"bomber": "bomber",
	"abseil": "abseil",
	"seat_down": "seat_down",
	"seat_idle": "seat_idle",
	"seat_rvrs": "seat_rvrs",
	"seat_up": "seat_up",
	"bather_down": "batherdown",
	"bather_idle": "batherscape",
	"bather_up": "batherup",
}

const PED_IFP_VEHICLE_CLIPS: Dictionary = {
	"sit_std": "car_sit",
	"sit_low": "car_lsit",
	"sit_pass_std": "car_sitp",
	"sit_pass_low": "car_sitplo",
	"drive_std_l": "drive_l",
	"drive_std_r": "drive_r",
	"drive_low_l": "drive_lo_l",
	"drive_low_r": "drive_lo_r",
	"drive_rev": "car_lb",
	"boat_idle": "drive_boat",
	"boat_l": "drive_boat_l",
	"boat_r": "drive_boat_r",
	"boat_back": "drive_boat_back",
	"db_std_l": "driveby_l",
	"db_std_r": "driveby_r",
	"db_low_l": "drivebyl_l",
	"db_low_r": "drivebyl_r",
	"open_lhs": "car_open_lhs",
	"open_rhs": "car_open_rhs",
	"close_std_lhs": "car_close_lhs",
	"close_std_rhs": "car_close_rhs",
	"closedoor_std_lhs": "car_closedoor_lhs",
	"closedoor_std_rhs": "car_closedoor_rhs",
	"closedoor_low_lhs": "car_closedoorl_lhs",
	"closedoor_low_rhs": "car_closedoorl_rhs",
	"locked_lhs": "car_doorlocked_lhs",
	"locked_rhs": "car_doorlocked_rhs",
	"align_lhs": "car_align_lhs",
	"align_rhs": "car_align_rhs",
	"alignhi_lhs": "car_alignhi_lhs",
	"alignhi_rhs": "car_alignhi_rhs",
	"getin_std_lhs": "car_getin_lhs",
	"getin_std_rhs": "car_getin_rhs",
	"getin_low_lhs": "car_getinl_lhs",
	"getin_low_rhs": "car_getinl_rhs",
	"getout_std_lhs": "car_getout_lhs",
	"getout_std_rhs": "car_getout_rhs",
	"getout_low_lhs": "car_getoutl_lhs",
	"getout_low_rhs": "car_getoutl_rhs",
	"jumpin_lhs": "car_jumpin_lhs",
	"pullout_std_lhs": "car_pullout_lhs",
	"pullout_std_rhs": "car_pullout_rhs",
	"pullout_low_lhs": "car_pulloutl_lhs",
	"pullout_low_rhs": "car_pulloutl_rhs",
	"jacked_std_lhs": "car_jacked_lhs",
	"jacked_std_rhs": "car_jacked_rhs",
	"jacked_low_lhs": "car_ljackedlhs",
	"jacked_low_rhs": "car_ljackedrhs",
	"qjack": "car_qjack",
	"qjacked": "car_qjacked",
	"rolldoor_std": "car_rolldoor",
	"rolldoor_low": "car_rolldoorlo",
	"shuffle_std": "car_shuffle_rhs",
	"shuffle_low": "car_lshuffle_rhs",
	"shuffle_lo_alt": "car_shufflelo",
	"crawlout_rhs": "car_crawloutrhs",
	"bike_elbow_l": "bike_elbow_l",
	"bike_elbow_r": "bike_elbow_r",
	"bike_fall_r": "bike_fall_r",
}

static func find_motion_bone_index(sk: Skeleton3D, target_name: String) -> int:
	var idx: int = sk.find_bone(target_name)
	if idx >= 0:
		return idx
	if not target_name.begins_with("Root_"):
		idx = sk.find_bone("Root_" + target_name)
		if idx >= 0:
			return idx
	elif target_name.length() > 5:
		idx = sk.find_bone(target_name.substr(5))
		if idx >= 0:
			return idx
	if MOTION_BONE_ALIASES.has(target_name):
		for alt_name: String in MOTION_BONE_ALIASES[target_name]:
			idx = sk.find_bone(alt_name)
			if idx >= 0:
				return idx
	return -1

const VC_WEAPON_FILE_MAP: Dictionary = {
	"pistol": "pistol.glb",
	"python": "python.glb",
	"chromegun": "chrome_shotgun.glb",
	"chrome_shotgun": "chrome_shotgun.glb",
	"shotgun": "spas12.glb",
	"spas12": "spas12.glb",
	"stubby": "stubby_shotgun.glb",
	"stubby_shotgun": "stubby_shotgun.glb",
	"tec9": "tec9.glb",
	"uzi": "uzi.glb",
	"smg": "ingram.glb",
	"ingram": "ingram.glb",
	"mp5": "mp5.glb",
	"carbine": "carbine.glb",
	"m4": "carbine.glb",
	"ruger": "kruger.glb",
	"kruger": "kruger.glb",
	"sniper": "sniper.glb",
	"laserscope": "laserscope.glb",
	"rpg": "rpg.glb",
	"flamethrower": "flamethrower.glb",
	"m60": "m60.glb",
	"minigun": "minigun.glb",
	"chainsaw": "chainsaw.glb",
	"katana": "katana.glb",
	"machete": "machete.glb",
	"baseball_bat": "baseball_bat.glb",
	"golf_club": "golf_club.glb",
	"nightstick": "nightstick.glb",
	"knife": "knife.glb",
	"cleaver": "meat_cleaver.glb",
	"meat_cleaver": "meat_cleaver.glb",
	"hammer": "hammer.glb",
	"screwdriver": "screwdriver.glb",
	"brass_knuckle": "brass_knuckles.glb",
	"brass_knuckles": "brass_knuckles.glb",
	"grenade": "grenade.glb",
	"remote_grenade": "grenade.glb",
	"detonator": "detonator.glb",
	"molotov": "molotov.glb",
	"teargas": "teargas.glb",
	"camera": "camera.glb",
	"cellphone": "cellphone.glb",
}

var _is_vc_rig: bool = false
var _skel_forward_basis: Basis = Basis.IDENTITY
var _anim_group: String = ""
var _veh_trans_is_jack: bool = false
var _hit_flinch_clip: String = ""
var _melee_motion_clip: String = ""

var pelvis_root: Node3D = null
var torso_pivot: Node3D = null
var head_node: Node3D = null
var weapon_mount: Node3D = null
var muzzle_marker: Marker3D = null
var breech_marker: Marker3D = null
var _right_hand_att: BoneAttachment3D = null
var _cig_att: BoneAttachment3D = null
var _cig_smoke_puff: MeshInstance3D = null
var _cig_smoke_phase: float = 0.0

var _model_holder: Node3D = null
var _vc_model_node: Node3D = null
var _skel: Skeleton3D = null
var _motion_bone_map: PackedInt32Array = PackedInt32Array()
var _motion_rest_q: Array[Quaternion] = []
var _motion_rest_t: PackedVector3Array = PackedVector3Array()
var _motion_pose_q: Array[Quaternion] = []
var _motion_pose_t: PackedVector3Array = PackedVector3Array()
var _motion_pose_t_mask: int = 0
var _motion_tmp_q: Array[Quaternion] = []
var _motion_tmp_t: PackedVector3Array = PackedVector3Array()
var _motion_tmp_rmask: int = 0xFFFFFF
var _motion_smooth_q: Array[Quaternion] = []
var _motion_smooth_t: PackedVector3Array = PackedVector3Array()
var _motion_pose_active: bool = false
var _motion_smooth_ready: bool = false
var _loco_cycle_phase: float = 0.0
var _crouch_pose_blend: float = 0.0
var _ctrl_loco_active: bool = false
var _ctrl_move_ratio: float = 0.0
var _ctrl_sprint_weight: float = 0.0
var _ctrl_exhausted: bool = false
var _ctrl_strafe_local: Vector2 = Vector2.ZERO
var _ctrl_weapon_group: String = "unarmed"
var _ctrl_jump_stage: String = ""
var _ctrl_jump_progress: float = 0.0
var _ctrl_transient_clip: String = ""
var _ctrl_transient_progress: float = 0.0
var _auto_move_ratio: float = 0.0
var _auto_sprint_w: float = 0.0
var _auto_transient_clip: String = ""
var _auto_transient_timer: float = 0.0
var _auto_transient_dur: float = 0.30
var _auto_was_fast: bool = false
var _action_clip_id: String = ""
var _action_clip_phase: float = 0.0
var _ragdoll_clip_id: String = ""
var _knockdown_fall_clip: String = ""
var _knockdown_getup_clip: String = ""
var _anim_player: AnimationPlayer = null
var _use_native_anim: bool = false
var _cur_native_anim: String = ""
var _bones: Dictionary = {}
var _arm_relax_deg: float = 28.0
var _arm_rest_out_deg: float = 85.0
var _shoulder_drop_deg: float = 0.0
var _is_female_rig: bool = false
var _shoulder_rest_y: float = 1.46
var _elbow_rest_bend_deg: Dictionary = {"Left": 12.0, "Right": 12.0}
var _elbow_hinge_axis_g: Dictionary = {}
var _forearm_axis_g: Dictionary = {}
var _current_elbow_bend: Dictionary = {"Left": 16.0, "Right": 16.0}
var _loco_weight: float = 0.0
var _melee_duration: float = 0.38
var _melee_guard_timer: float = 0.0
var _melee_guard_blend: float = 0.0

var _back_sling_mount: Node3D = null
var _hip_holster_mount: Node3D = null
var _weapon_meshes: Dictionary = {}
var _sling_meshes: Dictionary = {}
var _holster_meshes: Dictionary = {}
var _phone_prop: Node3D = null

var _anim_phase: float = 0.0
var _gesture_clock: float = 0.0
var _melee_swing: float = 0.0
var _melee_combo_idx: int = 0
var _melee_style: String = "jab"
var _floor_hit_timer: float = 0.0
var _active_weapon_id: String = "fists"

var _ragdoll_active: bool = false
var _ragdoll_time: float = 0.0
var _ragdoll_pose_seed: int = 0
var _ragdoll_ang_vel: float = 0.0
var _base_scale: Vector3 = Vector3.ONE
var _seated_in_vehicle: bool = false
var _current_pose_angles: Dictionary = {}
var _hips_rest_y: float = 0.98
var _arm_ik_info: Dictionary = {}
var _finger_bones: Array[Dictionary] = []
var _steering_ik_active: bool = false
var _steering_left_world: Vector3 = Vector3.ZERO
var _steering_right_world: Vector3 = Vector3.ZERO
var _seated_recline_deg: float = 16.0
var _aim_blend: float = 0.0
var _recoil_kick: float = 0.0
var _recoil_pitch: float = 0.0
var _recoil_roll: float = 0.0
var _pump_phase: float = 0.0
var _hit_flinch_timer: float = 0.0
var _hit_flinch_dur: float = 0.42
var _hit_flinch_local: Vector3 = Vector3.ZERO
var _hit_flinch_zone: String = "torso"
var _hit_flinch_strength: float = 1.0
var _using_gun_ik: bool = false

# 跳跃/浮空/落地缓冲状态
var _is_airborne: bool = false
var _air_vert_vel: float = 0.0
var _is_parachuting: bool = false
var _air_time: float = 0.0
var _landing_timer: float = 0.0
var _landing_dur: float = 0.28
var _landing_strength: float = 0.0

# 上下车过渡动画状态
var _veh_trans_progress: float = 0.0
var _veh_trans_side: float = -1.0
var _exit_trans_timer: float = 0.0
var _exit_trans_dur: float = 0.42
var _exit_is_bike: bool = false
var _exit_side: float = -1.0

# 非致命倒地 / 高速跳车翻滚 / 撑地起身状态
var _knockdown_active: bool = false
var _knockdown_time: float = 0.0
var _knockdown_duration: float = 1.85
var _knockdown_seed: int = 0
var _knockdown_is_bailout: bool = false
var _ragdoll_air_spin: float = 0.0
var _limp_factor: float = 0.0

# 掩体贴靠与探身射击状态
var _cover_mode: String = "" # "", "hug_low", "hug_high", "peek_over", "peek_side"
var _cover_peek_side: float = 1.0 # -1 向左探身, +1 向右探身
var _cover_peek_blend: float = 0.0

# 车内驾驶与探窗扫射状态
var _veh_speed_norm: float = 0.0
var _veh_steer: float = 0.0
var _veh_reversing: bool = false
var _veh_driveby_yaw: float = 0.0
var _veh_driveby_active: bool = false
var _veh_driveby_blend: float = 0.0
var _veh_reverse_blend: float = 0.0
var _veh_is_low: bool = false
var _veh_is_boat: bool = false
var _veh_is_convertible: bool = false
var _veh_trans_clip_override: String = ""
var _door_close_clip: String = ""
var _door_close_timer: float = 0.0
var _bike_elbow_clip: String = ""
var _bike_elbow_timer: float = 0.0
var _was_phone_talk: bool = false
var _phone_out_timer: float = 0.0
var _cower_elapsed: float = 0.0
var _duck_elapsed: float = 0.0
var _shot_partial_clip: String = ""
var _shot_partial_timer: float = 0.0
var _shot_partial_dur: float = 0.34
var _exit_trans_clip: String = ""
var _last_gesture_mode: String = ""
var _bike_foot_down_blend: float = 0.0
var _wall_obstruct: float = 0.0
var _wall_obstruct_target: float = 0.0
var _head_severed: bool = false


func sever_head() -> void:
	_head_severed = true
	if _skel != null and _bones.has("Head"):
		var h_idx: int = int(_bones["Head"]["idx"])
		_skel.set_bone_pose_scale(h_idx, Vector3(0.001, 0.001, 0.001))
	if head_node != null:
		head_node.scale = Vector3(0.001, 0.001, 0.001)


static func get_outfit_name(protagonist: String, idx: int) -> String:
	var arr: Array[Dictionary] = LANCE_OUTFITS if protagonist == "lance" else TOMMY_OUTFITS
	return String(arr[posmod(idx, arr.size())]["name"])


static func _load_char_tex(res_path: String) -> Texture2D:
	if ResourceLoader.exists(res_path):
		return load(res_path) as Texture2D
	return null


static func _get_hawaiian_shirt_texture() -> Texture2D:
	return _hawaiian_shirt_tex


static func _get_tommy_head_texture() -> Texture2D:
	return _tommy_head_tex


static func _get_tommy_body_texture() -> Texture2D:
	return _tommy_body_tex


static func _get_tommy_jeans_texture() -> Texture2D:
	return _tommy_jeans_tex


static func _get_lance_head_texture() -> Texture2D:
	return _lance_head_tex


static func _get_lance_body_texture() -> Texture2D:
	return _lance_body_tex


func setup_style(preset: String, seed_val: int = 0, outfit_idx: int = 0) -> void:
	for c: Node in get_children():
		c.queue_free()
	_weapon_meshes.clear()
	_sling_meshes.clear()
	_holster_meshes.clear()
	_bones.clear()
	_current_pose_angles.clear()
	_arm_ik_info.clear()
	_finger_bones.clear()
	_elbow_rest_bend_deg = {"Left": 12.0, "Right": 12.0}
	_elbow_hinge_axis_g.clear()
	_forearm_axis_g.clear()
	_current_elbow_bend = {"Left": 16.0, "Right": 16.0}
	_hips_rest_y = 0.98
	_shoulder_rest_y = 1.46
	_arm_rest_out_deg = 85.0
	_shoulder_drop_deg = 0.0
	_is_female_rig = false
	_head_severed = false
	_loco_weight = 0.0
	_melee_swing = 0.0
	_melee_duration = 0.38
	_melee_guard_timer = 0.0
	_melee_guard_blend = 0.0
	_is_airborne = false
	_air_vert_vel = 0.0
	_is_parachuting = false
	_air_time = 0.0
	_landing_timer = 0.0
	_landing_strength = 0.0
	_veh_trans_progress = 0.0
	_exit_trans_timer = 0.0
	_knockdown_active = false
	_knockdown_time = 0.0
	_ragdoll_active = false
	_ragdoll_time = 0.0
	_ragdoll_air_spin = 0.0
	_limp_factor = 0.0
	_cover_mode = ""
	_cover_peek_blend = 0.0
	_veh_driveby_active = false
	_veh_driveby_blend = 0.0
	_veh_reverse_blend = 0.0
	_bike_foot_down_blend = 0.0
	_melee_guard_blend = 0.0
	_anim_phase = fposmod(float(absi(seed_val * 137 + get_instance_id())) * 0.6180339887 * TAU, TAU)
	_gesture_clock = fposmod(float(absi(seed_val * 71 + get_instance_id())) * 0.4142135 * 12.0, 12.0)
	_steering_ik_active = false
	_seated_recline_deg = 16.0
	_aim_blend = 0.0
	_recoil_kick = 0.0
	_recoil_pitch = 0.0
	_recoil_roll = 0.0
	_pump_phase = 0.0
	_hit_flinch_timer = 0.0
	_hit_flinch_local = Vector3.ZERO
	_using_gun_ik = false
	_right_hand_att = null
	_vc_model_node = null
	_motion_pose_active = false
	_motion_smooth_ready = false
	_loco_cycle_phase = fposmod(_anim_phase / TAU, 1.0)
	_crouch_pose_blend = 0.0
	_ctrl_loco_active = false
	_ctrl_move_ratio = 0.0
	_ctrl_sprint_weight = 0.0
	_ctrl_exhausted = false
	_ctrl_strafe_local = Vector2.ZERO
	_ctrl_weapon_group = "unarmed"
	_ctrl_jump_stage = ""
	_ctrl_jump_progress = 0.0
	_ctrl_transient_clip = ""
	_ctrl_transient_progress = 0.0
	_auto_move_ratio = 0.0
	_auto_sprint_w = 0.0
	_auto_transient_clip = ""
	_auto_transient_timer = 0.0
	_auto_was_fast = false
	var csh_pm := PlaneMesh.new()
	csh_pm.size = Vector2(0.96, 0.96)
	_contact_shadow_mi = MeshInstance3D.new()
	_contact_shadow_mi.mesh = csh_pm
	_contact_shadow_mi.material_override = _get_char_shadow_mat()
	_contact_shadow_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_contact_shadow_mi.position = Vector3(0.0, 0.025, 0.0)
	add_child(_contact_shadow_mi)
	_skel = null
	_anim_player = null
	_use_native_anim = false
	_cur_native_anim = ""
	_ragdoll_active = false
	_seated_in_vehicle = false
	position = Vector3.ZERO
	rotation = Vector3.ZERO
	scale = Vector3.ONE

	var actual_preset: String = preset
	if actual_preset == "player":
		actual_preset = "tommy"

	var glb_path: String = CHAR_GLB_MALE
	var target_h: float = 1.82
	var top_tint := Color(1.0, 1.0, 1.0)
	var bot_tint := Color(1.0, 1.0, 1.0)
	var shoe_tint := Color(1.0, 1.0, 1.0)
	var cap_tint := Color(1.0, 1.0, 1.0)
	var apply_tint: bool = false
	var build_scale := Vector3.ONE
	var is_police_like: bool = false
	var use_hawaiian: bool = false

	match actual_preset:
		"tommy":
			var ot: Dictionary = TOMMY_OUTFITS[posmod(outfit_idx, TOMMY_OUTFITS.size())]
			glb_path = CHAR_GLB_MALE
			target_h = 1.84
			apply_tint = true
			use_hawaiian = bool(ot.get("hawaiian", false))
			is_police_like = bool(ot.get("is_cop", false))
			top_tint = (ot["jacket"] as Color) if bool(ot["has_jacket"]) else (ot["shirt"] as Color)
			bot_tint = ot["pants"]
			shoe_tint = ot["shoe"]
			cap_tint = ot["accent"]
			build_scale = Vector3(1.02, 1.01, 1.02)
		"lance":
			var ol: Dictionary = LANCE_OUTFITS[posmod(outfit_idx, LANCE_OUTFITS.size())]
			glb_path = CHAR_GLB_MALE
			target_h = 1.83
			apply_tint = true
			top_tint = ol["jacket"]
			bot_tint = ol["pants"]
			shoe_tint = ol["shoe"]
			cap_tint = ol["accent"]
			build_scale = Vector3(0.99, 1.0, 0.99)
		"ken":
			glb_path = CHAR_GLB_MALE
			target_h = 1.81
			apply_tint = false
			build_scale = Vector3(0.99, 1.0, 0.99)
		"police", "swat", "vice_squad", "fbi", "army":
			glb_path = CHAR_GLB_MALE
			target_h = 1.85 if (actual_preset == "swat" or actual_preset == "army") else 1.82
			is_police_like = (actual_preset == "police" or actual_preset == "swat" or actual_preset == "army")
			apply_tint = true
			if actual_preset == "swat":
				top_tint = Color(0.08, 0.11, 0.18)
				bot_tint = Color(0.07, 0.08, 0.12)
				cap_tint = Color(0.08, 0.10, 0.16)
			elif actual_preset == "vice_squad":
				# 1986 迈阿密风云便衣特警：白色/粉青休闲西装
				top_tint = Color(0.95, 0.94, 0.96) if (seed_val % 2 == 0) else Color(0.28, 0.86, 0.88)
				bot_tint = Color(0.90, 0.88, 0.92)
				cap_tint = Color(1.0, 0.34, 0.72)
			elif actual_preset == "fbi":
				# 联邦探员：纯黑西装 + 墨镜
				top_tint = Color(0.10, 0.10, 0.13)
				bot_tint = Color(0.08, 0.08, 0.10)
				cap_tint = Color(0.18, 0.22, 0.28)
			elif actual_preset == "army":
				# 巴克斯特堡陆军：橄榄绿迷彩战术服
				top_tint = Color(0.28, 0.36, 0.20)
				bot_tint = Color(0.24, 0.30, 0.18)
				cap_tint = Color(0.22, 0.28, 0.16)
			else:
				# 1986 VCPD 卡其制服与深棕警裤
				top_tint = Color(0.74, 0.66, 0.50)
				bot_tint = Color(0.24, 0.22, 0.18)
				cap_tint = Color(0.22, 0.20, 0.16)
			shoe_tint = Color(0.07, 0.07, 0.09)
			build_scale = Vector3(1.05 if (actual_preset == "swat" or actual_preset == "army") else 1.01, 1.0, 1.05 if (actual_preset == "swat" or actual_preset == "army") else 1.01)
		"gang", "cuban", "haitian", "forelli", "vercetti", "sharks", "bikers", "diaz", "golfer", "medic", "fireman":
			glb_path = CHAR_GLB_MALE
			target_h = 1.81
			apply_tint = true
			var g_idx: int = absi(seed_val) % 4
			if actual_preset == "cuban" or (actual_preset == "gang" and g_idx == 0):
				# 古巴帮：白背心/红头巾牛仔裤
				top_tint = Color(0.94, 0.92, 0.88)
				bot_tint = Color(0.24, 0.34, 0.52)
				cap_tint = Color(0.88, 0.16, 0.18)
			elif actual_preset == "haitian" or (actual_preset == "gang" and g_idx == 1):
				# 海地帮：紫色/湖蓝街头球衣
				top_tint = Color(0.54, 0.38, 0.88)
				bot_tint = Color(0.18, 0.24, 0.32)
				cap_tint = Color(0.18, 0.84, 0.78)
			elif actual_preset == "sharks":
				# 街头鲨鱼帮：水洗牛仔马甲 + 墨镜
				top_tint = Color(0.32, 0.46, 0.68)
				bot_tint = Color(0.22, 0.28, 0.36)
				cap_tint = Color(0.88, 0.42, 0.16)
			elif actual_preset == "bikers":
				# 飞车党：黑色机车皮夹克 + 暗红头巾
				top_tint = Color(0.12, 0.12, 0.14)
				bot_tint = Color(0.18, 0.22, 0.30)
				cap_tint = Color(0.76, 0.14, 0.16)
			elif actual_preset == "diaz":
				# 迪亚兹毒枭护卫：迈阿密粉白/浅蓝丝绸衬衫
				top_tint = Color(0.98, 0.76, 0.84) if (seed_val % 2 == 0) else Color(0.62, 0.84, 0.96)
				bot_tint = Color(0.88, 0.86, 0.84)
				cap_tint = Color(0.95, 0.72, 0.22)
			elif actual_preset == "golfer":
				# 叶林高尔夫球手：浅黄/果绿 Polo 衫 + 白色高尔夫短裤
				top_tint = Color(0.95, 0.88, 0.42) if (seed_val % 2 == 0) else Color(0.46, 0.88, 0.64)
				bot_tint = Color(0.94, 0.94, 0.92)
				cap_tint = Color(0.96, 0.96, 0.96)
			elif actual_preset == "medic":
				# 急救医生：纯白急救制服 + 蓝裤
				top_tint = Color(0.96, 0.97, 0.99)
				bot_tint = Color(0.18, 0.34, 0.58)
				cap_tint = Color(0.94, 0.16, 0.18)
			elif actual_preset == "fireman":
				# 消防员：深褐/反光黄防火服
				top_tint = Color(0.24, 0.18, 0.12)
				bot_tint = Color(0.22, 0.16, 0.12)
				cap_tint = Color(0.98, 0.82, 0.14)
			elif actual_preset == "forelli" or (actual_preset == "gang" and g_idx == 2):
				# 弗雷利家族杀手：1986 暗紫/黑西装
				top_tint = Color(0.24, 0.18, 0.32)
				bot_tint = Color(0.16, 0.14, 0.20)
				cap_tint = Color(0.88, 0.24, 0.48)
			else:
				# 维尔切蒂帮成员：粉色/青蓝夏威夷衬衫
				top_tint = Color(0.96, 0.36, 0.72)
				bot_tint = Color(0.20, 0.30, 0.46)
				cap_tint = Color(0.12, 0.88, 0.92)
			shoe_tint = Color(0.92, 0.92, 0.94)
			build_scale = Vector3(1.02, 1.0, 1.02)
		"clerk":
			glb_path = CHAR_GLB_MALE if (absi(seed_val) % 2 == 0) else CHAR_GLB_WOMAN_HD
			target_h = 1.78 if glb_path == CHAR_GLB_MALE else 1.73
			apply_tint = true
			top_tint = Color(0.18, 0.56, 0.48) if (seed_val % 2 == 0) else Color(0.78, 0.28, 0.34)
			bot_tint = Color(0.18, 0.20, 0.26)
			shoe_tint = Color(0.16, 0.16, 0.20)
		_:
			var m_idx: int = absi(seed_val) % 4
			if m_idx == 0:
				glb_path = CHAR_GLB_FEMALE
				target_h = 1.71 + float(absi(seed_val * 5) % 7) * 0.01
			elif m_idx == 1:
				glb_path = CHAR_GLB_WOMAN_HD
				target_h = 1.73 + float(absi(seed_val * 7) % 6) * 0.01
			elif m_idx == 2:
				glb_path = CHAR_GLB_MALE
				target_h = 1.79 + float(absi(seed_val * 3) % 8) * 0.01
			else:
				glb_path = CHAR_GLB_FEMALE_CASUAL
				target_h = 1.72 + float(absi(seed_val * 11) % 6) * 0.01
			var civ_tops: Array[Color] = [
				Color(0.20, 0.82, 0.84), Color(0.98, 0.46, 0.72), Color(0.96, 0.82, 0.32),
				Color(0.94, 0.94, 0.96), Color(0.62, 0.48, 0.92), Color(0.96, 0.56, 0.34),
				Color(0.28, 0.78, 0.58), Color(0.88, 0.32, 0.42)
			]
			var civ_bots: Array[Color] = [
				Color(0.32, 0.44, 0.66), Color(0.90, 0.86, 0.76), Color(0.24, 0.26, 0.32), Color(0.92, 0.92, 0.95)
			]
			apply_tint = true
			top_tint = civ_tops[absi(seed_val) % civ_tops.size()]
			bot_tint = civ_bots[absi(seed_val * 3) % civ_bots.size()]
			shoe_tint = Color(0.94, 0.94, 0.96) if (seed_val % 2 == 0) else Color(0.22, 0.22, 0.26)
			cap_tint = civ_tops[(absi(seed_val) + 3) % civ_tops.size()]
			var w_var: float = 0.95 + float(absi(seed_val * 13) % 10) * 0.011
			build_scale = Vector3(w_var, 1.0, w_var)

	_base_scale = build_scale
	scale = build_scale
	_is_female_rig = (glb_path == CHAR_GLB_FEMALE or glb_path == CHAR_GLB_FEMALE_CASUAL or glb_path == CHAR_GLB_WOMAN_HD)

	pelvis_root = Node3D.new()
	pelvis_root.name = "PelvisRoot"
	add_child(pelvis_root)

	torso_pivot = Node3D.new()
	torso_pivot.position = Vector3(0.0, 0.94, 0.0)
	pelvis_root.add_child(torso_pivot)

	head_node = Node3D.new()
	head_node.position = Vector3(0.0, 0.68, 0.0)
	torso_pivot.add_child(head_node)

	var vc_char_file: String = _resolve_vc_character_file(actual_preset, outfit_idx, seed_val)
	var vc_node: Node3D = VCAssetLoader.load_gltf_node(VC_CHAR_DIR + vc_char_file, true) if vc_char_file != "" else null
	if vc_node != null:
		_is_vc_rig = true
		_vc_model_node = vc_node
		_skel_forward_basis = Basis(Vector3.UP, PI * 0.5)
		_is_female_rig = (
			vc_char_file.begins_with("civ_f")
			or vc_char_file.begins_with("beach_f")
			or vc_char_file.begins_with("shopper_f")
			or vc_char_file.begins_with("night_f")
			or vc_char_file.begins_with("street_f")
			or vc_char_file.begins_with("prostitute_")
			or vc_char_file.begins_with("stripper")
			or vc_char_file in [
				"skater_f.glb", "mercedes.glb", "candy.glb", "auntie_poulet.glb",
				"doris.glb", "maude.glb", "lifeguard_f.glb", "maid_f.glb",
				"jogger_f.glb", "tourist_jp_f.glb", "golfer_f.glb"
			]
		)
		_model_holder = Node3D.new()
		_model_holder.name = "VCModelHolder"
		var h_scale: float = clampf(target_h / 1.84, 0.90, 1.08)
		vc_node.position = Vector3(0.0, 0.98 * h_scale, 0.0)
		vc_node.rotation_degrees.y = 90.0
		vc_node.scale = Vector3.ONE * h_scale
		_model_holder.add_child(vc_node)
		pelvis_root.add_child(_model_holder)
		_skel = _find_skeleton(_model_holder)
		_anim_player = _find_anim_player(_model_holder)
		if _skel != null:
			_index_skeleton_bones(_skel)
	else:
		_is_vc_rig = false
		_skel_forward_basis = Basis.IDENTITY
		_model_holder = AssetLibrary.instantiate_by_height(glb_path, target_h, 180.0)
		if _model_holder != null:
			pelvis_root.add_child(_model_holder)
			_skel = _find_skeleton(_model_holder)
			_anim_player = _find_anim_player(_model_holder)
			_enhance_character_materials(_model_holder, apply_tint, top_tint, bot_tint, shoe_tint, cap_tint, is_police_like, use_hawaiian, actual_preset)
			if _skel != null:
				_index_skeleton_bones(_skel)

	weapon_mount = Node3D.new()
	weapon_mount.name = "WeaponMount"
	pelvis_root.add_child(weapon_mount)
	weapon_mount.position = Vector3(0.22, 1.04, -0.20)

	if _skel != null and _bones.has("RightHand"):
		_right_hand_att = BoneAttachment3D.new()
		_right_hand_att.bone_name = _skel.get_bone_name(int(_bones["RightHand"]["idx"]))
		_skel.add_child(_right_hand_att)

	muzzle_marker = Marker3D.new()
	muzzle_marker.position = Vector3(0.0, 0.052, -0.25)
	weapon_mount.add_child(muzzle_marker)

	breech_marker = Marker3D.new()
	breech_marker.position = Vector3(0.024, 0.052, -0.09)
	weapon_mount.add_child(breech_marker)

	_back_sling_mount = Node3D.new()
	if _skel != null and _bones.has("Spine2"):
		var back_att := BoneAttachment3D.new()
		back_att.bone_name = _skel.get_bone_name(int(_bones["Spine2"]["idx"]))
		_skel.add_child(back_att)
		_back_sling_mount.position = Vector3(-0.02, 0.06, -0.15)
		_back_sling_mount.rotation_degrees = Vector3(-58.0, 0.0, -36.0)
		back_att.add_child(_back_sling_mount)
	else:
		_back_sling_mount.position = Vector3(-0.04, 0.28, 0.15)
		_back_sling_mount.rotation_degrees = Vector3(-62.0, 180.0, -34.0)
		torso_pivot.add_child(_back_sling_mount)

	_hip_holster_mount = Node3D.new()
	if _skel != null and _bones.has("Hips"):
		var hip_att := BoneAttachment3D.new()
		hip_att.bone_name = _skel.get_bone_name(int(_bones["Hips"]["idx"]))
		_skel.add_child(hip_att)
		_hip_holster_mount.position = Vector3(-0.17, -0.04, 0.02)
		_hip_holster_mount.rotation_degrees = Vector3(76.0, 180.0, 8.0)
		hip_att.add_child(_hip_holster_mount)
	else:
		_hip_holster_mount.position = Vector3(0.17, 0.86, 0.01)
		pelvis_root.add_child(_hip_holster_mount)

	_build_weapon_models()
	_apply_initial_idle_pose()
	_refresh_holster_and_sling_visibility()


func set_anim_group(grp: String) -> void:
	_anim_group = grp.strip_edges().to_lower()


func _resolve_vc_character_file(actual_preset: String, outfit_idx: int, seed_val: int) -> String:
	if actual_preset.begins_with("glb:"):
		return actual_preset.substr(4)
	var s: int = absi(seed_val)
	match actual_preset:
		"tommy":
			return VC_TOMMY_OUTFIT_FILES[posmod(outfit_idx, VC_TOMMY_OUTFIT_FILES.size())]
		"lance":
			return "lance.glb"
		"ken":
			return "ken.glb"
		"police":
			return "cop.glb"
		"swat":
			return "swat.glb"
		"fbi":
			return "fbi.glb"
		"army":
			return "army.glb"
		"vice_squad":
			return "vice_squad.glb" if (s % 2 == 0) else "vice_squad2.glb"
		"cuban":
			return "cuban.glb" if (s % 2 == 0) else "cuban2.glb"
		"haitian":
			return "haitian.glb" if (s % 2 == 0) else "haitian2.glb"
		"sharks":
			return "sharks.glb" if (s % 2 == 0) else "shark2.glb"
		"bikers":
			return "bikers.glb" if (s % 2 == 0) else "biker2.glb"
		"diaz":
			var dpool: Array[String] = ["diaz_gang1.glb", "diaz_gang2.glb", "guard_pga.glb"]
			return dpool[s % dpool.size()]
		"forelli":
			return "forelli.glb"
		"vercetti":
			var vpool: Array[String] = ["vercetti.glb", "vercetti_gang2.glb", "guard_pga.glb"]
			return vpool[s % vpool.size()]
		"security":
			var spool: Array[String] = ["security_a.glb", "security_b.glb", "guard_pgb.glb"]
			return spool[s % spool.size()]
		"tommy_track":
			return "tommy_track.glb"
		"spandex":
			return "spandex1.glb" if (s % 2 == 0) else "spandex2.glb"
		"cabbie":
			return "cabbie_m1.glb" if (s % 2 == 0) else "cabbie_m2.glb"
		"pimp":
			return "pimp_m1.glb" if (s % 2 == 0) else "pimp_m2.glb"
		"criminal":
			return "criminal_m1.glb" if (s % 2 == 0) else "criminal_m2.glb"
		"prostitute":
			var pr_pool: Array[String] = ["prostitute_1.glb", "prostitute_2.glb", "prostitute_3.glb"]
			return pr_pool[s % pr_pool.size()]
		"dockworker":
			var wkpool: Array[String] = ["dockworker.glb", "construction.glb", "airport_worker.glb", "spandex1.glb", "spandex2.glb"]
			return wkpool[s % wkpool.size()]
		"medic":
			return "medic.glb"
		"fireman":
			return "fireman.glb"
		"clerk":
			var ckpool: Array[String] = ["clerk.glb", "shopkeeper.glb", "burger_clerk.glb"]
			return ckpool[s % ckpool.size()]
		"golfer":
			var gfpool: Array[String] = ["golfer.glb", "golfer_m2.glb", "golfer_f.glb"]
			return gfpool[s % gfpool.size()]
		"skater":
			return "skater_f.glb" if (s % 2 == 0) else "skater_m.glb"
		"beach_civ":
			var bp: Array[String] = [
				"beach_f1.glb", "beach_m1.glb", "beach_f2.glb", "beach_m2.glb",
				"beach_f3.glb", "lifeguard_f.glb", "lifeguard_m.glb", "tourist_jp_f.glb", "tourist_jp_m.glb"
			]
			return bp[s % bp.size()]
		"gang":
			var gangs: Array[String] = [
				"cuban.glb", "cuban2.glb", "haitian.glb", "haitian2.glb",
				"sharks.glb", "shark2.glb", "bikers.glb", "biker2.glb",
				"forelli.glb", "diaz_gang1.glb", "diaz_gang2.glb"
			]
			return gangs[s % gangs.size()]
		"male_civ":
			var mcivs: Array[String] = [
				"civ_m1.glb", "civ_m2.glb", "civ_m3.glb", "civ_m4.glb",
				"street_m1.glb", "tourist_m1.glb", "cabbie_m1.glb", "cabbie_m2.glb",
				"jogger_m.glb", "criminal_m1.glb", "criminal_m2.glb", "pimp_m1.glb", "pimp_m2.glb"
			]
			return mcivs[s % mcivs.size()]
		"female_civ":
			var fcivs: Array[String] = [
				"civ_f1.glb", "civ_f2.glb", "civ_f3.glb", "civ_f4.glb",
				"shopper_f1.glb", "street_f1.glb", "night_f1.glb", "night_f2.glb",
				"jogger_f.glb", "maid_f.glb", "prostitute_1.glb", "prostitute_2.glb", "prostitute_3.glb"
			]
			return fcivs[s % fcivs.size()]
		"cortez":
			return "cortez.glb"
		"hilary":
			return "hilary.glb"
		"cam":
			return "cam.glb"
		"umberto":
			return "umberto.glb"
		"jezz":
			return "jezz.glb"
		"dick":
			return "dick.glb"
		"percy":
			return "percy.glb"
		"phil":
			return "phil.glb"
		"sonny":
			return "sonny.glb"
		"mercedes":
			return "mercedes.glb"
		"candy":
			return "candy.glb"
		"ricardo_diaz":
			return "diaz.glb"
		"mitch_baker":
			return "mitch_baker.glb"
		"avery":
			return "avery.glb"
		"auntie_poulet":
			return "auntie_poulet.glb"
		"kent_paul":
			return "kent_paul.glb"
		"steve_scott":
			return "steve_scott.glb"
		"doris":
			return "doris.glb"
		"maude":
			return "maude.glb"
		"ernest_kelly":
			return "ernest_kelly.glb"
		"gonzalez":
			return "gonzalez.glb"
		"alex_shrub":
			return "alex_shrub.glb"
		"bj_smith":
			return "bj_smith.glb"
		"pastor_richards":
			return "pastor_richards.glb"
		"chef":
			return "chef.glb"
		"psycho":
			return "psycho.glb"
		"pizza_worker":
			return "pizza_worker.glb"
		"burger_clerk":
			return "burger_clerk.glb"
		"shopkeeper":
			return "shopkeeper.glb"
		"courier":
			return "courier.glb"
		"stripper1":
			return "stripper1.glb"
		"stripper2":
			return "stripper2.glb"
		_:
			var civs: Array[String] = [
				"civ_m1.glb", "civ_f1.glb", "civ_m2.glb", "civ_f2.glb",
				"civ_m3.glb", "civ_f3.glb", "civ_m4.glb", "civ_f4.glb",
				"street_m1.glb", "street_f1.glb", "shopper_f1.glb", "tourist_m1.glb",
				"night_f1.glb", "night_f2.glb", "jogger_m.glb", "jogger_f.glb"
			]
			return civs[s % civs.size()]


func _find_skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n as Skeleton3D
	for c: Node in n.get_children():
		var r: Skeleton3D = _find_skeleton(c)
		if r != null:
			return r
	return null


func _find_anim_player(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n as AnimationPlayer
	for c: Node in n.get_children():
		var r: AnimationPlayer = _find_anim_player(c)
		if r != null:
			return r
	return null


func _index_skeleton_bones(sk: Skeleton3D) -> void:
	var canonical_names: Array[String] = [
		"Hips", "Spine", "Spine1", "Spine2", "Neck", "Head",
		"LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand",
		"RightShoulder", "RightArm", "RightForeArm", "RightHand",
		"LeftUpLeg", "LeftLeg", "LeftFoot",
		"RightUpLeg", "RightLeg", "RightFoot"
	]
	for cname: String in canonical_names:
		var idx: int = sk.find_bone(cname)
		if idx == -1 and VC_BONE_ALIASES.has(cname):
			idx = find_motion_bone_index(sk, String(VC_BONE_ALIASES[cname]))
		if idx == -1:
			idx = find_motion_bone_index(sk, cname)
		if idx == -1:
			idx = sk.find_bone("mixamorig_" + cname)
		if idx == -1:
			idx = sk.find_bone("mixamorig:" + cname)
		if idx != -1:
			var rest_l: Transform3D = sk.get_bone_rest(idx)
			var rest_g: Transform3D = sk.get_bone_global_rest(idx)
			var rb: Basis = rest_g.basis.orthonormalized()
			_bones[cname] = {
				"idx": idx,
				"rest_l": rest_l.basis.orthonormalized(),
				"rest_g": rb,
				"rest_g_inv": rb.transposed(),
				"rest_pos": rest_l.origin
			}

	# 精确按每个骨架实际 rest 姿势计算肩/臂下垂角与手肘解剖屈伸轴（同时完美兼容 T-pose 与 A-pose 男女骨架，彻底根治手臂向胸腹内扣穿模）
	var node_xf := Transform3D.IDENTITY
	var cur_n: Node = sk
	while cur_n != null and cur_n != self:
		if cur_n is Node3D:
			node_xf = (cur_n as Node3D).transform * node_xf
		cur_n = cur_n.get_parent()

	if _bones.has("LeftArm") and _bones.has("LeftForeArm"):
		var s_rest_l: Vector3 = sk.get_bone_global_rest(int(_bones["LeftArm"]["idx"])).origin
		var e_rest_l: Vector3 = sk.get_bone_global_rest(int(_bones["LeftForeArm"]["idx"])).origin
		var u_vec_l: Vector3 = _skel_forward_basis.transposed() * (e_rest_l - s_rest_l)
		var u_dir_l: Vector3 = u_vec_l.normalized() if u_vec_l.length() > 0.001 else (_bones["LeftArm"]["rest_g"] as Basis).y.normalized()
		if u_dir_l.y < 0.0:
			_arm_rest_out_deg = rad_to_deg(atan2(absf(u_dir_l.x), maxf(0.001, -u_dir_l.y)))
		else:
			_arm_rest_out_deg = 90.0 + rad_to_deg(atan2(u_dir_l.y, maxf(0.001, absf(u_dir_l.x))))
		var target_hang_deg: float = 13.5 if _is_female_rig else 11.5
		_arm_relax_deg = clampf(_arm_rest_out_deg - target_hang_deg, 0.0, 82.0)
		var sh_y_local: float = (node_xf * s_rest_l).y
		if sh_y_local > 1.0 and sh_y_local < 1.8:
			_shoulder_rest_y = sh_y_local
	elif _bones.has("LeftArm"):
		var la_y: Vector3 = (_bones["LeftArm"]["rest_g"] as Basis).y.normalized()
		_arm_rest_out_deg = rad_to_deg(acos(clampf(-la_y.y, -1.0, 1.0)))
		var target_hang_deg2: float = 13.5 if _is_female_rig else 11.5
		_arm_relax_deg = clampf(_arm_rest_out_deg - target_hang_deg2, 0.0, 82.0)

	# 仅对平肩/微耸肩的 T-pose 骨架做轻度沉肩；A-pose 骨架锁骨本身已自然下斜，绝不再额外下压导致塌肩
	if _bones.has("LeftShoulder") and _bones.has("LeftArm"):
		var ls_pos: Vector3 = sk.get_bone_global_rest(int(_bones["LeftShoulder"]["idx"])).origin
		var la_pos: Vector3 = sk.get_bone_global_rest(int(_bones["LeftArm"]["idx"])).origin
		var sh_dir: Vector3 = (la_pos - ls_pos).normalized()
		if sh_dir.y > 0.05:
			_shoulder_drop_deg = 4.2
		elif sh_dir.y > -0.05:
			_shoulder_drop_deg = 2.6
		else:
			_shoulder_drop_deg = 0.0
	else:
		_shoulder_drop_deg = 3.0 if _arm_rest_out_deg > 65.0 else 0.0

	if _bones.has("Hips"):
		var h_idx: int = int(_bones["Hips"]["idx"])
		var h_gp: Vector3 = sk.get_bone_global_rest(h_idx).origin
		var local_h: float = (node_xf * h_gp).y
		if local_h > 0.5 and local_h < 1.3:
			_hips_rest_y = local_h

	if _is_vc_rig:
		_init_motion_rig_mapping(sk)

	# Precompute exact 2-bone analytical IK geometry + true anatomical elbow hinge axis for both arms (works for any T-pose / A-pose rig)
	for side_key: String in ["Left", "Right"]:
		var u_name: String = side_key + "Arm"
		var f_name: String = side_key + "ForeArm"
		var h_name: String = side_key + "Hand"
		if _bones.has(u_name) and _bones.has(f_name) and _bones.has(h_name):
			var u_idx: int = int(_bones[u_name]["idx"])
			var f_idx: int = int(_bones[f_name]["idx"])
			var h_idx: int = int(_bones[h_name]["idx"])
			var s_rest: Vector3 = sk.get_bone_global_rest(u_idx).origin
			var e_rest: Vector3 = sk.get_bone_global_rest(f_idx).origin
			var w_rest: Vector3 = sk.get_bone_global_rest(h_idx).origin
			var u_g_inv: Basis = (_bones[u_name]["rest_g"] as Basis).transposed()
			var f_g_inv: Basis = (_bones[f_name]["rest_g"] as Basis).transposed()
			var u_vec: Vector3 = e_rest - s_rest
			var f_vec: Vector3 = w_rest - e_rest
			if u_vec.length() > 0.001 and f_vec.length() > 0.001:
				var u_dir_n: Vector3 = u_vec.normalized()
				var f_dir_n: Vector3 = f_vec.normalized()
				# 在 _skel 空间角色面朝 +Z，手肘向前屈曲的真实铰链轴为 +Z × upper_dir（无论 T-pose 还是 A-pose 均精确向前弯肘，不再扭转前臂！）
				var skel_fwd: Vector3 = _skel_forward_basis * Vector3(0.0, 0.0, 1.0)
				var hinge_raw: Vector3 = skel_fwd.cross(u_dir_n)
				var hinge_n: Vector3 = hinge_raw.normalized() if hinge_raw.length_squared() > 0.001 else Vector3.RIGHT
				_elbow_hinge_axis_g[side_key] = hinge_n
				_forearm_axis_g[side_key] = f_dir_n
				# 带符号测定 rest 姿势中前臂已有的向前微曲角
				var cross_uf: Vector3 = u_dir_n.cross(f_dir_n)
				var rest_bend_mag: float = rad_to_deg(acos(clampf(u_dir_n.dot(f_dir_n), -1.0, 1.0)))
				var rest_bend_sign: float = 1.0 if (-hinge_n.dot(cross_uf)) >= 0.0 else -1.0
				_elbow_rest_bend_deg[side_key] = clampf(rest_bend_mag * rest_bend_sign, -15.0, 45.0)
				_arm_ik_info[side_key] = {
					"u_idx": u_idx,
					"f_idx": f_idx,
					"h_idx": h_idx,
					"u_parent": sk.get_bone_parent(u_idx),
					"u_rest_l": _bones[u_name]["rest_l"],
					"f_rest_l": _bones[f_name]["rest_l"],
					"h_rest_l": _bones[h_name]["rest_l"],
					"l1": u_vec.length(),
					"l2": f_vec.length(),
					"u_local_dir": (u_g_inv * u_vec).normalized(),
					"f_local_dir": (f_g_inv * f_vec).normalized(),
				}

	# Index finger bones for realistic steering-wheel grip curl
	for bi: int in range(sk.get_bone_count()):
		var bname: String = sk.get_bone_name(bi)
		var low: String = bname.to_lower()
		var is_left_f: bool = low.contains("lefthand")
		var is_right_f: bool = low.contains("righthand")
		if not is_left_f and not is_right_f:
			continue
		var is_thumb: bool = low.contains("thumb")
		var is_finger: bool = low.contains("index") or low.contains("middle") or low.contains("ring") or low.contains("pinky")
		if not is_thumb and not is_finger:
			continue
		if low.ends_with("4"):
			continue
		_finger_bones.append({
			"idx": bi,
			"rest_l": sk.get_bone_rest(bi).basis.orthonormalized(),
			"is_left": is_left_f,
			"is_thumb": is_thumb,
			"is_proximal": low.ends_with("1"),
		})


func _enhance_character_materials(root: Node, apply_tint: bool, top_tint: Color, bot_tint: Color, shoe_tint: Color, cap_tint: Color, is_police: bool, use_hawaiian: bool = false, identity: String = "") -> void:
	var denim_diff: Texture2D = AssetLibrary.tex_pbr("denim_fabric", "diff")
	var denim_nor: Texture2D = AssetLibrary.tex_pbr("denim_fabric", "nor_gl")
	var jersey_diff: Texture2D = _get_hawaiian_shirt_texture() if use_hawaiian else AssetLibrary.tex_pbr("cotton_jersey", "diff")
	var jersey_nor: Texture2D = AssetLibrary.tex_pbr("cotton_jersey", "nor_gl")
	_enhance_node_mats(root, apply_tint, Color.WHITE if use_hawaiian else top_tint, bot_tint, shoe_tint, cap_tint, is_police, denim_diff, denim_nor, jersey_diff, jersey_nor, use_hawaiian, identity)


func _enhance_node_mats(n: Node, apply_tint: bool, top_tint: Color, bot_tint: Color, shoe_tint: Color, cap_tint: Color, is_police: bool, denim_diff: Texture2D, denim_nor: Texture2D, jersey_diff: Texture2D, jersey_nor: Texture2D, use_hawaiian: bool = false, identity: String = "") -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var mesh_low: String = mi.name.to_lower()
		var m: Mesh = mi.mesh
		if m != null:
			for s: int in range(m.get_surface_count()):
				var src_mat: Material = mi.get_active_material(s)
				if not (src_mat is StandardMaterial3D):
					continue
				var dup := (src_mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				var mat_low: String = (dup.resource_name + " " + mesh_low).to_lower()

				if mat_low.find("eye") != -1 and mat_low.find("eyebrow") == -1:
					dup.roughness = 0.04
					dup.metallic = 0.0
					dup.clearcoat_enabled = true
					dup.clearcoat = 1.0
					dup.clearcoat_roughness = 0.03
				elif mat_low.find("head") != -1 and mat_low.find("headwear") == -1 and mat_low.find("hair") == -1:
					if identity == "tommy" and _get_tommy_head_texture() != null:
						dup.albedo_texture = _get_tommy_head_texture()
						dup.albedo_color = Color.WHITE
						dup.uv1_scale = Vector3.ONE
					elif identity == "lance" and _get_lance_head_texture() != null:
						dup.albedo_texture = _get_lance_head_texture()
						dup.albedo_color = Color.WHITE
						dup.uv1_scale = Vector3.ONE
					dup.roughness = maxf(dup.roughness, 0.52)
					dup.metallic = 0.0
					dup.subsurf_scatter_enabled = true
					dup.subsurf_scatter_strength = 0.26
					dup.subsurf_scatter_skin_mode = true
				elif mat_low.find("body") != -1 or mat_low.find("skin") != -1 or mat_low.find("teeth") != -1:
					if mat_low.find("teeth") == -1:
						if identity == "tommy" and _get_tommy_body_texture() != null:
							dup.albedo_texture = _get_tommy_body_texture()
							dup.albedo_color = Color.WHITE
							dup.uv1_scale = Vector3.ONE
						elif identity == "lance" and _get_lance_body_texture() != null:
							dup.albedo_texture = _get_lance_body_texture()
							dup.albedo_color = Color.WHITE
							dup.uv1_scale = Vector3.ONE
						dup.roughness = maxf(dup.roughness, 0.54)
						dup.metallic = 0.0
						dup.subsurf_scatter_enabled = true
						dup.subsurf_scatter_strength = 0.26
						dup.subsurf_scatter_skin_mode = true
				elif mat_low.find("hair") != -1 or mat_low.find("beard") != -1 or mat_low.find("eyebrow") != -1:
					if identity == "tommy":
						dup.albedo_texture = null
						dup.albedo_color = Color(0.06, 0.05, 0.05)
					elif identity == "lance":
						dup.albedo_texture = null
						dup.albedo_color = Color(0.03, 0.03, 0.04)
					dup.roughness = 0.54
					dup.metallic = 0.06
				elif mat_low.find("outfit_top") != -1 or mat_low.find("longsleeve") != -1 or mat_low.find("top") != -1 or mat_low.find("shirt") != -1 or mat_low.find("jacket") != -1:
					if use_hawaiian and jersey_diff != null and (mat_low.find("outfit_top") != -1 or mat_low.find("longsleeve") != -1 or mat_low.find("shirt") != -1):
						# 精确 UV 映射：短袖青蓝热带夏威夷棕榈花衬衫 + 露肤小臂 + 金表
						dup.albedo_texture = jersey_diff
						dup.albedo_color = Color.WHITE
						dup.uv1_scale = Vector3.ONE
						dup.roughness = 0.72
						dup.metallic = 0.02
					elif mat_low.find("outfit_top") != -1 and jersey_diff != null:
						dup.albedo_texture = jersey_diff
						dup.albedo_color = top_tint
						dup.uv1_scale = Vector3(8.0, 8.0, 8.0)
						dup.roughness = 0.78 if not is_police else 0.70
						dup.metallic = 0.02
						if jersey_nor != null:
							dup.normal_enabled = true
							dup.normal_texture = jersey_nor
							dup.normal_scale = 0.36
					else:
						if apply_tint:
							dup.albedo_color = Color.WHITE.lerp(top_tint, 0.84)
						dup.roughness = 0.78 if not is_police else 0.70
						dup.metallic = 0.02
						if jersey_nor != null:
							dup.normal_enabled = true
							dup.normal_texture = jersey_nor
							dup.normal_scale = 0.36
							dup.uv1_scale = Vector3(6.0, 6.0, 6.0)
				elif mat_low.find("bottom") != -1 or mat_low.find("pant") != -1 or mat_low.find("jean") != -1:
					if identity == "tommy" and use_hawaiian and _get_tommy_jeans_texture() != null:
						# 精确 UV 映射：1986 汤米水洗蓝牛仔裤 + 棕色真皮黄铜扣腰带
						dup.albedo_texture = _get_tommy_jeans_texture()
						dup.albedo_color = Color.WHITE
						dup.uv1_scale = Vector3.ONE
						dup.roughness = 0.82
					elif is_police and denim_diff != null:
						dup.albedo_texture = denim_diff
						dup.albedo_color = bot_tint
						dup.uv1_scale = Vector3(7.0, 7.0, 7.0)
						dup.roughness = 0.84
					else:
						if apply_tint:
							dup.albedo_color = Color.WHITE.lerp(bot_tint, 0.84)
						dup.roughness = 0.84
						if denim_nor != null:
							dup.normal_enabled = true
							dup.normal_texture = denim_nor
							dup.normal_scale = 0.42
							dup.uv1_scale = Vector3(7.0, 7.0, 7.0)
				elif mat_low.find("footwear") != -1 or mat_low.find("shoe") != -1:
					if is_police:
						dup.albedo_texture = null
						dup.albedo_color = Color(0.06, 0.06, 0.08)
						dup.roughness = 0.26
						dup.metallic = 0.12
					elif identity == "tommy" and use_hawaiian:
						# 1986 汤米标志性干净白色运动鞋
						dup.albedo_texture = null
						dup.albedo_color = Color(0.94, 0.94, 0.96)
						dup.roughness = 0.42
						dup.metallic = 0.04
					elif apply_tint:
						dup.albedo_color = Color.WHITE.lerp(shoe_tint, 0.78)
						dup.roughness = 0.46
				elif mat_low.find("headwear") != -1 or mat_low.find("cap") != -1 or mat_low.find("hat") != -1:
					if apply_tint:
						dup.albedo_color = Color.WHITE.lerp(cap_tint, 0.68)
					dup.roughness = 0.72

				mi.set_surface_override_material(s, dup)

	for c: Node in n.get_children():
		_enhance_node_mats(c, apply_tint, top_tint, bot_tint, shoe_tint, cap_tint, is_police, denim_diff, denim_nor, jersey_diff, jersey_nor, use_hawaiian, identity)


func _set_bone_model_euler(cname: String, deg: Vector3, blend: float = 1.0) -> void:
	if _skel == null or not _bones.has(cname):
		return
	var cur: Vector3 = _current_pose_angles.get(cname, deg) as Vector3
	var smoothed: Vector3 = cur.lerp(deg, clampf(blend, 0.0, 1.0))
	_current_pose_angles[cname] = smoothed

	var info: Dictionary = _bones[cname]
	var idx: int = int(info["idx"])
	var rest_l: Basis = info["rest_l"]
	var rest_g: Basis = info["rest_g"]
	var rest_g_inv: Basis = info["rest_g_inv"]

	var d_basis := Basis.from_euler(Vector3(deg_to_rad(smoothed.x), deg_to_rad(smoothed.y), deg_to_rad(smoothed.z)), EULER_ORDER_YXZ)
	if _is_vc_rig:
		d_basis = (_skel_forward_basis * d_basis * _skel_forward_basis.transposed()).orthonormalized()
	var pose_basis: Basis = (rest_l * (rest_g_inv * d_basis * rest_g)).orthonormalized()
	_skel.set_bone_pose_rotation(idx, pose_basis.get_rotation_quaternion())
	if cname == "Head":
		var h_sc: Vector3 = Vector3(0.001, 0.001, 0.001) if _head_severed else Vector3.ONE
		_skel.set_bone_pose_scale(idx, h_sc)
		if head_node != null:
			head_node.scale = h_sc


func _set_elbow_bend(side_key: String, target_bend_deg: float, blend: float = 1.0, pronation_deg: float = 0.0) -> void:
	var cname: String = side_key + "ForeArm"
	if _skel == null or not _bones.has(cname):
		return
	var cur_b: float = float(_current_elbow_bend.get(side_key, target_bend_deg))
	var smoothed_b: float = lerpf(cur_b, target_bend_deg, clampf(blend, 0.0, 1.0))
	_current_elbow_bend[side_key] = smoothed_b
	var info: Dictionary = _bones[cname]
	var idx: int = int(info["idx"])
	var rest_l: Basis = info["rest_l"]
	var rest_g: Basis = info["rest_g"]
	var rest_g_inv: Basis = info["rest_g_inv"]
	var rest_bend: float = float(_elbow_rest_bend_deg.get(side_key, 12.0))
	var delta_bend_rad: float = deg_to_rad(clampf(smoothed_b - rest_bend, -26.0, 132.0))
	var hinge_g: Vector3 = _elbow_hinge_axis_g.get(side_key, Vector3.RIGHT) as Vector3
	var d_basis := Basis(hinge_g, -delta_bend_rad)
	if absf(pronation_deg) > 0.1 and _forearm_axis_g.has(side_key):
		var f_ax: Vector3 = _forearm_axis_g[side_key] as Vector3
		var p_sign: float = 1.0 if side_key == "Left" else -1.0
		d_basis = (Basis(f_ax, deg_to_rad(pronation_deg * p_sign)) * d_basis).orthonormalized()
	var pose_basis: Basis = (rest_l * (rest_g_inv * d_basis * rest_g)).orthonormalized()
	_skel.set_bone_pose_rotation(idx, pose_basis.get_rotation_quaternion())


func _apply_initial_idle_pose() -> void:
	if _skel == null or _use_native_anim:
		return
	_set_bone_model_euler("LeftShoulder", Vector3(0.0, 0.0, -_shoulder_drop_deg), 1.0)
	_set_bone_model_euler("RightShoulder", Vector3(0.0, 0.0, _shoulder_drop_deg), 1.0)
	_set_bone_model_euler("LeftArm", Vector3(3.0, 2.0, -_arm_relax_deg), 1.0)
	_set_bone_model_euler("RightArm", Vector3(4.0, -2.0, _arm_relax_deg), 1.0)
	var relax_el: float = 19.0 if _is_female_rig else 15.0
	_set_elbow_bend("Left", relax_el, 1.0, 6.0)
	_set_elbow_bend("Right", relax_el + 2.0, 1.0, 6.0)
	_apply_grip_fingers(true, true, 0.28)


func _play_native_anim(anim_name: String, blend_t: float = 0.18) -> void:
	if _anim_player == null or _cur_native_anim == anim_name:
		return
	if _anim_player.has_animation(anim_name):
		var anim: Animation = _anim_player.get_animation(anim_name)
		if anim != null:
			anim.loop_mode = Animation.LOOP_LINEAR
		_anim_player.play(anim_name, blend_t)
		_cur_native_anim = anim_name


func _build_weapon_models() -> void:
	var gun_dark := _mat(Color(0.11, 0.12, 0.14), 0.34, 0.84)
	var gun_polymer := _mat(Color(0.16, 0.17, 0.19), 0.62, 0.18)
	var gun_chrome := _mat(Color(0.76, 0.80, 0.86), 0.18, 0.94)
	var wood_grip := _mat(Color(0.42, 0.23, 0.11), 0.60, 0.05)
	var olive_tube := _mat(Color(0.24, 0.30, 0.21), 0.52, 0.36)
	var copper_mat := _mat(Color(0.84, 0.44, 0.22), 0.28, 0.78)
	var optic_lens := _mat(Color(0.10, 0.88, 0.95), 0.08, 0.25)
	optic_lens.emission_enabled = true
	optic_lens.emission = Color(0.12, 0.90, 0.95)
	optic_lens.emission_energy_multiplier = 1.4

	for wid: String in [
		"pistol", "python", "chromegun", "shotgun", "stubby", "tec9", "uzi", "smg", "mp5",
		"ruger", "carbine", "rpg", "flamethrower", "m60", "minigun", "sniper", "laserscope",
		"brass_knuckle", "screwdriver", "golf_club", "nightstick", "knife", "baseball_bat",
		"hammer", "cleaver", "machete", "katana", "chainsaw",
		"grenade", "remote_grenade", "detonator", "molotov", "teargas", "camera"
	]:
		var hand_gun: Node3D = _create_detailed_gun(wid, gun_dark, gun_polymer, gun_chrome, wood_grip, olive_tube, copper_mat, optic_lens)
		weapon_mount.add_child(hand_gun)
		_weapon_meshes[wid] = hand_gun

	if _back_sling_mount != null:
		for lid: String in ["carbine", "shotgun", "rpg"]:
			var back_gun: Node3D = _create_detailed_gun(lid, gun_dark, gun_polymer, gun_chrome, wood_grip, olive_tube, copper_mat, optic_lens)
			back_gun.visible = false
			_back_sling_mount.add_child(back_gun)
			_sling_meshes[lid] = back_gun

	if _hip_holster_mount != null:
		for sid: String in ["pistol", "smg"]:
			var hip_gun: Node3D = _create_detailed_gun(sid, gun_dark, gun_polymer, gun_chrome, wood_grip, olive_tube, copper_mat, optic_lens)
			hip_gun.scale = Vector3.ONE * 0.86
			hip_gun.visible = false
			_hip_holster_mount.add_child(hip_gun)
			_holster_meshes[sid] = hip_gun

	set_visible_weapon("fists")

	_phone_prop = Node3D.new()
	_phone_prop.visible = false
	var cell_glb: Node3D = VCAssetLoader.load_gltf_node(VC_WEAPON_DIR + "cellphone.glb", true)
	if cell_glb != null:
		cell_glb.rotation_degrees.y = 90.0
		_phone_prop.add_child(cell_glb)
	else:
		_box(_phone_prop, Vector3(0.0, 0.03, -0.04), Vector3(0.062, 0.195, 0.052), gun_dark)
	if _right_hand_att != null:
		_phone_prop.position = Vector3(0.0, 0.04, 0.02)
		_phone_prop.rotation_degrees = Vector3(82.0, 180.0, 0.0)
		_right_hand_att.add_child(_phone_prop)
	else:
		weapon_mount.add_child(_phone_prop)


func _create_detailed_gun(weapon_id: String, gun_dark: Material, gun_poly: Material, gun_chrome: Material, wood: Material, olive: Material, copper: Material, optic: Material) -> Node3D:
	var n := Node3D.new()
	if VC_WEAPON_FILE_MAP.has(weapon_id):
		var w_inst: Node3D = VCAssetLoader.load_gltf_node(VC_WEAPON_DIR + String(VC_WEAPON_FILE_MAP[weapon_id]), true)
		if w_inst != null:
			w_inst.rotation_degrees.y = 90.0
			n.add_child(w_inst)
			return n
	match weapon_id:
		"pistol":
			# 经典 1986 Colt .45 M1911（金属套筒 + 银铬枪管 + 棕木握把护片）
			_box(n, Vector3(0.0, 0.052, -0.105), Vector3(0.028, 0.030, 0.205), gun_dark)
			_box(n, Vector3(0.0, 0.034, -0.095), Vector3(0.025, 0.017, 0.180), gun_chrome)
			_cyl(n, Vector3(0.0, 0.052, -0.212), 0.008, 0.008, 0.032, gun_chrome)
			var grip := _box(n, Vector3(0.0, -0.022, -0.012), Vector3(0.024, 0.110, 0.040), gun_dark)
			grip.rotation_degrees.x = -16.0
			var grip_wood := _box(n, Vector3(0.0, -0.022, -0.012), Vector3(0.028, 0.082, 0.028), wood)
			grip_wood.rotation_degrees.x = -16.0
			_box(n, Vector3(0.0, 0.004, -0.072), Vector3(0.010, 0.024, 0.044), gun_dark)
			_box(n, Vector3(0.0, 0.070, -0.194), Vector3(0.005, 0.007, 0.008), gun_chrome)
		"smg":
			# 经典 1986 Ingram Mac-10（方正紧凑冲锋机匣 + 穿孔消音/枪管护套 + 握把直弹匣）
			_box(n, Vector3(0.0, 0.048, -0.12), Vector3(0.044, 0.054, 0.25), gun_dark)
			_cyl(n, Vector3(0.0, 0.050, -0.32), 0.017, 0.017, 0.17, gun_poly)
			_cyl(n, Vector3(0.0, 0.050, -0.41), 0.012, 0.012, 0.04, gun_chrome)
			var g := _box(n, Vector3(0.0, -0.026, -0.025), Vector3(0.030, 0.115, 0.042), gun_poly)
			g.rotation_degrees.x = -8.0
			var mag := _box(n, Vector3(0.0, -0.105, -0.032), Vector3(0.022, 0.145, 0.030), gun_dark)
			mag.rotation_degrees.x = -8.0
			_box(n, Vector3(0.0, 0.080, -0.08), Vector3(0.016, 0.014, 0.035), gun_chrome)
			_box(n, Vector3(0.0, 0.044, 0.055), Vector3(0.026, 0.038, 0.11), gun_dark)
		"carbine":
			# 经典 1986 M4 / CAR-15（标志性提把照门 + 肋纹护木 + 微弯30发弹匣 + 伸缩枪托）
			_box(n, Vector3(0.0, 0.046, -0.14), Vector3(0.038, 0.058, 0.24), gun_dark)
			_box(n, Vector3(0.0, 0.092, -0.13), Vector3(0.022, 0.014, 0.17), gun_dark)
			_box(n, Vector3(0.0, 0.078, -0.055), Vector3(0.022, 0.026, 0.022), gun_dark)
			_box(n, Vector3(0.0, 0.078, -0.205), Vector3(0.022, 0.026, 0.022), gun_dark)
			_cyl(n, Vector3(0.0, 0.052, -0.37), 0.024, 0.024, 0.22, gun_poly)
			_cyl(n, Vector3(0.0, 0.052, -0.57), 0.010, 0.011, 0.20, gun_dark)
			_box(n, Vector3(0.0, 0.082, -0.49), Vector3(0.012, 0.048, 0.032), gun_dark)
			_cyl(n, Vector3(0.0, 0.052, -0.69), 0.014, 0.012, 0.046, gun_chrome)
			var ag := _box(n, Vector3(0.0, -0.026, -0.032), Vector3(0.026, 0.105, 0.038), gun_poly)
			ag.rotation_degrees.x = -18.0
			var am := _box(n, Vector3(0.0, -0.048, -0.195), Vector3(0.022, 0.135, 0.048), gun_dark)
			am.rotation_degrees.x = 12.0
			_cyl(n, Vector3(0.0, 0.050, 0.06), 0.014, 0.014, 0.16, gun_dark)
			_box(n, Vector3(0.0, 0.034, 0.13), Vector3(0.030, 0.095, 0.14), gun_poly)
		"shotgun":
			# 经典 1986 SPAS-12 战斗霰弹枪（穿孔散热罩 + 管状弹仓 + 护木泵柄）
			_box(n, Vector3(0.0, 0.044, -0.12), Vector3(0.040, 0.056, 0.24), gun_dark)
			_box(n, Vector3(0.0, 0.064, -0.37), Vector3(0.036, 0.030, 0.34), gun_poly)
			_cyl(n, Vector3(0.0, 0.058, -0.44), 0.014, 0.014, 0.56, gun_dark)
			_cyl(n, Vector3(0.0, 0.030, -0.39), 0.013, 0.013, 0.46, gun_chrome)
			_cyl(n, Vector3(0.0, 0.028, -0.33), 0.023, 0.023, 0.20, gun_poly)
			var sg_g := _box(n, Vector3(0.0, -0.026, -0.018), Vector3(0.026, 0.105, 0.040), gun_poly)
			sg_g.rotation_degrees.x = -18.0
			var st := _box(n, Vector3(0.0, 0.022, 0.11), Vector3(0.032, 0.080, 0.24), gun_dark)
			st.rotation_degrees.x = -10.0
		"rpg":
			# 经典 1986 RPG-7（木质隔热护套 + 喇叭尾喷口 + 尖锥 PG-7V 火箭弹头）
			_cyl(n, Vector3(0.0, 0.068, -0.18), 0.036, 0.036, 0.88, gun_dark)
			_cyl(n, Vector3(0.0, 0.068, -0.08), 0.043, 0.043, 0.36, wood)
			_cyl(n, Vector3(0.0, 0.068, 0.30), 0.064, 0.036, 0.18, gun_dark)
			_cyl(n, Vector3(0.0, 0.068, -0.71), 0.010, 0.068, 0.24, olive)
			_cyl(n, Vector3(0.0, 0.068, -0.55), 0.068, 0.038, 0.10, olive)
			_box(n, Vector3(0.0, -0.012, -0.08), Vector3(0.026, 0.105, 0.038), wood)
			_box(n, Vector3(0.0, -0.012, -0.24), Vector3(0.024, 0.085, 0.034), wood)
		"katana":
			# 经典 1986 东洋武士刀（黑金菱纹刀柄 + 黄金刀镡 + 微弯亮铬刃身）
			_cyl(n, Vector3(0.0, 0.0, 0.06), 0.015, 0.016, 0.25, gun_poly)
			_cyl(n, Vector3(0.0, 0.0, -0.07), 0.038, 0.038, 0.012, copper)
			var blade_1 := _box(n, Vector3(0.0, 0.004, -0.34), Vector3(0.007, 0.030, 0.54), gun_chrome)
			blade_1.rotation_degrees.x = 2.0
			var blade_2 := _box(n, Vector3(0.0, 0.020, -0.74), Vector3(0.006, 0.025, 0.30), gun_chrome)
			blade_2.rotation_degrees.x = 6.5
		"minigun":
			# 经典 1986 M134 六管加特林机枪（顶部电锯式提把 + 大弹鼓 + 可旋转六管枪管簇）
			_cyl(n, Vector3(0.0, 0.035, -0.06), 0.082, 0.082, 0.32, gun_dark)
			_cyl(n, Vector3(0.0, -0.065, 0.02), 0.095, 0.095, 0.20, olive)
			_box(n, Vector3(0.0, 0.145, -0.05), Vector3(0.024, 0.020, 0.24), gun_chrome)
			_box(n, Vector3(0.0, 0.100, 0.06), Vector3(0.024, 0.095, 0.024), gun_dark)
			_box(n, Vector3(0.0, 0.100, -0.16), Vector3(0.024, 0.095, 0.024), gun_dark)
			var barrel_grp := Node3D.new()
			barrel_grp.position = Vector3(0.0, 0.035, -0.48)
			n.add_child(barrel_grp)
			for bi: int in range(6):
				var ba: float = float(bi) * TAU / 6.0
				_cyl(barrel_grp, Vector3(cos(ba) * 0.036, sin(ba) * 0.036, 0.0), 0.011, 0.011, 0.56, gun_dark)
			_cyl(barrel_grp, Vector3(0.0, 0.0, -0.18), 0.055, 0.055, 0.025, gun_chrome)
			_cyl(barrel_grp, Vector3(0.0, 0.0, 0.08), 0.055, 0.055, 0.025, gun_chrome)
			_minigun_barrels = barrel_grp
		"python":
			# 经典 .357 柯尔特蟒蛇银色左轮（转轮弹巢 + 长铬枪管 + 实木握把）
			_cyl(n, Vector3(0.0, 0.052, -0.15), 0.014, 0.014, 0.22, gun_chrome)
			_cyl(n, Vector3(0.0, 0.044, -0.06), 0.024, 0.024, 0.055, gun_chrome)
			var py_g := _box(n, Vector3(0.0, -0.020, 0.0), Vector3(0.026, 0.105, 0.042), wood)
			py_g.rotation_degrees.x = -18.0
		"mp5":
			# MP5 战术冲锋枪（圆筒护木 + 弯弹匣 + 固定枪托）
			_box(n, Vector3(0.0, 0.048, -0.14), Vector3(0.040, 0.054, 0.30), gun_dark)
			_cyl(n, Vector3(0.0, 0.052, -0.34), 0.015, 0.015, 0.14, gun_poly)
			var mp_mag := _box(n, Vector3(0.0, -0.065, -0.16), Vector3(0.022, 0.14, 0.030), gun_dark)
			mp_mag.rotation_degrees.x = 12.0
			_box(n, Vector3(0.0, 0.044, 0.09), Vector3(0.032, 0.068, 0.18), gun_poly)
		"stubby":
			# 短管双发霰弹枪（锯短双联枪管 + 雕花木质护手与握把）
			_cyl(n, Vector3(-0.014, 0.052, -0.22), 0.013, 0.013, 0.34, gun_dark)
			_cyl(n, Vector3(0.014, 0.052, -0.22), 0.013, 0.013, 0.34, gun_dark)
			_box(n, Vector3(0.0, 0.028, -0.16), Vector3(0.040, 0.032, 0.18), wood)
			var st_g := _box(n, Vector3(0.0, -0.012, 0.04), Vector3(0.032, 0.065, 0.14), wood)
			st_g.rotation_degrees.x = -24.0
		"sniper":
			# .308 狙击步枪 / PSG-1（超长精密枪管 + 顶部高倍瞄准镜 + 战术枪托）
			_box(n, Vector3(0.0, 0.044, -0.14), Vector3(0.036, 0.054, 0.34), gun_dark)
			_cyl(n, Vector3(0.0, 0.052, -0.58), 0.012, 0.014, 0.56, gun_dark)
			_cyl(n, Vector3(0.0, 0.105, -0.18), 0.020, 0.018, 0.28, gun_poly)
			_cyl(n, Vector3(0.0, 0.105, -0.32), 0.022, 0.022, 0.015, optic)
			_box(n, Vector3(0.0, 0.024, 0.14), Vector3(0.036, 0.088, 0.24), gun_poly)
		"flamethrower":
			# 军用火焰喷射器（亮橙高压燃料罐 + 金属双喷管 + 点火嘴）
			var flame_tank := _mat(Color(0.88, 0.22, 0.10), 0.32, 0.55)
			_cyl(n, Vector3(0.0, 0.020, -0.06), 0.068, 0.068, 0.36, flame_tank)
			_cyl(n, Vector3(0.0, 0.055, -0.46), 0.020, 0.020, 0.48, gun_dark)
			_cyl(n, Vector3(0.0, 0.055, -0.72), 0.030, 0.022, 0.07, copper)
		"m60":
			# M60 重机枪（厚重枪身 + 侧挂子弹箱 + 重型枪管）
			_box(n, Vector3(0.0, 0.048, -0.18), Vector3(0.065, 0.075, 0.44), gun_dark)
			_box(n, Vector3(-0.075, -0.01, -0.16), Vector3(0.08, 0.14, 0.14), olive)
			_cyl(n, Vector3(0.0, 0.055, -0.56), 0.018, 0.020, 0.44, gun_dark)
			_box(n, Vector3(0.0, 0.036, 0.14), Vector3(0.050, 0.095, 0.22), gun_poly)
		"baseball_bat":
			_cyl(n, Vector3(0.0, 0.0, -0.32), 0.034, 0.016, 0.78, wood)
		"golf_club":
			_cyl(n, Vector3(0.0, 0.0, -0.38), 0.008, 0.010, 0.86, gun_chrome)
			_box(n, Vector3(0.04, 0.0, -0.82), Vector3(0.095, 0.042, 0.028), gun_chrome)
		"nightstick":
			_cyl(n, Vector3(0.0, 0.0, -0.24), 0.018, 0.018, 0.56, gun_poly)
			_box(n, Vector3(0.06, 0.0, -0.06), Vector3(0.12, 0.022, 0.022), gun_poly)
		"knife", "machete":
			var blen: float = 0.50 if weapon_id == "machete" else 0.24
			_cyl(n, Vector3(0.0, 0.0, 0.04), 0.015, 0.015, 0.14, gun_poly)
			_box(n, Vector3(0.0, 0.004, -blen * 0.5 - 0.03), Vector3(0.007, 0.038, blen), gun_chrome)
		"chainsaw":
			# 工业亮橙油锯（引擎主体 + 环形握把 + 长链锯导板）
			var saw_orange := _mat(Color(0.96, 0.44, 0.06), 0.34, 0.22)
			_box(n, Vector3(0.0, 0.04, -0.04), Vector3(0.16, 0.15, 0.26), saw_orange)
			_box(n, Vector3(0.0, 0.04, -0.44), Vector3(0.018, 0.088, 0.58), gun_chrome)
			_box(n, Vector3(0.0, 0.13, -0.04), Vector3(0.18, 0.020, 0.020), gun_dark)
		"grenade":
			var g_m := MeshInstance3D.new()
			var gs := SphereMesh.new()
			gs.radius = 0.052
			gs.height = 0.115
			g_m.mesh = gs
			g_m.material_override = olive
			g_m.position = Vector3(0.0, 0.02, -0.05)
			n.add_child(g_m)
		"molotov":
			_cyl(n, Vector3(0.0, 0.02, -0.05), 0.022, 0.036, 0.20, copper)
		"teargas":
			_cyl(n, Vector3(0.0, 0.02, -0.05), 0.035, 0.035, 0.16, gun_dark)
		"camera":
			_box(n, Vector3(0.0, 0.04, -0.08), Vector3(0.13, 0.085, 0.065), gun_dark)
			_cyl(n, Vector3(0.0, 0.04, -0.14), 0.028, 0.030, 0.06, gun_chrome)
	return n


func set_phone_visible(show_phone: bool) -> void:
	if _phone_prop != null and is_instance_valid(_phone_prop):
		var changed: bool = (_phone_prop.visible != show_phone)
		_phone_prop.visible = show_phone
		if show_phone:
			if changed:
				_gesture_clock = 0.0
			for k: String in _weapon_meshes.keys():
				(_weapon_meshes[k] as Node3D).visible = false
		elif changed:
			set_visible_weapon(_active_weapon_id)


static func _is_firearm_weapon(wid: String) -> bool:
	return wid in [
		"pistol", "python", "chromegun", "shotgun", "spas12", "stubby",
		"tec9", "uzi", "smg", "ingram", "mp5", "ruger", "kruger", "carbine", "m4",
		"rpg", "flamethrower", "m60", "minigun", "sniper", "laserscope", "camera"
	]


static func _is_melee_or_thrown_prop(wid: String) -> bool:
	return wid in [
		"brass_knuckle", "screwdriver", "golf_club", "nightstick", "knife",
		"baseball_bat", "hammer", "cleaver", "machete", "katana", "chainsaw",
		"grenade", "molotov", "teargas"
	]


func set_visible_weapon(weapon_id: String) -> void:
	_active_weapon_id = weapon_id
	var model_key: String = weapon_id
	if not _weapon_meshes.has(model_key):
		var wcfg: Dictionary = WeaponCatalog.get_by_id(weapon_id)
		model_key = String(wcfg.get("model", "none"))
	for k: String in _weapon_meshes.keys():
		(_weapon_meshes[k] as Node3D).visible = (k == model_key)
	if muzzle_marker != null:
		match model_key:
			"pistol", "python":
				muzzle_marker.position = Vector3(0.0, 0.052, -0.26)
			"smg", "mp5", "tec9", "uzi":
				muzzle_marker.position = Vector3(0.0, 0.052, -0.44)
			"carbine", "ruger", "m60":
				muzzle_marker.position = Vector3(0.0, 0.054, -0.75)
			"shotgun", "chromegun":
				muzzle_marker.position = Vector3(0.0, 0.058, -0.73)
			"stubby":
				muzzle_marker.position = Vector3(0.0, 0.054, -0.42)
			"sniper", "laserscope":
				muzzle_marker.position = Vector3(0.0, 0.054, -0.88)
			"flamethrower":
				muzzle_marker.position = Vector3(0.0, 0.055, -0.78)
			"rpg":
				muzzle_marker.position = Vector3(0.0, 0.068, -0.84)
			"minigun":
				muzzle_marker.position = Vector3(0.0, 0.035, -0.78)
			"katana", "baseball_bat", "golf_club", "machete", "chainsaw":
				muzzle_marker.position = Vector3(0.0, 0.02, -0.82)
			_:
				muzzle_marker.position = Vector3(0.0, 0.052, -0.28)
	if breech_marker != null:
		match weapon_id:
			"pistol":
				breech_marker.position = Vector3(0.022, 0.056, -0.08)
			"smg":
				breech_marker.position = Vector3(0.028, 0.054, -0.11)
			"carbine":
				breech_marker.position = Vector3(0.030, 0.054, -0.14)
			"shotgun":
				breech_marker.position = Vector3(0.028, 0.052, -0.11)
			_:
				breech_marker.position = Vector3(0.025, 0.052, -0.10)
	_refresh_holster_and_sling_visibility()


func set_loadout_visuals(active_weapon_id: String, _slung_long_id_in: String, _holstered_side_id_in: String) -> void:
	_active_weapon_id = active_weapon_id
	set_visible_weapon(active_weapon_id)


func set_seated_scale(mult: float) -> void:
	scale = _base_scale * mult
	if _contact_shadow_mi != null and is_instance_valid(_contact_shadow_mi):
		_contact_shadow_mi.visible = mult >= 0.98


func set_seated_recline(recline_deg: float) -> void:
	_seated_recline_deg = clampf(recline_deg, 4.0, 28.0)


func set_steering_ik_targets(active: bool, left_world: Vector3 = Vector3.ZERO, right_world: Vector3 = Vector3.ZERO, recline_deg: float = 16.0) -> void:
	_steering_ik_active = active
	if active:
		_steering_left_world = left_world
		_steering_right_world = right_world
		_seated_recline_deg = clampf(recline_deg, 4.0, 28.0)


func _solve_arm_ik(side_key: String, target_world: Vector3, pole_char_offset: Vector3, palm_dir_char: Vector3) -> void:
	if _skel == null or not _skel.is_inside_tree() or not _arm_ik_info.has(side_key):
		return
	var info: Dictionary = _arm_ik_info[side_key]
	var u_idx: int = int(info["u_idx"])
	var f_idx: int = int(info["f_idx"])
	var h_idx: int = int(info["h_idx"])
	var u_parent: int = int(info["u_parent"])
	var l1: float = float(info["l1"])
	var l2: float = float(info["l2"])
	var u_rest_l: Basis = info["u_rest_l"]
	var f_rest_l: Basis = info["f_rest_l"]
	var u_local_dir: Vector3 = info["u_local_dir"]
	var f_local_dir: Vector3 = info["f_local_dir"]

	var s_pos: Vector3 = _skel.get_bone_global_pose(u_idx).origin
	var t_pos: Vector3 = _skel.to_local(target_world)

	var char_basis_ortho: Basis = global_transform.basis.orthonormalized()
	var skel_basis_inv: Basis = _skel.global_transform.basis.orthonormalized().transposed()

	# Convert desired elbow pole offset from CharacterVisuals local space to skeleton space
	var s_world: Vector3 = _skel.to_global(s_pos)
	var pole_world: Vector3 = s_world + (global_transform.basis * pole_char_offset)
	var p_pos: Vector3 = _skel.to_local(pole_world)

	var to_t: Vector3 = t_pos - s_pos
	var raw_d: float = to_t.length()
	if raw_d < 0.001:
		return
	var min_d: float = absf(l1 - l2) + 0.015
	var max_d: float = (l1 + l2) * 0.982
	var d: float = clampf(raw_d, min_d, max_d)
	var dir: Vector3 = to_t / raw_d

	var cos_a: float = clampf((l1 * l1 + d * d - l2 * l2) / maxf(2.0 * l1 * d, 0.0001), -1.0, 1.0)
	var sin_a: float = sqrt(maxf(0.0, 1.0 - cos_a * cos_a))

	var pole_vec: Vector3 = p_pos - s_pos
	var bend_dir: Vector3 = pole_vec - dir * pole_vec.dot(dir)
	if bend_dir.length_squared() < 0.0001:
		bend_dir = dir.cross(Vector3.UP)
		if bend_dir.length_squared() < 0.0001:
			bend_dir = dir.cross(Vector3.RIGHT)
	bend_dir = bend_dir.normalized()

	var e_pos: Vector3 = s_pos + dir * (l1 * cos_a) + bend_dir * (l1 * sin_a)
	var d1: Vector3 = (e_pos - s_pos).normalized()
	var t_clamped: Vector3 = s_pos + dir * d
	var d2: Vector3 = (t_clamped - e_pos).normalized()

	# 1. Solve UpperArm global basis via minimal swing from neutral pose
	var u_parent_g: Basis = _skel.get_bone_global_pose(u_parent).basis.orthonormalized() if u_parent >= 0 else Basis.IDENTITY
	var u_neutral_g: Basis = (u_parent_g * u_rest_l).orthonormalized()
	var u_cur_dir: Vector3 = (u_neutral_g * u_local_dir).normalized()
	var q_u: Quaternion = Quaternion(u_cur_dir, d1)
	var u_global_b: Basis = (Basis(q_u) * u_neutral_g).orthonormalized()
	var u_local_b: Basis = (u_parent_g.transposed() * u_global_b).orthonormalized()
	_skel.set_bone_pose_rotation(u_idx, u_local_b.get_rotation_quaternion())

	# 2. Solve ForeArm global basis via minimal swing, then blend forearm pronation toward desired palm direction
	var f_neutral_g: Basis = (u_global_b * f_rest_l).orthonormalized()
	var f_cur_dir: Vector3 = (f_neutral_g * f_local_dir).normalized()
	var q_f: Quaternion = Quaternion(f_cur_dir, d2)
	var f_global_b: Basis = (Basis(q_f) * f_neutral_g).orthonormalized()

	var palm_skel: Vector3 = (skel_basis_inv * (char_basis_ortho * palm_dir_char.normalized())).normalized()
	var palm_perp: Vector3 = palm_skel - d2 * palm_skel.dot(d2)
	if palm_perp.length_squared() > 0.001:
		palm_perp = palm_perp.normalized()
		var cur_f_z: Vector3 = f_global_b.z - d2 * f_global_b.z.dot(d2)
		if cur_f_z.length_squared() > 0.001:
			cur_f_z = cur_f_z.normalized()
			var twist_ang: float = cur_f_z.signed_angle_to(palm_perp, d2)
			# Apply ~55% of pronation along forearm to avoid wrist candy-wrapper artifacts
			f_global_b = (Basis(d2, twist_ang * 0.55) * f_global_b).orthonormalized()

	var f_local_b: Basis = (u_global_b.transposed() * f_global_b).orthonormalized()
	_skel.set_bone_pose_rotation(f_idx, f_local_b.get_rotation_quaternion())

	# 3. Orient Hand so fingers align forward around wheel rim (+Y) and palm (+Z) faces inward toward wheel center
	if palm_perp.length_squared() > 0.001:
		var h_y: Vector3 = d2
		var h_z: Vector3 = palm_perp
		var h_x: Vector3 = h_y.cross(h_z).normalized()
		h_z = h_x.cross(h_y).normalized()
		var h_global_b := Basis(h_x, h_y, h_z).orthonormalized()
		var h_local_b: Basis = (f_global_b.transposed() * h_global_b).orthonormalized()
		_skel.set_bone_pose_rotation(h_idx, h_local_b.get_rotation_quaternion())


func _apply_grip_fingers(curl_left: bool, curl_right: bool, curl_strength: float = 1.0) -> void:
	if _skel == null or _finger_bones.is_empty():
		return
	for fb: Dictionary in _finger_bones:
		var is_l: bool = bool(fb["is_left"])
		var active: bool = curl_left if is_l else curl_right
		var idx: int = int(fb["idx"])
		var rest_l: Basis = fb["rest_l"]
		if not active:
			_skel.set_bone_pose_rotation(idx, rest_l.get_rotation_quaternion())
			continue
		var is_thumb: bool = bool(fb["is_thumb"])
		var is_prox: bool = bool(fb["is_proximal"])
		var curl_b := Basis.IDENTITY
		if is_thumb:
			var s: float = 1.0 if is_l else -1.0
			curl_b = Basis.from_euler(Vector3(deg_to_rad((-16.0 if is_prox else -28.0) * curl_strength), deg_to_rad(s * (-22.0 if is_prox else -14.0) * curl_strength), deg_to_rad(s * (-38.0 if is_prox else -44.0) * curl_strength)))
		else:
			var ang: float = (76.0 if is_prox else 88.0) * curl_strength
			curl_b = Basis.from_euler(Vector3(deg_to_rad(ang), 0.0, 0.0))
		_skel.set_bone_pose_rotation(idx, (rest_l * curl_b).orthonormalized().get_rotation_quaternion())


func _reset_grip_fingers() -> void:
	if _skel == null or _finger_bones.is_empty():
		return
	for fb: Dictionary in _finger_bones:
		_skel.set_bone_pose_rotation(int(fb["idx"]), (fb["rest_l"] as Basis).get_rotation_quaternion())


func _refresh_holster_and_sling_visibility() -> void:
	# 保持干净角色剪影：未掏出的长枪不挂在后背上，仅手部展示当前持有武器
	for k: String in _sling_meshes.keys():
		(_sling_meshes[k] as Node3D).visible = false
	for k2: String in _holster_meshes.keys():
		(_holster_meshes[k2] as Node3D).visible = false


func trigger_fire_recoil(weapon_id: String = "") -> void:
	var wid: String = weapon_id if weapon_id != "" else _active_weapon_id
	_aim_blend = 1.0
	match wid:
		"pistol":
			_recoil_kick = minf(1.2, _recoil_kick + 0.72)
			_recoil_pitch = minf(22.0, _recoil_pitch + 14.0)
			_recoil_roll = randf_range(-4.5, 4.5)
		"smg":
			_recoil_kick = minf(1.0, _recoil_kick + 0.44)
			_recoil_pitch = minf(15.0, _recoil_pitch + 6.5)
			_recoil_roll = randf_range(-3.5, 3.5)
		"carbine":
			_recoil_kick = minf(1.1, _recoil_kick + 0.52)
			_recoil_pitch = minf(16.0, _recoil_pitch + 7.2)
			_recoil_roll = randf_range(-2.5, 2.5)
		"shotgun":
			_recoil_kick = minf(1.35, _recoil_kick + 1.05)
			_recoil_pitch = minf(13.0, _recoil_pitch + 11.0)
			_recoil_roll = randf_range(-4.5, 4.5)
			_pump_phase = 1.0
		"rpg":
			_recoil_kick = minf(1.5, _recoil_kick + 1.25)
			_recoil_pitch = minf(22.0, _recoil_pitch + 14.0)
			_recoil_roll = 0.0
		"minigun":
			_recoil_kick = minf(0.95, _recoil_kick + 0.34)
			_recoil_pitch = minf(10.0, _recoil_pitch + 3.8)
			_recoil_roll = randf_range(-2.2, 2.2)
			_minigun_spin_speed = 26.0
		_:
			_recoil_kick = minf(1.0, _recoil_kick + 0.5)
			_recoil_pitch = minf(14.0, _recoil_pitch + 8.0)


func trigger_hit_flinch(hit_from_world: Vector3, strength: float = 1.0, hit_zone: String = "torso") -> void:
	if _ragdoll_active:
		return
	if _knockdown_active:
		_floor_hit_timer = 0.24
		return
	var away_w: Vector3 = global_position - hit_from_world
	away_w.y = 0.0
	if away_w.length() < 0.05:
		away_w = global_transform.basis.z
	else:
		away_w = away_w.normalized()
	var local_dir: Vector3 = global_transform.basis.orthonormalized().transposed() * away_w
	var lnorm: Vector3 = local_dir.normalized()
	_hit_flinch_strength = clampf(strength, 0.45, 1.85)
	_hit_flinch_local = lnorm * _hit_flinch_strength
	_hit_flinch_zone = hit_zone if hit_zone != "" else "torso"
	if _hit_flinch_zone == "wall":
		_hit_flinch_clip = "hit_wall"
	elif _hit_flinch_zone == "head":
		_hit_flinch_clip = "hit_head"
	elif _hit_flinch_zone == "gut":
		_hit_flinch_clip = "hit_bodyblow"
	elif lnorm.z < -0.38:
		_hit_flinch_clip = "hit_behind"
	elif lnorm.x > 0.45:
		_hit_flinch_clip = "hit_l"
	elif lnorm.x < -0.45:
		_hit_flinch_clip = "hit_r"
	else:
		_hit_flinch_clip = "hit_chest" if _hit_flinch_zone == "melee" else "hit_front"
	if _hit_flinch_zone in ["torso", "left", "right", "legs"]:
		_shot_partial_clip = "shot_left_p" if _hit_flinch_zone == "left" else ("shot_right_p" if _hit_flinch_zone == "right" else "shot_partial")
		_shot_partial_dur = 0.34
		_shot_partial_timer = _shot_partial_dur
	_hit_flinch_dur = 0.44 if _hit_flinch_zone in ["head", "legs", "melee", "gut", "wall"] else 0.36
	_hit_flinch_timer = _hit_flinch_dur


func set_airborne_state(airborne: bool, vert_vel: float, _unused_flag: bool = false) -> void:
	_is_airborne = airborne
	_air_vert_vel = vert_vel
	_is_parachuting = false


func trigger_landing(impact_speed: float) -> void:
	if _ragdoll_active or _knockdown_active:
		return
	var imp: float = absf(impact_speed)
	if imp < 2.2:
		return
	_landing_strength = clampf((imp - 2.4) / 11.0, 0.22, 1.0)
	_landing_dur = lerpf(0.24, 0.50, _landing_strength)
	_landing_timer = _landing_dur


func set_vehicle_transition(mode: String, progress: float, side: float = -1.0, is_jack: bool = false, clip_override: String = "") -> void:
	_veh_trans_progress = clampf(progress, 0.0, 1.0)
	_veh_trans_side = 1.0 if side > 0.0 else -1.0
	_veh_trans_is_jack = is_jack
	if clip_override != "":
		_veh_trans_clip_override = clip_override
	elif mode == "locked_door":
		_veh_trans_clip_override = String(PED_IFP_VEHICLE_CLIPS["locked_rhs" if _veh_trans_side > 0.0 else "locked_lhs"])
	elif mode == "align_low":
		_veh_trans_clip_override = String(PED_IFP_VEHICLE_CLIPS["align_rhs" if _veh_trans_side > 0.0 else "align_lhs"])
	elif mode == "align_high":
		_veh_trans_clip_override = String(PED_IFP_VEHICLE_CLIPS["alignhi_rhs" if _veh_trans_side > 0.0 else "alignhi_lhs"])
	elif mode == "shuffle":
		_veh_trans_clip_override = String(PED_IFP_VEHICLE_CLIPS["shuffle_low" if _veh_is_low else "shuffle_std"])
	elif mode == "shuffle_alt":
		_veh_trans_clip_override = String(PED_IFP_VEHICLE_CLIPS["shuffle_lo_alt"])
	elif mode == "qjack":
		_veh_trans_clip_override = String(PED_IFP_VEHICLE_CLIPS["qjack"])
	elif mode == "rolldoor":
		_veh_trans_clip_override = String(PED_IFP_VEHICLE_CLIPS["rolldoor_low" if _veh_is_low else "rolldoor_std"])
	elif mode == "crawlout":
		_veh_trans_clip_override = String(PED_IFP_VEHICLE_CLIPS["crawlout_rhs"])
	elif mode == "":
		_veh_trans_clip_override = ""


func trigger_vehicle_exit(is_bike: bool = false, side: float = -1.0, is_low: bool = false) -> void:
	_exit_is_bike = is_bike
	_exit_side = 1.0 if side > 0.0 else -1.0
	_exit_trans_dur = 0.36 if is_bike else 0.42
	_exit_trans_timer = _exit_trans_dur
	if is_bike:
		_exit_trans_clip = ""
	elif is_low or _veh_is_low:
		_exit_trans_clip = String(PED_IFP_VEHICLE_CLIPS["getout_low_rhs" if _exit_side > 0.0 else "getout_low_lhs"])
	else:
		_exit_trans_clip = String(PED_IFP_VEHICLE_CLIPS["getout_std_rhs" if _exit_side > 0.0 else "getout_std_lhs"])


func set_limp_factor(factor: float) -> void:
	_limp_factor = clampf(factor, 0.0, 1.0)


func set_cover_state(mode: String, peek_side: float = 1.0) -> void:
	_cover_mode = mode
	_cover_peek_side = 1.0 if peek_side >= 0.0 else -1.0


func set_wall_obstruct(factor: float) -> void:
	_wall_obstruct_target = clampf(factor, 0.0, 1.0)


func set_locomotion_state(
	move_ratio: float,
	sprint_weight: float,
	exhausted: bool = false,
	strafe_local: Vector2 = Vector2.ZERO,
	weapon_group: String = "",
	jump_stage: String = "",
	jump_progress: float = 0.0,
	transient_clip: String = "",
	transient_progress: float = 0.0
) -> void:
	_ctrl_loco_active = true
	_ctrl_move_ratio = maxf(0.0, move_ratio)
	_ctrl_sprint_weight = clampf(sprint_weight, 0.0, 1.0)
	_ctrl_exhausted = exhausted
	_ctrl_strafe_local = strafe_local
	_ctrl_weapon_group = weapon_group if weapon_group != "" else resolve_weapon_motion_group(_active_weapon_id)
	_ctrl_jump_stage = jump_stage
	_ctrl_jump_progress = clampf(jump_progress, 0.0, 1.0)
	_ctrl_transient_clip = transient_clip
	_ctrl_transient_progress = clampf(transient_progress, 0.0, 1.0)


func set_action_clip_state(clip_id: String, phase_01: float = 0.0) -> void:
	_action_clip_id = clip_id
	_action_clip_phase = clampf(phase_01, 0.0, 1.0)


static func get_motion_clip_duration(clip_id: String, fallback: float = 1.0) -> float:
	_ensure_motion_bank_loaded()
	if _motion_clips.has(clip_id):
		return maxf(0.05, float(_motion_clips[clip_id]["dur"]))
	return fallback


static func sample_motion_fwd_speed(clip_id: String, elapsed: float, dt: float) -> float:
	_ensure_motion_bank_loaded()
	if not _motion_clips.has(clip_id):
		return 0.0
	var clip: Dictionary = _motion_clips[clip_id]
	var dur: float = maxf(0.05, float(clip["dur"]))
	if elapsed >= dur:
		return 0.0
	var fcnt: int = int(clip["frames"])
	var curve: PackedFloat32Array = clip["fwd_curve"]
	if fcnt < 2 or curve.size() < fcnt:
		return float(clip["disp_fwd"]) / dur
	var step_dt: float = maxf(0.004, dt)
	var t0: float = clampf(elapsed, 0.0, dur)
	var t1: float = clampf(elapsed + step_dt, 0.0, dur)
	if t1 <= t0 + 0.0001:
		return 0.0
	var u0: float = (t0 / dur) * float(fcnt - 1)
	var i0: int = clampi(int(floor(u0)), 0, fcnt - 1)
	var j0: int = mini(i0 + 1, fcnt - 1)
	var f0: float = lerpf(curve[i0], curve[j0], u0 - float(i0))
	var u1: float = (t1 / dur) * float(fcnt - 1)
	var i1: int = clampi(int(floor(u1)), 0, fcnt - 1)
	var j1: int = mini(i1 + 1, fcnt - 1)
	var f1: float = lerpf(curve[i1], curve[j1], u1 - float(i1))
	return (f1 - f0) / (t1 - t0)


static func resolve_weapon_motion_group(wid: String) -> String:
	match wid:
		"", "fists", "brass_knuckle", "brass_knuckles":
			return "unarmed"
		"chainsaw":
			return "chainsaw"
		"rpg", "minigun", "flamethrower", "m60":
			return "heavy"
		"shotgun", "chromegun", "chrome_shotgun", "spas12", "stubby", "stubby_shotgun", "carbine", "m4", "ruger", "kruger", "sniper", "laserscope":
			return "two_armed_gun"
		"baseball_bat", "golf_club", "katana", "machete":
			return "two_handed_melee"
		_:
			return "one_armed"


static func _ensure_motion_bank_loaded() -> void:
	if _motion_bank_loaded:
		return
	_motion_bank_loaded = true
	if not FileAccess.file_exists(MOTION_BANK_PATH):
		return
	var raw: PackedByteArray = FileAccess.get_file_as_bytes(MOTION_BANK_PATH)
	if raw.size() < 20:
		return
	var sp := StreamPeerBuffer.new()
	sp.big_endian = false
	sp.data_array = raw
	var magic: String = sp.get_partial_data(4)[1].get_string_from_ascii()
	if magic != "HMOT":
		return
	var ver: int = sp.get_u32()
	if ver != 1:
		return
	var bone_cnt: int = int(sp.get_u32())
	var clip_cnt: int = int(sp.get_u32())
	if bone_cnt <= 0 or bone_cnt > 64 or clip_cnt <= 0:
		return
	_motion_bone_names.resize(bone_cnt)
	for bi: int in range(bone_cnt):
		var nlen: int = int(sp.get_u16())
		_motion_bone_names[bi] = (sp.get_partial_data(nlen)[1] as PackedByteArray).get_string_from_utf8()
	const INV_Q: float = 1.0 / 32767.0
	for _ci: int in range(clip_cnt):
		var clen: int = int(sp.get_u16())
		var cname: String = (sp.get_partial_data(clen)[1] as PackedByteArray).get_string_from_utf8()
		var dur: float = sp.get_float()
		var disp_fwd: float = sp.get_float()
		var disp_right: float = sp.get_float()
		var flags: int = int(sp.get_u32())
		var rot_mask: int = int(sp.get_u32())
		var trans_mask: int = int(sp.get_u32())
		var frame_cnt: int = int(sp.get_u32())
		var quats: Array[Quaternion] = []
		quats.resize(frame_cnt * bone_cnt)
		var trans := PackedVector3Array()
		trans.resize(frame_cnt * bone_cnt)
		var fwd_curve := PackedFloat32Array()
		fwd_curve.resize(frame_cnt)
		for fi: int in range(frame_cnt):
			var base_off: int = fi * bone_cnt
			for bi: int in range(bone_cnt):
				if (rot_mask & (1 << bi)) != 0:
					var qx: float = float(sp.get_16()) * INV_Q
					var qy: float = float(sp.get_16()) * INV_Q
					var qz: float = float(sp.get_16()) * INV_Q
					var qw: float = float(sp.get_16()) * INV_Q
					quats[base_off + bi] = Quaternion(qx, qy, qz, qw).normalized()
				else:
					quats[base_off + bi] = Quaternion.IDENTITY
				if (trans_mask & (1 << bi)) != 0:
					var tx: float = sp.get_float()
					var ty: float = sp.get_float()
					var tz: float = sp.get_float()
					trans[base_off + bi] = Vector3(tx, ty, tz)
				else:
					trans[base_off + bi] = Vector3.ZERO
			fwd_curve[fi] = sp.get_float()
		_motion_clips[cname] = {
			"dur": dur,
			"disp_fwd": disp_fwd,
			"disp_right": disp_right,
			"loop": (flags & 1) != 0,
			"rot_mask": rot_mask,
			"trans_mask": trans_mask,
			"frames": frame_cnt,
			"quats": quats,
			"trans": trans,
			"fwd_curve": fwd_curve,
		}


func _init_motion_rig_mapping(sk: Skeleton3D) -> void:
	_ensure_motion_bank_loaded()
	var n: int = _motion_bone_names.size()
	if n == 0:
		return
	_motion_bone_map.resize(n)
	_motion_rest_q.resize(n)
	_motion_rest_t.resize(n)
	_motion_pose_q.resize(n)
	_motion_pose_t.resize(n)
	_motion_tmp_q.resize(n)
	_motion_tmp_t.resize(n)
	_motion_smooth_q.resize(n)
	_motion_smooth_t.resize(n)
	for i: int in range(n):
		var bidx: int = find_motion_bone_index(sk, _motion_bone_names[i])
		_motion_bone_map[i] = bidx
		if bidx >= 0:
			var rxf: Transform3D = sk.get_bone_rest(bidx)
			_motion_rest_q[i] = rxf.basis.orthonormalized().get_rotation_quaternion()
			_motion_rest_t[i] = rxf.origin
		else:
			_motion_rest_q[i] = Quaternion.IDENTITY
			_motion_rest_t[i] = Vector3.ZERO
		_motion_pose_q[i] = _motion_rest_q[i]
		_motion_pose_t[i] = _motion_rest_t[i]
		_motion_tmp_q[i] = _motion_rest_q[i]
		_motion_tmp_t[i] = _motion_rest_t[i]
		_motion_smooth_q[i] = _motion_rest_q[i]
		_motion_smooth_t[i] = _motion_rest_t[i]


func _can_use_motion_bank() -> bool:
	return _is_vc_rig and _skel != null and not _motion_clips.is_empty() and _motion_bone_map.size() == 24


func _clear_motion_pose_if_needed() -> void:
	if _motion_pose_active:
		_motion_pose_active = false
		_motion_smooth_ready = false
		if _skel != null:
			_skel.reset_bone_poses()


static func _quat_slerp_hemi(qa: Quaternion, qb: Quaternion, w: float) -> Quaternion:
	if w <= 0.0001:
		return qa
	if w >= 0.9999:
		return qb if qa.dot(qb) >= 0.0 else -qb
	var qb_aligned: Quaternion = qb if qa.dot(qb) >= 0.0 else -qb
	return qa.slerp(qb_aligned, w)


func _sample_motion_into(clip_id: String, phase_01: float, out_q: Array[Quaternion], out_t: PackedVector3Array) -> int:
	if not _motion_clips.has(clip_id):
		_motion_tmp_rmask = 0
		for i: int in range(24):
			out_q[i] = _motion_rest_q[i]
			out_t[i] = _motion_rest_t[i]
		return 0
	var clip: Dictionary = _motion_clips[clip_id]
	var fcnt: int = int(clip["frames"])
	var rmask: int = int(clip["rot_mask"])
	var tmask: int = int(clip["trans_mask"])
	_motion_tmp_rmask = rmask
	var quats: Array[Quaternion] = clip["quats"]
	var trans: PackedVector3Array = clip["trans"]
	var u: float = fposmod(phase_01, 1.0) if bool(clip["loop"]) else clampf(phase_01, 0.0, 1.0)
	var fpos: float = u * float(fcnt - 1)
	var i0: int = clampi(int(floor(fpos)), 0, fcnt - 1)
	var i1: int = mini(i0 + 1, fcnt - 1)
	var alpha: float = fpos - float(i0)
	var off0: int = i0 * 24
	var off1: int = i1 * 24
	for b: int in range(24):
		var bit: int = 1 << b
		if (rmask & bit) != 0:
			out_q[b] = _quat_slerp_hemi(quats[off0 + b], quats[off1 + b], alpha)
		else:
			out_q[b] = _motion_rest_q[b]
		if (tmask & bit) != 0:
			out_t[b] = trans[off0 + b].lerp(trans[off1 + b], alpha)
		else:
			out_t[b] = _motion_rest_t[b]
	return tmask


func _blend_tmp_into_pose(w: float, tmp_t_mask: int) -> void:
	var cw: float = clampf(w, 0.0, 1.0)
	if cw <= 0.0001 or _motion_tmp_rmask == 0:
		return
	for b: int in range(24):
		var bit: int = 1 << b
		if (_motion_tmp_rmask & bit) != 0:
			_motion_pose_q[b] = _motion_tmp_q[b] if cw >= 0.9999 else _quat_slerp_hemi(_motion_pose_q[b], _motion_tmp_q[b], cw)
		var t_has: bool = (tmp_t_mask & bit) != 0
		if t_has:
			var p_has: bool = (_motion_pose_t_mask & bit) != 0
			var pa: Vector3 = _motion_pose_t[b] if p_has else _motion_rest_t[b]
			_motion_pose_t[b] = _motion_tmp_t[b] if cw >= 0.9999 else pa.lerp(_motion_tmp_t[b], cw)
	_motion_pose_t_mask |= tmp_t_mask


func _apply_motion_pose_to_skeleton(delta: float) -> void:
	if _skel == null:
		return
	var smooth_a: float = 1.0 if not _motion_smooth_ready else clampf(delta * 22.0, 0.0, 1.0)
	for b: int in range(24):
		var bidx: int = _motion_bone_map[b]
		if bidx < 0:
			continue
		var tq: Quaternion = _motion_pose_q[b]
		var tt: Vector3 = _motion_pose_t[b] if ((_motion_pose_t_mask & (1 << b)) != 0) else _motion_rest_t[b]
		if not _motion_smooth_ready:
			_motion_smooth_q[b] = tq
			_motion_smooth_t[b] = tt
		else:
			_motion_smooth_q[b] = _quat_slerp_hemi(_motion_smooth_q[b], tq, smooth_a)
			_motion_smooth_t[b] = _motion_smooth_t[b].lerp(tt, smooth_a)
		_skel.set_bone_pose_rotation(bidx, _motion_smooth_q[b])
		_skel.set_bone_pose_position(bidx, _motion_smooth_t[b])
	if _bones.has("Head"):
		var h_idx: int = int(_bones["Head"]["idx"])
		var h_sc: Vector3 = Vector3(0.001, 0.001, 0.001) if _head_severed else Vector3.ONE
		_skel.set_bone_pose_scale(h_idx, h_sc)
		if head_node != null:
			head_node.scale = h_sc
	_apply_protagonist_cheat_visuals(delta)
	_motion_smooth_ready = true
	_motion_pose_active = true


func _apply_protagonist_cheat_visuals(delta: float) -> void:
	if _skel == null:
		return
	var is_player_vis: bool = (GameState.player != null and get_parent() == GameState.player)
	var body_sc := Vector3.ONE
	var limb_sc := Vector3.ONE
	if is_player_vis:
		if GameState.fat_body_cheat:
			body_sc = Vector3(1.38, 1.0, 1.42)
			limb_sc = Vector3(1.18, 1.0, 1.18)
		elif GameState.thin_limbs_cheat:
			limb_sc = Vector3(0.54, 1.0, 0.54)
	for b_nm: String in ["Pelvis", "Spine", "Spine1"]:
		if _bones.has(b_nm):
			_skel.set_bone_pose_scale(int(_bones[b_nm]["idx"]), body_sc)
	for l_nm: String in ["LeftArm", "RightArm", "LeftForeArm", "RightForeArm", "LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg"]:
		if _bones.has(l_nm):
			_skel.set_bone_pose_scale(int(_bones[l_nm]["idx"]), limb_sc)
	var want_cig: bool = (is_player_vis and GameState.smoking_cheat and not _head_severed)
	if want_cig:
		if (_cig_att == null or not is_instance_valid(_cig_att)) and _bones.has("Head"):
			_cig_att = BoneAttachment3D.new()
			_cig_att.bone_idx = int(_bones["Head"]["idx"])
			_skel.add_child(_cig_att)
			var cig_body := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.006
			cm.bottom_radius = 0.006
			cm.height = 0.075
			cig_body.mesh = cm
			var cmat := StandardMaterial3D.new()
			cmat.albedo_color = Color(0.95, 0.94, 0.90)
			cig_body.material_override = cmat
			cig_body.rotation_degrees = Vector3(95.0, 14.0, 0.0)
			cig_body.position = Vector3(0.025, 0.055, 0.135)
			_cig_att.add_child(cig_body)
			var tip := MeshInstance3D.new()
			var tm := SphereMesh.new()
			tm.radius = 0.0075
			tm.height = 0.015
			tip.mesh = tm
			var tmat := StandardMaterial3D.new()
			tmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			tmat.albedo_color = Color(1.0, 0.36, 0.08)
			tip.material_override = tmat
			tip.position = Vector3(0.0, 0.038, 0.0)
			cig_body.add_child(tip)
			_cig_smoke_puff = MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.024
			sm.height = 0.048
			_cig_smoke_puff.mesh = sm
			var smat := StandardMaterial3D.new()
			smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			smat.albedo_color = Color(0.86, 0.88, 0.92, 0.34)
			_cig_smoke_puff.material_override = smat
			_cig_att.add_child(_cig_smoke_puff)
		if _cig_att != null and is_instance_valid(_cig_att):
			_cig_att.visible = true
			if _cig_smoke_puff != null and is_instance_valid(_cig_smoke_puff):
				_cig_smoke_phase = fmod(_cig_smoke_phase + delta * 0.95, 1.0)
				_cig_smoke_puff.position = Vector3(0.03 + sin(_cig_smoke_phase * TAU) * 0.015, 0.06 + _cig_smoke_phase * 0.22, 0.17)
				_cig_smoke_puff.scale = Vector3.ONE * (0.65 + _cig_smoke_phase * 1.45)
	elif _cig_att != null and is_instance_valid(_cig_att):
		_cig_att.visible = false


func _sync_weapon_mount_to_hand_bones(w_group: String) -> void:
	if weapon_mount == null or _skel == null or _vc_model_node == null or pelvis_root == null:
		return
	var wid: String = _active_weapon_id
	if wid == "" or wid == "fists":
		return
	var r_idx: int = _motion_bone_map[14] if _motion_bone_map.size() > 14 else -1
	var l_idx: int = _motion_bone_map[9] if _motion_bone_map.size() > 9 else -1
	if r_idx < 0:
		return
	var skel_to_pelvis: Transform3D = pelvis_root.global_transform.affine_inverse() * _skel.global_transform
	var r_xf: Transform3D = skel_to_pelvis * _skel.get_bone_global_pose(r_idx)
	var rb: Basis = r_xf.basis.orthonormalized()
	var mount_basis: Basis
	var grip_offset := Vector3(0.0, 0.0, 0.0)
	if w_group == "two_armed_gun" and l_idx >= 0:
		var l_xf: Transform3D = skel_to_pelvis * _skel.get_bone_global_pose(l_idx)
		var dir_fwd: Vector3 = l_xf.origin - r_xf.origin
		if dir_fwd.length_squared() > 0.004:
			var z_ax: Vector3 = -dir_fwd.normalized()
			var up_hint: Vector3 = rb.y.normalized()
			if absf(z_ax.dot(up_hint)) > 0.94:
				up_hint = Vector3.UP
			var x_ax: Vector3 = up_hint.cross(z_ax).normalized()
			var y_ax: Vector3 = z_ax.cross(x_ax).normalized()
			mount_basis = Basis(x_ax, y_ax, z_ax)
		else:
			mount_basis = Basis(rb.z, rb.y, -rb.x).orthonormalized()
		grip_offset = Vector3(0.0, -0.02, 0.03)
	elif w_group == "chainsaw" and l_idx >= 0:
		var l_xf_c: Transform3D = skel_to_pelvis * _skel.get_bone_global_pose(l_idx)
		var dir_c: Vector3 = (l_xf_c.origin + Vector3(0.0, -0.09, 0.0)) - r_xf.origin
		if dir_c.length_squared() > 0.004:
			var z_c: Vector3 = -dir_c.normalized()
			var x_c: Vector3 = Vector3.UP.cross(z_c).normalized()
			if x_c.length_squared() < 0.01:
				x_c = rb.z
			var y_c: Vector3 = z_c.cross(x_c).normalized()
			mount_basis = Basis(x_c, y_c, z_c)
		else:
			mount_basis = Basis(rb.z, rb.y, -rb.x).orthonormalized()
		var buzz_x: float = sin(_gesture_clock * 52.0) * 0.003
		var buzz_y: float = cos(_gesture_clock * 61.0) * 0.003
		grip_offset = Vector3(buzz_x, -0.02 + buzz_y, -0.08)
	elif w_group == "heavy":
		mount_basis = Basis(rb.z, rb.y, -rb.x).orthonormalized()
		if wid == "rpg":
			grip_offset = Vector3(0.0, -0.02, 0.07)
		elif wid == "minigun":
			grip_offset = Vector3(0.0, -0.10, 0.04)
	elif _is_melee_or_thrown_prop(wid) and wid not in ["grenade", "molotov", "teargas", "camera"]:
		mount_basis = Basis(rb.z, -rb.x, -rb.y).orthonormalized()
		grip_offset = Vector3(0.0, 0.0, 0.02)
	else:
		mount_basis = Basis(rb.z, rb.y, -rb.x).orthonormalized()
		grip_offset = Vector3(0.0, -0.02, 0.01)
	weapon_mount.transform = Transform3D(mount_basis, r_xf.origin + mount_basis * grip_offset)


func set_vehicle_drive_state(speed_norm: float, steer: float, reversing: bool = false, driveby_yaw: float = 0.0, driveby_active: bool = false, is_low: bool = false, is_boat: bool = false, is_convertible: bool = false) -> void:
	_veh_speed_norm = clampf(speed_norm, 0.0, 1.0)
	_veh_steer = clampf(steer, -1.0, 1.0)
	_veh_reversing = reversing
	_veh_driveby_yaw = clampf(driveby_yaw, -2.35, 2.35)
	_veh_driveby_active = driveby_active
	_veh_is_low = is_low
	_veh_is_boat = is_boat
	_veh_is_convertible = is_convertible


func trigger_bike_elbow(side: float = 1.0) -> void:
	_bike_elbow_clip = String(PED_IFP_VEHICLE_CLIPS["bike_elbow_r" if side >= 0.0 else "bike_elbow_l"])
	_bike_elbow_timer = 0.44


func is_knocked_down() -> bool:
	return _knockdown_active


func stop_ragdoll_and_knockdown() -> void:
	_ragdoll_active = false
	_ragdoll_time = 0.0
	_ragdoll_air_spin = 0.0
	_knockdown_active = false
	_knockdown_time = 0.0
	_exit_trans_timer = 0.0
	_is_airborne = false
	_landing_timer = 0.0
	_hit_flinch_timer = 0.0
	_recoil_kick = 0.0
	_recoil_pitch = 0.0
	_recoil_roll = 0.0
	_aim_blend = 0.0
	_loco_weight = 0.0
	_melee_swing = 0.0
	_melee_guard_timer = 0.0
	_melee_guard_blend = 0.0
	_clear_hand_ik_if_needed()
	_clear_motion_pose_if_needed()
	_current_pose_angles.clear()
	if _skel != null:
		_skel.reset_bone_poses()
	rotation = Vector3(0.0, rotation.y, 0.0)
	position = Vector3.ZERO
	if pelvis_root != null:
		pelvis_root.position = Vector3.ZERO
		pelvis_root.rotation = Vector3.ZERO
	animate(0.016, 0.0, false)


func get_muzzle_forward() -> Vector3:
	if weapon_mount != null and is_instance_valid(weapon_mount):
		return -weapon_mount.global_transform.basis.z.normalized()
	return -global_transform.basis.z.normalized()


func get_breech_global_pos() -> Vector3:
	if breech_marker != null and is_instance_valid(breech_marker):
		return breech_marker.global_position
	return get_muzzle_global_pos()


func get_weapon_right_dir() -> Vector3:
	if weapon_mount != null and is_instance_valid(weapon_mount):
		return weapon_mount.global_transform.basis.x.normalized()
	return global_transform.basis.x.normalized()


func _apply_firearm_ik(
	delta: float,
	aim_blend: float,
	aim_pitch: float,
	move_speed: float,
	is_reloading: bool,
	reload_progress: float,
	driveby_mode: bool = false,
	swim_aim: bool = false
) -> void:
	if weapon_mount == null or pelvis_root == null:
		return
	var wid: String = _active_weapon_id
	if wid == "fists" or wid == "":
		return

	var bob_amp: float = clampf(move_speed / 5.2, 0.0, 1.0)
	var bob_x: float = cos(_anim_phase) * 0.012 * bob_amp * lerpf(1.0, 0.30, aim_blend)
	var bob_y: float = absf(sin(_anim_phase)) * 0.014 * bob_amp * lerpf(1.0, 0.25, aim_blend)
	var breath_y: float = sin(_gesture_clock * 2.1) * 0.0035
	var sy_off: float = _shoulder_rest_y - 1.46

	# 1. 各枪械低姿待命 (Low-Ready) 与精准瞄准 (Combat Aim) 的手部握把目标位姿（按实际肩高自适应，男女骨架通用）
	var ready_pos := Vector3(0.24, 1.04 + sy_off * 0.85, -0.22)
	var ready_rot_deg := Vector3(-30.0, -14.0, 8.0)
	var aim_pivot := Vector3(0.14, 1.41 + sy_off, 0.0)
	var aim_offset := Vector3(-0.04, -0.01, -0.37)
	var aim_rot_deg := Vector3(0.0, 0.0, 0.0)
	var r_grip_local := Vector3(0.0, -0.032, -0.012)
	var l_grip_local := Vector3(-0.038, -0.032, 0.016)
	var use_left_hand_in_ready: bool = false
	var use_left_hand_in_aim: bool = true
	var kick_dist_scale: float = 0.055

	var l_sw: float = sin(_anim_phase)
	var jog_carry_w: float = clampf((move_speed - 2.3) / 1.7, 0.0, 1.0) * _loco_weight
	var walk_only_w: float = _loco_weight * (1.0 - jog_carry_w)
	var long_sway_pos := Vector3(l_sw * 0.022, absf(cos(_anim_phase)) * 0.020, -l_sw * 0.024) * _loco_weight
	var long_sway_yaw: float = l_sw * 5.2 * _loco_weight

	match wid:
		"pistol", "python":
			var hip_carry_p := Vector3(0.275, 0.935 + sy_off * 0.85 + absf(l_sw) * 0.024 * walk_only_w, -0.045 - l_sw * 0.135 * walk_only_w)
			var run_carry_p := Vector3(0.165, 1.235 + sy_off * 0.90 + absf(cos(_anim_phase)) * 0.028, -0.245 - l_sw * 0.075)
			ready_pos = hip_carry_p.lerp(run_carry_p, jog_carry_w)
			var hip_carry_r := Vector3(-62.0 + l_sw * 18.0 * walk_only_w, -6.0, 8.0)
			var run_carry_r := Vector3(44.0 + l_sw * 8.0, 12.0, 10.0)
			ready_rot_deg = hip_carry_r.lerp(run_carry_r, jog_carry_w)
			aim_pivot = Vector3(0.13, 1.41 + sy_off, 0.02)
			aim_offset = Vector3(-0.03, -0.01, -0.40)
			r_grip_local = Vector3(0.0, -0.035, -0.010)
			l_grip_local = Vector3(-0.040, -0.038, 0.015)
			use_left_hand_in_ready = false
			use_left_hand_in_aim = not (driveby_mode or swim_aim)
			kick_dist_scale = 0.072 if wid == "python" else 0.052
		"smg", "tec9", "uzi", "mp5":
			var smg_hip_p := Vector3(0.265, 0.955 + sy_off * 0.85 + absf(l_sw) * 0.024 * walk_only_w, -0.065 - l_sw * 0.125 * walk_only_w)
			var smg_run_p := Vector3(0.165, 1.225 + sy_off * 0.90 + absf(cos(_anim_phase)) * 0.028, -0.255 - l_sw * 0.070)
			ready_pos = smg_hip_p.lerp(smg_run_p, jog_carry_w)
			var smg_hip_r := Vector3(-54.0 + l_sw * 16.0 * walk_only_w, -8.0, 8.0)
			var smg_run_r := Vector3(38.0 + l_sw * 7.5, 14.0, 10.0)
			ready_rot_deg = smg_hip_r.lerp(smg_run_r, jog_carry_w)
			aim_pivot = Vector3(0.14, 1.38 + sy_off, 0.02)
			aim_offset = Vector3(-0.02, -0.02, -0.32)
			r_grip_local = Vector3(0.0, -0.035, -0.018)
			l_grip_local = Vector3(-0.022, -0.035, -0.185 if wid == "mp5" else -0.155)
			use_left_hand_in_ready = false
			use_left_hand_in_aim = not (driveby_mode or swim_aim)
			kick_dist_scale = 0.040
		"carbine", "ruger", "m60", "flamethrower", "sniper", "laserscope":
			ready_pos = Vector3(0.16, 1.15 + sy_off * 0.90, -0.25) + long_sway_pos
			ready_rot_deg = Vector3(-20.0, 34.0 + long_sway_yaw, 14.0)
			aim_pivot = Vector3(0.145, 1.385 + sy_off, 0.03)
			aim_offset = Vector3(-0.025, -0.012, -0.255)
			r_grip_local = Vector3(0.0, -0.036, -0.032)
			l_grip_local = Vector3(-0.018, 0.008, -0.27)
			use_left_hand_in_ready = true
			use_left_hand_in_aim = true
			kick_dist_scale = 0.048
		"shotgun", "chromegun", "stubby":
			ready_pos = Vector3(0.17, 1.14 + sy_off * 0.90, -0.25) + long_sway_pos
			ready_rot_deg = Vector3(-18.0, 32.0 + long_sway_yaw, 12.0)
			aim_pivot = Vector3(0.145, 1.375 + sy_off, 0.03)
			aim_offset = Vector3(-0.025, -0.012, -0.245)
			r_grip_local = Vector3(0.0, -0.030, -0.015)
			var pump_back: float = sin(clampf(_pump_phase, 0.0, 1.0) * PI) * (0.0 if wid == "stubby" else 0.095)
			l_grip_local = Vector3(-0.016, 0.012, (-0.20 if wid == "stubby" else -0.28) + pump_back)
			use_left_hand_in_ready = true
			use_left_hand_in_aim = true
			kick_dist_scale = 0.092
		"rpg":
			ready_pos = Vector3(0.21, 1.48 + sy_off, -0.19)
			ready_rot_deg = Vector3(-10.0, 4.0, 0.0)
			aim_pivot = Vector3(0.20, 1.49 + sy_off, 0.02)
			aim_offset = Vector3(0.01, 0.01, -0.21)
			r_grip_local = Vector3(0.0, -0.028, -0.075)
			l_grip_local = Vector3(-0.022, 0.005, -0.25)
			use_left_hand_in_ready = true
			use_left_hand_in_aim = true
			kick_dist_scale = 0.110
		"minigun":
			ready_pos = Vector3(0.18, 0.92 + sy_off * 0.75, -0.18)
			ready_rot_deg = Vector3(-4.0, 8.0, 0.0)
			aim_pivot = Vector3(0.18, 0.96 + sy_off * 0.75, 0.10)
			aim_offset = Vector3(0.02, -0.03, -0.22)
			r_grip_local = Vector3(0.02, 0.03, 0.14)
			l_grip_local = Vector3(-0.03, 0.145, -0.08)
			use_left_hand_in_ready = true
			use_left_hand_in_aim = true
			kick_dist_scale = 0.036
		"katana":
			ready_pos = Vector3(0.27, 1.00 + sy_off * 0.85, -0.14)
			ready_rot_deg = Vector3(18.0, -16.0, 10.0)
			aim_pivot = Vector3(0.22, 1.18 + sy_off * 0.85, 0.0)
			aim_offset = Vector3(0.04, -0.05, -0.24)
			r_grip_local = Vector3(0.0, 0.0, 0.02)
			l_grip_local = Vector3(0.0, 0.0, 0.12)
			use_left_hand_in_ready = false
			use_left_hand_in_aim = false
			kick_dist_scale = 0.0

	var pitch_clamped: float = clampf(aim_pitch, -0.78, 0.78)
	var pitch_basis := Basis(Vector3.RIGHT, pitch_clamped)
	var aim_pos: Vector3 = aim_pivot + pitch_basis * aim_offset
	var driveby_yaw_basis := Basis.IDENTITY
	if driveby_mode:
		var db_yaw: float = clampf(_veh_driveby_yaw, -2.05, 2.05)
		driveby_yaw_basis = Basis(Vector3.UP, db_yaw)
		var r_sh_local := Vector3(0.18, 1.36 + sy_off * 0.85, -0.04)
		if _skel != null and _bones.has("RightArm"):
			var r_sh_w: Vector3 = _skel.to_global(_skel.get_bone_global_pose(int(_bones["RightArm"]["idx"])).origin)
			r_sh_local = pelvis_root.to_local(r_sh_w)
		var reach_d: float = 0.43 if db_yaw <= 0.30 else 0.39
		aim_pos = r_sh_local + (driveby_yaw_basis * pitch_basis) * Vector3(0.0, -0.02, -reach_d)
	elif swim_aim:
		var sw_pivot := Vector3(0.16, 1.38 + sy_off * 0.8, 0.02)
		aim_pos = sw_pivot + pitch_basis * Vector3(0.0, -0.01, -0.40)

	var recoil_back: float = _recoil_kick * kick_dist_scale
	var recoil_b := Basis.from_euler(Vector3(deg_to_rad(_recoil_pitch), 0.0, deg_to_rad(_recoil_roll)), EULER_ORDER_YXZ)
	var aim_basis: Basis = (driveby_yaw_basis * pitch_basis * Basis.from_euler(Vector3(deg_to_rad(aim_rot_deg.x), deg_to_rad(aim_rot_deg.y), deg_to_rad(aim_rot_deg.z)), EULER_ORDER_YXZ) * recoil_b).orthonormalized()
	var ready_basis: Basis = Basis.from_euler(Vector3(deg_to_rad(ready_rot_deg.x), deg_to_rad(ready_rot_deg.y), deg_to_rad(ready_rot_deg.z)), EULER_ORDER_YXZ).orthonormalized()

	var t_ab: float = clampf(aim_blend, 0.0, 1.0)
	var gun_pos: Vector3 = ready_pos.lerp(aim_pos, t_ab) + Vector3(bob_x, bob_y + breath_y, recoil_back)
	var gun_q: Quaternion = ready_basis.get_rotation_quaternion().slerp(aim_basis.get_rotation_quaternion(), t_ab)
	var gun_basis := Basis(gun_q).orthonormalized()

	# 近墙自动战术收枪 (CQB Wall Pullback)：贴近墙壁/柱子时平滑后撤并抬起枪口紧贴胸前，彻底防止长短枪管穿墙！
	_wall_obstruct = move_toward(_wall_obstruct, 0.0 if (driveby_mode or swim_aim) else _wall_obstruct_target, delta * 11.0)
	if _wall_obstruct > 0.01 and not is_reloading:
		var wo: float = _wall_obstruct
		var tucked_pos := Vector3(0.14, 1.18 + sy_off * 0.85, -0.14)
		var tucked_euler := Vector3(deg_to_rad(78.0), deg_to_rad(-22.0), deg_to_rad(10.0))
		if wid == "minigun":
			tucked_pos = Vector3(0.22, 1.06 + sy_off * 0.65, -0.06)
			tucked_euler = Vector3(deg_to_rad(-76.0), deg_to_rad(-16.0), deg_to_rad(8.0))
		elif wid == "rpg":
			tucked_pos = Vector3(0.22, 1.32 + sy_off * 0.85, -0.04)
			tucked_euler = Vector3(deg_to_rad(78.0), deg_to_rad(12.0), 0.0)
		elif wid in ["pistol", "python", "smg", "tec9", "uzi", "ingram"]:
			tucked_pos = Vector3(0.15, 1.24 + sy_off * 0.85, -0.16)
			tucked_euler = Vector3(deg_to_rad(64.0), deg_to_rad(-16.0), deg_to_rad(8.0))
		gun_pos = gun_pos.lerp(tucked_pos, wo)
		var tucked_q: Quaternion = Basis.from_euler(tucked_euler, EULER_ORDER_YXZ).orthonormalized().get_rotation_quaternion()
		gun_basis = Basis(gun_basis.get_rotation_quaternion().slerp(tucked_q, wo)).orthonormalized()

	# 2. 真实战术换弹姿态（倾斜枪身、左手从腰间抽弹匣拍入弹匣井、拉套筒/枪机上膛）
	var left_override_local := Vector3.ZERO
	var use_left_override: bool = false
	if is_reloading:
		var rp: float = clampf(reload_progress, 0.0, 1.0)
		var tilt_env: float = sin(minf(rp * 1.15, 1.0) * PI)
		use_left_override = true
		if wid == "rpg":
			# RPG 换弹：将发射筒平降至胸侧，左手从前方塞入新火箭弹
			var rpg_tilt := Basis.from_euler(Vector3(deg_to_rad(-16.0 * tilt_env), deg_to_rad(18.0 * tilt_env), 0.0), EULER_ORDER_YXZ)
			gun_pos = gun_pos.lerp(Vector3(0.22, 1.26, -0.20), tilt_env * 0.82)
			gun_basis = (gun_basis * rpg_tilt).orthonormalized()
			var muzzle_reload: Vector3 = gun_pos + gun_basis * Vector3(-0.02, 0.06, -0.52)
			var waist_rocket := Vector3(-0.16, 0.96, -0.14)
			left_override_local = waist_rocket.lerp(muzzle_reload, clampf(rp * 1.35, 0.0, 1.0))
		else:
			var reload_tilt := Basis.from_euler(Vector3(deg_to_rad(9.0 * tilt_env), deg_to_rad(18.0 * tilt_env), deg_to_rad(22.0 * tilt_env)), EULER_ORDER_YXZ)
			var slap_bump: float = exp(-pow((rp - 0.62) * 14.0, 2.0)) * 0.030
			gun_pos = gun_pos.lerp(Vector3(0.10, 1.24 + sy_off * 0.9, -0.30), tilt_env * 0.76) + Vector3(0.0, slap_bump, 0.0)
			gun_basis = (gun_basis * reload_tilt).orthonormalized()
			var mag_well_local: Vector3 = gun_pos + gun_basis * Vector3(-0.015, -0.068, -0.11 if wid != "pistol" else -0.02)
			var pouch_local := Vector3(-0.18, 0.96 + sy_off * 0.7, -0.14)
			var slide_local: Vector3 = gun_pos + gun_basis * Vector3(-0.022, 0.055, -0.11)
			if rp < 0.34:
				left_override_local = mag_well_local.lerp(pouch_local, clampf(rp / 0.34, 0.0, 1.0))
			elif rp < 0.68:
				left_override_local = pouch_local.lerp(mag_well_local, clampf((rp - 0.34) / 0.34, 0.0, 1.0))
			else:
				var rack_t: float = clampf((rp - 0.68) / 0.32, 0.0, 1.0)
				left_override_local = mag_well_local.lerp(slide_local + gun_basis * Vector3(0.0, 0.0, sin(rack_t * PI) * 0.08), rack_t)

	weapon_mount.position = gun_pos
	weapon_mount.basis = gun_basis

	if _skel != null:
		_skel.force_update_all_bone_transforms()

	# 3. 精确双骨 IK 绑定右手到握把、左手到护木/辅助托手/换弹弹匣
	var r_world: Vector3 = weapon_mount.to_global(r_grip_local)
	var r_pole := Vector3(0.32, -0.44, 0.16)
	if wid == "rpg":
		r_pole = Vector3(0.38, -0.26, 0.14)
	_solve_arm_ik("Right", r_world, r_pole, Vector3(-1.0, -0.15, 0.0))

	var need_left_ik: bool = use_left_override or (use_left_hand_in_aim and t_ab > 0.15) or (use_left_hand_in_ready and not driveby_mode and not swim_aim)
	if need_left_ik:
		var l_world: Vector3 = pelvis_root.to_global(left_override_local) if use_left_override else weapon_mount.to_global(l_grip_local)
		var l_pole := Vector3(-0.26, -0.52, 0.08) if wid in ["carbine", "shotgun", "smg", "rpg"] else Vector3(-0.34, -0.42, 0.18)
		var l_palm := Vector3(0.35, 0.90, 0.0) if wid in ["carbine", "shotgun", "rpg"] else Vector3(1.0, 0.25, 0.0)
		_solve_arm_ik("Left", l_world, l_pole, l_palm)
		_apply_grip_fingers(true, true, 0.92)
	else:
		_apply_grip_fingers(false, true, 0.92)
	_using_gun_ik = true


func snap_combat_aim(aim_pitch: float = 0.0, is_crouching: bool = false, is_swimming: bool = false) -> void:
	if _ragdoll_active or pelvis_root == null:
		return
	var has_firearm: bool = _is_firearm_weapon(_active_weapon_id)
	if not has_firearm:
		return
	_aim_blend = 1.0
	var stance_yaw: float = -24.0 if _active_weapon_id in ["carbine", "shotgun"] else (-18.0 if _active_weapon_id == "pistol" else (-10.0 if _active_weapon_id == "minigun" else -16.0))
	var spine_pitch: float = (14.0 if is_crouching else 6.0) - _recoil_kick * 4.5
	_set_bone_model_euler("Spine", Vector3(spine_pitch * 0.42, stance_yaw * 0.36, 0.0), 0.72)
	_set_bone_model_euler("Spine1", Vector3(spine_pitch * 0.36, stance_yaw * 0.34, 0.0), 0.72)
	_set_bone_model_euler("Spine2", Vector3(spine_pitch * 0.22, stance_yaw * 0.30, 0.0), 0.72)
	var cheek_roll: float = 6.0 if _active_weapon_id in ["carbine", "shotgun"] else 1.5
	_set_bone_model_euler("Head", Vector3(-rad_to_deg(aim_pitch) * 0.42 - _recoil_kick * 3.5, -stance_yaw * 0.88, cheek_roll), 0.72)
	_apply_firearm_ik(0.016, 1.0, aim_pitch, 0.0, false, 0.0, false, is_swimming)


func _clear_hand_ik_if_needed() -> void:
	if _using_gun_ik:
		_using_gun_ik = false
		_reset_grip_fingers()
		if _skel != null:
			for hname: String in ["LeftHand", "RightHand"]:
				if _bones.has(hname):
					_skel.set_bone_pose_rotation(int(_bones[hname]["idx"]), (_bones[hname]["rest_l"] as Basis).get_rotation_quaternion())


func _apply_boxing_guard_ik(guard_w: float, move_speed: float) -> void:
	if pelvis_root == null or _skel == null:
		return
	var sy: float = _shoulder_rest_y
	var stationary_w: float = 1.0 - clampf(move_speed / 3.8, 0.0, 0.72)
	var bob: float = sin(_gesture_clock * 5.6) * 0.014 * stationary_w
	var sway_x: float = cos(_gesture_clock * 2.8) * 0.012
	var l_guard := Vector3(-0.135 + sway_x, sy - 0.085 + bob, -0.25)
	var r_guard := Vector3(0.135 + sway_x * 0.7, sy - 0.105 - bob * 0.7, -0.17)
	if weapon_mount != null and _active_weapon_id == "brass_knuckle":
		weapon_mount.position = r_guard
		weapon_mount.rotation_degrees = Vector3(0.0, 0.0, 0.0)
	_skel.force_update_all_bone_transforms()
	_solve_arm_ik("Left", pelvis_root.to_global(l_guard), Vector3(-0.22, -0.50, 0.10), Vector3(0.85, -0.22, 0.35))
	_solve_arm_ik("Right", pelvis_root.to_global(r_guard), Vector3(0.24, -0.50, 0.12), Vector3(-0.85, -0.22, 0.35))
	_apply_grip_fingers(true, true, clampf(0.96 * guard_w, 0.4, 1.0))
	_using_gun_ik = true


func _apply_melee_carry_pose(move_speed: float, l_sin: float, r_sin: float, jog_w: float, sprint_w: float, b: float) -> void:
	if pelvis_root == null or _skel == null or weapon_mount == null:
		return
	var sy: float = _shoulder_rest_y
	var sy_off: float = sy - 1.46
	var wid: String = _active_weapon_id
	_wall_obstruct = move_toward(_wall_obstruct, _wall_obstruct_target, 0.09)
	var wo_m: float = _wall_obstruct
	if wid == "chainsaw":
		var buzz_x: float = sin(_gesture_clock * 52.0) * 0.004
		var buzz_y: float = cos(_gesture_clock * 61.0) * 0.004
		var walk_bob: float = absf(sin(_anim_phase)) * 0.014 * _loco_weight
		var c_pos := Vector3(0.14 + buzz_x, 0.96 + sy_off * 0.8 + buzz_y - walk_bob, -0.20)
		var c_rot := Vector3(-12.0, 26.0, 6.0)
		if wo_m > 0.01:
			c_pos = c_pos.lerp(Vector3(0.16 + buzz_x, 1.12 + sy_off * 0.8 + buzz_y, -0.08), wo_m)
			c_rot = c_rot.lerp(Vector3(58.0, 18.0, 8.0), wo_m)
		weapon_mount.position = c_pos
		weapon_mount.rotation_degrees = c_rot
		_skel.force_update_all_bone_transforms()
		_solve_arm_ik("Right", weapon_mount.to_global(Vector3(0.0, 0.02, 0.10)), Vector3(0.32, -0.36, 0.14), Vector3(-1.0, 0.0, 0.0))
		_solve_arm_ik("Left", weapon_mount.to_global(Vector3(-0.02, 0.11, -0.16)), Vector3(-0.28, -0.34, 0.10), Vector3(0.3, 0.9, 0.0))
		_apply_grip_fingers(true, true, 0.95)
		_using_gun_ik = true
		return

	var arm_sw_amp: float = (lerpf(18.0, 32.0, jog_w) + sprint_w * 12.0) * _loco_weight
	_set_bone_model_euler("LeftArm", Vector3(-r_sin * arm_sw_amp + 4.0 * (1.0 - _loco_weight), 2.0, -_arm_relax_deg + 3.0 * _loco_weight), b)
	_set_elbow_bend("Left", lerpf(16.0, 52.0, jog_w) + sprint_w * 20.0, b, 10.0)

	var swing_z: float = l_sin * 0.09 * _loco_weight
	var swing_y: float = absf(l_sin) * 0.025 * _loco_weight
	var r_hand_pos := Vector3(0.25, 0.94 + sy_off * 0.85 + swing_y, -0.10 - swing_z)
	var w_rot := Vector3(-28.0, -8.0, 8.0)
	if wid in ["baseball_bat", "golf_club", "katana", "machete"]:
		r_hand_pos = Vector3(0.26, 0.98 + sy_off * 0.85 + swing_y, -0.14 - swing_z * 0.65)
		w_rot = Vector3(24.0, -14.0, 10.0)
	elif wid in ["nightstick", "hammer", "cleaver"]:
		r_hand_pos = Vector3(0.25, 0.96 + sy_off * 0.85 + swing_y, -0.14 - swing_z * 0.75)
		w_rot = Vector3(14.0, -10.0, 8.0)
	elif wid in ["knife", "screwdriver"]:
		r_hand_pos = Vector3(0.24, 0.95 + sy_off * 0.85 + swing_y, -0.16 - swing_z * 0.75)
		w_rot = Vector3(-10.0, -6.0, 4.0)
	elif wid in ["grenade", "molotov", "teargas"]:
		r_hand_pos = Vector3(0.24, 0.98 + sy_off * 0.85 + swing_y, -0.15 - swing_z * 0.70)
		w_rot = Vector3(0.0, 0.0, 0.0)
	if wo_m > 0.01:
		r_hand_pos = r_hand_pos.lerp(Vector3(0.19, 1.08 + sy_off * 0.85, -0.09), wo_m)
		w_rot = w_rot.lerp(Vector3(64.0, -16.0, 8.0), wo_m)
	weapon_mount.position = r_hand_pos
	weapon_mount.rotation_degrees = w_rot
	_skel.force_update_all_bone_transforms()
	_solve_arm_ik("Right", weapon_mount.to_global(Vector3(0.0, 0.0, 0.02)), Vector3(0.32, -0.44, 0.16), Vector3(-1.0, -0.1, 0.0))
	_apply_grip_fingers(false, true, 0.94)
	_using_gun_ik = true


func _apply_melee_attack_pose(p: float, combo_idx: int, style: String, b: float) -> void:
	if pelvis_root == null or _skel == null:
		return
	var sy: float = _shoulder_rest_y
	var sy_off: float = sy - 1.46
	var b_snap: float = clampf(b * 1.75, 0.0, 1.0)
	var eff_style: String = style
	if eff_style == "":
		if _active_weapon_id == "katana":
			eff_style = "katana"
		elif _active_weapon_id in ["baseball_bat", "golf_club"]:
			eff_style = "bat"
		elif _active_weapon_id in ["nightstick", "hammer"]:
			eff_style = "club"
		elif _active_weapon_id in ["knife", "screwdriver"]:
			eff_style = "stab"
		elif _active_weapon_id in ["cleaver", "machete"]:
			eff_style = "chop"
		elif _active_weapon_id == "chainsaw":
			eff_style = "chainsaw"
		elif combo_idx == 2:
			eff_style = "kick"
		elif combo_idx == 1:
			eff_style = "hook"
		else:
			eff_style = "jab"

	# 1. 回旋踢 / 正蹬重踢 (Roundhouse / Thrust Kick)
	if eff_style == "kick":
		var ch: float = clampf(p / 0.24, 0.0, 1.0)
		var ext_k: float = 0.0
		var rec_k: float = 0.0
		if p < 0.24:
			ext_k = 0.0
		elif p < 0.54:
			var tk: float = (p - 0.24) / 0.30
			ext_k = 1.0 - pow(1.0 - tk, 2.6)
		elif p < 0.66:
			ext_k = 1.0
		else:
			rec_k = clampf((p - 0.66) / 0.34, 0.0, 1.0)
			rec_k = rec_k * rec_k * (3.0 - 2.0 * rec_k)
			ext_k = 1.0 - rec_k
		var act_w: float = ch if p < 0.24 else (1.0 - rec_k)
		var r_hip_p: float = lerpf(-8.0, -72.0, ch)
		var r_kn_p: float = lerpf(18.0, 96.0, ch)
		if p >= 0.24:
			r_hip_p = lerpf(-72.0, -90.0, ext_k) * (1.0 - rec_k)
			r_kn_p = lerpf(96.0, 10.0, ext_k) * (1.0 - rec_k) + 12.0 * rec_k
		pelvis_root.position.y = lerpf(pelvis_root.position.y, -0.04 * act_w, b_snap)
		_set_bone_model_euler("LeftUpLeg", Vector3(-10.0 * act_w, -14.0 * act_w, -6.0 * act_w), b_snap)
		_set_bone_model_euler("LeftLeg", Vector3(18.0 * act_w, 0.0, 0.0), b_snap)
		_set_bone_model_euler("LeftFoot", Vector3(-6.0 * act_w, 0.0, 0.0), b_snap)
		_set_bone_model_euler("RightUpLeg", Vector3(r_hip_p, -16.0 * ext_k, 22.0 * act_w), b_snap)
		_set_bone_model_euler("RightLeg", Vector3(r_kn_p, 0.0, 0.0), b_snap)
		_set_bone_model_euler("RightFoot", Vector3(24.0 * ext_k, 0.0, 0.0), b_snap)
		_set_bone_model_euler("Hips", Vector3(-12.0 * ext_k, -38.0 * act_w, -10.0 * ext_k), b_snap)
		_set_bone_model_euler("Spine", Vector3(-6.0 * ext_k, -12.0 * act_w, 4.0 * ext_k), b_snap)
		_set_bone_model_euler("Spine1", Vector3(-4.0 * ext_k, -10.0 * act_w, 0.0), b_snap)
		_set_bone_model_euler("Spine2", Vector3(-2.0 * ext_k, -8.0 * act_w, 0.0), b_snap)
		_set_bone_model_euler("Head", Vector3(8.0 * ext_k, 44.0 * act_w, 0.0), b_snap)
		_skel.force_update_all_bone_transforms()
		_solve_arm_ik("Left", pelvis_root.to_global(Vector3(-0.18, sy - 0.08, -0.24)), Vector3(-0.28, -0.44, 0.10), Vector3(0.85, -0.22, 0.30))
		_solve_arm_ik("Right", pelvis_root.to_global(Vector3(0.22, sy - 0.12, -0.10)), Vector3(0.32, -0.42, 0.14), Vector3(-0.85, -0.22, 0.30))
		_apply_grip_fingers(true, true, 0.95)
		_using_gun_ik = true
		return

	# 2. 倒地补脚重踢 (Ground Kick / Stomp)
	if eff_style == "ground_kick":
		var lift_g: float = clampf(p / 0.28, 0.0, 1.0)
		var stomp_g: float = 0.0
		var rec_g: float = 0.0
		if p >= 0.28 and p < 0.58:
			var tg: float = (p - 0.28) / 0.30
			stomp_g = 1.0 - pow(1.0 - tg, 3.0)
		elif p >= 0.58:
			rec_g = clampf((p - 0.58) / 0.42, 0.0, 1.0)
			stomp_g = 1.0 - rec_g
		var act_g: float = lift_g if p < 0.28 else (1.0 - rec_g)
		var hip_g: float = lerpf(0.0, -58.0, lift_g) if p < 0.28 else lerpf(-58.0, -34.0, stomp_g) * (1.0 - rec_g)
		var kn_g: float = lerpf(10.0, 82.0, lift_g) if p < 0.28 else lerpf(82.0, 18.0, stomp_g) * (1.0 - rec_g)
		pelvis_root.position.y = lerpf(pelvis_root.position.y, -0.045 * act_g, b_snap)
		_set_bone_model_euler("LeftUpLeg", Vector3(-12.0 * act_g, 0.0, -4.0), b_snap)
		_set_bone_model_euler("LeftLeg", Vector3(22.0 * act_g, 0.0, 0.0), b_snap)
		_set_bone_model_euler("RightUpLeg", Vector3(hip_g, -6.0 * stomp_g, 6.0), b_snap)
		_set_bone_model_euler("RightLeg", Vector3(kn_g, 0.0, 0.0), b_snap)
		_set_bone_model_euler("RightFoot", Vector3(lerpf(-10.0, 26.0, stomp_g) * act_g, 0.0, 0.0), b_snap)
		_set_bone_model_euler("Hips", Vector3(8.0 * act_g, -12.0 * stomp_g, 0.0), b_snap)
		_set_bone_model_euler("Spine", Vector3(12.0 * act_g, -6.0 * stomp_g, 0.0), b_snap)
		_set_bone_model_euler("Spine1", Vector3(8.0 * act_g, 0.0, 0.0), b_snap)
		_set_bone_model_euler("Head", Vector3(14.0 * act_g, 6.0 * stomp_g, 0.0), b_snap)
		_skel.force_update_all_bone_transforms()
		_solve_arm_ik("Left", pelvis_root.to_global(Vector3(-0.20, sy - 0.16, -0.22)), Vector3(-0.28, -0.44, 0.12), Vector3(0.85, -0.2, 0.2))
		_solve_arm_ik("Right", pelvis_root.to_global(Vector3(0.22, sy - 0.18, -0.12 + stomp_g * 0.10)), Vector3(0.30, -0.44, 0.16), Vector3(-0.85, -0.2, 0.2))
		_apply_grip_fingers(true, true, 0.92)
		_using_gun_ik = true
		return

	# 3. 贴身箍颈顶膝 (Clinch Knee Strike)
	if eff_style == "knee":
		var kn_env: float = sin(clampf(p / 0.72, 0.0, 1.0) * PI) if p < 0.72 else 0.0
		_set_bone_model_euler("LeftUpLeg", Vector3(-10.0 * kn_env, 0.0, -4.0), b_snap)
		_set_bone_model_euler("LeftLeg", Vector3(18.0 * kn_env, 0.0, 0.0), b_snap)
		_set_bone_model_euler("RightUpLeg", Vector3(-96.0 * kn_env, 0.0, 6.0), b_snap)
		_set_bone_model_euler("RightLeg", Vector3(114.0 * kn_env, 0.0, 0.0), b_snap)
		_set_bone_model_euler("Spine", Vector3(12.0 * kn_env, 0.0, 0.0), b_snap)
		_set_bone_model_euler("Head", Vector3(6.0 * kn_env, 0.0, 0.0), b_snap)
		_skel.force_update_all_bone_transforms()
		var pull_y: float = lerpf(sy - 0.04, sy - 0.24, kn_env)
		var pull_z: float = lerpf(-0.42, -0.24, kn_env)
		_solve_arm_ik("Left", pelvis_root.to_global(Vector3(-0.12, pull_y, pull_z)), Vector3(-0.28, -0.34, 0.08), Vector3(0.8, -0.3, 0.2))
		_solve_arm_ik("Right", pelvis_root.to_global(Vector3(0.12, pull_y, pull_z)), Vector3(0.28, -0.34, 0.08), Vector3(-0.8, -0.3, 0.2))
		_apply_grip_fingers(true, true, 1.0)
		_using_gun_ik = true
		return

	# 4. 油锯双手前顶切割 (Chainsaw Attack)
	if eff_style == "chainsaw" and weapon_mount != null:
		var thrust_c: float = sin(clampf(p, 0.0, 1.0) * PI)
		var buzz_cx: float = sin(_gesture_clock * 64.0) * 0.010
		var buzz_cy: float = cos(_gesture_clock * 72.0) * 0.008
		var saw_sweep: float = sin(p * PI * 2.0) * 0.10
		weapon_mount.position = Vector3(0.08 + saw_sweep + buzz_cx, 1.08 + sy_off + buzz_cy, -0.24 - thrust_c * 0.22)
		weapon_mount.rotation_degrees = Vector3(-4.0, 14.0 - saw_sweep * 55.0, 8.0)
		_set_bone_model_euler("Spine", Vector3(8.0 + thrust_c * 6.0, -14.0 + saw_sweep * 24.0, 0.0), b_snap)
		_set_bone_model_euler("Spine1", Vector3(6.0, -10.0 + saw_sweep * 18.0, 0.0), b_snap)
		_skel.force_update_all_bone_transforms()
		_solve_arm_ik("Right", weapon_mount.to_global(Vector3(0.0, 0.02, 0.10)), Vector3(0.32, -0.30, 0.12), Vector3(-1.0, 0.0, 0.0))
		_solve_arm_ik("Left", weapon_mount.to_global(Vector3(-0.02, 0.11, -0.16)), Vector3(-0.28, -0.28, 0.08), Vector3(0.3, 0.9, 0.0))
		_apply_grip_fingers(true, true, 1.0)
		_using_gun_ik = true
		return

	# 5. 双手球棒/球杆 与 单手警棍/铁锤/刀剑/投掷物挥击
	if eff_style in ["bat", "ground_smash", "club", "chop", "katana", "stab", "throw"] and weapon_mount != null:
		var w_coil: float = clampf(p / 0.22, 0.0, 1.0)
		var w_slash: float = clampf((p - 0.22) / 0.34, 0.0, 1.0)
		w_slash = 1.0 - pow(1.0 - w_slash, 2.8)
		var w_rec: float = clampf((p - 0.64) / 0.36, 0.0, 1.0)
		w_rec = w_rec * w_rec * (3.0 - 2.0 * w_rec)
		var two_hand: bool = (eff_style == "bat" or (eff_style == "ground_smash" and _active_weapon_id in ["baseball_bat", "golf_club"]) or (eff_style == "katana" and combo_idx == 2))
		var w_pos := Vector3(0.24, 1.12 + sy_off, -0.24)
		var w_rot := Vector3.ZERO
		var w_yaw: float = 0.0
		var w_pitch: float = 6.0

		if eff_style == "stab":
			if combo_idx == 1:
				var s_wind := Vector3(-0.18, 1.16 + sy_off, -0.24)
				var s_end := Vector3(0.28, 1.12 + sy_off, -0.50)
				w_pos = Vector3(0.20, 1.06 + sy_off, -0.20).lerp(s_wind, w_coil).lerp(s_end, w_slash).lerp(Vector3(0.22, 1.02 + sy_off, -0.18), w_rec)
				w_rot = Vector3(-12.0, lerpf(42.0, -56.0, w_slash), -68.0)
				w_yaw = lerpf(22.0, -42.0, w_slash) * (1.0 - w_rec)
			else:
				var st_back := Vector3(0.24, 1.04 + sy_off, -0.06)
				var st_fwd := Vector3(0.04, 1.12 + sy_off, -0.68)
				w_pos = Vector3(0.22, 1.04 + sy_off, -0.18).lerp(st_back, w_coil).lerp(st_fwd, w_slash).lerp(Vector3(0.22, 1.00 + sy_off, -0.18), w_rec)
				w_rot = Vector3(-6.0, 4.0, 6.0)
				w_yaw = lerpf(-24.0, 44.0, w_slash) * (1.0 - w_rec)
				w_pitch = 8.0 + w_slash * 8.0
		elif eff_style == "throw":
			var th_back := Vector3(0.26, 1.54 + sy_off, 0.16)
			var th_fwd := Vector3(0.06, 1.34 + sy_off, -0.60)
			w_pos = Vector3(0.24, 1.06 + sy_off, -0.16).lerp(th_back, w_coil).lerp(th_fwd, w_slash).lerp(Vector3(0.22, 1.02 + sy_off, -0.18), w_rec)
			w_rot = Vector3(lerpf(48.0, -42.0, w_slash), 0.0, 0.0)
			w_yaw = lerpf(-28.0, 46.0, w_slash) * (1.0 - w_rec)
		elif eff_style == "ground_smash" or combo_idx == 2:
			var p_top := Vector3(0.10, 1.66 + sy_off, -0.14)
			var low_y: float = (0.56 if eff_style == "ground_smash" else 0.88) + sy_off
			var p_bot := Vector3(0.04, low_y, -0.56)
			w_pos = Vector3(0.24, 1.10 + sy_off, -0.20).lerp(p_top, w_coil).lerp(p_bot, w_slash).lerp(Vector3(0.24, 1.02 + sy_off, -0.18), w_rec)
			w_rot = Vector3(lerpf(18.0, 76.0, w_coil) - w_slash * 144.0 + w_rec * 64.0, -6.0, 8.0)
			w_yaw = (-18.0 * w_coil + 32.0 * w_slash) * (1.0 - w_rec)
			w_pitch = (24.0 if eff_style == "ground_smash" else 14.0) * w_slash * (1.0 - w_rec)
		else:
			var s_dir: float = 1.0 if (combo_idx == 0) else -1.0
			var p_wind := Vector3(0.38 * s_dir, 1.42 + sy_off, -0.24)
			var p_mid := Vector3(0.05 * s_dir, 1.20 + sy_off, -0.58)
			var p_end := Vector3(-0.28 * s_dir, 1.04 + sy_off, -0.42)
			if p < 0.22:
				w_pos = Vector3(0.24, 1.08 + sy_off, -0.20).lerp(p_wind, w_coil)
			elif p < 0.64:
				w_pos = p_wind.lerp(p_mid, w_slash).lerp(p_mid.lerp(p_end, w_slash), w_slash)
			else:
				w_pos = p_end.lerp(Vector3(0.24, 1.02 + sy_off, -0.18), w_rec)
			w_rot = Vector3(lerpf(22.0, -22.0, w_slash), (-42.0 + w_slash * 96.0) * s_dir, 52.0 * s_dir)
			w_yaw = (-36.0 * w_coil + 76.0 * w_slash) * s_dir * (1.0 - w_rec)

		weapon_mount.position = w_pos
		weapon_mount.rotation_degrees = w_rot
		_set_bone_model_euler("Hips", Vector3(4.0, w_yaw * 0.42, 0.0), b_snap)
		_set_bone_model_euler("Spine", Vector3(w_pitch * 0.45, w_yaw * 0.34, 0.0), b_snap)
		_set_bone_model_euler("Spine1", Vector3(w_pitch * 0.35, w_yaw * 0.34, 0.0), b_snap)
		_set_bone_model_euler("Spine2", Vector3(w_pitch * 0.20, w_yaw * 0.32, 0.0), b_snap)
		_set_bone_model_euler("Head", Vector3(-w_pitch * 0.35, -w_yaw * 0.76, 0.0), b_snap)
		_skel.force_update_all_bone_transforms()
		_solve_arm_ik("Right", weapon_mount.to_global(Vector3(0.0, 0.0, 0.03)), Vector3(0.34, -0.28, 0.14), Vector3(-1.0, 0.0, 0.0))
		if two_hand:
			_solve_arm_ik("Left", weapon_mount.to_global(Vector3(0.0, 0.0, 0.12)), Vector3(-0.30, -0.30, 0.12), Vector3(1.0, 0.0, 0.0))
		else:
			_solve_arm_ik("Left", pelvis_root.to_global(Vector3(-0.22, sy - 0.20, -0.18)), Vector3(-0.30, -0.44, 0.14), Vector3(0.8, -0.2, 0.2))
		_apply_grip_fingers(true, true, 0.98)
		_using_gun_ik = true
		return

	# 6. 徒手 / 指虎直拳、重勾拳与冲刺重拳 (Jab / Hook / Running Punch)
	var l_guard := Vector3(-0.14, sy - 0.08, -0.25)
	var r_guard := Vector3(0.14, sy - 0.10, -0.17)
	var l_pos: Vector3 = l_guard
	var r_pos: Vector3 = r_guard
	var l_pole := Vector3(-0.24, -0.46, 0.10)
	var r_pole := Vector3(0.26, -0.46, 0.12)
	var l_palm := Vector3(0.85, -0.25, 0.30)
	var r_palm := Vector3(-0.85, -0.25, 0.30)
	var torso_yaw: float = -20.0
	var torso_pitch: float = 8.0
	var hip_yaw: float = -10.0
	var lunge_dip: float = -0.03

	if eff_style == "jab" and combo_idx == 0:
		var wind: float = clampf(p / 0.15, 0.0, 1.0)
		var ext: float = 0.0
		if p < 0.15:
			ext = -0.16 * sin(wind * PI * 0.5)
		elif p < 0.36:
			var t1: float = (p - 0.15) / 0.21
			ext = lerpf(-0.16, 1.0, 1.0 - pow(1.0 - t1, 3.0))
		elif p < 0.48:
			ext = 1.0
		else:
			var t2: float = clampf((p - 0.48) / 0.52, 0.0, 1.0)
			ext = lerpf(1.0, 0.0, t2 * t2 * (3.0 - 2.0 * t2))
		var fwd_f: float = maxf(0.0, ext)
		l_pos = l_guard.lerp(Vector3(-0.03, sy - 0.02, -0.68), fwd_f)
		if ext < 0.0:
			l_pos.z -= ext * 0.18
		r_pos = r_guard + Vector3(0.01 * fwd_f, 0.015 * fwd_f, 0.03 * fwd_f)
		l_pole = Vector3(-0.32, -0.28, 0.12).lerp(Vector3(-0.40, -0.08, 0.06), fwd_f)
		l_palm = Vector3(0.85, -0.20, 0.25).lerp(Vector3(0.28, -0.94, 0.0), fwd_f)
		torso_yaw = lerpf(-20.0, -34.0, fwd_f)
		hip_yaw = lerpf(-10.0, -18.0, fwd_f)
		torso_pitch = lerpf(7.0, 12.0, fwd_f)
		lunge_dip = -0.03 - fwd_f * 0.022
	else:
		var ext2: float = 0.0
		var coil: float = 0.0
		if p < 0.20:
			coil = sin((p / 0.20) * PI * 0.5)
		elif p < 0.44:
			var t1: float = (p - 0.20) / 0.24
			var e_out: float = 1.0 - pow(1.0 - t1, 3.0)
			coil = 1.0 - e_out
			ext2 = e_out
		elif p < 0.56:
			ext2 = 1.0
		else:
			var t2: float = clampf((p - 0.56) / 0.44, 0.0, 1.0)
			ext2 = lerpf(1.0, 0.0, t2 * t2 * (3.0 - 2.0 * t2))
		var chamber_r := Vector3(0.24, sy - 0.08, -0.10)
		var impact_r := Vector3(-0.02, sy - 0.015, -0.71)
		r_pos = r_guard.lerp(chamber_r, coil).lerp(impact_r, ext2)
		l_pos = l_guard.lerp(Vector3(-0.16, sy - 0.07, -0.18), ext2)
		r_pole = Vector3(0.32, -0.30, 0.10).lerp(Vector3(0.44, -0.06, 0.06), ext2)
		r_palm = Vector3(-0.85, -0.20, 0.25).lerp(Vector3(-0.28, -0.94, 0.0), ext2)
		torso_yaw = lerpf(-20.0, -34.0, coil) + ext2 * 64.0
		hip_yaw = lerpf(-10.0, -18.0, coil) + ext2 * 30.0
		torso_pitch = 7.0 - coil * 3.0 + ext2 * 10.0
		lunge_dip = -0.035 - ext2 * 0.028

	if weapon_mount != null and _active_weapon_id == "brass_knuckle":
		weapon_mount.position = r_pos
		weapon_mount.rotation_degrees = Vector3(0.0, 0.0, 0.0)
	if eff_style != "run_punch":
		pelvis_root.position.y = lerpf(pelvis_root.position.y, lunge_dip, clampf(b * 1.4, 0.0, 1.0))
		_set_bone_model_euler("Hips", Vector3(4.0, hip_yaw, 0.0), b_snap)
	_set_bone_model_euler("Spine", Vector3(torso_pitch * 0.42, torso_yaw * 0.34, 0.0), b_snap)
	_set_bone_model_euler("Spine1", Vector3(torso_pitch * 0.36, torso_yaw * 0.34, 0.0), b_snap)
	_set_bone_model_euler("Spine2", Vector3(torso_pitch * 0.22, torso_yaw * 0.32, 0.0), b_snap)
	_set_bone_model_euler("Head", Vector3(-torso_pitch * 0.55, -(torso_yaw + hip_yaw * 0.5) * 0.82, 0.0), b_snap)
	_set_bone_model_euler("LeftShoulder", Vector3(0.0, -8.0 if (eff_style == "jab" and combo_idx == 0) else 4.0, -_shoulder_drop_deg * 0.4), b_snap)
	_set_bone_model_euler("RightShoulder", Vector3(0.0, 10.0 if not (eff_style == "jab" and combo_idx == 0) else -4.0, _shoulder_drop_deg * 0.4), b_snap)
	_skel.force_update_all_bone_transforms()
	_solve_arm_ik("Left", pelvis_root.to_global(l_pos), l_pole, l_palm)
	_solve_arm_ik("Right", pelvis_root.to_global(r_pos), r_pole, r_palm)
	_apply_grip_fingers(true, true, 1.0)
	_using_gun_ik = true


func trigger_melee_swing(combo_idx: int = 0, move_style: String = "", explicit_clip: String = "") -> void:
	_melee_combo_idx = maxi(0, combo_idx)
	_melee_style = move_style
	_melee_motion_clip = ""
	var unarmed_or_knuckle: bool = _active_weapon_id in ["", "fists", "brass_knuckle", "brass_knuckles"]
	var is_thrown_w: bool = _active_weapon_id in ["grenade", "molotov", "teargas", "remote_grenade"]
	if explicit_clip != "" and unarmed_or_knuckle and _motion_clips.has(explicit_clip):
		_melee_motion_clip = explicit_clip
		_melee_duration = 0.44
	elif move_style == "ground_kick" or move_style == "ground_smash":
		_melee_duration = 0.48
		if unarmed_or_knuckle:
			_melee_motion_clip = "kick_floor"
	elif move_style == "knee":
		_melee_duration = 0.44
		if unarmed_or_knuckle:
			_melee_motion_clip = "fight_knee"
	elif move_style in ["power_punch", "ppunch", "fight_ppunch"]:
		_melee_duration = 0.48
		if unarmed_or_knuckle:
			_melee_motion_clip = "fight_ppunch"
	elif move_style in ["step_back", "fight_sh_back"]:
		_melee_duration = 0.36
		if unarmed_or_knuckle:
			_melee_motion_clip = "fight_sh_back"
	elif move_style in ["fwd_left", "fight_kick"]:
		_melee_duration = 0.48
		if unarmed_or_knuckle:
			_melee_motion_clip = "fight_kick"
	elif move_style in ["fwd_right", "fight_head"]:
		_melee_duration = 0.44
		if unarmed_or_knuckle:
			_melee_motion_clip = "fight_head"
	elif move_style in ["back_kick", "back_flip", "fight_bkick_l"]:
		_melee_duration = 0.52
		if unarmed_or_knuckle:
			_melee_motion_clip = "fight_bkick_l"
	elif move_style in ["back_right", "fight_bkick_r"]:
		_melee_duration = 0.50
		if unarmed_or_knuckle:
			_melee_motion_clip = "fight_bkick_r"
	elif move_style in ["back_left", "fight_elbow_l"]:
		_melee_duration = 0.46
		if unarmed_or_knuckle:
			_melee_motion_clip = "fight_elbow_l"
	elif move_style in ["right_sweep", "fight_elbow_r"]:
		_melee_duration = 0.44
		if unarmed_or_knuckle:
			_melee_motion_clip = "fight_elbow_r"
	elif move_style == "kick" or (_melee_style == "" and _melee_combo_idx == 2):
		_melee_duration = 0.50
		if unarmed_or_knuckle:
			var kpool: Array[String] = ["fight_rndhse", "fight_lngkck", "fight_kick"]
			_melee_motion_clip = kpool[_melee_combo_idx % kpool.size()]
	elif move_style == "run_punch" or move_style == "stab":
		_melee_duration = 0.36
		if unarmed_or_knuckle and move_style == "run_punch":
			_melee_motion_clip = "punch_r"
	elif move_style == "throw" or is_thrown_w:
		_melee_duration = 0.44
		_melee_motion_clip = "weapon_throwu"
	elif _active_weapon_id in ["katana", "baseball_bat", "golf_club"]:
		_melee_duration = 0.44 if _melee_combo_idx == 2 else 0.38
	else:
		_melee_duration = 0.36 if _melee_combo_idx == 0 else 0.42
		if unarmed_or_knuckle:
			if move_style == "hook" or _melee_combo_idx == 1:
				_melee_motion_clip = "fight_lhook"
			elif move_style == "uppercut":
				_melee_motion_clip = "fight_bodyblow"
			else:
				_melee_motion_clip = "fight_jab" if (_melee_combo_idx % 2 == 0) else "fight_punch"
	if _melee_motion_clip != "" and _can_use_motion_bank():
		_melee_duration = clampf(get_motion_clip_duration(_melee_motion_clip, _melee_duration), 0.34, 0.62)
	_melee_swing = 1.0
	_melee_guard_timer = 1.45


func start_ragdoll(impulse_vel: Vector3, seed_val: int = 0, hit_zone: String = "") -> void:
	_ragdoll_active = true
	_knockdown_active = false
	_action_clip_id = ""
	_ragdoll_time = 0.0
	_ragdoll_pose_seed = absi(seed_val)
	_ragdoll_ang_vel = clampf(impulse_vel.length() * 0.52, 3.2, 10.5)
	_ragdoll_air_spin = 0.0
	if hit_zone == "arm_l":
		_ragdoll_clip_id = "ko_shot_arml"
	elif hit_zone == "arm_r":
		_ragdoll_clip_id = "ko_shot_armr"
	elif hit_zone == "leg_l":
		_ragdoll_clip_id = "ko_shot_legl"
	elif hit_zone == "leg_r":
		_ragdoll_clip_id = "ko_shot_legr"
	elif hit_zone == "head":
		_ragdoll_clip_id = "ko_shot_face"
	elif hit_zone == "gut":
		_ragdoll_clip_id = "ko_shot_stomach"
	else:
		var ko_pool: Array[String] = ["ko_skid_back", "ko_skid_front", "ko_spin_left", "ko_spin_right", "ko_shot_front", "ko_shot_stomach", "ko_shot_face", "ko_shot_arml", "ko_shot_armr", "ko_shot_legl", "ko_shot_legr"]
		_ragdoll_clip_id = ko_pool[_ragdoll_pose_seed % ko_pool.size()]
	_clear_hand_ik_if_needed()
	if not _can_use_motion_bank():
		_clear_motion_pose_if_needed()
	if _anim_player != null:
		_anim_player.stop()


func update_ragdoll(delta: float, lin_vel: Vector3, on_ground: bool) -> void:
	if not _ragdoll_active or pelvis_root == null:
		return
	_ragdoll_time += delta
	if _can_use_motion_bank():
		var r_clip: String = _ragdoll_clip_id if _motion_clips.has(_ragdoll_clip_id) else "ko_skid_back"
		if _motion_clips.has(r_clip):
			pelvis_root.position = pelvis_root.position.lerp(Vector3.ZERO, clampf(delta * 18.0, 0.0, 1.0))
			pelvis_root.rotation = pelvis_root.rotation.lerp(Vector3.ZERO, clampf(delta * 18.0, 0.0, 1.0))
			position = position.lerp(Vector3.ZERO, clampf(delta * 16.0, 0.0, 1.0))
			rotation.x = lerpf(rotation.x, 0.0, clampf(delta * 16.0, 0.0, 1.0))
			rotation.z = lerpf(rotation.z, 0.0, clampf(delta * 16.0, 0.0, 1.0))
			var r_dur: float = maxf(0.25, float(_motion_clips[r_clip]["dur"]))
			var r_phase: float = clampf(_ragdoll_time / r_dur, 0.0, 1.0)
			_motion_pose_t_mask = _sample_motion_into(r_clip, r_phase, _motion_pose_q, _motion_pose_t)
			_apply_motion_pose_to_skeleton(delta)
			return
	var arch: int = _ragdoll_pose_seed % 4
	var side_v: float = 1.0 if (_ragdoll_pose_seed % 2 == 0) else -1.0
	var face_down: bool = (arch == 1)
	var side_curl: bool = (arch == 2)
	var settle: float = clampf(_ragdoll_time / 0.52, 0.0, 1.0)
	var bounce: float = sin(_ragdoll_time * 13.5) * exp(-_ragdoll_time * 5.2) * (14.0 if on_ground else 6.0)
	var flail: float = sin(_ragdoll_time * 15.0) * (1.0 if not on_ground else 0.0)
	var spd_h: float = Vector2(lin_vel.x, lin_vel.z).length()

	var target_px: float = (-86.0 if face_down else (78.0 if side_curl else 86.0))
	var target_pz: float = (side_v * 58.0) if side_curl else (side_v * (16.0 if arch != 3 else 24.0))
	var target_py: float = (0.16 if side_curl else (0.12 if face_down else 0.14)) if on_ground else 0.42

	if not on_ground and lin_vel.length() > 1.6:
		_ragdoll_air_spin = clampf(_ragdoll_air_spin + delta * clampf(lin_vel.length() * 24.0, 90.0, 240.0), 0.0, 150.0)
		pelvis_root.rotation_degrees.x = lerpf(pelvis_root.rotation_degrees.x, (54.0 if not face_down else -54.0) + _ragdoll_air_spin * 0.35, clampf(delta * 7.5, 0.0, 1.0))
	else:
		pelvis_root.rotation_degrees.x = lerpf(pelvis_root.rotation_degrees.x, target_px + bounce * 0.32, clampf(delta * (6.0 + _ragdoll_ang_vel * 0.85), 0.0, 1.0))
	pelvis_root.rotation_degrees.z = lerpf(pelvis_root.rotation_degrees.z, target_pz, clampf(delta * 7.5, 0.0, 1.0))
	pelvis_root.position.y = lerpf(pelvis_root.position.y, target_py - 0.02 * settle, clampf(delta * 11.0, 0.0, 1.0))
	position.y = lerpf(position.y, 0.0, clampf(delta * 12.0, 0.0, 1.0))
	rotation.x = lerpf(rotation.x, 0.0, clampf(delta * 12.0, 0.0, 1.0))
	rotation.z = lerpf(rotation.z, 0.0, clampf(delta * 12.0, 0.0, 1.0))

	var b: float = clampf(delta * 9.5, 0.0, 1.0)
	if not on_ground:
		# 空中击飞/翻滚阶段：四肢随惯性自然甩开微屈，绝不僵直
		_set_bone_model_euler("Hips", Vector3(flail * 12.0, side_v * 14.0, 0.0), b)
		_set_bone_model_euler("Spine", Vector3(-14.0 + flail * 10.0, side_v * 12.0, side_v * 8.0), b)
		_set_bone_model_euler("Spine1", Vector3(-10.0, side_v * 8.0, 0.0), b)
		_set_bone_model_euler("Spine2", Vector3(-8.0, 0.0, 0.0), b)
		_set_bone_model_euler("Head", Vector3(-18.0, side_v * 20.0, -side_v * 12.0), b)
		_set_bone_model_euler("LeftArm", Vector3(-52.0 + flail * 24.0, -14.0, -_arm_relax_deg + 54.0), b)
		_set_bone_model_euler("RightArm", Vector3(-42.0 - flail * 24.0, 14.0, _arm_relax_deg - 48.0), b)
		_set_elbow_bend("Left", 52.0 + flail * 16.0, b, 10.0)
		_set_elbow_bend("Right", 60.0 - flail * 16.0, b, 10.0)
		_set_bone_model_euler("LeftUpLeg", Vector3(-34.0 + flail * 16.0, 0.0, -14.0), b)
		_set_bone_model_euler("RightUpLeg", Vector3(-18.0 - flail * 16.0, 0.0, 16.0), b)
		_set_bone_model_euler("LeftLeg", Vector3(58.0, 0.0, 0.0), b)
		_set_bone_model_euler("RightLeg", Vector3(44.0, 0.0, 0.0), b)
	elif face_down:
		# 俯卧倒地：面朝一侧、双臂自然曲肘外展贴地、一腿微屈
		_set_bone_model_euler("Hips", Vector3(0.0, side_v * 8.0, 0.0), b)
		_set_bone_model_euler("Spine", Vector3(6.0, side_v * 8.0, side_v * 5.0), b)
		_set_bone_model_euler("Spine1", Vector3(4.0, side_v * 6.0, 0.0), b)
		_set_bone_model_euler("Spine2", Vector3(4.0, side_v * 6.0, 0.0), b)
		_set_bone_model_euler("Head", Vector3(-12.0, side_v * 58.0, -side_v * 14.0), b)
		_set_bone_model_euler("LeftArm", Vector3(-28.0 + bounce * 0.6, -12.0, -_arm_relax_deg + 46.0), b)
		_set_bone_model_euler("RightArm", Vector3(-18.0 - bounce * 0.5, 16.0, _arm_relax_deg - 32.0), b)
		_set_elbow_bend("Left", 58.0, b, 14.0)
		_set_elbow_bend("Right", 76.0, b, 18.0)
		_set_bone_model_euler("LeftUpLeg", Vector3(-18.0, 0.0, -14.0), b)
		_set_bone_model_euler("RightUpLeg", Vector3(4.0, 0.0, 10.0), b)
		_set_bone_model_euler("LeftLeg", Vector3(36.0, 0.0, 0.0), b)
		_set_bone_model_euler("RightLeg", Vector3(14.0, 0.0, 0.0), b)
	elif side_curl:
		# 侧卧蜷缩倒地：脊柱微弓、膝盖自然内收叠放、手臂贴地放松
		_set_bone_model_euler("Hips", Vector3(10.0, side_v * 14.0, 0.0), b)
		_set_bone_model_euler("Spine", Vector3(16.0, side_v * 10.0, side_v * 8.0), b)
		_set_bone_model_euler("Spine1", Vector3(12.0, side_v * 8.0, 0.0), b)
		_set_bone_model_euler("Spine2", Vector3(8.0, side_v * 6.0, 0.0), b)
		_set_bone_model_euler("Head", Vector3(14.0, side_v * 28.0, side_v * 12.0), b)
		_set_bone_model_euler("LeftArm", Vector3(-34.0 + bounce * 0.4, 18.0, -_arm_relax_deg + 24.0), b)
		_set_bone_model_euler("RightArm", Vector3(-26.0 - bounce * 0.4, -14.0, _arm_relax_deg - 28.0), b)
		_set_elbow_bend("Left", 68.0, b, 18.0)
		_set_elbow_bend("Right", 54.0, b, 14.0)
		_set_bone_model_euler("LeftUpLeg", Vector3(-52.0, 0.0, -8.0), b)
		_set_bone_model_euler("RightUpLeg", Vector3(-34.0, 0.0, 10.0), b)
		_set_bone_model_euler("LeftLeg", Vector3(76.0, 0.0, 0.0), b)
		_set_bone_model_euler("RightLeg", Vector3(52.0, 0.0, 0.0), b)
	else:
		# 仰面自然摊倒：头侧偏、双臂贴地放松、单膝微曲
		var twist_m: float = 1.45 if arch == 3 else 1.0
		_set_bone_model_euler("Hips", Vector3(-4.0, side_v * 10.0 * twist_m, 0.0), b)
		_set_bone_model_euler("Spine", Vector3(-4.0, side_v * 10.0 * twist_m, side_v * 6.0), b)
		_set_bone_model_euler("Spine1", Vector3(-2.0, side_v * 8.0, 0.0), b)
		_set_bone_model_euler("Spine2", Vector3(2.0, side_v * 6.0, 0.0), b)
		_set_bone_model_euler("Head", Vector3(10.0, side_v * 34.0, -side_v * 14.0), b)
		_set_bone_model_euler("LeftArm", Vector3(12.0 + bounce * 0.5, -14.0, -_arm_relax_deg + 54.0), b)
		_set_bone_model_euler("RightArm", Vector3(14.0 - bounce * 0.5, 14.0, _arm_relax_deg - 32.0), b)
		_set_elbow_bend("Left", 34.0 + clampf(spd_h * 3.0, 0.0, 18.0), b, 12.0)
		_set_elbow_bend("Right", 56.0, b, 16.0)
		_set_bone_model_euler("LeftUpLeg", Vector3(-22.0, 0.0, -14.0), b)
		_set_bone_model_euler("RightUpLeg", Vector3(-6.0, 0.0, 16.0), b)
		_set_bone_model_euler("LeftLeg", Vector3(44.0, 0.0, 0.0), b)
		_set_bone_model_euler("RightLeg", Vector3(16.0, 0.0, 0.0), b)
	_set_bone_model_euler("LeftFoot", Vector3(22.0, 0.0, 0.0), b)
	_set_bone_model_euler("RightFoot", Vector3(18.0, 0.0, 0.0), b)
	_apply_grip_fingers(true, true, 0.20)


func start_carjacked_knockdown(impulse_vel: Vector3, duration: float = 1.35, seed_val: int = 0, right_door: bool = false, is_low: bool = false, is_quick: bool = false) -> void:
	start_knockdown(impulse_vel, duration, seed_val, false, false)
	if is_quick:
		_knockdown_fall_clip = String(PED_IFP_VEHICLE_CLIPS["qjacked"])
	elif is_low:
		_knockdown_fall_clip = String(PED_IFP_VEHICLE_CLIPS["jacked_low_rhs" if right_door else "jacked_low_lhs"])
	else:
		_knockdown_fall_clip = String(PED_IFP_VEHICLE_CLIPS["jacked_std_rhs" if right_door else "jacked_std_lhs"])
	_knockdown_getup_clip = "getup_front"


func start_knockdown(impulse_vel: Vector3, duration: float = 1.85, seed_val: int = 0, is_bailout: bool = false, from_bike: bool = false) -> void:
	if _ragdoll_active:
		return
	_knockdown_active = true
	_action_clip_id = ""
	_knockdown_time = 0.0
	_knockdown_seed = absi(seed_val)
	_knockdown_is_bailout = is_bailout
	if is_bailout:
		if from_bike:
			_knockdown_fall_clip = String(PED_IFP_VEHICLE_CLIPS["bike_fall_r"]) if (_knockdown_seed % 2 == 1) else "bike_fall_off"
		else:
			_knockdown_fall_clip = "car_rollout_rhs" if (_knockdown_seed % 2 == 1) else "car_rollout_lhs"
		_knockdown_getup_clip = "getup_front"
	else:
		var kd_variant: int = _knockdown_seed % 4
		if kd_variant == 1:
			_knockdown_fall_clip = "ko_skid_front"
			_knockdown_getup_clip = "getup_front"
		elif kd_variant == 2:
			_knockdown_fall_clip = "kd_left"
			_knockdown_getup_clip = "getup_back"
		elif kd_variant == 3:
			_knockdown_fall_clip = "kd_right"
			_knockdown_getup_clip = "getup_back"
		else:
			_knockdown_fall_clip = "ko_skid_back"
			_knockdown_getup_clip = "getup_back"
	var min_kd_dur: float = 1.24 if is_bailout else (2.15 if _can_use_motion_bank() else 1.15)
	_knockdown_duration = maxf(min_kd_dur, duration)
	_melee_swing = 0.0
	_clear_hand_ik_if_needed()
	if not _can_use_motion_bank():
		_clear_motion_pose_if_needed()
	if _anim_player != null:
		_anim_player.stop()


func update_knockdown(delta: float, lin_vel: Vector3, on_ground: bool) -> bool:
	if not _knockdown_active or pelvis_root == null:
		return false
	_knockdown_time += delta
	var remaining: float = _knockdown_duration - _knockdown_time
	if remaining <= 0.0:
		_knockdown_active = false
		pelvis_root.position = Vector3.ZERO
		pelvis_root.rotation = Vector3.ZERO
		rotation.x = 0.0
		rotation.z = 0.0
		return false

	if _can_use_motion_bank() and _motion_clips.has(_knockdown_fall_clip) and _motion_clips.has(_knockdown_getup_clip):
		pelvis_root.position = pelvis_root.position.lerp(Vector3.ZERO, clampf(delta * 18.0, 0.0, 1.0))
		pelvis_root.rotation = pelvis_root.rotation.lerp(Vector3.ZERO, clampf(delta * 18.0, 0.0, 1.0))
		position = position.lerp(Vector3.ZERO, clampf(delta * 16.0, 0.0, 1.0))
		rotation.x = lerpf(rotation.x, 0.0, clampf(delta * 16.0, 0.0, 1.0))
		rotation.z = lerpf(rotation.z, 0.0, clampf(delta * 16.0, 0.0, 1.0))
		var fall_dur: float = minf(1.05, maxf(0.35, float(_motion_clips[_knockdown_fall_clip]["dur"])))
		var getup_span: float = minf(1.15, maxf(0.65, _knockdown_duration - fall_dur))
		if remaining <= getup_span:
			var gu_phase: float = clampf((getup_span - remaining) / maxf(0.1, getup_span), 0.0, 1.0)
			_motion_pose_t_mask = _sample_motion_into(_knockdown_getup_clip, gu_phase, _motion_pose_q, _motion_pose_t)
		else:
			var kd_phase: float = clampf(_knockdown_time / fall_dur, 0.0, 1.0)
			_motion_pose_t_mask = _sample_motion_into(_knockdown_fall_clip, kd_phase, _motion_pose_q, _motion_pose_t)
		if _floor_hit_timer > 0.0:
			var fl_clip: String = "floor_hit_f" if _knockdown_fall_clip in ["ko_skid_front", "car_rollout_lhs", "car_rollout_rhs", "bike_fall_r"] else "floor_hit"
			if _motion_clips.has(fl_clip):
				var fh_ph: float = clampf(1.0 - (_floor_hit_timer / 0.24), 0.0, 1.0)
				var tm_fh: int = _sample_motion_into(fl_clip, fh_ph, _motion_tmp_q, _motion_tmp_t)
				_blend_tmp_into_pose(clampf(_floor_hit_timer / 0.24, 0.0, 1.0), tm_fh)
		_apply_motion_pose_to_skeleton(delta)
		return true

	var b: float = clampf(delta * 13.0, 0.0, 1.0)
	var side_v: float = 1.0 if (_knockdown_seed % 2 == 0) else -1.0
	rotation.x = lerpf(rotation.x, 0.0, clampf(delta * 12.0, 0.0, 1.0))
	rotation.z = lerpf(rotation.z, 0.0, clampf(delta * 12.0, 0.0, 1.0))
	position.y = lerpf(position.y, 0.0, clampf(delta * 12.0, 0.0, 1.0))

	# 分支 A：高速跳车实战团身肩滚翻 (Bail-Out Shoulder Roll 绕质心旋转，绝不陷地！) -> 单膝撑地起身
	if _knockdown_is_bailout and _knockdown_time < 0.64:
		var rp: float = clampf(_knockdown_time / 0.64, 0.0, 1.0)
		var roll_ang: float = -rp * 360.0
		var roll_rad: float = deg_to_rad(roll_ang)
		var cm_h: float = 0.66
		var waist_y: float = 0.50 + sin(rp * PI) * 0.14
		pelvis_root.rotation_degrees = Vector3(roll_ang, 0.0, 22.0 * sin(rp * PI))
		pelvis_root.position = Vector3(0.0, waist_y - cm_h * cos(roll_rad), -cm_h * sin(roll_rad))
		_set_bone_model_euler("Hips", Vector3(24.0, 12.0, 0.0), b)
		_set_bone_model_euler("Spine", Vector3(22.0, 8.0, 10.0), b)
		_set_bone_model_euler("Spine1", Vector3(18.0, 6.0, 8.0), b)
		_set_bone_model_euler("Spine2", Vector3(16.0, 0.0, 0.0), b)
		_set_bone_model_euler("Head", Vector3(32.0, -18.0, 12.0), b)
		_set_bone_model_euler("LeftArm", Vector3(-68.0, 28.0, -_arm_relax_deg + 14.0), b)
		_set_bone_model_euler("RightArm", Vector3(-72.0, -28.0, _arm_relax_deg - 14.0), b)
		_set_elbow_bend("Left", 112.0, b, 24.0)
		_set_elbow_bend("Right", 114.0, b, 24.0)
		_set_bone_model_euler("LeftUpLeg", Vector3(-96.0, 0.0, -6.0), b)
		_set_bone_model_euler("RightUpLeg", Vector3(-88.0, 0.0, 6.0), b)
		_set_bone_model_euler("LeftLeg", Vector3(118.0, 0.0, 0.0), b)
		_set_bone_model_euler("RightLeg", Vector3(114.0, 0.0, 0.0), b)
		_set_bone_model_euler("LeftFoot", Vector3(26.0, 0.0, 0.0), b)
		_set_bone_model_euler("RightFoot", Vector3(26.0, 0.0, 0.0), b)
		_apply_grip_fingers(true, true, 0.85)
		return true

	# 阶段 3（最后 0.44s）：单膝蹬地 + 双手推离地面，顺滑站直恢复站姿（双脚精确贴地）
	if remaining < 0.44:
		var u2: float = clampf((0.44 - remaining) / 0.44, 0.0, 1.0)
		var s2: float = u2 * u2 * (3.0 - 2.0 * u2)
		var l_hip_s: float = lerpf(-76.0, 0.0, s2)
		var l_kn_s: float = lerpf(98.0, 4.0, s2)
		var exact_drop_s: float = -(0.43 * (1.0 - cos(deg_to_rad(-l_hip_s))) + 0.43 * (1.0 - cos(deg_to_rad(maxf(0.0, l_kn_s + l_hip_s)))))
		pelvis_root.rotation_degrees.x = lerpf(8.0, 0.0, s2)
		pelvis_root.rotation_degrees.z = lerpf(side_v * 6.0, 0.0, s2)
		pelvis_root.position = Vector3(0.0, exact_drop_s, 0.0)
		_set_bone_model_euler("Hips", Vector3(lerpf(12.0, 0.0, s2), lerpf(side_v * 14.0, 0.0, s2), 0.0), b)
		_set_bone_model_euler("Spine", Vector3(lerpf(24.0, 0.0, s2), 0.0, 0.0), b)
		_set_bone_model_euler("Spine1", Vector3(lerpf(18.0, 0.0, s2), 0.0, 0.0), b)
		_set_bone_model_euler("Spine2", Vector3(lerpf(10.0, 0.0, s2), 0.0, 0.0), b)
		_set_bone_model_euler("Head", Vector3(lerpf(-16.0, 0.0, s2), 0.0, 0.0), b)
		_set_bone_model_euler("LeftArm", Vector3(lerpf(-56.0, 4.0, s2), 0.0, -_arm_relax_deg + lerpf(16.0, 2.0, s2)), b)
		_set_bone_model_euler("RightArm", Vector3(lerpf(-46.0, 4.0, s2), 0.0, _arm_relax_deg - lerpf(16.0, 2.0, s2)), b)
		_set_elbow_bend("Left", lerpf(32.0, 17.0, s2), b, 10.0)
		_set_elbow_bend("Right", lerpf(38.0, 17.0, s2), b, 10.0)
		_set_bone_model_euler("LeftUpLeg", Vector3(l_hip_s, 0.0, lerpf(-8.0, 0.0, s2)), b)
		_set_bone_model_euler("RightUpLeg", Vector3(lerpf(-32.0, 0.0, s2), 0.0, lerpf(8.0, 0.0, s2)), b)
		_set_bone_model_euler("LeftLeg", Vector3(l_kn_s, 0.0, 0.0), b)
		_set_bone_model_euler("RightLeg", Vector3(lerpf(74.0, 4.0, s2), 0.0, 0.0), b)
		_set_bone_model_euler("LeftFoot", Vector3(lerpf(-12.0, 0.0, s2), 0.0, 0.0), b)
		_set_bone_model_euler("RightFoot", Vector3(lerpf(18.0, 0.0, s2), 0.0, 0.0), b)
		_apply_grip_fingers(true, true, 0.35)
		return true

	# 阶段 2（倒数 0.92s -> 0.44s）：从仰卧侧翻滚起，提膝收腿、双手撑地发力起身
	if remaining < 0.92:
		var u1: float = clampf((0.92 - remaining) / 0.48, 0.0, 1.0)
		var s1: float = u1 * u1 * (3.0 - 2.0 * u1)
		pelvis_root.rotation_degrees.x = lerpf(82.0, 8.0, s1)
		pelvis_root.rotation_degrees.z = lerpf(side_v * 18.0, side_v * 6.0, s1) + sin(s1 * PI) * side_v * 22.0
		pelvis_root.position = Vector3(0.0, lerpf(0.15, -0.34, s1), 0.0)
		_set_bone_model_euler("Hips", Vector3(lerpf(-4.0, 12.0, s1), side_v * lerpf(10.0, 14.0, s1), 0.0), b)
		_set_bone_model_euler("Spine", Vector3(lerpf(6.0, 24.0, s1), side_v * 10.0 * (1.0 - s1), 0.0), b)
		_set_bone_model_euler("Spine1", Vector3(lerpf(6.0, 18.0, s1), 0.0, 0.0), b)
		_set_bone_model_euler("Spine2", Vector3(lerpf(4.0, 10.0, s1), 0.0, 0.0), b)
		_set_bone_model_euler("Head", Vector3(lerpf(24.0, -16.0, s1), side_v * 14.0 * (1.0 - s1), 0.0), b)
		_set_bone_model_euler("LeftArm", Vector3(lerpf(10.0, -56.0, s1), -10.0 * (1.0 - s1), -_arm_relax_deg + lerpf(42.0, 16.0, s1)), b)
		_set_bone_model_euler("RightArm", Vector3(lerpf(12.0, -46.0, s1), 10.0 * (1.0 - s1), _arm_relax_deg - lerpf(36.0, 16.0, s1)), b)
		_set_elbow_bend("Left", lerpf(42.0, 32.0, s1), b, 14.0)
		_set_elbow_bend("Right", lerpf(50.0, 38.0, s1), b, 14.0)
		_set_bone_model_euler("LeftUpLeg", Vector3(lerpf(-26.0, -76.0, s1), 0.0, -8.0), b)
		_set_bone_model_euler("RightUpLeg", Vector3(lerpf(-12.0, -32.0, s1), 0.0, 8.0), b)
		_set_bone_model_euler("LeftLeg", Vector3(lerpf(48.0, 98.0, s1), 0.0, 0.0), b)
		_set_bone_model_euler("RightLeg", Vector3(lerpf(28.0, 74.0, s1), 0.0, 0.0), b)
		_set_bone_model_euler("LeftFoot", Vector3(lerpf(18.0, -12.0, s1), 0.0, 0.0), b)
		_set_bone_model_euler("RightFoot", Vector3(18.0, 0.0, 0.0), b)
		_apply_grip_fingers(true, true, 0.12)
		return true

	# 阶段 1：被撞飞 / 重击倒地瞬间（空中失衡挥臂 -> 双臂贴地仰倒护头，倒地受踢产生明显震颤）
	if _floor_hit_timer > 0.0:
		_floor_hit_timer = maxf(0.0, _floor_hit_timer - delta)
	var floor_jolt: float = sin((_floor_hit_timer / 0.24) * PI) * 18.0 if _floor_hit_timer > 0.0 else 0.0
	var k_bounce: float = sin(_knockdown_time * 13.0) * exp(-_knockdown_time * 4.8) * 10.0 + floor_jolt
	var air_flail: float = sin(_knockdown_time * 16.0) * (1.0 if not on_ground else 0.0)
	var tgt_rx: float = 84.0 if on_ground else (54.0 + clampf(-lin_vel.y * 4.0, -24.0, 26.0))
	pelvis_root.rotation_degrees.x = lerpf(pelvis_root.rotation_degrees.x, tgt_rx + k_bounce * 0.35, clampf(delta * 9.5, 0.0, 1.0))
	pelvis_root.rotation_degrees.z = lerpf(pelvis_root.rotation_degrees.z, side_v * 18.0, clampf(delta * 8.0, 0.0, 1.0))
	pelvis_root.position = Vector3(0.0, lerpf(pelvis_root.position.y, 0.14 if on_ground else 0.38, clampf(delta * 11.0, 0.0, 1.0)), 0.0)
	_set_bone_model_euler("Hips", Vector3(-4.0, side_v * 10.0, 0.0), b)
	_set_bone_model_euler("Spine", Vector3(6.0 if on_ground else -12.0, side_v * 10.0, side_v * 6.0), b)
	_set_bone_model_euler("Spine1", Vector3(6.0, side_v * 6.0, 0.0), b)
	_set_bone_model_euler("Spine2", Vector3(4.0, 0.0, 0.0), b)
	_set_bone_model_euler("Head", Vector3(24.0 if on_ground else -14.0, side_v * 20.0, -side_v * 10.0), b)
	_set_bone_model_euler("LeftArm", Vector3((12.0 if on_ground else -26.0) + air_flail * 28.0 + k_bounce * 0.5, -12.0, -_arm_relax_deg + 46.0), b)
	_set_bone_model_euler("RightArm", Vector3((14.0 if on_ground else -22.0) - air_flail * 28.0 - k_bounce * 0.5, 12.0, _arm_relax_deg - 38.0), b)
	_set_elbow_bend("Left", (38.0 if on_ground else 54.0) + air_flail * 18.0, b, 12.0)
	_set_elbow_bend("Right", (48.0 if on_ground else 62.0) - air_flail * 18.0, b, 12.0)
	_set_bone_model_euler("LeftUpLeg", Vector3(-28.0 + air_flail * 14.0, 0.0, -12.0), b)
	_set_bone_model_euler("RightUpLeg", Vector3(-12.0 - air_flail * 14.0, 0.0, 14.0), b)
	_set_bone_model_euler("LeftLeg", Vector3(52.0, 0.0, 0.0), b)
	_set_bone_model_euler("RightLeg", Vector3(30.0, 0.0, 0.0), b)
	_set_bone_model_euler("LeftFoot", Vector3(18.0, 0.0, 0.0), b)
	_set_bone_model_euler("RightFoot", Vector3(16.0, 0.0, 0.0), b)
	_apply_grip_fingers(true, true, 0.28)
	return true


func _apply_vehicle_enter_anim(mode: String, p: float, side: float, b: float) -> void:
	if pelvis_root == null or _skel == null:
		return
	var sy: float = _shoulder_rest_y
	var s_dir: float = -1.0 if side < 0.0 else 1.0
	position.y = lerpf(position.y, 0.0, b)
	position.z = lerpf(position.z, 0.0, b)
	rotation.x = lerpf(rotation.x, 0.0, b)
	rotation.z = lerpf(rotation.z, 0.0, b)
	pelvis_root.rotation = pelvis_root.rotation.lerp(Vector3.ZERO, b)

	if mode == "entering_bike":
		# 摩托车跨坐动画：双手抓车把 -> 躯干前倾 -> 外侧腿高抬横跨坐垫落脚踏！
		var t1: float = clampf(p / 0.36, 0.0, 1.0)
		var t2: float = clampf((p - 0.36) / 0.64, 0.0, 1.0)
		var arc: float = sin(t2 * PI)
		var s2: float = t2 * t2 * (3.0 - 2.0 * t2)
		pelvis_root.position.y = lerpf(0.0, -0.26, s2)
		_set_bone_model_euler("Hips", Vector3(4.0, s_dir * 16.0 * (1.0 - s2), s_dir * 10.0 * arc), b)
		_set_bone_model_euler("Spine", Vector3(12.0 * t1 + 6.0 * arc, 0.0, -s_dir * 6.0 * arc), b)
		_set_bone_model_euler("Spine1", Vector3(8.0 * t1, 0.0, 0.0), b)
		_set_bone_model_euler("Spine2", Vector3(4.0 * t1, 0.0, 0.0), b)
		_set_bone_model_euler("Head", Vector3(-8.0 * t1, -s_dir * 10.0 * (1.0 - s2), 0.0), b)
		# 从左侧上车 (side < 0) 时抬右腿横跨车座；从右侧上车抬左腿
		var swing_leg: String = "RightUpLeg" if side < 0.0 else "LeftUpLeg"
		var swing_knee: String = "RightLeg" if side < 0.0 else "LeftLeg"
		var plant_leg: String = "LeftUpLeg" if side < 0.0 else "RightUpLeg"
		var plant_knee: String = "LeftLeg" if side < 0.0 else "RightLeg"
		var ab_sign: float = -1.0 if side < 0.0 else 1.0
		_set_bone_model_euler(swing_leg, Vector3(lerpf(-8.0, -54.0, s2) + arc * 18.0, ab_sign * 16.0 * arc, ab_sign * (18.0 * s2 + arc * 58.0)), b)
		_set_bone_model_euler(swing_knee, Vector3(lerpf(12.0, 68.0, s2) + arc * 34.0, 0.0, 0.0), b)
		_set_bone_model_euler(plant_leg, Vector3(lerpf(-6.0, -54.0, s2), 0.0, -ab_sign * 20.0 * s2), b)
		_set_bone_model_euler(plant_knee, Vector3(lerpf(10.0, 68.0, s2), 0.0, 0.0), b)
		_set_bone_model_euler("LeftFoot", Vector3(10.0, 0.0, 0.0), b)
		_set_bone_model_euler("RightFoot", Vector3(10.0, 0.0, 0.0), b)
		_skel.force_update_all_bone_transforms()
		var bar_l: Vector3 = pelvis_root.to_global(Vector3(-0.24, lerpf(sy - 0.36, 0.72, s2), -0.44))
		var bar_r: Vector3 = pelvis_root.to_global(Vector3(0.24, lerpf(sy - 0.36, 0.72, s2), -0.44))
		_solve_arm_ik("Left", bar_l, Vector3(-0.32, -0.34, 0.14), Vector3(0.8, -0.5, 0.0))
		_solve_arm_ik("Right", bar_r, Vector3(0.32, -0.34, 0.14), Vector3(-0.8, -0.5, 0.0))
		_apply_grip_fingers(true, true, 0.92)
		_using_gun_ik = true
		return

	# 汽车上车三段式完整动作：1. 伸手拉门把开门 -> 2. 弯腰低头避车顶框 + 高抬内侧腿迈过门槛 -> 3. 滑入座椅双腿收拢
	var t_open: float = clampf(p / 0.32, 0.0, 1.0)
	var t_step: float = clampf((p - 0.32) / 0.40, 0.0, 1.0)
	var t_sit: float = clampf((p - 0.72) / 0.28, 0.0, 1.0)
	var s_step: float = t_step * t_step * (3.0 - 2.0 * t_step)
	var s_sit: float = t_sit * t_sit * (3.0 - 2.0 * t_sit)

	var duck_w: float = sin(clampf((p - 0.24) / 0.68, 0.0, 1.0) * PI)
	pelvis_root.position.y = lerpf(0.0, -0.06, s_step) + lerpf(0.0, -0.46, s_sit)
	_set_bone_model_euler("Hips", Vector3(lerpf(4.0, 10.0, duck_w), -s_dir * 24.0 * s_step * (1.0 - s_sit * 0.5), s_dir * 8.0 * duck_w), b)
	_set_bone_model_euler("Spine", Vector3(8.0 * t_open + 16.0 * duck_w - 14.0 * s_sit, -s_dir * 12.0 * t_open * (1.0 - s_sit), s_dir * 6.0 * duck_w), b)
	_set_bone_model_euler("Spine1", Vector3(14.0 * duck_w - 6.0 * s_sit, 0.0, s_dir * 5.0 * duck_w), b)
	_set_bone_model_euler("Spine2", Vector3(10.0 * duck_w, 0.0, 0.0), b)
	_set_bone_model_euler("Head", Vector3(18.0 * duck_w, s_dir * 16.0 * (1.0 - s_sit), -s_dir * 6.0 * duck_w), b)

	# 内侧腿先迈进门槛，随后外侧腿跟进收拢
	var in_leg: String = "RightUpLeg" if side < 0.0 else "LeftUpLeg"
	var in_knee: String = "RightLeg" if side < 0.0 else "LeftLeg"
	var out_leg: String = "LeftUpLeg" if side < 0.0 else "RightUpLeg"
	var out_knee: String = "LeftLeg" if side < 0.0 else "RightLeg"
	var step_arc: float = sin(t_step * PI)
	_set_bone_model_euler(in_leg, Vector3(lerpf(-10.0, -84.0, clampf(s_step * 0.85 + s_sit * 0.4, 0.0, 1.0)) - step_arc * 16.0, 0.0, -s_dir * 10.0 * step_arc), b)
	_set_bone_model_euler(in_knee, Vector3(lerpf(12.0, 86.0, step_arc) * (1.0 - s_sit) + 38.0 * s_sit, 0.0, 0.0), b)
	_set_bone_model_euler(out_leg, Vector3(lerpf(-4.0, -82.0, s_sit), 0.0, s_dir * 6.0 * s_sit), b)
	_set_bone_model_euler(out_knee, Vector3(lerpf(14.0, 42.0, s_sit) + 18.0 * duck_w * (1.0 - s_sit), 0.0, 0.0), b)
	_set_bone_model_euler("LeftFoot", Vector3(14.0, 0.0, 0.0), b)
	_set_bone_model_euler("RightFoot", Vector3(14.0, 0.0, 0.0), b)
	_skel.force_update_all_bone_transforms()

	# 手部 IK：先拉门把手 -> 扶车顶/A柱保持平衡 -> 滑落抓方向盘
	var pull_back: float = sin(t_open * PI)
	var handle_reach := Vector3(-s_dir * 0.12, sy - 0.38, -0.44 + pull_back * 0.14)
	var roof_grip := Vector3(-s_dir * 0.18, sy - 0.08, -0.32)
	var wheel_grip := Vector3(-s_dir * 0.16, 0.42, -0.40)
	var lead_target: Vector3 = handle_reach.lerp(roof_grip, s_step).lerp(wheel_grip, s_sit)
	var trail_target: Vector3 = Vector3(s_dir * 0.24, sy - 0.42, -0.18).lerp(Vector3(s_dir * 0.18, 0.44, -0.38), clampf(s_step * 0.4 + s_sit * 0.8, 0.0, 1.0))
	var lead_side: String = "Left" if side < 0.0 else "Right"
	var trail_side: String = "Right" if side < 0.0 else "Left"
	_solve_arm_ik(lead_side, pelvis_root.to_global(lead_target), Vector3(-s_dir * 0.34, -0.32, 0.12), Vector3(s_dir * 0.7, -0.6, 0.0))
	_solve_arm_ik(trail_side, pelvis_root.to_global(trail_target), Vector3(s_dir * 0.34, -0.38, 0.12), Vector3(-s_dir * 0.7, -0.6, 0.0))
	_apply_grip_fingers(true, true, 0.85)
	_using_gun_ik = true


func _apply_airborne_pose(
	delta: float,
	b: float,
	move_speed: float,
	is_aiming: bool,
	aim_pitch: float,
	is_reloading: bool,
	reload_progress: float,
	has_firearm: bool
) -> void:
	if pelvis_root == null:
		return
	_air_time += delta
	position.z = lerpf(position.z, 0.0, clampf(delta * 10.0, 0.0, 1.0))
	position.y = lerpf(position.y, 0.0, clampf(delta * 12.0, 0.0, 1.0))
	pelvis_root.position.x = lerpf(pelvis_root.position.x, 0.0, clampf(delta * 10.0, 0.0, 1.0))
	pelvis_root.position.y = lerpf(pelvis_root.position.y, 0.03 if _air_vert_vel > 1.0 else -0.02, clampf(delta * 10.0, 0.0, 1.0))
	pelvis_root.rotation = pelvis_root.rotation.lerp(Vector3.ZERO, clampf(delta * 10.0, 0.0, 1.0))

	# 跳跃腾空 (rise_f -> 1.0) 到 下落预备落地 (rise_f -> 0.0) 的自然运动弧线
	var rise_f: float = clampf((_air_vert_vel + 1.2) / 8.2, 0.0, 1.0)
	var fall_f: float = 1.0 - rise_f
	var air_wave: float = sin(_air_time * 7.5) * fall_f * 4.5
	var run_boost: float = clampf(move_speed / 5.5, 0.0, 1.0)

	rotation.x = lerpf(rotation.x, deg_to_rad(lerpf(6.0, -4.0, rise_f) * (0.4 + 0.6 * run_boost)), clampf(delta * 8.0, 0.0, 1.0))
	rotation.z = lerpf(rotation.z, 0.0, clampf(delta * 8.0, 0.0, 1.0))

	_set_bone_model_euler("Hips", Vector3(lerpf(8.0, -6.0, rise_f), lerpf(-6.0, -10.0, rise_f), 0.0), b)
	_set_bone_model_euler("Spine", Vector3(lerpf(7.0, -4.0, rise_f), 0.0, 0.0), b)
	_set_bone_model_euler("Spine1", Vector3(lerpf(5.0, -3.0, rise_f), 0.0, 0.0), b)
	_set_bone_model_euler("Spine2", Vector3(lerpf(4.0, -2.0, rise_f), 0.0, 0.0), b)
	_set_bone_model_euler("LeftShoulder", Vector3(0.0, 0.0, -_shoulder_drop_deg * 0.4), b)
	_set_bone_model_euler("RightShoulder", Vector3(0.0, 0.0, _shoulder_drop_deg * 0.4), b)

	# 腾空时前膝爆发高抬、后腿蹬直展脚背；下落时双腿微分微屈准备缓冲着地
	_set_bone_model_euler("LeftUpLeg", Vector3(lerpf(-28.0, -58.0, rise_f) + air_wave, 0.0, -6.0 - fall_f * 4.0), b)
	_set_bone_model_euler("RightUpLeg", Vector3(lerpf(-10.0, 22.0, rise_f) - air_wave, 0.0, 6.0 + fall_f * 4.0), b)
	_set_bone_model_euler("LeftLeg", Vector3(lerpf(40.0, 84.0, rise_f), 0.0, 0.0), b)
	_set_bone_model_euler("RightLeg", Vector3(lerpf(26.0, 18.0, rise_f), 0.0, 0.0), b)
	_set_bone_model_euler("LeftFoot", Vector3(lerpf(-8.0, 16.0, rise_f), 0.0, 0.0), b)
	_set_bone_model_euler("RightFoot", Vector3(lerpf(-4.0, 32.0, rise_f), 0.0, 0.0), b)

	if has_firearm and (_aim_blend > 0.05 or is_aiming or is_reloading):
		_set_bone_model_euler("Head", Vector3(clampf(-rad_to_deg(aim_pitch) * 0.65, -24.0, 24.0), 14.0, 0.0), b)
		_apply_firearm_ik(delta, maxf(_aim_blend, 0.55), aim_pitch, move_speed, is_reloading, reload_progress, false, false)
	else:
		_clear_hand_ik_if_needed()
		# 起跳时单臂上摆借力，下落时双臂微张屈肘保持空中平衡
		_set_bone_model_euler("LeftArm", Vector3(lerpf(-34.0, -24.0, rise_f) - air_wave, -10.0, -_arm_relax_deg + lerpf(34.0, 16.0, rise_f)), b)
		_set_bone_model_euler("RightArm", Vector3(lerpf(-28.0, -72.0, rise_f) + air_wave, 10.0, _arm_relax_deg - lerpf(34.0, 18.0, rise_f)), b)
		_set_elbow_bend("Left", lerpf(50.0, 62.0, rise_f), b, 14.0)
		_set_elbow_bend("Right", lerpf(50.0, 78.0, rise_f), b, 14.0)
		_set_bone_model_euler("Head", Vector3(lerpf(12.0, -6.0, rise_f), 0.0, 0.0), b)
		_apply_grip_fingers(true, true, lerpf(0.32, 0.65, rise_f))


func _apply_vehicle_seated_pose(
	delta: float,
	b: float,
	gesture_mode: String,
	is_aiming: bool,
	aim_pitch: float,
	turn_bank: float,
	is_reloading: bool,
	reload_progress: float,
	has_firearm: bool
) -> void:
	if not _seated_in_vehicle:
		_seated_in_vehicle = true
		_refresh_holster_and_sling_visibility()
		if _can_use_motion_bank() and gesture_mode != "riding_bike" and not _veh_is_boat:
			var is_rhs_d: bool = (_veh_trans_side > 0.0)
			var cl_key: String = ("closedoor_low_rhs" if is_rhs_d else "closedoor_low_lhs") if _veh_is_low else ("closedoor_std_rhs" if is_rhs_d else "closedoor_std_lhs")
			_door_close_clip = String(PED_IFP_VEHICLE_CLIPS[cl_key])
			_door_close_timer = 0.34
	if _door_close_timer > 0.0:
		_door_close_timer = maxf(0.0, _door_close_timer - delta)
	if _bike_elbow_timer > 0.0:
		_bike_elbow_timer = maxf(0.0, _bike_elbow_timer - delta)
	if _use_native_anim and _anim_player != null:
		_anim_player.stop()
		_cur_native_anim = ""

	var is_bike: bool = (gesture_mode == "riding_bike")
	var is_driver: bool = (gesture_mode == "sitting_driver" or is_bike)
	var is_pass_db: bool = (gesture_mode == "passenger_driveby")
	var db_want: bool = (is_aiming or is_pass_db or _veh_driveby_active) and has_firearm
	_veh_driveby_blend = move_toward(_veh_driveby_blend, 1.0 if db_want else 0.0, delta * 9.5)
	_veh_reverse_blend = move_toward(_veh_reverse_blend, 1.0 if (_veh_reversing and is_driver and not is_bike and not db_want) else 0.0, delta * 6.5)
	_bike_foot_down_blend = move_toward(_bike_foot_down_blend, 1.0 if (is_bike and _veh_speed_norm < 0.14) else 0.0, delta * 6.0)

	var steer_val: float = clampf(_veh_steer if absf(_veh_steer) > 0.01 else turn_bank, -1.0, 1.0)
	var db_yaw_deg: float = clampf(rad_to_deg(_veh_driveby_yaw), -118.0, 118.0)
	var db_b: float = _veh_driveby_blend
	var rev_b: float = _veh_reverse_blend

	if _can_use_motion_bank() and not is_bike:
		var base_veh_clip: String = ""
		if _veh_is_boat:
			base_veh_clip = String(PED_IFP_VEHICLE_CLIPS["boat_idle"])
		elif is_driver:
			base_veh_clip = String(PED_IFP_VEHICLE_CLIPS["sit_low" if _veh_is_low else "sit_std"])
		else:
			base_veh_clip = String(PED_IFP_VEHICLE_CLIPS["sit_pass_low" if _veh_is_low else "sit_pass_std"])
		if base_veh_clip != "" and _motion_clips.has(base_veh_clip):
			_motion_pose_t_mask = _sample_motion_into(base_veh_clip, 0.5, _motion_pose_q, _motion_pose_t)
			if is_driver and absf(steer_val) > 0.08:
				var st_key: String = ""
				if _veh_is_boat:
					st_key = "boat_l" if steer_val < 0.0 else "boat_r"
				elif _veh_is_low:
					st_key = "drive_low_l" if steer_val < 0.0 else "drive_low_r"
				else:
					st_key = "drive_std_l" if steer_val < 0.0 else "drive_std_r"
				var st_clip: String = String(PED_IFP_VEHICLE_CLIPS[st_key])
				if _motion_clips.has(st_clip):
					var tm_st: int = _sample_motion_into(st_clip, clampf(absf(steer_val), 0.0, 1.0), _motion_tmp_q, _motion_tmp_t)
					_blend_tmp_into_pose(clampf(absf(steer_val), 0.0, 1.0) * 0.85, tm_st)
			if rev_b > 0.04 and is_driver:
				var rev_clip: String = String(PED_IFP_VEHICLE_CLIPS["boat_back" if _veh_is_boat else "drive_rev"])
				if _motion_clips.has(rev_clip):
					var tm_rv: int = _sample_motion_into(rev_clip, rev_b, _motion_tmp_q, _motion_tmp_t)
					_blend_tmp_into_pose(rev_b * 0.90, tm_rv)
			if db_b > 0.05 and has_firearm:
				var db_side_r: bool = (is_pass_db or db_yaw_deg < -10.0)
				var db_key: String = ("db_low_r" if db_side_r else "db_low_l") if _veh_is_low else ("db_std_r" if db_side_r else "db_std_l")
				var db_clip: String = String(PED_IFP_VEHICLE_CLIPS[db_key])
				if _motion_clips.has(db_clip):
					var tm_db: int = _sample_motion_into(db_clip, clampf(db_b, 0.0, 1.0), _motion_tmp_q, _motion_tmp_t)
					_blend_tmp_into_pose(db_b * 0.92, tm_db)
			if _door_close_timer > 0.0 and _door_close_clip != "" and _motion_clips.has(_door_close_clip):
				var dc_p: float = clampf(1.0 - (_door_close_timer / 0.34), 0.0, 1.0)
				var tm_dc: int = _sample_motion_into(_door_close_clip, dc_p, _motion_tmp_q, _motion_tmp_t)
				_blend_tmp_into_pose(1.0 - dc_p * dc_p, tm_dc)
			pelvis_root.position = pelvis_root.position.lerp(Vector3(0.0, -_hips_rest_y + 0.16, 0.0), clampf(delta * 12.0, 0.0, 1.0))
			pelvis_root.rotation_degrees = Vector3.ZERO
			_apply_motion_pose_to_skeleton(delta)
			if db_b > 0.15 and has_firearm:
				_apply_firearm_ik(delta, db_b, aim_pitch, 0.0, is_reloading, reload_progress, true, false)
			return
	if is_bike and _bike_elbow_timer > 0.0 and _can_use_motion_bank() and _motion_clips.has(_bike_elbow_clip):
		var be_p: float = clampf(1.0 - (_bike_elbow_timer / 0.44), 0.0, 1.0)
		_motion_pose_t_mask = _sample_motion_into(_bike_elbow_clip, be_p, _motion_pose_q, _motion_pose_t)
		_apply_motion_pose_to_skeleton(delta)
		return

	# 车内探窗横移与探高：司机向左窗探身射击 / 副驾（兰斯）向右窗探出肩头扫射
	var seat_x: float = 0.0
	var seat_y: float = -_hips_rest_y + (0.20 if is_bike else 0.16)
	var seat_z: float = 0.0
	var spine_lean_roll: float = steer_val * (14.0 if is_bike else 7.5)
	var spine_yaw_deg: float = -steer_val * 5.0
	var head_yaw_deg: float = clampf(steer_val * 18.0, -22.0, 22.0)

	if is_pass_db or (not is_driver and db_b > 0.05):
		# 副驾探窗（右侧车窗）：上身大幅探出右窗外 + 轻微垫高越过车窗沿，头部紧盯瞄准方向
		seat_x = 0.20 * db_b
		seat_y += 0.11 * db_b
		seat_z = -0.05 * db_b
		spine_lean_roll = lerpf(spine_lean_roll, -20.0, db_b)
		spine_yaw_deg = lerpf(spine_yaw_deg, clampf(db_yaw_deg * 0.56, -64.0, 56.0), db_b)
		head_yaw_deg = lerpf(head_yaw_deg, clampf(db_yaw_deg * 0.44, -46.0, 46.0), db_b)
	elif is_driver and not is_bike and db_b > 0.05:
		# 司机探窗射击：向左瞄准时躯干贴近左侧车窗探头，向右瞄准时转肩跨副驾开火
		var left_lean_f: float = clampf(db_yaw_deg / 65.0, -0.45, 1.0)
		seat_x = -0.14 * left_lean_f * db_b
		seat_y += 0.04 * maxf(0.0, left_lean_f) * db_b
		spine_lean_roll = lerpf(spine_lean_roll, 15.0 * left_lean_f, db_b)
		spine_yaw_deg = lerpf(spine_yaw_deg, clampf(db_yaw_deg * 0.56, -62.0, 64.0), db_b)
		head_yaw_deg = lerpf(head_yaw_deg, clampf(db_yaw_deg * 0.44, -46.0, 46.0), db_b)
	elif is_bike and db_b > 0.05:
		spine_yaw_deg = lerpf(spine_yaw_deg, clampf(db_yaw_deg * 0.48, -52.0, 52.0), db_b)
		head_yaw_deg = lerpf(head_yaw_deg, clampf(db_yaw_deg * 0.46, -40.0, 40.0), db_b)
	elif rev_b > 0.02:
		# 倒车经典回头看后窗：躯干右转、右手搭上副驾椅背、头扭过右肩观察后方
		spine_yaw_deg = lerpf(spine_yaw_deg, -34.0, rev_b)
		spine_lean_roll = lerpf(spine_lean_roll, -8.0, rev_b)
		head_yaw_deg = lerpf(head_yaw_deg, -54.0, rev_b)

	pelvis_root.position = pelvis_root.position.lerp(Vector3(seat_x, seat_y, seat_z), clampf(delta * 12.0, 0.0, 1.0))
	pelvis_root.rotation_degrees = Vector3.ZERO

	# 摩托车高速前趴风阻收拢，汽车随油门后仰与倒车微倾
	var rec: float = _seated_recline_deg
	if is_bike:
		var aero_tuck: float = _veh_speed_norm * (1.0 - db_b * 0.65)
		rec = lerpf(-14.0, -32.0, aero_tuck)
	else:
		rec = lerpf(_seated_recline_deg + _veh_speed_norm * 4.5, -10.0, db_b * 0.72)

	var vib: float = sin(_gesture_clock * 26.0) * 0.6 * _veh_speed_norm
	_set_bone_model_euler("Hips", Vector3(0.0, spine_yaw_deg * 0.18, spine_lean_roll * 0.25), b)
	_set_bone_model_euler("Spine", Vector3(-rec * 0.48 + vib, spine_yaw_deg * 0.34, spine_lean_roll * 0.40), b)
	_set_bone_model_euler("Spine1", Vector3(-rec * 0.32, spine_yaw_deg * 0.32, spine_lean_roll * 0.35), b)
	_set_bone_model_euler("Spine2", Vector3(-rec * 0.20, spine_yaw_deg * 0.26, spine_lean_roll * 0.25), b)
	var head_p: float = rec * 0.52 - rad_to_deg(aim_pitch) * 0.45 * db_b
	_set_bone_model_euler("Head", Vector3(head_p, head_yaw_deg, -spine_lean_roll * 0.35), b)
	_set_bone_model_euler("LeftShoulder", Vector3.ZERO, b)
	_set_bone_model_euler("RightShoulder", Vector3.ZERO, b)

	if is_bike:
		# 摩托车停车时左脚自然外展放地撑车，起步加速后双腿外展夹油箱、脚踩两侧脚踏！
		var fd: float = _bike_foot_down_blend
		_set_bone_model_euler("LeftUpLeg", Vector3(lerpf(-54.0, -22.0, fd), lerpf(-12.0, -18.0, fd), lerpf(24.0, 30.0, fd)), b)
		_set_bone_model_euler("RightUpLeg", Vector3(-54.0, 12.0, -24.0), b)
		_set_bone_model_euler("LeftLeg", Vector3(lerpf(68.0, 22.0, fd), 0.0, 0.0), b)
		_set_bone_model_euler("RightLeg", Vector3(68.0, 0.0, 0.0), b)
		_set_bone_model_euler("LeftFoot", Vector3(lerpf(12.0, 2.0, fd), 0.0, 0.0), b)
		_set_bone_model_euler("RightFoot", Vector3(12.0, 0.0, 0.0), b)
	else:
		_set_bone_model_euler("LeftUpLeg", Vector3(-88.0, 0.0, -5.0), b)
		_set_bone_model_euler("RightUpLeg", Vector3(-88.0, 0.0, 5.0), b)
		_set_bone_model_euler("LeftLeg", Vector3(34.0, 0.0, 0.0), b)
		_set_bone_model_euler("RightLeg", Vector3(34.0, 0.0, 0.0), b)
		_set_bone_model_euler("LeftFoot", Vector3(18.0, 0.0, 0.0), b)
		_set_bone_model_euler("RightFoot", Vector3(18.0, 0.0, 0.0), b)
	if _skel != null:
		_skel.force_update_all_bone_transforms()

	if is_driver:
		var l_tgt: Vector3 = _steering_left_world
		var r_tgt: Vector3 = _steering_right_world
		if not _steering_ik_active:
			var st_rad: float = steer_val * deg_to_rad(52.0)
			var w_ctr := Vector3(0.0, 0.36 if not is_bike else 0.44, -0.44 if not is_bike else -0.48)
			var w_b := Basis(Vector3.RIGHT, deg_to_rad(22.0)) * Basis(Vector3.BACK, st_rad)
			var w_rad: float = 0.25 if is_bike else 0.155
			l_tgt = to_global(w_ctr + w_b * Vector3(-w_rad, 0.025, 0.0))
			r_tgt = to_global(w_ctr + w_b * Vector3(w_rad, 0.025, 0.0))
		if db_b > 0.15 and has_firearm:
			_apply_firearm_ik(delta, db_b, aim_pitch, 0.0, is_reloading, reload_progress, true, false)
			_solve_arm_ik("Left", l_tgt, Vector3(-0.28, -0.44, 0.08), Vector3(1.0, -0.25, 0.0))
			_apply_grip_fingers(true, true, 0.95)
		elif rev_b > 0.25 and not is_bike:
			# 倒车：左手稳握 12 点方向盘，右手搭在副驾靠背上
			var top_wheel: Vector3 = l_tgt.lerp(r_tgt, 0.45) + Vector3(0.0, 0.07, 0.0)
			var headrest_grip: Vector3 = to_global(Vector3(0.36, 0.34, 0.12))
			_solve_arm_ik("Left", top_wheel, Vector3(-0.26, -0.42, 0.08), Vector3(0.8, -0.3, 0.0))
			_solve_arm_ik("Right", r_tgt.lerp(headrest_grip, rev_b), Vector3(0.32, -0.34, 0.16), Vector3(-0.5, -0.8, 0.0))
			_apply_grip_fingers(true, true, 0.80)
		else:
			_solve_arm_ik("Left", l_tgt, Vector3(-0.26, -0.44, 0.08), Vector3(1.0, -0.22, 0.0))
			_solve_arm_ik("Right", r_tgt, Vector3(0.26, -0.44, 0.08), Vector3(-1.0, -0.22, 0.0))
			_apply_grip_fingers(true, true, 1.0)
	elif db_b > 0.15 and has_firearm:
		# 副驾探窗扫射（兰斯）：左手扶车门沿/仪表台稳固身躯，右手单持或双手架枪扫射
		_apply_firearm_ik(delta, db_b, aim_pitch, 0.0, is_reloading, reload_progress, true, false)
		if _active_weapon_id in ["pistol", "smg"]:
			_solve_arm_ik("Left", to_global(Vector3(-0.04, 0.32, -0.34)), Vector3(-0.26, -0.38, 0.08), Vector3(0.4, -0.9, 0.0))
		_apply_grip_fingers(true, true, 0.88)
	else:
		# 副驾悠闲乘车：一手搭车窗沿，一手自然垂放膝侧
		_solve_arm_ik("Left", to_global(Vector3(-0.16, 0.22, -0.24)), Vector3(-0.24, -0.44, 0.08), Vector3(0.25, -1.0, 0.0))
		_solve_arm_ik("Right", to_global(Vector3(0.24, 0.34, -0.18)), Vector3(0.34, -0.36, 0.08), Vector3(-0.35, -0.9, 0.0))
		_apply_grip_fingers(true, true, 0.28)


func _apply_swimming_pose(
	delta: float,
	b: float,
	_move_speed: float,
	_is_aiming: bool,
	_aim_pitch: float,
	_is_reloading: bool,
	_reload_progress: float,
	_has_firearm: bool
) -> void:
	# 深水落水溺水扑腾姿态：头仰出水面、双臂高频拍水挣扎、双腿急促乱蹬下沉
	_anim_phase = fposmod(_anim_phase + delta * 11.5, TAU)
	var fl_s: float = sin(_anim_phase)
	var fl_c: float = cos(_anim_phase)
	var fl_fast: float = sin(_anim_phase * 1.7)
	_clear_hand_ik_if_needed()
	rotation.x = lerpf(rotation.x, 0.0, clampf(delta * 9.0, 0.0, 1.0))
	rotation.z = lerpf(rotation.z, 0.0, clampf(delta * 9.0, 0.0, 1.0))
	position.y = lerpf(position.y, 0.0, clampf(delta * 9.0, 0.0, 1.0))
	position.z = lerpf(position.z, 0.0, clampf(delta * 9.0, 0.0, 1.0))
	pelvis_root.position = pelvis_root.position.lerp(Vector3(0.0, -0.56 + fl_fast * 0.065, 0.0), clampf(delta * 10.0, 0.0, 1.0))
	pelvis_root.rotation_degrees = pelvis_root.rotation_degrees.lerp(Vector3(-8.0 + fl_c * 7.0, fl_s * 9.0, fl_s * 8.5), clampf(delta * 10.0, 0.0, 1.0))
	_set_bone_model_euler("Hips", Vector3(4.0, fl_s * 12.0, fl_c * 6.0), b)
	_set_bone_model_euler("Spine", Vector3(-6.0 + fl_c * 8.0, -fl_s * 10.0, 0.0), b)
	_set_bone_model_euler("Spine1", Vector3(-8.0, -fl_s * 8.0, 0.0), b)
	_set_bone_model_euler("Spine2", Vector3(-6.0, 0.0, 0.0), b)
	_set_bone_model_euler("Head", Vector3(-28.0 + fl_fast * 10.0, fl_s * 18.0, fl_c * 10.0), b)
	_set_bone_model_euler("LeftArm", Vector3(-92.0 - fl_s * 42.0, -14.0 + fl_c * 24.0, -_arm_relax_deg + 54.0 + fl_c * 22.0), b)
	_set_bone_model_euler("RightArm", Vector3(-92.0 + fl_s * 42.0, 14.0 - fl_c * 24.0, _arm_relax_deg - 54.0 - fl_c * 22.0), b)
	_set_elbow_bend("Left", 42.0 + maxf(0.0, fl_s) * 38.0, b, 24.0)
	_set_elbow_bend("Right", 42.0 + maxf(0.0, -fl_s) * 38.0, b, 24.0)
	_set_bone_model_euler("LeftUpLeg", Vector3(-28.0 - fl_s * 28.0, 0.0, -10.0), b)
	_set_bone_model_euler("RightUpLeg", Vector3(-28.0 + fl_s * 28.0, 0.0, 10.0), b)
	_set_bone_model_euler("LeftLeg", Vector3(58.0 + fl_c * 32.0, 0.0, 0.0), b)
	_set_bone_model_euler("RightLeg", Vector3(58.0 - fl_c * 32.0, 0.0, 0.0), b)
	_set_bone_model_euler("LeftFoot", Vector3(20.0, 0.0, 0.0), b)
	_set_bone_model_euler("RightFoot", Vector3(20.0, 0.0, 0.0), b)
	_apply_grip_fingers(true, true, 0.10)


func _apply_cover_pose(
	delta: float,
	b: float,
	cover_mode: String,
	peek_side: float,
	move_speed: float,
	is_aiming: bool,
	aim_pitch: float,
	is_reloading: bool,
	reload_progress: float,
	has_firearm: bool
) -> void:
	var is_peeking: bool = (cover_mode in ["peek_over", "peek_side"] or is_aiming)
	var is_high_cover: bool = (cover_mode in ["hug_high", "peek_side"])
	_cover_peek_blend = move_toward(_cover_peek_blend, 1.0 if is_peeking else 0.0, delta * 10.5)
	var pk: float = _cover_peek_blend
	var sd: float = 1.0 if peek_side >= 0.0 else -1.0
	var breath: float = sin(_gesture_clock * 2.2) * 1.4

	if move_speed > 0.2:
		_anim_phase = fposmod(_anim_phase + delta * (5.0 + move_speed * 1.8), TAU)
	var step_s: float = sin(_anim_phase) * clampf(move_speed / 2.6, 0.0, 1.0) * (1.0 - pk)

	position.y = lerpf(position.y, 0.0, clampf(delta * 12.0, 0.0, 1.0))
	position.z = lerpf(position.z, 0.0, clampf(delta * 12.0, 0.0, 1.0))
	rotation.x = lerpf(rotation.x, 0.0, clampf(delta * 12.0, 0.0, 1.0))
	rotation.z = lerpf(rotation.z, 0.0, clampf(delta * 12.0, 0.0, 1.0))
	pelvis_root.rotation = pelvis_root.rotation.lerp(Vector3.ZERO, clampf(delta * 12.0, 0.0, 1.0))

	if is_high_cover:
		# 高掩体（墙角/立柱）：贴墙侧身隐蔽 -> 按住右键平滑向掩体外侧探身射击，内侧腿锚定掩体后！
		var side_shift_x: float = sd * 0.28 * pk
		var hip_flex: float = lerpf(-22.0, -30.0, pk)
		var kn_flex: float = lerpf(38.0, 48.0, pk)
		var drop_h: float = -(0.43 * (1.0 - cos(deg_to_rad(-hip_flex))) + 0.43 * (1.0 - cos(deg_to_rad(maxf(0.0, kn_flex + hip_flex)))))
		pelvis_root.position = pelvis_root.position.lerp(Vector3(side_shift_x, drop_h, 0.0), clampf(delta * 14.0, 0.0, 1.0))

		var hug_yaw: float = -sd * 48.0
		var peek_yaw: float = -18.0
		var sp_yaw: float = lerpf(hug_yaw, peek_yaw, pk)
		# 向右探身 sd=+1 -> 躯干向右倾斜 roll < 0；向左探身 sd=-1 -> 躯干向左倾斜 roll > 0
		var sp_roll: float = -sd * 19.0 * pk
		var sp_pitch: float = lerpf(8.0 + breath * 0.6, 12.0, pk)
		_set_bone_model_euler("Hips", Vector3(4.0, lerpf(-sd * 36.0, -10.0, pk), -sd * 8.0 * pk), b)
		_set_bone_model_euler("Spine", Vector3(sp_pitch * 0.40, sp_yaw * 0.35, sp_roll * 0.42), b)
		_set_bone_model_euler("Spine1", Vector3(sp_pitch * 0.36, sp_yaw * 0.35, sp_roll * 0.36), b)
		_set_bone_model_euler("Spine2", Vector3(sp_pitch * 0.24, sp_yaw * 0.30, sp_roll * 0.22), b)

		# 外侧脚外展稳固支撑探身，内侧脚留守掩体后方（双膝自然分开绝不交叉）
		var l_ab: float = 8.0 + (12.0 * pk if sd < 0.0 else 4.0 * pk)
		var r_ab: float = -8.0 - (12.0 * pk if sd > 0.0 else 4.0 * pk)
		_set_bone_model_euler("LeftUpLeg", Vector3(hip_flex - step_s * 16.0 - (14.0 * pk if sd < 0.0 else 0.0), 0.0, l_ab), b)
		_set_bone_model_euler("RightUpLeg", Vector3(hip_flex + step_s * 16.0 - (14.0 * pk if sd > 0.0 else 0.0), 0.0, r_ab), b)
		_set_bone_model_euler("LeftLeg", Vector3(kn_flex + (16.0 * pk if sd < 0.0 else 0.0), 0.0, 0.0), b)
		_set_bone_model_euler("RightLeg", Vector3(kn_flex + (16.0 * pk if sd > 0.0 else 0.0), 0.0, 0.0), b)
		_set_bone_model_euler("LeftFoot", Vector3(-6.0, 0.0, 0.0), b)
		_set_bone_model_euler("RightFoot", Vector3(-6.0, 0.0, 0.0), b)
	else:
		# 低掩体（轿车/矮墙/花坛）：深度猫腰贴靠 -> 按住右键猛然抬身越过车盖/矮墙顶瞄准射击！
		var hip_flex_l: float = lerpf(-68.0, -24.0, pk)
		var kn_flex_l: float = lerpf(106.0, 42.0, pk)
		var drop_l: float = -(0.43 * (1.0 - cos(deg_to_rad(-hip_flex_l))) + 0.43 * (1.0 - cos(deg_to_rad(maxf(0.0, kn_flex_l + hip_flex_l)))))
		pelvis_root.position = pelvis_root.position.lerp(Vector3(0.0, drop_l, lerpf(0.0, -0.10, pk)), clampf(delta * 14.0, 0.0, 1.0))

		var sp_yaw_l: float = lerpf(-sd * 42.0, -20.0, pk)
		var sp_pitch_l: float = lerpf(24.0 + breath * 0.7, 14.0, pk)
		_set_bone_model_euler("Hips", Vector3(lerpf(10.0, 4.0, pk), lerpf(-sd * 32.0, -10.0, pk), 0.0), b)
		_set_bone_model_euler("Spine", Vector3(sp_pitch_l * 0.40, sp_yaw_l * 0.35, 0.0), b)
		_set_bone_model_euler("Spine1", Vector3(sp_pitch_l * 0.36, sp_yaw_l * 0.35, 0.0), b)
		_set_bone_model_euler("Spine2", Vector3(sp_pitch_l * 0.24, sp_yaw_l * 0.30, 0.0), b)

		_set_bone_model_euler("LeftUpLeg", Vector3(hip_flex_l - step_s * 14.0, 0.0, -10.0), b)
		_set_bone_model_euler("RightUpLeg", Vector3(hip_flex_l + 8.0 + step_s * 14.0, 0.0, 10.0), b)
		_set_bone_model_euler("LeftLeg", Vector3(kn_flex_l, 0.0, 0.0), b)
		_set_bone_model_euler("RightLeg", Vector3(kn_flex_l - 8.0, 0.0, 0.0), b)
		_set_bone_model_euler("LeftFoot", Vector3(-10.0, 0.0, 0.0), b)
		_set_bone_model_euler("RightFoot", Vector3(-6.0, 0.0, 0.0), b)

	_set_bone_model_euler("LeftShoulder", Vector3(0.0, 0.0, -_shoulder_drop_deg * 0.6), b)
	_set_bone_model_euler("RightShoulder", Vector3(0.0, 0.0, _shoulder_drop_deg * 0.6), b)

	if pk > 0.25 and has_firearm:
		# 探身射击态：头锁准星、双骨枪械 IK 稳固架枪！
		var pitch_deg_c: float = rad_to_deg(aim_pitch)
		_set_bone_model_euler("Head", Vector3(-pitch_deg_c * 0.45 - _recoil_kick * 3.5, 18.0, 4.0), b)
		_apply_firearm_ik(delta, pk, aim_pitch, move_speed, is_reloading, reload_progress, false, false)
	elif has_firearm and weapon_mount != null and _skel != null:
		# 贴靠掩体隐蔽持枪（High-Port 紧贴胸前竖持，枪管绝不穿出墙面！）
		var sy_c: float = _shoulder_rest_y - 1.46
		var port_pos := Vector3(0.14 * sd, 1.18 + sy_c * 0.85, -0.22)
		var port_rot := Vector3(68.0, -24.0 * sd, 12.0 * sd)
		weapon_mount.position = weapon_mount.position.lerp(port_pos, b)
		weapon_mount.rotation_degrees = weapon_mount.rotation_degrees.lerp(port_rot, b)
		_set_bone_model_euler("Head", Vector3(4.0, sd * 36.0, 0.0), b)
		_skel.force_update_all_bone_transforms()
		_solve_arm_ik("Right", weapon_mount.to_global(Vector3(0.0, -0.02, 0.02)), Vector3(0.32, -0.34, 0.14), Vector3(-1.0, 0.0, 0.0))
		if _active_weapon_id in ["carbine", "shotgun", "rpg", "minigun"]:
			_solve_arm_ik("Left", weapon_mount.to_global(Vector3(-0.02, 0.0, -0.22)), Vector3(-0.32, -0.34, 0.12), Vector3(1.0, 0.0, 0.0))
		else:
			# 副手自然按在掩体壁或膝盖上随时准备探身
			var brace_pt := Vector3(-0.24 * sd, 1.05 + sy_c * 0.7 if is_high_cover else 0.78, -0.26)
			_solve_arm_ik("Left", pelvis_root.to_global(brace_pt), Vector3(-0.34, -0.30, 0.14), Vector3(0.7, -0.6, 0.0))
		_apply_grip_fingers(true, true, 0.88)
		_using_gun_ik = true
	else:
		# 空手贴掩体隐蔽：双臂收拢扶膝/扶墙、警惕侧头观察掩体边缘
		_clear_hand_ik_if_needed()
		_set_bone_model_euler("Head", Vector3(6.0, sd * 38.0, 0.0), b)
		_set_bone_model_euler("LeftArm", Vector3(-42.0, 14.0, -_arm_relax_deg + 14.0), b)
		_set_bone_model_euler("RightArm", Vector3(-38.0, -14.0, _arm_relax_deg - 14.0), b)
		_set_elbow_bend("Left", 78.0, b, 16.0)
		_set_elbow_bend("Right", 72.0, b, 16.0)
		_apply_grip_fingers(true, true, 0.45)


func animate(
	delta: float,
	move_speed: float,
	is_aiming: bool,
	aim_pitch: float = 0.0,
	turn_bank: float = 0.0,
	forward_lean: float = 0.0,
	is_swimming: bool = false,
	gesture_mode: String = "",
	is_crouching: bool = false,
	in_cover: bool = false,
	is_reloading: bool = false,
	reload_progress: float = 0.0
) -> void:
	if _ragdoll_active or _knockdown_active or pelvis_root == null:
		return
	_gesture_clock += delta
	_recoil_kick = move_toward(_recoil_kick, 0.0, delta * 6.8)
	_recoil_pitch = move_toward(_recoil_pitch, 0.0, delta * 92.0)
	_recoil_roll = move_toward(_recoil_roll, 0.0, delta * 42.0)
	if _pump_phase > 0.0:
		_pump_phase = maxf(0.0, _pump_phase - delta * 2.9)
	if _hit_flinch_timer > 0.0:
		_hit_flinch_timer = maxf(0.0, _hit_flinch_timer - delta)
	if _landing_timer > 0.0:
		_landing_timer = maxf(0.0, _landing_timer - delta)
	if _exit_trans_timer > 0.0:
		_exit_trans_timer = maxf(0.0, _exit_trans_timer - delta)
	if _phone_out_timer > 0.0:
		_phone_out_timer = maxf(0.0, _phone_out_timer - delta)
	if _shot_partial_timer > 0.0:
		_shot_partial_timer = maxf(0.0, _shot_partial_timer - delta)
	if _last_gesture_mode == "phone_talk" and gesture_mode != "phone_talk":
		_phone_out_timer = 0.42
	if gesture_mode == "phone_talk":
		_was_phone_talk = true
	elif _was_phone_talk and _phone_out_timer <= 0.0:
		_was_phone_talk = false
	_last_gesture_mode = gesture_mode
	if gesture_mode == "cower":
		_cower_elapsed += delta
	else:
		_cower_elapsed = 0.0
	if is_crouching:
		_duck_elapsed += delta
	else:
		_duck_elapsed = 0.0
	if _minigun_barrels != null and is_instance_valid(_minigun_barrels):
		if _minigun_spin_speed > 0.05:
			_minigun_barrels.rotation.z += _minigun_spin_speed * delta
			_minigun_spin_speed = move_toward(_minigun_spin_speed, 0.0, delta * 24.0)
	var has_firearm: bool = _is_firearm_weapon(_active_weapon_id)
	var has_melee_prop: bool = _is_melee_or_thrown_prop(_active_weapon_id)
	var has_katana: bool = (_active_weapon_id == "katana")
	var has_any_visible_weapon: bool = (_active_weapon_id != "fists" and _active_weapon_id != "")
	var target_aim_b: float = 1.0 if ((is_aiming or is_reloading) and has_firearm) else 0.0
	_aim_blend = move_toward(_aim_blend, target_aim_b, delta * (16.0 if target_aim_b > _aim_blend else 9.0))
	var b: float = clampf(delta * 14.0, 0.0, 1.0)
	if gesture_mode == "" and _phone_prop != null and is_instance_valid(_phone_prop) and _phone_prop.visible:
		gesture_mode = "phone_talk"
		_gesture_clock += delta

	if gesture_mode in ["sitting_driver", "sitting_passenger", "passenger_driveby", "riding_bike"]:
		_clear_motion_pose_if_needed()
		_apply_vehicle_seated_pose(delta, b, gesture_mode, is_aiming, aim_pitch, turn_bank, is_reloading, reload_progress, has_firearm)
		return

	if _seated_in_vehicle:
		_seated_in_vehicle = false
		_steering_ik_active = false
		_veh_driveby_blend = 0.0
		_veh_reverse_blend = 0.0
		scale = _base_scale
		_reset_grip_fingers()
		if _skel != null:
			for hname: String in ["LeftHand", "RightHand"]:
				if _bones.has(hname):
					_skel.set_bone_pose_rotation(int(_bones[hname]["idx"]), (_bones[hname]["rest_l"] as Basis).get_rotation_quaternion())
		_refresh_holster_and_sling_visibility()

	if _use_native_anim and not has_any_visible_weapon and not is_swimming and not is_aiming and not is_crouching and gesture_mode == "" and _melee_swing <= 0.0 and _cover_mode == "" and _hit_flinch_timer <= 0.0:
		pelvis_root.position = pelvis_root.position.lerp(Vector3.ZERO, b)
		pelvis_root.rotation = pelvis_root.rotation.lerp(Vector3.ZERO, b)
		position.y = lerpf(position.y, 0.0, b)
		position.z = lerpf(position.z, 0.0, b)
		rotation.x = lerpf(rotation.x, clampf(forward_lean, -0.10, 0.05), clampf(delta * 9.0, 0.0, 1.0))
		rotation.z = lerpf(rotation.z, clampf(turn_bank, -0.12, 0.12), clampf(delta * 10.0, 0.0, 1.0))
		if move_speed > 3.6:
			_play_native_anim("Run", 0.18)
		elif move_speed > 0.25:
			_play_native_anim("Walk", 0.18)
		else:
			_play_native_anim("Idle", 0.22)
		return
	elif _use_native_anim and _anim_player != null and _anim_player.is_playing():
		_anim_player.stop()
		_cur_native_anim = ""

	if is_swimming:
		if _can_use_motion_bank() and _motion_clips.has("drown"):
			_clear_hand_ik_if_needed()
			pelvis_root.position = pelvis_root.position.lerp(Vector3(0.0, -0.34, 0.0), clampf(delta * 8.0, 0.0, 1.0))
			pelvis_root.rotation = pelvis_root.rotation.lerp(Vector3.ZERO, clampf(delta * 10.0, 0.0, 1.0))
			position = position.lerp(Vector3.ZERO, clampf(delta * 10.0, 0.0, 1.0))
			rotation.x = lerpf(rotation.x, 0.0, clampf(delta * 10.0, 0.0, 1.0))
			rotation.z = lerpf(rotation.z, 0.0, clampf(delta * 10.0, 0.0, 1.0))
			var dr_dur: float = maxf(0.4, float(_motion_clips["drown"]["dur"]))
			var dr_ph: float = fposmod(_gesture_clock / dr_dur, 1.0)
			_motion_pose_t_mask = _sample_motion_into("drown", dr_ph, _motion_pose_q, _motion_pose_t)
			_apply_motion_pose_to_skeleton(delta)
			return
		_clear_motion_pose_if_needed()
		_apply_swimming_pose(delta, b, move_speed, is_aiming, aim_pitch, is_reloading, reload_progress, has_firearm)
		return

	if gesture_mode == "busted_arrest" and _can_use_motion_bank() and _motion_clips.has("arrest_gun"):
		_clear_hand_ik_if_needed()
		pelvis_root.position = pelvis_root.position.lerp(Vector3.ZERO, clampf(delta * 16.0, 0.0, 1.0))
		pelvis_root.rotation = pelvis_root.rotation.lerp(Vector3.ZERO, clampf(delta * 16.0, 0.0, 1.0))
		position = position.lerp(Vector3.ZERO, clampf(delta * 16.0, 0.0, 1.0))
		rotation.x = lerpf(rotation.x, 0.0, clampf(delta * 16.0, 0.0, 1.0))
		rotation.z = lerpf(rotation.z, 0.0, clampf(delta * 16.0, 0.0, 1.0))
		var ar_dur: float = maxf(0.4, float(_motion_clips["arrest_gun"]["dur"]))
		var ar_ph: float = clampf(_gesture_clock / ar_dur, 0.0, 1.0)
		_motion_pose_t_mask = _sample_motion_into("arrest_gun", ar_ph, _motion_pose_q, _motion_pose_t)
		_apply_motion_pose_to_skeleton(delta)
		return

	if gesture_mode in ["entering_car", "entering_bike"]:
		if _can_use_motion_bank():
			_clear_hand_ik_if_needed()
			pelvis_root.position = pelvis_root.position.lerp(Vector3.ZERO, clampf(delta * 18.0, 0.0, 1.0))
			pelvis_root.rotation = pelvis_root.rotation.lerp(Vector3.ZERO, clampf(delta * 18.0, 0.0, 1.0))
			position = position.lerp(Vector3.ZERO, clampf(delta * 16.0, 0.0, 1.0))
			rotation.x = lerpf(rotation.x, 0.0, clampf(delta * 16.0, 0.0, 1.0))
			rotation.z = lerpf(rotation.z, 0.0, clampf(delta * 16.0, 0.0, 1.0))
			var is_rhs: bool = (_veh_trans_side > 0.0)
			var v_clip: String = ""
			var v_ph: float = _veh_trans_progress
			if gesture_mode == "entering_bike":
				if _veh_trans_progress < 0.45:
					v_clip = "bike_pickup_r" if is_rhs else "bike_pickup_l"
					v_ph = clampf(_veh_trans_progress / 0.45, 0.0, 1.0)
				else:
					v_clip = "bike_pullup_r" if is_rhs else "bike_pullup_l"
					v_ph = clampf((_veh_trans_progress - 0.45) / 0.55, 0.0, 1.0)
			elif _veh_trans_clip_override != "" and _motion_clips.has(_veh_trans_clip_override):
				v_clip = _veh_trans_clip_override
				v_ph = _veh_trans_progress
			elif _veh_trans_is_jack:
				if _veh_trans_progress < 0.24:
					v_clip = String(PED_IFP_VEHICLE_CLIPS["open_rhs" if is_rhs else "open_lhs"])
					v_ph = clampf(_veh_trans_progress / 0.24, 0.0, 1.0)
				elif _veh_trans_progress < 0.68:
					var po_key: String = ("pullout_low_rhs" if is_rhs else "pullout_low_lhs") if _veh_is_low else ("pullout_std_rhs" if is_rhs else "pullout_std_lhs")
					v_clip = String(PED_IFP_VEHICLE_CLIPS[po_key])
					v_ph = clampf((_veh_trans_progress - 0.24) / 0.44, 0.0, 1.0)
				else:
					var gi_key: String = ("getin_low_rhs" if is_rhs else "getin_low_lhs") if _veh_is_low else ("getin_std_rhs" if is_rhs else "getin_std_lhs")
					v_clip = String(PED_IFP_VEHICLE_CLIPS[gi_key])
					v_ph = clampf((_veh_trans_progress - 0.68) / 0.32, 0.0, 1.0)
			elif _veh_is_convertible and not is_rhs:
				v_clip = String(PED_IFP_VEHICLE_CLIPS["jumpin_lhs"])
				v_ph = _veh_trans_progress
			else:
				if _veh_trans_progress < 0.38:
					v_clip = String(PED_IFP_VEHICLE_CLIPS["open_rhs" if is_rhs else "open_lhs"])
					v_ph = clampf(_veh_trans_progress / 0.38, 0.0, 1.0)
				else:
					var gi_key2: String = ("getin_low_rhs" if is_rhs else "getin_low_lhs") if _veh_is_low else ("getin_std_rhs" if is_rhs else "getin_std_lhs")
					v_clip = String(PED_IFP_VEHICLE_CLIPS[gi_key2])
					v_ph = clampf((_veh_trans_progress - 0.38) / 0.62, 0.0, 1.0)
			if _motion_clips.has(v_clip):
				_motion_pose_t_mask = _sample_motion_into(v_clip, v_ph, _motion_pose_q, _motion_pose_t)
				_apply_motion_pose_to_skeleton(delta)
				return
		_clear_motion_pose_if_needed()
		_apply_vehicle_enter_anim(gesture_mode, _veh_trans_progress, _veh_trans_side, b)
		return

	if _can_use_motion_bank() and _action_clip_id != "" and _motion_clips.has(_action_clip_id):
		pelvis_root.position = pelvis_root.position.lerp(Vector3.ZERO, clampf(delta * 20.0, 0.0, 1.0))
		pelvis_root.rotation = pelvis_root.rotation.lerp(Vector3.ZERO, clampf(delta * 20.0, 0.0, 1.0))
		position = position.lerp(Vector3.ZERO, clampf(delta * 18.0, 0.0, 1.0))
		rotation.x = lerpf(rotation.x, 0.0, clampf(delta * 18.0, 0.0, 1.0))
		rotation.z = lerpf(rotation.z, 0.0, clampf(delta * 18.0, 0.0, 1.0))
		_clear_hand_ik_if_needed()
		_motion_pose_t_mask = _sample_motion_into(_action_clip_id, _action_clip_phase, _motion_pose_q, _motion_pose_t)
		_apply_motion_pose_to_skeleton(delta)
		if _skel != null and _active_weapon_id != "" and _active_weapon_id != "fists" and _active_weapon_id != "brass_knuckle" and _active_weapon_id != "brass_knuckles":
			_skel.force_update_all_bone_transforms()
			_sync_weapon_mount_to_hand_bones(resolve_weapon_motion_group(_active_weapon_id))
		return

	if (_cover_mode != "" or in_cover) and not _is_airborne:
		_clear_motion_pose_if_needed()
		var eff_cover_early: String = _cover_mode if _cover_mode != "" else ("peek_over" if is_aiming else "hug_low")
		_apply_cover_pose(delta, b, eff_cover_early, _cover_peek_side, move_speed, is_aiming, aim_pitch, is_reloading, reload_progress, has_firearm)
		return
	_cover_peek_blend = move_toward(_cover_peek_blend, 0.0, delta * 8.0)

	if _can_use_motion_bank() and not _is_parachuting:
		_apply_keyframe_locomotion_and_jump(
			delta,
			b,
			move_speed,
			is_aiming,
			aim_pitch,
			turn_bank,
			gesture_mode,
			is_crouching,
			is_reloading,
			reload_progress,
			has_firearm,
			has_melee_prop
		)
		return

	if _is_airborne and not is_swimming:
		_clear_motion_pose_if_needed()
		_apply_airborne_pose(delta, b, move_speed, is_aiming, aim_pitch, is_reloading, reload_progress, has_firearm)
		return
	_air_time = 0.0

	position.z = lerpf(position.z, 0.0, clampf(delta * 12.0, 0.0, 1.0))
	pelvis_root.rotation = pelvis_root.rotation.lerp(Vector3.ZERO, clampf(delta * 10.0, 0.0, 1.0))

	var crouch_active: bool = is_crouching or (in_cover and not is_aiming) or gesture_mode == "cower"
	var brawler_guard: bool = (not has_firearm and not has_melee_prop and gesture_mode == "melee_guard") or (not has_firearm and (_active_weapon_id == "fists" or _active_weapon_id == "brass_knuckle") and _melee_guard_timer > 0.0 and gesture_mode == "")
	if _melee_guard_timer > 0.0:
		_melee_guard_timer = maxf(0.0, _melee_guard_timer - delta)
	_melee_guard_blend = move_toward(_melee_guard_blend, 1.0 if brawler_guard else 0.0, delta * (10.0 if brawler_guard else 5.5))

	var speed_norm: float = clampf(move_speed / 6.2, 0.0, 1.30)
	var target_loco: float = clampf((move_speed - 0.08) / 0.45, 0.0, 1.0)
	_loco_weight = lerpf(_loco_weight, target_loco, clampf(delta * (11.0 if target_loco > _loco_weight else 8.5), 0.0, 1.0))

	# 三档真实步态权重：休闲漫步 (Walk 0.3~2.5m/s) -> 健步跑 (Jog 2.5~4.8m/s) -> 全力冲刺 (Sprint 4.8+m/s)
	var jog_w: float = clampf((move_speed - 2.2) / 2.2, 0.0, 1.0)
	var sprint_w: float = clampf((move_speed - 4.6) / 2.1, 0.0, 1.0)
	if move_speed > 0.08:
		var cycle_rate: float = lerpf(3.2 + move_speed * 2.15, 4.4 + move_speed * 1.48, jog_w)
		_anim_phase = fposmod(_anim_phase + delta * cycle_rate, TAU)

	var l_sin: float = sin(_anim_phase)
	var r_sin: float = -l_sin
	var l_cos: float = cos(_anim_phase)
	var r_cos: float = -l_cos
	var l_lift: float = maxf(0.0, l_cos)
	var r_lift: float = maxf(0.0, r_cos)
	var idle_breath: float = sin(_gesture_clock * 1.95)
	var idle_shift: float = sin(_gesture_clock * 0.52)

	var is_two_hand_long: bool = has_firearm and _active_weapon_id in ["carbine", "ruger", "m60", "flamethrower", "sniper", "laserscope", "shotgun", "chromegun", "stubby", "rpg", "minigun"]
	var combat_stance_w: float = maxf(_aim_blend, 0.34 if (is_two_hand_long and gesture_mode == "") else 0.0)
	var stand_combat_w: float = maxf(_aim_blend, _melee_guard_blend) * (1.0 - _loco_weight)
	var is_idle_f: float = 1.0 - _loco_weight

	# 步幅与膝盖/脚踝自然耦合（含落地缓震、摆腿高抬、脚跟落地背屈 & 蹬地跖屈）
	var stride_base: float = lerpf(24.0, 36.0, jog_w) + sprint_w * 11.0
	if crouch_active:
		stride_base = 19.0
	elif is_aiming:
		stride_base = minf(stride_base, 23.0)
	elif _is_female_rig and jog_w < 0.35:
		stride_base *= 0.90
	var stride_amp: float = stride_base * _loco_weight

	var base_hip_flex: float = -46.0 if crouch_active else (-6.0 * stand_combat_w)
	var base_knee_flex: float = 76.0 if crouch_active else (14.0 * stand_combat_w + 3.0 * is_idle_f)

	# 实战站立射击/格斗时自然前后错脚、稳固下盘；日常待机微重心偏移
	var l_stance_hip: float = -10.0 * stand_combat_w - 2.0 * is_idle_f * (1.0 - stand_combat_w)
	var r_stance_hip: float = 11.0 * stand_combat_w + 2.5 * is_idle_f * (1.0 - stand_combat_w)
	var stance_abduct: float = (5.5 if _active_weapon_id in ["minigun", "rpg"] else 3.2) * stand_combat_w + (0.8 if _is_female_rig else 2.0) * is_idle_f
	# 脚掌微外八/内收避免走路磨膝
	var hip_sway_x: float = (-l_sin * (0.022 if _is_female_rig else 0.012) * (1.0 - sprint_w * 0.5)) * _loco_weight
	var idle_hip_x: float = idle_shift * (0.014 if _is_female_rig else 0.008) * is_idle_f * (1.0 - stand_combat_w)

	# 落地冲击缓冲包络（起跳落地轻微屈膝 -> 高空重落地深蹲单手撑地缓冲）
	var land_env: float = 0.0
	if _landing_timer > 0.0 and _landing_dur > 0.01:
		var lp: float = clampf(1.0 - (_landing_timer / _landing_dur), 0.0, 1.0)
		if lp < 0.24:
			land_env = sin((lp / 0.24) * PI * 0.5)
		else:
			var lr: float = clampf((lp - 0.24) / 0.76, 0.0, 1.0)
			land_env = 1.0 - lr * lr * (3.0 - 2.0 * lr)

	# 刚下车时的顺滑低头直身过渡包络（离开车门框时从微弯腰自然站直）
	var exit_env: float = 0.0
	if _exit_trans_timer > 0.0 and _exit_trans_dur > 0.01:
		var ep: float = clampf(_exit_trans_timer / _exit_trans_dur, 0.0, 1.0)
		exit_env = ep * ep * (3.0 - 2.0 * ep)

	# 方向性 + 分部位受击硬直包络（瞬间猛颤 -> 肌肉发力回稳，告别缓慢正弦）
	var flinch_w: float = 0.0
	if _hit_flinch_timer > 0.0 and _hit_flinch_dur > 0.01:
		var fp: float = clampf(1.0 - (_hit_flinch_timer / _hit_flinch_dur), 0.0, 1.0)
		if fp < 0.20:
			flinch_w = pow(fp / 0.20, 0.55)
		else:
			flinch_w = pow(clampf(1.0 - (fp - 0.20) / 0.80, 0.0, 1.0), 1.80)
	var flinch_pitch: float = -_hit_flinch_local.z * 28.0 * flinch_w
	var flinch_roll: float = _hit_flinch_local.x * 22.0 * flinch_w
	var flinch_yaw: float = _hit_flinch_local.x * 26.0 * flinch_w
	var flinch_knee_buckle: float = 0.0
	var flinch_pelvis_drop: float = 0.0
	var flinch_head_extra: float = 0.0
	if flinch_w > 0.02:
		if _hit_flinch_zone == "head":
			flinch_head_extra = -30.0 * flinch_w * _hit_flinch_strength
			flinch_yaw += (24.0 if _hit_flinch_local.x >= 0.0 else -24.0) * flinch_w
		elif _hit_flinch_zone == "legs":
			flinch_knee_buckle = 54.0 * flinch_w * _hit_flinch_strength
			flinch_pelvis_drop = -0.075 * flinch_w * _hit_flinch_strength
			flinch_pitch += 16.0 * flinch_w
		elif _hit_flinch_zone == "gut":
			flinch_pitch = 26.0 * flinch_w * minf(1.25, _hit_flinch_strength)
			flinch_knee_buckle = 26.0 * flinch_w
			flinch_pelvis_drop = -0.045 * flinch_w
		elif _hit_flinch_zone == "melee":
			if _hit_flinch_local.z >= -0.10:
				flinch_pitch = -22.0 * flinch_w * minf(1.25, _hit_flinch_strength)
				flinch_head_extra = -16.0 * flinch_w
			else:
				flinch_pitch = 22.0 * flinch_w * minf(1.25, _hit_flinch_strength)
			flinch_knee_buckle = 18.0 * flinch_w
			flinch_pelvis_drop = -0.03 * flinch_w
		elif _hit_flinch_zone == "torso":
			flinch_pitch += (-14.0 if _hit_flinch_local.z >= 0.0 else 18.0) * flinch_w * minf(1.2, _hit_flinch_strength)
			flinch_knee_buckle = 18.0 * flinch_w
			flinch_pelvis_drop = -0.03 * flinch_w
		elif _hit_flinch_zone == "left":
			flinch_yaw -= 28.0 * flinch_w
		elif _hit_flinch_zone == "right":
			flinch_yaw += 28.0 * flinch_w

	var land_hip_flex: float = -land_env * lerpf(24.0, 68.0, _landing_strength)
	var land_knee_flex: float = land_env * lerpf(44.0, 110.0, _landing_strength)
	var exit_hip_flex: float = -exit_env * (18.0 if _exit_is_bike else 32.0)
	var exit_knee_flex: float = exit_env * (26.0 if _exit_is_bike else 54.0)
	var exit_bike_abduct: float = exit_env * 34.0 if _exit_is_bike else 0.0

	var l_hip_pitch: float = base_hip_flex + l_stance_hip - l_sin * stride_amp + land_hip_flex + exit_hip_flex - flinch_knee_buckle * 0.52
	var r_hip_pitch: float = base_hip_flex + r_stance_hip - r_sin * stride_amp * (1.0 - _limp_factor * 0.45) + land_hip_flex + exit_hip_flex - flinch_knee_buckle * 0.25
	_set_bone_model_euler("LeftUpLeg", Vector3(l_hip_pitch, 0.0, -stance_abduct - (exit_bike_abduct if _exit_side > 0.0 else 0.0)), b)
	_set_bone_model_euler("RightUpLeg", Vector3(r_hip_pitch, 0.0, stance_abduct + (exit_bike_abduct if _exit_side < 0.0 else 0.0)), b)

	var knee_swing_peak: float = (28.0 if crouch_active else (lerpf(56.0, 88.0, jog_w) + sprint_w * 20.0)) * _loco_weight
	var stance_base_flex: float = (0.0 if crouch_active else lerpf(16.0, 22.0, jog_w)) * _loco_weight
	var l_stance_cushion: float = stance_base_flex + maxf(0.0, l_sin) * (10.0 + jog_w * 14.0) * _loco_weight
	var r_stance_cushion: float = stance_base_flex + maxf(0.0, r_sin) * (10.0 + jog_w * 14.0) * _loco_weight
	var l_knee_deg: float = base_knee_flex + pow(l_lift, 0.82) * knee_swing_peak + maxf(0.0, -l_sin) * knee_swing_peak * 0.28 + l_stance_cushion + land_knee_flex + exit_knee_flex + flinch_knee_buckle
	var r_knee_deg: float = base_knee_flex + pow(r_lift, 0.82) * knee_swing_peak + maxf(0.0, -r_sin) * knee_swing_peak * 0.28 + r_stance_cushion + land_knee_flex + exit_knee_flex + flinch_knee_buckle * 0.45 + _limp_factor * 14.0
	_set_bone_model_euler("LeftLeg", Vector3(l_knee_deg, 0.0, 0.0), b)
	_set_bone_model_euler("RightLeg", Vector3(r_knee_deg, 0.0, 0.0), b)

	# 真实脚跟落地 (背屈 -) -> 蹬地离地 (跖屈 +) 踝关节滚动
	var l_ankle: float = (-maxf(0.0, l_sin) * 11.0 + maxf(0.0, -l_sin) * (16.0 + jog_w * 10.0) - l_lift * 6.0) * _loco_weight - land_env * 14.0
	var r_ankle: float = (-maxf(0.0, r_sin) * 11.0 + maxf(0.0, -r_sin) * (16.0 + jog_w * 10.0) - r_lift * 6.0) * _loco_weight - land_env * 14.0
	_set_bone_model_euler("LeftFoot", Vector3(l_ankle, 0.0, 0.0), b)
	_set_bone_model_euler("RightFoot", Vector3(r_ankle, 0.0, 0.0), b)

	# 重心垂直起伏与精确屈膝贴地下沉（严格按大腿+小腿余弦几何计算，保证任何深蹲/落地/下车/受击时鞋底严丝合缝贴地，绝不陷脚！）
	var bounce_amp: float = (0.020 + jog_w * 0.024 + sprint_w * 0.012) * _loco_weight * (0.45 if is_aiming else 1.0)
	var walk_bob_y: float = -absf(cos(_anim_phase)) * bounce_amp + bounce_amp * 0.45 - 0.018 * _loco_weight
	var limp_dip: float = -maxf(0.0, r_sin) * 0.055 * _limp_factor * _loco_weight
	var stance_hip_a: float = clampf(-minf(land_hip_flex + exit_hip_flex, 0.0), 0.0, 82.0)
	var stance_kn_a: float = clampf(land_knee_flex + exit_knee_flex, 0.0, 120.0)
	var geom_drop: float = -(0.43 * (1.0 - cos(deg_to_rad(stance_hip_a))) + 0.43 * (1.0 - cos(deg_to_rad(maxf(0.0, stance_kn_a - stance_hip_a)))))
	var target_pelvis_y: float = (-0.20 if crouch_active else (-0.045 * stand_combat_w)) + walk_bob_y + limp_dip + geom_drop + flinch_pelvis_drop
	pelvis_root.position.y = lerpf(pelvis_root.position.y, target_pelvis_y, clampf(delta * 16.0, 0.0, 1.0))
	pelvis_root.position.x = lerpf(pelvis_root.position.x, hip_sway_x + idle_hip_x, clampf(delta * 10.0, 0.0, 1.0))
	pelvis_root.position.z = lerpf(pelvis_root.position.z, 0.0, clampf(delta * 12.0, 0.0, 1.0))
	position.y = lerpf(position.y, 0.0, clampf(delta * 12.0, 0.0, 1.0))

	var recoil_torso_back: float = -_recoil_kick * (5.8 if _active_weapon_id in ["shotgun", "rpg"] else 4.2)

	# 骨盆与胸廓反向扭转（自然步态核心：女性略优雅摆胯，奔跑/冲刺增强胸廓对扭）
	var hip_twist_amp: float = (7.2 if _is_female_rig else 4.8) * (1.0 + jog_w * 0.45) * _loco_weight
	var hip_drop_amp: float = (4.0 if _is_female_rig else 2.2) * (1.0 - sprint_w * 0.35) * _loco_weight
	var hips_yaw: float = lerpf(-l_sin * hip_twist_amp, -10.0, stand_combat_w * 0.85) + flinch_yaw * 0.25
	var hips_roll: float = l_sin * hip_drop_amp + idle_shift * (2.0 if _is_female_rig else 1.1) * is_idle_f * (1.0 - stand_combat_w) + maxf(0.0, r_sin) * 6.0 * _limp_factor

	# 在 _skel 空间（绕 Y 旋转 180°）中，负 yaw 把左肩推前、右肩后撤，形成标准韦弗/步枪射击与拳击侧身站姿
	var stance_yaw: float = -24.0 if _active_weapon_id in ["carbine", "shotgun"] else (-18.0 if _active_weapon_id == "pistol" else (-10.0 if _active_weapon_id == "minigun" else -16.0))
	var counter_yaw: float = l_sin * (7.5 + jog_w * 5.0 + sprint_w * 4.0) * _loco_weight
	var base_spine_yaw: float = -24.0 if (in_cover and not is_aiming) else counter_yaw
	var spine_yaw: float = lerpf(base_spine_yaw, stance_yaw, combat_stance_w) + flinch_yaw
	if _melee_guard_blend > 0.05 and not has_firearm and not has_katana:
		spine_yaw = lerpf(spine_yaw, -22.0, _melee_guard_blend)

	var loco_lean: float = (lerpf(2.5, 9.5, jog_w) + sprint_w * 6.5) * _loco_weight
	var gun_lean: float = (-6.0 if _active_weapon_id == "minigun" else (6.5 if _active_weapon_id in ["carbine", "shotgun"] else 4.5)) * _aim_blend
	var land_lean: float = land_env * lerpf(12.0, 34.0, _landing_strength)
	var exit_lean: float = exit_env * (10.0 if _exit_is_bike else 28.0)
	var spine_pitch: float = (16.0 if crouch_active else (loco_lean + idle_breath * 0.9)) + gun_lean + _melee_guard_blend * 7.5 + flinch_pitch + recoil_torso_back + land_lean + exit_lean
	var spine_roll: float = -hips_roll * 0.45 + flinch_roll - exit_env * _exit_side * 10.0
	_set_bone_model_euler("Hips", Vector3(2.0 * _loco_weight + land_env * 8.0, hips_yaw, hips_roll), b)
	_set_bone_model_euler("Spine", Vector3(spine_pitch * 0.40, spine_yaw * 0.34, spine_roll * 0.40), b)
	_set_bone_model_euler("Spine1", Vector3(spine_pitch * 0.36 + idle_breath * 0.65, spine_yaw * 0.34, spine_roll * 0.35), b)
	_set_bone_model_euler("Spine2", Vector3(spine_pitch * 0.24, spine_yaw * 0.32, spine_roll * 0.25), b)
	_set_bone_model_euler("LeftShoulder", Vector3(0.0, 0.0, -_shoulder_drop_deg), b)
	_set_bone_model_euler("RightShoulder", Vector3(0.0, 0.0, _shoulder_drop_deg), b)

	rotation.z = lerpf(rotation.z, clampf(turn_bank, -0.15, 0.15), clampf(delta * 10.0, 0.0, 1.0))
	rotation.x = lerpf(rotation.x, clampf(forward_lean, -0.11, 0.05), clampf(delta * 9.0, 0.0, 1.0))

	if _melee_swing > 0.0:
		_melee_swing = maxf(0.0, _melee_swing - delta / maxf(0.24, _melee_duration))

	var use_firearm_ik_now: bool = has_firearm and gesture_mode == "" and _melee_swing <= 0.0
	if use_firearm_ik_now:
		var pitch_deg: float = rad_to_deg(aim_pitch)
		var arm_sw_f: float = (lerpf(20.0, 38.0, jog_w) + sprint_w * 14.0) * _loco_weight
		var idle_sway_f: float = idle_breath * 1.4
		_set_bone_model_euler("LeftShoulder", Vector3(0.0, 0.0, -_shoulder_drop_deg), b)
		_set_bone_model_euler("LeftArm", Vector3(-r_sin * arm_sw_f + 3.0 + idle_sway_f - jog_w * 6.0 * _loco_weight, 2.0 * is_idle_f, -_arm_relax_deg + 2.8 * _loco_weight), b)
		var l_el_gun: float = lerpf(18.0, 76.0, jog_w) + sprint_w * 24.0 + maxf(0.0, -r_sin) * 18.0 * _loco_weight
		_set_elbow_bend("Left", l_el_gun, b, lerpf(8.0, 20.0, jog_w))
		var cheek_roll: float = (6.5 if _active_weapon_id in ["carbine", "ruger", "shotgun", "chromegun", "sniper", "laserscope"] else 1.5) * _aim_blend
		var head_yaw_comp: float = lerpf(sin(_gesture_clock * 0.55) * 4.5 - spine_yaw * 0.45, -stance_yaw * 0.88, _aim_blend)
		var head_pitch_comp: float = lerpf(-loco_lean * 0.45 - idle_breath * 1.0, -pitch_deg * 0.42 - _recoil_kick * 3.8, _aim_blend) + flinch_pitch * 0.65
		_set_bone_model_euler("Head", Vector3(head_pitch_comp, head_yaw_comp, cheek_roll - flinch_roll * 0.45), b)
		_apply_firearm_ik(delta, _aim_blend, aim_pitch, move_speed, is_reloading, reload_progress, false, false)
	elif _melee_swing > 0.0:
		var mp: float = clampf(1.0 - _melee_swing, 0.0, 1.0)
		_apply_melee_attack_pose(mp, _melee_combo_idx, _melee_style, b)
	elif brawler_guard:
		_set_bone_model_euler("Head", Vector3(-4.0 + flinch_pitch * 0.5, 18.0, -flinch_roll * 0.4), b)
		_apply_boxing_guard_ik(_melee_guard_blend, move_speed)
	elif has_melee_prop and _active_weapon_id != "brass_knuckle" and gesture_mode in ["", "melee_guard"]:
		_set_bone_model_euler("Head", Vector3(-loco_lean * 0.40 + flinch_pitch * 0.5, -spine_yaw * 0.45, -flinch_roll * 0.4), b)
		_apply_melee_carry_pose(move_speed, l_sin, r_sin, jog_w, sprint_w, b)
	elif gesture_mode == "cower":
		_clear_hand_ik_if_needed()
		var cw: float = sin(_gesture_clock * 11.0) * 2.5
		_set_bone_model_euler("Spine", Vector3(26.0, 0.0, 0.0), b)
		_set_bone_model_euler("Spine1", Vector3(20.0, 0.0, 0.0), b)
		_set_bone_model_euler("LeftArm", Vector3(-118.0 - cw, 20.0, -_arm_relax_deg + 24.0), b)
		_set_bone_model_euler("RightArm", Vector3(-118.0 + cw, -20.0, _arm_relax_deg - 24.0), b)
		_set_elbow_bend("Left", 112.0, b, 12.0)
		_set_elbow_bend("Right", 112.0, b, 12.0)
		_set_bone_model_euler("Head", Vector3(24.0, cw * 1.4, 0.0), b)
	elif gesture_mode == "panic_flee":
		_clear_hand_ik_if_needed()
		var pf_l: float = sin(_anim_phase * 1.15) * 22.0
		var pf_r: float = -pf_l
		var glance: float = sin(_gesture_clock * 2.4)
		var look_back: float = (46.0 * signf(glance)) if absf(glance) > 0.72 else (glance * 10.0)
		_set_bone_model_euler("LeftArm", Vector3(-92.0 + pf_l, -14.0, -_arm_relax_deg + 22.0), b)
		_set_bone_model_euler("RightArm", Vector3(-92.0 + pf_r, 14.0, _arm_relax_deg - 22.0), b)
		_set_elbow_bend("Left", 86.0 + maxf(0.0, -pf_l) * 0.5, b, 8.0)
		_set_elbow_bend("Right", 86.0 + maxf(0.0, -pf_r) * 0.5, b, 8.0)
		_set_bone_model_euler("Head", Vector3(-6.0 + flinch_pitch * 0.4, look_back, 0.0), b)
	elif gesture_mode == "hands_up":
		_clear_hand_ik_if_needed()
		var tr: float = sin(_gesture_clock * 14.0) * 3.0
		_set_bone_model_euler("LeftArm", Vector3(-136.0 - tr, -14.0, -_arm_relax_deg + 26.0), b)
		_set_bone_model_euler("RightArm", Vector3(-136.0 + tr, 14.0, _arm_relax_deg - 26.0), b)
		_set_elbow_bend("Left", 48.0, b, 0.0)
		_set_elbow_bend("Right", 48.0, b, 0.0)
		_set_bone_model_euler("Head", Vector3(8.0, 0.0, 0.0), b)
	elif gesture_mode == "club_dance":
		_clear_hand_ik_if_needed()
		var beat_a: float = sin(_gesture_clock * 6.2)
		var beat_b: float = cos(_gesture_clock * 6.2)
		var half_b: float = sin(_gesture_clock * 3.1)
		_set_bone_model_euler("Spine", Vector3(beat_b * 6.5, half_b * 12.0, beat_a * 7.5), b)
		_set_bone_model_euler("LeftArm", Vector3(-92.0 - beat_a * 28.0, -16.0, -_arm_relax_deg + 22.0), b)
		_set_bone_model_euler("RightArm", Vector3(-92.0 + beat_a * 28.0, 16.0, _arm_relax_deg - 22.0), b)
		_set_elbow_bend("Left", 68.0 + beat_b * 22.0, b, 12.0)
		_set_elbow_bend("Right", 68.0 - beat_b * 22.0, b, 12.0)
		_set_bone_model_euler("Head", Vector3(absf(beat_a) * 8.0 - 3.0, half_b * 10.0, beat_a * 4.0), b)
	elif gesture_mode == "entering_car":
		_clear_hand_ik_if_needed()
		_set_bone_model_euler("LeftArm", Vector3(-68.0, 14.0, -_arm_relax_deg + 8.0), b)
		_set_bone_model_euler("RightArm", Vector3(-24.0, -8.0, _arm_relax_deg), b)
		_set_elbow_bend("Left", 34.0, b, 10.0)
		_set_elbow_bend("Right", 20.0, b, 8.0)
		_set_bone_model_euler("Head", Vector3(6.0, 0.0, 0.0), b)
	elif gesture_mode == "call_police":
		_clear_hand_ik_if_needed()
		var pw: float = sin(_gesture_clock * 5.2) * 10.0
		_set_bone_model_euler("RightArm", Vector3(-76.0, 22.0, _arm_relax_deg - 14.0), b)
		_set_elbow_bend("Right", 104.0, b, 16.0)
		_set_bone_model_euler("LeftArm", Vector3(-42.0 - pw, -8.0, -_arm_relax_deg + 10.0), b)
		_set_elbow_bend("Left", 40.0, b, 8.0)
		_set_bone_model_euler("Head", Vector3(sin(_gesture_clock * 3.4) * 4.0, -8.0, 0.0), b)
	elif gesture_mode == "argue" and move_speed < 0.85:
		_clear_hand_ik_if_needed()
		var ba: float = sin(_gesture_clock * 6.8)
		var bb: float = cos(_gesture_clock * 5.4)
		_set_bone_model_euler("LeftArm", Vector3(-54.0 - ba * 20.0, -10.0, -_arm_relax_deg + 14.0), b)
		_set_bone_model_euler("RightArm", Vector3(-56.0 + ba * 22.0, 10.0, _arm_relax_deg - 14.0), b)
		_set_elbow_bend("Left", 62.0 + maxf(0.0, -ba) * 24.0, b, 14.0)
		_set_elbow_bend("Right", 62.0 + maxf(0.0, ba) * 24.0, b, 14.0)
		_set_bone_model_euler("Head", Vector3(4.0, bb * 8.0, 0.0), b)
	else:
		# 高空重落地瞬间单手撑地缓冲姿态
		if _landing_strength > 0.62 and land_env > 0.22 and _skel != null:
			_skel.force_update_all_bone_transforms()
			_solve_arm_ik("Right", to_global(Vector3(0.26, 0.14, -0.34)), Vector3(0.42, 0.08, 0.14), Vector3(0.0, -1.0, 0.0))
			_solve_arm_ik("Left", to_global(Vector3(-0.44, 0.72, 0.06)), Vector3(-0.48, -0.06, 0.18), Vector3(0.4, -0.8, 0.0))
			_apply_grip_fingers(true, true, 0.15)
			_using_gun_ik = true
			_set_bone_model_euler("Head", Vector3(14.0 * land_env, 0.0, 0.0), b)
		else:
			_clear_hand_ik_if_needed()
			# 自然放松的街头步态与站姿：按男女骨架精确保持体侧间隙，摆臂由慢走到冲刺平滑过渡
			var arm_sw_amp: float = (lerpf(21.0, 40.0, jog_w) + sprint_w * 16.0) * _loco_weight
			if _is_female_rig and jog_w < 0.35:
				arm_sw_amp *= 0.84
			var idle_sway: float = idle_breath * 1.4 * is_idle_f
			# 摆臂时略微外展 clearance，保证手腕始终远离大腿与裤袋
			var swing_clearance: float = 2.8 * _loco_weight + jog_w * 3.5 + sprint_w * 2.5 + land_env * 16.0 + exit_env * 10.0
			var flinch_arm_l: float = 0.0
			var flinch_arm_r: float = 0.0
			var flinch_arm_el: float = 0.0
			var flinch_arm_ab: float = 0.0
			if flinch_w > 0.05:
				if _hit_flinch_zone == "head":
					# 爆头/重击面门：双手条件反射抬起护脸
					flinch_arm_l = -84.0 * flinch_w
					flinch_arm_r = -78.0 * flinch_w
					flinch_arm_el = 76.0 * flinch_w
					flinch_arm_ab = 12.0 * flinch_w
				elif _hit_flinch_zone in ["melee", "torso"]:
					# 中腹/中胸受击：双臂反射性内收护肋护腹
					flinch_arm_l = -48.0 * flinch_w
					flinch_arm_r = -54.0 * flinch_w
					flinch_arm_el = 62.0 * flinch_w
					flinch_arm_ab = 8.0 * flinch_w
				else:
					# 侧肩/腿部受击：双臂微张维持平衡
					flinch_arm_l = -26.0 * flinch_w
					flinch_arm_r = -26.0 * flinch_w
					flinch_arm_el = 34.0 * flinch_w
					flinch_arm_ab = 22.0 * flinch_w
			var l_arm_pitch: float = -r_sin * arm_sw_amp + (3.0 if _is_female_rig else 4.0) * is_idle_f + idle_sway - jog_w * 6.0 * _loco_weight - land_env * 18.0 - exit_env * 28.0 + flinch_arm_l
			var r_arm_pitch: float = -l_sin * arm_sw_amp + (4.0 if _is_female_rig else 5.0) * is_idle_f - idle_sway - jog_w * 6.0 * _loco_weight - land_env * 18.0 - exit_env * 20.0 + flinch_arm_r
			# 向前摆臂时轻微向中线收拢，向后摆时微微展开（真实真人步态弧线）
			var l_arm_yaw: float = 2.0 * is_idle_f + (-r_sin * 5.0 - 2.0) * _loco_weight + (16.0 * flinch_w if _hit_flinch_zone in ["head", "melee", "torso"] else 0.0)
			var r_arm_yaw: float = -2.0 * is_idle_f + (l_sin * 5.0 + 2.0) * _loco_weight - (16.0 * flinch_w if _hit_flinch_zone in ["head", "melee", "torso"] else 0.0)
			_set_bone_model_euler("LeftArm", Vector3(l_arm_pitch, l_arm_yaw, -_arm_relax_deg + swing_clearance + flinch_arm_ab), b)
			_set_bone_model_euler("RightArm", Vector3(r_arm_pitch, r_arm_yaw, _arm_relax_deg - swing_clearance - flinch_arm_ab), b)

			# 真实解剖轴弯肘：待机 16°~19° 微曲 -> 漫步 20°~34° -> 健跑 62°~82° -> 冲刺 88°~104°！
			var idle_el: float = 19.0 if _is_female_rig else 15.0
			var walk_el: float = lerpf(idle_el, 26.0, _loco_weight) + jog_w * 56.0 + sprint_w * 22.0 + land_env * 22.0 + exit_env * 26.0 + flinch_arm_el
			var l_el_target: float = walk_el + maxf(0.0, -r_sin) * (14.0 + jog_w * 16.0) * _loco_weight
			var r_el_target: float = walk_el + 1.5 * is_idle_f + maxf(0.0, -l_sin) * (14.0 + jog_w * 16.0) * _loco_weight
			_set_elbow_bend("Left", l_el_target, b, lerpf(6.0, 22.0, jog_w))
			_set_elbow_bend("Right", r_el_target, b, lerpf(6.0, 22.0, jog_w))

			var fist_curl: float = lerpf(0.28, 0.78, clampf(jog_w * 0.7 + sprint_w * 0.5 + flinch_w * 0.4, 0.0, 1.0))
			_apply_grip_fingers(true, true, fist_curl)
			var head_yaw: float = sin(_gesture_clock * 0.55) * 4.5 * is_idle_f - spine_yaw * 0.52 - flinch_yaw * 0.35
			var head_pitch: float = -loco_lean * 0.55 - idle_breath * 0.9 + flinch_pitch * 0.65 + flinch_head_extra + land_env * 10.0 + exit_env * 12.0
			_set_bone_model_euler("Head", Vector3(head_pitch, head_yaw, -flinch_roll * 0.45), b)


func get_muzzle_global_pos() -> Vector3:
	if muzzle_marker != null and is_instance_valid(muzzle_marker):
		return muzzle_marker.global_position
	return global_position + Vector3(0.0, 1.38, 0.0)


func _mat(col: Color, rough: float, metal: float = 0.05) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m


func _box(parent: Node3D, pos: Vector3, sz: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _cyl(parent: Node3D, pos: Vector3, top_r: float, bot_r: float, length: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = length
	cm.radial_segments = 14
	mi.mesh = cm
	mi.rotation_degrees.x = -90.0
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _apply_keyframe_locomotion_and_jump(
	delta: float,
	b: float,
	move_speed: float,
	is_aiming: bool,
	aim_pitch: float,
	turn_bank: float,
	gesture_mode: String,
	is_crouching: bool,
	is_reloading: bool,
	reload_progress: float,
	has_firearm: bool,
	has_melee_prop: bool
) -> void:
	pelvis_root.position = pelvis_root.position.lerp(Vector3.ZERO, clampf(delta * 18.0, 0.0, 1.0))
	pelvis_root.rotation = pelvis_root.rotation.lerp(Vector3.ZERO, clampf(delta * 16.0, 0.0, 1.0))
	position = position.lerp(Vector3.ZERO, clampf(delta * 16.0, 0.0, 1.0))
	rotation.x = lerpf(rotation.x, 0.0, clampf(delta * 14.0, 0.0, 1.0))
	rotation.z = lerpf(rotation.z, clampf(turn_bank, -0.14, 0.14), clampf(delta * 10.0, 0.0, 1.0))

	if _melee_guard_timer > 0.0:
		_melee_guard_timer = maxf(0.0, _melee_guard_timer - delta)
	var brawler_guard: bool = (not has_firearm and not has_melee_prop and gesture_mode == "melee_guard") or (not has_firearm and (_active_weapon_id in ["fists", "brass_knuckle", "brass_knuckles"]) and _melee_guard_timer > 0.0 and gesture_mode == "")
	_melee_guard_blend = move_toward(_melee_guard_blend, 1.0 if brawler_guard else 0.0, delta * (10.0 if brawler_guard else 5.5))

	var is_player_ctrl: bool = _ctrl_loco_active
	var w_group: String = _ctrl_weapon_group if is_player_ctrl else resolve_weapon_motion_group(_active_weapon_id)
	var mr: float = _ctrl_move_ratio
	var sw: float = _ctrl_sprint_weight
	var exhausted: bool = _ctrl_exhausted if is_player_ctrl else false
	var strafe_v: Vector2 = _ctrl_strafe_local if is_player_ctrl else Vector2(0.0, 1.0)
	var j_stage: String = _ctrl_jump_stage
	var j_prog: float = _ctrl_jump_progress
	var trans_clip: String = _ctrl_transient_clip
	var trans_prog: float = _ctrl_transient_progress

	if not is_player_ctrl:
		var target_mr: float = 0.0
		if move_speed >= 0.10:
			if move_speed < 2.20:
				target_mr = clampf(move_speed / 1.65, 0.30, 1.0)
			elif move_speed < 4.75:
				target_mr = 1.0 + clampf((move_speed - 2.20) / 2.55, 0.0, 1.0)
			else:
				target_mr = 2.0
		var prev_mr: float = _auto_move_ratio
		_auto_move_ratio = move_toward(_auto_move_ratio, target_mr, delta * 7.0)
		var target_sw: float = clampf((move_speed - 5.8) / 2.2, 0.0, 1.0)
		if gesture_mode == "panic_flee" and move_speed > 3.5:
			target_sw = 1.0
		_auto_sprint_w = move_toward(_auto_sprint_w, target_sw, delta * 2.4)
		if _auto_transient_timer > 0.0:
			_auto_transient_timer = maxf(0.0, _auto_transient_timer - delta)
			if _auto_transient_timer <= 0.0:
				_auto_transient_clip = ""
		if prev_mr < 0.08 and target_mr >= 0.35:
			_auto_transient_clip = "walk_start_armed" if w_group == "two_armed_gun" else ("walk_start_heavy" if w_group == "heavy" else ("walk_start_saw" if w_group == "chainsaw" else "walk_start"))
			_auto_transient_dur = 0.26
			_auto_transient_timer = _auto_transient_dur
		elif _auto_was_fast and target_mr < 0.10:
			_auto_transient_clip = "run_stop_left" if _loco_cycle_phase < 0.5 else "run_stop_right"
			_auto_transient_dur = 0.58
			_auto_transient_timer = _auto_transient_dur
		elif target_mr > 0.35 and _auto_transient_clip.begins_with("run_stop"):
			_auto_transient_clip = ""
			_auto_transient_timer = 0.0
		_auto_was_fast = (_auto_move_ratio > 1.65 and move_speed > 4.2)
		mr = _auto_move_ratio
		sw = _auto_sprint_w
		trans_clip = _auto_transient_clip
		trans_prog = clampf(1.0 - (_auto_transient_timer / maxf(0.05, _auto_transient_dur)), 0.0, 1.0) if _auto_transient_clip != "" else 0.0
		if _is_airborne:
			_air_time += delta
			j_stage = "fall" if (_air_time > 0.58 and _air_vert_vel < -5.2) else "glide"
			j_prog = clampf(_air_time / 0.60, 0.0, 1.0)
		else:
			_air_time = 0.0
			if _landing_timer > 0.0 and _landing_dur > 0.01:
				j_stage = "fall_land" if _landing_strength > 0.62 else "land"
				j_prog = clampf(1.0 - (_landing_timer / _landing_dur), 0.0, 1.0)
			else:
				j_stage = ""
				j_prog = 0.0
	else:
		if _is_airborne:
			_air_time += delta
		else:
			_air_time = 0.0

	var target_loco_w: float = clampf((move_speed - 0.08) / 0.45, 0.0, 1.0)
	_loco_weight = lerpf(_loco_weight, target_loco_w, clampf(delta * 10.0, 0.0, 1.0))

	var idle_clip: String = "idle_stance"
	if exhausted:
		idle_clip = "idle_tired"
	elif w_group == "two_armed_gun":
		idle_clip = "idle_armed"
	elif w_group == "heavy":
		idle_clip = "idle_heavy"
	elif w_group == "chainsaw":
		idle_clip = "idle_saw"
	elif brawler_guard and move_speed < 0.25:
		idle_clip = "fight_idle"
	elif gesture_mode in ["idle_time", "idle_cam", "idle_hbhb", "idle_chat", "idle_taxi"]:
		var g_idle: String = String(PED_IFP_GESTURE_CLIPS.get(gesture_mode, "idle_stance"))
		if _motion_clips.has(g_idle):
			idle_clip = g_idle
	elif not is_player_ctrl and _is_female_rig:
		idle_clip = "idle_female"

	var walk_clip: String = "walk_player" if is_player_ctrl else ("walk_female" if _is_female_rig else "walk_civ")
	if _limp_factor > 0.45:
		walk_clip = "walk_limp"
	elif w_group == "two_armed_gun":
		walk_clip = "walk_armed"
	elif w_group == "heavy":
		walk_clip = "walk_heavy"
	elif w_group == "chainsaw":
		walk_clip = "walk_saw"
	elif not is_player_ctrl and _anim_group != "":
		match _anim_group:
			"gang1":
				if _motion_clips.has("walk_gang1"):
					walk_clip = "walk_gang1"
			"gang2":
				if _motion_clips.has("walk_gang2"):
					walk_clip = "walk_gang2"
			"sexywoman":
				if _motion_clips.has("woman_walksexy"):
					walk_clip = "woman_walksexy"
			"shopping", "oldshop":
				if _motion_clips.has("woman_walkshop"):
					walk_clip = "woman_walkshop"
			"busywoman":
				if _motion_clips.has("woman_walkbusy"):
					walk_clip = "woman_walkbusy"
			"fatman", "fatwoman":
				if _motion_clips.has("walk_fat"):
					walk_clip = "walk_fat"
			"oldfatman":
				if _motion_clips.has("walk_fatold"):
					walk_clip = "walk_fatold"
			"oldman":
				if _motion_clips.has("walk_old"):
					walk_clip = "walk_old"
			"oldwoman":
				if _motion_clips.has("woman_walkold"):
					walk_clip = "woman_walkold"
			"shuffle":
				if _motion_clips.has("walk_shuffle"):
					walk_clip = "walk_shuffle"
			"jogger":
				if _motion_clips.has("jog_male_a"):
					walk_clip = "jog_male_a"
			"jogwoman":
				if _motion_clips.has("jog_maleb"):
					walk_clip = "jog_maleb"

	var run_clip: String = "run_player" if is_player_ctrl else ("run_female" if _is_female_rig else "run_civ")
	if is_player_ctrl and w_group == "one_armed":
		run_clip = "run_one_arm"
	elif w_group == "two_armed_gun":
		run_clip = "run_armed"
	elif w_group == "heavy":
		run_clip = "run_heavy"
	elif w_group == "chainsaw":
		run_clip = "run_saw"
	elif not is_player_ctrl and _anim_group in ["gang1", "gang2"] and _motion_clips.has("run_gang1"):
		run_clip = "run_gang1"
	elif not is_player_ctrl and _anim_group in ["fatman", "oldfatman", "fatwoman"] and _motion_clips.has("run_fatold"):
		run_clip = "run_fatold"

	var sprint_clip: String = "sprint_fast"
	if not is_player_ctrl and gesture_mode == "panic_flee":
		sprint_clip = "sprint_female_panic" if _is_female_rig else "sprint_panic"

	var idle_dur: float = float(_motion_clips[idle_clip]["dur"]) if _motion_clips.has(idle_clip) else 2.5
	var idle_phase: float = fposmod(_gesture_clock / maxf(0.1, idle_dur), 1.0)

	var t_wr: float = clampf(mr - 1.0, 0.0, 1.0)
	var run_stride: float = 4.15
	if _motion_clips.has(run_clip):
		run_stride = clampf(absf(float(_motion_clips[run_clip]["disp_fwd"])), 2.8, 4.5)
	var eff_stride: float = lerpf(lerpf(1.48, run_stride, t_wr), 3.85, sw)
	if not _is_airborne and move_speed > 0.06:
		var cycle_hz: float = clampf(move_speed / maxf(0.85, eff_stride), 0.35, 3.10)
		_loco_cycle_phase = fposmod(_loco_cycle_phase + delta * cycle_hz, 1.0)
	_anim_phase = _loco_cycle_phase * TAU

	# 1. 地面步态基础层（四档步态包络或瞄准四向横移）
	var use_aim_strafe: bool = (is_aiming or _aim_blend > 0.30) and move_speed > 0.14 and strafe_v.length_squared() > 0.02
	if use_aim_strafe:
		var sv: Vector2 = strafe_v.normalized()
		var fast_strafe: bool = move_speed > 2.45
		var fwd_c: String = run_clip if fast_strafe else walk_clip
		var back_c: String = "strafe_run_back" if fast_strafe else "strafe_walk_back"
		var left_c: String = "strafe_run_left" if fast_strafe else "strafe_walk_left"
		var right_c: String = "strafe_run_right" if fast_strafe else "strafe_walk_right"
		if w_group == "heavy":
			back_c = "heavy_run_back" if fast_strafe else "heavy_walk_back"
			left_c = "heavy_run_left" if fast_strafe else "heavy_walk_left"
			right_c = "heavy_run_right" if fast_strafe else "heavy_walk_right"
		elif w_group == "chainsaw":
			back_c = "run_csaw_back" if fast_strafe else "saw_walk_back"
			left_c = "run_csaw_left" if fast_strafe else "saw_walk_left"
			right_c = "run_csaw_right" if fast_strafe else "saw_walk_right"
		var fb_clip: String = fwd_c if sv.y >= 0.0 else back_c
		var lr_clip: String = right_c if sv.x >= 0.0 else left_c
		var ax_x: float = absf(sv.x)
		var ax_y: float = absf(sv.y)
		if ax_y >= ax_x:
			_motion_pose_t_mask = _sample_motion_into(fb_clip, _loco_cycle_phase, _motion_pose_q, _motion_pose_t)
			if ax_x > 0.12:
				var tm_lr: int = _sample_motion_into(lr_clip, _loco_cycle_phase, _motion_tmp_q, _motion_tmp_t)
				_blend_tmp_into_pose(ax_x / maxf(0.01, ax_x + ax_y), tm_lr)
		else:
			_motion_pose_t_mask = _sample_motion_into(lr_clip, _loco_cycle_phase, _motion_pose_q, _motion_pose_t)
			if ax_y > 0.12:
				var tm_fb: int = _sample_motion_into(fb_clip, _loco_cycle_phase, _motion_tmp_q, _motion_tmp_t)
				_blend_tmp_into_pose(ax_y / maxf(0.01, ax_x + ax_y), tm_fb)
	elif mr <= 0.025:
		_motion_pose_t_mask = _sample_motion_into(idle_clip, idle_phase, _motion_pose_q, _motion_pose_t)
	elif mr <= 1.0:
		var w_walk: float = clampf(mr * 1.45 + 0.15, 0.0, 1.0)
		_motion_pose_t_mask = _sample_motion_into(idle_clip, idle_phase, _motion_pose_q, _motion_pose_t)
		var tm_w: int = _sample_motion_into(walk_clip, _loco_cycle_phase, _motion_tmp_q, _motion_tmp_t)
		_blend_tmp_into_pose(w_walk, tm_w)
	elif mr < 2.0:
		_motion_pose_t_mask = _sample_motion_into(walk_clip, _loco_cycle_phase, _motion_pose_q, _motion_pose_t)
		var tm_r: int = _sample_motion_into(run_clip, _loco_cycle_phase, _motion_tmp_q, _motion_tmp_t)
		_blend_tmp_into_pose(t_wr, tm_r)
	else:
		_motion_pose_t_mask = _sample_motion_into(run_clip, _loco_cycle_phase, _motion_pose_q, _motion_pose_t)
		if sw > 0.005:
			var tm_s: int = _sample_motion_into(sprint_clip, _loco_cycle_phase, _motion_tmp_q, _motion_tmp_t)
			_blend_tmp_into_pose(sw, tm_s)

	# 2. 起步迈步 (walk_start / 9 向起步)、快跑急停 (run_stop) 与 180 度转身 (turn_180)
	if trans_clip != "" and _motion_clips.has(trans_clip) and j_stage == "":
		var tw: float = 1.0 - clampf((trans_prog - 0.52) / 0.48, 0.0, 1.0)
		var eff_tr: String = trans_clip
		if trans_clip.begins_with("walk_start") or trans_clip.begins_with("walkst_"):
			tw = (1.0 - trans_prog) * 0.85
			if strafe_v.length_squared() > 0.08:
				var st_dir_n: Vector2 = strafe_v.normalized()
				var cand_tr: String = trans_clip
				if st_dir_n.y < -0.45:
					cand_tr = "walkst_csaw_back" if w_group == "chainsaw" else ("walkst_rocket_back" if w_group == "heavy" else "walk_start_back")
				elif st_dir_n.x < -0.45:
					cand_tr = "walkst_csaw_left" if w_group == "chainsaw" else ("walkst_rocket_left" if w_group == "heavy" else "walk_start_left")
				elif st_dir_n.x > 0.45:
					cand_tr = "walkst_csaw_right" if w_group == "chainsaw" else ("walkst_rocket_right" if w_group == "heavy" else "walk_start_right")
				if _motion_clips.has(cand_tr):
					eff_tr = cand_tr
		elif trans_clip == "turn_180":
			tw = clampf(1.0 - trans_prog * trans_prog, 0.0, 1.0)
		if tw > 0.01:
			var tm_tr: int = _sample_motion_into(eff_tr, trans_prog, _motion_tmp_q, _motion_tmp_t)
			_blend_tmp_into_pose(tw, tm_tr)

	# 3. 蹲伏姿态平滑过渡 (duck_down -> duck_low / crouch_pose / rblock_cshoot)
	var crouch_want: float = 1.0 if is_crouching and j_stage == "" else 0.0
	_crouch_pose_blend = move_toward(_crouch_pose_blend, crouch_want, delta * 4.5)
	if _crouch_pose_blend > 0.01:
		var cr_clip: String = "crouch_pose"
		var cr_ph: float = _crouch_pose_blend
		if is_crouching and (is_aiming or _aim_blend > 0.35) and has_firearm and _motion_clips.has("rblock_cshoot"):
			cr_clip = "rblock_cshoot"
			cr_ph = clampf(_aim_blend, 0.0, 1.0)
		elif is_crouching and _duck_elapsed < 0.34 and _motion_clips.has("duck_down"):
			cr_clip = "duck_down"
			cr_ph = clampf(_duck_elapsed / 0.34, 0.0, 1.0)
		elif is_crouching and move_speed < 0.25 and _motion_clips.has("duck_low"):
			cr_clip = "duck_low"
			cr_ph = fposmod(_duck_elapsed * 0.5, 1.0)
		if _motion_clips.has(cr_clip):
			var crouch_w: float = _crouch_pose_blend * (0.62 if move_speed > 0.35 else 1.0)
			var tm_cr: int = _sample_motion_into(cr_clip, cr_ph, _motion_tmp_q, _motion_tmp_t)
			_blend_tmp_into_pose(crouch_w, tm_cr)

	# 4. 三段式跳跃 (蓄力蹬地 -> 腾空跨步/高空坠落 -> 着地缓冲)
	if j_stage == "launch":
		var tm_jl: int = _sample_motion_into("jump_launch", j_prog, _motion_tmp_q, _motion_tmp_t)
		var jlw: float = clampf(j_prog * 4.0 + 0.45, 0.0, 1.0)
		_blend_tmp_into_pose(jlw, tm_jl)
	elif j_stage == "glide":
		var g_clip: String = "fall_glide" if (_air_time > 0.25 and _air_vert_vel < -2.0 and _motion_clips.has("fall_glide")) else "jump_glide"
		_motion_pose_t_mask = _sample_motion_into(g_clip, j_prog, _motion_pose_q, _motion_pose_t)
		if _air_time > 0.56 and _air_vert_vel < -5.0:
			var fall_w: float = clampf((_air_time - 0.56) / 0.26, 0.0, 1.0)
			var fall_ph: float = fposmod(_air_time / 0.80, 1.0)
			var fall_c: String = "fall_front" if strafe_v.y > 0.25 else ("fall_back" if strafe_v.y < -0.25 else "fall_loop")
			var tm_fl: int = _sample_motion_into(fall_c, fall_ph, _motion_tmp_q, _motion_tmp_t)
			_blend_tmp_into_pose(fall_w, tm_fl)
	elif j_stage == "fall":
		var fall_ph2: float = fposmod(_air_time / 0.80, 1.0)
		var fall_c2: String = "fall_front" if strafe_v.y > 0.25 else ("fall_back" if strafe_v.y < -0.25 else "fall_loop")
		_motion_pose_t_mask = _sample_motion_into(fall_c2, fall_ph2, _motion_pose_q, _motion_pose_t)
	elif j_stage == "land":
		var land_fade: float = clampf((j_prog - 0.60) / 0.40, 0.0, 1.0)
		var land_w: float = 1.0 - land_fade * land_fade * (3.0 - 2.0 * land_fade)
		var tm_ld: int = _sample_motion_into("jump_land", j_prog, _motion_tmp_q, _motion_tmp_t)
		_blend_tmp_into_pose(land_w, tm_ld)
	elif j_stage == "fall_land" or j_stage == "fall_collapse":
		var fclip: String = "fall_collapse" if j_stage == "fall_collapse" else "fall_land"
		var fl_fade: float = clampf((j_prog - 0.72) / 0.28, 0.0, 1.0)
		var fl_w: float = 1.0 - fl_fade * fl_fade * (3.0 - 2.0 * fl_fade)
		var tm_fld: int = _sample_motion_into(fclip, j_prog, _motion_tmp_q, _motion_tmp_t)
		_blend_tmp_into_pose(fl_w, tm_fld)

	if _exit_trans_timer > 0.0 and _exit_trans_dur > 0.05 and not _exit_is_bike and j_stage == "":
		var ex_clip: String = _exit_trans_clip if (_exit_trans_clip != "" and _motion_clips.has(_exit_trans_clip)) else ("car_getout_rhs" if _exit_side > 0.0 else "car_getout_lhs")
		if _motion_clips.has(ex_clip):
			var ex_prog: float = clampf(1.0 - (_exit_trans_timer / _exit_trans_dur), 0.0, 1.0)
			var ex_w: float = 1.0 - ex_prog * ex_prog
			var tm_ex: int = _sample_motion_into(ex_clip, ex_prog, _motion_tmp_q, _motion_tmp_t)
			_blend_tmp_into_pose(ex_w, tm_ex)
			if ex_prog > 0.65:
				var cl_std: String = String(PED_IFP_VEHICLE_CLIPS["close_std_rhs" if _exit_side > 0.0 else "close_std_lhs"])
				if _motion_clips.has(cl_std):
					var cl_ph: float = clampf((ex_prog - 0.65) / 0.35, 0.0, 1.0)
					var tm_cls: int = _sample_motion_into(cl_std, cl_ph, _motion_tmp_q, _motion_tmp_t)
					_blend_tmp_into_pose(cl_ph * 0.82, tm_cls)

	if _melee_swing > 0.0:
		_melee_swing = maxf(0.0, _melee_swing - delta / maxf(0.24, _melee_duration))

	var use_aim_ik: bool = has_firearm and (_aim_blend > 0.04 or is_aiming or is_reloading) and gesture_mode == "" and _melee_swing <= 0.0
	var use_melee_swing: bool = (_melee_swing > 0.0)
	var use_motion_melee: bool = (use_melee_swing and _melee_motion_clip != "" and _motion_clips.has(_melee_motion_clip))
	var use_upper_gesture: bool = gesture_mode in ["call_police", "club_dance"]

	if use_motion_melee:
		var m_ph: float = clampf(1.0 - _melee_swing, 0.0, 1.0)
		var m_env: float = clampf(m_ph / 0.12, 0.0, 1.0) if m_ph < 0.12 else (1.0 if m_ph < 0.80 else clampf((1.0 - m_ph) / 0.20, 0.0, 1.0))
		var tm_ml: int = _sample_motion_into(_melee_motion_clip, m_ph, _motion_tmp_q, _motion_tmp_t)
		_blend_tmp_into_pose(m_env, tm_ml)
	elif gesture_mode == "cower":
		var cw_clip: String = String(PED_IFP_GESTURE_CLIPS["cower_enter" if _cower_elapsed < 0.45 else "cower_hold"])
		if _motion_clips.has(cw_clip):
			var cw_dur: float = maxf(0.35, float(_motion_clips[cw_clip]["dur"]))
			var cw_ph: float = clampf(_cower_elapsed / 0.45, 0.0, 1.0) if _cower_elapsed < 0.45 else fposmod((_cower_elapsed - 0.45) / cw_dur, 1.0)
			var tm_cw: int = _sample_motion_into(cw_clip, cw_ph, _motion_tmp_q, _motion_tmp_t)
			_blend_tmp_into_pose(0.95, tm_cw)
	elif gesture_mode == "hands_up":
		var hu_clip: String = String(PED_IFP_GESTURE_CLIPS["hands_up"])
		if _motion_clips.has(hu_clip):
			var hu_dur: float = maxf(0.45, float(_motion_clips[hu_clip]["dur"]))
			var tm_hu: int = _sample_motion_into(hu_clip, fposmod(_gesture_clock / hu_dur, 1.0), _motion_tmp_q, _motion_tmp_t)
			_blend_tmp_into_pose(0.95, tm_hu)
	elif gesture_mode == "argue" and move_speed < 0.85:
		var arg_keys: Array[String] = ["idle_chat", "fucku", "slaps_a", "slaps_b", "pounds_a", "pounds_b"]
		var arg_clip: String = String(PED_IFP_GESTURE_CLIPS[arg_keys[int(_gesture_clock * 0.45) % arg_keys.size()]])
		if _motion_clips.has(arg_clip):
			var ar_dur: float = maxf(0.5, float(_motion_clips[arg_clip]["dur"]))
			var tm_ar: int = _sample_motion_into(arg_clip, fposmod(_gesture_clock / ar_dur, 1.0), _motion_tmp_q, _motion_tmp_t)
			_blend_tmp_into_pose(0.92, tm_ar)
	elif gesture_mode == "phone_talk" and _motion_clips.has("phone_talk"):
		if _gesture_clock < 0.42 and _motion_clips.has("phone_in"):
			var in_p: float = clampf(_gesture_clock / 0.42, 0.0, 1.0)
			var tm_pi: int = _sample_motion_into("phone_in", in_p, _motion_tmp_q, _motion_tmp_t)
			_blend_tmp_into_pose(0.88 if move_speed > 0.35 else 0.96, tm_pi)
		else:
			var ph_dur: float = maxf(0.5, float(_motion_clips["phone_talk"]["dur"]))
			var ph_p: float = fposmod(maxf(0.0, _gesture_clock - 0.42) / ph_dur, 1.0)
			var tm_ph: int = _sample_motion_into("phone_talk", ph_p, _motion_tmp_q, _motion_tmp_t)
			_blend_tmp_into_pose(0.88 if move_speed > 0.35 else 0.96, tm_ph)
	elif _phone_out_timer > 0.0 and _motion_clips.has(String(PED_IFP_GESTURE_CLIPS["phone_out"])):
		var po_p: float = clampf(1.0 - (_phone_out_timer / 0.42), 0.0, 1.0)
		var tm_po: int = _sample_motion_into(String(PED_IFP_GESTURE_CLIPS["phone_out"]), po_p, _motion_tmp_q, _motion_tmp_t)
		_blend_tmp_into_pose(1.0 - po_p * po_p, tm_po)
	elif PED_IFP_GESTURE_CLIPS.has(gesture_mode):
		var g_clip: String = String(PED_IFP_GESTURE_CLIPS[gesture_mode])
		if _motion_clips.has(g_clip):
			var g_dur: float = maxf(0.4, float(_motion_clips[g_clip]["dur"]))
			var g_ph: float = fposmod(_gesture_clock / g_dur, 1.0)
			var tm_g: int = _sample_motion_into(g_clip, g_ph, _motion_tmp_q, _motion_tmp_t)
			_blend_tmp_into_pose(0.95, tm_g)
	elif _shot_partial_timer > 0.0 and not use_aim_ik and not use_melee_swing and _shot_partial_clip != "" and _motion_clips.has(_shot_partial_clip):
		var sp_ph: float = clampf(1.0 - (_shot_partial_timer / maxf(0.05, _shot_partial_dur)), 0.0, 1.0)
		var sp_w: float = (1.0 - sp_ph * sp_ph) * (0.65 if move_speed > 0.6 else 0.90)
		var tm_sp: int = _sample_motion_into(_shot_partial_clip, sp_ph, _motion_tmp_q, _motion_tmp_t)
		_blend_tmp_into_pose(sp_w, tm_sp)
	elif _hit_flinch_timer > 0.0 and _hit_flinch_dur > 0.01 and not use_aim_ik and not use_melee_swing and _hit_flinch_clip != "" and _motion_clips.has(_hit_flinch_clip):
		var h_ph: float = clampf(1.0 - (_hit_flinch_timer / _hit_flinch_dur), 0.0, 1.0)
		var h_w: float = (1.0 - h_ph * h_ph) * (0.48 if move_speed > 0.6 else 0.88)
		var tm_hf: int = _sample_motion_into(_hit_flinch_clip, h_ph, _motion_tmp_q, _motion_tmp_t)
		_blend_tmp_into_pose(h_w, tm_hf)

	if not use_aim_ik and (not use_melee_swing or use_motion_melee) and not use_upper_gesture:
		_clear_hand_ik_if_needed()

	_apply_motion_pose_to_skeleton(delta)

	# 5. 受击颤动增量叠加（保持真实下盘步态不中断）
	if _hit_flinch_timer > 0.0 and _hit_flinch_dur > 0.01 and _skel != null:
		var fp: float = clampf(1.0 - (_hit_flinch_timer / _hit_flinch_dur), 0.0, 1.0)
		var fw: float = pow(fp / 0.20, 0.55) if fp < 0.20 else pow(clampf(1.0 - (fp - 0.20) / 0.80, 0.0, 1.0), 1.80)
		if fw > 0.02:
			var sp_idx: int = _motion_bone_map[3]
			var hd_idx: int = _motion_bone_map[5]
			var pitch_r: float = deg_to_rad(-_hit_flinch_local.z * 16.0 * fw)
			var roll_r: float = deg_to_rad(_hit_flinch_local.x * 14.0 * fw)
			if sp_idx >= 0:
				var dq_sp := Quaternion.from_euler(Vector3(roll_r, pitch_r, 0.0))
				_skel.set_bone_pose_rotation(sp_idx, _skel.get_bone_pose_rotation(sp_idx) * dq_sp)
			if hd_idx >= 0:
				var dq_hd := Quaternion.from_euler(Vector3(roll_r * 0.6, pitch_r * 0.8, 0.0))
				_skel.set_bone_pose_rotation(hd_idx, _skel.get_bone_pose_rotation(hd_idx) * dq_hd)

	# 6. 上半身瞄准 IK / 近战挥击 / 特殊手势 / 常规持械跟随
	if use_aim_ik:
		var pitch_deg: float = rad_to_deg(aim_pitch)
		var aim_w: float = clampf(maxf(_aim_blend, 0.85 if is_reloading else 0.0), 0.0, 1.0)
		var stance_yaw: float = -24.0 if _active_weapon_id in ["carbine", "m4", "ruger", "shotgun", "chromegun", "stubby", "sniper", "laserscope"] else (-10.0 if _active_weapon_id == "minigun" else -16.0)
		var gun_lean: float = (-6.0 if _active_weapon_id == "minigun" else 5.5) * aim_w
		var recoil_back: float = -_recoil_kick * (5.8 if _active_weapon_id in ["shotgun", "rpg"] else 4.2)
		var ub_b: float = clampf(b * aim_w, 0.0, 1.0)
		_set_bone_model_euler("Spine", Vector3((gun_lean + recoil_back) * 0.45, stance_yaw * 0.42, 0.0), ub_b)
		_set_bone_model_euler("Spine1", Vector3((gun_lean + recoil_back) * 0.55, stance_yaw * 0.58, 0.0), ub_b)
		var cheek_roll: float = (6.0 if w_group == "two_armed_gun" else 1.5) * aim_w
		_set_bone_model_euler("Head", Vector3(-pitch_deg * 0.44 - _recoil_kick * 3.6, -stance_yaw * 0.86, cheek_roll), ub_b)
		_apply_firearm_ik(delta, aim_w, aim_pitch, move_speed, is_reloading, reload_progress, false, false)
	elif use_melee_swing and not use_motion_melee:
		var mp: float = clampf(1.0 - _melee_swing, 0.0, 1.0)
		_apply_melee_attack_pose(mp, _melee_combo_idx, _melee_style, b)
	elif use_motion_melee:
		if _skel != null and _active_weapon_id != "" and _active_weapon_id != "fists":
			_skel.force_update_all_bone_transforms()
			_sync_weapon_mount_to_hand_bones(w_group)
	elif gesture_mode == "club_dance":
		_clear_hand_ik_if_needed()
		var beat_a: float = sin(_gesture_clock * 6.2)
		var beat_b: float = cos(_gesture_clock * 6.2)
		var half_b: float = sin(_gesture_clock * 3.1)
		_set_bone_model_euler("Spine", Vector3(beat_b * 6.5, half_b * 12.0, beat_a * 7.5), b)
		_set_bone_model_euler("LeftArm", Vector3(-92.0 - beat_a * 28.0, -16.0, -_arm_relax_deg + 22.0), b)
		_set_bone_model_euler("RightArm", Vector3(-92.0 + beat_a * 28.0, 16.0, _arm_relax_deg - 22.0), b)
		_set_elbow_bend("Left", 68.0 + beat_b * 22.0, b, 12.0)
		_set_elbow_bend("Right", 68.0 - beat_b * 22.0, b, 12.0)
		_set_bone_model_euler("Head", Vector3(absf(beat_a) * 8.0 - 3.0, half_b * 10.0, beat_a * 4.0), b)
	elif gesture_mode == "call_police":
		_clear_hand_ik_if_needed()
		var pw: float = sin(_gesture_clock * 5.2) * 10.0
		_set_bone_model_euler("RightArm", Vector3(-76.0, 22.0, _arm_relax_deg - 14.0), b)
		_set_elbow_bend("Right", 104.0, b, 16.0)
		_set_bone_model_euler("LeftArm", Vector3(-42.0 - pw, -8.0, -_arm_relax_deg + 10.0), b)
		_set_elbow_bend("Left", 40.0, b, 8.0)
		_set_bone_model_euler("Head", Vector3(sin(_gesture_clock * 3.4) * 4.0, -8.0, 0.0), b)
	else:
		if _skel != null and _active_weapon_id != "" and _active_weapon_id != "fists" and _active_weapon_id != "brass_knuckle" and _active_weapon_id != "brass_knuckles":
			_skel.force_update_all_bone_transforms()
			_sync_weapon_mount_to_hand_bones(w_group)


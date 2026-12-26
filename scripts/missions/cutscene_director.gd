extends Node3D
class_name CutsceneDirector
## 实时 3D 剧情过场演出导演：驱动多角色面部与全身骨骼蒙皮动画、室内外布景灯光及三次贝塞尔摄影机轨道

const MANIFEST_PATH: String = "res://assets/vc/cutscenes/cutscene_manifest.json"
const MODELS_DIR: String = "res://assets/vc/cutscenes/models/"

const TOMMY_CUTSCENE_OUTFIT_GLBS: Array[String] = [
	"cs_tommy.glb",   # 0: Street (Hawaiian)
	"cs_tommy2.glb",  # 1: Soiree
	"cs_tommy3.glb",  # 2: Coveralls
	"cs_tommy4.glb",  # 3: Country Club
	"cs_tommy5.glb",  # 4: Havana
	"cs_tommy6.glb",  # 5: Cop Uniform
	"cs_tommy9.glb",  # 6: Mr. Vercetti
	"cs_tommy11.glb", # 7: Red Tracksuit
	"cs_tommy7.glb",  # 8: Bank Job
	"cs_tommy8.glb",  # 9: Casual
	"cs_tommy12.glb", # 10: Frankie 100%
	"cs_tommy10.glb", # 11: Black Tracksuit
]

const INTRO_LOCKED_OUTFIT_SCENES: Array[String] = ["int_a", "int_m", "int_m2", "int_d", "int_b", "hotel"]

const CUTSCENE_BONE_ALIASES: Dictionary = {
	"Bip01_L_Clavicle": "L_Clavicle",
	"Bip01_R_Clavicle": "R_Clavicle",
	"L_Hand": "L_Wrist",
	"R_Hand": "R_Wrist",
	"L_Wrist": "L_Hand",
	"R_Wrist": "R_Hand",
	"L_Finger": "L_Middle_B01",
	"R_Finger": "R_Middle_B01",
	"Root_L_Finger01": "L_Index_A01",
	"Root_R_Finger01": "R_Index_A01",
	"Bip01_L_Finger0Nub": "L_Thumb_E02",
	"Bip01_R_Finger0Nub": "R_Thumb_E02",
	"wing_lf_dummy": "wnlfdum",
}

const SCENE_SOCKET_ATTACHMENTS: Dictionary = {
	"ass_2": [
		{"actor": "cstommy", "bone": "R_Wrist", "glb": "res://assets/vc/cutscenes/models/cs_cpyth.glb", "pos": Vector3(-0.010, -0.036, 0.002), "quat": Quaternion(0.69676, 0.05926, 0.02920, 0.71426), "t_start": 0.0},
	],
	"ice_1": [
		{"actor": "csmaude", "bone": "L_Hand", "glb": "res://assets/vc/cutscenes/models/cs_mcane.glb", "pos": Vector3.ZERO, "rot_deg": Vector3.ZERO, "t_start": 0.0},
	],
	"law_2c": [
		{"actor": "chef1", "bone": "R_Hand", "glb": "res://assets/vc/weapons/meat_cleaver.glb", "pos": Vector3(-0.002, 0.008, 0.001), "rot_deg": Vector3(0.0, 0.0, -8.2), "t_start": 11.95},
		{"actor": "chef2", "bone": "R_Hand", "glb": "res://assets/vc/weapons/meat_cleaver.glb", "pos": Vector3(-0.002, 0.008, 0.001), "rot_deg": Vector3(0.0, 0.0, -8.2), "t_start": 11.95},
		{"actor": "chef3", "bone": "R_Hand", "glb": "res://assets/vc/weapons/knife.glb", "pos": Vector3(0.0, 0.006, -0.001), "rot_deg": Vector3(0.0, 0.0, -7.7), "t_start": 11.95},
		{"actor": "cstommy", "bone": "R_Wrist", "glb": "res://assets/vc/weapons/pistol.glb", "pos": Vector3(0.044, 0.022, 0.020), "quat": Quaternion(0.62394, -0.01853, -0.04931, 0.77970), "t_start": 15.81},
	],
}

const SCENE_STATIC_PROPS: Dictionary = {
	"int_d": [
		{"glb": "res://assets/vc/cutscenes/models/cs_ceil_light.glb", "pos": Vector3(-705.75, 6.99, 1560.18), "rot_deg": Vector3(3.0, 0.0, 0.0)},
	],
}

static var _manifest_cache: Dictionary = {}

var _active_scene_id: String = ""
var _stage_root: Node3D = null
var _raw_cutbin: PackedByteArray = PackedByteArray()
var _fps: float = 30.0
var _num_frames: int = 0
var _duration: float = 0.0
var _actors: Array[Dictionary] = []
var _timed_attachments: Array[Dictionary] = []
var _cam_fov_keys: Array = []
var _cam_roll_keys: Array = []
var _cam_pos_keys: Array = []
var _cam_tgt_keys: Array = []
var _hide_exterior: bool = false
var _prev_interior_id: String = ""
var _mounted_vc_interior: bool = false


static func has_scene(scene_id: String) -> bool:
	var scenes: Dictionary = _get_manifest().get("scenes", {}) as Dictionary
	return scenes.has(scene_id)


static func get_scene_meta(scene_id: String) -> Dictionary:
	var scenes: Dictionary = _get_manifest().get("scenes", {}) as Dictionary
	if scenes.has(scene_id):
		return scenes[scene_id] as Dictionary
	return {}


static func _get_manifest() -> Dictionary:
	if not _manifest_cache.is_empty():
		return _manifest_cache
	var txt: String = ""
	if FileAccess.file_exists(MANIFEST_PATH):
		txt = FileAccess.get_file_as_string(MANIFEST_PATH)
	else:
		var abs_p: String = ProjectSettings.globalize_path(MANIFEST_PATH)
		if FileAccess.file_exists(abs_p):
			txt = FileAccess.get_file_as_string(abs_p)
	if txt != "":
		var parsed: Variant = JSON.parse_string(txt)
		if parsed is Dictionary:
			_manifest_cache = parsed as Dictionary
	return _manifest_cache


func is_active() -> bool:
	return _active_scene_id != ""


func get_duration() -> float:
	return _duration


func start_scene(scene_id: String, vcw: ViceCityWorld) -> float:
	stop_scene(vcw)
	var manifest: Dictionary = _get_manifest()
	var scenes: Dictionary = manifest.get("scenes", {}) as Dictionary
	if not scenes.has(scene_id):
		return 0.0

	var cfg: Dictionary = scenes[scene_id] as Dictionary
	_active_scene_id = scene_id
	_stage_root = Node3D.new()
	_stage_root.name = "CutsceneStage_" + scene_id
	add_child(_stage_root)

	# 1. 时间、天气与流式街区预热
	var tod: float = float(cfg.get("time_of_day", 12.0))
	var hr: int = int(floor(tod))
	var mn: int = int(round((tod - float(hr)) * 60.0))
	GameState.set_clock_time(hr, mn, 0)
	if GameState.has_method("set_weather_mode"):
		GameState.call("set_weather_mode", "SUNNY", false, true)
	else:
		GameState.weather_mode = "SUNNY"

	var anchor_arr: Array = cfg.get("stream_anchor", [0.0, 0.0, 0.0]) as Array
	var anchor := Vector3(float(anchor_arr[0]), float(anchor_arr[1]), float(anchor_arr[2]))
	GameState.cutscene_stream_focus = anchor

	_hide_exterior = bool(cfg.get("hide_exterior", false)) or (scene_id == "int_b")
	var vc_int: String = String(cfg.get("vc_interior", ""))
	var is_standalone_int: bool = (vc_int != "" and WorldGameplayCatalog.INTERIOR_CHUNKS.has(vc_int))
	if _hide_exterior or is_standalone_int:
		var amb_arr: Array = cfg.get("indoor_ambient_color", [0.54, 0.46, 0.40]) as Array
		var amb_col := Color(float(amb_arr[0]), float(amb_arr[1]), float(amb_arr[2]))
		var amb_e: float = float(cfg.get("indoor_ambient_energy", 0.62))
		_set_indoor_environment_isolation(true, amb_col, amb_e)
	else:
		_set_indoor_environment_isolation(false)
	_prev_interior_id = GameState.active_interior_id
	_mounted_vc_interior = false
	if vcw != null and is_instance_valid(vcw):
		if vc_int != "" and vcw.has_method("set_active_interior"):
			vcw.call("set_active_interior", vc_int)
			_mounted_vc_interior = true
		elif _prev_interior_id != "" and not _hide_exterior and vcw.has_method("set_active_interior"):
			vcw.call("set_active_interior", "")
			_mounted_vc_interior = true
		if not _hide_exterior and not is_standalone_int:
			vcw.force_load_around(anchor, 440.0)
			if (scene_id.begins_with("col_") or scene_id == "law_1b") and "_loaded_chunks" in vcw:
				var lc: Dictionary = vcw.get("_loaded_chunks") as Dictionary
				if lc.has("int_yacht") and is_instance_valid(lc["int_yacht"]):
					(lc["int_yacht"] as Node3D).visible = true
		vcw.visible = not _hide_exterior

	if not _hide_exterior:
		_clear_ambient_entities_near(anchor, 220.0)

	var pl: Node3D = GameState.player as Node3D
	if pl != null and is_instance_valid(pl):
		pl.visible = false

	# 2. 挂载室内建筑与布景灯光
	var interiors_map: Dictionary = manifest.get("interiors", {}) as Dictionary
	var req_interiors: Array = cfg.get("interiors", []) as Array
	for int_key_v: Variant in req_interiors:
		var int_key: String = String(int_key_v)
		if not interiors_map.has(int_key):
			continue
		var icfg: Dictionary = interiors_map[int_key] as Dictionary
		var iglb: String = String(icfg.get("glb", ""))
		var iorig: Array = icfg.get("origin", [0.0, 0.0, 0.0]) as Array
		var inode: Node3D = VCAssetLoader.load_gltf_node(iglb, true)
		if inode != null:
			inode.name = "Interior_" + int_key
			inode.position = Vector3(float(iorig[0]), float(iorig[1]), float(iorig[2]))
			_configure_meshes_for_cutscene(inode, false)
			_stage_root.add_child(inode)

	var lights_arr: Array = cfg.get("lights", []) as Array
	for li: int in range(lights_arr.size()):
		var lcfg: Dictionary = lights_arr[li] as Dictionary
		var lp: Array = lcfg.get("pos", [0.0, 5.0, 0.0]) as Array
		var lc: Array = lcfg.get("color", [1.0, 0.95, 0.88]) as Array
		var lpos := Vector3(float(lp[0]), float(lp[1]), float(lp[2]))
		var lcol := Color(float(lc[0]), float(lc[1]), float(lc[2]))
		var ltype: String = String(lcfg.get("type", "omni"))
		var lshadow: bool = bool(lcfg.get("shadow", li == 0))
		if ltype == "spot":
			var spot := SpotLight3D.new()
			var ld: Array = lcfg.get("dir", [0.0, -1.0, 0.0]) as Array
			var dvec := Vector3(float(ld[0]), float(ld[1]), float(ld[2]))
			if dvec.length_squared() < 0.0001:
				dvec = Vector3.DOWN
			else:
				dvec = dvec.normalized()
			var up_ref: Vector3 = Vector3.FORWARD if absf(dvec.dot(Vector3.UP)) > 0.96 else Vector3.UP
			spot.light_color = lcol
			spot.light_energy = float(lcfg.get("energy", 1.8))
			spot.spot_range = float(lcfg.get("range", 10.0))
			spot.spot_attenuation = float(lcfg.get("attenuation", 1.1))
			spot.spot_angle = float(lcfg.get("angle", 75.0))
			spot.spot_angle_attenuation = float(lcfg.get("angle_attenuation", 0.65))
			spot.shadow_enabled = lshadow
			spot.shadow_bias = 0.03
			spot.shadow_normal_bias = 0.4
			_stage_root.add_child(spot)
			spot.look_at_from_position(lpos, lpos + dvec, up_ref)
		else:
			var omni := OmniLight3D.new()
			omni.position = lpos
			omni.light_color = lcol
			omni.light_energy = float(lcfg.get("energy", 1.8))
			omni.omni_range = float(lcfg.get("range", 12.0))
			omni.omni_attenuation = float(lcfg.get("attenuation", 1.15))
			omni.shadow_enabled = lshadow
			omni.shadow_bias = 0.03
			_stage_root.add_child(omni)

	# 3. 解析镜头贝塞尔曲线
	var cam_cfg: Dictionary = cfg.get("camera", {}) as Dictionary
	_cam_fov_keys = cam_cfg.get("fov", []) as Array
	_cam_roll_keys = cam_cfg.get("roll", []) as Array
	_cam_pos_keys = cam_cfg.get("pos", []) as Array
	_cam_tgt_keys = cam_cfg.get("target", []) as Array
	_duration = float(cam_cfg.get("duration", 0.0))

	# 4. 加载 VCUT 骨骼动画包并实例化全部过场演员/载具/道具
	var cutbin_path: String = String(cfg.get("cutbin", ""))
	_load_cutbin_and_spawn_actors(cutbin_path)

	GameState.cutscene_cam_active = true
	update_scene(0.0)
	return _duration


func stop_scene(vcw: ViceCityWorld = null) -> void:
	_active_scene_id = ""
	_actors.clear()
	_timed_attachments.clear()
	_raw_cutbin = PackedByteArray()
	_cam_fov_keys = []
	_cam_roll_keys = []
	_cam_pos_keys = []
	_cam_tgt_keys = []
	_duration = 0.0
	_num_frames = 0
	GameState.cutscene_cam_roll = 0.0
	GameState.cutscene_stream_focus = Vector3.ZERO
	GameState.show_subtitle("", 0.01)
	_hide_exterior = false
	_set_indoor_environment_isolation(false)
	if _stage_root != null and is_instance_valid(_stage_root):
		_stage_root.queue_free()
	_stage_root = null
	if _mounted_vc_interior:
		_mounted_vc_interior = false
		if vcw != null and is_instance_valid(vcw) and vcw.has_method("set_active_interior"):
			vcw.call("set_active_interior", _prev_interior_id)
		_prev_interior_id = ""
	if vcw != null and is_instance_valid(vcw):
		vcw.visible = true
		if vcw.has_method("_sync_all_dynamic_landmarks"):
			vcw.call("_sync_all_dynamic_landmarks", true)
	var pl: Node3D = GameState.player as Node3D
	if pl != null and is_instance_valid(pl):
		pl.visible = true


func update_scene(time_sec: float) -> void:
	if _active_scene_id == "" or _stage_root == null or not is_instance_valid(_stage_root):
		return
	var t: float = maxf(0.0, time_sec)
	_evaluate_actors(t)
	for att: Dictionary in _timed_attachments:
		var att_node: Node3D = att.get("node", null) as Node3D
		if att_node != null and is_instance_valid(att_node):
			att_node.visible = (t >= float(att.get("t_start", 0.0)))
	_evaluate_camera(t)


static func resolve_tommy_cutscene_model(scene_id: String) -> String:
	if INTRO_LOCKED_OUTFIT_SCENES.has(scene_id):
		return "cs_tommy.glb"
	if scene_id in ["bank_3a", "bank_3b"]:
		return "cs_tommy7.glb"
	var t_prof: Dictionary = GameState.protagonist_profiles.get("tommy", {}) as Dictionary
	var o_idx: int = posmod(int(t_prof.get("outfit_idx", 0)), TOMMY_CUTSCENE_OUTFIT_GLBS.size())
	return TOMMY_CUTSCENE_OUTFIT_GLBS[o_idx]


func _load_cutbin_and_spawn_actors(res_path: String) -> void:
	_raw_cutbin = PackedByteArray()
	_timed_attachments.clear()
	if FileAccess.file_exists(res_path):
		_raw_cutbin = FileAccess.get_file_as_bytes(res_path)
	else:
		var abs_p: String = ProjectSettings.globalize_path(res_path)
		if FileAccess.file_exists(abs_p):
			_raw_cutbin = FileAccess.get_file_as_bytes(abs_p)
	if _raw_cutbin.size() < 24:
		return
	if _raw_cutbin[0] != 0x56 or _raw_cutbin[1] != 0x43 or _raw_cutbin[2] != 0x55 or _raw_cutbin[3] != 0x54:
		return

	var ver: int = _raw_cutbin.decode_u32(4)
	if ver != 1:
		return
	_fps = _raw_cutbin.decode_float(8)
	_num_frames = _raw_cutbin.decode_u32(12)
	var anim_dur: float = _raw_cutbin.decode_float(16)
	if _duration <= 0.0:
		_duration = anim_dur
	var n_actors: int = _raw_cutbin.decode_u32(20)
	var cur: int = 24
	var skel_by_actor: Dictionary = {}

	for _ai: int in range(n_actors):
		var aid_len: int = _raw_cutbin.decode_u16(cur)
		cur += 2
		var actor_id: String = _raw_cutbin.slice(cur, cur + aid_len).get_string_from_utf8()
		cur += aid_len

		var mf_len: int = _raw_cutbin.decode_u16(cur)
		cur += 2
		var model_file: String = _raw_cutbin.slice(cur, cur + mf_len).get_string_from_utf8()
		cur += mf_len
		if model_file == "cs_tommy.glb":
			model_file = resolve_tommy_cutscene_model(_active_scene_id)

		var n_bones: int = _raw_cutbin.decode_u32(cur)
		cur += 4

		var inst: Node3D = VCAssetLoader.load_gltf_node(MODELS_DIR + model_file, true)
		if inst == null and model_file != "cs_tommy.glb" and model_file.begins_with("cs_tommy"):
			inst = VCAssetLoader.load_gltf_node(MODELS_DIR + "cs_tommy.glb", true)
		var skel: Skeleton3D = null
		if inst != null:
			inst.name = "Actor_" + actor_id
			_configure_meshes_for_cutscene(inst, true)
			_stage_root.add_child(inst)
			skel = _find_skeleton(inst)
			if skel != null:
				skel_by_actor[actor_id.to_lower()] = skel

		# 紧凑骨骼索引表：每根骨骼 5 个 int32 (skel_idx, tk, rk, t_off, r_off)
		var bone_table := PackedInt32Array()
		bone_table.resize(n_bones * 5)
		for bi: int in range(n_bones):
			var bn_len: int = _raw_cutbin.decode_u16(cur)
			cur += 2
			var bname: String = _raw_cutbin.slice(cur, cur + bn_len).get_string_from_utf8()
			cur += bn_len
			var tk: int = _raw_cutbin.decode_u32(cur)
			var rk: int = _raw_cutbin.decode_u32(cur + 4)
			var t_off: int = _raw_cutbin.decode_u32(cur + 8)
			var r_off: int = _raw_cutbin.decode_u32(cur + 12)
			cur += 16
			var s_idx: int = -1
			if skel != null:
				s_idx = skel.find_bone(bname)
				if s_idx < 0 and not bname.begins_with("Root_"):
					s_idx = skel.find_bone("Root_" + bname)
				if s_idx < 0 and bname.begins_with("Root_"):
					s_idx = skel.find_bone(bname.substr(5))
				if s_idx < 0 and CUTSCENE_BONE_ALIASES.has(bname):
					var cs_alias: String = String(CUTSCENE_BONE_ALIASES[bname])
					s_idx = skel.find_bone(cs_alias)
					if s_idx < 0 and not cs_alias.begins_with("Root_"):
						s_idx = skel.find_bone("Root_" + cs_alias)
			var base: int = bi * 5
			bone_table[base] = s_idx
			bone_table[base + 1] = tk
			bone_table[base + 2] = rk
			bone_table[base + 3] = t_off
			bone_table[base + 4] = r_off

		if inst != null and skel != null:
			_actors.append({
				"id": actor_id,
				"model": model_file,
				"node": inst,
				"skel": skel,
				"n_bones": n_bones,
				"table": bone_table,
			})

	if SCENE_STATIC_PROPS.has(_active_scene_id):
		var sp_list: Array = SCENE_STATIC_PROPS[_active_scene_id] as Array
		for sp_v: Variant in sp_list:
			var sp_d: Dictionary = sp_v as Dictionary
			var sp_node: Node3D = VCAssetLoader.load_gltf_node(String(sp_d.get("glb", "")), true)
			if sp_node != null:
				sp_node.position = sp_d.get("pos", Vector3.ZERO) as Vector3
				sp_node.rotation_degrees = sp_d.get("rot_deg", Vector3.ZERO) as Vector3
				_configure_meshes_for_cutscene(sp_node, false)
				_stage_root.add_child(sp_node)

	if SCENE_SOCKET_ATTACHMENTS.has(_active_scene_id):
		var att_list: Array = SCENE_SOCKET_ATTACHMENTS[_active_scene_id] as Array
		for att_v: Variant in att_list:
			var att_d: Dictionary = att_v as Dictionary
			var tgt_aid: String = String(att_d.get("actor", "")).to_lower()
			if not skel_by_actor.has(tgt_aid):
				continue
			var tgt_skel: Skeleton3D = skel_by_actor[tgt_aid] as Skeleton3D
			var want_bone: String = String(att_d.get("bone", ""))
			var b_idx: int = tgt_skel.find_bone(want_bone)
			if b_idx < 0 and not want_bone.begins_with("Root_"):
				b_idx = tgt_skel.find_bone("Root_" + want_bone)
			if b_idx < 0 and want_bone.begins_with("Root_"):
				b_idx = tgt_skel.find_bone(want_bone.substr(5))
			if b_idx < 0 and CUTSCENE_BONE_ALIASES.has(want_bone):
				var want_alias: String = String(CUTSCENE_BONE_ALIASES[want_bone])
				b_idx = tgt_skel.find_bone(want_alias)
				if b_idx < 0 and not want_alias.begins_with("Root_"):
					b_idx = tgt_skel.find_bone("Root_" + want_alias)
			if b_idx < 0:
				continue
			var prop_node: Node3D = VCAssetLoader.load_gltf_node(String(att_d.get("glb", "")), true)
			if prop_node == null:
				continue
			_configure_meshes_for_cutscene(prop_node, true)
			prop_node.position = att_d.get("pos", Vector3.ZERO) as Vector3
			if att_d.has("quat"):
				prop_node.quaternion = att_d.get("quat") as Quaternion
			else:
				prop_node.rotation_degrees = att_d.get("rot_deg", Vector3.ZERO) as Vector3
			var ba := BoneAttachment3D.new()
			ba.bone_name = tgt_skel.get_bone_name(b_idx)
			ba.bone_idx = b_idx
			ba.add_child(prop_node)
			tgt_skel.add_child(ba)
			var ts: float = float(att_d.get("t_start", 0.0))
			ba.visible = (ts <= 0.0)
			_timed_attachments.append({"node": ba, "t_start": ts})


func _evaluate_actors(time_sec: float) -> void:
	if _num_frames <= 0 or _raw_cutbin.is_empty():
		return
	var f_pos: float = clampf(time_sec * _fps, 0.0, float(_num_frames - 1))
	var f0: int = int(floor(f_pos))
	var f1: int = mini(f0 + 1, _num_frames - 1)
	var alpha: float = f_pos - float(f0)

	for act: Dictionary in _actors:
		var node: Node3D = act["node"] as Node3D
		var skel: Skeleton3D = act["skel"] as Skeleton3D
		if node == null or not is_instance_valid(node) or skel == null:
			continue
		var n_bones: int = int(act["n_bones"])
		var tbl: PackedInt32Array = act["table"] as PackedInt32Array

		for bi: int in range(n_bones):
			var base: int = bi * 5
			var s_idx: int = tbl[base]
			if s_idx < 0:
				continue
			var tk: int = tbl[base + 1]
			var rk: int = tbl[base + 2]
			var t_off: int = tbl[base + 3]
			var r_off: int = tbl[base + 4]

			var has_p: bool = tk > 0
			var pos := Vector3.ZERO
			if tk == 1:
				pos = _decode_vec3(t_off)
			elif tk > 1:
				var i0: int = mini(f0, tk - 1)
				var i1: int = mini(f1, tk - 1)
				var p0: Vector3 = _decode_vec3(t_off + i0 * 12)
				if i0 == i1 or alpha <= 0.0001:
					pos = p0
				else:
					var p1: Vector3 = _decode_vec3(t_off + i1 * 12)
					pos = p0 if (bi == 0 and p0.distance_squared_to(p1) > 1.44) else p0.lerp(p1, alpha)

			var has_r: bool = rk > 0
			var rot := Quaternion.IDENTITY
			if rk == 1:
				rot = _decode_quat16(r_off)
			elif rk > 1:
				var j0: int = mini(f0, rk - 1)
				var j1: int = mini(f1, rk - 1)
				var q0: Quaternion = _decode_quat16(r_off + j0 * 8)
				if j0 == j1 or alpha <= 0.0001:
					rot = q0
				else:
					var q1: Quaternion = _decode_quat16(r_off + j1 * 8)
					rot = q0 if (bi == 0 and absf(q0.dot(q1)) < 0.45) else q0.slerp(q1, alpha)

			if bi == 0:
				if has_p:
					node.global_position = pos
				if has_r:
					node.quaternion = rot
				skel.set_bone_pose_position(s_idx, Vector3.ZERO)
				skel.set_bone_pose_rotation(s_idx, Quaternion.IDENTITY)
			else:
				if has_p:
					skel.set_bone_pose_position(s_idx, pos)
				if has_r:
					skel.set_bone_pose_rotation(s_idx, rot)


func _decode_vec3(byte_off: int) -> Vector3:
	return Vector3(
		_raw_cutbin.decode_float(byte_off),
		_raw_cutbin.decode_float(byte_off + 4),
		_raw_cutbin.decode_float(byte_off + 8)
	)


func _decode_quat16(byte_off: int) -> Quaternion:
	const INV_S: float = 1.0 / 32767.0
	var q := Quaternion(
		float(_raw_cutbin.decode_s16(byte_off)) * INV_S,
		float(_raw_cutbin.decode_s16(byte_off + 2)) * INV_S,
		float(_raw_cutbin.decode_s16(byte_off + 4)) * INV_S,
		float(_raw_cutbin.decode_s16(byte_off + 6)) * INV_S
	)
	return q.normalized()


func _evaluate_camera(time_sec: float) -> void:
	if _cam_pos_keys.is_empty() or _cam_tgt_keys.is_empty():
		return
	var cam_t: float = maxf(0.032, time_sec)
	var pos: Vector3 = _eval_bezier_3d(_cam_pos_keys, cam_t)
	var tgt: Vector3 = _eval_bezier_3d(_cam_tgt_keys, cam_t)
	var hfov: float = _eval_bezier_1d(_cam_fov_keys, cam_t, 54.43)
	var roll_raw: float = _eval_bezier_1d(_cam_roll_keys, cam_t, 0.0)

	# 4:3 水平视场角换算为宽屏垂直视场角，保持人物近景/全身景别构图严格一致
	var vfov: float = rad_to_deg(2.0 * atan(tan(deg_to_rad(clampf(hfov, 10.0, 120.0)) * 0.5) * 0.75))
	var roll_deg: float = fmod(roll_raw, 360.0)
	if roll_deg > 180.0:
		roll_deg -= 360.0
	elif roll_deg < -180.0:
		roll_deg += 360.0

	GameState.cutscene_cam_active = true
	GameState.cutscene_cam_pos = pos
	GameState.cutscene_cam_look = tgt
	GameState.cutscene_cam_fov = clampf(vfov, 12.0, 95.0)
	GameState.cutscene_cam_roll = deg_to_rad(roll_deg)
	GameState.cutscene_stream_focus = pos


static func _eval_bezier_1d(keys: Array, t: float, fallback: float) -> float:
	var n: int = keys.size()
	if n == 0:
		return fallback
	if n == 1 or t <= float(keys[0][0]):
		return float(keys[0][1])
	if t >= float(keys[n - 1][0]):
		return float(keys[n - 1][1])
	for i: int in range(n - 1):
		var k0: Array = keys[i] as Array
		var k1: Array = keys[i + 1] as Array
		var t0: float = float(k0[0])
		var t1: float = float(k1[0])
		if t < t1:
			var dt: float = t1 - t0
			if dt <= 0.05:
				return float(k0[1])
			var u: float = clampf((t - t0) / dt, 0.0, 1.0)
			var omt: float = 1.0 - u
			return (
				omt * omt * omt * float(k0[1])
				+ 3.0 * omt * omt * u * float(k0[3])
				+ 3.0 * omt * u * u * float(k1[2])
				+ u * u * u * float(k1[1])
			)
	return float(keys[n - 1][1])


static func _eval_bezier_3d(keys: Array, t: float) -> Vector3:
	var n: int = keys.size()
	if n == 0:
		return Vector3.ZERO
	if n == 1 or t <= float(keys[0][0]):
		return _arr_to_vec3(keys[0][1] as Array)
	if t >= float(keys[n - 1][0]):
		return _arr_to_vec3(keys[n - 1][1] as Array)
	for i: int in range(n - 1):
		var k0: Array = keys[i] as Array
		var k1: Array = keys[i + 1] as Array
		var t0: float = float(k0[0])
		var t1: float = float(k1[0])
		if t < t1:
			var dt: float = t1 - t0
			var p0: Vector3 = _arr_to_vec3(k0[1] as Array)
			if dt <= 0.05:
				return p0
			var p1: Vector3 = _arr_to_vec3(k1[1] as Array)
			var c_out0: Vector3 = _arr_to_vec3(k0[3] as Array)
			var c_in1: Vector3 = _arr_to_vec3(k1[2] as Array)
			var u: float = clampf((t - t0) / dt, 0.0, 1.0)
			var omt: float = 1.0 - u
			return (
				p0 * (omt * omt * omt)
				+ c_out0 * (3.0 * omt * omt * u)
				+ c_in1 * (3.0 * omt * u * u)
				+ p1 * (u * u * u)
			)
	return _arr_to_vec3(keys[n - 1][1] as Array)


static func _arr_to_vec3(a: Array) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


static func _find_skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n as Skeleton3D
	for c: Node in n.get_children():
		var found: Skeleton3D = _find_skeleton(c)
		if found != null:
			return found
	return null


static func _configure_meshes_for_cutscene(n: Node, expand_cull: bool, force_cull_back: bool = false) -> void:
	var next_cull_back: bool = force_cull_back or n.name.to_lower().contains("carback")
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if expand_cull:
			mi.extra_cull_margin = 64.0
			mi.custom_aabb = AABB(Vector3(-4000.0, -500.0, -4000.0), Vector3(8000.0, 1000.0, 8000.0))
		else:
			mi.extra_cull_margin = 8.0
		if mi.mesh != null:
			var scnt: int = mi.mesh.get_surface_count()
			for si: int in range(scnt):
				var mat: Material = mi.mesh.surface_get_material(si)
				if mat is StandardMaterial3D:
					var sm := mat as StandardMaterial3D
					if next_cull_back:
						sm.cull_mode = BaseMaterial3D.CULL_BACK
					if sm.emission_enabled:
						if sm.albedo_texture != null and sm.emission_texture != null:
							sm.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
							sm.emission_energy_multiplier = minf(sm.emission_energy_multiplier, 1.15)
						elif sm.albedo_texture != null:
							sm.emission_texture = sm.albedo_texture
							sm.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
							sm.emission_energy_multiplier = minf(sm.emission_energy_multiplier, 0.85)
						else:
							sm.emission_energy_multiplier = minf(sm.emission_energy_multiplier, 1.10)
	for c: Node in n.get_children():
		_configure_meshes_for_cutscene(c, expand_cull, next_cull_back)


func _set_indoor_environment_isolation(enabled: bool, amb_col: Color = Color(0.54, 0.44, 0.38), amb_energy: float = 0.58) -> void:
	var tree: SceneTree = get_tree()
	if tree == null or tree.root == null:
		return
	var dnc: Node = tree.root.find_child("DayNightController", true, false)
	if dnc != null and dnc.has_method("set_indoor_cutscene_mode"):
		dnc.call("set_indoor_cutscene_mode", enabled, amb_col, amb_energy)


func _clear_ambient_entities_near(center: Vector3, radius: float) -> void:
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var r2: float = radius * radius
	for v_node: Node in tree.get_nodes_in_group("vehicles"):
		if v_node is VehicleActor:
			var va := v_node as VehicleActor
			if va.mission_tag == "" and va.global_position.distance_squared_to(center) <= r2:
				va.queue_free()
	for p_node: Node in tree.get_nodes_in_group("npcs"):
		if p_node is NpcActor:
			var na := p_node as NpcActor
			if na.mission_tag == "" and na.global_position.distance_squared_to(center) <= r2:
				na.queue_free()

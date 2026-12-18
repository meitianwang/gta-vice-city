extends RefCounted
class_name CarMeshBuilder
## 1986 罪恶都市写实高精度 3D 载具装配系统（全系陆海空载具 GLB 精模、双层清漆车漆与特种执勤警灯配件）

static var _body_mesh_cache: Dictionary = {}
static var _glass_mesh_cache: Dictionary = {}
static var _roof_cap_cache: Dictionary = {}
static var _vc_rigs_cache: Dictionary = {}
static var _vc_rigs_loaded: bool = false
static var _veh_underbody_shadow_mat: StandardMaterial3D = null
static var _transparent_tread_mat: StandardMaterial3D = null


static func clear_cache() -> void:
	_body_mesh_cache.clear()
	_glass_mesh_cache.clear()
	_roof_cap_cache.clear()
	_prepared_veh_meshes.clear()
	_detached_part_mesh_cache.clear()
	_normalized_scratch_tex_cache.clear()
	_shattered_glass_tex = null
	_vc_rigs_cache.clear()
	_vc_rigs_loaded = false
	_veh_underbody_shadow_mat = null
	_transparent_tread_mat = null


static func get_transparent_tread_mat() -> StandardMaterial3D:
	if _transparent_tread_mat != null:
		return _transparent_tread_mat
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.0, 0.0, 0.0, 0.0)
	_transparent_tread_mat = m
	return m

const VC_VEH_DIR: String = "res://assets/vc/vehicles/"
const VC_VEH_RIGS_PATH: String = "res://assets/vc/vehicles/vc_vehicle_rigs.json"


static func _get_veh_underbody_shadow_mat() -> StandardMaterial3D:
	if _veh_underbody_shadow_mat != null:
		return _veh_underbody_shadow_mat
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for py: int in range(64):
		var dy: float = absf((float(py) - 31.5) / 31.5)
		var fy: float = clampf(1.0 - pow(maxf(0.0, (dy - 0.56) / 0.44), 1.8), 0.0, 1.0)
		for px: int in range(64):
			var dx: float = absf((float(px) - 31.5) / 31.5)
			var fx: float = clampf(1.0 - pow(maxf(0.0, (dx - 0.50) / 0.50), 1.8), 0.0, 1.0)
			img.set_pixel(px, py, Color(0.0, 0.0, 0.0, fx * fy * 0.62))
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_veh_underbody_shadow_mat = m
	return m


static func get_vc_vehicle_rig(vehicle_type: String) -> Dictionary:
	if not _vc_rigs_loaded:
		_vc_rigs_loaded = true
		var abs_p: String = ProjectSettings.globalize_path(VC_VEH_RIGS_PATH)
		if FileAccess.file_exists(abs_p):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(abs_p))
			if parsed is Dictionary:
				_vc_rigs_cache = parsed as Dictionary
	var v_file: String = _vc_resolve_vehicle_file(vehicle_type)
	var stem: String = v_file.trim_suffix(".glb").to_lower()
	if _vc_rigs_cache.has(stem):
		return _vc_rigs_cache[stem] as Dictionary
	return {}

const VC_VEHICLE_FILE_MAP: Dictionary = {
	"vipera_gt": "infernus.glb",
	"sabre_muscle": "sabretur.glb",
	"ocean_cabrio": "stinger.glb",
	"vcpd_cruiser": "police.glb",
	"vice_suv": "rancher.glb",
	"vice_taxi": "taxi.glb",
	"vice_sedan": "admiral.glb",
	"vice_heli": "maverick.glb",
	"jet_speedboat": "squalo.glb",
	"phoenix": "pheonix.glb",
	"sabre_turbo": "sabretur.glb",
	"hotring_racer": "hotring.glb",
	"hotring_a": "hotrina.glb",
	"hotring_b": "hotrinb.glb",
	"bloodring": "bloodra.glb",
	"bloodring_b": "bloodrb.glb",
	"blista_compact": "blistac.glb",
	"sentinel_xs": "sentxs.glb",
	"washington": "washing.glb",
	"esperanto": "esperant.glb",
	"greenwood": "greenwoo.glb",
	"cuban_hermes": "cuban.glb",
	"love_fist": "lovefist.glb",
	"romero": "romero.glb",
	"perennial": "peren.glb",
	"kaufman_cab": "kaufman.glb",
	"zebra_cab": "zebra.glb",
	"landstalker": "landstal.glb",
	"mesa_grande": "mesa.glb",
	"bf_injection": "bfinject.glb",
	"gang_burrito": "gangbur.glb",
	"mr_whoopee": "mrwhoop.glb",
	"top_fun": "topfun.glb",
	"spand_express": "spand.glb",
	"securicar": "securica.glb",
	"trashmaster": "trash.glb",
	"linerunner": "linerun.glb",
	"vice_cheetah": "vicechee.glb",
	"fbi_rancher": "fbiranch.glb",
	"fbi_washington": "fbicar.glb",
	"ambulance": "ambulan.glb",
	"fire_truck": "firetruk.glb",
	"barracks_ol": "barracks.glb",
	"rhino_tank": "rhino.glb",
	"pcj_600": "pcj600.glb",
	"pizza_boy": "pizzaboy.glb",
	"rc_bandit": "rcbandit.glb",
	"rc_baron": "rcbaron.glb",
	"rc_raider": "rcraider.glb",
	"rc_goblin": "rcgoblin.glb",
	"rio": "rio.glb",
	"coastguard": "coastg.glb",
	"vcn_maverick": "vcnmav.glb",
	"police_maverick": "polmav.glb",
	"sea_sparrow": "seaspar.glb",
}

const GLB_LAND_VEHICLES: Dictionary = {}


static func _enhance_glb_materials(
	node: Node,
	body_paint_mat: StandardMaterial3D,
	glass_mat: StandardMaterial3D,
	paint_color: Color,
	tint_strength: float,
	is_g63: bool,
	out_paint_mats: Array[StandardMaterial3D],
	rough_override: float = 0.22,
	metal_override: float = 0.36,
	out_all_mats: Array[Dictionary] = []
) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if mi.mesh != null:
			var sc: int = mi.mesh.get_surface_count()
			for i: int in range(sc):
				var src_mat: Material = mi.get_active_material(i)
				if src_mat == null:
					continue
				var mname: String = src_mat.resource_name.to_lower()
				if is_g63:
					if mname.contains("carpaint") or mname == "paint" or mname.contains("body_color"):
						mi.set_surface_override_material(i, body_paint_mat)
						continue
					elif mname.contains("glass"):
						mi.set_surface_override_material(i, glass_mat)
						continue
				if src_mat is StandardMaterial3D:
					var dup := src_mat.duplicate() as StandardMaterial3D
					dup.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
					var is_paint_surf: bool = false
					if is_g63:
						if mname.contains("tire") or mname.contains("wheel") or mname == "matte":
							dup.roughness = 0.78
							dup.metallic = 0.08
						elif mname.contains("chrome"):
							dup.roughness = 0.12
							dup.metallic = 0.94
						elif mname.contains("light") or mname == "lamp":
							dup.roughness = 0.08
							dup.clearcoat_enabled = true
							dup.clearcoat = 1.0
						else:
							dup.roughness = clampf(dup.roughness, 0.14, 0.55)
					else:
						dup.roughness = rough_override
						dup.metallic = metal_override
						dup.clearcoat_enabled = true
						dup.clearcoat = 1.0
						dup.clearcoat_roughness = 0.06
						if tint_strength > 0.01:
							dup.albedo_color = Color.WHITE.lerp(paint_color, tint_strength)
							out_paint_mats.append(dup)
							is_paint_surf = true
						else:
							dup.albedo_color = Color.WHITE
					mi.set_surface_override_material(i, dup)
					out_all_mats.append({
						"mat": dup,
						"base_col": dup.albedo_color,
						"base_rough": dup.roughness,
						"base_metal": dup.metallic,
						"base_cc": dup.clearcoat_enabled,
						"base_cc_rough": dup.clearcoat_roughness,
						"is_paint": is_paint_surf,
					})
	for c: Node in node.get_children():
		_enhance_glb_materials(c, body_paint_mat, glass_mat, paint_color, tint_strength, is_g63, out_paint_mats, rough_override, metal_override, out_all_mats)


static func _collect_instance_mats(node: Node, body_paint_mat: StandardMaterial3D, out_all_mats: Array[Dictionary], skip_names: Array[String] = []) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for i: int in range(mi.mesh.get_surface_count()):
				var ov: Material = mi.get_surface_override_material(i)
				if ov == body_paint_mat:
					continue
				var src_mat: Material = ov if ov != null else mi.mesh.surface_get_material(i)
				if src_mat is StandardMaterial3D:
					var mname: String = src_mat.resource_name
					if mname in skip_names:
						continue
					var dup := (src_mat as StandardMaterial3D).duplicate() as StandardMaterial3D
					mi.set_surface_override_material(i, dup)
					out_all_mats.append({
						"mat": dup,
						"base_col": dup.albedo_color,
						"base_rough": dup.roughness,
						"base_metal": dup.metallic,
						"base_cc": dup.clearcoat_enabled,
						"base_cc_rough": dup.clearcoat_roughness,
						"is_paint": false,
					})
	for c: Node in node.get_children():
		_collect_instance_mats(c, body_paint_mat, out_all_mats, skip_names)


static func _get_transform_relative_to(node: Node3D, ancestor: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var cur: Node = node
	while cur != null and cur != ancestor:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


static func _bind_glb_wheel_rig(glb_node: Node3D, visual_root: Node3D, vehicle_type: String) -> Dictionary:
	var node_names: Array[String] = []
	if vehicle_type == "sabre_muscle":
		node_names = ["wheel_fl", "wheel_fr", "wheel_rl", "wheel_rr"]
	elif vehicle_type == "vice_suv":
		node_names = ["3DWheel Front L", "3DWheel Front R", "3DWheel Rear L", "3DWheel Rear R"]
	else:
		return {}

	var found: Array[Node3D] = []
	for nm: String in node_names:
		var n: Node3D = glb_node.find_child(nm, true, false) as Node3D
		if n == null or n.get_parent() == null:
			return {}
		found.append(n)

	# 先全部计算相对 visual_root 的精确轴心与局部变换，避免重挂顺序互相影响
	var w_xfs: Array[Transform3D] = []
	var w_centers: Array[Vector3] = []
	for w_node: Node3D in found:
		var w_in_vr: Transform3D = _get_transform_relative_to(w_node, visual_root)
		var p_in_vr: Transform3D = _get_transform_relative_to(w_node.get_parent() as Node3D, visual_root)
		var w_aabb: AABB = AssetLibrary.compute_local_aabb(w_node, p_in_vr)
		var ctr_vr: Vector3 = w_aabb.position + w_aabb.size * 0.5
		if w_aabb.size.length() < 0.05:
			ctr_vr = w_in_vr.origin
		w_xfs.append(w_in_vr)
		w_centers.append(ctr_vr)

	var fl_steer: Node3D = null
	var fr_steer: Node3D = null
	var spin_pivots: Array[Node3D] = []
	var anchors: Array[MeshInstance3D] = []
	var labels: Array[String] = ["FL", "FR", "RL", "RR"]

	for idx: int in range(4):
		var w_node: Node3D = found[idx]
		var w_in_vr: Transform3D = w_xfs[idx]
		var ctr_vr: Vector3 = w_centers[idx]
		var steer_piv := Node3D.new()
		steer_piv.name = "GLBWheelSteer_" + labels[idx]
		steer_piv.position = ctr_vr
		visual_root.add_child(steer_piv)

		var spin_piv := Node3D.new()
		spin_piv.name = "GLBWheelSpin_" + labels[idx]
		steer_piv.add_child(spin_piv)

		var orig_parent: Node = w_node.get_parent()
		orig_parent.remove_child(w_node)
		spin_piv.add_child(w_node)
		w_node.transform = Transform3D(Basis.IDENTITY, -ctr_vr) * w_in_vr

		var anchor := MeshInstance3D.new()
		anchor.name = "WheelAnchor"
		spin_piv.add_child(anchor)
		anchors.append(anchor)
		spin_pivots.append(spin_piv)
		if idx == 0:
			fl_steer = steer_piv
		elif idx == 1:
			fr_steer = steer_piv

	return {
		"fl_pivot": fl_steer,
		"fr_pivot": fr_steer,
		"wheels": anchors,
		"wheel_spin_pivots": spin_pivots,
	}


static func _build_glb_land_vehicle(
	visual_root: Node3D,
	vehicle_type: String,
	sz: Vector3,
	body_paint_mat: StandardMaterial3D,
	tail_light_mat: StandardMaterial3D,
	paint_color: Color,
	has_underglow: bool,
	dark_carbon: Material,
	chrome_mat: Material,
	glass_mat: StandardMaterial3D,
	head_mat: StandardMaterial3D,
	blinker_mat: StandardMaterial3D
) -> Dictionary:
	var cfg: Dictionary = GLB_LAND_VEHICLES[vehicle_type]
	var glb_node: Node3D = AssetLibrary.instantiate_vehicle_glb(
		String(cfg["path"]),
		sz,
		float(cfg["yaw"]),
		bool(cfg["uniform"]),
		float(cfg["y_off"])
	)
	if glb_node == null:
		return {}

	glb_node.name = "VehicleGLBRoot"
	visual_root.add_child(glb_node)

	var glb_paint_mats: Array[StandardMaterial3D] = []
	var glb_all_mats: Array[Dictionary] = []
	var is_g63: bool = bool(cfg.get("g63", false))
	var tint_s: float = float(cfg.get("tint", 0.0))
	_enhance_glb_materials(glb_node, body_paint_mat, glass_mat, paint_color, tint_s, is_g63, glb_paint_mats, 0.22, 0.36, glb_all_mats)

	var cockpit_info: Dictionary = _build_cockpit_interior(visual_root, vehicle_type, sz, dark_carbon, chrome_mat)
	if cockpit_info["cockpit_root"] != null:
		(cockpit_info["cockpit_root"] as Node3D).visible = false

	var hw: float = sz.x * 0.5
	var hl: float = sz.z * 0.5
	var nose_y: float = 0.54 if vehicle_type == "vipera_gt" else (0.78 if vehicle_type == "vice_suv" else 0.62)
	var tail_y: float = 0.72 if vehicle_type == "vipera_gt" else (0.94 if vehicle_type == "vice_suv" else 0.78)

	var headlight_spots: Array[SpotLight3D] = []
	var headlight_cones: Array[MeshInstance3D] = []
	for side: float in [-1.0, 1.0]:
		var spot := SpotLight3D.new()
		spot.light_color = Color(1.0, 0.96, 0.88)
		spot.light_energy = 4.2
		spot.light_specular = 0.85
		spot.spot_range = 58.0
		spot.spot_attenuation = 1.18
		spot.spot_angle = 36.0
		spot.spot_angle_attenuation = 1.45
		spot.shadow_enabled = false
		spot.distance_fade_enabled = true
		spot.distance_fade_begin = 92.0
		spot.distance_fade_length = 28.0
		spot.position = Vector3(side * hw * 0.64, nose_y + 0.06, -hl - 0.10)
		spot.rotation_degrees = Vector3(-4.0, side * -3.0, 0.0)
		spot.visible = false
		visual_root.add_child(spot)
		headlight_spots.append(spot)

	var tail_omni := OmniLight3D.new()
	tail_omni.light_color = Color(1.0, 0.12, 0.20)
	tail_omni.light_energy = 1.05
	tail_omni.light_specular = 1.45
	tail_omni.omni_range = 6.5
	tail_omni.omni_attenuation = 1.32
	tail_omni.shadow_enabled = false
	tail_omni.distance_fade_enabled = true
	tail_omni.distance_fade_begin = 76.0
	tail_omni.distance_fade_length = 24.0
	tail_omni.position = Vector3(0.0, 0.54, hl + 0.36)
	tail_omni.visible = false
	visual_root.add_child(tail_omni)

	var siren_left_mat: StandardMaterial3D = null
	var siren_right_mat: StandardMaterial3D = null
	var siren_omni: OmniLight3D = null
	var underglow_omni: OmniLight3D = null
	var underglow_mat: StandardMaterial3D = null

	if vehicle_type == "vcpd_cruiser":
		siren_left_mat = _mat(Color(1.0, 0.12, 0.18), 0.08, 0.1, Color(1.0, 0.10, 0.16), 2.2)
		siren_right_mat = _mat(Color(0.12, 0.48, 1.0), 0.08, 0.1, Color(0.12, 0.48, 1.0), 2.2)
		_sphere(visual_root, Vector3(-0.28, sz.y + 0.06, 0.05), Vector3(0.22, 0.048, 0.10), siren_left_mat)
		_sphere(visual_root, Vector3(0.28, sz.y + 0.06, 0.05), Vector3(0.22, 0.048, 0.10), siren_right_mat)
		siren_omni = OmniLight3D.new()
		siren_omni.light_color = Color(1.0, 0.12, 0.18)
		siren_omni.light_energy = 3.8
		siren_omni.light_specular = 1.6
		siren_omni.omni_range = 18.5
		siren_omni.omni_attenuation = 1.22
		siren_omni.shadow_enabled = false
		siren_omni.distance_fade_enabled = true
		siren_omni.distance_fade_begin = 88.0
		siren_omni.distance_fade_length = 28.0
		siren_omni.position = Vector3(0.0, sz.y + 0.48, 0.05)
		siren_omni.visible = false
		visual_root.add_child(siren_omni)

	if has_underglow:
		var glow_col: Color = Color(0.05, 0.96, 0.90) if paint_color.r > 0.6 else Color(1.0, 0.22, 0.72)
		underglow_mat = _mat(glow_col, 0.15, 0.0, glow_col, 3.2)
		for ug_s: float in [-1.0, 1.0]:
			_capsule_z(visual_root, Vector3(ug_s * hw * 0.72, 0.13, 0.0), 0.020, sz.z * 0.56, underglow_mat)
		underglow_omni = OmniLight3D.new()
		underglow_omni.light_color = glow_col
		underglow_omni.light_energy = 1.95
		underglow_omni.light_specular = 1.6
		underglow_omni.omni_range = 5.8
		underglow_omni.omni_attenuation = 1.32
		underglow_omni.shadow_enabled = false
		underglow_omni.distance_fade_enabled = true
		underglow_omni.distance_fade_begin = 72.0
		underglow_omni.distance_fade_length = 22.0
		underglow_omni.position = Vector3(0.0, 0.22, 0.0)
		underglow_omni.visible = false
		visual_root.add_child(underglow_omni)

	# 优先绑定 GLB 真实独立四轮转向与滚动枢轴（ferrari_gt / g63_suv）；单网格车则使用隐形轮位锚点
	var wheel_rig: Dictionary = _bind_glb_wheel_rig(glb_node, visual_root, vehicle_type)
	var fl_pivot: Node3D = null
	var fr_pivot: Node3D = null
	var wheels: Array[MeshInstance3D] = []
	var wheel_spin_pivots: Array[Node3D] = []
	if not wheel_rig.is_empty():
		fl_pivot = wheel_rig["fl_pivot"]
		fr_pivot = wheel_rig["fr_pivot"]
		wheels = wheel_rig["wheels"]
		wheel_spin_pivots = wheel_rig["wheel_spin_pivots"]
	else:
		var wheel_r: float = 0.42 if vehicle_type == "vice_suv" else 0.35
		var wx: float = sz.x * 0.45
		var wz_front: float = -sz.z * 0.30
		var wz_rear: float = sz.z * 0.30

		fl_pivot = Node3D.new()
		fl_pivot.position = Vector3(-wx, wheel_r, wz_front)
		visual_root.add_child(fl_pivot)
		fr_pivot = Node3D.new()
		fr_pivot.position = Vector3(wx, wheel_r, wz_front)
		visual_root.add_child(fr_pivot)
		var rl_holder := Node3D.new()
		rl_holder.position = Vector3(-wx, wheel_r, wz_rear)
		visual_root.add_child(rl_holder)
		var rr_holder := Node3D.new()
		rr_holder.position = Vector3(wx, wheel_r, wz_rear)
		visual_root.add_child(rr_holder)

		for wp: Node3D in [fl_pivot, fr_pivot, rl_holder, rr_holder]:
			var anchor := MeshInstance3D.new()
			anchor.name = "WheelAnchor"
			wp.add_child(anchor)
			wheels.append(anchor)

	# 保留后备箱武器库挂架节点（仅打开后备箱时显现）与空铰链枢轴
	var door_left_pivot := Node3D.new()
	door_left_pivot.name = "DoorLeftPivot"
	door_left_pivot.position = Vector3(-hw * 0.94, 0.62, -hl * 0.22)
	visual_root.add_child(door_left_pivot)

	var door_right_pivot := Node3D.new()
	door_right_pivot.name = "DoorRightPivot"
	door_right_pivot.position = Vector3(hw * 0.94, 0.62, -hl * 0.22)
	visual_root.add_child(door_right_pivot)

	var hood_pivot := Node3D.new()
	hood_pivot.name = "HoodPivot"
	hood_pivot.position = Vector3(0.0, nose_y + 0.24, -hl * 0.38)
	visual_root.add_child(hood_pivot)

	var trunk_pivot := Node3D.new()
	trunk_pivot.name = "TrunkPivot"
	trunk_pivot.position = Vector3(0.0, tail_y + 0.08, hl * 0.56)
	visual_root.add_child(trunk_pivot)

	var trunk_bay := Node3D.new()
	trunk_bay.name = "TrunkArsenalBay"
	trunk_bay.position = Vector3(0.0, tail_y - 0.06, hl * 0.72)
	trunk_bay.visible = false
	visual_root.add_child(trunk_bay)
	var olive_bag := _mat(Color(0.22, 0.28, 0.20), 0.78, 0.08)
	var brass_warhead := _mat(Color(0.46, 0.52, 0.26), 0.45, 0.35)
	_sphere(trunk_bay, Vector3(-0.22, 0.08, 0.02), Vector3(0.22, 0.10, 0.14), olive_bag)
	_capsule_x(trunk_bay, Vector3(0.08, 0.12, -0.05), 0.022, sz.x * 0.46, dark_carbon)
	_capsule_x(trunk_bay, Vector3(0.06, 0.13, 0.08), 0.032, sz.x * 0.50, brass_warhead)

	return {
		"fl_pivot": fl_pivot,
		"fr_pivot": fr_pivot,
		"wheels": wheels,
		"wheel_spin_pivots": wheel_spin_pivots,
		"rudder_pivots": [] as Array[Node3D],
		"siren_left_mat": siren_left_mat,
		"siren_right_mat": siren_right_mat,
		"main_rotor": null,
		"tail_rotor": null,
		"rotor_blur_mat": null,
		"prop_pivots": [] as Array[Node3D],
		"head_mat": head_mat,
		"blinker_mat": blinker_mat,
		"headlight_spots": headlight_spots,
		"headlight_cones": headlight_cones,
		"tail_omni": tail_omni,
		"underglow_omni": underglow_omni,
		"underglow_mat": underglow_mat,
		"siren_omni": siren_omni,
		"glass_inst": glb_node,
		"glb_paint_mats": glb_paint_mats,
		"glb_all_mats": glb_all_mats,
		"cockpit_root": cockpit_info["cockpit_root"],
		"steering_wheel_pivot": cockpit_info["steering_wheel_pivot"],
		"driver_hands": cockpit_info["driver_hands"],
		"rpm_bar_mesh": cockpit_info["rpm_bar_mesh"],
		"center_screen_mat": cockpit_info["center_screen_mat"],
		"cockpit_eye": cockpit_info["cockpit_eye"],
		"searchlight_gimbal": null,
		"searchlight_spot": null,
		"searchlight_beam_pivot": null,
		"searchlight_beam_mat": null,
		"searchlight_ground_disc": null,
		"searchlight_disc_mat": null,
		"door_left_pivot": door_left_pivot,
		"door_right_pivot": door_right_pivot,
		"trunk_pivot": trunk_pivot,
		"trunk_bay": trunk_bay,
		"hood_pivot": hood_pivot,
	}


static func build_vehicle_visuals(
	visual_root: Node3D,
	vehicle_type: String,
	sz: Vector3,
	body_paint_mat: StandardMaterial3D,
	tail_light_mat: StandardMaterial3D,
	paint_color: Color,
	has_underglow: bool
) -> Dictionary:
	# 启用 Godot 4 原生物理汽车双层清漆反射（日落与霓虹在引擎盖曲面上呈现真实高光流动）
	body_paint_mat.albedo_color = paint_color
	body_paint_mat.metallic = 0.78
	body_paint_mat.roughness = 0.13
	body_paint_mat.clearcoat_enabled = true
	body_paint_mat.clearcoat = 1.0
	body_paint_mat.clearcoat_roughness = 0.04
	body_paint_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var dark_carbon := _mat(Color(0.08, 0.09, 0.11), 0.42, 0.45)
	var chrome_mat := _mat(Color(0.88, 0.91, 0.96), 0.12, 0.95)
	var glass_mat := _mat(Color(0.05, 0.09, 0.15), 0.05, 0.88)
	glass_mat.clearcoat_enabled = true
	glass_mat.clearcoat = 1.0
	glass_mat.clearcoat_roughness = 0.03

	var head_mat := _mat(Color(1.0, 0.97, 0.90), 0.08, 0.0, Color(1.0, 0.95, 0.84), 2.4)
	var blinker_mat := _mat(Color(1.0, 0.58, 0.10), 0.15, 0.0, Color(1.0, 0.55, 0.08), 1.8)

	var spec: Dictionary = VehicleCatalog.get_spec(vehicle_type)
	var mesh_base: String = String(spec.get("mesh_base", "vice_sedan"))
	var vcls: String = String(spec.get("visual_class", "sedan"))
	var dom: String = String(spec.get("domain", "land"))
	var is_bike_v: bool = bool(spec.get("is_bike", false))

	# 优先加载全套罪恶都市载具模型（85 款车体/摩托/直升机/快艇 + 3D 轮毂 + 清漆车漆）
	var vc_res: Dictionary = _build_vc_real_vehicle(
		visual_root, vehicle_type, vcls, dom, is_bike_v, sz,
		body_paint_mat, tail_light_mat, paint_color, has_underglow,
		dark_carbon, chrome_mat, glass_mat, head_mat, blinker_mat
	)
	if not vc_res.is_empty():
		return vc_res

	if dom == "water":
		var m_res: Dictionary = _build_marine_visuals(visual_root, mesh_base, sz, body_paint_mat, tail_light_mat, paint_color, dark_carbon, chrome_mat, glass_mat, head_mat, blinker_mat)
		_attach_class_equipment(visual_root, vcls, sz, chrome_mat, dark_carbon, m_res, vehicle_type)
		return m_res
	if dom == "air":
		var h_res: Dictionary = _build_heli_visuals(visual_root, mesh_base, sz, body_paint_mat, tail_light_mat, paint_color, dark_carbon, chrome_mat, glass_mat, head_mat, blinker_mat)
		_attach_class_equipment(visual_root, vcls, sz, chrome_mat, dark_carbon, h_res, vehicle_type)
		return h_res
	if is_bike_v:
		var b_res: Dictionary = _build_motorcycle_visuals(visual_root, mesh_base, sz, body_paint_mat, tail_light_mat, paint_color, dark_carbon, chrome_mat, glass_mat, head_mat, blinker_mat)
		_attach_class_equipment(visual_root, vcls, sz, chrome_mat, dark_carbon, b_res, vehicle_type)
		return b_res
	if vehicle_type == "rhino_tank" or vcls == "tank":
		return _build_rhino_tank_visuals(visual_root, sz, body_paint_mat, tail_light_mat, dark_carbon, chrome_mat, head_mat, blinker_mat)

	if GLB_LAND_VEHICLES.has(mesh_base):
		var glb_res: Dictionary = _build_glb_land_vehicle(
			visual_root, mesh_base, sz, body_paint_mat, tail_light_mat, paint_color,
			has_underglow, dark_carbon, chrome_mat, glass_mat, head_mat, blinker_mat
		)
		if not glb_res.is_empty():
			_attach_class_equipment(visual_root, vcls, sz, chrome_mat, dark_carbon, glb_res, vehicle_type)
			return glb_res

	_ensure_archetype_meshes(vehicle_type, sz)

	# 1. 流线曲面主车身（全车无直角方块，带宽体翼子板肩线、楔形车头与收腰侧裙）
	_mesh_inst(visual_root, _body_mesh_cache[vehicle_type], Vector3.ZERO, body_paint_mat)

	# 2. 弧面深色高反光座舱玻璃与车顶蒙皮（第一人称车内视角时自动隐藏外部深色风挡壳，露出通透风挡与精细内饰）
	var glass_inst: MeshInstance3D = null
	if _glass_mesh_cache.has(vehicle_type) and _glass_mesh_cache[vehicle_type] != null:
		glass_inst = _mesh_inst(visual_root, _glass_mesh_cache[vehicle_type], Vector3.ZERO, glass_mat)
	if _roof_cap_cache.has(vehicle_type) and _roof_cap_cache[vehicle_type] != null:
		_mesh_inst(visual_root, _roof_cap_cache[vehicle_type], Vector3.ZERO, body_paint_mat)

	var cockpit_info: Dictionary = _build_cockpit_interior(visual_root, vehicle_type, sz, dark_carbon, chrome_mat)

	var hw: float = sz.x * 0.5
	var hl: float = sz.z * 0.5

	# 3. 前碳纤维风刀/进气格栅、后扩散器（沿横向 X 紧贴前后保险杠底部）与双边镀铬圆筒排气管
	_capsule_x(visual_root, Vector3(0.0, 0.24, -hl + 0.08), 0.052, sz.x * 0.84, dark_carbon)
	_capsule_x(visual_root, Vector3(0.0, 0.26, hl - 0.08), 0.058, sz.x * 0.82, dark_carbon)

	for ex_side: float in [-1.0, 1.0]:
		var ex_x: float = ex_side * (hw * 0.52 if vehicle_type != "vipera_gt" else hw * 0.24)
		_exhaust_pipe(visual_root, Vector3(ex_x, 0.27, hl - 0.01), 0.048, 0.18, chrome_mat)
		if vehicle_type in ["vipera_gt", "sabre_muscle"]:
			_exhaust_pipe(visual_root, Vector3(ex_x + ex_side * 0.10, 0.27, hl - 0.01), 0.044, 0.18, chrome_mat)

	# 4. 流线水滴形外后视镜
	var mirror_y: float = 0.86 if vehicle_type == "vipera_gt" else (1.12 if vehicle_type == "vice_suv" else 0.95)
	var mirror_z: float = -hl * 0.24
	for m_side: float in [-1.0, 1.0]:
		var pod := _sphere(visual_root, Vector3(m_side * (hw * 0.96), mirror_y, mirror_z), Vector3(0.085, 0.048, 0.065), body_paint_mat)
		pod.rotation_degrees.y = m_side * -14.0

	# 5. 锐利斜切鹰眼 LED 前大灯组 + 真实双聚光远近光束 + 前后双闪转向灯与贯穿立体尾灯
	var nose_y: float = 0.54 if vehicle_type == "vipera_gt" else (0.76 if vehicle_type == "vice_suv" else 0.64)
	var tail_y: float = 0.72 if vehicle_type == "vipera_gt" else (0.94 if vehicle_type == "vice_suv" else 0.78)
	var headlight_spots: Array[SpotLight3D] = []
	var headlight_cones: Array[MeshInstance3D] = []

	for side: float in [-1.0, 1.0]:
		var lamp := _sphere(visual_root, Vector3(side * hw * 0.68, nose_y, -hl + 0.09), Vector3(0.20, 0.048, 0.09), head_mat)
		lamp.rotation_degrees = Vector3(12.0, side * 18.0, side * -8.0)
		var drl := _sphere(visual_root, Vector3(side * hw * 0.74, nose_y - 0.08, -hl + 0.11), Vector3(0.11, 0.022, 0.05), blinker_mat)
		drl.rotation_degrees.y = side * 18.0

		var spot := SpotLight3D.new()
		spot.light_color = Color(1.0, 0.96, 0.88)
		spot.light_energy = 3.6
		spot.light_specular = 0.68
		spot.spot_range = 54.0
		spot.spot_attenuation = 1.22
		spot.spot_angle = 35.0
		spot.spot_angle_attenuation = 1.45
		spot.shadow_enabled = false
		spot.distance_fade_enabled = true
		spot.distance_fade_begin = 88.0
		spot.distance_fade_length = 28.0
		spot.position = Vector3(side * hw * 0.66, nose_y + 0.08, -hl - 0.10)
		spot.rotation_degrees = Vector3(-4.2, side * -3.2, 0.0)
		spot.visible = false
		visual_root.add_child(spot)
		headlight_spots.append(spot)

	# 贯穿式弧形 LED 尾灯条 + 两侧宽体尾灯翼 + 后置琥珀色事故双闪转向灯 + 地面红光映射灯
	var tail_bar := _capsule_x(visual_root, Vector3(0.0, tail_y, hl - 0.045), 0.036, sz.x * 0.84, tail_light_mat)
	tail_bar.scale.z = 0.55
	for side_t: float in [-1.0, 1.0]:
		_sphere(visual_root, Vector3(side_t * hw * 0.72, tail_y, hl - 0.06), Vector3(0.16, 0.058, 0.05), tail_light_mat)
		_sphere(visual_root, Vector3(side_t * hw * 0.83, tail_y - 0.08, hl - 0.045), Vector3(0.115, 0.036, 0.055), blinker_mat)

	var tail_omni := OmniLight3D.new()
	tail_omni.light_color = Color(1.0, 0.12, 0.20)
	tail_omni.light_energy = 0.9
	tail_omni.light_specular = 1.35
	tail_omni.omni_range = 6.2
	tail_omni.omni_attenuation = 1.35
	tail_omni.shadow_enabled = false
	tail_omni.distance_fade_enabled = true
	tail_omni.distance_fade_begin = 72.0
	tail_omni.distance_fade_length = 22.0
	tail_omni.position = Vector3(0.0, 0.52, hl + 0.38)
	tail_omni.visible = false
	visual_root.add_child(tail_omni)

	# 6. 各车型专属高精度细节件
	var siren_left_mat: StandardMaterial3D = null
	var siren_right_mat: StandardMaterial3D = null
	var siren_omni: OmniLight3D = null
	var underglow_omni: OmniLight3D = null
	var underglow_mat: StandardMaterial3D = null

	match vehicle_type:
		"vipera_gt":
			# 兰博/法拉利风侧门鲨鱼腮进气道 + 鹅颈式曲面碳纤维 GT 尾翼 + 引擎百叶窗
			for s_in: float in [-1.0, 1.0]:
				var scoop := _sphere(visual_root, Vector3(s_in * (hw * 0.95), 0.62, 0.24), Vector3(0.07, 0.16, 0.42), dark_carbon)
				scoop.rotation_degrees.z = s_in * 12.0
				var strut := _capsule_y(visual_root, Vector3(s_in * hw * 0.54, 0.96, hl - 0.30), 0.024, 0.30, dark_carbon)
				strut.rotation_degrees.x = -18.0
			var wing := _sphere(visual_root, Vector3(0.0, 1.10, hl - 0.24), Vector3(hw * 0.96, 0.028, 0.19), dark_carbon)
			wing.rotation_degrees.x = 7.0
			for louvre_i: int in range(4):
				_capsule_x(visual_root, Vector3(0.0, 1.04 - float(louvre_i) * 0.045, 0.72 + float(louvre_i) * 0.24), 0.016, sz.x * 0.52, dark_carbon)

		"sabre_muscle":
			# 美式肌肉车：隆起镀铬机械增压进气鼓包 + 前后镀铬圆润保险杠 + 双赛车拉花圆弧贴条
			var blower := _sphere(visual_root, Vector3(0.0, 0.94, -0.95), Vector3(0.24, 0.11, 0.46), chrome_mat)
			blower.rotation_degrees.x = 4.0
			_sphere(visual_root, Vector3(0.0, 0.99, -1.24), Vector3(0.19, 0.065, 0.12), dark_carbon)
			_capsule_x(visual_root, Vector3(0.0, 0.38, -hl + 0.03), 0.058, sz.x * 0.92, chrome_mat)
			_capsule_x(visual_root, Vector3(0.0, 0.40, hl - 0.03), 0.058, sz.x * 0.92, chrome_mat)

		"ocean_cabrio":
			# 敞篷超跑：倾斜无框弧面挡风玻璃、双真皮运动桶椅 + 头枕、方向盘、双镀铬防滚环
			var seat_leather := _mat(Color(0.94, 0.85, 0.72), 0.58, 0.04)
			var dash_mat := _mat(Color(0.11, 0.12, 0.15), 0.48, 0.20)
			# 座舱深色内衬槽
			_sphere(visual_root, Vector3(0.0, 0.64, 0.10), Vector3(hw * 0.78, 0.16, 0.88), dash_mat)
			for s_x: float in [-0.42, 0.42]:
				# 桶椅靠背 + 坐垫 + 圆润头枕 + 镀铬防滚架圆环
				var backrest := _sphere(visual_root, Vector3(s_x, 0.84, 0.42), Vector3(0.23, 0.28, 0.09), seat_leather)
				backrest.rotation_degrees.x = -16.0
				_sphere(visual_root, Vector3(s_x, 0.64, 0.20), Vector3(0.23, 0.08, 0.24), seat_leather)
				_sphere(visual_root, Vector3(s_x, 1.12, 0.48), Vector3(0.13, 0.10, 0.065), seat_leather)
				var hoop := MeshInstance3D.new()
				var ht := TorusMesh.new()
				ht.inner_radius = 0.12
				ht.outer_radius = 0.155
				ht.rings = 16
				ht.ring_segments = 10
				hoop.mesh = ht
				hoop.material_override = chrome_mat
				hoop.position = Vector3(s_x, 1.08, 0.64)
				hoop.rotation_degrees.x = 90.0
				visual_root.add_child(hoop)

		"vcpd_cruiser":
			# VCPD 流线拦截警车：深海蓝警用侧翼涂装 + 圆管防撞推杆 + 流线低风阻红蓝爆闪警灯桥
			var vcpd_navy := _mat(Color(0.08, 0.20, 0.46), 0.22, 0.65)
			vcpd_navy.clearcoat_enabled = true
			vcpd_navy.clearcoat = 1.0
			for side_p: float in [-1.0, 1.0]:
				_sphere(visual_root, Vector3(side_p * hw * 0.96, 0.64, 0.04), Vector3(0.045, 0.22, 0.98), vcpd_navy)
			# 前置重型圆管防撞推杆
			_capsule_x(visual_root, Vector3(0.0, 0.56, -hl - 0.04), 0.036, sz.x * 0.62, dark_carbon)
			_capsule_x(visual_root, Vector3(0.0, 0.38, -hl - 0.04), 0.036, sz.x * 0.62, dark_carbon)
			for bar_x: float in [-0.36, 0.36]:
				_capsule_y(visual_root, Vector3(bar_x, 0.48, -hl - 0.05), 0.038, 0.44, dark_carbon)
			# 车顶流线型红蓝警灯荚舱
			siren_left_mat = _mat(Color(1.0, 0.12, 0.18), 0.10, 0.1, Color(1.0, 0.10, 0.16), 1.2)
			siren_right_mat = _mat(Color(0.12, 0.48, 1.0), 0.10, 0.1, Color(0.12, 0.48, 1.0), 1.2)
			_capsule_x(visual_root, Vector3(0.0, 1.46, 0.10), 0.028, 0.96, chrome_mat)
			_sphere(visual_root, Vector3(-0.30, 1.49, 0.10), Vector3(0.24, 0.055, 0.11), siren_left_mat)
			_sphere(visual_root, Vector3(0.30, 1.49, 0.10), Vector3(0.24, 0.055, 0.11), siren_right_mat)
			siren_omni = OmniLight3D.new()
			siren_omni.light_color = Color(1.0, 0.12, 0.18)
			siren_omni.light_energy = 3.2
			siren_omni.light_specular = 1.4
			siren_omni.omni_range = 17.5
			siren_omni.omni_attenuation = 1.25
			siren_omni.shadow_enabled = false
			siren_omni.distance_fade_enabled = true
			siren_omni.distance_fade_begin = 85.0
			siren_omni.distance_fade_length = 28.0
			siren_omni.position = Vector3(0.0, 1.95, 0.10)
			siren_omni.visible = false
			visual_root.add_child(siren_omni)

		"vice_suv":
			# 豪华全尺寸 SUV：铝合金车顶行李架 + 登车踏板 + 尾门全尺寸备胎罩
			for rail_s: float in [-1.0, 1.0]:
				_capsule_z(visual_root, Vector3(rail_s * hw * 0.68, 1.74, 0.28), 0.026, sz.z * 0.52, chrome_mat)
				_capsule_z(visual_root, Vector3(rail_s * hw * 0.97, 0.28, 0.0), 0.038, sz.z * 0.54, chrome_mat)
			var spare := MeshInstance3D.new()
			var sp_cyl := CylinderMesh.new()
			sp_cyl.top_radius = 0.36
			sp_cyl.bottom_radius = 0.36
			sp_cyl.height = 0.20
			sp_cyl.radial_segments = 22
			spare.mesh = sp_cyl
			spare.rotation_degrees.x = 90.0
			spare.position = Vector3(0.0, 0.96, hl + 0.04)
			spare.material_override = body_paint_mat
			visual_root.add_child(spare)

	# 7. 底盘霓虹呼吸灯管 + 真实湿滑地面霓虹浸润光源
	if has_underglow:
		var glow_col: Color = Color(0.05, 0.96, 0.90) if paint_color.r > 0.6 else Color(1.0, 0.22, 0.72)
		underglow_mat = _mat(glow_col, 0.15, 0.0, glow_col, 3.6)
		for ug_s: float in [-1.0, 1.0]:
			_capsule_z(visual_root, Vector3(ug_s * hw * 0.78, 0.15, 0.0), 0.026, sz.z * 0.64, underglow_mat)
		underglow_omni = OmniLight3D.new()
		underglow_omni.light_color = glow_col
		underglow_omni.light_energy = 1.85
		underglow_omni.light_specular = 1.5
		underglow_omni.omni_range = 5.6
		underglow_omni.omni_attenuation = 1.35
		underglow_omni.shadow_enabled = false
		underglow_omni.distance_fade_enabled = true
		underglow_omni.distance_fade_begin = 70.0
		underglow_omni.distance_fade_length = 22.0
		underglow_omni.position = Vector3(0.0, 0.24, 0.0)
		underglow_omni.visible = false
		visual_root.add_child(underglow_omni)

	# 8. 四个内凹黑色轮拱内衬 + 圆胎肩五辐镀铬合金轮毂 + 红色刹车卡钳
	var tire_mat := _mat(Color(0.07, 0.07, 0.09), 0.78, 0.06)
	var caliper_mat := _mat(Color(0.92, 0.14, 0.18), 0.28, 0.55)
	var wheel_r: float = 0.41 if vehicle_type == "vice_suv" else 0.36
	var wx: float = sz.x * 0.46
	var wz_front: float = -sz.z * 0.31
	var wz_rear: float = sz.z * 0.31

	# 深色轮拱罩消除悬空穿帮感
	for w_pos: Vector3 in [
		Vector3(-wx * 0.92, wheel_r + 0.04, wz_front),
		Vector3(wx * 0.92, wheel_r + 0.04, wz_front),
		Vector3(-wx * 0.92, wheel_r + 0.04, wz_rear),
		Vector3(wx * 0.92, wheel_r + 0.04, wz_rear),
	]:
		_sphere(visual_root, w_pos, Vector3(0.20, wheel_r * 1.06, wheel_r * 1.12), dark_carbon)

	var fl_pivot := Node3D.new()
	fl_pivot.position = Vector3(-wx, wheel_r, wz_front)
	visual_root.add_child(fl_pivot)

	var fr_pivot := Node3D.new()
	fr_pivot.position = Vector3(wx, wheel_r, wz_front)
	visual_root.add_child(fr_pivot)

	var rl_holder := Node3D.new()
	rl_holder.position = Vector3(-wx, wheel_r, wz_rear)
	visual_root.add_child(rl_holder)

	var rr_holder := Node3D.new()
	rr_holder.position = Vector3(wx, wheel_r, wz_rear)
	visual_root.add_child(rr_holder)

	var wheels: Array[MeshInstance3D] = [
		_make_alloy_wheel(fl_pivot, wheel_r, tire_mat, chrome_mat, caliper_mat, true),
		_make_alloy_wheel(fr_pivot, wheel_r, tire_mat, chrome_mat, caliper_mat, false),
		_make_alloy_wheel(rl_holder, wheel_r, tire_mat, chrome_mat, caliper_mat, true),
		_make_alloy_wheel(rr_holder, wheel_r, tire_mat, chrome_mat, caliper_mat, false),
	]

	# 9. 可真实开合的左右铰链车门、前引擎盖（撞击微翘变形）、后备箱盖（内置重武器挂架）与 VICE CITY 佛罗里达州车牌
	var body_panels: Dictionary = _build_articulated_car_panels(visual_root, vehicle_type, sz, nose_y, tail_y, body_paint_mat, dark_carbon, chrome_mat)

	return {
		"fl_pivot": fl_pivot,
		"fr_pivot": fr_pivot,
		"wheels": wheels,
		"siren_left_mat": siren_left_mat,
		"siren_right_mat": siren_right_mat,
		"main_rotor": null,
		"tail_rotor": null,
		"rotor_blur_mat": null,
		"prop_pivots": [] as Array[Node3D],
		"head_mat": head_mat,
		"blinker_mat": blinker_mat,
		"headlight_spots": headlight_spots,
		"headlight_cones": headlight_cones,
		"tail_omni": tail_omni,
		"underglow_omni": underglow_omni,
		"underglow_mat": underglow_mat,
		"siren_omni": siren_omni,
		"glass_inst": glass_inst,
		"cockpit_root": cockpit_info["cockpit_root"],
		"steering_wheel_pivot": cockpit_info["steering_wheel_pivot"],
		"driver_hands": cockpit_info["driver_hands"],
		"rpm_bar_mesh": cockpit_info["rpm_bar_mesh"],
		"center_screen_mat": cockpit_info["center_screen_mat"],
		"cockpit_eye": cockpit_info["cockpit_eye"],
		"searchlight_gimbal": null,
		"searchlight_spot": null,
		"searchlight_beam_pivot": null,
		"searchlight_beam_mat": null,
		"searchlight_ground_disc": null,
		"searchlight_disc_mat": null,
		"door_left_pivot": body_panels["door_left_pivot"],
		"door_right_pivot": body_panels["door_right_pivot"],
		"trunk_pivot": body_panels["trunk_pivot"],
		"trunk_bay": body_panels["trunk_bay"],
		"hood_pivot": body_panels["hood_pivot"],
	}


static func _build_marine_visuals(
	visual_root: Node3D,
	vehicle_type: String,
	sz: Vector3,
	body_paint_mat: StandardMaterial3D,
	tail_light_mat: StandardMaterial3D,
	paint_color: Color,
	dark_carbon: Material,
	chrome_mat: Material,
	glass_mat: Material,
	head_mat: StandardMaterial3D,
	blinker_mat: StandardMaterial3D
) -> Dictionary:
	var hw: float = sz.x * 0.5
	var hl: float = sz.z * 0.5
	var nav_red := _mat(Color(1.0, 0.16, 0.20), 0.12, 0.0, Color(1.0, 0.14, 0.18), 3.6)
	var nav_green := _mat(Color(0.14, 1.0, 0.42), 0.12, 0.0, Color(0.12, 0.98, 0.40), 3.6)

	# 赛艇与豪华游艇使用高精度写实 GLB 船体
	if vehicle_type in ["jet_speedboat", "luxury_yacht"]:
		var glb_path: String = ""
		var glb_boat: Node3D = AssetLibrary.instantiate_vehicle_glb(glb_path, sz, 180.0, false, -0.18)
		if glb_boat != null:
			glb_boat.name = "MarineGLBRoot"
			visual_root.add_child(glb_boat)
			var pm_arr: Array[StandardMaterial3D] = []
			var pm_all_boat: Array[Dictionary] = []
			_enhance_glb_materials(glb_boat, body_paint_mat, glass_mat as StandardMaterial3D, paint_color, 0.0, false, pm_arr, 0.18, 0.22, pm_all_boat)
			var cockpit_g: Dictionary = _build_cockpit_interior(visual_root, vehicle_type, sz, dark_carbon, chrome_mat)
			if cockpit_g["cockpit_root"] != null:
				(cockpit_g["cockpit_root"] as Node3D).visible = false
			var props_g: Array[Node3D] = []
			for ox: float in ([-0.44, 0.44] if vehicle_type == "jet_speedboat" else [-0.68, 0.68]):
				var p_piv := Node3D.new()
				p_piv.position = Vector3(ox, -0.10, hl - 0.15)
				visual_root.add_child(p_piv)
				for b_i: int in range(3):
					var blade := _sphere(p_piv, Vector3.ZERO, Vector3(0.16, 0.032, 0.025), chrome_mat)
					blade.rotation_degrees.z = float(b_i) * 120.0
				props_g.append(p_piv)
			_sphere(visual_root, Vector3(-hw * 0.55, 0.92, -hl * 0.45), Vector3(0.06, 0.04, 0.08), nav_red)
			_sphere(visual_root, Vector3(hw * 0.55, 0.92, -hl * 0.45), Vector3(0.06, 0.04, 0.08), nav_green)
			var bow_spot_g := SpotLight3D.new()
			bow_spot_g.light_color = Color(0.95, 0.98, 1.0)
			bow_spot_g.light_energy = 3.8
			bow_spot_g.spot_range = 56.0
			bow_spot_g.spot_angle = 32.0
			bow_spot_g.shadow_enabled = false
			bow_spot_g.distance_fade_enabled = true
			bow_spot_g.distance_fade_begin = 95.0
			bow_spot_g.distance_fade_length = 28.0
			bow_spot_g.position = Vector3(0.0, 1.05, -hl + 0.12)
			bow_spot_g.rotation_degrees = Vector3(-5.0, 0.0, 0.0)
			bow_spot_g.visible = false
			visual_root.add_child(bow_spot_g)
			return {
				"fl_pivot": null, "fr_pivot": null, "wheels": [] as Array[MeshInstance3D],
				"siren_left_mat": null, "siren_right_mat": null,
				"main_rotor": null, "tail_rotor": null, "rotor_blur_mat": null,
				"prop_pivots": props_g, "head_mat": head_mat, "blinker_mat": blinker_mat,
				"headlight_spots": [bow_spot_g] as Array[SpotLight3D], "headlight_cones": [] as Array[MeshInstance3D],
				"tail_omni": null, "underglow_omni": null, "underglow_mat": null, "siren_omni": null,
				"glass_inst": glb_boat, "glb_paint_mats": pm_arr, "glb_all_mats": pm_all_boat, "rudder_pivots": [] as Array[Node3D],
				"cockpit_root": cockpit_g["cockpit_root"],
				"steering_wheel_pivot": cockpit_g["steering_wheel_pivot"],
				"driver_hands": cockpit_g["driver_hands"],
				"rpm_bar_mesh": cockpit_g["rpm_bar_mesh"],
				"center_screen_mat": cockpit_g["center_screen_mat"],
				"cockpit_eye": cockpit_g["cockpit_eye"],
				"searchlight_gimbal": null, "searchlight_spot": null, "searchlight_beam_pivot": null,
				"searchlight_beam_mat": null, "searchlight_ground_disc": null, "searchlight_disc_mat": null,
				"door_left_pivot": null, "door_right_pivot": null, "trunk_pivot": null, "trunk_bay": null, "hood_pivot": null,
			}

	_ensure_archetype_meshes(vehicle_type, sz)

	var white_gelcoat := _mat(Color(0.97, 0.98, 1.0), 0.14, 0.28)
	white_gelcoat.clearcoat_enabled = true
	white_gelcoat.clearcoat = 1.0
	var teak_mat := _mat(Color(0.64, 0.44, 0.26), 0.62, 0.04)
	var cushion_mat := _mat(Color(0.95, 0.91, 0.85), 0.52, 0.04)
	var accent_col: Color = paint_color if paint_color.r + paint_color.g + paint_color.b < 2.6 else Color(0.06, 0.92, 0.88)
	var neon_trim := _mat(accent_col, 0.16, 0.2, accent_col, 2.8)

	var hull_mat: Material = body_paint_mat if vehicle_type in ["jet_speedboat", "swamp_airboat"] else white_gelcoat
	_mesh_inst(visual_root, _body_mesh_cache[vehicle_type], Vector3.ZERO, hull_mat)
	var glass_inst: MeshInstance3D = null
	if _glass_mesh_cache.has(vehicle_type) and _glass_mesh_cache[vehicle_type] != null:
		glass_inst = _mesh_inst(visual_root, _glass_mesh_cache[vehicle_type], Vector3.ZERO, glass_mat)
	if _roof_cap_cache.has(vehicle_type) and _roof_cap_cache[vehicle_type] != null:
		_mesh_inst(visual_root, _roof_cap_cache[vehicle_type], Vector3.ZERO, white_gelcoat)

	var cockpit_info: Dictionary = _build_cockpit_interior(visual_root, vehicle_type, sz, dark_carbon, chrome_mat)

	var props: Array[Node3D] = []
	var rudder_pivots: Array[Node3D] = []

	if vehicle_type == "swamp_airboat":
		# Grassrivers 飓风沼泽气垫船：防滑金属甲板、高位猎人双排座椅、重型防撞铁丝风扇笼、巨型四叶推进风扇与双垂尾方向舵
		var cage_steel := _mat(Color(0.22, 0.25, 0.24), 0.45, 0.78)
		var hunter_orange := _mat(Color(1.0, 0.48, 0.10), 0.32, 0.25, Color(1.0, 0.42, 0.08), 1.4)
		_sphere(visual_root, Vector3(0.0, 0.42, 0.15), Vector3(hw * 0.86, 0.08, hl * 0.78), dark_carbon)
		for sx: float in [-0.42, 0.42]:
			_capsule_y(visual_root, Vector3(sx, 0.68, 0.12), 0.04, 0.56, cage_steel)
			_sphere(visual_root, Vector3(sx, 0.94, 0.12), Vector3(0.24, 0.08, 0.24), cushion_mat)
			var ab_back := _sphere(visual_root, Vector3(sx, 1.20, 0.30), Vector3(0.23, 0.26, 0.08), cushion_mat)
			ab_back.rotation_degrees.x = -10.0
		_capsule_x(visual_root, Vector3(0.0, 0.68, -hl + 0.26), 0.036, sz.x * 0.74, cage_steel)
		for lx: float in [-0.36, 0.36]:
			_sphere(visual_root, Vector3(lx, 0.76, -hl + 0.24), Vector3(0.11, 0.09, 0.08), head_mat)
		var cage_z: float = hl - 0.52
		var cage_y: float = 1.42
		_sphere(visual_root, Vector3(0.0, 0.82, cage_z - 0.38), Vector3(0.36, 0.30, 0.44), dark_carbon)
		var shroud := MeshInstance3D.new()
		var st_tor := TorusMesh.new()
		st_tor.inner_radius = 0.86
		st_tor.outer_radius = 0.94
		st_tor.rings = 28
		st_tor.ring_segments = 12
		shroud.mesh = st_tor
		shroud.rotation_degrees.x = 90.0
		shroud.position = Vector3(0.0, cage_y, cage_z)
		shroud.material_override = cage_steel
		visual_root.add_child(shroud)
		for st_s: float in [-1.0, 1.0]:
			_capsule_between(visual_root, Vector3(st_s * hw * 0.78, 0.48, cage_z - 0.55), Vector3(st_s * 0.86, cage_y, cage_z), 0.035, cage_steel)
			_capsule_between(visual_root, Vector3(st_s * hw * 0.72, 0.48, hl - 0.12), Vector3(st_s * 0.65, cage_y + 0.62, cage_z), 0.032, cage_steel)
			var rud_piv := Node3D.new()
			rud_piv.name = "RudderPivot_%s" % ("L" if st_s < 0.0 else "R")
			rud_piv.position = Vector3(st_s * 0.44, cage_y, cage_z + 0.20)
			visual_root.add_child(rud_piv)
			var rudder := MeshInstance3D.new()
			var r_bm := BoxMesh.new()
			r_bm.size = Vector3(0.04, 1.28, 0.42)
			rudder.mesh = r_bm
			rudder.position = Vector3(0.0, 0.0, 0.14)
			rudder.material_override = hunter_orange
			rud_piv.add_child(rudder)
			rudder_pivots.append(rud_piv)
		var fan_piv := Node3D.new()
		fan_piv.position = Vector3(0.0, cage_y, cage_z - 0.04)
		visual_root.add_child(fan_piv)
		_sphere(fan_piv, Vector3.ZERO, Vector3(0.13, 0.13, 0.16), chrome_mat)
		for fb: int in range(4):
			var f_holder := Node3D.new()
			f_holder.rotation_degrees.z = float(fb) * 90.0
			fan_piv.add_child(f_holder)
			var f_blade := _sphere(f_holder, Vector3(0.44, 0.0, 0.0), Vector3(0.40, 0.075, 0.022), dark_carbon)
			f_blade.rotation_degrees.x = 18.0
			_sphere(f_holder, Vector3(0.80, 0.0, 0.0), Vector3(0.06, 0.07, 0.024), hunter_orange)
		props.append(fan_piv)
	elif vehicle_type == "jet_speedboat":
		# 流线赛艇腰线霓虹灯带 + 开放式双运动桶椅 + 方向盘 + 双舷外机螺旋桨
		for side_s: float in [-1.0, 1.0]:
			_capsule_z(visual_root, Vector3(side_s * hw * 0.95, 0.58, 0.12), 0.032, sz.z * 0.72, neon_trim)
		_sphere(visual_root, Vector3(0.0, 0.48, 0.45), Vector3(hw * 0.78, 0.12, 1.45), teak_mat)
		for sx: float in [-0.46, 0.46]:
			var back := _sphere(visual_root, Vector3(sx, 0.74, 0.52), Vector3(0.24, 0.28, 0.10), cushion_mat)
			back.rotation_degrees.x = -14.0
			_sphere(visual_root, Vector3(sx, 0.54, 0.30), Vector3(0.24, 0.09, 0.25), cushion_mat)
		_sphere(visual_root, Vector3(0.0, 0.64, 1.55), Vector3(hw * 0.72, 0.16, 0.48), cushion_mat)
		# 左红右绿航海舷灯 + 船首破浪探照灯
		_sphere(visual_root, Vector3(-hw * 0.45, 0.72, -hl * 0.68), Vector3(0.06, 0.04, 0.08), nav_red)
		_sphere(visual_root, Vector3(hw * 0.45, 0.72, -hl * 0.68), Vector3(0.06, 0.04, 0.08), nav_green)
		_sphere(visual_root, Vector3(0.0, 0.68, -hl + 0.22), Vector3(0.14, 0.05, 0.12), head_mat)
		# 双尾置大马力舷外机罩与旋转螺旋桨
		for ox: float in [-0.44, 0.44]:
			_sphere(visual_root, Vector3(ox, 0.52, hl + 0.14), Vector3(0.20, 0.30, 0.26), dark_carbon)
			_capsule_y(visual_root, Vector3(ox, 0.16, hl + 0.16), 0.055, 0.52, dark_carbon)
			var p_piv := Node3D.new()
			p_piv.position = Vector3(ox, -0.05, hl + 0.30)
			visual_root.add_child(p_piv)
			for b_i: int in range(3):
				var blade := _sphere(p_piv, Vector3.ZERO, Vector3(0.16, 0.032, 0.025), chrome_mat)
				blade.rotation_degrees.z = float(b_i) * 120.0
			props.append(p_piv)
	else:
		# Marquis 豪华双层游艇：柚木后游泳平台、前甲板日光浴双躺垫、不锈钢船首护栏、飞桥雷达拱架与水下霓虹尾灯
		_sphere(visual_root, Vector3(0.0, 0.42, hl - 0.55), Vector3(hw * 0.88, 0.08, 0.92), teak_mat)
		for side_y: float in [-1.0, 1.0]:
			_capsule_z(visual_root, Vector3(side_y * hw * 0.96, 0.84, 0.0), 0.042, sz.z * 0.80, body_paint_mat)
			_capsule_z(visual_root, Vector3(side_y * hw * 0.72, 1.38, -hl * 0.46), 0.024, sz.z * 0.38, chrome_mat)
		for sun_x: float in [-0.52, 0.52]:
			_sphere(visual_root, Vector3(sun_x, 1.18, -hl * 0.42), Vector3(0.38, 0.08, 0.95), cushion_mat)
		# 飞桥流线型雷达拱门 + 旋转海事雷达横杆
		for arch_s: float in [-1.0, 1.0]:
			var pillar := _capsule_y(visual_root, Vector3(arch_s * hw * 0.58, 2.38, 0.95), 0.065, 0.96, white_gelcoat)
			pillar.rotation_degrees.x = 18.0
		_sphere(visual_root, Vector3(0.0, 2.82, 1.08), Vector3(hw * 0.66, 0.075, 0.34), white_gelcoat)
		_capsule_x(visual_root, Vector3(0.0, 2.90, 1.08), 0.032, hw * 1.15, neon_trim)
		var radar_piv := Node3D.new()
		radar_piv.position = Vector3(0.0, 3.02, 1.08)
		visual_root.add_child(radar_piv)
		_capsule_x(radar_piv, Vector3.ZERO, 0.045, 0.92, white_gelcoat)
		props.append(radar_piv)
		# 航海灯与水下绿松石氛围尾灯
		_sphere(visual_root, Vector3(-hw * 0.62, 1.95, -0.35), Vector3(0.07, 0.05, 0.10), nav_red)
		_sphere(visual_root, Vector3(hw * 0.62, 1.95, -0.35), Vector3(0.07, 0.05, 0.10), nav_green)
		_capsule_x(visual_root, Vector3(0.0, 0.22, hl - 0.08), 0.055, sz.x * 0.72, neon_trim)
		_capsule_x(visual_root, Vector3(0.0, 0.68, hl - 0.12), 0.038, sz.x * 0.68, tail_light_mat)
		for px: float in [-0.68, 0.68]:
			var yp := Node3D.new()
			yp.position = Vector3(px, -0.18, hl - 0.45)
			visual_root.add_child(yp)
			for bi: int in range(3):
				var b := _sphere(yp, Vector3.ZERO, Vector3(0.22, 0.04, 0.03), chrome_mat)
				b.rotation_degrees.z = float(bi) * 120.0
			props.append(yp)

	var bow_spot := SpotLight3D.new()
	bow_spot.light_color = Color(0.95, 0.98, 1.0)
	bow_spot.light_energy = 3.4
	bow_spot.spot_range = 52.0
	bow_spot.spot_angle = 32.0
	bow_spot.shadow_enabled = false
	bow_spot.distance_fade_enabled = true
	bow_spot.distance_fade_begin = 90.0
	bow_spot.distance_fade_length = 28.0
	bow_spot.position = Vector3(0.0, 0.95, -hl + 0.15)
	bow_spot.rotation_degrees = Vector3(-5.0, 0.0, 0.0)
	bow_spot.visible = false
	visual_root.add_child(bow_spot)
	var marine_spots: Array[SpotLight3D] = [bow_spot]

	return {
		"fl_pivot": null,
		"fr_pivot": null,
		"wheels": [] as Array[MeshInstance3D],
		"siren_left_mat": null,
		"siren_right_mat": null,
		"main_rotor": null,
		"tail_rotor": null,
		"rotor_blur_mat": null,
		"prop_pivots": props,
		"rudder_pivots": rudder_pivots,
		"head_mat": head_mat,
		"blinker_mat": blinker_mat,
		"headlight_spots": marine_spots,
		"headlight_cones": [] as Array[MeshInstance3D],
		"tail_omni": null,
		"underglow_omni": null,
		"underglow_mat": null,
		"siren_omni": null,
		"glass_inst": glass_inst,
		"cockpit_root": cockpit_info["cockpit_root"],
		"steering_wheel_pivot": cockpit_info["steering_wheel_pivot"],
		"driver_hands": cockpit_info["driver_hands"],
		"rpm_bar_mesh": cockpit_info["rpm_bar_mesh"],
		"center_screen_mat": cockpit_info["center_screen_mat"],
		"cockpit_eye": cockpit_info["cockpit_eye"],
		"searchlight_gimbal": null,
		"searchlight_spot": null,
		"searchlight_beam_pivot": null,
		"searchlight_beam_mat": null,
		"searchlight_ground_disc": null,
		"searchlight_disc_mat": null,
		"door_left_pivot": null,
		"door_right_pivot": null,
		"trunk_pivot": null,
		"trunk_bay": null,
		"hood_pivot": null,
	}


static func _build_heli_visuals(
	visual_root: Node3D,
	vehicle_type: String,
	sz: Vector3,
	body_paint_mat: StandardMaterial3D,
	tail_light_mat: StandardMaterial3D,
	paint_color: Color,
	dark_carbon: Material,
	chrome_mat: Material,
	glass_mat: Material,
	head_mat: StandardMaterial3D,
	blinker_mat: StandardMaterial3D
) -> Dictionary:
	var is_attack_heli: bool = (vehicle_type in ["hunter", "attack_heli"])
	var is_vcpd_heli: bool = (vehicle_type == "vcpd_heli")
	var hw: float = sz.x * 0.5
	var hl: float = sz.z * 0.5

	# 高精度 GLB 警用/民用/武装直升机（保留旋转旋翼、警灯爆闪与夜间探照灯光束系统）
	var heli_glb_path: String = ""
	var heli_glb: Node3D = AssetLibrary.instantiate_vehicle_glb(heli_glb_path, sz, 180.0, true, 0.0)
	if heli_glb != null:
		heli_glb.name = "HeliGLBRoot"
		visual_root.add_child(heli_glb)
		var pm_h: Array[StandardMaterial3D] = []
		var pm_all_h: Array[Dictionary] = []
		var h_tint: float = 0.72 if is_attack_heli else 0.0
		var h_col: Color = Color(0.24, 0.27, 0.30) if is_attack_heli else paint_color
		_enhance_glb_materials(heli_glb, body_paint_mat, glass_mat as StandardMaterial3D, h_col, h_tint, false, pm_h, 0.32 if is_attack_heli else 0.22, 0.42, pm_all_h)
		var cockpit_h: Dictionary = _build_cockpit_interior(visual_root, vehicle_type, sz, dark_carbon, chrome_mat)
		if cockpit_h["cockpit_root"] != null:
			(cockpit_h["cockpit_root"] as Node3D).visible = false

		var siren_left_h: StandardMaterial3D = null
		var siren_right_h: StandardMaterial3D = null
		var siren_omni_h: OmniLight3D = null
		if is_vcpd_heli:
			siren_left_h = _mat(Color(1.0, 0.12, 0.18), 0.08, 0.1, Color(1.0, 0.10, 0.16), 3.6)
			siren_right_h = _mat(Color(0.14, 0.50, 1.0), 0.08, 0.1, Color(0.14, 0.50, 1.0), 3.6)
			_sphere(visual_root, Vector3(-0.46, 0.38, -0.80), Vector3(0.16, 0.06, 0.12), siren_left_h)
			_sphere(visual_root, Vector3(0.46, 0.38, -0.80), Vector3(0.16, 0.06, 0.12), siren_right_h)
			siren_omni_h = OmniLight3D.new()
			siren_omni_h.light_color = Color(1.0, 0.12, 0.18)
			siren_omni_h.light_energy = 3.8
			siren_omni_h.omni_range = 28.0
			siren_omni_h.omni_attenuation = 1.2
			siren_omni_h.shadow_enabled = false
			siren_omni_h.position = Vector3(0.0, 0.16, -0.80)
			siren_omni_h.visible = false
			visual_root.add_child(siren_omni_h)

		if is_attack_heli:
			for ws: float in [-1.0, 1.0]:
				_capsule_z(visual_root, Vector3(ws * (hw + 0.24), 0.68, -0.45), 0.06, 0.85, chrome_mat)
				_capsule_z(visual_root, Vector3(ws * (hw + 0.50), 0.66, -0.32), 0.12, 0.70, dark_carbon)

		var hub_y_h: float = sz.y * 0.96
		var main_rotor_h := Node3D.new()
		main_rotor_h.name = "MainRotorPivot"
		main_rotor_h.position = Vector3(0.0, hub_y_h, -0.25)
		visual_root.add_child(main_rotor_h)
		var rotor_r_h: float = 3.55 if is_attack_heli else 4.15
		var blur_mat_h := StandardMaterial3D.new()
		blur_mat_h.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		blur_mat_h.cull_mode = BaseMaterial3D.CULL_DISABLED
		blur_mat_h.roughness = 0.35
		blur_mat_h.albedo_color = Color(0.32, 0.38, 0.48, 0.0)
		var disc_h := MeshInstance3D.new()
		var d_torus_h := TorusMesh.new()
		d_torus_h.inner_radius = rotor_r_h - 0.16
		d_torus_h.outer_radius = rotor_r_h
		d_torus_h.rings = 32
		d_torus_h.ring_segments = 8
		disc_h.mesh = d_torus_h
		disc_h.material_override = blur_mat_h
		main_rotor_h.add_child(disc_h)

		var tail_rotor_h := Node3D.new()
		tail_rotor_h.name = "TailRotorPivot"
		tail_rotor_h.position = Vector3(0.12, sz.y * 0.68, hl - 0.28)
		visual_root.add_child(tail_rotor_h)
		for tb_i: int in range(4):
			var tb_m := _sphere(tail_rotor_h, Vector3.ZERO, Vector3(0.016, 0.42, 0.048), dark_carbon)
			tb_m.rotation_degrees.x = float(tb_i) * 90.0

		var nose_spot_h := SpotLight3D.new()
		nose_spot_h.light_color = Color(0.95, 0.98, 1.0)
		nose_spot_h.light_energy = 4.4
		nose_spot_h.spot_range = 78.0
		nose_spot_h.spot_angle = 28.0
		nose_spot_h.shadow_enabled = false
		nose_spot_h.distance_fade_enabled = true
		nose_spot_h.distance_fade_begin = 120.0
		nose_spot_h.distance_fade_length = 35.0
		nose_spot_h.position = Vector3(0.0, 0.42, -hl + 0.35)
		nose_spot_h.rotation_degrees = Vector3(-18.0, 0.0, 0.0)
		nose_spot_h.visible = false
		visual_root.add_child(nose_spot_h)

		var sl_info: Dictionary = {
			"searchlight_gimbal": null, "searchlight_spot": null, "searchlight_beam_pivot": null,
			"searchlight_beam_mat": null, "searchlight_ground_disc": null, "searchlight_disc_mat": null,
		}
		if is_vcpd_heli:
			sl_info = _build_heli_searchlight(visual_root, hl, dark_carbon, chrome_mat)

		return {
			"fl_pivot": null, "fr_pivot": null, "wheels": [] as Array[MeshInstance3D],
			"siren_left_mat": siren_left_h, "siren_right_mat": siren_right_h,
			"main_rotor": main_rotor_h, "tail_rotor": tail_rotor_h, "rotor_blur_mat": blur_mat_h,
			"prop_pivots": [] as Array[Node3D], "head_mat": head_mat, "blinker_mat": blinker_mat,
			"headlight_spots": [nose_spot_h] as Array[SpotLight3D], "headlight_cones": [] as Array[MeshInstance3D],
			"tail_omni": null, "underglow_omni": null, "underglow_mat": null, "siren_omni": siren_omni_h,
			"glass_inst": heli_glb, "glb_paint_mats": pm_h, "glb_all_mats": pm_all_h,
			"cockpit_root": cockpit_h["cockpit_root"],
			"steering_wheel_pivot": cockpit_h["steering_wheel_pivot"],
			"driver_hands": cockpit_h["driver_hands"],
			"rpm_bar_mesh": cockpit_h["rpm_bar_mesh"],
			"center_screen_mat": cockpit_h["center_screen_mat"],
			"cockpit_eye": cockpit_h["cockpit_eye"],
			"searchlight_gimbal": sl_info["searchlight_gimbal"],
			"searchlight_spot": sl_info["searchlight_spot"],
			"searchlight_beam_pivot": sl_info["searchlight_beam_pivot"],
			"searchlight_beam_mat": sl_info["searchlight_beam_mat"],
			"searchlight_ground_disc": sl_info["searchlight_ground_disc"],
			"searchlight_disc_mat": sl_info["searchlight_disc_mat"],
			"door_left_pivot": null, "door_right_pivot": null, "trunk_pivot": null, "trunk_bay": null, "hood_pivot": null,
		}

	_ensure_archetype_meshes(vehicle_type, sz)
	if is_attack_heli:
		body_paint_mat.roughness = 0.26
		body_paint_mat.metallic = 0.62

	# 1. 水滴流线机身 + 尾梁一体成型平滑曲面 + 弧面全景气泡风挡
	_mesh_inst(visual_root, _body_mesh_cache[vehicle_type], Vector3.ZERO, body_paint_mat)
	var glass_inst: MeshInstance3D = null
	if _glass_mesh_cache.has(vehicle_type) and _glass_mesh_cache[vehicle_type] != null:
		glass_inst = _mesh_inst(visual_root, _glass_mesh_cache[vehicle_type], Vector3.ZERO, glass_mat)
	if _roof_cap_cache.has(vehicle_type) and _roof_cap_cache[vehicle_type] != null:
		_mesh_inst(visual_root, _roof_cap_cache[vehicle_type], Vector3.ZERO, body_paint_mat)

	var cockpit_info: Dictionary = _build_cockpit_interior(visual_root, vehicle_type, sz, dark_carbon, chrome_mat)

	var accent_col: Color = Color(0.12, 0.42, 0.96) if is_vcpd_heli else (Color(1.0, 0.68, 0.14) if is_attack_heli else Color(0.08, 0.94, 0.90))
	var stripe_mat := _mat(accent_col, 0.18, 0.3, accent_col, 2.1 if is_vcpd_heli else 1.8)
	var nav_red := _mat(Color(1.0, 0.14, 0.20), 0.10, 0.0, Color(1.0, 0.12, 0.18), 4.0)
	var nav_green := _mat(Color(0.14, 1.0, 0.42), 0.10, 0.0, Color(0.12, 0.98, 0.38), 4.0)

	var siren_left_mat: StandardMaterial3D = null
	var siren_right_mat: StandardMaterial3D = null
	var siren_omni: OmniLight3D = null
	if is_vcpd_heli:
		var vcpd_navy := _mat(Color(0.06, 0.17, 0.44), 0.20, 0.62)
		vcpd_navy.clearcoat_enabled = true
		vcpd_navy.clearcoat = 1.0
		for side_p: float in [-1.0, 1.0]:
			_sphere(visual_root, Vector3(side_p * hw * 0.88, 0.64, -0.45), Vector3(0.08, 0.26, 1.28), vcpd_navy)
		_capsule_z(visual_root, Vector3(0.0, 1.32, 1.35), 0.14, 1.85, vcpd_navy)
		siren_left_mat = _mat(Color(1.0, 0.12, 0.18), 0.08, 0.1, Color(1.0, 0.10, 0.16), 3.6)
		siren_right_mat = _mat(Color(0.14, 0.50, 1.0), 0.08, 0.1, Color(0.14, 0.50, 1.0), 3.6)
		_sphere(visual_root, Vector3(-0.46, 0.36, -0.82), Vector3(0.18, 0.065, 0.14), siren_left_mat)
		_sphere(visual_root, Vector3(0.46, 0.36, -0.82), Vector3(0.18, 0.065, 0.14), siren_right_mat)
		siren_omni = OmniLight3D.new()
		siren_omni.light_color = Color(1.0, 0.12, 0.18)
		siren_omni.light_energy = 3.8
		siren_omni.omni_range = 28.0
		siren_omni.omni_attenuation = 1.2
		siren_omni.shadow_enabled = false
		siren_omni.position = Vector3(0.0, 0.15, -0.82)
		siren_omni.visible = false
		visual_root.add_child(siren_omni)

	# 2. 圆管式起落滑撬与减震支腿
	var skid_x: float = hw * 0.78
	var skid_len: float = sz.z * 0.46
	for side_sk: float in [-1.0, 1.0]:
		_capsule_z(visual_root, Vector3(side_sk * skid_x, 0.11, -0.38), 0.048, skid_len, dark_carbon)
		var tip := _capsule_y(visual_root, Vector3(side_sk * skid_x, 0.20, -0.38 - skid_len * 0.50), 0.045, 0.28, dark_carbon)
		tip.rotation_degrees.x = -48.0
		for st_z: float in [-0.95, 0.18]:
			var leg := _capsule_y(visual_root, Vector3(side_sk * skid_x * 0.82, 0.34, st_z), 0.038, 0.56, dark_carbon)
			leg.rotation_degrees.z = side_sk * 22.0

	# 3. 机身霓虹细腰线、机鼻探照灯与后掠垂直尾翼 + 水平安定面
	for side_l: float in [-1.0, 1.0]:
		_capsule_z(visual_root, Vector3(side_l * hw * 0.84, 1.06, -0.36), 0.026, sz.z * 0.36, stripe_mat)
	_sphere(visual_root, Vector3(0.0, 0.62, -hl + 0.18), Vector3(0.15, 0.08, 0.14), head_mat)
	_sphere(visual_root, Vector3(-hw * 0.86, 0.95, -0.35), Vector3(0.06, 0.05, 0.08), nav_red)
	_sphere(visual_root, Vector3(hw * 0.86, 0.95, -0.35), Vector3(0.06, 0.05, 0.08), nav_green)

	var fin_z: float = hl - 0.28
	var fin := _sphere(visual_root, Vector3(0.0, 1.72, fin_z), Vector3(0.065, 0.64, 0.36), body_paint_mat)
	fin.rotation_degrees.x = -24.0
	_sphere(visual_root, Vector3(0.0, 2.28, fin_z + 0.14), Vector3(0.07, 0.07, 0.09), tail_light_mat)
	_sphere(visual_root, Vector3(0.0, 1.38, fin_z - 0.32), Vector3(0.68, 0.038, 0.18), dark_carbon)

	# 4. 武装直升机双侧短翼 + 机鼻机炮 + 翼下火箭巢
	if is_attack_heli:
		for ws: float in [-1.0, 1.0]:
			_sphere(visual_root, Vector3(ws * (hw + 0.32), 0.78, -0.30), Vector3(0.46, 0.045, 0.22), dark_carbon)
			_capsule_z(visual_root, Vector3(ws * (hw + 0.28), 0.68, -0.45), 0.065, 0.88, chrome_mat)
			_capsule_z(visual_root, Vector3(ws * (hw + 0.56), 0.66, -0.32), 0.13, 0.74, dark_carbon)

	# 5. 顶置涡轴发动机整流罩 + 四叶主旋翼总成 + 高速半透明桨盘光环 + 尾桨
	var hub_y: float = 2.08 if is_attack_heli else 2.26
	var hub_z: float = -0.32
	_sphere(visual_root, Vector3(0.0, hub_y - 0.22, hub_z + 0.12), Vector3(0.38, 0.18, 0.74), dark_carbon)
	_capsule_y(visual_root, Vector3(0.0, hub_y, hub_z), 0.08, 0.38, chrome_mat)

	var main_rotor := Node3D.new()
	main_rotor.name = "MainRotorPivot"
	main_rotor.position = Vector3(0.0, hub_y + 0.14, hub_z)
	visual_root.add_child(main_rotor)

	var rotor_r: float = 3.55 if is_attack_heli else 4.25
	for rb: int in range(4):
		var b_holder := Node3D.new()
		b_holder.rotation_degrees.y = float(rb) * 90.0
		main_rotor.add_child(b_holder)
		var blade := _sphere(b_holder, Vector3(rotor_r * 0.52, 0.0, 0.0), Vector3(rotor_r * 0.50, 0.016, 0.115), dark_carbon)
		blade.rotation_degrees.x = 6.0
		_sphere(b_holder, Vector3(rotor_r * 0.96, 0.005, 0.0), Vector3(0.14, 0.018, 0.11), stripe_mat)

	var blur_mat := StandardMaterial3D.new()
	blur_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	blur_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	blur_mat.roughness = 0.35
	blur_mat.albedo_color = Color(0.35, 0.42, 0.52, 0.0)
	var disc := MeshInstance3D.new()
	var d_torus := TorusMesh.new()
	d_torus.inner_radius = rotor_r - 0.14
	d_torus.outer_radius = rotor_r
	d_torus.rings = 32
	d_torus.ring_segments = 8
	disc.mesh = d_torus
	disc.material_override = blur_mat
	main_rotor.add_child(disc)

	var tail_rotor := Node3D.new()
	tail_rotor.name = "TailRotorPivot"
	tail_rotor.position = Vector3(0.12, 1.66, fin_z + 0.05)
	visual_root.add_child(tail_rotor)
	for tb: int in range(4):
		var tb_m := _sphere(tail_rotor, Vector3.ZERO, Vector3(0.018, 0.46, 0.055), dark_carbon)
		tb_m.rotation_degrees.x = float(tb) * 90.0

	var nose_spot := SpotLight3D.new()
	nose_spot.light_color = Color(0.95, 0.98, 1.0)
	nose_spot.light_energy = 4.2
	nose_spot.spot_range = 75.0
	nose_spot.spot_angle = 28.0
	nose_spot.shadow_enabled = false
	nose_spot.distance_fade_enabled = true
	nose_spot.distance_fade_begin = 120.0
	nose_spot.distance_fade_length = 35.0
	nose_spot.position = Vector3(0.0, 0.42, -hl + 0.35)
	nose_spot.rotation_degrees = Vector3(-18.0, 0.0, 0.0)
	nose_spot.visible = false
	visual_root.add_child(nose_spot)
	var heli_spots: Array[SpotLight3D] = [nose_spot]

	var searchlight_info: Dictionary = {
		"searchlight_gimbal": null,
		"searchlight_spot": null,
		"searchlight_beam_pivot": null,
		"searchlight_beam_mat": null,
		"searchlight_ground_disc": null,
		"searchlight_disc_mat": null,
	}
	if is_vcpd_heli:
		searchlight_info = _build_heli_searchlight(visual_root, hl, dark_carbon, chrome_mat)

	return {
		"fl_pivot": null,
		"fr_pivot": null,
		"wheels": [] as Array[MeshInstance3D],
		"siren_left_mat": siren_left_mat,
		"siren_right_mat": siren_right_mat,
		"main_rotor": main_rotor,
		"tail_rotor": tail_rotor,
		"rotor_blur_mat": blur_mat,
		"prop_pivots": [] as Array[Node3D],
		"head_mat": head_mat,
		"blinker_mat": blinker_mat,
		"headlight_spots": heli_spots,
		"headlight_cones": [] as Array[MeshInstance3D],
		"tail_omni": null,
		"underglow_omni": null,
		"underglow_mat": null,
		"siren_omni": siren_omni,
		"glass_inst": glass_inst,
		"cockpit_root": cockpit_info["cockpit_root"],
		"steering_wheel_pivot": cockpit_info["steering_wheel_pivot"],
		"driver_hands": cockpit_info["driver_hands"],
		"rpm_bar_mesh": cockpit_info["rpm_bar_mesh"],
		"center_screen_mat": cockpit_info["center_screen_mat"],
		"cockpit_eye": cockpit_info["cockpit_eye"],
		"searchlight_gimbal": searchlight_info["searchlight_gimbal"],
		"searchlight_spot": searchlight_info["searchlight_spot"],
		"searchlight_beam_pivot": searchlight_info["searchlight_beam_pivot"],
		"searchlight_beam_mat": searchlight_info["searchlight_beam_mat"],
		"searchlight_ground_disc": searchlight_info["searchlight_ground_disc"],
		"searchlight_disc_mat": searchlight_info["searchlight_disc_mat"],
		"door_left_pivot": null,
		"door_right_pivot": null,
		"trunk_pivot": null,
		"trunk_bay": null,
		"hood_pivot": null,
	}


static func _make_alloy_wheel(parent: Node3D, radius: float, tire_mat: Material, rim_mat: Material, caliper_mat: Material, is_left: bool) -> MeshInstance3D:
	var tire_w: float = 0.27
	var rim_r: float = radius * 0.64

	# 以金属合金轮毂内桶作为旋转根节点（轮胎被打爆剥落后，裸露的 0.64R 金属钢圈与五辐轮毂仍完整高速旋转并摩擦地面冒火星！）
	var rim_barrel := MeshInstance3D.new()
	rim_barrel.name = "AlloyRimBarrel"
	var bcm := CylinderMesh.new()
	bcm.top_radius = rim_r * 0.94
	bcm.bottom_radius = rim_r * 0.94
	bcm.height = tire_w * 0.86
	bcm.radial_segments = 22
	rim_barrel.mesh = bcm
	rim_barrel.rotation_degrees.z = 90.0
	rim_barrel.material_override = rim_mat
	parent.add_child(rim_barrel)

	# 可独立打爆剥落的黑色橡胶外胎总成（含胎冠圆柱 + 双侧圆润胎肩圆环）
	var tire_rubber := Node3D.new()
	tire_rubber.name = "TireRubber"
	rim_barrel.add_child(tire_rubber)

	var tread := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius - 0.035
	cm.bottom_radius = radius - 0.035
	cm.height = tire_w
	cm.radial_segments = 24
	tread.mesh = cm
	tread.material_override = tire_mat
	tire_rubber.add_child(tread)

	# 圆润饱满的轮胎橡胶胎肩圆环（彻底消除圆柱轮胎生硬边缘）
	for side_y: float in [-tire_w * 0.36, tire_w * 0.36]:
		var shoulder := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = radius * 0.56
		tm.outer_radius = radius
		tm.rings = 22
		tm.ring_segments = 12
		shoulder.mesh = tm
		shoulder.position.y = side_y
		shoulder.scale.y = 0.42
		shoulder.material_override = tire_mat
		tire_rubber.add_child(shoulder)

	# 爆胎后残留在钢圈边缘随轮旋转的撕裂碎橡胶条（平时隐藏，爆胎瞬间显现）
	var tire_shred := Node3D.new()
	tire_shred.name = "TireShred"
	tire_shred.visible = false
	rim_barrel.add_child(tire_shred)
	for sh_i: int in range(3):
		var sh_ang: float = float(sh_i) * TAU / 3.0 + 0.35
		var flap := MeshInstance3D.new()
		var fbox := BoxMesh.new()
		fbox.size = Vector3(0.055, tire_w * 0.72, 0.095)
		flap.mesh = fbox
		flap.position = Vector3(cos(sh_ang) * (rim_r * 0.98), 0.0, sin(sh_ang) * (rim_r * 0.98))
		flap.rotation = Vector3(0.22, -sh_ang, 0.38)
		flap.material_override = tire_mat
		tire_shred.add_child(flap)

	# 轮毂内圈轴承盖 + 双侧金属轮缘唇边 + 五辐星型镀铬辐条
	var hub := MeshInstance3D.new()
	var hcm := CylinderMesh.new()
	hcm.top_radius = rim_r * 0.34
	hcm.bottom_radius = rim_r * 0.34
	hcm.height = tire_w + 0.03
	hcm.radial_segments = 14
	hub.mesh = hcm
	hub.material_override = rim_mat
	rim_barrel.add_child(hub)

	var outer_y: float = (tire_w * 0.44) if is_left else -(tire_w * 0.44)
	for lip_y: float in [outer_y, -outer_y * 0.88]:
		var lip := MeshInstance3D.new()
		var ltm := TorusMesh.new()
		ltm.inner_radius = rim_r * 0.84
		ltm.outer_radius = rim_r * 1.05
		ltm.rings = 20
		ltm.ring_segments = 10
		lip.mesh = ltm
		lip.position.y = lip_y
		lip.scale.y = 0.35
		lip.material_override = rim_mat
		rim_barrel.add_child(lip)

	for sp_i: int in range(5):
		var ang: float = float(sp_i) * TAU / 5.0
		var spoke := MeshInstance3D.new()
		var scm := CapsuleMesh.new()
		scm.radius = 0.022
		scm.height = rim_r * 1.02
		spoke.mesh = scm
		spoke.material_override = rim_mat
		var dir_y := Vector3(cos(ang), 0.0, sin(ang))
		var dir_x := Vector3(0.0, 1.0, 0.0)
		var dir_z: Vector3 = dir_x.cross(dir_y)
		spoke.transform = Transform3D(Basis(dir_x, dir_y, dir_z), dir_y * (rim_r * 0.48) + Vector3(0.0, outer_y, 0.0))
		rim_barrel.add_child(spoke)

	# 不随车轮旋转的固定红色高性能制动卡钳
	var cal_x: float = -0.05 if is_left else 0.05
	_sphere(parent, Vector3(cal_x, 0.06, 0.11), Vector3(0.045, 0.095, 0.055), caliper_mat)

	return rim_barrel


static func _ensure_archetype_meshes(vehicle_type: String, sz: Vector3) -> void:
	if _body_mesh_cache.has(vehicle_type):
		return

	var hw: float = sz.x * 0.5
	var hl: float = sz.z * 0.5

	# 每个纵向截面 station: [z_norm (-1 车头 .. +1 车尾), y_bot, y_belt, y_top, w_bot_k, w_mid_k, w_top_k]
	var body_stations: Array[Array] = []
	var glass_stations: Array[Array] = []
	var roof_stations: Array[Array] = []

	match vehicle_type:
		"vipera_gt":
			# 低趴中置引擎楔形超跑（极低扁平前鼻锥 + 宽体前后轮拱肩线 + 溜背引擎盖）
			body_stations = [
				[-1.00, 0.25, 0.40, 0.44, 0.72, 0.80, 0.62],
				[-0.90, 0.22, 0.48, 0.54, 0.86, 0.94, 0.76],
				[-0.64, 0.24, 0.66, 0.72, 0.94, 1.03, 0.84], # 前轮宽体翼子板隆起
				[-0.38, 0.21, 0.75, 0.80, 0.92, 0.97, 0.82], # 前风挡底部
				[-0.08, 0.21, 0.78, 0.82, 0.90, 0.95, 0.82], # 车门收腰段
				[ 0.22, 0.21, 0.82, 0.86, 0.92, 0.99, 0.84],
				[ 0.62, 0.25, 0.86, 0.92, 0.94, 1.04, 0.84], # 后轮宽体肌肉肩线
				[ 0.88, 0.26, 0.80, 0.86, 0.88, 0.96, 0.78],
				[ 1.00, 0.30, 0.72, 0.80, 0.78, 0.86, 0.70],
			]
			glass_stations = [
				[-0.40, 0.76, 0.78, 0.81, 0.80, 0.81, 0.76],
				[-0.06, 0.79, 1.04, 1.19, 0.80, 0.75, 0.64],
				[ 0.26, 0.82, 1.05, 1.18, 0.80, 0.74, 0.62],
				[ 0.72, 0.86, 0.94, 0.96, 0.78, 0.72, 0.58],
			]
			roof_stations = [
				[-0.05, 1.17, 1.19, 1.21, 0.62, 0.63, 0.58],
				[ 0.25, 1.16, 1.18, 1.20, 0.60, 0.61, 0.56],
			]

		"sabre_muscle":
			# 修长车头美式 Fastback 肌肉轿跑
			body_stations = [
				[-1.00, 0.30, 0.58, 0.68, 0.84, 0.90, 0.78],
				[-0.86, 0.25, 0.68, 0.78, 0.90, 0.97, 0.84],
				[-0.62, 0.26, 0.76, 0.85, 0.94, 1.02, 0.86],
				[-0.28, 0.23, 0.82, 0.89, 0.92, 0.98, 0.85],
				[ 0.10, 0.23, 0.84, 0.90, 0.92, 0.97, 0.85],
				[ 0.58, 0.26, 0.88, 0.95, 0.94, 1.03, 0.86],
				[ 0.88, 0.28, 0.82, 0.90, 0.88, 0.96, 0.80],
				[ 1.00, 0.32, 0.74, 0.84, 0.82, 0.90, 0.76],
			]
			glass_stations = [
				[-0.28, 0.86, 0.88, 0.90, 0.83, 0.83, 0.78],
				[-0.04, 0.88, 1.14, 1.32, 0.82, 0.77, 0.68],
				[ 0.32, 0.89, 1.14, 1.30, 0.82, 0.76, 0.66],
				[ 0.78, 0.92, 0.96, 0.98, 0.80, 0.74, 0.64],
			]
			roof_stations = [
				[-0.03, 1.30, 1.32, 1.35, 0.66, 0.67, 0.62],
				[ 0.31, 1.28, 1.30, 1.33, 0.64, 0.65, 0.60],
			]

		"ocean_cabrio":
			# 海滨敞篷跑车（无顶棚，修长引擎盖 + 低腰线车门 + 隆起后整流罩）
			body_stations = [
				[-1.00, 0.26, 0.46, 0.52, 0.76, 0.84, 0.68],
				[-0.86, 0.23, 0.56, 0.64, 0.88, 0.96, 0.80],
				[-0.62, 0.25, 0.70, 0.78, 0.94, 1.02, 0.85],
				[-0.32, 0.22, 0.78, 0.84, 0.92, 0.98, 0.84],
				[-0.05, 0.22, 0.74, 0.76, 0.90, 0.96, 0.84],
				[ 0.28, 0.22, 0.75, 0.77, 0.90, 0.97, 0.84],
				[ 0.62, 0.25, 0.84, 0.92, 0.94, 1.03, 0.85],
				[ 0.90, 0.27, 0.78, 0.86, 0.88, 0.95, 0.78],
				[ 1.00, 0.30, 0.70, 0.78, 0.78, 0.86, 0.70],
			]
			glass_stations = [
				[-0.36, 0.81, 0.83, 0.85, 0.82, 0.82, 0.78],
				[-0.14, 0.82, 1.04, 1.18, 0.80, 0.76, 0.70],
				[-0.10, 0.82, 1.03, 1.16, 0.78, 0.74, 0.68],
			]

		"vcpd_cruiser":
			# 现代四门运动型警用拦截轿车（Dodge Charger 流线比例）
			body_stations = [
				[-1.00, 0.28, 0.56, 0.64, 0.82, 0.90, 0.76],
				[-0.86, 0.24, 0.66, 0.76, 0.90, 0.98, 0.84],
				[-0.60, 0.25, 0.76, 0.85, 0.94, 1.02, 0.86],
				[-0.34, 0.23, 0.84, 0.91, 0.92, 0.99, 0.86],
				[ 0.12, 0.23, 0.86, 0.92, 0.92, 0.99, 0.86],
				[ 0.60, 0.25, 0.88, 0.96, 0.94, 1.02, 0.86],
				[ 0.88, 0.27, 0.84, 0.92, 0.88, 0.96, 0.80],
				[ 1.00, 0.31, 0.76, 0.86, 0.80, 0.88, 0.74],
			]
			glass_stations = [
				[-0.35, 0.88, 0.90, 0.92, 0.84, 0.84, 0.78],
				[-0.08, 0.90, 1.18, 1.39, 0.84, 0.78, 0.69],
				[ 0.38, 0.91, 1.18, 1.38, 0.84, 0.78, 0.68],
				[ 0.74, 0.93, 0.97, 0.99, 0.82, 0.76, 0.66],
			]
			roof_stations = [
				[-0.07, 1.37, 1.39, 1.42, 0.68, 0.68, 0.63],
				[ 0.37, 1.36, 1.38, 1.41, 0.67, 0.67, 0.62],
			]

		"swamp_airboat":
			# 平底宽体大沼泽地铝合金气垫船（翘头上滑撬底，轻松冲上泥滩与红树林浅洲）
			body_stations = [
				[-1.00, 0.36, 0.56, 0.62, 0.42, 0.54, 0.48],
				[-0.76, 0.10, 0.52, 0.58, 0.72, 0.86, 0.80],
				[-0.38, -0.06, 0.46, 0.52, 0.90, 0.98, 0.92],
				[ 0.18, -0.08, 0.46, 0.52, 0.94, 1.00, 0.95],
				[ 0.72, -0.06, 0.48, 0.56, 0.94, 1.00, 0.95],
				[ 1.00, -0.02, 0.50, 0.58, 0.90, 0.96, 0.92],
			]

		"jet_speedboat":
			# 深 V 破浪迈阿密赛艇（尖锐上扬船首 + 流线低风阻甲板 + 收窄船尾）
			body_stations = [
				[-1.00, 0.42, 0.72, 0.78, 0.03, 0.10, 0.06],
				[-0.82, 0.10, 0.68, 0.80, 0.18, 0.48, 0.40],
				[-0.52, -0.14, 0.64, 0.82, 0.42, 0.88, 0.76],
				[-0.18, -0.18, 0.62, 0.76, 0.56, 1.00, 0.88],
				[ 0.25, -0.18, 0.58, 0.64, 0.62, 1.02, 0.90],
				[ 0.72, -0.15, 0.60, 0.70, 0.60, 0.98, 0.86],
				[ 1.00, -0.10, 0.56, 0.68, 0.54, 0.90, 0.80],
			]
			glass_stations = [
				[-0.36, 0.74, 0.76, 0.79, 0.70, 0.72, 0.66],
				[-0.10, 0.72, 0.94, 1.06, 0.84, 0.78, 0.68],
				[ 0.08, 0.66, 0.86, 0.96, 0.86, 0.80, 0.70],
			]

		"luxury_yacht":
			# 双层流线豪华游艇（高扬外飘破浪船首 + 宽体主沙龙舱 + 柚木后甲板）
			body_stations = [
				[-1.00, 0.55, 1.18, 1.28, 0.04, 0.14, 0.10],
				[-0.80, 0.02, 1.12, 1.24, 0.24, 0.58, 0.52],
				[-0.48, -0.26, 1.06, 1.18, 0.52, 0.92, 0.86],
				[-0.08, -0.28, 1.02, 1.16, 0.68, 1.00, 0.94],
				[ 0.42, -0.26, 0.96, 1.10, 0.72, 1.00, 0.94],
				[ 0.82, -0.20, 0.78, 0.88, 0.70, 0.96, 0.90],
				[ 1.00, -0.14, 0.48, 0.56, 0.66, 0.90, 0.86],
			]
			glass_stations = [
				[-0.34, 1.12, 1.16, 1.20, 0.74, 0.74, 0.68],
				[-0.06, 1.12, 1.62, 1.98, 0.80, 0.74, 0.64],
				[ 0.46, 1.06, 1.58, 1.96, 0.80, 0.74, 0.64],
				[ 0.66, 0.98, 1.20, 1.32, 0.76, 0.70, 0.60],
			]
			roof_stations = [
				[-0.04, 1.95, 2.02, 2.10, 0.62, 0.64, 0.58],
				[ 0.48, 1.94, 2.02, 2.10, 0.62, 0.64, 0.58],
			]

		"maverick_heli", "vcpd_heli":
			# 水滴形警用/商务直升机（前部低矮座舱盆 + 全景弧面风挡罩 + 一体纤细尾梁，支持第一人称通透驾驶舱）
			body_stations = [
				[-1.00, 0.52, 0.68, 0.80, 0.16, 0.26, 0.18],
				[-0.80, 0.38, 0.72, 0.85, 0.56, 0.78, 0.66],
				[-0.44, 0.36, 0.76, 0.88, 0.80, 0.98, 0.86],
				[-0.14, 0.36, 0.82, 0.92, 0.82, 1.00, 0.88],
				[-0.04, 0.38, 1.14, 1.94, 0.82, 1.00, 0.78],
				[ 0.24, 0.56, 1.18, 1.82, 0.56, 0.72, 0.56],
				[ 0.44, 1.12, 1.34, 1.54, 0.18, 0.24, 0.18],
				[ 0.76, 1.22, 1.38, 1.52, 0.12, 0.16, 0.12],
				[ 1.00, 1.28, 1.40, 1.50, 0.08, 0.11, 0.08],
			]
			glass_stations = [
				[-0.96, 0.64, 0.78, 0.94, 0.26, 0.38, 0.28],
				[-0.68, 0.76, 1.14, 1.62, 0.68, 0.88, 0.68],
				[-0.28, 0.82, 1.26, 1.88, 0.82, 0.98, 0.76],
				[-0.03, 0.88, 1.32, 1.92, 0.80, 0.96, 0.74],
			]
			roof_stations = [
				[-0.42, 1.84, 1.88, 1.93, 0.62, 0.64, 0.56],
				[-0.04, 1.88, 1.92, 1.96, 0.68, 0.70, 0.62],
			]

		"hunter", "attack_heli":
			# AH-6 小鸟紧凑卵形战术直升机（前部低矮座舱盆 + 全景气泡风挡 + 纤细尾梁）
			body_stations = [
				[-1.00, 0.54, 0.72, 0.84, 0.18, 0.32, 0.24],
				[-0.74, 0.38, 0.74, 0.86, 0.64, 0.88, 0.74],
				[-0.34, 0.34, 0.78, 0.90, 0.82, 1.00, 0.86],
				[-0.08, 0.36, 0.84, 0.94, 0.78, 0.94, 0.82],
				[ 0.04, 0.42, 1.12, 1.78, 0.68, 0.86, 0.66],
				[ 0.30, 1.02, 1.24, 1.44, 0.20, 0.26, 0.20],
				[ 0.72, 1.14, 1.30, 1.44, 0.12, 0.16, 0.12],
				[ 1.00, 1.20, 1.32, 1.42, 0.08, 0.11, 0.08],
			]
			glass_stations = [
				[-0.96, 0.62, 0.88, 1.12, 0.30, 0.46, 0.34],
				[-0.58, 0.76, 1.14, 1.66, 0.76, 0.96, 0.74],
				[-0.18, 0.82, 1.24, 1.78, 0.82, 0.98, 0.76],
				[ 0.03, 0.88, 1.28, 1.78, 0.70, 0.86, 0.66],
			]
			roof_stations = [
				[-0.36, 1.72, 1.76, 1.80, 0.58, 0.60, 0.52],
				[ 0.02, 1.74, 1.78, 1.82, 0.62, 0.64, 0.56],
			]

		_:
			# 豪华全尺寸 SUV（饱满高腰线两厢曲面轮廓 + 倾斜 D 柱尾窗）
			body_stations = [
				[-1.00, 0.34, 0.70, 0.82, 0.84, 0.92, 0.80],
				[-0.86, 0.30, 0.82, 0.95, 0.90, 0.99, 0.86],
				[-0.60, 0.31, 0.92, 1.04, 0.94, 1.03, 0.88],
				[-0.34, 0.28, 0.98, 1.08, 0.94, 1.00, 0.88],
				[ 0.20, 0.28, 1.00, 1.09, 0.94, 1.00, 0.88],
				[ 0.62, 0.31, 1.02, 1.10, 0.94, 1.03, 0.88],
				[ 0.90, 0.32, 0.96, 1.06, 0.90, 0.98, 0.84],
				[ 1.00, 0.36, 0.88, 1.02, 0.84, 0.92, 0.80],
			]
			glass_stations = [
				[-0.35, 1.04, 1.06, 1.08, 0.86, 0.86, 0.82],
				[-0.10, 1.06, 1.42, 1.66, 0.86, 0.82, 0.75],
				[ 0.72, 1.07, 1.42, 1.65, 0.86, 0.82, 0.74],
				[ 0.94, 1.05, 1.08, 1.10, 0.82, 0.78, 0.70],
			]
			roof_stations = [
				[-0.09, 1.64, 1.66, 1.70, 0.74, 0.74, 0.70],
				[ 0.71, 1.63, 1.65, 1.69, 0.73, 0.73, 0.69],
			]

	_body_mesh_cache[vehicle_type] = _loft_automotive_sections(body_stations, hw, hl, true)
	if glass_stations.size() >= 2:
		_glass_mesh_cache[vehicle_type] = _loft_automotive_sections(glass_stations, hw, hl, true)
	if roof_stations.size() >= 2:
		_roof_cap_cache[vehicle_type] = _loft_automotive_sections(roof_stations, hw, hl, true)


static func _loft_automotive_sections(stations: Array[Array], hw: float, hl: float, cap_ends: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)

	var rings: Array[PackedVector3Array] = []
	var centers: Array[Vector3] = []

	for s: Array in stations:
		var z: float = float(s[0]) * hl
		var y_bot: float = float(s[1])
		var y_belt: float = float(s[2])
		var y_top: float = float(s[3])
		var wb: float = hw * float(s[4])
		var wm: float = hw * float(s[5])
		var wt: float = hw * float(s[6])

		var y_low_mid: float = lerpf(y_bot, y_belt, 0.46)
		var y_up_mid: float = lerpf(y_belt, y_top, 0.68)
		var crown: float = 0.026

		# 12 点圆滑对称汽车横截面（底盘 -> 侧裙 -> 饱满门板鼓面 -> 腰线肩角 -> 倾角侧窗 -> 弧拱车顶）
		var loop := PackedVector3Array([
			Vector3(0.0, y_bot, z),
			Vector3(-wb, y_bot + 0.025, z),
			Vector3(-wm, y_low_mid, z),
			Vector3(-wm * 0.985, y_belt, z),
			Vector3(-lerpf(wm, wt, 0.72), y_up_mid, z),
			Vector3(-wt * 0.65, y_top + crown * 0.55, z),
			Vector3(0.0, y_top + crown, z),
			Vector3(wt * 0.65, y_top + crown * 0.55, z),
			Vector3(lerpf(wm, wt, 0.72), y_up_mid, z),
			Vector3(wm * 0.985, y_belt, z),
			Vector3(wm, y_low_mid, z),
			Vector3(wb, y_bot + 0.025, z),
			Vector3(0.0, y_bot, z),
		])
		rings.append(loop)
		centers.append(Vector3(0.0, (y_bot + y_top) * 0.5, z))

	var r_cnt: int = rings.size()
	var seg_cnt: int = rings[0].size() - 1
	var vol_center: Vector3 = (centers[0] + centers[r_cnt - 1]) * 0.5

	for ri: int in range(r_cnt - 1):
		var inside_ref: Vector3 = (centers[ri] + centers[ri + 1]) * 0.5
		for si: int in range(seg_cnt):
			var p00: Vector3 = rings[ri][si]
			var p10: Vector3 = rings[ri][si + 1]
			var p01: Vector3 = rings[ri + 1][si]
			var p11: Vector3 = rings[ri + 1][si + 1]
			_add_tri_outward(st, p00, p10, p11, inside_ref)
			_add_tri_outward(st, p00, p11, p01, inside_ref)

	if cap_ends:
		var front_c: Vector3 = centers[0]
		var rear_c: Vector3 = centers[r_cnt - 1]
		for si: int in range(seg_cnt):
			_add_tri_outward(st, front_c, rings[0][si], rings[0][si + 1], vol_center)
			_add_tri_outward(st, rear_c, rings[r_cnt - 1][si], rings[r_cnt - 1][si + 1], vol_center)

	st.generate_normals()
	return st.commit()


static func _add_tri_outward(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, inside_pt: Vector3) -> void:
	if a.distance_squared_to(b) < 0.000001 or b.distance_squared_to(c) < 0.000001 or a.distance_squared_to(c) < 0.000001:
		return
	var n: Vector3 = Plane(a, b, c).normal
	var centroid: Vector3 = (a + b + c) * 0.333333
	if n.dot(centroid - inside_pt) < 0.0:
		st.add_vertex(a)
		st.add_vertex(c)
		st.add_vertex(b)
	else:
		st.add_vertex(a)
		st.add_vertex(b)
		st.add_vertex(c)


static func _mat(col: Color, rough: float, metal: float, emit_col: Color = Color.BLACK, emit_e: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if emit_e > 0.0:
		m.emission_enabled = true
		m.emission = emit_col
		m.emission_energy_multiplier = emit_e
	return m


static func _mesh_inst(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func _sphere(parent: Node3D, pos: Vector3, radii: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	sm.radial_segments = 20
	sm.rings = 10
	mi.mesh = sm
	mi.scale = radii
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func _capsule_x(parent: Node3D, pos: Vector3, r: float, length: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = r
	cm.height = maxf(length, r * 2.1)
	cm.radial_segments = 14
	mi.mesh = cm
	mi.rotation_degrees.z = 90.0
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func _capsule_y(parent: Node3D, pos: Vector3, r: float, length: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = r
	cm.height = maxf(length, r * 2.1)
	cm.radial_segments = 14
	mi.mesh = cm
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func _capsule_z(parent: Node3D, pos: Vector3, r: float, length: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = r
	cm.height = maxf(length, r * 2.1)
	cm.radial_segments = 14
	mi.mesh = cm
	mi.rotation_degrees.x = 90.0
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func _exhaust_pipe(parent: Node3D, pos: Vector3, r: float, length: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = length
	cm.radial_segments = 16
	cm.cap_top = false
	mi.mesh = cm
	mi.rotation_degrees.x = 90.0
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func _capsule_between(parent: Node3D, a: Vector3, b: Vector3, r: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var diff: Vector3 = b - a
	var dist: float = maxf(0.05, diff.length())
	var cm := CapsuleMesh.new()
	cm.radius = r
	cm.height = dist + r * 1.6
	cm.radial_segments = 12
	mi.mesh = cm
	var up_dir: Vector3 = diff / dist
	var ref_x := Vector3.RIGHT if absf(up_dir.dot(Vector3.RIGHT)) < 0.92 else Vector3.FORWARD
	var z_dir: Vector3 = ref_x.cross(up_dir).normalized()
	var x_dir: Vector3 = up_dir.cross(z_dir).normalized()
	mi.transform = Transform3D(Basis(x_dir, up_dir, z_dir), (a + b) * 0.5)
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func _build_cockpit_interior(
	visual_root: Node3D,
	vehicle_type: String,
	sz: Vector3,
	dark_carbon: Material,
	chrome_mat: Material
) -> Dictionary:
	var hw: float = sz.x * 0.5
	var hl: float = sz.z * 0.5

	var eye_pos := Vector3(-0.37, 1.04, 0.05)
	var wheel_pos := Vector3(-0.37, 0.84, -0.43)
	var dash_y: float = 0.81
	var dash_z: float = -0.62
	var dash_w: float = hw * 0.78
	var a_bot_x: float = hw * 0.80
	var a_bot_y: float = 0.82
	var a_bot_z: float = -0.86
	var a_top_x: float = hw * 0.62
	var a_top_y: float = 1.16
	var a_top_z: float = -0.10
	var has_header: bool = true

	match vehicle_type:
		"vipera_gt":
			eye_pos = Vector3(-0.37, 1.03, 0.05)
			wheel_pos = Vector3(-0.37, 0.84, -0.43)
			dash_y = 0.81
			dash_z = -0.64
			a_bot_z = -0.88
			a_top_y = 1.16
			a_top_z = -0.11
		"sabre_muscle":
			eye_pos = Vector3(-0.37, 1.15, 0.06)
			wheel_pos = Vector3(-0.37, 0.95, -0.38)
			dash_y = 0.90
			dash_z = -0.56
			a_bot_y = 0.90
			a_bot_z = -0.66
			a_top_y = 1.29
			a_top_z = -0.07
		"ocean_cabrio":
			eye_pos = Vector3(-0.40, 1.06, 0.08)
			wheel_pos = Vector3(-0.40, 0.88, -0.35)
			dash_y = 0.84
			dash_z = -0.54
			a_bot_y = 0.84
			a_bot_z = -0.76
			a_top_x = hw * 0.68
			a_top_y = 1.17
			a_top_z = -0.28
		"vcpd_cruiser":
			eye_pos = Vector3(-0.38, 1.20, 0.06)
			wheel_pos = Vector3(-0.38, 0.99, -0.40)
			dash_y = 0.92
			dash_z = -0.58
			a_bot_y = 0.92
			a_bot_z = -0.80
			a_top_y = 1.36
			a_top_z = -0.14
		"vice_suv":
			eye_pos = Vector3(-0.42, 1.42, 0.05)
			wheel_pos = Vector3(-0.42, 1.19, -0.42)
			dash_y = 1.10
			dash_z = -0.60
			a_bot_y = 1.10
			a_bot_z = -0.84
			a_top_x = hw * 0.70
			a_top_y = 1.62
			a_top_z = -0.20
		"jet_speedboat":
			eye_pos = Vector3(-0.46, 1.04, 0.24)
			wheel_pos = Vector3(-0.46, 0.82, -0.16)
			dash_y = 0.77
			dash_z = -0.34
			dash_w = hw * 0.72
			a_bot_y = 0.76
			a_bot_z = -1.08
			a_top_x = hw * 0.68
			a_top_y = 1.04
			a_top_z = -0.28
			has_header = false
		"swamp_airboat":
			eye_pos = Vector3(-0.42, 1.52, 0.10)
			wheel_pos = Vector3(-0.42, 1.22, -0.30)
			dash_y = 1.12
			dash_z = -0.46
			dash_w = hw * 0.66
			a_bot_y = 1.08
			a_bot_z = -0.82
			a_top_x = hw * 0.62
			a_top_y = 1.40
			a_top_z = -0.42
			has_header = false
		"luxury_yacht":
			eye_pos = Vector3(-0.52, 1.68, -0.62)
			wheel_pos = Vector3(-0.52, 1.42, -1.10)
			dash_y = 1.24
			dash_z = -1.32
			dash_w = hw * 0.70
			a_bot_x = hw * 0.72
			a_bot_y = 1.20
			a_bot_z = -1.64
			a_top_x = hw * 0.62
			a_top_y = 1.94
			a_top_z = -0.32
		"maverick_heli", "vcpd_heli":
			eye_pos = Vector3(-0.34, 1.32, -1.26)
			wheel_pos = Vector3(-0.34, 1.04, -1.68)
			dash_y = 0.91
			dash_z = -1.94
			dash_w = hw * 0.64
			a_bot_x = hw * 0.56
			a_bot_y = 0.88
			a_bot_z = -2.42
			a_top_x = hw * 0.62
			a_top_y = 1.82
			a_top_z = -1.18
		"hunter", "attack_heli":
			eye_pos = Vector3(0.0, 1.30, -0.86)
			wheel_pos = Vector3(0.0, 1.04, -1.26)
			dash_y = 0.91
			dash_z = -1.48
			dash_w = hw * 0.58
			a_bot_x = hw * 0.54
			a_bot_y = 0.88
			a_bot_z = -1.86
			a_top_x = hw * 0.60
			a_top_y = 1.72
			a_top_z = -0.78

	var cockpit_root := Node3D.new()
	cockpit_root.name = "CockpitInterior"
	visual_root.add_child(cockpit_root)

	var alcantara_mat := _mat(Color(0.08, 0.09, 0.13), 0.76, 0.06)
	var leather_tub_mat := _mat(Color(0.06, 0.07, 0.10), 0.82, 0.04)
	var trim_accent_col := Color(0.08, 0.92, 0.96) if vehicle_type != "sabre_muscle" else Color(1.0, 0.54, 0.16)
	var dash_neon_mat := _mat(trim_accent_col, 0.18, 0.1, trim_accent_col, 2.2)
	var gauge_bg_mat := _mat(Color(0.02, 0.03, 0.07), 0.16, 0.22, Color(0.03, 0.09, 0.18), 0.35)
	var gauge_cyan_mat := _mat(Color(0.14, 0.96, 0.98), 0.12, 0.0, Color(0.12, 0.94, 0.98), 2.8)
	var rpm_hot_mat := _mat(Color(1.0, 0.24, 0.68), 0.12, 0.0, Color(1.0, 0.22, 0.66), 3.1)
	var center_screen_mat := _mat(Color(0.12, 0.86, 0.96), 0.14, 0.08, Color(0.12, 0.86, 0.96), 1.65)
	var mirror_surface_mat := _mat(Color(0.62, 0.74, 0.90), 0.04, 0.96, Color(0.10, 0.16, 0.26), 0.28)

	# 1. 深炭黑翻毛皮全宽座舱内饰底盆 + 仪表主台（彻底包裹座舱内部，杜绝车身外漆颜色穿入车内底边）
	var tub_front_z: float = minf(a_bot_z + 0.03, dash_z - 0.16)
	var tub_back_z: float = eye_pos.z + 0.24
	var cabin_tub := MeshInstance3D.new()
	var ct_box := BoxMesh.new()
	ct_box.size = Vector3(dash_w * 2.08, 0.20, tub_back_z - tub_front_z)
	cabin_tub.mesh = ct_box
	cabin_tub.position = Vector3(0.0, dash_y - 0.042, (tub_front_z + tub_back_z) * 0.5)
	cabin_tub.material_override = leather_tub_mat
	cockpit_root.add_child(cabin_tub)

	# 左右车门内衬真皮肩垫 + 中央马鞍扶手台
	for door_s: float in [-1.0, 1.0]:
		_capsule_z(cockpit_root, Vector3(door_s * (dash_w + 0.02), dash_y + 0.038, (dash_z + tub_back_z) * 0.5), 0.042, (tub_back_z - dash_z) * 0.92, alcantara_mat)
	_sphere(cockpit_root, Vector3(0.0 if absf(wheel_pos.x) > 0.12 else 0.24, dash_y + 0.015, (dash_z + tub_back_z) * 0.5), Vector3(0.12, 0.055, (tub_back_z - dash_z) * 0.46), alcantara_mat)

	# 翻毛皮前仪表主台与贯穿式霓虹氛围灯带
	_sphere(cockpit_root, Vector3(0.0, dash_y + 0.042, dash_z), Vector3(dash_w * 1.02, 0.068, 0.24), alcantara_mat)
	_capsule_x(cockpit_root, Vector3(0.0, dash_y + 0.072, dash_z + 0.12), 0.006, dash_w * 1.84, dash_neon_mat)

	# 2. 驾驶员正前方弧形遮光仪表罩 + 深色 OLED 转速/车速屏 + 动态 RPM 能量条
	var cluster_x: float = wheel_pos.x
	var cluster_z: float = dash_z + 0.05
	_sphere(cockpit_root, Vector3(cluster_x, dash_y + 0.105, cluster_z), Vector3(0.19, 0.064, 0.11), alcantara_mat)

	var cluster_face := MeshInstance3D.new()
	var cf_box := BoxMesh.new()
	cf_box.size = Vector3(0.28, 0.088, 0.014)
	cluster_face.mesh = cf_box
	cluster_face.position = Vector3(cluster_x, dash_y + 0.092, cluster_z + 0.08)
	cluster_face.rotation_degrees.x = -16.0
	cluster_face.material_override = gauge_bg_mat
	cockpit_root.add_child(cluster_face)

	_capsule_x(cluster_face, Vector3(0.0, 0.024, 0.009), 0.005, 0.22, gauge_cyan_mat)

	var rpm_bar_mesh := MeshInstance3D.new()
	var rb_box := BoxMesh.new()
	rb_box.size = Vector3(0.21, 0.016, 0.008)
	rpm_bar_mesh.mesh = rb_box
	rpm_bar_mesh.position = Vector3(0.0, -0.010, 0.010)
	rpm_bar_mesh.material_override = rpm_hot_mat
	cluster_face.add_child(rpm_bar_mesh)

	# 3. 中控深色 OLED 车载电台 / GPS 悬浮屏（深色防眩玻璃基底 + 随电台变色的霓虹频谱与导航细线，不泛白过曝！）
	var console_x: float = 0.0 if absf(cluster_x) > 0.12 else 0.26
	var center_disp := MeshInstance3D.new()
	var cd_box := BoxMesh.new()
	cd_box.size = Vector3(0.24, 0.118, 0.016)
	center_disp.mesh = cd_box
	center_disp.position = Vector3(console_x, dash_y + 0.098, cluster_z + 0.09)
	center_disp.rotation_degrees = Vector3(-14.0, 11.0 if cluster_x < 0.0 else -11.0, 0.0)
	center_disp.material_override = dark_carbon
	cockpit_root.add_child(center_disp)

	var oled_face := MeshInstance3D.new()
	var of_box := BoxMesh.new()
	of_box.size = Vector3(0.222, 0.102, 0.006)
	oled_face.mesh = of_box
	oled_face.position = Vector3(0.0, 0.0, 0.007)
	oled_face.material_override = gauge_bg_mat
	center_disp.add_child(oled_face)

	# OLED 屏幕内的 FM 电台主题霓虹顶栏 + GPS 路线 + 4 根跳动频谱条
	_capsule_x(oled_face, Vector3(0.0, 0.034, 0.004), 0.0045, 0.19, center_screen_mat)
	_capsule_between(oled_face, Vector3(-0.085, -0.032, 0.004), Vector3(-0.015, 0.012, 0.004), 0.004, gauge_cyan_mat)
	for eq_i: int in range(4):
		var eq_h: float = 0.022 + float((eq_i * 2 + 1) % 3) * 0.014
		_capsule_y(oled_face, Vector3(0.025 + float(eq_i) * 0.020, -0.028 + eq_h * 0.5, 0.004), 0.0045, eq_h, center_screen_mat)

	# 4. 左右倾斜碳纤维 A 柱 + 车顶前缘遮阳眉 + 视野右上侧无边框防眩目内后视镜
	for side_a: float in [-1.0, 1.0]:
		_capsule_between(
			cockpit_root,
			Vector3(side_a * a_bot_x, a_bot_y, a_bot_z),
			Vector3(side_a * a_top_x, a_top_y, a_top_z),
			0.026,
			dark_carbon
		)

	if has_header:
		_capsule_x(cockpit_root, Vector3(0.0, a_top_y, a_top_z), 0.024, a_top_x * 2.02, dark_carbon)
		var rvm_x: float = 0.04 if cluster_x < -0.1 else 0.0
		var rvm_z: float = lerpf(a_bot_z, a_top_z, 0.62)
		var roof_mount_y: float = lerpf(a_bot_y, a_top_y, 0.88)
		var rvm_y: float = roof_mount_y - 0.052
		_capsule_y(cockpit_root, Vector3(rvm_x, (roof_mount_y + rvm_y) * 0.5 + 0.01, rvm_z), 0.008, 0.058, dark_carbon)
		var rvm_body := MeshInstance3D.new()
		var rvm_box := BoxMesh.new()
		rvm_box.size = Vector3(0.19, 0.044, 0.016)
		rvm_body.mesh = rvm_box
		rvm_body.position = Vector3(rvm_x, rvm_y, rvm_z)
		rvm_body.rotation_degrees.y = 9.0 if cluster_x < -0.1 else 0.0
		rvm_body.material_override = dark_carbon
		cockpit_root.add_child(rvm_body)
		var rvm_glass := MeshInstance3D.new()
		var rvmg_box := BoxMesh.new()
		rvmg_box.size = Vector3(0.176, 0.036, 0.005)
		rvm_glass.mesh = rvmg_box
		rvm_glass.position = Vector3(0.0, 0.0, 0.008)
		rvm_glass.material_override = mirror_surface_mat
		rvm_body.add_child(rvm_glass)

	# 5. 可随转向角实时旋转的三辐运动方向盘 / 航空操纵杆 + 12 点回正标环
	var column_end := Vector3(wheel_pos.x, dash_y + 0.045, dash_z + 0.06)
	_capsule_between(cockpit_root, column_end, wheel_pos, 0.026, dark_carbon)

	var sw_pivot := Node3D.new()
	sw_pivot.name = "SteeringWheelPivot"
	sw_pivot.position = wheel_pos
	sw_pivot.rotation_degrees.x = -22.0
	cockpit_root.add_child(sw_pivot)

	var is_heli_stick: bool = vehicle_type in ["maverick_heli", "hunter", "attack_heli", "vcpd_heli"]
	var rim_r: float = 0.132 if not is_heli_stick else 0.120
	if is_heli_stick:
		# 航空双握把蝴蝶式操纵盘 (Flight Yoke)
		_capsule_x(sw_pivot, Vector3.ZERO, 0.015, rim_r * 2.1, chrome_mat)
		for hs_s: float in [-1.0, 1.0]:
			_capsule_y(sw_pivot, Vector3(hs_s * rim_r, 0.02, 0.0), 0.019, 0.13, dark_carbon)
			_sphere(sw_pivot, Vector3(hs_s * rim_r, 0.082, 0.0), Vector3(0.020, 0.015, 0.020), rpm_hot_mat)
	else:
		var rim_inst := MeshInstance3D.new()
		var rim_torus := TorusMesh.new()
		rim_torus.inner_radius = rim_r - 0.026
		rim_torus.outer_radius = rim_r + 0.004
		rim_torus.rings = 28
		rim_torus.ring_segments = 14
		rim_inst.mesh = rim_torus
		rim_inst.rotation_degrees.x = 90.0
		rim_inst.material_override = dark_carbon
		sw_pivot.add_child(rim_inst)

		# 12 点钟方向赛车发光回正标环 + 三辐金属骨架
		_sphere(sw_pivot, Vector3(0.0, rim_r - 0.011, 0.0), Vector3(0.015, 0.016, 0.018), rpm_hot_mat)
		_capsule_x(sw_pivot, Vector3.ZERO, 0.011, rim_r * 1.82, chrome_mat)
		_capsule_y(sw_pivot, Vector3(0.0, -rim_r * 0.46, 0.0), 0.012, rim_r * 0.92, chrome_mat)

	_sphere(sw_pivot, Vector3.ZERO, Vector3(0.044, 0.044, 0.024), alcantara_mat)
	_sphere(sw_pivot, Vector3(0.0, 0.0, 0.020), Vector3(0.016, 0.016, 0.008), dash_neon_mat)

	# 方向盘 9 点与 3 点握持锚点（随方向盘旋转，供驾驶员小臂每帧平滑IK连向固定肩部，绝不横穿遮挡镜头！）
	var left_grip := Node3D.new()
	left_grip.name = "LeftGripSocket"
	left_grip.position = Vector3(-(rim_r - 0.008), 0.012, 0.006)
	sw_pivot.add_child(left_grip)

	var right_grip := Node3D.new()
	right_grip.name = "RightGripSocket"
	right_grip.position = Vector3(rim_r - 0.008, 0.012, 0.006)
	sw_pivot.add_child(right_grip)

	# 驾驶员半指赛车手套与双小臂（挂在 cockpit_root 下，肩部固定在座椅下方，手掌跟随方向盘实时联动）
	var driver_hands := Node3D.new()
	driver_hands.name = "DriverHands"
	driver_hands.visible = false
	cockpit_root.add_child(driver_hands)
	var skin_mat := _mat(Color(0.84, 0.63, 0.50), 0.56, 0.02)
	var glove_mat := _mat(Color(0.11, 0.12, 0.16), 0.62, 0.10)
	var cuff_mat := _mat(Color(0.13, 0.14, 0.21), 0.56, 0.08)

	for arm_idx: int in range(2):
		var nm_prefix: String = "Left" if arm_idx == 0 else "Right"
		var hand_node := Node3D.new()
		hand_node.name = nm_prefix + "Hand"
		driver_hands.add_child(hand_node)
		_sphere(hand_node, Vector3.ZERO, Vector3(0.025, 0.030, 0.026), glove_mat)
		_sphere(hand_node, Vector3(0.0, 0.012, -0.009), Vector3(0.020, 0.016, 0.016), skin_mat)

		var forearm := MeshInstance3D.new()
		forearm.name = nm_prefix + "Forearm"
		var fa_cyl := CylinderMesh.new()
		fa_cyl.top_radius = 0.019
		fa_cyl.bottom_radius = 0.025
		fa_cyl.height = 1.0
		fa_cyl.radial_segments = 12
		forearm.mesh = fa_cyl
		forearm.material_override = skin_mat
		driver_hands.add_child(forearm)

		var sleeve := MeshInstance3D.new()
		sleeve.name = nm_prefix + "Sleeve"
		var sl_cyl := CylinderMesh.new()
		sl_cyl.top_radius = 0.024
		sl_cyl.bottom_radius = 0.030
		sl_cyl.height = 0.52
		sl_cyl.radial_segments = 12
		sleeve.mesh = sl_cyl
		sleeve.position = Vector3(0.0, -0.24, 0.0)
		sleeve.material_override = cuff_mat
		forearm.add_child(sleeve)

	return {
		"cockpit_root": cockpit_root,
		"steering_wheel_pivot": sw_pivot,
		"driver_hands": driver_hands,
		"rpm_bar_mesh": rpm_bar_mesh,
		"center_screen_mat": center_screen_mat,
		"cockpit_eye": eye_pos,
	}


static func _build_heli_searchlight(
	visual_root: Node3D,
	hl: float,
	dark_carbon: Material,
	chrome_mat: Material
) -> Dictionary:
	var gimbal := Node3D.new()
	gimbal.name = "SearchlightGimbal"
	gimbal.position = Vector3(0.0, 0.22, -hl * 0.52)
	visual_root.add_child(gimbal)

	# 机腹万向探照灯炮塔外壳与高能氙气发光灯碗（朝向 gimbal 局部 -Z 轴，完美匹配 look_at）
	_capsule_y(visual_root, Vector3(0.0, 0.34, -hl * 0.52), 0.045, 0.24, chrome_mat)
	var pod := MeshInstance3D.new()
	var pod_cyl := CylinderMesh.new()
	pod_cyl.top_radius = 0.16
	pod_cyl.bottom_radius = 0.13
	pod_cyl.height = 0.36
	pod_cyl.radial_segments = 16
	pod.mesh = pod_cyl
	pod.rotation_degrees.x = 90.0
	pod.material_override = dark_carbon
	gimbal.add_child(pod)

	var lens_mat := _mat(Color(0.96, 0.99, 1.0), 0.08, 0.0, Color(0.90, 0.97, 1.0), 3.4)
	_sphere(gimbal, Vector3(0.0, 0.0, -0.18), Vector3(0.14, 0.14, 0.04), lens_mat)

	var spot := SpotLight3D.new()
	spot.name = "PoliceSearchlightSpot"
	spot.light_color = Color(0.90, 0.97, 1.0)
	spot.light_energy = 11.5
	spot.light_specular = 1.85
	spot.spot_range = 155.0
	spot.spot_angle = 15.5
	spot.spot_attenuation = 0.88
	spot.shadow_enabled = false
	spot.position = Vector3(0.0, 0.0, -0.20)
	spot.visible = false
	gimbal.add_child(spot)

	# 高反差电影级聚拢氙气探照灯光柱（CULL_BACK 单壁 + 近镜头柔隐防白屏，深蓝夜空下斜切光束清晰锐利！）
	var beam_pivot := Node3D.new()
	beam_pivot.name = "SearchlightBeamPivot"
	beam_pivot.visible = false
	gimbal.add_child(beam_pivot)

	var beam_grad := Gradient.new()
	beam_grad.offsets = PackedFloat32Array([0.0, 0.24, 0.45, 0.495, 1.0])
	beam_grad.colors = PackedColorArray([
		Color(0.94, 0.98, 1.0, 0.44),
		Color(0.88, 0.96, 1.0, 0.28),
		Color(0.80, 0.92, 1.0, 0.16),
		Color(0.75, 0.90, 1.0, 0.0),
		Color(0.75, 0.90, 1.0, 0.0),
	])
	var beam_tex := GradientTexture2D.new()
	beam_tex.width = 16
	beam_tex.height = 128
	beam_tex.fill = GradientTexture2D.FILL_LINEAR
	beam_tex.fill_from = Vector2(0.5, 0.0)
	beam_tex.fill_to = Vector2(0.5, 1.0)
	beam_tex.gradient = beam_grad

	var beam_mat := StandardMaterial3D.new()
	beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	beam_mat.cull_mode = BaseMaterial3D.CULL_BACK
	beam_mat.proximity_fade_enabled = true
	beam_mat.proximity_fade_distance = 3.8
	beam_mat.albedo_texture = beam_tex
	beam_mat.albedo_color = Color(0.90, 0.97, 1.0, 0.92)

	var beam_mesh_inst := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.15
	cone.bottom_radius = 2.05
	cone.height = 1.0
	cone.radial_segments = 24
	cone.cap_top = false
	cone.cap_bottom = false
	beam_mesh_inst.mesh = cone
	beam_mesh_inst.rotation_degrees.x = 90.0
	beam_mesh_inst.position = Vector3(0.0, 0.0, -0.5)
	beam_mesh_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam_mesh_inst.material_override = beam_mat
	beam_pivot.add_child(beam_mesh_inst)

	# 投射在街道/水面上的高亮柔边探照灯地面光斑 (top_level 独立跟随地面命中心)
	var disc_grad := Gradient.new()
	disc_grad.offsets = PackedFloat32Array([0.0, 0.36, 0.72, 1.0])
	disc_grad.colors = PackedColorArray([
		Color(0.95, 0.99, 1.0, 0.64),
		Color(0.85, 0.95, 1.0, 0.36),
		Color(0.72, 0.88, 1.0, 0.12),
		Color(0.65, 0.84, 1.0, 0.0),
	])
	var disc_tex := GradientTexture2D.new()
	disc_tex.width = 64
	disc_tex.height = 64
	disc_tex.fill = GradientTexture2D.FILL_RADIAL
	disc_tex.fill_from = Vector2(0.5, 0.5)
	disc_tex.fill_to = Vector2(0.5, 0.0)
	disc_tex.gradient = disc_grad

	var disc_mat := StandardMaterial3D.new()
	disc_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	disc_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	disc_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	disc_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	disc_mat.albedo_texture = disc_tex
	disc_mat.albedo_color = Color(0.92, 0.98, 1.0, 0.90)

	var ground_disc := MeshInstance3D.new()
	ground_disc.name = "SearchlightGroundDisc"
	ground_disc.top_level = true
	var qm := PlaneMesh.new()
	qm.size = Vector2(11.6, 11.6)
	ground_disc.mesh = qm
	ground_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ground_disc.material_override = disc_mat
	ground_disc.visible = false
	visual_root.add_child(ground_disc)

	return {
		"searchlight_gimbal": gimbal,
		"searchlight_spot": spot,
		"searchlight_beam_pivot": beam_pivot,
		"searchlight_beam_mat": beam_mat,
		"searchlight_ground_disc": ground_disc,
		"searchlight_disc_mat": disc_mat,
	}


static func _build_articulated_car_panels(
	visual_root: Node3D,
	vehicle_type: String,
	sz: Vector3,
	nose_y: float,
	tail_y: float,
	body_paint_mat: Material,
	dark_carbon: Material,
	chrome_mat: Material
) -> Dictionary:
	var hw: float = sz.x * 0.5
	var hl: float = sz.z * 0.5
	var door_len: float = sz.z * 0.30
	var door_h: float = 0.46 if vehicle_type != "vice_suv" else 0.58
	var hinge_z: float = -hl * 0.22
	var door_y: float = 0.58 if vehicle_type != "vice_suv" else 0.68

	var door_left_pivot := Node3D.new()
	door_left_pivot.name = "DoorLeftPivot"
	door_left_pivot.position = Vector3(-hw * 0.96, door_y, hinge_z)
	visual_root.add_child(door_left_pivot)

	var door_right_pivot := Node3D.new()
	door_right_pivot.name = "DoorRightPivot"
	door_right_pivot.position = Vector3(hw * 0.96, door_y, hinge_z)
	visual_root.add_child(door_right_pivot)

	for s_idx: int in range(2):
		var side: float = -1.0 if s_idx == 0 else 1.0
		var piv: Node3D = door_left_pivot if s_idx == 0 else door_right_pivot
		var skin := MeshInstance3D.new()
		var s_bm := BoxMesh.new()
		s_bm.size = Vector3(0.055, door_h, door_len)
		skin.mesh = s_bm
		skin.position = Vector3(side * 0.015, 0.0, door_len * 0.5)
		skin.material_override = body_paint_mat
		piv.add_child(skin)
		_capsule_z(piv, Vector3(side * 0.048, door_h * 0.24, door_len * 0.74), 0.014, 0.14, chrome_mat)
		var liner := MeshInstance3D.new()
		var l_bm := BoxMesh.new()
		l_bm.size = Vector3(0.032, door_h * 0.88, door_len * 0.92)
		liner.mesh = l_bm
		liner.position = Vector3(-side * 0.016, 0.0, door_len * 0.5)
		liner.material_override = dark_carbon
		piv.add_child(liner)

	var hood_pivot := Node3D.new()
	hood_pivot.name = "HoodPivot"
	hood_pivot.position = Vector3(0.0, nose_y + 0.20, -hl * 0.34)
	visual_root.add_child(hood_pivot)
	var hood_panel := MeshInstance3D.new()
	var hp_bm := BoxMesh.new()
	hp_bm.size = Vector3(sz.x * 0.72, 0.035, sz.z * 0.26)
	hood_panel.mesh = hp_bm
	hood_panel.position = Vector3(0.0, -0.03, -sz.z * 0.13)
	hood_panel.rotation_degrees.x = 7.5
	hood_panel.material_override = body_paint_mat
	hood_pivot.add_child(hood_panel)

	var trunk_pivot := Node3D.new()
	trunk_pivot.name = "TrunkPivot"
	trunk_pivot.position = Vector3(0.0, tail_y + 0.11, hl * 0.54)
	visual_root.add_child(trunk_pivot)
	var trunk_lid := MeshInstance3D.new()
	var tl_bm := BoxMesh.new()
	tl_bm.size = Vector3(sz.x * 0.70, 0.038, sz.z * 0.20)
	trunk_lid.mesh = tl_bm
	trunk_lid.position = Vector3(0.0, -0.02, sz.z * 0.10)
	trunk_lid.rotation_degrees.x = -6.0
	trunk_lid.material_override = body_paint_mat
	trunk_pivot.add_child(trunk_lid)

	var trunk_bay := Node3D.new()
	trunk_bay.name = "TrunkArsenalBay"
	trunk_bay.position = Vector3(0.0, tail_y - 0.08, hl * 0.68)
	trunk_bay.visible = false
	visual_root.add_child(trunk_bay)
	var olive_bag := _mat(Color(0.22, 0.28, 0.20), 0.78, 0.08)
	var brass_warhead := _mat(Color(0.46, 0.52, 0.26), 0.45, 0.35)
	var bay_tub := MeshInstance3D.new()
	var bt_bm := BoxMesh.new()
	bt_bm.size = Vector3(sz.x * 0.68, 0.16, sz.z * 0.19)
	bay_tub.mesh = bt_bm
	bay_tub.material_override = dark_carbon
	trunk_bay.add_child(bay_tub)
	_sphere(trunk_bay, Vector3(-0.24, 0.10, 0.02), Vector3(0.24, 0.11, 0.14), olive_bag)
	_capsule_x(trunk_bay, Vector3(0.08, 0.13, -0.05), 0.024, sz.x * 0.52, dark_carbon)
	_capsule_x(trunk_bay, Vector3(0.06, 0.14, 0.08), 0.034, sz.x * 0.56, brass_warhead)

	var plate_bg := _mat(Color(0.93, 0.97, 0.99), 0.28, 0.15)
	var plate_sun := _mat(Color(1.0, 0.54, 0.16), 0.25, 0.1, Color(1.0, 0.50, 0.14), 0.9)
	var plate_teal := _mat(Color(0.06, 0.68, 0.72), 0.30, 0.1)
	for pz_s: float in [-1.0, 1.0]:
		var plate := MeshInstance3D.new()
		var p_bm := BoxMesh.new()
		p_bm.size = Vector3(0.34, 0.16, 0.016)
		plate.mesh = p_bm
		plate.position = Vector3(0.0, 0.38 if pz_s < 0.0 else (tail_y - 0.18), pz_s * (hl - 0.01))
		plate.material_override = plate_bg
		visual_root.add_child(plate)
		var stripe := MeshInstance3D.new()
		var st_bm := BoxMesh.new()
		st_bm.size = Vector3(0.32, 0.036, 0.020)
		stripe.mesh = st_bm
		stripe.position = Vector3(0.0, 0.048, 0.0)
		stripe.material_override = plate_sun
		plate.add_child(stripe)
		var code_bar := MeshInstance3D.new()
		var cb_bm := BoxMesh.new()
		cb_bm.size = Vector3(0.24, 0.045, 0.021)
		code_bar.mesh = cb_bm
		code_bar.position = Vector3(0.0, -0.018, 0.0)
		code_bar.material_override = plate_teal
		plate.add_child(code_bar)

	return {
		"door_left_pivot": door_left_pivot,
		"door_right_pivot": door_right_pivot,
		"trunk_pivot": trunk_pivot,
		"trunk_bay": trunk_bay,
		"hood_pivot": hood_pivot,
	}


static func _build_motorcycle_visuals(
	visual_root: Node3D,
	vehicle_type: String,
	_sz: Vector3,
	body_paint_mat: StandardMaterial3D,
	tail_light_mat: StandardMaterial3D,
	paint_color: Color,
	dark_carbon: Material,
	chrome_mat: Material,
	glass_mat: StandardMaterial3D,
	head_mat: StandardMaterial3D,
	blinker_mat: StandardMaterial3D
) -> Dictionary:
	# 1986《罪恶都市》标志性摩托车：优先加载真平滑曲面雕塑 .glb 资产 (PCJ-600 公路跑摩 / Faggio 意大利踏板车)
	var is_faggio: bool = (vehicle_type == "faggio")
	var glb_path: String = ""
	var wheels: Array[MeshInstance3D] = []
	var bike_all_mats: Array[Dictionary] = []
	var front_fork: Node3D = null
	var fz: float = -0.70 if is_faggio else -0.82
	var rz: float = 0.66 if is_faggio else 0.80

	if ResourceLoader.exists(glb_path):
		var packed := load(glb_path) as PackedScene
		if packed != null:
			var inst := packed.instantiate() as Node3D
			if inst != null:
				visual_root.add_child(inst)
				# 将主车漆表面替换为动态车漆材质（支持 Pay 'n' Spray 喷漆与多彩车流）
				for mn: Node in inst.find_children("*", "MeshInstance3D", true, false):
					var mi: MeshInstance3D = mn as MeshInstance3D
					if mi == null or mi.mesh == null:
						continue
					for si: int in range(mi.mesh.get_surface_count()):
						var sm: Material = mi.mesh.surface_get_material(si)
						if sm != null and (sm.resource_name == "BikePaint" or sm.resource_name == "FaggioPaint"):
							mi.set_surface_override_material(si, body_paint_mat)
				_collect_instance_mats(inst, body_paint_mat, bike_all_mats, ["BikePaint", "FaggioPaint"])
				front_fork = inst.find_child("FrontFork", true, false) as Node3D
				var fw_n: MeshInstance3D = inst.find_child("FrontWheel", true, false) as MeshInstance3D
				var rw_n: MeshInstance3D = inst.find_child("RearWheel", true, false) as MeshInstance3D
				if fw_n != null:
					wheels.append(fw_n)
				if rw_n != null:
					wheels.append(rw_n)
				# 重新将前叉与车头挂到真正的车头转向柱 (Steering Head / Triple-Clamp) 枢轴下，
				# 避免绕低位前轮轴心旋转导致车把/大灯在转弯时横甩脱离车身！
				if front_fork != null and front_fork.get_parent() != null:
					var f_parent: Node = front_fork.get_parent()
					var neck_pos := Vector3(0.0, 0.72, -0.48) if is_faggio else Vector3(0.0, 0.78, -0.54)
					var steer_pivot := Node3D.new()
					steer_pivot.name = "SteerHeadPivot"
					steer_pivot.position = neck_pos
					f_parent.add_child(steer_pivot)
					var orig_fork_pos: Vector3 = front_fork.position
					f_parent.remove_child(front_fork)
					steer_pivot.add_child(front_fork)
					front_fork.position = orig_fork_pos - neck_pos
					front_fork = steer_pivot
	if front_fork == null:
		front_fork = Node3D.new()
		front_fork.position = Vector3(0.0, 0.76, fz * 0.65)
		visual_root.add_child(front_fork)

	var spot := SpotLight3D.new()
	spot.light_color = Color(1.0, 0.96, 0.88)
	spot.light_energy = 4.2
	spot.spot_range = 50.0
	spot.spot_angle = 36.0
	spot.position = Vector3(0.0, 0.78, fz - 0.18)
	spot.rotation_degrees.x = -7.0
	spot.visible = false
	visual_root.add_child(spot)

	var tail_omni := OmniLight3D.new()
	tail_omni.light_color = Color(1.0, 0.12, 0.18)
	tail_omni.omni_range = 4.5
	tail_omni.visible = false
	tail_omni.position = Vector3(0.0, 0.82, rz + 0.35)
	visual_root.add_child(tail_omni)

	return {
		"fl_pivot": front_fork,
		"fr_pivot": front_fork,
		"wheels": wheels,
		"siren_left_mat": null,
		"siren_right_mat": null,
		"main_rotor": null,
		"tail_rotor": null,
		"rotor_blur_mat": null,
		"prop_pivots": [],
		"head_mat": head_mat,
		"blinker_mat": blinker_mat,
		"headlight_spots": [spot],
		"headlight_cones": [],
		"tail_omni": tail_omni,
		"underglow_omni": null,
		"underglow_mat": null,
		"siren_omni": null,
		"glass_inst": null,
		"glb_paint_mats": [body_paint_mat],
		"glb_all_mats": bike_all_mats,
		"cockpit_root": null,
		"steering_wheel_pivot": null,
		"driver_hands": null,
		"rpm_bar_mesh": null,
		"door_left_pivot": null,
		"door_right_pivot": null,
		"trunk_pivot": null,
		"trunk_bay": null,
		"hood_pivot": null,
		"turret_pivot": null,
		"cannon_muzzle": null,
	}


static func _build_rhino_tank_visuals(
	visual_root: Node3D,
	sz: Vector3,
	body_paint_mat: StandardMaterial3D,
	tail_light_mat: StandardMaterial3D,
	dark_carbon: Material,
	chrome_mat: Material,
	head_mat: StandardMaterial3D,
	blinker_mat: StandardMaterial3D
) -> Dictionary:
	# 1986《罪恶都市》标志性 Rhino 重型军用坦克：加载带铆钉装甲纹理与倾斜炮塔的 rhino_tank.glb
	var wheels: Array[MeshInstance3D] = []
	var tank_all_mats: Array[Dictionary] = []
	var turret: Node3D = null
	var muzzle_ref: Node3D = null
	var glb_tank: String = ""
	if ResourceLoader.exists(glb_tank):
		var packed_t := load(glb_tank) as PackedScene
		if packed_t != null:
			var t_inst := packed_t.instantiate() as Node3D
			if t_inst != null:
				visual_root.add_child(t_inst)
				_collect_instance_mats(t_inst, body_paint_mat, tank_all_mats)
				turret = t_inst.find_child("TurretPivot", true, false) as Node3D
				muzzle_ref = t_inst.find_child("CannonMuzzle", true, false) as Node3D
	if turret == null:
		turret = Node3D.new()
		turret.name = "TurretPivot"
		turret.position = Vector3(0.0, 1.56, -0.20)
		visual_root.add_child(turret)
	var muzzle := Marker3D.new()
	muzzle.name = "CannonMuzzleMarker"
	muzzle.position = muzzle_ref.position if muzzle_ref != null else Vector3(0.0, 0.48, -6.20)
	turret.add_child(muzzle)

	var spot := SpotLight3D.new()
	spot.light_color = Color(1.0, 0.94, 0.80)
	spot.light_energy = 5.0
	spot.spot_range = 62.0
	spot.spot_angle = 38.0
	spot.position = Vector3(0.0, 1.42, -3.05)
	spot.rotation_degrees.x = -6.0
	spot.visible = false
	visual_root.add_child(spot)

	var tail_omni := OmniLight3D.new()
	tail_omni.light_color = Color(1.0, 0.12, 0.18)
	tail_omni.omni_range = 5.0
	tail_omni.visible = false
	tail_omni.position = Vector3(0.0, 1.35, 3.2)
	visual_root.add_child(tail_omni)

	return {
		"fl_pivot": null,
		"fr_pivot": null,
		"wheels": wheels,
		"siren_left_mat": null,
		"siren_right_mat": null,
		"main_rotor": null,
		"tail_rotor": null,
		"rotor_blur_mat": null,
		"prop_pivots": [],
		"head_mat": head_mat,
		"blinker_mat": blinker_mat,
		"headlight_spots": [spot],
		"headlight_cones": [],
		"tail_omni": tail_omni,
		"underglow_omni": null,
		"underglow_mat": null,
		"siren_omni": null,
		"glass_inst": null,
		"glb_paint_mats": [body_paint_mat],
		"glb_all_mats": tank_all_mats,
		"cockpit_root": null,
		"steering_wheel_pivot": null,
		"driver_hands": null,
		"rpm_bar_mesh": null,
		"door_left_pivot": null,
		"door_right_pivot": null,
		"trunk_pivot": null,
		"trunk_bay": null,
		"hood_pivot": null,
		"turret_pivot": turret,
		"cannon_muzzle": muzzle,
	}


static func _vc_resolve_vehicle_file(vehicle_type: String) -> String:
	if VC_VEHICLE_FILE_MAP.has(vehicle_type):
		return String(VC_VEHICLE_FILE_MAP[vehicle_type])
	return vehicle_type + ".glb"


const HIDDEN_PART_BONE_SCALE := Vector3(0.0001, 0.0001, 0.0001)
const BODY_PART_SLOTS: Dictionary = {
	"bump_front": ["bump_front"],
	"bump_rear": ["bump_rear"],
	"bonnet": ["bonnet"],
	"boot": ["boot"],
	"windscreen": ["windscreen"],
	"wing_lf": ["wing_lf"],
	"wing_rf": ["wing_rf"],
	"wing_lr": ["wing_lr"],
	"wing_rr": ["wing_rr"],
	"door_lf": ["door_lf", "win_lf"],
	"door_rf": ["door_rf", "win_rf"],
	"door_lr": ["door_lr", "win_lr"],
	"door_rr": ["door_rr", "win_rr"],
}

static var _prepared_veh_meshes: Dictionary = {}
static var _detached_part_mesh_cache: Dictionary = {}
static var _normalized_scratch_tex_cache: Dictionary = {}
static var _shattered_glass_tex: Texture2D = null


static func _get_shattered_glass_tex() -> Texture2D:
	if _shattered_glass_tex != null:
		return _shattered_glass_tex
	var sz_i: int = 128
	var img := Image.create(sz_i, sz_i, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.22, 0.28, 0.34, 0.38))
	for y: int in range(sz_i):
		for x: int in range(sz_i):
			var u: float = float(x) / float(sz_i) - 0.48
			var v: float = float(y) / float(sz_i) - 0.52
			var r: float = sqrt(u * u + v * v) + 0.0001
			var ang: float = atan2(v, u)
			var web_ray: float = absf(sin(ang * 9.0 + sin(r * 26.0) * 0.35))
			var web_ring: float = absf(sin(r * 38.0 + sin(ang * 5.0) * 0.45))
			if web_ray < 0.075 or (web_ring < 0.09 and r < 0.46):
				img.set_pixel(x, y, Color(0.90, 0.95, 1.0, 0.84))
			elif ((x * 17 + y * 31) % 23) == 0:
				img.set_pixel(x, y, Color(0.76, 0.84, 0.92, 0.54))
	_shattered_glass_tex = ImageTexture.create_from_image(img)
	return _shattered_glass_tex


static func _normalize_scratch_overlay_tex(src_tex: Texture2D) -> Texture2D:
	if src_tex == null:
		return null
	var tid: int = src_tex.get_instance_id()
	if _normalized_scratch_tex_cache.has(tid):
		return _normalized_scratch_tex_cache[tid] as Texture2D
	var img: Image = src_tex.get_image()
	if img == null or img.is_empty():
		_normalized_scratch_tex_cache[tid] = src_tex
		return src_tex
	var work: Image = img.duplicate() as Image
	if work.is_compressed():
		work.decompress()
	work.convert(Image.FORMAT_RGBA8)
	var w: int = work.get_width()
	var h: int = work.get_height()
	var max_r: float = 0.0
	var max_g: float = 0.0
	var max_b: float = 0.0
	var step_s: int = maxi(1, mini(w, h) / 16)
	for sy: int in range(0, h, step_s):
		for sx: int in range(0, w, step_s):
			var c: Color = work.get_pixel(sx, sy)
			if c.a > 0.04:
				max_r = maxf(max_r, c.r)
				max_g = maxf(max_g, c.g)
				max_b = maxf(max_b, c.b)
	if max_r > 0.25 and max_g < 0.05 and max_b < 0.05:
		for py: int in range(h):
			for px: int in range(w):
				var cp: Color = work.get_pixel(px, py)
				var lum: float = lerpf(0.16, 0.82, cp.r)
				work.set_pixel(px, py, Color(lum, lum, lum, cp.a * 0.68))
		var fixed_tex := ImageTexture.create_from_image(work)
		_normalized_scratch_tex_cache[tid] = fixed_tex
		return fixed_tex
	_normalized_scratch_tex_cache[tid] = src_tex
	return src_tex


static func _is_damaged_bone_name(bn_lower: String) -> bool:
	return bn_lower.ends_with("_dam") or bn_lower.contains("_dam_") or bn_lower.contains("damage")


static func _is_intact_bone_name(bn_lower: String) -> bool:
	return bn_lower.ends_with("_ok") or bn_lower.contains("_ok_")


static func _find_bone_case_insensitive(sk: Skeleton3D, target_lower: String) -> int:
	var direct: int = sk.find_bone(target_lower)
	if direct >= 0:
		return direct
	for bi: int in range(sk.get_bone_count()):
		if sk.get_bone_name(bi).to_lower() == target_lower:
			return bi
	return -1


static func _find_first_skinned_mesh_inst(node: Node, sk: Skeleton3D) -> MeshInstance3D:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh is ArrayMesh:
			var bound_sk: Skeleton3D = mi.get_node_or_null(mi.skeleton) as Skeleton3D if mi.skeleton != NodePath() else null
			if bound_sk == sk or mi.get_parent() == sk:
				return mi
	for c: Node in node.get_children():
		var found: MeshInstance3D = _find_first_skinned_mesh_inst(c, sk)
		if found != null:
			return found
	return null


static func _vc_prepare_mesh_data(src_mesh: ArrayMesh, sk: Skeleton3D) -> Dictionary:
	var cache_key: int = src_mesh.get_instance_id()
	if _prepared_veh_meshes.has(cache_key):
		return _prepared_veh_meshes[cache_key] as Dictionary

	var dam_bones: Dictionary = {}
	for bi: int in range(sk.get_bone_count()):
		if _is_damaged_bone_name(sk.get_bone_name(bi).to_lower()):
			dam_bones[bi] = true

	var ok_min := Vector3(1e6, 1e6, 1e6)
	var ok_max := Vector3(-1e6, -1e6, -1e6)
	var has_ok_vtx: bool = false
	var bone_sums: Dictionary = {}
	var bone_counts: Dictionary = {}
	var need_rebuild: bool = false
	var per_surf_clean_idx: Array = []
	var dam_only_surfs: Dictionary = {}
	var glass_dam_surfs: Dictionary = {}

	for si: int in range(src_mesh.get_surface_count()):
		var arrs: Array = src_mesh.surface_get_arrays(si)
		var bones_arr: Variant = arrs[Mesh.ARRAY_BONES]
		var idx_arr: Variant = arrs[Mesh.ARRAY_INDEX]
		var vtx_arr: Variant = arrs[Mesh.ARRAY_VERTEX]
		if bones_arr is PackedInt32Array and vtx_arr is PackedVector3Array:
			var ba := bones_arr as PackedInt32Array
			var va := vtx_arr as PackedVector3Array
			var nv: int = va.size()
			var stride: int = maxi(4, ba.size() / maxi(1, nv))
			var weights_raw: Variant = arrs[Mesh.ARRAY_WEIGHTS]
			var wa: PackedFloat32Array = weights_raw as PackedFloat32Array if weights_raw is PackedFloat32Array else PackedFloat32Array()
			var v_dom := PackedInt32Array()
			v_dom.resize(nv)
			var v_is_dam := PackedByteArray()
			v_is_dam.resize(nv)
			var surf_all_dam: bool = (nv > 0)
			var surf_all_win: bool = (nv > 0)
			for v_i: int in range(nv):
				var max_w: float = -1.0
				var dom_b: int = ba[v_i * stride]
				if wa.size() >= (v_i + 1) * stride:
					for k: int in range(stride):
						var w_val: float = wa[v_i * stride + k]
						if w_val > max_w:
							max_w = w_val
							dom_b = ba[v_i * stride + k]
				v_dom[v_i] = dom_b
				var is_d: bool = dam_bones.has(dom_b)
				v_is_dam[v_i] = 1 if is_d else 0
				if not is_d:
					surf_all_dam = false
					surf_all_win = false
				elif surf_all_win and dom_b >= 0 and dom_b < sk.get_bone_count():
					if not sk.get_bone_name(dom_b).to_lower().begins_with("win"):
						surf_all_win = false
				var vp: Vector3 = va[v_i]
				bone_sums[dom_b] = (bone_sums.get(dom_b, Vector3.ZERO) as Vector3) + vp
				bone_counts[dom_b] = int(bone_counts.get(dom_b, 0)) + 1
				if not is_d:
					has_ok_vtx = true
					ok_min = Vector3(minf(ok_min.x, vp.x), minf(ok_min.y, vp.y), minf(ok_min.z, vp.z))
					ok_max = Vector3(maxf(ok_max.x, vp.x), maxf(ok_max.y, vp.y), maxf(ok_max.z, vp.z))
			if surf_all_win:
				glass_dam_surfs[si] = true
			elif surf_all_dam:
				dam_only_surfs[si] = true

			var src_idx: PackedInt32Array = idx_arr as PackedInt32Array if idx_arr is PackedInt32Array else PackedInt32Array()
			if src_idx.is_empty():
				src_idx.resize(nv)
				for q_i: int in range(nv):
					src_idx[q_i] = q_i
			var clean_idx := PackedInt32Array()
			var tri_cnt: int = src_idx.size() / 3
			var dropped_any: bool = false
			for t_i: int in range(tri_cnt):
				var i0: int = src_idx[t_i * 3]
				var i1: int = src_idx[t_i * 3 + 1]
				var i2: int = src_idx[t_i * 3 + 2]
				var d_sum: int = int(v_is_dam[i0]) + int(v_is_dam[i1]) + int(v_is_dam[i2])
				if d_sum == 0 or d_sum == 3:
					clean_idx.append(i0)
					clean_idx.append(i1)
					clean_idx.append(i2)
				else:
					dropped_any = true
			if dropped_any:
				need_rebuild = true
			per_surf_clean_idx.append(clean_idx)
		else:
			per_surf_clean_idx.append(null)
			if vtx_arr is PackedVector3Array:
				for vp2: Vector3 in (vtx_arr as PackedVector3Array):
					has_ok_vtx = true
					ok_min = Vector3(minf(ok_min.x, vp2.x), minf(ok_min.y, vp2.y), minf(ok_min.z, vp2.z))
					ok_max = Vector3(maxf(ok_max.x, vp2.x), maxf(ok_max.y, vp2.y), maxf(ok_max.z, vp2.z))

	var final_mesh: ArrayMesh = src_mesh
	if need_rebuild:
		var rebuilt := ArrayMesh.new()
		var remapped_dam_only: Dictionary = {}
		var remapped_glass_dam: Dictionary = {}
		for si2: int in range(src_mesh.get_surface_count()):
			var arrs2: Array = src_mesh.surface_get_arrays(si2)
			var c_idx: Variant = per_surf_clean_idx[si2]
			if c_idx is PackedInt32Array:
				if (c_idx as PackedInt32Array).size() < 3:
					continue
				arrs2[Mesh.ARRAY_INDEX] = c_idx
			var new_si: int = rebuilt.get_surface_count()
			rebuilt.add_surface_from_arrays(src_mesh.surface_get_primitive_type(si2), arrs2)
			var smat: Material = src_mesh.surface_get_material(si2)
			if smat != null:
				rebuilt.surface_set_material(new_si, smat)
			if glass_dam_surfs.has(si2):
				remapped_glass_dam[new_si] = true
			elif dam_only_surfs.has(si2):
				remapped_dam_only[new_si] = true
		final_mesh = rebuilt
		dam_only_surfs = remapped_dam_only
		glass_dam_surfs = remapped_glass_dam

	var centroids: Dictionary = {}
	for b_key: Variant in bone_sums.keys():
		var cnt: int = maxi(1, int(bone_counts.get(b_key, 1)))
		centroids[int(b_key)] = (bone_sums[b_key] as Vector3) / float(cnt)

	var out := {
		"mesh": final_mesh,
		"has_ok_aabb": has_ok_vtx,
		"ok_min": ok_min,
		"ok_max": ok_max,
		"bone_centroids": centroids,
		"dam_only_surfs": dam_only_surfs,
		"glass_dam_surfs": glass_dam_surfs,
	}
	_prepared_veh_meshes[cache_key] = out
	return out


static func _vc_prepare_vehicle_damage_rig(vc_node: Node) -> Dictionary:
	var sk: Skeleton3D = _vc_find_skeleton(vc_node)
	if sk == null:
		return {}
	var sk_mi: MeshInstance3D = _find_first_skinned_mesh_inst(vc_node, sk)
	if sk_mi == null or not (sk_mi.mesh is ArrayMesh):
		return {}

	var prep: Dictionary = _vc_prepare_mesh_data(sk_mi.mesh as ArrayMesh, sk)
	sk_mi.mesh = prep["mesh"] as ArrayMesh
	sk_mi.set_meta("dam_only_surfs", prep.get("dam_only_surfs", {}))
	sk_mi.set_meta("glass_dam_surfs", prep.get("glass_dam_surfs", {}))
	var centroids: Dictionary = prep.get("bone_centroids", {}) as Dictionary

	var parts: Dictionary = {}
	var has_any_dam_part: bool = false
	for slot_id: String in BODY_PART_SLOTS.keys():
		var prefixes: Array = BODY_PART_SLOTS[slot_id] as Array
		var hinge_idx: int = _find_bone_case_insensitive(sk, slot_id)
		var ok_list := PackedInt32Array()
		var dam_list := PackedInt32Array()
		for bi: int in range(sk.get_bone_count()):
			var bnl: String = sk.get_bone_name(bi).to_lower()
			var match_prefix: bool = false
			for pref_v: Variant in prefixes:
				var pref: String = String(pref_v)
				if bnl == pref or bnl.begins_with(pref + "_"):
					match_prefix = true
					break
			if not match_prefix:
				continue
			if _is_damaged_bone_name(bnl):
				dam_list.append(bi)
				sk.set_bone_pose_scale(bi, HIDDEN_PART_BONE_SCALE)
			elif _is_intact_bone_name(bnl):
				ok_list.append(bi)
				sk.set_bone_pose_scale(bi, Vector3.ONE)

		if ok_list.is_empty() and dam_list.is_empty():
			continue
		if not dam_list.is_empty():
			has_any_dam_part = true

		var hinge_rest_xf: Transform3D = sk.get_bone_rest(hinge_idx) if hinge_idx >= 0 else Transform3D.IDENTITY
		var hinge_global_xf: Transform3D = sk.get_bone_global_rest(hinge_idx) if hinge_idx >= 0 else Transform3D.IDENTITY
		var cent_acc := Vector3.ZERO
		var cent_n: int = 0
		for ob: int in ok_list:
			if centroids.has(ob):
				cent_acc += centroids[ob] as Vector3
				cent_n += 1
		if cent_n == 0:
			for db: int in dam_list:
				if centroids.has(db):
					cent_acc += centroids[db] as Vector3
					cent_n += 1
		var part_centroid: Vector3 = (cent_acc / float(cent_n)) if cent_n > 0 else hinge_global_xf.origin
		var dz: float = part_centroid.z - hinge_global_xf.origin.z
		var lift_sign: float = 1.0 if dz < 0.0 else -1.0

		parts[slot_id] = {
			"hinge_bone": hinge_idx,
			"rest_xf": hinge_rest_xf,
			"hinge_rest_rot": hinge_rest_xf.basis.get_rotation_quaternion(),
			"hinge_rest_pos": hinge_rest_xf.origin,
			"hinge_global_pos": hinge_global_xf.origin,
			"ok_bones": ok_list,
			"dam_bones": dam_list,
			"centroid": part_centroid,
			"lift_sign": lift_sign,
		}

	for bi_extra: int in range(sk.get_bone_count()):
		var bnl_extra: String = sk.get_bone_name(bi_extra).to_lower()
		if _is_damaged_bone_name(bnl_extra):
			sk.set_bone_pose_scale(bi_extra, HIDDEN_PART_BONE_SCALE)

	return {
		"skel": sk,
		"mesh_inst": sk_mi,
		"parts": parts,
		"has_dam_parts": has_any_dam_part,
		"has_ok_aabb": bool(prep.get("has_ok_aabb", false)),
		"ok_min": prep.get("ok_min", Vector3.ZERO),
		"ok_max": prep.get("ok_max", Vector3.ZERO),
	}


static func build_detached_part_mesh_instance(skel_mi: MeshInstance3D, target_bones: PackedInt32Array) -> Dictionary:
	if skel_mi == null or not (skel_mi.mesh is ArrayMesh) or target_bones.is_empty():
		return {}
	var src_mesh := skel_mi.mesh as ArrayMesh
	var bone_set: Dictionary = {}
	var key_parts: Array[String] = []
	for b_id: int in target_bones:
		bone_set[b_id] = true
		key_parts.append(str(b_id))
	key_parts.sort()
	var cache_key: String = "%d:%s" % [src_mesh.get_instance_id(), ",".join(key_parts)]

	var cached: Dictionary = {}
	if _detached_part_mesh_cache.has(cache_key):
		cached = _detached_part_mesh_cache[cache_key] as Dictionary
	else:
		var part_vtx_sum := Vector3.ZERO
		var part_vtx_cnt: int = 0
		var extracted_surfs: Array[Dictionary] = []

		for si: int in range(src_mesh.get_surface_count()):
			var arrs: Array = src_mesh.surface_get_arrays(si)
			var bones_arr: Variant = arrs[Mesh.ARRAY_BONES]
			var vtx_arr: Variant = arrs[Mesh.ARRAY_VERTEX]
			var idx_arr: Variant = arrs[Mesh.ARRAY_INDEX]
			if not (bones_arr is PackedInt32Array and vtx_arr is PackedVector3Array):
				continue
			var ba := bones_arr as PackedInt32Array
			var va := vtx_arr as PackedVector3Array
			var nv: int = va.size()
			var stride: int = maxi(4, ba.size() / maxi(1, nv))
			var weights_raw: Variant = arrs[Mesh.ARRAY_WEIGHTS]
			var wa: PackedFloat32Array = weights_raw as PackedFloat32Array if weights_raw is PackedFloat32Array else PackedFloat32Array()
			var v_match := PackedByteArray()
			v_match.resize(nv)
			var any_match: bool = false
			for v_i: int in range(nv):
				var max_w: float = -1.0
				var dom_b: int = ba[v_i * stride]
				if wa.size() >= (v_i + 1) * stride:
					for k: int in range(stride):
						var w_val: float = wa[v_i * stride + k]
						if w_val > max_w:
							max_w = w_val
							dom_b = ba[v_i * stride + k]
				if bone_set.has(dom_b):
					v_match[v_i] = 1
					any_match = true
			if not any_match:
				continue

			var src_idx: PackedInt32Array = idx_arr as PackedInt32Array if idx_arr is PackedInt32Array else PackedInt32Array()
			if src_idx.is_empty():
				src_idx.resize(nv)
				for q_i: int in range(nv):
					src_idx[q_i] = q_i

			var remap: Dictionary = {}
			var new_v := PackedVector3Array()
			var new_n := PackedVector3Array()
			var new_uv := PackedVector2Array()
			var new_col := PackedColorArray()
			var new_idx := PackedInt32Array()
			var src_n: PackedVector3Array = arrs[Mesh.ARRAY_NORMAL] as PackedVector3Array if arrs[Mesh.ARRAY_NORMAL] is PackedVector3Array else PackedVector3Array()
			var src_uv: PackedVector2Array = arrs[Mesh.ARRAY_TEX_UV] as PackedVector2Array if arrs[Mesh.ARRAY_TEX_UV] is PackedVector2Array else PackedVector2Array()
			var src_col: PackedColorArray = arrs[Mesh.ARRAY_COLOR] as PackedColorArray if arrs[Mesh.ARRAY_COLOR] is PackedColorArray else PackedColorArray()

			var tri_cnt: int = src_idx.size() / 3
			for t_i: int in range(tri_cnt):
				var i0: int = src_idx[t_i * 3]
				var i1: int = src_idx[t_i * 3 + 1]
				var i2: int = src_idx[t_i * 3 + 2]
				if v_match[i0] == 1 and v_match[i1] == 1 and v_match[i2] == 1:
					for old_i: int in [i0, i1, i2]:
						var mapped_i: int = int(remap.get(old_i, -1))
						if mapped_i < 0:
							mapped_i = new_v.size()
							remap[old_i] = mapped_i
							var p3: Vector3 = va[old_i]
							new_v.append(p3)
							part_vtx_sum += p3
							part_vtx_cnt += 1
							if src_n.size() == nv:
								new_n.append(src_n[old_i])
							if src_uv.size() == nv:
								new_uv.append(src_uv[old_i])
							if src_col.size() == nv:
								new_col.append(src_col[old_i])
						new_idx.append(mapped_i)
			if new_idx.size() >= 3:
				extracted_surfs.append({
					"orig_si": si,
					"prim": src_mesh.surface_get_primitive_type(si),
					"v": new_v,
					"n": new_n,
					"uv": new_uv,
					"col": new_col,
					"idx": new_idx,
				})

		if extracted_surfs.is_empty() or part_vtx_cnt <= 0:
			return {}

		var center: Vector3 = part_vtx_sum / float(part_vtx_cnt)
		var out_mesh := ArrayMesh.new()
		var orig_surf_ids := PackedInt32Array()
		for sd: Dictionary in extracted_surfs:
			var sv := sd["v"] as PackedVector3Array
			for vi2: int in range(sv.size()):
				sv[vi2] -= center
			var s_arr: Array = []
			s_arr.resize(Mesh.ARRAY_MAX)
			s_arr[Mesh.ARRAY_VERTEX] = sv
			var sn := sd["n"] as PackedVector3Array
			if sn.size() == sv.size():
				s_arr[Mesh.ARRAY_NORMAL] = sn
			var suv := sd["uv"] as PackedVector2Array
			if suv.size() == sv.size():
				s_arr[Mesh.ARRAY_TEX_UV] = suv
			var scol := sd["col"] as PackedColorArray
			if scol.size() == sv.size():
				s_arr[Mesh.ARRAY_COLOR] = scol
			s_arr[Mesh.ARRAY_INDEX] = sd["idx"] as PackedInt32Array
			out_mesh.add_surface_from_arrays(int(sd["prim"]), s_arr)
			orig_surf_ids.append(int(sd["orig_si"]))

		cached = {
			"mesh": out_mesh,
			"orig_surfs": orig_surf_ids,
			"centroid": center,
		}
		_detached_part_mesh_cache[cache_key] = cached

	var part_mi := MeshInstance3D.new()
	var d_mesh := cached["mesh"] as ArrayMesh
	part_mi.mesh = d_mesh
	part_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var orig_s := cached["orig_surfs"] as PackedInt32Array
	for pi_s: int in range(mini(d_mesh.get_surface_count(), orig_s.size())):
		var act_mat: Material = skel_mi.get_active_material(orig_s[pi_s])
		if act_mat != null:
			part_mi.set_surface_override_material(pi_s, act_mat)
	return {
		"mesh_inst": part_mi,
		"centroid": cached["centroid"] as Vector3,
	}


static func _vc_collect_aabb(node: Node, parent_xf: Transform3D, out_minmax: Array) -> void:
	var cur_xf: Transform3D = parent_xf
	if node is Node3D:
		cur_xf = parent_xf * (node as Node3D).transform
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			var aabb: AABB = mi.mesh.get_aabb()
			for cx: int in range(2):
				for cy: int in range(2):
					for cz: int in range(2):
						var corner := Vector3(
							aabb.position.x + aabb.size.x * float(cx),
							aabb.position.y + aabb.size.y * float(cy),
							aabb.position.z + aabb.size.z * float(cz)
						)
						var wp: Vector3 = cur_xf * corner
						var mn: Vector3 = out_minmax[0] as Vector3
						var mx: Vector3 = out_minmax[1] as Vector3
						out_minmax[0] = Vector3(minf(mn.x, wp.x), minf(mn.y, wp.y), minf(mn.z, wp.z))
						out_minmax[1] = Vector3(maxf(mx.x, wp.x), maxf(mx.y, wp.y), maxf(mx.z, wp.z))
	for c: Node in node.get_children():
		_vc_collect_aabb(c, cur_xf, out_minmax)


static func _vc_style_materials(
	node: Node,
	paint_color: Color,
	paint2_color: Color,
	out_paint_mats: Array[StandardMaterial3D],
	out_all_mats: Array[Dictionary],
	siren_left_mat: StandardMaterial3D = null,
	siren_right_mat: StandardMaterial3D = null
) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var dam_only_s: Dictionary = mi.get_meta("dam_only_surfs") as Dictionary if mi.has_meta("dam_only_surfs") else {}
		var glass_dam_s: Dictionary = mi.get_meta("glass_dam_surfs") as Dictionary if mi.has_meta("glass_dam_surfs") else {}
		if mi.mesh != null:
			for i: int in range(mi.mesh.get_surface_count()):
				var src_mat: Material = mi.get_active_material(i)
				if src_mat is StandardMaterial3D:
					var dup := src_mat.duplicate() as StandardMaterial3D
					var mname: String = dup.resource_name.to_upper()
					var is_p1: bool = mname.begins_with("VC_PAINT_1")
					if glass_dam_s.has(i):
						dup.albedo_texture = _get_shattered_glass_tex()
						dup.albedo_color = Color(0.84, 0.90, 0.96, 0.72)
						dup.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
						dup.cull_mode = BaseMaterial3D.CULL_DISABLED
						dup.metallic = 0.16
						dup.roughness = 0.16
						dup.clearcoat_enabled = true
						dup.clearcoat = 0.85
						dup.clearcoat_roughness = 0.12
					elif dam_only_s.has(i) and dup.albedo_texture != null and not is_p1 and not mname.begins_with("VC_CHROME") and not mname.begins_with("VC_LIGHT"):
						dup.albedo_texture = _normalize_scratch_overlay_tex(dup.albedo_texture)
						dup.albedo_color = Color(0.92, 0.92, 0.94, 0.82)
						dup.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
						dup.cull_mode = BaseMaterial3D.CULL_DISABLED
						dup.roughness = 0.68
						dup.metallic = 0.22
						dup.render_priority = 1
					elif is_p1:
						dup.albedo_color = paint_color
						dup.metallic = 0.72
						dup.roughness = 0.16
						dup.clearcoat_enabled = true
						dup.clearcoat = 1.0
						dup.clearcoat_roughness = 0.05
						out_paint_mats.append(dup)
					elif mname.begins_with("VC_PAINT_2"):
						dup.albedo_color = paint2_color
						dup.metallic = 0.58
						dup.roughness = 0.22
						dup.clearcoat_enabled = true
						dup.clearcoat = 0.85
						dup.clearcoat_roughness = 0.08
					elif mname.begins_with("VC_GLASS") or mname.begins_with("DUMMY_MATERIAL"):
						dup.albedo_texture = null
						dup.albedo_color = Color(0.05, 0.09, 0.13, 0.56)
						dup.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
						dup.cull_mode = BaseMaterial3D.CULL_DISABLED
						dup.metallic = 0.18
						dup.roughness = 0.04
						dup.clearcoat_enabled = true
						dup.clearcoat = 1.0
						dup.clearcoat_roughness = 0.04
					elif mname.begins_with("VC_CHROME"):
						dup.metallic = 0.94
						dup.roughness = 0.10
					elif (mname.contains("EMERGENCYLIGHT") or mname.contains("SPECIAL_POLICE")) and siren_left_mat != null and siren_right_mat != null:
						var use_right: bool = mname.contains("_BLU") or mname.contains("_WHT")
						mi.set_surface_override_material(i, siren_right_mat if use_right else siren_left_mat)
						continue
					elif mname.begins_with("VC_LIGHT"):
						dup.emission_enabled = true
						var is_brake_or_tail: bool = mname.contains("BRAKE") or mname.contains("TAIL") or mname.contains("REAR")
						if is_brake_or_tail:
							dup.albedo_color = Color(0.76, 0.08, 0.10, 1.0)
							dup.emission = Color(0.95, 0.10, 0.12)
							dup.emission_texture = dup.albedo_texture
							dup.emission_energy_multiplier = 0.42 if mname.contains("_ON_") else 0.16
						elif dup.albedo_texture != null:
							var tex_nm_u: String = dup.albedo_texture.resource_name.to_upper()
							if tex_nm_u.contains("8BIT") or mname.contains("OCEANIC"):
								dup.albedo_color = Color(0.78, 0.12, 0.14, 1.0)
								dup.emission = Color(0.88, 0.14, 0.16)
								dup.emission_energy_multiplier = 0.26
							else:
								dup.emission_texture = dup.albedo_texture
								dup.emission = Color.WHITE
								dup.emission_energy_multiplier = 0.55 if mname.contains("_ON_") else 0.16
						else:
							dup.emission = dup.albedo_color
							dup.emission_energy_multiplier = 0.35
					elif dup.albedo_texture == null and (mname.contains("000000") or mname.contains("BELOWCARS")):
						dup.albedo_color = Color(0.06, 0.06, 0.07, 1.0)
						dup.roughness = 0.76
					elif dup.albedo_texture == null and mname.contains("414141"):
						dup.albedo_color = Color(0.24, 0.24, 0.26, 1.0)
						dup.roughness = 0.58
					else:
						dup.roughness = clampf(dup.roughness, 0.22, 0.85)
					mi.set_surface_override_material(i, dup)
					out_all_mats.append({
						"mat": dup,
						"base_col": dup.albedo_color,
						"base_rough": dup.roughness,
						"base_metal": dup.metallic,
						"base_cc": dup.clearcoat_enabled,
						"base_cc_rough": dup.clearcoat_roughness,
						"is_paint": is_p1,
					})
	for c: Node in node.get_children():
		_vc_style_materials(c, paint_color, paint2_color, out_paint_mats, out_all_mats, siren_left_mat, siren_right_mat)


static func _vc_find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for c: Node in node.get_children():
		var found: Skeleton3D = _vc_find_skeleton(c)
		if found != null:
			return found
	return null


static func _vc_find_first_mesh_inst(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node as MeshInstance3D
	for c: Node in node.get_children():
		var found: MeshInstance3D = _vc_find_first_mesh_inst(c)
		if found != null:
			return found
	return null


static func _vc_mount_real_wheel(parent: Node3D, wheel_glb: String, target_r: float, is_right: bool, width_scale: float = 1.0) -> Node3D:
	var spin_pivot := Node3D.new()
	spin_pivot.set_meta("wheel_r", target_r)
	parent.add_child(spin_pivot)
	var w_inst: Node3D = VCAssetLoader.load_gltf_node(VC_VEH_DIR + wheel_glb, true)
	if w_inst != null:
		var diam: float = target_r * 2.0
		w_inst.scale = Vector3(diam * width_scale, diam, diam)
		if not is_right:
			w_inst.rotation_degrees.y = 180.0
		spin_pivot.add_child(w_inst)
		var w_mi: MeshInstance3D = _vc_find_first_mesh_inst(w_inst)
		if w_mi != null and w_mi.mesh != null:
			var tread_idx: int = -1
			for si: int in range(w_mi.mesh.get_surface_count()):
				var smat: Material = w_mi.get_active_material(si)
				if smat != null and smat.resource_name.to_lower().contains("tread"):
					tread_idx = si
					break
			spin_pivot.set_meta("wheel_mi", w_mi)
			spin_pivot.set_meta("tread_surf_idx", tread_idx)
	return spin_pivot


static func _build_vc_real_vehicle(
	visual_root: Node3D,
	vehicle_type: String,
	vcls: String,
	dom: String,
	is_bike_v: bool,
	sz: Vector3,
	body_paint_mat: StandardMaterial3D,
	_tail_light_mat: StandardMaterial3D,
	paint_color: Color,
	has_underglow: bool,
	_dark_carbon: Material,
	_chrome_mat: Material,
	_glass_mat: Material,
	head_mat: StandardMaterial3D,
	blinker_mat: StandardMaterial3D
) -> Dictionary:
	var v_file: String = _vc_resolve_vehicle_file(vehicle_type)
	var vc_node: Node3D = VCAssetLoader.load_gltf_node(VC_VEH_DIR + v_file, true)
	if vc_node == null:
		return {}

	var has_siren_equip: bool = (
		vcls in ["police", "emergency", "police_heli", "police_boat"]
		or vehicle_type in ["police", "vcpd_cruiser", "enforcer", "ambulance", "fire_truck", "vice_cheetah", "fbi_rancher", "fbi_washington", "police_maverick", "chopper", "predator", "coastguard"]
	)
	var siren_left_mat: StandardMaterial3D = null
	var siren_right_mat: StandardMaterial3D = null
	if has_siren_equip:
		var use_red_white: bool = vehicle_type in ["ambulance", "fire_truck", "enforcer"]
		var right_col: Color = Color(0.96, 0.97, 1.0) if use_red_white else Color(0.14, 0.48, 1.0)
		siren_left_mat = _mat(Color(1.0, 0.12, 0.16), 0.10, 0.0, Color(1.0, 0.10, 0.16), 0.35)
		siren_right_mat = _mat(right_col, 0.10, 0.0, right_col, 0.35)

	var damage_rig: Dictionary = _vc_prepare_vehicle_damage_rig(vc_node)
	var paint_mats: Array[StandardMaterial3D] = [body_paint_mat]
	var all_mats: Array[Dictionary] = []
	var paint2: Color = Color(0.94, 0.94, 0.96) if (vcls == "police" or vcls == "emergency") else paint_color.lerp(Color(0.92, 0.92, 0.94), 0.35)
	_vc_style_materials(vc_node, paint_color, paint2, paint_mats, all_mats, siren_left_mat, siren_right_mat)

	var mm: Array = [Vector3(1e6, 1e6, 1e6), Vector3(-1e6, -1e6, -1e6)]
	if bool(damage_rig.get("has_dam_parts", false)) and bool(damage_rig.get("has_ok_aabb", false)):
		var rel_xf := Transform3D.IDENTITY
		var cur_n: Node = damage_rig.get("mesh_inst", null) as Node
		while cur_n != null and cur_n != vc_node:
			if cur_n is Node3D:
				rel_xf = (cur_n as Node3D).transform * rel_xf
			cur_n = cur_n.get_parent()
		var ok_mn: Vector3 = damage_rig["ok_min"] as Vector3
		var ok_mx: Vector3 = damage_rig["ok_max"] as Vector3
		for cx_i: int in range(2):
			for cy_i: int in range(2):
				for cz_i: int in range(2):
					var c_pt := Vector3(
						ok_mn.x if cx_i == 0 else ok_mx.x,
						ok_mn.y if cy_i == 0 else ok_mx.y,
						ok_mn.z if cz_i == 0 else ok_mx.z
					)
					var w_pt: Vector3 = rel_xf * c_pt
					var cur_mn: Vector3 = mm[0] as Vector3
					var cur_mx: Vector3 = mm[1] as Vector3
					mm[0] = Vector3(minf(cur_mn.x, w_pt.x), minf(cur_mn.y, w_pt.y), minf(cur_mn.z, w_pt.z))
					mm[1] = Vector3(maxf(cur_mx.x, w_pt.x), maxf(cur_mx.y, w_pt.y), maxf(cur_mx.z, w_pt.z))
	else:
		_vc_collect_aabb(vc_node, Transform3D.IDENTITY, mm)
	var mn: Vector3 = mm[0] as Vector3
	var mx: Vector3 = mm[1] as Vector3
	var raw_w: float = maxf(0.5, mx.x - mn.x)
	var raw_l: float = maxf(1.0, mx.z - mn.z)

	var is_tank: bool = (vehicle_type == "rhino_tank" or vcls == "tank")
	var rig: Dictionary = get_vc_vehicle_rig(vehicle_type)
	var rig_sockets: Dictionary = rig.get("sockets", {}) as Dictionary if rig.has("sockets") else {}

	var wheel_r: float = float(rig.get("wheel_r", 0.35))
	var wheel_glb: String = String(rig.get("wheel_glb", "sm_wheel_classic.glb"))
	var front_w_scale: float = float(rig.get("front_width_scale", 1.0))
	var rear_w_scale: float = float(rig.get("rear_width_scale", 1.0))
	var rest_susp_offset: float = float(rig.get("rest_susp_offset", 0.0))
	var susp_low: float = float(rig.get("susp_low", -0.15))
	var susp_up: float = float(rig.get("susp_up", 0.25))
	var has_wheels: bool = bool(rig.get("has_wheels", dom == "land" and not is_bike_v))
	var ground_clear: float = 0.11
	if rig.is_empty():
		if vcls in ["super", "sport", "muscle", "convertible"]:
			wheel_r = 0.34
			ground_clear = 0.06
			wheel_glb = "sm_wheel_sport.glb"
		elif vcls in ["suv", "pickup", "offroad"]:
			wheel_r = 0.41
			ground_clear = 0.18
			wheel_glb = "sm_wheel_offroad.glb"
		elif vcls in ["truck", "van", "bus", "emergency", "military"]:
			wheel_r = 0.43
			ground_clear = 0.20
			wheel_glb = "sm_wheel_truck.glb"
		elif is_bike_v or dom != "land":
			ground_clear = 0.0

	var min_wheel_sock_y: float = 1e6
	for wk: String in ["wheel_lf", "wheel_rf", "wheel_lm", "wheel_rm", "wheel_lb", "wheel_rb"]:
		if rig_sockets.has(wk):
			min_wheel_sock_y = minf(min_wheel_sock_y, float((rig_sockets[wk] as Array)[1]))

	var y_lift: float = -mn.y + ground_clear
	if dom == "water":
		y_lift = -mn.y - 0.24
	elif has_wheels and min_wheel_sock_y < 1e5:
		y_lift = wheel_r - (min_wheel_sock_y + rest_susp_offset)
		if mn.y + y_lift < 0.035:
			y_lift = -mn.y + 0.035
	elif dom != "land" or is_bike_v or not has_wheels:
		y_lift = -mn.y

	vc_node.position = Vector3(0.0, y_lift, 0.0)
	visual_root.add_child(vc_node)

	var fl_pivot: Node3D = null
	var fr_pivot: Node3D = null
	var wheel_holders: Array[Node3D] = []
	var wheel_rest_positions: Array[Vector3] = []
	var wheel_spin_pivots: Array[Node3D] = []
	var wheels: Array[MeshInstance3D] = []

	if has_wheels:
		var p_lf: Vector3
		var p_rf: Vector3
		var p_lb: Vector3
		var p_rb: Vector3
		if rig_sockets.has("wheel_lf") and rig_sockets.has("wheel_rf") and rig_sockets.has("wheel_lb") and rig_sockets.has("wheel_rb"):
			var slf: Array = rig_sockets["wheel_lf"] as Array
			var srf: Array = rig_sockets["wheel_rf"] as Array
			var slb: Array = rig_sockets["wheel_lb"] as Array
			var srb: Array = rig_sockets["wheel_rb"] as Array
			p_lf = Vector3(float(slf[0]), maxf(wheel_r, float(slf[1]) + rest_susp_offset + y_lift), float(slf[2]))
			p_rf = Vector3(float(srf[0]), maxf(wheel_r, float(srf[1]) + rest_susp_offset + y_lift), float(srf[2]))
			p_lb = Vector3(float(slb[0]), maxf(wheel_r, float(slb[1]) + rest_susp_offset + y_lift), float(slb[2]))
			p_rb = Vector3(float(srb[0]), maxf(wheel_r, float(srb[1]) + rest_susp_offset + y_lift), float(srb[2]))
		else:
			var wx: float = clampf(raw_w * 0.355, 0.72, 1.22)
			var wz_front: float = clampf(mn.z * 0.56, -raw_l * 0.36, -0.85)
			var wz_rear: float = clampf(mx.z * 0.57, 0.85, raw_l * 0.38)
			p_lf = Vector3(-wx, wheel_r, wz_front)
			p_rf = Vector3(wx, wheel_r, wz_front)
			p_lb = Vector3(-wx, wheel_r, wz_rear)
			p_rb = Vector3(wx, wheel_r, wz_rear)

		fl_pivot = Node3D.new()
		fl_pivot.position = p_lf
		visual_root.add_child(fl_pivot)
		fr_pivot = Node3D.new()
		fr_pivot.position = p_rf
		visual_root.add_child(fr_pivot)
		var rl_holder := Node3D.new()
		rl_holder.position = p_lb
		visual_root.add_child(rl_holder)
		var rr_holder := Node3D.new()
		rr_holder.position = p_rb
		visual_root.add_child(rr_holder)

		wheel_holders.append(fl_pivot)
		wheel_holders.append(fr_pivot)
		wheel_holders.append(rl_holder)
		wheel_holders.append(rr_holder)
		wheel_rest_positions.append(p_lf)
		wheel_rest_positions.append(p_rf)
		wheel_rest_positions.append(p_lb)
		wheel_rest_positions.append(p_rb)

		wheel_spin_pivots.append(_vc_mount_real_wheel(fl_pivot, wheel_glb, wheel_r, false, front_w_scale))
		wheel_spin_pivots.append(_vc_mount_real_wheel(fr_pivot, wheel_glb, wheel_r, true, front_w_scale))
		wheel_spin_pivots.append(_vc_mount_real_wheel(rl_holder, wheel_glb, wheel_r, false, rear_w_scale))
		if p_lb.distance_to(p_rb) > 0.06:
			wheel_spin_pivots.append(_vc_mount_real_wheel(rr_holder, wheel_glb, wheel_r, true, rear_w_scale))
		else:
			var shared_piv := Node3D.new()
			shared_piv.set_meta("wheel_r", wheel_r)
			rr_holder.add_child(shared_piv)
			wheel_spin_pivots.append(shared_piv)

		if rig_sockets.has("wheel_lm") and rig_sockets.has("wheel_rm"):
			var slm: Array = rig_sockets["wheel_lm"] as Array
			var srm: Array = rig_sockets["wheel_rm"] as Array
			var p_lm := Vector3(float(slm[0]), maxf(wheel_r, float(slm[1]) + rest_susp_offset + y_lift), float(slm[2]))
			var p_rm := Vector3(float(srm[0]), maxf(wheel_r, float(srm[1]) + rest_susp_offset + y_lift), float(srm[2]))
			var ml_holder := Node3D.new()
			ml_holder.position = p_lm
			visual_root.add_child(ml_holder)
			var mr_holder := Node3D.new()
			mr_holder.position = p_rm
			visual_root.add_child(mr_holder)
			wheel_holders.append(ml_holder)
			wheel_holders.append(mr_holder)
			wheel_rest_positions.append(p_lm)
			wheel_rest_positions.append(p_rm)
			wheel_spin_pivots.append(_vc_mount_real_wheel(ml_holder, wheel_glb, wheel_r, false, rear_w_scale))
			wheel_spin_pivots.append(_vc_mount_real_wheel(mr_holder, wheel_glb, wheel_r, true, rear_w_scale))

		for sp_piv: Node3D in wheel_spin_pivots:
			var anchor := MeshInstance3D.new()
			anchor.name = "WheelAnchor"
			sp_piv.add_child(anchor)
			wheels.append(anchor)

	var vc_skel: Skeleton3D = _vc_find_skeleton(vc_node)
	var bike_skel: Skeleton3D = null
	var bike_fork_bone: int = -1
	var bike_bar_bone: int = -1
	var bike_wf_bone: int = -1
	var bike_wr_bone: int = -1
	var bike_wheel_locals: Array[Vector3] = []
	if is_bike_v and vc_skel != null:
		bike_skel = vc_skel
		bike_fork_bone = vc_skel.find_bone("forks_front")
		bike_bar_bone = vc_skel.find_bone("handlebars")
		if bike_bar_bone < 0:
			for bi_hb: int in range(vc_skel.get_bone_count()):
				if vc_skel.get_bone_name(bi_hb).to_lower().contains("handlebars"):
					bike_bar_bone = bi_hb
					break
		bike_wf_bone = vc_skel.find_bone("wheel_front")
		bike_wr_bone = vc_skel.find_bone("wheel_rear")
	if is_bike_v:
		var bb: Dictionary = rig.get("bike_bones", {}) as Dictionary if rig.has("bike_bones") else {}
		if bb.has("wheel_front_pos") and bb.has("wheel_rear_pos"):
			var wfp: Array = bb["wheel_front_pos"] as Array
			var wrp: Array = bb["wheel_rear_pos"] as Array
			bike_wheel_locals.append(Vector3(float(wfp[0]), maxf(wheel_r, float(wfp[1]) + y_lift), float(wfp[2])))
			bike_wheel_locals.append(Vector3(float(wrp[0]), maxf(wheel_r, float(wrp[1]) + y_lift), float(wrp[2])))
		else:
			bike_wheel_locals.append(Vector3(0.0, wheel_r, -sz.z * 0.34))
			bike_wheel_locals.append(Vector3(0.0, wheel_r, sz.z * 0.34))
	var tank_skel: Skeleton3D = null
	var tank_turret_bone: int = -1
	if is_tank and vc_skel != null:
		tank_skel = vc_skel
		tank_turret_bone = vc_skel.find_bone("turret")

	# 前照灯与尾灯光源（优先读取骨骼插槽坐标）
	var hl_x: float = 0.58
	var hl_y: float = maxf(0.58, wheel_r + 0.32)
	var hl_z: float = minf(mn.z, -sz.z * 0.45) - 0.05
	if rig_sockets.has("headlights"):
		var shl: Array = rig_sockets["headlights"] as Array
		hl_x = absf(float(shl[0]))
		hl_y = maxf(0.45, float(shl[1]) + y_lift)
		hl_z = float(shl[2]) - 0.04
	var tl_z: float = maxf(mx.z, sz.z * 0.45)
	var tl_y: float = maxf(0.56, wheel_r + 0.30)
	if rig_sockets.has("taillights"):
		var stl: Array = rig_sockets["taillights"] as Array
		tl_y = maxf(0.45, float(stl[1]) + y_lift)
		tl_z = float(stl[2])
	var headlight_spots: Array[SpotLight3D] = []
	if dom == "land":
		for sx: float in ([-hl_x, hl_x] if (not is_bike_v and hl_x > 0.12) else [0.0]):
			var sp := SpotLight3D.new()
			sp.light_color = Color(1.0, 0.96, 0.84)
			sp.light_energy = 4.6
			sp.spot_range = 44.0
			sp.spot_angle = 36.0
			sp.spot_attenuation = 1.25
			sp.position = Vector3(sx, hl_y, hl_z)
			sp.rotation_degrees.x = -7.0
			sp.visible = false
			visual_root.add_child(sp)
			headlight_spots.append(sp)

	var tail_omni := OmniLight3D.new()
	tail_omni.light_color = Color(1.0, 0.14, 0.20)
	tail_omni.light_energy = 0.9
	tail_omni.omni_range = 5.5
	tail_omni.position = Vector3(0.0, tl_y, tl_z + 0.25)
	tail_omni.visible = false
	visual_root.add_child(tail_omni)

	if dom == "land":
		var ush_pm := PlaneMesh.new()
		ush_pm.size = Vector2(raw_w * 1.06, raw_l * 1.02)
		var ush_mi := MeshInstance3D.new()
		ush_mi.mesh = ush_pm
		ush_mi.material_override = _get_veh_underbody_shadow_mat()
		ush_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ush_mi.position = Vector3(0.0, 0.038, 0.0)
		visual_root.add_child(ush_mi)

	# 警用/消防/救护/巡逻艇/警用直升机爆闪灯珠与光源
	var siren_omni: OmniLight3D = null
	if has_siren_equip and siren_left_mat != null and siren_right_mat != null:
		var strobe_pos_l := Vector3(-0.36, mx.y + y_lift + 0.04, -0.14)
		var strobe_pos_r := Vector3(0.36, mx.y + y_lift + 0.04, -0.14)
		var strobe_sz := Vector3(0.22, 0.08, 0.12)
		if vehicle_type in ["vice_cheetah", "fbi_washington", "fbi_rancher"]:
			if rig_sockets.has("dashlight"):
				var dl: Array = rig_sockets["dashlight"] as Array
				var dash_p := Vector3(float(dl[0]), float(dl[1]) + y_lift, float(dl[2]))
				strobe_pos_l = dash_p + Vector3(-0.08, 0.0, 0.0)
				strobe_pos_r = dash_p + Vector3(0.08, 0.0, 0.0)
			else:
				strobe_pos_l = Vector3(0.24, mx.y + y_lift - 0.24, -0.42)
				strobe_pos_r = Vector3(0.38, mx.y + y_lift - 0.24, -0.42)
			strobe_sz = Vector3(0.11, 0.06, 0.08)
		elif dom == "air":
			strobe_pos_l = Vector3(-0.32, mn.y + y_lift + 0.14, -0.55)
			strobe_pos_r = Vector3(0.32, mn.y + y_lift + 0.14, -0.55)
			strobe_sz = Vector3(0.14, 0.08, 0.14)
		elif dom == "water":
			strobe_pos_l = Vector3(-0.28, mx.y + y_lift + 0.05, 0.18)
			strobe_pos_r = Vector3(0.28, mx.y + y_lift + 0.05, 0.18)
		elif rig_sockets.has("sirens"):
			var sr_a: Array = rig_sockets["sirens"] as Array
			var sx_abs: float = maxf(0.26, absf(float(sr_a[0])))
			var sy_w: float = float(sr_a[1]) + y_lift
			var sz_w: float = float(sr_a[2])
			strobe_pos_l = Vector3(-sx_abs, sy_w, sz_w)
			strobe_pos_r = Vector3(sx_abs, sy_w, sz_w)
		var b_l: MeshInstance3D = _box(visual_root, strobe_pos_l, strobe_sz, siren_left_mat)
		var b_r: MeshInstance3D = _box(visual_root, strobe_pos_r, strobe_sz, siren_right_mat)
		b_l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b_r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		siren_omni = OmniLight3D.new()
		siren_omni.light_color = Color(0.24, 0.56, 1.0)
		siren_omni.light_energy = 2.6
		siren_omni.omni_range = 15.0
		siren_omni.position = (strobe_pos_l + strobe_pos_r) * 0.5 + Vector3(0.0, 0.18 if dom != "air" else -0.18, 0.0)
		siren_omni.visible = false
		visual_root.add_child(siren_omni)

	# 坦克炮塔、直升机/飞机骨骼旋翼与警用探照灯挂点
	var turret: Node3D = null
	var cannon_muzzle: Marker3D = null
	if is_tank:
		turret = Node3D.new()
		turret.position = Vector3(0.0, mx.y + y_lift - 0.55, 0.0)
		visual_root.add_child(turret)
		cannon_muzzle = Marker3D.new()
		cannon_muzzle.position = Vector3(0.0, 0.15, mn.z - 0.6)
		turret.add_child(cannon_muzzle)

	var main_rotor: Node3D = null
	var tail_rotor: Node3D = null
	var heli_skel: Skeleton3D = null
	var heli_top_rotor_bone: int = -1
	var heli_rear_rotor_bone: int = -1
	var heli_prop_bone: int = -1
	if dom == "air":
		main_rotor = Node3D.new()
		main_rotor.position = Vector3(0.0, mx.y + y_lift - 0.15, 0.0)
		visual_root.add_child(main_rotor)
		tail_rotor = Node3D.new()
		tail_rotor.position = Vector3(0.25, mx.y + y_lift - 0.65, mx.z * 0.86)
		visual_root.add_child(tail_rotor)
		if vc_skel != null:
			heli_skel = vc_skel
			heli_top_rotor_bone = vc_skel.find_bone("toprotor")
			if heli_top_rotor_bone < 0:
				heli_top_rotor_bone = vc_skel.find_bone("moving_rotor")
			heli_rear_rotor_bone = vc_skel.find_bone("rearrotor")
			if heli_rear_rotor_bone < 0:
				heli_rear_rotor_bone = vc_skel.find_bone("backrotor")
			heli_prop_bone = vc_skel.find_bone("boat_moving_hi")

	var sl_dict: Dictionary = {
		"searchlight_gimbal": null,
		"searchlight_spot": null,
		"searchlight_beam_pivot": null,
		"searchlight_beam_mat": null,
		"searchlight_ground_disc": null,
		"searchlight_disc_mat": null,
	}
	if vehicle_type in ["police_maverick", "chopper", "vcpd_heli"]:
		sl_dict = _build_heli_searchlight(visual_root, raw_l * 0.5, _dark_carbon, _chrome_mat)
		if sl_dict["searchlight_gimbal"] != null:
			(sl_dict["searchlight_gimbal"] as Node3D).position = Vector3(0.0, mn.y + y_lift + 0.16, mn.z * 0.45)

	return {
		"fl_pivot": fl_pivot,
		"fr_pivot": fr_pivot,
		"wheels": wheels,
		"wheel_spin_pivots": wheel_spin_pivots,
		"siren_left_mat": siren_left_mat,
		"siren_right_mat": siren_right_mat,
		"main_rotor": main_rotor,
		"tail_rotor": tail_rotor,
		"heli_skel": heli_skel,
		"heli_top_rotor_bone": heli_top_rotor_bone,
		"heli_rear_rotor_bone": heli_rear_rotor_bone,
		"heli_prop_bone": heli_prop_bone,
		"rotor_blur_mat": null,
		"prop_pivots": [] as Array[Node3D],
		"rudder_pivots": [] as Array[Node3D],
		"head_mat": head_mat,
		"blinker_mat": blinker_mat,
		"headlight_spots": headlight_spots,
		"headlight_cones": [] as Array[MeshInstance3D],
		"tail_omni": tail_omni,
		"siren_omni": siren_omni,
		"glass_inst": null,
		"glb_paint_mats": paint_mats,
		"glb_all_mats": all_mats,
		"cockpit_root": null,
		"steering_wheel_pivot": null,
		"driver_hands": null,
		"rpm_bar_mesh": null,
		"center_screen_mat": null,
		"cockpit_eye": Vector3(-0.35, maxf(1.05, mx.y + y_lift - 0.34), -0.05),
		"searchlight_gimbal": sl_dict["searchlight_gimbal"],
		"searchlight_spot": sl_dict["searchlight_spot"],
		"searchlight_beam_pivot": sl_dict["searchlight_beam_pivot"],
		"searchlight_beam_mat": sl_dict["searchlight_beam_mat"],
		"searchlight_ground_disc": sl_dict["searchlight_ground_disc"],
		"searchlight_disc_mat": sl_dict["searchlight_disc_mat"],
		"door_left_pivot": null,
		"door_right_pivot": null,
		"trunk_pivot": null,
		"trunk_bay": null,
		"hood_pivot": null,
		"turret_pivot": turret,
		"cannon_muzzle": cannon_muzzle,
		"wheel_holders": wheel_holders,
		"wheel_rest_positions": wheel_rest_positions,
		"wheel_r": wheel_r,
		"susp_low": susp_low,
		"susp_up": susp_up,
		"bike_skel": bike_skel,
		"bike_fork_bone": bike_fork_bone,
		"bike_bar_bone": bike_bar_bone,
		"bike_wf_bone": bike_wf_bone,
		"bike_wr_bone": bike_wr_bone,
		"bike_wheel_locals": bike_wheel_locals,
		"tank_skel": tank_skel,
		"tank_turret_bone": tank_turret_bone,
		"damage_rig": damage_rig,
		"vc_root_node": vc_node,
	}


static func _box(parent: Node3D, pos: Vector3, sz: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func _cyl(parent: Node3D, pos: Vector3, r: float, h: float, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = 14
	mi.mesh = cm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func _attach_class_equipment(
	visual_root: Node3D,
	vcls: String,
	sz: Vector3,
	chrome_mat: Material,
	dark_mat: Material,
	res: Dictionary,
	vehicle_type: String = ""
) -> void:
	var red_glow := _mat(Color(1.0, 0.14, 0.16), 0.12, 0.0, Color(1.0, 0.12, 0.14), 3.2)
	var blue_glow := _mat(Color(0.14, 0.42, 1.0), 0.12, 0.0, Color(0.12, 0.44, 1.0), 3.2)
	var white_mat := _mat(Color(0.96, 0.96, 0.98), 0.22, 0.10)
	var crimson_mat := _mat(Color(0.86, 0.10, 0.12), 0.20, 0.25)
	# 1986 罪恶都市特种车型细部特征（仅匹配碳纤维/镀铬精饰，不覆盖已精雕的 GLB 主超跑）
	match vehicle_type:
		"cheetah":
			# 法拉利 Testarossa 标志性碳黑侧面风道导流鳍片
			for side_c: float in [-1.0, 1.0]:
				for rib_y: float in [0.48, 0.56, 0.64]:
					_box(visual_root, Vector3(side_c * (sz.x * 0.49), rib_y, 0.14), Vector3(0.03, 0.024, sz.z * 0.34), dark_mat)
		"deluxo":
			# 德罗宁 DMC-12 标志性碳黑后窗阶梯百叶窗
			for lv_i: int in range(4):
				_box(visual_root, Vector3(0.0, sz.y * 0.72 - float(lv_i) * 0.06, sz.z * 0.22 + float(lv_i) * 0.12), Vector3(sz.x * 0.66, 0.028, 0.10), dark_mat)
		"stretch", "love_fist", "romero":
			# 加长礼宾车镀铬腰线与车顶侧灯
			for side_l: float in [-1.0, 1.0]:
				_box(visual_root, Vector3(side_l * (sz.x * 0.49), 0.56, 0.0), Vector3(0.03, 0.045, sz.z * 0.82), chrome_mat)
		"voodoo":
			# 1960 海地帮低底盘老爷车镀铬侧矛
			for side_v: float in [-1.0, 1.0]:
				_box(visual_root, Vector3(side_v * (sz.x * 0.49), 0.64, sz.z * 0.30), Vector3(0.04, 0.12, sz.z * 0.24), chrome_mat)
		"patriot":
			# 军用悍马前防撞钢架与斜背货舱盖
			_box(visual_root, Vector3(0.0, 0.72, -sz.z * 0.50), Vector3(sz.x * 0.86, 0.42, 0.08), dark_mat)
			var slant := _box(visual_root, Vector3(0.0, sz.y * 0.82, sz.z * 0.28), Vector3(sz.x * 0.82, 0.07, sz.z * 0.40), dark_mat)
			slant.rotation_degrees.x = -24.0
		"hunter", "attack_heli":
			# AH-64 阿帕奇武装直升机双侧短翼、地狱火四联装火箭巢与机鼻 30mm 链炮
			var olive_h := _mat(Color(0.24, 0.30, 0.18), 0.62, 0.14)
			_box(visual_root, Vector3(0.0, 1.35, -0.35), Vector3(4.6, 0.16, 0.78), olive_h)
			for wx_h: float in [-1.95, 1.95]:
				_cyl(visual_root, Vector3(wx_h, 1.15, -0.38), 0.22, 1.35, dark_mat, Vector3(90.0, 0.0, 0.0))
				_cyl(visual_root, Vector3(wx_h * 0.74, 1.15, -0.38), 0.14, 1.45, olive_h, Vector3(90.0, 0.0, 0.0))
			_cyl(visual_root, Vector3(0.0, 0.62, -3.45), 0.06, 1.25, dark_mat, Vector3(90.0, 0.0, 0.0))
	match vcls:
		"firetruck":
			_box(visual_root, Vector3(0.0, sz.y + 0.18, 0.55), Vector3(0.68, 0.18, sz.z * 0.62), chrome_mat)
			_cyl(visual_root, Vector3(0.0, sz.y + 0.42, -0.55), 0.14, 0.34, chrome_mat)
			_cyl(visual_root, Vector3(0.0, sz.y + 0.56, -0.92), 0.06, 0.72, chrome_mat, Vector3(84.0, 0.0, 0.0))
			_box(visual_root, Vector3(0.0, sz.y + 0.10, -sz.z * 0.28), Vector3(1.18, 0.16, 0.28), crimson_mat)
			res["siren_red"] = _box(visual_root, Vector3(-0.34, sz.y + 0.14, -sz.z * 0.28), Vector3(0.42, 0.16, 0.24), red_glow).material_override
			res["siren_blue"] = _box(visual_root, Vector3(0.34, sz.y + 0.14, -sz.z * 0.28), Vector3(0.42, 0.16, 0.24), white_mat).material_override
		"ambulance":
			_box(visual_root, Vector3(0.0, sz.y * 0.72, 0.42), Vector3(sz.x * 0.94, sz.y * 0.62, sz.z * 0.56), white_mat)
			for side_x: float in [-sz.x * 0.48, sz.x * 0.48]:
				_box(visual_root, Vector3(side_x, sz.y * 0.78, 0.45), Vector3(0.04, 0.48, 0.14), crimson_mat)
				_box(visual_root, Vector3(side_x, sz.y * 0.78, 0.45), Vector3(0.04, 0.14, 0.48), crimson_mat)
			res["siren_red"] = _box(visual_root, Vector3(-0.32, sz.y + 0.12, -sz.z * 0.18), Vector3(0.38, 0.15, 0.22), red_glow).material_override
			res["siren_blue"] = _box(visual_root, Vector3(0.32, sz.y + 0.12, -sz.z * 0.18), Vector3(0.38, 0.15, 0.22), white_mat).material_override
		"swat_van", "fbi_suv", "fbi_car", "vice_police":
			var bar_y: float = sz.y + 0.04 if vcls != "vice_police" else sz.y * 0.76
			var bar_z: float = -sz.z * 0.12 if vcls != "vice_police" else -sz.z * 0.22
			_box(visual_root, Vector3(0.0, bar_y, bar_z), Vector3(0.92 if vcls != "vice_police" else 0.34, 0.12, 0.20), dark_mat)
			res["siren_red"] = _box(visual_root, Vector3(-0.26 if vcls != "vice_police" else -0.08, bar_y + 0.03, bar_z), Vector3(0.34 if vcls != "vice_police" else 0.14, 0.12, 0.18), red_glow).material_override
			res["siren_blue"] = _box(visual_root, Vector3(0.26 if vcls != "vice_police" else 0.08, bar_y + 0.03, bar_z), Vector3(0.34 if vcls != "vice_police" else 0.14, 0.12, 0.18), blue_glow).material_override
		"pizza_scooter":
			_box(visual_root, Vector3(0.0, 0.96, 0.62), Vector3(0.48, 0.36, 0.48), crimson_mat)
			_box(visual_root, Vector3(0.0, 0.96, 0.87), Vector3(0.34, 0.14, 0.03), white_mat)
		"icecream":
			var cone_mat := _mat(Color(0.88, 0.66, 0.34), 0.65, 0.0)
			var scoop_mat := _mat(Color(1.0, 0.56, 0.78), 0.32, 0.0, Color(1.0, 0.38, 0.68), 0.4)
			_cyl(visual_root, Vector3(0.0, sz.y + 0.38, 0.10), 0.30, 0.72, cone_mat)
			var sc := MeshInstance3D.new()
			var sp := SphereMesh.new()
			sp.radius = 0.42
			sp.height = 0.84
			sc.mesh = sp
			sc.position = Vector3(0.0, sz.y + 0.92, 0.10)
			sc.material_override = scoop_mat
			visual_root.add_child(sc)
		"flame_muscle":
			var flame_mat := _mat(Color(1.0, 0.48, 0.08), 0.18, 0.45, Color(1.0, 0.38, 0.05), 0.65)
			for side_f: float in [-1.0, 1.0]:
				_cyl(visual_root, Vector3(side_f * (sz.x * 0.52), 0.28, 0.12), 0.055, sz.z * 0.58, chrome_mat, Vector3(90.0, 0.0, 0.0))
				_box(visual_root, Vector3(side_f * (sz.x * 0.51), 0.56, -sz.z * 0.14), Vector3(0.04, 0.16, sz.z * 0.38), flame_mat)
		"seaplane":
			var wing_mat := _mat(Color(0.96, 0.94, 0.88), 0.22, 0.25)
			var stripe_mat := _mat(Color(0.95, 0.22, 0.34), 0.22, 0.25)
			_box(visual_root, Vector3(0.0, 1.65, -0.35), Vector3(8.6, 0.14, 1.45), wing_mat)
			_box(visual_root, Vector3(0.0, 1.73, -0.35), Vector3(8.62, 0.04, 0.32), stripe_mat)
			for sx: float in [-1.35, 1.35]:
				_box(visual_root, Vector3(sx, 0.24, 0.10), Vector3(0.46, 0.38, 4.4), wing_mat)
				_box(visual_root, Vector3(sx, 0.88, -0.20), Vector3(0.08, 1.25, 0.12), dark_mat)
		"military_truck":
			var olive_m := _mat(Color(0.30, 0.36, 0.22), 0.72, 0.05)
			_box(visual_root, Vector3(0.0, sz.y * 0.88, 0.55), Vector3(sz.x * 0.96, sz.y * 0.65, sz.z * 0.58), olive_m)

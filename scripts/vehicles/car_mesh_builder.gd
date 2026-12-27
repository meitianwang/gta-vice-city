extends RefCounted
class_name CarMeshBuilder
## 1986 罪恶都市写实高精度 3D 载具装配系统（全系陆海空载具 GLB 精模、双层清漆车漆与特种执勤警灯配件）

static var _vc_rigs_cache: Dictionary = {}
static var _vc_rigs_loaded: bool = false
static var _veh_underbody_shadow_mats: Dictionary = {}
static var _veh_corona_mats: Dictionary = {}
static var _veh_headlight_proj_mat: StandardMaterial3D = null
static var _veh_hl_corona_mesh: QuadMesh = null
static var _veh_tl_corona_mesh: QuadMesh = null
static var _veh_sr_corona_mesh: QuadMesh = null
static var _veh_unit_plane_mesh: PlaneMesh = null
static var _veh_strobe_meshes: Dictionary = {}


static func _get_veh_hl_corona_mesh() -> QuadMesh:
	if _veh_hl_corona_mesh == null:
		_veh_hl_corona_mesh = QuadMesh.new()
		_veh_hl_corona_mesh.size = Vector2(0.95, 0.62)
	return _veh_hl_corona_mesh


static func _get_veh_tl_corona_mesh() -> QuadMesh:
	if _veh_tl_corona_mesh == null:
		_veh_tl_corona_mesh = QuadMesh.new()
		_veh_tl_corona_mesh.size = Vector2(0.56, 0.56)
	return _veh_tl_corona_mesh


static func _get_veh_sr_corona_mesh() -> QuadMesh:
	if _veh_sr_corona_mesh == null:
		_veh_sr_corona_mesh = QuadMesh.new()
		_veh_sr_corona_mesh.size = Vector2(0.84, 0.84)
	return _veh_sr_corona_mesh


static func _get_veh_unit_plane_mesh() -> PlaneMesh:
	if _veh_unit_plane_mesh == null:
		_veh_unit_plane_mesh = PlaneMesh.new()
		_veh_unit_plane_mesh.size = Vector2(1.0, 1.0)
	return _veh_unit_plane_mesh


static func _get_veh_strobe_mesh(rad: float) -> SphereMesh:
	var key: int = int(roundf(rad * 1000.0))
	if _veh_strobe_meshes.has(key):
		return _veh_strobe_meshes[key] as SphereMesh
	var sm := SphereMesh.new()
	sm.radius = float(key) * 0.001
	sm.height = sm.radius * 1.35
	sm.radial_segments = 10
	sm.rings = 5
	_veh_strobe_meshes[key] = sm
	return sm


static func _get_veh_corona_mat(kind: String) -> StandardMaterial3D:
	if _veh_corona_mats.has(kind):
		return _veh_corona_mats[kind] as StandardMaterial3D
	var tex_p: String = "res://assets/vc/fx/coronaheadlightline.png" if kind == "headlight" else "res://assets/vc/fx/coronastar.png"
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.no_depth_test = false
	var loaded_tx: Texture2D = VCAssetLoader.load_texture(tex_p, false)
	if loaded_tx != null:
		m.albedo_texture = loaded_tx
	if kind == "headlight":
		m.albedo_color = Color(1.0, 0.96, 0.84, 0.86)
	elif kind == "taillight":
		m.albedo_color = Color(1.0, 0.14, 0.18, 0.78)
	elif kind == "siren_red":
		m.albedo_color = Color(1.0, 0.16, 0.22, 0.90)
	else:
		m.albedo_color = Color(0.22, 0.56, 1.0, 0.90)
	_veh_corona_mats[kind] = m
	return m


static func _get_veh_headlight_proj_mat() -> StandardMaterial3D:
	if _veh_headlight_proj_mat != null:
		return _veh_headlight_proj_mat
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var tx: Texture2D = VCAssetLoader.load_texture("res://assets/vc/fx/headlight.png", false)
	if tx != null and tx.get_image() != null:
		var img: Image = tx.get_image().duplicate()
		img.convert(Image.FORMAT_RGBA8)
		for py: int in range(img.get_height()):
			for px: int in range(img.get_width()):
				var c: Color = img.get_pixel(px, py)
				var lum: float = clampf((c.r + c.g + c.b) / 3.0, 0.0, 1.0)
				img.set_pixel(px, py, Color(1.0, 0.96, 0.84, lum * c.a * 0.44))
		m.albedo_texture = ImageTexture.create_from_image(img)
	else:
		m.albedo_texture = tx
		m.albedo_color = Color(1.0, 0.96, 0.84, 0.36)
	_veh_headlight_proj_mat = m
	return m
static var _transparent_tread_mat: StandardMaterial3D = null


static func clear_cache() -> void:
	_prepared_veh_meshes.clear()
	_detached_part_mesh_cache.clear()
	_normalized_scratch_tex_cache.clear()
	_shattered_glass_tex = null
	_vc_rigs_cache.clear()
	_vc_rigs_loaded = false
	_veh_underbody_shadow_mats.clear()
	_veh_corona_mats.clear()
	_veh_headlight_proj_mat = null
	_transparent_tread_mat = null
	_veh_hl_corona_mesh = null
	_veh_tl_corona_mesh = null
	_veh_sr_corona_mesh = null
	_veh_unit_plane_mesh = null
	_veh_strobe_meshes.clear()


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


static func _get_veh_underbody_shadow_mat(shadow_kind: String = "car") -> StandardMaterial3D:
	if _veh_underbody_shadow_mats.has(shadow_kind):
		return _veh_underbody_shadow_mats[shadow_kind] as StandardMaterial3D
	var tex_path: String = "res://assets/vc/fx/shad_car.png"
	if shadow_kind == "bike":
		tex_path = "res://assets/vc/fx/shad_bike.png"
	elif shadow_kind == "heli":
		tex_path = "res://assets/vc/fx/shad_heli.png"
	elif shadow_kind == "rc":
		tex_path = "res://assets/vc/fx/shad_rcbaron.png"
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var loaded_tx: Texture2D = VCAssetLoader.load_texture(tex_path, false)
	if loaded_tx != null:
		var simg: Image = loaded_tx.get_image()
		if simg != null:
			var out_img := Image.create(simg.get_width(), simg.get_height(), false, Image.FORMAT_RGBA8)
			for py: int in range(simg.get_height()):
				for px: int in range(simg.get_width()):
					var c: Color = simg.get_pixel(px, py)
					var lum: float = clampf((c.r + c.g + c.b) / 3.0, 0.0, 1.0)
					var mask_a: float = c.a * (lum if c.a > 0.96 else 1.0)
					out_img.set_pixel(px, py, Color(0.0, 0.0, 0.0, mask_a * 0.64))
			m.albedo_texture = ImageTexture.create_from_image(out_img)
		else:
			m.albedo_texture = loaded_tx
			m.albedo_color = Color(0.0, 0.0, 0.0, 0.62)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_veh_underbody_shadow_mats[shadow_kind] = m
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
	"zebra": "zebra.glb",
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



static func build_vehicle_visuals(
	visual_root: Node3D,
	vehicle_type: String,
	sz: Vector3,
	body_paint_mat: StandardMaterial3D,
	tail_light_mat: StandardMaterial3D,
	paint_color: Color,
	has_underglow: bool,
	paint2_color: Color = Color(-1.0, -1.0, -1.0, -1.0),
	requested_extra_idx: int = -2
) -> Dictionary:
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
	var vcls: String = String(spec.get("visual_class", "sedan"))
	var dom: String = String(spec.get("domain", "land"))
	var is_bike_v: bool = bool(spec.get("is_bike", false))

	return _build_vc_real_vehicle(
		visual_root, vehicle_type, vcls, dom, is_bike_v, sz,
		body_paint_mat, tail_light_mat, paint_color, has_underglow,
		dark_carbon, chrome_mat, glass_mat, head_mat, blinker_mat,
		paint2_color, requested_extra_idx
	)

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
	var crack_tex: Texture2D = VCAssetLoader.load_texture("res://assets/vc/fx/wincrack_32.png")
	if crack_tex != null:
		_shattered_glass_tex = crack_tex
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
	var per_surf_win_dam_idx: Array = []
	var dam_only_surfs: Dictionary = {}
	var glass_dam_surfs: Dictionary = {}

	for si: int in range(src_mesh.get_surface_count()):
		var arrs: Array = src_mesh.surface_get_arrays(si)
		var bones_arr: Variant = arrs[Mesh.ARRAY_BONES]
		var idx_arr: Variant = arrs[Mesh.ARRAY_INDEX]
		var vtx_arr: Variant = arrs[Mesh.ARRAY_VERTEX]
		var smat_chk: Material = src_mesh.surface_get_material(si)
		var smat_u: String = smat_chk.resource_name.to_upper() if smat_chk != null else ""
		var is_glass_cand: bool = smat_u.contains("WHITE128C_FLATBED") or smat_u.contains("WHITE128A_STRETCH") or smat_u.contains("WHITE64A_OCEANIC") or smat_u.begins_with("VC_GLASS") or smat_u.contains("WINCRACK")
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
			var v_is_win_dam := PackedByteArray()
			v_is_win_dam.resize(nv)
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
				var bn_l: String = sk.get_bone_name(dom_b).to_lower() if (dom_b >= 0 and dom_b < sk.get_bone_count()) else ""
				var is_win_b: bool = bn_l.begins_with("windscreen") or bn_l.begins_with("win_")
				v_is_dam[v_i] = 1 if is_d else 0
				v_is_win_dam[v_i] = 1 if (is_d and is_win_b) else 0
				if not is_d:
					surf_all_dam = false
					surf_all_win = false
				elif surf_all_win and not is_win_b:
					surf_all_win = false
				var vp: Vector3 = va[v_i]
				bone_sums[dom_b] = (bone_sums.get(dom_b, Vector3.ZERO) as Vector3) + vp
				bone_counts[dom_b] = int(bone_counts.get(dom_b, 0)) + 1
				if not is_d:
					has_ok_vtx = true
					ok_min = Vector3(minf(ok_min.x, vp.x), minf(ok_min.y, vp.y), minf(ok_min.z, vp.z))
					ok_max = Vector3(maxf(ok_max.x, vp.x), maxf(ok_max.y, vp.y), maxf(ok_max.z, vp.z))
			if surf_all_win and is_glass_cand:
				glass_dam_surfs[si] = true
			elif surf_all_dam:
				dam_only_surfs[si] = true

			var src_idx: PackedInt32Array = idx_arr as PackedInt32Array if idx_arr is PackedInt32Array else PackedInt32Array()
			if src_idx.is_empty():
				src_idx.resize(nv)
				for q_i: int in range(nv):
					src_idx[q_i] = q_i
			var clean_idx := PackedInt32Array()
			var wd_idx := PackedInt32Array()
			var tri_cnt: int = src_idx.size() / 3
			var dropped_any: bool = false
			var split_win_dam: bool = is_glass_cand and not surf_all_win
			for t_i: int in range(tri_cnt):
				var i0: int = src_idx[t_i * 3]
				var i1: int = src_idx[t_i * 3 + 1]
				var i2: int = src_idx[t_i * 3 + 2]
				var d_sum: int = int(v_is_dam[i0]) + int(v_is_dam[i1]) + int(v_is_dam[i2])
				if d_sum == 0 or d_sum == 3:
					if split_win_dam and d_sum == 3 and (int(v_is_win_dam[i0]) + int(v_is_win_dam[i1]) + int(v_is_win_dam[i2])) == 3:
						wd_idx.append(i0)
						wd_idx.append(i1)
						wd_idx.append(i2)
					else:
						clean_idx.append(i0)
						clean_idx.append(i1)
						clean_idx.append(i2)
				else:
					dropped_any = true
			if not wd_idx.is_empty():
				if clean_idx.is_empty():
					clean_idx = wd_idx
					wd_idx = PackedInt32Array()
					glass_dam_surfs[si] = true
					dam_only_surfs.erase(si)
				else:
					need_rebuild = true
			if dropped_any:
				need_rebuild = true
			per_surf_clean_idx.append(clean_idx)
			per_surf_win_dam_idx.append(wd_idx)
		else:
			per_surf_clean_idx.append(null)
			per_surf_win_dam_idx.append(PackedInt32Array())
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
			var smat: Material = src_mesh.surface_get_material(si2)
			var c_idx: Variant = per_surf_clean_idx[si2]
			var emit_main: bool = true
			if c_idx is PackedInt32Array:
				if (c_idx as PackedInt32Array).size() < 3:
					emit_main = false
				else:
					arrs2[Mesh.ARRAY_INDEX] = c_idx
			if emit_main:
				var new_si: int = rebuilt.get_surface_count()
				rebuilt.add_surface_from_arrays(src_mesh.surface_get_primitive_type(si2), arrs2)
				if smat != null:
					rebuilt.surface_set_material(new_si, smat)
				if glass_dam_surfs.has(si2):
					remapped_glass_dam[new_si] = true
				elif dam_only_surfs.has(si2):
					remapped_dam_only[new_si] = true
			var wd_arr: PackedInt32Array = per_surf_win_dam_idx[si2] as PackedInt32Array
			if wd_arr.size() >= 3:
				var arrs_wd: Array = src_mesh.surface_get_arrays(si2)
				arrs_wd[Mesh.ARRAY_INDEX] = wd_arr
				var wd_si: int = rebuilt.get_surface_count()
				rebuilt.add_surface_from_arrays(src_mesh.surface_get_primitive_type(si2), arrs_wd)
				if smat != null:
					rebuilt.surface_set_material(wd_si, smat)
				remapped_glass_dam[wd_si] = true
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


static func _vc_prepare_vehicle_damage_rig(vc_node: Node, vehicle_type: String = "", requested_extra_idx: int = -2) -> Dictionary:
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

	var extra_entries: Array[Dictionary] = []
	for bi_extra: int in range(sk.get_bone_count()):
		var bnl_extra: String = sk.get_bone_name(bi_extra).to_lower()
		if _is_damaged_bone_name(bnl_extra):
			sk.set_bone_pose_scale(bi_extra, HIDDEN_PART_BONE_SCALE)
		elif bnl_extra.begins_with("extra"):
			var p_bi: int = sk.get_bone_parent(bi_extra)
			var p_is_extra: bool = (p_bi >= 0 and sk.get_bone_name(p_bi).to_lower().begins_with("extra"))
			if not p_is_extra:
				extra_entries.append({"name": bnl_extra, "idx": bi_extra})

	extra_entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return String(a["name"]) < String(b["name"]))
	var extra_bones := PackedInt32Array()
	for ee: Dictionary in extra_entries:
		extra_bones.append(int(ee["idx"]))

	var chosen_extra_idx: int = -1
	if not extra_bones.is_empty():
		if requested_extra_idx >= -1 and requested_extra_idx < extra_bones.size():
			chosen_extra_idx = requested_extra_idx
		else:
			var always_pick_one: bool = vehicle_type in [
				"hotring_racer", "hotrina", "hotrinb",
				"bloodring", "bloodring_b", "bloodring_banger", "bloodra", "bloodrb",
				"fire_truck", "ambulance", "enforcer", "barracks_ol",
			]
			if always_pick_one or randf() < 0.72:
				chosen_extra_idx = randi() % extra_bones.size()
			else:
				chosen_extra_idx = -1
		for ei: int in range(extra_bones.size()):
			sk.set_bone_pose_scale(extra_bones[ei], Vector3.ONE if ei == chosen_extra_idx else HIDDEN_PART_BONE_SCALE)

	return {
		"skel": sk,
		"mesh_inst": sk_mi,
		"parts": parts,
		"extra_bones": extra_bones,
		"chosen_extra_idx": chosen_extra_idx,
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
	out_paint2_mats: Array[StandardMaterial3D],
	out_all_mats: Array[Dictionary],
	siren_left_mat: StandardMaterial3D = null,
	siren_right_mat: StandardMaterial3D = null,
	out_meta: Dictionary = {}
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
						out_paint2_mats.append(dup)
					elif mname.contains("TRANSPARENTBLOCK"):
						dup.albedo_texture = null
						dup.albedo_color = Color(0.0, 0.0, 0.0, 0.0)
						dup.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
						dup.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
						dup.cull_mode = BaseMaterial3D.CULL_DISABLED
						dup.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
						mi.set_surface_override_material(i, dup)
						continue
					elif mname.begins_with("VC_GLASS") or mname.begins_with("DUMMY_MATERIAL") or mname.contains("GREY64A_FFFFFF66") or mname.contains("MOONBM86SPECA_FFFFFF4C") or mname.contains("COLOR_BOATWINDOWS") or mname.contains("TRANSPARENTCAR") or mname.contains("CSADMIRALSPEC_FFFFFF59"):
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
						out_meta["has_siren_3d"] = true
						if mi.mesh != null and i < mi.mesh.get_surface_count():
							var s_arr: Array = mi.mesh.surface_get_arrays(i)
							if s_arr.size() > Mesh.ARRAY_VERTEX and s_arr[Mesh.ARRAY_VERTEX] is PackedVector3Array:
								var s_verts: PackedVector3Array = s_arr[Mesh.ARRAY_VERTEX] as PackedVector3Array
								var bar_min_y: float = float(out_meta.get("siren_y_min", 1e6))
								var bar_max_y: float = float(out_meta.get("siren_y_max", -1e6))
								for sv: Vector3 in s_verts:
									var wp_s: Vector3 = mi.transform * sv
									if wp_s.y < bar_min_y:
										bar_min_y = wp_s.y
									if wp_s.y > bar_max_y:
										bar_max_y = wp_s.y
								out_meta["siren_y_min"] = bar_min_y
								out_meta["siren_y_max"] = bar_max_y
								out_meta["siren_v_cnt"] = int(out_meta.get("siren_v_cnt", 0)) + s_verts.size()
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
							if tex_nm_u.contains("8BIT"):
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
						if mname.contains("WHITE64A_OCEANIC") or mname.contains("BLACK64_ZEBRA") or mname.contains("WHITE128C_FLATBED_FFFFFFE6") or mname.contains("WHITE64A_FLATBEDBAK"):
							dup.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
							dup.cull_mode = BaseMaterial3D.CULL_DISABLED
							dup.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
						elif dup.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
							dup.alpha_scissor_threshold = 0.35
							dup.cull_mode = BaseMaterial3D.CULL_DISABLED
							dup.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
						elif dup.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA:
							dup.cull_mode = BaseMaterial3D.CULL_DISABLED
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
		_vc_style_materials(c, paint_color, paint2_color, out_paint_mats, out_paint2_mats, out_all_mats, siren_left_mat, siren_right_mat, out_meta)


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
				if smat == null:
					continue
				var smn_l: String = smat.resource_name.to_lower()
				if smn_l.contains("tread"):
					tread_idx = si
					if smat is StandardMaterial3D:
						var t_dup := (smat as StandardMaterial3D).duplicate() as StandardMaterial3D
						t_dup.metallic = 0.0
						t_dup.roughness = 0.88
						w_mi.set_surface_override_material(si, t_dup)
				elif smn_l.contains("rim") and smat is StandardMaterial3D:
					var r_dup := (smat as StandardMaterial3D).duplicate() as StandardMaterial3D
					r_dup.metallic = 0.32
					r_dup.roughness = 0.38
					w_mi.set_surface_override_material(si, r_dup)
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
	blinker_mat: StandardMaterial3D,
	paint2_override: Color = Color(-1.0, -1.0, -1.0, -1.0),
	requested_extra_idx: int = -2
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

	var damage_rig: Dictionary = _vc_prepare_vehicle_damage_rig(vc_node, vehicle_type, requested_extra_idx)
	var paint_mats: Array[StandardMaterial3D] = [body_paint_mat]
	var paint2_mats: Array[StandardMaterial3D] = []
	var all_mats: Array[Dictionary] = []
	var paint2: Color = paint2_override if paint2_override.r >= 0.0 else (
		Color(0.94, 0.94, 0.96) if (vcls == "police" or vcls == "emergency") else paint_color.lerp(Color(0.92, 0.92, 0.94), 0.35)
	)
	var style_meta: Dictionary = {}
	_vc_style_materials(vc_node, paint_color, paint2, paint_mats, paint2_mats, all_mats, siren_left_mat, siren_right_mat, style_meta)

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
	var tl_x_sock: float = hl_x * 0.92
	if rig_sockets.has("brakelights"):
		var sbl: Array = rig_sockets["brakelights"] as Array
		tl_x_sock = absf(float(sbl[0])) if absf(float(sbl[0])) > 0.1 else tl_x_sock
		tl_y = maxf(0.45, float(sbl[1]) + y_lift)
		tl_z = float(sbl[2])
	elif rig_sockets.has("taillights"):
		var stl: Array = rig_sockets["taillights"] as Array
		tl_x_sock = absf(float(stl[0])) if absf(float(stl[0])) > 0.1 else tl_x_sock
		tl_y = maxf(0.45, float(stl[1]) + y_lift)
		tl_z = float(stl[2])
	var headlight_spots: Array[SpotLight3D] = []
	var headlight_cones: Array[MeshInstance3D] = []
	var taillight_coronas: Array[MeshInstance3D] = []
	var siren_coronas: Array[MeshInstance3D] = []
	if dom == "land":
		var hl_corona_qm: QuadMesh = _get_veh_hl_corona_mesh()
		var hl_xs: Array = [-hl_x, hl_x] if (not is_bike_v and hl_x > 0.12) else [0.0]
		for sx_v: Variant in hl_xs:
			var sx: float = float(sx_v)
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

			var hcor := MeshInstance3D.new()
			hcor.mesh = hl_corona_qm
			hcor.material_override = _get_veh_corona_mat("headlight")
			hcor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			hcor.position = Vector3(sx, hl_y, hl_z - 0.06)
			hcor.visible = false
			visual_root.add_child(hcor)
			headlight_cones.append(hcor)

		var gproj_mi := MeshInstance3D.new()
		gproj_mi.mesh = _get_veh_unit_plane_mesh()
		gproj_mi.scale = Vector3(maxf(2.6, raw_w * 2.35), 1.0, 11.5)
		gproj_mi.material_override = _get_veh_headlight_proj_mat()
		gproj_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gproj_mi.position = Vector3(0.0, 0.048, hl_z - 5.65)
		gproj_mi.visible = false
		visual_root.add_child(gproj_mi)
		headlight_cones.append(gproj_mi)

		var tl_corona_qm: QuadMesh = _get_veh_tl_corona_mesh()
		var tl_xs: Array = [-tl_x_sock, tl_x_sock] if (not is_bike_v and tl_x_sock > 0.12) else [0.0]
		for tsx_v: Variant in tl_xs:
			var tcor := MeshInstance3D.new()
			tcor.mesh = tl_corona_qm
			tcor.material_override = _get_veh_corona_mat("taillight")
			tcor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			tcor.position = Vector3(float(tsx_v), tl_y, tl_z + 0.06)
			tcor.visible = false
			visual_root.add_child(tcor)
			taillight_coronas.append(tcor)

	var tail_omni := OmniLight3D.new()
	tail_omni.light_color = Color(1.0, 0.14, 0.20)
	tail_omni.light_energy = 0.9
	tail_omni.omni_range = 5.5
	tail_omni.position = Vector3(0.0, tl_y, tl_z + 0.25)
	tail_omni.visible = false
	visual_root.add_child(tail_omni)

	var underbody_shadow_mi: MeshInstance3D = null
	if dom in ["land", "air"]:
		var sh_kind: String = "car"
		if vehicle_type in ["rc_bandit", "rc_baron", "rc_raider", "rc_goblin"]:
			sh_kind = "rc"
		elif is_bike_v:
			sh_kind = "bike"
		elif dom == "air":
			sh_kind = "heli"
		var ush_mi := MeshInstance3D.new()
		ush_mi.mesh = _get_veh_unit_plane_mesh()
		ush_mi.scale = Vector3(raw_w * (1.35 if dom == "air" else 1.08), 1.0, raw_l * (1.12 if dom == "air" else 1.04))
		ush_mi.material_override = _get_veh_underbody_shadow_mat(sh_kind)
		ush_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ush_mi.position = Vector3(0.0, 0.038, 0.0)
		visual_root.add_child(ush_mi)
		underbody_shadow_mi = ush_mi

	# 警用/消防/救护/巡逻艇/警用直升机爆闪灯珠与光源（优先绑定 siren_l/siren_r 挂点并贴合本体灯排）
	var siren_omni: OmniLight3D = null
	var has_3d_lightbar: bool = bool(style_meta.get("has_siren_3d", false)) or vehicle_type in ["ambulance", "fire_truck", "police", "vcpd_cruiser", "enforcer"]
	if has_siren_equip and siren_left_mat != null and siren_right_mat != null:
		var roof_y: float = mx.y + y_lift
		var strobe_pos_l := Vector3(-0.36, roof_y - 0.06, -0.14)
		var strobe_pos_r := Vector3(0.36, roof_y - 0.06, -0.14)
		var strobe_sz := Vector3(0.18, 0.06, 0.10)
		if vehicle_type in ["vice_cheetah", "fbi_washington", "fbi_rancher"]:
			if rig_sockets.has("siren_r"):
				var sr_only: Array = rig_sockets["siren_r"] as Array
				var sr_pt := Vector3(float(sr_only[0]), float(sr_only[1]) + y_lift, float(sr_only[2]))
				strobe_pos_l = sr_pt + Vector3(-0.07, 0.0, 0.0)
				strobe_pos_r = sr_pt + Vector3(0.07, 0.0, 0.0)
			elif rig_sockets.has("dashlight"):
				var dl: Array = rig_sockets["dashlight"] as Array
				var dash_p := Vector3(float(dl[0]), float(dl[1]) + y_lift, float(dl[2]))
				strobe_pos_l = dash_p + Vector3(-0.08, 0.0, 0.0)
				strobe_pos_r = dash_p + Vector3(0.08, 0.0, 0.0)
			else:
				strobe_pos_l = Vector3(0.24, roof_y - 0.24, -0.42)
				strobe_pos_r = Vector3(0.38, roof_y - 0.24, -0.42)
			strobe_sz = Vector3(0.09, 0.05, 0.07)
		elif dom == "air":
			strobe_pos_l = Vector3(-0.32, mn.y + y_lift + 0.14, -0.55)
			strobe_pos_r = Vector3(0.32, mn.y + y_lift + 0.14, -0.55)
			strobe_sz = Vector3(0.12, 0.06, 0.12)
		elif dom == "water":
			strobe_pos_l = Vector3(-0.28, roof_y - 0.04, 0.18)
			strobe_pos_r = Vector3(0.28, roof_y - 0.04, 0.18)
		elif rig_sockets.has("siren_l") or rig_sockets.has("siren_r"):
			var sl_arr: Array = (rig_sockets["siren_l"] as Array) if rig_sockets.has("siren_l") else (rig_sockets["siren_r"] as Array)
			var sr_arr: Array = (rig_sockets["siren_r"] as Array) if rig_sockets.has("siren_r") else sl_arr
			var sl_x: float = float(sl_arr[0]) if rig_sockets.has("siren_l") else -absf(float(sr_arr[0]))
			var sr_x: float = float(sr_arr[0]) if rig_sockets.has("siren_r") else absf(float(sl_arr[0]))
			var raw_sy_l: float = float(sl_arr[1]) + y_lift
			var raw_sy_r: float = float(sr_arr[1]) + y_lift
			var sy_clamped_l: float = minf(raw_sy_l, roof_y - 0.08)
			var sy_clamped_r: float = minf(raw_sy_r, roof_y - 0.08)
			if bool(style_meta.get("has_siren_3d", false)) and int(style_meta.get("siren_v_cnt", 0)) > 0:
				var bar_mid_y: float = (float(style_meta.get("siren_y_min", roof_y - 0.12)) + float(style_meta.get("siren_y_max", roof_y - 0.04))) * 0.5 + y_lift
				sy_clamped_l = clampf(bar_mid_y, mn.y + y_lift, roof_y - 0.04)
				sy_clamped_r = sy_clamped_l
			strobe_pos_l = Vector3(sl_x, sy_clamped_l, float(sl_arr[2]))
			strobe_pos_r = Vector3(sr_x, sy_clamped_r, float(sr_arr[2]))
			if vehicle_type == "ambulance":
				strobe_pos_l = Vector3(-0.62, roof_y - 0.20, -1.02)
				strobe_pos_r = Vector3(0.62, roof_y - 0.20, -1.02)
			elif vehicle_type == "fire_truck":
				strobe_pos_l = Vector3(-0.78, roof_y - 0.14, -3.32)
				strobe_pos_r = Vector3(0.78, roof_y - 0.14, -3.32)
		if not has_3d_lightbar:
			var strobe_mesh: SphereMesh = _get_veh_strobe_mesh(maxf(0.05, strobe_sz.y * 0.65))
			var b_l := MeshInstance3D.new()
			b_l.mesh = strobe_mesh
			b_l.position = strobe_pos_l
			b_l.material_override = siren_left_mat
			visual_root.add_child(b_l)
			var b_r := MeshInstance3D.new()
			b_r.mesh = strobe_mesh
			b_r.position = strobe_pos_r
			b_r.material_override = siren_right_mat
			visual_root.add_child(b_r)
			b_l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			b_r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sr_qm: QuadMesh = _get_veh_sr_corona_mesh()
		var sc_l := MeshInstance3D.new()
		sc_l.mesh = sr_qm
		sc_l.position = strobe_pos_l
		sc_l.material_override = _get_veh_corona_mat("siren_red")
		sc_l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sc_l.visible = false
		visual_root.add_child(sc_l)
		siren_coronas.append(sc_l)
		var sc_r := MeshInstance3D.new()
		sc_r.mesh = sr_qm
		sc_r.position = strobe_pos_r
		sc_r.material_override = _get_veh_corona_mat("siren_blue")
		sc_r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sc_r.visible = false
		visual_root.add_child(sc_r)
		siren_coronas.append(sc_r)
		siren_omni = OmniLight3D.new()
		siren_omni.light_color = Color(0.24, 0.56, 1.0)
		siren_omni.light_energy = 2.6
		siren_omni.omni_range = 15.0
		siren_omni.position = (strobe_pos_l + strobe_pos_r) * 0.5 + Vector3(0.0, 0.06 if dom != "air" else -0.14, 0.0)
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
		"headlight_cones": headlight_cones,
		"taillight_coronas": taillight_coronas,
		"siren_coronas": siren_coronas,
		"underbody_shadow_mi": underbody_shadow_mi,
		"tail_omni": tail_omni,
		"siren_omni": siren_omni,
		"glass_inst": null,
		"glb_paint_mats": paint_mats,
		"glb_paint2_mats": paint2_mats,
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
		"has_siren_3d": has_3d_lightbar,
		"exhaust_local": Vector3(float((rig_sockets["exhaust"] as Array)[0]), float((rig_sockets["exhaust"] as Array)[1]) + y_lift, float((rig_sockets["exhaust"] as Array)[2])) if rig_sockets.has("exhaust") else Vector3(-0.32, 0.34, mx.z * 0.94),
		"has_plate_socket": rig_sockets.has("plate") or rig_sockets.has("plate_front"),
		"plate_local": Vector3(float((rig_sockets["plate"] as Array)[0]), float((rig_sockets["plate"] as Array)[1]) + y_lift, float((rig_sockets["plate"] as Array)[2])) if rig_sockets.has("plate") else Vector3.ZERO,
		"domelight_local": Vector3(float((rig_sockets["domelight"] as Array)[0]), float((rig_sockets["domelight"] as Array)[1]) + y_lift, float((rig_sockets["domelight"] as Array)[2])) if rig_sockets.has("domelight") else Vector3.ZERO,
	}



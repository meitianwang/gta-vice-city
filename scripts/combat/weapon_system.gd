extends RefCounted
class_name WeaponSystem
## 10 槽位 33 款武器库与弹道、枪口焰、投掷物、火焰喷射及水炮特效系统

const WEAPONS: Array[Dictionary] = WeaponCatalog.WEAPONS

static var _decal_queue: Array = []
static var _soft_puff_tex: ImageTexture = null
static var _splatter_tex: ImageTexture = null
static var _proj_scene_cache: Dictionary = {}
static var _unit_quad_mesh: QuadMesh = null
static var _unit_sphere_8x4: SphereMesh = null
static var _unit_sphere_default: SphereMesh = null
static var _unit_box_mesh: BoxMesh = null
static var _muzzle_spike_cyl: CylinderMesh = null
static var _shell_shotgun_cyl: CylinderMesh = null
static var _shell_brass_cyl: CylinderMesh = null
static var _shell_shotgun_mat: StandardMaterial3D = null
static var _shell_brass_mat: StandardMaterial3D = null
static var _tracer_core_cyl: CylinderMesh = null
static var _tracer_glow_cyl: CylinderMesh = null
static var _tracer_core_mat: StandardMaterial3D = null
static var _impact_blood_box: BoxMesh = null
static var _impact_spark_box: BoxMesh = null
static var _impact_chip_box: BoxMesh = null
static var _impact_water_cyl: CylinderMesh = null
static var _explosion_ember_box: BoxMesh = null
static var _decal_cyl_mesh: CylinderMesh = null
static var _rocket_warhead_cyl: CylinderMesh = null
static var _rocket_flame_cyl: CylinderMesh = null
const MAX_BULLET_DECALS: int = 36


static func clear_cache() -> void:
	_decal_queue.clear()
	_soft_puff_tex = null
	_splatter_tex = null
	_proj_scene_cache.clear()
	_unit_quad_mesh = null
	_unit_sphere_8x4 = null
	_unit_sphere_default = null
	_unit_box_mesh = null
	_muzzle_spike_cyl = null
	_shell_shotgun_cyl = null
	_shell_brass_cyl = null
	_shell_shotgun_mat = null
	_shell_brass_mat = null
	_tracer_core_cyl = null
	_tracer_glow_cyl = null
	_tracer_core_mat = null
	_impact_blood_box = null
	_impact_spark_box = null
	_impact_chip_box = null
	_impact_water_cyl = null
	_explosion_ember_box = null
	_decal_cyl_mesh = null
	_rocket_warhead_cyl = null
	_rocket_flame_cyl = null


static func _get_unit_sphere_8x4() -> SphereMesh:
	if _unit_sphere_8x4 == null:
		_unit_sphere_8x4 = SphereMesh.new()
		_unit_sphere_8x4.radius = 1.0
		_unit_sphere_8x4.height = 2.0
		_unit_sphere_8x4.radial_segments = 8
		_unit_sphere_8x4.rings = 4
	return _unit_sphere_8x4


static func _instantiate_projectile_glb(res_path: String) -> Node3D:
	if not _proj_scene_cache.has(res_path):
		if ResourceLoader.exists(res_path):
			_proj_scene_cache[res_path] = load(res_path)
		else:
			_proj_scene_cache[res_path] = null
	var sc: PackedScene = _proj_scene_cache.get(res_path, null) as PackedScene
	if sc != null:
		return sc.instantiate() as Node3D
	return null


static func _get_soft_puff_texture() -> ImageTexture:
	if _soft_puff_tex != null:
		return _soft_puff_tex
	var sz: int = 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var half: float = float(sz) * 0.5
	for y: int in range(sz):
		for x: int in range(sz):
			var dx: float = (float(x) + 0.5 - half) / half
			var dy: float = (float(y) + 0.5 - half) / half
			var r: float = sqrt(dx * dx + dy * dy)
			var ang: float = atan2(dy, dx)
			var wobble: float = 0.86 + 0.08 * sin(ang * 3.0 + 0.4) + 0.06 * cos(ang * 5.0 - 0.9)
			var nr: float = r / wobble
			var a: float = clampf(1.0 - smoothstep(0.18, 1.0, nr), 0.0, 1.0)
			a = pow(a, 1.45)
			var shade: float = clampf(0.84 + (1.0 - nr) * 0.16 - dy * 0.08, 0.65, 1.0)
			img.set_pixel(x, y, Color(shade, shade, shade, a))
	_soft_puff_tex = ImageTexture.create_from_image(img)
	return _soft_puff_tex


static func _get_splatter_texture() -> ImageTexture:
	if _splatter_tex != null:
		return _splatter_tex
	var sz: int = 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var half: float = float(sz) * 0.5
	for y: int in range(sz):
		for x: int in range(sz):
			var dx: float = (float(x) + 0.5 - half) / half
			var dy: float = (float(y) + 0.5 - half) / half
			var r: float = sqrt(dx * dx + dy * dy)
			var ang: float = atan2(dy, dx)
			var lobes: float = 0.72 + 0.18 * sin(ang * 4.0) + 0.12 * cos(ang * 7.0 + 1.1)
			var nr: float = r / maxf(0.35, lobes)
			var a: float = clampf(1.0 - smoothstep(0.12, 0.96, nr), 0.0, 1.0)
			a = pow(a, 1.65)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	_splatter_tex = ImageTexture.create_from_image(img)
	return _splatter_tex


static func _spawn_soft_billboard_puff(
	world_root: Node,
	start_pos: Vector3,
	end_pos: Vector3,
	start_size: float,
	end_size: float,
	start_col: Color,
	end_col: Color,
	duration: float,
	use_splatter: bool = false
) -> void:
	if world_root == null:
		return
	var mi := MeshInstance3D.new()
	if _unit_quad_mesh == null:
		_unit_quad_mesh = QuadMesh.new()
		_unit_quad_mesh.size = Vector2.ONE
	mi.mesh = _unit_quad_mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.no_depth_test = false
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.albedo_texture = _get_splatter_texture() if use_splatter else _get_soft_puff_texture()
	mat.albedo_color = start_col
	mi.material_override = mat
	world_root.add_child(mi)
	mi.global_position = start_pos
	var s0: float = maxf(0.01, start_size)
	var s1: float = maxf(0.01, end_size)
	mi.scale = Vector3.ONE * s0
	var tw: Tween = world_root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "global_position", end_pos, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(mi, "scale", Vector3.ONE * s1, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color", end_col, duration)
	tw.chain().tween_callback(mi.queue_free)


static func find_index(weapon_id: String) -> int:
	return WeaponCatalog.find_index(weapon_id)


static func get_by_id(weapon_id: String) -> Dictionary:
	return WeaponCatalog.get_by_id(weapon_id)


static func spawn_muzzle_flash(world_root: Node, muzzle_pos: Vector3, shot_dir: Vector3, weapon_id: String = "pistol") -> void:
	if world_root == null:
		return
	var dir_n: Vector3 = shot_dir.normalized() if shot_dir.length() > 0.01 else Vector3(0.0, 0.0, -1.0)
	var scale_f: float = 1.0
	match weapon_id:
		"pistol":
			scale_f = 0.78
		"python":
			scale_f = 1.28
		"smg", "tec9", "uzi", "mp5":
			scale_f = 0.88
		"carbine", "ruger":
			scale_f = 1.12
		"m60", "minigun":
			scale_f = 1.38
		"shotgun", "chromegun", "stubby":
			scale_f = 1.65
		"sniper", "laserscope":
			scale_f = 1.32
		"rpg":
			scale_f = 1.85

	var fx := Node3D.new()
	world_root.add_child(fx)
	fx.global_position = muzzle_pos + dir_n * (0.04 * scale_f)
	if absf(dir_n.dot(Vector3.UP)) < 0.98:
		fx.look_at(fx.global_position + dir_n, Vector3.UP)
	fx.rotate_object_local(Vector3.FORWARD, randf_range(0.0, TAU))

	var core_mat := StandardMaterial3D.new()
	core_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	core_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	core_mat.albedo_color = Color(1.0, 0.96, 0.78, 0.96)

	var flame_mat := StandardMaterial3D.new()
	flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flame_mat.albedo_color = Color(1.0, 0.64, 0.16, 0.84)

	var core := MeshInstance3D.new()
	core.mesh = _get_unit_sphere_8x4()
	core.scale = Vector3.ONE * (0.055 * scale_f)
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	core.material_override = core_mat
	fx.add_child(core)

	if _unit_box_mesh == null:
		_unit_box_mesh = BoxMesh.new()
		_unit_box_mesh.size = Vector3.ONE
	for fi: int in range(3):
		var fin := MeshInstance3D.new()
		fin.mesh = _unit_box_mesh
		fin.scale = Vector3(0.18 * scale_f, 0.022 * scale_f, 0.30 * scale_f)
		fin.position = Vector3(0.0, 0.0, -0.11 * scale_f)
		fin.rotation.z = float(fi) * (PI / 3.0)
		fin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fin.material_override = flame_mat
		fx.add_child(fin)

	var spike := MeshInstance3D.new()
	if _muzzle_spike_cyl == null:
		_muzzle_spike_cyl = CylinderMesh.new()
		_muzzle_spike_cyl.top_radius = 0.004
		_muzzle_spike_cyl.bottom_radius = 0.048
		_muzzle_spike_cyl.height = 0.34
		_muzzle_spike_cyl.radial_segments = 8
	spike.mesh = _muzzle_spike_cyl
	spike.scale = Vector3.ONE * scale_f
	spike.rotation_degrees.x = -90.0
	spike.position = Vector3(0.0, 0.0, -0.17 * scale_f)
	spike.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spike.material_override = flame_mat
	fx.add_child(spike)

	var flash_light := OmniLight3D.new()
	flash_light.light_color = Color(1.0, 0.72, 0.28)
	flash_light.light_energy = 3.8 * scale_f
	flash_light.omni_range = 6.2 * scale_f
	flash_light.shadow_enabled = false
	fx.add_child(flash_light)

	var tw: Tween = world_root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(fx, "scale", Vector3.ONE * 1.28, 0.048).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(flame_mat, "albedo_color", Color(1.0, 0.42, 0.08, 0.0), 0.056)
	tw.tween_property(core_mat, "albedo_color", Color(1.0, 0.85, 0.45, 0.0), 0.050)
	tw.tween_property(flash_light, "light_energy", 0.0, 0.062)
	tw.chain().tween_callback(fx.queue_free)

	_spawn_soft_billboard_puff(
		world_root,
		muzzle_pos + dir_n * (0.12 * scale_f),
		muzzle_pos + dir_n * (0.38 * scale_f) + Vector3(randf_range(-0.10, 0.10), 0.34, randf_range(-0.10, 0.10)),
		0.14 * scale_f,
		0.48 * scale_f,
		Color(0.86, 0.86, 0.90, 0.28 if weapon_id != "shotgun" else 0.44),
		Color(0.84, 0.84, 0.88, 0.0),
		0.36
	)


static func spawn_shell_casing(world_root: Node, breech_pos: Vector3, right_dir: Vector3, weapon_id: String = "pistol") -> void:
	if world_root == null or weapon_id in ["fists", "rpg"]:
		return
	var casing := MeshInstance3D.new()
	var is_shotgun: bool = (weapon_id in ["shotgun", "chromegun", "stubby"])
	if is_shotgun:
		if _shell_shotgun_cyl == null:
			_shell_shotgun_cyl = CylinderMesh.new()
			_shell_shotgun_cyl.top_radius = 0.011
			_shell_shotgun_cyl.bottom_radius = 0.011
			_shell_shotgun_cyl.height = 0.062
			_shell_shotgun_cyl.radial_segments = 6
		if _shell_shotgun_mat == null:
			_shell_shotgun_mat = StandardMaterial3D.new()
			_shell_shotgun_mat.albedo_color = Color(0.86, 0.14, 0.12)
			_shell_shotgun_mat.roughness = 0.38
			_shell_shotgun_mat.metallic = 0.18
		casing.mesh = _shell_shotgun_cyl
		casing.material_override = _shell_shotgun_mat
	else:
		if _shell_brass_cyl == null:
			_shell_brass_cyl = CylinderMesh.new()
			_shell_brass_cyl.top_radius = 0.0055
			_shell_brass_cyl.bottom_radius = 0.0055
			_shell_brass_cyl.height = 0.026
			_shell_brass_cyl.radial_segments = 6
		if _shell_brass_mat == null:
			_shell_brass_mat = StandardMaterial3D.new()
			_shell_brass_mat.albedo_color = Color(0.95, 0.78, 0.30)
			_shell_brass_mat.roughness = 0.22
			_shell_brass_mat.metallic = 0.92
		casing.mesh = _shell_brass_cyl
		casing.material_override = _shell_brass_mat
	casing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world_root.add_child(casing)
	casing.global_position = breech_pos

	var r_dir: Vector3 = right_dir.normalized() if right_dir.length() > 0.01 else Vector3.RIGHT
	var mover := ShellMover.new()
	mover.vel = r_dir * randf_range(1.9, 3.1) + Vector3(randf_range(-0.45, 0.45), randf_range(1.6, 2.5), randf_range(-0.45, 0.45))
	mover.spin = Vector3(randf_range(10.0, 22.0), randf_range(8.0, 18.0), randf_range(12.0, 26.0))
	casing.add_child(mover)


static func spawn_tracer(world_root: Node, from_pos: Vector3, to_pos: Vector3, col: Color = Color(1.0, 0.90, 0.56), speed: float = 255.0) -> void:
	if world_root == null:
		return
	var total_vec: Vector3 = to_pos - from_pos
	var dist: float = total_vec.length()
	if dist < 0.35:
		return
	var dir_n: Vector3 = total_vec / dist

	var streak_len: float = clampf(dist * 0.14, 0.42, 1.32)
	var holder := Node3D.new()
	world_root.add_child(holder)
	holder.global_position = from_pos + dir_n * (streak_len * 0.5)
	if absf(dir_n.dot(Vector3.UP)) < 0.99:
		holder.look_at(to_pos, Vector3.UP)

	var core_mi := MeshInstance3D.new()
	if _tracer_core_cyl == null:
		_tracer_core_cyl = CylinderMesh.new()
		_tracer_core_cyl.top_radius = 0.0042
		_tracer_core_cyl.bottom_radius = 0.0012
		_tracer_core_cyl.height = 1.0
		_tracer_core_cyl.radial_segments = 6
	if _tracer_core_mat == null:
		_tracer_core_mat = StandardMaterial3D.new()
		_tracer_core_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_tracer_core_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_tracer_core_mat.albedo_color = Color(1.0, 0.97, 0.86, 0.90)
	core_mi.mesh = _tracer_core_cyl
	core_mi.scale = Vector3(1.0, streak_len, 1.0)
	core_mi.rotation_degrees.x = -90.0
	core_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	core_mi.material_override = _tracer_core_mat
	holder.add_child(core_mi)

	var glow_mi := MeshInstance3D.new()
	if _tracer_glow_cyl == null:
		_tracer_glow_cyl = CylinderMesh.new()
		_tracer_glow_cyl.top_radius = 0.0092
		_tracer_glow_cyl.bottom_radius = 0.0022
		_tracer_glow_cyl.height = 1.0
		_tracer_glow_cyl.radial_segments = 6
	glow_mi.mesh = _tracer_glow_cyl
	glow_mi.scale = Vector3(1.0, streak_len * 1.12, 1.0)
	glow_mi.rotation_degrees.x = -90.0
	glow_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var glow_mat := StandardMaterial3D.new()
	glow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow_mat.albedo_color = Color(col.r, col.g, col.b, 0.42)
	glow_mi.material_override = glow_mat
	holder.add_child(glow_mi)

	var mover := TracerMover.new()
	mover.start_pos = from_pos
	mover.end_pos = to_pos
	mover.dir = dir_n
	mover.total_dist = dist
	mover.streak_len = streak_len
	mover.speed = maxf(180.0, speed)
	holder.add_child(mover)


static func spawn_surface_impact(world_root: Node, pos: Vector3, normal: Vector3 = Vector3.UP, surface_type: String = "concrete") -> void:
	if world_root == null:
		return
	var n_dir: Vector3 = normal.normalized() if normal.length() > 0.01 else Vector3.UP

	match surface_type:
		"flesh":
			for mi_b: int in range(2):
				var off_b := Vector3(randf_range(-0.04, 0.04), randf_range(-0.04, 0.04), randf_range(-0.04, 0.04))
				_spawn_soft_billboard_puff(
					world_root,
					pos + off_b,
					pos + n_dir * randf_range(0.18, 0.42) + Vector3(randf_range(-0.14, 0.14), randf_range(-0.12, 0.08), randf_range(-0.14, 0.14)),
					0.16,
					0.46 if mi_b == 0 else 0.34,
					Color(0.58, 0.03, 0.05, 0.84),
					Color(0.32, 0.01, 0.02, 0.0),
					0.24,
					true
				)
			if _impact_blood_box == null:
				_impact_blood_box = BoxMesh.new()
				_impact_blood_box.size = Vector3(0.014, 0.014, 0.065)
			for bi: int in range(5):
				var drop := MeshInstance3D.new()
				drop.mesh = _impact_blood_box
				drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var dmat := StandardMaterial3D.new()
				dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				dmat.albedo_color = Color(0.64, 0.03, 0.05)
				drop.material_override = dmat
				world_root.add_child(drop)
				drop.global_position = pos
				var spray: Vector3 = (n_dir * randf_range(0.45, 1.10) + Vector3(randf_range(-0.65, 0.65), randf_range(-0.25, 0.55), randf_range(-0.65, 0.65)))
				if absf(spray.normalized().dot(Vector3.UP)) < 0.98:
					drop.look_at(pos + spray, Vector3.UP)
				var dtw: Tween = world_root.create_tween()
				dtw.set_parallel(true)
				dtw.tween_property(drop, "global_position", pos + spray, 0.18)
				dtw.tween_property(drop, "scale", Vector3.ONE * 0.15, 0.20)
				dtw.chain().tween_callback(drop.queue_free)

		"metal":
			if _impact_spark_box == null:
				_impact_spark_box = BoxMesh.new()
				_impact_spark_box.size = Vector3(0.016, 0.016, 0.14)
			for si: int in range(5):
				var sp := MeshInstance3D.new()
				sp.mesh = _impact_spark_box
				sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var smat := StandardMaterial3D.new()
				smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				smat.albedo_color = Color(1.0, 0.86, 0.34) if si % 2 == 0 else Color(1.0, 0.56, 0.16)
				sp.material_override = smat
				world_root.add_child(sp)
				sp.global_position = pos
				var sdir: Vector3 = (n_dir + Vector3(randf_range(-0.85, 0.85), randf_range(-0.25, 0.95), randf_range(-0.85, 0.85))).normalized()
				if absf(sdir.dot(Vector3.UP)) < 0.98:
					sp.look_at(pos + sdir, Vector3.UP)
				var stw: Tween = world_root.create_tween()
				stw.set_parallel(true)
				stw.tween_property(sp, "global_position", pos + sdir * randf_range(0.55, 1.35) + Vector3(0.0, -0.35, 0.0), 0.16)
				stw.tween_property(sp, "scale", Vector3(0.2, 0.2, 0.2), 0.16)
				stw.chain().tween_callback(sp.queue_free)
			_spawn_bullet_decal(world_root, pos, n_dir, Color(0.06, 0.06, 0.07, 0.90), 0.055)

		"water":
			var plume := MeshInstance3D.new()
			if _impact_water_cyl == null:
				_impact_water_cyl = CylinderMesh.new()
				_impact_water_cyl.top_radius = 0.22
				_impact_water_cyl.bottom_radius = 0.08
				_impact_water_cyl.height = 0.85
				_impact_water_cyl.radial_segments = 8
			plume.mesh = _impact_water_cyl
			plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var pmat := StandardMaterial3D.new()
			pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			pmat.albedo_color = Color(0.90, 0.97, 1.0, 0.76)
			plume.material_override = pmat
			world_root.add_child(plume)
			plume.global_position = pos + Vector3(0.0, 0.25, 0.0)
			var wtw: Tween = world_root.create_tween()
			wtw.set_parallel(true)
			wtw.tween_property(plume, "scale", Vector3(1.6, 1.8, 1.6), 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			wtw.tween_property(pmat, "albedo_color", Color(0.92, 0.98, 1.0, 0.0), 0.30)
			wtw.chain().tween_callback(plume.queue_free)

		_:
			_spawn_soft_billboard_puff(
				world_root,
				pos + n_dir * 0.05,
				pos + n_dir * 0.36 + Vector3(0.0, 0.18, 0.0),
				0.20,
				0.64,
				Color(0.74, 0.72, 0.68, 0.54),
				Color(0.70, 0.68, 0.64, 0.0),
				0.36
			)

			if _impact_chip_box == null:
				_impact_chip_box = BoxMesh.new()
				_impact_chip_box.size = Vector3(0.022, 0.022, 0.045)
			for ci: int in range(3):
				var chip := MeshInstance3D.new()
				chip.mesh = _impact_chip_box
				chip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var cmat := StandardMaterial3D.new()
				cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				cmat.albedo_color = Color(1.0, 0.84, 0.44) if ci == 0 else Color(0.45, 0.44, 0.42)
				chip.material_override = cmat
				world_root.add_child(chip)
				chip.global_position = pos + n_dir * 0.03
				var cdir: Vector3 = (n_dir + Vector3(randf_range(-0.7, 0.7), randf_range(0.1, 0.8), randf_range(-0.7, 0.7))).normalized()
				var ktw: Tween = world_root.create_tween()
				ktw.set_parallel(true)
				ktw.tween_property(chip, "global_position", pos + cdir * randf_range(0.35, 0.85), 0.18)
				ktw.tween_property(chip, "scale", Vector3.ONE * 0.1, 0.18)
				ktw.chain().tween_callback(chip.queue_free)
			_spawn_bullet_decal(world_root, pos, n_dir, Color(0.08, 0.08, 0.09, 0.82), 0.072)


static func _spawn_bullet_decal(world_root: Node, pos: Vector3, normal: Vector3, col: Color, radius: float) -> void:
	while _decal_queue.size() >= MAX_BULLET_DECALS:
		var raw_d: Variant = _decal_queue.pop_front()
		if raw_d != null and is_instance_valid(raw_d):
			(raw_d as Node).queue_free()
	var dec := MeshInstance3D.new()
	if _decal_cyl_mesh == null:
		_decal_cyl_mesh = CylinderMesh.new()
		_decal_cyl_mesh.top_radius = 1.0
		_decal_cyl_mesh.bottom_radius = 1.0
		_decal_cyl_mesh.height = 0.008
		_decal_cyl_mesh.radial_segments = 8
	dec.mesh = _decal_cyl_mesh
	dec.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = col
	mat.roughness = 0.92
	dec.material_override = mat
	world_root.add_child(dec)
	dec.global_position = pos + normal * 0.012
	var up_ref: Vector3 = Vector3.FORWARD if absf(normal.dot(Vector3.UP)) > 0.95 else Vector3.UP
	var bx: Vector3 = up_ref.cross(normal).normalized()
	var bz: Vector3 = bx.cross(normal).normalized()
	var dec_basis: Basis = Basis(bx, normal, bz).orthonormalized()
	dec.global_transform.basis = dec_basis * Basis.from_scale(Vector3(radius, 1.0, radius))
	_decal_queue.append(dec)
	var tw: Tween = world_root.create_tween()
	tw.tween_interval(9.5)
	tw.tween_property(mat, "albedo_color", Color(col.r, col.g, col.b, 0.0), 1.5)
	tw.tween_callback(func() -> void:
		_decal_queue.erase(dec)
		if is_instance_valid(dec):
			dec.queue_free()
	)


static func spawn_impact_sparks(world_root: Node, pos: Vector3, col: Color = Color(1.0, 0.72, 0.24)) -> void:
	if col.r > 0.75 and col.g < 0.20 and col.b < 0.22:
		spawn_surface_impact(world_root, pos, Vector3.UP, "flesh")
	else:
		spawn_surface_impact(world_root, pos, Vector3.UP, "metal")


static func spawn_rocket(world_root: Node3D, start_pos: Vector3, dir: Vector3, shooter: Node) -> void:
	var rocket := Node3D.new()
	rocket.name = "RpgRocket"
	world_root.add_child(rocket)
	rocket.add_to_group("transient_world_hazards")
	rocket.global_position = start_pos
	var norm_dir: Vector3 = dir.normalized()
	if absf(norm_dir.dot(Vector3.UP)) < 0.98:
		rocket.look_at(start_pos + norm_dir, Vector3.UP)

	var warhead_glb: Node3D = _instantiate_projectile_glb("res://assets/vc/weapons/missile.glb")
	if warhead_glb != null:
		rocket.add_child(warhead_glb)
	else:
		var warhead_mi := MeshInstance3D.new()
		if _rocket_warhead_cyl == null:
			_rocket_warhead_cyl = CylinderMesh.new()
			_rocket_warhead_cyl.top_radius = 0.018
			_rocket_warhead_cyl.bottom_radius = 0.068
			_rocket_warhead_cyl.height = 0.52
			_rocket_warhead_cyl.radial_segments = 10
		warhead_mi.mesh = _rocket_warhead_cyl
		warhead_mi.rotation_degrees.x = -90.0
		var wmat := StandardMaterial3D.new()
		wmat.albedo_color = Color(0.24, 0.30, 0.19)
		wmat.roughness = 0.45
		wmat.metallic = 0.40
		warhead_mi.material_override = wmat
		rocket.add_child(warhead_mi)

	var flame_mi := MeshInstance3D.new()
	if _rocket_flame_cyl == null:
		_rocket_flame_cyl = CylinderMesh.new()
		_rocket_flame_cyl.top_radius = 0.055
		_rocket_flame_cyl.bottom_radius = 0.008
		_rocket_flame_cyl.height = 0.46
		_rocket_flame_cyl.radial_segments = 8
	flame_mi.mesh = _rocket_flame_cyl
	flame_mi.rotation_degrees.x = -90.0
	flame_mi.position = Vector3(0.0, 0.0, 0.42)
	var fmat := StandardMaterial3D.new()
	fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fmat.albedo_color = Color(1.0, 0.72, 0.20)
	flame_mi.material_override = fmat
	rocket.add_child(flame_mi)

	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.62, 0.18)
	glow.light_energy = 4.5
	glow.omni_range = 8.0
	glow.shadow_enabled = false
	rocket.add_child(glow)

	var script_node := RocketMover.new()
	script_node.velocity = norm_dir * 62.0
	script_node.shooter = shooter
	script_node.world_root = world_root
	rocket.add_child(script_node)


static func spawn_explosion(world_root: Node3D, center: Vector3, radius: float = 9.5, max_damage: float = 280.0, attacker: Node = null) -> void:
	if world_root == null:
		return
	if attacker != null and attacker == GameState.player:
		GameState.explosives_used_kg += 1
	AudioManager.play_sfx_3d("explosion", center, -2.0, randf_range(0.88, 1.08), 145.0, 18.0)
	GameState.broadcast_street_panic(center, maxf(48.0, radius * 4.5))

	var fx := Node3D.new()
	fx.add_to_group("transient_world_hazards")
	world_root.add_child(fx)
	fx.global_position = center

	var fireball := MeshInstance3D.new()
	if _unit_sphere_default == null:
		_unit_sphere_default = SphereMesh.new()
		_unit_sphere_default.radius = 1.0
		_unit_sphere_default.height = 2.0
	var sph: SphereMesh = _unit_sphere_default
	fireball.mesh = sph
	fireball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var fmat := StandardMaterial3D.new()
	fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fmat.albedo_color = Color(1.0, 0.64, 0.16, 0.94)
	fireball.material_override = fmat
	fx.add_child(fireball)

	var core_flash := MeshInstance3D.new()
	core_flash.mesh = sph
	core_flash.scale = Vector3.ONE * 0.58
	core_flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cfmat := StandardMaterial3D.new()
	cfmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cfmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cfmat.albedo_color = Color(1.0, 0.96, 0.80, 0.98)
	core_flash.material_override = cfmat
	fx.add_child(core_flash)

	var flash := OmniLight3D.new()
	flash.light_color = Color(1.0, 0.64, 0.24)
	flash.light_energy = 10.0
	flash.omni_range = radius * 2.4
	flash.shadow_enabled = false
	fx.add_child(flash)

	var tw: Tween = world_root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(fireball, "scale", Vector3.ONE * (radius * 0.56), 0.42).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(fireball, "position", Vector3(0.0, 1.8, 0.0), 0.48)
	tw.tween_property(fmat, "albedo_color", Color(0.16, 0.12, 0.12, 0.0), 0.56)
	tw.tween_property(core_flash, "scale", Vector3.ONE * (radius * 0.38), 0.22)
	tw.tween_property(cfmat, "albedo_color", Color(1.0, 0.72, 0.24, 0.0), 0.26)
	tw.tween_property(flash, "light_energy", 0.0, 0.45)
	tw.chain().tween_callback(fx.queue_free)

	for si: int in range(6):
		var ang: float = float(si) * (TAU / 6.0) + randf_range(-0.3, 0.3)
		var sp0: Vector3 = center + Vector3(cos(ang) * 0.85, 0.5, sin(ang) * 0.85)
		var sp1: Vector3 = sp0 + Vector3(cos(ang) * 2.8, randf_range(3.2, 5.8), sin(ang) * 2.8)
		_spawn_soft_billboard_puff(
			world_root, sp0, sp1,
			1.6, randf_range(4.2, 5.8),
			Color(0.18, 0.16, 0.16, 0.78),
			Color(0.22, 0.22, 0.24, 0.0),
			1.35
		)

	if _explosion_ember_box == null:
		_explosion_ember_box = BoxMesh.new()
		_explosion_ember_box.size = Vector3(0.06, 0.06, 0.28)
	for ei: int in range(6):
		var emb := MeshInstance3D.new()
		emb.mesh = _explosion_ember_box
		emb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var emat := StandardMaterial3D.new()
		emat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		emat.albedo_color = Color(1.0, 0.68, 0.16)
		emb.material_override = emat
		world_root.add_child(emb)
		emb.global_position = center + Vector3(0.0, 0.4, 0.0)
		var edir := Vector3(randf_range(-1.0, 1.0), randf_range(0.35, 1.15), randf_range(-1.0, 1.0)).normalized()
		if absf(edir.dot(Vector3.UP)) < 0.98:
			emb.look_at(emb.global_position + edir, Vector3.UP)
		var etw: Tween = world_root.create_tween()
		etw.set_parallel(true)
		etw.tween_property(emb, "global_position", center + edir * randf_range(4.5, 9.5) + Vector3(0.0, -1.2, 0.0), 0.55)
		etw.tween_property(emb, "scale", Vector3.ONE * 0.1, 0.55)
		etw.chain().tween_callback(emb.queue_free)

	var tree: SceneTree = world_root.get_tree()
	if tree == null:
		return
	if GameState.player != null and is_instance_valid(GameState.player):
		var p_dist: float = GameState.player.global_position.distance_to(center)
		if p_dist < radius * 3.2 and GameState.player.has_method("add_camera_shake"):
			GameState.player.add_camera_shake(clampf(1.0 - p_dist / (radius * 3.2), 0.15, 1.0) * 0.85)

	var targets: Array[Node] = tree.get_nodes_in_group("damageable")
	var space_e: PhysicsDirectSpaceState3D = world_root.get_world_3d().direct_space_state
	var blast_orig: Vector3 = center + Vector3(0.0, 0.45, 0.0)
	for node: Node in targets:
		if node == null or not is_instance_valid(node) or not (node is Node3D):
			continue
		var n3: Node3D = node as Node3D
		var d: float = n3.global_position.distance_to(center)
		if d <= radius and node.has_method("apply_damage"):
			var t_pt: Vector3 = n3.global_position + Vector3(0.0, 0.95, 0.0)
			if blast_orig.distance_to(t_pt) > 0.6:
				var bq := PhysicsRayQueryParameters3D.create(blast_orig, t_pt, 1)
				bq.hit_from_inside = true
				bq.hit_back_faces = true
				if not space_e.intersect_ray(bq).is_empty():
					continue
			var falloff: float = clampf(1.0 - (d / radius) * 0.82, 0.18, 1.0)
			var blast_dmg: float = max_damage * (4.2 if node is VehicleActor else 1.0) * falloff
			node.apply_damage(blast_dmg, center, attacker)

	if attacker == GameState.player or (attacker != null and attacker.is_in_group("player_allies")):
		if GameState.has_method("evaluate_crime"):
			GameState.call("evaluate_crime", "explosion", center)
		else:
			GameState.add_crime_heat(38.0, "街头剧烈爆炸")


class TracerMover extends Node:
	var start_pos: Vector3 = Vector3.ZERO
	var end_pos: Vector3 = Vector3.ZERO
	var dir: Vector3 = Vector3.FORWARD
	var total_dist: float = 10.0
	var streak_len: float = 1.6
	var speed: float = 215.0
	var traveled: float = 0.0

	func _process(delta: float) -> void:
		var p3: Node3D = get_parent() as Node3D
		if p3 == null:
			queue_free()
			return
		traveled += speed * delta
		if traveled >= total_dist:
			p3.queue_free()
			return
		var head_d: float = minf(total_dist, traveled + streak_len * 0.65)
		var tail_d: float = maxf(0.0, head_d - streak_len)
		var cur_len: float = maxf(0.12, head_d - tail_d)
		p3.global_position = start_pos + dir * ((head_d + tail_d) * 0.5)
		p3.scale = Vector3(1.0, 1.0, cur_len / maxf(streak_len, 0.01))


class ShellMover extends Node:
	var vel: Vector3 = Vector3.ZERO
	var spin: Vector3 = Vector3.ZERO
	var life: float = 0.82
	var bounced: bool = false

	func _process(delta: float) -> void:
		var p3: Node3D = get_parent() as Node3D
		if p3 == null:
			queue_free()
			return
		life -= delta
		if life <= 0.0:
			p3.queue_free()
			return
		vel.y -= 14.5 * delta
		var prev_pos: Vector3 = p3.global_position
		var next_pos: Vector3 = prev_pos + vel * delta
		var w3d: World3D = p3.get_world_3d()
		if w3d != null and vel.y < 0.0:
			var sq := PhysicsRayQueryParameters3D.create(prev_pos + Vector3(0.0, 0.06, 0.0), next_pos + Vector3(0.0, -0.025, 0.0), 1)
			var shit: Dictionary = w3d.direct_space_state.intersect_ray(sq)
			if not shit.is_empty():
				var floor_y: float = float((shit["position"] as Vector3).y) + 0.014
				next_pos.y = maxf(next_pos.y, floor_y)
				if not bounced:
					bounced = true
					vel.y = absf(vel.y) * 0.42
					vel.x *= 0.58
					vel.z *= 0.58
					spin *= 0.48
				else:
					vel.y = 0.0
					vel.x *= 0.72
					vel.z *= 0.72
					spin *= 0.35
		p3.global_position = next_pos
		p3.rotation += spin * delta
		if p3.global_position.y < -12.0:
			p3.queue_free()


class RocketMover extends Node:
	var velocity: Vector3 = Vector3.ZERO
	var shooter: Node = null
	var world_root: Node3D = null
	var life: float = 2.8
	var _smoke_cd: float = 0.0

	func _physics_process(delta: float) -> void:
		var parent_3d: Node3D = get_parent() as Node3D
		if parent_3d == null or world_root == null:
			queue_free()
			return
		life -= delta
		if life <= 0.0:
			WeaponSystem.spawn_explosion(world_root, parent_3d.global_position, 9.5, 260.0, shooter)
			parent_3d.queue_free()
			return

		_smoke_cd -= delta
		if _smoke_cd <= 0.0:
			_smoke_cd = 0.026
			var p0: Vector3 = parent_3d.global_position - velocity.normalized() * 0.38
			WeaponSystem._spawn_soft_billboard_puff(
				world_root,
				p0,
				p0 + Vector3(randf_range(-0.25, 0.25), randf_range(0.35, 0.75), randf_range(-0.25, 0.25)),
				0.32,
				1.35,
				Color(0.88, 0.88, 0.90, 0.52),
				Color(0.84, 0.84, 0.86, 0.0),
				0.58
			)

		var from_p: Vector3 = parent_3d.global_position
		var to_p: Vector3 = from_p + velocity * delta
		var space: PhysicsDirectSpaceState3D = world_root.get_world_3d().direct_space_state
		var query := PhysicsRayQueryParameters3D.create(from_p, to_p, 1 | 2 | 4 | 8 | 16)
		query.hit_from_inside = true
		query.hit_back_faces = true
		if shooter is CollisionObject3D:
			query.exclude = [(shooter as CollisionObject3D).get_rid()]
		var hit: Dictionary = space.intersect_ray(query)
		if not hit.is_empty():
			var hit_pos: Vector3 = hit["position"]
			WeaponSystem.spawn_explosion(world_root, hit_pos + Vector3(0.0, 0.35, 0.0), 10.0, 280.0, shooter)
			parent_3d.queue_free()
			return
		parent_3d.global_position = to_p



static func spawn_thrown_projectile(world_root: Node3D, start_pos: Vector3, throw_dir: Vector3, kind: String, shooter: Node = null, power_scale: float = 1.0) -> void:
	if world_root == null:
		return
	var holder := Node3D.new()
	holder.add_to_group("transient_world_hazards")
	world_root.add_child(holder)
	holder.global_position = start_pos

	var glb_path: String = "res://assets/vc/weapons/grenade.glb"
	if kind == "molotov":
		glb_path = "res://assets/vc/weapons/molotov.glb"
	elif kind == "teargas":
		glb_path = "res://assets/vc/weapons/teargas.glb"
	var proj_glb: Node3D = _instantiate_projectile_glb(glb_path)
	if proj_glb != null:
		holder.add_child(proj_glb)
		if kind == "molotov":
			var m_light := OmniLight3D.new()
			m_light.light_color = Color(1.0, 0.56, 0.16)
			m_light.light_energy = 1.8
			m_light.omni_range = 3.5
			m_light.position = Vector3(0.0, 0.16, 0.0)
			holder.add_child(m_light)
	else:
		var mi := MeshInstance3D.new()
		var mat := StandardMaterial3D.new()
		mi.mesh = _get_unit_sphere_8x4()
		mi.scale = Vector3.ONE * 0.075
		mat.albedo_color = Color(0.22, 0.30, 0.20)
		mi.material_override = mat
		holder.add_child(mi)

	var mover := ThrownMover.new()
	mover.kind = kind
	mover.shooter = shooter
	mover.world_root = world_root
	var dir_n: Vector3 = throw_dir.normalized() if throw_dir.length() > 0.01 else Vector3.FORWARD
	var p_scale: float = clampf(power_scale, 0.45, 1.45)
	mover.velocity = dir_n * (19.5 * p_scale) + Vector3(0.0, 5.8 * lerpf(0.68, 1.15, clampf((p_scale - 0.5) / 0.85, 0.0, 1.0)), 0.0)
	if kind == "remote_grenade":
		mover.fuse = 86400.0
		holder.add_to_group("remote_grenade_charges")
	else:
		mover.fuse = 2.15 if kind == "grenade" else (1.35 if kind == "teargas" else 4.0)
	holder.add_child(mover)


static func detonate_all_remote_charges(world_root: Node3D, shooter: Node = null) -> int:
	if world_root == null or world_root.get_tree() == null:
		return 0
	var tree: SceneTree = world_root.get_tree()
	var triggered: int = 0
	for n: Node in tree.get_nodes_in_group("remote_grenade_charges"):
		if n is Node3D and is_instance_valid(n):
			var p_charge: Vector3 = (n as Node3D).global_position
			spawn_explosion(world_root, p_charge + Vector3(0.0, 0.35, 0.0), 9.5, 235.0, shooter)
			n.queue_free()
			triggered += 1
	for v_raw: Variant in GameState.get_cached_vehicles():
		if v_raw is VehicleActor and is_instance_valid(v_raw):
			var veh := v_raw as VehicleActor
			if bool(veh.get_meta("car_bomb_armed", false)):
				veh.set_meta("car_bomb_armed", false)
				var vp: Vector3 = veh.global_position
				spawn_explosion(world_root, vp + Vector3(0.0, 0.75, 0.0), 12.0, 320.0, shooter)
				if veh.has_method("apply_damage"):
					veh.apply_damage(2500.0, vp, shooter)
				triggered += 1
	if triggered > 0 and shooter is Node3D:
		GameState.evaluate_crime("explosion", (shooter as Node3D).global_position)
	return triggered


static func spawn_fire_patch(world_root: Node3D, center: Vector3, duration: float = 6.5, radius: float = 3.2, shooter: Node = null) -> void:
	if world_root == null:
		return
	var fire_node := FirePatchNode.new()
	fire_node.add_to_group("active_fires")
	fire_node.add_to_group("transient_world_hazards")
	fire_node.world_root = world_root
	fire_node.shooter = shooter
	fire_node.radius = radius
	fire_node.life = duration
	world_root.add_child(fire_node)
	fire_node.global_position = Vector3(center.x, maxf(0.05, center.y), center.z)


static func spawn_teargas_cloud(world_root: Node3D, center: Vector3, duration: float = 7.0, radius: float = 5.2, shooter: Node = null) -> void:
	if world_root == null:
		return
	var gas_node := TearGasNode.new()
	gas_node.add_to_group("transient_world_hazards")
	gas_node.world_root = world_root
	gas_node.shooter = shooter
	gas_node.radius = radius
	gas_node.life = duration
	world_root.add_child(gas_node)
	gas_node.global_position = Vector3(center.x, maxf(0.15, center.y), center.z)


static func spawn_flame_stream(world_root: Node3D, start_pos: Vector3, dir: Vector3, shooter: Node = null) -> void:
	if world_root == null:
		return
	var dir_n: Vector3 = dir.normalized() if dir.length() > 0.01 else Vector3.FORWARD
	var dist: float = 10.5
	var end_p: Vector3 = start_pos + dir_n * dist
	for i: int in range(3):
		var frac: float = 0.25 + float(i) * 0.30
		var p0: Vector3 = start_pos + dir_n * (0.45 + float(i) * 0.4)
		var p1: Vector3 = start_pos + dir_n * (dist * frac) + Vector3(randf_range(-0.6, 0.6), randf_range(-0.2, 0.55), randf_range(-0.6, 0.6))
		_spawn_soft_billboard_puff(
			world_root,
			p0,
			p1,
			0.35 + float(i) * 0.16,
			1.25 + float(i) * 0.45,
			Color(1.0, 0.72 - float(i) * 0.14, 0.16, 0.88),
			Color(0.95, 0.24, 0.04, 0.0),
			0.26 + float(i) * 0.06
		)
	var space: PhysicsDirectSpaceState3D = world_root.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(start_pos, end_p, 1 | 2 | 4 | 8 | 16)
	if shooter is CollisionObject3D:
		q.exclude = [(shooter as CollisionObject3D).get_rid()]
	var hit: Dictionary = space.intersect_ray(q)
	var impact_p: Vector3 = hit.get("position", end_p)
	if not hit.is_empty():
		var col: Object = hit.get("collider")
		if col != null and col.has_method("apply_damage"):
			if not (col == GameState.player and GameState.fireproof_player):
				if col is VehicleActor:
					col.call("apply_damage", 24.0, impact_p, shooter, "fire")
				else:
					col.call("apply_damage", 24.0, impact_p, shooter)
				if col.has_method("ignite_fire"):
					col.call("ignite_fire", shooter)
		if randf() < 0.24:
			spawn_fire_patch(world_root, Vector3(impact_p.x, 0.08, impact_p.z), 4.5, 2.2, shooter)
	var tree: SceneTree = world_root.get_tree()
	if tree != null:
		for n: Node in tree.get_nodes_in_group("damageable"):
			if n == shooter or not (n is Node3D) or not is_instance_valid(n):
				continue
			if n == GameState.player and GameState.fireproof_player:
				continue
			var diff: Vector3 = (n as Node3D).global_position + Vector3(0.0, 0.85, 0.0) - start_pos
			if diff.length() <= dist and diff.normalized().dot(dir_n) > 0.84:
				if n is VehicleActor:
					n.call("apply_damage", 16.0, (n as Node3D).global_position + Vector3(0.0, 0.85, 0.0), shooter, "fire")
				else:
					n.call("apply_damage", 16.0, (n as Node3D).global_position + Vector3(0.0, 0.85, 0.0), shooter)
				if n.has_method("ignite_fire"):
					n.call("ignite_fire", shooter)


static func spawn_water_jet(world_root: Node3D, start_pos: Vector3, dir: Vector3, shooter: Node = null) -> void:
	if world_root == null:
		return
	var dir_n: Vector3 = dir.normalized() if dir.length() > 0.01 else Vector3.FORWARD
	var reach: float = 24.0
	for i: int in range(3):
		var frac: float = 0.30 + float(i) * 0.32
		var p0: Vector3 = start_pos + dir_n * (0.6 + float(i) * 0.5)
		var p1: Vector3 = start_pos + dir_n * (reach * frac) + Vector3(randf_range(-0.5, 0.5), -0.45 * frac, randf_range(-0.5, 0.5))
		_spawn_soft_billboard_puff(
			world_root,
			p0,
			p1,
			0.28 + float(i) * 0.14,
			1.05 + float(i) * 0.42,
			Color(0.84, 0.96, 1.0, 0.72),
			Color(0.70, 0.92, 1.0, 0.0),
			0.32 + float(i) * 0.06
		)
	var tree: SceneTree = world_root.get_tree()
	if tree == null:
		return
	for f_node: Node in tree.get_nodes_in_group("active_fires"):
		if f_node is Node3D and is_instance_valid(f_node):
			var diff_f: Vector3 = (f_node as Node3D).global_position - start_pos
			if diff_f.length() <= reach + 3.0 and diff_f.normalized().dot(dir_n) > 0.72:
				if f_node.has_method("extinguish"):
					f_node.call("extinguish", 1.8)
	for v_node: Node in tree.get_nodes_in_group("vehicles"):
		if v_node == shooter or not (v_node is Node3D) or not is_instance_valid(v_node):
			continue
		var diff_v: Vector3 = (v_node as Node3D).global_position - start_pos
		if diff_v.length() <= reach + 2.5 and diff_v.normalized().dot(dir_n) > 0.74:
			if v_node.has_method("extinguish_fire"):
				v_node.call("extinguish_fire", 1.0)
	for npc: Node in tree.get_nodes_in_group("npcs"):
		if npc is Node3D and is_instance_valid(npc):
			var diff_n: Vector3 = (npc as Node3D).global_position + Vector3(0.0, 0.9, 0.0) - start_pos
			if diff_n.length() <= reach + 1.8 and diff_n.normalized().dot(dir_n) > 0.74:
				if npc.has_meta("burning_firefighter_target") and bool(npc.get_meta("burning_firefighter_target")):
					var wet_p: float = float(npc.get_meta("burning_wet_progress", 0.0)) + 1.0
					npc.set_meta("burning_wet_progress", wet_p)
					if wet_p >= 2.5:
						npc.set_meta("burning_firefighter_target", false)
						var fl_n: Node = npc.get_node_or_null("FireOccupantFlame")
						if fl_n != null:
							fl_n.queue_free()
						if GameState.mission_manager != null and GameState.mission_manager.has_method("on_burning_occupant_extinguished"):
							GameState.mission_manager.call("on_burning_occupant_extinguished", npc)
				elif npc.has_method("apply_damage"):
					npc.call("apply_damage", 6.0, (npc as Node3D).global_position + Vector3(0.0, 0.9, 0.0), shooter)


static func spawn_neck_blood_fountain(world_root: Node, anchor_node: Node3D) -> void:
	if world_root == null or anchor_node == null or not is_instance_valid(anchor_node):
		return
	for burst_i: int in range(7):
		var delay_t: float = float(burst_i) * 0.14
		var tw_b: Tween = world_root.create_tween()
		if delay_t > 0.0:
			tw_b.tween_interval(delay_t)
		tw_b.tween_callback(func() -> void:
			if not is_instance_valid(world_root) or not is_instance_valid(anchor_node):
				return
			var npos: Vector3 = anchor_node.global_position + Vector3(0.0, 0.85, 0.0)
			_spawn_soft_billboard_puff(
				world_root,
				npos,
				npos + Vector3(randf_range(-0.32, 0.32), randf_range(0.65, 1.35), randf_range(-0.32, 0.32)),
				0.18,
				0.62,
				Color(0.68, 0.02, 0.04, 0.86),
				Color(0.42, 0.01, 0.02, 0.0),
				0.36,
				true
			)
			for di: int in range(3):
				var drop := MeshInstance3D.new()
				drop.mesh = _get_unit_sphere_8x4()
				drop.scale = Vector3.ONE * 0.022
				drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var dmat := StandardMaterial3D.new()
				dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				dmat.albedo_color = Color(0.66, 0.02, 0.04)
				drop.material_override = dmat
				world_root.add_child(drop)
				drop.global_position = npos
				var jet := Vector3(randf_range(-0.55, 0.55), randf_range(0.75, 1.45), randf_range(-0.55, 0.55))
				var dtw: Tween = world_root.create_tween()
				dtw.set_parallel(true)
				dtw.tween_property(drop, "global_position", npos + jet, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				dtw.tween_property(drop, "scale", Vector3.ONE * 0.0044, 0.24)
				dtw.chain().tween_callback(drop.queue_free)
		)


class ThrownMover extends Node:
	var kind: String = "grenade"
	var velocity: Vector3 = Vector3.ZERO
	var shooter: Node = null
	var world_root: Node3D = null
	var fuse: float = 2.0
	var _bounce_sfx_cd: float = 0.0

	func _physics_process(delta: float) -> void:
		var p3: Node3D = get_parent() as Node3D
		if p3 == null or world_root == null:
			queue_free()
			return
		fuse -= delta
		if _bounce_sfx_cd > 0.0:
			_bounce_sfx_cd = maxf(0.0, _bounce_sfx_cd - delta)
		velocity.y -= 17.5 * delta
		var from_p: Vector3 = p3.global_position
		var to_p: Vector3 = from_p + velocity * delta
		var space: PhysicsDirectSpaceState3D = world_root.get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(from_p, to_p, 1 | 4 | 8 | 16)
		if shooter is CollisionObject3D:
			q.exclude = [(shooter as CollisionObject3D).get_rid()]
		var hit: Dictionary = space.intersect_ray(q)
		if not hit.is_empty():
			var hp_pt: Vector3 = hit["position"]
			var hn: Vector3 = hit.get("normal", Vector3.UP)
			if kind == "molotov":
				_detonate(hp_pt + Vector3(0.0, 0.12, 0.0))
				p3.queue_free()
				return
			p3.global_position = hp_pt + hn * 0.08
			var impact_spd: float = velocity.length()
			velocity = velocity.bounce(hn) * 0.44
			if impact_spd > 1.8 and _bounce_sfx_cd <= 0.0:
				AudioManager.play_sfx_3d("grenade_bounce", hp_pt, -5.0, randf_range(0.92, 1.12), 45.0, 6.0)
				_bounce_sfx_cd = 0.18
			if velocity.length() < 1.2:
				velocity = Vector3.ZERO
		else:
			p3.global_position = to_p
		p3.rotation += Vector3(6.5, 4.2, 5.1) * delta
		if p3.global_position.y <= 0.06:
			p3.global_position.y = 0.06
			if kind == "molotov":
				_detonate(p3.global_position)
				p3.queue_free()
				return
			if absf(velocity.y) > 1.6 and _bounce_sfx_cd <= 0.0:
				AudioManager.play_sfx_3d("grenade_bounce", p3.global_position, -5.0, randf_range(0.92, 1.12), 45.0, 6.0)
				_bounce_sfx_cd = 0.18
			velocity.y = absf(velocity.y) * 0.42
			velocity.x *= 0.62
			velocity.z *= 0.62
		if fuse <= 0.0:
			_detonate(p3.global_position)
			p3.queue_free()

	func _detonate(pos: Vector3) -> void:
		match kind:
			"molotov":
				AudioManager.play_sfx_3d("molotov_break", pos, -2.5, randf_range(0.94, 1.06), 75.0, 12.0)
				WeaponSystem.spawn_explosion(world_root, pos + Vector3(0.0, 0.25, 0.0), 5.5, 85.0, shooter)
				for i: int in range(3):
					var off := Vector3(cos(float(i) * TAU / 3.0) * 1.6, 0.0, sin(float(i) * TAU / 3.0) * 1.6)
					WeaponSystem.spawn_fire_patch(world_root, pos + off, 7.5, 2.8, shooter)
			"teargas":
				AudioManager.play_sfx_3d("explosion", pos, -9.0, 1.65, 85.0, 12.0)
				WeaponSystem.spawn_teargas_cloud(world_root, pos, 8.0, 5.5, shooter)
			_:
				WeaponSystem.spawn_explosion(world_root, pos + Vector3(0.0, 0.35, 0.0), 9.2, 220.0, shooter)


class FirePatchNode extends Node3D:
	var world_root: Node3D = null
	var shooter: Node = null
	var radius: float = 3.0
	var life: float = 6.5
	var _fx_cd: float = 0.0
	var _dmg_cd: float = 0.0
	var _light: OmniLight3D = null

	func _ready() -> void:
		_light = OmniLight3D.new()
		_light.light_color = Color(1.0, 0.48, 0.14)
		_light.light_energy = 2.4
		_light.omni_range = radius * 3.2
		_light.position = Vector3(0.0, 0.65, 0.0)
		add_child(_light)

	func extinguish(amount: float) -> void:
		life -= amount
		if life <= 0.0:
			queue_free()

	func _process(delta: float) -> void:
		life -= delta
		if life <= 0.0:
			queue_free()
			return
		if _light != null:
			_light.light_energy = clampf(life * 0.5, 0.4, 2.5) * (0.82 + 0.28 * sin(Time.get_ticks_msec() * 0.018))
		_fx_cd -= delta
		if _fx_cd <= 0.0 and world_root != null:
			_fx_cd = 0.14
			var a: float = randf() * TAU
			var r: float = randf() * radius * 0.72
			var p0: Vector3 = global_position + Vector3(cos(a) * r, 0.08, sin(a) * r)
			WeaponSystem._spawn_soft_billboard_puff(
				world_root,
				p0,
				p0 + Vector3(randf_range(-0.3, 0.3), randf_range(1.1, 2.2), randf_range(-0.3, 0.3)),
				0.55,
				1.35,
				Color(1.0, 0.56, 0.12, 0.86),
				Color(0.18, 0.14, 0.12, 0.0),
				0.48
			)
		_dmg_cd -= delta
		if _dmg_cd <= 0.0:
			_dmg_cd = 0.38
			var tree: SceneTree = get_tree()
			if tree != null:
				for n: Node in tree.get_nodes_in_group("damageable"):
					if n is Node3D and is_instance_valid(n):
						if n == GameState.player and GameState.fireproof_player:
							continue
						if (n as Node3D).global_position.distance_to(global_position) <= radius:
							var fire_tick_dmg: float = 38.0 if n is VehicleActor else 12.0
							if n is VehicleActor:
								n.call("apply_damage", fire_tick_dmg, global_position + Vector3(0.0, 0.6, 0.0), shooter, "fire")
							else:
								n.call("apply_damage", fire_tick_dmg, global_position + Vector3(0.0, 0.6, 0.0), shooter)
							if n.has_method("ignite_fire"):
								n.call("ignite_fire", shooter)


class TearGasNode extends Node3D:
	var world_root: Node3D = null
	var shooter: Node = null
	var radius: float = 5.2
	var life: float = 7.5
	var _fx_cd: float = 0.0
	var _dmg_cd: float = 0.0

	func _process(delta: float) -> void:
		life -= delta
		if life <= 0.0:
			queue_free()
			return
		_fx_cd -= delta
		if _fx_cd <= 0.0 and world_root != null:
			_fx_cd = 0.18
			var a: float = randf() * TAU
			var r: float = randf() * radius * 0.65
			var p0: Vector3 = global_position + Vector3(cos(a) * r, 0.15, sin(a) * r)
			WeaponSystem._spawn_soft_billboard_puff(
				world_root,
				p0,
				p0 + Vector3(randf_range(-0.7, 0.7), randf_range(0.8, 1.8), randf_range(-0.7, 0.7)),
				1.05,
				2.85,
				Color(0.68, 0.86, 0.62, 0.58),
				Color(0.76, 0.88, 0.72, 0.0),
				0.92
			)
		_dmg_cd -= delta
		if _dmg_cd <= 0.0:
			_dmg_cd = 0.45
			var tree: SceneTree = get_tree()
			if tree != null:
				for n: Node in tree.get_nodes_in_group("npcs"):
					if n is Node3D and is_instance_valid(n):
						if (n as Node3D).global_position.distance_to(global_position) <= radius:
							if n.has_method("apply_teargas_cough"):
								n.call("apply_teargas_cough", shooter)
							else:
								n.call("apply_damage", 9.0, global_position + Vector3(0.0, 0.9, 0.0), shooter)
			if GameState.player != null and is_instance_valid(GameState.player):
				var pl_g: Node3D = GameState.player as Node3D
				if pl_g.get("current_vehicle") == null and pl_g.global_position.distance_to(global_position) <= radius * 0.92:
					if pl_g.has_method("apply_teargas_cough"):
						pl_g.call("apply_teargas_cough", global_position)

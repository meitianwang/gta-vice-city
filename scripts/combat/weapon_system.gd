extends RefCounted
class_name WeaponSystem
## 《侠盗猎车手：罪恶都市 (1986)》全套经典武器库（近战格斗、柯尔特 .45、英格拉姆 Mac-10、M4 突击步枪、SPAS-12 战斗霰弹枪、RPG-7 火箭筒）与专业级弹道/枪口焰/抛壳/分材质着弹特效系统

const WEAPONS: Array[Dictionary] = [
	{
		"id": "fists",
		"name": "汤米铁拳格斗",
		"short": "拳头",
		"category": "melee",
		"slot": 1,
		"damage": 40.0,
		"range": 2.95,
		"fire_rate": 0.30,
		"pellets": 1,
		"spread": 0.0,
		"clip_size": 0,
		"reserve_max": 0,
		"reload_time": 0.0,
		"auto": false,
		"drive_by": false,
		"swim_fire": false,
		"recoil_pitch": 0.0,
		"recoil_yaw": 0.0,
		"sfx": "melee"
	},
	{
		"id": "pistol",
		"name": "Colt .45 经典手枪",
		"short": "Colt.45",
		"category": "sidearm",
		"slot": 2,
		"damage": 38.0,
		"range": 98.0,
		"fire_rate": 0.21,
		"pellets": 1,
		"spread": 0.011,
		"clip_size": 17,
		"reserve_max": 170,
		"reload_time": 1.05,
		"auto": false,
		"drive_by": true,
		"swim_fire": true,
		"recoil_pitch": 0.018,
		"recoil_yaw": 0.006,
		"sfx": "pistol"
	},
	{
		"id": "smg",
		"name": "Ingram Mac-10 冲锋枪",
		"short": "Mac-10",
		"category": "sidearm",
		"slot": 2,
		"damage": 24.0,
		"range": 88.0,
		"fire_rate": 0.080,
		"pellets": 1,
		"spread": 0.026,
		"clip_size": 30,
		"reserve_max": 300,
		"reload_time": 1.25,
		"auto": true,
		"drive_by": true,
		"swim_fire": true,
		"recoil_pitch": 0.011,
		"recoil_yaw": 0.009,
		"sfx": "smg"
	},
	{
		"id": "carbine",
		"name": "M4 突击步枪",
		"short": "M4 步枪",
		"category": "long_gun",
		"slot": 3,
		"damage": 35.0,
		"range": 145.0,
		"fire_rate": 0.092,
		"pellets": 1,
		"spread": 0.012,
		"clip_size": 30,
		"reserve_max": 240,
		"reload_time": 1.40,
		"auto": true,
		"drive_by": false,
		"swim_fire": false,
		"recoil_pitch": 0.013,
		"recoil_yaw": 0.006,
		"sfx": "smg"
	},
	{
		"id": "shotgun",
		"name": "SPAS-12 战斗霰弹枪",
		"short": "SPAS-12",
		"category": "long_gun",
		"slot": 3,
		"damage": 26.0,
		"range": 48.0,
		"fire_rate": 0.58,
		"pellets": 8,
		"spread": 0.064,
		"clip_size": 7,
		"reserve_max": 64,
		"reload_time": 1.55,
		"auto": false,
		"drive_by": false,
		"swim_fire": false,
		"recoil_pitch": 0.044,
		"recoil_yaw": 0.014,
		"sfx": "shotgun"
	},
	{
		"id": "rpg",
		"name": "RPG-7 反坦克火箭筒",
		"short": "RPG-7",
		"category": "long_gun",
		"slot": 3,
		"damage": 300.0,
		"range": 170.0,
		"fire_rate": 1.30,
		"pellets": 1,
		"spread": 0.004,
		"clip_size": 1,
		"reserve_max": 10,
		"reload_time": 1.75,
		"auto": false,
		"drive_by": false,
		"swim_fire": false,
		"recoil_pitch": 0.052,
		"recoil_yaw": 0.008,
		"sfx": "rocket"
	},
	{
		"id": "katana",
		"name": "1986 东洋武士刀 (Katana)",
		"short": "武士刀",
		"category": "melee",
		"slot": 1,
		"damage": 88.0,
		"range": 3.45,
		"fire_rate": 0.36,
		"pellets": 1,
		"spread": 0.0,
		"clip_size": 0,
		"reserve_max": 0,
		"reload_time": 0.0,
		"auto": false,
		"drive_by": false,
		"swim_fire": false,
		"recoil_pitch": 0.0,
		"recoil_yaw": 0.0,
		"sfx": "katana"
	},
	{
		"id": "minigun",
		"name": "M134 六管加特林机枪 (Minigun)",
		"short": "加特林",
		"category": "long_gun",
		"slot": 3,
		"damage": 28.0,
		"range": 150.0,
		"fire_rate": 0.055,
		"pellets": 1,
		"spread": 0.024,
		"clip_size": 200,
		"reserve_max": 800,
		"reload_time": 2.20,
		"auto": true,
		"drive_by": false,
		"swim_fire": false,
		"recoil_pitch": 0.007,
		"recoil_yaw": 0.008,
		"sfx": "minigun"
	}
	]

static var _decal_queue: Array = []
static var _soft_puff_tex: ImageTexture = null
static var _splatter_tex: ImageTexture = null
const MAX_BULLET_DECALS: int = 36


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
	var qm := QuadMesh.new()
	qm.size = Vector2(start_size, start_size)
	mi.mesh = qm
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
	var scale_ratio: float = maxf(0.1, end_size / maxf(start_size, 0.01))
	var tw: Tween = world_root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "global_position", end_pos, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(mi, "scale", Vector3.ONE * scale_ratio, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color", end_col, duration)
	tw.chain().tween_callback(mi.queue_free)


static func find_index(weapon_id: String) -> int:
	for i: int in range(WEAPONS.size()):
		if String(WEAPONS[i]["id"]) == weapon_id:
			return i
	return 0


static func get_by_id(weapon_id: String) -> Dictionary:
	return WEAPONS[find_index(weapon_id)]


static func spawn_muzzle_flash(world_root: Node, muzzle_pos: Vector3, shot_dir: Vector3, weapon_id: String = "pistol") -> void:
	if world_root == null:
		return
	var dir_n: Vector3 = shot_dir.normalized() if shot_dir.length() > 0.01 else Vector3(0.0, 0.0, -1.0)
	var scale_f: float = 1.0
	match weapon_id:
		"pistol":
			scale_f = 0.78
		"smg":
			scale_f = 0.85
		"carbine":
			scale_f = 1.08
		"shotgun":
			scale_f = 1.65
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
	var cs := SphereMesh.new()
	cs.radius = 0.055 * scale_f
	cs.height = 0.11 * scale_f
	cs.radial_segments = 8
	cs.rings = 4
	core.mesh = cs
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	core.material_override = core_mat
	fx.add_child(core)

	for fi: int in range(3):
		var fin := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.18 * scale_f, 0.022 * scale_f, 0.30 * scale_f)
		fin.mesh = bm
		fin.position = Vector3(0.0, 0.0, -0.11 * scale_f)
		fin.rotation.z = float(fi) * (PI / 3.0)
		fin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fin.material_override = flame_mat
		fx.add_child(fin)

	var spike := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.004
	cm.bottom_radius = 0.048 * scale_f
	cm.height = 0.34 * scale_f
	cm.radial_segments = 8
	spike.mesh = cm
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
	var cm := CylinderMesh.new()
	var is_shotgun: bool = (weapon_id == "shotgun")
	cm.top_radius = 0.011 if is_shotgun else 0.0055
	cm.bottom_radius = cm.top_radius
	cm.height = 0.062 if is_shotgun else 0.026
	cm.radial_segments = 6
	casing.mesh = cm
	casing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var mat := StandardMaterial3D.new()
	if is_shotgun:
		mat.albedo_color = Color(0.86, 0.14, 0.12)
		mat.roughness = 0.38
		mat.metallic = 0.18
	else:
		mat.albedo_color = Color(0.95, 0.78, 0.30)
		mat.roughness = 0.22
		mat.metallic = 0.92
	casing.material_override = mat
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
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0042
	cm.bottom_radius = 0.0012
	cm.height = streak_len
	cm.radial_segments = 6
	core_mi.mesh = cm
	core_mi.rotation_degrees.x = -90.0
	core_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var core_mat := StandardMaterial3D.new()
	core_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	core_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	core_mat.albedo_color = Color(1.0, 0.97, 0.86, 0.90)
	core_mi.material_override = core_mat
	holder.add_child(core_mi)

	var glow_mi := MeshInstance3D.new()
	var gm := CylinderMesh.new()
	gm.top_radius = 0.0092
	gm.bottom_radius = 0.0022
	gm.height = streak_len * 1.12
	gm.radial_segments = 6
	glow_mi.mesh = gm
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
			for bi: int in range(5):
				var drop := MeshInstance3D.new()
				var dm := BoxMesh.new()
				dm.size = Vector3(0.014, 0.014, 0.065)
				drop.mesh = dm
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
			for si: int in range(5):
				var sp := MeshInstance3D.new()
				var sm := BoxMesh.new()
				sm.size = Vector3(0.016, 0.016, 0.14)
				sp.mesh = sm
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
			var pm := CylinderMesh.new()
			pm.top_radius = 0.22
			pm.bottom_radius = 0.08
			pm.height = 0.85
			pm.radial_segments = 8
			plume.mesh = pm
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

			for ci: int in range(3):
				var chip := MeshInstance3D.new()
				var cbm := BoxMesh.new()
				cbm.size = Vector3(0.022, 0.022, 0.045)
				chip.mesh = cbm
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
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = 0.008
	cm.radial_segments = 8
	dec.mesh = cm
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
	var bz: Vector3 = normal.cross(bx).normalized()
	dec.global_transform.basis = Basis(bx, normal, bz).orthonormalized()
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
	rocket.global_position = start_pos
	var norm_dir: Vector3 = dir.normalized()
	if absf(norm_dir.dot(Vector3.UP)) < 0.98:
		rocket.look_at(start_pos + norm_dir, Vector3.UP)

	var warhead_mi := MeshInstance3D.new()
	var wm := CylinderMesh.new()
	wm.top_radius = 0.018
	wm.bottom_radius = 0.068
	wm.height = 0.52
	wm.radial_segments = 10
	warhead_mi.mesh = wm
	warhead_mi.rotation_degrees.x = -90.0
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.24, 0.30, 0.19)
	wmat.roughness = 0.45
	wmat.metallic = 0.40
	warhead_mi.material_override = wmat
	rocket.add_child(warhead_mi)

	var flame_mi := MeshInstance3D.new()
	var fm := CylinderMesh.new()
	fm.top_radius = 0.055
	fm.bottom_radius = 0.008
	fm.height = 0.46
	fm.radial_segments = 8
	flame_mi.mesh = fm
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
	AudioManager.play_sfx("explosion", -2.0, randf_range(0.88, 1.08))
	GameState.broadcast_street_panic(center, maxf(48.0, radius * 4.5))

	var fx := Node3D.new()
	world_root.add_child(fx)
	fx.global_position = center

	var fireball := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 1.0
	sph.height = 2.0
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

	for ei: int in range(6):
		var emb := MeshInstance3D.new()
		var ebm := BoxMesh.new()
		ebm.size = Vector3(0.06, 0.06, 0.28)
		emb.mesh = ebm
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
			node.apply_damage(max_damage * falloff, center, attacker)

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
		p3.global_position += vel * delta
		p3.rotation += spin * delta
		if p3.global_position.y < 0.04 and not bounced:
			bounced = true
			p3.global_position.y = 0.04
			vel.y = absf(vel.y) * 0.38
			vel.x *= 0.55
			vel.z *= 0.55
			spin *= 0.5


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

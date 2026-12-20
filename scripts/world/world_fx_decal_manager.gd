extends Node3D
class_name WorldFxDecalManager
## 地面动态车辙条带、尸体扩散血泊与踩踏血脚印贴花池管理器

const MAX_SKID_QUADS: int = 180
const MAX_BLOOD_POOLS: int = 36
const MAX_FOOTPRINTS: int = 72

static var _instance: WorldFxDecalManager = null
static var _skid_tex: Texture2D = null
static var _blood_tex: Texture2D = null
static var _footprint_tex: Texture2D = null

var _skid_nodes: Array[MeshInstance3D] = []
var _skid_mats: Array[StandardMaterial3D] = []
var _skid_cursor: int = 0
var _last_wheel_pts: Dictionary = {} # track_key -> {"pos": Vector3, "msec": int}
var _wheel_blood_until: Dictionary = {} # track_key -> float (sec)

var _blood_pools: Array[Dictionary] = []
var _blood_cursor: int = 0

var _fp_nodes: Array[MeshInstance3D] = []
var _fp_mats: Array[StandardMaterial3D] = []
var _fp_ages: Array[float] = []
var _fp_cursor: int = 0


static func clear_cache() -> void:
	_instance = null
	_skid_tex = null
	_blood_tex = null
	_footprint_tex = null


static func ensure(ctx: Node) -> WorldFxDecalManager:
	if _instance != null and is_instance_valid(_instance) and _instance.is_inside_tree():
		return _instance
	if ctx == null or not ctx.is_inside_tree():
		return null
	var root_n: Node = GameState.city_root if (GameState.city_root != null and is_instance_valid(GameState.city_root)) else ctx.get_tree().current_scene
	if root_n == null:
		return null
	var existing: WorldFxDecalManager = root_n.get_node_or_null("WorldFxDecalManager") as WorldFxDecalManager
	if existing != null:
		_instance = existing
		return _instance
	var mgr := WorldFxDecalManager.new()
	mgr.name = "WorldFxDecalManager"
	root_n.add_child(mgr)
	_instance = mgr
	return mgr


static func _get_skid_texture() -> Texture2D:
	if _skid_tex == null:
		_skid_tex = VCAssetLoader.load_texture("res://assets/vc/fx/particleskid.png", true)
	return _skid_tex


static func _get_blood_texture() -> Texture2D:
	if _blood_tex == null:
		var raw_tx: Texture2D = VCAssetLoader.load_texture("res://assets/vc/fx/bloodpool_64.png", false)
		if raw_tx != null and raw_tx.get_image() != null:
			var img: Image = raw_tx.get_image().duplicate()
			img.convert(Image.FORMAT_RGBA8)
			for y: int in range(img.get_height()):
				for x: int in range(img.get_width()):
					var c: Color = img.get_pixel(x, y)
					var lum: float = clampf((c.r + c.g + c.b) / 3.0, 0.0, 1.0)
					var a_out: float = c.a * (lum if c.a > 0.96 else 1.0)
					img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a_out))
			_blood_tex = ImageTexture.create_from_image(img)
		else:
			_blood_tex = raw_tx
	return _blood_tex


static func _get_footprint_texture() -> Texture2D:
	if _footprint_tex == null:
		var img := Image.create(32, 64, false, Image.FORMAT_RGBA8)
		for y: int in range(64):
			var ny: float = float(y) / 63.0
			for x: int in range(32):
				var nx: float = (float(x) - 15.5) / 11.5
				var a_sole: float = 0.0
				if ny < 0.56:
					var ey: float = (ny - 0.28) / 0.26
					var d_sole: float = nx * nx + ey * ey
					if d_sole < 1.0:
						a_sole = clampf((1.0 - d_sole) * 1.6, 0.0, 1.0)
				elif ny > 0.64:
					var hy: float = (ny - 0.80) / 0.16
					var hx: float = nx * 1.18
					var d_heel: float = hx * hx + hy * hy
					if d_heel < 1.0:
						a_sole = clampf((1.0 - d_heel) * 1.6, 0.0, 1.0)
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a_sole))
		_footprint_tex = ImageTexture.create_from_image(img)
	return _footprint_tex


func _ready() -> void:
	_instance = self
	var quad_skid := PlaneMesh.new()
	quad_skid.size = Vector2(0.28, 1.0)
	var stx: Texture2D = _get_skid_texture()
	for _i: int in range(MAX_SKID_QUADS):
		var mi := MeshInstance3D.new()
		mi.mesh = quad_skid
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.albedo_texture = stx
		m.albedo_color = Color(0.08, 0.08, 0.09, 0.65)
		mi.material_override = m
		add_child(mi)
		_skid_nodes.append(mi)
		_skid_mats.append(m)

	var quad_pool := PlaneMesh.new()
	quad_pool.size = Vector2(1.0, 1.0)
	var btx: Texture2D = _get_blood_texture()
	for _j: int in range(MAX_BLOOD_POOLS):
		var bmi := MeshInstance3D.new()
		bmi.mesh = quad_pool
		bmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bmi.visible = false
		var bm := StandardMaterial3D.new()
		bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		bm.cull_mode = BaseMaterial3D.CULL_DISABLED
		bm.albedo_texture = btx
		bm.albedo_color = Color(0.46, 0.02, 0.03, 0.84)
		bmi.material_override = bm
		add_child(bmi)
		_blood_pools.append({
			"node": bmi,
			"mat": bm,
			"active": false,
			"pos": Vector3.ZERO,
			"age": 0.0,
			"target_r": 1.32,
		})

	var quad_fp := PlaneMesh.new()
	quad_fp.size = Vector2(0.16, 0.30)
	var ftx: Texture2D = _get_footprint_texture()
	for _k: int in range(MAX_FOOTPRINTS):
		var fmi := MeshInstance3D.new()
		fmi.mesh = quad_fp
		fmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fmi.visible = false
		var fm := StandardMaterial3D.new()
		fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		fm.cull_mode = BaseMaterial3D.CULL_DISABLED
		fm.albedo_texture = ftx
		fm.albedo_color = Color(0.50, 0.02, 0.03, 0.0)
		fmi.material_override = fm
		add_child(fmi)
		_fp_nodes.append(fmi)
		_fp_mats.append(fm)
		_fp_ages.append(-1.0)


func _process(delta: float) -> void:
	for bp: Dictionary in _blood_pools:
		if not bool(bp["active"]):
			continue
		var age: float = float(bp["age"]) + delta
		bp["age"] = age
		var bmi: MeshInstance3D = bp["node"] as MeshInstance3D
		var bm: StandardMaterial3D = bp["mat"] as StandardMaterial3D
		if age >= 32.0:
			bp["active"] = false
			bmi.visible = false
			continue
		var grow_t: float = 1.0 - pow(1.0 - clampf(age / 2.4, 0.0, 1.0), 2.2)
		var sc: float = lerpf(0.24, float(bp["target_r"]), grow_t)
		bmi.scale = Vector3(sc, 1.0, sc)
		var fade_a: float = 0.84 * (1.0 - clampf((age - 24.0) / 8.0, 0.0, 1.0))
		bm.albedo_color.a = fade_a

	for fi: int in range(MAX_FOOTPRINTS):
		var fa: float = _fp_ages[fi]
		if fa < 0.0:
			continue
		fa += delta
		if fa >= 14.0:
			_fp_ages[fi] = -1.0
			_fp_nodes[fi].visible = false
		else:
			_fp_ages[fi] = fa
			if fa > 9.0:
				_fp_mats[fi].albedo_color.a *= maxf(0.0, 1.0 - delta * 0.45)


static func spawn_blood_pool_near(ctx: Node, world_pos: Vector3) -> void:
	var mgr: WorldFxDecalManager = ensure(ctx)
	if mgr != null:
		mgr.spawn_blood_pool(world_pos)


static func is_pos_in_blood_pool(world_pos: Vector3) -> bool:
	if _instance == null or not is_instance_valid(_instance):
		return false
	return _instance.check_blood_pool_contact(world_pos)


static func drop_bloody_footprint(ctx: Node, world_pos: Vector3, yaw: float, is_left: bool, strength: float = 1.0) -> void:
	var mgr: WorldFxDecalManager = ensure(ctx)
	if mgr != null:
		mgr.spawn_footprint(world_pos, yaw, is_left, strength)


static func record_skid_point(ctx: Node, track_key: String, wheel_pos: Vector3, surf_dict: Dictionary, force_skid: bool) -> void:
	var mgr: WorldFxDecalManager = ensure(ctx)
	if mgr != null:
		mgr.push_wheel_skid(track_key, wheel_pos, surf_dict, force_skid)


func spawn_blood_pool(world_pos: Vector3) -> void:
	if GameState.is_water_xz(world_pos.x, world_pos.z) and world_pos.y < 0.5:
		return
	var ground_y: float = world_pos.y + 0.02
	var ground_n := Vector3.UP
	var w3d: World3D = get_world_3d()
	if w3d != null:
		var rq := PhysicsRayQueryParameters3D.create(world_pos + Vector3(0.0, 0.95, 0.0), world_pos + Vector3(0.0, -2.6, 0.0), 1)
		var rhit: Dictionary = w3d.direct_space_state.intersect_ray(rq)
		if not rhit.is_empty():
			ground_y = float((rhit["position"] as Vector3).y) + 0.022
			ground_n = (rhit["normal"] as Vector3).normalized()
	var slot: Dictionary = _blood_pools[_blood_cursor]
	_blood_cursor = (_blood_cursor + 1) % MAX_BLOOD_POOLS
	var bmi: MeshInstance3D = slot["node"] as MeshInstance3D
	var bm: StandardMaterial3D = slot["mat"] as StandardMaterial3D
	var p_out := Vector3(world_pos.x, ground_y, world_pos.z)
	slot["active"] = true
	slot["pos"] = p_out
	slot["age"] = 0.0
	slot["target_r"] = randf_range(1.18, 1.52)
	bmi.global_position = p_out
	var up_v: Vector3 = ground_n if ground_n.y > 0.55 else Vector3.UP
	var fwd_v: Vector3 = Vector3(sin(randf() * TAU), 0.0, cos(randf() * TAU))
	var right_v: Vector3 = up_v.cross(fwd_v).normalized()
	fwd_v = right_v.cross(up_v).normalized()
	bmi.global_transform.basis = Basis(right_v, up_v, fwd_v)
	bmi.scale = Vector3(0.24, 1.0, 0.24)
	bm.albedo_color = Color(0.46, 0.02, 0.03, 0.84)
	bmi.visible = true


func check_blood_pool_contact(world_pos: Vector3) -> bool:
	for bp: Dictionary in _blood_pools:
		if not bool(bp["active"]) or float(bp["age"]) < 0.35:
			continue
		var p: Vector3 = bp["pos"] as Vector3
		if absf(world_pos.y - p.y) > 0.68:
			continue
		var r_eff: float = maxf(0.48, float(bp["target_r"]) * 0.56)
		if Vector2(world_pos.x - p.x, world_pos.z - p.z).length_squared() <= r_eff * r_eff:
			return true
	return false


func spawn_footprint(world_pos: Vector3, yaw: float, is_left: bool, strength: float) -> void:
	var ground_y: float = world_pos.y + 0.024
	var w3d: World3D = get_world_3d()
	if w3d != null:
		var rq := PhysicsRayQueryParameters3D.create(world_pos + Vector3(0.0, 0.7, 0.0), world_pos + Vector3(0.0, -1.5, 0.0), 1)
		var rhit: Dictionary = w3d.direct_space_state.intersect_ray(rq)
		if not rhit.is_empty():
			ground_y = float((rhit["position"] as Vector3).y) + 0.024
	var lat_s: float = -0.11 if is_left else 0.11
	var right_dir := Vector3(cos(yaw), 0.0, -sin(yaw))
	var fmi: MeshInstance3D = _fp_nodes[_fp_cursor]
	var fm: StandardMaterial3D = _fp_mats[_fp_cursor]
	_fp_ages[_fp_cursor] = 0.0
	_fp_cursor = (_fp_cursor + 1) % MAX_FOOTPRINTS
	fmi.global_position = Vector3(world_pos.x, ground_y, world_pos.z) + right_dir * lat_s
	fmi.rotation = Vector3(0.0, yaw, 0.0)
	fmi.scale = Vector3(-1.0 if is_left else 1.0, 1.0, 1.0)
	fm.albedo_color = Color(0.48, 0.02, 0.03, clampf(strength * 0.76, 0.10, 0.78))
	fmi.visible = true


func push_wheel_skid(track_key: String, wheel_pos: Vector3, surf_dict: Dictionary, force_skid: bool) -> void:
	var now_sec: float = float(Time.get_ticks_msec()) * 0.001
	if check_blood_pool_contact(wheel_pos):
		_wheel_blood_until[track_key] = now_sec + 4.2
	var has_blood: bool = float(_wheel_blood_until.get(track_key, 0.0)) > now_sec
	var p_kind: String = String(surf_dict.get("particle", "rubber"))
	var soft_terrain: bool = p_kind in ["sand", "mud", "grass", "gravel"]
	if not force_skid and not has_blood and not soft_terrain:
		_last_wheel_pts.erase(track_key)
		return
	var now_ms: int = Time.get_ticks_msec()
	if not _last_wheel_pts.has(track_key):
		_last_wheel_pts[track_key] = {"pos": wheel_pos, "msec": now_ms}
		return
	var prev_d: Dictionary = _last_wheel_pts[track_key] as Dictionary
	var prev_p: Vector3 = prev_d["pos"] as Vector3
	if now_ms - int(prev_d["msec"]) > 320:
		_last_wheel_pts[track_key] = {"pos": wheel_pos, "msec": now_ms}
		return
	var seg_v: Vector3 = wheel_pos - prev_p
	var seg_xz := Vector2(seg_v.x, seg_v.z).length()
	if seg_xz < 0.34:
		return
	_last_wheel_pts[track_key] = {"pos": wheel_pos, "msec": now_ms}
	if seg_xz > 3.8:
		return

	var mid_p: Vector3 = (prev_p + wheel_pos) * 0.5
	var ground_y: float = mid_p.y + 0.025
	var w3d: World3D = get_world_3d()
	if w3d != null:
		var rq := PhysicsRayQueryParameters3D.create(mid_p + Vector3(0.0, 0.55, 0.0), mid_p + Vector3(0.0, -1.2, 0.0), 1)
		var rhit: Dictionary = w3d.direct_space_state.intersect_ray(rq)
		if not rhit.is_empty():
			ground_y = float((rhit["position"] as Vector3).y) + 0.025
	var col_skid := Color(0.07, 0.07, 0.08, 0.66)
	if has_blood:
		col_skid = Color(0.52, 0.02, 0.03, 0.74)
	elif p_kind == "sand":
		col_skid = Color(0.58, 0.48, 0.33, 0.50)
	elif p_kind in ["grass", "mud", "gravel"]:
		col_skid = Color(0.26, 0.19, 0.11, 0.56)

	var mi: MeshInstance3D = _skid_nodes[_skid_cursor]
	var mat: StandardMaterial3D = _skid_mats[_skid_cursor]
	_skid_cursor = (_skid_cursor + 1) % MAX_SKID_QUADS
	mi.global_position = Vector3(mid_p.x, ground_y, mid_p.z)
	mi.rotation = Vector3(0.0, atan2(-seg_v.x, -seg_v.z), 0.0)
	mi.scale = Vector3(1.0, 1.0, seg_xz * 1.06)
	mat.albedo_color = col_skid
	mi.visible = true

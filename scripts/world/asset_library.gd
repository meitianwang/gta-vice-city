extends RefCounted
class_name AssetLibrary
## 中央写实 PBR 纹理与高精度 GLB 3D 资产缓存库（统一测量包围盒、自动精确缩放与地面贴合、零重复 IO）

static var _scene_cache: Dictionary = {}
static var _tex_cache: Dictionary = {}
static var _aabb_cache: Dictionary = {}
static var _mat_cache: Dictionary = {}


static func clear_cache() -> void:
	_scene_cache.clear()
	_tex_cache.clear()
	_aabb_cache.clear()
	_mat_cache.clear()


static func has_tex(path: String) -> bool:
	return _tex_cache.has(path)


static func register_tex(path: String, tex: Texture2D) -> void:
	if path != "" and tex != null:
		_tex_cache[path] = tex


static func get_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if not ResourceLoader.exists(path):
		return null
	var t := load(path) as Texture2D
	_tex_cache[path] = t
	return t


static func tex_pbr(pbr_name: String, channel: String) -> Texture2D:
	var base := "res://assets/textures/%s/%s" % [pbr_name, channel]
	var t := get_tex(base + ".png")
	if t != null:
		return t
	return get_tex(base + ".jpg")


static func get_scene(path: String) -> PackedScene:
	if _scene_cache.has(path):
		return _scene_cache[path] as PackedScene
	if not ResourceLoader.exists(path):
		return null
	var ps := load(path) as PackedScene
	_scene_cache[path] = ps
	return ps


static func compute_local_aabb(node: Node, parent_xform: Transform3D = Transform3D.IDENTITY) -> AABB:
	var xform := parent_xform
	if node is Node3D:
		xform = parent_xform * (node as Node3D).transform
	var box := AABB()
	var has_box := false
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			var lb := mi.mesh.get_aabb()
			for i: int in range(8):
				var pt := xform * lb.get_endpoint(i)
				if not has_box:
					box = AABB(pt, Vector3.ZERO)
					has_box = true
				else:
					box = box.expand(pt)
	for c: Node in node.get_children():
		var cb := compute_local_aabb(c, xform)
		if cb.size != Vector3.ZERO or cb.position != Vector3.ZERO:
			if not has_box:
				box = cb
				has_box = true
			else:
				box = box.merge(cb)
	return box


static func get_scene_aabb(path: String) -> AABB:
	if _aabb_cache.has(path):
		return _aabb_cache[path] as AABB
	var ps := get_scene(path)
	if ps == null:
		return AABB()
	var tmp := ps.instantiate()
	var box := compute_local_aabb(tmp, Transform3D.IDENTITY)
	tmp.free()
	_aabb_cache[path] = box
	return box


## 实例化任意高精度 GLB 并按目标高度精确等比缩放、底部贴合 y=0、居中 XZ
static func instantiate_by_height(
	path: String,
	target_height: float,
	yaw_deg: float = 0.0,
	cast_shadows: bool = true,
	y_sink: float = 0.0
) -> Node3D:
	var ps := get_scene(path)
	if ps == null:
		return null
	var box := get_scene_aabb(path)
	if box.size.y < 0.001:
		return null
	var wrapper := Node3D.new()
	var inst := ps.instantiate() as Node3D
	if inst == null:
		wrapper.free()
		return null
	var s: float = target_height / box.size.y
	var cx: float = box.position.x + box.size.x * 0.5
	var cz: float = box.position.z + box.size.z * 0.5
	var min_y: float = box.position.y
	inst.scale = Vector3(s, s, s)
	inst.position = Vector3(-cx * s, -min_y * s - y_sink, -cz * s)
	if absf(yaw_deg) > 0.01:
		var rot_holder := Node3D.new()
		rot_holder.rotation_degrees.y = yaw_deg
		rot_holder.add_child(inst)
		wrapper.add_child(rot_holder)
	else:
		wrapper.add_child(inst)
	if not cast_shadows:
		_set_shadow_recursive(inst, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	return wrapper


## 实例化载具类 GLB，匹配目标长宽高（保持自然比例不压扁，优先按长度/宽度贴合）并底部贴合 y=0
static func instantiate_vehicle_glb(
	path: String,
	target_size: Vector3,
	yaw_deg: float = 0.0,
	uniform_fit: bool = false,
	y_offset: float = 0.0
) -> Node3D:
	var ps := get_scene(path)
	if ps == null:
		return null
	var box := get_scene_aabb(path)
	if box.size.x < 0.001 or box.size.y < 0.001 or box.size.z < 0.001:
		return null
	var wrapper := Node3D.new()
	var inst := ps.instantiate() as Node3D
	if inst == null:
		wrapper.free()
		return null

	var rot_holder := Node3D.new()
	rot_holder.rotation_degrees.y = yaw_deg

	# 若旋转 90/270 度则长宽互换
	var rot_swap: bool = absf(fmod(absf(yaw_deg) + 45.0, 180.0) - 90.0) < 45.0
	var src_w: float = box.size.z if rot_swap else box.size.x
	var src_l: float = box.size.x if rot_swap else box.size.z
	var src_h: float = box.size.y

	var sx: float = target_size.x / maxf(src_w, 0.001)
	var sy: float = target_size.y / maxf(src_h, 0.001)
	var sz: float = target_size.z / maxf(src_l, 0.001)

	var final_scale := Vector3.ONE
	if uniform_fit:
		var u: float = sz
		final_scale = Vector3(u, u, u)
	else:
		# 以长度为基准，宽高在 ±14% 内温柔贴合，确保绝不失真变形同时贴近碰撞盒
		var u_len: float = sz
		var clamped_w: float = clampf(sx, u_len * 0.86, u_len * 1.16)
		var clamped_h: float = clampf(sy, u_len * 0.84, u_len * 1.22)
		if rot_swap:
			final_scale = Vector3(u_len, clamped_h, clamped_w)
		else:
			final_scale = Vector3(clamped_w, clamped_h, u_len)

	var cx: float = box.position.x + box.size.x * 0.5
	var cz: float = box.position.z + box.size.z * 0.5
	var min_y: float = box.position.y
	inst.scale = final_scale
	inst.position = Vector3(-cx * final_scale.x, -min_y * final_scale.y + y_offset, -cz * final_scale.z)
	rot_holder.add_child(inst)
	wrapper.add_child(rot_holder)
	return wrapper


static func _set_shadow_recursive(node: Node, setting: int) -> void:
	if node is GeometryInstance3D:
		(node as GeometryInstance3D).cast_shadow = setting
	for c: Node in node.get_children():
		_set_shadow_recursive(c, setting)


static func apply_visibility_range(node: Node, max_dist: float) -> void:
	if node == null:
		return
	if node is GeometryInstance3D:
		var gi := node as GeometryInstance3D
		gi.visibility_range_end = max_dist
		gi.visibility_range_end_margin = 0.0
		gi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	for c: Node in node.get_children():
		apply_visibility_range(c, max_dist)


## 构造带完整实拍 PBR 贴图（Albedo + Normal + Roughness + AO）的 StandardMaterial3D 并缓存
static func make_pbr_mat(
	pbr_name: String,
	tint: Color = Color.WHITE,
	uv_scale: Vector3 = Vector3.ONE,
	rough_mult: float = 1.0,
	metallic: float = 0.0,
	normal_scale: float = 1.0,
	triplanar: bool = false
) -> StandardMaterial3D:
	var key := "%s_%s_%.2f_%.2f_%.2f_%.2f_%s" % [
		pbr_name, tint.to_html(), uv_scale.x, uv_scale.y, rough_mult, metallic, str(triplanar)
	]
	if _mat_cache.has(key):
		return _mat_cache[key] as StandardMaterial3D

	var base := "res://assets/textures/%s" % pbr_name
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = rough_mult
	m.metallic = metallic
	m.uv1_scale = uv_scale
	m.uv1_triplanar = triplanar
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC

	var diff := get_tex("%s/diff.jpg" % base)
	if diff == null:
		diff = get_tex("%s/diff.png" % base)
	if diff != null:
		m.albedo_texture = diff

	var nor := get_tex("%s/nor_gl.png" % base)
	if nor != null:
		m.normal_enabled = true
		m.normal_texture = nor
		m.normal_scale = normal_scale

	var rgh := get_tex("%s/rough.png" % base)
	if rgh != null:
		m.roughness_texture = rgh
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED

	var ao := get_tex("%s/ao.png" % base)
	if ao != null:
		m.ao_enabled = true
		m.ao_texture = ao
		m.ao_light_affect = 0.55

	_mat_cache[key] = m
	return m

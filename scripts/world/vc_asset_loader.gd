extends RefCounted
class_name VCAssetLoader
## 1986 罪恶都市高精度 3D 资产运行时加载与模板缓存系统（支持角色骨骼、载具底盘/车轮、法线贴图、远景天际线与分区空间碰撞网格）

const COL_CELL_SIZE: float = 160.0

static var _template_cache: Dictionary = {}
static var _missing_cache: Dictionary = {}
static var _tex_cache: Dictionary = {}
static var _font_cache: Dictionary = {}


static func load_texture(res_path: String, is_normal: bool = false) -> Texture2D:
	if _tex_cache.has(res_path):
		return _tex_cache[res_path] as Texture2D
	if _missing_cache.has(res_path):
		return null
	var abs_path: String = ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_path):
		_missing_cache[res_path] = true
		return null
	var img := Image.new()
	if img.load(abs_path) != OK:
		_missing_cache[res_path] = true
		return null
	if img.get_width() >= 64 and img.get_height() >= 64 and not img.has_mipmaps():
		img.generate_mipmaps(is_normal)
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_tex_cache[res_path] = tex
	return tex


static func load_font(res_path: String) -> FontFile:
	if _font_cache.has(res_path):
		return _font_cache[res_path] as FontFile
	if _missing_cache.has(res_path):
		return null
	var abs_path: String = ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_path):
		_missing_cache[res_path] = true
		return null
	var ff := FontFile.new()
	if ff.load_dynamic_font(abs_path) != OK:
		_missing_cache[res_path] = true
		return null
	_font_cache[res_path] = ff
	return ff


static func _resolve_rel_res_path(base_dir: String, rel_uri: String) -> String:
	var cur_dir: String = base_dir.trim_suffix("/")
	var u: String = rel_uri.replace("\\", "/")
	while u.begins_with("../"):
		u = u.substr(3)
		cur_dir = cur_dir.get_base_dir()
	if u.begins_with("./"):
		u = u.substr(2)
	return cur_dir + "/" + u


static func _extract_mat_uri_map(state: GLTFState, res_path: String) -> Dictionary:
	var out: Dictionary = {}
	if state == null:
		return out
	var j: Dictionary = state.json
	if j.is_empty():
		return out
	var mats: Variant = j.get("materials", [])
	var texs: Variant = j.get("textures", [])
	var imgs: Variant = j.get("images", [])
	if not (mats is Array and texs is Array and imgs is Array):
		return out
	var mats_a: Array = mats as Array
	var texs_a: Array = texs as Array
	var imgs_a: Array = imgs as Array
	var base_dir: String = res_path.get_base_dir()
	for m_raw: Variant in mats_a:
		if not (m_raw is Dictionary):
			continue
		var md: Dictionary = m_raw as Dictionary
		var mname: String = String(md.get("name", ""))
		if mname == "":
			continue
		var pbr: Variant = md.get("pbrMetallicRoughness", {})
		if pbr is Dictionary:
			var bct: Variant = (pbr as Dictionary).get("baseColorTexture", null)
			if bct is Dictionary:
				var ti: int = int((bct as Dictionary).get("index", -1))
				if ti >= 0 and ti < texs_a.size() and texs_a[ti] is Dictionary:
					var ii: int = int((texs_a[ti] as Dictionary).get("source", -1))
					if ii >= 0 and ii < imgs_a.size() and imgs_a[ii] is Dictionary:
						var uri: String = String((imgs_a[ii] as Dictionary).get("uri", ""))
						if uri != "":
							out[mname] = _resolve_rel_res_path(base_dir, uri)
	return out


static func load_gltf_node(res_path: String, use_cache: bool = true, is_hlod: bool = false) -> Node3D:
	if _missing_cache.has(res_path):
		return null
	if use_cache and _template_cache.has(res_path):
		var tmpl: Node3D = _template_cache[res_path] as Node3D
		if tmpl != null and is_instance_valid(tmpl):
			return tmpl.duplicate() as Node3D

	var abs_path: String = ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_path):
		_missing_cache[res_path] = true
		return null

	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err: Error = doc.append_from_file(abs_path, state)
	if err != OK:
		_missing_cache[res_path] = true
		return null

	var mat_uris: Dictionary = _extract_mat_uri_map(state, res_path)
	var root: Node = doc.generate_scene(state)
	if root == null or not (root is Node3D):
		if root != null:
			root.queue_free()
		_missing_cache[res_path] = true
		return null

	var root3d := root as Node3D
	_fix_materials_recursive(root3d, not is_hlod and use_cache, not use_cache and not is_hlod, is_hlod, mat_uris)
	if use_cache:
		_template_cache[res_path] = root3d
		return root3d.duplicate() as Node3D
	return root3d


static func snapshot_known_normal_paths() -> Dictionary:
	var snap: Dictionary = {}
	for k: Variant in _tex_cache.keys():
		snap[k] = true
	for k2: Variant in _missing_cache.keys():
		snap[k2] = true
	return snap


static func _preload_normal_images_worker(mat_uris: Dictionary, known_paths: Dictionary = {}) -> Dictionary:
	var images: Dictionary = {}
	var missing: Array[String] = []
	for mname: Variant in mat_uris.keys():
		var tex_res: String = String(mat_uris[mname])
		if tex_res == "":
			continue
		var stem: String = tex_res.get_file().get_basename()
		var n_res: String = "res://assets/vc/world/tex_n/" + stem + ".jpg"
		if known_paths.has(n_res) or images.has(n_res):
			continue
		var abs_n: String = ProjectSettings.globalize_path(n_res)
		if not FileAccess.file_exists(abs_n):
			known_paths[n_res] = true
			missing.append(n_res)
			continue
		var img := Image.new()
		if img.load(abs_n) == OK:
			if img.get_width() >= 64 and img.get_height() >= 64 and not img.has_mipmaps():
				img.generate_mipmaps(true)
			images[n_res] = img
		else:
			known_paths[n_res] = true
			missing.append(n_res)
	return {"images": images, "missing": missing}


static func _apply_world_pbr_detail(sm: StandardMaterial3D, mat_uris: Dictionary, is_hlod: bool, preloaded_normals: Dictionary = {}) -> void:
	var mname: String = sm.resource_name
	var tex_res: String = String(mat_uris.get(mname, ""))
	if is_hlod:
		sm.vertex_color_use_as_albedo = true
		var atlas_tex: Texture2D = load_texture("res://assets/vc/world/hlod/hlod_atlas.jpg", false)
		if atlas_tex != null:
			sm.albedo_texture = atlas_tex
		sm.roughness = 0.88
		return

	if sm.albedo_texture == null and tex_res != "":
		var disk_tex: Texture2D = load_texture(tex_res, false)
		if disk_tex != null:
			sm.albedo_texture = disk_tex

	if tex_res != "":
		var stem: String = tex_res.get_file().get_basename()
		var n_path: String = "res://assets/vc/world/tex_n/" + stem + ".jpg"
		var n_tex: Texture2D = null
		if _tex_cache.has(n_path):
			n_tex = _tex_cache[n_path] as Texture2D
		elif preloaded_normals.has(n_path):
			var n_img: Image = preloaded_normals[n_path] as Image
			if n_img != null:
				n_tex = ImageTexture.create_from_image(n_img)
				_tex_cache[n_path] = n_tex
		else:
			n_tex = load_texture(n_path, true)
		if n_tex != null:
			sm.normal_enabled = true
			sm.normal_texture = n_tex
			sm.normal_scale = 0.72

	var low: String = (mname + "_" + tex_res.get_file()).to_lower()
	if (low.contains("glass") or low.contains("win")) and sm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		sm.roughness = 0.14
		sm.metallic_specular = 0.75
	elif low.contains("road") or low.contains("asph") or low.contains("tarmac") or low.contains("street") or low.contains("alley"):
		sm.roughness = 0.74
		sm.metallic_specular = 0.42
	elif low.contains("sand") or low.contains("beach") or low.contains("grass"):
		sm.roughness = 0.92
		sm.metallic_specular = 0.22
	else:
		sm.roughness = clampf(sm.roughness, 0.58, 0.90)


static func _fix_materials_recursive(
	node: Node,
	disable_vertex_color: bool = true,
	is_world_chunk: bool = false,
	is_hlod: bool = false,
	mat_uris: Dictionary = {},
	preloaded_normals: Dictionary = {},
	visited_mats: Dictionary = {}
) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		var aabb_len: float = 0.0
		var has_alpha_cutout: bool = false
		if mi.mesh != null:
			aabb_len = mi.mesh.get_aabb().size.length()
			for i: int in range(mi.mesh.get_surface_count()):
				var m: Material = mi.mesh.surface_get_material(i)
				if m is StandardMaterial3D:
					var sm := m as StandardMaterial3D
					if sm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
						has_alpha_cutout = true
					var sm_id: int = sm.get_instance_id()
					if not visited_mats.has(sm_id):
						visited_mats[sm_id] = true
						sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
						if disable_vertex_color:
							sm.vertex_color_use_as_albedo = false
						if sm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
							sm.cull_mode = BaseMaterial3D.CULL_DISABLED
						if is_world_chunk or is_hlod:
							_apply_world_pbr_detail(sm, mat_uris, is_hlod, preloaded_normals)
		var is_macos: bool = (OS.get_name() == "macOS")
		if is_hlod:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 3600.0 if is_macos else 3800.0
		elif is_world_chunk:
			var aabb_sz: Vector3 = mi.mesh.get_aabb().size if mi.mesh != null else Vector3.ZERO
			var nm_low: String = mi.name.to_lower()
			var is_flat_ground: bool = (
				(aabb_sz.y <= 4.5 and maxf(aabb_sz.x, aabb_sz.z) >= 10.0)
				or nm_low.contains("road") or nm_low.contains("rd_") or nm_low.contains("alleyground") or nm_low.contains("beach") or nm_low.contains("sand")
			)
			if is_flat_ground:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.visibility_range_end = 760.0 if is_macos else 900.0
			elif has_alpha_cutout or aabb_len < (12.0 if is_macos else 11.5):
				# Apple Silicon TBDR 优化：Mac 上小栅栏/灌木关闭 Alpha-Scissor 阴影保护 Early-Z；Windows 独显保持全细节阴影
				var shadow_min_len: float = 15.5 if is_macos else 8.5
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if (aabb_len >= shadow_min_len) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				if is_macos:
					mi.visibility_range_end = 200.0 if aabb_len < 9.0 else 320.0
				else:
					mi.visibility_range_end = 250.0 if aabb_len < 9.0 else 400.0
			elif aabb_len < 28.0:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				mi.visibility_range_end = 460.0 if is_macos else 560.0
			else:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				mi.visibility_range_end = 760.0 if is_macos else 920.0
		else:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for c: Node in node.get_children():
		_fix_materials_recursive(c, disable_vertex_color, is_world_chunk, is_hlod, mat_uris, preloaded_normals, visited_mats)


static func load_district_collision_faces(chunk_name: String) -> PackedVector3Array:
	if chunk_name == "":
		return PackedVector3Array()
	var col_path: String = ProjectSettings.globalize_path("res://assets/vc/world/col/" + chunk_name.to_lower() + ".colbin")
	if not FileAccess.file_exists(col_path):
		return PackedVector3Array()
	var raw: PackedByteArray = FileAccess.get_file_as_bytes(col_path)
	if raw.is_empty() or (raw.size() % 36) != 0:
		return PackedVector3Array()
	var f32: PackedFloat32Array = raw.to_float32_array()
	var v_cnt: int = f32.size() / 3
	var faces := PackedVector3Array()
	faces.resize(v_cnt)
	for i: int in range(v_cnt):
		var b: int = i * 3
		faces[i] = Vector3(f32[b], f32[b + 1], f32[b + 2])
	return faces


static func build_spatial_collision_shapes(chunk_name: String) -> Array[ConcavePolygonShape3D]:
	var out_shapes: Array[ConcavePolygonShape3D] = []
	var faces: PackedVector3Array = load_district_collision_faces(chunk_name)
	if faces.is_empty():
		return out_shapes
	var cell_tris: Dictionary = {} # Vector2i -> Array (reference type, O(1) append!)
	var inv_cell: float = 1.0 / (3.0 * COL_CELL_SIZE)
	var tri_cnt: int = faces.size() / 3
	for t: int in range(tri_cnt):
		var b: int = t * 3
		var v0: Vector3 = faces[b]
		var v1: Vector3 = faces[b + 1]
		var v2: Vector3 = faces[b + 2]
		var key := Vector2i(int(floor((v0.x + v1.x + v2.x) * inv_cell)), int(floor((v0.z + v1.z + v2.z) * inv_cell)))
		var bucket: Variant = cell_tris.get(key, null)
		if bucket == null:
			cell_tris[key] = [b]
		else:
			(bucket as Array).append(b)
	for k: Vector2i in cell_tris.keys():
		var b_list: Array = cell_tris[k] as Array
		var n_tri: int = b_list.size()
		if n_tri <= 0:
			continue
		var sub_faces := PackedVector3Array()
		sub_faces.resize(n_tri * 3)
		var w: int = 0
		for b_raw: Variant in b_list:
			var b0: int = int(b_raw)
			sub_faces[w] = faces[b0]
			sub_faces[w + 1] = faces[b0 + 1]
			sub_faces[w + 2] = faces[b0 + 2]
			w += 3
		var shp := ConcavePolygonShape3D.new()
		shp.backface_collision = true
		shp.set_faces(sub_faces)
		out_shapes.append(shp)
	return out_shapes


static func attach_district_collision(root: Node3D, chunk_name: String, prebuilt_shapes: Array = []) -> int:
	if root == null:
		return 0
	var shapes: Array = prebuilt_shapes
	if shapes.is_empty():
		shapes = build_spatial_collision_shapes(chunk_name)
	if shapes.is_empty():
		return build_world_collisions(root)
	var sb := StaticBody3D.new()
	sb.name = "DistrictCollision_" + chunk_name
	sb.collision_layer = 1
	sb.collision_mask = 0
	for s_var: Variant in shapes:
		var shp: ConcavePolygonShape3D = s_var as ConcavePolygonShape3D
		if shp == null:
			continue
		var cs := CollisionShape3D.new()
		cs.shape = shp
		sb.add_child(cs)
	root.add_child(sb)
	return shapes.size()


static func parse_gltf_async(res_path: String, chunk_name: String = "", known_paths: Dictionary = {}) -> Dictionary:
	var abs_path: String = ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_path):
		return {"missing_gltf": res_path}
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(abs_path, state) != OK:
		return {"missing_gltf": res_path}
	var mat_uris: Dictionary = _extract_mat_uri_map(state, res_path)
	var norm_pack: Dictionary = _preload_normal_images_worker(mat_uris, known_paths) if chunk_name != "" else {}
	var preloaded_normals: Dictionary = norm_pack.get("images", {}) as Dictionary
	var missing_normals: Array = norm_pack.get("missing", []) as Array
	var shapes: Array[ConcavePolygonShape3D] = []
	if chunk_name != "":
		shapes = build_spatial_collision_shapes(chunk_name)
	return {"doc": doc, "state": state, "shapes": shapes, "mat_uris": mat_uris, "normals": preloaded_normals, "missing_normals": missing_normals}


static func finalize_gltf_node(parsed: Dictionary, is_world_chunk: bool = true) -> Node3D:
	if parsed.is_empty():
		return null
	if parsed.has("missing_gltf"):
		_missing_cache[String(parsed["missing_gltf"])] = true
		return null
	var missing_normals: Array = parsed.get("missing_normals", []) as Array
	for mn: Variant in missing_normals:
		_missing_cache[String(mn)] = true
	var doc: GLTFDocument = parsed.get("doc") as GLTFDocument
	var state: GLTFState = parsed.get("state") as GLTFState
	if doc == null or state == null:
		return null
	var root: Node = doc.generate_scene(state)
	if root == null or not (root is Node3D):
		if root != null:
			root.queue_free()
		return null
	var root3d := root as Node3D
	var mat_uris: Dictionary = parsed.get("mat_uris", {}) as Dictionary
	var preloaded_normals: Dictionary = parsed.get("normals", {}) as Dictionary
	_fix_materials_recursive(root3d, not is_world_chunk, is_world_chunk, false, mat_uris, preloaded_normals)
	return root3d


static func _estimate_mesh_triangles(mesh: Mesh) -> int:
	if mesh == null:
		return 0
	var tris: int = 0
	for s: int in range(mesh.get_surface_count()):
		var idx_len: int = mesh.surface_get_array_index_len(s)
		if idx_len > 0:
			tris += idx_len / 3
		else:
			tris += mesh.surface_get_array_len(s) / 3
	return tris


static func build_world_collisions(node: Node) -> int:
	var count: int = 0
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		var nm: String = mi.name.to_lower()
		var skip_col: bool = (
			nm.contains("lightbeam") or nm.contains("glow") or nm.contains("lght")
			or nm.contains("shadow") or nm.contains("water") or nm.contains("wire")
			or nm.contains("cable") or nm.contains("bush") or nm.contains("grass")
			or nm.contains("flower") or nm.contains("leaves") or nm.contains("foliage")
			or nm.contains("palm") or nm.contains("tree") or nm.contains("veg")
			or nm.contains("lamp") or nm.contains("sign") or nm.contains("neon")
		)
		if not skip_col and mi.mesh != null and mi.mesh.get_surface_count() > 0:
			var aabb: AABB = mi.mesh.get_aabb()
			var diag: float = aabb.size.length()
			if diag > 1.8:
				var tris: int = _estimate_mesh_triangles(mi.mesh)
				var is_ground: bool = (
					aabb.size.y <= 5.5 and maxf(aabb.size.x, aabb.size.z) >= 8.0
				) or nm.contains("road") or nm.contains("walk") or nm.contains("ground") or nm.contains("beach") or nm.contains("sand") or nm.contains("bridge") or nm.contains("street") or nm.contains("lot") or nm.contains("pier") or nm.contains("dock") or nm.contains("floor") or nm.contains("ramp") or nm.contains("stair") or nm.contains("island") or nm.contains("runway")
				if (tris <= 900 and diag >= 5.5) or (is_ground and tris <= 4200):
					mi.create_trimesh_collision()
					for ch: Node in mi.get_children():
						if ch is StaticBody3D:
							var sb := ch as StaticBody3D
							sb.collision_layer = 1
							sb.collision_mask = 0
							count += 1
				elif diag >= 4.5 and aabb.size.x > 0.25 and aabb.size.y > 0.25 and aabb.size.z > 0.25:
					var sb := StaticBody3D.new()
					sb.name = "BoxCol"
					sb.collision_layer = 1
					sb.collision_mask = 0
					var cs := CollisionShape3D.new()
					var box := BoxShape3D.new()
					box.size = aabb.size
					cs.shape = box
					cs.position = aabb.get_center()
					sb.add_child(cs)
					mi.add_child(sb)
					count += 1
	for c: Node in node.get_children():
		count += build_world_collisions(c)
	return count


static func clear_cache() -> void:
	for k: Variant in _template_cache.keys():
		var raw_n: Variant = _template_cache[k]
		if is_instance_valid(raw_n):
			var n: Node = raw_n as Node
			if n != null:
				if n.is_inside_tree():
					n.queue_free()
				else:
					n.free()
	_template_cache.clear()
	_missing_cache.clear()
	_tex_cache.clear()
	_font_cache.clear()

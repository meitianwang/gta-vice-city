extends RefCounted
class_name VCAssetLoader
## 3D 资产运行时加载与模板缓存系统（支持角色骨骼、载具底盘/车轮、法线贴图、远景天际线与分区空间碰撞网格）

const COL_CELL_SIZE: float = 160.0

static var _template_cache: Dictionary = {}
static var _missing_cache: Dictionary = {}
static var _tex_cache: Dictionary = {}
static var _font_cache: Dictionary = {}
static var _s_shaders_ready: bool = false
static var _s_night_factor: float = 0.0
static var _s_night_mats: Array[ShaderMaterial] = []
static var _s_hlod_mats: Array[StandardMaterial3D] = []
static var _s_tobj_schedules: Dictionary = {}
static var _s_tobj_loaded: bool = false
static var _s_window_shader: Shader = null
static var _s_window_glass_shader: Shader = null
static var _s_decal_shader: Shader = null
static var _s_neon_vcol_shader: Shader = null
static var _s_neon_tube_night_shader: Shader = null
static var _s_corona_shader: Shader = null
static var _s_pool_water_shader: Shader = null


static func _ensure_world_shaders() -> void:
	if _s_shaders_ready:
		return
	_s_shaders_ready = true

	_s_window_shader = Shader.new()
	_s_window_shader.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform float vc_night_emission = 0.0;
uniform sampler2D tex_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_emissive : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_emissive = false;
uniform bool has_normal = false;
uniform vec3 base_tint = vec3(1.0);
uniform vec3 int_color = vec3(0.86, 0.72, 0.50);
uniform float int_bright = 1.35;
uniform float wall_roughness = 0.84;
uniform float glass_spec = 0.65;
uniform float normal_strength = 0.58;

void fragment() {
	vec4 alb = texture(tex_albedo, UV);
	float wall_mask = smoothstep(0.52, 0.78, alb.a);
	vec3 wall_col = alb.rgb * base_tint;

	vec3 view_dir = normalize(VIEW);
	vec2 p_off = vec2(dot(view_dir, TANGENT), dot(view_dir, BINORMAL)) * 0.022;
	vec3 em_tex = has_emissive ? texture(tex_emissive, UV - p_off).rgb : vec3(0.0);
	float fres = pow(1.0 - clamp(dot(NORMAL, view_dir), 0.0, 1.0), 3.0);
	vec3 sky_glass = mix(vec3(0.11, 0.16, 0.21), vec3(0.28, 0.36, 0.44), fres);
	vec3 room_day = (has_emissive ? em_tex : vec3(0.24)) * int_color * 0.26;
	float painted_curtain = clamp(dot(alb.rgb, vec3(0.3333)) * 1.45, 0.0, 0.68);
	vec3 glass_col = mix(sky_glass + room_day, wall_col, painted_curtain);

	ALBEDO = mix(glass_col, wall_col, wall_mask);
	METALLIC = mix(0.16, 0.0, wall_mask);
	ROUGHNESS = mix(0.13, wall_roughness, wall_mask);
	SPECULAR = mix(glass_spec, 0.24, wall_mask);

	if (has_normal) {
		NORMAL_MAP = mix(vec3(0.5, 0.5, 1.0), texture(tex_normal, UV).rgb, wall_mask);
		NORMAL_MAP_DEPTH = normal_strength;
	}

	vec3 night_room = has_emissive ? em_tex : (vec3(0.24) * step(0.45, fract(sin(dot(floor(UV * 6.0), vec2(12.9898, 78.233))) * 43758.5453)));
	float night_e = clamp(int_bright * 0.24, 0.28, 0.68);
	EMISSION = (1.0 - wall_mask) * night_room * int_color * (night_e * vc_night_emission);
}
"""

	_s_window_glass_shader = Shader.new()
	_s_window_glass_shader.code = """
shader_type spatial;
render_mode blend_mix, depth_prepass_alpha, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform float vc_night_emission = 0.0;
uniform sampler2D tex_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_emissive : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_emissive = false;
uniform vec3 base_tint = vec3(1.0);
uniform vec3 int_color = vec3(0.88, 0.74, 0.54);
uniform float int_bright = 1.1;
uniform float wall_roughness = 0.78;
uniform float glass_spec = 0.85;

void fragment() {
	vec4 alb = texture(tex_albedo, UV);
	float wall_mask = smoothstep(0.48, 0.75, alb.a);
	float fres = pow(1.0 - clamp(abs(dot(NORMAL, normalize(VIEW))), 0.0, 1.0), 3.0);
	vec3 glass_col = mix(vec3(0.14, 0.20, 0.25), vec3(0.36, 0.44, 0.52), fres);
	ALBEDO = mix(glass_col, alb.rgb * base_tint, wall_mask);
	ALPHA = mix(0.26 + fres * 0.18, 1.0, wall_mask);
	METALLIC = mix(0.18, 0.0, wall_mask);
	ROUGHNESS = mix(0.09, wall_roughness, wall_mask);
	SPECULAR = mix(glass_spec, 0.25, wall_mask);
	vec3 em_tex = has_emissive ? texture(tex_emissive, UV).rgb : vec3(0.0);
	EMISSION = (1.0 - wall_mask) * em_tex * int_color * (int_bright * 0.65 * vc_night_emission);
}
"""

	_s_decal_shader = Shader.new()
	_s_pool_water_shader = Shader.new()
	_s_pool_water_shader.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D tex_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_albedo = false;

void fragment() {
	vec2 uv1 = UV * 2.2 + vec2(TIME * 0.035, TIME * 0.024);
	vec2 uv2 = UV * 3.1 - vec2(TIME * 0.028, -TIME * 0.031);
	float w1 = sin(uv1.x * 16.0 + uv2.y * 12.0) * 0.5 + 0.5;
	float w2 = cos(uv2.x * 14.0 - uv1.y * 15.0) * 0.5 + 0.5;
	float ripple = (w1 + w2) * 0.5;
	vec3 tex_c = has_albedo ? texture(tex_albedo, uv1).rgb : vec3(0.18, 0.72, 0.82);
	vec3 aqua = mix(vec3(0.08, 0.62, 0.78), vec3(0.28, 0.88, 0.96), ripple);
	float fres = pow(1.0 - clamp(abs(dot(NORMAL, normalize(VIEW))), 0.0, 1.0), 2.6);
	ALBEDO = mix(aqua, tex_c * vec3(0.42, 0.92, 1.0), 0.35) + vec3(0.22, 0.30, 0.36) * fres;
	ALPHA = clamp(0.64 + fres * 0.22, 0.60, 0.88);
	METALLIC = 0.08;
	ROUGHNESS = mix(0.06, 0.16, ripple);
	SPECULAR = 0.88;
}
"""
	_s_decal_shader.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D tex_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_albedo = true;
uniform vec4 base_color = vec4(1.0);
uniform float roughness_val = 0.78;
uniform float specular_val = 0.14;

void vertex() {
	vec4 mv = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	float dist = max(length(mv.xyz), 0.1);
	float pull = min(0.028, dist * 0.0007 + 0.007);
	mv.xyz *= max(0.0, 1.0 - pull / dist);
	POSITION = PROJECTION_MATRIX * mv;
}

void fragment() {
	vec4 tex = has_albedo ? texture(tex_albedo, UV) : vec4(1.0);
	vec4 c = tex * base_color;
	ALBEDO = c.rgb;
	ALPHA = clamp(c.a, 0.0, 1.0);
	METALLIC = 0.0;
	ROUGHNESS = roughness_val;
	SPECULAR = specular_val;
}
"""

	_s_neon_vcol_shader = Shader.new()
	_s_neon_vcol_shader.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

uniform float vc_night_emission = 0.0;
uniform sampler2D tex_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_albedo = true;
uniform vec4 base_color = vec4(1.0);
uniform float emission_energy = 1.25;
uniform float night_only = 0.0;

void fragment() {
	vec4 tex = has_albedo ? texture(tex_albedo, UV) : vec4(1.0);
	vec4 vc = COLOR;
	float vis = mix(1.0, vc_night_emission, night_only);
	ALBEDO = clamp(tex.rgb * vc.rgb * base_color.rgb * emission_energy, vec3(0.0), vec3(1.12));
	ALPHA = clamp(tex.a * vc.a * base_color.a * vis, 0.0, 1.0);
}
"""

	_s_neon_tube_night_shader = Shader.new()
	_s_neon_tube_night_shader.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform float vc_night_emission = 0.0;
uniform sampler2D tex_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_albedo = false;
uniform vec3 tube_color = vec3(1.0);
uniform float emission_energy = 0.72;

void fragment() {
	vec3 tex = has_albedo ? texture(tex_albedo, UV).rgb : vec3(1.0);
	vec3 c = tex * tube_color;
	float luma = dot(c, vec3(0.299, 0.587, 0.114));
	vec3 soft_c = mix(vec3(luma), c, 0.84);
	float ndv = clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0);
	float rim = mix(0.28, 1.0, pow(ndv, 0.85));
	float core_white = pow(ndv, 4.0) * 0.14;
	vec3 face_tint = mix(soft_c, vec3(1.0), core_white) * rim;
	float up_grad = mix(0.86, 1.06, clamp(NORMAL.y * 0.5 + 0.5, 0.0, 1.0));
	ALBEDO = mix(soft_c * 0.24 + vec3(0.08), face_tint * 0.52 * up_grad, vc_night_emission);
	ROUGHNESS = 0.28;
	SPECULAR = 0.58;
	EMISSION = clamp(face_tint * (emission_energy * vc_night_emission * 0.76 * up_grad), vec3(0.0), vec3(0.74));
}
"""


static func _register_night_shader_mat(shm: ShaderMaterial) -> void:
	shm.set_shader_parameter("vc_night_emission", _s_night_factor)
	_s_night_mats.append(shm)


static func create_soft_corona_material(col: Color, half_h: float = 0.65) -> ShaderMaterial:
	if _s_corona_shader == null:
		_s_corona_shader = Shader.new()
		_s_corona_shader.code = """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec4 corona_color : source_color = vec4(1.0, 0.30, 0.74, 0.46);
uniform float cyl_half_h = 0.65;
varying float v_height_t;

void vertex() {
	v_height_t = clamp(0.5 - VERTEX.y / max(cyl_half_h * 2.0, 0.02), 0.0, 1.0);
}

void fragment() {
	float v_fade = pow(v_height_t, 1.75);
	float rim = 0.50 + 0.50 * pow(1.0 - abs(dot(NORMAL, VIEW)), 1.20);
	ALBEDO = corona_color.rgb;
	ALPHA = clamp(corona_color.a * v_fade * rim, 0.0, 1.0);
}
"""
	var smat := ShaderMaterial.new()
	smat.shader = _s_corona_shader
	smat.set_shader_parameter("corona_color", col)
	smat.set_shader_parameter("cyl_half_h", maxf(0.05, half_h))
	return smat


static func set_world_night_factor(night_factor: float) -> void:
	_ensure_world_shaders()
	var nf: float = clampf(night_factor, 0.0, 1.0)
	if absf(nf - _s_night_factor) < 0.003:
		return
	_s_night_factor = nf
	var write_idx: int = 0
	for i: int in range(_s_night_mats.size()):
		var m: ShaderMaterial = _s_night_mats[i]
		if m != null and is_instance_valid(m):
			m.set_shader_parameter("vc_night_emission", nf)
			_s_night_mats[write_idx] = m
			write_idx += 1
	if write_idx < _s_night_mats.size():
		_s_night_mats.resize(write_idx)
	var hw_idx: int = 0
	for j: int in range(_s_hlod_mats.size()):
		var hm: StandardMaterial3D = _s_hlod_mats[j]
		if hm != null and is_instance_valid(hm):
			hm.emission_enabled = nf > 0.04
			hm.emission_energy_multiplier = nf * 0.28
			_s_hlod_mats[hw_idx] = hm
			hw_idx += 1
	if hw_idx < _s_hlod_mats.size():
		_s_hlod_mats.resize(hw_idx)


static func _ensure_tobj_schedules() -> Dictionary:
	if _s_tobj_loaded:
		return _s_tobj_schedules
	_s_tobj_loaded = true
	var abs_p: String = ProjectSettings.globalize_path("res://scripts/data/vc_tobj_schedules.json")
	if FileAccess.file_exists(abs_p):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(abs_p))
		if parsed is Dictionary:
			for k: Variant in (parsed as Dictionary).keys():
				var v: Variant = (parsed as Dictionary)[k]
				if v is Array and (v as Array).size() >= 2:
					var va: Array = v as Array
					_s_tobj_schedules[String(k).to_lower()] = Vector2i(int(va[0]), int(va[1]))
	return _s_tobj_schedules


static func resolve_tobj_schedule_for_name(raw_name: String) -> Variant:
	var tbl: Dictionary = _ensure_tobj_schedules()
	if tbl.is_empty():
		return null
	var cand: String = raw_name.to_lower()
	if cand.begins_with("sm_"):
		cand = cand.substr(3)
	if tbl.has(cand):
		return tbl[cand]
	var us: int = cand.rfind("_")
	if us > 0:
		var tail: String = cand.substr(us + 1)
		if tail.is_valid_int():
			var base: String = cand.substr(0, us)
			if tbl.has(base):
				return tbl[base]
	return null


static func _load_image_safe(abs_path: String) -> Image:
	var raw: PackedByteArray = FileAccess.get_file_as_bytes(abs_path)
	if raw.size() < 12:
		return null
	var img := Image.new()
	var err: Error = ERR_FILE_CORRUPT
	if raw[0] == 0xFF and raw[1] == 0xD8 and raw[2] == 0xFF:
		err = img.load_jpg_from_buffer(raw)
	elif raw[0] == 0x89 and raw[1] == 0x50 and raw[2] == 0x4E and raw[3] == 0x47:
		err = img.load_png_from_buffer(raw)
	elif raw[0] == 0x52 and raw[1] == 0x49 and raw[2] == 0x46 and raw[3] == 0x46 and raw[8] == 0x57 and raw[9] == 0x45 and raw[10] == 0x42 and raw[11] == 0x50:
		err = img.load_webp_from_buffer(raw)
	else:
		err = img.load(abs_path)
	return img if err == OK else null


static func load_texture(res_path: String, is_normal: bool = false) -> Texture2D:
	if _tex_cache.has(res_path):
		return _tex_cache[res_path] as Texture2D
	if _missing_cache.has(res_path):
		return null
	var abs_path: String = ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_path):
		_missing_cache[res_path] = true
		return null
	var img: Image = _load_image_safe(abs_path)
	if img == null:
		_missing_cache[res_path] = true
		return null
	if img.get_width() >= 64 and img.get_height() >= 64 and not img.has_mipmaps():
		img.generate_mipmaps(is_normal)
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_tex_cache[res_path] = tex
	return tex


static func decode_image_worker(res_path: String, is_normal: bool = false) -> Image:
	var abs_path: String = ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_path):
		return null
	var img: Image = _load_image_safe(abs_path)
	if img == null:
		return null
	if img.get_width() >= 64 and img.get_height() >= 64 and not img.has_mipmaps():
		img.generate_mipmaps(is_normal)
	return img


static func has_cached_texture(res_path: String) -> bool:
	return _tex_cache.has(res_path) or _missing_cache.has(res_path)


static func register_missing_paths(paths: Array) -> void:
	for p: Variant in paths:
		var s: String = String(p)
		if s != "":
			_missing_cache[s] = true


static func register_predecoded_image(res_path: String, img: Image) -> Texture2D:
	if _tex_cache.has(res_path):
		return _tex_cache[res_path] as Texture2D
	if img == null:
		_missing_cache[res_path] = true
		return null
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


static func _resolve_tex_slot_uri(tex_slot: Variant, texs_a: Array, imgs_a: Array, base_dir: String) -> String:
	if not (tex_slot is Dictionary):
		return ""
	var ti: int = int((tex_slot as Dictionary).get("index", -1))
	if ti >= 0 and ti < texs_a.size() and texs_a[ti] is Dictionary:
		var ii: int = int((texs_a[ti] as Dictionary).get("source", -1))
		if ii >= 0 and ii < imgs_a.size() and imgs_a[ii] is Dictionary:
			var uri: String = String((imgs_a[ii] as Dictionary).get("uri", ""))
			if uri != "" and not uri.begins_with("data:"):
				return _resolve_rel_res_path(base_dir, uri)
	return ""


static func _extract_gltf_meta_from_json(j: Dictionary, res_path: String) -> Dictionary:
	var mat_uris: Dictionary = {}
	var mat_extra_uris: Dictionary = {}
	var mat_extras: Dictionary = {}
	var node_scheds: Dictionary = {}
	var mats: Variant = j.get("materials", [])
	var texs: Variant = j.get("textures", [])
	var imgs: Variant = j.get("images", [])
	var texs_a: Array = texs as Array if texs is Array else []
	var imgs_a: Array = imgs as Array if imgs is Array else []
	var base_dir: String = res_path.get_base_dir()
	if mats is Array:
		for m_raw: Variant in (mats as Array):
			if not (m_raw is Dictionary):
				continue
			var md: Dictionary = m_raw as Dictionary
			var mname: String = String(md.get("name", ""))
			if mname == "":
				continue
			var ext: Variant = md.get("extras", null)
			if ext is Dictionary:
				mat_extras[mname] = (ext as Dictionary).duplicate()
			var extra_slot: Dictionary = {}
			var pbr: Variant = md.get("pbrMetallicRoughness", null)
			if pbr is Dictionary:
				var pbrd: Dictionary = pbr as Dictionary
				var bc_u: String = _resolve_tex_slot_uri(pbrd.get("baseColorTexture", null), texs_a, imgs_a, base_dir)
				if bc_u != "":
					mat_uris[mname] = bc_u
				var mr_u: String = _resolve_tex_slot_uri(pbrd.get("metallicRoughnessTexture", null), texs_a, imgs_a, base_dir)
				if mr_u != "":
					extra_slot["mr"] = mr_u
			var nm_u: String = _resolve_tex_slot_uri(md.get("normalTexture", null), texs_a, imgs_a, base_dir)
			if nm_u != "":
				extra_slot["n"] = nm_u
			var em_u: String = _resolve_tex_slot_uri(md.get("emissiveTexture", null), texs_a, imgs_a, base_dir)
			if em_u != "":
				extra_slot["em"] = em_u
			if not extra_slot.is_empty():
				mat_extra_uris[mname] = extra_slot
	var nodes_v: Variant = j.get("nodes", [])
	if nodes_v is Array:
		for nd_raw: Variant in (nodes_v as Array):
			if not (nd_raw is Dictionary):
				continue
			var nd: Dictionary = nd_raw as Dictionary
			var nm: String = String(nd.get("name", ""))
			if nm == "":
				continue
			var ext_n: Variant = nd.get("extras", null)
			var scheduled: bool = false
			if ext_n is Dictionary:
				var ed: Dictionary = ext_n as Dictionary
				if ed.has("time_on") and ed.has("time_off"):
					node_scheds[nm] = Vector2i(int(ed["time_on"]), int(ed["time_off"]))
					scheduled = true
			if not scheduled:
				var fb: Variant = resolve_tobj_schedule_for_name(nm)
				if fb is Vector2i:
					node_scheds[nm] = fb as Vector2i
	return {"mat_uris": mat_uris, "mat_extra_uris": mat_extra_uris, "mat_extras": mat_extras, "node_scheds": node_scheds}


static func _append_gltf_clean(doc: GLTFDocument, abs_path: String, res_path: String, state: GLTFState) -> Dictionary:
	if res_path.to_lower().ends_with(".gltf"):
		var txt: String = FileAccess.get_file_as_string(abs_path)
		if txt != "":
			var parsed_j: Variant = JSON.parse_string(txt)
			if parsed_j is Dictionary:
				var j: Dictionary = parsed_j as Dictionary
				var imgs_v: Variant = j.get("images", [])
				var texs_v: Variant = j.get("textures", [])
				var mats_v: Variant = j.get("materials", [])
				var imgs_a: Array = imgs_v as Array if imgs_v is Array else []
				var texs_a: Array = texs_v as Array if texs_v is Array else []
				var mats_a: Array = mats_v as Array if mats_v is Array else []
				var has_ext_uri: bool = false
				var old_to_new_img: Dictionary = {}
				var new_images: Array = []
				for ii: int in range(imgs_a.size()):
					var im_raw: Variant = imgs_a[ii]
					if im_raw is Dictionary:
						var u_s: String = String((im_raw as Dictionary).get("uri", ""))
						if u_s != "" and not u_s.begins_with("data:"):
							has_ext_uri = true
							continue
					old_to_new_img[ii] = new_images.size()
					new_images.append(im_raw)
				if has_ext_uri:
					var old_to_new_tex: Dictionary = {}
					var new_textures: Array = []
					for ti: int in range(texs_a.size()):
						var tx_raw: Variant = texs_a[ti]
						if tx_raw is Dictionary:
							var src_i: int = int((tx_raw as Dictionary).get("source", -1))
							if old_to_new_img.has(src_i):
								var tx_copy: Dictionary = (tx_raw as Dictionary).duplicate()
								tx_copy["source"] = int(old_to_new_img[src_i])
								old_to_new_tex[ti] = new_textures.size()
								new_textures.append(tx_copy)
					var name_counts: Dictionary = {}
					for m_cnt_raw: Variant in mats_a:
						if m_cnt_raw is Dictionary:
							var nm_c: String = String((m_cnt_raw as Dictionary).get("name", ""))
							if nm_c != "":
								name_counts[nm_c] = int(name_counts.get(nm_c, 0)) + 1
					var base_dir: String = res_path.get_base_dir()
					var mat_uris: Dictionary = {}
					var mat_extra_uris: Dictionary = {}
					var mat_extras: Dictionary = {}
					var bv_mat_names: Dictionary = {}
					for mi_idx: int in range(mats_a.size()):
						var m_raw: Variant = mats_a[mi_idx]
						if not (m_raw is Dictionary):
							continue
						var md: Dictionary = m_raw as Dictionary
						var mname: String = String(md.get("name", ""))
						var ext_bc: String = ""
						var extra_slot: Dictionary = {}
						var has_ext_slot: bool = false
						var has_bv_slot: bool = false
						var pbr_v: Variant = md.get("pbrMetallicRoughness", null)
						if pbr_v is Dictionary:
							var pbrd: Dictionary = pbr_v as Dictionary
							for pk: String in ["baseColorTexture", "metallicRoughnessTexture"]:
								if pbrd.has(pk) and pbrd[pk] is Dictionary:
									var pslot: Dictionary = pbrd[pk] as Dictionary
									var old_ti: int = int(pslot.get("index", -1))
									if old_to_new_tex.has(old_ti):
										pslot["index"] = int(old_to_new_tex[old_ti])
										has_bv_slot = true
									else:
										var u_p: String = _resolve_tex_slot_uri(pslot, texs_a, imgs_a, base_dir)
										if u_p != "":
											has_ext_slot = true
											if pk == "baseColorTexture":
												ext_bc = u_p
											else:
												extra_slot["mr"] = u_p
										pbrd.erase(pk)
						for mk: String in ["normalTexture", "emissiveTexture", "occlusionTexture"]:
							if md.has(mk) and md[mk] is Dictionary:
								var mslot: Dictionary = md[mk] as Dictionary
								var old_ti_m: int = int(mslot.get("index", -1))
								if old_to_new_tex.has(old_ti_m):
									mslot["index"] = int(old_to_new_tex[old_ti_m])
									has_bv_slot = true
								else:
									var u_m: String = _resolve_tex_slot_uri(mslot, texs_a, imgs_a, base_dir)
									if u_m != "":
										has_ext_slot = true
										if mk == "normalTexture":
											extra_slot["n"] = u_m
										elif mk == "emissiveTexture":
											extra_slot["em"] = u_m
									md.erase(mk)
						if has_bv_slot and not has_ext_slot and mname != "":
							bv_mat_names[mname] = true
						var eff_name: String = mname
						if has_ext_slot and mname != "" and int(name_counts.get(mname, 0)) > 1:
							eff_name = "%s__vcext_%d" % [mname, mi_idx]
							md["name"] = eff_name
						if eff_name != "":
							var ext_d: Variant = md.get("extras", null)
							if ext_d is Dictionary:
								mat_extras[eff_name] = (ext_d as Dictionary).duplicate()
							if ext_bc != "":
								mat_uris[eff_name] = ext_bc
							if not extra_slot.is_empty():
								mat_extra_uris[eff_name] = extra_slot
					if new_images.is_empty() or new_textures.is_empty():
						j.erase("images")
						j.erase("textures")
						j.erase("samplers")
					else:
						j["images"] = new_images
						j["textures"] = new_textures
					var node_scheds: Dictionary = (_extract_gltf_meta_from_json({"nodes": j.get("nodes", [])}, res_path))["node_scheds"] as Dictionary
					var meta: Dictionary = {
						"mat_uris": mat_uris,
						"mat_extra_uris": mat_extra_uris,
						"mat_extras": mat_extras,
						"node_scheds": node_scheds,
						"bv_mat_names": bv_mat_names,
					}
					var buf: PackedByteArray = JSON.stringify(j).to_utf8_buffer()
					var bdir: String = abs_path.get_base_dir()
					if not bdir.ends_with("/"):
						bdir += "/"
					var err_b: Error = doc.append_from_buffer(buf, bdir, state)
					meta["ok"] = (err_b == OK)
					return meta
	var err_f: Error = doc.append_from_file(abs_path, state)
	var meta_f: Dictionary = _extract_gltf_meta_from_json(state.json, res_path) if (err_f == OK and state != null) else {}
	meta_f["ok"] = (err_f == OK)
	return meta_f


static func _extract_mat_uri_map(state: GLTFState, res_path: String) -> Dictionary:
	if state == null or state.json.is_empty():
		return {}
	return (_extract_gltf_meta_from_json(state.json, res_path))["mat_uris"] as Dictionary


static func _extract_mat_extras_map(state: GLTFState) -> Dictionary:
	if state == null or state.json.is_empty():
		return {}
	return (_extract_gltf_meta_from_json(state.json, ""))["mat_extras"] as Dictionary


static func _extract_node_schedules_map(state: GLTFState) -> Dictionary:
	if state == null or state.json.is_empty():
		return {}
	return (_extract_gltf_meta_from_json(state.json, ""))["node_scheds"] as Dictionary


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
	var meta: Dictionary = _append_gltf_clean(doc, abs_path, res_path, state)
	if not bool(meta.get("ok", false)):
		_missing_cache[res_path] = true
		return null

	var mat_uris: Dictionary = meta.get("mat_uris", {}) as Dictionary
	var mat_extra_uris: Dictionary = meta.get("mat_extra_uris", {}) as Dictionary
	var mat_extras: Dictionary = meta.get("mat_extras", {}) as Dictionary
	var node_scheds: Dictionary = meta.get("node_scheds", {}) as Dictionary
	var root: Node = doc.generate_scene(state)
	if root == null or not (root is Node3D):
		if root != null:
			root.queue_free()
		_missing_cache[res_path] = true
		return null

	var root3d := root as Node3D
	var timed_nodes: Array = []
	_fix_materials_recursive(root3d, not is_hlod and use_cache, not use_cache and not is_hlod, is_hlod, mat_uris, {}, {}, mat_extras, node_scheds, timed_nodes, mat_extra_uris)
	if not timed_nodes.is_empty():
		root3d.set_meta("timed_nodes", timed_nodes)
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


static func _preload_single_worker_img(res_p: String, is_normal: bool, images: Dictionary, missing: Array[String], known_paths: Dictionary) -> void:
	if res_p == "" or known_paths.has(res_p) or images.has(res_p):
		return
	var abs_p: String = ProjectSettings.globalize_path(res_p)
	if not FileAccess.file_exists(abs_p):
		known_paths[res_p] = true
		missing.append(res_p)
		return
	var img: Image = _load_image_safe(abs_p)
	if img != null:
		if img.get_width() >= 64 and img.get_height() >= 64 and not img.has_mipmaps():
			img.generate_mipmaps(is_normal)
		images[res_p] = img
	else:
		known_paths[res_p] = true
		missing.append(res_p)


static func _preload_normal_images_worker(mat_uris: Dictionary, known_paths: Dictionary = {}, mat_extras: Dictionary = {}, mat_extra_uris: Dictionary = {}) -> Dictionary:
	var images: Dictionary = {}
	var missing: Array[String] = []
	for mname: Variant in mat_uris.keys():
		var m_str: String = String(mname)
		var tex_res: String = String(mat_uris[mname])
		if tex_res != "":
			_preload_single_worker_img(tex_res, false, images, missing, known_paths)
			var ext_d: Dictionary = mat_extras.get(m_str, {}) as Dictionary
			if not bool(ext_d.get("flat_normal", false)):
				var stem: String = tex_res.get_file().get_basename()
				var n_res: String = "res://assets/vc/world/tex_n/" + stem + ".jpg"
				_preload_single_worker_img(n_res, true, images, missing, known_paths)
	for mname_e: Variant in mat_extra_uris.keys():
		var sl: Dictionary = mat_extra_uris[mname_e] as Dictionary
		if sl.has("n"):
			_preload_single_worker_img(String(sl["n"]), true, images, missing, known_paths)
		if sl.has("em"):
			_preload_single_worker_img(String(sl["em"]), false, images, missing, known_paths)
		if sl.has("mr"):
			_preload_single_worker_img(String(sl["mr"]), false, images, missing, known_paths)
	for mname2: Variant in mat_extras.keys():
		var ext2: Dictionary = mat_extras[mname2] as Dictionary
		var em_fn: String = String(ext2.get("emissive_tex", ""))
		if em_fn != "":
			_preload_single_worker_img("res://assets/vc/world/tex_e/" + em_fn, false, images, missing, known_paths)
	return {"images": images, "missing": missing}


static func _fetch_cached_or_preloaded_tex(res_p: String, is_normal: bool, preloaded_map: Dictionary) -> Texture2D:
	if res_p == "":
		return null
	if _tex_cache.has(res_p):
		return _tex_cache[res_p] as Texture2D
	if preloaded_map.has(res_p):
		var im: Image = preloaded_map[res_p] as Image
		if im != null:
			var tx: ImageTexture = ImageTexture.create_from_image(im)
			_tex_cache[res_p] = tx
			return tx
	return load_texture(res_p, is_normal)


static func _apply_world_pbr_detail(
	sm: StandardMaterial3D,
	mat_uris: Dictionary,
	is_hlod: bool,
	preloaded_normals: Dictionary = {},
	mat_extras: Dictionary = {},
	mat_extra_uris: Dictionary = {}
) -> Material:
	var mname: String = sm.resource_name
	var tex_res: String = String(mat_uris.get(mname, ""))
	if is_hlod:
		sm.vertex_color_use_as_albedo = true
		var atlas_tex: Texture2D = load_texture("res://assets/vc/world/hlod/hlod_atlas.jpg", false)
		if atlas_tex != null:
			sm.albedo_texture = atlas_tex
			sm.emission_texture = atlas_tex
			sm.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		sm.emission = Color(1.0, 0.78, 0.56)
		sm.emission_enabled = _s_night_factor > 0.04
		sm.emission_energy_multiplier = _s_night_factor * 0.28
		sm.roughness = 0.88
		if not _s_hlod_mats.has(sm):
			_s_hlod_mats.append(sm)
		return sm

	_ensure_world_shaders()
	var ext: Dictionary = mat_extras.get(mname, {}) as Dictionary
	var slot_u: Dictionary = mat_extra_uris.get(mname, {}) as Dictionary
	var has_embedded_tex: bool = (sm.albedo_texture != null or sm.normal_texture != null or sm.emission_texture != null or sm.roughness_texture != null or sm.metallic_texture != null)
	var d_tex: Texture2D = sm.albedo_texture
	if not has_embedded_tex and tex_res != "":
		d_tex = _fetch_cached_or_preloaded_tex(tex_res, false, preloaded_normals)
		if d_tex != null:
			sm.albedo_texture = d_tex

	var n_tex: Texture2D = sm.normal_texture
	if not has_embedded_tex:
		if slot_u.has("n"):
			n_tex = _fetch_cached_or_preloaded_tex(String(slot_u["n"]), true, preloaded_normals)
		if n_tex == null and tex_res != "" and not bool(ext.get("flat_normal", false)):
			var stem: String = tex_res.get_file().get_basename()
			n_tex = _fetch_cached_or_preloaded_tex("res://assets/vc/world/tex_n/" + stem + ".jpg", true, preloaded_normals)

	var em_tex: Texture2D = sm.emission_texture
	if not has_embedded_tex:
		if slot_u.has("em"):
			em_tex = _fetch_cached_or_preloaded_tex(String(slot_u["em"]), false, preloaded_normals)
		var em_fn: String = String(ext.get("emissive_tex", ""))
		if em_tex == null and em_fn != "":
			em_tex = _fetch_cached_or_preloaded_tex("res://assets/vc/world/tex_e/" + em_fn, false, preloaded_normals)

	var mr_tex: Texture2D = null
	if not has_embedded_tex and slot_u.has("mr"):
		mr_tex = _fetch_cached_or_preloaded_tex(String(slot_u["mr"]), false, preloaded_normals)
	if mr_tex != null:
		sm.roughness_texture = mr_tex
		sm.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		sm.metallic_texture = mr_tex
		sm.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE

	var surf_type: String = String(ext.get("surf_type", ""))
	# 1. 建筑玻璃立面与透视橱窗着色器（白昼高光反射玻璃 + 夜间室内灯光掩码）
	if (surf_type == "window" or surf_type == "window_see_through") and d_tex != null:
		var shm := ShaderMaterial.new()
		shm.resource_name = mname
		var is_see: bool = (surf_type == "window_see_through")
		shm.shader = _s_window_glass_shader if is_see else _s_window_shader
		shm.set_shader_parameter("tex_albedo", d_tex)
		shm.set_shader_parameter("base_tint", Vector3(sm.albedo_color.r, sm.albedo_color.g, sm.albedo_color.b))
		shm.set_shader_parameter("wall_roughness", clampf(sm.roughness, 0.58, 0.94))
		shm.set_shader_parameter("glass_spec", clampf(float(ext.get("glass_spec", 0.65)), 0.2, 0.96))
		var ic_v: Variant = ext.get("int_color", [0.86, 0.72, 0.50])
		if ic_v is Array and (ic_v as Array).size() >= 3:
			var ic_a: Array = ic_v as Array
			shm.set_shader_parameter("int_color", Vector3(float(ic_a[0]), float(ic_a[1]), float(ic_a[2])))
		shm.set_shader_parameter("int_bright", float(ext.get("int_bright", 1.35)))
		if em_tex != null:
			shm.set_shader_parameter("has_emissive", true)
			shm.set_shader_parameter("tex_emissive", em_tex)
		if not is_see and n_tex != null:
			shm.set_shader_parameter("has_normal", true)
			shm.set_shader_parameter("tex_normal", n_tex)
			shm.set_shader_parameter("normal_strength", float(ext.get("normal_scale", 0.56)))
		_register_night_shader_mat(shm)
		return shm

	# 2. 路面标线/车位线/导向箭头无闪烁贴花着色器
	if surf_type == "decal":
		var dmat := ShaderMaterial.new()
		dmat.resource_name = mname
		dmat.shader = _s_decal_shader
		dmat.render_priority = maxi(1, int(ext.get("decal_layer", 1)))
		dmat.set_shader_parameter("has_albedo", d_tex != null)
		if d_tex != null:
			dmat.set_shader_parameter("tex_albedo", d_tex)
		dmat.set_shader_parameter("base_color", Vector4(sm.albedo_color.r, sm.albedo_color.g, sm.albedo_color.b, sm.albedo_color.a))
		dmat.set_shader_parameter("roughness_val", clampf(sm.roughness, 0.55, 0.95))
		dmat.set_shader_parameter("specular_val", clampf(float(ext.get("specular", 0.14)), 0.04, 0.35))
		return dmat

	# 2.5 高架泳池、庭院喷泉与室内水池半透明动态波纹水面着色器
	var mname_low: String = mname.to_lower()
	if mname_low.contains("waterclear") or mname_low.contains("water_pool") or mname_low.contains("spad_water") or mname_low.contains("pool_water_base") or mname_low.contains("waterpattern02"):
		var wmat := ShaderMaterial.new()
		wmat.resource_name = mname
		wmat.shader = _s_pool_water_shader
		wmat.render_priority = 1
		wmat.set_shader_parameter("has_albedo", d_tex != null)
		if d_tex != null:
			wmat.set_shader_parameter("tex_albedo", d_tex)
		return wmat

	# 3. 含顶点色渐变光晕的霓虹灯牌与夜景灯光层着色器
	var use_vcol: bool = bool(ext.get("use_vertex_color", false))
	if use_vcol and surf_type in ["neon", "neon_night", "emissive"]:
		var nmat := ShaderMaterial.new()
		nmat.resource_name = mname
		nmat.shader = _s_neon_vcol_shader
		nmat.render_priority = 2
		nmat.set_shader_parameter("has_albedo", d_tex != null)
		if d_tex != null:
			nmat.set_shader_parameter("tex_albedo", d_tex)
		nmat.set_shader_parameter("base_color", Vector4(sm.albedo_color.r, sm.albedo_color.g, sm.albedo_color.b, sm.albedo_color.a))
		nmat.set_shader_parameter("emission_energy", maxf(0.55, minf(float(ext.get("emissive_energy", 1.15)), 1.05)))
		nmat.set_shader_parameter("night_only", 1.0 if surf_type == "neon_night" else 0.0)
		if surf_type == "neon_night":
			_register_night_shader_mat(nmat)
		return nmat

	if not use_vcol and surf_type == "neon_night" and sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
		var tmat := ShaderMaterial.new()
		tmat.resource_name = mname
		tmat.shader = _s_neon_tube_night_shader
		tmat.set_shader_parameter("has_albedo", d_tex != null)
		if d_tex != null:
			tmat.set_shader_parameter("tex_albedo", d_tex)
		var tc := Color(sm.emission.r, sm.emission.g, sm.emission.b)
		if tc.r + tc.g + tc.b < 0.03:
			tc = sm.albedo_color
		tmat.set_shader_parameter("tube_color", Vector3(tc.r, tc.g, tc.b))
		tmat.set_shader_parameter("emission_energy", maxf(0.42, minf(float(ext.get("emissive_energy", 0.75)), 0.78)))
		_register_night_shader_mat(tmat)
		return tmat

	sm.vertex_color_use_as_albedo = use_vcol
	if use_vcol:
		sm.vertex_color_is_srgb = true

	if n_tex != null and not bool(ext.get("unshaded_neon", false)):
		sm.normal_enabled = true
		sm.normal_texture = n_tex
		sm.normal_scale = float(ext.get("normal_scale", 0.58))

	var w_uv: float = float(ext.get("world_uv_scale", 0.0))
	if w_uv > 0.0:
		sm.uv1_triplanar = true
		sm.uv1_world_triplanar = true
		sm.uv1_triplanar_sharpness = 4.0
		sm.uv1_scale = Vector3(w_uv, w_uv, w_uv)

	var decal_layer: int = int(ext.get("decal_layer", 0))
	if decal_layer != 0:
		sm.render_priority = decal_layer

	if bool(ext.get("additive", false)):
		sm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	elif bool(ext.get("unshaded_neon", false)):
		sm.cull_mode = BaseMaterial3D.CULL_DISABLED

	var em_energy: float = float(ext.get("emissive_energy", 0.0))
	if em_energy > 0.0:
		sm.emission_enabled = true
		sm.emission_energy_multiplier = em_energy
		if em_tex != null:
			sm.emission_texture = em_tex
			sm.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		elif sm.albedo_texture != null:
			sm.emission_texture = sm.albedo_texture
			sm.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
			if not bool(ext.get("use_albedo_as_emission", false)):
				sm.emission_energy_multiplier = minf(em_energy, 0.85)
	else:
		sm.emission_enabled = false

	if ext.has("specular"):
		sm.metallic_specular = clampf(float(ext["specular"]), 0.0, 1.0)
	else:
		var low: String = (mname + "_" + tex_res.get_file()).to_lower()
		if (low.contains("glass") or low.contains("win")) and sm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			sm.roughness = 0.14
			sm.metallic_specular = 0.75
		elif low.contains("road") or low.contains("asph") or low.contains("tarmac") or low.contains("street") or low.contains("alley"):
			sm.roughness = 0.92
			sm.metallic_specular = 0.10
		elif low.contains("sand") or low.contains("beach") or low.contains("grass"):
			sm.roughness = 0.92
			sm.metallic_specular = 0.12
		else:
			sm.roughness = clampf(sm.roughness, 0.52, 0.92)
	return sm


static func _fix_materials_recursive(
	node: Node,
	disable_vertex_color: bool = true,
	is_world_chunk: bool = false,
	is_hlod: bool = false,
	mat_uris: Dictionary = {},
	preloaded_normals: Dictionary = {},
	visited_mats: Dictionary = {},
	mat_extras: Dictionary = {},
	node_scheds: Dictionary = {},
	timed_nodes_out: Array = [],
	mat_extra_uris: Dictionary = {}
) -> void:
	if node is Node3D:
		var nd_nm: String = String(node.name)
		if node_scheds.has(nd_nm):
			var sch: Vector2i = node_scheds[nd_nm] as Vector2i
			node.set_meta("time_on", sch.x)
			node.set_meta("time_off", sch.y)
			timed_nodes_out.append(node)
		else:
			var fb_sch: Variant = resolve_tobj_schedule_for_name(nd_nm)
			if fb_sch is Vector2i:
				var fbs: Vector2i = fb_sch as Vector2i
				node.set_meta("time_on", fbs.x)
				node.set_meta("time_off", fbs.y)
				timed_nodes_out.append(node)
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		var nm_low: String = mi.name.to_lower()
		var aabb_len: float = 0.0
		var world_aabb_sz := Vector3.ZERO
		var has_alpha_cutout: bool = false
		var all_no_shadow: bool = true
		var surf_cnt: int = 0
		if mi.mesh != null:
			var s_abs := Vector3(absf(mi.scale.x), absf(mi.scale.y), absf(mi.scale.z))
			world_aabb_sz = mi.mesh.get_aabb().size * s_abs
			aabb_len = world_aabb_sz.length()
			surf_cnt = mi.mesh.get_surface_count()
			for i: int in range(surf_cnt):
				var m: Material = mi.mesh.surface_get_material(i)
				if m is StandardMaterial3D:
					var sm := m as StandardMaterial3D
					var m_ext: Dictionary = mat_extras.get(sm.resource_name, {}) as Dictionary
					if not bool(m_ext.get("no_shadow", false)):
						all_no_shadow = false
					if sm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
						has_alpha_cutout = true
					var sm_id: int = sm.get_instance_id()
					if not visited_mats.has(sm_id):
						sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
						if disable_vertex_color:
							sm.vertex_color_use_as_albedo = false
						if sm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR or sm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA:
							sm.cull_mode = BaseMaterial3D.CULL_DISABLED
						var final_mat: Material = sm
						if is_world_chunk or is_hlod:
							final_mat = _apply_world_pbr_detail(sm, mat_uris, is_hlod, preloaded_normals, mat_extras, mat_extra_uris)
						visited_mats[sm_id] = final_mat
					var repl_mat: Material = visited_mats[sm_id] as Material
					if repl_mat != null and repl_mat != m:
						mi.mesh.surface_set_material(i, repl_mat)
				else:
					all_no_shadow = false
		var is_macos: bool = (OS.get_name() == "macOS")
		if is_hlod:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 3600.0 if is_macos else 3800.0
		elif is_world_chunk:
			var is_flat_ground: bool = (
				(world_aabb_sz.y <= 4.5 and maxf(world_aabb_sz.x, world_aabb_sz.z) >= 10.0)
				or nm_low.contains("road") or nm_low.contains("rd_") or nm_low.contains("alleyground") or nm_low.contains("beach") or nm_low.contains("sand")
			)
			var is_light_overlay: bool = nm_low.contains("nitelite") or nm_low.contains("neon") or (surf_cnt > 0 and all_no_shadow)
			if is_flat_ground:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.visibility_range_end = 780.0 if is_macos else 960.0
			elif is_light_overlay:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.visibility_range_end = 380.0 if is_macos else 520.0
			elif aabb_len < 4.2:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.visibility_range_end = 95.0 if is_macos else 120.0
			elif has_alpha_cutout or aabb_len < (12.0 if is_macos else 11.5):
				# Apple Silicon TBDR 优化：Mac 上小栅栏/灌木关闭 Alpha-Scissor 阴影保护 Early-Z；Windows 独显对主干乔木保留阴影并裁剪远距叶片阴影
				var shadow_min_len: float = 15.5 if is_macos else (11.5 if has_alpha_cutout else 8.5)
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if (aabb_len >= shadow_min_len and not all_no_shadow) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				if is_macos:
					mi.visibility_range_end = 165.0 if aabb_len < 9.0 else 280.0
				else:
					mi.visibility_range_end = 195.0 if aabb_len < 9.0 else 340.0
			elif aabb_len < 28.0:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if (surf_cnt > 0 and all_no_shadow) else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				mi.visibility_range_end = 560.0 if is_macos else 760.0
			else:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if (surf_cnt > 0 and all_no_shadow) else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				mi.visibility_range_end = 820.0 if is_macos else 1040.0
		else:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for c: Node in node.get_children():
		_fix_materials_recursive(c, disable_vertex_color, is_world_chunk, is_hlod, mat_uris, preloaded_normals, visited_mats, mat_extras, node_scheds, timed_nodes_out, mat_extra_uris)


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
	var meta: Dictionary = _append_gltf_clean(doc, abs_path, res_path, state)
	if not bool(meta.get("ok", false)):
		return {"missing_gltf": res_path}
	var mat_uris: Dictionary = meta.get("mat_uris", {}) as Dictionary
	var mat_extra_uris: Dictionary = meta.get("mat_extra_uris", {}) as Dictionary
	var mat_extras: Dictionary = meta.get("mat_extras", {}) as Dictionary
	var node_scheds: Dictionary = meta.get("node_scheds", {}) as Dictionary
	var norm_pack: Dictionary = _preload_normal_images_worker(mat_uris, known_paths.duplicate(), mat_extras, mat_extra_uris) if chunk_name != "" else {}
	var preloaded_normals: Dictionary = norm_pack.get("images", {}) as Dictionary
	var missing_normals: Array = norm_pack.get("missing", []) as Array
	var shapes: Array[ConcavePolygonShape3D] = []
	if chunk_name != "":
		shapes = build_spatial_collision_shapes(chunk_name)
	return {"doc": doc, "state": state, "shapes": shapes, "mat_uris": mat_uris, "mat_extra_uris": mat_extra_uris, "mat_extras": mat_extras, "node_scheds": node_scheds, "normals": preloaded_normals, "missing_normals": missing_normals}


static func parse_hlod_async(res_path: String) -> Dictionary:
	var abs_path: String = ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_path):
		return {"missing_gltf": res_path}
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var meta: Dictionary = _append_gltf_clean(doc, abs_path, res_path, state)
	if not bool(meta.get("ok", false)):
		return {"missing_gltf": res_path}
	var mat_uris: Dictionary = meta.get("mat_uris", {}) as Dictionary
	var mat_extra_uris: Dictionary = meta.get("mat_extra_uris", {}) as Dictionary
	var mat_extras: Dictionary = meta.get("mat_extras", {}) as Dictionary
	var node_scheds: Dictionary = meta.get("node_scheds", {}) as Dictionary
	return {"doc": doc, "state": state, "mat_uris": mat_uris, "mat_extra_uris": mat_extra_uris, "mat_extras": mat_extras, "node_scheds": node_scheds}


static func finalize_hlod_node(parsed: Dictionary) -> Node3D:
	if parsed.is_empty():
		return null
	if parsed.has("missing_gltf"):
		_missing_cache[String(parsed["missing_gltf"])] = true
		return null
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
	var mat_extra_uris: Dictionary = parsed.get("mat_extra_uris", {}) as Dictionary
	var mat_extras: Dictionary = parsed.get("mat_extras", {}) as Dictionary
	var node_scheds: Dictionary = parsed.get("node_scheds", {}) as Dictionary
	var timed_nodes: Array = []
	_fix_materials_recursive(root3d, false, false, true, mat_uris, {}, {}, mat_extras, node_scheds, timed_nodes, mat_extra_uris)
	if not timed_nodes.is_empty():
		root3d.set_meta("timed_nodes", timed_nodes)
	return root3d


static func discard_parsed_gltf(parsed: Dictionary) -> void:
	if parsed.has("doc") and parsed.has("state"):
		var doc: GLTFDocument = parsed.get("doc") as GLTFDocument
		var st: GLTFState = parsed.get("state") as GLTFState
		if doc != null and st != null:
			var tmp: Node = doc.generate_scene(st)
			if tmp != null:
				tmp.free()
	parsed.clear()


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
	var mat_extra_uris: Dictionary = parsed.get("mat_extra_uris", {}) as Dictionary
	var mat_extras: Dictionary = parsed.get("mat_extras", {}) as Dictionary
	var node_scheds: Dictionary = parsed.get("node_scheds", {}) as Dictionary
	var preloaded_normals: Dictionary = parsed.get("normals", {}) as Dictionary
	var timed_nodes: Array = []
	_fix_materials_recursive(root3d, not is_world_chunk, is_world_chunk, false, mat_uris, preloaded_normals, {}, mat_extras, node_scheds, timed_nodes, mat_extra_uris)
	if not timed_nodes.is_empty():
		root3d.set_meta("timed_nodes", timed_nodes)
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
	_s_night_mats.clear()
	_s_hlod_mats.clear()
	_s_window_shader = null
	_s_window_glass_shader = null
	_s_decal_shader = null
	_s_neon_vcol_shader = null
	_s_neon_tube_night_shader = null
	_s_corona_shader = null
	_s_pool_water_shader = null
	_s_shaders_ready = false

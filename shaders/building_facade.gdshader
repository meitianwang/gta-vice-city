shader_type spatial;
render_mode depth_draw_opaque, cull_back, specular_schlick_ggx;
// 1986 罪恶都市建筑立面着色器：真实 Ray-Box 视差室内映射 (Interior Mapping) + 实拍灰泥/混凝土 PBR 贴图 + 立体窗框凹陷法线 + 菲涅尔玻璃反射

uniform vec3 wall_color : source_color = vec3(0.84, 0.78, 0.72);
uniform vec3 glass_tint : source_color = vec3(0.08, 0.14, 0.22);
uniform vec3 neon_accent : source_color = vec3(1.0, 0.36, 0.68);
uniform float floor_height = 3.8;
uniform float bay_width = 3.0;
uniform float glass_ratio = 0.68;
uniform float lit_density = 0.56;
uniform float building_seed = 1.0;
uniform float night_factor : hint_range(0.0, 1.0) = 0.45;

uniform sampler2D wall_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_rough_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D interior_atlas : source_color, filter_linear_mipmap_anisotropic, repeat_disable;

varying vec3 v_world_pos;
varying vec3 v_world_nrm;
varying vec3 v_local_pos;
varying vec3 v_local_nrm;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

vec3 sample_interior_parallax(vec2 win_uv, vec3 view_dir_local, vec2 room_id, bool is_lobby) {
	vec3 ro = vec3(win_uv.x * 2.0 - 1.0, win_uv.y * 2.0 - 1.0, -1.0);
	vec3 rd = normalize(vec3(view_dir_local.x, view_dir_local.y, max(view_dir_local.z, 0.18)));

	vec3 inv_rd = 1.0 / (abs(rd) + vec3(0.0001)) * sign(rd + vec3(1e-5));
	vec3 t_max = (sign(rd) - ro) * inv_rd;
	float t_hit = min(min(t_max.x, t_max.y), t_max.z);
	vec3 hit = ro + rd * t_hit;

	float depth_01 = clamp((hit.z + 1.0) * 0.5, 0.0, 1.0);
	vec2 room_uv = hit.xy * mix(0.48, 0.34, depth_01) + vec2(0.5);
	room_uv = clamp(room_uv, vec2(0.02), vec2(0.98));

	float r_sel = hash21(room_id + vec2(7.3, 19.1));
	int cell_idx = is_lobby ? (hash21(room_id) < 0.5 ? 6 : 12) : int(floor(r_sel * 16.0)) % 16;
	vec2 cell_origin = vec2(float(cell_idx % 4), float(cell_idx / 4)) * 0.25;
	if (hash21(room_id + vec2(3.7, 1.9)) > 0.5) {
		room_uv.x = 1.0 - room_uv.x;
	}
	vec2 atlas_uv = cell_origin + vec2(room_uv.x, 1.0 - room_uv.y) * 0.25;
	vec3 col = texture(interior_atlas, atlas_uv).rgb;
	col *= mix(1.06, 0.68, depth_01);
	return col;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_local_pos = VERTEX;
	v_local_nrm = normalize(NORMAL);
}

void fragment() {
	vec3 wn = normalize(v_world_nrm);
	vec3 ln = normalize(v_local_nrm);

	if (abs(wn.y) > 0.58) {
		vec2 ruv = v_world_pos.xz * 0.14;
		vec3 roof_tex = texture(wall_albedo_tex, ruv).rgb;
		float roof_rgh = texture(wall_rough_tex, ruv).r;
		vec3 roof_n = texture(wall_normal_tex, ruv).rgb * 2.0 - 1.0;
		ALBEDO = mix(wall_color * 0.56, vec3(0.42, 0.43, 0.45), 0.55) * mix(0.78, 1.12, roof_tex.r);
		ROUGHNESS = clamp(0.76 + roof_rgh * 0.18, 0.62, 0.96);
		METALLIC = 0.04;
		NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(roof_n.x * 0.35, 1.0, roof_n.y * 0.35)), 0.0)).xyz);
	} else {
		vec3 up_v = vec3(0.0, 1.0, 0.0);
		vec3 tangent_v = normalize(cross(up_v, wn));
		float horiz_coord;
		if (abs(ln.x) > 0.92 || abs(ln.z) > 0.92) {
			horiz_coord = (abs(wn.x) > abs(wn.z)) ? v_world_pos.z : v_world_pos.x;
		} else {
			// 真实圆柱弧长展开并整除 bay_width：彻底消除 Art Deco 圆角酒店与圆柱摩天楼的竖纹拉伸！
			float r_loc = length(v_local_pos.xz);
			float circ = max(6.2831853 * r_loc, bay_width * 4.0);
			float bays = max(round(circ / bay_width), 4.0);
			float ang01 = atan(v_local_pos.x, v_local_pos.z) / 6.2831853 + 0.5;
			horiz_coord = ang01 * bays * bay_width;
		}

		float y = max(v_world_pos.y, 0.0);
		float floor_idx = floor(y / floor_height);
		float fy = fract(y / floor_height);
		float bay_idx = floor(horiz_coord / bay_width);
		float fx = fract(horiz_coord / bay_width);

		bool is_lobby = (y < 4.3 && y > 0.25);
		float win_half_w = clamp(glass_ratio * 0.48, 0.24, 0.44);
		float win_bot = is_lobby ? 0.08 : 0.17;
		float win_top = is_lobby ? 0.94 : clamp(0.17 + glass_ratio * 0.76, 0.56, 0.92);

		float dx_win = abs(fx - 0.5);
		bool in_window = is_lobby
			? (dx_win < 0.44 && y > 0.40 && y < 3.95)
			: (dx_win < win_half_w && fy > win_bot && fy < win_top);

		bool in_frame = !in_window && (
			(is_lobby && dx_win < 0.465 && y > 0.30 && y < 4.06) ||
			(!is_lobby && dx_win < (win_half_w + 0.032) && fy > (win_bot - 0.035) && fy < (win_top + 0.035))
		);

		vec2 wall_uv = vec2(horiz_coord * 0.18, y * 0.18);
		vec3 tex_alb = texture(wall_albedo_tex, wall_uv).rgb;
		float tex_rgh = texture(wall_rough_tex, wall_uv).r;
		vec3 tex_nrm = texture(wall_normal_tex, wall_uv).rgb * 2.0 - 1.0;

		if (in_window) {
			vec2 win_uv = is_lobby
				? vec2((fx - 0.06) / 0.88, clamp((y - 0.40) / 3.55, 0.0, 1.0))
				: vec2((fx - (0.5 - win_half_w)) / (2.0 * win_half_w), (fy - win_bot) / (win_top - win_bot));

			float mullion_v = smoothstep(0.025, 0.008, abs(win_uv.x - 0.5));
			float mullion_h = is_lobby ? 0.0 : smoothstep(0.022, 0.008, abs(win_uv.y - 0.36));
			float mullion = max(mullion_v, mullion_h) * 0.85;

			vec3 cam_world = (INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
			vec3 view_world = normalize(v_world_pos - cam_world);
			vec3 view_local = vec3(dot(view_world, tangent_v), view_world.y, dot(view_world, -wn));

			vec2 room_id = vec2(bay_idx + building_seed * 17.0, is_lobby ? 0.0 : floor_idx + building_seed * 31.0);
			float rnd = hash21(room_id);
			float room_lit_prob = mix(lit_density * 0.42, lit_density * 1.15, night_factor);
			bool is_lit = is_lobby || (rnd < room_lit_prob);

			vec3 room_col = sample_interior_parallax(win_uv, view_local, room_id, is_lobby);

			float ndotv = clamp(dot(wn, -view_world), 0.0, 1.0);
			float fresnel = pow(1.0 - ndotv, 3.2);

			float blind_drop = hash21(room_id + vec2(4.2, 8.9)) * 0.45;
			float blind_mask = (win_uv.y > (1.0 - blind_drop) && !is_lobby) ? 0.55 : 0.0;
			float blind_slat = mix(0.86, 1.0, step(0.35, fract(win_uv.y * 22.0)));
			room_col = mix(room_col, vec3(0.85, 0.82, 0.76) * blind_slat * (is_lit ? 0.85 : 0.35), blind_mask);

			float lit_strength = is_lit ? mix(0.52, 1.38, night_factor) : mix(0.24, 0.08, night_factor);
			if (is_lobby) {
				lit_strength = mix(0.85, 1.65, night_factor);
			}
			vec3 glass_base = mix(room_col * (is_lit ? 0.95 : 0.32), glass_tint, clamp(0.24 + fresnel * 0.58, 0.0, 0.82));

			ALBEDO = mix(glass_base, vec3(0.14, 0.16, 0.19), mullion);
			ROUGHNESS = mix(0.055, 0.42, mullion);
			METALLIC = mix(0.18 + fresnel * 0.65, 0.72, mullion);
			SPECULAR = mix(0.92, 0.55, mullion);
			EMISSION = is_lit ? (room_col * (1.0 - mullion) * lit_strength * mix(0.28, 0.92, night_factor)) : vec3(0.0);
		} else if (in_frame) {
			vec3 frame_col = mix(wall_color * 0.48, vec3(0.18, 0.20, 0.24), clamp(glass_ratio, 0.0, 1.0));
			float sill_boost = (fy <= win_bot && fy > win_bot - 0.036) ? 1.18 : 0.88;
			ALBEDO = frame_col * sill_boost;
			ROUGHNESS = 0.46;
			METALLIC = 0.38;
			EMISSION = vec3(0.0);
		} else {
			float floor_groove = smoothstep(0.0, 0.045, fy) * smoothstep(1.0, 0.955, fy);
			float ground_grime = smoothstep(0.0, 2.8, y);
			float grime_tint = mix(0.82, 1.0, ground_grime);
			vec3 textured_wall = wall_color * mix(vec3(0.86), tex_alb * 1.12, 0.62);
			ALBEDO = textured_wall * mix(0.76, 1.0, floor_groove) * grime_tint;
			ROUGHNESS = clamp(0.68 + (tex_rgh - 0.5) * 0.35, 0.42, 0.94);
			METALLIC = 0.05;
			EMISSION = vec3(0.0);

			vec3 world_bump = normalize(wn + tangent_v * (tex_nrm.x * 0.42) + up_v * (tex_nrm.y * 0.42));
			NORMAL = normalize((VIEW_MATRIX * vec4(world_bump, 0.0)).xyz);
		}
	}
}

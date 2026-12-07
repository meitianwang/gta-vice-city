shader_type spatial;
render_mode depth_draw_opaque, cull_back, specular_schlick_ggx;
// 1986 罪恶都市迈阿密实拍 PBR 风化沥青路面 + 轮胎碾压抛光辙印 + 热熔标线 + 积水水洼 SSR 倒影与雨滴涟漪

uniform vec3 asphalt_base : source_color = vec3(0.22, 0.225, 0.242);
uniform vec3 asphalt_worn : source_color = vec3(0.29, 0.295, 0.312);
uniform vec3 asphalt_rut  : source_color = vec3(0.145, 0.15, 0.165);
uniform vec3 lane_yellow  : source_color = vec3(0.92, 0.68, 0.14);
uniform vec3 lane_white   : source_color = vec3(0.90, 0.91, 0.92);
uniform int axis_mode = 0;
uniform float night_wetness : hint_range(0.0, 1.0) = 0.0;
uniform float rain_amount : hint_range(0.0, 1.0) = 0.0;

uniform sampler2D asphalt_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D asphalt_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D asphalt_rough_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_world_pos;
varying vec3 v_center_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float fbm_asphalt(vec2 p) {
	float v = 0.0;
	float amp = 0.5;
	mat2 rot = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));
	for (int i = 0; i < 4; i++) {
		v += amp * vnoise(p);
		p = rot * p * 2.07 + vec2(13.7, 29.3);
		amp *= 0.5;
	}
	return v;
}

vec2 raindrop_ripples(vec2 p, float t) {
	vec2 sum_n = vec2(0.0);
	for (int layer = 0; layer < 2; layer++) {
		vec2 uv = p * (layer == 0 ? 1.85 : 2.65) + vec2(float(layer) * 13.7, float(layer) * 7.3);
		vec2 cell = floor(uv);
		vec2 f = fract(uv) - 0.5;
		float rnd = hash21(cell);
		float life = fract(t * 1.45 + rnd);
		vec2 drop_off = vec2(hash21(cell + 3.1) - 0.5, hash21(cell + 8.7) - 0.5) * 0.42;
		vec2 d = f - drop_off;
		float r = length(d);
		float max_r = 0.36 * life;
		float ring = exp(-abs(r - max_r) * 34.0) * (1.0 - life) * smoothstep(0.01, 0.05, r);
		sum_n += (d / max(r, 0.001)) * sin((r - max_r) * 65.0) * ring;
	}
	return sum_n;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_center_pos = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
}

void fragment() {
	vec2 wp = v_world_pos.xz;
	vec2 uv_a = wp * 0.24;
	vec2 uv_b = mat2(vec2(0.866, 0.5), vec2(-0.5, 0.866)) * wp * 0.09 + vec2(0.37, 0.71);
	vec3 tex_alb = mix(texture(asphalt_albedo_tex, uv_a).rgb, texture(asphalt_albedo_tex, uv_b).rgb, 0.35);
	vec3 tex_nrm = texture(asphalt_normal_tex, uv_a).rgb * 2.0 - 1.0;
	float tex_rgh = texture(asphalt_rough_tex, uv_a).r;

	float macro_patch = fbm_asphalt(wp * 0.085);
	float mid_wear = fbm_asphalt(wp * 0.42 + vec2(41.2, 17.8));

	vec3 col = mix(asphalt_base, asphalt_worn, smoothstep(0.28, 0.76, macro_patch) * 0.56 + mid_wear * 0.20);
	col = mix(col, col * tex_alb * 2.05, 0.74);

	// 真实细腻微裂纹仅做轻微暗化，禁止压低粗糙度产生干地反光白圈
	float crack_field = abs(fbm_asphalt(wp * 0.65 + vec2(9.2, 5.4)) - 0.50);
	float tar_seam = (1.0 - smoothstep(0.002, 0.007, crack_field)) * smoothstep(0.58, 0.78, mid_wear);
	col = mix(col, vec3(0.085, 0.088, 0.098), tar_seam * 0.34);

	float rough = clamp(mix(0.78, 0.94, tex_rgh) - macro_patch * 0.06, 0.62, 0.96);
	float paint_mask = 0.0;
	vec3 paint_col = lane_white;
	float cat_eye = 0.0;

	if (axis_mode == 0 || axis_mode == 1) {
		float across = (axis_mode == 0) ? (v_world_pos.x - v_center_pos.x) : (v_world_pos.z - v_center_pos.z);
		float along = (axis_mode == 0) ? v_world_pos.z : v_world_pos.x;

		float d_lane = min(abs(abs(across) - 2.45), abs(abs(across) - 7.15));
		float wheel_track = exp(-pow((abs(d_lane - 0.78)) / 0.42, 2.0));
		col = mix(col, asphalt_rut, wheel_track * 0.30);
		rough = mix(rough, 0.64, wheel_track * 0.32);

		float gutter = smoothstep(8.9, 9.85, abs(across));
		col = mix(col, vec3(0.28, 0.275, 0.27), gutter * 0.44);
		rough = mix(rough, 0.74, gutter * 0.4);

		float yellow_line = 1.0 - smoothstep(0.065, 0.095, abs(abs(across) - 0.20));
		if (yellow_line > 0.01) {
			paint_mask = max(paint_mask, yellow_line);
			paint_col = lane_yellow;
		}
		float stud_along = abs(fract(along / 12.0 + 0.5) - 0.5) * 12.0;
		if (abs(across) < 0.08 && stud_along < 0.10) {
			col = vec3(1.0, 0.76, 0.18);
			rough = 0.16;
			cat_eye = 1.0;
		}

		float dash_cycle = fract(along / 9.0);
		float dash_on = smoothstep(0.0, 0.02, dash_cycle) * (1.0 - smoothstep(0.36, 0.38, dash_cycle));
		float white_dash = (1.0 - smoothstep(0.065, 0.095, abs(abs(across) - 4.80))) * dash_on;
		if (white_dash > 0.01) {
			paint_mask = max(paint_mask, white_dash);
			paint_col = lane_white;
		}

		float edge_line = 1.0 - smoothstep(0.065, 0.095, abs(abs(across) - 9.15));
		if (edge_line > 0.01) {
			paint_mask = max(paint_mask, edge_line * 0.88);
			paint_col = lane_white;
		}
	} else if (axis_mode == 2) {
		vec2 rel = v_world_pos.xz - v_center_pos.xz;
		float r_center = length(rel);
		if (r_center < 0.72) {
			float rim = smoothstep(0.58, 0.66, r_center);
			float waffle = step(0.45, fract(rel.x * 7.0)) * step(0.45, fract(rel.y * 7.0));
			col = mix(vec3(0.18, 0.17, 0.16) + waffle * 0.04, vec3(0.28, 0.27, 0.26), rim);
			rough = 0.42;
		} else {
			float turn_wear = exp(-pow((r_center - 5.2) / 2.4, 2.0));
			col = mix(col, asphalt_rut, turn_wear * 0.26);
			rough = mix(rough, 0.54, turn_wear * 0.35);
		}
	} else {
		float across = (axis_mode == 3 || axis_mode == 4) ? (v_world_pos.x - v_center_pos.x) : (v_world_pos.z - v_center_pos.z);
		float local_d = (axis_mode == 3 || axis_mode == 4) ? (v_world_pos.z - v_center_pos.z) : (v_world_pos.x - v_center_pos.x);
		float dir_out = (axis_mode == 4 || axis_mode == 6) ? local_d : -local_d;

		if (dir_out > -1.95 && dir_out < 0.95 && abs(across) < 8.95) {
			float bar_phase = abs(fract((across + 9.2) / 1.25) - 0.5);
			float zebra = 1.0 - smoothstep(0.22, 0.26, bar_phase);
			float end_fade = smoothstep(-1.95, -1.82, dir_out) * (1.0 - smoothstep(0.82, 0.95, dir_out));
			paint_mask = max(paint_mask, zebra * end_fade);
			paint_col = lane_white;
		}

		bool is_approach_half = (axis_mode == 3 && across < -0.28)
			|| (axis_mode == 4 && across > 0.28)
			|| (axis_mode == 5 && across > 0.28)
			|| (axis_mode == 6 && across < -0.28);
		if (is_approach_half && abs(across) < 9.10 && dir_out > 1.52 && dir_out < 2.08) {
			float stop_bar = smoothstep(1.52, 1.58, dir_out) * (1.0 - smoothstep(2.02, 2.08, dir_out));
			paint_mask = max(paint_mask, stop_bar);
			paint_col = lane_white;
		}

		if (dir_out > 1.15) {
			float yl = 1.0 - smoothstep(0.065, 0.095, abs(abs(across) - 0.20));
			if (yl > 0.01) {
				paint_mask = max(paint_mask, yl);
				paint_col = lane_yellow;
			}
		}
	}

	float paint_wear = clamp(0.74 + mid_wear * 0.26 - (1.0 - tex_alb.r) * 0.18, 0.52, 0.95);
	col = mix(col, paint_col, paint_mask * paint_wear);
	rough = mix(rough, 0.38, paint_mask * 0.85);

	float puddle_field = fbm_asphalt(wp * 0.092 + vec2(31.4, 8.6)) * 0.65 + fbm_asphalt(wp * 0.29 + vec2(4.1, 19.3)) * 0.35;
	float puddle_low = mix(0.46, 0.33, rain_amount);
	float puddle_high = mix(0.66, 0.54, rain_amount);
	float puddle_wet = smoothstep(0.28, 0.72, max(rain_amount, night_wetness));
	float puddle_mask = smoothstep(puddle_low, puddle_high, puddle_field) * puddle_wet;
	float damp_road = max(rain_amount, night_wetness * 0.65);

	col *= mix(1.0, 0.72, damp_road * (1.0 - paint_mask * 0.92));
	col *= mix(1.0, 0.86, puddle_mask * (1.0 - paint_mask));

	rough = mix(rough, mix(0.18, 0.28, mid_wear), damp_road * 0.86);
	rough = mix(rough, 0.04, puddle_mask * 0.96);

	float stone_amp = 0.52 * (1.0 - damp_road * 0.35) * (1.0 - puddle_mask * 0.94);
	float ripple_x = sin(wp.x * 9.5 + wp.y * 2.2 + TIME * 1.6) * 0.010 * puddle_mask;
	float ripple_z = cos(wp.y * 8.8 - wp.x * 1.9 - TIME * 1.3) * 0.010 * puddle_mask;
	if (rain_amount > 0.02) {
		vec2 drop_rip = raindrop_ripples(wp, TIME) * rain_amount * (0.045 + puddle_mask * 0.11);
		ripple_x += drop_rip.x;
		ripple_z += drop_rip.y;
	}
	vec3 world_n = normalize(vec3(tex_nrm.x * stone_amp + ripple_x, 1.0, tex_nrm.y * stone_amp + ripple_z));
	NORMAL = normalize((VIEW_MATRIX * vec4(world_n, 0.0)).xyz);

	ALBEDO = col;
	EMISSION = paint_col * (paint_mask * night_wetness * 0.06) + vec3(1.0, 0.82, 0.28) * (cat_eye * night_wetness * 0.60);
	ROUGHNESS = clamp(rough, 0.04, 0.92);
	METALLIC = mix(0.02, 0.18, puddle_mask * 0.85 + damp_road * 0.15);
	SPECULAR = mix(0.48, 0.95, damp_road);
}

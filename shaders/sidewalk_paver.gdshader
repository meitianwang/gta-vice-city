shader_type spatial;
render_mode depth_draw_opaque, cull_back, specular_schlick_ggx;
// 迈阿密实拍 PBR 混凝土石板人行道与海滨珊瑚石步道着色器（真实石材质感 + 砖缝法线 + 雨夜水洼倒影）

uniform vec3 tile_light : source_color = vec3(0.84, 0.81, 0.77);
uniform vec3 tile_alt   : source_color = vec3(0.76, 0.73, 0.70);
uniform vec3 grout_col  : source_color = vec3(0.42, 0.41, 0.39);
uniform float tile_size = 1.25;
uniform int style_mode = 0;
uniform float night_wetness : hint_range(0.0, 1.0) = 0.0;

uniform sampler2D paver_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D paver_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D paver_rough_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 41.85);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 wp = v_world_pos.xz;
	vec2 uv_pbr = wp * 0.34;
	vec3 tex_alb = texture(paver_albedo_tex, uv_pbr).rgb;
	vec3 tex_nrm = texture(paver_normal_tex, uv_pbr).rgb * 2.0 - 1.0;
	float tex_rgh = texture(paver_rough_tex, uv_pbr).r;

	vec2 scaled = wp / tile_size;
	if (style_mode == 1) {
		scaled.x += mod(floor(scaled.y), 2.0) * 0.5;
	}
	vec2 cell_id = floor(scaled);
	vec2 uv_cell = fract(scaled);
	vec2 fw = fwidth(scaled);
	float grout_fade = 1.0 - smoothstep(0.08, 0.38, max(fw.x, fw.y));

	float min_edge = min(min(uv_cell.x, 1.0 - uv_cell.x), min(uv_cell.y, 1.0 - uv_cell.y));
	float grout = (1.0 - smoothstep(0.012, 0.028, min_edge)) * grout_fade;

	float tile_rnd = hash21(cell_id);
	float macro_dirt = vnoise(wp * 0.14);

	vec3 tint_a = (style_mode == 1) ? vec3(0.92, 0.85, 0.76) : tile_light;
	vec3 tint_b = (style_mode == 1) ? vec3(0.84, 0.76, 0.68) : tile_alt;
	vec3 col = mix(tint_a, tint_b, tile_rnd * 0.65 + (1.0 - macro_dirt) * 0.35);
	col *= mix(vec3(0.75), tex_alb * 1.45, 0.72);
	col = mix(col, grout_col * 0.85, grout * 0.68);

	float nx = (smoothstep(0.0, 0.035, uv_cell.x) - smoothstep(0.965, 1.0, uv_cell.x)) * grout_fade;
	float nz = (smoothstep(0.0, 0.035, uv_cell.y) - smoothstep(0.965, 1.0, uv_cell.y)) * grout_fade;
	float puddle = smoothstep(0.54, 0.78, macro_dirt) * night_wetness;
	float n_scale = mix(0.46, 0.06, puddle);
	vec3 world_n = normalize(vec3(tex_nrm.x * n_scale - nx * 0.16, 1.0, tex_nrm.y * n_scale - nz * 0.16));
	NORMAL = normalize((VIEW_MATRIX * vec4(world_n, 0.0)).xyz);

	col *= mix(1.0, 0.80, night_wetness * 0.62);
	float rough_val = clamp(mix(0.66, 0.92, tex_rgh) + grout * 0.12 - macro_dirt * 0.08, 0.48, 0.95);
	rough_val = mix(rough_val, 0.24, night_wetness * 0.72);
	rough_val = mix(rough_val, 0.07, puddle * 0.88);

	ALBEDO = col;
	ROUGHNESS = rough_val;
	METALLIC = mix(0.02, 0.16, puddle);
	SPECULAR = mix(0.44, 0.88, night_wetness);
}

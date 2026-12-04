shader_type spatial;
render_mode depth_draw_opaque, cull_back, specular_schlick_ggx;
// 迈阿密黄金白沙滩实拍 PBR 沙粒着色器：实拍海岸沙法线凹凸 + 海风沙垄 + 阳光贝壳微闪 + 潮汐湿沙镜面反光与退潮泡沫

uniform vec3 dry_sand_light : source_color = vec3(0.96, 0.90, 0.78);
uniform vec3 dry_sand_warm  : source_color = vec3(0.88, 0.79, 0.65);
uniform vec3 wet_sand_dark  : source_color = vec3(0.52, 0.44, 0.34);
uniform vec3 dune_grass_col : source_color = vec3(0.32, 0.48, 0.26);

uniform sampler2D sand_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_rough_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_world_pos;

float hash21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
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

float fbm_sand(vec2 p) {
	const mat2 rot = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));
	float s = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		s += a * vnoise(p);
		p = rot * p * 2.07 + vec2(19.1, 7.7);
		a *= 0.5;
	}
	return s;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 wp = v_world_pos.xz;
	vec2 uv1 = wp * 0.22;
	vec2 uv2 = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * wp * 0.08 + vec2(0.4, 0.2);

	vec3 tex_alb = mix(texture(sand_albedo_tex, uv1).rgb, texture(sand_albedo_tex, uv2).rgb, 0.35);
	vec3 tex_nrm = texture(sand_normal_tex, uv1).rgb * 2.0 - 1.0;
	float tex_rgh = texture(sand_rough_tex, uv1).r;

	float macro = fbm_sand(wp * 0.065);
	float mid = fbm_sand(wp * 0.34 + vec2(12.4, 33.1));

	vec2 sp_uv = mat2(vec2(0.78, -0.62), vec2(0.62, 0.78)) * wp * 48.0;
	float sun_sparkle = smoothstep(0.87, 0.96, vnoise(sp_uv)) * smoothstep(0.75, 0.92, vnoise(sp_uv * 1.7 + 9.1));

	vec3 sand_col = mix(dry_sand_warm, dry_sand_light, smoothstep(0.22, 0.78, macro * 0.55 + mid * 0.45));
	sand_col *= mix(vec3(0.78), tex_alb * 1.48, 0.70);

	float grass_zone = (1.0 - smoothstep(330.5, 337.5, v_world_pos.x)) * smoothstep(0.56, 0.78, fbm_sand(wp * 0.30));
	sand_col = mix(sand_col, dune_grass_col, grass_zone * 0.75);

	float tide_wave = sin(v_world_pos.z * 0.11 + TIME * 0.85) * 1.6 + sin(v_world_pos.z * 0.27 - TIME * 1.35) * 0.85;
	float shoreline_x = 397.2 + tide_wave;
	float damp_band = smoothstep(shoreline_x - 9.5, shoreline_x - 2.5, v_world_pos.x);
	float wetness = smoothstep(shoreline_x - 3.8, shoreline_x + 1.5, v_world_pos.x);

	sand_col = mix(sand_col, mix(dry_sand_warm, wet_sand_dark, 0.48), damp_band * 0.65);
	sand_col = mix(sand_col, wet_sand_dark, wetness * 0.90);

	float high_tide_lace = exp(-pow((v_world_pos.x - (shoreline_x - 4.2)) / 0.35, 2.0)) * smoothstep(0.35, 0.75, fbm_sand(wp * 2.4));
	float foam_edge = exp(-pow((v_world_pos.x - (shoreline_x + 0.5)) / 0.75, 2.0)) * (0.48 + 0.52 * fbm_sand(wp * 2.1 + vec2(TIME * 0.3, 0.0)));
	float total_foam = clamp(foam_edge * 0.76 + high_tide_lace * 0.38, 0.0, 0.82);
	sand_col = mix(sand_col, vec3(0.96, 0.98, 1.0), total_foam);

	float rough = mix(clamp(0.78 + tex_rgh * 0.18 - sun_sparkle * 0.44, 0.45, 0.96), 0.44, damp_band * 0.6);
	rough = mix(rough, 0.08, wetness * 0.94);
	rough = mix(rough, 0.36, total_foam);

	float n_amp = 0.55 * (1.0 - wetness * 0.88);
	vec3 world_n = normalize(vec3(tex_nrm.x * n_amp, 1.0, tex_nrm.y * n_amp));
	NORMAL = normalize((VIEW_MATRIX * vec4(world_n, 0.0)).xyz);

	ALBEDO = sand_col + vec3(sun_sparkle * 0.09);
	ROUGHNESS = clamp(rough, 0.08, 0.96);
	METALLIC = wetness * 0.08;
	SPECULAR = mix(0.38, 0.92, wetness);
}

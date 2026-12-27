shader_type spatial;
render_mode blend_mix, depth_prepass_alpha, cull_back, specular_schlick_ggx;
// 1986 罪恶都市大西洋与罪恶海湾写实水体着色器：双层反向滚动海浪法线贴图 + 物理菲涅尔天空反射 + 浅滩绿松石到深海蓝过渡 + 动态白浪泡沫

uniform vec3 shallow_color : source_color = vec3(0.05, 0.62, 0.66);
uniform vec3 lagoon_color : source_color = vec3(0.02, 0.36, 0.52);
uniform vec3 deep_color : source_color = vec3(0.015, 0.14, 0.32);
uniform vec3 sunset_glint : source_color = vec3(1.0, 0.76, 0.52);
uniform float wave_speed = 1.25;
uniform float wave_height = 0.24;

uniform sampler2D water_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D water_detail_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_detail_tex = false;

varying float v_wave;
varying vec3 v_world_pos;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float w1 = sin(wp.x * 0.20 + wp.z * 0.13 + TIME * wave_speed) * 0.55;
	float w2 = sin(wp.x * -0.31 + wp.z * 0.26 + TIME * wave_speed * 1.42) * 0.34;
	float w3 = cos(wp.x * 0.48 + wp.z * -0.37 + TIME * wave_speed * 1.85) * 0.18;
	v_wave = w1 + w2 + w3;
	VERTEX.y += v_wave * wave_height;
	v_world_pos = wp;
}

void fragment() {
	vec2 wp = v_world_pos.xz;
	// 三层旋转多尺度无接缝各向同性海浪法线（彻底消除条纹感，呈现真实佛罗里达大西洋波光）
	mat2 rot1 = mat2(vec2(0.84, -0.54), vec2(0.54, 0.84));
	mat2 rot2 = mat2(vec2(0.42, 0.91), vec2(-0.91, 0.42));
	vec2 uv1 = wp * 0.024 + vec2(TIME * 0.016, TIME * 0.011);
	vec2 uv2 = (rot1 * wp) * 0.056 + vec2(-TIME * 0.014, TIME * 0.019);
	vec2 uv3 = (rot2 * wp) * 0.145 + vec2(TIME * 0.024, -TIME * 0.020);

	vec3 n1 = texture(water_normal_tex, uv1).rgb * 2.0 - 1.0;
	vec3 n2 = texture(water_normal_tex, uv2).rgb * 2.0 - 1.0;
	vec3 n3 = texture(water_normal_tex, uv3).rgb * 2.0 - 1.0;
	vec3 wave_n = normalize(vec3(
		(n1.x * 0.46 + n2.x * 0.36 + n3.x * 0.24) * 0.48,
		1.0,
		(n1.y * 0.46 + n2.y * 0.36 + n3.y * 0.24) * 0.48
	));
	NORMAL = normalize((VIEW_MATRIX * vec4(wave_n, 0.0)).xyz);

	vec3 water_col = lagoon_color;
	float surf_foam = 0.0;
	if (v_world_pos.x > 340.0) {
		float ocean_depth = clamp((v_world_pos.x - 402.0) / 145.0, 0.0, 1.0);
		water_col = mix(shallow_color, deep_color, smoothstep(0.0, 1.0, ocean_depth));
		float near_beach = 1.0 - smoothstep(0.0, 26.0, abs(v_world_pos.x - 406.0));
		float wave_band = sin(v_world_pos.x * 0.58 - TIME * 2.4 + n1.x * 3.5);
		surf_foam = smoothstep(0.42, 0.88, wave_band) * near_beach;
	} else {
		float edge_shallows = max(
			1.0 - smoothstep(0.0, 32.0, abs(v_world_pos.x - 146.0)),
			1.0 - smoothstep(0.0, 32.0, abs(v_world_pos.x - (-116.0)))
		);
		float star_shallows = (1.0 - smoothstep(55.0, 92.0, abs(v_world_pos.x - 10.0))) * (1.0 - smoothstep(105.0, 145.0, abs(v_world_pos.z)));
		water_col = mix(mix(lagoon_color, deep_color, 0.42), shallow_color, clamp(max(edge_shallows, star_shallows) * 0.72, 0.0, 0.75));
	}

	// 物理菲涅尔效应：近看清澈透水底，远看如镜面映照真实 HDRI 日落/天空与摩天楼群！
	vec3 cam_world = (INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 view_dir = normalize(cam_world - v_world_pos);
	float fresnel = pow(1.0 - clamp(dot(wave_n, view_dir), 0.0, 1.0), 4.0);

	float crest = smoothstep(0.55, 1.05, v_wave + (n1.x + n2.y) * 0.35);
	float detail_luma = 0.0;
	if (has_detail_tex) {
		vec3 det_a = texture(water_detail_tex, wp * 0.042 + vec2(TIME * 0.012, -TIME * 0.009)).rgb;
		vec3 det_b = texture(water_detail_tex, (rot1 * wp) * 0.088 + vec2(-TIME * 0.015, TIME * 0.011)).rgb;
		detail_luma = clamp(dot(mix(det_a, det_b, 0.5), vec3(0.3333)) - 0.38, -0.18, 0.32);
	}
	float whitecap = clamp(surf_foam * 0.82 + crest * 0.14 + max(detail_luma * 0.35, 0.0), 0.0, 0.90);
	water_col = mix(water_col * (1.0 + detail_luma * 0.28), vec3(0.92, 0.96, 0.98), whitecap);

	ALBEDO = water_col;
	ALPHA = clamp(mix(0.76, 0.96, max(fresnel * 0.85, whitecap)), 0.72, 0.98);
	ROUGHNESS = mix(0.035, 0.32, whitecap);
	METALLIC = mix(0.06 + fresnel * 0.42, 0.02, whitecap);
	SPECULAR = 0.96;
	EMISSION = sunset_glint * crest * fresnel * 0.08;
}

extends Node3D
class_name CityBuilder
## 《侠盗猎车手：罪恶都市 (1986)》完整三岛+机场开放世界生成器
## 东岛 (Vice City Beach)：Ocean Beach (海景酒店/灯塔/钢管舞俱乐部/科尔特斯码头)、Washington Beach (肯律师事务所/VCPD警局/工地)、Vice Point (北点购物中心/马里布夜总会)
## 中湾 (Vice Bay)：Starfish Island (迪亚兹豪宅/维尔切蒂庄园)、Leaf Links (绿叶高尔夫球场)、Prawn Island (虾岛电影制片厂) + 三座跨海大桥
## 西岸 (Vice City Mainland)：Downtown (海曼体育场/VCN大楼)、Little Haiti (印钞厂/考夫曼出租车行)、Little Havana (阳光车行/罗宾娜咖啡馆/樱桃冰淇淋厂/大腐败银行)、Viceport (造船厂/深水港) + Escobar 国际机场与巴克斯特空军基地

const ROAD_WIDTH: float = 20.0
const JUNCTION_HALF: float = 14.8
const BreakablePropScript = preload("res://scripts/world/breakable_prop.gd")
const PayNSprayScript = preload("res://scripts/world/pay_n_spray_garage.gd")
const InteriorBuildingScript = preload("res://scripts/world/interior_building.gd")

var _mat_cache: Dictionary = {}
var _facade_shader: Shader = null
var _sidewalk_mat: ShaderMaterial = null
var _curb_mat: StandardMaterial3D = null
var _palm_trunk_mat: StandardMaterial3D = null
var _palm_leaf_mat: StandardMaterial3D = null
var _curbed_frond_mesh: ArrayMesh = null
var _boat_hull_mesh: ArrayMesh = null
var _signal_groups: Array[Dictionary] = []
var _sig_meshes: Dictionary = {}
var _road_mats: Array[ShaderMaterial] = []
var _paver_mats: Array[ShaderMaterial] = []
var _facade_mats: Array[ShaderMaterial] = []
var _sign_mats: Array[Dictionary] = []
var _night_lights: Array[Dictionary] = []
var _applied_wetness: float = -1.0
var _applied_rain: float = -1.0
var _applied_night: float = -1.0
var _sig_tick: float = 0.0
var _light_cull_tick: float = 0.0


func _ready() -> void:
	GameState.city_root = self
	GameState.road_segments.clear()
	GameState.building_footprints.clear()
	GameState.shop_markers.clear()
	GameState.helipad_markers.clear()
	GameState.stunt_ramps.clear()
	GameState.interior_buildings.clear()

	# 优先加载完整 1:1 罪恶都市 22 大实景街区流式世界
	if FileAccess.file_exists(ProjectSettings.globalize_path(ViceCityWorld.MANIFEST_PATH)):
		var vc_world := ViceCityWorld.new()
		vc_world.name = "RealViceCityWorld"
		add_child(vc_world)
		return

	_init_shared_resources()
	_build_islands_bay_and_ocean()
	_build_causeway_bridges()
	_build_road_network()
	_build_ocean_drive_and_beach_condos()
	_build_star_island_villas()
	_build_leaf_links_and_prawn_island()
	_build_downtown_and_midtown()
	_build_vice_port_and_cargo_ship()
	_build_escobar_airport_and_fort_baxter()
	_build_walk_in_interiors()
	_build_marina_docks_and_helipads()
	_build_stunt_ramps()
	_build_perimeter_guardrails()
	_build_realistic_street_dressing()
	_build_vice_city_street_props()
	_update_traffic_signal_materials()
	_update_night_surface_and_lights(true)


func _process(delta: float) -> void:
	_sig_tick += delta
	if _sig_tick >= 0.25:
		_sig_tick = 0.0
		_update_traffic_signal_materials()
	_light_cull_tick += delta
	var do_light_cull: bool = _light_cull_tick >= 0.25
	if do_light_cull:
		_light_cull_tick = 0.0
	_update_night_surface_and_lights(false, do_light_cull)


func _update_night_surface_and_lights(force_apply: bool, update_light_cull: bool = true) -> void:
	var nf: float = GameState.night_factor
	var wet: float = GameState.road_wetness
	var rain_amt: float = GameState.rain_intensity
	var surfaces_dirty: bool = force_apply or absf(wet - _applied_wetness) >= 0.008 or absf(rain_amt - _applied_rain) >= 0.008 or absf(nf - _applied_night) >= 0.01
	if not surfaces_dirty and not update_light_cull:
		return
	if surfaces_dirty:
		_applied_wetness = wet
		_applied_rain = rain_amt
		_applied_night = nf
		for rm: ShaderMaterial in _road_mats:
			if rm != null:
				rm.set_shader_parameter("night_wetness", wet)
				rm.set_shader_parameter("rain_amount", rain_amt)
		for pm: ShaderMaterial in _paver_mats:
			if pm != null:
				pm.set_shader_parameter("night_wetness", wet)
		for fm: ShaderMaterial in _facade_mats:
			if fm != null:
				fm.set_shader_parameter("night_factor", clampf(nf + rain_amt * 0.24, 0.0, 1.0))
		for sm_entry: Dictionary in _sign_mats:
			var smat: StandardMaterial3D = sm_entry["mat"] as StandardMaterial3D
			if smat != null:
				var e_val: float = lerpf(float(sm_entry["day_e"]), float(sm_entry["night_e"]), clampf(nf + rain_amt * 0.35, 0.0, 1.0))
				smat.emission_enabled = e_val > 0.02
				smat.emission_energy_multiplier = e_val
	var glow_level: float = maxf(nf, rain_amt * 0.72)
	var lights_on: bool = glow_level > 0.14
	var has_p: bool = GameState.player != null and is_instance_valid(GameState.player)
	var p_pos: Vector3 = GameState.player.global_position if has_p else Vector3(266.0, 0.0, 16.0)
	var max_light_d2: float = 105.0 * 105.0
	for i: int in range(_night_lights.size() - 1, -1, -1):
		var entry: Dictionary = _night_lights[i]
		var raw_light: Variant = entry.get("light")
		if raw_light == null or not is_instance_valid(raw_light):
			_night_lights.remove_at(i)
			continue
		var l: OmniLight3D = raw_light as OmniLight3D
		if l == null:
			_night_lights.remove_at(i)
			continue
		var prop_owner: Node = l.get_parent()
		if prop_owner != null and "is_broken" in prop_owner and bool(prop_owner.get("is_broken")):
			l.visible = false
			continue
		if not lights_on:
			l.visible = false
			continue
		var lpos: Vector3 = l.global_position
		var dx: float = lpos.x - p_pos.x
		var dz: float = lpos.z - p_pos.z
		var near_p: bool = (dx * dx + dz * dz) <= max_light_d2
		l.visible = near_p
		if near_p:
			l.light_energy = float(entry["energy"]) * glow_level


func _bind_paver_textures(sm: ShaderMaterial) -> void:
	var alb := AssetLibrary.tex_pbr("concrete_pavers_02", "diff")
	var nor := AssetLibrary.tex_pbr("concrete_pavers_02", "nor_gl")
	var rgh := AssetLibrary.tex_pbr("concrete_pavers_02", "rough")
	if alb != null:
		sm.set_shader_parameter("paver_albedo_tex", alb)
	if nor != null:
		sm.set_shader_parameter("paver_normal_tex", nor)
	if rgh != null:
		sm.set_shader_parameter("paver_rough_tex", rgh)


func _bind_road_textures(sm: ShaderMaterial) -> void:
	var alb := AssetLibrary.tex_pbr("asphalt_02", "diff")
	var nor := AssetLibrary.tex_pbr("asphalt_02", "nor_gl")
	var rgh := AssetLibrary.tex_pbr("asphalt_02", "rough")
	if alb != null:
		sm.set_shader_parameter("asphalt_albedo_tex", alb)
	if nor != null:
		sm.set_shader_parameter("asphalt_normal_tex", nor)
	if rgh != null:
		sm.set_shader_parameter("asphalt_rough_tex", rgh)


func _init_shared_resources() -> void:
	_facade_shader = load("res://shaders/building_facade.gdshader")
	var paver_shader: Shader = load("res://shaders/sidewalk_paver.gdshader")
	_sidewalk_mat = ShaderMaterial.new()
	_sidewalk_mat.shader = paver_shader
	_sidewalk_mat.set_shader_parameter("style_mode", 0)
	_sidewalk_mat.set_shader_parameter("tile_size", 1.25)
	_bind_paver_textures(_sidewalk_mat)
	_paver_mats.append(_sidewalk_mat)
	_curb_mat = AssetLibrary.make_pbr_mat("brushed_concrete", Color(0.76, 0.75, 0.73), Vector3(0.4, 0.4, 0.4), 0.78, 0.02, 0.85, true)

	_palm_trunk_mat = AssetLibrary.make_pbr_mat("bark_brown_02", Color(0.76, 0.68, 0.58), Vector3(1.0, 2.0, 1.0), 0.90, 0.0, 1.1, false)
	_palm_leaf_mat = _make_mat(Color(0.13, 0.58, 0.27), 0.55, 0.02)
	_palm_leaf_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_curbed_frond_mesh = _create_curved_frond_mesh()
	_boat_hull_mesh = _create_yacht_hull_mesh()
	_init_traffic_signal_resources()


func _make_mat(albedo: Color, rough: float = 0.65, metal: float = 0.05, emission: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	var key: String = "%s_%.2f_%.2f_%s_%.2f" % [albedo.to_html(), rough, metal, emission.to_html(), emission_energy]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = albedo
	m.roughness = rough
	m.metallic = metal
	if emission_energy > 0.0:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = emission_energy
	_mat_cache[key] = m
	return m


func _make_facade_mat(wall_col: Color, glass_tint: Color, neon_col: Color, glass_ratio: float, lit_density: float, seed_val: float) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = _facade_shader
	sm.set_shader_parameter("wall_color", wall_col)
	sm.set_shader_parameter("glass_tint", glass_tint)
	sm.set_shader_parameter("neon_accent", neon_col)
	sm.set_shader_parameter("glass_ratio", glass_ratio)
	sm.set_shader_parameter("lit_density", lit_density)
	sm.set_shader_parameter("building_seed", seed_val)
	sm.set_shader_parameter("night_factor", GameState.night_factor)
	var wall_set: String = "white_stucco_02" if glass_ratio < 0.65 else "brushed_concrete"
	var w_alb := AssetLibrary.tex_pbr(wall_set, "diff")
	var w_nor := AssetLibrary.tex_pbr(wall_set, "nor_gl")
	var w_rgh := AssetLibrary.tex_pbr(wall_set, "rough")
	if w_alb != null:
		sm.set_shader_parameter("wall_albedo_tex", w_alb)
	if w_nor != null:
		sm.set_shader_parameter("wall_normal_tex", w_nor)
	if w_rgh != null:
		sm.set_shader_parameter("wall_rough_tex", w_rgh)
	var int_atlas := AssetLibrary.get_tex("res://assets/textures/custom/interior_atlas.png")
	if int_atlas != null:
		sm.set_shader_parameter("interior_atlas", int_atlas)
	_facade_mats.append(sm)
	return sm


func _build_islands_bay_and_ocean() -> void:
	var env_root := Node3D.new()
	env_root.name = "IslandsBayAndOcean"
	add_child(env_root)

	var land_body := StaticBody3D.new()
	land_body.name = "CityLandStatic"
	land_body.collision_layer = 1
	env_root.add_child(land_body)

	var turf_mat: Material = _sidewalk_mat
	var promenade_mat := ShaderMaterial.new()
	promenade_mat.shader = load("res://shaders/sidewalk_paver.gdshader")
	promenade_mat.set_shader_parameter("style_mode", 1)
	promenade_mat.set_shader_parameter("tile_size", 1.15)
	_bind_paver_textures(promenade_mat)
	_paver_mats.append(promenade_mat)

	var sand_mat := ShaderMaterial.new()
	sand_mat.shader = load("res://shaders/beach_sand.gdshader")
	var s_alb := AssetLibrary.tex_pbr("coast_sand_01", "diff")
	var s_nor := AssetLibrary.tex_pbr("coast_sand_01", "nor_gl")
	var s_rgh := AssetLibrary.tex_pbr("coast_sand_01", "rough")
	if s_alb != null:
		sand_mat.set_shader_parameter("sand_albedo_tex", s_alb)
	if s_nor != null:
		sand_mat.set_shader_parameter("sand_normal_tex", s_nor)
	if s_rgh != null:
		sand_mat.set_shader_parameter("sand_rough_tex", s_rgh)
	var seawall_mat := AssetLibrary.make_pbr_mat("brushed_concrete", Color(0.76, 0.78, 0.80), Vector3(0.22, 0.22, 0.22), 0.80, 0.04, 0.9, true)

	# 1. 西岸主大陆基岩层 (X: -600 .. -120, Z: -520 .. +520)
	_add_static_box(land_body, Vector3(-360.0, -10.0, 0.0), Vector3(480.0, 20.0, 1040.0), turf_mat)
	_add_mesh_box(land_body, Vector3(-123.0, 0.12, 0.0), Vector3(6.0, 0.30, 1040.0), seawall_mat)

	# 2. 中湾三座经典岛屿：海星岛 (Starfish Island)、绿叶高尔夫球场 (Leaf Links)、虾岛 (Prawn Island)
	var star_grass := AssetLibrary.make_pbr_mat("coast_sand_01", Color(0.22, 0.48, 0.22), Vector3(0.18, 0.18, 0.18), 0.90, 0.0, 0.65, true)
	var golf_turf := AssetLibrary.make_pbr_mat("coast_sand_01", Color(0.18, 0.54, 0.22), Vector3(0.20, 0.20, 0.20), 0.88, 0.0, 0.65, true)
	# 海星岛：下沉护岸石基 (顶面 y=-0.02 绝不遮挡草坪!) + 满铺热带翡翠草坪
	_add_static_box(land_body, Vector3(10.0, -10.0, 0.0), Vector3(130.0, 20.0, 230.0), star_grass)
	var sf_wall := _add_mesh_box(land_body, Vector3(10.0, -0.26, 0.0), Vector3(133.2, 0.46, 233.2), seawall_mat)
	sf_wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Leaf Links 绿叶高尔夫球场岛 (X: +26 .. +118, Z: -224 .. -132) + 连接东岛球车桥
	_add_static_box(land_body, Vector3(72.0, -10.0, -178.0), Vector3(92.0, 20.0, 92.0), golf_turf)
	var ll_wall := _add_mesh_box(land_body, Vector3(72.0, -0.26, -178.0), Vector3(94.8, 0.46, 94.8), seawall_mat)
	ll_wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_static_box(land_body, Vector3(135.0, -0.05, -175.0), Vector3(40.0, 0.44, 14.0), seawall_mat)
	# Prawn Island 虾岛 (X: -48 .. +68, Z: -364 .. -244)
	_add_static_box(land_body, Vector3(10.0, -10.0, -304.0), Vector3(116.0, 20.0, 120.0), turf_mat)
	var pr_wall := _add_mesh_box(land_body, Vector3(10.0, -0.26, -304.0), Vector3(118.8, 0.46, 122.8), seawall_mat)
	pr_wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# 3. 东岸海滨长岛 (Ocean Beach Barrier Island, X: +150 .. +330, Z: -520 .. +520)
	_add_static_box(land_body, Vector3(240.0, -10.0, 0.0), Vector3(180.0, 20.0, 1040.0), turf_mat)
	_add_mesh_box(land_body, Vector3(153.0, 0.12, 0.0), Vector3(6.0, 0.30, 1040.0), seawall_mat)
	# 海滨棕榈散步长廊 (X: +314 .. +330)
	_add_static_box(land_body, Vector3(322.0, 0.06, 0.0), Vector3(16.0, 0.14, 1020.0), promenade_mat)

	# 4. 一公里黄金干白沙滩 (X: +330 .. +400) + 自然入海缓坡浅滩 (X: +398 .. +452，水深从 0m 渐变至 4.3m)
	_add_static_box(land_body, Vector3(365.0, -9.98, 0.0), Vector3(70.0, 20.0, 1040.0), sand_mat)
	_add_static_box(land_body, Vector3(425.0, -3.15, 0.0), Vector3(54.0, 2.0, 1040.0), sand_mat, Vector3(0.0, 0.0, -4.6))
	# 深水海湾与外大西洋 7.5 米深海海床（彻底杜绝人或汽车踩在浅海底像在海面走路/开车！）
	_add_static_box(land_body, Vector3(15.0, -8.5, 0.0), Vector3(320.0, 2.0, 1120.0), _make_mat(Color(0.10, 0.34, 0.44), 0.92, 0.0))
	_add_static_box(land_body, Vector3(560.0, -8.5, 0.0), Vector3(340.0, 2.0, 1120.0), _make_mat(Color(0.10, 0.36, 0.46), 0.92, 0.0))

	# 5. 碧蓝内海湾 (Vice Bay) 与外大西洋动态半透明海浪平面（关闭水面阴影投射接收伪影）
	var ocean_shader: Shader = load("res://shaders/ocean_water.gdshader")
	var ocean_mat := ShaderMaterial.new()
	ocean_mat.shader = ocean_shader
	var w_nor_tex := AssetLibrary.get_tex("res://assets/textures/custom/water_normal.png")
	if w_nor_tex != null:
		ocean_mat.set_shader_parameter("water_normal_tex", w_nor_tex)

	var bay_mesh := PlaneMesh.new()
	bay_mesh.size = Vector2(276.0, 1260.0)
	bay_mesh.subdivide_width = 60
	bay_mesh.subdivide_depth = 140
	var bay_inst := MeshInstance3D.new()
	bay_inst.name = "ViceBayLagoon"
	bay_inst.mesh = bay_mesh
	bay_inst.material_override = ocean_mat
	bay_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bay_inst.position = Vector3(15.0, -0.35, 0.0)
	env_root.add_child(bay_inst)

	var atl_mesh := PlaneMesh.new()
	atl_mesh.size = Vector2(696.0, 1360.0)
	atl_mesh.subdivide_width = 96
	atl_mesh.subdivide_depth = 150
	var atl_inst := MeshInstance3D.new()
	atl_inst.name = "AtlanticOcean"
	atl_inst.mesh = atl_mesh
	atl_inst.material_override = ocean_mat
	atl_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	atl_inst.position = Vector3(742.0, -0.35, 0.0)
	env_root.add_child(atl_inst)

	# 6. 罪恶海岸木质观景长栈桥 (Vice Pier, Z = 0, X: +330 .. +475)
	var pier := StaticBody3D.new()
	pier.name = "ViceOceanPier"
	pier.collision_layer = 1
	env_root.add_child(pier)
	var wood_mat := AssetLibrary.make_pbr_mat("wood_planks", Color(0.68, 0.50, 0.36), Vector3(0.22, 0.22, 0.22), 0.84, 0.0, 1.15, true)
	_add_static_box(pier, Vector3(404.0, 0.90, 0.0), Vector3(148.0, 0.48, 16.0), wood_mat)
	_add_static_box(pier, Vector3(326.5, 0.44, 0.0), Vector3(11.0, 0.36, 16.0), wood_mat, Vector3(0.0, 0.0, 5.2))
	for px: int in range(342, 474, 22):
		_add_static_cyl(pier, Vector3(float(px), -0.6, -6.8), 0.42, 3.2, wood_mat)
		_add_static_cyl(pier, Vector3(float(px), -0.6, 6.8), 0.42, 3.2, wood_mat)
	_add_static_box(pier, Vector3(404.0, 1.42, -7.6), Vector3(146.0, 0.68, 0.45), wood_mat)
	_add_static_box(pier, Vector3(404.0, 1.42, 7.6), Vector3(146.0, 0.68, 0.45), wood_mat)

	var pier_steel := AssetLibrary.make_pbr_mat("brushed_concrete", Color(0.88, 0.90, 0.92), Vector3(0.4, 0.4, 0.4), 0.55, 0.22, 0.8, true)
	var pier_accent := _make_mat(Color(0.16, 0.82, 0.86), 0.22, 0.25, Color(0.12, 0.78, 0.82), 1.05)
	# 写实海滨观景栈桥门楼（白漆钢结构拱门 + 克制海蓝灯带）
	_add_static_cyl(pier, Vector3(336.0, 4.4, -7.2), 0.36, 8.2, pier_steel)
	_add_static_cyl(pier, Vector3(336.0, 4.4, 7.2), 0.36, 8.2, pier_steel)
	var arch := MeshInstance3D.new()
	var arch_t := TorusMesh.new()
	arch_t.inner_radius = 6.95
	arch_t.outer_radius = 7.38
	arch_t.rings = 32
	arch_t.ring_segments = 12
	arch.mesh = arch_t
	arch.material_override = pier_accent
	arch.position = Vector3(336.0, 7.6, 0.0)
	arch.rotation_degrees.z = 90.0
	pier.add_child(arch)
	_add_label_3d(pier, Vector3(334.8, 10.2, 0.0), "VICE PIER · 罪恶海岸栈桥", Color(1.0, 0.40, 0.84), 46, -90.0)

	# 7. 海湾与外海流线型豪华游艇群
	# 海湾与外海游艇/快艇全部升级为 WorldSpawner 生成的真实可驾驶载具（此处不再放静态挡路船壳）

	# 8. 一公里海滩救生塔、遮阳伞与海风弯曲椰林大道
	var hut_colors: Array[Color] = [Color(1.0, 0.46, 0.66), Color(0.24, 0.92, 0.86), Color(1.0, 0.76, 0.34)]
	var h_i: int = 0
	for hz: float in [-380.0, -220.0, -85.0, 85.0, 220.0, 380.0]:
		_build_lifeguard_tower(env_root, Vector3(356.0, 0.0, hz), hut_colors[h_i % hut_colors.size()])
		h_i += 1

	for uz: int in range(-440, 445, 36):
		if absf(float(uz)) < 20.0:
			continue
		var ux: float = 346.0 + float(absi(uz * 7) % 18)
		_build_beach_umbrella(env_root, Vector3(ux, 0.0, float(uz)), hut_colors[absi(uz) % hut_colors.size()])

	# 海滨双排弯曲椰子树长廊 + 滨海湾岸棕榈带
	for pz: int in range(-460, 465, 24):
		if absf(float(pz)) > 16.0 and absf(absf(float(pz)) - 260.0) > 16.0:
			_build_palm_tree(env_root, Vector3(314.0, 0.0, float(pz)), 1.05 + float(absi(pz) % 3) * 0.14)
			if absf(float(pz) + 8.0) > 36.0:
				_build_palm_tree(env_root, Vector3(265.5, 0.0, float(pz) + 8.0), 0.98 + float(absi(pz) % 4) * 0.10)
		if absf(float(pz)) > 18.0 and absf(absf(float(pz)) - 260.0) > 18.0:
			_build_palm_tree(env_root, Vector3(-132.0, 0.0, float(pz)), 1.02 + float(absi(pz) % 3) * 0.12)


func _build_causeway_bridges() -> void:
	var bridge_root := Node3D.new()
	bridge_root.name = "CrossBayCauseways"
	add_child(bridge_root)

	var conc_mat := AssetLibrary.make_pbr_mat("brushed_concrete", Color(0.84, 0.85, 0.88), Vector3(0.16, 0.16, 0.16), 0.72, 0.08, 0.85, true)
	var pylon_white := AssetLibrary.make_pbr_mat("brushed_concrete", Color(0.92, 0.93, 0.95), Vector3(0.22, 0.22, 0.22), 0.56, 0.14, 0.75, true)
	var steel_cable := _make_mat(Color(0.76, 0.79, 0.84), 0.28, 0.82)
	var trim_cyan := _make_mat(Color(0.20, 0.78, 0.82), 0.34, 0.35, Color(0.12, 0.88, 0.88), 0.0)
	var trim_pink := _make_mat(Color(0.84, 0.38, 0.58), 0.34, 0.35, Color(0.96, 0.32, 0.68), 0.0)
	_sign_mats.append({"mat": trim_cyan, "day_e": 0.0, "night_e": 1.15})
	_sign_mats.append({"mat": trim_pink, "day_e": 0.0, "night_e": 1.15})

	# 1. 北跨海双桥 (Prawn Island Bridge, Z = -260，连接市中心 <-> 虾岛 <-> 罪恶角)
	_build_bridge_span(bridge_root, "PrawnCausewayWest", -124.0, -46.0, -260.0, conc_mat, pylon_white, trim_cyan, false, steel_cable)
	_build_bridge_span(bridge_root, "PrawnCausewayEast", 66.0, 154.0, -260.0, conc_mat, pylon_white, trim_cyan, false, steel_cable)

	# 2. 中央海星岛跨海双桥 (Starfish Island Causeway, Z = 0, 西跨 X: -124..-52, 东跨 X: +72..+154)
	_build_bridge_span(bridge_root, "StarCausewayWest", -124.0, -52.0, 0.0, conc_mat, pylon_white, trim_pink, false, steel_cable)
	_build_bridge_span(bridge_root, "StarCausewayEast", 72.0, 154.0, 0.0, conc_mat, pylon_white, trim_cyan, false, steel_cable)

	# 3. 南跨海大桥 (Ocean Beach - Viceport Bridge, Z = +260, X: -124 .. +154)
	_build_bridge_span(bridge_root, "SouthViceportCauseway", -124.0, 154.0, 260.0, conc_mat, pylon_white, trim_pink, true, steel_cable)


func _build_bridge_span(
	parent: Node3D,
	span_name: String,
	x0: float,
	x1: float,
	z_center: float,
	conc_mat: Material,
	pylon_mat: Material,
	cable_mat: Material,
	with_suspension_towers: bool,
	steel_cable_mat: Material = null
) -> void:
	var br := StaticBody3D.new()
	br.name = span_name
	br.collision_layer = 1
	parent.add_child(br)

	var span_len: float = x1 - x0
	var mid_x: float = (x0 + x1) * 0.5
	var deck_w: float = ROAD_WIDTH + 4.4
	var road_shader: Shader = load("res://shaders/neon_road.gdshader")
	var bridge_road_mat := ShaderMaterial.new()
	bridge_road_mat.shader = road_shader
	bridge_road_mat.set_shader_parameter("axis_mode", 1)
	_bind_road_textures(bridge_road_mat)
	_road_mats.append(bridge_road_mat)

	# 拱形高架通航跨海桥面：东西缓坡引桥平滑抬升至 +6.2m / +4.2m 主航道高架桥面，快艇与双层游艇均可畅通穿行桥底！
	var ramp_len: float = 42.0 if with_suspension_towers else 19.0
	var arch_h: float = 6.2 if with_suspension_towers else 4.2
	var deck_thick: float = 0.88
	var x_c0: float = x0 + ramp_len
	var x_c1: float = x1 - ramp_len
	var center_len: float = x_c1 - x_c0
	var center_x: float = (x_c0 + x_c1) * 0.5

	_add_bridge_ramp_segment(br, x0, 0.0, x_c0, arch_h, z_center, deck_w, deck_thick, conc_mat, cable_mat, bridge_road_mat)
	_add_bridge_ramp_segment(br, x_c1, arch_h, x1, 0.0, z_center, deck_w, deck_thick, conc_mat, cable_mat, bridge_road_mat)

	# 中央高净空平直主航道桥跨
	_add_static_box(br, Vector3(center_x, arch_h - deck_thick * 0.5, z_center), Vector3(center_len + 0.8, deck_thick, deck_w), conc_mat)
	_place_elevated_road_ew(br, z_center, x_c0, x_c1, arch_h + 0.038, bridge_road_mat)

	for side_s: float in [-1.0, 1.0]:
		var rz: float = z_center + side_s * (deck_w * 0.5 - 0.45)
		_add_static_box(br, Vector3(center_x, arch_h + 0.62, rz), Vector3(center_len + 0.6, 1.24, 0.90), conc_mat)
		_add_mesh_box(br, Vector3(center_x, arch_h + 1.28, rz), Vector3(center_len, 0.14, 0.24), cable_mat)

	# 桥底主航道发光助航灯标（绿/红航标灯引导游艇夜间穿桥）
	var nav_green := _make_mat(Color(0.12, 1.0, 0.48), 0.15, 0.0, Color(0.10, 0.98, 0.45), 3.8)
	_add_mesh_box(br, Vector3(center_x, arch_h - deck_thick - 0.08, z_center - deck_w * 0.46), Vector3(8.0, 0.18, 0.26), nav_green)
	_add_mesh_box(br, Vector3(center_x, arch_h - deck_thick - 0.08, z_center + deck_w * 0.46), Vector3(8.0, 0.18, 0.26), nav_green)

	# 水下圆柱桥墩阵列（刻意避开中央 72m 宽深水通航主航道！）
	var pier_step: float = 36.0
	var px: float = x0 + 22.0
	while px < x1 - 18.0:
		if absf(px - center_x) > (36.0 if with_suspension_towers else 16.0):
			var deck_y_at_p: float = arch_h
			if px < x_c0:
				deck_y_at_p = lerpf(0.0, arch_h, (px - x0) / ramp_len)
			elif px > x_c1:
				deck_y_at_p = lerpf(arch_h, 0.0, (px - x_c1) / ramp_len)
			var pier_h: float = deck_y_at_p + 2.6
			for pz_off: float in [-deck_w * 0.34, deck_w * 0.34]:
				_add_static_cyl(br, Vector3(px, deck_y_at_p - 0.5 - pier_h * 0.5, z_center + pz_off), 1.05, pier_h, conc_mat)
		px += pier_step

	# 标志性 52 米双塔斜拉索桥门塔（打造罪恶海湾跨海高速地标天际线）
	if with_suspension_towers:
		for tx: float in [center_x - 54.0, center_x + 54.0]:
			for side_t: float in [-1.0, 1.0]:
				var tz: float = z_center + side_t * (deck_w * 0.5 + 0.6)
				_add_static_cyl(br, Vector3(tx, 25.0, tz), 1.18, 52.0, pylon_mat)
			_add_mesh_box(br, Vector3(tx, 41.0, z_center), Vector3(2.2, 2.0, deck_w + 2.8), pylon_mat)
			_add_mesh_box(br, Vector3(tx, 50.2, z_center), Vector3(1.6, 1.2, deck_w + 2.4), cable_mat)

			# 扇形镀锌斜拉钢索连接高架桥面（白天真实金属反光，告别荧光粉激光线）
			var stay_mat: Material = steel_cable_mat if steel_cable_mat != null else cable_mat
			for c_idx: int in [-3, -2, -1, 1, 2, 3]:
				var anchor_x: float = tx + float(c_idx) * 14.5
				var top_y: float = 47.0 - absf(float(c_idx)) * 2.2
				for side_c: float in [-1.0, 1.0]:
					var cz: float = z_center + side_c * (deck_w * 0.5 - 0.3)
					_add_cable_rod(br, Vector3(tx, top_y, cz), Vector3(anchor_x, arch_h + 1.2, cz), 0.075, stay_mat)


func _add_bridge_ramp_segment(
	br: StaticBody3D,
	xa: float,
	ya: float,
	xb: float,
	yb: float,
	z_center: float,
	deck_w: float,
	deck_thick: float,
	conc_mat: Material,
	cable_mat: Material,
	road_mat: Material
) -> void:
	var dx: float = xb - xa
	var dy: float = yb - ya
	var diag: float = sqrt(dx * dx + dy * dy)
	var ang_rad: float = atan2(dy, dx)
	var ang_deg: float = rad_to_deg(ang_rad)
	var mx: float = (xa + xb) * 0.5
	var my: float = (ya + yb) * 0.5
	var rot_vec := Vector3(0.0, 0.0, ang_deg)
	var n_up := Vector3(-sin(ang_rad), cos(ang_rad), 0.0)

	_add_static_box(br, Vector3(mx, my, z_center) - n_up * (deck_thick * 0.5), Vector3(diag + 0.8, deck_thick, deck_w), conc_mat, rot_vec)
	for side_s: float in [-1.0, 1.0]:
		var rz: float = z_center + side_s * (deck_w * 0.5 - 0.45)
		_add_static_box(br, Vector3(mx, my, rz) + n_up * 0.62, Vector3(diag + 0.4, 1.24, 0.90), conc_mat, rot_vec)
		_add_mesh_box(br, Vector3(mx, my, rz) + n_up * 1.28, Vector3(diag, 0.14, 0.24), cable_mat).rotation_degrees = rot_vec

	var r_piv := Node3D.new()
	r_piv.position = Vector3(mx, my, z_center)
	r_piv.rotation_degrees = rot_vec
	br.add_child(r_piv)
	var plane := PlaneMesh.new()
	plane.size = Vector2(ROAD_WIDTH, diag + 0.2)
	var r_mi := MeshInstance3D.new()
	r_mi.mesh = plane
	r_mi.material_override = road_mat
	r_mi.rotation_degrees.y = 90.0
	r_mi.position = Vector3(0.0, 0.038, 0.0)
	r_piv.add_child(r_mi)


func _place_elevated_road_ew(parent: Node3D, rz: float, x0: float, x1: float, y_pos: float, mat: Material) -> void:
	var seg_len: float = x1 - x0
	if seg_len <= 0.5:
		return
	var plane := PlaneMesh.new()
	plane.size = Vector2(ROAD_WIDTH, seg_len)
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	mi.material_override = mat
	mi.rotation_degrees.y = 90.0
	mi.position = Vector3((x0 + x1) * 0.5, y_pos, rz)
	parent.add_child(mi)


func _build_road_network() -> void:
	var roads_root := Node3D.new()
	roads_root.name = "RoadNetwork"
	add_child(roads_root)

	var road_shader: Shader = load("res://shaders/neon_road.gdshader")
	var mat_ns := ShaderMaterial.new()
	mat_ns.shader = road_shader
	mat_ns.set_shader_parameter("axis_mode", 0)
	_bind_road_textures(mat_ns)
	_road_mats.append(mat_ns)

	var mat_ew := ShaderMaterial.new()
	mat_ew.shader = road_shader
	mat_ew.set_shader_parameter("axis_mode", 1)
	_bind_road_textures(mat_ew)
	_road_mats.append(mat_ew)

	var mat_cross := ShaderMaterial.new()
	mat_cross.shader = road_shader
	mat_cross.set_shader_parameter("axis_mode", 2)
	_bind_road_textures(mat_cross)
	_road_mats.append(mat_cross)

	var apron_mats: Dictionary = {}
	for amode: int in [3, 4, 5, 6]:
		var sm_a := ShaderMaterial.new()
		sm_a.shader = road_shader
		sm_a.set_shader_parameter("axis_mode", amode)
		_bind_road_textures(sm_a)
		apron_mats[amode] = sm_a
		_road_mats.append(sm_a)

	var z_Main: Array[float] = [-440.0, -260.0, -130.0, 0.0, 130.0, 260.0, 440.0]
	var z_bounds_full: Array[float] = [-485.0, -440.0, -260.0, -130.0, 0.0, 130.0, 260.0, 440.0, 485.0]

	# 1. 西岸大陆与东岸海滨岛南北向主干道
	var ns_avenues: Array[float] = [-520.0, -380.0, -250.0, -150.0, 185.0, 280.0]
	for rx: float in ns_avenues:
		GameState.road_segments.append({"a": Vector2(rx, -485.0), "b": Vector2(rx, 485.0), "width": ROAD_WIDTH})
		for zi: int in range(z_bounds_full.size() - 1):
			var z0: float = z_bounds_full[zi] + (JUNCTION_HALF if zi > 0 else 0.0)
			var z1: float = z_bounds_full[zi + 1] - (JUNCTION_HALF if zi + 1 < z_bounds_full.size() - 1 else 0.0)
			_place_road_strip_ns(roads_root, rx, z0, z1, mat_ns)

	# 海星岛南北林荫大道 (X = 10.0, 北端止于维尔切蒂庄园喷泉广场 Z = -22) 与虾岛东西干道 (Z = -260)
	GameState.road_segments.append({"a": Vector2(10.0, -24.0), "b": Vector2(10.0, 95.0), "width": ROAD_WIDTH})
	_place_road_strip_ns(roads_root, 10.0, JUNCTION_HALF, 95.0, mat_ns)
	_place_road_strip_ew(roads_root, -260.0, -48.0, 68.0, mat_ew)
	# 绿叶高尔夫连接道 (Z = -175, X: +114 .. +185)
	GameState.road_segments.append({"a": Vector2(114.0, -175.0), "b": Vector2(185.0, -175.0), "width": 12.0})
	_place_road_strip_ew(roads_root, -175.0, 114.0, 175.0, mat_ew)

	# 2. 东西向大道：跨海高速通廊 (Z = -260, 0, +260) 与岛内横街 (Z = -440, -130, +130, +440)
	for rz: float in z_Main:
		var is_causeway: bool = (absf(rz) < 1.0 or absf(absf(rz) - 260.0) < 1.0)
		if is_causeway:
			var east_end: float = 324.0 if absf(rz) < 1.0 else 305.0
			GameState.road_segments.append({"a": Vector2(-555.0, rz), "b": Vector2(east_end, rz), "width": ROAD_WIDTH})
			var xb: Array[float] = [-555.0, -520.0, -380.0, -250.0, -150.0, 185.0, 280.0, east_end]
			if absf(rz) < 1.0:
				xb = [-555.0, -520.0, -380.0, -250.0, -150.0, 10.0, 185.0, 280.0, east_end]
			for xi: int in range(xb.size() - 1):
				var x0: float = xb[xi] + (JUNCTION_HALF if xi > 0 else 0.0)
				var x1: float = xb[xi + 1] - (JUNCTION_HALF if xi + 1 < xb.size() - 1 else 0.0)
				# 跨海拱桥段已自带高架桥面沥青贴花，此处仅铺设陆地引道段
				if x0 < -125.0 and x1 > 155.0:
					_place_road_strip_ew(roads_root, rz, x0, -124.0, mat_ew)
					_place_road_strip_ew(roads_root, rz, 154.0, x1, mat_ew)
				elif x0 < -125.0 and absf(x1) < 5.0:
					_place_road_strip_ew(roads_root, rz, x0, -124.0, mat_ew)
					_place_road_strip_ew(roads_root, rz, -52.0, x1, mat_ew)
				elif x0 > 15.0 and x0 < 30.0 and x1 > 155.0:
					_place_road_strip_ew(roads_root, rz, x0, 72.0, mat_ew)
					_place_road_strip_ew(roads_root, rz, 154.0, x1, mat_ew)
				else:
					_place_road_strip_ew(roads_root, rz, x0, x1, mat_ew)
		else:
			# 西岸大陆段
			GameState.road_segments.append({"a": Vector2(-555.0, rz), "b": Vector2(-135.0, rz), "width": ROAD_WIDTH})
			var xb_w: Array[float] = [-555.0, -520.0, -380.0, -250.0, -150.0, -135.0]
			for xi_w: int in range(xb_w.size() - 1):
				var x0_w: float = xb_w[xi_w] + (JUNCTION_HALF if xi_w > 0 else 0.0)
				var x1_w: float = xb_w[xi_w + 1] - (JUNCTION_HALF if xi_w + 1 < xb_w.size() - 1 else 0.0)
				_place_road_strip_ew(roads_root, rz, x0_w, x1_w, mat_ew)
			# 东岸海滨岛段
			GameState.road_segments.append({"a": Vector2(165.0, rz), "b": Vector2(305.0, rz), "width": ROAD_WIDTH})
			var xb_e: Array[float] = [165.0, 185.0, 280.0, 305.0]
			for xi_e: int in range(xb_e.size() - 1):
				var x0_e: float = xb_e[xi_e] + (JUNCTION_HALF if xi_e > 0 else 0.0)
				var x1_e: float = xb_e[xi_e + 1] - (JUNCTION_HALF if xi_e + 1 < xb_e.size() - 1 else 0.0)
				_place_road_strip_ew(roads_root, rz, x0_e, x1_e, mat_ew)

	# 3. 全部 43 座真实十字路口：四向斑马线、停止线、四角悬臂交通红绿灯、过街行人信号灯与街区路灯
	for rx: float in ns_avenues:
		for rz: float in z_Main:
			_place_intersection_complex(roads_root, rx, rz, mat_cross, apron_mats)
			_build_curved_street_lamp(roads_root, Vector3(rx + 13.6, 0.0, rz + 26.0), rx > 100.0, 0.0)
			_build_curved_street_lamp(roads_root, Vector3(rx - 13.6, 0.0, rz - 26.0), rx > 100.0, 180.0)
	# 海星岛环岛铺装衔接（取消豪宅正前方现代化龙门红绿灯，保留纯粹的 1986 富豪私岛大道风貌）
	var star_j := MeshInstance3D.new()
	var star_jp := PlaneMesh.new()
	star_jp.size = Vector2(JUNCTION_HALF * 2.0, JUNCTION_HALF * 2.0)
	star_j.mesh = star_jp
	star_j.material_override = mat_cross
	star_j.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	star_j.position = Vector3(10.0, 0.036, 0.0)
	roads_root.add_child(star_j)

	# 东岸 Ocean Drive 与海滨长廊增设街中暖光/霓虹路灯，确保步行街区、斑马线与海滨步道全程通透明亮
	for mid_z: float in [-325.0, -195.0, -65.0, 65.0, 195.0, 325.0]:
		_build_curved_street_lamp(roads_root, Vector3(266.4, 0.0, mid_z), true, 180.0)
		_build_curved_street_lamp(roads_root, Vector3(293.6, 0.0, mid_z), false, 0.0)


func _place_road_strip_ns(parent: Node3D, rx: float, z0: float, z1: float, mat: Material) -> void:
	var seg_len: float = z1 - z0
	if seg_len <= 0.4:
		return
	var mid_z: float = (z0 + z1) * 0.5
	var plane := PlaneMesh.new()
	plane.size = Vector2(ROAD_WIDTH, seg_len)
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(rx, 0.035, mid_z)
	parent.add_child(mi)

	# 两侧真实立体混凝土路缘石与水磨石人行道台阶 (宽度 3.8m：±10.0m..±13.8m)
	for side_s: float in [-1.0, 1.0]:
		var curb_mi := _add_mesh_box(parent, Vector3(rx + side_s * 10.14, 0.048, mid_z), Vector3(0.28, 0.096, seg_len), _curb_mat)
		curb_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sw_mi := _add_mesh_box(parent, Vector3(rx + side_s * 12.04, 0.042, mid_z), Vector3(3.52, 0.084, seg_len), _sidewalk_mat)
		sw_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _place_road_strip_ew(parent: Node3D, rz: float, x0: float, x1: float, mat: Material) -> void:
	var seg_len: float = x1 - x0
	if seg_len <= 0.4:
		return
	var mid_x: float = (x0 + x1) * 0.5
	var plane := PlaneMesh.new()
	plane.size = Vector2(ROAD_WIDTH, seg_len)
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.rotation_degrees.y = 90.0
	mi.position = Vector3(mid_x, 0.036, rz)
	parent.add_child(mi)

	for side_s: float in [-1.0, 1.0]:
		var curb_mi := _add_mesh_box(parent, Vector3(mid_x, 0.048, rz + side_s * 10.14), Vector3(seg_len, 0.096, 0.28), _curb_mat)
		curb_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var sw_mi := _add_mesh_box(parent, Vector3(mid_x, 0.042, rz + side_s * 12.04), Vector3(seg_len, 0.084, 3.52), _sidewalk_mat)
		sw_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _place_intersection_complex(parent: Node3D, rx: float, rz: float, mat_cross: Material, apron_mats: Dictionary) -> void:
	var c_plane := PlaneMesh.new()
	c_plane.size = Vector2(ROAD_WIDTH, ROAD_WIDTH)
	var c_mi := MeshInstance3D.new()
	c_mi.mesh = c_plane
	c_mi.material_override = mat_cross
	c_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	c_mi.position = Vector3(rx, 0.037, rz)
	parent.add_child(c_mi)

	# 北、南、西、东四臂大陆式斑马线 + 右侧来车停止线垫片 (4.8m 深，严丝合缝衔接 ±10.0m 与 ±14.8m)
	var ns_apron := PlaneMesh.new()
	ns_apron.size = Vector2(ROAD_WIDTH, 4.8)
	for n_item: Array in [[rz - 12.4, 3], [rz + 12.4, 4]]:
		var ami := MeshInstance3D.new()
		ami.mesh = ns_apron
		ami.material_override = apron_mats[int(n_item[1])]
		ami.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ami.position = Vector3(rx, 0.038, float(n_item[0]))
		parent.add_child(ami)

	var ew_apron := PlaneMesh.new()
	ew_apron.size = Vector2(4.8, ROAD_WIDTH)
	for e_item: Array in [[rx - 12.4, 5], [rx + 12.4, 6]]:
		var emi := MeshInstance3D.new()
		emi.mesh = ew_apron
		emi.material_override = apron_mats[int(e_item[1])]
		emi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		emi.position = Vector3(float(e_item[0]), 0.038, rz)
		parent.add_child(emi)

	# 路口四角转角人行道扇台 + 四向悬臂红绿灯与行人过街灯（与 GameState 信号组 100% 同步！）
	var grp_id: int = GameState.get_signal_group(rx, rz)
	var grp_mats: Dictionary = _signal_groups[grp_id]
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var pad_mi := _add_mesh_box(parent, Vector3(rx + sx * 12.4, 0.044, rz + sz * 12.4), Vector3(4.8, 0.088, 4.8), _sidewalk_mat)
			pad_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# 东北角 (面朝南，管制北行车流 + 东侧南北向斑马线)
	_build_traffic_signal_pole(parent, Vector3(rx + 13.8, 0.0, rz - 13.8), 0.0, grp_mats["ns"])
	# 西南角 (面朝北，管制南行车流 + 西侧南北向斑马线)
	_build_traffic_signal_pole(parent, Vector3(rx - 13.8, 0.0, rz + 13.8), 180.0, grp_mats["ns"])
	# 东南角 (面朝西，管制东行车流 + 南侧东西向斑马线)
	_build_traffic_signal_pole(parent, Vector3(rx + 13.8, 0.0, rz + 13.8), -90.0, grp_mats["ew"])
	# 西北角 (面朝东，管制西行车流 + 北侧东西向斑马线)
	_build_traffic_signal_pole(parent, Vector3(rx - 13.8, 0.0, rz - 13.8), 90.0, grp_mats["ew"])

	# 十字路口中央高杆市政暖金照明灯（照亮四向斑马线、行人过街等待区与路口车流！）
	var junc_light := OmniLight3D.new()
	junc_light.light_color = Color(1.0, 0.88, 0.72)
	junc_light.omni_range = 36.0
	junc_light.omni_attenuation = 1.05
	junc_light.shadow_enabled = false
	junc_light.distance_fade_enabled = true
	junc_light.distance_fade_begin = 72.0
	junc_light.distance_fade_length = 24.0
	junc_light.position = Vector3(rx, 9.2, rz)
	junc_light.visible = false
	parent.add_child(junc_light)
	_night_lights.append({"light": junc_light, "energy": 1.42})


func _init_traffic_signal_resources() -> void:
	var pole_m := CylinderMesh.new()
	pole_m.bottom_radius = 0.14
	pole_m.top_radius = 0.10
	pole_m.height = 6.4
	pole_m.radial_segments = 12
	_sig_meshes["pole"] = pole_m

	var arm_m := CylinderMesh.new()
	arm_m.bottom_radius = 0.085
	arm_m.top_radius = 0.065
	arm_m.height = 7.8
	arm_m.radial_segments = 10
	_sig_meshes["arm"] = arm_m

	var head_m := BoxMesh.new()
	head_m.size = Vector3(1.26, 0.44, 0.34)
	_sig_meshes["head"] = head_m

	var ped_box_m := BoxMesh.new()
	ped_box_m.size = Vector3(0.36, 0.62, 0.24)
	_sig_meshes["ped_box"] = ped_box_m

	var lens_m := SphereMesh.new()
	lens_m.radius = 0.185
	lens_m.height = 0.24
	lens_m.radial_segments = 14
	lens_m.rings = 8
	_sig_meshes["lens"] = lens_m

	var ped_lens_m := BoxMesh.new()
	ped_lens_m.size = Vector3(0.25, 0.22, 0.08)
	_sig_meshes["ped_lens"] = ped_lens_m

	_sig_meshes["metal_mat"] = _make_mat(Color(0.18, 0.20, 0.24), 0.36, 0.78)
	_sig_meshes["visor_mat"] = _make_mat(Color(0.08, 0.09, 0.11), 0.52, 0.35)

	_signal_groups.clear()
	for _g: int in range(4):
		_signal_groups.append({
			"ns": _create_axis_signal_mats(),
			"ew": _create_axis_signal_mats()
		})


func _create_axis_signal_mats() -> Dictionary:
	var out: Dictionary = {}
	for k: String in ["r", "y", "g", "walk", "dont"]:
		var m := StandardMaterial3D.new()
		m.roughness = 0.18
		m.emission_enabled = true
		out[k] = m
	return out


func _set_bulb_state(mat: StandardMaterial3D, active: bool, bright_col: Color) -> void:
	if active:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = bright_col.lightened(0.18)
		mat.emission_enabled = true
		mat.emission = bright_col
		mat.emission_energy_multiplier = 7.5
	else:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
		mat.albedo_color = Color(0.06, 0.06, 0.07)
		mat.emission_enabled = false
		mat.emission_energy_multiplier = 0.0


func _update_traffic_signal_materials() -> void:
	var col_r := Color(1.0, 0.14, 0.16)
	var col_y := Color(1.0, 0.76, 0.10)
	var col_g := Color(0.10, 0.98, 0.46)
	var col_walk := Color(0.20, 0.98, 0.86)
	var col_dont := Color(1.0, 0.26, 0.14)

	for g: int in range(_signal_groups.size()):
		var st: Dictionary = GameState.get_group_signal_state(g)
		var ns_m: Dictionary = _signal_groups[g]["ns"]
		var ew_m: Dictionary = _signal_groups[g]["ew"]
		var ns_str: String = String(st["ns"])
		var ew_str: String = String(st["ew"])
		_set_bulb_state(ns_m["r"], ns_str == "RED", col_r)
		_set_bulb_state(ns_m["y"], ns_str == "YELLOW", col_y)
		_set_bulb_state(ns_m["g"], ns_str == "GREEN", col_g)
		_set_bulb_state(ns_m["walk"], bool(st["ped_ns"]), col_walk)
		_set_bulb_state(ns_m["dont"], not bool(st["ped_ns"]), col_dont)

		_set_bulb_state(ew_m["r"], ew_str == "RED", col_r)
		_set_bulb_state(ew_m["y"], ew_str == "YELLOW", col_y)
		_set_bulb_state(ew_m["g"], ew_str == "GREEN", col_g)
		_set_bulb_state(ew_m["walk"], bool(st["ped_ew"]), col_walk)
		_set_bulb_state(ew_m["dont"], not bool(st["ped_ew"]), col_dont)


func _build_traffic_signal_pole(parent: Node3D, pos: Vector3, yaw_deg: float, axis_mats: Dictionary) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees.y = yaw_deg
	parent.add_child(root)

	var metal_mat: Material = _sig_meshes["metal_mat"]
	var visor_mat: Material = _sig_meshes["visor_mat"]

	var pole := MeshInstance3D.new()
	pole.mesh = _sig_meshes["pole"]
	pole.material_override = metal_mat
	pole.position = Vector3(0.0, 3.2, 0.0)
	root.add_child(pole)

	var arm := MeshInstance3D.new()
	arm.mesh = _sig_meshes["arm"]
	arm.material_override = metal_mat
	arm.rotation_degrees.z = 90.0
	arm.position = Vector3(-3.85, 5.95, 0.0)
	root.add_child(arm)

	# 悬挑双灯箱（分别正对内侧快车道与外侧慢车道）
	for hx: float in [-3.4, -7.1]:
		var hbox := MeshInstance3D.new()
		hbox.mesh = _sig_meshes["head"]
		hbox.material_override = visor_mat
		hbox.position = Vector3(hx, 5.76, 0.0)
		root.add_child(hbox)

		var bulbs: Array[Array] = [[-0.40, "r"], [0.0, "y"], [0.40, "g"]]
		for b_info: Array in bulbs:
			var lens := MeshInstance3D.new()
			lens.mesh = _sig_meshes["lens"]
			lens.material_override = axis_mats[String(b_info[1])]
			lens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			lens.rotation_degrees.x = 90.0
			lens.position = Vector3(hx + float(b_info[0]), 5.76, 0.20)
			root.add_child(lens)

	# 立柱行人过街红绿灯箱（面朝斑马线等待区）
	var pbox := MeshInstance3D.new()
	pbox.mesh = _sig_meshes["ped_box"]
	pbox.material_override = visor_mat
	pbox.position = Vector3(0.0, 2.55, 0.16)
	root.add_child(pbox)

	var p_dont := MeshInstance3D.new()
	p_dont.mesh = _sig_meshes["ped_lens"]
	p_dont.material_override = axis_mats["dont"]
	p_dont.position = Vector3(0.0, 2.70, 0.27)
	root.add_child(p_dont)

	var p_walk := MeshInstance3D.new()
	p_walk.mesh = _sig_meshes["ped_lens"]
	p_walk.material_override = axis_mats["walk"]
	p_walk.position = Vector3(0.0, 2.40, 0.27)
	root.add_child(p_walk)
	AssetLibrary._set_shadow_recursive(root, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	_set_visibility_range_recursive(root, 155.0)


func _build_ocean_drive_and_beach_condos() -> void:
	var east_root := Node3D.new()
	east_root.name = "ViceCityBeachLandmarks"
	add_child(east_root)

	# 1. 北点购物中心 (North Point Mall, Vice Point, X = 232, Z = -350)
	_build_north_point_mall(east_root, Vector3(232.0, 0.0, -350.0))

	# 2. 马里布夜总会 (The Malibu Club, Vice Point, X = 212, Z = -195)
	_build_malibu_club(east_root, Vector3(212.0, 0.0, -195.0))

	# 3. 华盛顿海滩警局 (VCPD Washington Beach Station, X = 242, Z = -65)
	_build_vcpd_station(east_root, Vector3(242.0, 0.0, -65.0))

	# 4. 肯·罗森伯格律师事务所 (K. Rosenberg & Co., X = 246, Z = 55)
	_build_ken_rosenberg_office(east_root, Vector3(246.0, 0.0, 55.0))

	# 5. 华盛顿海滩经典工地（含塔吊与脚手架，致敬《遥控直升机炸楼》, X = 212, Z = 65）
	_build_construction_site(east_root, Vector3(212.0, 0.0, 65.0))

	# 6. 钢管舞俱乐部 (Pole Position Club, Ocean Beach, X = 236, Z = 355)
	_build_pole_position_club(east_root, Vector3(236.0, 0.0, 355.0))

	# 7. 海滩灯塔 (Ocean Beach Lighthouse, 东南角沙滩尽头, X = 368, Z = 482)
	_build_ocean_beach_lighthouse(east_root, Vector3(368.0, 0.0, 482.0))

	# 8. Ocean Drive 经典 1986 装饰艺术霓虹酒店连排立面（填满街景断层，精准避让 Ocean View 酒店 Z=215 与 Well Stacked 披萨店 Z=165）
	var hotels: Array[Dictionary] = [
		{"z": -195.0, "x": 248.0, "w": 24.0, "d": 50.0, "h": 26.0, "wall": Color(0.84, 0.96, 0.94), "neon": Color(0.05, 0.95, 0.88), "title": "STANDING VICE POINT", "atlas": 0, "cell": 3},
		{"z": -18.0,  "x": 248.0, "w": 22.0, "d": 32.0, "h": 19.0, "wall": Color(0.99, 0.92, 0.84), "neon": Color(1.0, 0.42, 0.78), "title": "THE CARDINAL HOTEL", "atlas": 1, "cell": 0},
		{"z": 102.0,  "x": 246.0, "w": 24.0, "d": 32.0, "h": 24.0, "wall": Color(0.99, 0.86, 0.90), "neon": Color(1.0, 0.32, 0.78), "title": "HOTEL HARRISON", "atlas": 0, "cell": 3},
		{"z": 254.0,  "x": 248.0, "w": 22.0, "d": 30.0, "h": 18.0, "wall": Color(0.96, 0.88, 0.94), "neon": Color(0.14, 0.94, 0.96), "title": "COLONY HOTEL", "atlas": 1, "cell": 0},
		{"z": 298.0,  "x": 246.0, "w": 24.0, "d": 36.0, "h": 22.0, "wall": Color(0.98, 0.91, 0.84), "neon": Color(0.16, 0.92, 1.0), "title": "THE CLEVELANDER", "atlas": 1, "cell": 1},
		{"z": 412.0,  "x": 244.0, "w": 26.0, "d": 38.0, "h": 24.0, "wall": Color(0.86, 0.96, 0.90), "neon": Color(1.0, 0.28, 0.68), "title": "COLONY HOTEL", "atlas": 1, "cell": 0},
	]
	var seed_idx: float = 1.0
	for h: Dictionary in hotels:
		var hx: float = float(h["x"])
		var hz: float = float(h["z"])
		var hw: float = float(h["w"])
		var hh: float = float(h["h"])
		_build_streamline_deco_hotel(
			east_root,
			Vector3(hx, 0.0, hz),
			Vector3(hw, hh, float(h["d"])),
			h["wall"],
			h["neon"],
			String(h["title"]),
			seed_idx
		)
		var is_a2: bool = int(h["atlas"]) == 1
		var alb_p: String = "res://assets/textures/custom/neon_signs_atlas_2.png" if is_a2 else "res://assets/textures/custom/neon_signs_atlas.png"
		var em_p: String = "res://assets/textures/custom/neon_signs_emissive_2.png" if is_a2 else "res://assets/textures/custom/neon_signs_emissive.png"
		_build_atlas_sign(east_root, Vector3(hx + hw * 0.5 + 0.26, minf(hh - 3.2, 16.5), hz), Vector2(11.6, 3.4), 90.0, alb_p, em_p, 2, 4, int(h["cell"]), 2.2)
		seed_idx += 1.0

	# 8b. 迈阿密南海滩 Lummus Park 东侧海滨绿草坪公园与矮石护墙（就在 Ocean Drive 东侧 X=294..315，原版罪恶都市最经典的街景层次！）
	var lummus_grass := AssetLibrary.make_pbr_mat("coast_sand_01", Color(0.24, 0.52, 0.22), Vector3(0.24, 0.24, 0.24), 0.92, 0.0, 0.65, true)
	var lummus_wall := _make_mat(Color(0.95, 0.91, 0.85), 0.72, 0.02)
	for lz_seg: Vector2 in [Vector2(-380.0, -278.0), Vector2(-242.0, -18.0), Vector2(18.0, 242.0), Vector2(278.0, 440.0)]:
		var l_len: float = lz_seg.y - lz_seg.x
		var l_mid: float = (lz_seg.x + lz_seg.y) * 0.5
		var g_mi := _add_mesh_box(east_root, Vector3(304.2, 0.055, l_mid), Vector3(17.4, 0.05, l_len), lummus_grass)
		g_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var w_mi := _add_mesh_box(east_root, Vector3(295.4, 0.24, l_mid), Vector3(0.42, 0.42, l_len), lummus_wall)
		w_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var condos: Array[Dictionary] = [
		{"pos": Vector3(186.0, 0.0, 178.0), "r": 16.0, "h": 58.0, "neon": Color(1.0, 0.34, 0.78)},
		{"pos": Vector3(212.0, 0.0, 412.0), "r": 15.0, "h": 48.0, "neon": Color(0.12, 0.94, 0.92)},
	]
	for c: Dictionary in condos:
		_build_cylindrical_wave_tower(east_root, c["pos"], float(c["r"]), float(c["h"]), Color(0.94, 0.94, 0.96), c["neon"], seed_idx)
		seed_idx += 1.3

	# 海滩军火店 (Ocean Beach Ammu-Nation) 与海滨喷漆店 (Ocean Beach Pay 'n' Spray)
	_build_shop_building(
		east_root,
		Vector3(212.0, 0.0, -65.0),
		Vector3(198.5, 0.0, -65.0),
		"AmmuNationBeach",
		"AMMU-NATION · 海滩军火店",
		"ammu_nation_beach",
		250,
		Color(1.0, 0.26, 0.28),
		90.0
	)
	_build_pay_n_spray_garage(
		east_root,
		Vector3(209.5, 0.0, -25.5),
		-90.0,
		"OceanBeachPayNSpray",
		"PAY 'N' SPRAY · 海滩喷漆行",
		Color(0.08, 0.96, 0.88)
	)


func _build_north_point_mall(parent: Node3D, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "NorthPointMall"
	body.collision_layer = 1
	body.position = pos
	parent.add_child(body)

	var peach := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.96, 0.87, 0.81), Vector3(0.24, 0.24, 0.24), 0.72, 0.02, 0.8, true)
	var cream := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.96, 0.94, 0.90), Vector3(0.26, 0.26, 0.26), 0.70, 0.02, 0.7, true)
	var teal := _make_mat(Color(0.14, 0.64, 0.70), 0.42, 0.18)
	var bronze := _make_mat(Color(0.22, 0.18, 0.16), 0.38, 0.56)
	var glass := _make_mat(Color(0.22, 0.56, 0.72), 0.12, 0.46)
	var shop_win := _make_interior_win_mat(Color(0.98, 0.92, 0.84), 0.28)
	var pink_n := _make_mat(Color(1.0, 0.30, 0.74), 0.20, 0.12, Color(1.0, 0.26, 0.72), 0.0)
	_sign_mats.append({"mat": pink_n, "day_e": 0.08, "night_e": 1.65})
	var cyan_n := _make_mat(Color(0.10, 0.94, 0.96), 0.20, 0.12, Color(0.08, 0.92, 0.96), 0.0)
	_sign_mats.append({"mat": cyan_n, "day_e": 0.08, "night_e": 1.65})

	# 主体双层大型商场建筑 + Art Deco 壁柱 + 玻璃采光拱顶 + 两层商铺发光橱窗 + 东西大玻璃中庭入口
	_add_static_box(body, Vector3(0.0, 8.5, 0.0), Vector3(52.0, 17.0, 106.0), peach)
	_add_mesh_box(body, Vector3(0.0, 17.4, 0.0), Vector3(53.4, 0.8, 107.4), teal)
	_add_mesh_box(body, Vector3(0.0, 17.9, 0.0), Vector3(53.8, 0.22, 107.8), pink_n)
	_add_mesh_box(body, Vector3(0.0, 8.6, 0.0), Vector3(52.8, 0.65, 106.8), cream)
	# 玻璃拱顶采光廊
	var atrium := MeshInstance3D.new()
	var ac := CylinderMesh.new()
	ac.top_radius = 12.0
	ac.bottom_radius = 12.0
	ac.height = 84.0
	ac.radial_segments = 20
	atrium.mesh = ac
	atrium.rotation_degrees.x = 90.0
	atrium.scale = Vector3(1.0, 1.0, 0.45)
	atrium.position = Vector3(0.0, 17.8, 0.0)
	atrium.material_override = glass
	body.add_child(atrium)
	# 东西两侧百米立面：Art Deco 装饰壁柱 + 两层带金属窗框的商场橱窗 + 入口玻璃双开门与遮阳雨篷
	for sx_dir: float in [-1.0, 1.0]:
		var wall_x: float = 26.0 * sx_dir
		for pz: float in [-46.0, -34.0, -22.0, 22.0, 34.0, 46.0]:
			_add_mesh_box(body, Vector3(wall_x + sx_dir * 0.45, 8.5, pz), Vector3(0.95, 17.0, 1.35), cream)
		for wz: float in [-40.0, -28.0, 28.0, 40.0]:
			for wy: float in [3.4, 12.2]:
				_add_mesh_box(body, Vector3(wall_x + sx_dir * 0.10, wy, wz), Vector3(0.24, 4.6, 8.8), bronze)
				_add_mesh_box(body, Vector3(wall_x + sx_dir * 0.18, wy, wz), Vector3(0.14, 4.1, 8.2), shop_win)
		# 中央宏伟主入口门楼（青绿 Art Deco 阶梯门廊 + 内凹玻璃幕墙双开门 + 雨篷 + 霓虹大招牌）
		_add_mesh_box(body, Vector3(wall_x + sx_dir * 1.4, 7.6, 0.0), Vector3(3.0, 15.2, 24.0), teal)
		_add_mesh_box(body, Vector3(wall_x + sx_dir * 2.85, 5.2, 0.0), Vector3(0.28, 9.6, 17.6), bronze)
		_add_mesh_box(body, Vector3(wall_x + sx_dir * 2.94, 5.2, 0.0), Vector3(0.14, 9.0, 16.6), shop_win)
		for mz: float in [-4.2, 0.0, 4.2]:
			_add_mesh_box(body, Vector3(wall_x + sx_dir * 3.04, 5.2, mz), Vector3(0.22, 9.4, 0.32), bronze)
		# 入口悬挑宽檐雨篷 + 四根圆柱
		_add_mesh_box(body, Vector3(wall_x + sx_dir * 4.4, 4.6, 0.0), Vector3(3.8, 0.55, 20.0), cream)
		_add_mesh_box(body, Vector3(wall_x + sx_dir * 6.3, 4.6, 0.0), Vector3(0.18, 0.24, 20.2), cyan_n)
		for cz: float in [-8.2, -3.2, 3.2, 8.2]:
			_add_static_cyl(body, Vector3(wall_x + sx_dir * 5.6, 2.3, cz), 0.34, 4.6, cream)
		_add_mesh_box(body, Vector3(wall_x + sx_dir * 3.0, 11.4, 0.0), Vector3(0.22, 0.32, 24.4), cyan_n)
		_build_atlas_sign(body, Vector3(wall_x + sx_dir * 3.1, 13.6, 0.0), Vector2(14.5, 4.0), 90.0 * sx_dir, "res://assets/textures/custom/neon_signs_atlas_2.png", "res://assets/textures/custom/neon_signs_emissive_2.png", 2, 4, 2, 2.2)
	GameState.building_footprints.append({"rect": Rect2(pos.x - 26.0, pos.z - 53.0, 52.0, 106.0), "color": Color(0.36, 0.28, 0.34)})


func _build_malibu_club(parent: Node3D, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "TheMalibuClub"
	body.collision_layer = 1
	body.position = pos
	parent.add_child(body)

	var stucco := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.95, 0.91, 0.96), Vector3(0.3, 0.3, 0.3), 0.68, 0.03, 0.8, true)
	var purple := _make_mat(Color(0.24, 0.14, 0.34), 0.48, 0.22)
	var pink_n := _make_mat(Color(1.0, 0.20, 0.72), 0.18, 0.12, Color(1.0, 0.16, 0.70), 0.0)
	_sign_mats.append({"mat": pink_n, "day_e": 0.16, "night_e": 2.2})
	var cyan_n := _make_mat(Color(0.06, 0.96, 0.98), 0.18, 0.12, Color(0.06, 0.94, 0.98), 0.0)
	_sign_mats.append({"mat": cyan_n, "day_e": 0.14, "night_e": 2.0})

	_add_static_box(body, Vector3(0.0, 6.2, 0.0), Vector3(26.0, 12.4, 44.0), stucco)
	# 标志性圆弧夜总会转角塔与多层霓虹雨篷
	_add_static_cyl(body, Vector3(-12.0, 7.6, -18.0), 6.2, 15.2, purple)
	_add_mesh_cyl(body, Vector3(-12.0, 15.4, -18.0), 6.6, 0.35, pink_n)
	_add_mesh_cyl(body, Vector3(-12.0, 11.2, -18.0), 6.5, 0.22, cyan_n)
	_add_mesh_box(body, Vector3(-14.6, 4.4, 0.0), Vector3(4.2, 0.65, 18.0), purple)
	_add_mesh_box(body, Vector3(-16.8, 4.4, 0.0), Vector3(0.2, 0.28, 18.4), pink_n)
	_add_mesh_box(body, Vector3(-13.2, 12.2, 0.0), Vector3(0.28, 0.34, 44.4), cyan_n)
	# VIP 红毯入口 + 原版发光 THE MALIBU 霓虹灯牌
	_add_mesh_box(body, Vector3(-15.5, 0.08, 0.0), Vector3(6.2, 0.06, 5.2), _make_mat(Color(0.76, 0.08, 0.18), 0.72, 0.04))
	_build_atlas_sign(body, Vector3(-13.3, 8.2, 0.0), Vector2(12.8, 3.8), -90.0, "res://assets/textures/custom/neon_signs_atlas.png", "res://assets/textures/custom/neon_signs_emissive.png", 2, 4, 1, 2.3)
	GameState.building_footprints.append({"rect": Rect2(pos.x - 13.0, pos.z - 22.0, 26.0, 44.0), "color": Color(0.46, 0.18, 0.42)})


func _build_vcpd_station(parent: Node3D, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "WashingtonBeachPoliceStation"
	body.collision_layer = 1
	body.position = pos
	parent.add_child(body)

	var concrete := AssetLibrary.make_pbr_mat("brushed_concrete", Color(0.86, 0.88, 0.90), Vector3(0.3, 0.3, 0.3), 0.74, 0.05, 0.8, true)
	var police_blue := _make_mat(Color(0.14, 0.34, 0.66), 0.46, 0.16)
	var blue_n := _make_mat(Color(0.22, 0.62, 1.0), 0.18, 0.12, Color(0.18, 0.58, 1.0), 0.0)
	_sign_mats.append({"mat": blue_n, "day_e": 0.10, "night_e": 1.6})

	_add_static_box(body, Vector3(0.0, 7.0, 0.0), Vector3(26.0, 14.0, 46.0), concrete)
	_add_mesh_box(body, Vector3(0.0, 13.2, 0.0), Vector3(26.6, 1.6, 46.6), police_blue)
	_add_mesh_box(body, Vector3(13.4, 12.2, 0.0), Vector3(0.20, 0.24, 46.4), blue_n)
	_add_mesh_box(body, Vector3(14.5, 4.2, 0.0), Vector3(3.4, 0.55, 14.0), police_blue)
	_add_label_3d(body, Vector3(16.3, 6.2, 0.0), "VCPD · 华盛顿海滩警察局", Color(0.42, 0.82, 1.0), 42, 90.0)
	GameState.building_footprints.append({"rect": Rect2(pos.x - 13.0, pos.z - 23.0, 26.0, 46.0), "color": Color(0.18, 0.28, 0.46)})


func _build_ken_rosenberg_office(parent: Node3D, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "KenRosenbergOffice"
	body.collision_layer = 1
	body.position = pos
	parent.add_child(body)

	var cream := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.95, 0.90, 0.80), Vector3(0.32, 0.32, 0.32), 0.72, 0.02, 0.8, true)
	var coral := _make_mat(Color(0.88, 0.48, 0.46), 0.58, 0.04)
	var awning := _make_mat(Color(0.14, 0.56, 0.68), 0.66, 0.04)
	_add_static_box(body, Vector3(0.0, 5.2, 0.0), Vector3(22.0, 10.4, 30.0), cream)
	_add_mesh_box(body, Vector3(0.0, 10.6, 0.0), Vector3(22.8, 0.75, 30.8), coral)
	_add_mesh_box(body, Vector3(12.2, 3.8, 0.0), Vector3(2.8, 0.45, 14.0), awning)
	_add_label_3d(body, Vector3(13.7, 5.6, 0.0), "K. ROSENBERG & CO. · 罗森伯格律师事务所", Color(1.0, 0.84, 0.36), 36, 90.0)
	GameState.building_footprints.append({"rect": Rect2(pos.x - 11.0, pos.z - 15.0, 22.0, 30.0), "color": Color(0.42, 0.34, 0.26)})


func _build_construction_site(parent: Node3D, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "WashingtonBeachConstructionSite"
	body.collision_layer = 1
	body.position = pos
	parent.add_child(body)

	var raw_conc := AssetLibrary.make_pbr_mat("brushed_concrete", Color(0.64, 0.65, 0.66), Vector3(0.28, 0.28, 0.28), 0.86, 0.04, 0.9, true)
	var crane_red := _make_mat(Color(0.86, 0.20, 0.16), 0.42, 0.48)
	var warn_orange := _make_mat(Color(0.95, 0.46, 0.10), 0.62, 0.08)
	# 4 层裸露混凝土框架楼板与立柱（标志性《遥控直升机炸楼》工地！）
	for fl: int in range(4):
		var fy: float = 0.2 + float(fl) * 5.2
		_add_static_box(body, Vector3(0.0, fy, 0.0), Vector3(24.0, 0.45, 36.0), raw_conc)
		if fl < 3:
			for cx: float in [-10.5, 0.0, 10.5]:
				for cz: float in [-16.0, 0.0, 16.0]:
					_add_static_box(body, Vector3(cx, fy + 2.6, cz), Vector3(0.85, 5.2, 0.85), raw_conc)
	_add_mesh_box(body, Vector3(-12.2, 1.2, 0.0), Vector3(0.25, 2.2, 36.4), warn_orange)
	# 专业镂空钢桁架高空塔吊（4 根立柱主弦杆 + 交叉斜撑 + 玻璃司机室 + 镂空起重臂 + 配重块 + 钢缆吊钩）
	var crane_steel := _make_mat(Color(0.86, 0.24, 0.16), 0.42, 0.46)
	var cab_glass := _make_mat(Color(0.24, 0.56, 0.72), 0.10, 0.45)
	var cable_mat := _make_mat(Color(0.14, 0.15, 0.18), 0.35, 0.82)
	var hook_yellow := _make_mat(Color(0.98, 0.78, 0.14), 0.38, 0.22)
	var cx0: float = -13.5
	var cz0: float = -14.0
	# 塔身底座碰撞 + 4 根垂直桁架主柱
	_add_static_box(body, Vector3(cx0, 1.4, cz0), Vector3(3.2, 2.8, 3.2), raw_conc)
	for ox: float in [-0.95, 0.95]:
		for oz: float in [-0.95, 0.95]:
			_add_mesh_box(body, Vector3(cx0 + ox, 21.5, cz0 + oz), Vector3(0.20, 41.0, 0.20), crane_steel)
	for sec_y: int in range(2, 41, 4):
		var fy_c: float = float(sec_y)
		_add_mesh_box(body, Vector3(cx0, fy_c, cz0 - 0.95), Vector3(1.9, 0.14, 0.14), crane_steel)
		_add_mesh_box(body, Vector3(cx0, fy_c, cz0 + 0.95), Vector3(1.9, 0.14, 0.14), crane_steel)
		_add_mesh_box(body, Vector3(cx0 - 0.95, fy_c, cz0), Vector3(0.14, 0.14, 1.9), crane_steel)
		_add_mesh_box(body, Vector3(cx0 + 0.95, fy_c, cz0), Vector3(0.14, 0.14, 1.9), crane_steel)
		_add_cable_rod(body, Vector3(cx0 - 0.95, fy_c, cz0 + 0.95), Vector3(cx0 + 0.95, fy_c + 4.0, cz0 + 0.95), 0.06, crane_steel)
		_add_cable_rod(body, Vector3(cx0 + 0.95, fy_c, cz0 - 0.95), Vector3(cx0 - 0.95, fy_c + 4.0, cz0 - 0.95), 0.06, crane_steel)
	# 玻璃司机室 + 塔帽拉索 + 镂空起重主臂 + 混凝土配重块 + 悬吊钢索与黄色吊钩
	_add_mesh_box(body, Vector3(cx0 + 1.4, 39.2, cz0 + 1.3), Vector3(2.2, 2.4, 2.1), cab_glass)
	_add_mesh_box(body, Vector3(cx0, 44.2, cz0), Vector3(0.26, 4.8, 0.26), crane_steel)
	for jz: float in [-0.75, 0.75]:
		_add_mesh_box(body, Vector3(4.0, 40.9, cz0 + jz), Vector3(44.0, 0.18, 0.18), crane_steel)
	_add_mesh_box(body, Vector3(4.0, 42.3, cz0), Vector3(44.0, 0.18, 0.18), crane_steel)
	for jx: int in range(-16, 25, 4):
		_add_cable_rod(body, Vector3(float(jx), 40.9, cz0 - 0.75), Vector3(float(jx) + 2.0, 42.3, cz0), 0.055, crane_steel)
		_add_cable_rod(body, Vector3(float(jx), 40.9, cz0 + 0.75), Vector3(float(jx) + 2.0, 42.3, cz0), 0.055, crane_steel)
	_add_cable_rod(body, Vector3(cx0, 46.2, cz0), Vector3(18.0, 42.3, cz0), 0.06, cable_mat)
	_add_cable_rod(body, Vector3(cx0, 46.2, cz0), Vector3(-18.0, 42.3, cz0), 0.06, cable_mat)
	_add_mesh_box(body, Vector3(-19.5, 41.2, cz0), Vector3(4.8, 2.4, 2.4), raw_conc)
	_add_mesh_cyl(body, Vector3(11.0, 32.5, cz0), 0.05, 16.5, cable_mat)
	_add_mesh_box(body, Vector3(11.0, 24.0, cz0), Vector3(0.85, 0.95, 0.65), hook_yellow)
	_add_label_3d(body, Vector3(-13.6, 6.4, 0.0), "AVERY CARRINGTON CONSTRUCTION", Color(1.0, 0.68, 0.18), 32, -90.0)
	GameState.building_footprints.append({"rect": Rect2(pos.x - 12.0, pos.z - 18.0, 24.0, 36.0), "color": Color(0.36, 0.34, 0.30)})


func _build_pole_position_club(parent: Node3D, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "PolePositionClub"
	body.collision_layer = 1
	body.position = pos
	parent.add_child(body)

	var wall := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.88, 0.78, 0.88), Vector3(0.32, 0.32, 0.32), 0.72, 0.02, 0.8, true)
	var dark_plum := _make_mat(Color(0.18, 0.09, 0.22), 0.46, 0.22)
	var velvet_red := _make_mat(Color(0.76, 0.08, 0.20), 0.64, 0.06)
	var brass := _make_mat(Color(0.86, 0.68, 0.24), 0.26, 0.78)
	var club_win := _make_interior_win_mat(Color(1.0, 0.48, 0.84), 0.35)
	var hot_pink := _make_mat(Color(1.0, 0.22, 0.74), 0.18, 0.12, Color(1.0, 0.18, 0.72), 0.0)
	_sign_mats.append({"mat": hot_pink, "day_e": 0.14, "night_e": 2.1})
	var cyan_n := _make_mat(Color(0.14, 0.94, 0.98), 0.18, 0.12, Color(0.10, 0.92, 0.98), 0.0)
	_sign_mats.append({"mat": cyan_n, "day_e": 0.12, "night_e": 1.85})

	_add_static_box(body, Vector3(0.0, 4.8, 0.0), Vector3(26.0, 9.6, 38.0), wall)
	_add_mesh_box(body, Vector3(0.0, 9.8, 0.0), Vector3(26.6, 0.55, 38.6), dark_plum)
	_add_mesh_box(body, Vector3(0.0, 10.18, 0.0), Vector3(26.8, 0.24, 38.8), hot_pink)
	# Art Deco 紫色竖向壁柱与荧光条 + 东侧迎街红毯门廊、霓虹双开门、灯箱海报橱窗与黄铜围栏柱
	for pz: float in [-16.0, -8.5, 8.5, 16.0]:
		_add_mesh_box(body, Vector3(13.25, 4.8, pz), Vector3(0.55, 9.6, 1.25), dark_plum)
		_add_mesh_box(body, Vector3(13.56, 4.8, pz), Vector3(0.12, 8.8, 0.18), hot_pink)
	for wz: float in [-12.2, 12.2]:
		_add_mesh_box(body, Vector3(13.10, 3.6, wz), Vector3(0.24, 3.8, 5.0), dark_plum)
		_add_mesh_box(body, Vector3(13.20, 3.6, wz), Vector3(0.12, 3.2, 4.4), club_win)
	# 俱乐部双开大门 + 红毯 + 门廊雨篷支柱
	_add_mesh_box(body, Vector3(13.12, 2.0, 0.0), Vector3(0.32, 4.0, 5.2), dark_plum)
	_add_mesh_box(body, Vector3(13.24, 1.9, -1.1), Vector3(0.14, 3.5, 1.8), velvet_red)
	_add_mesh_box(body, Vector3(13.24, 1.9, 1.1), Vector3(0.14, 3.5, 1.8), velvet_red)
	_add_mesh_box(body, Vector3(13.34, 1.8, -0.35), Vector3(0.08, 0.72, 0.08), brass)
	_add_mesh_box(body, Vector3(13.34, 1.8, 0.35), Vector3(0.08, 0.72, 0.08), brass)
	_add_mesh_box(body, Vector3(15.6, 0.05, 0.0), Vector3(5.2, 0.06, 4.2), velvet_red)
	_add_mesh_box(body, Vector3(14.8, 4.2, 0.0), Vector3(3.8, 0.48, 16.0), dark_plum)
	_add_mesh_box(body, Vector3(16.75, 4.2, 0.0), Vector3(0.18, 0.22, 16.2), cyan_n)
	for cz: float in [-6.8, 6.8]:
		_add_static_cyl(body, Vector3(16.2, 2.1, cz), 0.24, 4.2, dark_plum)
	_build_atlas_sign(body, Vector3(13.3, 7.0, 0.0), Vector2(11.6, 3.5), 90.0, "res://assets/textures/custom/neon_signs_atlas.png", "res://assets/textures/custom/neon_signs_emissive.png", 2, 4, 2, 2.3)
	GameState.building_footprints.append({"rect": Rect2(pos.x - 13.0, pos.z - 19.0, 26.0, 38.0), "color": Color(0.46, 0.20, 0.38)})


func _build_ocean_beach_lighthouse(parent: Node3D, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "OceanBeachLighthouse"
	body.collision_layer = 1
	body.position = pos
	parent.add_child(body)

	var white_m := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.96, 0.95, 0.93), Vector3(0.4, 0.4, 0.4), 0.68, 0.02, 0.7, true)
	var red_m := _make_mat(Color(0.86, 0.16, 0.18), 0.56, 0.06)
	var dark_iron := _make_mat(Color(0.16, 0.18, 0.22), 0.36, 0.72)
	var beacon_m := _make_mat(Color(1.0, 0.94, 0.68), 0.12, 0.10, Color(1.0, 0.88, 0.46), 3.6)

	# 经典红白环纹圆柱海滩灯塔（高度 30m）
	_add_static_cyl(body, Vector3(0.0, 3.0, 0.0), 4.6, 6.0, white_m)
	_add_static_cyl(body, Vector3(0.0, 9.0, 0.0), 4.1, 6.0, red_m)
	_add_static_cyl(body, Vector3(0.0, 15.0, 0.0), 3.6, 6.0, white_m)
	_add_static_cyl(body, Vector3(0.0, 21.0, 0.0), 3.2, 6.0, red_m)
	_add_mesh_cyl(body, Vector3(0.0, 24.4, 0.0), 4.2, 0.7, dark_iron)
	_add_mesh_cyl(body, Vector3(0.0, 26.8, 0.0), 2.5, 4.2, beacon_m)
	_add_mesh_cyl(body, Vector3(0.0, 29.6, 0.0), 2.8, 1.4, red_m)
	_add_label_3d(body, Vector3(-4.8, 5.0, 0.0), "OCEAN BEACH LIGHTHOUSE", Color(1.0, 0.84, 0.46), 32, -90.0)


func _build_star_island_villas() -> void:
	var star_root := Node3D.new()
	star_root.name = "StarfishIslandAndVercettiEstate"
	add_child(star_root)

	# 1. 海星岛核心地标：维尔切蒂庄园 / 迪亚兹豪宅 (Vercetti Estate / Diaz's Mansion, X = 10, Z = -62)
	_build_vercetti_estate_mansion(star_root, Vector3(10.0, 0.0, -62.0))

	# 2. 海星岛南侧两座经典富豪庄园别墅
	var villas: Array[Dictionary] = [
		{"pos": Vector3(-24.0, 0.0, 58.0),  "neon": Color(1.0, 0.72, 0.24), "seed": 23.0},
		{"pos": Vector3(44.0, 0.0, 58.0),   "neon": Color(0.32, 0.84, 1.0), "seed": 24.0},
	]
	var white_stucco := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.95, 0.94, 0.91), Vector3(0.32, 0.32, 0.32), 0.62, 0.04, 0.7, true)
	var deck_wood := AssetLibrary.make_pbr_mat("wood_planks", Color(0.84, 0.72, 0.56), Vector3(0.45, 0.45, 0.45), 0.72, 0.02, 0.85, true)
	var pool_water := _make_mat(Color(0.08, 0.72, 0.84), 0.08, 0.15)
	pool_water.clearcoat_enabled = true
	pool_water.clearcoat = 1.0
	var pool_rim := AssetLibrary.make_pbr_mat("brushed_concrete", Color(0.90, 0.89, 0.86), Vector3(0.4, 0.4, 0.4), 0.65, 0.04, 0.6, true)
	for v: Dictionary in villas:
		var vpos: Vector3 = v["pos"]
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.position = vpos
		star_root.add_child(body)

		var fmat := _make_facade_mat(Color(0.95, 0.94, 0.92), Color(0.10, 0.24, 0.36), v["neon"], 0.68, 0.75, float(v["seed"]))
		var nmat := _make_mat(v["neon"].lerp(Color.WHITE, 0.35), 0.24, 0.12, v["neon"], 0.0)
		_sign_mats.append({"mat": nmat, "day_e": 0.04, "night_e": 1.35})
		_add_static_cyl(body, Vector3(0.0, 5.5, 0.0), 10.5, 11.0, fmat)
		_add_static_box(body, Vector3(0.0, 3.6, 0.0), Vector3(26.0, 7.2, 14.0), fmat)
		_add_mesh_cyl(body, Vector3(0.0, 11.2, 0.0), 11.2, 0.55, white_stucco)
		_add_mesh_cyl(body, Vector3(0.0, 11.55, 0.0), 11.26, 0.14, nmat)
		_add_mesh_box(body, Vector3(0.0, 7.35, 0.0), Vector3(26.6, 0.38, 14.6), white_stucco)
		var pool_z: float = 14.5
		_add_mesh_box(body, Vector3(0.0, 0.08, pool_z), Vector3(17.0, 0.16, 9.6), deck_wood)
		_add_mesh_box(body, Vector3(0.0, 0.18, pool_z), Vector3(12.8, 0.12, 6.2), pool_rim)
		_add_mesh_box(body, Vector3(0.0, 0.22, pool_z), Vector3(11.8, 0.08, 5.2), pool_water)

		GameState.building_footprints.append({
			"rect": Rect2(vpos.x - 13.0, vpos.z - 10.5, 26.0, 21.0),
			"color": Color(0.30, 0.34, 0.38)
		})
		_build_palm_tree(star_root, vpos + Vector3(-14.5, 0.0, -11.0), 1.08)
		_build_palm_tree(star_root, vpos + Vector3(14.5, 0.0, 11.0), 1.05)
		_place_glb_prop(star_root, "res://assets/models/props/beach_chair.glb", vpos + Vector3(-7.0, 0.16, pool_z + 1.5), 0.78, 0.0, 95.0)
		_place_glb_prop(star_root, "res://assets/models/props/patio_umbrella.glb", vpos + Vector3(7.2, 0.16, pool_z), 2.75, 25.0, 105.0)


func _build_vercetti_estate_mansion(parent: Node3D, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "VercettiEstateMansion"
	body.collision_layer = 1
	body.position = pos
	parent.add_child(body)

	var cream := StandardMaterial3D.new()
	cream.albedo_color = Color(0.98, 0.92, 0.80)
	cream.roughness = 0.68
	cream.metallic = 0.02
	cream.uv1_triplanar = true
	cream.uv1_scale = Vector3(0.26, 0.26, 0.26)
	if ResourceLoader.exists("res://assets/textures/white_stucco_02/nor_gl.png"):
		cream.normal_enabled = true
		cream.normal_texture = load("res://assets/textures/white_stucco_02/nor_gl.png") as Texture2D
		cream.normal_scale = 0.55
	var marble := _make_mat(Color(0.95, 0.93, 0.88), 0.38, 0.06)
	var terracotta := AssetLibrary.make_pbr_mat("roof_tiles", Color(0.76, 0.34, 0.22), Vector3(0.45, 0.45, 0.45), 0.68, 0.04, 0.78, true)
	var frame_bronze := _make_mat(Color(0.20, 0.16, 0.12), 0.34, 0.66)
	var warm_win := StandardMaterial3D.new()
	warm_win.roughness = 0.14
	warm_win.metallic = 0.18
	var mansion_win_tex: Texture2D = AssetLibrary.get_tex("res://assets/textures/custom/interior_atlas.png")
	if mansion_win_tex != null:
		warm_win.albedo_texture = mansion_win_tex
		warm_win.albedo_color = Color(0.94, 0.88, 0.80)
		warm_win.uv1_scale = Vector3(0.25, 0.25, 1.0)
		warm_win.uv1_offset = Vector3(0.25, 0.25, 0.0)
		warm_win.emission_enabled = true
		warm_win.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		warm_win.emission_texture = mansion_win_tex
		warm_win.emission = Color(1.0, 0.86, 0.62)
		warm_win.emission_energy_multiplier = 0.45
	else:
		warm_win.albedo_color = Color(0.92, 0.80, 0.56)
	var water_m := _make_mat(Color(0.10, 0.78, 0.92), 0.06, 0.16)
	var lawn_m := AssetLibrary.make_pbr_mat("coast_sand_01", Color(0.22, 0.50, 0.20), Vector3(0.28, 0.28, 0.28), 0.90, 0.0, 0.65, true)
	var hedge_m := AssetLibrary.make_pbr_mat("coast_sand_01", Color(0.12, 0.36, 0.15), Vector3(0.55, 0.55, 0.55), 0.90, 0.0, 0.75, true)
	var gravel_m := AssetLibrary.make_pbr_mat("concrete_pavers_02", Color(0.92, 0.87, 0.78), Vector3(0.55, 0.55, 0.55), 0.70, 0.02, 0.55, true)
	var iron_gate := _make_mat(Color(0.14, 0.14, 0.16), 0.32, 0.82)
	var gold_trim := _make_mat(Color(0.90, 0.74, 0.30), 0.22, 0.88)

	# 1. 意大利复兴式三翼庄园主楼 + 真正四坡红陶瓦屋顶 + 屋脊收边
	_add_static_box(body, Vector3(0.0, 8.8, 0.0), Vector3(36.0, 17.6, 26.0), cream)
	_add_static_box(body, Vector3(-24.0, 6.2, 4.0), Vector3(14.0, 12.4, 22.0), cream)
	_add_static_box(body, Vector3(24.0, 6.2, 4.0), Vector3(14.0, 12.4, 22.0), cream)
	# 主楼与双翼多层台阶红陶瓦坡顶（彻底告别扁平板块顶！）
	for tier: int in range(4):
		var tf: float = float(tier)
		_add_mesh_box(body, Vector3(0.0, 18.0 + tf * 0.78, 0.0), Vector3(38.8 - tf * 3.8, 0.82, 28.6 - tf * 3.4), terracotta)
	for side_w: float in [-24.0, 24.0]:
		for wt: int in range(3):
			var wtf: float = float(wt)
			_add_mesh_box(body, Vector3(side_w, 12.7 + wtf * 0.74, 4.0), Vector3(16.0 - wtf * 2.8, 0.78, 24.0 - wtf * 2.8), terracotta)
		# 双翼窗户与阳台上檐
		for wz_f: float in [-2.0, 4.0, 10.0]:
			_add_mesh_box(body, Vector3(side_w + signf(side_w) * 7.06, 8.2, wz_f), Vector3(0.14, 3.2, 2.4), frame_bronze)
			_add_mesh_box(body, Vector3(side_w + signf(side_w) * 7.10, 8.2, wz_f), Vector3(0.08, 2.9, 2.1), warm_win)
		_add_mesh_box(body, Vector3(side_w, 8.4, 15.08), Vector3(3.4, 3.6, 0.16), frame_bronze)
		_add_mesh_box(body, Vector3(side_w, 8.4, 15.12), Vector3(3.0, 3.2, 0.10), warm_win)
		_add_mesh_box(body, Vector3(side_w, 3.4, 15.08), Vector3(3.4, 3.2, 0.16), frame_bronze)
		_add_mesh_box(body, Vector3(side_w, 3.4, 15.12), Vector3(3.0, 2.8, 0.10), warm_win)
	# 2. 六根古典罗马汉白玉柱廊门厅 + 山花楣梁 + 顶部栏杆
	for cx: float in [-10.0, -6.0, -2.0, 2.0, 6.0, 10.0]:
		_add_static_cyl(body, Vector3(cx, 6.8, 15.2), 0.65, 13.6, marble)
		_add_mesh_box(body, Vector3(cx, 13.4, 15.2), Vector3(1.65, 0.45, 1.65), marble)
		_add_mesh_box(body, Vector3(cx, 0.55, 15.2), Vector3(1.65, 0.55, 1.65), marble)
	_add_static_box(body, Vector3(0.0, 14.0, 15.2), Vector3(24.4, 1.25, 5.6), marble)
	_add_mesh_box(body, Vector3(0.0, 15.2, 15.2), Vector3(23.6, 0.95, 5.2), cream)
	_add_mesh_box(body, Vector3(0.0, 15.75, 17.8), Vector3(24.2, 0.24, 0.24), gold_trim)
	# 正立面雕花青铜框暖光大拱窗与豪宅雕花红木大门
	for wx: float in [-12.0, -4.0, 4.0, 12.0]:
		_add_mesh_box(body, Vector3(wx, 9.6, 13.06), Vector3(3.15, 4.5, 0.18), frame_bronze)
		_add_mesh_box(body, Vector3(wx, 9.6, 13.12), Vector3(2.75, 4.1, 0.12), warm_win)
		_add_mesh_box(body, Vector3(wx, 3.8, 13.06), Vector3(3.15, 3.9, 0.18), frame_bronze)
		_add_mesh_box(body, Vector3(wx, 3.8, 13.12), Vector3(2.75, 3.5, 0.12), warm_win)
	_add_mesh_box(body, Vector3(0.0, 3.2, 13.08), Vector3(4.2, 4.8, 0.22), _make_mat(Color(0.36, 0.18, 0.10), 0.42, 0.12))
	# 3. 标志性左右对称汉白玉大阶梯与石栏杆
	_add_static_box(body, Vector3(0.0, 0.85, 17.8), Vector3(12.6, 1.7, 5.6), marble)
	for st_i: int in range(4):
		var sf: float = float(st_i)
		_add_static_box(body, Vector3(-7.6 - sf * 1.1, 0.35 + (3.0 - sf) * 0.32, 19.8 + sf * 0.5), Vector3(3.6, 0.42, 3.8), marble)
		_add_static_box(body, Vector3(7.6 + sf * 1.1, 0.35 + (3.0 - sf) * 0.32, 19.8 + sf * 0.5), Vector3(3.6, 0.42, 3.8), marble)
	# 4. 庄园前院修剪草坪、石板回旋车道、低矮灌木绿篱与三层汉白玉喷泉（清晰抬高至地坪之上）
	var lawn_mi := _add_mesh_box(body, Vector3(0.0, 0.09, 34.0), Vector3(74.0, 0.06, 36.0), lawn_m)
	lawn_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var drive_mi := _add_mesh_cyl(body, Vector3(0.0, 0.115, 34.0), 16.5, 0.05, gravel_m)
	drive_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var drive_in := _add_mesh_box(body, Vector3(0.0, 0.115, 52.0), Vector3(12.0, 0.05, 18.0), gravel_m)
	drive_in.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for hx_h: float in [-24.0, 24.0]:
		_add_mesh_box(body, Vector3(hx_h, 0.72, 24.0), Vector3(14.0, 1.35, 1.4), hedge_m)
		_add_mesh_box(body, Vector3(hx_h, 0.72, 46.0), Vector3(18.0, 1.35, 1.4), hedge_m)
	# 锻铁庄园大门石柱（位于前院南侧 Z=+51）
	for gx_p: float in [-7.2, 7.2]:
		_add_static_box(body, Vector3(gx_p, 2.2, 51.0), Vector3(1.5, 4.4, 1.5), marble)
		_add_mesh_box(body, Vector3(gx_p, 4.6, 51.0), Vector3(1.85, 0.38, 1.85), gold_trim)
	_add_mesh_box(body, Vector3(-21.0, 1.6, 51.0), Vector3(26.0, 2.8, 0.25), iron_gate)
	_add_mesh_box(body, Vector3(21.0, 1.6, 51.0), Vector3(26.0, 2.8, 0.25), iron_gate)
	# 三层汉白玉喷泉
	_add_static_cyl(body, Vector3(0.0, 0.55, 34.0), 7.6, 1.1, marble)
	_add_mesh_cyl(body, Vector3(0.0, 0.98, 34.0), 6.6, 0.32, water_m)
	_add_static_cyl(body, Vector3(0.0, 2.4, 34.0), 1.3, 3.8, marble)
	_add_mesh_cyl(body, Vector3(0.0, 3.3, 34.0), 3.4, 0.36, marble)
	_add_mesh_cyl(body, Vector3(0.0, 4.5, 34.0), 1.8, 0.28, marble)
	_add_mesh_cyl(body, Vector3(0.0, 5.1, 34.0), 0.45, 0.9, gold_trim)
	# 豪宅后院泳池
	_add_mesh_box(body, Vector3(0.0, 0.20, -24.0), Vector3(22.0, 0.25, 11.0), marble)
	_add_mesh_box(body, Vector3(0.0, 0.28, -24.0), Vector3(20.0, 0.12, 9.0), water_m)
	_add_label_3d(body, Vector3(0.0, 16.6, 18.0), "VERCETTI ESTATE · 维尔切蒂庄园", Color(1.0, 0.82, 0.38), 40, 0.0)

	for px: float in [-34.0, -22.0, 22.0, 34.0]:
		_build_palm_tree(parent, pos + Vector3(px, 0.0, 26.0), 1.15)
		_build_palm_tree(parent, pos + Vector3(px, 0.0, -22.0), 1.10)
	GameState.building_footprints.append({"rect": Rect2(pos.x - 32.0, pos.z - 16.0, 64.0, 34.0), "color": Color(0.56, 0.42, 0.28)})


func _build_leaf_links_and_prawn_island() -> void:
	var mid_root := Node3D.new()
	mid_root.name = "LeafLinksAndPrawnIsland"
	add_child(mid_root)

	# 1. 绿叶高尔夫俱乐部 (Leaf Links Country Club, X: 26..118, Z: -224..-132)
	var golf := StaticBody3D.new()
	golf.name = "LeafLinksGolfCourse"
	golf.collision_layer = 1
	mid_root.add_child(golf)
	var fairway_m := AssetLibrary.make_pbr_mat("coast_sand_01", Color(0.20, 0.56, 0.24), Vector3(0.24, 0.24, 0.24), 0.86, 0.0, 0.55, true)
	var green_m := AssetLibrary.make_pbr_mat("coast_sand_01", Color(0.28, 0.68, 0.30), Vector3(0.32, 0.32, 0.32), 0.78, 0.0, 0.45, true)
	var bunker_m := AssetLibrary.make_pbr_mat("coast_sand_01", Color(0.94, 0.87, 0.68), Vector3(0.4, 0.4, 0.4), 0.92, 0.0, 0.7, true)
	var pond_m := _make_mat(Color(0.08, 0.62, 0.74), 0.10, 0.14)
	var club_wall := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.97, 0.94, 0.88), Vector3(0.35, 0.35, 0.35), 0.68, 0.02, 0.7, true)
	var club_roof := _make_mat(Color(0.14, 0.48, 0.36), 0.58, 0.08)
	var club_trim := _make_mat(Color(0.24, 0.18, 0.14), 0.46, 0.24)
	var club_win := _make_interior_win_mat(Color(1.0, 0.94, 0.82), 0.22)
	var flag_pole := _make_mat(Color(0.95, 0.95, 0.98), 0.25, 0.55)
	var flag_red := _make_mat(Color(0.96, 0.18, 0.30), 0.45, 0.05)

	# 俱乐部热带度假会所 (X = 96, Z = -175)：白墙柱廊游廊 + 全景玻璃窗 + 阶梯翠绿坡顶
	_add_static_box(golf, Vector3(96.0, 3.8, -175.0), Vector3(18.0, 7.6, 24.0), club_wall)
	_add_mesh_box(golf, Vector3(96.0, 8.0, -175.0), Vector3(22.4, 0.85, 28.4), club_roof)
	_add_mesh_box(golf, Vector3(96.0, 9.0, -175.0), Vector3(16.0, 1.3, 21.0), club_roof)
	for side_x: float in [-1.0, 1.0]:
		var wx_c: float = 96.0 + side_x * 9.08
		for wz_c: float in [-182.0, -175.0, -168.0]:
			_add_mesh_box(golf, Vector3(wx_c, 3.8, wz_c), Vector3(0.22, 3.8, 4.6), club_trim)
			_add_mesh_box(golf, Vector3(wx_c + side_x * 0.08, 3.8, wz_c), Vector3(0.12, 3.3, 4.1), club_win)
		for cz_c: float in [-186.5, -179.0, -171.0, -163.5]:
			_add_static_cyl(golf, Vector3(96.0 + side_x * 10.6, 3.8, cz_c), 0.34, 7.6, club_wall)
	GameState.building_footprints.append({"rect": Rect2(87.0, -187.0, 18.0, 24.0), "color": Color(0.22, 0.46, 0.32)})

	# 球道草坪带 + 水障碍人工湖 + 4 个果岭、沙坑与红旗杆
	var fw_strip := _add_mesh_box(golf, Vector3(60.0, 0.04, -178.0), Vector3(58.0, 0.04, 76.0), fairway_m)
	fw_strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pond_mi := _add_mesh_cyl(golf, Vector3(68.0, 0.055, -164.0), 9.5, 0.05, pond_m)
	pond_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for gp: Vector3 in [Vector3(50.0, 0.075, -152.0), Vector3(50.0, 0.075, -204.0), Vector3(76.0, 0.075, -204.0), Vector3(42.0, 0.075, -178.0)]:
		var g_cyl := _add_mesh_cyl(golf, gp, 10.8, 0.06, green_m)
		g_cyl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var b_cyl := _add_mesh_cyl(golf, gp + Vector3(8.5, -0.01, 5.5), 4.6, 0.05, bunker_m)
		b_cyl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_add_mesh_cyl(golf, gp + Vector3(0.0, 1.8, 0.0), 0.06, 3.6, flag_pole)
		_add_mesh_box(golf, gp + Vector3(0.55, 3.3, 0.0), Vector3(1.1, 0.65, 0.08), flag_red)
	for tp_g: Vector3 in [Vector3(34.0, 0.0, -142.0), Vector3(34.0, 0.0, -214.0), Vector3(84.0, 0.0, -142.0), Vector3(108.0, 0.0, -212.0), Vector3(64.0, 0.0, -142.0), Vector3(36.0, 0.0, -166.0)]:
		_build_palm_tree(mid_root, tp_g, 1.08)

	# 2. 虾岛：星际环球电影制片厂 (InterGlobal Films Studio, Prawn Island, X = 10, Z = -318)
	var studio := StaticBody3D.new()
	studio.name = "InterGlobalFilmsStudio"
	studio.collision_layer = 1
	mid_root.add_child(studio)
	var stage_wall := AssetLibrary.make_pbr_mat("brushed_concrete", Color(0.88, 0.84, 0.78), Vector3(0.25, 0.25, 0.25), 0.76, 0.05, 0.85, true)
	var stage_roof := _make_mat(Color(0.30, 0.36, 0.44), 0.54, 0.38)
	var hanger_door := _make_mat(Color(0.22, 0.26, 0.30), 0.50, 0.62)
	var tower_cyan := _make_mat(Color(0.14, 0.88, 0.94), 0.36, 0.18)
	var studio_steel := _make_mat(Color(0.26, 0.28, 0.32), 0.44, 0.72)

	# 1 号与 2 号巨型拱顶摄影棚 + 巨型片场电动移门 + 屋顶拱壳 + 经典电影厂水塔 + 入口拱门霓虹灯牌
	for sx_s: float in [-16.0, 30.0]:
		_add_static_box(studio, Vector3(sx_s, 7.5, -318.0), Vector3(28.0, 15.0, 40.0), stage_wall)
		var arch := MeshInstance3D.new()
		var ac_s := CylinderMesh.new()
		ac_s.top_radius = 14.0
		ac_s.bottom_radius = 14.0
		ac_s.height = 40.4
		ac_s.radial_segments = 18
		arch.mesh = ac_s
		arch.rotation_degrees.x = 90.0
		arch.scale = Vector3(1.0, 1.0, 0.30)
		arch.position = Vector3(sx_s, 15.0, -318.0)
		arch.material_override = stage_roof
		studio.add_child(arch)
		# 南向巨型摄影棚滑轨铁门 + 侧立面工业壁柱
		_add_mesh_box(studio, Vector3(sx_s, 4.6, -297.8), Vector3(12.0, 9.2, 0.45), hanger_door)
		_add_mesh_box(studio, Vector3(sx_s, 9.6, -297.6), Vector3(13.6, 0.55, 0.8), tower_cyan)
		for sz_p: float in [-332.0, -322.0, -312.0, -302.0]:
			_add_mesh_box(studio, Vector3(sx_s - 14.2, 7.5, sz_p), Vector3(0.55, 15.0, 0.95), stage_roof)
			_add_mesh_box(studio, Vector3(sx_s + 14.2, 7.5, sz_p), Vector3(0.55, 15.0, 0.95), stage_roof)
	# 标志性片场水塔
	for lx: float in [4.5, 11.5]:
		for lz: float in [-342.0, -335.0]:
			_add_static_cyl(studio, Vector3(lx, 9.0, lz), 0.36, 18.0, studio_steel)
	_add_static_cyl(studio, Vector3(8.0, 21.0, -338.5), 5.6, 7.2, tower_cyan)
	_add_mesh_cyl(studio, Vector3(8.0, 25.4, -338.5), 5.9, 1.6, stage_roof)
	# 入口大门拱廊（面朝北跨海桥 Z = -260）+ 贴门廊 INTERGLOBAL FILMS 霓虹灯牌
	_add_static_box(studio, Vector3(-2.0, 4.5, -280.0), Vector3(2.2, 9.0, 2.2), stage_wall)
	_add_static_box(studio, Vector3(18.0, 4.5, -280.0), Vector3(2.2, 9.0, 2.2), stage_wall)
	_add_static_box(studio, Vector3(8.0, 8.6, -280.0), Vector3(22.4, 2.0, 2.6), tower_cyan)
	_build_atlas_sign(studio, Vector3(8.0, 8.6, -278.5), Vector2(13.0, 3.4), 0.0, "res://assets/textures/custom/neon_signs_atlas_2.png", "res://assets/textures/custom/neon_signs_emissive_2.png", 2, 4, 5, 2.1)
	GameState.building_footprints.append({"rect": Rect2(-30.0, -338.0, 28.0, 40.0), "color": Color(0.32, 0.34, 0.38)})
	GameState.building_footprints.append({"rect": Rect2(16.0, -338.0, 28.0, 40.0), "color": Color(0.32, 0.34, 0.38)})


func _build_downtown_and_midtown() -> void:
	var dt_root := Node3D.new()
	dt_root.name = "WestMainlandDistricts"
	add_child(dt_root)

	# 1. 市中心军火店 (Downtown Ammu-Nation) 与小哈瓦那/阳光车行喷漆行 (Little Havana Pay 'n' Spray)
	_build_shop_building(
		dt_root,
		Vector3(-200.0, 0.0, -56.0),
		Vector3(-176.0, 0.0, -56.0),
		"AmmuNationDowntown",
		"AMMU-NATION · 市中心军火总店",
		"ammu_nation",
		250,
		Color(1.0, 0.28, 0.26),
		90.0
	)
	_build_pay_n_spray_garage(
		dt_root,
		Vector3(-174.5, 0.0, 58.0),
		90.0,
		"LittleHavanaPayNSpray",
		"PAY 'N' SPRAY · 小哈瓦那喷漆行",
		Color(1.0, 0.28, 0.78)
	)

	# 2. 市中心标志性地标：海曼纪念体育场 (Hyman Memorial Stadium, X = -450, Z = -350)
	_build_hyman_stadium(dt_root, Vector3(-450.0, 0.0, -350.0))

	# 3. 小海地经典产业地标：印钞厂 (Print Works, X = -448, Z = -65) 与考夫曼出租车行 (Kaufman Cabs, X = -315, Z = -65)
	_build_print_works(dt_root, Vector3(-448.0, 0.0, -65.0))
	_build_kaufman_cabs(dt_root, Vector3(-315.0, 0.0, -65.0))

	# 4. 小哈瓦那经典地标：大腐败银行 (El Banco Corrupto Grande, X = -205, Z = 65)、阳光车行 (Sunshine Autos, X = -315, Z = 195)、罗宾娜咖啡馆 (Cafe Robina, X = -205, Z = 195)、樱桃波普冰淇淋厂 (Cherry Popper, X = -450, Z = 195)
	_build_el_banco_bank(dt_root, Vector3(-205.0, 0.0, 65.0))
	_build_sunshine_autos(dt_root, Vector3(-315.0, 0.0, 195.0))
	_build_cafe_robina(dt_root, Vector3(-205.0, 0.0, 195.0))
	_build_cherry_popper_factory(dt_root, Vector3(-450.0, 0.0, 195.0))

	# 5. 小海地与小哈瓦那低矮加勒比彩色街区民居与棕榈林（彻底消除西岛大块空地沙漠感！）
	_build_little_haiti_cottages(dt_root, Vector3(-450.0, 0.0, 65.0))
	_build_little_haiti_cottages(dt_root, Vector3(-315.0, 0.0, 65.0))
	_build_little_haiti_cottages(dt_root, Vector3(-382.0, 0.0, -65.0))
	_build_little_haiti_cottages(dt_root, Vector3(-382.0, 0.0, 195.0))
	for wp_p: Vector3 in [
		Vector3(-344.0, 0.0, -40.0), Vector3(-286.0, 0.0, -40.0), Vector3(-344.0, 0.0, 224.0),
		Vector3(-286.0, 0.0, 224.0), Vector3(-415.0, 0.0, -35.0), Vector3(-355.0, 0.0, 155.0),
	]:
		_build_palm_tree(dt_root, wp_p, 1.04)

	# 6. 市中心北段 (Downtown) 摩天楼群与 VCN 新闻大厦
	var cylindrical_landmarks: Array[Dictionary] = [
		{"pos": Vector3(-198.0, 0.0, -195.0), "r": 21.0, "h": 92.0,  "col": Color(0.16, 0.24, 0.36), "neon": Color(0.05, 0.94, 0.96)},
		{"pos": Vector3(-198.0, 0.0, -350.0), "r": 19.0, "h": 78.0,  "col": Color(0.20, 0.28, 0.40), "neon": Color(0.36, 0.82, 1.0)},
		{"pos": Vector3(-450.0, 0.0, -195.0), "r": 20.0, "h": 82.0,  "col": Color(0.18, 0.22, 0.34), "neon": Color(1.0, 0.58, 0.20)},
	]
	var s_id: float = 30.0
	for cl: Dictionary in cylindrical_landmarks:
		_build_cylindrical_wave_tower(dt_root, cl["pos"], float(cl["r"]), float(cl["h"]), cl["col"], cl["neon"], s_id)
		s_id += 1.7

	var setback_towers: Array[Dictionary] = [
		{"pos": Vector3(-315.0, 0.0, -195.0), "sz": Vector3(44.0, 108.0, 42.0), "col": Color(0.15, 0.20, 0.30), "neon": Color(0.08, 0.95, 0.90)},
		{"pos": Vector3(-315.0, 0.0, -350.0), "sz": Vector3(42.0, 96.0, 40.0),  "col": Color(0.18, 0.23, 0.34), "neon": Color(1.0, 0.28, 0.74)},
		{"pos": Vector3(-202.0, 0.0, -96.0),  "sz": Vector3(42.0, 46.0, 28.0),  "col": Color(0.20, 0.25, 0.34), "neon": Color(0.16, 0.88, 0.98)},
	]
	for st_info: Dictionary in setback_towers:
		_build_sculpted_skyscraper(dt_root, st_info["pos"], st_info["sz"], st_info["col"], st_info["neon"], s_id)
		s_id += 2.1
	_add_label_3d(dt_root, Vector3(-315.0, 28.0, -329.0), "VCN · VICE CITY NEWS", Color(1.0, 0.34, 0.78), 46, 0.0)


func _build_hyman_stadium(parent: Node3D, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "HymanMemorialStadium"
	body.collision_layer = 1
	body.position = pos
	parent.add_child(body)

	var conc := AssetLibrary.make_pbr_mat("brushed_concrete", Color(0.88, 0.88, 0.90), Vector3(0.2, 0.2, 0.2), 0.72, 0.06, 0.75, true)
	var dome_m := _make_mat(Color(0.94, 0.93, 0.96), 0.45, 0.14)
	var cyan_n := _make_mat(Color(0.12, 0.94, 0.98), 0.18, 0.12, Color(0.10, 0.92, 0.98), 0.0)
	_sign_mats.append({"mat": cyan_n, "day_e": 0.10, "night_e": 1.8})
	var pink_n := _make_mat(Color(1.0, 0.28, 0.76), 0.18, 0.12, Color(1.0, 0.24, 0.74), 0.0)
	_sign_mats.append({"mat": pink_n, "day_e": 0.10, "night_e": 1.8})

	_add_static_cyl(body, Vector3(0.0, 9.0, 0.0), 42.0, 18.0, conc)
	var dome := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 40.5
	sm.height = 24.0
	sm.radial_segments = 28
	sm.rings = 10
	dome.mesh = sm
	dome.position = Vector3(0.0, 18.0, 0.0)
	dome.material_override = dome_m
	body.add_child(dome)
	_add_mesh_cyl(body, Vector3(0.0, 18.2, 0.0), 42.8, 0.55, cyan_n)
	_add_mesh_cyl(body, Vector3(0.0, 10.5, 0.0), 42.6, 0.40, pink_n)
	_add_label_3d(body, Vector3(0.0, 14.5, 43.2), "HYMAN MEMORIAL STADIUM · 海曼纪念体育场", Color(1.0, 0.44, 0.84), 52, 0.0)
	GameState.building_footprints.append({"rect": Rect2(pos.x - 42.0, pos.z - 42.0, 84.0, 84.0), "color": Color(0.32, 0.34, 0.42)})


func _build_print_works(parent: Node3D, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "PrintWorksFactory"
	body.collision_layer = 1
	body.position = pos
	parent.add_child(body)

	var wall := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.88, 0.85, 0.78), Vector3(0.28, 0.28, 0.28), 0.76, 0.02, 0.8, true)
	var brick_base := _make_mat(Color(0.56, 0.34, 0.26), 0.82, 0.04)
	var green_trim := _make_mat(Color(0.16, 0.56, 0.34), 0.54, 0.10)
	var roof_m := _make_mat(Color(0.30, 0.34, 0.38), 0.64, 0.32)
	var steel := _make_mat(Color(0.22, 0.25, 0.28), 0.46, 0.64)
	var fact_win := _make_interior_win_mat(Color(0.96, 0.94, 0.84), 0.22)
	_add_static_box(body, Vector3(0.0, 6.0, 0.0), Vector3(42.0, 12.0, 38.0), wall)
	_add_mesh_box(body, Vector3(0.0, 1.4, 0.0), Vector3(42.4, 2.8, 38.4), brick_base)
	for sx: float in [-12.0, 0.0, 12.0]:
		var saw := _add_mesh_box(body, Vector3(sx, 13.4, 0.0), Vector3(11.0, 2.8, 37.6), roof_m)
		saw.rotation_degrees.z = 14.0
	_add_mesh_box(body, Vector3(0.0, 11.4, 0.0), Vector3(42.6, 1.3, 38.6), green_trim)
	# 厂房高窗、工业砖柱、卸货卷帘门与烟囱通风管
	for wx: float in [-14.0, -5.0, 5.0, 14.0]:
		_add_mesh_box(body, Vector3(wx, 7.2, 19.12), Vector3(5.6, 4.4, 0.22), steel)
		_add_mesh_box(body, Vector3(wx, 7.2, 19.20), Vector3(5.0, 3.8, 0.12), fact_win)
	for wz: float in [-11.0, 0.0, 11.0]:
		_add_mesh_box(body, Vector3(21.12, 7.2, wz), Vector3(0.22, 4.4, 6.4), steel)
		_add_mesh_box(body, Vector3(21.20, 7.2, wz), Vector3(0.12, 3.8, 5.8), fact_win)
	_add_mesh_box(body, Vector3(-11.0, 2.4, 19.25), Vector3(6.8, 4.8, 0.32), steel)
	_add_mesh_box(body, Vector3(21.25, 2.4, 0.0), Vector3(0.32, 4.8, 6.8), steel)
	_add_static_cyl(body, Vector3(-16.0, 15.6, -12.0), 0.95, 7.2, steel)
	_build_atlas_sign(body, Vector3(0.0, 10.6, 19.5), Vector2(12.2, 3.4), 0.0, "res://assets/textures/custom/neon_signs_atlas_2.png", "res://assets/textures/custom/neon_signs_emissive_2.png", 2, 4, 4, 2.1)
	GameState.building_footprints.append({"rect": Rect2(pos.x - 21.0, pos.z - 19.0, 42.0, 38.0), "color": Color(0.22, 0.42, 0.28)})


func _build_kaufman_cabs(parent: Node3D, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "KaufmanCabsDepot"
	body.collision_layer = 1
	body.position = pos
	parent.add_child(body)

	var wall := AssetLibrary.make_pbr_mat("brushed_concrete", Color(0.90, 0.88, 0.82), Vector3(0.32, 0.32, 0.32), 0.74, 0.04, 0.8, true)
	var cab_yellow := _make_mat(Color(0.98, 0.78, 0.14), 0.40, 0.12)
	var cab_black := _make_mat(Color(0.12, 0.13, 0.16), 0.48, 0.25)
	var roll_door := _make_mat(Color(0.26, 0.29, 0.33), 0.52, 0.56)
	var disp_win := _make_interior_win_mat(Color(1.0, 0.94, 0.78), 0.28)
	_add_static_box(body, Vector3(0.0, 4.8, -8.0), Vector3(36.0, 9.6, 20.0), wall)
	_add_mesh_box(body, Vector3(0.0, 9.6, -8.0), Vector3(36.8, 1.1, 20.8), cab_yellow)
	_add_mesh_box(body, Vector3(0.0, 8.8, 2.2), Vector3(36.4, 0.45, 0.24), cab_black)
	# 标志性 3 格出租车维修卷帘门车库 + 调度室玻璃窗 + 黑黄格遮阳棚
	for bx: float in [-11.5, -2.5, 6.5]:
		_add_mesh_box(body, Vector3(bx, 2.5, 2.12), Vector3(6.6, 5.0, 0.32), cab_black)
		_add_mesh_box(body, Vector3(bx, 2.5, 2.20), Vector3(6.0, 4.6, 0.18), roll_door)
		for ry: float in [0.9, 1.8, 2.7, 3.6, 4.4]:
			_add_mesh_box(body, Vector3(bx, ry, 2.30), Vector3(5.9, 0.08, 0.06), cab_black)
	_add_mesh_box(body, Vector3(13.8, 3.0, 2.14), Vector3(5.6, 3.8, 0.24), cab_black)
	_add_mesh_box(body, Vector3(13.8, 3.0, 2.22), Vector3(5.0, 3.2, 0.14), disp_win)
	_add_mesh_box(body, Vector3(0.0, 5.6, 4.4), Vector3(35.6, 0.32, 4.4), cab_yellow)
	for cx_k: float in [-16.0, -6.0, 4.0, 16.0]:
		_add_static_cyl(body, Vector3(cx_k, 2.8, 6.2), 0.20, 5.6, cab_black)
	_build_atlas_sign(body, Vector3(0.0, 11.4, 2.4), Vector2(12.2, 3.4), 0.0, "res://assets/textures/custom/neon_signs_atlas.png", "res://assets/textures/custom/neon_signs_emissive.png", 2, 4, 7, 2.1)
	GameState.building_footprints.append({"rect": Rect2(pos.x - 18.0, pos.z - 18.0, 36.0, 20.0), "color": Color(0.46, 0.38, 0.16)})


func _build_el_banco_bank(parent: Node3D, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "ElBancoCorruptoGrande"
	body.collision_layer = 1
	body.position = pos
	parent.add_child(body)

	var marble := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.94, 0.93, 0.90), Vector3(0.28, 0.28, 0.28), 0.56, 0.06, 0.65, true)
	var gold := _make_mat(Color(0.92, 0.74, 0.24), 0.28, 0.72)
	var dark_bronze := _make_mat(Color(0.20, 0.17, 0.14), 0.36, 0.62)
	var bank_win := _make_interior_win_mat(Color(1.0, 0.95, 0.84), 0.22)
	_add_static_box(body, Vector3(0.0, 9.5, 0.0), Vector3(34.0, 19.0, 36.0), marble)
	for cz: float in [-12.0, -6.0, 0.0, 6.0, 12.0]:
		_add_static_cyl(body, Vector3(18.2, 8.5, cz), 0.85, 17.0, marble)
	for wz: float in [-9.0, 0.0, 9.0]:
		for wy: float in [4.5, 12.2]:
			_add_mesh_box(body, Vector3(17.12, wy, wz), Vector3(0.22, 4.8, 4.6), dark_bronze)
			_add_mesh_box(body, Vector3(17.20, wy, wz), Vector3(0.12, 4.2, 4.0), bank_win)
	_add_mesh_box(body, Vector3(17.8, 18.0, 0.0), Vector3(4.2, 1.6, 36.6), marble)
	_add_mesh_box(body, Vector3(19.9, 17.8, 0.0), Vector3(0.18, 0.26, 34.0), gold)
	GameState.building_footprints.append({"rect": Rect2(pos.x - 17.0, pos.z - 18.0, 34.0, 36.0), "color": Color(0.42, 0.42, 0.46)})


func _build_sunshine_autos(parent: Node3D, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "SunshineAutos"
	body.collision_layer = 1
	body.position = pos
	parent.add_child(body)

	var stucco := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.95, 0.94, 0.92), Vector3(0.28, 0.28, 0.28), 0.65, 0.04, 0.7, true)
	var mullion := _make_mat(Color(0.18, 0.20, 0.24), 0.34, 0.72)
	var show_win := _make_interior_win_mat(Color(0.88, 0.96, 1.0), 0.32)
	var garage_bay := _make_mat(Color(0.22, 0.24, 0.28), 0.52, 0.56)
	var cyan_n := _make_mat(Color(0.10, 0.92, 1.0), 0.18, 0.12, Color(0.08, 0.90, 1.0), 0.0)
	_sign_mats.append({"mat": cyan_n, "day_e": 0.10, "night_e": 1.85})
	var sun_y := _make_mat(Color(1.0, 0.80, 0.18), 0.22, 0.10, Color(1.0, 0.76, 0.14), 0.0)
	_sign_mats.append({"mat": sun_y, "day_e": 0.10, "night_e": 1.65})

	_add_static_box(body, Vector3(0.0, 6.2, 0.0), Vector3(44.0, 12.4, 38.0), stucco)
	# 双层玻璃汽车展厅幕墙（竖向铝合金龙骨 + 二层楼板横梁 + 室内暖光展厅橱窗！）
	_add_mesh_box(body, Vector3(0.0, 5.4, 19.08), Vector3(38.8, 9.6, 0.30), mullion)
	_add_mesh_box(body, Vector3(0.0, 5.4, 19.16), Vector3(37.8, 8.8, 0.16), show_win)
	_add_mesh_box(body, Vector3(0.0, 5.6, 19.30), Vector3(39.4, 0.62, 0.48), stucco)
	for mx: float in [-18.5, -11.0, -3.7, 3.7, 11.0, 18.5]:
		_add_mesh_box(body, Vector3(mx, 5.4, 19.28), Vector3(0.32, 9.8, 0.36), mullion)
	# 东侧修车与喷漆双车库卷帘门 + 入口遮阳雨篷
	for gz: float in [-9.0, 4.0]:
		_add_mesh_box(body, Vector3(22.10, 2.8, gz), Vector3(0.28, 5.6, 8.4), mullion)
		_add_mesh_box(body, Vector3(22.18, 2.8, gz), Vector3(0.16, 5.1, 7.6), garage_bay)
	_add_mesh_box(body, Vector3(0.0, 12.6, 0.0), Vector3(45.2, 0.9, 39.2), cyan_n)
	_add_mesh_box(body, Vector3(0.0, 13.4, 19.2), Vector3(30.0, 0.45, 0.6), sun_y)
	_build_atlas_sign(body, Vector3(0.0, 15.2, 19.4), Vector2(14.0, 3.8), 0.0, "res://assets/textures/custom/neon_signs_atlas_2.png", "res://assets/textures/custom/neon_signs_emissive_2.png", 2, 4, 3, 2.2)
	GameState.building_footprints.append({"rect": Rect2(pos.x - 22.0, pos.z - 19.0, 44.0, 38.0), "color": Color(0.20, 0.36, 0.48)})


func _build_cafe_robina(parent: Node3D, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "CafeRobina"
	body.collision_layer = 1
	body.position = pos
	parent.add_child(body)

	var warm_wall := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.96, 0.84, 0.64), Vector3(0.36, 0.36, 0.36), 0.76, 0.02, 0.85, true)
	var cuban_red := _make_mat(Color(0.84, 0.22, 0.20), 0.58, 0.06)
	var frame_d := _make_mat(Color(0.26, 0.16, 0.12), 0.46, 0.22)
	var cafe_win := _make_interior_win_mat(Color(1.0, 0.88, 0.66), 0.26)
	_add_static_box(body, Vector3(0.0, 4.4, 0.0), Vector3(26.0, 8.8, 28.0), warm_wall)
	_add_mesh_box(body, Vector3(0.0, 9.0, 0.0), Vector3(27.0, 0.8, 29.0), cuban_red)
	_add_mesh_box(body, Vector3(14.2, 3.8, 0.0), Vector3(3.0, 0.45, 18.0), cuban_red)
	for wz: float in [-8.0, 0.0, 8.0]:
		_add_mesh_box(body, Vector3(13.10, 2.2, wz), Vector3(0.22, 3.0, 5.2), frame_d)
		_add_mesh_box(body, Vector3(13.18, 2.2, wz), Vector3(0.12, 2.5, 4.6), cafe_win)
	GameState.building_footprints.append({"rect": Rect2(pos.x - 13.0, pos.z - 14.0, 26.0, 28.0), "color": Color(0.46, 0.30, 0.20)})


func _build_cherry_popper_factory(parent: Node3D, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "CherryPopperIceCream"
	body.collision_layer = 1
	body.position = pos
	parent.add_child(body)

	var pink_wall := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.98, 0.78, 0.86), Vector3(0.32, 0.32, 0.32), 0.72, 0.02, 0.8, true)
	var cone_tan := _make_mat(Color(0.84, 0.62, 0.34), 0.74, 0.02)
	var scoop_pink := _make_mat(Color(1.0, 0.44, 0.72), 0.46, 0.04)
	var cherry_red := _make_mat(Color(0.92, 0.10, 0.18), 0.20, 0.16)
	_add_static_box(body, Vector3(0.0, 5.2, 0.0), Vector3(36.0, 10.4, 34.0), pink_wall)
	# 标志性屋顶巨型双樱桃甜筒雕塑！
	var cone := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 4.2
	cm.bottom_radius = 0.6
	cm.height = 8.4
	cone.mesh = cm
	cone.position = Vector3(0.0, 14.6, 0.0)
	cone.material_override = cone_tan
	body.add_child(cone)
	for sx: float in [-2.6, 2.6]:
		var sp := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 3.2
		sp.mesh = sm
		sp.position = Vector3(sx, 19.6, 0.0)
		sp.material_override = scoop_pink
		body.add_child(sp)
		var ch := MeshInstance3D.new()
		var chm := SphereMesh.new()
		chm.radius = 1.15
		ch.mesh = chm
		ch.position = Vector3(sx, 22.8, 0.0)
		ch.material_override = cherry_red
		body.add_child(ch)
	_add_label_3d(body, Vector3(18.6, 7.2, 0.0), "CHERRY POPPER ICE CREAM", Color(1.0, 0.42, 0.78), 38, 90.0)
	GameState.building_footprints.append({"rect": Rect2(pos.x - 18.0, pos.z - 17.0, 36.0, 34.0), "color": Color(0.52, 0.28, 0.38)})


func _build_little_haiti_cottages(parent: Node3D, center: Vector3) -> void:
	var cols: Array[Color] = [Color(0.86, 0.94, 0.88), Color(0.96, 0.88, 0.74), Color(0.82, 0.88, 0.96), Color(0.94, 0.80, 0.84)]
	var roof_c := _make_mat(Color(0.52, 0.34, 0.26), 0.78, 0.04)
	var idx: int = 0
	for ox: float in [-16.0, 16.0]:
		for oz: float in [-14.0, 14.0]:
			var hp: Vector3 = center + Vector3(ox, 0.0, oz)
			var body := StaticBody3D.new()
			body.collision_layer = 1
			body.position = hp
			parent.add_child(body)
			var wm := AssetLibrary.make_pbr_mat("white_stucco_02", cols[idx % cols.size()], Vector3(0.45, 0.45, 0.45), 0.80, 0.02, 0.85, true)
			_add_static_box(body, Vector3(0.0, 3.2, 0.0), Vector3(16.0, 6.4, 14.0), wm)
			_add_mesh_box(body, Vector3(0.0, 6.7, 0.0), Vector3(17.2, 0.75, 15.2), roof_c)
			GameState.building_footprints.append({"rect": Rect2(hp.x - 8.0, hp.z - 7.0, 16.0, 14.0), "color": Color(0.32, 0.34, 0.32)})
			idx += 1


func _build_streamline_deco_hotel(parent: Node3D, base_pos: Vector3, sz: Vector3, wall_col: Color, neon_col: Color, title: String, seed_val: float) -> void:
	var body := StaticBody3D.new()
	body.name = title.replace(" ", "_")
	body.collision_layer = 1
	body.position = base_pos
	parent.add_child(body)

	var fmat := _make_facade_mat(wall_col, Color(0.12, 0.24, 0.34), neon_col, 0.56, 0.68, seed_val)
	var solid_wall := AssetLibrary.make_pbr_mat("white_stucco_02", wall_col, Vector3(0.32, 0.32, 0.32), 0.74, 0.03, 0.85, true)
	var stone_cap := AssetLibrary.make_pbr_mat("brushed_concrete", Color(0.84, 0.82, 0.78), Vector3(0.28, 0.28, 0.28), 0.68, 0.05, 0.8, true)
	var hvac_mat := _make_mat(Color(0.32, 0.35, 0.39), 0.45, 0.62)
	var neon_mat := _make_mat(neon_col.lerp(Color(0.92, 0.90, 0.88), 0.35), 0.28, 0.12, neon_col, 0.0)
	_sign_mats.append({"mat": neon_mat, "day_e": 0.06, "night_e": 1.65})

	# 主体收缩核心 + 四角大半径流线圆柱转角（彻底消除 90 度死板方盒棱角！）
	var corner_r: float = 4.2
	var core_x: float = sz.x - corner_r * 2.0
	var core_z: float = sz.z - corner_r * 2.0
	_add_mesh_box(body, Vector3(0.0, sz.y * 0.5, 0.0), Vector3(sz.x, sz.y, core_z), fmat)
	_add_mesh_box(body, Vector3(0.0, sz.y * 0.5, 0.0), Vector3(core_x, sz.y, sz.z), fmat)
	for cx_s: float in [-1.0, 1.0]:
		for cz_s: float in [-1.0, 1.0]:
			_add_mesh_cyl(body, Vector3(cx_s * core_x * 0.5, sz.y * 0.5, cz_s * core_z * 0.5), corner_r, sz.y, fmat)

	# 包覆碰撞盒
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(sz.x + 0.6, sz.y, sz.z + 0.6)
	cs.shape = bs
	cs.position = Vector3(0.0, sz.y * 0.5, 0.0)
	body.add_child(cs)

	# 真实迈阿密装饰艺术石材女儿墙檐口、阶梯机械塔楼、屋顶空调冷却机组与弧形挑檐门廊（白天实材质感，入夜细霓虹线发光）
	_add_mesh_box(body, Vector3(0.0, sz.y + 0.25, 0.0), Vector3(sz.x + 0.45, 0.55, core_z + 0.3), stone_cap)
	_add_mesh_cyl(body, Vector3(2.0, sz.y + 2.2, 0.0), minf(sz.x, sz.z) * 0.34, 4.2, solid_wall)
	_add_mesh_cyl(body, Vector3(2.0, sz.y + 4.45, 0.0), minf(sz.x, sz.z) * 0.36, 0.35, stone_cap)
	_add_mesh_cyl(body, Vector3(2.0, sz.y + 4.72, 0.0), minf(sz.x, sz.z) * 0.24, 0.16, neon_mat)
	_add_mesh_box(body, Vector3(-sz.x * 0.22, sz.y + 1.1, sz.z * 0.24), Vector3(3.6, 1.6, 2.8), hvac_mat)
	_add_mesh_box(body, Vector3(-sz.x * 0.22, sz.y + 0.9, -sz.z * 0.24), Vector3(2.8, 1.3, 2.2), hvac_mat)
	_add_mesh_box(body, Vector3(sz.x * 0.5 + 0.14, sz.y - 0.35, 0.0), Vector3(0.18, 0.18, core_z * 0.96), neon_mat)
	_add_mesh_cyl(body, Vector3(sz.x * 0.5 + 1.6, 3.85, 0.0), 4.2, 0.32, stone_cap)
	_add_mesh_cyl(body, Vector3(sz.x * 0.5 + 1.6, 3.88, 0.0), 4.30, 0.12, neon_mat)
	_add_label_3d(body, Vector3(sz.x * 0.5 + 0.75, sz.y + 2.6, 0.0), title, neon_col.lerp(Color.WHITE, 0.35), 40, 90.0)
	# 酒店霓虹门廊氛围漫射光：夜间将粉蓝霓虹色彩投射到海滨大道湿滑路面与路边超跑上
	var hotel_glow := OmniLight3D.new()
	hotel_glow.light_color = neon_col
	hotel_glow.omni_range = 34.0
	hotel_glow.omni_attenuation = 1.35
	hotel_glow.shadow_enabled = false
	hotel_glow.distance_fade_enabled = true
	hotel_glow.distance_fade_begin = 95.0
	hotel_glow.distance_fade_length = 35.0
	hotel_glow.position = Vector3(sz.x * 0.5 + 6.5, 5.2, 0.0)
	hotel_glow.visible = false
	body.add_child(hotel_glow)
	_night_lights.append({"light": hotel_glow, "energy": 2.35})

	GameState.building_footprints.append({
		"rect": Rect2(base_pos.x - sz.x * 0.5, base_pos.z - sz.z * 0.5, sz.x, sz.z),
		"color": Color(0.34, 0.24, 0.40)
	})


func _build_cylindrical_wave_tower(parent: Node3D, base_pos: Vector3, radius: float, height: float, tint_col: Color, neon_col: Color, seed_val: float) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.position = base_pos
	parent.add_child(body)

	var fmat := _make_facade_mat(tint_col, Color(0.08, 0.20, 0.34), neon_col, 0.78, 0.64, seed_val)
	var balcony_mat := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.92, 0.94, 0.96), Vector3(0.35, 0.35, 0.35), 0.46, 0.10, 0.55, true)
	var spire_steel := _make_mat(Color(0.74, 0.78, 0.84), 0.28, 0.82)
	var neon_mat := _make_mat(neon_col.lerp(Color(0.90, 0.92, 0.96), 0.40), 0.26, 0.18, neon_col, 0.0)
	_sign_mats.append({"mat": neon_mat, "day_e": 0.04, "night_e": 1.65})

	# 流畅全圆柱玻璃幕墙主塔 + 实心可降落顶部冠冕露台 + 侧置金属避雷塔尖（中央留给直升机平顺降落！）
	_add_static_cyl(body, Vector3(0.0, height * 0.5, 0.0), radius, height, fmat)
	_add_static_cyl(body, Vector3(0.0, height + 3.2, 0.0), radius * 0.76, 6.4, fmat)
	_add_mesh_cyl(body, Vector3(0.0, height + 6.15, 0.0), radius * 0.78, 0.32, balcony_mat)
	_add_mesh_cyl(body, Vector3(0.0, height + 6.38, 0.0), radius * 0.79, 0.16, neon_mat)
	if height >= 75.0:
		_add_mesh_cyl(body, Vector3(radius * 0.64, height + 13.5, 0.0), 0.32, 14.5, spire_steel)

	# 每隔 3 层环绕迈阿密风白色流线观海阳台环
	var ring_y: float = 9.0
	while ring_y < height - 4.0:
		_add_mesh_cyl(body, Vector3(0.0, ring_y, 0.0), radius + 0.85, 0.36, balcony_mat)
		ring_y += 11.4

	GameState.building_footprints.append({
		"rect": Rect2(base_pos.x - radius, base_pos.z - radius, radius * 2.0, radius * 2.0),
		"color": Color(0.20, 0.28, 0.38)
	})


func _build_sculpted_skyscraper(parent: Node3D, base_pos: Vector3, sz: Vector3, base_col: Color, neon_col: Color, seed_val: float) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.position = base_pos
	parent.add_child(body)

	var fmat := _make_facade_mat(base_col, Color(0.08, 0.18, 0.30), neon_col, 0.76, 0.62, seed_val)
	var corner_mat := _make_mat(base_col.lightened(0.12), 0.32, 0.62)
	var spire_mat := _make_mat(Color(0.72, 0.76, 0.82), 0.30, 0.80)
	var crown_mat := _make_mat(neon_col.lerp(Color(0.88, 0.90, 0.94), 0.42), 0.26, 0.20, neon_col, 0.0)
	_sign_mats.append({"mat": crown_mat, "day_e": 0.04, "night_e": 1.65})

	# 三段式全实心退台摩天大楼（每层退台与最高楼顶均可稳稳停降直升机与步行游览！）
	var h1: float = sz.y * 0.64
	var h2: float = sz.y * 0.24
	var h3: float = sz.y * 0.12
	_add_static_box(body, Vector3(0.0, h1 * 0.5, 0.0), Vector3(sz.x, h1, sz.z), fmat)
	_add_static_box(body, Vector3(0.0, h1 + h2 * 0.5, 0.0), Vector3(sz.x * 0.80, h2, sz.z * 0.80), fmat)
	_add_static_box(body, Vector3(0.0, h1 + h2 + h3 * 0.5, 0.0), Vector3(sz.x * 0.62, h3, sz.z * 0.62), fmat)

	for cx_s: float in [-1.0, 1.0]:
		for cz_s: float in [-1.0, 1.0]:
			_add_mesh_cyl(body, Vector3(cx_s * sz.x * 0.49, h1 * 0.5, cz_s * sz.z * 0.49), 1.8, h1, corner_mat)

	_add_mesh_box(body, Vector3(0.0, h1 - 0.24, 0.0), Vector3(sz.x + 0.6, 0.36, sz.z + 0.6), corner_mat)
	_add_mesh_box(body, Vector3(0.0, h1 - 0.04, 0.0), Vector3(sz.x + 0.72, 0.16, sz.z + 0.72), crown_mat)
	_add_mesh_box(body, Vector3(0.0, sz.y - 0.22, 0.0), Vector3(sz.x * 0.64, 0.38, sz.z * 0.64), corner_mat)
	_add_mesh_box(body, Vector3(0.0, sz.y - 0.02, 0.0), Vector3(sz.x * 0.65, 0.16, sz.z * 0.65), crown_mat)
	if sz.y >= 80.0:
		_add_mesh_cyl(body, Vector3(sz.x * 0.26, sz.y + 7.5, -sz.z * 0.26), 0.36, 15.0, spire_mat)

	GameState.building_footprints.append({
		"rect": Rect2(base_pos.x - sz.x * 0.5, base_pos.z - sz.z * 0.5, sz.x, sz.z),
		"color": Color(0.22, 0.25, 0.35)
	})


func _build_shop_building(
	parent: Node3D,
	bldg_pos: Vector3,
	pad_pos: Vector3,
	node_name: String,
	label_text: String,
	shop_id: String,
	cost: int,
	accent_col: Color,
	label_yaw: float
) -> void:
	var shop := StaticBody3D.new()
	shop.name = node_name
	shop.collision_layer = 1
	shop.position = bldg_pos
	parent.add_child(shop)

	var neon_m := _make_mat(accent_col.lerp(Color(0.88, 0.90, 0.94), 0.35), 0.24, 0.14, accent_col, 0.0)
	_sign_mats.append({"mat": neon_m, "day_e": 0.06, "night_e": 1.65})
	var parapet_m := AssetLibrary.make_pbr_mat("brushed_concrete", Color(0.82, 0.80, 0.76), Vector3(0.3, 0.3, 0.3), 0.68, 0.06, 0.8, true)
	var hvac_m := _make_mat(Color(0.32, 0.35, 0.39), 0.46, 0.58)
	var fmat := _make_facade_mat(Color(0.22, 0.23, 0.28), Color(0.10, 0.20, 0.30), accent_col, 0.52, 0.75, float(cost))
	_add_static_box(shop, Vector3(0.0, 6.2, 0.0), Vector3(24.0, 12.4, 22.0), fmat)
	_add_mesh_cyl(shop, Vector3(12.0, 6.2, -11.0), 2.4, 12.4, fmat)
	_add_mesh_cyl(shop, Vector3(12.0, 6.2, 11.0), 2.4, 12.4, fmat)
	_add_mesh_box(shop, Vector3(0.0, 12.62, 0.0), Vector3(24.9, 0.52, 22.9), parapet_m)
	_add_mesh_box(shop, Vector3(0.0, 12.92, 0.0), Vector3(25.0, 0.16, 23.0), neon_m)
	_add_mesh_box(shop, Vector3(-4.5, 13.5, 4.0), Vector3(3.4, 1.4, 2.4), hvac_m)
	_add_mesh_box(shop, Vector3(2.5, 13.4, -5.0), Vector3(2.8, 1.2, 2.2), hvac_m)
	# 商店四面写实落地橱窗与雨篷门廊（消除背/侧空白混凝土方块感）
	var shop_frame := _make_mat(Color(0.18, 0.19, 0.22), 0.38, 0.58)
	var shop_win := _make_interior_win_mat(Color(1.0, 0.92, 0.82), 0.26)
	for sx_f: float in [-1.0, 1.0]:
		_add_mesh_box(shop, Vector3(sx_f * 12.6, 4.2, 0.0), Vector3(1.8, 0.42, 14.0), parapet_m)
		for wz_s: float in [-5.4, 0.0, 5.4]:
			_add_mesh_box(shop, Vector3(sx_f * 12.10, 2.2, wz_s), Vector3(0.22, 3.2, 4.2), shop_frame)
			_add_mesh_box(shop, Vector3(sx_f * 12.18, 2.2, wz_s), Vector3(0.12, 2.7, 3.7), shop_win)
	for sz_f: float in [-1.0, 1.0]:
		for wx_s: float in [-5.6, 5.6]:
			_add_mesh_box(shop, Vector3(wx_s, 3.2, sz_f * 11.10), Vector3(6.2, 3.6, 0.22), shop_frame)
			_add_mesh_box(shop, Vector3(wx_s, 3.2, sz_f * 11.18), Vector3(5.6, 3.0, 0.12), shop_win)
	if shop_id.begins_with("ammu_nation"):
		_build_atlas_sign(shop, Vector3(12.25, 7.6, 0.0), Vector2(10.6, 3.2), 90.0, "res://assets/textures/custom/neon_signs_atlas.png", "res://assets/textures/custom/neon_signs_emissive.png", 2, 4, 4, 2.2)
		_build_atlas_sign(shop, Vector3(-12.25, 7.6, 0.0), Vector2(10.6, 3.2), -90.0, "res://assets/textures/custom/neon_signs_atlas.png", "res://assets/textures/custom/neon_signs_emissive.png", 2, 4, 4, 2.2)

	_build_glow_pad(parent, pad_pos + Vector3(0.0, 0.05, 0.0), 4.8, accent_col)
	GameState.building_footprints.append({"rect": Rect2(bldg_pos.x - 12.0, bldg_pos.z - 11.0, 24.0, 22.0), "color": accent_col.darkened(0.55)})
	GameState.shop_markers.append({
		"id": shop_id,
		"name": label_text,
		"pos": pad_pos,
		"radius": 6.2,
		"cost": cost,
		"color": accent_col
	})


func _build_pay_n_spray_garage(
	parent: Node3D,
	bay_pos: Vector3,
	bay_yaw_deg: float,
	node_name: String,
	title_text: String,
	accent_col: Color
) -> void:
	var garage: PayNSprayGarage = PayNSprayScript.new()
	garage.name = node_name
	garage.position = bay_pos
	garage.rotation_degrees.y = bay_yaw_deg
	parent.add_child(garage)
	garage.setup_garage(title_text, accent_col)

	GameState.building_footprints.append({
		"rect": Rect2(bay_pos.x - 8.2, bay_pos.z - 8.2, 16.4, 16.4),
		"color": accent_col.darkened(0.42)
	})
	GameState.shop_markers.append({
		"id": "pay_n_spray",
		"name": title_text,
		"pos": bay_pos,
		"radius": 9.2,
		"cost": 300,
		"color": accent_col
	})


func _build_vice_port_and_cargo_ship() -> void:
	var port_root := Node3D.new()
	port_root.name = "VicePortAndShip"
	add_child(port_root)

	# 1. 港区 42 号拱顶大仓库 (X = -315, Z = 340)
	var wh_pos := Vector3(-315.0, 0.0, 340.0)
	var wh := StaticBody3D.new()
	wh.name = "CartelWarehouse42"
	wh.collision_layer = 1
	wh.position = wh_pos
	port_root.add_child(wh)
	var wh_mat := _make_mat(Color(0.30, 0.28, 0.32), 0.78, 0.24)
	var roof_arch_mat := _make_mat(Color(0.42, 0.44, 0.48), 0.55, 0.45)
	_add_static_box(wh, Vector3(0.0, 6.5, 0.0), Vector3(44.0, 13.0, 30.0), wh_mat)
	var barrel_roof := MeshInstance3D.new()
	var b_cyl := CylinderMesh.new()
	b_cyl.top_radius = 15.0
	b_cyl.bottom_radius = 15.0
	b_cyl.height = 44.0
	b_cyl.radial_segments = 24
	barrel_roof.mesh = b_cyl
	barrel_roof.rotation_degrees.z = 90.0
	barrel_roof.scale.y = 0.35
	barrel_roof.position = Vector3(0.0, 13.0, 0.0)
	barrel_roof.material_override = roof_arch_mat
	wh.add_child(barrel_roof)
	_add_label_3d(wh, Vector3(22.5, 9.8, 0.0), "VICE PORT WAREHOUSE · 42", Color(1.0, 0.42, 0.76), 38, 90.0)
	GameState.building_footprints.append({"rect": Rect2(wh_pos.x - 22.0, wh_pos.z - 15.0, 44.0, 30.0), "color": Color(0.32, 0.24, 0.28)})

	# 2. 罪恶港石化圆顶储罐群 (X = -450, Z = 355，避让小哈瓦那樱桃冰淇淋厂) 与罪恶港造船厂 (The Boatyard, X = -182, Z = 355)
	var tank_mat := _make_mat(Color(0.86, 0.88, 0.92), 0.42, 0.38)
	for tx_off: float in [-18.0, 18.0]:
		for tz_off: float in [-18.0, 18.0]:
			var tank := StaticBody3D.new()
			tank.collision_layer = 1
			tank.position = Vector3(-450.0 + tx_off, 0.0, 355.0 + tz_off)
			port_root.add_child(tank)
			_add_static_cyl(tank, Vector3(0.0, 7.5, 0.0), 11.5, 15.0, tank_mat)
	var by := StaticBody3D.new()
	by.name = "ViceportBoatyard"
	by.collision_layer = 1
	by.position = Vector3(-186.0, 0.0, 355.0)
	port_root.add_child(by)
	_add_static_box(by, Vector3(0.0, 4.5, 0.0), Vector3(28.0, 9.0, 34.0), _make_mat(Color(0.24, 0.42, 0.54), 0.62, 0.24))
	_add_mesh_box(by, Vector3(0.0, 9.4, 0.0), Vector3(29.2, 0.8, 35.2), roof_arch_mat)
	_add_label_3d(by, Vector3(14.5, 6.8, 0.0), "THE BOATYARD · 罪恶港造船厂", Color(0.18, 0.96, 0.92), 38, 90.0)
	GameState.building_footprints.append({"rect": Rect2(-200.0, 338.0, 28.0, 34.0), "color": Color(0.20, 0.36, 0.46)})

	# 3. 集装箱堆场矩阵与巨型港口龙门吊
	var container_cols: Array[Color] = [
		Color(0.84, 0.22, 0.24),
		Color(0.12, 0.56, 0.72),
		Color(0.92, 0.64, 0.14),
		Color(0.18, 0.66, 0.46)
	]
	var c_idx: int = 0
	for cz: float in [195.0, 340.0, 405.0]:
		var stack_body := StaticBody3D.new()
		stack_body.collision_layer = 1
		stack_body.position = Vector3(-200.0, 0.0, cz)
		port_root.add_child(stack_body)
		for row: int in range(-1, 2):
			for tier: int in range(2 + (c_idx % 2)):
				var col: Color = container_cols[(c_idx + row + tier) % container_cols.size()]
				_add_static_box(
					stack_body,
					Vector3(0.0, 1.6 + float(tier) * 3.25, float(row) * 4.4),
					Vector3(16.0, 3.2, 3.8),
					AssetLibrary.make_pbr_mat("container_side", col, Vector3(0.28, 0.34, 0.28), 0.72, 0.36, 1.15, true)
				)
		GameState.building_footprints.append({"rect": Rect2(-208.0, cz - 8.0, 16.0, 16.0), "color": Color(0.28, 0.30, 0.26)})
		c_idx += 1

	# 写实迈阿密港岸边集装箱桥吊 (STS Gantry Crane)：钢结构龙门架 + X 形斜撑 + A 字塔顶拉索 + 驾驶室小车 + 吊具钢缆
	var crane_red := AssetLibrary.make_pbr_mat("brushed_concrete", Color(0.84, 0.28, 0.16), Vector3(0.3, 0.3, 0.3), 0.48, 0.52, 0.7, true)
	var crane_white := _make_mat(Color(0.88, 0.90, 0.92), 0.42, 0.35)
	var crane_steel := _make_mat(Color(0.24, 0.26, 0.30), 0.36, 0.78)
	var cab_glass := _make_mat(Color(0.14, 0.24, 0.34), 0.08, 0.72)
	var hazard_yellow := _make_mat(Color(0.92, 0.68, 0.12), 0.44, 0.18)
	for crane_z: float in [310.0, 390.0]:
		var crane := StaticBody3D.new()
		crane.collision_layer = 1
		crane.position = Vector3(-134.0, 0.0, crane_z)
		port_root.add_child(crane)
		# 1. 轨道台车底座与 4 根箱型钢立柱
		for lx: float in [-7.5, 7.5]:
			_add_static_box(crane, Vector3(lx, 1.1, 0.0), Vector3(2.2, 2.2, 13.5), crane_steel)
			for lz: float in [-5.2, 5.2]:
				_add_static_box(crane, Vector3(lx, 17.0, lz), Vector3(1.15, 32.0, 1.15), crane_red)
		# 2. 门架中层横梁、顶部纵横梁与 X 形抗风交叉斜撑
		for lz: float in [-5.2, 5.2]:
			_add_mesh_box(crane, Vector3(0.0, 15.5, lz), Vector3(16.0, 1.2, 0.9), crane_red)
			_add_mesh_box(crane, Vector3(0.0, 32.0, lz), Vector3(16.4, 1.4, 1.0), crane_red)
			_add_cable_rod(crane, Vector3(-7.4, 2.5, lz), Vector3(7.4, 15.2, lz), 0.26, crane_white)
			_add_cable_rod(crane, Vector3(7.4, 2.5, lz), Vector3(-7.4, 15.2, lz), 0.26, crane_white)
			_add_cable_rod(crane, Vector3(-7.4, 16.0, lz), Vector3(7.4, 31.6, lz), 0.26, crane_white)
			_add_cable_rod(crane, Vector3(7.4, 16.0, lz), Vector3(-7.4, 31.6, lz), 0.26, crane_white)
		for lx: float in [-7.5, 7.5]:
			_add_mesh_box(crane, Vector3(lx, 15.5, 0.0), Vector3(0.9, 1.2, 11.4), crane_red)
			_add_mesh_box(crane, Vector3(lx, 32.0, 0.0), Vector3(1.0, 1.4, 11.6), crane_red)
		# 3. A 字高耸塔顶 + 双轨悬臂前伸大梁（伸向货轮上方 38m）+ 钢拉杆斜索
		for lz: float in [-4.6, 4.6]:
			_add_cable_rod(crane, Vector3(-7.2, 32.2, lz), Vector3(2.0, 44.5, lz), 0.36, crane_red)
			_add_cable_rod(crane, Vector3(7.2, 32.2, lz), Vector3(2.0, 44.5, lz), 0.36, crane_red)
			_add_mesh_box(crane, Vector3(13.5, 31.2, lz), Vector3(54.0, 1.45, 0.85), crane_red)
			_add_cable_rod(crane, Vector3(2.0, 44.5, lz), Vector3(37.5, 31.8, lz), 0.16, crane_steel)
			_add_cable_rod(crane, Vector3(2.0, 44.5, lz), Vector3(22.0, 31.8, lz), 0.16, crane_steel)
			_add_cable_rod(crane, Vector3(2.0, 44.5, lz), Vector3(-12.5, 31.8, lz), 0.18, crane_steel)
		_add_mesh_box(crane, Vector3(2.0, 44.6, 0.0), Vector3(1.2, 1.1, 10.6), crane_white)
		for bx: float in [-10.0, 2.0, 14.0, 26.0, 38.0]:
			_add_mesh_box(crane, Vector3(bx, 31.8, 0.0), Vector3(0.7, 0.7, 10.2), crane_white)
		# 4. 机房、滑动小车驾驶室 + 4 根吊索与高空黄色集装箱吊具
		_add_mesh_box(crane, Vector3(-2.0, 34.4, 0.0), Vector3(8.5, 3.4, 7.6), crane_white)
		_add_mesh_box(crane, Vector3(24.0, 29.4, 0.0), Vector3(3.4, 2.2, 4.4), crane_white)
		_add_mesh_box(crane, Vector3(24.0, 29.2, 0.0), Vector3(3.5, 1.1, 3.8), cab_glass)
		for sx: float in [-1.2, 1.2]:
			for sz: float in [-1.6, 1.6]:
				_add_cable_rod(crane, Vector3(24.0 + sx, 28.4, sz), Vector3(24.0 + sx * 1.4, 21.5, sz * 1.8), 0.07, crane_steel)
		_add_mesh_box(crane, Vector3(24.0, 21.2, 0.0), Vector3(4.2, 0.75, 11.2), hazard_yellow)

	# 4. 泊靠在海湾深水码头的 108 米巨型远洋集装箱货轮 (X = -96, Z = 355) — 使用高精度 GLB 实景货轮
	var ship := StaticBody3D.new()
	ship.name = "ViceportCargoVessel"
	ship.collision_layer = 1
	ship.position = Vector3(-96.0, -0.2, 355.0)
	port_root.add_child(ship)
	var cargo_glb: Node3D = AssetLibrary.instantiate_vehicle_glb(
		"res://assets/models/marine_air/cargo_ship.glb",
		Vector3(24.0, 24.0, 108.0),
		180.0,
		false,
		-1.6
	)
	if cargo_glb != null:
		ship.add_child(cargo_glb)
		var ship_cs := CollisionShape3D.new()
		var ship_bs := BoxShape3D.new()
		ship_bs.size = Vector3(20.0, 6.0, 96.0)
		ship_cs.shape = ship_bs
		ship_cs.position = Vector3(0.0, 2.5, 0.0)
		ship.add_child(ship_cs)
	else:
		var hull_red := _make_mat(Color(0.58, 0.14, 0.16), 0.55, 0.28)
		var hull_navy := _make_mat(Color(0.12, 0.18, 0.26), 0.50, 0.32)
		var bridge_white := _make_mat(Color(0.95, 0.96, 0.98), 0.42, 0.15)
		var ship_hull := MeshInstance3D.new()
		ship_hull.mesh = _boat_hull_mesh
		ship_hull.scale = Vector3(5.2, 4.5, 7.6)
		ship_hull.material_override = hull_navy
		ship.add_child(ship_hull)
		_add_static_box(ship, Vector3(0.0, 2.1, 0.0), Vector3(18.0, 4.6, 86.0), hull_red)
		_add_static_box(ship, Vector3(0.0, 11.5, 28.0), Vector3(16.0, 14.0, 12.0), bridge_white)
		for s_z: float in [-26.0, -8.0, 10.0]:
			for s_tier: int in range(3):
				_add_static_box(ship, Vector3(0.0, 5.8 + float(s_tier) * 3.1, s_z), Vector3(14.5, 3.0, 14.0), _make_mat(container_cols[(int(absf(s_z)) + s_tier) % 4], 0.65, 0.32))


func _build_marina_docks_and_helipads() -> void:
	var mh_root := Node3D.new()
	mh_root.name = "MarinasAndHelipads"
	add_child(mh_root)

	# 1. 五大原版罪恶都市游艇/快艇码头（含海湾游艇码头/科尔特斯上校游艇泊位、海星岛庄园后码头、罪恶港造船厂码头）
	_build_wooden_marina(mh_root, "OceanBayMarinaCortez", Vector3(154.0, 0.0, 315.0), 34.0, -1.0, Color(1.0, 0.30, 0.74))
	_build_wooden_marina(mh_root, "OceanBeachEastMarina", Vector3(398.0, 0.0, 24.0), 34.0, 1.0, Color(0.06, 0.94, 0.90))
	_build_wooden_marina(mh_root, "VercettiEstateDock", Vector3(72.0, 0.0, -48.0), 24.0, 1.0, Color(1.0, 0.74, 0.22))
	_build_wooden_marina(mh_root, "ViceportBoatyardDock", Vector3(-124.0, 0.0, 355.0), 26.0, 1.0, Color(0.18, 0.96, 0.92))
	_build_wooden_marina(mh_root, "DowntownBayMarina", Vector3(-124.0, 0.0, -92.0), 26.0, 1.0, Color(0.28, 0.86, 1.0))

	# 2. 七座原版罪恶都市停机坪（含维尔切蒂庄园屋顶、华盛顿海滩警局屋顶、VCN大厦屋顶、巴克斯特空军基地阿帕奇停机坪！）
	_build_helipad(mh_root, "VercettiMansionHelipad", "维尔切蒂庄园屋顶停机坪", Vector3(10.0, 18.02, -62.0), Color(1.0, 0.42, 0.80))
	_build_helipad(mh_root, "FortBaxterHunterHelipad", "巴克斯特空军基地阿帕奇停机坪", Vector3(-495.0, 0.04, 625.0), Color(0.38, 0.92, 0.42))
	_build_helipad(mh_root, "VcpdRoofHelipad", "华盛顿海滩警局楼顶停机坪", Vector3(242.0, 14.02, -65.0), Color(0.24, 0.72, 1.0))
	_build_helipad(mh_root, "OceanPromenadeHelipad", "海滩长廊停机坪", Vector3(322.0, 0.02, 225.0), Color(0.08, 0.96, 0.90))
	_build_helipad(mh_root, "VcnTowerHelipad", "VCN 罪恶新闻 96m 楼顶停机坪", Vector3(-315.0, 96.02, -350.0), Color(1.0, 0.26, 0.74))
	_build_helipad(mh_root, "DowntownTowerHelipad", "市中心大厦 108m 楼顶停机坪", Vector3(-315.0, 108.02, -195.0), Color(0.08, 0.96, 0.92))
	_build_helipad(mh_root, "EscobarAirportHelipad", "埃斯科巴国际机场停机坪", Vector3(-280.0, 0.04, 680.0), Color(1.0, 0.78, 0.22))

	# 3. 楼顶高速通道（维尔切蒂庄园大门 <-> 豪宅楼顶 Maverick 停机坪，VCN 大楼 <-> 楼顶）
	_register_sky_elevator(
		mh_root,
		Vector3(10.0, 0.02, -41.5),
		Vector3(10.0, 18.25, -52.5),
		"维尔切蒂庄园楼顶停机坪",
		Color(1.0, 0.42, 0.80)
	)
	_register_sky_elevator(
		mh_root,
		Vector3(-290.0, 0.02, -350.0),
		Vector3(-315.0, 96.25, -338.0),
		"VCN 新闻大厦 96m 楼顶",
		Color(0.14, 0.94, 0.90)
	)


func _build_escobar_airport_and_fort_baxter() -> void:
	var air_root := Node3D.new()
	air_root.name = "EscobarInternationalAirport"
	add_child(air_root)

	var air_body := StaticBody3D.new()
	air_body.name = "EscobarAirportStatic"
	air_body.collision_layer = 1
	air_root.add_child(air_body)

	var tarmac_mat := AssetLibrary.make_pbr_mat("asphalt_02", Color(0.24, 0.25, 0.28), Vector3(0.08, 0.08, 0.08), 0.84, 0.04, 0.85, true)
	var runway_mat := AssetLibrary.make_pbr_mat("asphalt_02", Color(0.18, 0.19, 0.22), Vector3(0.06, 0.06, 0.06), 0.80, 0.05, 0.8, true)
	var conc_mat := AssetLibrary.make_pbr_mat("brushed_concrete", Color(0.84, 0.85, 0.88), Vector3(0.22, 0.22, 0.22), 0.72, 0.06, 0.75, true)
	var term_wall := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.95, 0.94, 0.92), Vector3(0.24, 0.24, 0.24), 0.66, 0.04, 0.75, true)
	var term_glass := _make_mat(Color(0.18, 0.56, 0.74), 0.10, 0.52)
	var white_paint := _make_mat(Color(0.96, 0.96, 0.98), 0.58, 0.04)
	var yellow_paint := _make_mat(Color(0.98, 0.80, 0.16), 0.52, 0.06)
	var olive_mil := _make_mat(Color(0.30, 0.36, 0.24), 0.76, 0.14)
	var beacon_red := _make_mat(Color(1.0, 0.18, 0.22), 0.18, 0.12, Color(1.0, 0.14, 0.18), 2.8)
	var runway_blue := _make_mat(Color(0.16, 0.74, 1.0), 0.18, 0.12, Color(0.14, 0.70, 1.0), 1.8)
	var vice_pink := _make_mat(Color(1.0, 0.28, 0.76), 0.20, 0.12, Color(1.0, 0.24, 0.74), 0.0)
	_sign_mats.append({"mat": vice_pink, "day_e": 0.10, "night_e": 1.8})

	# 1. 埃斯科巴国际机场大停机坪陆地基岩 (X: -620 .. -118, Z: +520 .. +910) + 海堤
	_add_static_box(air_body, Vector3(-369.0, -10.0, 715.0), Vector3(502.0, 20.0, 390.0), tarmac_mat)
	_add_mesh_box(air_body, Vector3(-118.0, 0.12, 715.0), Vector3(5.0, 0.32, 390.0), conc_mat)
	_add_mesh_box(air_body, Vector3(-369.0, 0.12, 910.0), Vector3(504.0, 0.32, 5.0), conc_mat)

	# 2. 机场连接高速引道（X = -380 与 X = -250 直接从罪恶港延伸至航站楼与跑道！）
	var road_shader: Shader = load("res://shaders/neon_road.gdshader")
	var air_rd_mat := ShaderMaterial.new()
	air_rd_mat.shader = road_shader
	air_rd_mat.set_shader_parameter("axis_mode", 0)
	_bind_road_textures(air_rd_mat)
	_road_mats.append(air_rd_mat)
	_place_road_strip_ns(air_root, -380.0, 485.0, 735.0, air_rd_mat)
	_place_road_strip_ns(air_root, -250.0, 485.0, 610.0, air_rd_mat)
	GameState.road_segments.append({"a": Vector2(-380.0, 485.0), "b": Vector2(-380.0, 735.0), "width": ROAD_WIDTH})
	GameState.road_segments.append({"a": Vector2(-250.0, 485.0), "b": Vector2(-250.0, 610.0), "width": ROAD_WIDTH})

	# 3. 两条经典东西向国际机场起降跑道 (09L/27R @ Z=772 & 09R/27L @ Z=854)
	for rz_rw: float in [772.0, 854.0]:
		var rw_mi := _add_mesh_box(air_body, Vector3(-368.0, 0.04, rz_rw), Vector3(450.0, 0.04, 30.0), runway_mat)
		rw_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for bar_z: float in [-10.0, -5.0, 0.0, 5.0, 10.0]:
			var m1 := _add_mesh_box(air_body, Vector3(-580.0, 0.07, rz_rw + bar_z), Vector3(14.0, 0.02, 2.0), white_paint)
			m1.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var m2 := _add_mesh_box(air_body, Vector3(-156.0, 0.07, rz_rw + bar_z), Vector3(14.0, 0.02, 2.0), white_paint)
			m2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for cx_d: int in range(-550, -170, 26):
			var dash := _add_mesh_box(air_body, Vector3(float(cx_d), 0.07, rz_rw), Vector3(12.0, 0.02, 1.0), white_paint)
			dash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for lx_b: int in range(-575, -150, 42):
			for lz_s: float in [-15.8, 15.8]:
				var bl := _add_mesh_cyl(air_body, Vector3(float(lx_b), 0.35, rz_rw + lz_s), 0.22, 0.65, runway_blue)
				bl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# 4. 经典波浪弧形埃斯科巴主航站楼 (Escobar International Terminal, X = -225, Z = 635)
	_add_static_box(air_body, Vector3(-225.0, 7.5, 635.0), Vector3(92.0, 15.0, 38.0), term_wall)
	_add_mesh_box(air_body, Vector3(-225.0, 6.2, 654.3), Vector3(84.0, 9.5, 0.4), term_glass)
	_add_mesh_box(air_body, Vector3(-225.0, 6.2, 615.7), Vector3(84.0, 9.5, 0.4), term_glass)
	for ax: float in [-258.0, -236.0, -214.0, -192.0]:
		var wave_r := MeshInstance3D.new()
		var wc := CylinderMesh.new()
		wc.top_radius = 11.5
		wc.bottom_radius = 11.5
		wc.height = 44.0
		wc.radial_segments = 18
		wave_r.mesh = wc
		wave_r.rotation_degrees.x = 90.0
		wave_r.scale = Vector3(1.0, 1.0, 0.36)
		wave_r.position = Vector3(ax, 15.6, 635.0)
		wave_r.material_override = term_wall
		air_body.add_child(wave_r)
	_add_mesh_box(air_body, Vector3(-225.0, 15.2, 615.2), Vector3(92.4, 0.35, 0.35), vice_pink)
	_add_label_3d(air_body, Vector3(-225.0, 13.0, 614.6), "ESCOBAR INTERNATIONAL AIRPORT · 埃斯科巴国际机场", Color(0.20, 0.94, 1.0), 48, 180.0)
	_add_label_3d(air_body, Vector3(-225.0, 13.0, 655.4), "ESCOBAR INT'L · VICE CITY", Color(1.0, 0.46, 0.84), 48, 0.0)
	GameState.building_footprints.append({"rect": Rect2(-271.0, 616.0, 92.0, 38.0), "color": Color(0.32, 0.36, 0.44)})

	# 5. 航空指挥塔台 (ATC Control Tower, X = -325, Z = 615, 高 36m)
	_add_static_cyl(air_body, Vector3(-325.0, 14.0, 615.0), 4.6, 28.0, conc_mat)
	_add_static_cyl(air_body, Vector3(-325.0, 30.8, 615.0), 7.8, 5.4, term_glass)
	_add_mesh_cyl(air_body, Vector3(-325.0, 34.0, 615.0), 8.4, 1.2, term_wall)
	_add_mesh_cyl(air_body, Vector3(-325.0, 36.6, 615.0), 0.45, 4.2, conc_mat)
	_add_mesh_cyl(air_body, Vector3(-325.0, 39.0, 615.0), 0.72, 0.72, beacon_red)
	GameState.building_footprints.append({"rect": Rect2(-333.0, 607.0, 16.0, 16.0), "color": Color(0.38, 0.42, 0.48)})

	# 6. 停机坪大型机库与 3 架经典 80 年代喷气客机 (Vice Air Jetliners)
	for hx: float in [-425.0, -525.0]:
		_add_static_box(air_body, Vector3(hx, 7.0, 718.0), Vector3(38.0, 14.0, 32.0), conc_mat)
		var hr := MeshInstance3D.new()
		var hcm := CylinderMesh.new()
		hcm.top_radius = 19.0
		hcm.bottom_radius = 19.0
		hcm.height = 32.0
		hcm.radial_segments = 18
		hr.mesh = hcm
		hr.rotation_degrees.x = 90.0
		hr.scale = Vector3(1.0, 1.0, 0.38)
		hr.position = Vector3(hx, 14.0, 718.0)
		hr.material_override = term_wall
		air_body.add_child(hr)
		GameState.building_footprints.append({"rect": Rect2(hx - 19.0, 702.0, 38.0, 32.0), "color": Color(0.30, 0.34, 0.38)})

	for ap: Dictionary in [
		{"pos": Vector3(-200.0, 0.0, 712.0), "yaw": 0.0},
		{"pos": Vector3(-275.0, 0.0, 718.0), "yaw": 24.0},
		{"pos": Vector3(-475.0, 0.0, 814.0), "yaw": 90.0}
	]:
		_build_parked_airliner(air_root, ap["pos"], float(ap["yaw"]), term_wall, vice_pink, term_glass)

	# 7. 巴克斯特空军基地 (Fort Baxter Air Base, X: -585 .. -425, Z: 555 .. 680)
	_add_static_box(air_body, Vector3(-548.0, 6.0, 608.0), Vector3(34.0, 12.0, 42.0), olive_mil)
	_add_mesh_box(air_body, Vector3(-548.0, 12.4, 608.0), Vector3(35.0, 0.8, 43.0), conc_mat)
	_add_static_cyl(air_body, Vector3(-455.0, 6.0, 578.0), 6.4, 6.0, term_wall)
	for wt: Vector3 in [Vector3(-432.0, 0.0, 565.0), Vector3(-432.0, 0.0, 665.0), Vector3(-580.0, 0.0, 565.0), Vector3(-580.0, 0.0, 665.0)]:
		_add_static_box(air_body, wt + Vector3(0.0, 5.5, 0.0), Vector3(3.4, 11.0, 3.4), olive_mil)
		_add_mesh_box(air_body, wt + Vector3(0.0, 11.4, 0.0), Vector3(4.6, 0.8, 4.6), conc_mat)
	_add_label_3d(air_body, Vector3(-428.0, 6.5, 618.0), "FORT BAXTER AIR BASE · 巴克斯特空军基地", Color(0.56, 1.0, 0.48), 38, 90.0)
	GameState.building_footprints.append({"rect": Rect2(-565.0, 587.0, 34.0, 42.0), "color": Color(0.24, 0.32, 0.22)})

	# 8. 机场黄黑条纹特技飞车跳台（经典罪恶都市机场飞车点！）
	for rx_s: float in [-410.0, -280.0]:
		_add_static_box(air_body, Vector3(rx_s, 1.4, 812.0), Vector3(14.0, 0.45, 7.6), yellow_paint, Vector3(0.0, 0.0, 16.0))
		GameState.stunt_ramps.append({
			"name": "埃斯科巴跑道特技跳台",
			"pos": Vector3(rx_s, 0.0, 812.0),
			"entry_pos": Vector3(rx_s - 6.5, 0.0, 812.0),
			"color": Color(1.0, 0.78, 0.16)
		})


func _build_parked_airliner(parent: Node3D, pos: Vector3, yaw_deg: float, _body_mat: Material, _stripe_mat: Material, _glass_mat: Material) -> void:
	# 1986 罪恶航空 Vice Air 喷气客机：加载带客舱舷窗与迈阿密粉青腰线的平滑曲面 .glb 客机模型
	var plane := StaticBody3D.new()
	plane.collision_layer = 1
	plane.position = pos
	plane.rotation_degrees.y = yaw_deg
	parent.add_child(plane)
	var cs := CollisionShape3D.new()
	var bsh := BoxShape3D.new()
	bsh.size = Vector3(5.0, 4.6, 34.0)
	cs.shape = bsh
	cs.position = Vector3(0.0, 3.8, 0.0)
	plane.add_child(cs)
	var air_path: String = "res://assets/models/marine_air/vice_airliner.glb"
	if ResourceLoader.exists(air_path):
		var packed_a := load(air_path) as PackedScene
		if packed_a != null:
			var a_inst := packed_a.instantiate() as Node3D
			if a_inst != null:
				a_inst.rotation_degrees.y = 180.0
				plane.add_child(a_inst)


func _build_walk_in_interiors() -> void:
	var int_root := Node3D.new()
	int_root.name = "SeamlessWalkInInteriors"
	add_child(int_root)

	# 1. 海景酒店 (Ocean View Hotel — 汤米·维尔切蒂起点安全屋！X = 254, Z = 215，正门直面 Ocean Drive)
	var ocean_view: InteriorBuilding = InteriorBuildingScript.new()
	ocean_view.name = "OceanViewHotelSafehouse"
	ocean_view.position = Vector3(254.0, 0.0, 215.0)
	int_root.add_child(ocean_view)
	ocean_view.setup_interior("safehouse_motel", "OCEAN VIEW HOTEL", Color(1.0, 0.34, 0.78))
	GameState.building_footprints.append({"rect": Rect2(248.0, 209.0, 12.2, 12.2), "color": Color(0.56, 0.24, 0.46)})
	GameState.shop_markers.append({
		"id": "safehouse",
		"name": "海景酒店安全屋 Ocean View Hotel (存档/衣柜/武器架)",
		"pos": Vector3(254.0, 0.0, 215.0),
		"radius": 0.0,
		"cost": 0,
		"color": Color(1.0, 0.42, 0.82)
	})

	# 2. 海滩区经典 1986 Well Stacked 披萨店（海景酒店北侧 50m，随时步入吃披萨回血或持枪打劫！）
	var store_east: InteriorBuilding = InteriorBuildingScript.new()
	store_east.name = "OceanBeachWellStackedPizza"
	store_east.position = Vector3(254.0, 0.0, 165.0)
	int_root.add_child(store_east)
	store_east.setup_interior("convenience_store", "WELL STACKED PIZZA CO.", Color(0.98, 0.32, 0.22))
	GameState.building_footprints.append({"rect": Rect2(248.0, 158.8, 12.0, 12.4), "color": Color(0.54, 0.22, 0.18)})
	GameState.shop_markers.append({
		"id": "convenience_247",
		"name": "Well Stacked 披萨店 (吃披萨回血/持枪打劫)",
		"pos": Vector3(254.0, 0.0, 165.0),
		"radius": 0.0,
		"cost": 45,
		"color": Color(0.98, 0.36, 0.24)
	})

	# 3. 海滩区步入式 AMMU-NATION 军火店（海景酒店与披萨店之间 X = 254, Z = 190，随时走入选购全系枪械与防弹衣！）
	var ammu_beach: InteriorBuilding = InteriorBuildingScript.new()
	ammu_beach.name = "OceanBeachAmmuNationWalkIn"
	ammu_beach.position = Vector3(254.0, 0.0, 190.0)
	int_root.add_child(ammu_beach)
	ammu_beach.setup_interior("ammu_nation", "AMMU-NATION", Color(0.98, 0.24, 0.26))
	GameState.building_footprints.append({"rect": Rect2(248.0, 183.9, 12.0, 12.2), "color": Color(0.58, 0.18, 0.24)})
	GameState.shop_markers.append({
		"id": "ammu_nation_walkin",
		"name": "AMMU-NATION 海滩军火店 (步入选购全系枪械/护甲)",
		"pos": Vector3(254.0, 0.0, 190.0),
		"radius": 0.0,
		"cost": 450,
		"color": Color(1.0, 0.26, 0.28)
	})

	# 4. 华盛顿海滩步入式 BUNCH OF TOOLS 五金工具店（X = 254, Z = 138，专卖电锯/武士刀/开山刀/手雷/燃烧瓶！）
	var hw_beach: InteriorBuilding = InteriorBuildingScript.new()
	hw_beach.name = "WashingtonBunchOfTools"
	hw_beach.position = Vector3(254.0, 0.0, 138.0)
	int_root.add_child(hw_beach)
	hw_beach.setup_interior("hardware_store", "BUNCH OF TOOLS", Color(1.0, 0.84, 0.16))
	GameState.building_footprints.append({"rect": Rect2(248.0, 131.9, 12.0, 12.2), "color": Color(0.18, 0.38, 0.68)})
	GameState.shop_markers.append({
		"id": "hardware_store_walkin",
		"name": "BUNCH OF TOOLS 五金店 (步入购买电锯/武士刀/燃烧瓶)",
		"pos": Vector3(254.0, 0.0, 138.0),
		"radius": 0.0,
		"cost": 200,
		"color": Color(1.0, 0.84, 0.18)
	})

	# 5. 罪恶角步入式 THE MALIBU CLUB 马里布夜总会（X = 254, Z = -195，霓虹迪斯科舞池与鸡尾酒吧台！）
	var malibu_walkin: InteriorBuilding = InteriorBuildingScript.new()
	malibu_walkin.name = "MalibuClubWalkIn"
	malibu_walkin.position = Vector3(254.0, 0.0, -195.0)
	int_root.add_child(malibu_walkin)
	malibu_walkin.setup_interior("malibu_club", "THE MALIBU CLUB", Color(1.0, 0.28, 0.78))
	GameState.building_footprints.append({"rect": Rect2(246.0, -203.0, 16.0, 16.0), "color": Color(0.68, 0.18, 0.56)})
	GameState.shop_markers.append({
		"id": "malibu_club_walkin",
		"name": "THE MALIBU CLUB 马里布夜总会 (步入迪斯科舞池/吧台)",
		"pos": Vector3(254.0, 0.0, -195.0),
		"radius": 0.0,
		"cost": 50,
		"color": Color(1.0, 0.30, 0.80)
	})

	# 6. 小海地 / 市中心药店便利店 (Ryton Aide Pharmacy)
	var store_west: InteriorBuilding = InteriorBuildingScript.new()
	store_west.name = "LittleHaitiPharmacy"
	store_west.position = Vector3(-172.0, 0.0, -26.0)
	int_root.add_child(store_west)
	store_west.setup_interior("convenience_store", "RYTON AIDE 药房便利店", Color(0.20, 0.92, 0.98))
	GameState.building_footprints.append({"rect": Rect2(-178.0, -32.2, 12.0, 12.4), "color": Color(0.14, 0.42, 0.48)})
	GameState.shop_markers.append({
		"id": "convenience_247",
		"name": "小海地药房便利店 (可步入购物/打劫)",
		"pos": Vector3(-172.0, 0.0, -26.0),
		"radius": 0.0,
		"cost": 45,
		"color": Color(0.20, 0.92, 0.98)
	})

	# 7. 海滩大道南海滩 Art Deco 露天咖啡座、条纹遮阳伞、棕榈花池与霓虹灯柱（丰满海景酒店沿街烟火气）
	_build_ocean_drive_sidewalk_life(int_root)


func _build_ocean_drive_sidewalk_life(parent: Node3D) -> void:
	var life_root := Node3D.new()
	life_root.name = "OceanDriveSidewalkLife"
	parent.add_child(life_root)
	var table_m := _make_mat(Color(0.96, 0.94, 0.90), 0.38, 0.08)
	var pole_m := _make_mat(Color(0.84, 0.86, 0.88), 0.22, 0.85)
	var planter_m := _make_mat(Color(0.95, 0.84, 0.78), 0.68, 0.02)
	var neon_pink := _make_mat(Color(1.0, 0.30, 0.78), 0.16, 0.1, Color(1.0, 0.24, 0.74), 2.0)
	var neon_cyan := _make_mat(Color(0.12, 0.94, 0.98), 0.16, 0.1, Color(0.10, 0.90, 0.96), 2.0)
	var canopy_cols: Array[Color] = [
		Color(1.0, 0.34, 0.66),
		Color(0.12, 0.84, 0.88),
		Color(1.0, 0.54, 0.26),
		Color(0.96, 0.82, 0.22),
	]
	var cafe_zs: Array[float] = [225.5, 204.0, 199.0, 179.5, 174.5, 155.0, 149.5]
	for idx: int in range(cafe_zs.size()):
		var cz: float = cafe_zs[idx]
		var cx: float = 263.4
		# 露天圆桌 + 遮阳伞 + 双侧白椅
		_add_mesh_cyl(life_root, Vector3(cx, 0.42, cz), 0.04, 0.84, pole_m)
		_add_mesh_cyl(life_root, Vector3(cx, 0.84, cz), 0.56, 0.06, table_m)
		_add_mesh_cyl(life_root, Vector3(cx, 1.56, cz), 0.032, 2.2, pole_m)
		var umb := MeshInstance3D.new()
		var um_c := CylinderMesh.new()
		um_c.top_radius = 0.08
		um_c.bottom_radius = 1.38
		um_c.height = 0.44
		um_c.radial_segments = 10
		umb.mesh = um_c
		umb.position = Vector3(cx, 2.52, cz)
		umb.material_override = _make_mat(canopy_cols[idx % canopy_cols.size()], 0.62, 0.02)
		life_root.add_child(umb)
		for side_c: float in [-0.78, 0.78]:
			_add_mesh_box(life_root, Vector3(cx, 0.46, cz + side_c), Vector3(0.42, 0.06, 0.42), table_m)
			_add_mesh_box(life_root, Vector3(cx, 0.74, cz + side_c * 1.24), Vector3(0.42, 0.54, 0.06), table_m)
			_add_mesh_box(life_root, Vector3(cx, 0.23, cz + side_c), Vector3(0.36, 0.44, 0.36), pole_m)
		# 每隔一组放置热带盆栽与 Art Deco 霓虹石墩
		if idx % 2 == 0:
			_add_mesh_box(life_root, Vector3(cx - 0.9, 0.36, cz - 2.4), Vector3(0.95, 0.72, 0.95), planter_m)
			_add_mesh_box(life_root, Vector3(cx - 0.9, 0.78, cz - 2.4), Vector3(0.98, 0.08, 0.98), neon_pink if idx % 4 == 0 else neon_cyan)
			var palm_s: Node3D = AssetLibrary.instantiate_by_height("res://assets/models/nature/potted_palm.glb", 2.25, cz * 13.0, true, 0.02)
			if palm_s != null:
				palm_s.position = Vector3(cx - 0.9, 0.68, cz - 2.4)
				life_root.add_child(palm_s)


func _build_wooden_marina(parent: Node3D, node_name: String, shore_pos: Vector3, length_x: float, dir_x: float, neon_col: Color) -> void:
	var dock := StaticBody3D.new()
	dock.name = node_name
	dock.collision_layer = 1
	dock.position = shore_pos
	parent.add_child(dock)

	var wood_mat := AssetLibrary.make_pbr_mat("wood_planks", Color(0.72, 0.55, 0.38), Vector3(0.28, 0.28, 0.28), 0.80, 0.02, 1.1, true)
	var post_mat := _make_mat(Color(0.32, 0.23, 0.15), 0.85, 0.0)
	var neon_mat := _make_mat(neon_col, 0.18, 0.15, neon_col, 3.2)

	var cx: float = dir_x * length_x * 0.5
	# 主木栈桥（顶面 y = 0.24，高于海平面，行人可直接走过去按 F 登艇）
	_add_static_box(dock, Vector3(cx, 0.02, 0.0), Vector3(length_x, 0.44, 6.2), wood_mat)
	# 岸端平滑连接坡道 + 末端横向 T 字泊船浮码头 + 水中登岸踏步
	_add_static_box(dock, Vector3(-dir_x * 2.2, 0.02, 0.0), Vector3(5.0, 0.36, 6.0), wood_mat, Vector3(0.0, 0.0, dir_x * 3.5))
	var tip_x: float = dir_x * (length_x + 2.4)
	_add_static_box(dock, Vector3(tip_x, 0.02, 0.0), Vector3(5.2, 0.44, 20.0), wood_mat)
	_add_static_box(dock, Vector3(tip_x + dir_x * 2.6, -0.32, 0.0), Vector3(2.4, 0.55, 6.0), wood_mat)

	for side_z: float in [-2.95, 2.95]:
		_add_mesh_box(dock, Vector3(cx, 0.28, side_z), Vector3(length_x, 0.10, 0.18), neon_mat)
	for bollard_z: float in [-8.5, -3.5, 3.5, 8.5]:
		_add_mesh_cyl(dock, Vector3(tip_x + dir_x * 2.1, 0.52, bollard_z), 0.20, 0.60, post_mat)
	var p_step: float = 7.5
	var d_cur: float = 4.0
	while d_cur <= length_x + 2.0:
		for sz_p: float in [-2.6, 2.6]:
			_add_mesh_cyl(dock, Vector3(dir_x * d_cur, -0.9, sz_p), 0.24, 2.3, post_mat)
		d_cur += p_step
	_add_label_3d(dock, Vector3(dir_x * 3.5, 2.8, 0.0), "VICE MARINA · 游艇快艇码头", neon_col.lightened(0.2), 28, -90.0 * dir_x)


func _build_helipad(parent: Node3D, node_name: String, title: String, pad_pos: Vector3, accent_col: Color) -> void:
	var pad := StaticBody3D.new()
	pad.name = node_name
	pad.collision_layer = 1
	pad.position = pad_pos
	parent.add_child(pad)

	var pad_dark := AssetLibrary.make_pbr_mat("asphalt_02", Color(0.20, 0.22, 0.25), Vector3(0.25, 0.25, 0.25), 0.82, 0.04, 0.7, true)
	var h_white := _make_mat(Color(0.94, 0.92, 0.84), 0.64, 0.04)
	var ring_paint := _make_mat(Color(0.94, 0.74, 0.18), 0.58, 0.06)
	var lamp_led := _make_mat(accent_col, 0.20, 0.12, accent_col, 1.35)

	_add_static_cyl(pad, Vector3(0.0, 0.06, 0.0), 7.8, 0.12, pad_dark)
	var torus := TorusMesh.new()
	torus.inner_radius = 6.95
	torus.outer_radius = 7.35
	var t_mi := MeshInstance3D.new()
	t_mi.mesh = torus
	t_mi.scale = Vector3(1.0, 0.12, 1.0)
	t_mi.material_override = ring_paint
	t_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t_mi.position = Vector3(0.0, 0.13, 0.0)
	pad.add_child(t_mi)

	# 写实航空标线漆 [ H ] 停机坪标记与低矮导航灯
	_add_mesh_box(pad, Vector3(-1.9, 0.13, 0.0), Vector3(0.85, 0.02, 5.4), h_white)
	_add_mesh_box(pad, Vector3(1.9, 0.13, 0.0), Vector3(0.85, 0.02, 5.4), h_white)
	_add_mesh_box(pad, Vector3(0.0, 0.13, 0.0), Vector3(3.8, 0.02, 0.85), h_white)

	for i_b: int in range(8):
		var a_b: float = float(i_b) * TAU / 8.0
		_add_mesh_cyl(pad, Vector3(cos(a_b) * 7.55, 0.16, sin(a_b) * 7.55), 0.14, 0.14, lamp_led)

	GameState.helipad_markers.append({
		"name": title,
		"pos": pad_pos + Vector3(0.0, 0.22, 0.0),
		"color": accent_col
	})


func _register_sky_elevator(parent: Node3D, ground_pos: Vector3, roof_pos: Vector3, tower_label: String, col: Color) -> void:
	_build_glow_pad(parent, ground_pos + Vector3(0.0, 0.04, 0.0), 2.8, col)
	_add_label_3d(parent, ground_pos + Vector3(0.0, 2.7, 0.0), "▲ 摩天楼顶直达电梯 (" + tower_label + ")", col.lightened(0.22), 26, 90.0)
	GameState.shop_markers.append({
		"id": "sky_elevator",
		"name": "直达 " + tower_label + " 停机坪",
		"pos": ground_pos,
		"target_pos": roof_pos + Vector3(0.0, 0.35, 0.0),
		"radius": 4.2,
		"cost": 0,
		"color": col
	})

	_build_glow_pad(parent, roof_pos + Vector3(0.0, 0.04, 0.0), 2.4, col)
	GameState.shop_markers.append({
		"id": "sky_elevator",
		"name": "返回一楼街道大厅",
		"pos": roof_pos,
		"target_pos": ground_pos + Vector3(0.0, 0.35, 0.0),
		"radius": 3.8,
		"cost": 0,
		"color": col
	})


func _build_stunt_ramps() -> void:
	var ramp_root := Node3D.new()
	ramp_root.name = "StuntRamps"
	add_child(ramp_root)

	var ramps: Array[Dictionary] = [
		{
			"pos": Vector3(304.0, 0.0, -8.0),
			"yaw": 0.0,
			"width": 7.2,
			"name": "Ocean Drive 霓虹高架飞跃引桥",
			"accent": Color(1.0, 0.24, 0.74)
		},
		{
			"pos": Vector3(64.0, 6.2, -260.0),
			"yaw": 90.0,
			"width": 5.4,
			"name": "跨海斜拉大桥 12m 高空飞跃台",
			"accent": Color(0.08, 0.96, 0.92)
		},
		{
			"pos": Vector3(346.0, 0.0, 34.0),
			"yaw": 0.0,
			"width": 7.2,
			"name": "黄金海岸飞跃观景栈桥跳台",
			"accent": Color(1.0, 0.68, 0.16)
		},
		{
			"pos": Vector3(-134.0, 0.0, 56.0),
			"yaw": 0.0,
			"width": 7.0,
			"name": "市中心摩天海湾高架飞跃台",
			"accent": Color(0.24, 0.82, 1.0)
		},
		{
			"pos": Vector3(-232.0, 0.0, 312.0),
			"yaw": 0.0,
			"width": 7.2,
			"name": "深水港区重工高架跳台",
			"accent": Color(1.0, 0.36, 0.24)
		},
	]

	var deck_mat := AssetLibrary.make_pbr_mat("asphalt_02", Color(0.45, 0.46, 0.49), Vector3(0.35, 0.35, 0.35), 0.78, 0.05, 1.0, true)
	var conc_mat := AssetLibrary.make_pbr_mat("brushed_concrete", Color(0.76, 0.77, 0.79), Vector3(0.25, 0.25, 0.25), 0.80, 0.04, 0.9, true)
	var steel_mat := _make_mat(Color(0.24, 0.26, 0.30), 0.38, 0.78)

	# 四段相切圆弧抬升高架引桥曲线（入口零台阶贴地 -> 18.4° 高空起跳唇口，高速冲坡丝滑不磕底盘）
	var profile: Array[Vector2] = [
		Vector2(1.2, -0.04),
		Vector2(-5.5, 0.56),
		Vector2(-13.0, 1.92),
		Vector2(-20.5, 3.72),
		Vector2(-27.8, 6.14),
	]
	var slab_thick: float = 0.68

	for r: Dictionary in ramps:
		var base_pos: Vector3 = r["pos"]
		var yaw_deg: float = float(r["yaw"])
		var yaw_rad: float = deg_to_rad(yaw_deg)
		var rw: float = float(r["width"])
		var accent_col: Color = r["accent"]
		var hazard_amber := _make_mat(Color(0.92, 0.66, 0.12), 0.48, 0.12)
		var rail_galv := _make_mat(Color(0.68, 0.70, 0.74), 0.36, 0.72)
		var beacon_amber := _make_mat(Color(1.0, 0.62, 0.14), 0.20, 0.10, Color(1.0, 0.58, 0.10), 1.35)

		var holder := StaticBody3D.new()
		holder.collision_layer = 1
		holder.position = base_pos
		holder.rotation_degrees.y = yaw_deg
		ramp_root.add_child(holder)

		for s_idx: int in range(profile.size() - 1):
			var p0: Vector2 = profile[s_idx]
			var p1: Vector2 = profile[s_idx + 1]
			var dz: float = p0.x - p1.x
			var dy: float = p1.y - p0.y
			var exact_len: float = sqrt(dz * dz + dy * dy)
			var pitch_rad: float = atan2(dy, dz)
			var pitch_deg: float = rad_to_deg(pitch_rad)
			var mid_top := Vector3(0.0, (p0.y + p1.y) * 0.5, (p0.x + p1.x) * 0.5)
			var up_n := Vector3(0.0, cos(pitch_rad), sin(pitch_rad))
			var slab_center: Vector3 = mid_top - up_n * (slab_thick * 0.5)
			_add_static_box(holder, slab_center, Vector3(rw, slab_thick, exact_len + 0.36), deck_mat, Vector3(pitch_deg, 0.0, 0.0))

			# 写实镀锌钢防撞护栏与路面黄色警示虚线（彻底告别玩具荧光粉蓝条！）
			for side_s: float in [-1.0, 1.0]:
				var rail_pos: Vector3 = mid_top + Vector3(side_s * (rw * 0.5 - 0.16), 0.24, 0.0)
				_add_mesh_box(holder, rail_pos, Vector3(0.22, 0.42, exact_len + 0.2), rail_galv if s_idx % 2 == 0 else hazard_amber).rotation_degrees.x = pitch_deg
			var center_strip: MeshInstance3D = _add_mesh_box(holder, mid_top + up_n * 0.025, Vector3(0.20, 0.03, exact_len * 0.65), hazard_amber)
			center_strip.rotation_degrees.x = pitch_deg

		# 高架混凝土双排立柱与横梁（支撑高空起跳台）
		var pier_points: Array[Vector2] = [Vector2(-10.5, 1.45), Vector2(-18.5, 3.22), Vector2(-26.4, 5.72)]
		for pp: Vector2 in pier_points:
			var col_h: float = pp.y - 0.45
			if col_h > 0.6:
				for px_s: float in [-1.0, 1.0]:
					_add_static_cyl(holder, Vector3(px_s * (rw * 0.36), col_h * 0.5, pp.x), 0.42, col_h, conc_mat)
				_add_mesh_box(holder, Vector3(0.0, col_h - 0.12, pp.x), Vector3(rw * 0.92, 0.42, 0.85), conc_mat)

		# 入口工业钢结构龙门架 + 琥珀色坡顶安全航标灯
		for gx_s: float in [-1.0, 1.0]:
			_add_mesh_box(holder, Vector3(gx_s * (rw * 0.5 + 0.22), 2.35, 0.6), Vector3(0.32, 4.7, 0.36), steel_mat)
			_add_mesh_box(holder, Vector3(gx_s * (rw * 0.5 - 0.18), 6.55, -27.6), Vector3(0.22, 0.85, 0.22), beacon_amber)
		_add_mesh_box(holder, Vector3(0.0, 4.65, 0.6), Vector3(rw + 0.85, 0.52, 0.42), steel_mat)
		_add_mesh_box(holder, Vector3(0.0, 4.65, 0.84), Vector3(rw + 0.40, 0.10, 0.06), hazard_amber)

		var sign_lbl := Label3D.new()
		sign_lbl.text = "▲ STUNT JUMP · 高架飞跃 ▲"
		sign_lbl.font_size = 44
		sign_lbl.pixel_size = 0.0085
		sign_lbl.modulate = Color(0.98, 0.99, 1.0)
		sign_lbl.outline_modulate = accent_col.darkened(0.45)
		sign_lbl.outline_size = 10
		sign_lbl.position = Vector3(0.0, 4.65, 0.92)
		holder.add_child(sign_lbl)

		var fwd_world := Vector3(-sin(yaw_rad), 0.0, -cos(yaw_rad))
		var lip_world: Vector3 = base_pos + fwd_world * 27.8 + Vector3(0.0, 6.14, 0.0)
		var runway_world: Vector3 = base_pos - fwd_world * 38.0 + Vector3(0.0, 0.26, 0.0)
		GameState.stunt_ramps.append({
			"pos": lip_world,
			"entry_pos": base_pos,
			"runway_pos": runway_world,
			"yaw": yaw_rad,
			"name": String(r["name"]),
			"color": accent_col,
		})


func _build_perimeter_guardrails() -> void:
	var border := StaticBody3D.new()
	border.name = "WorldPerimeter"
	border.collision_layer = 1
	add_child(border)
	var rail_mat := _make_mat(Color(0.82, 0.84, 0.88), 0.65, 0.2)

	# 西岸外环与南北外环公路护栏（西岸南端在 X = -380 处留出 32m 宽跨泽公路门户直通大沼泽地！）
	_add_static_box(border, Vector3(-588.0, 1.2, 0.0), Vector3(2.0, 2.6, 1040.0), rail_mat)
	_add_static_box(border, Vector3(-360.0, 1.2, -512.0), Vector3(470.0, 2.6, 2.0), rail_mat)
	_add_static_box(border, Vector3(-495.5, 1.2, 512.0), Vector3(199.0, 2.6, 2.0), rail_mat)
	_add_static_box(border, Vector3(-244.5, 1.2, 512.0), Vector3(239.0, 2.6, 2.0), rail_mat)
	_add_static_box(border, Vector3(240.0, 1.2, -512.0), Vector3(180.0, 2.6, 2.0), rail_mat)
	_add_static_box(border, Vector3(240.0, 1.2, 512.0), Vector3(180.0, 2.6, 2.0), rail_mat)

	# 东侧外洋深海安全隐形边界扩至 X = 655（绕行整座海景栈桥与外海游艇巡航畅通无阻！）
	var sea_limit := CollisionShape3D.new()
	var sea_box := BoxShape3D.new()
	sea_box.size = Vector3(4.0, 48.0, 1080.0)
	sea_limit.shape = sea_box
	sea_limit.position = Vector3(655.0, 16.0, 0.0)
	border.add_child(sea_limit)


func _build_palm_tree(parent: Node3D, pos: Vector3, scale_factor: float = 1.0) -> void:
	var tree := StaticBody3D.new()
	tree.collision_layer = 16
	tree.position = pos
	parent.add_child(tree)

	var col := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.40 * scale_factor
	cyl.height = 7.8 * scale_factor
	col.shape = cyl
	col.position = Vector3(0.0, 3.9 * scale_factor, 0.0)
	tree.add_child(col)

	var hash_i: int = absi(int(pos.x * 13.0 + pos.z * 29.0))
	var palm_glb: String = "res://assets/models/nature/coconut_palm.glb" if (hash_i % 2 == 0) else "res://assets/models/nature/palm_tree.glb"
	var yaw_p: float = fmod(absf(pos.x * 37.0 + pos.z * 53.0), 360.0)
	var palm_node: Node3D = AssetLibrary.instantiate_by_height(palm_glb, 9.8 * scale_factor, yaw_p, true, 0.08)
	if palm_node != null:
		_set_visibility_range_recursive(palm_node, 210.0)
		tree.add_child(palm_node)
		return

	# 兜底程序化椰树
	tree.scale = Vector3.ONE * scale_factor
	var lean_dir: float = sin(pos.z * 0.31 + pos.x * 0.17) * 0.055
	var cur := Vector3.ZERO
	for seg: int in range(7):
		var seg_mesh := CylinderMesh.new()
		seg_mesh.bottom_radius = lerpf(0.34, 0.15, float(seg) / 7.0)
		seg_mesh.top_radius = lerpf(0.30, 0.13, float(seg + 1) / 7.0)
		seg_mesh.height = 1.38
		seg_mesh.radial_segments = 12
		var mi := MeshInstance3D.new()
		mi.mesh = seg_mesh
		mi.material_override = _palm_trunk_mat
		cur += Vector3(lean_dir * float(seg) * 0.15, 1.24, 0.0)
		mi.position = cur
		mi.rotation_degrees.z = -lean_dir * float(seg) * 18.0
		tree.add_child(mi)

	var crown_pos: Vector3 = cur + Vector3(0.0, 0.68, 0.0)
	var nut := MeshInstance3D.new()
	var nsm := SphereMesh.new()
	nsm.radius = 0.28
	nsm.height = 0.48
	nut.mesh = nsm
	nut.position = crown_pos
	nut.material_override = _palm_trunk_mat
	tree.add_child(nut)

	for f: int in range(9):
		var frond := MeshInstance3D.new()
		frond.mesh = _curbed_frond_mesh
		frond.material_override = _palm_leaf_mat
		frond.position = crown_pos
		frond.rotation_degrees = Vector3(
			-12.0 + float(f % 3) * 11.0,
			float(f) * (360.0 / 9.0) + pos.z * 2.3,
			0.0
		)
		tree.add_child(frond)


func _build_curved_street_lamp(parent: Node3D, pos: Vector3, vice_pink: bool, yaw_deg: float = 0.0) -> void:
	var lamp: BreakableProp = BreakablePropScript.new()
	lamp.configure_prop("lamppost")
	lamp.collision_layer = 16
	lamp.position = pos
	lamp.rotation_degrees.y = yaw_deg
	parent.add_child(lamp)

	var lamp_glb: Node3D = AssetLibrary.instantiate_by_height("res://assets/models/props/street_light.glb", 8.2, 90.0, false, 0.04)
	if lamp_glb != null:
		_set_visibility_range_recursive(lamp_glb, 145.0)
		lamp.add_child(lamp_glb)
	else:
		var pole_mat := _make_mat(Color(0.22, 0.25, 0.30), 0.35, 0.72)
		var bulb_col: Color = Color(1.0, 0.78, 0.92) if vice_pink else Color(1.0, 0.91, 0.75)
		var bulb_mat := _make_mat(bulb_col, 0.12, 0.0, bulb_col, 3.4)
		var pole := MeshInstance3D.new()
		var pcm := CylinderMesh.new()
		pcm.bottom_radius = 0.14
		pcm.top_radius = 0.08
		pcm.height = 7.8
		pcm.radial_segments = 12
		pole.mesh = pcm
		pole.material_override = pole_mat
		pole.position = Vector3(0.0, 3.9, 0.0)
		lamp.add_child(pole)

		var arm := MeshInstance3D.new()
		var acm := CapsuleMesh.new()
		acm.radius = 0.055
		acm.height = 2.1
		arm.mesh = acm
		arm.material_override = pole_mat
		arm.position = Vector3(-0.72, 7.95, 0.0)
		arm.rotation_degrees.z = 68.0
		lamp.add_child(arm)

		var head := MeshInstance3D.new()
		var hsm := SphereMesh.new()
		hsm.radius = 1.0
		hsm.height = 2.0
		head.mesh = hsm
		head.scale = Vector3(0.46, 0.12, 0.24)
		head.position = Vector3(-1.55, 8.15, 0.0)
		head.material_override = bulb_mat
		lamp.add_child(head)

	var street_light := OmniLight3D.new()
	street_light.light_color = Color(1.0, 0.68, 0.86) if vice_pink else Color(1.0, 0.88, 0.68)
	street_light.omni_range = 34.0
	street_light.omni_attenuation = 1.05
	street_light.shadow_enabled = false
	street_light.distance_fade_enabled = true
	street_light.distance_fade_begin = 72.0
	street_light.distance_fade_length = 24.0
	street_light.position = Vector3(-1.35, 7.55, 0.0)
	street_light.visible = false
	lamp.add_child(street_light)
	_night_lights.append({"light": street_light, "energy": 1.68})

	var cs := CollisionShape3D.new()
	var cyl_s := CylinderShape3D.new()
	cyl_s.radius = 0.24
	cyl_s.height = 7.8
	cs.shape = cyl_s
	cs.position = Vector3(0.0, 3.9, 0.0)
	lamp.add_child(cs)


func _build_lifeguard_tower(parent: Node3D, pos: Vector3, accent: Color) -> void:
	# 经典迈阿密海滩 Art Deco 实木高脚救生塔（四木桩+交叉斜撑+木甲板护栏+百叶瞭望窗+坡屋顶+救生浮标）
	var hut := StaticBody3D.new()
	hut.collision_layer = 1
	hut.position = pos
	parent.add_child(hut)
	var wood_stilts := AssetLibrary.make_pbr_mat("wood_planks", Color(0.62, 0.50, 0.38), Vector3(0.5, 0.5, 0.5), 0.78, 0.02, 0.85, true)
	var cabin_wood := AssetLibrary.make_pbr_mat("wood_planks", accent.lerp(Color(0.95, 0.94, 0.90), 0.35), Vector3(0.55, 0.55, 0.55), 0.68, 0.04, 0.8, true)
	var white_trim := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.95, 0.95, 0.96), Vector3(0.4, 0.4, 0.4), 0.62, 0.04, 0.6, true)
	var win_dark := _make_mat(Color(0.10, 0.16, 0.22), 0.12, 0.55)
	var buoy_red := _make_mat(Color(0.92, 0.14, 0.16), 0.32, 0.08)
	# 1. 四根实木高脚支柱 + 交叉斜撑
	for sx: float in [-1.45, 1.45]:
		for sz_off: float in [-1.45, 1.45]:
			_add_static_box(hut, Vector3(sx, 1.05, sz_off), Vector3(0.22, 2.1, 0.22), wood_stilts)
	_add_cable_rod(hut, Vector3(-1.4, 0.2, -1.4), Vector3(1.4, 1.9, -1.4), 0.07, wood_stilts)
	_add_cable_rod(hut, Vector3(1.4, 0.2, -1.4), Vector3(-1.4, 1.9, -1.4), 0.07, wood_stilts)
	_add_cable_rod(hut, Vector3(-1.4, 0.2, 1.4), Vector3(1.4, 1.9, 1.4), 0.07, wood_stilts)
	_add_cable_rod(hut, Vector3(1.4, 0.2, 1.4), Vector3(-1.4, 1.9, 1.4), 0.07, wood_stilts)
	# 2. 架空木甲板 + 环绕白漆护栏 + 西侧登塔木阶梯
	_add_static_box(hut, Vector3(0.0, 2.12, 0.0), Vector3(4.2, 0.20, 4.2), wood_stilts)
	for rail_z: float in [-2.02, 2.02]:
		_add_mesh_box(hut, Vector3(0.0, 3.02, rail_z), Vector3(4.1, 0.10, 0.10), white_trim)
	_add_mesh_box(hut, Vector3(2.02, 3.02, 0.0), Vector3(0.10, 0.10, 4.1), white_trim)
	for rx: float in [-1.98, 0.0, 1.98]:
		_add_mesh_box(hut, Vector3(rx, 2.58, -2.02), Vector3(0.10, 0.92, 0.10), white_trim)
		_add_mesh_box(hut, Vector3(rx, 2.58, 2.02), Vector3(0.10, 0.92, 0.10), white_trim)
	var ramp := _add_mesh_box(hut, Vector3(-2.75, 1.08, 0.0), Vector3(2.4, 0.14, 1.25), wood_stilts)
	ramp.rotation_degrees.z = 38.0
	# 3. 彩色木板瞭望亭身 + 四面观海玻璃窗 + 挑檐坡屋顶 + 红色救生浮标
	_add_static_box(hut, Vector3(0.0, 3.45, 0.0), Vector3(2.65, 2.45, 2.65), cabin_wood)
	_add_mesh_box(hut, Vector3(0.0, 3.82, 0.0), Vector3(2.74, 0.95, 2.15), win_dark)
	_add_mesh_box(hut, Vector3(0.0, 3.82, 0.0), Vector3(2.15, 0.95, 2.74), win_dark)
	var rf_a := _add_mesh_box(hut, Vector3(0.0, 4.92, -0.88), Vector3(3.8, 0.16, 2.15), white_trim)
	rf_a.rotation_degrees.x = -18.0
	var rf_b := _add_mesh_box(hut, Vector3(0.0, 4.92, 0.88), Vector3(3.8, 0.16, 2.15), white_trim)
	rf_b.rotation_degrees.x = 18.0
	_add_mesh_box(hut, Vector3(2.12, 2.72, 0.65), Vector3(0.16, 0.62, 0.24), buoy_red)


func _build_beach_umbrella(parent: Node3D, pos: Vector3, col: Color) -> void:
	var umb: BreakableProp = BreakablePropScript.new()
	umb.configure_prop("beach_umbrella")
	umb.collision_layer = 16
	umb.position = pos
	parent.add_child(umb)
	var umb_glb: Node3D = AssetLibrary.instantiate_by_height("res://assets/models/props/patio_umbrella.glb", 2.95, fmod(absf(pos.z * 19.0), 360.0), true, 0.05)
	if umb_glb != null:
		_set_visibility_range_recursive(umb_glb, 130.0)
		umb.add_child(umb_glb)
		var cs := CollisionShape3D.new()
		var cyl_s := CylinderShape3D.new()
		cyl_s.radius = 0.14
		cyl_s.height = 2.6
		cs.shape = cyl_s
		cs.position = Vector3(0.0, 1.3, 0.0)
		umb.add_child(cs)
		# 在每把沙滩伞旁摆放双人海滨躺椅，瞬间还原迈阿密 South Beach 度假感
		for ch_s: float in [-1.0, 1.0]:
			var chair: Node3D = AssetLibrary.instantiate_by_height("res://assets/models/props/beach_chair.glb", 0.78, 90.0 + ch_s * 12.0, true, 0.02)
			if chair != null:
				chair.position = pos + Vector3(0.55, 0.0, ch_s * 1.25)
				_set_visibility_range_recursive(chair, 95.0)
				parent.add_child(chair)
	else:
		_add_static_cyl(umb, Vector3(0.0, 1.25, 0.0), 0.08, 2.5, _make_mat(Color(0.92, 0.92, 0.94), 0.45, 0.25))
		var canopy := CylinderMesh.new()
		canopy.top_radius = 0.06
		canopy.bottom_radius = 1.95
		canopy.height = 0.72
		canopy.radial_segments = 14
		var cmi := MeshInstance3D.new()
		cmi.mesh = canopy
		cmi.material_override = _make_mat(col, 0.58, 0.0)
		cmi.position = Vector3(0.0, 2.58, 0.0)
		umb.add_child(cmi)


func _spawn_sculpted_yacht(parent: Node3D, pos: Vector3, yaw_deg: float, hull_col: Color, trim_col: Color) -> void:
	var boat := StaticBody3D.new()
	boat.collision_layer = 1
	boat.position = pos
	boat.rotation_degrees.y = yaw_deg
	parent.add_child(boat)

	var hull_mi := MeshInstance3D.new()
	hull_mi.mesh = _boat_hull_mesh
	hull_mi.material_override = _make_mat(hull_col, 0.16, 0.25)
	boat.add_child(hull_mi)

	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(4.0, 2.2, 14.0)
	cs.shape = bs
	cs.position = Vector3(0.0, 1.0, 0.0)
	boat.add_child(cs)

	# 流线型玻璃飞桥舱顶
	var cabin := MeshInstance3D.new()
	var csm := SphereMesh.new()
	csm.radius = 1.0
	csm.height = 2.0
	cabin.mesh = csm
	cabin.scale = Vector3(1.55, 0.85, 3.6)
	cabin.position = Vector3(0.0, 1.75, 0.4)
	cabin.material_override = _make_mat(Color(0.08, 0.16, 0.28), 0.08, 0.82)
	boat.add_child(cabin)

	var stripe := MeshInstance3D.new()
	var stm := CapsuleMesh.new()
	stm.radius = 0.08
	stm.height = 11.5
	stripe.mesh = stm
	stripe.rotation_degrees.x = 90.0
	stripe.position = Vector3(0.0, 1.32, 0.2)
	stripe.scale.x = 24.0
	stripe.material_override = _make_mat(trim_col, 0.18, 0.1, trim_col, 2.4)
	boat.add_child(stripe)


func _create_curved_frond_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var segs: int = 7
	var length: float = 3.6
	for i: int in range(segs):
		var t0: float = float(i) / float(segs)
		var t1: float = float(i + 1) / float(segs)
		var z0: float = t0 * length
		var z1: float = t1 * length
		# 自然抛物线拱起再垂落曲线 + 叶片向叶尖收窄
		var y0: float = sin(t0 * PI * 0.78) * 0.55 - t0 * t0 * 1.35
		var y1: float = sin(t1 * PI * 0.78) * 0.55 - t1 * t1 * 1.35
		var w0: float = sin(maxf(0.08, t0) * PI) * 0.48
		var w1: float = sin(minf(0.98, t1) * PI) * 0.48

		var c0 := Vector3(0.0, y0 + 0.05, z0)
		var c1 := Vector3(0.0, y1 + 0.05, z1)
		var l0 := Vector3(-w0, y0 - 0.06, z0)
		var l1 := Vector3(-w1, y1 - 0.06, z1)
		var r0 := Vector3(w0, y0 - 0.06, z0)
		var r1 := Vector3(w1, y1 - 0.06, z1)

		st.add_vertex(c0); st.add_vertex(l0); st.add_vertex(l1)
		st.add_vertex(c0); st.add_vertex(l1); st.add_vertex(c1)
		st.add_vertex(c0); st.add_vertex(r1); st.add_vertex(r0)
		st.add_vertex(c0); st.add_vertex(c1); st.add_vertex(r1)
	st.generate_normals()
	return st.commit()


func _create_yacht_hull_mesh() -> ArrayMesh:
	# 尖船首 V 型破浪船体曲面网格 (-Z 为尖锐船首，+Z 为宽阔船尾甲板)
	var stations: Array[Array] = [
		[-7.2, 0.95, 1.55, 0.02, 0.08],
		[-5.2, 0.25, 1.50, 0.45, 1.15],
		[-2.2, 0.05, 1.42, 1.25, 1.95],
		[ 1.8, 0.05, 1.38, 1.48, 2.08],
		[ 5.4, 0.12, 1.34, 1.45, 1.98],
		[ 6.8, 0.24, 1.28, 1.32, 1.82],
	]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var rings: Array[PackedVector3Array] = []
	for s: Array in stations:
		var z: float = float(s[0])
		var yb: float = float(s[1])
		var yt: float = float(s[2])
		var wb: float = float(s[3])
		var wt: float = float(s[4])
		rings.append(PackedVector3Array([
			Vector3(0.0, yb, z),
			Vector3(-wb, yb + 0.22, z),
			Vector3(-wt, yt, z),
			Vector3(0.0, yt + 0.08, z),
			Vector3(wt, yt, z),
			Vector3(wb, yb + 0.22, z),
			Vector3(0.0, yb, z),
		]))
	var inside := Vector3(0.0, 0.85, 0.0)
	for ri: int in range(rings.size() - 1):
		for si: int in range(6):
			var p00: Vector3 = rings[ri][si]
			var p10: Vector3 = rings[ri][si + 1]
			var p01: Vector3 = rings[ri + 1][si]
			var p11: Vector3 = rings[ri + 1][si + 1]
			CarMeshBuilder._add_tri_outward(st, p00, p10, p11, inside)
			CarMeshBuilder._add_tri_outward(st, p00, p11, p01, inside)
	var rear_c := Vector3(0.0, 0.8, 6.8)
	for si2: int in range(6):
		CarMeshBuilder._add_tri_outward(st, rear_c, rings[5][si2], rings[5][si2 + 1], inside)
	st.generate_normals()
	return st.commit()


func _add_cable_rod(parent: Node3D, a: Vector3, b: Vector3, r: float, mat: Material) -> void:
	var diff: Vector3 = b - a
	var len_v: float = diff.length()
	if len_v < 0.1:
		return
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = len_v
	cm.radial_segments = 8
	mi.mesh = cm
	mi.material_override = mat
	var y_axis: Vector3 = diff / len_v
	var x_axis: Vector3 = y_axis.cross(Vector3.FORWARD if absf(y_axis.z) < 0.9 else Vector3.RIGHT).normalized()
	var z_axis: Vector3 = x_axis.cross(y_axis).normalized()
	mi.transform = Transform3D(Basis(x_axis, y_axis, z_axis), (a + b) * 0.5)
	parent.add_child(mi)


func _build_vice_city_street_props() -> void:
	# 1986 罪恶都市可破坏街景道具：高压消防栓、爆金币停车计时器与可引爆工业红油桶
	var root := Node3D.new()
	root.name = "ViceCityStreetProps"
	add_child(root)

	var hydrant_red := _make_mat(Color(0.88, 0.12, 0.14), 0.28, 0.35)
	var hydrant_cap := _make_mat(Color(0.92, 0.92, 0.94), 0.22, 0.78)
	var meter_steel := _make_mat(Color(0.56, 0.60, 0.65), 0.32, 0.80)
	var meter_head := _make_mat(Color(0.18, 0.22, 0.26), 0.25, 0.65)
	var barrel_red := _make_mat(Color(0.86, 0.14, 0.10), 0.36, 0.32)
	var barrel_band := _make_mat(Color(0.96, 0.82, 0.16), 0.38, 0.22)

	var hydrant_pts: Array[Vector3] = [
		Vector3(269.2, 0.0, 232.0), Vector3(269.2, 0.0, 172.0), Vector3(269.2, 0.0, 96.0),
		Vector3(269.2, 0.0, 18.0), Vector3(269.2, 0.0, -78.0), Vector3(269.2, 0.0, -182.0),
		Vector3(269.2, 0.0, -290.0), Vector3(291.2, 0.0, 206.0), Vector3(291.2, 0.0, 46.0),
		Vector3(291.2, 0.0, -130.0), Vector3(-269.2, 0.0, -210.0), Vector3(-269.2, 0.0, -40.0),
		Vector3(-269.2, 0.0, 130.0), Vector3(-269.2, 0.0, 260.0), Vector3(-291.2, 0.0, 195.0),
	]
	for hp: Vector3 in hydrant_pts:
		var pr: BreakableProp = BreakablePropScript.new()
		pr.configure_prop("fire_hydrant")
		pr.collision_layer = 16
		pr.position = hp
		root.add_child(pr)
		var b_cyl := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.bottom_radius = 0.17
		cm.top_radius = 0.15
		cm.height = 0.82
		b_cyl.mesh = cm
		b_cyl.position = Vector3(0.0, 0.41, 0.0)
		b_cyl.material_override = hydrant_red
		pr.add_child(b_cyl)
		var cap_m := MeshInstance3D.new()
		var sp := SphereMesh.new()
		sp.radius = 0.16
		sp.height = 0.24
		cap_m.mesh = sp
		cap_m.position = Vector3(0.0, 0.84, 0.0)
		cap_m.material_override = hydrant_cap
		pr.add_child(cap_m)
		var nozzle := MeshInstance3D.new()
		var ncm := CylinderMesh.new()
		ncm.bottom_radius = 0.06
		ncm.top_radius = 0.06
		ncm.height = 0.44
		nozzle.mesh = ncm
		nozzle.position = Vector3(0.0, 0.62, 0.0)
		nozzle.rotation_degrees.z = 90.0
		nozzle.material_override = hydrant_cap
		pr.add_child(nozzle)
		var cs := CollisionShape3D.new()
		var csh := CylinderShape3D.new()
		csh.radius = 0.22
		csh.height = 0.90
		cs.shape = csh
		cs.position = Vector3(0.0, 0.45, 0.0)
		pr.add_child(cs)
		_set_visibility_range_recursive(pr, 95.0)

	var meter_pts: Array[Vector3] = [
		Vector3(269.4, 0.0, 218.0), Vector3(269.4, 0.0, 198.0), Vector3(269.4, 0.0, 152.0),
		Vector3(269.4, 0.0, 118.0), Vector3(269.4, 0.0, 62.0), Vector3(269.4, 0.0, -24.0),
		Vector3(269.4, 0.0, -112.0), Vector3(269.4, 0.0, -158.0), Vector3(-269.4, 0.0, -172.0),
		Vector3(-269.4, 0.0, 68.0), Vector3(-269.4, 0.0, 168.0),
	]
	for mp: Vector3 in meter_pts:
		var mpr: BreakableProp = BreakablePropScript.new()
		mpr.configure_prop("parking_meter")
		mpr.collision_layer = 16
		mpr.position = mp
		root.add_child(mpr)
		var pole := MeshInstance3D.new()
		var pcm := CylinderMesh.new()
		pcm.bottom_radius = 0.045
		pcm.top_radius = 0.045
		pcm.height = 1.18
		pole.mesh = pcm
		pole.position = Vector3(0.0, 0.59, 0.0)
		pole.material_override = meter_steel
		mpr.add_child(pole)
		var head := MeshInstance3D.new()
		var hbm := BoxMesh.new()
		hbm.size = Vector3(0.18, 0.30, 0.14)
		head.mesh = hbm
		head.position = Vector3(0.0, 1.24, 0.0)
		head.material_override = meter_head
		mpr.add_child(head)
		var cs_m := CollisionShape3D.new()
		var csh_m := CylinderShape3D.new()
		csh_m.radius = 0.15
		csh_m.height = 1.35
		cs_m.shape = csh_m
		cs_m.position = Vector3(0.0, 0.68, 0.0)
		mpr.add_child(cs_m)
		_set_visibility_range_recursive(mpr, 85.0)

	var barrel_pts: Array[Vector3] = [
		Vector3(-186.0, 0.0, 342.0), Vector3(-184.6, 0.0, 343.2), Vector3(-218.0, 0.0, 368.0),
		Vector3(-322.0, 0.0, 185.0), Vector3(-320.8, 0.0, 186.4), Vector3(-318.0, 0.0, -32.0),
		Vector3(-452.0, 0.0, 622.0), Vector3(-450.5, 0.0, 623.0), Vector3(244.0, 0.0, 168.0),
	]
	for bp: Vector3 in barrel_pts:
		var bpr: BreakableProp = BreakablePropScript.new()
		bpr.configure_prop("explosive_barrel")
		bpr.collision_layer = 16
		bpr.position = bp
		root.add_child(bpr)
		var drum := MeshInstance3D.new()
		var dcm := CylinderMesh.new()
		dcm.bottom_radius = 0.34
		dcm.top_radius = 0.34
		dcm.height = 1.05
		drum.mesh = dcm
		drum.position = Vector3(0.0, 0.525, 0.0)
		drum.material_override = barrel_red
		bpr.add_child(drum)
		var stripe := MeshInstance3D.new()
		var scm := CylinderMesh.new()
		scm.bottom_radius = 0.352
		scm.top_radius = 0.352
		scm.height = 0.18
		stripe.mesh = scm
		stripe.position = Vector3(0.0, 0.525, 0.0)
		stripe.material_override = barrel_band
		bpr.add_child(stripe)
		var cs_b := CollisionShape3D.new()
		var csh_b := CylinderShape3D.new()
		csh_b.radius = 0.36
		csh_b.height = 1.08
		cs_b.shape = csh_b
		cs_b.position = Vector3(0.0, 0.54, 0.0)
		bpr.add_child(cs_b)
		_set_visibility_range_recursive(bpr, 105.0)


func _build_glow_pad(parent: Node3D, pos: Vector3, radius: float, col: Color) -> void:
	var torus := TorusMesh.new()
	torus.inner_radius = radius - 0.38
	torus.outer_radius = radius
	var mi := MeshInstance3D.new()
	mi.mesh = torus
	mi.material_override = _make_mat(col, 0.2, 0.0, col, 3.8)
	mi.position = pos
	parent.add_child(mi)


func _add_static_box(body: StaticBody3D, local_pos: Vector3, sz: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> CollisionShape3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = local_pos
	mi.rotation_degrees = rot_deg
	body.add_child(mi)

	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	cs.position = local_pos
	cs.rotation_degrees = rot_deg
	body.add_child(cs)
	return cs


func _add_static_cyl(body: StaticBody3D, local_pos: Vector3, radius: float, height: float, mat: Material) -> CollisionShape3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = 28
	mi.mesh = cm
	mi.material_override = mat
	mi.position = local_pos
	body.add_child(mi)

	var cs := CollisionShape3D.new()
	var cyl_s := CylinderShape3D.new()
	cyl_s.radius = radius
	cyl_s.height = height
	cs.shape = cyl_s
	cs.position = local_pos
	body.add_child(cs)
	return cs


func _add_mesh_cyl(parent: Node3D, local_pos: Vector3, radius: float, height: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = 28
	mi.mesh = cm
	mi.material_override = mat
	mi.position = local_pos
	parent.add_child(mi)
	return mi


func _add_mesh_box(parent: Node3D, local_pos: Vector3, sz: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = local_pos
	parent.add_child(mi)
	return mi


func _make_interior_win_mat(tint: Color, emit_night: float = 0.24) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	var tex: Texture2D = AssetLibrary.get_tex("res://assets/textures/custom/interior_atlas.png")
	if tex != null:
		m.albedo_texture = tex
	m.roughness = 0.16
	m.metallic = 0.18
	m.uv1_scale = Vector3(1.0, 1.0, 1.0)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.emission_enabled = true
	m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	if tex != null:
		m.emission_texture = tex
	m.emission = tint
	m.emission_energy_multiplier = 0.08
	_sign_mats.append({"mat": m, "day_e": 0.08, "night_e": emit_night + 0.55})
	return m


func _add_label_3d(_parent: Node3D, _local_pos: Vector3, _text: String, _col: Color, _font_sz: int, _yaw_deg: float) -> void:
	# 专业游戏品质约束：世界建筑与地标使用实体贴墙霓虹灯牌与真实建筑立面识别，不再悬浮程序员 Label3D 文字
	return


func _set_visibility_range_recursive(node: Node, max_dist: float) -> void:
	AssetLibrary.apply_visibility_range(node, max_dist)


func _place_glb_prop(
	parent: Node3D,
	glb_path: String,
	pos: Vector3,
	target_h: float,
	yaw_deg: float = 0.0,
	vis_range: float = 105.0,
	cast_shadows: bool = true,
	y_sink: float = 0.0
) -> Node3D:
	var eff_shadows: bool = cast_shadows and target_h > 1.6
	var eff_range: float = minf(vis_range, 76.0) if (vis_range > 0.0 and target_h <= 1.45) else vis_range
	var inst: Node3D = AssetLibrary.instantiate_by_height(glb_path, target_h, yaw_deg, eff_shadows, y_sink)
	if inst == null:
		return null
	inst.position = pos
	if eff_range > 0.0:
		_set_visibility_range_recursive(inst, eff_range)
	parent.add_child(inst)
	return inst


func _build_atlas_sign(
	parent: Node3D,
	pos: Vector3,
	sz_wh: Vector2,
	yaw_deg: float,
	atlas_path: String,
	emissive_path: String,
	cols: int,
	rows: int,
	cell_idx: int,
	emit_energy: float
) -> void:
	var holder := Node3D.new()
	holder.position = pos
	holder.rotation_degrees.y = yaw_deg
	parent.add_child(holder)

	var frame_mat := _make_mat(Color(0.14, 0.15, 0.18), 0.38, 0.72)
	_add_mesh_box(holder, Vector3(0.0, 0.0, -0.14), Vector3(sz_wh.x + 0.32, sz_wh.y + 0.32, 0.24), frame_mat)

	var tex: Texture2D = AssetLibrary.get_tex(atlas_path)
	if tex == null:
		return
	var col_i: int = cell_idx % cols
	var row_i: int = (cell_idx / cols) % rows
	var smat := StandardMaterial3D.new()
	smat.albedo_texture = tex
	smat.roughness = 0.48
	smat.metallic = 0.04
	smat.uv1_scale = Vector3(1.0 / float(cols), 1.0 / float(rows), 1.0)
	smat.uv1_offset = Vector3(float(col_i) / float(cols), float(row_i) / float(rows), 0.0)
	smat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if emit_energy > 0.0:
		var em_tex: Texture2D = AssetLibrary.get_tex(emissive_path) if not emissive_path.is_empty() else tex
		smat.emission_enabled = true
		smat.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		smat.emission_texture = em_tex if em_tex != null else tex
		smat.emission = Color.WHITE
		# 白天克制霓虹亮度保持深色底板对比度，入夜后随 night_factor 自动饱满点亮！
		var day_e: float = 0.0 if emit_energy < 1.0 else 0.28
		var night_e: float = clampf(emit_energy * 0.72, 0.75, 1.60)
		smat.emission_enabled = day_e > 0.02
		smat.emission_energy_multiplier = day_e
		_sign_mats.append({"mat": smat, "day_e": day_e, "night_e": night_e})

	var qm := QuadMesh.new()
	qm.size = sz_wh
	var face := MeshInstance3D.new()
	face.mesh = qm
	face.material_override = smat
	face.position = Vector3(0.0, 0.0, 0.01)
	holder.add_child(face)


func _build_highway_billboard(parent: Node3D, pos: Vector3, yaw_deg: float, cell_idx: int) -> void:
	var bb := Node3D.new()
	bb.position = pos
	bb.rotation_degrees.y = yaw_deg
	parent.add_child(bb)

	var steel_mat := _make_mat(Color(0.22, 0.24, 0.28), 0.42, 0.80)
	var galv_mat := _make_mat(Color(0.42, 0.45, 0.49), 0.40, 0.72)
	var lamp_glow := _make_mat(Color(1.0, 0.96, 0.86), 0.12, 0.1, Color(1.0, 0.92, 0.74), 0.0)
	_sign_mats.append({"mat": lamp_glow, "day_e": 0.0, "night_e": 2.4})
	# 双钢柱支腿 + 背面工字钢桁架与检修马道 + 前方射灯臂 + 14.4m x 7.2m 高清广告牌（正反面 360° 皆写实）
	for sx: float in [-4.2, 4.2]:
		_add_mesh_cyl(bb, Vector3(sx, 6.2, -0.45), 0.26, 12.4, steel_mat)
		_add_mesh_box(bb, Vector3(sx, 0.4, -0.45), Vector3(0.95, 0.8, 0.95), galv_mat)
	# 背面横向工字钢主梁、X 形斜撑与底部维护走道
	for by: float in [10.0, 12.6, 15.2]:
		_add_mesh_box(bb, Vector3(0.0, by, -0.36), Vector3(14.0, 0.22, 0.28), galv_mat)
	for vx: float in [-6.4, -2.2, 2.2, 6.4]:
		_add_mesh_box(bb, Vector3(vx, 12.6, -0.34), Vector3(0.18, 6.8, 0.24), steel_mat)
	_add_cable_rod(bb, Vector3(-6.4, 9.6, -0.42), Vector3(-2.2, 15.4, -0.42), 0.07, galv_mat)
	_add_cable_rod(bb, Vector3(6.4, 9.6, -0.42), Vector3(2.2, 15.4, -0.42), 0.07, galv_mat)
	_add_cable_rod(bb, Vector3(-2.2, 9.6, -0.42), Vector3(2.2, 15.4, -0.42), 0.07, galv_mat)
	# 检修猫道与栏杆 + 4 盏广告射灯悬臂
	_add_mesh_box(bb, Vector3(0.0, 8.75, 0.65), Vector3(13.8, 0.10, 0.95), galv_mat)
	for lx: float in [-5.0, -1.7, 1.7, 5.0]:
		_add_mesh_box(bb, Vector3(lx, 8.88, 1.15), Vector3(0.10, 0.10, 1.15), steel_mat)
		_add_mesh_box(bb, Vector3(lx, 8.95, 1.68), Vector3(0.42, 0.20, 0.24), lamp_glow)
	# 双面高清 1986 迈阿密公路广告牌（正反面均有完整海报，绝不露空白黑板背面）
	_build_atlas_sign(
		bb,
		Vector3(0.0, 12.6, 0.02),
		Vector2(14.4, 7.2),
		0.0,
		"res://assets/textures/custom/billboards_atlas.png",
		"res://assets/textures/custom/billboards_atlas.png",
		2, 2, cell_idx,
		0.82
	)
	_build_atlas_sign(
		bb,
		Vector3(0.0, 12.6, -0.58),
		Vector2(14.4, 7.2),
		180.0,
		"res://assets/textures/custom/billboards_atlas.png",
		"res://assets/textures/custom/billboards_atlas.png",
		2, 2, (cell_idx + 1) % 4,
		0.82
	)


func _build_realistic_street_dressing() -> void:
	var dress := Node3D.new()
	dress.name = "RealisticStreetDressing"
	add_child(dress)

	# 1. 全城经典罪恶都市地标建筑贴墙霓虹灯牌（精确贴合真实建筑墙面，避免重复叠牌！）
	var landmark_signs: Array[Dictionary] = [
		{"pos": Vector3(201.6, 6.2, -25.5),  "sz": Vector2(9.6, 2.8),  "yaw": -90.0, "a2": false, "cell": 5},
		{"pos": Vector3(-296.5, 6.8, -65.0), "sz": Vector2(10.8, 3.2), "yaw": 90.0,  "a2": false, "cell": 7},
		{"pos": Vector3(-292.6, 8.0, 195.0), "sz": Vector2(11.4, 3.4), "yaw": 90.0,  "a2": true,  "cell": 3},
		{"pos": Vector3(-426.6, 8.2, -65.0), "sz": Vector2(11.4, 3.4), "yaw": 90.0,  "a2": true,  "cell": 4},
		{"pos": Vector3(-191.5, 6.4, 195.0), "sz": Vector2(9.8, 3.0),  "yaw": 90.0,  "a2": true,  "cell": 6},
		{"pos": Vector3(-432.5, 7.6, 195.0), "sz": Vector2(10.8, 3.2), "yaw": 90.0,  "a2": true,  "cell": 7},
	]
	for ls: Dictionary in landmark_signs:
		var use_a2: bool = bool(ls["a2"])
		_build_atlas_sign(
			dress,
			ls["pos"],
			ls["sz"],
			float(ls["yaw"]),
			"res://assets/textures/custom/neon_signs_atlas_2.png" if use_a2 else "res://assets/textures/custom/neon_signs_atlas.png",
			"res://assets/textures/custom/neon_signs_emissive_2.png" if use_a2 else "res://assets/textures/custom/neon_signs_emissive.png",
			2, 4, int(ls["cell"]),
			2.1
		)

	# 2. 跨海高速入口、Ocean Drive 与 Downtown 迈阿密巨型公路广告牌（2x2 高清图集）
	var billboards: Array[Dictionary] = [
		{"pos": Vector3(266.0, 0.0, -112.0), "yaw": 25.0,  "cell": 0},
		{"pos": Vector3(266.0, 0.0, 112.0),  "yaw": 155.0, "cell": 1},
		{"pos": Vector3(162.0, 0.0, -18.0),  "yaw": -78.0, "cell": 2},
		{"pos": Vector3(-130.0, 0.0, 18.0),  "yaw": 102.0, "cell": 3},
		{"pos": Vector3(-130.0, 0.0, -242.0),"yaw": 82.0,  "cell": 0},
		{"pos": Vector3(-232.0, 0.0, -18.0), "yaw": 18.0,  "cell": 1},
		{"pos": Vector3(-268.0, 0.0, 146.0), "yaw": 165.0, "cell": 2},
		{"pos": Vector3(164.0, 0.0, 242.0),  "yaw": -105.0,"cell": 3},
	]
	for bb: Dictionary in billboards:
		_build_highway_billboard(dress, bb["pos"], float(bb["yaw"]), int(bb["cell"]))

	# 3. Ocean Drive 酒店门前露天咖啡座与热带盆栽（避开 Ocean View Z=215 与 Well Stacked Pizza Z=165 建筑范围，零穿模！）
	var hotel_zs: Array[float] = [-195.0, -18.0, 102.0, 254.0, 298.0, 412.0]
	for hz: float in hotel_zs:
		for dz: float in [-8.0, 8.0]:
			var cz: float = hz + dz
			_place_glb_prop(dress, "res://assets/models/props/cafe_table.glb", Vector3(262.0, 0.0, cz), 0.78, 0.0, 88.0)
			_place_glb_prop(dress, "res://assets/models/props/cafe_chair.glb", Vector3(262.0, 0.0, cz - 0.85), 0.86, 0.0, 82.0)
			_place_glb_prop(dress, "res://assets/models/props/cafe_chair.glb", Vector3(262.0, 0.0, cz + 0.85), 0.86, 180.0, 82.0)
			_place_glb_prop(dress, "res://assets/models/props/patio_umbrella.glb", Vector3(262.0, 0.0, cz), 2.75, dz * 3.0, 105.0)
		_place_glb_prop(dress, "res://assets/models/nature/potted_palm.glb", Vector3(259.6, 0.0, hz - 4.0), 2.25, 25.0, 95.0)
		_place_glb_prop(dress, "res://assets/models/nature/potted_palm.glb", Vector3(259.6, 0.0, hz + 4.0), 2.25, 195.0, 95.0)

	# 4. Ocean Drive 两侧与海滨步道的精细市政设施（精准避让海景酒店 Z=215 与披萨店 Z=165 正门！）
	var curb_zs: Array[float] = [-385.0, -315.0, -225.0, -155.0, -92.0, -36.0, 36.0, 92.0, 146.0, 242.0, 315.0, 385.0]
	for idx_c: int in range(curb_zs.size()):
		var zc: float = curb_zs[idx_c]
		# 西侧人行道沿街 (X = 268.2)
		match idx_c % 4:
			0:
				_place_glb_prop(dress, "res://assets/models/props/bus_stop.glb", Vector3(267.6, 0.0, zc), 2.65, 90.0, 115.0)
				_place_glb_prop(dress, "res://assets/models/props/trash_can.glb", Vector3(268.5, 0.0, zc + 3.2), 1.05, 90.0, 85.0)
			1:
				_place_glb_prop(dress, "res://assets/models/props/fire_hydrant.glb", Vector3(268.8, 0.0, zc), 0.88, 90.0, 82.0)
				_place_glb_prop(dress, "res://assets/models/props/mailbox.glb", Vector3(268.4, 0.0, zc + 2.8), 1.25, 90.0, 82.0)
				_place_glb_prop(dress, "res://assets/models/props/newspaper_box.glb", Vector3(268.2, 0.0, zc + 4.4), 1.15, 90.0, 82.0)
			2:
				_place_glb_prop(dress, "res://assets/models/props/street_planter.glb", Vector3(268.2, 0.0, zc), 0.95, 0.0, 95.0)
				_place_glb_prop(dress, "res://assets/models/props/vending_machine.glb", Vector3(265.2, 0.0, zc + 3.4), 1.92, 90.0, 90.0)
			3:
				_place_glb_prop(dress, "res://assets/models/props/park_bench.glb", Vector3(267.8, 0.0, zc), 0.92, 90.0, 92.0)
				_place_glb_prop(dress, "res://assets/models/props/trash_can.glb", Vector3(268.4, 0.0, zc + 2.4), 1.05, 90.0, 85.0)
		# 海滨棕榈散步长廊观海长椅与垃圾桶 (X = 315.8)
		_place_glb_prop(dress, "res://assets/models/props/park_bench.glb", Vector3(315.8, 0.12, zc), 0.92, 90.0, 98.0)
		if idx_c % 2 == 0:
			_place_glb_prop(dress, "res://assets/models/props/trash_can.glb", Vector3(315.6, 0.12, zc + 2.6), 1.05, 90.0, 88.0)
			_place_glb_prop(dress, "res://assets/models/nature/garden_bush.glb", Vector3(312.5, 0.0, zc - 3.5), 1.25, float(idx_c) * 45.0, 95.0)

	# 5. Downtown 商业金融区街景设施与广场绿化（彻底填充金融区人行道与建筑前广场）
	for dt_z: float in [-210.0, -145.0, -95.0, -45.0, 18.0, 58.0, 95.0, 165.0, 210.0]:
		_place_glb_prop(dress, "res://assets/models/props/bus_stop.glb", Vector3(-163.2, 0.0, dt_z), 2.65, 90.0, 115.0)
		_place_glb_prop(dress, "res://assets/models/props/fire_hydrant.glb", Vector3(-136.8, 0.0, dt_z + 4.0), 0.88, -90.0, 82.0)
		_place_glb_prop(dress, "res://assets/models/props/trash_can.glb", Vector3(-162.8, 0.0, dt_z + 3.4), 1.05, 90.0, 82.0)
		_place_glb_prop(dress, "res://assets/models/props/park_bench.glb", Vector3(-165.4, 0.0, dt_z - 4.2), 0.92, 90.0, 95.0)
		_place_glb_prop(dress, "res://assets/models/props/street_planter.glb", Vector3(-165.2, 0.0, dt_z + 6.8), 0.95, 0.0, 95.0)
		_place_glb_prop(dress, "res://assets/models/nature/potted_palm.glb", Vector3(-172.0, 0.0, dt_z - 8.0), 2.65, dt_z * 1.3, 105.0)
		_place_glb_prop(dress, "res://assets/models/props/newspaper_box.glb", Vector3(-236.8, 0.0, dt_z), 1.15, -90.0, 82.0)
		_place_glb_prop(dress, "res://assets/models/props/street_planter.glb", Vector3(-236.6, 0.0, dt_z + 4.5), 0.95, 0.0, 92.0)
		_place_glb_prop(dress, "res://assets/models/nature/garden_bush.glb", Vector3(-170.5, 0.0, dt_z + 3.0), 1.35, dt_z * 2.1, 95.0)

	# 6. 佛罗里达特色生态：Vice Pier 海鸥群 & Star Island / Grassrivers 火烈鸟群
	for gx: float in [346.0, 368.0, 394.0, 422.0, 450.0]:
		_place_glb_prop(dress, "res://assets/models/nature/seagull.glb", Vector3(gx, 1.78, -7.6), 0.42, gx * 2.5, 78.0, false)
		_place_glb_prop(dress, "res://assets/models/nature/seagull.glb", Vector3(gx + 10.0, 1.78, 7.6), 0.42, gx * -1.8, 78.0, false)
	for fl_pos: Vector3 in [
		Vector3(38.0, 0.0, -42.0), Vector3(40.2, 0.0, -40.5), Vector3(36.8, 0.0, -39.2),
		Vector3(-24.0, 0.0, 48.0), Vector3(-21.8, 0.0, 49.4),
		Vector3(-372.0, 0.15, 648.0), Vector3(-370.2, 0.15, 646.5), Vector3(-374.0, 0.15, 645.2)
	]:
		_place_glb_prop(dress, "res://assets/models/nature/flamingo.glb", fl_pos, 1.18, fl_pos.x * 11.0, 90.0)

	# 7. Vice Port 港区与修车行周边工业道具（垃圾斗、水泥隔离墩、交通锥）
	for dp: Vector3 in [Vector3(-290.0, 0.0, 336.0), Vector3(-290.0, 0.0, 344.0), Vector3(220.0, 0.0, -32.0)]:
		_place_glb_prop(dress, "res://assets/models/props/dumpster.glb", dp, 1.55, 90.0, 100.0)
	for jb_i: int in range(5):
		_place_glb_prop(dress, "res://assets/models/props/jersey_barrier.glb", Vector3(-135.0, 0.0, 295.0 + float(jb_i) * 4.2), 1.05, 90.0, 105.0)
		_place_glb_prop(dress, "res://assets/models/props/traffic_cone.glb", Vector3(-133.2, 0.0, 294.0 + float(jb_i) * 4.2), 0.72, 0.0, 82.0)

	# 8. Ocean Beach 海滨木栈道石灰岩矮护墙、沙丘热带灌木带、高密沙滩排球场与棕榈小树林（彻底告别单调平板沙滩！）
	var seawall_body := StaticBody3D.new()
	seawall_body.name = "OceanBeachBoardwalkWall"
	seawall_body.collision_layer = 1
	dress.add_child(seawall_body)
	var wall_limestone := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.88, 0.85, 0.80), Vector3(0.28, 0.28, 0.28), 0.72, 0.04, 0.8, true)
	var rail_steel := _make_mat(Color(0.58, 0.62, 0.66), 0.30, 0.78)
	for seg_z: Array in [[-390.0, -146.0], [-114.0, -18.0], [18.0, 114.0], [146.0, 390.0]]:
		var z0: float = float(seg_z[0])
		var z1: float = float(seg_z[1])
		var zmid: float = (z0 + z1) * 0.5
		var zlen: float = z1 - z0
		_add_static_box(seawall_body, Vector3(323.5, 0.42, zmid), Vector3(0.52, 0.84, zlen), wall_limestone)
		_add_mesh_box(seawall_body, Vector3(323.5, 0.92, zmid), Vector3(0.66, 0.14, zlen), wall_limestone)
		# 每 16 米沿墙内侧布置沙丘热带灌木丛与错落海滩棕榈
		var bz: float = z0 + 8.0
		while bz < z1 - 6.0:
			_place_glb_prop(dress, "res://assets/models/nature/garden_bush.glb", Vector3(325.6, 0.0, bz), 1.35 + fmod(absf(bz), 0.55), bz * 7.0, 110.0)
			if int(absf(bz)) % 32 < 16:
				_place_glb_prop(dress, "res://assets/models/nature/banana_plant.glb", Vector3(321.4, 0.0, bz + 4.0), 2.45, bz * 11.0, 105.0)
			if int(absf(bz)) % 48 < 16:
				_build_palm_tree(dress, Vector3(332.0 + fmod(absf(bz * 0.3), 7.0), 0.0, bz), 0.92 + fmod(absf(bz * 0.01), 0.28))
			bz += 16.0
	# 两座迈阿密南海滩沙滩排球场（错开救生塔与遮阳伞坐标，视野完全开阔）
	for vb_z: float in [-64.0, 64.0]:
		var vb_x: float = 354.0
		for py_s: float in [-4.5, 4.5]:
			_add_static_cyl(seawall_body, Vector3(vb_x, 1.35, vb_z + py_s), 0.08, 2.7, rail_steel)
		var net_m := _make_mat(Color(0.92, 0.93, 0.95, 0.62), 0.75, 0.0)
		net_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_add_mesh_box(seawall_body, Vector3(vb_x, 2.15, vb_z), Vector3(0.06, 0.95, 8.8), net_m)
		var line_m := _make_mat(Color(0.96, 0.95, 0.92), 0.85, 0.0)
		_add_mesh_box(seawall_body, Vector3(vb_x, 0.04, vb_z - 4.5), Vector3(16.0, 0.03, 0.14), line_m)
		_add_mesh_box(seawall_body, Vector3(vb_x, 0.04, vb_z + 4.5), Vector3(16.0, 0.03, 0.14), line_m)
		_add_mesh_box(seawall_body, Vector3(vb_x - 8.0, 0.04, vb_z), Vector3(0.14, 0.03, 9.0), line_m)
		_add_mesh_box(seawall_body, Vector3(vb_x + 8.0, 0.04, vb_z), Vector3(0.14, 0.03, 9.0), line_m)
	# 增密 Ocean Beach 中近景沙滩伞与躺椅群（避开排球场 -64/+64 与救生塔）
	for ub_z: float in [-220.0, -175.0, -145.0, -112.0, -34.0, 34.0, 112.0, 155.0, 210.0]:
		_build_beach_umbrella(dress, Vector3(346.0 + fmod(absf(ub_z), 9.0), 0.0, ub_z), Color(0.98, 0.42, 0.28))
		_build_beach_umbrella(dress, Vector3(362.0 + fmod(absf(ub_z * 1.3), 7.0), 0.0, ub_z + 11.0), Color(0.12, 0.78, 0.86))

	# 9. Downtown 金融街区行道椰林与水泥花坛绿化带
	for dt_palm_z: float in [-218.0, -180.0, -108.0, -76.0, -34.0, 22.0, 56.0, 88.0, 114.0, 165.0]:
		_build_palm_tree(dress, Vector3(-164.8, 0.0, dt_palm_z), 0.98)
		_build_palm_tree(dress, Vector3(-235.2, 0.0, dt_palm_z + 12.0), 0.94)

	# 10. 沿街侧方停靠的真实高清 GLB 静态豪车与街车（零 AI 性能开销，赋予街道真实迈阿密生活气息）
	var parked_body := StaticBody3D.new()
	parked_body.name = "CurbsideParkedVehicles"
	parked_body.collision_layer = 1
	dress.add_child(parked_body)
	var curb_cars: Array = [
		# Ocean Drive 酒店门前停泊的超跑/敞篷车/G63/轿车
		["res://assets/models/vehicles/ferrari_gt.glb", Vector3(2.02, 1.32, 4.55), 0.0, true, Vector3(267.6, 0.0, -68.0), 0.0],
		["res://assets/models/vehicles/convertible_car.glb", Vector3(1.96, 1.30, 4.55), 180.0, false, Vector3(267.6, 0.0, -56.0), 180.0],
		["res://assets/models/vehicles/g63_suv.glb", Vector3(2.10, 1.98, 4.82), 180.0, true, Vector3(267.6, 0.0, 48.0), 0.0],
		["res://assets/models/vehicles/sports_car.glb", Vector3(2.02, 1.28, 4.65), 180.0, false, Vector3(267.6, 0.0, 74.0), 180.0],
		["res://assets/models/vehicles/silver_sedan.glb", Vector3(1.92, 1.46, 4.68), 180.0, false, Vector3(267.6, 0.0, -182.0), 0.0],
		["res://assets/models/vehicles/taxi_cab.glb", Vector3(1.92, 1.52, 4.72), 180.0, false, Vector3(267.6, 0.0, -206.0), 180.0],
		# 24/7 便利店旁停放的街车
		["res://assets/models/vehicles/silver_sedan.glb", Vector3(1.92, 1.46, 4.68), 180.0, false, Vector3(265.2, 0.0, 35.5), 90.0],
		# Downtown 金融街与广场路边停靠车辆
		["res://assets/models/vehicles/g63_suv.glb", Vector3(2.10, 1.98, 4.82), 180.0, true, Vector3(-162.8, 0.0, -38.0), 0.0],
		["res://assets/models/vehicles/silver_sedan.glb", Vector3(1.92, 1.46, 4.68), 180.0, false, Vector3(-162.8, 0.0, -68.0), 180.0],
		["res://assets/models/vehicles/taxi_cab.glb", Vector3(1.92, 1.52, 4.72), 180.0, false, Vector3(-162.8, 0.0, 32.0), 0.0],
		["res://assets/models/vehicles/sports_car.glb", Vector3(2.02, 1.28, 4.65), 180.0, false, Vector3(-162.8, 0.0, 82.0), 180.0],
		["res://assets/models/vehicles/ferrari_gt.glb", Vector3(2.02, 1.32, 4.55), 0.0, true, Vector3(-162.8, 0.0, -104.0), 0.0],
		# 维尔切蒂庄园门前喷泉环岛两侧停放的经典豪车
		["res://assets/models/vehicles/ferrari_gt.glb", Vector3(2.02, 1.32, 4.55), 0.0, true, Vector3(-4.0, 0.0, -34.0), -35.0],
		["res://assets/models/vehicles/g63_suv.glb", Vector3(2.10, 1.98, 4.82), 180.0, true, Vector3(24.0, 0.0, -34.0), 35.0],
	]
	# 原版《罪恶都市》原则：不摆无法驾驶的静态假车摆件，街头可见车 100% 为真实实体车
	curb_cars.clear()
	for cc: Array in curb_cars:
		var v_inst: Node3D = AssetLibrary.instantiate_vehicle_glb(String(cc[0]), cc[1], float(cc[2]), bool(cc[3]), 0.0)
		if v_inst != null:
			v_inst.position = cc[4]
			v_inst.rotation_degrees.y = float(cc[5])
			_set_visibility_range_recursive(v_inst, 165.0)
			parked_body.add_child(v_inst)
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = cc[1]
			cs.shape = bs
			cs.position = (cc[4] as Vector3) + Vector3(0.0, (cc[1] as Vector3).y * 0.5, 0.0)
			cs.rotation_degrees.y = float(cc[5])
			parked_body.add_child(cs)


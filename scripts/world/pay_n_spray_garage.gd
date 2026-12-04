extends Node3D
class_name PayNSprayGarage
## GTA 经典可驶入式修车喷漆行（Pay 'n' Spray / Vice Customs）：自动卷帘门、高压彩色漆雾、100% 钣金修复、必换新金属车漆与消除通缉星级

const SERVICE_COST: int = 100

const PAINT_CATALOG: Array[Dictionary] = [
	{"name": "大西洋极光青", "col": Color(0.05, 0.94, 0.86)},
	{"name": "日落流金黄", "col": Color(1.0, 0.72, 0.12)},
	{"name": "暗夜电光紫", "col": Color(0.56, 0.20, 1.0)},
	{"name": "迈阿密火烈鸟粉", "col": Color(1.0, 0.16, 0.58)},
	{"name": "糖果烈焰红", "col": Color(0.98, 0.14, 0.20)},
	{"name": "深海霓虹蓝", "col": Color(0.12, 0.56, 1.0)},
	{"name": "毒液翡翠绿", "col": Color(0.16, 0.95, 0.42)},
	{"name": "冰川珍珠白", "col": Color(0.96, 0.97, 1.0)},
]

var shop_title: String = "PAY 'N' SPRAY"
var accent_color: Color = Color(0.08, 0.96, 0.88)

var shutter_door: Node3D = null
var bay_light: OmniLight3D = null
var spray_left: CPUParticles3D = null
var spray_right: CPUParticles3D = null
var _spray_mat: StandardMaterial3D = null

var _armed_for_entry: bool = true
var _servicing: bool = false
var _service_timer: float = 0.0
var _applied_respray: bool = false
var _service_vehicle: VehicleActor = null
var _chosen_paint: Dictionary = {}
var _chevron_pulse: float = 0.0
var _refusal_cooldown: float = 0.0
var _bay_settle_timer: float = 0.0


static func is_vehicle_eligible(veh: VehicleActor) -> bool:
	if veh == null or not is_instance_valid(veh):
		return false
	if veh.domain != "land" or veh.is_destroyed:
		return false
	# 原版《罪恶都市 (1986)》铁律：Pay 'n' Spray 拒收警车、特警装甲车与 Rhino 坦克
	if veh.is_police or veh.vehicle_type in ["vcpd_cruiser", "swat_van", "rhino_tank"]:
		return false
	return true
var _chevron_mats: Array[StandardMaterial3D] = []


func setup_garage(title_text: String, neon_col: Color) -> void:
	shop_title = title_text
	accent_color = neon_col
	add_to_group("pay_n_spray_garages")
	_build_hollow_garage()


func _physics_process(delta: float) -> void:
	_chevron_pulse += delta * 4.5
	for i: int in range(_chevron_mats.size()):
		var wave: float = 0.5 + 0.5 * sin(_chevron_pulse - float(i) * 0.85)
		_chevron_mats[i].emission_energy_multiplier = lerpf(1.2, 4.4, wave)

	if _refusal_cooldown > 0.0:
		_refusal_cooldown = maxf(0.0, _refusal_cooldown - delta)

	if _servicing:
		_update_service_sequence(delta)
		return

	var pl: CharacterBody3D = GameState.player
	if pl == null or not is_instance_valid(pl):
		return
	var veh: VehicleActor = pl.get("current_vehicle") as VehicleActor
	if veh == null or not is_instance_valid(veh) or veh.domain != "land" or veh.is_destroyed:
		_bay_settle_timer = 0.0
		var p_loc: Vector3 = to_local(pl.global_position)
		if p_loc.z > 9.2 or absf(p_loc.x) > 7.5:
			_armed_for_entry = true
		return

	var v_loc: Vector3 = to_local(veh.global_position)
	var inside_bay: bool = absf(v_loc.x) < 4.15 and v_loc.z > -6.4 and v_loc.z < 4.8 and absf(v_loc.y) < 3.0
	var outside_bay: bool = v_loc.z > 9.4 or absf(v_loc.x) > 7.4 or v_loc.z < -9.5

	if outside_bay:
		_armed_for_entry = true
		_bay_settle_timer = 0.0
		return

	if inside_bay:
		if not is_vehicle_eligible(veh):
			if _armed_for_entry and _refusal_cooldown <= 0.0:
				_armed_for_entry = false
				_refusal_cooldown = 4.0
				_notify_ineligible_vehicle(veh)
			return
		# 车速回落或短暂停稳（或主动按 B）后再落下卷帘门，避免高速擦边瞬间卡停
		if absf(veh.current_speed) < 16.0 or _bay_settle_timer >= 0.22:
			if _armed_for_entry or Input.is_action_just_pressed("shop_buy"):
				_start_respray_service(veh)
		else:
			_bay_settle_timer += delta
			veh.current_speed = move_toward(veh.current_speed, 0.0, delta * 24.0)
	else:
		_bay_settle_timer = 0.0


func trigger_respray_now(veh: VehicleActor) -> bool:
	if _servicing or veh == null or not is_instance_valid(veh) or veh.domain != "land":
		return false
	if not is_vehicle_eligible(veh):
		if _refusal_cooldown <= 0.0:
			_refusal_cooldown = 3.0
			_notify_ineligible_vehicle(veh)
		return false
	return _start_respray_service(veh)


func _notify_ineligible_vehicle(veh: VehicleActor) -> void:
	AudioManager.play_sfx("buzzer_deny", -4.0, 1.0)
	var tag: String = "军用重型坦克" if veh.vehicle_type == "rhino_tank" else "VCPD 警务执法车辆"
	GameState.push_feed(
		"Pay 'n' Spray 老板拒收",
		"“嘿！我可不敢碰这么烫手的%s！换辆民用车再来！”" % tag,
		Color(1.0, 0.42, 0.34)
	)


func _start_respray_service(veh: VehicleActor) -> bool:
	if not is_vehicle_eligible(veh):
		_notify_ineligible_vehicle(veh)
		return false
	if GameState.cash < SERVICE_COST:
		_armed_for_entry = false
		AudioManager.play_sfx("buzzer_deny", -5.0, 0.95)
		GameState.push_feed("Pay 'n' Spray", "喷漆改色与消星需要 $%d（当前现金不足）" % SERVICE_COST, Color(1.0, 0.42, 0.36))
		return false
	if not GameState.spend_cash(SERVICE_COST):
		return false

	_armed_for_entry = false
	_bay_settle_timer = 0.0
	_servicing = true
	GameState.pay_n_spray_busy = true
	_service_timer = 0.0
	_applied_respray = false
	_service_vehicle = veh
	_chosen_paint = _pick_distinct_paint(veh.paint_color)

	if _spray_mat != null:
		var c: Color = _chosen_paint["col"]
		_spray_mat.albedo_color = Color(c.r, c.g, c.b, 0.56)

	AudioManager.play_sfx("car_door", -3.5, 0.72)
	return true


func _update_service_sequence(delta: float) -> void:
	_service_timer += delta

	# 喷漆期间将车辆柔和稳停在车库工位中心，防止误踩油门撞后墙
	if _service_vehicle != null and is_instance_valid(_service_vehicle):
		_service_vehicle.current_speed = move_toward(_service_vehicle.current_speed, 0.0, delta * 36.0)
		_service_vehicle.velocity.x = move_toward(_service_vehicle.velocity.x, 0.0, delta * 28.0)
		_service_vehicle.velocity.z = move_toward(_service_vehicle.velocity.z, 0.0, delta * 28.0)
		var local_v: Vector3 = to_local(_service_vehicle.global_position)
		local_v.x = lerpf(local_v.x, 0.0, clampf(delta * 4.5, 0.0, 1.0))
		local_v.z = lerpf(local_v.z, -0.8, clampf(delta * 4.5, 0.0, 1.0))
		_service_vehicle.global_position = to_global(local_v)
		# 喷漆工位内柔和摆正车身朝向，放行时直接对准卷帘门驶出不刮墙
		var bay_exit_yaw: float = global_rotation.y + PI
		var bay_in_yaw: float = global_rotation.y
		var d_exit: float = absf(wrapf(_service_vehicle.rotation.y - bay_exit_yaw, -PI, PI))
		var d_in: float = absf(wrapf(_service_vehicle.rotation.y - bay_in_yaw, -PI, PI))
		var target_yaw: float = bay_exit_yaw if d_exit <= d_in else bay_in_yaw
		_service_vehicle.rotation.y = lerp_angle(_service_vehicle.rotation.y, target_yaw, clampf(delta * 5.0, 0.0, 1.0))

	# 阶段 1 (0.0 -> 0.36s): 金属卷帘门从顶部卷轴展开滑降封闭喷漆车间
	if _service_timer < 0.36:
		var t_down: float = clampf(_service_timer / 0.36, 0.0, 1.0)
		_set_shutter_closed_ratio(t_down)
	# 阶段 2 (0.36 -> 1.25s): 双侧高压喷枪喷射浓密彩色漆雾，执行钣金修复、换新漆与通缉清零
	elif _service_timer < 1.25:
		_set_shutter_closed_ratio(1.0)
		if spray_left != null and not spray_left.emitting:
			spray_left.emitting = true
			spray_right.emitting = true
			AudioManager.play_sfx("spray_paint", -3.0, 1.0)

		if not _applied_respray and _service_timer >= 0.78:
			_applied_respray = true
			_apply_repair_respray_and_clear_heat()
	# 阶段 3 (1.25 -> 1.65s): 漆雾散去，卷帘门重新卷起收拢至门楣上方，放行焕然一新的跑车！
	elif _service_timer < 1.65:
		if spray_left != null and spray_left.emitting:
			spray_left.emitting = false
			spray_right.emitting = false
			AudioManager.play_sfx("car_door", -4.0, 1.12)
		var t_up: float = clampf((_service_timer - 1.25) / 0.40, 0.0, 1.0)
		_set_shutter_closed_ratio(1.0 - t_up)
	else:
		_set_shutter_closed_ratio(0.0)
		if spray_left != null:
			spray_left.emitting = false
			spray_right.emitting = false
		_servicing = false
		GameState.pay_n_spray_busy = false
		_service_vehicle = null


func _set_shutter_closed_ratio(closed_ratio: float) -> void:
	if shutter_door == null:
		return
	var r: float = clampf(closed_ratio, 0.0, 1.0)
	var sy: float = lerpf(0.06, 1.0, r)
	shutter_door.scale.y = sy
	shutter_door.position.y = 4.92 - (4.85 * sy) * 0.5


func _apply_repair_respray_and_clear_heat() -> void:
	var new_col: Color = _chosen_paint["col"]
	var col_name: String = String(_chosen_paint["name"])
	var had_blown_tires: bool = false
	if _service_vehicle != null and is_instance_valid(_service_vehicle):
		had_blown_tires = _service_vehicle.get_blown_tire_count() > 0
		_service_vehicle.repair_full()
		_service_vehicle.set_paint_color(new_col)

	if GameState.player != null and is_instance_valid(GameState.player):
		GameState.player.set("hp", GameState.player.get("max_hp"))

	var prev_stars: int = GameState.wanted_level
	GameState.clear_wanted(false)
	_stand_down_pursuing_police()

	AudioManager.play_sfx("mission_pass", -4.5, 1.15)
	if prev_stars > 0:
		GameState.show_banner(
			"RESPRAYED & HEAT CLEARED",
			"焕新金属漆【%s】· %d 星通缉已彻底消除！" % [col_name, prev_stars],
			new_col.lightened(0.18)
		)
		GameState.push_feed(
			"Pay 'n' Spray",
			"新牌照与【%s】清漆喷涂完毕，VCPD 警方已失去目标踪迹！(-$%d)" % [col_name, SERVICE_COST],
			accent_color
		)
	else:
		var tire_note: String = " · 破损轮胎已全套换新" if had_blown_tires else ""
		GameState.show_banner(
			"RESPRAYED & REPAIRED",
			"全车 100%% 钣金修复%s · 焕新金属漆【%s】" % [tire_note, col_name],
			new_col.lightened(0.18)
		)
		GameState.push_feed(
			"Pay 'n' Spray",
			"引擎与车身完好如初，已换装【%s】双层清漆 (-$%d)" % [col_name, SERVICE_COST],
			accent_color
		)


func _stand_down_pursuing_police() -> void:
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	for v_node: Node in tree.get_nodes_in_group("vehicles"):
		var v: VehicleActor = v_node as VehicleActor
		if v != null and is_instance_valid(v) and v.ai_mode == "POLICE_PURSUIT":
			v.ai_mode = "TRAFFIC"
			v.cop_crew = 0
			if v.siren_omni != null:
				v.siren_omni.visible = false
		elif v != null and is_instance_valid(v) and v.ai_mode == "POLICE_HELI":
			v.ai_mode = "POLICE_HELI_RETREAT"
			v._disable_all_dynamic_lights()
	for p_node: Node in tree.get_nodes_in_group("police_units"):
		var cop: NpcActor = p_node as NpcActor
		if cop != null and is_instance_valid(cop) and not cop.is_dead:
			cop.ai_state = "wander"
	for rb_node: Node in tree.get_nodes_in_group("police_roadblocks"):
		var rb: PoliceRoadblock = rb_node as PoliceRoadblock
		if rb != null and is_instance_valid(rb):
			rb.dissolve_roadblock(false)


func _pick_distinct_paint(cur: Color) -> Dictionary:
	var candidates: Array[Dictionary] = []
	for item: Dictionary in PAINT_CATALOG:
		var c: Color = item["col"]
		var diff: float = absf(c.r - cur.r) + absf(c.g - cur.g) + absf(c.b - cur.b)
		if diff > 0.42:
			candidates.append(item)
	if candidates.is_empty():
		return PAINT_CATALOG[0]
	return candidates[randi() % candidates.size()]


func _build_hollow_garage() -> void:
	var body := StaticBody3D.new()
	body.name = "GarageStructure"
	body.collision_layer = 1
	add_child(body)

	var wall_mat := AssetLibrary.make_pbr_mat("brushed_concrete", Color(0.66, 0.65, 0.62), Vector3(0.3, 0.3, 0.3), 0.74, 0.08, 0.95, true)
	var trim_mat := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.92, 0.90, 0.86), Vector3(0.4, 0.4, 0.4), 0.68, 0.04, 0.75, true)
	var floor_mat := AssetLibrary.make_pbr_mat("concrete_pavers_02", Color(0.36, 0.38, 0.41), Vector3(0.4, 0.4, 0.4), 0.38, 0.12, 0.55, true)
	var ramp_mat := AssetLibrary.make_pbr_mat("asphalt_02", Color(0.42, 0.43, 0.46), Vector3(0.35, 0.35, 0.35), 0.80, 0.04, 0.9, true)
	var lift_yellow := _mat(Color(0.92, 0.68, 0.12), 0.36, 0.58)
	var tool_red := _mat(Color(0.82, 0.16, 0.18), 0.34, 0.48)
	var shutter_mat := _mat(Color(0.36, 0.40, 0.46), 0.35, 0.76)
	var neon_main := _mat(accent_color, 0.22, 0.1, accent_color, 1.15)
	var pink_alt := Color(1.0, 0.28, 0.68) if accent_color.g > 0.6 else Color(0.10, 0.88, 0.84)
	var neon_pink := _mat(pink_alt.lerp(Color(0.90, 0.88, 0.86), 0.28), 0.26, 0.1, pink_alt, 0.85)
	var tube_white := _mat(Color(0.92, 0.97, 1.0), 0.14, 0.0, Color(0.88, 0.96, 1.0), 2.4)

	# 1. 车间环氧地坪 + 跨人行道无颠簸引道斜坡 (local +Z 朝向马路)
	_static_box(body, Vector3(0.0, 0.04, -0.2), Vector3(14.4, 0.12, 17.2), floor_mat)
	_static_box(body, Vector3(0.0, 0.05, 11.4), Vector3(10.4, 0.14, 6.8), ramp_mat, Vector3(1.4, 0.0, 0.0))

	# 地面发光导流箭头 (>>> 引导玩家直接开车驶入)
	for c_idx: int in range(3):
		var cmat := _mat(accent_color, 0.16, 0.0, accent_color, 3.0)
		_chevron_mats.append(cmat)
		var cz: float = 10.6 - float(c_idx) * 3.2
		_mesh_box(body, Vector3(-0.95, 0.13, cz), Vector3(2.2, 0.03, 0.34), cmat, Vector3(0.0, 28.0, 0.0))
		_mesh_box(body, Vector3(0.95, 0.13, cz), Vector3(2.2, 0.03, 0.34), cmat, Vector3(0.0, -28.0, 0.0))

	# 2. 中空可驶入车间三面实体墙 + 挑高屋顶 + 正门霓虹门楼（净宽 9.6m x 净高 4.9m）
	_static_box(body, Vector3(-6.2, 3.4, -0.2), Vector3(1.6, 6.8, 17.2), wall_mat)
	_static_box(body, Vector3(6.2, 3.4, -0.2), Vector3(1.6, 6.8, 17.2), wall_mat)
	_static_box(body, Vector3(0.0, 3.4, -8.1), Vector3(14.0, 6.8, 1.4), wall_mat)
	_static_box(body, Vector3(0.0, 6.5, 0.2), Vector3(14.8, 1.2, 18.0), wall_mat)
	# 门洞上方横梁 (y = 4.9..6.0)
	_static_box(body, Vector3(0.0, 5.45, 8.2), Vector3(11.2, 1.1, 1.2), trim_mat)

	# 门柱流线装饰圆角、真实混凝土女儿墙檐口、建筑侧背立面壁柱与排气百叶（360° 全角度写实修车厂！）
	var dark_metal := _mat(Color(0.18, 0.20, 0.24), 0.38, 0.76)
	var hvac_metal := _mat(Color(0.46, 0.48, 0.52), 0.44, 0.62)
	var glass_dark := _mat(Color(0.10, 0.16, 0.22), 0.08, 0.65)
	for sx: float in [-5.3, 5.3]:
		_mesh_cyl(body, Vector3(sx, 3.4, 8.35), 0.72, 6.8, trim_mat)
		_mesh_box(body, Vector3(sx * 0.93, 2.55, 8.82), Vector3(0.16, 4.9, 0.16), neon_main)
	_mesh_box(body, Vector3(0.0, 5.02, 8.85), Vector3(10.2, 0.18, 0.18), neon_main)
	# 真实混凝土屋顶檐口 + 细克制双色饰线 + 屋顶排风机组
	_mesh_box(body, Vector3(0.0, 7.22, 0.2), Vector3(15.2, 0.42, 18.4), trim_mat)
	_mesh_box(body, Vector3(0.0, 6.94, 0.2), Vector3(15.32, 0.14, 18.52), neon_pink)
	_mesh_box(body, Vector3(-2.6, 7.95, -2.5), Vector3(3.2, 1.1, 2.4), hvac_metal)
	_mesh_box(body, Vector3(2.8, 7.82, -4.0), Vector3(2.2, 0.9, 1.8), hvac_metal)
	# 侧面与背面建筑结构壁柱、高窗、排风百叶与钢制检修后门
	for side_x: float in [-7.06, 7.06]:
		for pz: float in [-6.8, -1.8, 3.2, 7.6]:
			_mesh_box(body, Vector3(side_x, 3.4, pz), Vector3(0.28, 6.8, 0.52), trim_mat)
		_mesh_box(body, Vector3(side_x, 1.05, 0.2), Vector3(0.18, 0.22, 17.4), trim_mat)
		for wz: float in [-4.3, 0.7]:
			_mesh_box(body, Vector3(side_x, 4.25, wz), Vector3(0.14, 1.15, 3.4), dark_metal)
			_mesh_box(body, Vector3(side_x + (0.04 if side_x > 0.0 else -0.04), 4.25, wz), Vector3(0.10, 0.96, 3.16), glass_dark)
	# 背面检修钢门、工业排风口与电表箱
	for rx: float in [-6.4, -2.2, 2.2, 6.4]:
		_mesh_box(body, Vector3(rx, 3.4, -8.84), Vector3(0.48, 6.8, 0.24), trim_mat)
	_mesh_box(body, Vector3(0.0, 1.05, -8.84), Vector3(14.2, 0.22, 0.18), trim_mat)
	_mesh_box(body, Vector3(-3.8, 1.22, -8.86), Vector3(1.15, 2.25, 0.18), dark_metal)
	_mesh_box(body, Vector3(2.8, 4.45, -8.86), Vector3(2.6, 1.15, 0.22), hvac_metal)
	_mesh_box(body, Vector3(-1.2, 2.15, -8.88), Vector3(0.75, 0.95, 0.26), hvac_metal)
	# 门洞最前缘霓虹门楣招牌（位于屋檐 z=9.20 前方 z=9.30..9.78，无遮挡自发光清晰醒目！）
	_mesh_box(body, Vector3(0.0, 5.95, 9.28), Vector3(13.4, 1.85, 0.44), wall_mat)
	_mesh_box(body, Vector3(0.0, 6.94, 9.32), Vector3(13.8, 0.18, 0.52), neon_main)

	_add_sign_label(body, Vector3(0.0, 6.22, 9.56), shop_title, accent_color.lightened(0.24), 40, 0.0)
	_add_sign_label(body, Vector3(0.0, 5.45, 9.56), "DRIVE IN · 修车喷漆 · 消除通缉 $300", Color(1.0, 0.90, 0.56), 21, 0.0)
	# 两侧街道远望立面发光字
	_add_sign_label(body, Vector3(-7.08, 5.4, 1.5), "PAY 'N' SPRAY", pink_alt.lightened(0.2), 32, -90.0)
	_add_sign_label(body, Vector3(7.08, 5.4, 1.5), "PAY 'N' SPRAY", pink_alt.lightened(0.2), 32, 90.0)

	# 3. 车间内部举升机立柱、红色工具柜与顶棚照明灯带
	for lx: float in [-4.25, 4.25]:
		_mesh_box(body, Vector3(lx, 2.1, -1.2), Vector3(0.42, 4.2, 0.48), lift_yellow)
		_mesh_box(body, Vector3(lx * 1.14, 0.95, -4.2), Vector3(0.95, 1.8, 2.4), tool_red)
	for tz: float in [-4.5, -0.5, 3.5]:
		_mesh_box(body, Vector3(0.0, 5.82, tz), Vector3(6.8, 0.12, 0.36), tube_white)

	bay_light = OmniLight3D.new()
	bay_light.light_color = accent_color.lerp(Color.WHITE, 0.52)
	bay_light.light_energy = 2.85
	bay_light.omni_range = 16.5
	bay_light.omni_attenuation = 1.25
	bay_light.position = Vector3(0.0, 4.8, 0.2)
	add_child(bay_light)

	# 4. 电动金属卷帘门 (平时收卷在门洞顶 y = 4.78 完全不挡门洞视线，喷漆时展开降至地面)
	shutter_door = Node3D.new()
	shutter_door.name = "RollUpShutter"
	shutter_door.position = Vector3(0.0, 4.77, 8.15)
	shutter_door.scale.y = 0.06
	add_child(shutter_door)
	_mesh_box(shutter_door, Vector3.ZERO, Vector3(9.6, 4.85, 0.18), shutter_mat)
	for slat_i: int in range(-4, 5):
		_mesh_box(shutter_door, Vector3(0.0, float(slat_i) * 0.48, 0.11), Vector3(9.5, 0.08, 0.06), neon_pink if slat_i == 0 else trim_mat)

	# 5. 双侧高压柔边雾化彩漆喷射粒子器（使用径向高斯柔化纹理消除方块颗粒感）
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.36, 0.72, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.90),
		Color(1.0, 1.0, 1.0, 0.45),
		Color(1.0, 1.0, 1.0, 0.12),
		Color(1.0, 1.0, 1.0, 0.0),
	])
	var mist_tex := GradientTexture2D.new()
	mist_tex.width = 64
	mist_tex.height = 64
	mist_tex.fill = GradientTexture2D.FILL_RADIAL
	mist_tex.fill_from = Vector2(0.5, 0.5)
	mist_tex.fill_to = Vector2(0.5, 0.0)
	mist_tex.gradient = grad

	_spray_mat = StandardMaterial3D.new()
	_spray_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_spray_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_spray_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_spray_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	_spray_mat.vertex_color_use_as_albedo = true
	_spray_mat.albedo_texture = mist_tex
	_spray_mat.albedo_color = Color(accent_color.r, accent_color.g, accent_color.b, 0.52)

	var mist_quad := QuadMesh.new()
	mist_quad.size = Vector2(1.15, 1.15)
	mist_quad.material = _spray_mat

	spray_left = _make_spray_emitter(Vector3(-3.6, 1.55, -0.6), Vector3(1.0, 0.12, 0.0).normalized(), mist_quad)
	spray_right = _make_spray_emitter(Vector3(3.6, 1.55, -0.6), Vector3(-1.0, 0.12, 0.0).normalized(), mist_quad)


func _make_spray_emitter(pos: Vector3, dir: Vector3, quad: QuadMesh) -> CPUParticles3D:
	var cp := CPUParticles3D.new()
	cp.position = pos
	cp.emitting = false
	cp.amount = 72
	cp.lifetime = 0.48
	cp.mesh = quad
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.25, 0.75, 1.0])
	ramp.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.15),
		Color(1.0, 1.0, 1.0, 0.65),
		Color(1.0, 1.0, 1.0, 0.28),
		Color(1.0, 1.0, 1.0, 0.0),
	])
	cp.color_ramp = ramp
	cp.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	cp.emission_box_extents = Vector3(0.2, 0.45, 1.8)
	cp.direction = dir
	cp.spread = 28.0
	cp.gravity = Vector3(0.0, 1.2, 0.0)
	cp.initial_velocity_min = 5.0
	cp.initial_velocity_max = 8.5
	cp.damping_min = 4.5
	cp.damping_max = 7.5
	cp.scale_amount_min = 0.75
	cp.scale_amount_max = 1.85
	cp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cp)
	return cp


func _mat(albedo: Color, rough: float, metal: float, emis: Color = Color.BLACK, emis_e: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = albedo
	m.roughness = rough
	m.metallic = metal
	if emis_e > 0.0:
		m.emission_enabled = true
		m.emission = emis
		m.emission_energy_multiplier = emis_e
	return m


func _static_box(parent: StaticBody3D, pos: Vector3, sz: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.material_override = mat
	parent.add_child(mi)

	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	cs.position = pos
	cs.rotation_degrees = rot_deg
	parent.add_child(cs)


func _mesh_box(parent: Node3D, pos: Vector3, sz: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.material_override = mat
	parent.add_child(mi)


func _mesh_cyl(parent: Node3D, pos: Vector3, radius: float, height: float, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = 16
	mi.mesh = cm
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)


func _add_sign_label(parent: Node3D, pos: Vector3, txt: String, col: Color, fsize: int, yaw_deg: float) -> void:
	var lbl := Label3D.new()
	lbl.text = txt
	lbl.font_size = fsize
	lbl.pixel_size = 0.011
	lbl.shaded = false
	lbl.double_sided = true
	lbl.modulate = col
	lbl.outline_size = 10
	lbl.outline_modulate = Color(0.03, 0.02, 0.08, 0.96)
	lbl.position = pos
	lbl.rotation_degrees.y = yaw_deg
	parent.add_child(lbl)

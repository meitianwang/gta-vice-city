extends Node3D
class_name MissionManager
## 《侠盗猎车手：罪恶都市 (1986)》8大原版主线剧情任务 + 9大产业收购/收租光柱 + 20个绿色提基隐藏包裹系统

const MISSION_CATALOG: Array[Dictionary] = [
	{
		"id": "an_old_friend",
		"letter": "L",
		"title": "老朋友 (An Old Friend)",
		"contact": "肯·罗森伯格律师 (Ken Rosenberg)",
		"reward": 1000,
		"start_pos": Vector3(260.0, 0.0, 55.0),
		"color": Color(0.98, 0.78, 0.24),
		"desc": "前往华盛顿海滩 K. Rosenberg & Co. 律所听取肯的汇报，驾车返回海景酒店 (Ocean View Hotel) 门前重整旗鼓。"
	},
	{
		"id": "the_party",
		"letter": "C",
		"title": "游艇派对 (The Party)",
		"contact": "科尔特斯上校 (Colonel Cortez)",
		"reward": 1500,
		"start_pos": Vector3(154.0, 0.0, 305.0),
		"color": Color(0.72, 0.42, 1.0),
		"desc": "前往海湾游艇码头登上科尔特斯上校的豪华游艇，护送上校之女梅赛德斯前往海滩区的钢管舞俱乐部 (Pole Position Club)。"
	},
	{
		"id": "back_alley_brawl",
		"letter": "L",
		"title": "暗巷火并 (Back Alley Brawl)",
		"contact": "肯·罗森伯格 / 兰斯·万斯",
		"reward": 2500,
		"start_pos": Vector3(194.0, 0.0, -195.0),
		"color": Color(0.98, 0.78, 0.24),
		"desc": "与兰斯·万斯在马里布夜总会外汇合，突袭海滩区暗巷中的厨师里奥·蒂尔及其打手，夺取关键手机并撤回海景酒店。"
	},
	{
		"id": "guardian_angels",
		"letter": "D",
		"title": "守护天使 (Guardian Angels)",
		"contact": "里卡多·迪亚兹 (Ricardo Diaz)",
		"reward": 3500,
		"start_pos": Vector3(10.0, 0.0, -20.0),
		"color": Color(1.0, 0.48, 0.16),
		"desc": "在海星岛豪宅接下迪亚兹的护卫委托，随兰斯前往小海地街区击退 5 名海地帮伏击者并夺回交易公文包。"
	},
	{
		"id": "rub_out",
		"letter": "V",
		"title": "血洗豪宅 (Rub Out)",
		"contact": "兰斯·万斯 · 夺权决战",
		"reward": 50000,
		"start_pos": Vector3(-36.0, 0.0, 0.0),
		"color": Color(1.0, 0.26, 0.74),
		"desc": "与兰斯联手攻入海星岛迪亚兹庄园，歼灭 6 名迪亚兹毒枭护卫并处决里卡多·迪亚兹，免费接管「维尔切蒂庄园」！"
	},
	{
		"id": "the_job",
		"letter": "M",
		"title": "大买卖：劫掠腐败大银行 (The Job)",
		"contact": "马里布夜总会 · 金库劫案团队",
		"reward": 50000,
		"start_pos": Vector3(194.0, 0.0, -180.0),
		"color": Color(0.16, 0.94, 0.90),
		"desc": "从小海地 El Banco Corrupto Grande 大银行金库突围，击退 4 名 VCPD 特警 (SWAT) 并顶着 4 星通缉冲进喷漆行 (Pay 'n' Spray) 洗白逃生！"
	},
	{
		"id": "supply_and_demand",
		"letter": "V",
		"title": "海上供需竞速 (Supply & Demand)",
		"contact": "维尔切蒂庄园游艇码头",
		"reward": 10000,
		"start_pos": Vector3(68.0, 0.0, -48.0),
		"color": Color(0.24, 0.88, 1.0),
		"desc": "与兰斯驾驶 Squalo 竞速快艇从海星岛码头出发，穿越罪恶湾航道赶到罪恶港接货点，击溃 3 名截货私枭后返航交货！"
	},
	{
		"id": "keep_your_friends_close",
		"letter": "V",
		"title": "终局：亲近朋友 (Keep Your Friends Close...)",
		"contact": "维尔切蒂庄园 · 家族总决战",
		"reward": 30000,
		"start_pos": Vector3(10.0, 0.0, -32.0),
		"color": Color(1.0, 0.20, 0.34),
		"desc": "桑尼·弗雷利亲率 8 名弗雷利黑手党枪手杀入维尔切蒂庄园！死守豪宅前庭，彻底清算桑尼，登顶罪恶都市之王！"
	}
]

const HIDDEN_PACKAGE_SPOTS: Array[Dictionary] = [
	{"id": 1,  "pos": Vector3(246.0, 0.45, 224.0),  "hint": "Ocean Beach · 海景酒店北侧棕榈小径"},
	{"id": 2,  "pos": Vector3(368.0, 0.45, 472.0),  "hint": "Ocean Beach · 海洋海滩白红灯塔基座"},
	{"id": 3,  "pos": Vector3(226.0, 0.45, 365.0),  "hint": "Ocean Beach · 钢管舞俱乐部后巷"},
	{"id": 4,  "pos": Vector3(154.0, 0.45, 326.0),  "hint": "Ocean Beach · 科尔特斯游艇码头栈桥"},
	{"id": 5,  "pos": Vector3(252.0, 0.45, 44.0),   "hint": "Washington Beach · 罗森伯格律所门口"},
	{"id": 6,  "pos": Vector3(212.0, 0.45, 80.0),   "hint": "Washington Beach · 建筑工地塔吊脚下"},
	{"id": 7,  "pos": Vector3(242.0, 14.45, -75.0), "hint": "Washington Beach · VCPD 警局停机坪"},
	{"id": 8,  "pos": Vector3(204.0, 0.45, -206.0), "hint": "Vice Point · 马里布夜总会侧廊"},
	{"id": 9,  "pos": Vector3(232.0, 0.45, -322.0), "hint": "Vice Point · 北角大型购物中心入口"},
	{"id": 10, "pos": Vector3(356.0, 0.45, -160.0), "hint": "Vice Point · 黄金海滩救生塔旁"},
	{"id": 11, "pos": Vector3(10.0, 0.45, -96.0),   "hint": "Starfish Island · 维尔切蒂庄园后院泳池"},
	{"id": 12, "pos": Vector3(72.0, 0.45, -178.0),  "hint": "Leaf Links · 高尔夫球场果岭沙坑"},
	{"id": 13, "pos": Vector3(10.0, 0.45, -312.0),  "hint": "Prawn Island · 星际环球制片厂水塔下"},
	{"id": 14, "pos": Vector3(-450.0, 0.45, -305.0),"hint": "Downtown · 海曼纪念体育场广场"},
	{"id": 15, "pos": Vector3(-315.0, 0.45, -315.0),"hint": "Downtown · VCN 新闻大厦入口"},
	{"id": 16, "pos": Vector3(-448.0, 0.45, -40.0), "hint": "Little Haiti · 小海地印钞厂院墙"},
	{"id": 17, "pos": Vector3(-315.0, 0.45, 226.0), "hint": "Little Havana · 阳光车行展厅前"},
	{"id": 18, "pos": Vector3(-450.0, 0.45, 224.0), "hint": "Little Havana · 樱桃冰淇淋工厂门口"},
	{"id": 19, "pos": Vector3(-164.0, 0.45, 372.0), "hint": "Viceport · 罪恶港造船厂码头"},
	{"id": 20, "pos": Vector3(-480.0, 0.45, 625.0), "hint": "Fort Baxter Air Base · 空军基地停机坪"}
]

var active_id: String = ""
var stage: int = 0
var mission_timer: float = -1.0

var _corona_nodes: Array[Dictionary] = []
var _property_nodes: Array[Dictionary] = []
var _package_nodes: Array[Dictionary] = []
var _mission_entities: Array = []
var _target_vehicle: VehicleActor = null
var _target_enemies: Array = []
var _briefcase_node: Node3D = null
var _objective_beacon: Node3D = null
var _prop_refresh_timer: float = 0.0
var _side_job_type: String = "" # "", "taxi", "vigilante"
var _side_job_level: int = 0
var _side_job_stage: int = 0
var _side_job_timer: float = 0.0
var _side_job_target_pos: Vector3 = Vector3.ZERO
var _side_job_target_name: String = ""
var _side_job_vehicle: VehicleActor = null
var _side_job_criminals: Array = []
var _side_job_criminal_car: VehicleActor = null
var _side_job_return_timer: float = 0.0
var _side_job_brake_hint: String = ""


func _ready() -> void:
	GameState.mission_manager = self
	_build_mission_coronas()
	_build_property_markers()
	_build_hidden_packages()
	_build_objective_beacon()

	var first_m: Dictionary = MISSION_CATALOG[0]
	GameState.set_gps_target(first_m["start_pos"], "[L] %s" % String(first_m["title"]), first_m["color"])
	GameState.push_feed(
		"肯·罗森伯格 [寻呼机]",
		"汤米，欢迎来到 1986 罪恶都市！先回海景酒店歇脚，或者开车去我律所 [L] 商量对策；按 [Tab] 随时打开大哥大接任务、收购 9 大产业或输入作弊码！",
		Color(1.0, 0.44, 0.80)
	)


func _process(delta: float) -> void:
	_animate_coronas(delta)
	_check_hidden_packages()
	_prop_refresh_timer += delta
	if _prop_refresh_timer >= 0.45:
		_prop_refresh_timer = 0.0
		_refresh_property_marker_labels()
	if active_id == "":
		if _side_job_type != "":
			_update_vehicle_side_job(delta)
		else:
			_check_corona_triggers()
	else:
		_update_active_mission(delta)


func _build_mission_coronas() -> void:
	for m: Dictionary in MISSION_CATALOG:
		var holder := Node3D.new()
		holder.position = m["start_pos"]
		add_child(holder)

		var col: Color = m["color"]
		var cyl := CylinderMesh.new()
		cyl.top_radius = 1.85
		cyl.bottom_radius = 1.90
		cyl.height = 0.72
		cyl.cap_top = false
		cyl.cap_bottom = false
		var beam := MeshInstance3D.new()
		beam.mesh = cyl
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var bmat := StandardMaterial3D.new()
		bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		bmat.cull_mode = BaseMaterial3D.CULL_DISABLED
		bmat.albedo_color = Color(col.r, col.g, col.b, 0.22)
		beam.material_override = bmat
		beam.position = Vector3(0.0, 0.36, 0.0)
		holder.add_child(beam)

		var ring := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 1.72
		torus.outer_radius = 1.94
		ring.mesh = torus
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var rmat := StandardMaterial3D.new()
		rmat.albedo_color = col
		rmat.emission_enabled = true
		rmat.emission = col
		rmat.emission_energy_multiplier = 1.65
		ring.material_override = rmat
		ring.position = Vector3(0.0, 0.06, 0.0)
		holder.add_child(ring)

		# 专业 1986 罪恶都市规范：任务光圈只呈现经典发光地环，具体任务名与报酬由走近时 HUD 提示条清晰呈现
		AssetLibrary.apply_visibility_range(holder, 165.0)
		_corona_nodes.append({"data": m, "node": holder, "ring": ring})


func _build_property_markers() -> void:
	for p: Dictionary in GameState.properties:
		if String(p["id"]) == "ocean_view_hotel":
			continue
		var holder := Node3D.new()
		var ppos: Vector3 = p["pos"]
		holder.position = Vector3(ppos.x, 0.0, ppos.z)
		add_child(holder)

		var icon := MeshInstance3D.new()
		var pm := PrismMesh.new()
		pm.size = Vector3(0.95, 1.35, 0.95)
		icon.mesh = pm
		icon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var imat := StandardMaterial3D.new()
		imat.albedo_color = Color(0.18, 0.98, 0.44)
		imat.emission_enabled = true
		imat.emission = Color(0.18, 0.98, 0.44)
		imat.emission_energy_multiplier = 2.0
		icon.material_override = imat
		icon.position = Vector3(0.0, 1.45, 0.0)
		holder.add_child(icon)

		var lbl := Label3D.new()
		lbl.visible = false
		holder.add_child(lbl)

		AssetLibrary.apply_visibility_range(holder, 145.0)
		_property_nodes.append({"id": String(p["id"]), "node": holder, "icon": icon, "mat": imat, "label": lbl})
	_refresh_property_marker_labels()


func _refresh_property_marker_labels() -> void:
	for entry: Dictionary in _property_nodes:
		var prop: Dictionary = GameState.get_property_by_id(String(entry["id"]))
		if prop.is_empty():
			continue
		var owned: bool = bool(prop["owned"])
		var imat: StandardMaterial3D = entry["mat"]
		var lbl: Label3D = entry["label"]
		if owned:
			var pending: int = int(prop["pending_income"])
			var col: Color = Color(1.0, 0.34, 0.78) if pending > 0 else Color(0.18, 0.90, 0.96)
			imat.albedo_color = col
			imat.emission = col
			if pending > 0:
				lbl.text = "$ %s\n待领分红 $%d · 靠近按 [B] 收租" % [String(prop["name"]).split(" (")[0], pending]
				lbl.modulate = Color(1.0, 0.72, 0.90)
			else:
				lbl.text = "★ 维尔切蒂产业 · %s\n每日分红 $%d" % [String(prop["name"]).split(" (")[0], int(prop["daily_income"])]
				lbl.modulate = Color(0.66, 0.96, 1.0)
		else:
			var col_buy := Color(0.22, 0.98, 0.46)
			imat.albedo_color = col_buy
			imat.emission = col_buy
			lbl.text = "⌂ 待售产业：%s\n收购价 $%d · 靠近按 [B] 收购" % [String(prop["name"]).split(" (")[0], int(prop["price"])]
			lbl.modulate = Color(0.60, 1.0, 0.72)


func _build_hidden_packages() -> void:
	for spot: Dictionary in HIDDEN_PACKAGE_SPOTS:
		var pkg_id: int = int(spot["id"])
		var holder := Node3D.new()
		holder.position = spot["pos"]
		add_child(holder)

		var tiki := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.20
		cm.bottom_radius = 0.26
		cm.height = 0.72
		cm.radial_segments = 8
		tiki.mesh = cm
		tiki.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var tmat := StandardMaterial3D.new()
		tmat.albedo_color = Color(0.20, 0.96, 0.56)
		tmat.emission_enabled = true
		tmat.emission = Color(0.16, 1.0, 0.52)
		tmat.emission_energy_multiplier = 2.4
		tiki.material_override = tmat
		tiki.position = Vector3(0.0, 0.42, 0.0)
		holder.add_child(tiki)

		var halo := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.42
		tm.outer_radius = 0.50
		halo.mesh = tm
		halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		halo.material_override = tmat
		halo.position = Vector3(0.0, 0.08, 0.0)
		holder.add_child(halo)

		AssetLibrary.apply_visibility_range(holder, 88.0)
		_package_nodes.append({"id": pkg_id, "node": holder, "pos": spot["pos"], "collected": false})


func _check_hidden_packages() -> void:
	if GameState.player == null or not is_instance_valid(GameState.player):
		return
	var p_pos: Vector3 = GameState.player.global_position
	for entry: Dictionary in _package_nodes:
		if bool(entry["collected"]):
			continue
		var pkg_id: int = int(entry["id"])
		if GameState.hidden_packages_collected.has(pkg_id):
			entry["collected"] = true
			(entry["node"] as Node3D).visible = false
			continue
		var spos: Vector3 = entry["pos"]
		if Vector2(p_pos.x - spos.x, p_pos.z - spos.z).length() < 2.8 and absf(p_pos.y - spos.y) < 3.5:
			entry["collected"] = true
			(entry["node"] as Node3D).visible = false
			GameState.collect_hidden_package(pkg_id)


func _build_objective_beacon() -> void:
	_objective_beacon = Node3D.new()
	_objective_beacon.visible = false
	add_child(_objective_beacon)

	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 3.6
	torus.outer_radius = 4.3
	ring.mesh = torus
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.28, 0.78)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.28, 0.78)
	mat.emission_energy_multiplier = 3.8
	ring.material_override = mat
	ring.position = Vector3(0.0, 0.12, 0.0)
	_objective_beacon.add_child(ring)

	var pillar := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 3.0
	cm.bottom_radius = 3.0
	cm.height = 1.9
	cm.cap_top = false
	cm.cap_bottom = false
	pillar.mesh = cm
	pillar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pmat := StandardMaterial3D.new()
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	pmat.albedo_color = Color(1.0, 0.30, 0.80, 0.18)
	pillar.material_override = pmat
	pillar.position = Vector3(0.0, 0.95, 0.0)
	_objective_beacon.add_child(pillar)


func _animate_coronas(delta: float) -> void:
	var show_coronas: bool = (active_id == "")
	var t_bob: float = Time.get_ticks_msec() * 0.0034
	for entry: Dictionary in _corona_nodes:
		var holder: Node3D = entry["node"]
		holder.visible = show_coronas
		if show_coronas:
			holder.rotation.y += delta * 1.1
	for p_entry: Dictionary in _property_nodes:
		var icon: Node3D = p_entry["icon"]
		icon.rotation.y += delta * 1.9
		icon.position.y = 1.45 + sin(t_bob + float(p_entry["id"].hash() % 17)) * 0.11
	for pkg_entry: Dictionary in _package_nodes:
		if not bool(pkg_entry["collected"]):
			var pk_n: Node3D = pkg_entry["node"] as Node3D
			pk_n.rotation.y += delta * 2.2
			var base_pk: Vector3 = pkg_entry["pos"]
			pk_n.position.y = base_pk.y + sin(t_bob * 1.15 + float(int(pkg_entry["id"])) * 0.7) * 0.10
	if _objective_beacon != null and _objective_beacon.visible:
		_objective_beacon.rotation.y += delta * 2.0
	if _briefcase_node != null and is_instance_valid(_briefcase_node):
		_briefcase_node.rotation.y += delta * 2.8


func get_nearby_corona_hint(p_pos: Vector3) -> String:
	if active_id != "" or _side_job_type != "":
		return ""
	for entry: Dictionary in _corona_nodes:
		var m: Dictionary = entry["data"]
		var spos: Vector3 = m["start_pos"]
		var d: float = Vector2(p_pos.x - spos.x, p_pos.z - spos.z).length()
		if d < 10.5 and absf(p_pos.y - spos.y) < 4.5:
			return "走进光圈开启任务【%s】· 联络人：%s · 报酬 $%d" % [String(m["title"]), String(m["contact"]), int(m["reward"])]
	return ""


func get_side_job_hud_hint() -> String:
	if _side_job_type == "":
		return ""
	if _side_job_return_timer > 0.0:
		var v_label: String = "考夫曼出租车" if _side_job_type == "taxi" else "VCPD 执勤警车"
		return "⚠ 请在 %d 秒内返回你的%s以继续副业执勤！" % [ceili(_side_job_return_timer), v_label]
	if _side_job_brake_hint != "":
		return _side_job_brake_hint
	return ""


func _check_corona_triggers() -> void:
	if GameState.player == null or not is_instance_valid(GameState.player) or GameState.is_ui_blocking_input():
		return
	var pl_c: PlayerController = GameState.player as PlayerController
	# 高速飙车掠过路边任务光圈时不强行劫持视角，减速或步行踏入才触发（还原罪恶都市手感）
	if pl_c != null and pl_c.current_vehicle != null and is_instance_valid(pl_c.current_vehicle):
		if absf(pl_c.current_vehicle.current_speed) > 14.5:
			return
	var p_pos: Vector3 = GameState.player.global_position
	for entry: Dictionary in _corona_nodes:
		var m: Dictionary = entry["data"]
		var spos: Vector3 = m["start_pos"]
		if Vector2(p_pos.x - spos.x, p_pos.z - spos.z).length() < 3.4 and absf(p_pos.y - spos.y) < 3.5:
			start_mission(String(m["id"]))
			return


func _spawn_gang_enemy(spawner: WorldSpawner, pos: Vector3, preset: String, tag: String) -> NpcActor:
	var en: NpcActor = spawner.spawn_npc("gang", pos, tag)
	if en != null and en.visuals != null:
		en.visuals.setup_style(preset, randi() % 999)
	return en


func start_mission(mission_id: String) -> void:
	if mission_id != "" and _side_job_type != "":
		stop_vehicle_side_job(false)
	abort_mission(false)
	var chosen: Dictionary = {}
	for m: Dictionary in MISSION_CATALOG:
		if String(m["id"]) == mission_id:
			chosen = m
			break
	if chosen.is_empty():
		return

	active_id = mission_id
	stage = 1
	mission_timer = -1.0
	GameState.active_mission_id = active_id
	GameState.active_mission_title = String(chosen["title"])
	AudioManager.play_sfx("phone", -3.5, 1.0)
	GameState.show_banner(String(chosen["title"]), "联络人：%s" % String(chosen["contact"]), chosen["color"])

	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	if spawner == null:
		return

	if active_id in ["back_alley_brawl", "guardian_angels", "rub_out", "supply_and_demand"]:
		if GameState.partner_actor != null and is_instance_valid(GameState.partner_actor) and GameState.partner_actor.has_method("arrive_near_player"):
			GameState.partner_actor.call("arrive_near_player", "汤米！兰斯·万斯就位，咱们干翻罪恶都市！")

	match active_id:
		"an_old_friend":
			var car_pos := Vector3(266.0, 0.25, 52.0)
			_target_vehicle = spawner.spawn_vehicle("vice_sedan", car_pos, PI, "PARKED", Color(0.96, 0.96, 0.98), "ken_admiral")
			_mission_entities.append(_target_vehicle)
			_set_objective("驾驶律所门前的白色 Admiral 轿车返回海景酒店 (Ocean View Hotel)", Vector3(266.0, 0.1, 215.0), Color(0.98, 0.78, 0.24), true)
			GameState.push_feed("肯·罗森伯格", "汤米！交易被埋伏了，货和桑尼的钱全丢了！先开我的车回海景酒店，我帮你打听谁动的手脚！", chosen["color"])

		"the_party":
			var yacht_dock := Vector3(154.0, 0.2, 315.0)
			_set_objective("前往海湾游艇码头科尔特斯上校游艇处接上梅赛德斯", yacht_dock, Color(0.72, 0.42, 1.0), true)
			GameState.push_feed("科尔特斯上校", "维尔切蒂先生，替我把小女梅赛德斯安全送去海滩区的钢管舞俱乐部 (Pole Position Club)！", chosen["color"])

		"back_alley_brawl":
			var alley_pos := Vector3(244.0, 0.2, 128.0)
			_target_enemies.clear()
			for off_b: Vector3 in [Vector3(-3.2, 0.0, -2.8), Vector3(3.2, 0.0, -2.5), Vector3(0.0, 0.0, 3.6)]:
				var thug: NpcActor = _spawn_gang_enemy(spawner, alley_pos + off_b, "forelli", "leo_thug")
				_target_enemies.append(thug)
				_mission_entities.append(thug)
			_set_objective("与兰斯突袭海滩区暗巷，解决厨师里奥·蒂尔及其同伙 (0/3)", alley_pos, Color(0.98, 0.78, 0.24), false)
			GameState.push_feed("兰斯·万斯", "肯·罗森伯格说那个厨子里奥知道交易埋伏的内幕，走，咱们去暗巷堵他！", chosen["color"])

		"guardian_angels":
			var deal_pos := Vector3(-225.0, 0.2, 20.0)
			_target_enemies.clear()
			var h_offsets: Array[Vector3] = [
				Vector3(-8.0, 0.0, -6.0), Vector3(8.0, 0.0, -6.0),
				Vector3(-7.0, 0.0, 6.5), Vector3(7.0, 0.0, 6.5),
				Vector3(0.0, 0.0, 9.5)
			]
			for off_h: Vector3 in h_offsets:
				var haitian: NpcActor = _spawn_gang_enemy(spawner, deal_pos + off_h, "haitian", "haitian_ambush")
				_target_enemies.append(haitian)
				_mission_entities.append(haitian)
			_set_objective("前往小海地街区击退海地帮伏击者，保护迪亚兹交易 (0/5)", deal_pos, Color(1.0, 0.48, 0.16), false)
			GameState.push_feed("里卡多·迪亚兹", "海地帮那群混蛋敢来砸我的场子！汤米、兰斯，把他们全干掉并把公文包带回来！", chosen["color"])

		"rub_out":
			var mansion_front := Vector3(10.0, 0.2, -38.0)
			_target_enemies.clear()
			var guard_spots: Array[Vector3] = [
				Vector3(-12.0, 0.0, -24.0), Vector3(12.0, 0.0, -24.0),
				Vector3(-8.5, 0.0, -34.0), Vector3(8.5, 0.0, -34.0),
				Vector3(-4.0, 0.0, -42.0), Vector3(4.0, 0.0, -42.0),
				Vector3(0.0, 0.0, -46.0)
			]
			for idx_g: int in range(guard_spots.size()):
				var g_npc: NpcActor = _spawn_gang_enemy(spawner, Vector3(10.0, 0.2, 0.0) + guard_spots[idx_g], "cuban", "diaz_guard")
				if idx_g == guard_spots.size() - 1:
					g_npc.max_hp = 240.0
					g_npc.hp = 240.0
					g_npc.say_overhead("这是我的豪宅！给我滚出去！", Color(1.0, 0.30, 0.28), 5.0)
				_target_enemies.append(g_npc)
				_mission_entities.append(g_npc)
			_set_objective("与兰斯攻入海星岛庄园，肃清迪亚兹护卫并干掉里卡多·迪亚兹 (0/7)", mansion_front, Color(1.0, 0.26, 0.74), false)
			GameState.push_feed("兰斯·万斯", "迪亚兹就是伏击我们交易的幕后黑手！冲进海星岛豪宅，今天过后罪恶都市姓维尔切蒂！", chosen["color"])

		"the_job":
			var bank_pos := Vector3(-205.0, 0.2, 65.0)
			_target_enemies.clear()
			for off_s: Vector3 in [Vector3(-6.0, 0.0, 12.0), Vector3(6.0, 0.0, 12.0), Vector3(-10.0, 0.0, 18.0), Vector3(10.0, 0.0, 18.0)]:
				var swat: NpcActor = spawner.spawn_npc("swat", bank_pos + off_s, "bank_swat")
				_target_enemies.append(swat)
				_mission_entities.append(swat)
			var getaway_car: VehicleActor = spawner.spawn_vehicle("sabre_muscle", Vector3(-188.0, 0.25, 78.0), 0.0, "PARKED", Color(0.98, 0.84, 0.16), "heist_getaway")
			_mission_entities.append(getaway_car)
			_set_objective("前往小海地 El Banco Corrupto Grande 大银行，突破 VCPD 特警防线 (0/4)", bank_pos + Vector3(0.0, 0.0, 14.0), Color(0.16, 0.94, 0.90), false)
			GameState.push_feed("菲尔·卡西迪 [马里布]", "银行金库已经炸开！干掉门口 4 个特警，拿上金库现金袋冲进喷漆改车行 (Pay 'n' Spray) 洗星脱身！", chosen["color"])

		"supply_and_demand":
			var dock_boat := spawner.spawn_vehicle("jet_speedboat", Vector3(84.0, -0.26, -54.0), PI, "PARKED", Color(1.0, 0.26, 0.74), "supply_boat")
			_target_vehicle = dock_boat
			_mission_entities.append(dock_boat)
			_target_enemies.clear()
			var vp_pier := Vector3(-118.0, 0.2, 348.0)
			for off_p: Vector3 in [Vector3(-4.0, 0.0, -5.0), Vector3(4.0, 0.0, -5.0), Vector3(0.0, 0.0, 4.5)]:
				var pirate: NpcActor = _spawn_gang_enemy(spawner, vp_pier + off_p, "haitian", "bay_smuggler")
				_target_enemies.append(pirate)
				_mission_entities.append(pirate)
			_set_objective("在维尔切蒂庄园码头登上 Squalo 竞速快艇，直奔罪恶港接货码头", Vector3(84.0, 0.1, -54.0), Color(0.24, 0.88, 1.0), true)
			GameState.push_feed("兰斯·万斯", "最快的那艘 Squalo 快艇已经停在庄园码头！开船冲向南边罪恶港，抢在对手前面拿下货箱！", chosen["color"])

		"keep_your_friends_close":
			var estate_yard := Vector3(10.0, 0.2, -32.0)
			_target_enemies.clear()
			var mob_spots: Array[Vector3] = [
				Vector3(-14.0, 0.0, -14.0), Vector3(14.0, 0.0, -14.0),
				Vector3(-10.0, 0.0, -24.0), Vector3(10.0, 0.0, -24.0),
				Vector3(-16.0, 0.0, -32.0), Vector3(16.0, 0.0, -32.0),
				Vector3(-5.0, 0.0, -20.0), Vector3(0.0, 0.0, -12.0)
			]
			for idx_m: int in range(mob_spots.size()):
				var mob: NpcActor = _spawn_gang_enemy(spawner, Vector3(10.0, 0.2, 0.0) + mob_spots[idx_m], "forelli", "sonny_mob")
				if idx_m == mob_spots.size() - 1:
					mob.max_hp = 320.0
					mob.hp = 320.0
					mob.say_overhead("汤米！把我在罪恶都市的钱全部吐出来！", Color(1.0, 0.22, 0.30), 6.0)
				_target_enemies.append(mob)
				_mission_entities.append(mob)
			_set_objective("终局之战：保卫维尔切蒂庄园，歼灭桑尼·弗雷利与弗雷利黑手党 (0/8)", estate_yard, Color(1.0, 0.20, 0.34), false)
			GameState.push_feed("汤米·维尔切蒂", "桑尼亲自带着弗雷利家族打上门了！这里是我的地盘，一个也别放走！", chosen["color"])

	GameState.mission_state_changed.emit()


func _update_active_mission(delta: float) -> void:
	if GameState.player == null or not is_instance_valid(GameState.player):
		return
	var pl: PlayerController = GameState.player as PlayerController
	if pl.is_wasted:
		_fail_mission("汤米重伤送医，任务失败")
		return

	if mission_timer > 0.0:
		mission_timer -= delta
		GameState.active_mission_timer = mission_timer
		if mission_timer <= 0.0:
			_fail_mission("超出任务时限")
			return
	else:
		GameState.active_mission_timer = -1.0

	match active_id:
		"an_old_friend":
			var hotel_front := Vector3(266.0, 0.2, 215.0)
			if Vector2(pl.global_position.x - hotel_front.x, pl.global_position.z - hotel_front.z).length() < 6.5:
				_complete_mission(1000)

		"the_party":
			if stage == 1:
				var dock_p := Vector3(154.0, 0.2, 315.0)
				if Vector2(pl.global_position.x - dock_p.x, pl.global_position.z - dock_p.z).length() < 12.0:
					stage = 2
					var club_p := Vector3(252.0, 0.2, 355.0)
					_set_objective("梅赛德斯已上车！驾车送她前往海滩区钢管舞俱乐部 (Pole Position Club)", club_p, Color(1.0, 0.34, 0.80), true)
					GameState.push_feed("梅赛德斯·科尔特斯", "我爸爸说你很靠谱，维尔切蒂先生——带我去 Pole Position Club 吧！", Color(1.0, 0.44, 0.82))
			elif stage == 2:
				var club_p2 := Vector3(252.0, 0.2, 355.0)
				if Vector2(pl.global_position.x - club_p2.x, pl.global_position.z - club_p2.z).length() < 7.0:
					_complete_mission(1500)

		"back_alley_brawl":
			if stage == 1:
				var alive_b: int = _count_alive_targets()
				GameState.active_mission_objective = "解决暗巷中的里奥·蒂尔打手 (%d/3)" % (3 - alive_b)
				if alive_b == 0:
					stage = 2
					var phone_drop := Vector3(244.0, 0.65, 128.0)
					_spawn_briefcase(phone_drop)
					_set_objective("拾取里奥掉落的大哥大手机，然后与兰斯返回海景酒店", phone_drop, Color(0.98, 0.78, 0.24), true)
			elif stage == 2:
				if _briefcase_node != null and is_instance_valid(_briefcase_node) and pl.global_position.distance_to(_briefcase_node.global_position) < 3.8:
					_briefcase_node.queue_free()
					_briefcase_node = null
					stage = 3
					_set_objective("已拿到关键手机！返回海景酒店 (Ocean View Hotel)", Vector3(266.0, 0.2, 215.0), Color(1.0, 0.42, 0.80), true)
			elif stage == 3:
				if Vector2(pl.global_position.x - 266.0, pl.global_position.z - 215.0).length() < 7.0:
					_complete_mission(2500)

		"guardian_angels":
			if stage == 1:
				var alive_h: int = _count_alive_targets()
				GameState.active_mission_objective = "击退小海地街区海地帮伏击者 (%d/5)" % (5 - alive_h)
				if alive_h == 0:
					stage = 2
					var bag_pos := Vector3(-225.0, 0.65, 20.0)
					_spawn_briefcase(bag_pos)
					_set_objective("拾取迪亚兹的现金公文包", bag_pos, Color(1.0, 0.76, 0.20), true)
					GameState.push_feed("兰斯·万斯", "海地帮全灭！快捡起地上的钱箱，迪亚兹会重赏咱们！", Color(0.30, 0.92, 1.0))
			elif stage == 2:
				if _briefcase_node != null and is_instance_valid(_briefcase_node) and pl.global_position.distance_to(_briefcase_node.global_position) < 4.2:
					_complete_mission(3500)

		"rub_out":
			if stage == 1:
				var alive_d: int = _count_alive_targets()
				GameState.active_mission_objective = "攻占海星岛豪宅：歼灭迪亚兹与护卫 (%d/7)" % (7 - alive_d)
				if alive_d == 0:
					GameState.buy_property("vercetti_estate", true)
					_complete_mission(50000)

		"the_job":
			if stage == 1:
				var alive_s: int = _count_alive_targets()
				GameState.active_mission_objective = "突破银行外 VCPD 特警防线 (%d/4)" % (4 - alive_s)
				if alive_s == 0:
					stage = 2
					var vault_pos := Vector3(-205.0, 0.65, 76.0)
					_spawn_briefcase(vault_pos)
					GameState.ensure_min_wanted_stars(4, 180.0, "抢劫腐败大银行金库", vault_pos, true)
					_set_objective("抓起银行金库钞票袋，驾车冲进喷漆改车行 (Pay 'n' Spray) 洗星脱身！", vault_pos, Color(0.16, 0.94, 0.90), true)
			elif stage == 2:
				if _briefcase_node != null and is_instance_valid(_briefcase_node) and pl.global_position.distance_to(_briefcase_node.global_position) < 4.2:
					_briefcase_node.queue_free()
					_briefcase_node = null
					stage = 3
					_set_objective("已携款上路！甩开 4 星 VCPD 或驶入小哈瓦那 Pay 'n' Spray 喷漆行洗白！", Vector3(-176.0, 0.1, 58.0), Color(0.18, 0.98, 0.62), true)
			elif stage == 3:
				var at_pns_west: bool = Vector2(pl.global_position.x - (-176.0), pl.global_position.z - 58.0).length() < 9.0
				var at_pns_east: bool = Vector2(pl.global_position.x - 264.0, pl.global_position.z - (-48.0)).length() < 9.0
				if at_pns_west or at_pns_east or GameState.wanted_level == 0:
					GameState.clear_wanted(false)
					_complete_mission(50000)

		"supply_and_demand":
			if stage == 1:
				var on_boat: bool = (pl.current_vehicle != null and is_instance_valid(pl.current_vehicle) and pl.current_vehicle.domain == "water")
				if on_boat or pl.global_position.distance_to(Vector3(-118.0, 0.2, 348.0)) < 65.0:
					stage = 2
					_set_objective("驾驶快艇冲向罪恶港码头，击溃 3 名截货私枭 (0/3)", Vector3(-118.0, 0.2, 348.0), Color(0.24, 0.88, 1.0), false)
			elif stage == 2:
				var alive_p: int = _count_alive_targets()
				GameState.active_mission_objective = "击溃罪恶港码头截货私枭 (%d/3)" % (3 - alive_p)
				if alive_p == 0:
					stage = 3
					var cargo_p := Vector3(-118.0, 0.65, 348.0)
					_spawn_briefcase(cargo_p)
					_set_objective("拾取码头走私货箱并返航维尔切蒂庄园", cargo_p, Color(0.16, 0.96, 0.88), true)
			elif stage == 3:
				if _briefcase_node != null and is_instance_valid(_briefcase_node) and pl.global_position.distance_to(_briefcase_node.global_position) < 5.0:
					_complete_mission(10000)

		"keep_your_friends_close":
			var alive_m: int = _count_alive_targets()
			GameState.active_mission_objective = "终局之战：歼灭桑尼·弗雷利与弗雷利黑手党 (%d/8)" % (8 - alive_m)
			if alive_m == 0:
				_complete_mission(30000)
				GameState.show_banner("KING OF VICE CITY · 罪恶都市之王", "桑尼·弗雷利已覆灭！汤米·维尔切蒂彻底统治 1986 罪恶都市！", Color(1.0, 0.42, 0.84))


func _count_alive_targets() -> int:
	var alive: int = 0
	for raw_e: Variant in _target_enemies:
		if raw_e == null or not is_instance_valid(raw_e):
			continue
		var e: NpcActor = raw_e as NpcActor
		if e != null and not e.is_dead:
			alive += 1
	return alive


func _spawn_briefcase(pos: Vector3) -> void:
	if _briefcase_node != null and is_instance_valid(_briefcase_node):
		_briefcase_node.queue_free()
	var box := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.72, 0.48, 0.22)
	box.mesh = bm
	box.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.82, 0.16)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.75, 0.12)
	mat.emission_energy_multiplier = 3.5
	box.material_override = mat
	add_child(box)
	box.global_position = pos
	_briefcase_node = box
	_mission_entities.append(box)


func _set_objective(text: String, pos: Vector3, col: Color, show_beacon: bool) -> void:
	GameState.active_mission_objective = text
	GameState.set_gps_target(pos, text, col)
	if _objective_beacon != null:
		_objective_beacon.visible = show_beacon
		_objective_beacon.global_position = Vector3(pos.x, 0.05, pos.z)


func _complete_mission(reward: int) -> void:
	var finished_id: String = active_id
	var finished_title: String = GameState.active_mission_title
	_cleanup_mission_entities()
	active_id = ""
	stage = 0
	mission_timer = -1.0
	GameState.active_mission_id = ""
	GameState.active_mission_title = ""
	GameState.active_mission_objective = ""
	GameState.active_mission_timer = -1.0
	if not GameState.completed_missions.has(finished_id):
		GameState.completed_missions.append(finished_id)
	GameState.respect += 40
	GameState.add_cash(reward, "完成任务「%s」" % finished_title)
	GameState.clear_gps_target()
	AudioManager.play_sfx("mission_pass", -2.5, 1.0)
	GameState.show_banner("MISSION PASSED!", "%s · 奖金 +$%d · 声望 +40" % [finished_title, reward], Color(1.0, 0.44, 0.82))
	GameState.push_social_post("罪恶都市寻呼机", "任务完成", "汤米·维尔切蒂圆满完成「%s」，斩获 $%d 现金！" % [finished_title, reward], "PASSED")
	GameState.mission_state_changed.emit()


func _fail_mission(reason: String) -> void:
	var failed_title: String = GameState.active_mission_title
	_cleanup_mission_entities()
	active_id = ""
	stage = 0
	mission_timer = -1.0
	GameState.active_mission_id = ""
	GameState.active_mission_title = ""
	GameState.active_mission_objective = ""
	GameState.active_mission_timer = -1.0
	GameState.clear_gps_target()
	GameState.show_banner("MISSION FAILED", "%s：%s" % [failed_title, reason], Color(1.0, 0.28, 0.34))
	GameState.mission_state_changed.emit()


func abort_mission(notify: bool = true) -> void:
	if active_id == "":
		return
	_cleanup_mission_entities()
	active_id = ""
	stage = 0
	mission_timer = -1.0
	GameState.active_mission_id = ""
	GameState.active_mission_title = ""
	GameState.active_mission_objective = ""
	GameState.active_mission_timer = -1.0
	GameState.clear_gps_target()
	if notify:
		GameState.push_feed("大哥大联络", "已取消当前任务", Color(0.85, 0.85, 0.92))
	GameState.mission_state_changed.emit()


func _cleanup_mission_entities() -> void:
	if _objective_beacon != null:
		_objective_beacon.visible = false
	for raw_n: Variant in _mission_entities:
		if raw_n == null or not is_instance_valid(raw_n):
			continue
		var n: Node = raw_n as Node
		if n != null:
			if n is VehicleActor and (n as VehicleActor).driver_player != null:
				(n as VehicleActor).mission_tag = ""
				continue
			n.queue_free()
	_mission_entities.clear()
	_target_enemies.clear()


const TAXI_DESTINATIONS: Array[Dictionary] = [
	{"name": "海景酒店 (Ocean View Hotel)", "pos": Vector3(268.0, 0.2, 215.0)},
	{"name": "马里布夜总会 (The Malibu Club)", "pos": Vector3(186.0, 0.2, -195.0)},
	{"name": "北角购物中心 (North Point Mall)", "pos": Vector3(232.0, 0.2, -310.0)},
	{"name": "海星岛维尔切蒂庄园", "pos": Vector3(10.0, 0.2, -10.0)},
	{"name": "阳光车行 (Sunshine Autos)", "pos": Vector3(-310.0, 0.2, 212.0)},
	{"name": "考夫曼出租车行 (Kaufman Cabs)", "pos": Vector3(-310.0, 0.2, -55.0)},
	{"name": "海曼纪念体育场 (Downtown)", "pos": Vector3(-280.0, 0.2, -320.0)},
	{"name": "埃斯科巴国际机场航站楼", "pos": Vector3(-240.0, 0.2, 715.0)},
]


func try_toggle_vehicle_side_job(veh: VehicleActor) -> void:
	if veh == null or not is_instance_valid(veh):
		return
	if active_id != "":
		GameState.push_feed("罪恶都市副业", "正在执行主线任务，请先完成或取消当前主线！", Color(1.0, 0.72, 0.30))
		return
	if _side_job_type != "":
		stop_vehicle_side_job(true)
		return
	if veh.vehicle_type == "vice_taxi":
		_side_job_type = "taxi"
		_side_job_level = 1
		_side_job_vehicle = veh
		GameState.active_mission_id = "side_taxi"
		GameState.active_mission_title = "考夫曼出租车拉客"
		AudioManager.play_sfx("phone", -4.0, 1.15)
		GameState.show_banner("TAXI DRIVER · 出租车拉客", "按 [B] 可随时收工 · 连续接送乘客奖金翻倍！", Color(1.0, 0.84, 0.16))
		_start_next_taxi_fare()
	elif veh.vehicle_type in ["vcpd_cruiser", "buzzard_heli", "vcpd_heli"]:
		_side_job_type = "vigilante"
		_side_job_level = 1
		_side_job_vehicle = veh
		GameState.active_mission_id = "side_vigilante"
		GameState.active_mission_title = "VCPD 义警追缉"
		AudioManager.play_sfx("phone", -4.0, 1.25)
		GameState.show_banner("VIGILANTE · 义警追缉", "锁定在逃罪犯并截停击毙 · 连胜等级悬赏递增！", Color(0.28, 0.72, 1.0))
		_start_next_vigilante_wave()


func stop_vehicle_side_job(notify: bool = true) -> void:
	var prev_type: String = _side_job_type
	_side_job_type = ""
	_side_job_level = 0
	_side_job_stage = 0
	_side_job_timer = 0.0
	_side_job_return_timer = 0.0
	_side_job_brake_hint = ""
	_side_job_vehicle = null
	for raw_cr: Variant in _side_job_criminals:
		if raw_cr != null and is_instance_valid(raw_cr):
			(raw_cr as Node).queue_free()
	_side_job_criminals.clear()
	if _side_job_criminal_car != null and is_instance_valid(_side_job_criminal_car):
		_side_job_criminal_car.queue_free()
	_side_job_criminal_car = null
	if active_id == "":
		GameState.active_mission_id = ""
		GameState.active_mission_title = ""
		GameState.active_mission_objective = ""
		GameState.active_mission_timer = -1.0
		GameState.clear_gps_target()
		if _objective_beacon != null:
			_objective_beacon.visible = false
	if notify and prev_type != "":
		GameState.push_feed("罪恶都市副业", "已结束当前「%s」副业执勤" % ("出租车拉客" if prev_type == "taxi" else "义警追缉"), Color(0.85, 0.90, 0.96))


func _start_next_taxi_fare() -> void:
	var pl_pos: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else Vector3.ZERO
	var cands: Array[Dictionary] = []
	for d: Dictionary in TAXI_DESTINATIONS:
		var dist_d: float = (d["pos"] as Vector3).distance_to(pl_pos)
		if dist_d > 75.0:
			cands.append(d)
	var pick: Dictionary = cands[randi() % cands.size()] if not cands.is_empty() else TAXI_DESTINATIONS[0]
	_side_job_stage = 1
	_side_job_target_pos = pick["pos"]
	_side_job_target_name = String(pick["name"])
	_side_job_timer = clampf(45.0 + pl_pos.distance_to(_side_job_target_pos) * 0.14, 55.0, 125.0)
	GameState.active_mission_timer = _side_job_timer
	_set_objective("第 %d 单：前往【%s】接载乘客（减速停进光圈）" % [_side_job_level, _side_job_target_name], _side_job_target_pos, Color(1.0, 0.84, 0.16), true)


func _start_next_vigilante_wave() -> void:
	for raw_cr: Variant in _side_job_criminals:
		if raw_cr != null and is_instance_valid(raw_cr):
			(raw_cr as Node).queue_free()
	_side_job_criminals.clear()
	if _side_job_criminal_car != null and is_instance_valid(_side_job_criminal_car):
		_side_job_criminal_car.queue_free()
		_side_job_criminal_car = null
	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	if spawner == null:
		stop_vehicle_side_job(false)
		return
	var pl_pos: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else Vector3(266, 0, 215)
	var spawn_spots: Array[Vector3] = [
		Vector3(280.0, 0.25, -80.0),
		Vector3(185.0, 0.25, 160.0),
		Vector3(-280.0, 0.25, 40.0),
		Vector3(-190.0, 0.25, -180.0),
		Vector3(10.0, 0.25, 25.0),
	]
	var best_sp: Vector3 = spawn_spots[0]
	for sp: Vector3 in spawn_spots:
		var d: float = sp.distance_to(pl_pos)
		if d > 85.0 and d < 360.0:
			best_sp = sp
			break
	var count_c: int = mini(4, 1 + _side_job_level)
	for i: int in range(count_c):
		var en: NpcActor = spawner.spawn_npc("gang", best_sp + Vector3(float(i) * 2.4, 0.0, float(i % 2) * 2.0), "vigilante_crim")
		if en != null:
			_side_job_criminals.append(en)
	_side_job_criminal_car = spawner.spawn_vehicle("sabre_muscle", best_sp + Vector3(0.0, 0.22, -4.5), 0.0, "PARKED", Color(0.95, 0.16, 0.24), "vigilante_crim")
	_side_job_timer = 95.0
	GameState.active_mission_timer = _side_job_timer
	_set_objective("义警第 %d 级：全歼罪恶都市在逃武装通缉犯 (0/%d)" % [_side_job_level, count_c], best_sp, Color(1.0, 0.24, 0.34), false)


func _update_vehicle_side_job(delta: float) -> void:
	_side_job_brake_hint = ""
	var pl: PlayerController = GameState.player as PlayerController
	if pl == null or not is_instance_valid(pl) or pl.is_wasted:
		stop_vehicle_side_job(false)
		return
	if _side_job_vehicle == null or not is_instance_valid(_side_job_vehicle) or _side_job_vehicle.is_destroyed:
		stop_vehicle_side_job(true)
		return
	# 经典罪恶都市机制：中途下车交火/换位时给 20 秒返车宽限倒计时，而不是立刻判副业失败
	if pl.current_vehicle != _side_job_vehicle:
		if _side_job_return_timer <= 0.0:
			_side_job_return_timer = 20.0
			var v_tag: String = "考夫曼出租车" if _side_job_type == "taxi" else "VCPD 执勤警车"
			GameState.push_feed("罪恶都市副业", "你离开了%s，请在 20 秒内返回驾驶座继续执勤！" % v_tag, Color(1.0, 0.78, 0.24))
		else:
			_side_job_return_timer -= delta
			if _side_job_return_timer <= 0.0:
				stop_vehicle_side_job(true)
				return
	else:
		_side_job_return_timer = 0.0
	_side_job_timer -= delta
	GameState.active_mission_timer = maxf(0.0, _side_job_timer)
	if _side_job_timer <= 0.0:
		GameState.show_banner("SIDE JOB OVER", "超时结束！本次完成 %d 级副业执勤" % maxi(0, _side_job_level - 1), Color(1.0, 0.42, 0.34))
		stop_vehicle_side_job(false)
		return

	if _side_job_type == "taxi":
		var dist_t: float = Vector2(pl.global_position.x - _side_job_target_pos.x, pl.global_position.z - _side_job_target_pos.z).length()
		var slow_enough: bool = absf(_side_job_vehicle.current_speed) < 6.5
		if _side_job_stage == 1:
			if dist_t < 8.5 and not slow_enough:
				_side_job_brake_hint = "踩刹车减速停稳进光圈，让乘客上车！"
			if dist_t < 7.5 and slow_enough and pl.current_vehicle == _side_job_vehicle:
				AudioManager.play_sfx("horn", -5.0, 1.1)
				var cands: Array[Dictionary] = []
				for d: Dictionary in TAXI_DESTINATIONS:
					if (d["pos"] as Vector3).distance_to(pl.global_position) > 120.0:
						cands.append(d)
				var drop: Dictionary = cands[randi() % cands.size()] if not cands.is_empty() else TAXI_DESTINATIONS[0]
				_side_job_stage = 2
				_side_job_target_pos = drop["pos"]
				_side_job_target_name = String(drop["name"])
				_side_job_timer = clampf(48.0 + pl.global_position.distance_to(_side_job_target_pos) * 0.14, 55.0, 130.0)
				_set_objective("乘客已上车！速送至【%s】" % _side_job_target_name, _side_job_target_pos, Color(0.24, 0.98, 0.56), true)
				GameState.push_feed("考夫曼出租车乘客", "“师傅麻烦快点去 %s，到了重重有赏！”" % _side_job_target_name, Color(1.0, 0.86, 0.22))
		elif _side_job_stage == 2:
			if dist_t < 9.5 and not slow_enough:
				_side_job_brake_hint = "已到目的地！请减速停稳让乘客下车结账！"
			if dist_t < 8.5 and slow_enough and pl.current_vehicle == _side_job_vehicle:
				var fare: int = 160 + _side_job_level * 65 + int(_side_job_timer * 2.0)
				GameState.add_cash(fare, "考夫曼出租车第 %d 单车费" % _side_job_level)
				AudioManager.play_sfx("cash", -3.5, 1.1)
				GameState.show_banner("FARE DELIVERED!", "第 %d 单送达【%s】· 车费与小费 +$%d" % [_side_job_level, _side_job_target_name, fare], Color(1.0, 0.84, 0.18))
				_side_job_level += 1
				_start_next_taxi_fare()
	elif _side_job_type == "vigilante":
		var alive_cnt: int = 0
		var focus_pos: Vector3 = pl.global_position
		for raw_cr: Variant in _side_job_criminals:
			if raw_cr == null or not is_instance_valid(raw_cr):
				continue
			var cr: NpcActor = raw_cr as NpcActor
			if cr != null and not cr.is_dead:
				alive_cnt += 1
				focus_pos = cr.global_position
		var total_c: int = maxi(1, _side_job_criminals.size())
		GameState.active_mission_objective = "义警第 %d 级：消灭在逃武装通缉犯 (%d/%d)" % [_side_job_level, total_c - alive_cnt, total_c]
		if alive_cnt > 0:
			GameState.set_gps_target(focus_pos, "在逃罪犯 (第%d级)" % _side_job_level, Color(1.0, 0.24, 0.34))
		else:
			var bounty: int = 250 * _side_job_level
			GameState.add_cash(bounty, "VCPD 义警第 %d 级悬赏" % _side_job_level)
			AudioManager.play_sfx("mission_pass", -3.5, 1.08)
			GameState.show_banner("CRIMINALS ELIMINATED!", "VCPD 义警第 %d 级完成 · 悬赏 +$%d" % [_side_job_level, bounty], Color(0.28, 0.78, 1.0))
			_side_job_level += 1
			_start_next_vigilante_wave()
	_target_vehicle = null
	_briefcase_node = null

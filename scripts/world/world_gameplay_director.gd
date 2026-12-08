extends Node3D
class_name WorldGameplayDirector
## 全城步入式室内门户、喷漆/改装/藏车库、枪械五金展柜镜头、15 家可劫商铺、快餐恢复台与街头动态可撞毁物件调度器

const BREAKABLE_PROPS_PATH: String = "res://scripts/data/vc_breakable_props.json"
const BreakablePropScript = preload("res://scripts/world/breakable_prop.gd")

const SUNSHINE_IMPORT_LISTS: Array[Array] = [
	["landstalker", "idaho", "esperanto", "stallion", "rancher", "blista_compact"],
	["sabre", "virgo", "sentinel", "stretch", "washington", "admiral"],
	["cheetah", "infernus", "banshee", "phoenix", "comet", "stinger"],
	["voodoo", "cuban_hermes", "caddy", "baggage", "mr_whoopee", "pizza_boy"],
]

const OUTFIT_PICKUPS: Array[Dictionary] = [
	{"pos": Vector3(226.4, 14.1, 1265.6), "int": "int_hotel", "outfit_idx": 0, "req_mission": ""},
	{"pos": Vector3(-384.5, 19.3, 591.9), "int": "int_mansion", "outfit_idx": 0, "req_prop": "vercetti_estate"},
	{"pos": Vector3(97.5, 4.4, 1133.6), "int": "", "outfit_idx": 1, "req_mission": "the_party"},
	{"pos": Vector3(364.2, 13.0, -1086.1), "int": "int_mall", "outfit_idx": 2, "req_mission": "riot"},
	{"pos": Vector3(106.5, 15.7, -253.0), "int": "", "outfit_idx": 3, "req_mission": ""},
	{"pos": Vector3(-1025.2, 4.8, 429.2), "int": "", "outfit_idx": 4, "req_mission": ""},
	{"pos": Vector3(405.7, 6.3, 485.6), "int": "int_polhq", "outfit_idx": 5, "req_mission": ""},
	{"pos": Vector3(465.3, 9.7, 57.4), "int": "int_club", "outfit_idx": 8, "req_prop": "malibu_club"},
	{"pos": Vector3(414.3, 19.4, -1042.0), "int": "int_mall", "outfit_idx": 9, "req_mission": ""},
	{"pos": Vector3(-917.4, 5.0, -885.1), "int": "", "outfit_idx": 7, "req_mission": ""},
	{"pos": Vector3(-1200.3, 4.9, 322.9), "int": "", "outfit_idx": 6, "req_mission": ""},
	{"pos": Vector3(-382.6, 19.3, 585.9), "int": "int_mansion", "outfit_idx": 10, "req_100": true},
]

const SAVE_CASSETTE_PICKUPS: Array[Dictionary] = [
	{"pos": Vector3(219.3, 5.5, 1273.5), "int": "int_hotel", "prop": "", "title": "海景酒店大堂"},
	{"pos": Vector3(-378.3, 19.8, 597.2), "int": "int_mansion", "prop": "vercetti_estate", "title": "海星岛庄园书房"},
	{"pos": Vector3(499.5, 5.4, 66.9), "int": "int_club", "prop": "malibu_club", "title": "马里布俱乐部"},
	{"pos": Vector3(99.5, 3.9, 1468.5), "int": "", "prop": "pole_position", "title": "极点俱乐部"},
	{"pos": Vector3(-1033.8, 7.0, 846.9), "int": "", "prop": "sunshine_autos", "title": "阳光车行展厅"},
	{"pos": Vector3(-992.7, 5.4, -193.4), "int": "", "prop": "kaufman_cabs", "title": "考夫曼出租车公司"},
	{"pos": Vector3(-664.1, 7.8, 1476.3), "int": "", "prop": "boatyard", "title": "罪恶港船厂"},
	{"pos": Vector3(-878.5, 5.2, 575.1), "int": "", "prop": "cherry_popper", "title": "樱桃波普雪糕厂"},
	{"pos": Vector3(-1059.6, 5.2, 282.2), "int": "", "prop": "print_works", "title": "小海地印钞厂"},
	{"pos": Vector3(0.0, 5.1, -957.9), "int": "", "prop": "interglobal_films", "title": "虾岛电影制片厂"},
	{"pos": Vector3(428.4, 6.2, -605.9), "int": "", "prop": "el_swanko_casa", "title": "斯万科洋房"},
	{"pos": Vector3(304.5, 6.7, -376.3), "int": "", "prop": "links_view_apt", "title": "林克斯景公寓"},
	{"pos": Vector3(-834.8, 5.0, -1306.9), "int": "", "prop": "hyman_condo", "title": "海曼顶层豪宅"},
	{"pos": Vector3(88.5, 5.2, 804.7), "int": "", "prop": "washington_1102", "title": "华盛顿街 1102 号"},
	{"pos": Vector3(14.0, 6.7, 1500.7), "int": "", "prop": "ocean_heights_apt", "title": "海景高地公寓"},
	{"pos": Vector3(531.4, 11.6, -1273.7), "int": "", "prop": "vice_point_3321", "title": "北角 3321 号公寓"},
	{"pos": Vector3(-562.8, 14.6, -699.7), "int": "", "prop": "skumole_shack", "title": "市中心天台小屋"},
]

var _world: Node3D = null
var _portal_markers: Array[Dictionary] = []
var _counter_markers: Array[Dictionary] = []
var _outfit_nodes: Array[Dictionary] = []
var _save_nodes: Array[Dictionary] = []
var _outfit_cd: float = 0.0
var _save_cd: float = 0.0
var _portal_cd: float = 0.0
var _stored_weapons_snapshot: Array[Dictionary] = []

var _garage_rearm: Dictionary = {}
var _garage_spawned_cars: Dictionary = {} # garage_id -> VehicleActor
var _respray_busy_timer: float = 0.0
var _respray_target_veh: VehicleActor = null

var _showcase_active: bool = false
var _showcase_store: Dictionary = {}
var _showcase_catalog: Array = []
var _showcase_cursor: int = 0
var _showcase_prop_holder: Node3D = null
var _showcase_exit_cd: float = 0.0
var _showcase_input_cd: float = 0.0

var _store_clerks: Dictionary = {} # key -> NpcActor
var _robbery_states: Dictionary = {} # rob_id -> Dictionary
var _fastfood_cd: float = 0.0
var _vip_booth_timer: float = 0.0
var _vip_booth_spent: int = 0
var _polhq_warn_cd: float = 0.0
var _stadium_portal_node: MeshInstance3D = null

var _prop_cells_data: Dictionary = {}
var _prop_cell_size: float = 80.0
var _active_prop_cells: Dictionary = {} # "cx,cz" -> Node3D
var _broken_prop_keys: Dictionary = {}
var _stream_tick: float = 0.0

var _corona_mat_gold: StandardMaterial3D = null
var _corona_mat_pink: StandardMaterial3D = null
var _corona_mesh: CylinderMesh = null


func setup(world_node: Node3D) -> void:
	_world = world_node


func _ready() -> void:
	name = "WorldGameplayDirector"
	if not GameState.interior_buildings.has(self):
		GameState.interior_buildings.append(self)
	_init_shared_marker_materials()
	_build_portal_and_counter_markers()
	_load_breakable_props_table()


func _exit_tree() -> void:
	GameState.interior_buildings.erase(self)
	if _showcase_active:
		_close_showcase_mode()


func _init_shared_marker_materials() -> void:
	_corona_mesh = CylinderMesh.new()
	_corona_mesh.top_radius = 0.72
	_corona_mesh.bottom_radius = 0.78
	_corona_mesh.height = 1.35
	_corona_mesh.radial_segments = 16
	_corona_mesh.cap_top = false
	_corona_mesh.cap_bottom = false

	_corona_mat_gold = StandardMaterial3D.new()
	_corona_mat_gold.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_corona_mat_gold.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_corona_mat_gold.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_corona_mat_gold.cull_mode = BaseMaterial3D.CULL_DISABLED
	_corona_mat_gold.no_depth_test = false
	_corona_mat_gold.albedo_color = Color(1.0, 0.82, 0.22, 0.40)

	_corona_mat_pink = StandardMaterial3D.new()
	_corona_mat_pink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_corona_mat_pink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_corona_mat_pink.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_corona_mat_pink.cull_mode = BaseMaterial3D.CULL_DISABLED
	_corona_mat_pink.albedo_color = Color(1.0, 0.30, 0.74, 0.42)


func _build_portal_and_counter_markers() -> void:
	var markers_root := Node3D.new()
	markers_root.name = "WorldCoronaMarkers"
	add_child(markers_root)

	for p: Dictionary in WorldGameplayCatalog.INTERIOR_PORTALS:
		var mi := MeshInstance3D.new()
		mi.mesh = _corona_mesh
		mi.material_override = _corona_mat_gold
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var tpos: Vector3 = p["trigger"] as Vector3
		mi.position = tpos + Vector3(0.0, 0.45, 0.0)
		mi.visible = false
		markers_root.add_child(mi)
		_portal_markers.append({"data": p, "mesh": mi})

	# 海曼纪念体育馆夜间赛事入口 (20:00..24:00 开放)
	_stadium_portal_node = MeshInstance3D.new()
	_stadium_portal_node.mesh = _corona_mesh
	_stadium_portal_node.material_override = _corona_mat_pink
	_stadium_portal_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_stadium_portal_node.position = Vector3(-1102.5, 11.9, -1330.8)
	_stadium_portal_node.visible = false
	markers_root.add_child(_stadium_portal_node)

	for s: Dictionary in WorldGameplayCatalog.WEAPON_SHOWCASE_STORES:
		var mi_s := MeshInstance3D.new()
		mi_s.mesh = _corona_mesh
		mi_s.material_override = _corona_mat_pink
		mi_s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi_s.position = (s["trigger_pos"] as Vector3) + Vector3(0.0, 0.35, 0.0)
		mi_s.visible = false
		markers_root.add_child(mi_s)
		_counter_markers.append({"kind": "showcase", "data": s, "mesh": mi_s})

	for f: Dictionary in WorldGameplayCatalog.FAST_FOOD_COUNTERS:
		var mi_f := MeshInstance3D.new()
		mi_f.mesh = _corona_mesh
		mi_f.material_override = _corona_mat_pink
		mi_f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi_f.position = (f["trigger_pos"] as Vector3) + Vector3(0.0, 0.35, 0.0)
		mi_f.visible = false
		markers_root.add_child(mi_f)
		_counter_markers.append({"kind": "fast_food", "data": f, "mesh": mi_f})


func _load_breakable_props_table() -> void:
	var abs_p: String = ProjectSettings.globalize_path(BREAKABLE_PROPS_PATH)
	if not FileAccess.file_exists(abs_p):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(abs_p))
	if parsed is Dictionary:
		var d := parsed as Dictionary
		_prop_cell_size = maxf(32.0, float(d.get("cell_size", 80.0)))
		_prop_cells_data = d.get("cells", {}) as Dictionary


func _process(delta: float) -> void:
	if GameState.frontend_active or GameState.player == null or not is_instance_valid(GameState.player):
		return
	var pl: PlayerController = GameState.player as PlayerController
	if _portal_cd > 0.0:
		_portal_cd = maxf(0.0, _portal_cd - delta)
	if _showcase_exit_cd > 0.0:
		_showcase_exit_cd = maxf(0.0, _showcase_exit_cd - delta)
	if _showcase_input_cd > 0.0:
		_showcase_input_cd = maxf(0.0, _showcase_input_cd - delta)
	if _fastfood_cd > 0.0:
		_fastfood_cd = maxf(0.0, _fastfood_cd - delta)
	if _outfit_cd > 0.0:
		_outfit_cd = maxf(0.0, _outfit_cd - delta)
	if _save_cd > 0.0:
		_save_cd = maxf(0.0, _save_cd - delta)
	if _polhq_warn_cd > 0.0:
		_polhq_warn_cd = maxf(0.0, _polhq_warn_cd - delta)

	if _respray_busy_timer > 0.0:
		_tick_respray_sequence(delta)
		return

	if _showcase_active:
		_tick_showcase_mode(delta, pl)
		return

	_tick_portals_and_special_interiors(delta, pl)
	_tick_counters(delta, pl)
	_tick_outfit_and_save_pickups(delta, pl)
	_tick_garages(delta, pl)
	_tick_robberies(delta, pl)

	_stream_tick += delta
	if _stream_tick >= 0.45:
		_stream_tick = 0.0
		_stream_clerks_and_props(pl)


func _tick_portals_and_special_interiors(delta: float, pl: PlayerController) -> void:
	var cur_int: String = GameState.active_interior_id
	var in_veh: bool = (pl.current_vehicle != null and is_instance_valid(pl.current_vehicle))
	var ppos: Vector3 = pl.global_position
	var pulse: float = 0.85 + 0.18 * sin(float(Time.get_ticks_msec()) * 0.0045)

	for item: Dictionary in _portal_markers:
		var pd: Dictionary = item["data"] as Dictionary
		var mi: MeshInstance3D = item["mesh"] as MeshInstance3D
		if String(pd["from_int"]) != cur_int:
			mi.visible = false
			continue
		var trig: Vector3 = pd["trigger"] as Vector3
		var d2: float = ppos.distance_squared_to(trig)
		mi.visible = (d2 <= 3025.0)
		if mi.visible:
			mi.scale = Vector3(pulse, 1.0, pulse)
		if not in_veh and _portal_cd <= 0.0 and not pl.is_wasted and not pl.is_busted and not GameState.cutscene_active:
			var rad: float = float(pd.get("radius", 1.8))
			if absf(ppos.y - trig.y) <= 2.6 and Vector2(ppos.x - trig.x, ppos.z - trig.z).length() <= rad:
				_execute_portal_transition(pl, pd)
				return

	# 海曼纪念体育馆 20:00..24:00 夜间竞技场门户
	if _stadium_portal_node != null:
		var night_open: bool = (cur_int == "" and GameState.clock_hours >= 20 and GameState.clock_hours < 24)
		var st_pos: Vector3 = _stadium_portal_node.position
		var sd2: float = ppos.distance_squared_to(st_pos)
		_stadium_portal_node.visible = (night_open and sd2 <= 4225.0)
		if _stadium_portal_node.visible and not in_veh and _portal_cd <= 0.0 and sd2 <= 6.25:
			_portal_cd = 2.0
			if GameState.mission_manager != null and GameState.mission_manager.has_method("start_stadium_arena_event"):
				GameState.mission_manager.call("start_stadium_arena_event")
				return

	# 华盛顿警局禁区制服校验（未穿警服深入办公区立即触发 2 星通缉）
	if cur_int == "int_polhq" and not GameState.is_wearing_cop_uniform() and _polhq_warn_cd <= 0.0:
		var lobby_entry := Vector3(393.8, 5.4, 475.8)
		if ppos.distance_to(lobby_entry) > 5.8:
			_polhq_warn_cd = 8.0
			GameState.ensure_min_wanted_stars(2, 95.0, "擅闯警局内部禁区", ppos, true)

	# 极点俱乐部后排贵宾包厢消费 ($300 解锁资产每日 $4,000 分红)
	if cur_int == "int_stripclb" and not in_veh:
		var vip_pos := Vector3(72.0, 3.45, 1454.7)
		if ppos.distance_to(vip_pos) < 3.6:
			_vip_booth_timer += delta
			if _vip_booth_timer >= 1.5:
				_vip_booth_timer = 0.0
				if GameState.cash >= 5 and GameState.spend_cash(5):
					_vip_booth_spent += 5
					AudioManager.play_sfx("cash", -7.5, 1.12)
					if GameState.is_property_owned("pole_position") and not GameState.completed_assets.has("pole_position"):
						GameState.show_help_message("贵宾包厢私人演出进行中（已消费 $%d / $300）。" % _vip_booth_spent, 1.8)
						if _vip_booth_spent >= 300:
							GameState.complete_property_asset("pole_position")
					else:
						GameState.show_help_message("贵宾包厢私人演出进行中（每场打赏 $5）。", 1.8)


func _execute_portal_transition(pl: PlayerController, pd: Dictionary) -> void:
	_portal_cd = 1.65
	var from_int: String = String(pd["from_int"])
	var to_int: String = String(pd["to_int"])
	var dest: Vector3 = pd["dest"] as Vector3
	var yaw_deg: float = float(pd.get("yaw_deg", 0.0))
	var title: String = String(pd.get("title", ""))

	# 极点俱乐部门口寄存与归还武器
	if bool(pd.get("store_weapons", false)) and from_int == "":
		_stored_weapons_snapshot.clear()
		for i: int in range(pl.owned_weapons.size()):
			_stored_weapons_snapshot.append({
				"owned": pl.owned_weapons[i],
				"clip": pl.clip_ammo[i] if i < pl.clip_ammo.size() else 0,
				"reserve": pl.reserve_ammo[i] if i < pl.reserve_ammo.size() else 0,
			})
			if i > 0:
				pl.owned_weapons[i] = false
		pl._equip_weapon(0)
	elif from_int == "int_stripclb" and to_int == "" and not _stored_weapons_snapshot.is_empty():
		for i: int in range(mini(pl.owned_weapons.size(), _stored_weapons_snapshot.size())):
			var snap: Dictionary = _stored_weapons_snapshot[i]
			if bool(snap.get("owned", false)):
				pl.owned_weapons[i] = true
				if i < pl.clip_ammo.size():
					pl.clip_ammo[i] = maxi(pl.clip_ammo[i], int(snap.get("clip", 0)))
				if i < pl.reserve_ammo.size():
					pl.reserve_ammo[i] = maxi(pl.reserve_ammo[i], int(snap.get("reserve", 0)))
		_stored_weapons_snapshot.clear()

	GameState.screen_fade_requested.emit(0.34, Color.BLACK)
	AudioManager.play_sfx("door_open" if AudioManager.has_method("has_sfx") else "ui_select", -6.0, 0.92)
	if _world != null and _world.has_method("set_active_interior"):
		_world.call("set_active_interior", to_int)
	else:
		GameState.active_interior_id = to_int

	pl.velocity = Vector3.ZERO
	pl.global_position = dest + Vector3(0.0, 0.15, 0.0)
	if pl.has_method("set_facing_yaw"):
		pl.set_facing_yaw(deg_to_rad(yaw_deg))
	if title != "":
		GameState.district_changed.emit(title, "")


func _tick_outfit_and_save_pickups(delta: float, pl: PlayerController) -> void:
	var cur_int: String = GameState.active_interior_id
	var in_veh: bool = (pl.current_vehicle != null and is_instance_valid(pl.current_vehicle))
	var ppos: Vector3 = pl.global_position

	for entry_o: Dictionary in _outfit_nodes:
		var od: Dictionary = entry_o["data"] as Dictionary
		var nd_o: Node3D = entry_o["node"] as Node3D
		if String(od.get("int", "")) != cur_int:
			nd_o.visible = false
			continue
		var req_m: String = String(od.get("req_mission", ""))
		if req_m != "" and not GameState.completed_missions.has(req_m):
			nd_o.visible = false
			continue
		var req_p: String = String(od.get("req_prop", ""))
		if req_p != "" and not GameState.is_property_owned(req_p):
			nd_o.visible = false
			continue
		if bool(od.get("req_100", false)) and float(GameState.get_completion_stats().get("percent", 0.0)) < 99.9:
			nd_o.visible = false
			continue
		var opos: Vector3 = od["pos"] as Vector3
		var od2: float = ppos.distance_squared_to(opos)
		nd_o.visible = (od2 <= 4225.0)
		if nd_o.visible:
			nd_o.rotation.y += delta * 2.1
			if not in_veh and _outfit_cd <= 0.0 and od2 <= 2.1:
				_outfit_cd = 4.0
				var o_idx: int = int(od.get("outfit_idx", 0))
				GameState.screen_fade_requested.emit(0.26, Color.BLACK)
				pl.set_outfit_by_index(o_idx)
				if GameState.wanted_level > 0 and GameState.wanted_level <= 2:
					GameState.clear_wanted(false)
				AudioManager.play_sfx("pickup", -3.5, 1.06)
				var o_name: String = String(CharacterVisuals.TOMMY_OUTFITS[o_idx].get("name", "新服装")).split(" (")[0]
				GameState.show_help_message("已换上 %s。" % o_name, 3.0)

	for entry_s: Dictionary in _save_nodes:
		var sd: Dictionary = entry_s["data"] as Dictionary
		var nd_s: Node3D = entry_s["node"] as Node3D
		if String(sd.get("int", "")) != cur_int or GameState.active_mission_id != "":
			nd_s.visible = false
			continue
		var req_prop: String = String(sd.get("prop", ""))
		if req_prop != "" and not GameState.is_property_owned(req_prop):
			nd_s.visible = false
			continue
		var spos: Vector3 = sd["pos"] as Vector3
		var sd2: float = ppos.distance_squared_to(spos)
		nd_s.visible = (sd2 <= 4225.0)
		if nd_s.visible:
			nd_s.rotation.y += delta * 2.1
			if not in_veh and _save_cd <= 0.0 and sd2 <= 2.1:
				_save_cd = 6.0
				GameState.screen_fade_requested.emit(0.38, Color.BLACK)
				GameState.time_of_day += 6.0
				pl.hp = maxf(pl.hp, pl.max_hp)
				var stitle: String = String(sd.get("title", "安全屋"))
				GameState.save_game_to_slot(0, true, stitle)
				AudioManager.play_sfx("mission_pass", -4.2, 1.12)
				GameState.show_help_message("%s 休息并保存进度完成（时间推进 6 小时）。" % stitle, 3.6)


func _tick_counters(_delta: float, pl: PlayerController) -> void:
	var cur_int: String = GameState.active_interior_id
	var in_veh: bool = (pl.current_vehicle != null and is_instance_valid(pl.current_vehicle))
	var ppos: Vector3 = pl.global_position

	for entry: Dictionary in _counter_markers:
		var kind: String = String(entry["kind"])
		var d: Dictionary = entry["data"] as Dictionary
		var mi: MeshInstance3D = entry["mesh"] as MeshInstance3D
		if String(d.get("interior_id", "")) != cur_int:
			mi.visible = false
			continue
		var tpos: Vector3 = d["trigger_pos"] as Vector3
		var d2: float = ppos.distance_squared_to(tpos)
		mi.visible = (d2 <= 2025.0)
		if in_veh or pl.is_wasted or pl.is_busted or GameState.cutscene_active:
			continue
		if absf(ppos.y - tpos.y) > 2.2 or Vector2(ppos.x - tpos.x, ppos.z - tpos.z).length() > 1.35:
			continue
		if kind == "showcase" and _showcase_exit_cd <= 0.0:
			_open_showcase_mode(pl, d)
			return
		elif kind == "fast_food" and _fastfood_cd <= 0.0:
			_fastfood_cd = 2.4
			var price: int = int(d.get("price", 5))
			if pl.hp >= pl.max_hp - 0.5:
				GameState.show_help_message("您现在精力充沛，无需进食。", 2.2)
			elif GameState.cash < price:
				AudioManager.play_sfx("buzzer_deny", -5.0, 1.0)
				GameState.show_help_message("购买热食套餐需要 $%d。" % price, 2.5)
			elif GameState.spend_cash(price):
				pl.hp = pl.max_hp
				AudioManager.play_sfx("cash", -4.5, 1.06)
				AudioManager.play_sfx("pickup", -4.0, 1.12)
				GameState.show_help_message("享用 %s 招牌套餐（-$%d），生命值已补满。" % [String(d["name"]), price], 2.8)


func _open_showcase_mode(pl: PlayerController, store_d: Dictionary) -> void:
	var sid: String = String(store_d["id"])
	var cat: Array = PickupCatalog.STORE_CATALOGS.get(sid, []) as Array
	if cat.is_empty():
		return
	_showcase_active = true
	_showcase_store = store_d
	_showcase_catalog = cat
	_showcase_cursor = 0
	_showcase_input_cd = 0.18
	GameState.active_showcase_store_id = sid
	pl.velocity = Vector3.ZERO

	GameState.cutscene_cam_pos = store_d["cam_eye"] as Vector3
	GameState.cutscene_cam_look = store_d["cam_look"] as Vector3
	GameState.cutscene_cam_fov = 50.0
	GameState.cutscene_cam_roll = 0.0
	GameState.cutscene_cam_active = true
	_refresh_showcase_prop_and_prompt()


func _close_showcase_mode() -> void:
	_showcase_active = false
	_showcase_exit_cd = 1.8
	GameState.active_showcase_store_id = ""
	GameState.cutscene_cam_active = false
	if _showcase_prop_holder != null and is_instance_valid(_showcase_prop_holder):
		_showcase_prop_holder.queue_free()
	_showcase_prop_holder = null
	if GameState.player != null and is_instance_valid(GameState.player):
		var pl: PlayerController = GameState.player as PlayerController
		var tpos: Vector3 = _showcase_store.get("trigger_pos", pl.global_position) as Vector3
		var away: Vector3 = (pl.global_position - (_showcase_store.get("clerk_pos", tpos) as Vector3))
		away.y = 0.0
		if away.length_squared() < 0.01:
			away = Vector3.BACK
		pl.global_position = tpos + away.normalized() * 1.65


func _refresh_showcase_prop_and_prompt() -> void:
	if _showcase_prop_holder != null and is_instance_valid(_showcase_prop_holder):
		_showcase_prop_holder.queue_free()
	_showcase_prop_holder = Node3D.new()
	add_child(_showcase_prop_holder)

	var eye: Vector3 = _showcase_store["cam_eye"] as Vector3
	var look: Vector3 = _showcase_store["cam_look"] as Vector3
	var dir: Vector3 = (look - eye).normalized()
	_showcase_prop_holder.global_position = eye + dir * 1.55 + Vector3(0.0, -0.10, 0.0)

	var item: Dictionary = _showcase_catalog[_showcase_cursor] as Dictionary
	var item_id: String = String(item.get("id", "pistol"))
	var price: int = int(item.get("price", 100))
	var ammo: int = int(item.get("ammo", 1))

	var vis: Node3D = null
	if item_id == "armor":
		vis = WorldSpawner.build_pickup_prop_visual("bodyarmour.glb", Color(0.24, 1.0, 0.98), 1.15, -0.45, 0.0)
	elif GameState.spawner != null and GameState.spawner.has_method("_build_weapon_pickup_visual"):
		vis = GameState.spawner.call("_build_weapon_pickup_visual", item_id) as Node3D
	if vis == null:
		vis = WorldSpawner.build_pickup_prop_visual("briefcase.glb", Color(0.95, 0.85, 0.45), 1.0, -0.45, 0.0)
	_showcase_prop_holder.add_child(vis)

	var title_txt: String = "防弹背心" if item_id == "armor" else String(WeaponCatalog.get_by_id(item_id).get("short", item_id))
	var ammo_txt: String = "" if (item_id == "armor" or ammo <= 1) else (" · %d 发" % ammo)
	GameState.show_help_message(
		"%s — [%d/%d] %s%s  售价: $%d\n按 [A]/[D] 浏览展柜，按 [Enter] 或 [B] 购买，按 [Backspace] 或 [F] 离开柜台。" % [
			String(_showcase_store.get("name", "枪械展柜")),
			_showcase_cursor + 1,
			_showcase_catalog.size(),
			title_txt,
			ammo_txt,
			price,
		],
		8.0
	)


func _tick_showcase_mode(delta: float, pl: PlayerController) -> void:
	pl.velocity = Vector3.ZERO
	if _showcase_prop_holder != null and is_instance_valid(_showcase_prop_holder):
		_showcase_prop_holder.rotation.y += delta * 1.85

	if _showcase_input_cd > 0.0:
		return

	var left_pressed: bool = Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("ui_left")
	var right_pressed: bool = Input.is_action_just_pressed("move_right") or Input.is_action_just_pressed("ui_right")
	var buy_pressed: bool = (
		Input.is_action_just_pressed("shop_buy")
		or Input.is_action_just_pressed("ui_accept")
		or Input.is_action_just_pressed("jump")
	)
	var exit_pressed: bool = (
		Input.is_action_just_pressed("interact")
		or Input.is_action_just_pressed("ui_cancel")
		or Input.is_key_pressed(KEY_BACKSPACE)
	)

	if exit_pressed:
		AudioManager.play_sfx("ui_move", -6.0, 0.92)
		_close_showcase_mode()
		return
	if left_pressed:
		_showcase_cursor = posmod(_showcase_cursor - 1, _showcase_catalog.size())
		_showcase_input_cd = 0.14
		AudioManager.play_sfx("ui_move", -5.5, 1.05)
		_refresh_showcase_prop_and_prompt()
		return
	if right_pressed:
		_showcase_cursor = posmod(_showcase_cursor + 1, _showcase_catalog.size())
		_showcase_input_cd = 0.14
		AudioManager.play_sfx("ui_move", -5.5, 1.05)
		_refresh_showcase_prop_and_prompt()
		return
	if buy_pressed:
		_showcase_input_cd = 0.22
		var item: Dictionary = _showcase_catalog[_showcase_cursor] as Dictionary
		var item_id: String = String(item.get("id", "pistol"))
		var price: int = int(item.get("price", 100))
		var ammo: int = int(item.get("ammo", 1))
		if item_id == "armor" and pl.armor >= pl.max_armor - 0.5:
			AudioManager.play_sfx("buzzer_deny", -5.0, 1.0)
			GameState.show_help_message("您的防弹护甲已满。", 2.4)
			return
		if GameState.cash < price:
			AudioManager.play_sfx("buzzer_deny", -5.0, 1.0)
			GameState.show_help_message("您的现金不足（需要 $%d）。" % price, 2.4)
			return
		if GameState.spend_cash(price):
			if item_id == "armor":
				pl.armor = pl.max_armor
				AudioManager.play_sfx("reload", -3.8, 1.12)
			else:
				pl.try_collect_dropped_weapon(item_id, maxi(1, ammo), true)
				AudioManager.play_sfx("weapon_pickup", -3.5, 1.02)
			AudioManager.play_sfx("cash", -4.0, 1.06)
			_refresh_showcase_prop_and_prompt()


func _is_point_in_garage(pos: Vector3, g: Dictionary, pad: float = 0.0) -> bool:
	var c: Vector3 = g["center"] as Vector3
	var he: Vector3 = g["half_extents"] as Vector3
	return (
		absf(pos.x - c.x) <= he.x + pad
		and absf(pos.y - c.y) <= he.y + 1.8 + pad
		and absf(pos.z - c.z) <= he.z + pad
	)


func _tick_garages(_delta: float, pl: PlayerController) -> void:
	if GameState.active_interior_id != "":
		return
	var veh: VehicleActor = pl.current_vehicle
	var has_land_veh: bool = (veh != null and is_instance_valid(veh) and veh.domain == "land" and not veh.is_destroyed)

	for g: Dictionary in WorldGameplayCatalog.GARAGES:
		var gid: String = String(g["id"])
		var kind: String = String(g["kind"])
		var center: Vector3 = g["center"] as Vector3
		var armed: bool = bool(_garage_rearm.get(gid, true))

		# 已购置房产藏车库：靠近 52m 时自动生成已存车辆，驶入下车离开后持久化保存车型与车漆
		if kind == "storage":
			var prop_id: String = String(g.get("property_id", ""))
			var owned: bool = (prop_id == "vercetti_estate" and GameState.vercetti_estate_owned) or GameState.is_property_owned(prop_id)
			if not owned:
				continue
			var d_pl: float = pl.global_position.distance_to(center)
			if d_pl < 54.0 and GameState.stored_garage_vehicles.has(gid):
				var cur_v: VehicleActor = _garage_spawned_cars.get(gid, null) as VehicleActor
				if cur_v == null or not is_instance_valid(cur_v):
					var sv: Dictionary = GameState.stored_garage_vehicles[gid] as Dictionary
					if GameState.spawner != null and GameState.spawner.has_method("spawn_vehicle"):
						var col := Color.from_string(String(sv.get("color", "")), Color(0.92, 0.92, 0.95))
						var spawned: VehicleActor = GameState.spawner.call(
							"spawn_vehicle",
							String(sv.get("type", "infernus")),
							center + Vector3(0.0, -0.6, 0.0),
							float(sv.get("yaw", 0.0)),
							"PARKED",
							col,
							"garage_" + gid
						) as VehicleActor
						if spawned != null:
							spawned.repair_full()
							spawned.repair_all_tires()
							_garage_spawned_cars[gid] = spawned
			if not has_land_veh and d_pl > 7.5 and d_pl < 22.0:
				for v_raw: Variant in GameState.get_cached_vehicles():
					if not (v_raw is VehicleActor) or not is_instance_valid(v_raw):
						continue
					var cand := v_raw as VehicleActor
					if cand.driver_player == null and cand.domain == "land" and not cand.is_destroyed and _is_point_in_garage(cand.global_position, g, -0.2):
						cand.repair_full()
						cand.repair_all_tires()
						_garage_spawned_cars[gid] = cand
						var prev_sv: Dictionary = GameState.stored_garage_vehicles.get(gid, {}) as Dictionary
						var new_type: String = cand.vehicle_type
						var new_hex: String = cand.paint_color.to_html(false)
						if String(prev_sv.get("type", "")) != new_type or String(prev_sv.get("color", "")) != new_hex:
							GameState.stored_garage_vehicles[gid] = {
								"type": new_type,
								"color": new_hex,
								"yaw": cand.rotation.y,
							}
							GameState.show_help_message("%s 已存入并自动修复您的载具。" % String(g["name"]), 2.8)
						break
			continue

		if not has_land_veh:
			if pl.global_position.distance_to(center) > 10.5:
				_garage_rearm[gid] = true
			continue

		var inside: bool = _is_point_in_garage(veh.global_position, g)
		if not inside:
			if not _is_point_in_garage(veh.global_position, g, 3.8):
				_garage_rearm[gid] = true
			continue
		if not armed:
			continue

		if kind == "pay_n_spray":
			if not PayNSprayGarage.is_vehicle_eligible(veh):
				_garage_rearm[gid] = false
				AudioManager.play_sfx("buzzer_deny", -4.5, 1.0)
				GameState.show_help_message("哇哦！这烫手山芋我可不碰！", 3.2)
				continue
			if absf(veh.current_speed) > 13.5:
				continue
			if GameState.cash < 100:
				_garage_rearm[gid] = false
				AudioManager.play_sfx("buzzer_deny", -4.5, 1.0)
				GameState.show_help_message("喷漆翻新与钣金修复需要 $100。", 3.2)
				continue
			if GameState.spend_cash(100):
				_garage_rearm[gid] = false
				_start_respray_sequence(veh)
				return

		elif kind == "bomb_shop":
			if absf(veh.current_speed) > 12.0:
				continue
			_garage_rearm[gid] = false
			if bool(veh.get_meta("car_bomb_armed", false)):
				GameState.show_help_message("该载具已装载车载炸弹。", 2.8)
				continue
			if GameState.cash < 500:
				AudioManager.play_sfx("buzzer_deny", -4.5, 1.0)
				GameState.show_help_message("安装车载遥控炸弹需要 $500。", 3.2)
				continue
			if GameState.spend_cash(500):
				veh.set_meta("car_bomb_armed", true)
				pl.try_collect_dropped_weapon("detonator", 1, true)
				AudioManager.play_sfx("reload", -3.5, 0.92)
				AudioManager.play_sfx("cash", -4.0, 1.05)
				GameState.show_help_message("车载炸弹已安装（-$500），下车后使用遥控引爆器即可起爆。", 4.2)

		elif kind == "import_export":
			if not GameState.is_property_owned("sunshine_autos"):
				_garage_rearm[gid] = false
				GameState.show_help_message("需先购置阳光车行资产方可交付求购清单车辆。", 3.2)
				continue
			if absf(veh.current_speed) > 10.0:
				continue
			var list_idx: int = clampi(GameState.sunshine_import_delivered.size() / 6, 0, SUNSHINE_IMPORT_LISTS.size() - 1)
			var cur_list: Array = SUNSHINE_IMPORT_LISTS[list_idx]
			var vtype: String = veh.vehicle_type
			var key_deliv: String = "%d:%s" % [list_idx, vtype]
			if not cur_list.has(vtype) or GameState.sunshine_import_delivered.has(key_deliv):
				_garage_rearm[gid] = false
				var needed: PackedStringArray = PackedStringArray()
				for req_v: Variant in cur_list:
					var rk: String = "%d:%s" % [list_idx, String(req_v)]
					if not GameState.sunshine_import_delivered.has(rk):
						needed.append(String(VehicleCatalog.VEHICLES.get(String(req_v), {}).get("name", String(req_v))).split(" ")[0])
				GameState.show_help_message("当前第 %d 份求购清单尚需：%s。" % [list_idx + 1, "、".join(needed)], 4.2)
				continue
			_garage_rearm[gid] = false
			GameState.sunshine_import_delivered.append(key_deliv)
			if pl.has_method("_exit_vehicle"):
				pl.call("_exit_vehicle")
			veh.queue_free()
			GameState.add_cash(1500, "阳光车行求购交付")
			AudioManager.play_sfx("mission_pass", -3.2, 1.08)
			if (GameState.sunshine_import_delivered.size() % 6) == 0:
				var completed_lists: int = clampi(GameState.sunshine_import_delivered.size() / 6, 1, 4)
				var daily_tiers: Array[int] = [1500, 4000, 6500, 9000]
				var sun_p: Dictionary = GameState.get_property_by_id("sunshine_autos")
				if not sun_p.is_empty():
					sun_p["daily_income"] = daily_tiers[completed_lists - 1]
					sun_p["max_income"] = daily_tiers[completed_lists - 1]
				GameState.add_cash(20000, "完成阳光车行求购清单")
				if not GameState.completed_assets.has("sunshine_autos"):
					GameState.complete_property_asset("sunshine_autos")
				else:
					GameState.show_banner("求购清单达成！", "阳光车行每日分红提升至 $%d" % daily_tiers[completed_lists - 1], Color(0.98, 0.78, 0.24))
				var prize_types: Array[String] = ["deluxo", "sabre_turbo", "sandking", "hotring_racer"]
				var prize_t: String = prize_types[completed_lists - 1]
				if not VehicleCatalog.VEHICLES.has(prize_t):
					prize_t = "cheetah"
				if GameState.spawner != null and GameState.spawner.has_method("spawn_vehicle"):
					GameState.spawner.call("spawn_vehicle", prize_t, Vector3(-1016.5, 6.9, 868.5), 0.0, "PARKED", Color(0.96, 0.22, 0.28), "sunshine_prize")
			else:
				GameState.show_help_message("求购车辆交付成功（+$1,500）！本轮进度：%d / 6。" % (GameState.sunshine_import_delivered.size() % 6), 4.0)


func _start_respray_sequence(veh: VehicleActor) -> void:
	_respray_target_veh = veh
	_respray_busy_timer = 1.55
	GameState.pay_n_spray_busy = true
	veh.current_speed = 0.0
	veh.velocity = Vector3.ZERO
	GameState.screen_fade_requested.emit(0.42, Color(0.08, 0.10, 0.12))
	AudioManager.play_sfx("spray_paint" if AudioManager.has_method("has_sfx") else "reload", -3.5, 0.95)


func _tick_respray_sequence(delta: float) -> void:
	_respray_busy_timer -= delta
	if _respray_target_veh != null and is_instance_valid(_respray_target_veh):
		_respray_target_veh.current_speed = 0.0
		_respray_target_veh.velocity = Vector3.ZERO
	if _respray_busy_timer > 0.0:
		return
	GameState.pay_n_spray_busy = false
	if _respray_target_veh != null and is_instance_valid(_respray_target_veh):
		_respray_target_veh.repair_full()
		_respray_target_veh.repair_all_tires()
		var palette: Array[Color] = [
			Color(0.08, 0.78, 0.86), Color(0.96, 0.18, 0.24), Color(0.98, 0.76, 0.16),
			Color(0.95, 0.96, 0.98), Color(0.18, 0.42, 0.92), Color(0.96, 0.28, 0.66),
			Color(0.18, 0.82, 0.44), Color(0.14, 0.15, 0.18),
		]
		var chosen: Color = palette[randi() % palette.size()]
		if chosen.is_equal_approx(_respray_target_veh.paint_color):
			chosen = palette[(randi() + 1) % palette.size()]
		_respray_target_veh.paint_color = chosen
		if _respray_target_veh.body_paint_mat != null:
			_respray_target_veh.body_paint_mat.albedo_color = chosen
		GameState.time_of_day += 1.0
		var had_wanted: bool = (GameState.wanted_level > 0)
		if had_wanted:
			GameState.clear_wanted(false)
			GameState.show_help_message("新引擎与新漆面！警方再也认不出你了！", 3.6)
		else:
			GameState.show_help_message("新引擎与新漆面！载具已完全修复。", 3.2)
		AudioManager.play_sfx("cash", -3.8, 1.06)
	_respray_target_veh = null


func on_player_aim_check(player_pos: Vector3, cam_origin: Vector3, cam_fwd: Vector3) -> void:
	var cur_int: String = GameState.active_interior_id
	var fwd_n: Vector3 = cam_fwd.normalized()
	for r: Dictionary in WorldGameplayCatalog.ROBBABLE_STORES:
		if String(r["interior_id"]) != cur_int:
			continue
		var rid: String = String(r["id"])
		var st: Dictionary = _robbery_states.get(rid, {}) as Dictionary
		if float(st.get("cooldown", 0.0)) > 0.0 or bool(st.get("active", false)):
			continue
		var clerk: NpcActor = _store_clerks.get("rob_" + rid, null) as NpcActor
		if clerk == null or not is_instance_valid(clerk) or clerk.is_dead:
			continue
		if player_pos.distance_to(clerk.global_position) > 11.0:
			continue
		var to_ck: Vector3 = (clerk.global_position + Vector3(0.0, 1.25, 0.0)) - cam_origin
		if to_ck.length_squared() < 0.04:
			continue
		if fwd_n.dot(to_ck.normalized()) >= 0.87:
			clerk.ai_state = "clerk_hands_up"
			_robbery_states[rid] = {
				"active": true,
				"elapsed": 0.0,
				"bundles": 0,
				"cooldown": 0.0,
				"data": r,
			}
			GameState.show_help_message("持续用枪瞄准店员迫使其交出全部收银现金！", 3.2)
			break


func on_player_gunshot_near(shot_pos: Vector3) -> void:
	for rid: Variant in _robbery_states.keys():
		var st: Dictionary = _robbery_states[rid] as Dictionary
		if not bool(st.get("active", false)):
			continue
		var r: Dictionary = st["data"] as Dictionary
		var cpos: Vector3 = r["clerk_pos"] as Vector3
		if shot_pos.distance_to(cpos) < 15.0:
			GameState.ensure_min_wanted_stars(2, 75.0, "商铺开火报警", cpos, true)


func _tick_robberies(delta: float, pl: PlayerController) -> void:
	var aiming_gun: bool = (pl.is_reticle_visible() and pl.weapon_index > 0)
	for rid_v: Variant in _robbery_states.keys():
		var rid: String = String(rid_v)
		var st: Dictionary = _robbery_states[rid] as Dictionary
		var cd: float = float(st.get("cooldown", 0.0))
		if cd > 0.0:
			st["cooldown"] = maxf(0.0, cd - delta)
			_robbery_states[rid] = st
			continue
		if not bool(st.get("active", false)):
			continue
		var r: Dictionary = st["data"] as Dictionary
		var cpos: Vector3 = r["clerk_pos"] as Vector3
		var clerk: NpcActor = _store_clerks.get("rob_" + rid, null) as NpcActor

		if clerk == null or not is_instance_valid(clerk) or clerk.is_dead:
			st["active"] = false
			st["cooldown"] = 90.0
			_robbery_states[rid] = st
			GameState.ensure_min_wanted_stars(2, 85.0, "枪杀商铺店员", cpos, true)
			continue

		if pl.global_position.distance_to(cpos) > 13.5 or String(r["interior_id"]) != GameState.active_interior_id:
			st["active"] = false
			st["cooldown"] = 35.0
			clerk.ai_state = "clerk_idle"
			_robbery_states[rid] = st
			if int(st.get("bundles", 0)) > 0:
				GameState.ensure_min_wanted_stars(2, 75.0, "商铺店员拉响警报", cpos, true)
			continue

		clerk.ai_state = "clerk_hands_up"
		var rate: float = 1.0 if aiming_gun else 0.28
		var el: float = float(st.get("elapsed", 0.0)) + delta * rate
		st["elapsed"] = el
		var bundles: int = int(st.get("bundles", 0))
		var thresholds: Array[float] = [2.2, 5.0, 7.8, 10.6]
		if bundles < thresholds.size() and el >= thresholds[bundles]:
			bundles += 1
			st["bundles"] = bundles
			var to_pl: Vector3 = (pl.global_position - cpos)
			to_pl.y = 0.0
			if to_pl.length_squared() < 0.01:
				to_pl = Vector3.FORWARD
			var drop_pos: Vector3 = cpos + to_pl.normalized() * 1.15 + Vector3(randf_range(-0.25, 0.25), 0.25, randf_range(-0.25, 0.25))
			if GameState.spawner != null and GameState.spawner.has_method("spawn_loot_drop"):
				GameState.spawner.call("spawn_loot_drop", drop_pos, 250, false)
			else:
				GameState.add_cash(250, "商铺收银捆钞")
			AudioManager.play_sfx_3d("cash", drop_pos, -4.5, 1.0 + float(bundles) * 0.05, 28.0)

			if bundles == 1:
				GameState.register_store_robbed(rid)
				GameState.ensure_min_wanted_stars(1, 50.0, "持枪打劫 " + String(r["name"]), cpos, false)
			elif bundles == 2:
				GameState.ensure_min_wanted_stars(2, 85.0, String(r["name"]) + " 触发联网警报", cpos, true)
			elif bundles >= 4:
				GameState.ensure_min_wanted_stars(3, 120.0, String(r["name"]) + " 重度劫案", cpos, true)
				st["active"] = false
				st["cooldown"] = 90.0
				GameState.show_help_message("收银机已被搬空！（已突袭 %d / %d 家商铺）" % [GameState.robbed_store_ids.size(), GameState.ROBBABLE_STORES_TOTAL], 3.8)
		_robbery_states[rid] = st


func _stream_clerks_and_props(pl: PlayerController) -> void:
	var ppos: Vector3 = pl.global_position
	var cur_int: String = GameState.active_interior_id

	# 1. 按距离与当前室内区域流式生成/回收店员 (clerk.glb)
	if GameState.spawner != null and GameState.spawner.has_method("spawn_npc"):
		var clerk_specs: Array[Dictionary] = []
		for r: Dictionary in WorldGameplayCatalog.ROBBABLE_STORES:
			clerk_specs.append({"key": "rob_" + String(r["id"]), "int": String(r["interior_id"]), "pos": r["clerk_pos"], "yaw": float(r["clerk_yaw_deg"])})
		for s: Dictionary in WorldGameplayCatalog.WEAPON_SHOWCASE_STORES:
			# 3 家五金店已包含在 ROBBABLE_STORES 中，避免重复生成同位置店员
			if String(s["kind"]) == "hardware":
				continue
			clerk_specs.append({"key": "ammu_" + String(s["id"]), "int": String(s["interior_id"]), "pos": s["clerk_pos"], "yaw": float(s["clerk_yaw_deg"])})
		for f: Dictionary in WorldGameplayCatalog.FAST_FOOD_COUNTERS:
			clerk_specs.append({"key": "food_" + String(f["id"]), "int": String(f["interior_id"]), "pos": f["clerk_pos"], "yaw": 0.0})

		for sp: Dictionary in clerk_specs:
			var ckey: String = String(sp["key"])
			var cpos: Vector3 = sp["pos"] as Vector3
			var match_int: bool = (String(sp["int"]) == cur_int)
			var near: bool = match_int and (ppos.distance_squared_to(cpos) <= 2304.0)
			var existing: NpcActor = _store_clerks.get(ckey, null) as NpcActor
			if near:
				if existing == null or not is_instance_valid(existing):
					var npc: NpcActor = GameState.spawner.call("spawn_npc", "clerk", cpos, ckey, ckey.hash()) as NpcActor
					if npc != null:
						if npc.visuals != null:
							npc.visuals.rotation.y = deg_to_rad(float(sp["yaw"]))
						_store_clerks[ckey] = npc
			else:
				if existing != null and is_instance_valid(existing):
					existing.queue_free()
				_store_clerks.erase(ckey)

	# 2. 室外街头可撞毁道具 (消防栓/路灯/计时器/长椅/垃圾桶/油桶) 3x3 空间网格流式挂载
	if _prop_cells_data.is_empty():
		return
	if cur_int != "":
		for k_old: Variant in _active_prop_cells.keys():
			var n_old: Node3D = _active_prop_cells[k_old] as Node3D
			if n_old != null and is_instance_valid(n_old):
				n_old.queue_free()
		_active_prop_cells.clear()
		return

	var cx: int = int(floor(ppos.x / _prop_cell_size))
	var cz: int = int(floor(ppos.z / _prop_cell_size))
	var wanted_cells: Dictionary = {}
	for dx: int in range(-1, 2):
		for dz: int in range(-1, 2):
			var ck: String = "%d,%d" % [cx + dx, cz + dz]
			wanted_cells[ck] = true
			if not _active_prop_cells.has(ck) and _prop_cells_data.has(ck):
				var bucket := Node3D.new()
				bucket.name = "PropCell_" + ck
				add_child(bucket)
				var items: Array = _prop_cells_data[ck] as Array
				for idx_p: int in range(items.size()):
					var pkey: String = "%s:%d" % [ck, idx_p]
					if _broken_prop_keys.has(pkey):
						continue
					var row: Array = items[idx_p] as Array
					if row.size() < 6:
						continue
					var bp: Node3D = BreakablePropScript.new()
					bp.position = Vector3(float(row[1]), float(row[2]), float(row[3]))
					bucket.add_child(bp)
					if bp.has_method("setup_prop"):
						bp.call("setup_prop", String(row[0]), float(row[4]), String(row[5]))
				_active_prop_cells[ck] = bucket

	for existing_ck: Variant in _active_prop_cells.keys().duplicate():
		var e_str: String = String(existing_ck)
		if not wanted_cells.has(e_str):
			var old_b: Node3D = _active_prop_cells[e_str] as Node3D
			if old_b != null and is_instance_valid(old_b):
				for ch: Node in old_b.get_children():
					if ch is BreakableProp and (ch as BreakableProp).is_broken:
						# 正在飞散的特技碎片交由自身生命周期销毁，保留已碎标记
						pass
				old_b.queue_free()
			_active_prop_cells.erase(e_str)

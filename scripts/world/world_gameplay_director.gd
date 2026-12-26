extends Node3D
class_name WorldGameplayDirector
## 全城步入式室内门户、喷漆/改装/藏车库、枪械五金展柜镜头、15 家可劫商铺、快餐恢复台与街头动态可撞毁物件调度器

const BREAKABLE_PROPS_PATH: String = "res://scripts/data/vc_breakable_props.json"
const SCM_DYNAMIC_OBJS_PATH: String = "res://scripts/data/vc_scm_dynamic_objects.json"
const BreakablePropScript = preload("res://scripts/world/breakable_prop.gd")

const SUNSHINE_IMPORT_LISTS: Array[Array] = [
	["landstalker", "idaho", "esperanto", "stallion", "rancher", "blista_compact"],
	["sabre", "virgo", "sentinel", "stretch", "washington", "admiral"],
	["cheetah", "infernus", "banshee", "phoenix", "comet", "stinger"],
	["voodoo", "cuban_hermes", "caddy", "baggage", "mr_whoopee", "pizza_boy"],
]

const OUTFIT_PICKUPS: Array[Dictionary] = [
	{"pos": Vector3(-1200.3, 4.9, 322.9), "int": "", "outfit_idx": 11, "req_mission": ""},
	{"pos": Vector3(226.4, 14.1, 1265.6), "int": "int_hotel", "outfit_idx": 0, "req_mission": "the_party"},
	{"pos": Vector3(97.5, 4.4, 1133.6), "int": "", "outfit_idx": 1, "req_mission": "the_party"},
	{"pos": Vector3(364.2, 13.0, -1086.1), "int": "int_mall", "outfit_idx": 2, "req_mission": "riot"},
	{"pos": Vector3(106.5, 15.7, -253.0), "int": "", "outfit_idx": 3, "req_mission": "four_iron"},
	{"pos": Vector3(-1025.2, 4.8, 429.2), "int": "", "outfit_idx": 4, "req_mission": "two_bit_hit"},
	{"pos": Vector3(405.7, 6.3, 485.6), "int": "int_polhq", "outfit_idx": 5, "req_mission": "cop_land"},
	{"pos": Vector3(465.3, 9.7, 57.4), "int": "int_club", "outfit_idx": 8, "req_mission": "the_job"},
	{"pos": Vector3(414.3, 19.4, -1042.0), "int": "int_mall", "outfit_idx": 9, "req_mission": "treacherous_swine"},
	{"pos": Vector3(158.3, 4.6, 1275.9), "int": "", "outfit_idx": 6, "req_prop": "pole_position"},
	{"pos": Vector3(-917.4, 5.0, -885.1), "int": "", "outfit_idx": 7, "req_mission": "supply_and_demand"},
	{"pos": Vector3(-384.5, 19.3, 591.9), "int": "int_mansion", "outfit_idx": 0, "req_prop": "vercetti_estate"},
	{"pos": Vector3(-820.2, 60.4, -1364.1), "int": "", "outfit_idx": 0, "req_prop": "hyman_condo"},
	{"pos": Vector3(-382.6, 19.3, 585.9), "int": "int_mansion", "outfit_idx": 10, "req_100": true},
]

const SAVE_CASSETTE_PICKUPS: Array[Dictionary] = [
	{"pos": Vector3(219.3, 5.5, 1273.5), "int": "int_hotel", "prop": "", "title": "海景酒店大堂"},
	{"pos": Vector3(-378.3, 19.8, 597.2), "int": "int_mansion", "prop": "vercetti_estate", "title": "海星岛庄园书房"},
	{"pos": Vector3(499.5, 5.4, 66.9), "int": "int_club", "prop": "malibu_club", "title": "马里布俱乐部"},
	{"pos": Vector3(91.6, 3.55, 1465.4), "int": "int_stripclb", "prop": "pole_position", "title": "极点俱乐部办公室"},
	{"pos": Vector3(-1033.8, 7.0, 846.9), "int": "", "prop": "sunshine_autos", "title": "阳光车行展厅"},
	{"pos": Vector3(-998.6, 4.45, -192.6), "int": "int_kaufman", "prop": "kaufman_cabs", "title": "考夫曼出租车调度室"},
	{"pos": Vector3(-664.1, 7.8, 1476.3), "int": "", "prop": "boatyard", "title": "罪恶港船厂"},
	{"pos": Vector3(-878.5, 5.2, 575.1), "int": "", "prop": "cherry_popper", "title": "樱桃波普雪糕厂"},
	{"pos": Vector3(-1066.4, 5.08, 277.5), "int": "int_printworks", "prop": "print_works", "title": "小海地印钞厂办公室"},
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
const SECURITY_METAL_DETECTORS: Array[Dictionary] = [
	{"id": "golf_club_gate", "pos": Vector3(93.64, 14.75, -267.25), "return_pos": Vector3(99.2, 14.75, -267.25), "allow_golf": true},
	{"id": "airport_lower_w", "pos": Vector3(-1463.97, 7.82, 832.46), "return_pos": Vector3(-1461.2, 7.82, 826.8), "allow_golf": false},
	{"id": "airport_lower_e", "pos": Vector3(-1406.54, 7.82, 831.30), "return_pos": Vector3(-1408.8, 7.82, 825.8), "allow_golf": false},
	{"id": "airport_upper_e", "pos": Vector3(-1358.83, 15.22, 933.88), "return_pos": Vector3(-1358.8, 15.22, 928.2), "allow_golf": false},
	{"id": "airport_upper_w", "pos": Vector3(-1512.91, 15.22, 933.79), "return_pos": Vector3(-1512.9, 15.22, 928.2), "allow_golf": false},
]

var _security_gate_cd: float = 0.0
var _mansion_bodyguard_markers: Array[MeshInstance3D] = []
var _hired_bodyguards: Array[NpcActor] = []
var _bodyguard_hire_cd: float = 0.0
var _portal_cd: float = 0.0
var _stored_weapons_snapshot: Array[Dictionary] = []

var _garage_rearm: Dictionary = {}
var _garage_spawned_cars: Dictionary = {} # garage_id -> Array[VehicleActor]
var _garage_door_bindings: Dictionary = {} # garage_id -> Array[Dictionary]
var _garage_door_open_state: Dictionary = {} # garage_id -> bool
var _respray_busy_timer: float = 0.0
var _respray_target_veh: VehicleActor = null
var _respray_target_gid: String = ""
var _respray_was_free: bool = false

var _bridge_barrier_root: Node3D = null
var _bridge_closed_nodes: Array[Node3D] = []
var _bridge_open_nodes: Array[Node3D] = []
var _last_bridges_open: int = -1
var _bridge_warn_cd: float = 0.0

var _sunshine_board_nodes: Array[Node3D] = []
var _sunshine_strike_nodes: Array[Node3D] = []
var _sunshine_prize_cars: Dictionary = {} # idx -> VehicleActor
var _last_sunshine_sig: String = ""

var _stadium_billboards: Array[Node3D] = []
var _last_stadium_day_mod: int = -1
var _film_gate_pairs: Array[Dictionary] = []
var _jetty_gate_pair: Dictionary = {}
var _stadium_door_nodes: Array[Node3D] = []
var _trophy_root: Node3D = null
var _hotel_trophy_nodes: Array[Dictionary] = []
var _mansion_trophy_nodes: Array[Dictionary] = []
var _last_trophy_sig: String = ""

var _showcase_active: bool = false
var _showcase_store: Dictionary = {}
var _showcase_catalog: Array = []
var _showcase_cursor: int = 0
var _showcase_prop_holder: Node3D = null
var _showcase_exit_cd: float = 0.0
var _showcase_input_cd: float = 0.0

var _store_clerks: Dictionary = {} # key -> NpcActor
var _robbery_states: Dictionary = {} # rob_id -> Dictionary
var _last_aim_origin: Vector3 = Vector3.ZERO
var _last_aim_fwd: Vector3 = Vector3.FORWARD
var _last_aim_msec: int = -99999
var _fastfood_cd: float = 0.0
var _vip_booth_timer: float = 0.0
var _vip_booth_active: bool = false
var _vip_booth_tier: int = 1
var _vip_booth_dancer: NpcActor = null
var _vip_warn_cd: float = 0.0
var _polhq_warn_cd: float = 0.0
var _bank_alarm_triggered: bool = false
var _bank_cash_cooldown: float = 0.0
var _bank_cash_nodes: Array[Node3D] = []
var _portal_deny_cd: float = 0.0
var _stadium_portal_node: MeshInstance3D = null

var _prop_cells_data: Dictionary = {}
var _prop_interiors_data: Dictionary = {}
var _beachballs_data: Array = []
var _spawned_beachballs: Array[Node3D] = []
var _prop_cell_size: float = 80.0
var _active_prop_cells: Dictionary = {} # "cx,cz" -> Node3D
var _active_prop_int_id: String = ""
var _active_prop_int_root: Node3D = null
var _broken_prop_keys: Dictionary = {}
var _stream_tick: float = 0.45
var _scm_dyn_root: Node3D = null
var _scm_shop_wall_nodes: Array[Dictionary] = []
var _scm_door_entries: Array[Dictionary] = []
var _last_scm_dyn_sig: String = ""
var _mission_garage_overrides: Dictionary = {} # gid -> int (-1 auto, 0 closed, 1 open)
var _bomb_shop_busy_timer: float = 0.0
var _bomb_shop_target_veh: VehicleActor = null
var _bomb_shop_target_gid: String = ""

var _corona_mat_gold: Material = null
var _corona_mat_pink: Material = null
var _corona_mesh: CylinderMesh = null


func setup(world_node: Node3D) -> void:
	_world = world_node


func reset_runtime_world_state() -> void:
	_broken_prop_keys.clear()
	_mission_garage_overrides.clear()
	_bomb_shop_busy_timer = 0.0
	_bomb_shop_target_veh = null
	_bomb_shop_target_gid = ""
	for k_cell: Variant in _active_prop_cells.keys():
		var cell_n: Node3D = _active_prop_cells[k_cell] as Node3D
		if cell_n != null and is_instance_valid(cell_n):
			cell_n.queue_free()
	_active_prop_cells.clear()
	if _active_prop_int_root != null and is_instance_valid(_active_prop_int_root):
		_active_prop_int_root.queue_free()
	_active_prop_int_root = null
	_active_prop_int_id = ""
	_last_scm_dyn_sig = ""
	_spawn_exact_ipl_beachballs()
	for k_prz: Variant in _sunshine_prize_cars.keys():
		var prz_v: VehicleActor = _sunshine_prize_cars[k_prz] as VehicleActor
		if prz_v != null and is_instance_valid(prz_v):
			prz_v.queue_free()
	_sunshine_prize_cars.clear()
	for k_gar: Variant in _garage_spawned_cars.keys():
		var arr_g: Array = _garage_spawned_cars[k_gar] as Array
		for gv_item: Variant in arr_g:
			if gv_item is VehicleActor and is_instance_valid(gv_item):
				(gv_item as VehicleActor).queue_free()
	_garage_spawned_cars.clear()
	_robbery_states.clear()
	_garage_rearm.clear()
	_bank_alarm_triggered = false
	_bank_cash_cooldown = 0.0
	for bcn: Node3D in _bank_cash_nodes:
		if bcn != null and is_instance_valid(bcn):
			bcn.queue_free()
	_bank_cash_nodes.clear()
	_last_sunshine_sig = ""
	_last_trophy_sig = ""


func _ready() -> void:
	name = "WorldGameplayDirector"
	if not GameState.interior_buildings.has(self):
		GameState.interior_buildings.append(self)
	_init_shared_marker_materials()
	_build_portal_and_counter_markers()
	_setup_world_dynamic_props()
	_setup_scm_dynamic_objects()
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

	_corona_mat_gold = VCAssetLoader.create_soft_corona_material(Color(1.0, 0.82, 0.22, 0.56), 0.675)
	_corona_mat_pink = VCAssetLoader.create_soft_corona_material(Color(1.0, 0.30, 0.74, 0.62), 0.675)


func _build_portal_and_counter_markers() -> void:
	var markers_root := Node3D.new()
	markers_root.name = "WorldCoronaMarkers"
	add_child(markers_root)

	for p: Dictionary in WorldGameplayCatalog.INTERIOR_PORTALS:
		var mi_p: MeshInstance3D = null
		if bool(p.get("show_corona", false)):
			mi_p = MeshInstance3D.new()
			mi_p.mesh = _corona_mesh
			mi_p.material_override = _corona_mat_pink
			mi_p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi_p.position = (p["trigger"] as Vector3) + Vector3(0.0, 0.35, 0.0)
			mi_p.visible = false
			markers_root.add_child(mi_p)
		_portal_markers.append({"data": p, "mesh": mi_p})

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
		_prop_interiors_data = d.get("interiors", {}) as Dictionary
		_beachballs_data = d.get("beachballs", []) as Array
	_spawn_exact_ipl_beachballs()


func _spawn_exact_ipl_beachballs() -> void:
	for bb_old: Node3D in _spawned_beachballs:
		if bb_old != null and is_instance_valid(bb_old):
			bb_old.queue_free()
	_spawned_beachballs.clear()
	for bb_raw: Variant in _beachballs_data:
		if not (bb_raw is Dictionary):
			continue
		var pa: Array = (bb_raw as Dictionary).get("p", []) as Array
		if pa.size() < 3:
			continue
		var ball := WorldSpawner.BeachBallProp.new()
		ball.position = Vector3(float(pa[0]), float(pa[1]) + 0.42, float(pa[2]))
		add_child(ball)
		_spawned_beachballs.append(ball)


func _on_breakable_prop_shattered(prop: BreakableProp) -> void:
	if prop != null and prop.prop_cell_key != "":
		_broken_prop_keys[prop.prop_cell_key] = true


func is_breakable_prop_shattered(pkey: String) -> bool:
	return _broken_prop_keys.has(pkey)


func set_mission_garage_override(gid: String, force_open: int) -> void:
	if force_open < 0:
		_mission_garage_overrides.erase(gid)
	else:
		_mission_garage_overrides[gid] = force_open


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
	if _bodyguard_hire_cd > 0.0:
		_bodyguard_hire_cd = maxf(0.0, _bodyguard_hire_cd - delta)
	if _security_gate_cd > 0.0:
		_security_gate_cd = maxf(0.0, _security_gate_cd - delta)
	if _polhq_warn_cd > 0.0:
		_polhq_warn_cd = maxf(0.0, _polhq_warn_cd - delta)
	if _vip_warn_cd > 0.0:
		_vip_warn_cd = maxf(0.0, _vip_warn_cd - delta)
	if _portal_deny_cd > 0.0:
		_portal_deny_cd = maxf(0.0, _portal_deny_cd - delta)
	if _bank_cash_cooldown > 0.0 and GameState.active_interior_id != "int_bank":
		_bank_cash_cooldown = maxf(0.0, _bank_cash_cooldown - delta)

	_tick_world_dynamic_props(delta, pl)
	_tick_garage_doors(delta, pl)

	if _respray_busy_timer > 0.0:
		_tick_respray_sequence(delta)
		return
	if _bomb_shop_busy_timer > 0.0:
		_tick_bomb_shop_sequence(delta, pl)
		return

	if _showcase_active:
		_tick_showcase_mode(delta, pl)
		return

	_tick_portals_and_special_interiors(delta, pl)
	_tick_mall_escalators(delta, pl)
	_tick_counters(delta, pl)
	_tick_mansion_hundred_percent_bodyguards(delta, pl)
	_tick_security_metal_detectors(pl)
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
		var mi_portal: MeshInstance3D = item.get("mesh", null) as MeshInstance3D
		if String(pd["from_int"]) != cur_int:
			if mi_portal != null:
				mi_portal.visible = false
			continue
		var trig: Vector3 = pd["trigger"] as Vector3
		var d2: float = ppos.distance_squared_to(trig)
		var req_prop_p: String = String(pd.get("req_property", ""))
		var prop_ok_p: bool = (req_prop_p == "" or GameState.is_property_owned(req_prop_p))
		if mi_portal != null:
			mi_portal.visible = (d2 <= 3025.0 and prop_ok_p and not (cur_int == "" and _is_blocked_by_active_mission_corona(trig)))
			if mi_portal.visible:
				mi_portal.scale = Vector3(pulse, 1.0, pulse)
		if d2 > 3025.0:
			continue
		var bike_allowed: bool = (
			bool(pd.get("allow_bike", false))
			and in_veh
			and pl.current_vehicle.is_motorcycle()
			and not pl.current_vehicle.is_destroyed
		)
		if (not in_veh or bike_allowed) and _portal_cd <= 0.0 and not pl.is_wasted and not pl.is_busted and not GameState.cutscene_active:
			var rad: float = float(pd.get("radius", 1.8))
			if bike_allowed:
				rad = maxf(rad, 2.8)
			if absf(ppos.y - trig.y) <= 2.6 and Vector2(ppos.x - trig.x, ppos.z - trig.z).length() <= rad:
				if cur_int == "" and _is_blocked_by_active_mission_corona(trig):
					continue
				if not prop_ok_p:
					if _portal_deny_cd <= 0.0:
						_portal_deny_cd = 3.2
						GameState.show_help_message("需先购置该处公寓资产方可使用私人天台升降梯。", 3.0)
					continue
				_execute_portal_transition(pl, pd)
				return

	# 海曼纪念体育馆 20:00..24:00 夜间竞技场门户
	if _stadium_portal_node != null:
		var night_open: bool = (cur_int == "" and GameState.clock_hours >= 20 and GameState.clock_hours < 24)
		var st_pos: Vector3 = _stadium_portal_node.position
		var sd2: float = ppos.distance_squared_to(st_pos)
		_stadium_portal_node.visible = (night_open and sd2 <= 4225.0)
		if _stadium_portal_node.visible:
			_stadium_portal_node.scale = Vector3(pulse, 1.0, pulse)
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

	# 大腐败银行自由漫游二楼与金库禁区（非银行劫案期间上楼触发 4 星警报并刷新金库/办公室现金捆）
	var active_mid_now: String = GameState.active_mission_id
	if cur_int == "int_bank" and active_mid_now != "the_job":
		if _bank_cash_nodes.is_empty() and _bank_cash_cooldown <= 0.0:
			for bpos: Vector3 in WorldGameplayCatalog.BANK_UPSTAIRS_CASH_POSITIONS:
				var cash_n: Node3D = WorldSpawner.build_pickup_prop_visual("money.glb", Color(0.32, 0.96, 0.44), 1.0, 0.0, 0.0)
				if cash_n != null:
					add_child(cash_n)
					cash_n.global_position = bpos + Vector3(0.0, 0.25, 0.0)
					_bank_cash_nodes.append(cash_n)
		for bi: int in range(_bank_cash_nodes.size() - 1, -1, -1):
			var bnode: Node3D = _bank_cash_nodes[bi]
			if bnode == null or not is_instance_valid(bnode):
				_bank_cash_nodes.remove_at(bi)
				continue
			bnode.rotation.y += delta * 2.1
			if ppos.distance_squared_to(bnode.global_position) <= 2.4:
				GameState.add_cash(500)
				AudioManager.play_sfx("cash", -3.8, 1.08)
				bnode.queue_free()
				_bank_cash_nodes.remove_at(bi)
				_bank_cash_cooldown = 180.0
		var ac: Vector3 = WorldGameplayCatalog.BANK_UPSTAIRS_ALARM_CENTER
		var ah: Vector3 = WorldGameplayCatalog.BANK_UPSTAIRS_ALARM_HALF
		var in_bank_restricted: bool = (
			(absf(ppos.x - ac.x) <= ah.x and absf(ppos.y - ac.y) <= ah.y and absf(ppos.z - ac.z) <= ah.z)
			or (ppos.y >= 8.2 and ppos.x <= -915.0)
		)
		if in_bank_restricted and not _bank_alarm_triggered:
			_bank_alarm_triggered = true
			AudioManager.play_sfx("buzzer_deny", -2.5, 1.18)
			GameState.ensure_min_wanted_stars(4, 150.0, "擅闯大腐败银行二楼与金库禁区", ppos, true)
			GameState.show_help_message("警报拉响！您已闯入银行二楼与金库重地（4 星通缉）！", 3.6)
	elif cur_int != "int_bank":
		_bank_alarm_triggered = false
		if not _bank_cash_nodes.is_empty():
			for bnode_old: Node3D in _bank_cash_nodes:
				if bnode_old != null and is_instance_valid(bnode_old):
					bnode_old.queue_free()
			_bank_cash_nodes.clear()

	# 极点俱乐部双包厢演出：前排单间始终开放（每 5 秒打赏 $5；购置资产后累计 $300 解锁资产分红与后排老板专属包厢）
	if cur_int == "int_stripclb" and not in_veh:
		var vip_pos := Vector3(72.0, 3.45, 1454.7)
		var vip_back_pos := Vector3(68.2, 3.45, 1451.8)
		var owned_pp: bool = GameState.is_property_owned("pole_position")
		var done_pp: bool = GameState.completed_assets.has("pole_position")
		if _vip_booth_active:
			pl.velocity = Vector3.ZERO
			pl.global_position = Vector3(64.8, 3.6, 1446.8) if _vip_booth_tier == 2 else Vector3(66.5, 3.6, 1445.5)
			if _vip_booth_dancer != null and is_instance_valid(_vip_booth_dancer) and _vip_booth_dancer.visuals != null:
				_vip_booth_dancer.visuals.rotation.y += delta * 1.45
			var out_of_cash: bool = (_vip_booth_tier == 1 and GameState.cash < 5)
			if Input.is_action_just_pressed("vehicle_enter") or Input.is_action_just_pressed("ui_cancel") or Input.is_action_just_pressed("ui_accept") or out_of_cash:
				_exit_vip_booth(pl)
			elif _vip_booth_tier == 1:
				_vip_booth_timer += delta
				if _vip_booth_timer >= 5.0:
					_vip_booth_timer = 0.0
					if GameState.spend_cash(5):
						AudioManager.play_sfx("cash", -7.5, 1.12)
						if owned_pp and not done_pp:
							GameState.pole_position_spent += 5
							GameState.show_help_message("私人包厢演出进行中（资产目标消费 $%d / $300，按 [F] 离开包厢）。" % GameState.pole_position_spent, 4.6)
							if GameState.pole_position_spent >= 300:
								GameState.complete_property_asset("pole_position")
						elif not owned_pp:
							GameState.show_help_message("私人包厢演出进行中（每 5 秒打赏 $5，按 [F] 离开包厢）。", 4.6)
						else:
							GameState.show_help_message("私人包厢演出进行中（后排老板专属贵宾室已开放，按 [F] 离开包厢）。", 4.6)
		elif ppos.distance_to(vip_pos) < 2.25:
			if GameState.cash < 5:
				if _vip_warn_cd <= 0.0:
					_vip_warn_cd = 4.0
					GameState.show_help_message("进入私人包厢观看演出至少需要 $5。", 3.0)
			else:
				_enter_vip_booth(pl, 1)
		elif ppos.distance_to(vip_back_pos) < 2.15:
			if not done_pp:
				if _vip_warn_cd <= 0.0:
					_vip_warn_cd = 4.0
					GameState.show_help_message("后排深处贵宾室仅对完成极点俱乐部资产收益目标的老板开放。", 3.2)
			else:
				_enter_vip_booth(pl, 2)
	elif _vip_booth_active:
		_exit_vip_booth(pl)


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
	var pid_s: String = String(pd.get("id", ""))
	if "roof" in pid_s or "lift" in pid_s:
		AudioManager.play_sfx("lift_bell", -4.5, 1.0)
		AudioManager.play_sfx("lift_open", -5.0, 1.0)
	else:
		AudioManager.play_sfx("door_open", -6.0, 0.96)
	if _world != null and _world.has_method("set_active_interior"):
		_world.call("set_active_interior", to_int)
		if (to_int == "" or WorldGameplayCatalog.ADDITIVE_SUB_INTERIORS.has(to_int)) and _world.has_method("force_load_around"):
			_world.call("force_load_around", dest, 180.0)
	else:
		GameState.active_interior_id = to_int

	var ride_bike: VehicleActor = null
	if bool(pd.get("allow_bike", false)) and pl.current_vehicle != null and is_instance_valid(pl.current_vehicle) and pl.current_vehicle.is_motorcycle():
		ride_bike = pl.current_vehicle
	if ride_bike != null:
		ride_bike.velocity = Vector3.ZERO
		ride_bike.current_speed = 0.0
		ride_bike.global_position = dest + Vector3(0.0, 0.55, 0.0)
		ride_bike.rotation = Vector3(0.0, deg_to_rad(yaw_deg), 0.0)
		pl.global_position = ride_bike.global_position
	else:
		pl.velocity = Vector3.ZERO
		pl.global_position = dest + Vector3(0.0, 0.15, 0.0)
		if pl.has_method("set_facing_yaw"):
			pl.set_facing_yaw(deg_to_rad(yaw_deg))
	if title != "":
		GameState.district_changed.emit(title, "")


func _tick_mansion_hundred_percent_bodyguards(_delta: float, pl: PlayerController) -> void:
	var show_slots: bool = (GameState.hundred_percent_unlocked and GameState.active_interior_id == "int_mansion")
	if _hired_bodyguards.is_empty() and not show_slots and _mansion_bodyguard_markers.is_empty():
		return
	var pl_veh: VehicleActor = pl.current_vehicle if (pl.current_vehicle != null and is_instance_valid(pl.current_vehicle) and not pl.current_vehicle.is_destroyed) else null
	var near_threat: NpcActor = null
	var best_threat_d2: float = 900.0
	if not _hired_bodyguards.is_empty():
		for grp_nm: String in ["enemies", "police_units"]:
			for nd_e: Node in get_tree().get_nodes_in_group(grp_nm):
				if not (nd_e is NpcActor) or not is_instance_valid(nd_e):
					continue
				var cand_e := nd_e as NpcActor
				if cand_e.is_dead:
					continue
				if grp_nm == "police_units" and GameState.wanted_level <= 0:
					continue
				var de2: float = cand_e.global_position.distance_squared_to(pl.global_position)
				if de2 < best_threat_d2:
					best_threat_d2 = de2
					near_threat = cand_e

	for i: int in range(_hired_bodyguards.size() - 1, -1, -1):
		var bg: NpcActor = _hired_bodyguards[i]
		if bg == null or not is_instance_valid(bg) or bg.is_dead:
			_hired_bodyguards.remove_at(i)
			continue
		if pl_veh != null:
			if bg._ride_vehicle == null and bg.ai_state != "passenger_approach":
				bg.board_vehicle_as_passenger(pl_veh, i + 1)
			continue
		elif bg._ride_vehicle != null or bg.ai_state == "passenger_approach":
			bg.exit_passenger_vehicle()
		if near_threat != null and (bg._combat_enemy == null or not is_instance_valid(bg._combat_enemy) or bg._combat_enemy.is_dead):
			bg._combat_enemy = near_threat
			bg.ai_state = "combat"
		var offset_ang: float = float(i - 1) * 0.95
		var p_yaw: float = pl.get_facing_yaw()
		var back_dir := Vector3(sin(p_yaw + offset_ang), 0.0, cos(p_yaw + offset_ang))
		var desired_pos: Vector3 = pl.global_position + back_dir * 2.8
		if bg.global_position.distance_to(pl.global_position) > 34.0:
			bg.global_position = desired_pos
		elif bg.global_position.distance_to(desired_pos) > 3.2 and bg._combat_enemy == null:
			var step_dir: Vector3 = (desired_pos - bg.global_position)
			step_dir.y = 0.0
			if step_dir.length_squared() > 0.04:
				bg._wander_yaw = atan2(-step_dir.x, -step_dir.z)

	var slot_positions: Array[Vector3] = [
		Vector3(-404.10, 12.54, 563.00),
		Vector3(-401.13, 12.54, 565.73),
		Vector3(-397.60, 12.54, 563.10),
	]
	if show_slots and _mansion_bodyguard_markers.is_empty():
		for sp: Vector3 in slot_positions:
			var m_bg := MeshInstance3D.new()
			m_bg.mesh = _corona_mesh
			m_bg.material_override = _corona_mat_pink
			m_bg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			m_bg.position = sp + Vector3(0.0, 0.35, 0.0)
			add_child(m_bg)
			_mansion_bodyguard_markers.append(m_bg)
	for idx: int in range(_mansion_bodyguard_markers.size()):
		var mk: MeshInstance3D = _mansion_bodyguard_markers[idx]
		var can_hire_slot: bool = show_slots and (_hired_bodyguards.size() <= idx)
		mk.visible = can_hire_slot
		if can_hire_slot and _bodyguard_hire_cd <= 0.0 and pl.global_position.distance_squared_to(slot_positions[idx]) <= 2.25:
			if _hired_bodyguards.size() < 3 and GameState.spawner != null and GameState.spawner.has_method("spawn_npc"):
				if GameState.spend_cash(2000):
					_bodyguard_hire_cd = 1.6
					var ally: NpcActor = GameState.spawner.call("spawn_npc", "vercetti_gang", slot_positions[idx] + Vector3(0.8, 0.0, 0.0), "mansion_bodyguard", 700 + idx) as NpcActor
					if ally != null:
						ally._carried_weapons["uzi"] = WeaponCatalog.get_ped_initial_ammo("uzi")
						ally.max_hp = 160.0
						ally.hp = 160.0
						if ally.visuals != null and ally.visuals.has_method("set_visible_weapon"):
							ally.visuals.set_visible_weapon("uzi")
						_hired_bodyguards.append(ally)
						AudioManager.play_sfx("cash", -4.0, 1.06)
						GameState.show_help_message("已雇佣维尔切蒂家族贴身保镖 (-$2,000，当前 %d/3 名)。" % _hired_bodyguards.size(), 3.2)


func _tick_security_metal_detectors(pl: PlayerController) -> void:
	if _security_gate_cd > 0.0 or GameState.active_interior_id != "":
		return
	if pl.current_vehicle != null and is_instance_valid(pl.current_vehicle):
		return
	var ppos: Vector3 = pl.global_position
	for gate: Dictionary in SECURITY_METAL_DETECTORS:
		var gpos: Vector3 = gate["pos"] as Vector3
		if absf(ppos.x - gpos.x) > 2.45 or absf(ppos.z - gpos.z) > 2.45 or absf(ppos.y - gpos.y) > 2.6:
			continue
		var allow_golf: bool = bool(gate.get("allow_golf", false))
		var stripped: Dictionary = {}
		var w_count: int = mini(WeaponCatalog.WEAPONS.size(), pl.owned_weapons.size())
		for wi: int in range(1, w_count):
			if not pl.owned_weapons[wi]:
				continue
			var wcfg: Dictionary = WeaponCatalog.WEAPONS[wi]
			var wid: String = String(wcfg.get("id", ""))
			if wid in ["fists", "brass_knuckle", "camera"]:
				continue
			if allow_golf and wid == "golf_club":
				continue
			var is_melee: bool = int(wcfg.get("clip_size", 0)) <= 0 and String(wcfg.get("category", "melee")) == "melee"
			var total_ammo: int = 1 if is_melee else (int(pl.clip_ammo[wi]) + int(pl.reserve_ammo[wi]))
			if not is_melee and total_ammo <= 0:
				pl.owned_weapons[wi] = false
				continue
			stripped[wid] = total_ammo
			pl.owned_weapons[wi] = false
			pl.clip_ammo[wi] = 0
			pl.reserve_ammo[wi] = 0
		if not stripped.is_empty():
			_security_gate_cd = 2.5
			if pl.weapon_index >= pl.owned_weapons.size() or not pl.owned_weapons[pl.weapon_index]:
				pl.weapon_index = 0
				if pl.has_method("_refresh_equipped_weapon_visual"):
					pl.call("_refresh_equipped_weapon_visual")
			if GameState.spawner != null and GameState.spawner.has_method("spawn_dead_ped_weapons"):
				GameState.spawner.call("spawn_dead_ped_weapons", gate["return_pos"] as Vector3, stripped, true)
			AudioManager.play_sfx("ui_select", -2.5, 1.45)
			GameState.show_help_message("安检门已暂扣违禁武器，离开时可在门外取回。", 3.6)
		break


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
		if kind == "fast_food":
			var f_clerk: NpcActor = _store_clerks.get("food_" + String(d["id"]), null) as NpcActor
			var clerk_ok: bool = (f_clerk == null or (is_instance_valid(f_clerk) and not f_clerk.is_dead))
			var need_heal: bool = (pl.hp < 100.0 - 0.5)
			mi.visible = (d2 <= 2025.0 and clerk_ok and need_heal and GameState.cash > 0)
			if not mi.visible:
				continue
		else:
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
			var missing_hp: int = maxi(1, 100 - int(floor(pl.hp)))
			var cost: int = mini(GameState.cash, missing_hp)
			if cost > 0 and GameState.spend_cash(cost):
				pl.hp = maxf(pl.hp, 100.0)
				AudioManager.play_sfx("cash", -4.5, 1.06)
				AudioManager.play_sfx("pickup", -4.0, 1.12)
				var v_pref: String = String(d.get("voice_prefix", "crust"))
				var v_cnt: int = maxi(1, int(d.get("voice_count", 9)))
				var clerk_cue: String = "%s%02d" % [v_pref, randi_range(1, v_cnt)]
				var tommy_cue: String = "fud_%02d" % randi_range(1, 20)
				AudioManager.play_mission_voice_sequence([clerk_cue, tommy_cue], 0.22)
				GameState.show_help_message("享用 %s 招牌套餐（-$%d），生命值已恢复。" % [String(d["name"]), cost], 2.8)


func _open_showcase_mode(pl: PlayerController, store_d: Dictionary) -> void:
	var sid: String = String(store_d["id"])
	var cat: Array = PickupCatalog.get_available_store_catalog(sid, GameState.completed_missions)
	if cat.is_empty():
		_showcase_exit_cd = 1.8
		GameState.show_help_message("该枪械店当前暂无已到货的枪械库存。", 2.6)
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
		if kind == "mission_lockup":
			continue

		# 已购置房产藏车库：靠近 54m 时自动生成已存多辆载具（最多 1..4 辆），驶入下车离开后持久化保存车型、双色车漆与车位
		if kind == "storage":
			var prop_id: String = String(g.get("property_id", ""))
			var owned: bool = (prop_id == "vercetti_estate" and GameState.vercetti_estate_owned) or GameState.is_property_owned(prop_id)
			if not owned:
				continue
			var cap: int = _get_garage_capacity(gid)
			var d_pl: float = pl.global_position.distance_to(center)
			if d_pl < 54.0 and GameState.stored_garage_vehicles.has(gid):
				var cur_arr: Array = _garage_spawned_cars.get(gid, []) as Array
				var valid_cnt: int = 0
				for cv_item: Variant in cur_arr:
					if cv_item is VehicleActor and is_instance_valid(cv_item) and not (cv_item as VehicleActor).is_destroyed:
						valid_cnt += 1
				if valid_cnt == 0:
					var records: Array = _normalize_stored_garage_records(GameState.stored_garage_vehicles[gid], center)
					var spawned_list: Array = []
					if GameState.spawner != null and GameState.spawner.has_method("spawn_vehicle"):
						for ri: int in range(mini(records.size(), cap)):
							var sv: Dictionary = records[ri] as Dictionary
							var col := Color.from_string(String(sv.get("color", "")), Color(0.92, 0.92, 0.95))
							var spos: Vector3 = center + Vector3(0.0, -0.6, 0.0)
							var p_arr: Variant = sv.get("pos", [])
							if p_arr is Array and (p_arr as Array).size() >= 3:
								var pa: Array = p_arr as Array
								spos = Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
							var spawned: VehicleActor = GameState.spawner.call(
								"spawn_vehicle",
								String(sv.get("type", "infernus")),
								spos,
								float(sv.get("yaw", 0.0)),
								"PARKED",
								col,
								"garage_" + gid
							) as VehicleActor
							if spawned != null:
								var c2_hex: String = String(sv.get("color2", ""))
								if c2_hex != "":
									var col2 := Color.from_string(c2_hex, col)
									spawned.set_paint_color(col, col2)
								var saved_extra: int = int(sv.get("extra_idx", -2))
								if saved_extra >= -1:
									spawned.set_meta("extra_variant_idx", saved_extra)
									if spawned.has_method("apply_extra_variant"):
										spawned.call("apply_extra_variant", saved_extra)
								var proofs_d: Variant = sv.get("proofs", {})
								if proofs_d is Dictionary:
									var pd_dict := proofs_d as Dictionary
									for pk: String in ["bullet_proof", "fire_proof", "explosion_proof", "damage_proof"]:
										if bool(pd_dict.get(pk, false)):
											spawned.set_meta(pk, true)
								spawned.repair_full()
								spawned.repair_all_tires()
								spawned_list.append(spawned)
					_garage_spawned_cars[gid] = spawned_list
			var pl_in_any_veh: bool = (veh != null and is_instance_valid(veh) and not veh.is_destroyed)
			var pl_outside_box: bool = not _is_point_in_garage(pl.global_position, g, 1.8)
			if not pl_in_any_veh and pl_outside_box and d_pl > 8.5 and d_pl < 26.0:
				var found_inside: Array[VehicleActor] = []
				for v_raw: Variant in GameState.get_cached_vehicles():
					if not (v_raw is VehicleActor) or not is_instance_valid(v_raw):
						continue
					var cand := v_raw as VehicleActor
					if cand.driver_player == null and not cand.is_destroyed and _is_point_in_garage(cand.global_position, g, -0.15):
						found_inside.append(cand)
				if not found_inside.is_empty():
					if found_inside.size() > cap:
						found_inside.resize(cap)
					var new_records: Array = []
					var new_sig_parts := PackedStringArray()
					for cand_v: VehicleActor in found_inside:
						cand_v.repair_full()
						cand_v.repair_all_tires()
						var c1_h: String = cand_v.paint_color.to_html(false)
						var c2_h: String = cand_v.paint_color_2.to_html(false)
						var ex_idx: int = int(cand_v.get_meta("extra_variant_idx", -2))
						var pr_dict: Dictionary = {}
						for pk_s: String in ["bullet_proof", "fire_proof", "explosion_proof", "damage_proof"]:
							if bool(cand_v.get_meta(pk_s, false)):
								pr_dict[pk_s] = true
						new_records.append({
							"type": cand_v.vehicle_type,
							"color": c1_h,
							"color2": c2_h,
							"extra_idx": ex_idx,
							"proofs": pr_dict,
							"pos": [snappedf(cand_v.global_position.x, 0.02), snappedf(cand_v.global_position.y, 0.02), snappedf(cand_v.global_position.z, 0.02)],
							"yaw": snappedf(cand_v.rotation.y, 0.01),
						})
						new_sig_parts.append("%s:%s:%s:%d" % [cand_v.vehicle_type, c1_h, c2_h, ex_idx])
					_garage_spawned_cars[gid] = found_inside
					var old_records: Array = _normalize_stored_garage_records(GameState.stored_garage_vehicles.get(gid, []), center)
					var old_sig_parts := PackedStringArray()
					for or_d: Dictionary in old_records:
						old_sig_parts.append("%s:%s:%s:%d" % [String(or_d.get("type", "")), String(or_d.get("color", "")), String(or_d.get("color2", "")), int(or_d.get("extra_idx", -2))])
					if "|".join(new_sig_parts) != "|".join(old_sig_parts):
						GameState.stored_garage_vehicles[gid] = new_records
						GameState.show_help_message("%s 已存入并自动修复您的载具（%d / %d）。" % [String(g["name"]), new_records.size(), cap], 2.8)
				elif _garage_spawned_cars.has(gid) and GameState.stored_garage_vehicles.has(gid) and _is_garage_door_fully_closed(gid):
					GameState.stored_garage_vehicles.erase(gid)
					_garage_spawned_cars.erase(gid)
			continue

		if not has_land_veh:
			if kind == "import_export" and GameState.is_property_owned("sunshine_autos") and not _is_point_in_garage(pl.global_position, g, 1.4):
				var cand_imp: VehicleActor = _find_unoccupied_wanted_import_vehicle(g)
				if cand_imp != null and _is_garage_door_fully_closed(gid):
					_consume_import_export_vehicle(cand_imp, pl)
					_garage_rearm[gid] = true
					continue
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
			var veh_pristine: bool = (
				GameState.wanted_level == 0
				and GameState.wanted_probation_timer <= 0.0
				and veh.hp >= veh.max_hp - 1.0
				and veh.front_crumple <= 0.01
				and veh.get_blown_tire_count() == 0
			)
			if not veh_pristine and GameState.cash < 100:
				_garage_rearm[gid] = false
				AudioManager.play_sfx("buzzer_deny", -4.5, 1.0)
				GameState.show_help_message("没有免费午餐！喷漆翻新需要 $100。", 3.2)
				continue
			if veh_pristine or GameState.spend_cash(100):
				_garage_rearm[gid] = false
				_start_respray_sequence(veh, gid, veh_pristine)
				return

		elif kind == "bomb_shop":
			if absf(veh.current_speed) > 12.0:
				continue
			_garage_rearm[gid] = false
			if veh.is_motorcycle() or veh.domain != "land" or veh.is_tank():
				AudioManager.play_sfx("buzzer_deny", -4.5, 1.0)
				GameState.show_help_message("抱歉，炸弹改装工坊仅承接四轮陆地汽车。", 3.0)
				continue
			if bool(veh.get_meta("car_bomb_armed", false)) or veh.bomb_armed or veh.bomb_primed:
				GameState.show_help_message("该载具已加装点火引爆炸弹。", 2.8)
				continue
			if GameState.cash < 500:
				AudioManager.play_sfx("buzzer_deny", -4.5, 1.0)
				GameState.show_help_message("加装车载炸弹需要 $500。", 3.2)
				continue
			if GameState.spend_cash(500):
				GameState.auto_repair_budget_spent += 500
				_start_bomb_shop_sequence(veh, gid)
				return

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
						needed.append(String(VehicleCatalog.get_spec(String(req_v)).get("name", String(req_v))).split(" ")[0])
				GameState.show_help_message("当前第 %d 份求购清单尚需：%s。" % [list_idx + 1, "、".join(needed)], 4.2)
				continue
			_garage_rearm[gid] = false
			GameState.show_help_message("求购车辆已停入库内，请下车并走出车库门外完成交付结算。", 3.8)


func _start_respray_sequence(veh: VehicleActor, gid: String = "", free_respray: bool = false) -> void:
	_respray_target_veh = veh
	_respray_target_gid = gid
	_respray_was_free = free_respray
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
		var old_c1: Color = _respray_target_veh.paint_color
		var chosen_pair: Array = VehicleCatalog.pick_spawn_colors(_respray_target_veh.vehicle_type)
		for _try_i: int in range(6):
			if not (chosen_pair[0] as Color).is_equal_approx(old_c1):
				break
			chosen_pair = VehicleCatalog.pick_spawn_colors(_respray_target_veh.vehicle_type)
		var new_c1: Color = chosen_pair[0] as Color
		var new_c2: Color = chosen_pair[1] as Color
		_respray_target_veh.set_paint_color(new_c1, new_c2)
		GameState.time_of_day += 1.0
		var had_wanted: bool = (GameState.wanted_level > 0)
		if had_wanted:
			GameState.enter_pay_n_spray_probation()
			GameState.show_help_message("新引擎与新漆面！警方暂时认不出你了，低调驾驶切勿再惹事！", 4.0)
		elif _respray_was_free:
			GameState.show_help_message("车况完好无损，免费为您换上一身新漆面！", 3.2)
		else:
			GameState.show_help_message("新引擎与新漆面（-$100）！载具已完全翻新。", 3.2)
		if not _respray_was_free:
			GameState.auto_repair_budget_spent += 100
			AudioManager.play_sfx("cash", -3.8, 1.06)
	_respray_target_veh = null
	_respray_target_gid = ""


func _start_bomb_shop_sequence(veh: VehicleActor, gid: String) -> void:
	_bomb_shop_target_veh = veh
	_bomb_shop_target_gid = gid
	_bomb_shop_busy_timer = 1.45
	GameState.pay_n_spray_busy = true
	veh.current_speed = 0.0
	veh.velocity = Vector3.ZERO
	AudioManager.play_sfx("reload", -3.5, 0.92)


func _tick_bomb_shop_sequence(delta: float, pl: PlayerController) -> void:
	_bomb_shop_busy_timer -= delta
	if _bomb_shop_target_veh != null and is_instance_valid(_bomb_shop_target_veh):
		_bomb_shop_target_veh.current_speed = 0.0
		_bomb_shop_target_veh.velocity = Vector3.ZERO
	if _bomb_shop_busy_timer > 0.0:
		return
	GameState.pay_n_spray_busy = false
	if _bomb_shop_target_veh != null and is_instance_valid(_bomb_shop_target_veh):
		_bomb_shop_target_veh.set_meta("car_bomb_armed", true)
		_bomb_shop_target_veh.arm_ignition_bomb()
		AudioManager.play_sfx("cash", -4.0, 1.05)
		GameState.show_help_message("已加装点火引爆炸弹（-$500）：车内按【开火键】上膛后下车，下次有人发动即刻引爆。", 4.5)
	_bomb_shop_target_veh = null
	_bomb_shop_target_gid = ""
	_respray_was_free = false


func on_player_aim_check(player_pos: Vector3, cam_origin: Vector3, cam_fwd: Vector3) -> void:
	var cur_int: String = GameState.active_interior_id
	var fwd_n: Vector3 = cam_fwd.normalized()
	_last_aim_origin = cam_origin
	_last_aim_fwd = fwd_n
	_last_aim_msec = Time.get_ticks_msec()

	for s_am: Dictionary in WorldGameplayCatalog.WEAPON_SHOWCASE_STORES:
		if String(s_am.get("kind", "")) == "hardware" or String(s_am.get("interior_id", "")) != cur_int:
			continue
		var am_key: String = "ammu_" + String(s_am["id"])
		var am_clerk: NpcActor = _store_clerks.get(am_key, null) as NpcActor
		if am_clerk == null or not is_instance_valid(am_clerk) or am_clerk.is_dead or am_clerk.ai_state == "combat":
			continue
		if player_pos.distance_to(am_clerk.global_position) <= 14.0:
			var to_am: Vector3 = (am_clerk.global_position + Vector3(0.0, 1.25, 0.0)) - cam_origin
			if to_am.length_squared() > 0.04 and fwd_n.dot(to_am.normalized()) >= 0.85:
				am_clerk.arm_clerk_for_retaliation(GameState.player, "shotgun")
				GameState.show_help_message("武装国度店主：敢在我的枪店拔枪？！尝尝霰弹的厉害！", 3.4)
				return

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
				"aim_off": 0.0,
				"bundles": 0,
				"cooldown": 0.0,
				"data": r,
			}
			AudioManager.play_mission_voice("gimme%02d" % randi_range(1, 15))
			GameState.show_help_message("持续用枪瞄准店员迫使其交出全部收银现金！", 3.2)
			break


func on_player_gunshot_near(shot_pos: Vector3) -> void:
	var cur_int_s: String = GameState.active_interior_id
	for s_am2: Dictionary in WorldGameplayCatalog.WEAPON_SHOWCASE_STORES:
		if String(s_am2.get("kind", "")) == "hardware" or String(s_am2.get("interior_id", "")) != cur_int_s:
			continue
		var am_key2: String = "ammu_" + String(s_am2["id"])
		var am_clerk2: NpcActor = _store_clerks.get(am_key2, null) as NpcActor
		if am_clerk2 != null and is_instance_valid(am_clerk2) and not am_clerk2.is_dead and am_clerk2.ai_state != "combat":
			if shot_pos.distance_to(am_clerk2.global_position) <= 18.0:
				am_clerk2.arm_clerk_for_retaliation(GameState.player, "shotgun")
	for rid: Variant in _robbery_states.keys():
		var st: Dictionary = _robbery_states[rid] as Dictionary
		if not bool(st.get("active", false)):
			continue
		var r: Dictionary = st["data"] as Dictionary
		var cpos: Vector3 = r["clerk_pos"] as Vector3
		if shot_pos.distance_to(cpos) < 15.0:
			GameState.ensure_min_wanted_stars(2, 75.0, "商铺开火报警", cpos, true)


func _tick_robberies(delta: float, pl: PlayerController) -> void:
	var aiming_gun: bool = (pl.is_reticle_visible() and pl.weapon_index > 0 and (Time.get_ticks_msec() - _last_aim_msec) <= 220)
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

		var locked_on_clerk: bool = false
		if aiming_gun:
			var to_ck_now: Vector3 = (clerk.global_position + Vector3(0.0, 1.25, 0.0)) - _last_aim_origin
			if to_ck_now.length_squared() >= 0.04 and _last_aim_fwd.dot(to_ck_now.normalized()) >= 0.78:
				locked_on_clerk = true

		if not locked_on_clerk:
			var aim_off_t: float = float(st.get("aim_off", 0.0)) + delta
			st["aim_off"] = aim_off_t
			if aim_off_t >= 0.45:
				st["active"] = false
				st["cooldown"] = 45.0
				clerk.ai_state = "clerk_idle"
				_robbery_states[rid] = st
				GameState.ensure_min_wanted_stars(2, 75.0, String(r["name"]) + " 店员拉响警报", cpos, true)
				GameState.show_help_message("准星移开店员，店员已蹲下按响警报！", 3.0)
			else:
				_robbery_states[rid] = st
			continue

		st["aim_off"] = 0.0
		clerk.ai_state = "clerk_hands_up"
		var el: float = float(st.get("elapsed", 0.0)) + delta
		st["elapsed"] = el
		var bundles: int = int(st.get("bundles", 0))
		var thresholds: Array[float] = [2.2, 5.0, 7.8, 10.6]
		var bundle_amounts: Array[int] = [50, 100, 250, 600]
		if bundles < thresholds.size() and el >= thresholds[bundles]:
			var drop_amt: int = bundle_amounts[bundles]
			bundles += 1
			st["bundles"] = bundles
			var to_pl: Vector3 = (pl.global_position - cpos)
			to_pl.y = 0.0
			if to_pl.length_squared() < 0.01:
				to_pl = Vector3.FORWARD
			var drop_pos: Vector3 = cpos + to_pl.normalized() * 1.15 + Vector3(randf_range(-0.25, 0.25), 0.25, randf_range(-0.25, 0.25))
			if GameState.spawner != null and GameState.spawner.has_method("spawn_loot_drop"):
				GameState.spawner.call("spawn_loot_drop", drop_pos, drop_amt, false)
			else:
				GameState.add_cash(drop_amt, "商铺收银捆钞")
			AudioManager.play_sfx_3d("cash", drop_pos, -4.5, 1.0 + float(bundles) * 0.05, 28.0)

			if bundles == 1:
				GameState.register_store_robbed(rid)
			elif bundles == 2:
				GameState.ensure_min_wanted_stars(1, 50.0, "持枪打劫 " + String(r["name"]), cpos, false)
			elif bundles == 3:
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
			var fc_pos: Vector3 = f["clerk_pos"] as Vector3
			var ft_pos: Vector3 = f["trigger_pos"] as Vector3
			var f_yaw_deg: float = rad_to_deg(atan2(-(ft_pos.x - fc_pos.x), -(ft_pos.z - fc_pos.z)))
			clerk_specs.append({"key": "food_" + String(f["id"]), "int": String(f["interior_id"]), "pos": fc_pos, "yaw": f_yaw_deg, "role": "clerk"})
		clerk_specs.append({"key": "bar_bartender", "int": "int_bar", "pos": Vector3(-594.8, 4.75, -631.5), "yaw": 0.0, "role": "mitch_baker"})
		clerk_specs.append({"key": "bar_biker_pool", "int": "int_bar", "pos": Vector3(-598.0, 4.75, -635.2), "yaw": 90.0, "role": "bikers"})
		clerk_specs.append({"key": "polhq_desk_sgt", "int": "int_polhq", "pos": Vector3(388.8, 5.35, 479.0), "yaw": 315.0, "role": "police"})
		_append_indoor_ambient_specs(clerk_specs)

		for sp: Dictionary in clerk_specs:
			var ckey: String = String(sp["key"])
			var cpos: Vector3 = sp["pos"] as Vector3
			var match_int: bool = (String(sp["int"]) == cur_int)
			var dist_lim_sq: float = 8100.0 if cur_int != "" else 2304.0
			var near: bool = match_int and (ppos.distance_squared_to(cpos) <= dist_lim_sq)
			var existing: NpcActor = _store_clerks.get(ckey, null) as NpcActor
			if near:
				if existing == null or not is_instance_valid(existing):
					var spawn_role: String = String(sp.get("role", "clerk"))
					var npc: NpcActor = GameState.spawner.call("spawn_npc", spawn_role, cpos, ckey, ckey.hash()) as NpcActor
					if npc != null:
						var custom_style: String = String(sp.get("style", ""))
						if custom_style != "" and npc.visuals != null:
							npc.visuals.setup_style(custom_style, ckey.hash())
						var mode_s: String = String(sp.get("mode", "clerk_idle"))
						var yaw_r: float = deg_to_rad(float(sp.get("yaw", 0.0)))
						if mode_s == "club_dance":
							npc.configure_club_dancer(yaw_r)
						elif mode_s == "indoor_stroll":
							npc.configure_indoor_stroll(cpos, sp.get("patrol_b", cpos) as Vector3)
						else:
							npc.ai_state = "clerk_idle"
							if npc.visuals != null:
								npc.visuals.rotation.y = yaw_r
						_store_clerks[ckey] = npc
			else:
				if existing != null and is_instance_valid(existing):
					existing.queue_free()
				_store_clerks.erase(ckey)

	# 2. 室内/室外可破坏物件流式挂载
	for bb_n: Node3D in _spawned_beachballs:
		if bb_n != null and is_instance_valid(bb_n):
			bb_n.visible = (cur_int == "")

	if cur_int != _active_prop_int_id:
		if _active_prop_int_root != null and is_instance_valid(_active_prop_int_root):
			_active_prop_int_root.queue_free()
		_active_prop_int_root = null
		_active_prop_int_id = cur_int
		if cur_int != "" and _prop_interiors_data.has(cur_int):
			_active_prop_int_root = Node3D.new()
			_active_prop_int_root.name = "PropInt_" + cur_int
			add_child(_active_prop_int_root)
			var int_items: Array = _prop_interiors_data[cur_int] as Array
			for idx_i: int in range(int_items.size()):
				var ikey: String = "int:%s:%d" % [cur_int, idx_i]
				if _broken_prop_keys.has(ikey):
					continue
				if not (int_items[idx_i] is Dictionary):
					continue
				var irec: Dictionary = int_items[idx_i] as Dictionary
				var ipa: Array = irec.get("p", []) as Array
				if ipa.size() < 3:
					continue
				var ibp: BreakableProp = BreakablePropScript.new() as BreakableProp
				ibp.position = Vector3(float(ipa[0]), float(ipa[1]), float(ipa[2]))
				_active_prop_int_root.add_child(ibp)
				ibp.setup_from_record(irec, ikey)
				ibp.shattered.connect(_on_breakable_prop_shattered)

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
	var mounted_this_pass: int = 0
	var has_pending_cell: bool = false
	for dx: int in [0, -1, 1]:
		for dz: int in [0, -1, 1]:
			var ck: String = "%d,%d" % [cx + dx, cz + dz]
			wanted_cells[ck] = true
			if not _active_prop_cells.has(ck) and _prop_cells_data.has(ck):
				if mounted_this_pass >= 1:
					has_pending_cell = true
					continue
				mounted_this_pass += 1
				var bucket := Node3D.new()
				bucket.name = "PropCell_" + ck
				add_child(bucket)
				var items: Array = _prop_cells_data[ck] as Array
				for idx_p: int in range(items.size()):
					var pkey: String = "%s:%d" % [ck, idx_p]
					if _broken_prop_keys.has(pkey):
						continue
					var raw_it: Variant = items[idx_p]
					if raw_it is Dictionary:
						var rec: Dictionary = raw_it as Dictionary
						var pa: Array = rec.get("p", []) as Array
						if pa.size() < 3:
							continue
						var bp: BreakableProp = BreakablePropScript.new() as BreakableProp
						bp.position = Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
						bucket.add_child(bp)
						bp.setup_from_record(rec, pkey)
						bp.shattered.connect(_on_breakable_prop_shattered)
					elif raw_it is Array and (raw_it as Array).size() >= 6:
						var row: Array = raw_it as Array
						var bp_l: BreakableProp = BreakablePropScript.new() as BreakableProp
						bp_l.position = Vector3(float(row[1]), float(row[2]), float(row[3]))
						bp_l.prop_cell_key = pkey
						bucket.add_child(bp_l)
						bp_l.setup_prop(String(row[0]), float(row[4]), String(row[5]))
						bp_l.shattered.connect(_on_breakable_prop_shattered)
				_active_prop_cells[ck] = bucket
	if has_pending_cell:
		_stream_tick = 0.42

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


const GARAGE_DOOR_NODE_NAMES: Dictionary = {
	"pns_viceport": ["dk_paynspraydoor_173"],
	"bomb_viceport": ["dk_bombdoor_179"],
	"pns_little_haiti": ["haiwshpnsdoor_64"],
	"pns_sunshine": ["lh_showdoor03_499"],
	"import_sunshine": ["lh_showdoor1_498"],
	"store_sunshine_1": ["hav_garagedoor1_472"],
	"store_sunshine_2": ["hav_garagedoor02_502"],
	"store_sunshine_3": ["hav_garagedoor03_503"],
	"store_sunshine_4": ["hav_garagedoor04_504"],
	"pns_vice_point": ["nbecpnsdoor_533"],
	"store_links_view": ["nbtgardoor02_476"],
	"store_el_swanko": ["nbtgardoor03_502"],
	"pns_ocean_beach": ["wshpnsdoor_426"],
	"store_ocean_heights": ["svegrgedoor_184"],
	"store_hyman_1": ["dt_savedra_99", "dt_savedrb_98"],
	"store_hyman_2": ["dt_savedrc_407"],
	"store_hyman_3": ["dt_savedrd_408"],
	"store_vercetti": ["man_frntstepgd_93"],
	"mission_copland": ["nbtgardoor_456"],
	"mission_sir_yes_sir": ["dk_waretankdoor1_147"],
	"mission_havana_tank": ["lhtankdoor_546"],
}

const SUNSHINE_PRIZE_BAYS: Array[Dictionary] = [
	{"type": "deluxo", "pos": Vector3(-1022.60, 6.20, 868.60), "yaw": deg_to_rad(175.0)},
	{"type": "sabre_turbo", "pos": Vector3(-1014.10, 6.20, 869.40), "yaw": deg_to_rad(188.0)},
	{"type": "sandking", "pos": Vector3(-1014.30, 11.90, 868.80), "yaw": deg_to_rad(195.0)},
	{"type": "hotring", "pos": Vector3(-1023.20, 11.90, 868.10), "yaw": deg_to_rad(172.0)},
]

const HOTEL_SUITE_TROPHIES: Array[Dictionary] = [
	{"id": "moneybag", "glb": "res://assets/vc/props/trophy_moneybag.glb", "mission": "hit_the_courier", "pos": Vector3(228.934, 14.228, 1269.593)},
	{"id": "boomshine", "glb": "res://assets/vc/props/trophy_boomshine.glb", "mission": "boomshine_saigon", "pos": Vector3(228.934, 14.228, 1269.593)},
	{"id": "mask", "glb": "res://assets/vc/props/trophy_mask.glb", "mission": "the_job", "pos": Vector3(228.934, 14.228, 1269.593)},
	{"id": "statue", "glb": "res://assets/vc/props/trophy_statue.glb", "mission": "rub_out", "pos": Vector3(228.934, 14.228, 1269.593)},
	{"id": "shooting", "glb": "res://assets/vc/props/trophy_shooting.glb", "mission": "the_shootist", "pos": Vector3(228.934, 14.228, 1269.593)},
	{"id": "suitbag", "glb": "res://assets/vc/props/trophy_suitbag.glb", "mission": "the_party", "pos": Vector3(228.934, 14.228, 1269.593)},
	{"id": "posters", "glb": "res://assets/vc/props/trophy_posters.glb", "mission": "g_spotlight", "pos": Vector3(228.934, 14.228, 1269.593)},
]

const MANSION_PROGRESSION_PROPS: Array[Dictionary] = [
	{"id": "frame_intact", "glb": "res://assets/vc/props/mansion_frame1.glb", "rule": "before_shakedown", "pos": Vector3(-378.394, 21.078, 583.350)},
	{"id": "frame_damaged", "glb": "res://assets/vc/props/mansion_frame1_dam.glb", "rule": "shakedown", "pos": Vector3(-378.374, 21.078, 583.350)},
	{"id": "flame_tins", "glb": "res://assets/vc/props/mansion_flame_tins.glb", "rule": "packages_40", "pos": Vector3(-373.306, 19.369, 593.374)},
	{"id": "stadium_trophies", "glb": "res://assets/vc/props/mansion_trophies.glb", "rule": "stadium_all", "pos": Vector3(-408.907, 14.230, 560.001)},
	{"id": "heli_box", "glb": "res://assets/vc/props/mansion_heli_box.glb", "rule": "demolition_man", "pos": Vector3(-401.955, 13.234, 566.672)},
	{"id": "pizza_box", "glb": "res://assets/vc/props/mansion_pizza_box.glb", "rule": "pizza_10", "pos": Vector3(-406.211, 12.654, 559.996)},
	{"id": "pizza_mess1", "glb": "res://assets/vc/props/mansion_pizza_mess1.glb", "rule": "g_spotlight", "pos": Vector3(-383.088, 12.950, 556.169)},
	{"id": "pizza_mess2", "glb": "res://assets/vc/props/mansion_pizza_mess2.glb", "rule": "g_spotlight", "pos": Vector3(-385.024, 15.580, 570.197)},
	{"id": "rubbish", "glb": "res://assets/vc/props/mansion_rubbish.glb", "rule": "g_spotlight", "pos": Vector3(-379.201, 14.695, 568.813)},
	{"id": "gash_bags1", "glb": "res://assets/vc/props/mansion_gash_bags1.glb", "rule": "g_spotlight", "pos": Vector3(-408.239, 13.054, 563.100)},
	{"id": "gash_bags2", "glb": "res://assets/vc/props/mansion_gash_bags2.glb", "rule": "g_spotlight", "pos": Vector3(-383.019, 19.037, 596.235)},
	{"id": "polaroids", "glb": "res://assets/vc/props/mansion_polaroids.glb", "rule": "martha_s_mug_shot", "pos": Vector3(-374.306, 20.475, 593.350)},
	{"id": "gun_docs", "glb": "res://assets/vc/props/mansion_gun_docs.glb", "rule": "the_job", "pos": Vector3(-381.008, 19.389, 594.382)},
	{"id": "shovel", "glb": "res://assets/vc/props/mansion_shovel.glb", "rule": "two_bit_hit", "pos": Vector3(-375.566, 13.150, 555.540)},
]


func _setup_world_dynamic_props() -> void:
	# 1. 飓风过境跨海封桥路障与海星岛大门
	_bridge_barrier_root = Node3D.new()
	_bridge_barrier_root.name = "HurricaneBridgeBarriers"
	add_child(_bridge_barrier_root)

	var closed_specs: Array[Dictionary] = [
		{"glb": "res://assets/vc/props/comgate1_closed.glb", "pos": Vector3(-181.169, 6.092, 472.842), "yaw": 0.0, "box": Vector3(1.4, 5.2, 27.0)},
		{"glb": "res://assets/vc/props/comgate2_closed.glb", "pos": Vector3(-715.225, 6.092, 490.016), "yaw": PI * 0.5, "box": Vector3(1.4, 5.2, 27.5)},
		{"glb": "res://assets/vc/props/nt_roadblock_ci.glb", "pos": Vector3(237.114, 21.221, -961.495), "yaw": 0.0, "box": Vector3(26.0, 5.5, 34.0)},
		{"glb": "res://assets/vc/props/wsh_roadblock.glb", "pos": Vector3(-242.671, 10.198, 935.667), "yaw": 0.0, "box": Vector3(22.0, 5.5, 19.0)},
		{"glb": "res://assets/vc/props/nt_roadblock_gf.glb", "pos": Vector3(213.420, 11.168, -245.061), "yaw": 0.0, "box": Vector3(17.0, 5.8, 22.0)},
	]
	for cs_d: Dictionary in closed_specs:
		var holder := Node3D.new()
		holder.position = cs_d["pos"] as Vector3
		var mdl: Node3D = VCAssetLoader.load_gltf_node(String(cs_d["glb"]), true)
		if mdl != null:
			mdl.rotation.y = float(cs_d.get("yaw", 0.0))
			holder.add_child(mdl)
		var sb := StaticBody3D.new()
		sb.name = "BarrierCol"
		sb.collision_layer = 1
		sb.collision_mask = 0
		var cshape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = cs_d["box"] as Vector3
		cshape.shape = box
		sb.add_child(cshape)
		holder.add_child(sb)
		_bridge_barrier_root.add_child(holder)
		_bridge_closed_nodes.append(holder)

	var open_specs: Array[Dictionary] = [
		{"glb": "res://assets/vc/props/comgate1_open.glb", "pos": Vector3(-715.042, 6.615, 489.0)},
		{"glb": "res://assets/vc/props/comgate2_open.glb", "pos": Vector3(-181.402, 6.650, 472.859)},
	]
	for os_d: Dictionary in open_specs:
		var o_holder := Node3D.new()
		o_holder.position = os_d["pos"] as Vector3
		var o_mdl: Node3D = VCAssetLoader.load_gltf_node(String(os_d["glb"]), true)
		if o_mdl != null:
			o_holder.add_child(o_mdl)
		_bridge_barrier_root.add_child(o_holder)
		_bridge_open_nodes.append(o_holder)

	# 2. 阳光车行地下求购清单 3D 黑板与 6 道红色划除横杠
	var sun_root := Node3D.new()
	sun_root.name = "SunshineImportChalkboard"
	add_child(sun_root)
	for bi: int in range(1, 5):
		var b_mdl: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/props/lh_imp_exp0%d.glb" % bi, true)
		var b_holder := Node3D.new()
		b_holder.position = Vector3(-981.754, 2.586, 841.278)
		b_holder.visible = (bi == 1)
		if b_mdl != null:
			b_holder.add_child(b_mdl)
		sun_root.add_child(b_holder)
		_sunshine_board_nodes.append(b_holder)

	var strike_ys: Array[float] = [2.378, 2.216, 2.062, 1.901, 1.740, 1.585]
	for sy: float in strike_ys:
		var st_mdl: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/props/lh_strikethrough.glb", true)
		var st_holder := Node3D.new()
		st_holder.position = Vector3(-981.519, sy, 841.222)
		st_holder.visible = false
		if st_mdl != null:
			st_holder.add_child(st_mdl)
		sun_root.add_child(st_holder)
		_sunshine_strike_nodes.append(st_holder)

	# 3. 海曼纪念体育馆每日轮换 3D 赛事广告牌
	var stad_root := Node3D.new()
	stad_root.name = "StadiumEventBillboards"
	add_child(stad_root)
	for b_fn: String in ["dt_hotring.glb", "dt_bloodring.glb", "dt_dirtring.glb"]:
		var sb_mdl: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/props/" + b_fn, true)
		var sb_holder := Node3D.new()
		sb_holder.position = Vector3(-1037.08, 30.552, -1340.258)
		sb_holder.visible = false
		if sb_mdl != null:
			sb_holder.add_child(sb_mdl)
		stad_root.add_child(sb_holder)
		_stadium_billboards.append(sb_holder)

	for st_door: Dictionary in [
		{"glb": "res://assets/vc/props/dtn_staddoora.glb", "pos": Vector3(-1109.615, 14.372, -1330.097)},
		{"glb": "res://assets/vc/props/dtn_staddoorb.glb", "pos": Vector3(-1109.615, 14.372, -1331.932)},
	]:
		var sd_holder := Node3D.new()
		sd_holder.position = st_door["pos"] as Vector3
		var sd_mdl: Node3D = VCAssetLoader.load_gltf_node(String(st_door["glb"]), true)
		if sd_mdl != null:
			sd_holder.add_child(sd_mdl)
		stad_root.add_child(sd_holder)
		_stadium_door_nodes.append(sd_holder)

	# 4. 虾岛电影制片厂正门、后场大门与水上飞机栈桥铁门
	var film_root := Node3D.new()
	film_root.name = "FilmStudioGates"
	add_child(film_root)
	for fg_spec: Dictionary in [
		{"closed": "res://assets/vc/props/ci_gatesclosed.glb", "open": "res://assets/vc/props/ci_gatesopen.glb", "pos": Vector3(11.697, 6.258, -963.176), "box": Vector3(1.1, 4.6, 5.8)},
		{"closed": "res://assets/vc/props/ci_backgateclose.glb", "open": "res://assets/vc/props/ci_backgateopen.glb", "pos": Vector3(-11.853, 7.542, -884.060), "box": Vector3(6.0, 7.0, 12.1)},
	]:
		_film_gate_pairs.append(_create_toggle_gate_pair(film_root, fg_spec))
	_jetty_gate_pair = _create_toggle_gate_pair(film_root, {
		"closed": "res://assets/vc/props/ci_jetygatesclosed.glb",
		"open": "res://assets/vc/props/ci_jetygatesopen.glb",
		"pos": Vector3(-116.738, 5.340, -1027.729),
		"box": Vector3(0.4, 2.9, 1.9),
	})

	# 5. 海景酒店 7 号套房与维赛迪庄园主线纪念陈列品
	_trophy_root = Node3D.new()
	_trophy_root.name = "ProgressionTrophies"
	add_child(_trophy_root)
	for ht_d: Dictionary in HOTEL_SUITE_TROPHIES:
		var ht_holder := Node3D.new()
		ht_holder.name = "HotelTrophy_" + String(ht_d["id"])
		ht_holder.position = ht_d["pos"] as Vector3
		ht_holder.visible = false
		var ht_mdl: Node3D = VCAssetLoader.load_gltf_node(String(ht_d["glb"]), true)
		if ht_mdl != null:
			ht_holder.add_child(ht_mdl)
		_trophy_root.add_child(ht_holder)
		_hotel_trophy_nodes.append({"node": ht_holder, "mission": String(ht_d["mission"]), "id": String(ht_d["id"])})
	for mt_d: Dictionary in MANSION_PROGRESSION_PROPS:
		var mt_holder := Node3D.new()
		mt_holder.name = "MansionProp_" + String(mt_d["id"])
		mt_holder.position = mt_d["pos"] as Vector3
		mt_holder.visible = false
		var mt_mdl: Node3D = VCAssetLoader.load_gltf_node(String(mt_d["glb"]), true)
		if mt_mdl != null:
			mt_holder.add_child(mt_mdl)
		_trophy_root.add_child(mt_holder)
		_mansion_trophy_nodes.append({"node": mt_holder, "rule": String(mt_d["rule"]), "id": String(mt_d["id"])})


func _create_toggle_gate_pair(parent_root: Node3D, spec: Dictionary) -> Dictionary:
	var c_holder := Node3D.new()
	c_holder.position = spec["pos"] as Vector3
	var c_mdl: Node3D = VCAssetLoader.load_gltf_node(String(spec["closed"]), true)
	if c_mdl != null:
		c_holder.add_child(c_mdl)
	var sb := StaticBody3D.new()
	sb.name = "GateCol"
	sb.collision_layer = 1
	sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = spec["box"] as Vector3
	cs.shape = bx
	sb.add_child(cs)
	c_holder.add_child(sb)
	parent_root.add_child(c_holder)

	var o_holder := Node3D.new()
	o_holder.position = spec["pos"] as Vector3
	o_holder.visible = false
	var o_mdl: Node3D = VCAssetLoader.load_gltf_node(String(spec["open"]), true)
	if o_mdl != null:
		o_holder.add_child(o_mdl)
	parent_root.add_child(o_holder)
	return {"closed": c_holder, "open": o_holder, "col": sb}


func _set_toggle_gate_state(pair: Dictionary, is_open: bool, outdoor: bool) -> void:
	if pair.is_empty():
		return
	var c_nd: Node3D = pair["closed"] as Node3D
	var o_nd: Node3D = pair["open"] as Node3D
	var sb: StaticBody3D = pair["col"] as StaticBody3D
	c_nd.visible = outdoor and (not is_open)
	o_nd.visible = outdoor and is_open
	sb.collision_layer = 1 if (outdoor and not is_open) else 0


func _eval_mansion_prop_rule(rule: String) -> bool:
	match rule:
		"before_shakedown":
			return not GameState.completed_missions.has("shakedown")
		"shakedown":
			return GameState.completed_missions.has("shakedown")
		"packages_40":
			return GameState.hidden_packages_collected.size() >= 40
		"stadium_all":
			return (
				(GameState.side_jobs_completed.has("stadium_hotring") or GameState.completed_missions.has("stadium_hotring"))
				and (GameState.side_jobs_completed.has("stadium_bloodring") or GameState.completed_missions.has("stadium_bloodring"))
				and (GameState.side_jobs_completed.has("stadium_dirtring") or GameState.completed_missions.has("stadium_dirtring"))
			)
		"pizza_10":
			return GameState.max_hp_bonus_unlocked or GameState.side_jobs_completed.has("pizza_10") or GameState.completed_missions.has("pizza_boy_10")
		_:
			return GameState.completed_missions.has(rule)


func _refresh_interior_progression_trophies() -> void:
	var int_id: String = GameState.active_interior_id
	var sig: String = "%s|%d|%d|%d|%d" % [
		int_id,
		GameState.completed_missions.size(),
		GameState.hidden_packages_collected.size(),
		GameState.side_jobs_completed.size(),
		1 if GameState.max_hp_bonus_unlocked else 0,
	]
	if sig == _last_trophy_sig:
		return
	_last_trophy_sig = sig
	var in_hotel: bool = (int_id == "int_hotel")
	var in_mansion: bool = (int_id == "int_mansion")
	for ht_item: Dictionary in _hotel_trophy_nodes:
		var h_nd: Node3D = ht_item["node"] as Node3D
		h_nd.visible = in_hotel and GameState.completed_missions.has(String(ht_item["mission"]))
	for mt_item: Dictionary in _mansion_trophy_nodes:
		var m_nd: Node3D = mt_item["node"] as Node3D
		m_nd.visible = in_mansion and _eval_mansion_prop_rule(String(mt_item["rule"]))


func _tick_world_dynamic_props(_delta: float, pl: PlayerController) -> void:
	var outdoor: bool = (GameState.active_interior_id == "")
	if _bridge_barrier_root != null:
		_bridge_barrier_root.visible = outdoor

	var open_flag: int = 1 if GameState.are_bridges_open() else 0
	if open_flag != _last_bridges_open:
		_last_bridges_open = open_flag
		var is_open: bool = (open_flag == 1)
		for cn: Node3D in _bridge_closed_nodes:
			cn.visible = not is_open
			var sb: StaticBody3D = cn.get_node_or_null("BarrierCol") as StaticBody3D
			if sb != null:
				sb.collision_layer = 0 if is_open else 1
		for on_n: Node3D in _bridge_open_nodes:
			on_n.visible = is_open

	if open_flag == 0 and outdoor and _bridge_warn_cd <= 0.0:
		var ppos: Vector3 = pl.global_position
		for cn2: Node3D in _bridge_closed_nodes:
			if ppos.distance_squared_to(cn2.global_position) <= 676.0:
				_bridge_warn_cd = 28.0
				if AudioManager.has_method("play_bridge_storm_warning"):
					AudioManager.call("play_bridge_storm_warning")
				GameState.show_help_message("气象预警：飓风赫敏正在逼近，跨海大桥暂时封闭，待风暴警报解除后恢复通行。", 4.5)
				break

	var day_mod: int = posmod(GameState.clock_days_passed, 3)
	if day_mod != _last_stadium_day_mod:
		_last_stadium_day_mod = day_mod
		for bi: int in range(_stadium_billboards.size()):
			_stadium_billboards[bi].visible = (bi == day_mod)
	for bi2: int in range(_stadium_billboards.size()):
		if bi2 == day_mod:
			_stadium_billboards[bi2].visible = outdoor

	var cur_hr: float = fposmod(GameState.time_of_day, 24.0)
	var stad_open_now: bool = (cur_hr >= 20.0 and cur_hr < 24.0)
	for sdi: int in range(_stadium_door_nodes.size()):
		var sd_n: Node3D = _stadium_door_nodes[sdi]
		sd_n.visible = outdoor
		sd_n.rotation.y = (1.28 if sdi == 0 else -1.28) if stad_open_now else 0.0

	var film_owned: bool = (
		GameState.is_property_owned("interglobal_films")
		or GameState.active_mission_id in ["recruitment_drive", "dildo_dodo", "martha_s_mug_shot", "g_spotlight"]
	)
	for fg_p: Dictionary in _film_gate_pairs:
		_set_toggle_gate_state(fg_p, film_owned, outdoor)
	var jetty_open: bool = (
		GameState.completed_missions.has("dildo_dodo")
		or GameState.active_mission_id == "dildo_dodo"
	)
	_set_toggle_gate_state(_jetty_gate_pair, jetty_open, outdoor)

	_refresh_interior_progression_trophies()
	_refresh_scm_dynamic_objects()
	_refresh_sunshine_chalkboard_and_prizes(pl.global_position)


func _setup_scm_dynamic_objects() -> void:
	if _scm_dyn_root != null and is_instance_valid(_scm_dyn_root):
		return
	var abs_p: String = ProjectSettings.globalize_path(SCM_DYNAMIC_OBJS_PATH)
	if not FileAccess.file_exists(abs_p):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(abs_p))
	if not (parsed is Dictionary):
		return
	var data: Dictionary = parsed as Dictionary
	_scm_dyn_root = Node3D.new()
	_scm_dyn_root.name = "ScmDynamicObjects"
	add_child(_scm_dyn_root)

	var wall_arr: Array = data.get("shop_wall_items", []) as Array
	for w_raw: Variant in wall_arr:
		if not (w_raw is Dictionary):
			continue
		var wd: Dictionary = w_raw as Dictionary
		var pa: Array = wd.get("pos", []) as Array
		var ra: Array = wd.get("rot_deg", [0.0, 0.0, 0.0]) as Array
		if pa.size() < 3:
			continue
		var wh := Node3D.new()
		wh.position = Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
		wh.rotation_degrees = Vector3(float(ra[0]), float(ra[1]), float(ra[2]))
		var wmdl: Node3D = VCAssetLoader.load_gltf_node(String(wd.get("glb", "")), true)
		if wmdl != null:
			wh.add_child(wmdl)
		_scm_dyn_root.add_child(wh)
		_scm_shop_wall_nodes.append({"node": wh, "int": String(wd.get("interior_id", ""))})

	var doors_arr: Array = data.get("doors", []) as Array
	for d_raw: Variant in doors_arr:
		if not (d_raw is Dictionary):
			continue
		var dd: Dictionary = d_raw as Dictionary
		var dpa: Array = dd.get("pos", []) as Array
		if dpa.size() < 3:
			continue
		var base_pos := Vector3(float(dpa[0]), float(dpa[1]), float(dpa[2]))
		var c_holder := Node3D.new()
		c_holder.name = "ScmDoor_" + String(dd.get("id", "door"))
		c_holder.position = base_pos
		c_holder.rotation_degrees.y = float(dd.get("yaw_deg", 0.0))
		var c_mdl: Node3D = VCAssetLoader.load_gltf_node(String(dd.get("closed_glb", "")), true)
		var sb_col: StaticBody3D = null
		if c_mdl != null:
			c_holder.add_child(c_mdl)
			var m_aabb: AABB = _collect_local_aabb(c_mdl)
			if m_aabb.size.length() > 0.25 and not String(dd.get("rule", "")).begins_with("prop_"):
				sb_col = StaticBody3D.new()
				sb_col.name = "ScmDoorCol"
				sb_col.collision_layer = 1
				sb_col.collision_mask = 0
				var cs := CollisionShape3D.new()
				var bx := BoxShape3D.new()
				bx.size = Vector3(maxf(0.28, m_aabb.size.x), maxf(0.60, m_aabb.size.y), maxf(0.28, m_aabb.size.z))
				cs.shape = bx
				cs.position = m_aabb.get_center()
				sb_col.add_child(cs)
				c_holder.add_child(sb_col)
		_scm_dyn_root.add_child(c_holder)

		var o_holder: Node3D = null
		var oglb: String = String(dd.get("open_glb", ""))
		if oglb != "":
			o_holder = Node3D.new()
			o_holder.name = "ScmDoorOpen_" + String(dd.get("id", "door"))
			var opa: Array = dd.get("open_pos", dpa) as Array
			o_holder.position = Vector3(float(opa[0]), float(opa[1]), float(opa[2]))
			o_holder.rotation_degrees.y = float(dd.get("open_yaw_deg", dd.get("yaw_deg", 0.0)))
			o_holder.visible = false
			var o_mdl: Node3D = VCAssetLoader.load_gltf_node(oglb, true)
			if o_mdl != null:
				o_holder.add_child(o_mdl)
			_scm_dyn_root.add_child(o_holder)

		_scm_door_entries.append({
			"id": String(dd.get("id", "")),
			"closed": c_holder,
			"open": o_holder,
			"col": sb_col,
			"base_pos": base_pos,
			"closed_yaw": float(dd.get("yaw_deg", 0.0)),
			"open_yaw": float(dd.get("open_yaw_deg", dd.get("yaw_deg", 0.0))),
			"open_offset": dd.get("open_offset", []),
			"rule": String(dd.get("rule", "always_closed")),
			"int": String(dd.get("interior_id", "")),
		})


func _collect_local_aabb(root: Node3D) -> AABB:
	var found: bool = false
	var acc := AABB()
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D and (cur as MeshInstance3D).mesh != null:
			var ab: AABB = (cur as MeshInstance3D).get_aabb()
			acc = ab if not found else acc.merge(ab)
			found = true
		for ch: Node in cur.get_children():
			stack.append(ch)
	return acc if found else AABB(Vector3(-0.5, 0.0, -0.5), Vector3(1.0, 2.2, 1.0))


func _eval_scm_door_state(rule: String) -> Dictionary:
	# returns {"open": bool, "show_closed": bool}
	var cm: Array = GameState.completed_missions
	var am: String = GameState.active_mission_id
	match rule:
		"polhq_open":
			var is_cop_suit: bool = (int(GameState.get_active_profile().get("outfit_idx", 0)) == 5)
			var o1: bool = (is_cop_suit or am in ["no_escape", "cop_land"] or cm.has("no_escape"))
			return {"open": o1, "show_closed": not o1}
		"no_escape_done":
			var o2: bool = cm.has("no_escape")
			return {"open": o2, "show_closed": not o2}
		"malibu_open":
			var o3: bool = (GameState.is_property_owned("malibu_club") or am in ["kent_paul", "no_escape", "the_shootist", "the_driver", "the_job", "keep_your_friends_close"] or cm.has("kent_paul"))
			return {"open": o3, "show_closed": not o3}
		"pole_vip_locked":
			var o4: bool = (GameState.is_property_owned("pole_position") and GameState.completed_assets.has("pole_position"))
			return {"open": o4, "show_closed": not o4}
		"before_rub_out":
			var show_m: bool = not cm.has("rub_out") and am != "rub_out"
			return {"open": not show_m, "show_closed": show_m}
		"rub_out_done":
			var o5: bool = cm.has("rub_out") or am in ["rub_out", "shakedown", "baron_4", "cap_the_collector", "keep_your_friends_close"]
			return {"open": o5, "show_closed": not o5}
		"before_kaufman":
			var show_k: bool = not GameState.is_property_owned("kaufman_cabs")
			return {"open": not show_k, "show_closed": show_k}
		"before_boatyard":
			var show_b: bool = not GameState.is_property_owned("boatyard")
			return {"open": not show_b, "show_closed": show_b}
		"haitian_gate":
			var o6: bool = (am in ["juju_scramble", "bombs_away", "dirty_lickin_s", "trojan_voodoo"] or cm.has("juju_scramble"))
			return {"open": o6, "show_closed": true}
		"g_spotlight_active", "gspot_lift", "prop_g_spotlight", "g_spotlight_beam":
			var g_on: bool = (am == "g_spotlight" or cm.has("g_spotlight"))
			if rule == "prop_g_spotlight" or rule == "g_spotlight_beam":
				return {"open": false, "show_closed": g_on}
			return {"open": g_on, "show_closed": true}
		"trojan_voodoo_done", "before_trojan_voodoo":
			var tv: bool = cm.has("trojan_voodoo")
			return {"open": tv, "show_closed": not tv}
		"sunshine_owned":
			var so: bool = GameState.is_property_owned("sunshine_autos")
			return {"open": so, "show_closed": not so}
		"cherry_owned", "before_cherry_popper":
			var co: bool = GameState.is_property_owned("cherry_popper")
			return {"open": co, "show_closed": not co}
		"golf_open", "four_iron_unlocked":
			var go: bool = (am == "four_iron" or cm.has("four_iron"))
			return {"open": go, "show_closed": not go}
		"printworks_open", "before_print_works":
			var po: bool = (GameState.is_property_owned("print_works") or am in ["spilling_the_beans", "hit_the_courier", "cap_the_collector"])
			return {"open": po, "show_closed": true}
		"phnom_penh_done":
			var pp_done: bool = (cm.has("phnom_penh_86") or am == "phnom_penh_86")
			return {"open": pp_done, "show_closed": not pp_done}
		"biker_bar_closed":
			var bb_open: bool = (am in ["alloy_wheels_of_steel", "messing_with_the_man", "hog_tied"] or cm.has("hog_tied"))
			return {"open": bb_open, "show_closed": not bb_open}
		"boomshine_done":
			var bs_done: bool = (cm.has("boomshine_saigon") or cm.has("the_job"))
			return {"open": bs_done, "show_closed": not bs_done}
		"bank_blast_window":
			var bw_open: bool = (am == "the_job" or cm.has("the_job"))
			return {"open": bw_open, "show_closed": not bw_open}
		"dildo_dodo_done":
			var dd_done: bool = (am == "dildo_dodo" or cm.has("dildo_dodo"))
			return {"open": dd_done, "show_closed": not dd_done}
		"bank_job_active", "bank_security_grille":
			var bj: bool = (am == "the_job")
			return {"open": bj, "show_closed": true}
		"always_closed":
			return {"open": false, "show_closed": true}
		_:
			return {"open": false, "show_closed": true}


func _refresh_scm_dynamic_objects() -> void:
	if _scm_dyn_root == null:
		return
	var cur_int: String = GameState.active_interior_id
	var cur_outfit_idx: int = int(GameState.get_active_profile().get("outfit_idx", 0))
	var owned_p_cnt: int = 0
	for pd_chk: Dictionary in GameState.properties:
		if bool(pd_chk.get("owned", false)):
			owned_p_cnt += 1
	var sig: String = "%s|%s|%d|%d|%d|%d" % [
		cur_int,
		GameState.active_mission_id,
		cur_outfit_idx,
		GameState.completed_missions.size(),
		owned_p_cnt,
		GameState.completed_assets.size(),
	]
	if sig == _last_scm_dyn_sig:
		return
	_last_scm_dyn_sig = sig

	for sw: Dictionary in _scm_shop_wall_nodes:
		var sw_n: Node3D = sw["node"] as Node3D
		sw_n.visible = (String(sw["int"]) == cur_int)

	for de: Dictionary in _scm_door_entries:
		var req_int: String = String(de["int"])
		var in_scope: bool = (req_int == cur_int)
		var st: Dictionary = _eval_scm_door_state(String(de["rule"]))
		var is_open: bool = bool(st["open"])
		var show_closed: bool = bool(st["show_closed"])
		var c_nd: Node3D = de["closed"] as Node3D
		var o_nd: Node3D = de["open"] as Node3D
		var sb: StaticBody3D = de["col"] as StaticBody3D
		var base_p: Vector3 = de["base_pos"] as Vector3
		var off_a: Array = de["open_offset"] as Array
		if o_nd != null:
			c_nd.visible = in_scope and (not is_open) and show_closed
			o_nd.visible = in_scope and is_open
		else:
			c_nd.visible = in_scope and show_closed
			if is_open and off_a.size() >= 3:
				c_nd.position = base_p + Vector3(float(off_a[0]), float(off_a[1]), float(off_a[2]))
			else:
				c_nd.position = base_p
			c_nd.rotation_degrees.y = float(de["open_yaw"]) if is_open else float(de["closed_yaw"])
		if sb != null:
			var blocking: bool = in_scope and (not is_open) and show_closed
			sb.collision_layer = 1 if blocking else 0


func _refresh_sunshine_chalkboard_and_prizes(player_pos: Vector3) -> void:
	var outdoor: bool = (GameState.active_interior_id == "")
	var total_deliv: int = GameState.sunshine_import_delivered.size()
	var sig: String = "%d:%s:%d" % [total_deliv, "|".join(GameState.sunshine_import_delivered), 1 if outdoor else 0]
	if sig != _last_sunshine_sig:
		_last_sunshine_sig = sig
		var list_idx: int = clampi(total_deliv / 6, 0, SUNSHINE_IMPORT_LISTS.size() - 1)
		var all_done: bool = (total_deliv >= SUNSHINE_IMPORT_LISTS.size() * 6)
		for bi: int in range(_sunshine_board_nodes.size()):
			_sunshine_board_nodes[bi].visible = outdoor and (bi == list_idx)
		var cur_list: Array = SUNSHINE_IMPORT_LISTS[list_idx]
		for si: int in range(_sunshine_strike_nodes.size()):
			if not outdoor:
				_sunshine_strike_nodes[si].visible = false
			elif all_done:
				_sunshine_strike_nodes[si].visible = true
			elif si < cur_list.size():
				var rk: String = "%d:%s" % [list_idx, String(cur_list[si])]
				_sunshine_strike_nodes[si].visible = GameState.sunshine_import_delivered.has(rk)
			else:
				_sunshine_strike_nodes[si].visible = false

	var completed_lists: int = clampi(total_deliv / 6, 0, 4)
	if outdoor and completed_lists > 0 and player_pos.distance_squared_to(Vector3(-1026.0, 6.5, 857.0)) <= 7225.0:
		if GameState.spawner != null and GameState.spawner.has_method("spawn_vehicle"):
			for pi: int in range(completed_lists):
				var ex_v: VehicleActor = _sunshine_prize_cars.get(pi, null) as VehicleActor
				if ex_v != null and is_instance_valid(ex_v) and not ex_v.is_destroyed:
					continue
				var bay: Dictionary = SUNSHINE_PRIZE_BAYS[pi]
				var p_type: String = String(bay["type"])
				if not VehicleCatalog.VEHICLES.has(p_type):
					continue
				var cols: Array = VehicleCatalog.pick_spawn_colors(p_type)
				var sp_car: VehicleActor = GameState.spawner.call(
					"spawn_vehicle",
					p_type,
					bay["pos"] as Vector3,
					float(bay["yaw"]),
					"PARKED",
					cols[0] as Color,
					"sunshine_prize_%d" % pi
				) as VehicleActor
				if sp_car != null:
					sp_car.paint_color_2 = cols[1] as Color
					if sp_car.secondary_paint_mat != null:
						sp_car.secondary_paint_mat.albedo_color = cols[1] as Color
					sp_car.repair_full()
					sp_car.repair_all_tires()
					_sunshine_prize_cars[pi] = sp_car


func on_district_chunk_mounted(_chunk_name: String, root: Node3D) -> void:
	if root == null:
		return
	for gid_v: Variant in GARAGE_DOOR_NODE_NAMES.keys():
		var gid: String = String(gid_v)
		var names: Array = GARAGE_DOOR_NODE_NAMES[gid] as Array
		for dname_v: Variant in names:
			var dname: String = String(dname_v)
			var nd: Node = root.get_node_or_null(dname)
			if not (nd is MeshInstance3D):
				continue
			var mi := nd as MeshInstance3D
			if mi.get_node_or_null("GarageDoorCol") == null and mi.mesh != null:
				var sb := StaticBody3D.new()
				sb.name = "GarageDoorCol"
				sb.collision_layer = 1
				sb.collision_mask = 0
				var cs := CollisionShape3D.new()
				cs.shape = mi.mesh.create_trimesh_shape()
				sb.add_child(cs)
				mi.add_child(sb)
			var aabb_h: float = maxf(2.8, mi.get_aabb().size.y * absf(mi.scale.y) * 0.90)
			var list_arr: Array = _garage_door_bindings.get(gid, []) as Array
			var exists: bool = false
			for item_d: Dictionary in list_arr:
				if item_d.get("node", null) == mi:
					exists = true
					break
			if not exists:
				list_arr.append({
					"node": mi,
					"closed_pos": mi.position,
					"lift_h": aabb_h,
				})
				_garage_door_bindings[gid] = list_arr


func _is_blocked_by_active_mission_corona(portal_pos: Vector3) -> bool:
	if GameState.active_mission_id != "" or GameState.mission_manager == null:
		return false
	if not GameState.mission_manager.has_method("is_mission_unlocked"):
		return false
	for m: Dictionary in MissionCatalogData.CATALOG:
		if String(m.get("interior", "")) != "":
			continue
		var mid: String = String(m.get("id", ""))
		if MissionManager.VEHICLE_ENTRY_CHALLENGES.has(mid):
			continue
		if not bool(GameState.mission_manager.call("is_mission_unlocked", mid)):
			continue
		var spos: Vector3 = m.get("start_pos", Vector3.ZERO) as Vector3
		if Vector2(portal_pos.x - spos.x, portal_pos.z - spos.z).length() <= 3.6 and absf(portal_pos.y - spos.y) <= 2.6:
			return true
	return false


func _should_garage_door_open(g: Dictionary, pl: PlayerController) -> bool:
	var gid: String = String(g["id"])
	var kind: String = String(g["kind"])
	if _mission_garage_overrides.has(gid):
		return int(_mission_garage_overrides[gid]) == 1
	if (_respray_busy_timer > 0.0 and gid == _respray_target_gid) or (_bomb_shop_busy_timer > 0.0 and gid == _bomb_shop_target_gid):
		return false
	var center: Vector3 = g["center"] as Vector3
	var ppos: Vector3 = pl.global_position
	var d_pl: float = ppos.distance_to(center)
	if kind == "mission_lockup":
		var req_mid: String = String(g.get("mission_id", ""))
		if GameState.active_mission_id != req_mid:
			return false
		return d_pl <= (24.0 if gid == "mission_havana_tank" else 22.0)
	if d_pl > 17.5:
		return false
	if _is_point_in_garage(ppos, g, 1.4):
		return true
	var veh: VehicleActor = pl.current_vehicle
	var in_land_veh: bool = (veh != null and is_instance_valid(veh) and veh.domain == "land" and not veh.is_destroyed)
	if kind == "storage":
		var prop_id: String = String(g.get("property_id", ""))
		var owned: bool = (prop_id == "vercetti_estate" and GameState.vercetti_estate_owned) or GameState.is_property_owned(prop_id)
		return owned and d_pl <= 14.5
	if kind == "import_export":
		if not GameState.is_property_owned("sunshine_autos") or d_pl > 15.5:
			return false
		if not in_land_veh and not _is_point_in_garage(ppos, g, 1.4) and _find_unoccupied_wanted_import_vehicle(g) != null:
			return false
		return in_land_veh or d_pl <= 8.5
	return in_land_veh and d_pl <= 15.5


func _tick_garage_doors(delta: float, pl: PlayerController) -> void:
	if _garage_door_bindings.is_empty():
		return
	for g: Dictionary in WorldGameplayCatalog.GARAGES:
		var gid: String = String(g["id"])
		if not _garage_door_bindings.has(gid):
			continue
		var entries: Array = _garage_door_bindings[gid] as Array
		var valid_entries: Array = []
		for e_d: Dictionary in entries:
			var raw_mi: Variant = e_d.get("node", null)
			if raw_mi != null and is_instance_valid(raw_mi) and (raw_mi is MeshInstance3D):
				valid_entries.append(e_d)
		if valid_entries.is_empty():
			_garage_door_bindings.erase(gid)
			continue
		_garage_door_bindings[gid] = valid_entries

		var want_open: bool = (GameState.active_interior_id == "") and _should_garage_door_open(g, pl)
		var prev_open: bool = bool(_garage_door_open_state.get(gid, false))
		if want_open != prev_open:
			_garage_door_open_state[gid] = want_open
			AudioManager.play_sfx_3d("car_door_open" if want_open else "car_door_close", g["center"] as Vector3, -4.5, 0.72 if want_open else 0.66, 26.0)

		for e_d2: Dictionary in valid_entries:
			var mi2: MeshInstance3D = e_d2["node"] as MeshInstance3D
			var cpos: Vector3 = e_d2["closed_pos"] as Vector3
			var lift_h: float = float(e_d2["lift_h"])
			var target_y: float = cpos.y + (lift_h if want_open else 0.0)
			mi2.position.y = move_toward(mi2.position.y, target_y, 5.2 * delta)
			var sb: StaticBody3D = mi2.get_node_or_null("GarageDoorCol") as StaticBody3D
			if sb != null:
				sb.collision_layer = 0 if (mi2.position.y >= cpos.y + lift_h * 0.78) else 1


func _get_garage_capacity(gid: String) -> int:
	if gid == "store_hyman_1":
		return 4
	if gid in ["store_ocean_heights", "store_el_swanko"]:
		return 1
	return 2


func _find_unoccupied_wanted_import_vehicle(g: Dictionary) -> VehicleActor:
	if GameState.sunshine_import_delivered.size() >= SUNSHINE_IMPORT_LISTS.size() * 6:
		return null
	var list_idx: int = clampi(GameState.sunshine_import_delivered.size() / 6, 0, SUNSHINE_IMPORT_LISTS.size() - 1)
	var cur_list: Array = SUNSHINE_IMPORT_LISTS[list_idx]
	for v_raw: Variant in GameState.get_cached_vehicles():
		if not (v_raw is VehicleActor) or not is_instance_valid(v_raw):
			continue
		var cand := v_raw as VehicleActor
		if cand.driver_player != null or cand.domain != "land" or cand.is_destroyed:
			continue
		if not _is_point_in_garage(cand.global_position, g, -0.10):
			continue
		var rk: String = "%d:%s" % [list_idx, cand.vehicle_type]
		if cur_list.has(cand.vehicle_type) and not GameState.sunshine_import_delivered.has(rk):
			return cand
	return null


func _is_garage_door_fully_closed(gid: String) -> bool:
	if not _garage_door_bindings.has(gid):
		return true
	var entries: Array = _garage_door_bindings[gid] as Array
	for e_d: Variant in entries:
		if not (e_d is Dictionary):
			continue
		var ed := e_d as Dictionary
		var mi: MeshInstance3D = ed.get("node", null) as MeshInstance3D
		if mi != null and is_instance_valid(mi):
			var cpos: Vector3 = ed["closed_pos"] as Vector3
			if mi.position.y > cpos.y + 0.08:
				return false
	return true


func _consume_import_export_vehicle(cand: VehicleActor, pl: PlayerController) -> void:
	if cand == null or not is_instance_valid(cand):
		return
	var list_idx: int = clampi(GameState.sunshine_import_delivered.size() / 6, 0, SUNSHINE_IMPORT_LISTS.size() - 1)
	var vtype: String = cand.vehicle_type
	var key_deliv: String = "%d:%s" % [list_idx, vtype]
	if GameState.sunshine_import_delivered.has(key_deliv):
		return
	GameState.sunshine_import_delivered.append(key_deliv)
	var import_pay: int = 100 if vtype == "pizza_boy" else 500
	cand.queue_free()
	GameState.add_cash(import_pay, "阳光车行求购交付")
	AudioManager.play_sfx("mission_pass", -3.2, 1.08)
	if (GameState.sunshine_import_delivered.size() % 6) == 0:
		var completed_lists: int = clampi(GameState.sunshine_import_delivered.size() / 6, 1, 4)
		GameState.sync_sunshine_autos_income_tier()
		var daily_tiers: Array[int] = [1500, 4000, 6500, 9000]
		if not GameState.completed_assets.has("sunshine_autos"):
			GameState.complete_property_asset("sunshine_autos")
		else:
			GameState.show_banner("求购清单达成！", "阳光车行每日分红提升至 $%d" % daily_tiers[completed_lists - 1], Color(0.98, 0.78, 0.24))
		var prize_types: Array[String] = ["deluxo", "sabre_turbo", "sandking", "hotring"]
		var prize_t: String = prize_types[completed_lists - 1]
		_last_sunshine_sig = ""
		_refresh_sunshine_chalkboard_and_prizes(pl.global_position)
		GameState.show_help_message("全新展厅奖品车 %s 已停入阳光车行玻璃展厅！" % String(VehicleCatalog.get_spec(prize_t).get("name", prize_t)), 4.4)
	else:
		_last_sunshine_sig = ""
		_refresh_sunshine_chalkboard_and_prizes(pl.global_position)
		GameState.show_help_message("求购车辆交付成功（+$%d）！本轮进度：%d / 6。" % [import_pay, GameState.sunshine_import_delivered.size() % 6], 4.0)


func _normalize_stored_garage_records(raw_val: Variant, fallback_center: Vector3) -> Array:
	var out: Array = []
	if raw_val is Array:
		for item: Variant in (raw_val as Array):
			if item is Dictionary:
				out.append(item)
	elif raw_val is Dictionary:
		var d := raw_val as Dictionary
		if d.has("type"):
			var copy_d: Dictionary = d.duplicate()
			if not copy_d.has("pos"):
				copy_d["pos"] = [fallback_center.x, fallback_center.y - 0.6, fallback_center.z]
			out.append(copy_d)
	return out


func _enter_vip_booth(pl: PlayerController, tier: int = 1) -> void:
	_vip_booth_active = true
	_vip_booth_tier = tier
	_vip_booth_timer = 0.0
	GameState.screen_fade_requested.emit(0.28, Color.BLACK)
	pl.velocity = Vector3.ZERO
	var seat_pos: Vector3 = Vector3(64.8, 3.6, 1446.8) if tier == 2 else Vector3(66.5, 3.6, 1445.5)
	var dancer_pos: Vector3 = Vector3(63.6, 3.6, 1445.4) if tier == 2 else Vector3(67.25, 3.6, 1444.2)
	var dancer_role: String = "stripper2" if tier == 2 else "stripper1"
	pl.global_position = seat_pos
	if pl.has_method("set_facing_yaw"):
		pl.set_facing_yaw(deg_to_rad(42.0 if tier == 2 else 30.0))
	if _vip_booth_dancer != null and is_instance_valid(_vip_booth_dancer):
		_vip_booth_dancer.queue_free()
		_vip_booth_dancer = null
	if GameState.spawner != null and GameState.spawner.has_method("spawn_npc"):
		_vip_booth_dancer = GameState.spawner.call("spawn_npc", dancer_role, dancer_pos, "vip_dancer", 77 + tier) as NpcActor
		if _vip_booth_dancer != null:
			_vip_booth_dancer.ai_state = "clerk_idle"
	GameState.cutscene_cam_pos = (seat_pos + Vector3(0.65, 1.28, 1.15)) if tier == 2 else Vector3(65.85, 4.88, 1446.65)
	GameState.cutscene_cam_look = dancer_pos + Vector3(0.0, 0.95, 0.0)
	GameState.cutscene_cam_fov = 46.0 if tier == 2 else 48.0
	GameState.cutscene_cam_roll = 0.0
	GameState.cutscene_cam_active = true
	if tier == 2:
		GameState.show_help_message("老板专属深层贵宾室演出已开始（免单畅享，按 [F] 离开）。", 4.5)
	elif GameState.is_property_owned("pole_position") and not GameState.completed_assets.has("pole_position"):
		GameState.show_help_message("私人包厢演出已开始（每 5 秒打赏 $5，资产目标 $%d / $300，按 [F] 离开）。" % GameState.pole_position_spent, 4.5)
	else:
		GameState.show_help_message("私人包厢演出已开始（每 5 秒打赏 $5，按 [F] 离开）。", 4.5)


func _exit_vip_booth(pl: PlayerController) -> void:
	_vip_booth_active = false
	_vip_booth_timer = 0.0
	GameState.cutscene_cam_active = false
	if _vip_booth_dancer != null and is_instance_valid(_vip_booth_dancer):
		_vip_booth_dancer.queue_free()
	_vip_booth_dancer = null
	if pl != null and is_instance_valid(pl) and GameState.active_interior_id == "int_stripclb":
		GameState.screen_fade_requested.emit(0.28, Color.BLACK)
		pl.global_position = Vector3(74.4, 3.45, 1456.6)
		pl.velocity = Vector3.ZERO


func _tick_mall_escalators(delta: float, pl: PlayerController) -> void:
	if GameState.active_interior_id != "int_mall":
		return
	if pl.current_vehicle != null or pl.is_wasted or pl.is_busted:
		return
	var p: Vector3 = pl.global_position
	if p.x < 405.2 or p.x > 422.8 or p.y < 11.4 or p.y > 18.8:
		return
	var escal_zs: Array[float] = [-1029.0, -1052.25, -1108.85, -1139.48, -1199.59]
	for idx_e: int in range(escal_zs.size()):
		var ez: float = escal_zs[idx_e]
		if absf(p.z - ez) <= 5.4:
			var lane_dir: float = 1.0 if (p.x >= 414.0) else -1.0
			if absf(pl.velocity.z) > 0.25:
				lane_dir = 1.0 if pl.velocity.z >= 0.0 else -1.0
			pl.global_position.z += lane_dir * 1.42 * delta
			break
	return


func _append_indoor_ambient_specs(out_specs: Array[Dictionary]) -> void:
	# 马里布夜总会：吧台酒保、门卫、舞台四名造型领舞与舞池男女宾客
	out_specs.append({"key": "club_bartender", "int": "int_club", "pos": Vector3(491.2, 3.44, 65.8), "yaw": 245.0, "role": "clerk", "style": "clerk", "mode": "clerk_idle"})
	out_specs.append({"key": "club_bouncer", "int": "int_club", "pos": Vector3(485.8, 3.44, 70.6), "yaw": 215.0, "role": "clerk", "style": "security_a", "mode": "clerk_idle"})
	out_specs.append({"key": "club_stage_cop", "int": "int_club", "pos": Vector3(470.5, 3.92, 61.4), "yaw": 45.0, "role": "civ", "style": "cop", "mode": "club_dance"})
	out_specs.append({"key": "club_stage_biker", "int": "int_club", "pos": Vector3(472.0, 3.92, 59.8), "yaw": 45.0, "role": "civ", "style": "bikers", "mode": "club_dance"})
	out_specs.append({"key": "club_stage_worker", "int": "int_club", "pos": Vector3(473.6, 3.92, 58.3), "yaw": 45.0, "role": "civ", "style": "construction", "mode": "club_dance"})
	out_specs.append({"key": "club_stage_sailor", "int": "int_club", "pos": Vector3(475.1, 3.92, 56.9), "yaw": 45.0, "role": "civ", "style": "dockworker", "mode": "club_dance"})
	out_specs.append({"key": "club_guest_1", "int": "int_club", "pos": Vector3(475.6, 2.95, 65.2), "yaw": 210.0, "role": "civ", "style": "night_f1", "mode": "club_dance"})
	out_specs.append({"key": "club_guest_2", "int": "int_club", "pos": Vector3(478.4, 2.95, 63.8), "yaw": 35.0, "role": "civ", "style": "night_f2", "mode": "club_dance"})
	out_specs.append({"key": "club_guest_3", "int": "int_club", "pos": Vector3(476.8, 2.95, 61.8), "yaw": 140.0, "role": "civ", "style": "spandex1", "mode": "club_dance"})
	out_specs.append({"key": "club_guest_4", "int": "int_club", "pos": Vector3(479.8, 2.95, 65.4), "yaw": 295.0, "role": "civ", "style": "civ_m2", "mode": "club_dance"})
	out_specs.append({"key": "club_guest_5", "int": "int_club", "pos": Vector3(480.6, 2.95, 62.2), "yaw": 225.0, "role": "civ", "style": "civ_f3", "mode": "club_dance"})
	out_specs.append({"key": "club_guest_6", "int": "int_club", "pos": Vector3(474.6, 2.95, 63.4), "yaw": 60.0, "role": "civ", "style": "street_m1", "mode": "club_dance"})

	# 极点俱乐部外厅：主舞台双舞娘、吧台酒保、门卫与前厅看客
	out_specs.append({"key": "strip_stage_1", "int": "int_stripclb", "pos": Vector3(78.2, 4.52, 1455.2), "yaw": 120.0, "role": "civ", "style": "stripper1", "mode": "club_dance"})
	out_specs.append({"key": "strip_stage_2", "int": "int_stripclb", "pos": Vector3(81.0, 4.52, 1452.6), "yaw": 35.0, "role": "civ", "style": "stripper2", "mode": "club_dance"})
	out_specs.append({"key": "strip_bartender", "int": "int_stripclb", "pos": Vector3(88.6, 3.53, 1454.2), "yaw": 270.0, "role": "clerk", "style": "clerk", "mode": "clerk_idle"})
	out_specs.append({"key": "strip_bouncer", "int": "int_stripclb", "pos": Vector3(89.5, 3.53, 1460.2), "yaw": 215.0, "role": "clerk", "style": "security_b", "mode": "clerk_idle"})
	out_specs.append({"key": "strip_patron_1", "int": "int_stripclb", "pos": Vector3(83.6, 3.53, 1456.4), "yaw": 290.0, "role": "clerk", "style": "civ_m1", "mode": "clerk_idle"})
	out_specs.append({"key": "strip_patron_2", "int": "int_stripclb", "pos": Vector3(80.4, 3.53, 1457.2), "yaw": 195.0, "role": "clerk", "style": "civ_m3", "mode": "clerk_idle"})
	out_specs.append({"key": "strip_patron_3", "int": "int_stripclb", "pos": Vector3(85.6, 3.53, 1452.4), "yaw": 260.0, "role": "clerk", "style": "pimp_m1", "mode": "clerk_idle"})

	# 北点大商场中庭走廊：闲逛顾客与巡逻保安
	out_specs.append({"key": "mall_shopper_1", "int": "int_mall", "pos": Vector3(411.5, 12.18, -1062.0), "patrol_b": Vector3(411.5, 12.18, -1098.0), "yaw": 0.0, "role": "civ", "style": "shopper_f1", "mode": "indoor_stroll"})
	out_specs.append({"key": "mall_shopper_2", "int": "int_mall", "pos": Vector3(416.6, 12.18, -1102.0), "patrol_b": Vector3(416.6, 12.18, -1060.0), "yaw": 180.0, "role": "civ", "style": "tourist_m1", "mode": "indoor_stroll"})
	out_specs.append({"key": "mall_shopper_3", "int": "int_mall", "pos": Vector3(412.2, 12.18, -1148.0), "patrol_b": Vector3(412.2, 12.18, -1188.0), "yaw": 0.0, "role": "civ", "style": "tourist_jp_f", "mode": "indoor_stroll"})
	out_specs.append({"key": "mall_shopper_4", "int": "int_mall", "pos": Vector3(415.8, 12.18, -1185.0), "patrol_b": Vector3(415.8, 12.18, -1146.0), "yaw": 180.0, "role": "civ", "style": "civ_f1", "mode": "indoor_stroll"})
	out_specs.append({"key": "mall_guard_1", "int": "int_mall", "pos": Vector3(414.0, 12.18, -1072.0), "patrol_b": Vector3(414.0, 12.18, -1130.0), "yaw": 0.0, "role": "clerk", "style": "guard_pga", "mode": "indoor_stroll"})
	out_specs.append({"key": "mall_guard_2", "int": "int_mall", "pos": Vector3(414.2, 12.18, -1165.0), "patrol_b": Vector3(414.2, 12.18, -1115.0), "yaw": 180.0, "role": "clerk", "style": "guard_pgb", "mode": "indoor_stroll"})

	# 海景酒店一楼大堂：前台接待员与大堂旅客
	out_specs.append({"key": "hotel_receptionist", "int": "int_hotel", "pos": Vector3(217.8, 5.03, 1271.2), "yaw": 90.0, "role": "clerk", "style": "clerk", "mode": "clerk_idle"})
	out_specs.append({"key": "hotel_guest_1", "int": "int_hotel", "pos": Vector3(221.4, 5.03, 1280.4), "yaw": 210.0, "role": "clerk", "style": "tourist_jp_m", "mode": "clerk_idle"})
	out_specs.append({"key": "hotel_guest_2", "int": "int_hotel", "pos": Vector3(220.6, 5.03, 1269.6), "yaw": 35.0, "role": "clerk", "style": "civ_f2", "mode": "clerk_idle"})



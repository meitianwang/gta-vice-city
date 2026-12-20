extends Control
## 暂停菜单全岛地图组件：支持预览模式与全屏交互模式、缩放平移、街区定位、路径点标记与图例开关

const FrontendWidgets = preload("res://scripts/ui/frontend_widgets.gd")

signal area_changed(area_title: String)
signal expand_requested()

var is_fullscreen_mode: bool = false

var _bounds_loaded: bool = false
var _ax: float = 0.00025
var _bx: float = 0.60
var _az: float = 0.00025
var _bz: float = 0.50
var _zoom: float = 1.12
var _pan_uv: Vector2 = Vector2(0.50, 0.52)
var _dragging: bool = false
var _drag_moved: bool = false
var _press_pos: Vector2 = Vector2.ZERO
var _hover_uv: Vector2 = Vector2(0.50, 0.52)
var _has_hover: bool = false
var _show_legend: bool = false
var _current_area_text: String = ""
var _map_rect: Rect2 = Rect2()
var _map_classic_tex: Texture2D = null
var _map_neon_tex: Texture2D = null
var _blips: Dictionary = {}
var _bold_font: Font = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	var fv := FontVariation.new()
	fv.base_font = FrontendWidgets.load_cjk_base_font()
	fv.variation_embolden = 0.24
	_bold_font = fv


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT:
		if _has_hover:
			_has_hover = false
			_emit_current_area()
			queue_redraw()


func set_fullscreen_mode(full: bool) -> void:
	is_fullscreen_mode = full
	_emit_current_area()
	queue_redraw()


func reset_view_to_player() -> void:
	_ensure_assets()
	if GameState.player != null and is_instance_valid(GameState.player):
		var gp: Vector3 = GameState.player.global_position
		var p_uv: Vector2 = _world_to_uv(gp.x, gp.z)
		_pan_uv = Vector2(clampf(p_uv.x, 0.24, 0.54), clampf(p_uv.y, 0.24, 0.50))
	else:
		_pan_uv = Vector2(0.46, 0.44)
	_zoom = 1.24
	_has_hover = false
	_emit_current_area()
	queue_redraw()


func toggle_legend() -> void:
	_show_legend = not _show_legend
	AudioManager.play_sfx("ui_select", -6.0, 1.04)
	queue_redraw()


func is_legend_visible() -> bool:
	return _show_legend


func clear_or_toggle_center_waypoint() -> void:
	if GameState.has_gps_target:
		GameState.clear_gps_target()
		AudioManager.play_sfx("ui_back", -5.5, 0.98)
	else:
		var target_uv: Vector2 = _hover_uv if _has_hover else _pan_uv
		_place_waypoint_at_uv(target_uv)
	queue_redraw()


func handle_key_navigation(keycode: int) -> bool:
	var pan_step: float = 0.045 / maxf(_zoom, 1.0)
	match keycode:
		KEY_L:
			toggle_legend()
			return true
		KEY_C:
			clear_or_toggle_center_waypoint()
			return true
		KEY_SPACE:
			reset_view_to_player()
			AudioManager.play_sfx("ui_highlight", -7.0, 1.05)
			return true
		KEY_EQUAL, KEY_KP_ADD:
			_zoom = clampf(_zoom * 1.18, 1.0, 4.5)
			queue_redraw()
			return true
		KEY_MINUS, KEY_KP_SUBTRACT:
			_zoom = clampf(_zoom / 1.18, 1.0, 4.5)
			queue_redraw()
			return true
		KEY_LEFT, KEY_A:
			_pan_uv.x = clampf(_pan_uv.x - pan_step, 0.08, 0.92)
			_has_hover = false
			_emit_current_area()
			queue_redraw()
			return true
		KEY_RIGHT, KEY_D:
			_pan_uv.x = clampf(_pan_uv.x + pan_step, 0.08, 0.92)
			_has_hover = false
			_emit_current_area()
			queue_redraw()
			return true
		KEY_UP, KEY_W:
			_pan_uv.y = clampf(_pan_uv.y - pan_step, 0.08, 0.92)
			_has_hover = false
			_emit_current_area()
			queue_redraw()
			return true
		KEY_DOWN, KEY_S:
			_pan_uv.y = clampf(_pan_uv.y + pan_step, 0.08, 0.92)
			_has_hover = false
			_emit_current_area()
			queue_redraw()
			return true
	return false


func _ensure_assets() -> void:
	if _bounds_loaded:
		return
	_bounds_loaded = true
	_map_classic_tex = VCAssetLoader.load_texture("res://assets/vc/hud/vc_radar_map.png")
	var b_abs: String = ProjectSettings.globalize_path("res://assets/vc/hud/vc_radar_bounds.json")
	if FileAccess.file_exists(b_abs):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(b_abs))
		if typeof(parsed) == TYPE_DICTIONARY:
			var bd: Dictionary = parsed as Dictionary
			_ax = float(bd.get("ax", _ax))
			_bx = float(bd.get("bx", _bx))
			_az = float(bd.get("az", _az))
			_bz = float(bd.get("bz", _bz))
	var bdir: String = "res://assets/vc/hud/blips/"
	var bmap: Dictionary = {
		"centre": "T_hud_radar_centre_BC.png",
		"north": "T_hud_radar_north_BC.png",
		"waypoint": "T_radar_waypoint_BC.png",
		"save": "T_hud_radar_save_BC.png",
		"spray": "T_hud_spray_BC.png",
		"gun": "T_hud_gun_BC.png",
		"hardware": "T_hud_hardware_BC.png",
		"property": "T_hud_property_BC.png",
		"cloth": "T_hud_tshirt_BC.png",
		"L": "T_hud_radar_lawyer_BC.png",
		"C": "T_hud_radar_cortez_BC.png",
		"D": "T_hud_radar_diaz_BC.png",
		"A": "T_hud_radar_avery_BC.png",
		"K": "T_hud_radar_kent_BC.png",
		"P": "T_hud_haitians_BC.png",
		"PH": "T_hud_radar_phil_BC.png",
		"U": "T_hud_cubans_BC.png",
		"LF": "T_hud_lovefist_BC.png",
		"B": "T_hud_bikers_BC.png",
		"BK": "T_hud_radar_biker_BC.png",
		"TEL": "T_hud_phone_BC.png",
		"KC": "T_hud_kcabs_BC.png",
		"BY": "T_hud_boatyard_BC.png",
		"FS": "T_hud_filmstudio_BC.png",
		"SA": "T_hud_SunYard_BC.png",
		"IC": "T_hud_icecream_BC.png",
		"SC": "T_hud_radar_strip_BC.png",
		"V": "T_hud_tommy_BC.png",
		"M": "T_hud_club_BC.png",
		"PR": "T_hud_printworks_BC.png"
	}
	for k: String in bmap.keys():
		var t: Texture2D = VCAssetLoader.load_texture(bdir + String(bmap[k]))
		if t != null:
			_blips[k] = t


func _world_to_uv(wx: float, wz: float) -> Vector2:
	_ensure_assets()
	if GameState.use_real_vc_world:
		return Vector2(_ax * wx + _bx, _az * wz + _bz)
	return Vector2(clampf((wx + 660.0) / 1160.0, 0.0, 1.0), clampf((wz + 560.0) / 1520.0, 0.0, 1.0))


func _uv_to_world(uv: Vector2) -> Vector3:
	_ensure_assets()
	if GameState.use_real_vc_world:
		return Vector3((uv.x - _bx) / _ax, 4.5, (uv.y - _bz) / _az)
	return Vector3(-660.0 + uv.x * 1160.0, 4.5, -560.0 + uv.y * 1520.0)


func _uv_to_screen(uv: Vector2) -> Vector2:
	var su: float = (uv.x - _pan_uv.x) * _zoom + 0.5
	var sv: float = (uv.y - _pan_uv.y) * _zoom + 0.5
	return _map_rect.position + Vector2(su * _map_rect.size.x, sv * _map_rect.size.y)


func _screen_to_uv(pt: Vector2) -> Vector2:
	var su: float = (pt.x - _map_rect.position.x) / maxf(_map_rect.size.x, 1.0)
	var sv: float = (pt.y - _map_rect.position.y) / maxf(_map_rect.size.y, 1.0)
	return Vector2(
		clampf((su - 0.5) / _zoom + _pan_uv.x, 0.0, 1.0),
		clampf((sv - 0.5) / _zoom + _pan_uv.y, 0.0, 1.0)
	)


func _resolve_district_name(wpos: Vector3) -> String:
	var is_en: bool = (GameState.get_ui_lang() == "en")
	if wpos.x >= -1890.0 and wpos.x <= -1208.0 and wpos.z >= -230.0 and wpos.z <= 1780.0:
		if wpos.z <= 280.0:
			return "Fort Baxter Air Base" if is_en else "巴克斯特空军基地"
		return "Escobar International Airport" if is_en else "埃斯科巴国际机场"
	if wpos.x >= -253.0 and wpos.z >= 930.0:
		return "Ocean Beach" if is_en else "海滩区 (Ocean Beach)"
	if wpos.x >= -104.0 and wpos.z >= 351.0 and wpos.z < 930.0:
		return "Washington Beach" if is_en else "华盛顿海滩 (Washington Beach)"
	if wpos.x >= 163.0 and wpos.z < 351.0:
		return "Vice Point" if is_en else "罪恶角 (Vice Point)"
	if wpos.x >= -748.0 and wpos.x < -104.0 and wpos.z >= 241.0 and wpos.z <= 818.0:
		return "Starfish Island" if is_en else "海星岛 (Starfish Island)"
	if wpos.x >= -214.0 and wpos.x < 163.0 and wpos.z >= -798.0 and wpos.z < 241.0:
		return "Leaf Links" if is_en else "绿叶高尔夫俱乐部 (Leaf Links)"
	if wpos.x >= -214.0 and wpos.x < 163.0 and wpos.z < -798.0:
		return "Prawn Island" if is_en else "虾岛 (Prawn Island)"
	if wpos.x < -214.0 and wpos.z <= -413.0:
		return "Downtown" if is_en else "市中心 (Downtown)"
	if wpos.x < -578.0 and wpos.z > -413.0 and wpos.z <= 241.0:
		return "Little Haiti" if is_en else "小海地 (Little Haiti)"
	if wpos.x < -748.0 and wpos.z > 241.0 and wpos.z <= 899.0:
		return "Little Havana" if is_en else "小哈瓦那 (Little Havana)"
	if wpos.x < -253.0 and wpos.z > 899.0:
		return "Viceport" if is_en else "罪恶港 (Viceport)"
	return "Vice City Bay" if is_en else "罪恶海湾 (Vice Bay)"


func _emit_current_area() -> void:
	var wpos: Vector3
	if _has_hover:
		wpos = _uv_to_world(_hover_uv)
	elif not is_fullscreen_mode and GameState.player != null and is_instance_valid(GameState.player):
		wpos = GameState.player.global_position
	else:
		wpos = _uv_to_world(_pan_uv)
	_current_area_text = _resolve_district_name(wpos)
	area_changed.emit(_current_area_text)


func _place_waypoint_at_uv(uv: Vector2) -> void:
	var wpos: Vector3 = _uv_to_world(uv)
	var snap_label: String = _resolve_district_name(wpos)
	var best_d: float = 55.0
	for m: Dictionary in MissionManager.MISSION_CATALOG:
		var mid: String = String(m.get("id", ""))
		if not MissionManager.is_mission_corona_visible(mid):
			continue
		var mp: Vector3 = m.get("start_pos", Vector3.ZERO)
		var d_m: float = Vector2(mp.x - wpos.x, mp.z - wpos.z).length()
		if d_m < best_d:
			best_d = d_m
			wpos = mp
			snap_label = String(m.get("title", snap_label)).split(" (")[0]
	for p: Dictionary in GameState.properties:
		var pp: Vector3 = p.get("pos", Vector3.ZERO)
		var d_p: float = Vector2(pp.x - wpos.x, pp.z - wpos.z).length()
		if d_p < best_d:
			best_d = d_p
			wpos = pp
			snap_label = String(p.get("name", snap_label)).split(" (")[0]
	for s: Dictionary in GameState.shop_markers:
		var sp: Vector3 = s.get("pos", Vector3.ZERO)
		var d_s: float = Vector2(sp.x - wpos.x, sp.z - wpos.z).length()
		if d_s < best_d:
			best_d = d_s
			wpos = sp
			snap_label = String(s.get("name", snap_label))
	GameState.set_gps_target(wpos, snap_label, Color(1.0, 0.24, 0.62))
	AudioManager.play_sfx("ui_select", -5.5, 1.06)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			var before_uv: Vector2 = _screen_to_uv(mb.position)
			_zoom = clampf(_zoom * 1.16, 1.0, 4.5)
			var after_uv: Vector2 = _screen_to_uv(mb.position)
			_pan_uv = (_pan_uv + (before_uv - after_uv)).clamp(Vector2(0.06, 0.06), Vector2(0.94, 0.94))
			queue_redraw()
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_zoom = clampf(_zoom / 1.16, 1.0, 4.5)
			_pan_uv = _pan_uv.clamp(Vector2(0.08, 0.08), Vector2(0.92, 0.92))
			queue_redraw()
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_dragging = true
				_drag_moved = false
				_press_pos = mb.position
				if mb.double_click:
					if not is_fullscreen_mode:
						expand_requested.emit()
					else:
						_place_waypoint_at_uv(_screen_to_uv(mb.position))
					queue_redraw()
			else:
				var was_click: bool = _dragging and not _drag_moved and mb.position.distance_to(_press_pos) < 5.0
				_dragging = false
				if was_click and not is_fullscreen_mode:
					expand_requested.emit()
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			if GameState.has_gps_target:
				var wp_pt: Vector2 = _uv_to_screen(_world_to_uv(GameState.gps_target_pos.x, GameState.gps_target_pos.z))
				if wp_pt.distance_to(mb.position) <= 28.0:
					GameState.clear_gps_target()
					AudioManager.play_sfx("ui_back", -5.5, 0.96)
					queue_redraw()
					accept_event()
					return
			_place_waypoint_at_uv(_screen_to_uv(mb.position))
			queue_redraw()
			accept_event()
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		if _dragging and _map_rect.size.x > 10.0:
			if mm.position.distance_to(_press_pos) > 4.0:
				_drag_moved = true
			_pan_uv.x = clampf(_pan_uv.x - mm.relative.x / (_map_rect.size.x * _zoom), 0.06, 0.94)
			_pan_uv.y = clampf(_pan_uv.y - mm.relative.y / (_map_rect.size.y * _zoom), 0.06, 0.94)
		_hover_uv = _screen_to_uv(mm.position)
		_has_hover = true
		_emit_current_area()
		queue_redraw()


func _draw_blip_icon(key: String, pt: Vector2, icon_sz: float, fallback_col: Color) -> void:
	if not Rect2(Vector2(-24.0, -24.0), size + Vector2(48.0, 48.0)).has_point(pt):
		return
	if _blips.has(key):
		var tex: Texture2D = _blips[key] as Texture2D
		draw_texture_rect(tex, Rect2(pt - Vector2(icon_sz * 0.5, icon_sz * 0.5), Vector2(icon_sz, icon_sz)), false)
	else:
		draw_circle(pt, icon_sz * 0.42, Color(0.0, 0.0, 0.0, 0.85))
		draw_circle(pt, icon_sz * 0.32, fallback_col)


func _draw() -> void:
	_ensure_assets()
	if _current_area_text == "":
		_emit_current_area()

	var rect_all := Rect2(Vector2.ZERO, size)
	var use_classic: bool = bool(GameState.user_settings.get("classic_radar", true))
	if not use_classic and _map_neon_tex == null:
		_map_neon_tex = VCAssetLoader.load_texture("res://assets/vc/hud/vc_pause_map_neon.png")
	var ocean_bg: Color = Color(0.431, 0.518, 0.659, 1.0) if use_classic else Color(0.055, 0.145, 0.220, 0.98)
	draw_rect(rect_all, ocean_bg, true)

	var side: float = minf(size.x, size.y)
	var center_offset_x: float = (size.x - side) * 0.5
	if is_fullscreen_mode and _show_legend and size.x > side + 180.0:
		center_offset_x = clampf((size.x + 210.0 - side) * 0.5, 0.0, size.x - side)
	_map_rect = Rect2(Vector2(center_offset_x, (size.y - side) * 0.5), Vector2(side, side))

	var active_tex: Texture2D = _map_classic_tex if use_classic else (_map_neon_tex if _map_neon_tex != null else _map_classic_tex)
	if active_tex != null:
		var tl: Vector2 = _uv_to_screen(Vector2.ZERO)
		var br: Vector2 = _uv_to_screen(Vector2.ONE)
		draw_texture_rect(active_tex, Rect2(tl, br - tl), false)

	# 1) 商铺与安全屋标记
	for s: Dictionary in GameState.shop_markers:
		var sp: Vector3 = s.get("pos", Vector3.ZERO)
		var sid: String = String(s.get("id", ""))
		var pt_s: Vector2 = _uv_to_screen(_world_to_uv(sp.x, sp.z))
		if sid == "safehouse":
			_draw_blip_icon("save", pt_s, 24.0, Color(1.0, 0.38, 0.78))
		elif sid.begins_with("pay_n_spray") or sid == "vice_customs":
			_draw_blip_icon("spray", pt_s, 21.0, Color(0.30, 0.92, 0.98))
		elif sid.begins_with("ammu"):
			_draw_blip_icon("gun", pt_s, 21.0, Color(1.0, 0.46, 0.32))
		elif sid.begins_with("cloth"):
			_draw_blip_icon("cloth", pt_s, 20.0, Color(0.36, 0.92, 1.0))
		elif sid.begins_with("hardware"):
			_draw_blip_icon("hardware", pt_s, 19.0, Color(0.92, 0.88, 0.48))

	for gar_m: Dictionary in WorldGameplayCatalog.GARAGES:
		var gkind_m: String = String(gar_m.get("kind", ""))
		if gkind_m == "pay_n_spray":
			var gp_m: Vector3 = gar_m["center"] as Vector3
			_draw_blip_icon("spray", _uv_to_screen(_world_to_uv(gp_m.x, gp_m.z)), 21.0, Color(0.30, 0.92, 0.98))

	for od_m: Dictionary in WorldGameplayDirector.OUTFIT_PICKUPS:
		if String(od_m.get("int", "")) != "":
			continue
		var req_mm: String = String(od_m.get("req_mission", ""))
		if req_mm != "" and not GameState.completed_missions.has(req_mm):
			continue
		var req_mp: String = String(od_m.get("req_prop", ""))
		if req_mp != "" and not GameState.is_property_owned(req_mp):
			continue
		var req_ma: String = String(od_m.get("req_asset", ""))
		if req_ma != "" and not GameState.completed_assets.has(req_ma):
			continue
		var op_m: Vector3 = od_m["pos"] as Vector3
		_draw_blip_icon("cloth", _uv_to_screen(_world_to_uv(op_m.x, op_m.z)), 20.0, Color(0.36, 0.92, 1.0))

	# 2) 资产、安全屋与产业标记
	var pm_asset_blips: Dictionary = {
		"malibu_club": "M",
		"print_works": "PR",
		"interglobal_films": "FS",
		"sunshine_autos": "SA",
		"kaufman_cabs": "KC",
		"boatyard": "BY",
		"cherry_popper": "IC",
		"pole_position": "SC",
		"vercetti_estate": "V",
	}
	for p: Dictionary in GameState.properties:
		var pid_m: String = String(p.get("id", ""))
		var owned: bool = bool(p.get("owned", false))
		if pid_m == "ocean_view_hotel":
			var ov_sv: Vector3 = p.get("save_pos", p.get("pos", Vector3.ZERO))
			var pt_ov: Vector2 = _uv_to_screen(_world_to_uv(ov_sv.x, ov_sv.z))
			_draw_blip_icon("save", pt_ov, 24.0, Color(1.0, 0.38, 0.78))
			continue
		if pid_m == "vercetti_estate" and not owned:
			continue
		if not owned and bool(p.get("requires_shakedown", false)) and not GameState.completed_missions.has("shakedown"):
			continue
		var pp: Vector3 = p.get("pos", Vector3.ZERO)
		var pt_p: Vector2 = _uv_to_screen(_world_to_uv(pp.x, pp.z))
		var blip_key: String = String(pm_asset_blips.get(pid_m, "save")) if owned else "property"
		_draw_blip_icon(blip_key, pt_p, 23.0, Color(1.0, 0.34, 0.78) if owned else Color(0.24, 0.96, 0.54))

	# 3) 当前已解锁剧情任务起点标记
	var seen_pm_contacts: Dictionary = {}
	for m: Dictionary in MissionManager.MISSION_CATALOG:
		var mid: String = String(m.get("id", ""))
		if not MissionManager.is_mission_corona_visible(mid):
			continue
		var mp: Vector3 = m.get("start_pos", Vector3.ZERO)
		var badge: String = String(m.get("letter", m.get("contact_badge", "L")))
		var pkey: String = "%s_%d_%d" % [badge, int(roundf(mp.x * 0.2)), int(roundf(mp.z * 0.2))]
		if seen_pm_contacts.has(pkey):
			continue
		seen_pm_contacts[pkey] = true
		var pt_m: Vector2 = _uv_to_screen(_world_to_uv(mp.x, mp.z))
		if not _blips.has(badge):
			badge = "L"
		_draw_blip_icon(badge, pt_m, 26.0, Color(1.0, 0.84, 0.28))

	# 4) 多目标任务点与自定义路径点标记（不绘制现代直线导航轨迹）
	for mb_m: Dictionary in GameState.mission_blips:
		var mbp_m: Vector3 = mb_m.get("pos", Vector3.ZERO) as Vector3
		var mbc_m: Color = mb_m.get("color", Color(1.0, 0.90, 0.24)) as Color
		var pt_mb: Vector2 = _uv_to_screen(_world_to_uv(mbp_m.x, mbp_m.z))
		draw_rect(Rect2(pt_mb - Vector2(6.5, 6.5), Vector2(13.0, 13.0)), Color.BLACK, true)
		draw_rect(Rect2(pt_mb - Vector2(5.0, 5.0), Vector2(10.0, 10.0)), mbc_m, true)

	if GameState.has_gps_target:
		var pt_wp: Vector2 = _uv_to_screen(_world_to_uv(GameState.gps_target_pos.x, GameState.gps_target_pos.z))
		var is_story_m: bool = (GameState.active_mission_id != "" or GameState.intro_stage in [1, 2])
		if is_story_m:
			draw_rect(Rect2(pt_wp - Vector2(7.5, 7.5), Vector2(15.0, 15.0)), Color.BLACK, true)
			draw_rect(Rect2(pt_wp - Vector2(6.0, 6.0), Vector2(12.0, 12.0)), GameState.gps_target_color, true)
		else:
			_draw_blip_icon("waypoint", pt_wp, 28.0, Color(1.0, 0.21, 0.52))

	# 5) 玩家当前位置
	if GameState.player != null and is_instance_valid(GameState.player):
		var pl_m: Node3D = GameState.player
		var gp: Vector3 = pl_m.global_position
		var pt_me: Vector2 = _uv_to_screen(_world_to_uv(gp.x, gp.z))
		var pyaw_m: float = float(pl_m.call("get_facing_yaw")) if pl_m.has_method("get_facing_yaw") else pl_m.rotation.y
		draw_circle(pt_me, 14.0, Color(1.0, 0.22, 0.56, 0.30))
		if _blips.has("centre"):
			draw_set_transform(pt_me, -pyaw_m, Vector2.ONE)
			draw_texture_rect(_blips["centre"] as Texture2D, Rect2(Vector2(-12.0, -12.0), Vector2(24.0, 24.0)), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			_draw_blip_icon("centre", pt_me, 24.0, Color(1.0, 1.0, 1.0))

	# 6) 交互准星（全屏或鼠标悬停时显示）
	if is_fullscreen_mode or _has_hover:
		var c_pt: Vector2 = _uv_to_screen(_hover_uv if _has_hover else _pan_uv)
		draw_arc(c_pt, 10.0, 0.0, TAU, 24, Color(1.0, 1.0, 1.0, 0.85), 1.6)
		draw_line(c_pt + Vector2(-15.0, 0.0), c_pt + Vector2(-5.0, 0.0), FrontendWidgets.COL_PINK, 1.8)
		draw_line(c_pt + Vector2(5.0, 0.0), c_pt + Vector2(15.0, 0.0), FrontendWidgets.COL_PINK, 1.8)
		draw_line(c_pt + Vector2(0.0, -15.0), c_pt + Vector2(0.0, -5.0), FrontendWidgets.COL_PINK, 1.8)
		draw_line(c_pt + Vector2(0.0, 5.0), c_pt + Vector2(0.0, 15.0), FrontendWidgets.COL_PINK, 1.8)

	# 7) 外边框
	draw_rect(rect_all, Color(1.0, 1.0, 1.0, 0.92), false, 4.0)
	draw_rect(Rect2(Vector2(4.0, 4.0), size - Vector2(8.0, 8.0)), FrontendWidgets.COL_PINK, false, 2.0)

	if _bold_font == null:
		return

	var is_en: bool = (GameState.get_ui_lang() == "en")

	# 8) 底部街区名称浮标
	var area_rect := Rect2(Vector2(size.x - 356.0, size.y - 48.0), Vector2(340.0, 34.0))
	draw_rect(Rect2(area_rect.position + Vector2(3.0, 3.0), area_rect.size), FrontendWidgets.COL_TEAL_SHADOW, true)
	draw_rect(area_rect, Color(1.0, 1.0, 1.0, 0.88), true)
	draw_rect(Rect2(area_rect.position, Vector2(5.0, area_rect.size.y)), FrontendWidgets.COL_PINK, true)
	draw_string(_bold_font, area_rect.position + Vector2(14.0, 23.0), _current_area_text, HORIZONTAL_ALIGNMENT_RIGHT, area_rect.size.x - 24.0, 17, FrontendWidgets.COL_TEAL_TEXT)

	# 9) 全屏交互模式下在左侧绘制双列 30 图标磨砂白图例栏；预览模式下显示紧凑展开提示
	if _blips.has("north"):
		_draw_blip_icon("north", Vector2(_map_rect.position.x + _map_rect.size.x * 0.5, maxf(18.0, _map_rect.position.y + 18.0)), 22.0, Color.WHITE)
	if is_fullscreen_mode and _show_legend:
		var items: Array[Dictionary] = [
			{"k": "centre", "t": "Player Position" if is_en else "汤米当前位置"},
			{"k": "north", "t": "North" if is_en else "正北方位 [N]"},
			{"k": "waypoint", "t": "Waypoint" if is_en else "自定义导航点"},
			{"k": "save", "t": "Safehouse Save" if is_en else "安全屋存盘点"},
			{"k": "property", "t": "Property For Sale" if is_en else "待售商业资产"},
			{"k": "spray", "t": "Pay 'n' Spray" if is_en else "喷漆改车行"},
			{"k": "gun", "t": "Ammu-Nation" if is_en else "武装国度军火店"},
			{"k": "hardware", "t": "Hardware Store" if is_en else "五金工具商店"},
			{"k": "cloth", "t": "Clothing Outfit" if is_en else "服装更换拾取"},
			{"k": "TEL", "t": "Payphone Contract" if is_en else "公用电话委托"},
			{"k": "L", "t": "Ken Rosenberg" if is_en else "肯·罗森伯格律所"},
			{"k": "C", "t": "Colonel Cortez" if is_en else "科尔特斯游艇"},
			{"k": "D", "t": "Ricardo Diaz" if is_en else "迪亚兹海星豪宅"},
			{"k": "A", "t": "Avery Carrington" if is_en else "埃弗里地产工地"},
			{"k": "K", "t": "Kent Paul" if is_en else "肯特·保罗线报"},
			{"k": "U", "t": "Umberto Robina" if is_en else "古巴帮咖啡馆"},
			{"k": "P", "t": "Auntie Poulet" if is_en else "普莱特阿姨木屋"},
			{"k": "LF", "t": "Love Fist" if is_en else "爱拳摇滚乐队"},
			{"k": "B", "t": "Mitch Baker" if is_en else "飞车党老巢酒吧"},
			{"k": "BK", "t": "Greasy Chopper" if is_en else "飞车党街头联络"},
			{"k": "PH", "t": "Phil Cassidy" if is_en else "菲尔重火器军火库"},
			{"k": "V", "t": "Vercetti Estate" if is_en else "维尔切蒂庄园"},
			{"k": "M", "t": "The Malibu Club" if is_en else "马里布俱乐部"},
			{"k": "PR", "t": "Print Works" if is_en else "小海地印钞厂"},
			{"k": "FS", "t": "InterGlobal Films" if is_en else "虾岛电影制片厂"},
			{"k": "SA", "t": "Sunshine Autos" if is_en else "阳光汽车展厅"},
			{"k": "KC", "t": "Kaufman Cabs" if is_en else "考夫曼出租车行"},
			{"k": "BY", "t": "Viceport Boatyard" if is_en else "罪恶港快艇船厂"},
			{"k": "IC", "t": "Cherry Popper" if is_en else "樱桃波普雪糕厂"},
			{"k": "SC", "t": "Pole Position" if is_en else "极点俱乐部"}
		]
		var col_rows: int = int(ceili(float(items.size()) / 2.0))
		var col_w: float = 194.0
		var lw: float = col_w * 2.0 + 16.0
		var row_step: float = 25.0
		var lh: float = 42.0 + float(col_rows) * row_step + 8.0
		var lrect := Rect2(Vector2(14.0, 14.0), Vector2(lw, lh))
		draw_rect(Rect2(lrect.position + Vector2(5.0, 5.0), lrect.size), FrontendWidgets.COL_TEAL_SHADOW, true)
		draw_rect(lrect, Color(1.0, 1.0, 1.0, 0.90), true)
		draw_rect(Rect2(lrect.position, Vector2(lrect.size.x, 32.0)), FrontendWidgets.COL_PINK, true)
		draw_string(_bold_font, lrect.position + Vector2(14.0, 22.0), "MAP LEGEND [L]" if is_en else "全岛地图 30 图标图例 [L]", HORIZONTAL_ALIGNMENT_LEFT, lw - 24.0, 16, Color.WHITE)
		for idx: int in range(items.size()):
			var col_i: int = idx / col_rows
			var row_i: int = idx % col_rows
			var cell_x: float = lrect.position.x + 8.0 + float(col_i) * col_w
			var row_y: float = lrect.position.y + 52.0 + float(row_i) * row_step
			var it: Dictionary = items[idx]
			if row_i % 2 == 1:
				draw_rect(Rect2(Vector2(cell_x, row_y - 16.0), Vector2(col_w - 4.0, 22.0)), Color(0.0, 0.34, 0.46, 0.08), true)
			_draw_blip_icon(String(it["k"]), Vector2(cell_x + 14.0, row_y - 5.0), 17.0, FrontendWidgets.COL_PINK)
			draw_string(_bold_font, Vector2(cell_x + 30.0, row_y), String(it["t"]), HORIZONTAL_ALIGNMENT_LEFT, col_w - 36.0, 13, FrontendWidgets.COL_TEAL_TEXT)
	elif is_fullscreen_mode and not _show_legend:
		var lg_hint: String = "Press [L] for Legend" if is_en else "按 [L] 展开 30 图标图例"
		var lhw: float = 216.0
		var lhrect := Rect2(Vector2(14.0, 14.0), Vector2(lhw, 30.0))
		draw_rect(Rect2(lhrect.position + Vector2(3.0, 3.0), lhrect.size), FrontendWidgets.COL_TEAL_SHADOW, true)
		draw_rect(lhrect, Color(0.04, 0.14, 0.18, 0.88), true)
		draw_rect(Rect2(lhrect.position, Vector2(4.0, lhrect.size.y)), FrontendWidgets.COL_PINK, true)
		draw_string(_bold_font, lhrect.position + Vector2(12.0, 20.0), lg_hint, HORIZONTAL_ALIGNMENT_LEFT, lhw - 20.0, 14, Color.WHITE)
	elif not is_fullscreen_mode:
		var tip_txt: String = "Click map to expand  ·  Right-click waypoint" if is_en else "点击地图展开全屏  ·  右键放置导航点"
		var tw: float = 296.0
		var trect := Rect2(Vector2(14.0, 14.0), Vector2(tw, 30.0))
		draw_rect(Rect2(trect.position + Vector2(3.0, 3.0), trect.size), FrontendWidgets.COL_TEAL_SHADOW, true)
		draw_rect(trect, Color(1.0, 1.0, 1.0, 0.86), true)
		draw_string(_bold_font, trect.position + Vector2(12.0, 20.0), tip_txt, HORIZONTAL_ALIGNMENT_LEFT, tw - 20.0, 14, FrontendWidgets.COL_TEAL_TEXT)

extends Control
class_name MinimapRadar
## 罪恶都市圆形小地图与导航雷达系统：
## 高清全岛矢量路网底图 + 粉红外环 + 正北 [N] 圆形徽标 + 水滴光标与地标/任务图标

const RADAR_MAP_PATH: String = "res://assets/vc/hud/vc_radar_map.png"
const RADAR_BOUNDS_PATH: String = "res://assets/vc/hud/vc_radar_bounds.json"
const RADAR_RING_PATH: String = "res://assets/vc/hud/icons/T_hud_radardisc_BC.png"
const RADAR_NORTH_PATH: String = "res://assets/vc/hud/blips/T_hud_radar_north_BC.png"
const RADAR_CENTRE_PATH: String = "res://assets/vc/hud/blips/T_hud_radar_centre_BC.png"
const RADAR_WAYPOINT_PATH: String = "res://assets/vc/hud/blips/T_radar_waypoint_BC.png"
const TILT_Y: float = 0.74
const ANCHOR_OFFSET_FRAC: float = 0.48


static func get_active_tilt_y() -> float:
	return 1.0 if bool(GameState.user_settings.get("classic_radar", true)) else TILT_Y

var _pulse: float = 0.0
var _cur_scale: float = 0.84
var _redraw_accum: float = 0.0
var _last_radar_pos: Vector3 = Vector3(99999.0, 0.0, 99999.0)
var _last_radar_yaw: float = 999.0

var _map_tex: Texture2D = null
var _ring_tex: Texture2D = null
var _north_tex: Texture2D = null
var _centre_tex: Texture2D = null
var _waypoint_tex: Texture2D = null
var _blip_tex: Dictionary = {}
var _map_ax: float = 0.00025
var _map_bx: float = 0.60
var _map_az: float = 0.00025
var _map_bz: float = 0.50

var _clip_panel: Panel = null
var _map_canvas: _RadarMapCanvas = null
var _overlay_canvas: _RadarOverlayCanvas = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_load_radar_assets()

	_clip_panel = Panel.new()
	_clip_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_clip_panel.offset_left = 6.0
	_clip_panel.offset_top = 6.0
	_clip_panel.offset_right = -6.0
	_clip_panel.offset_bottom = -6.0
	_clip_panel.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	_clip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mask_sb := StyleBoxFlat.new()
	mask_sb.bg_color = Color.WHITE
	mask_sb.set_corner_radius_all(256)
	_clip_panel.add_theme_stylebox_override("panel", mask_sb)
	add_child(_clip_panel)

	_map_canvas = _RadarMapCanvas.new()
	_map_canvas.owner_radar = self
	_map_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clip_panel.add_child(_map_canvas)

	_overlay_canvas = _RadarOverlayCanvas.new()
	_overlay_canvas.owner_radar = self
	_overlay_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_overlay_canvas)


func _load_radar_assets() -> void:
	_map_tex = VCAssetLoader.load_texture(RADAR_MAP_PATH)
	_ring_tex = VCAssetLoader.load_texture(RADAR_RING_PATH)
	_north_tex = VCAssetLoader.load_texture(RADAR_NORTH_PATH)
	_centre_tex = VCAssetLoader.load_texture(RADAR_CENTRE_PATH)
	_waypoint_tex = VCAssetLoader.load_texture(RADAR_WAYPOINT_PATH)
	var b_abs: String = ProjectSettings.globalize_path(RADAR_BOUNDS_PATH)
	if FileAccess.file_exists(b_abs):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(b_abs))
		if parsed is Dictionary:
			var bd: Dictionary = parsed as Dictionary
			_map_ax = float(bd.get("ax", _map_ax))
			_map_bx = float(bd.get("bx", _map_bx))
			_map_az = float(bd.get("az", _map_az))
			_map_bz = float(bd.get("bz", _map_bz))
	var blips_dir: String = "res://assets/vc/hud/blips/"
	var blip_files: Dictionary = {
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
		"PR": "T_hud_printworks_BC.png",
		"save": "T_hud_radar_save_BC.png",
		"spray": "T_hud_spray_BC.png",
		"gun": "T_hud_gun_BC.png",
		"hardware": "T_hud_hardware_BC.png",
		"property": "T_hud_property_BC.png",
		"cloth": "T_hud_tshirt_BC.png",
	}
	for k: String in blip_files.keys():
		var t: Texture2D = VCAssetLoader.load_texture(blips_dir + String(blip_files[k]))
		if t != null:
			_blip_tex[k] = t


func _process(delta: float) -> void:
	_pulse += delta * 5.0
	_redraw_accum += delta
	var need_redraw: bool = false
	if GameState.player != null and is_instance_valid(GameState.player):
		var pl: PlayerController = GameState.player as PlayerController
		var spd: float = absf(pl.current_vehicle.current_speed) if (pl.current_vehicle != null and is_instance_valid(pl.current_vehicle)) else pl.velocity.length()
		var in_air: bool = (pl.current_vehicle != null and is_instance_valid(pl.current_vehicle) and pl.current_vehicle.domain == "air") or pl.global_position.y > 28.0
		var target_scale: float = 0.34 if in_air else lerpf(0.84, 0.46, clampf((spd - 8.0) / 42.0, 0.0, 1.0))
		_cur_scale = lerpf(_cur_scale, target_scale, clampf(delta * 5.5, 0.0, 1.0))
		var cur_pos: Vector3 = pl.get_visual_focus_pos() if pl.has_method("get_visual_focus_pos") else pl.global_position
		var cur_yaw: float = pl.get_camera_yaw()
		var yaw_delta: float = absf(wrapf(cur_yaw - _last_radar_yaw, -PI, PI))
		var pos_delta_sq: float = cur_pos.distance_squared_to(_last_radar_pos)
		if yaw_delta > 0.012:
			need_redraw = true
		elif (pos_delta_sq > 0.04 or GameState.wanted_level > 0) and _redraw_accum >= 0.032:
			need_redraw = true
		elif _redraw_accum >= 0.085:
			need_redraw = true
		if need_redraw:
			_last_radar_pos = cur_pos
			_last_radar_yaw = cur_yaw
	else:
		need_redraw = _redraw_accum >= 0.1
	if need_redraw:
		_redraw_accum = 0.0
		if _map_canvas != null:
			_map_canvas.queue_redraw()
		if _overlay_canvas != null:
			_overlay_canvas.queue_redraw()


func get_ring_radius() -> float:
	return minf(size.x, size.y) * 0.5 - 6.0


func world_to_radar(wpos: Vector3, origin: Vector3, cam_yaw: float, anchor: Vector2) -> Vector2:
	var dx: float = (wpos.x - origin.x) * _cur_scale
	var dz: float = (wpos.z - origin.z) * _cur_scale
	var c: float = cos(cam_yaw)
	var s: float = sin(cam_yaw)
	return anchor + Vector2(dx * c - dz * s, (dx * s + dz * c) * MinimapRadar.get_active_tilt_y())


func clamp_ray_to_circle(pt: Vector2, anchor: Vector2, disc_center: Vector2, rad: float) -> Vector2:
	var rel_c: Vector2 = pt - disc_center
	if rel_c.length_squared() <= rad * rad:
		return pt
	var d: Vector2 = pt - anchor
	var a_coef: float = d.length_squared()
	if a_coef < 0.0001:
		return disc_center + Vector2(0.0, -rad)
	var u: Vector2 = anchor - disc_center
	var b_coef: float = 2.0 * u.dot(d)
	var c_coef: float = u.length_squared() - rad * rad
	var disc: float = maxf(0.0, b_coef * b_coef - 4.0 * a_coef * c_coef)
	var t: float = (-b_coef + sqrt(disc)) / (2.0 * a_coef)
	return anchor + d * maxf(0.0, t)


class _RadarMapCanvas extends Control:
	var owner_radar: MinimapRadar = null

	func _draw() -> void:
		if owner_radar == null:
			return
		var rect_sz: Vector2 = size
		var disc_center: Vector2 = rect_sz * 0.5
		var ring_rad: float = owner_radar.get_ring_radius()
		var anchor: Vector2 = disc_center + Vector2(0.0, ring_rad * MinimapRadar.ANCHOR_OFFSET_FRAC)

		# 1. 罪恶都市海湾底色
		draw_rect(Rect2(Vector2.ZERO, rect_sz), Color(108.0 / 255.0, 137.0 / 255.0, 171.0 / 255.0, 1.0), true)

		if GameState.player == null or not is_instance_valid(GameState.player):
			return

		var pl: PlayerController = GameState.player as PlayerController
		var p_pos: Vector3 = pl.get_visual_focus_pos() if pl.has_method("get_visual_focus_pos") else pl.global_position
		var yaw: float = pl.get_camera_yaw()
		var scale_cur: float = owner_radar._cur_scale

		# 2. 高清 4096x4096 罪恶都市全岛矢量地图（微透视俯仰 + 零畸变等比例坐标）
		if owner_radar._map_tex != null:
			var msz: Vector2 = owner_radar._map_tex.get_size()
			var px_x: float = (owner_radar._map_ax * p_pos.x + owner_radar._map_bx) * msz.x
			var px_y: float = (owner_radar._map_az * p_pos.z + owner_radar._map_bz) * msz.y
			var sx: float = scale_cur / maxf(owner_radar._map_ax * msz.x, 0.0001)
			var sy: float = scale_cur / maxf(owner_radar._map_az * msz.y, 0.0001)
			var c: float = cos(yaw)
			var s: float = sin(yaw)
			var tilt_y: float = MinimapRadar.get_active_tilt_y()
			var xform := Transform2D(
				Vector2(c * sx, s * sx * tilt_y),
				Vector2(-s * sy, c * sy * tilt_y),
				anchor
			)
			draw_set_transform_matrix(xform)
			draw_texture(owner_radar._map_tex, Vector2(-px_x, -px_y))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


class _RadarOverlayCanvas extends Control:
	var owner_radar: MinimapRadar = null

	func _draw_elevation_blip(pt: Vector2, col: Color, dy: float, half_sz: float = 4.6) -> void:
		if dy > 2.0:
			var o_up := PackedVector2Array([
				pt + Vector2(0.0, -(half_sz + 1.8)),
				pt + Vector2(half_sz + 1.8, half_sz + 1.3),
				pt + Vector2(-(half_sz + 1.8), half_sz + 1.3),
			])
			var i_up := PackedVector2Array([
				pt + Vector2(0.0, -half_sz),
				pt + Vector2(half_sz, half_sz * 0.82),
				pt + Vector2(-half_sz, half_sz * 0.82),
			])
			draw_colored_polygon(o_up, Color.BLACK)
			draw_colored_polygon(i_up, col)
		elif dy < -2.0:
			var o_dn := PackedVector2Array([
				pt + Vector2(0.0, half_sz + 1.8),
				pt + Vector2(half_sz + 1.8, -(half_sz + 1.3)),
				pt + Vector2(-(half_sz + 1.8), -(half_sz + 1.3)),
			])
			var i_dn := PackedVector2Array([
				pt + Vector2(0.0, half_sz),
				pt + Vector2(half_sz, -half_sz * 0.82),
				pt + Vector2(-half_sz, -half_sz * 0.82),
			])
			draw_colored_polygon(o_dn, Color.BLACK)
			draw_colored_polygon(i_dn, col)
		else:
			var outer_s: float = half_sz + 1.2
			draw_rect(Rect2(pt - Vector2(outer_s, outer_s), Vector2(outer_s * 2.0, outer_s * 2.0)), Color.BLACK, true)
			draw_rect(Rect2(pt - Vector2(half_sz, half_sz), Vector2(half_sz * 2.0, half_sz * 2.0)), col, true)

	func _draw() -> void:
		if owner_radar == null:
			return
		var rect_sz: Vector2 = size
		var disc_center: Vector2 = rect_sz * 0.5
		var rad: float = owner_radar.get_ring_radius()
		var anchor: Vector2 = disc_center + Vector2(0.0, rad * MinimapRadar.ANCHOR_OFFSET_FRAC)

		# 1. 罪恶都市柔粉外圆环（内外细黑勾边）
		var ring_col: Color = Color(0.955, 0.575, 0.855, 1.0)
		draw_arc(disc_center, rad + 1.0, 0.0, TAU, 112, Color(0.05, 0.04, 0.07, 0.82), 10.4, true)
		draw_arc(disc_center, rad + 1.0, 0.0, TAU, 112, ring_col, 8.2, true)

		if GameState.player == null or not is_instance_valid(GameState.player):
			return

		var pl: PlayerController = GameState.player as PlayerController
		var p_pos: Vector3 = pl.get_visual_focus_pos() if pl.has_method("get_visual_focus_pos") else pl.global_position
		var yaw: float = pl.get_camera_yaw()

		# 2. 敌对目标红点
		var tree: SceneTree = get_tree()
		if tree != null:
			var enemy_list: Array = GameState.get_cached_enemies() if GameState.has_method("get_cached_enemies") else tree.get_nodes_in_group("enemies")
			for e_raw: Variant in enemy_list:
				if not is_instance_valid(e_raw):
					continue
				var en: NpcActor = e_raw as NpcActor
				if en == null or en.is_dead:
					continue
				var has_explicit_blip: bool = bool(en.get_meta("radar_blip", false))
				if not has_explicit_blip and (en.mission_tag == "" or en.mission_tag in ["bouncer", "store_clerk", "ammu_clerk", "food_clerk", "club_crowd", "mall_shopper"]):
					continue
				if en.global_position.distance_to(p_pos) <= 320.0:
					var ep: Vector2 = owner_radar.clamp_ray_to_circle(owner_radar.world_to_radar(en.global_position, p_pos, yaw, anchor), anchor, disc_center, rad - 2.0)
					_draw_elevation_blip(ep, Color(0.96, 0.18, 0.22), en.global_position.y - p_pos.y, 3.6)

		# 3. 视野内商铺与已拥有安全屋图标
		for shop: Dictionary in GameState.shop_markers:
			var sid: String = String(shop["id"])
			var sp_raw: Vector2 = owner_radar.world_to_radar(shop["pos"], p_pos, yaw, anchor)
			if (sp_raw - disc_center).length() > rad - 2.0:
				continue
			if sid == "safehouse" and owner_radar._blip_tex.has("save"):
				draw_texture_rect(owner_radar._blip_tex["save"], Rect2(sp_raw - Vector2(9.0, 9.0), Vector2(18.0, 18.0)), false)
			elif sid.begins_with("pay_n_spray") and owner_radar._blip_tex.has("spray"):
				draw_texture_rect(owner_radar._blip_tex["spray"], Rect2(sp_raw - Vector2(9.0, 9.0), Vector2(18.0, 18.0)), false)
			elif sid.begins_with("ammu") and owner_radar._blip_tex.has("gun"):
				draw_texture_rect(owner_radar._blip_tex["gun"], Rect2(sp_raw - Vector2(9.0, 9.0), Vector2(18.0, 18.0)), false)
			elif sid.begins_with("hardware") and owner_radar._blip_tex.has("hardware"):
				draw_texture_rect(owner_radar._blip_tex["hardware"], Rect2(sp_raw - Vector2(9.0, 9.0), Vector2(18.0, 18.0)), false)
			elif sid.begins_with("cloth") and owner_radar._blip_tex.has("cloth"):
				draw_texture_rect(owner_radar._blip_tex["cloth"], Rect2(sp_raw - Vector2(9.0, 9.0), Vector2(18.0, 18.0)), false)
		for gar_r: Dictionary in WorldGameplayCatalog.GARAGES:
			var gkind_r: String = String(gar_r.get("kind", ""))
			if gkind_r != "pay_n_spray":
				continue
			var gp_raw: Vector2 = owner_radar.world_to_radar(gar_r["center"] as Vector3, p_pos, yaw, anchor)
			if (gp_raw - disc_center).length() > rad - 2.0:
				continue
			if owner_radar._blip_tex.has("spray"):
				draw_texture_rect(owner_radar._blip_tex["spray"], Rect2(gp_raw - Vector2(9.0, 9.0), Vector2(18.0, 18.0)), false)
		var asset_blip_map: Dictionary = {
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
		for prop_r: Dictionary in GameState.properties:
			var pid_r: String = String(prop_r.get("id", ""))
			var p_owned: bool = bool(prop_r.get("owned", false))
			if not p_owned:
				if pid_r == "vercetti_estate":
					continue
				if bool(prop_r.get("requires_shakedown", false)) and not GameState.completed_missions.has("shakedown"):
					continue
				if owner_radar._blip_tex.has("property"):
					var sale_pos: Vector3 = prop_r.get("pos", Vector3.ZERO)
					var sale_raw: Vector2 = owner_radar.world_to_radar(sale_pos, p_pos, yaw, anchor)
					if (sale_raw - disc_center).length() <= rad - 2.0:
						draw_texture_rect(owner_radar._blip_tex["property"], Rect2(sale_raw - Vector2(8.5, 8.5), Vector2(17.0, 17.0)), false)
				continue
			var b_key: String = String(asset_blip_map.get(pid_r, "save"))
			if owner_radar._blip_tex.has(b_key):
				var sv_pos: Vector3 = prop_r.get("pos", Vector3.ZERO) if asset_blip_map.has(pid_r) else prop_r.get("save_pos", prop_r.get("pos", Vector3.ZERO))
				var sv_raw: Vector2 = owner_radar.world_to_radar(sv_pos, p_pos, yaw, anchor)
				if (sv_raw - disc_center).length() <= rad - 2.0:
					draw_texture_rect(owner_radar._blip_tex[b_key], Rect2(sv_raw - Vector2(9.0, 9.0), Vector2(18.0, 18.0)), false)
		if owner_radar._blip_tex.has("cloth") and GameState.active_interior_id == "":
			for od_r: Dictionary in WorldGameplayDirector.OUTFIT_PICKUPS:
				if String(od_r.get("int", "")) != "":
					continue
				var req_m_r: String = String(od_r.get("req_mission", ""))
				if req_m_r != "" and not GameState.completed_missions.has(req_m_r):
					continue
				var req_p_r: String = String(od_r.get("req_prop", ""))
				if req_p_r != "" and not GameState.is_property_owned(req_p_r):
					continue
				var req_a_r: String = String(od_r.get("req_asset", ""))
				if req_a_r != "" and not GameState.completed_assets.has(req_a_r):
					continue
				var cl_raw: Vector2 = owner_radar.world_to_radar(od_r["pos"] as Vector3, p_pos, yaw, anchor)
				if (cl_raw - disc_center).length() <= rad - 2.0:
					draw_texture_rect(owner_radar._blip_tex["cloth"], Rect2(cl_raw - Vector2(8.5, 8.5), Vector2(17.0, 17.0)), false)

		# 4. 当前已解锁剧情联络人图标（自由漫游时显示于盘内或贴合雷达外环边缘）
		if GameState.active_mission_id == "":
			var seen_contacts: Dictionary = {}
			for m: Dictionary in MissionManager.MISSION_CATALOG:
				var mid: String = String(m.get("id", ""))
				if not MissionManager.is_mission_corona_visible(mid):
					continue
				var ltr: String = String(m.get("letter", "L"))
				var spos: Vector3 = m.get("start_pos", Vector3.ZERO)
				var dedup_key: String = "%s_%d_%d" % [ltr, int(roundf(spos.x * 0.2)), int(roundf(spos.z * 0.2))]
				if seen_contacts.has(dedup_key):
					continue
				seen_contacts[dedup_key] = true
				var m_raw: Vector2 = owner_radar.world_to_radar(spos, p_pos, yaw, anchor)
				var m_pt: Vector2 = m_raw if (m_raw - disc_center).length() <= rad - 2.0 else owner_radar.clamp_ray_to_circle(m_raw, anchor, disc_center, rad + 1.0)
				if owner_radar._blip_tex.has(ltr):
					draw_texture_rect(owner_radar._blip_tex[ltr], Rect2(m_pt - Vector2(9.5, 9.5), Vector2(19.0, 19.0)), false)

		# 5. 多目标任务雷达点与主目标/自定义路径点标记（含高低差 ▲ / ▼ / ■ 形状）
		for mb: Dictionary in GameState.mission_blips:
			var mb_pos: Vector3 = mb.get("pos", Vector3.ZERO) as Vector3
			var mb_col: Color = mb.get("color", Color(1.0, 0.90, 0.24)) as Color
			var mb_raw: Vector2 = owner_radar.world_to_radar(mb_pos, p_pos, yaw, anchor)
			var mb_in: bool = (mb_raw - disc_center).length() <= rad - 2.0
			var mb_pt: Vector2 = mb_raw if mb_in else owner_radar.clamp_ray_to_circle(mb_raw, anchor, disc_center, rad + 1.0)
			_draw_elevation_blip(mb_pt, mb_col, mb_pos.y - p_pos.y, 4.1)

		if GameState.has_gps_target:
			var gp_raw: Vector2 = owner_radar.world_to_radar(GameState.gps_target_pos, p_pos, yaw, anchor)
			var in_disc: bool = (gp_raw - disc_center).length() <= rad - 2.0
			var gp: Vector2 = gp_raw if in_disc else owner_radar.clamp_ray_to_circle(gp_raw, anchor, disc_center, rad + 1.0)
			var is_story_obj: bool = (GameState.active_mission_id != "" or GameState.intro_stage in [1, 2])
			var is_custom_wp: bool = (not is_story_obj and not GameState.gps_target_label.begins_with("["))
			if is_custom_wp and owner_radar._waypoint_tex != null:
				draw_texture_rect(owner_radar._waypoint_tex, Rect2(gp - Vector2(9.5, 9.5), Vector2(19.0, 19.0)), false)
			elif is_story_obj or not in_disc:
				var sq_col: Color = GameState.gps_target_color if is_story_obj else Color(1.0, 0.0, 0.90)
				_draw_elevation_blip(gp, sq_col, GameState.gps_target_pos.y - p_pos.y, 4.5)

		# 6. 正北黑底白字 [N] 圆形徽标
		var north_world: Vector3 = p_pos + Vector3(0.0, 0.0, -4000.0)
		var n_pos: Vector2 = owner_radar.clamp_ray_to_circle(owner_radar.world_to_radar(north_world, p_pos, yaw, anchor), anchor, disc_center, rad + 1.0)
		if owner_radar._north_tex != null:
			draw_texture_rect(owner_radar._north_tex, Rect2(n_pos - Vector2(9.5, 9.5), Vector2(19.0, 19.0)), false)
		else:
			draw_circle(n_pos, 9.5, Color.BLACK)
			var f: Font = ThemeDB.fallback_font
			if f != null:
				draw_string(f, n_pos + Vector2(-4.2, 4.2), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)

		# 7. 中心白色立体水滴玩家光标
		var ply_yaw: float = pl.get_facing_yaw()
		var rel_ang: float = yaw - ply_yaw
		if owner_radar._centre_tex != null:
			draw_set_transform(anchor, rel_ang, Vector2.ONE)
			draw_texture_rect(owner_radar._centre_tex, Rect2(Vector2(-8.5, -10.0), Vector2(17.0, 20.0)), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			var tip := Vector2(0.0, -7.8).rotated(rel_ang)
			var lft := Vector2(-5.4, 5.4).rotated(rel_ang)
			var rgt := Vector2(5.4, 5.4).rotated(rel_ang)
			var notch := Vector2(0.0, 2.0).rotated(rel_ang)
			var tri_pts := PackedVector2Array([anchor + tip, anchor + rgt, anchor + notch, anchor + lft])
			draw_colored_polygon(tri_pts, Color.WHITE)
			draw_polyline(PackedVector2Array([tri_pts[0], tri_pts[1], tri_pts[2], tri_pts[3], tri_pts[0]]), Color.BLACK, 2.2, true)

extends Control
class_name MinimapRadar
## 原版《侠盗猎车手：罪恶都市 (1986)》真·透明圆角裁剪经典圆形雷达：
## 底层 Panel(CLIP_CHILDREN_ONLY) 完美圆形裁剪所有岛屿/跑道/建筑/路网/警车视野锥，上层独立绘制霓虹圆环、经典字母任务图标 (L/C/D/V/M)、产业 "$" 与旋转正北 [N]

var _pulse: float = 0.0
var _cur_scale: float = 0.72
var _redraw_accum: float = 0.0

var _clip_panel: Panel = null
var _map_canvas: _RadarMapCanvas = null
var _overlay_canvas: _RadarOverlayCanvas = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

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
	mask_sb.set_corner_radius_all(128)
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


func _process(delta: float) -> void:
	_pulse += delta * 5.0
	if GameState.player != null and is_instance_valid(GameState.player):
		var pl: PlayerController = GameState.player as PlayerController
		var spd: float = absf(pl.current_vehicle.current_speed) if (pl.current_vehicle != null and is_instance_valid(pl.current_vehicle)) else pl.velocity.length()
		var in_air: bool = (pl.current_vehicle != null and is_instance_valid(pl.current_vehicle) and pl.current_vehicle.domain == "air") or pl.global_position.y > 25.0
		var target_scale: float = 0.28 if in_air else lerpf(0.76, 0.38, clampf((spd - 8.0) / 42.0, 0.0, 1.0))
		_cur_scale = lerpf(_cur_scale, target_scale, clampf(delta * 4.5, 0.0, 1.0))
	_redraw_accum += delta
	if _redraw_accum >= 0.033:
		_redraw_accum = 0.0
		if _map_canvas != null:
			_map_canvas.queue_redraw()
		if _overlay_canvas != null:
			_overlay_canvas.queue_redraw()


func world_to_radar(wpos: Vector3, origin: Vector3, cam_yaw: float, center: Vector2) -> Vector2:
	var dx: float = (wpos.x - origin.x) * _cur_scale
	var dz: float = (wpos.z - origin.z) * _cur_scale
	var c: float = cos(cam_yaw)
	var s: float = sin(cam_yaw)
	return center + Vector2(dx * c - dz * s, dx * s + dz * c)


func world_quad_to_radar(x0: float, z0: float, x1: float, z1: float, origin: Vector3, cam_yaw: float, center: Vector2) -> PackedVector2Array:
	return PackedVector2Array([
		world_to_radar(Vector3(x0, 0.0, z0), origin, cam_yaw, center),
		world_to_radar(Vector3(x1, 0.0, z0), origin, cam_yaw, center),
		world_to_radar(Vector3(x1, 0.0, z1), origin, cam_yaw, center),
		world_to_radar(Vector3(x0, 0.0, z1), origin, cam_yaw, center)
	])


func clamp_to_circle(pt: Vector2, center: Vector2, rad: float) -> Vector2:
	var v: Vector2 = pt - center
	var l: float = v.length()
	if l <= rad or l < 0.001:
		return pt
	return center + v * (rad / l)


class _RadarMapCanvas extends Control:
	var owner_radar: MinimapRadar = null

	func _draw() -> void:
		if owner_radar == null:
			return
		var rect_sz: Vector2 = size
		var center: Vector2 = rect_sz * 0.5
		var rad: float = minf(rect_sz.x, rect_sz.y) * 0.5

		# 1. 原版罪恶都市复古青蓝海湾底色
		draw_rect(Rect2(Vector2.ZERO, rect_sz), Color(0.11, 0.34, 0.44, 0.94), true)

		if GameState.player == null or not is_instance_valid(GameState.player):
			return

		var pl: PlayerController = GameState.player as PlayerController
		var p_pos: Vector3 = pl.global_position
		var yaw: float = pl.get_camera_yaw()
		var scale_cur: float = owner_radar._cur_scale

		# 2. 完整罪恶都市群岛地形（全部严格凸四边形，由外层圆形 Panel 像素级无瑕裁剪）
		var land_col := Color(0.28, 0.27, 0.33, 0.96)
		var beach_col := Color(0.74, 0.67, 0.52, 0.94)
		var golf_col := Color(0.22, 0.48, 0.28, 0.96)
		var airport_col := Color(0.23, 0.25, 0.30, 0.96)

		draw_colored_polygon(owner_radar.world_quad_to_radar(-600.0, -520.0, -120.0, 520.0, p_pos, yaw, center), land_col)
		draw_colored_polygon(owner_radar.world_quad_to_radar(-620.0, 520.0, -118.0, 910.0, p_pos, yaw, center), airport_col)
		draw_colored_polygon(owner_radar.world_quad_to_radar(-55.0, -115.0, 75.0, 115.0, p_pos, yaw, center), Color(0.32, 0.35, 0.32, 0.96))
		draw_colored_polygon(owner_radar.world_quad_to_radar(26.0, -224.0, 118.0, -132.0, p_pos, yaw, center), golf_col)
		draw_colored_polygon(owner_radar.world_quad_to_radar(-48.0, -364.0, 68.0, -244.0, p_pos, yaw, center), Color(0.30, 0.30, 0.36, 0.96))
		draw_colored_polygon(owner_radar.world_quad_to_radar(150.0, -520.0, 330.0, 520.0, p_pos, yaw, center), land_col)
		draw_colored_polygon(owner_radar.world_quad_to_radar(330.0, -520.0, 415.0, 520.0, p_pos, yaw, center), beach_col)

		# 埃斯科巴国际机场双跑道
		draw_colored_polygon(owner_radar.world_quad_to_radar(-575.0, 752.0, -155.0, 792.0, p_pos, yaw, center), Color(0.42, 0.44, 0.49, 0.96))
		draw_colored_polygon(owner_radar.world_quad_to_radar(-575.0, 834.0, -155.0, 874.0, p_pos, yaw, center), Color(0.42, 0.44, 0.49, 0.96))

		# 3. 建筑轮廓
		var cull_dist: float = (rad + 45.0) / maxf(scale_cur, 0.25)
		for b: Dictionary in GameState.building_footprints:
			var r: Rect2 = b["rect"]
			if Vector2(r.get_center().x - p_pos.x, r.get_center().y - p_pos.z).length() > cull_dist:
				continue
			if r.size.x < 1.0 or r.size.y < 1.0:
				continue
			draw_colored_polygon(owner_radar.world_quad_to_radar(r.position.x, r.position.y, r.end.x, r.end.y, p_pos, yaw, center), Color(0.37, 0.35, 0.44, 0.92))

		# 4. 道路与跨海大桥
		var rw_px: float = maxf(2.8, 18.0 * scale_cur)
		for seg: Dictionary in GameState.road_segments:
			var a2: Vector2 = owner_radar.world_to_radar(Vector3(seg["a"].x, 0.0, seg["a"].y), p_pos, yaw, center)
			var b2: Vector2 = owner_radar.world_to_radar(Vector3(seg["b"].x, 0.0, seg["b"].y), p_pos, yaw, center)
			draw_line(a2, b2, Color(0.10, 0.09, 0.14, 0.85), rw_px + 2.0)
			draw_line(a2, b2, Color(0.58, 0.58, 0.65, 0.96), rw_px)

		# 4b. 警方最后目击搜索圈
		if GameState.wanted_level > 0 and GameState.wanted_flashing and GameState.last_seen_crime_pos != Vector3.ZERO:
			var lkp: Vector2 = owner_radar.world_to_radar(GameState.last_seen_crime_pos, p_pos, yaw, center)
			var search_r: float = maxf(16.0, 44.0 * scale_cur)
			draw_circle(lkp, search_r, Color(0.20, 0.56, 1.0, 0.14))
			draw_arc(lkp, search_r, 0.0, TAU, 24, Color(0.40, 0.78, 1.0, 0.55), 1.5, true)

		# 5. GPS 路线
		if GameState.has_gps_target:
			var route_3d: PackedVector3Array = GameState.compute_gps_route(p_pos)
			if route_3d.size() >= 2:
				var route_2d := PackedVector2Array()
				for wp: Vector3 in route_3d:
					route_2d.append(owner_radar.world_to_radar(wp, p_pos, yaw, center))
				draw_polyline(route_2d, Color(0.08, 0.03, 0.10, 0.92), 5.8, true)
				draw_polyline(route_2d, GameState.gps_target_color, 3.2, true)

		# 6. 车辆、警车视野锥与 NPC
		var entity_range: float = (rad + 20.0) / maxf(scale_cur, 0.25)
		var tree: SceneTree = get_tree()
		if tree != null:
			var pulse: float = owner_radar._pulse
			var cone_col: Color = Color(1.0, 0.22, 0.34, 0.22) if sin(pulse * 2.5) > 0.0 else Color(0.22, 0.62, 1.0, 0.22)
			for v_node: Node in tree.get_nodes_in_group("vehicles"):
				var v: VehicleActor = v_node as VehicleActor
				if v == null or not is_instance_valid(v) or v.is_destroyed or v == pl.current_vehicle:
					continue
				if v.global_position.distance_to(p_pos) > entity_range:
					continue
				var vp: Vector2 = owner_radar.world_to_radar(v.global_position, p_pos, yaw, center)
				if v.ai_mode in ["POLICE_PURSUIT", "POLICE_ROADBLOCK", "POLICE_MARINE"] or (GameState.wanted_level > 0 and v.is_police):
					if GameState.wanted_level > 0:
						_draw_vision_cone(v.global_position, -v.global_transform.basis.z, 54.0, 38.0, p_pos, yaw, center, cone_col)
					var cop_col: Color = Color(1.0, 0.18, 0.26) if sin(pulse * 2.5) > 0.0 else Color(0.22, 0.58, 1.0)
					draw_circle(vp, 4.4, cop_col)
				elif v.is_police and v.has_ai_driver:
					draw_circle(vp, 3.2, Color(0.26, 0.68, 1.0, 0.92))
				elif v.domain == "air":
					draw_circle(vp, 4.0, Color(1.0, 0.80, 0.24, 0.95))
				elif v.domain == "water":
					draw_circle(vp, 3.5, Color(0.14, 0.96, 0.92, 0.92))
				else:
					draw_circle(vp, 2.2, Color(0.86, 0.92, 0.98, 0.72))

			for c_node: Node in tree.get_nodes_in_group("police_units"):
				var cop: NpcActor = c_node as NpcActor
				if cop == null or not is_instance_valid(cop) or cop.is_dead:
					continue
				if cop.global_position.distance_to(p_pos) <= entity_range:
					var cp2: Vector2 = owner_radar.world_to_radar(cop.global_position, p_pos, yaw, center)
					if GameState.wanted_level > 0:
						var ccol: Color = Color(0.22, 0.58, 1.0) if sin(pulse * 2.5) <= 0.0 else Color(1.0, 0.20, 0.28)
						draw_circle(cp2, 3.4, ccol)
					else:
						draw_circle(cp2, 2.7, Color(0.28, 0.70, 1.0, 0.90))

			for rb_node: Node in tree.get_nodes_in_group("police_roadblocks"):
				var rb: PoliceRoadblock = rb_node as PoliceRoadblock
				if rb != null and is_instance_valid(rb) and rb.global_position.distance_to(p_pos) <= entity_range:
					var rb_p: Vector2 = owner_radar.world_to_radar(rb.global_position, p_pos, yaw, center)
					draw_circle(rb_p, 4.2, Color(1.0, 0.80, 0.14, 0.95))

	func _draw_vision_cone(origin_3d: Vector3, fwd_3d: Vector3, range_m: float, half_deg: float, p_pos: Vector3, cam_yaw: float, center: Vector2, col: Color) -> void:
		var flat_f := Vector3(fwd_3d.x, 0.0, fwd_3d.z)
		if flat_f.length() < 0.05:
			return
		flat_f = flat_f.normalized()
		var pts := PackedVector2Array([owner_radar.world_to_radar(origin_3d, p_pos, cam_yaw, center)])
		var steps: int = 6
		for i: int in range(steps + 1):
			var t: float = float(i) / float(steps)
			var ang: float = deg_to_rad(lerpf(-half_deg, half_deg, t))
			var dir_w: Vector3 = flat_f.rotated(Vector3.UP, ang)
			pts.append(owner_radar.world_to_radar(origin_3d + dir_w * range_m, p_pos, cam_yaw, center))
		draw_colored_polygon(pts, col)


class _RadarOverlayCanvas extends Control:
	var owner_radar: MinimapRadar = null

	func _draw() -> void:
		if owner_radar == null:
			return
		var rect_sz: Vector2 = size
		var center: Vector2 = rect_sz * 0.5
		var rad: float = minf(rect_sz.x, rect_sz.y) * 0.5 - 6.0
		var pulse: float = owner_radar._pulse

		# 1. 原版罪恶都市圆形双层霓虹外环（四角完全透明，绝无黑色方框！）
		var ring_col: Color = (
			(Color(1.0, 0.18, 0.30, 0.96) if sin(pulse * 2.4) > 0.0 else Color(0.22, 0.58, 1.0, 0.96))
			if GameState.wanted_level > 0
			else Color(1.0, 0.38, 0.78, 0.92)
		)
		draw_arc(center, rad + 1.5, 0.0, TAU, 64, Color(0.05, 0.03, 0.09, 0.96), 5.0, true)
		draw_arc(center, rad + 0.5, 0.0, TAU, 64, ring_col, 2.2, true)
		draw_arc(center, rad - 2.2, 0.0, TAU, 64, Color(0.16, 0.92, 0.96, 0.36), 1.2, true)

		if GameState.player == null or not is_instance_valid(GameState.player):
			return

		var pl: PlayerController = GameState.player as PlayerController
		var p_pos: Vector3 = pl.global_position
		var yaw: float = pl.get_camera_yaw()
		var font: Font = ThemeDB.fallback_font

		# 2. 敌对目标红点（边缘锁定）
		var tree: SceneTree = get_tree()
		if tree != null:
			for e_node: Node in tree.get_nodes_in_group("enemies"):
				var en: NpcActor = e_node as NpcActor
				if en == null or not is_instance_valid(en) or en.is_dead:
					continue
				if en.global_position.distance_to(p_pos) <= 360.0:
					var ep: Vector2 = owner_radar.clamp_to_circle(owner_radar.world_to_radar(en.global_position, p_pos, yaw, center), center, rad - 5.0)
					draw_circle(ep, 4.4, Color(0.06, 0.02, 0.02))
					draw_circle(ep, 3.1, Color(1.0, 0.22, 0.26))

		# 3. 喷漆行 [S] & 海景酒店安全屋 [⌂]
		for shop: Dictionary in GameState.shop_markers:
			var sid: String = String(shop["id"])
			if sid == "sky_elevator" and float(shop["pos"].y) > 10.0:
				continue
			var sp_raw: Vector2 = owner_radar.world_to_radar(shop["pos"], p_pos, yaw, center)
			var is_major: bool = sid in ["pay_n_spray", "safehouse"]
			if not is_major and sp_raw.distance_to(center) > rad - 6.0:
				continue
			var sp: Vector2 = owner_radar.clamp_to_circle(sp_raw, center, rad - 6.0)
			if sid == "pay_n_spray":
				draw_circle(sp, 7.2, Color(0.05, 0.06, 0.10, 0.96))
				draw_arc(sp, 6.8, 0.0, TAU, 16, Color(0.22, 0.92, 1.0), 1.6, true)
				if font != null:
					draw_string(font, sp + Vector2(-3.5, 3.8), "S", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
			elif sid == "safehouse":
				draw_circle(sp, 7.2, Color(0.14, 0.03, 0.12, 0.96))
				draw_arc(sp, 6.8, 0.0, TAU, 16, Color(1.0, 0.36, 0.82), 1.8, true)
				if font != null:
					draw_string(font, sp + Vector2(-3.8, 3.6), "⌂", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.72, 0.92))
			else:
				draw_circle(sp, 4.4, Color(0.05, 0.06, 0.10, 0.92))
				draw_circle(sp, 3.0, shop["color"])

		# 4. 9大罪恶都市产业 "$" 图标
		for prop: Dictionary in GameState.properties:
			if String(prop["id"]) == "ocean_view_hotel":
				continue
			var pp_raw: Vector2 = owner_radar.world_to_radar(prop["pos"], p_pos, yaw, center)
			if pp_raw.distance_to(center) > rad * 1.45:
				continue
			var pp: Vector2 = owner_radar.clamp_to_circle(pp_raw, center, rad - 6.0)
			var p_owned: bool = bool(prop["owned"])
			var p_col: Color = Color(1.0, 0.36, 0.80) if p_owned else Color(0.22, 0.98, 0.46)
			draw_circle(pp, 6.4, Color(0.04, 0.06, 0.08, 0.94))
			draw_arc(pp, 6.0, 0.0, TAU, 16, p_col, 1.5, true)
			if font != null:
				draw_string(font, pp + Vector2(-3.2, 3.8), "$", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, p_col)

		# 5. 经典原版字母任务图标 (L / C / D / V / M) — 仅锁定最近 2 个未接主线到圆环边缘，彻底告别边缘堆叠拥挤
		if GameState.active_mission_id == "" and GameState.mission_manager != null:
			var m_list: Array[Dictionary] = []
			for m: Dictionary in MissionManager.MISSION_CATALOG:
				var mid_k: String = String(m.get("id", ""))
				if GameState.completed_missions.has(mid_k):
					continue
				m_list.append({"m": m, "d": p_pos.distance_to(m["start_pos"])})
			m_list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["d"]) < float(b["d"]))
			var rim_drawn: int = 0
			for item_m: Dictionary in m_list:
				var m: Dictionary = item_m["m"]
				var mp_raw: Vector2 = owner_radar.world_to_radar(m["start_pos"], p_pos, yaw, center)
				var on_rim: bool = mp_raw.distance_to(center) > rad - 5.0
				if on_rim:
					if rim_drawn >= 2:
						continue
					rim_drawn += 1
				var mp: Vector2 = owner_radar.clamp_to_circle(mp_raw, center, rad - 4.0)
				var mcol: Color = m["color"]
				var letter: String = String(m.get("letter", "V"))
				draw_circle(mp, 8.0, Color(0.05, 0.04, 0.08, 0.96))
				draw_arc(mp, 7.6, 0.0, TAU, 18, mcol, 1.8, true)
				if font != null:
					draw_string(font, mp + Vector2(-3.8, 4.2), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, mcol)

		# 6. 兰斯·万斯拍档光点
		if GameState.partner_actor != null and is_instance_valid(GameState.partner_actor) and GameState.is_partner_active():
			var pt_actor: Node3D = GameState.partner_actor as Node3D
			if pt_actor.visible:
				var lp: Vector2 = owner_radar.clamp_to_circle(owner_radar.world_to_radar(pt_actor.global_position, p_pos, yaw, center), center, rad - 6.0)
				draw_circle(lp, 5.4, Color(0.05, 0.05, 0.10, 0.96))
				draw_circle(lp, 3.8, Color(0.24, 0.92, 1.0))

		# 7. GPS 脉冲目的点
		if GameState.has_gps_target:
			var gp: Vector2 = owner_radar.clamp_to_circle(owner_radar.world_to_radar(GameState.gps_target_pos, p_pos, yaw, center), center, rad - 4.0)
			var pulse_r: float = 5.4 + sin(pulse) * 1.6
			draw_circle(gp, pulse_r + 1.8, Color(0.05, 0.04, 0.08, 0.94))
			draw_circle(gp, pulse_r, GameState.gps_target_color)
			draw_circle(gp, 2.3, Color.WHITE)

		# 8. 中心汤米白色高亮玩家箭头
		var arrow_outline := PackedVector2Array([center + Vector2(0.0, -10.5), center + Vector2(8.0, 8.0), center + Vector2(-8.0, 8.0)])
		var arrow_pts := PackedVector2Array([center + Vector2(0.0, -8.5), center + Vector2(6.0, 6.2), center + Vector2(0.0, 3.0), center + Vector2(-6.0, 6.2)])
		draw_colored_polygon(arrow_outline, Color(0.04, 0.03, 0.06, 0.98))
		draw_colored_polygon(arrow_pts, Color(0.98, 0.98, 1.0))

		# 9. 外环旋转正北 [N] 圆章
		var north_world: Vector3 = p_pos + Vector3(0.0, 0.0, -2400.0)
		var north_pt: Vector2 = owner_radar.clamp_to_circle(owner_radar.world_to_radar(north_world, p_pos, yaw, center), center, rad + 1.5)
		draw_circle(north_pt, 9.0, Color(0.05, 0.04, 0.09, 0.98))
		draw_arc(north_pt, 8.6, 0.0, TAU, 18, Color(1.0, 0.42, 0.80, 0.95), 1.6, true)
		if font != null:
			draw_string(font, north_pt + Vector2(-4.4, 4.4), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)

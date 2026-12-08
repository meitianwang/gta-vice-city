extends RefCounted
## 前端与暂停菜单按钮、分页标签及列表行绘制组件

const COL_PINK := Color(0.991, 0.212, 0.456, 1.0)
const COL_PINK_SOFT := Color(0.952, 0.345, 0.565, 0.95)
const COL_PINK_HOVER := Color(0.991, 0.212, 0.456, 0.62)
const COL_TEAL_SHADOW := Color(0.000, 0.337, 0.474, 0.96)
const COL_TEAL_FOOTER := Color(0.000, 0.365, 0.485, 0.92)
const COL_TEAL_TEXT := Color(0.000, 0.231, 0.356, 1.0)
const COL_TEAL_SUB := Color(0.025, 0.385, 0.505, 0.92)
const COL_TEAL_HEADER := Color(0.000, 0.355, 0.475, 0.90)
const COL_SLOT_A := Color(1.000, 1.000, 1.000, 0.74)
const COL_SLOT_B := Color(1.000, 1.000, 1.000, 0.89)
const COL_FROSTED_IDLE := Color(1.000, 1.000, 1.000, 0.72)
const COL_CONF_PANEL := Color(1.000, 1.000, 1.000, 0.56)
const COL_CONF_IDLE := Color(1.000, 1.000, 1.000, 0.54)


static var _cjk_font_cache: Font = null


static func clear_cache() -> void:
	_cjk_font_cache = null


static func load_cjk_base_font() -> Font:
	if _cjk_font_cache != null:
		return _cjk_font_cache
	var candidates: Array[String] = [
		"/System/Library/Fonts/STHeiti Medium.ttc",
		"/System/Library/Fonts/STHeiti Light.ttc",
		"C:/Windows/Fonts/msyhbd.ttc",
		"C:/Windows/Fonts/msyh.ttc",
		"C:/Windows/Fonts/simhei.ttf",
		"/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc"
	]
	for p: String in candidates:
		if FileAccess.file_exists(p):
			var ff := FontFile.new()
			if ff.load_dynamic_font(p) == OK:
				ff.fallbacks = [ThemeDB.fallback_font]
				_cjk_font_cache = ff
				return ff
	var sys_f := SystemFont.new()
	sys_f.font_names = PackedStringArray(["STHeiti", "Heiti SC", "Microsoft YaHei", "SimHei", "Sans-Serif"])
	sys_f.fallbacks = [ThemeDB.fallback_font]
	_cjk_font_cache = sys_f
	return sys_f


class SlantButton extends Control:
	signal hovered(btn_index: int)
	signal unhovered(btn_index: int)
	signal activated(btn_index: int)

	var btn_index: int = 0
	var title_text: String = ""
	var mask_tex: Texture2D = null
	var display_font: Font = null
	var font_size: int = 34
	var is_selected: bool = false
	var is_panel_locked: bool = false
	var is_hovered: bool = false
	var align_center: bool = false
	var use_frosted_idle: bool = false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _notification(what: int) -> void:
		if what == NOTIFICATION_MOUSE_ENTER:
			is_hovered = true
			queue_redraw()
			hovered.emit(btn_index)
		elif what == NOTIFICATION_MOUSE_EXIT:
			is_hovered = false
			queue_redraw()
			unhovered.emit(btn_index)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				activated.emit(btn_index)
				accept_event()

	func _draw_slant_shape(offset: Vector2, col: Color) -> void:
		if mask_tex != null:
			draw_texture_rect(mask_tex, Rect2(offset, size), false, col)
		else:
			var skew: float = 14.0
			var pts := PackedVector2Array([
				Vector2(skew, 0.0) + offset,
				Vector2(size.x, 0.0) + offset,
				Vector2(size.x - skew, size.y) + offset,
				Vector2(0.0, size.y) + offset
			])
			draw_colored_polygon(pts, col)

	func _draw() -> void:
		var fnt: Font = display_font if display_font != null else ThemeDB.fallback_font
		var active_bg: bool = is_selected or is_panel_locked
		if active_bg:
			var fill_col: Color = COL_PINK if (is_selected or is_hovered) else COL_PINK_SOFT
			_draw_slant_shape(Vector2(5.0, 5.0), COL_TEAL_SHADOW)
			_draw_slant_shape(Vector2.ZERO, fill_col)
		elif is_hovered:
			var hover_fill: Color = COL_PINK if use_frosted_idle else COL_PINK_HOVER
			_draw_slant_shape(Vector2(4.0, 4.0), COL_TEAL_SHADOW)
			_draw_slant_shape(Vector2.ZERO, hover_fill)
		elif use_frosted_idle:
			_draw_slant_shape(Vector2.ZERO, COL_CONF_IDLE)

		var ascent: float = fnt.get_ascent(font_size)
		var descent: float = fnt.get_descent(font_size)
		var baseline_y: float = (size.y + ascent - descent) * 0.5 - 1.0
		var align_mode: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER if align_center else HORIZONTAL_ALIGNMENT_LEFT
		var pad_x: float = 0.0 if align_center else 24.0
		var max_w: float = size.x - pad_x * 1.35

		if active_bg or is_hovered:
			draw_string(fnt, Vector2(pad_x, baseline_y), title_text, align_mode, max_w, font_size, Color.WHITE)
		elif use_frosted_idle:
			draw_string(fnt, Vector2(pad_x, baseline_y), title_text, align_mode, max_w, font_size, COL_TEAL_TEXT)
		else:
			draw_string(fnt, Vector2(pad_x + 3.5, baseline_y + 3.5), title_text, align_mode, max_w, font_size, COL_TEAL_SHADOW)
			draw_string(fnt, Vector2(pad_x, baseline_y), title_text, align_mode, max_w, font_size, Color.WHITE)


class TabChipButton extends Control:
	signal clicked(tab_idx: int)

	var tab_idx: int = 0
	var title_text: String = ""
	var display_font: Font = null
	var font_size: int = 20
	var is_active: bool = false
	var _hovered: bool = false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _notification(what: int) -> void:
		if what == NOTIFICATION_MOUSE_ENTER:
			_hovered = true
			queue_redraw()
		elif what == NOTIFICATION_MOUSE_EXIT:
			_hovered = false
			queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				clicked.emit(tab_idx)
				accept_event()

	func _draw() -> void:
		var fnt: Font = display_font if display_font != null else ThemeDB.fallback_font
		if is_active:
			draw_rect(Rect2(Vector2(4.0, 4.0), size), COL_TEAL_SHADOW, true)
			draw_rect(Rect2(Vector2.ZERO, size), COL_PINK, true)
		elif _hovered:
			draw_rect(Rect2(Vector2(3.0, 3.0), size), COL_TEAL_SHADOW, true)
			draw_rect(Rect2(Vector2.ZERO, size), COL_PINK_HOVER, true)
		else:
			draw_rect(Rect2(Vector2.ZERO, size), COL_FROSTED_IDLE, true)

		var baseline_y: float = (size.y + fnt.get_ascent(font_size) - fnt.get_descent(font_size)) * 0.5 - 1.0
		var t_col: Color = Color.WHITE if (is_active or _hovered) else COL_TEAL_TEXT
		draw_string(fnt, Vector2(0.0, baseline_y), title_text, HORIZONTAL_ALIGNMENT_CENTER, size.x, font_size, t_col)


class MenuListRow extends Control:
	signal row_hovered(row_idx: int)
	signal row_activated(row_idx: int)
	signal row_stepped(row_idx: int, step_dir: int)
	signal row_scrubbed(row_idx: int, normalized_val: float)

	var row_idx: int = 0
	var row_kind: String = "action" # choice | slider | save_slot | stat | brief | action | keybind | header
	var label_text: String = ""
	var sub_text: String = ""
	var value_text: String = ""
	var right_sub_text: String = ""
	var slider_ratio: float = 0.5
	var accent_color: Color = COL_PINK
	var is_selected: bool = false
	var is_interactive: bool = true
	var body_font: Font = null
	var arrow_tex: Texture2D = null
	var slider_bar_tex: Texture2D = null
	var slider_thumb_tex: Texture2D = null
	var _dragging_slider: bool = false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_PASS

	func _notification(what: int) -> void:
		if what == NOTIFICATION_MOUSE_ENTER and is_interactive:
			row_hovered.emit(row_idx)

	func _slider_rect() -> Rect2:
		var sw: float = clampf(size.x * 0.30, 160.0, 290.0)
		return Rect2(Vector2(size.x - sw - 92.0, (size.y - 16.0) * 0.5), Vector2(sw, 16.0))

	func _update_slider_from_x(mx: float) -> void:
		var sr: Rect2 = _slider_rect()
		var ratio: float = clampf((mx - sr.position.x) / maxf(sr.size.x, 1.0), 0.0, 1.0)
		row_scrubbed.emit(row_idx, ratio)

	func _gui_input(event: InputEvent) -> void:
		if not is_interactive:
			return
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					row_hovered.emit(row_idx)
					if row_kind == "slider":
						var sr: Rect2 = _slider_rect().grow(12.0)
						if sr.has_point(mb.position):
							_dragging_slider = true
							_update_slider_from_x(mb.position.x)
							accept_event()
							return
					elif row_kind == "choice":
						var right_zone_x: float = size.x * 0.54
						var mid_x: float = (right_zone_x + size.x - 18.0) * 0.5
						if mb.position.x >= right_zone_x:
							row_stepped.emit(row_idx, -1 if mb.position.x < mid_x else 1)
							accept_event()
							return
						row_stepped.emit(row_idx, 1)
						accept_event()
						return
					row_activated.emit(row_idx)
					accept_event()
				else:
					_dragging_slider = false
		elif event is InputEventMouseMotion and _dragging_slider and row_kind == "slider":
			var mm: InputEventMouseMotion = event as InputEventMouseMotion
			_update_slider_from_x(mm.position.x)
			accept_event()

	func _draw() -> void:
		var fnt: Font = body_font if body_font != null else ThemeDB.fallback_font
		var bg: Color = COL_SLOT_A if (row_idx % 2 == 0) else COL_SLOT_B
		if row_kind == "header":
			draw_rect(Rect2(Vector2.ZERO, size), COL_TEAL_HEADER, true)
			draw_rect(Rect2(Vector2(0.0, size.y - 2.0), Vector2(size.x, 2.0)), COL_PINK, true)
			var h_fs: int = 19
			var h_by: float = (size.y + fnt.get_ascent(h_fs) - fnt.get_descent(h_fs)) * 0.5
			draw_string(fnt, Vector2(18.0, h_by), label_text, HORIZONTAL_ALIGNMENT_LEFT, size.x * 0.62, h_fs, Color.WHITE)
			if value_text != "":
				draw_string(fnt, Vector2(size.x * 0.48, h_by), value_text, HORIZONTAL_ALIGNMENT_RIGHT, size.x * 0.52 - 18.0, h_fs, Color(1.0, 0.86, 0.93))
			return

		var active_sel: bool = is_selected and is_interactive
		if active_sel:
			draw_rect(Rect2(Vector2(4.0, 4.0), size), COL_TEAL_SHADOW, true)
			draw_rect(Rect2(Vector2.ZERO, size), COL_PINK, true)
		else:
			draw_rect(Rect2(Vector2.ZERO, size), bg, true)

		var fs: int = 19
		var by: float = (size.y + fnt.get_ascent(fs) - fnt.get_descent(fs)) * 0.5
		var fg: Color = Color.WHITE if active_sel else COL_TEAL_TEXT
		var sub_col: Color = Color(1.0, 0.93, 0.97, 0.96) if active_sel else COL_TEAL_SUB

		if row_kind == "save_slot":
			draw_rect(Rect2(Vector2(0.0, 0.0), Vector2(6.0, size.y)), Color.WHITE if active_sel else accent_color, true)
			draw_string(fnt, Vector2(20.0, 27.0), label_text, HORIZONTAL_ALIGNMENT_LEFT, size.x * 0.62, 19, fg)
			draw_string(fnt, Vector2(20.0, 50.0), sub_text, HORIZONTAL_ALIGNMENT_LEFT, size.x * 0.65, 14, sub_col)
			if value_text != "":
				draw_string(fnt, Vector2(size.x * 0.56, 27.0), value_text, HORIZONTAL_ALIGNMENT_RIGHT, size.x * 0.44 - 18.0, 17, fg)
			if right_sub_text != "":
				draw_string(fnt, Vector2(size.x * 0.56, 50.0), right_sub_text, HORIZONTAL_ALIGNMENT_RIGHT, size.x * 0.44 - 18.0, 14, sub_col)
			return

		if row_kind == "brief":
			var tag_col: Color = Color.WHITE if active_sel else COL_PINK
			draw_rect(Rect2(Vector2(0.0, 0.0), Vector2(5.0, size.y)), tag_col if active_sel else accent_color, true)
			draw_string(fnt, Vector2(18.0, 22.0), label_text, HORIZONTAL_ALIGNMENT_LEFT, size.x - 150.0, 15, tag_col)
			draw_string(fnt, Vector2(size.x - 156.0, 22.0), value_text, HORIZONTAL_ALIGNMENT_RIGHT, 138.0, 14, sub_col)
			draw_multiline_string(fnt, Vector2(18.0, 45.0), sub_text, HORIZONTAL_ALIGNMENT_LEFT, size.x - 36.0, 16, 2, fg)
			return

		draw_string(fnt, Vector2(22.0, by), label_text, HORIZONTAL_ALIGNMENT_LEFT, size.x * 0.52, fs, fg)

		if row_kind == "choice":
			var zone_l: float = size.x * 0.56
			var zone_r: float = size.x - 20.0
			var arrow_sz: float = 20.0
			var ay: float = (size.y - arrow_sz) * 0.5
			if arrow_tex != null:
				draw_texture_rect(arrow_tex, Rect2(Vector2(zone_l, ay), Vector2(arrow_sz, arrow_sz)), false, fg)
				draw_texture_rect(arrow_tex, Rect2(Vector2(zone_r, ay), Vector2(-arrow_sz, arrow_sz)), false, fg)
			else:
				draw_string(fnt, Vector2(zone_l, by), "<", HORIZONTAL_ALIGNMENT_LEFT, 24.0, fs, fg)
				draw_string(fnt, Vector2(zone_r - 18.0, by), ">", HORIZONTAL_ALIGNMENT_RIGHT, 24.0, fs, fg)
			draw_string(fnt, Vector2(zone_l + 26.0, by), value_text, HORIZONTAL_ALIGNMENT_CENTER, (zone_r - zone_l) - 52.0, fs, fg)
		elif row_kind == "slider":
			var sr: Rect2 = _slider_rect()
			var track_bg: Color = Color(0.38, 0.04, 0.16, 0.42) if active_sel else Color(0.00, 0.28, 0.38, 0.24)
			draw_rect(sr, track_bg, true)
			var fill_w: float = sr.size.x * clampf(slider_ratio, 0.0, 1.0)
			var bar_col: Color = Color.WHITE if active_sel else COL_PINK
			draw_rect(Rect2(sr.position, Vector2(fill_w, sr.size.y)), bar_col, true)
			var tx: float = sr.position.x + fill_w
			if slider_thumb_tex != null:
				var th_tint: Color = Color.WHITE if active_sel else COL_TEAL_TEXT
				draw_texture_rect(slider_thumb_tex, Rect2(Vector2(tx - 10.0, sr.position.y - 4.0), Vector2(20.0, sr.size.y + 8.0)), false, th_tint)
			else:
				draw_rect(Rect2(Vector2(tx - 5.0, sr.position.y - 4.0), Vector2(10.0, sr.size.y + 8.0)), bar_col, true)
			draw_string(fnt, Vector2(sr.end.x + 10.0, by), value_text, HORIZONTAL_ALIGNMENT_RIGHT, 72.0, 17, fg)
		elif row_kind == "stat" or row_kind == "keybind":
			var val_col: Color = Color.WHITE if active_sel else (COL_PINK if row_kind == "keybind" else COL_TEAL_TEXT)
			draw_string(fnt, Vector2(size.x * 0.50, by), value_text, HORIZONTAL_ALIGNMENT_RIGHT, size.x * 0.50 - 22.0, fs, val_col)
		elif row_kind == "action" and value_text != "":
			draw_string(fnt, Vector2(size.x * 0.50, by), value_text, HORIZONTAL_ALIGNMENT_RIGHT, size.x * 0.50 - 22.0, fs, fg)

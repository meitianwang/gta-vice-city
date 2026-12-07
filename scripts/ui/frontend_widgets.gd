extends RefCounted
## 1986 罪恶都市前端与暂停菜单斜切梯形按钮、分页标签与交互式设置/存档行绘制组件

const COL_PINK := Color(0.991, 0.212, 0.456, 1.0)
const COL_PINK_SOFT := Color(0.913, 0.340, 0.580, 0.90)
const COL_TEAL_SHADOW := Color(0.000, 0.337, 0.474, 0.98)
const COL_TEAL_FOOTER := Color(0.000, 0.441, 0.526, 1.0)
const COL_SLOT_A := Color(0.062, 0.062, 0.062, 0.88)
const COL_SLOT_B := Color(0.016, 0.016, 0.016, 0.94)


static func load_cjk_base_font() -> Font:
	var candidates: Array[String] = [
		"/System/Library/Fonts/STHeiti Medium.ttc",
		"/System/Library/Fonts/STHeiti Light.ttc",
		"C:/Windows/Fonts/msyh.ttc",
		"C:/Windows/Fonts/msyhbd.ttc",
		"C:/Windows/Fonts/simhei.ttf",
		"/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc"
	]
	for p: String in candidates:
		if FileAccess.file_exists(p):
			var ff := FontFile.new()
			if ff.load_dynamic_font(p) == OK:
				ff.fallbacks = [ThemeDB.fallback_font]
				return ff
	var sys_f := SystemFont.new()
	sys_f.font_names = PackedStringArray(["STHeiti", "Heiti SC", "Microsoft YaHei", "SimHei", "Sans-Serif"])
	sys_f.fallbacks = [ThemeDB.fallback_font]
	return sys_f


class SlantButton extends Control:
	signal hovered(btn_index: int)
	signal activated(btn_index: int)

	var btn_index: int = 0
	var title_text: String = ""
	var mask_tex: Texture2D = null
	var display_font: Font = null
	var font_size: int = 34
	var is_selected: bool = false
	var is_panel_locked: bool = false
	var align_center: bool = false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _notification(what: int) -> void:
		if what == NOTIFICATION_MOUSE_ENTER:
			hovered.emit(btn_index)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				activated.emit(btn_index)
				accept_event()

	func _draw() -> void:
		var fnt: Font = display_font if display_font != null else ThemeDB.fallback_font
		var active_bg: bool = is_selected or is_panel_locked
		if active_bg:
			var fill_col: Color = COL_PINK if is_selected else COL_PINK_SOFT
			if mask_tex != null:
				draw_texture_rect(mask_tex, Rect2(Vector2(6.0, 6.0), size), false, COL_TEAL_SHADOW)
				draw_texture_rect(mask_tex, Rect2(Vector2.ZERO, size), false, fill_col)
			else:
				var skew: float = 14.0
				var pts_sh := PackedVector2Array([
					Vector2(skew + 6.0, 6.0), Vector2(size.x + 6.0, 6.0),
					Vector2(size.x - skew + 6.0, size.y + 6.0), Vector2(6.0, size.y + 6.0)
				])
				var pts_fg := PackedVector2Array([
					Vector2(skew, 0.0), Vector2(size.x, 0.0),
					Vector2(size.x - skew, size.y), Vector2(0.0, size.y)
				])
				draw_colored_polygon(pts_sh, COL_TEAL_SHADOW)
				draw_colored_polygon(pts_fg, fill_col)

		var ascent: float = fnt.get_ascent(font_size)
		var descent: float = fnt.get_descent(font_size)
		var baseline_y: float = (size.y + ascent - descent) * 0.5 - 1.0
		var align_mode: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER if align_center else HORIZONTAL_ALIGNMENT_LEFT
		var pad_x: float = 0.0 if align_center else 26.0
		var max_w: float = size.x - pad_x * 1.4
		var sh_offset: Vector2 = Vector2(2.5, 2.5) if active_bg else Vector2(3.5, 3.5)
		var sh_col: Color = Color(0.0, 0.14, 0.22, 0.92) if active_bg else COL_TEAL_SHADOW
		draw_string(fnt, Vector2(pad_x, baseline_y) + sh_offset, title_text, align_mode, max_w, font_size, sh_col)
		draw_string(fnt, Vector2(pad_x, baseline_y), title_text, align_mode, max_w, font_size, Color.WHITE)


class TabChipButton extends Control:
	signal clicked(tab_idx: int)

	var tab_idx: int = 0
	var title_text: String = ""
	var display_font: Font = null
	var font_size: int = 22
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
			draw_rect(Rect2(Vector2(3.0, 3.0), size), COL_TEAL_SHADOW, true)
			draw_rect(Rect2(Vector2.ZERO, size), COL_PINK, true)
		elif _hovered:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.22, 0.30, 0.85), true)
		else:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.05, 0.08, 0.72), true)
		draw_rect(Rect2(Vector2(0.0, size.y - 3.0), Vector2(size.x, 3.0)), Color.WHITE if is_active else COL_PINK, true)
		var baseline_y: float = (size.y + fnt.get_ascent(font_size) - fnt.get_descent(font_size)) * 0.5 - 1.0
		var t_col: Color = Color.WHITE if (is_active or _hovered) else Color(0.84, 0.92, 0.96, 0.92)
		draw_string(fnt, Vector2(2.0, baseline_y + 2.0), title_text, HORIZONTAL_ALIGNMENT_CENTER, size.x, font_size, Color(0.0, 0.14, 0.20, 0.9))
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
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _notification(what: int) -> void:
		if what == NOTIFICATION_MOUSE_ENTER and is_interactive:
			row_hovered.emit(row_idx)

	func _slider_rect() -> Rect2:
		var sw: float = clampf(size.x * 0.30, 160.0, 290.0)
		return Rect2(Vector2(size.x - sw - 92.0, (size.y - 18.0) * 0.5), Vector2(sw, 18.0))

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
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.0, 0.25, 0.35, 0.92), true)
			draw_rect(Rect2(Vector2(0.0, size.y - 2.0), Vector2(size.x, 2.0)), COL_PINK, true)
			var h_fs: int = 19
			var h_by: float = (size.y + fnt.get_ascent(h_fs) - fnt.get_descent(h_fs)) * 0.5
			draw_string(fnt, Vector2(18.0, h_by), label_text, HORIZONTAL_ALIGNMENT_LEFT, size.x * 0.62, h_fs, Color.WHITE)
			if value_text != "":
				draw_string(fnt, Vector2(size.x * 0.48, h_by), value_text, HORIZONTAL_ALIGNMENT_RIGHT, size.x * 0.52 - 18.0, h_fs, Color(1.0, 0.78, 0.90))
			return

		if is_selected and is_interactive:
			draw_rect(Rect2(Vector2(3.0, 3.0), size), COL_TEAL_SHADOW, true)
			draw_rect(Rect2(Vector2.ZERO, size), COL_PINK, true)
		else:
			draw_rect(Rect2(Vector2.ZERO, size), bg, true)

		var fs: int = 19
		var by: float = (size.y + fnt.get_ascent(fs) - fnt.get_descent(fs)) * 0.5
		var fg: Color = Color.WHITE if is_selected else Color(0.92, 0.96, 0.99, 0.96)
		var sub_col: Color = Color(1.0, 0.92, 0.96, 0.94) if is_selected else Color(0.62, 0.78, 0.86, 0.92)

		if row_kind == "save_slot":
			draw_rect(Rect2(Vector2(0.0, 0.0), Vector2(6.0, size.y)), Color.WHITE if is_selected else accent_color, true)
			draw_string(fnt, Vector2(20.0, 26.0), label_text, HORIZONTAL_ALIGNMENT_LEFT, size.x * 0.62, 19, fg)
			draw_string(fnt, Vector2(20.0, 48.0), sub_text, HORIZONTAL_ALIGNMENT_LEFT, size.x * 0.65, 14, sub_col)
			if value_text != "":
				draw_string(fnt, Vector2(size.x * 0.56, 26.0), value_text, HORIZONTAL_ALIGNMENT_RIGHT, size.x * 0.44 - 18.0, 17, fg)
			if right_sub_text != "":
				draw_string(fnt, Vector2(size.x * 0.56, 48.0), right_sub_text, HORIZONTAL_ALIGNMENT_RIGHT, size.x * 0.44 - 18.0, 14, sub_col)
			return

		if row_kind == "brief":
			draw_rect(Rect2(Vector2(0.0, 0.0), Vector2(5.0, size.y)), accent_color, true)
			draw_string(fnt, Vector2(18.0, 23.0), label_text, HORIZONTAL_ALIGNMENT_LEFT, size.x - 140.0, 16, accent_color.lightened(0.25))
			draw_string(fnt, Vector2(size.x - 150.0, 23.0), value_text, HORIZONTAL_ALIGNMENT_RIGHT, 134.0, 14, sub_col)
			draw_string(fnt, Vector2(18.0, 48.0), sub_text, HORIZONTAL_ALIGNMENT_LEFT, size.x - 34.0, 16, Color(0.95, 0.97, 1.0))
			return

		draw_string(fnt, Vector2(20.0, by), label_text, HORIZONTAL_ALIGNMENT_LEFT, size.x * 0.52, fs, fg)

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
			draw_rect(sr.grow(2.0), Color(0.0, 0.0, 0.0, 0.86), true)
			var track_col: Color = Color(0.22, 0.08, 0.16, 0.95) if is_selected else Color(0.14, 0.20, 0.26, 0.95)
			draw_rect(sr, track_col, true)
			var fill_w: float = sr.size.x * clampf(slider_ratio, 0.0, 1.0)
			var bar_col: Color = Color.WHITE if is_selected else COL_PINK
			draw_rect(Rect2(sr.position, Vector2(fill_w, sr.size.y)), bar_col, true)
			var tx: float = sr.position.x + fill_w
			if slider_thumb_tex != null:
				draw_texture_rect(slider_thumb_tex, Rect2(Vector2(tx - 11.0, sr.position.y - 4.0), Vector2(22.0, sr.size.y + 8.0)), false, Color.WHITE)
			else:
				draw_rect(Rect2(Vector2(tx - 5.0, sr.position.y - 4.0), Vector2(10.0, sr.size.y + 8.0)), Color.WHITE, true)
			draw_string(fnt, Vector2(sr.end.x + 10.0, by), value_text, HORIZONTAL_ALIGNMENT_RIGHT, 72.0, 17, fg)
		elif row_kind == "stat" or row_kind == "keybind":
			var val_col: Color = Color.WHITE if is_selected else (Color(0.98, 0.78, 0.90) if row_kind == "keybind" else Color(0.96, 0.98, 1.0))
			draw_string(fnt, Vector2(size.x * 0.50, by), value_text, HORIZONTAL_ALIGNMENT_RIGHT, size.x * 0.50 - 20.0, fs, val_col)
		elif row_kind == "action" and value_text != "":
			draw_string(fnt, Vector2(size.x * 0.50, by), value_text, HORIZONTAL_ALIGNMENT_RIGHT, size.x * 0.50 - 20.0, fs, fg)

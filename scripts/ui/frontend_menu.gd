extends CanvasLayer
## 罪恶都市前端开场动画、主菜单、加载过渡与游戏内暂停菜单总控

const FrontendWidgets = preload("res://scripts/ui/frontend_widgets.gd")
const PauseMapCanvas = preload("res://scripts/ui/pause_map_canvas.gd")

const UI_DIR: String = "res://assets/vc/ui/"
const FONT_DIR: String = "res://assets/vc/hud/fonts/"
const MAIN_SCENE_PATH: String = "res://scenes/main.tscn"
const BOOT_SCENE_PATH: String = "res://scenes/boot.tscn"
const HDRI_PATHS: Array[String] = []

var _stage: String = "hidden" # hidden | stinger | intro | legal | main_menu | loading | pause
var _initial_boot_completed: bool = false
var _stage_elapsed: float = 0.0
var _fade_alpha: float = 0.0
var _fade_dir: int = 0 # -1 fade-in to clear, +1 fade-out to black, 0 steady
var _fade_speed: float = 2.8
var _pending_next_stage: String = ""

# VCW1 视频帧包播放器状态
var _video_file: FileAccess = null
var _video_fps: float = 20.0
var _video_frame_count: int = 0
var _video_blob_base: int = 0
var _video_frame_to_blob: PackedInt32Array = PackedInt32Array()
var _video_blob_offsets: PackedInt32Array = PackedInt32Array()
var _video_blob_lengths: PackedInt32Array = PackedInt32Array()
var _video_cur_blob: int = -1
var _video_tex: ImageTexture = null
var _video_img: Image = null
var _video_clock: float = 0.0
var _video_duration: float = 0.0
var _video_audio: AudioStreamPlayer = null

# 资源与字体缓存
var _tex_cache: Dictionary = {}
var _font_en_display: Font = null
var _font_zh_display: Font = null
var _font_body: Font = null

# 顶层 UI 节点
var _root_ctrl: Control = null
var _video_root: Control = null
var _video_rect: TextureRect = null
var _bg_palms: TextureRect = null
var _bg_character: TextureRect = null
var _bg_dimmer: ColorRect = null

var _legal_root: Control = null
var _legal_logo: TextureRect = null
var _legal_badge_rects: Array[TextureRect] = []
var _legal_copy_lbl: Label = null

var _menu_root: Control = null
var _left_rail: Control = null
var _left_logo: TextureRect = null
var _left_btn_box: Control = null
var _rail_buttons: Array = []
var _rail_defs: Array[Dictionary] = []
var _rail_idx: int = 0
var _focus_in_panel: bool = false
var _panel_visible_in_main: bool = false

var _right_panel: Control = null
var _right_top_bar: Control = null
var _section_banner_bg: ColorRect = null
var _section_banner_accent: ColorRect = null
var _tab_bar_box: HBoxContainer = null
var _q_hint_lbl: Label = null
var _e_hint_lbl: Label = null
var _section_banner_lbl: Label = null
var _map_canvas: PauseMapCanvas = null
var _list_scroll: ScrollContainer = null
var _list_vbox: VBoxContainer = null
var _status_toast_lbl: Label = null
var _status_toast_timer: float = 0.0
var _footer_lbl: Label = null

var _active_section: String = ""
var _map_fullscreen: bool = false
var _map_opened_directly: bool = false
var _safehouse_save_prompt: bool = false
var _pending_safehouse_title: String = ""
var _last_pause_toggle_frame: int = -10
var _tab_defs: Array[Dictionary] = []
var _tab_idx: int = 0
var _prev_game_tab_idx: int = 0
var _tab_nav_dir: int = 0
var _row_defs: Array[Dictionary] = []
var _row_widgets: Array = []
var _row_idx: int = 0

# 右侧面板内嵌确认页（新游戏 / 覆写 / 加载 / 删除存档）
var _tab_confirm_box: Control = null
var _tab_confirm_msg_lbl: Label = null
var _tab_confirm_btn_yes: FrontendWidgets.SlantButton = null
var _tab_confirm_btn_no: FrontendWidgets.SlantButton = null
var _tab_confirm_focus_yes: bool = false
var _tab_confirm_action_id: String = ""
var _tab_confirm_slot_arg: int = -1
var _tab_confirm_slot_exists: bool = false

# 全屏离开确认弹窗
var _confirm_overlay: Control = null
var _confirm_card: Control = null
var _confirm_msg_lbl: Label = null
var _confirm_btns: Array = []
var _confirm_choice_ids: Array[String] = []
var _confirm_focus_idx: int = 0

# 加载过渡屏与后台流式预热管线
var _loading_root: Control = null
var _loading_aspect: AspectRatioContainer = null
var _loading_logo: TextureRect = null
var _loading_art: TextureRect = null
var _loading_phase: int = 0
var _loading_wait_frames: int = 0
var _loading_art_idx: int = 0
var _load_bundle_task_id: int = -1
var _load_bundle_holder: Dictionary = {}
var _load_bundle_data: Dictionary = {}
var _load_district_tasks: Dictionary = {}
var _load_hlod_tasks: Dictionary = {}
var _load_hlod_queue_names: Array[String] = []
var _load_parsed_districts: Dictionary = {}
var _load_parsed_hlods: Dictionary = {}
var _load_tex_upload_queue: Array[Dictionary] = []
var _load_queued_tex_paths: Dictionary = {}
var _load_hdri_pending: Array[String] = []

var _fade_rect: ColorRect = null
var _blank_cursor_tex: ImageTexture = null
var _blank_cursor_applied: bool = false
var _cursor_target_stage: String = "hidden"
var _cursor_refresh_frames: int = 0
var _ui_tex_warm_queue: Array[String] = []
var _ui_warm_delay_frames: int = 0
var _capturing_rebind_action: String = ""
var _capturing_rebind_row_idx: int = -1


func _ready() -> void:
	layer = 32
	process_mode = Node.PROCESS_MODE_ALWAYS
	if DisplayServer.get_name() != "headless":
		var c_img: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
		c_img.fill(Color(0.0, 0.0, 0.0, 0.0))
		_blank_cursor_tex = ImageTexture.create_from_image(c_img)
	_load_fonts_and_textures()
	_build_ui_tree()
	hide_all()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		if _stage != "hidden":
			_update_mouse_cursor_for_stage(_stage)


func _exit_tree() -> void:
	_cleanup_loading_pipeline()
	_close_vcw1_video()
	AudioManager.stop_menu_radio_preview()
	_clear_custom_blank_cursor()
	_blank_cursor_tex = null
	_ui_tex_warm_queue.clear()
	_legal_badge_rects.clear()
	_confirm_btns.clear()
	_rail_buttons.clear()
	_row_widgets.clear()
	_tex_cache.clear()
	_font_en_display = null
	_font_zh_display = null
	_font_body = null
	FrontendWidgets.clear_cache()


func _get_tex(file_name: String) -> Texture2D:
	if _tex_cache.has(file_name):
		return _tex_cache[file_name] as Texture2D
	var t: Texture2D = VCAssetLoader.load_texture(UI_DIR + file_name)
	if t != null:
		_tex_cache[file_name] = t
	return t


func _load_fonts_and_textures() -> void:
	var base_cjk: Font = FrontendWidgets.load_cjk_base_font()

	var fv_zh := FontVariation.new()
	fv_zh.base_font = base_cjk
	fv_zh.variation_embolden = 0.28
	_font_zh_display = fv_zh

	var fv_body := FontVariation.new()
	fv_body.base_font = base_cjk
	fv_body.variation_embolden = 0.06
	_font_body = fv_body

	var pd_abs: String = ProjectSettings.globalize_path(FONT_DIR + "pricedown.ttf")
	if FileAccess.file_exists(pd_abs):
		var ff := FontFile.new()
		if ff.load_dynamic_font(pd_abs) == OK:
			ff.fallbacks = [base_cjk, ThemeDB.fallback_font]
			_font_en_display = ff
	if _font_en_display == null:
		_font_en_display = _font_zh_display

	_ui_tex_warm_queue = [
		"menu_bg_palms.png", "menu_character.png", "vc_logo.png",
		"studio_badge_a.png", "studio_badge_b.png",
		"btn_slant_resume.png", "btn_slant_game.png", "btn_slant_options.png",
		"btn_slant_briefs.png", "btn_slant_stats.png", "btn_slant_gen.png",
		"btn_conf_left.png", "btn_conf_right.png",
		"arrow_select.png", "slider_bar.png", "slider_thumb.png",
		"loading_1.png", "loading_2.png", "loading_3.png", "loading_4.png", "loading_5.png"
	]
	_ui_warm_delay_frames = 0


func _display_font() -> Font:
	return _font_en_display if GameState.get_ui_lang() == "en" else _font_zh_display


func _tr(zh_txt: String, en_txt: String) -> String:
	return en_txt if GameState.get_ui_lang() == "en" else zh_txt


func _build_ui_tree() -> void:
	_root_ctrl = Control.new()
	_root_ctrl.name = "FrontendRoot"
	_root_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root_ctrl.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root_ctrl)

	# 热带青色棕榈背景 + 右侧立绘
	_bg_palms = TextureRect.new()
	_bg_palms.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_palms.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_palms.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_root_ctrl.add_child(_bg_palms)

	_bg_dimmer = ColorRect.new()
	_bg_dimmer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_dimmer.color = Color(0.0, 0.08, 0.14, 0.22)
	_bg_dimmer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_ctrl.add_child(_bg_dimmer)

	_bg_character = TextureRect.new()
	_bg_character.anchor_left = 0.420
	_bg_character.anchor_top = -0.025
	_bg_character.anchor_right = 1.000
	_bg_character.anchor_bottom = 1.000
	_bg_character.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_character.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_bg_character.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_ctrl.add_child(_bg_character)

	# 片头视频层
	_video_root = Control.new()
	_video_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_video_root.visible = false
	_root_ctrl.add_child(_video_root)

	var v_bg := ColorRect.new()
	v_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	v_bg.color = Color.BLACK
	_video_root.add_child(v_bg)

	_video_rect = TextureRect.new()
	_video_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_video_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_video_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_video_root.add_child(_video_rect)

	_video_audio = AudioStreamPlayer.new()
	_video_audio.volume_db = -3.0
	add_child(_video_audio)

	# 版权声明页层
	_build_legal_layer()

	# 主菜单与暂停菜单共用交互层
	_build_menu_layer()

	# 加载过渡层
	_build_loading_layer()

	# 全屏确认弹窗层
	_build_confirm_layer()

	# 顶层过场黑幕淡入淡出
	_fade_rect = ColorRect.new()
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.visible = false
	_root_ctrl.add_child(_fade_rect)


func _build_legal_layer() -> void:
	_legal_root = Control.new()
	_legal_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_legal_root.visible = false
	_root_ctrl.add_child(_legal_root)

	_legal_logo = TextureRect.new()
	_legal_logo.anchor_left = 0.095
	_legal_logo.anchor_top = 0.070
	_legal_logo.anchor_right = 0.475
	_legal_logo.anchor_bottom = 0.615
	_legal_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_legal_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_legal_root.add_child(_legal_logo)

	var badge_row := HBoxContainer.new()
	badge_row.anchor_left = 0.215
	badge_row.anchor_top = 0.625
	badge_row.anchor_right = 0.365
	badge_row.anchor_bottom = 0.705
	badge_row.alignment = BoxContainer.ALIGNMENT_CENTER
	badge_row.add_theme_constant_override("separation", 20)
	_legal_root.add_child(badge_row)

	_legal_badge_rects.clear()
	for _b_idx: int in range(2):
		var bt := TextureRect.new()
		bt.custom_minimum_size = Vector2(58.0, 58.0)
		bt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		badge_row.add_child(bt)
		_legal_badge_rects.append(bt)

	_legal_copy_lbl = Label.new()
	_legal_copy_lbl.anchor_left = 0.055
	_legal_copy_lbl.anchor_top = 0.728
	_legal_copy_lbl.anchor_right = 0.555
	_legal_copy_lbl.anchor_bottom = 0.955
	_legal_copy_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_legal_copy_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_legal_copy_lbl.add_theme_font_override("font", _font_body)
	_legal_copy_lbl.add_theme_font_size_override("font_size", 15)
	_legal_copy_lbl.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0, 0.95))
	_legal_copy_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.20, 0.28, 0.95))
	_legal_copy_lbl.add_theme_constant_override("shadow_offset_x", 2)
	_legal_copy_lbl.add_theme_constant_override("shadow_offset_y", 2)
	_legal_root.add_child(_legal_copy_lbl)


func _build_menu_layer() -> void:
	_menu_root = Control.new()
	_menu_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_menu_root.visible = false
	_root_ctrl.add_child(_menu_root)

	_left_rail = Control.new()
	_left_rail.anchor_left = 0.000
	_left_rail.anchor_top = 0.035
	_left_rail.anchor_right = 0.274
	_left_rail.anchor_bottom = 0.935
	_menu_root.add_child(_left_rail)

	_left_logo = TextureRect.new()
	_left_logo.anchor_left = 0.06
	_left_logo.anchor_top = 0.01
	_left_logo.anchor_right = 0.94
	_left_logo.anchor_bottom = 0.42
	_left_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_left_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_left_rail.add_child(_left_logo)

	_left_btn_box = Control.new()
	_left_btn_box.anchor_left = 0.14
	_left_btn_box.anchor_top = 0.44
	_left_btn_box.anchor_right = 0.90
	_left_btn_box.anchor_bottom = 0.98
	_left_rail.add_child(_left_btn_box)

	# 右侧多页签与地图面板
	_right_panel = Control.new()
	_right_panel.anchor_left = 0.278
	_right_panel.anchor_top = 0.052
	_right_panel.anchor_right = 0.954
	_right_panel.anchor_bottom = 0.918
	_menu_root.add_child(_right_panel)

	_right_top_bar = Control.new()
	_right_top_bar.anchor_left = 0.0
	_right_top_bar.anchor_top = 0.0
	_right_top_bar.anchor_right = 1.0
	_right_top_bar.anchor_bottom = 0.088
	_right_panel.add_child(_right_top_bar)

	_section_banner_bg = ColorRect.new()
	_section_banner_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_section_banner_bg.color = FrontendWidgets.COL_TEAL_HEADER
	_section_banner_bg.visible = false
	_right_top_bar.add_child(_section_banner_bg)

	_section_banner_accent = ColorRect.new()
	_section_banner_accent.anchor_left = 0.0
	_section_banner_accent.anchor_top = 0.0
	_section_banner_accent.anchor_right = 0.0
	_section_banner_accent.anchor_bottom = 1.0
	_section_banner_accent.offset_right = 6.0
	_section_banner_accent.color = FrontendWidgets.COL_PINK
	_section_banner_accent.visible = false
	_right_top_bar.add_child(_section_banner_accent)

	_q_hint_lbl = Label.new()
	_q_hint_lbl.anchor_left = 0.004
	_q_hint_lbl.anchor_top = 0.0
	_q_hint_lbl.anchor_right = 0.062
	_q_hint_lbl.anchor_bottom = 1.0
	_q_hint_lbl.text = "[Q]"
	_q_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_q_hint_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_q_hint_lbl.add_theme_font_override("font", _font_zh_display)
	_q_hint_lbl.add_theme_font_size_override("font_size", 18)
	_q_hint_lbl.add_theme_color_override("font_color", Color.WHITE)
	_q_hint_lbl.add_theme_color_override("font_shadow_color", FrontendWidgets.COL_TEAL_SHADOW)
	_q_hint_lbl.add_theme_constant_override("shadow_offset_x", 2)
	_q_hint_lbl.add_theme_constant_override("shadow_offset_y", 2)
	_right_top_bar.add_child(_q_hint_lbl)

	_e_hint_lbl = Label.new()
	_e_hint_lbl.anchor_left = 0.938
	_e_hint_lbl.anchor_top = 0.0
	_e_hint_lbl.anchor_right = 0.996
	_e_hint_lbl.anchor_bottom = 1.0
	_e_hint_lbl.text = "[E]"
	_e_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_e_hint_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_e_hint_lbl.add_theme_font_override("font", _font_zh_display)
	_e_hint_lbl.add_theme_font_size_override("font_size", 18)
	_e_hint_lbl.add_theme_color_override("font_color", Color.WHITE)
	_e_hint_lbl.add_theme_color_override("font_shadow_color", FrontendWidgets.COL_TEAL_SHADOW)
	_e_hint_lbl.add_theme_constant_override("shadow_offset_x", 2)
	_e_hint_lbl.add_theme_constant_override("shadow_offset_y", 2)
	_right_top_bar.add_child(_e_hint_lbl)

	_tab_bar_box = HBoxContainer.new()
	_tab_bar_box.anchor_left = 0.068
	_tab_bar_box.anchor_top = 0.06
	_tab_bar_box.anchor_right = 0.932
	_tab_bar_box.anchor_bottom = 0.92
	_tab_bar_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_tab_bar_box.add_theme_constant_override("separation", 10)
	_right_top_bar.add_child(_tab_bar_box)

	_section_banner_lbl = Label.new()
	_section_banner_lbl.anchor_left = 0.026
	_section_banner_lbl.anchor_top = 0.0
	_section_banner_lbl.anchor_right = 0.975
	_section_banner_lbl.anchor_bottom = 1.0
	_section_banner_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_section_banner_lbl.add_theme_font_override("font", _font_zh_display)
	_section_banner_lbl.add_theme_font_size_override("font_size", 22)
	_section_banner_lbl.add_theme_color_override("font_color", Color.WHITE)
	_section_banner_lbl.visible = false
	_right_top_bar.add_child(_section_banner_lbl)

	# 交互大地图区
	_map_canvas = PauseMapCanvas.new()
	_map_canvas.anchor_left = 0.0
	_map_canvas.anchor_top = 0.0
	_map_canvas.anchor_right = 1.0
	_map_canvas.anchor_bottom = 1.0
	_map_canvas.visible = false
	_map_canvas.area_changed.connect(_on_map_area_changed)
	_map_canvas.expand_requested.connect(_on_map_expand_requested)
	_right_panel.add_child(_map_canvas)

	# 滚动列表区
	_list_scroll = ScrollContainer.new()
	_list_scroll.anchor_left = 0.0
	_list_scroll.anchor_top = 0.104
	_list_scroll.anchor_right = 1.0
	_list_scroll.anchor_bottom = 0.962
	_list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_right_panel.add_child(_list_scroll)

	_list_vbox = VBoxContainer.new()
	_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_vbox.add_theme_constant_override("separation", 3)
	_list_scroll.add_child(_list_vbox)

	# 右侧页签内嵌确认面板
	_tab_confirm_box = Control.new()
	_tab_confirm_box.anchor_left = 0.0
	_tab_confirm_box.anchor_top = 0.104
	_tab_confirm_box.anchor_right = 1.0
	_tab_confirm_box.anchor_bottom = 0.942
	_tab_confirm_box.visible = false
	_right_panel.add_child(_tab_confirm_box)

	var tc_bg := ColorRect.new()
	tc_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	tc_bg.color = FrontendWidgets.COL_CONF_PANEL
	_tab_confirm_box.add_child(tc_bg)

	_tab_confirm_msg_lbl = Label.new()
	_tab_confirm_msg_lbl.anchor_left = 0.08
	_tab_confirm_msg_lbl.anchor_top = 0.22
	_tab_confirm_msg_lbl.anchor_right = 0.92
	_tab_confirm_msg_lbl.anchor_bottom = 0.54
	_tab_confirm_msg_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tab_confirm_msg_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tab_confirm_msg_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tab_confirm_msg_lbl.add_theme_font_override("font", _font_body)
	_tab_confirm_msg_lbl.add_theme_font_size_override("font_size", 24)
	_tab_confirm_msg_lbl.add_theme_color_override("font_color", FrontendWidgets.COL_TEAL_TEXT)
	_tab_confirm_box.add_child(_tab_confirm_msg_lbl)

	_tab_confirm_btn_yes = FrontendWidgets.SlantButton.new()
	_tab_confirm_btn_yes.btn_index = 0
	_tab_confirm_btn_yes.anchor_left = 0.20
	_tab_confirm_btn_yes.anchor_top = 0.60
	_tab_confirm_btn_yes.anchor_right = 0.47
	_tab_confirm_btn_yes.anchor_bottom = 0.72
	_tab_confirm_btn_yes.font_size = 24
	_tab_confirm_btn_yes.align_center = true
	_tab_confirm_btn_yes.use_frosted_idle = true
	_tab_confirm_btn_yes.hovered.connect(func(_idx: int) -> void:
		if not _tab_confirm_focus_yes:
			_tab_confirm_focus_yes = true
			AudioManager.play_sfx("ui_highlight", -7.0, 1.0)
			_refresh_tab_confirm_buttons()
	)
	_tab_confirm_btn_yes.activated.connect(func(_idx: int) -> void:
		_tab_confirm_focus_yes = true
		_execute_tab_confirmation(true)
	)
	_tab_confirm_box.add_child(_tab_confirm_btn_yes)

	_tab_confirm_btn_no = FrontendWidgets.SlantButton.new()
	_tab_confirm_btn_no.btn_index = 1
	_tab_confirm_btn_no.anchor_left = 0.53
	_tab_confirm_btn_no.anchor_top = 0.60
	_tab_confirm_btn_no.anchor_right = 0.80
	_tab_confirm_btn_no.anchor_bottom = 0.72
	_tab_confirm_btn_no.font_size = 24
	_tab_confirm_btn_no.align_center = true
	_tab_confirm_btn_no.use_frosted_idle = true
	_tab_confirm_btn_no.hovered.connect(func(_idx: int) -> void:
		if _tab_confirm_focus_yes:
			_tab_confirm_focus_yes = false
			AudioManager.play_sfx("ui_highlight", -7.0, 1.0)
			_refresh_tab_confirm_buttons()
	)
	_tab_confirm_btn_no.activated.connect(func(_idx: int) -> void:
		_tab_confirm_focus_yes = false
		_execute_tab_confirmation(false)
	)
	_tab_confirm_box.add_child(_tab_confirm_btn_no)

	_status_toast_lbl = Label.new()
	_status_toast_lbl.anchor_left = 0.010
	_status_toast_lbl.anchor_top = 0.946
	_status_toast_lbl.anchor_right = 0.992
	_status_toast_lbl.anchor_bottom = 0.996
	_status_toast_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status_toast_lbl.add_theme_font_override("font", _font_zh_display)
	_status_toast_lbl.add_theme_font_size_override("font_size", 16)
	_status_toast_lbl.add_theme_color_override("font_color", Color.WHITE)
	_status_toast_lbl.add_theme_color_override("font_shadow_color", FrontendWidgets.COL_TEAL_SHADOW)
	_status_toast_lbl.add_theme_constant_override("shadow_offset_x", 2)
	_status_toast_lbl.add_theme_constant_override("shadow_offset_y", 2)
	_right_panel.add_child(_status_toast_lbl)

	# 底部按键提示栏
	var footer_bg := ColorRect.new()
	footer_bg.anchor_left = 0.024
	footer_bg.anchor_top = 0.936
	footer_bg.anchor_right = 0.976
	footer_bg.anchor_bottom = 0.988
	footer_bg.color = Color(0.000, 0.315, 0.435, 0.56)
	footer_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_root.add_child(footer_bg)

	_footer_lbl = Label.new()
	_footer_lbl.anchor_left = 0.042
	_footer_lbl.anchor_top = 0.936
	_footer_lbl.anchor_right = 0.960
	_footer_lbl.anchor_bottom = 0.988
	_footer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_footer_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_footer_lbl.add_theme_font_override("font", _font_zh_display)
	_footer_lbl.add_theme_font_size_override("font_size", 18)
	_footer_lbl.add_theme_color_override("font_color", Color.WHITE)
	_footer_lbl.add_theme_color_override("font_shadow_color", FrontendWidgets.COL_TEAL_FOOTER)
	_footer_lbl.add_theme_constant_override("shadow_offset_x", 2)
	_footer_lbl.add_theme_constant_override("shadow_offset_y", 2)
	_menu_root.add_child(_footer_lbl)


func _build_loading_layer() -> void:
	_loading_root = Control.new()
	_loading_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading_root.visible = false
	_root_ctrl.add_child(_loading_root)

	var l_bg := ColorRect.new()
	l_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	l_bg.color = Color.BLACK
	_loading_root.add_child(l_bg)

	_loading_aspect = AspectRatioContainer.new()
	_loading_aspect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading_aspect.ratio = 16.0 / 9.0
	_loading_aspect.stretch_mode = AspectRatioContainer.STRETCH_FIT
	_loading_aspect.alignment_horizontal = AspectRatioContainer.ALIGNMENT_CENTER
	_loading_aspect.alignment_vertical = AspectRatioContainer.ALIGNMENT_CENTER
	_loading_root.add_child(_loading_aspect)

	var stage_canvas := Control.new()
	stage_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_loading_aspect.add_child(stage_canvas)

	_loading_art = TextureRect.new()
	_loading_art.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_loading_art.stretch_mode = TextureRect.STRETCH_SCALE
	stage_canvas.add_child(_loading_art)

	var logo_container := Control.new()
	logo_container.anchor_left = 0.050
	logo_container.anchor_top = 0.500
	logo_container.anchor_right = 0.400
	logo_container.anchor_bottom = 0.980
	stage_canvas.add_child(logo_container)

	_loading_logo = TextureRect.new()
	_loading_logo.anchor_left = 0.000
	_loading_logo.anchor_top = 0.000
	_loading_logo.anchor_right = 1.000
	_loading_logo.anchor_bottom = 0.900
	_loading_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_loading_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo_container.add_child(_loading_logo)


func _build_confirm_layer() -> void:
	_confirm_overlay = Control.new()
	_confirm_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_confirm_overlay.visible = false
	_confirm_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_root_ctrl.add_child(_confirm_overlay)

	var backdrop := ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.000, 0.115, 0.175, 0.44)
	_confirm_overlay.add_child(backdrop)

	_confirm_card = Control.new()
	_confirm_card.anchor_left = 0.22
	_confirm_card.anchor_top = 0.31
	_confirm_card.anchor_right = 0.78
	_confirm_card.anchor_bottom = 0.67
	_confirm_overlay.add_child(_confirm_card)

	var card_bg := ColorRect.new()
	card_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	card_bg.color = Color(1.000, 1.000, 1.000, 0.62)
	_confirm_card.add_child(card_bg)

	_confirm_msg_lbl = Label.new()
	_confirm_msg_lbl.anchor_left = 0.06
	_confirm_msg_lbl.anchor_top = 0.16
	_confirm_msg_lbl.anchor_right = 0.94
	_confirm_msg_lbl.anchor_bottom = 0.58
	_confirm_msg_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm_msg_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_confirm_msg_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_confirm_msg_lbl.add_theme_font_override("font", _font_body)
	_confirm_msg_lbl.add_theme_font_size_override("font_size", 24)
	_confirm_msg_lbl.add_theme_color_override("font_color", FrontendWidgets.COL_TEAL_TEXT)
	_confirm_card.add_child(_confirm_msg_lbl)

	_confirm_btns.clear()
	for bi: int in range(3):
		var cbtn := FrontendWidgets.SlantButton.new()
		cbtn.btn_index = bi
		cbtn.anchor_top = 0.66
		cbtn.anchor_bottom = 0.85
		cbtn.font_size = 23
		cbtn.align_center = true
		cbtn.use_frosted_idle = true
		cbtn.hovered.connect(func(idx_h: int) -> void:
			if _confirm_focus_idx != idx_h and idx_h < _confirm_choice_ids.size():
				_confirm_focus_idx = idx_h
				AudioManager.play_sfx("ui_highlight", -7.0, 1.0)
				_refresh_confirm_buttons()
		)
		cbtn.activated.connect(func(idx_a: int) -> void:
			if idx_a < _confirm_choice_ids.size():
				_confirm_focus_idx = idx_a
				_execute_full_confirm_choice(idx_a)
		)
		_confirm_card.add_child(cbtn)
		_confirm_btns.append(cbtn)


func _clear_fade_overlay() -> void:
	_fade_dir = 0
	_fade_alpha = 0.0
	_pending_next_stage = ""
	if _fade_rect != null:
		_fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)
		_fade_rect.visible = false


func _ensure_stage_textures(st: String) -> void:
	if st in ["legal", "main_menu", "pause"]:
		if _bg_palms != null and _bg_palms.texture == null:
			_bg_palms.texture = _get_tex("menu_bg_palms.png")
	if st in ["legal", "main_menu"]:
		if _bg_character != null and _bg_character.texture == null:
			_bg_character.texture = _get_tex("menu_character.png")
	if st == "legal":
		if _legal_logo != null and _legal_logo.texture == null:
			_legal_logo.texture = _get_tex("vc_logo.png")
		var b_files: Array[String] = ["studio_badge_a.png", "studio_badge_b.png"]
		for i: int in range(mini(_legal_badge_rects.size(), b_files.size())):
			if _legal_badge_rects[i] != null and _legal_badge_rects[i].texture == null:
				_legal_badge_rects[i].texture = _get_tex(b_files[i])
	elif st in ["main_menu", "pause"]:
		if _left_logo != null and _left_logo.texture == null:
			_left_logo.texture = _get_tex("vc_logo.png")
		if _tab_confirm_btn_yes != null and _tab_confirm_btn_yes.mask_tex == null:
			_tab_confirm_btn_yes.mask_tex = _get_tex("btn_conf_left.png")
		if _tab_confirm_btn_no != null and _tab_confirm_btn_no.mask_tex == null:
			_tab_confirm_btn_no.mask_tex = _get_tex("btn_conf_right.png")
		var masks: Array[String] = ["btn_conf_left.png", "btn_slant_gen.png", "btn_conf_right.png"]
		for ci: int in range(_confirm_btns.size()):
			var cb: FrontendWidgets.SlantButton = _confirm_btns[ci] as FrontendWidgets.SlantButton
			if cb != null and cb.mask_tex == null:
				cb.mask_tex = _get_tex(masks[mini(ci, masks.size() - 1)])
	elif st == "loading":
		if _loading_logo != null and _loading_logo.texture == null:
			_loading_logo.texture = _get_tex("vc_logo.png")


func _clear_custom_blank_cursor() -> void:
	if not _blank_cursor_applied:
		return
	_blank_cursor_applied = false
	if DisplayServer.get_name() == "headless":
		return
	Input.set_custom_mouse_cursor(null, Input.CURSOR_ARROW)
	Input.set_custom_mouse_cursor(null, Input.CURSOR_WAIT)
	Input.set_custom_mouse_cursor(null, Input.CURSOR_BUSY)


func _apply_mouse_cursor_state(st: String, force_rebind: bool = false) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if st in ["stinger", "intro", "legal", "loading"]:
		if _blank_cursor_tex != null and (not _blank_cursor_applied or force_rebind):
			Input.set_custom_mouse_cursor(_blank_cursor_tex, Input.CURSOR_ARROW)
			Input.set_custom_mouse_cursor(_blank_cursor_tex, Input.CURSOR_WAIT)
			Input.set_custom_mouse_cursor(_blank_cursor_tex, Input.CURSOR_BUSY)
			_blank_cursor_applied = true
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	elif st in ["main_menu", "pause"]:
		_clear_custom_blank_cursor()
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		_clear_custom_blank_cursor()
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _update_mouse_cursor_for_stage(st: String) -> void:
	_cursor_target_stage = st
	_cursor_refresh_frames = 8
	_apply_mouse_cursor_state(st, true)


func _on_game_window_presented() -> void:
	if _stage != "hidden":
		_update_mouse_cursor_for_stage(_stage)


func can_accept_gameplay_pause() -> bool:
	return not GameState.pause_menu_open and not GameState.frontend_active and Engine.get_process_frames() != _last_pause_toggle_frame


func has_completed_initial_boot() -> bool:
	return _initial_boot_completed


func ensure_main_menu_after_world_exit() -> void:
	_initial_boot_completed = true
	visible = true
	_root_ctrl.visible = true
	GameState.frontend_active = true
	GameState.pause_menu_open = false
	if _stage != "main_menu":
		_enter_stage("main_menu")


func hide_all() -> void:
	_close_vcw1_video()
	AudioManager.stop_menu_radio_preview()
	_clear_fade_overlay()
	_close_tab_confirmation(false)
	_map_fullscreen = false
	_map_opened_directly = false
	_stage = "hidden"
	visible = false
	_root_ctrl.visible = false
	_confirm_overlay.visible = false
	GameState.frontend_active = false
	GameState.pause_menu_open = false
	GameState.world_map_open = false


func start_post_launch_sequence() -> void:
	_initial_boot_completed = true
	visible = true
	_root_ctrl.visible = true
	GameState.frontend_active = true
	GameState.pause_menu_open = false
	if DisplayServer.get_name() != "headless" and not GameState.is_frontend_cli_shot_mode():
		DisplayServer.window_move_to_foreground()
	_enter_stage("stinger")


func open_pause_menu(initial_section: String = "resume", safehouse_title: String = "") -> void:
	if GameState.frontend_active and _stage != "pause":
		return
	_initial_boot_completed = true
	_last_pause_toggle_frame = Engine.get_process_frames()
	_clear_fade_overlay()
	_close_tab_confirmation(false)
	_map_fullscreen = false
	_map_opened_directly = (initial_section == "map_direct")
	_safehouse_save_prompt = (initial_section == "save")
	_pending_safehouse_title = safehouse_title if _safehouse_save_prompt else ""
	visible = true
	_root_ctrl.visible = true
	_confirm_overlay.visible = false
	GameState.pause_menu_open = true
	GameState.frontend_active = false
	if get_tree() != null:
		get_tree().paused = true
	AudioManager.set_gameplay_audio_paused(true)
	AudioManager.play_sfx("ui_select", -5.5, 1.0)
	_enter_stage("pause")
	_select_pause_initial_section(initial_section)


func close_pause_menu() -> void:
	if _stage != "pause":
		return
	_last_pause_toggle_frame = Engine.get_process_frames()
	AudioManager.stop_menu_radio_preview()
	AudioManager.set_gameplay_audio_paused(false)
	AudioManager.play_sfx("ui_back", -5.5, 1.0)
	_clear_fade_overlay()
	_map_fullscreen = false
	_map_opened_directly = false
	_safehouse_save_prompt = false
	_pending_safehouse_title = ""
	_confirm_overlay.visible = false
	_stage = "hidden"
	visible = false
	_root_ctrl.visible = false
	GameState.pause_menu_open = false
	GameState.world_map_open = false
	if get_tree() != null:
		get_tree().paused = false
	GameState.call("_refresh_time_scale")
	_update_mouse_cursor_for_stage("hidden")


func _select_pause_initial_section(sec: String) -> void:
	var target_id: String = sec
	var want_tab_id: String = ""
	var enter_full_map: bool = false
	if sec == "map_direct":
		target_id = "map"
		enter_full_map = true
	elif sec == "save":
		target_id = "game"
		want_tab_id = "save"
	elif sec == "new_game":
		target_id = "game"
		want_tab_id = "new"
	elif sec == "options_audio":
		target_id = "options"
		want_tab_id = "audio"
	elif sec == "options_controls":
		target_id = "options"
		want_tab_id = "controls"
	elif sec == "options_display":
		target_id = "options"
		want_tab_id = "display"
	for i: int in range(_rail_defs.size()):
		if String(_rail_defs[i].get("id", "")) == target_id:
			_rail_idx = i
			break
	_map_fullscreen = enter_full_map
	_focus_in_panel = enter_full_map or (target_id in ["game", "options"] and sec != "resume")
	_sync_rail_selection(false)
	if want_tab_id != "":
		for j: int in range(_tab_defs.size()):
			if String(_tab_defs[j].get("id", "")) == want_tab_id:
				if j != _tab_idx:
					_switch_tab(j, false)
				break
	if sec == "exit":
		_open_full_confirmation("pause_exit_choice")


func debug_jump_to_stage(stage_code: String, seek_sec: float = 0.0) -> void:
	_initial_boot_completed = true
	visible = true
	_root_ctrl.visible = true
	_confirm_overlay.visible = false
	_close_tab_confirmation(false)
	_clear_fade_overlay()
	GameState.frontend_active = true
	GameState.pause_menu_open = false
	match stage_code:
		"stinger":
			_enter_stage("stinger")
			_clear_fade_overlay()
			_seek_vcw1_video(seek_sec)
		"intro":
			_enter_stage("intro")
			_clear_fade_overlay()
			_seek_vcw1_video(seek_sec)
		"legal":
			_enter_stage("legal")
			_clear_fade_overlay()
		"main_menu":
			_enter_stage("main_menu")
			_clear_fade_overlay()
		"menu_game":
			_enter_stage("main_menu")
			_clear_fade_overlay()
			_rail_idx = 1
			_panel_visible_in_main = true
			_focus_in_panel = true
			_sync_rail_selection(false)
		"menu_new_game":
			_enter_stage("main_menu")
			_clear_fade_overlay()
			_rail_idx = 1
			_panel_visible_in_main = true
			_focus_in_panel = true
			_sync_rail_selection(false)
			_switch_tab(1, false)
		"menu_options", "menu_controls", "menu_gameplay", "menu_graphics", "menu_audio", "menu_accessibility":
			_enter_stage("main_menu")
			_clear_fade_overlay()
			_rail_idx = 2
			_panel_visible_in_main = true
			_focus_in_panel = true
			_sync_rail_selection(false)
			var tab_map: Dictionary = {
				"menu_controls": 0, "menu_gameplay": 1, "menu_graphics": 2,
				"menu_options": 2, "menu_audio": 3, "menu_accessibility": 4
			}
			_switch_tab(int(tab_map.get(stage_code, 2)), false)
		"menu_quit":
			_enter_stage("main_menu")
			_clear_fade_overlay()
			_rail_idx = 3
			_sync_rail_selection(false)
			_open_full_confirmation("quit_desktop")
		"loading":
			_enter_stage("loading", true)
			_clear_fade_overlay()
			if seek_sec >= 1.0:
				var pick_i: int = clampi(int(seek_sec) - 1, 0, 4)
				_loading_art.texture = _get_tex("loading_%d.png" % (pick_i + 1))


func _enter_stage(new_stage: String, debug_hold_only: bool = false) -> void:
	_close_vcw1_video()
	AudioManager.stop_menu_radio_preview()
	_stage = new_stage
	_stage_elapsed = 0.0
	_pending_next_stage = ""
	_confirm_overlay.visible = false
	_close_tab_confirmation(false)
	_active_section = ""

	_ensure_stage_textures(new_stage)
	_video_root.visible = (new_stage in ["stinger", "intro"])
	_legal_root.visible = (new_stage == "legal")
	_menu_root.visible = (new_stage in ["main_menu", "pause"])
	_loading_root.visible = (new_stage == "loading")
	_bg_palms.visible = (new_stage in ["legal", "main_menu", "pause"])
	_bg_dimmer.visible = false
	_bg_character.visible = (new_stage in ["legal", "main_menu"])
	_bg_character.modulate = Color.WHITE
	_update_mouse_cursor_for_stage(new_stage)

	if new_stage == "stinger":
		if not _open_vcw1_video(UI_DIR + "stinger_video.bin", UI_DIR + "stinger_audio.ogg"):
			_enter_stage("intro")
			return
		_start_fade_in()
	elif new_stage == "intro":
		if not _open_vcw1_video(UI_DIR + "opening_video.bin", UI_DIR + "opening_audio.ogg"):
			_enter_stage("legal")
			return
		_start_fade_in()
	elif new_stage == "legal":
		_refresh_legal_text()
		_start_fade_in()
	elif new_stage == "main_menu":
		GameState.frontend_active = true
		GameState.pause_menu_open = false
		_map_fullscreen = false
		_panel_visible_in_main = false
		_focus_in_panel = false
		_rebuild_left_rail()
		_rail_idx = 0
		_sync_rail_selection(false)
		_start_fade_in()
	elif new_stage == "pause":
		_clear_fade_overlay()
		_focus_in_panel = false
		_rebuild_left_rail()
		_rail_idx = 0
		_sync_rail_selection(false)
	elif new_stage == "loading":
		GameState.frontend_active = true
		GameState.pause_menu_open = false
		_map_fullscreen = false
		if not debug_hold_only and get_tree() != null:
			var cur_sc: Node = get_tree().current_scene
			if cur_sc != null and cur_sc.scene_file_path == MAIN_SCENE_PATH:
				cur_sc.process_mode = Node.PROCESS_MODE_DISABLED
				if cur_sc is Node3D:
					(cur_sc as Node3D).visible = false
			get_tree().paused = false
		elif get_tree() != null:
			get_tree().paused = false
		AudioManager.stop_all_gameplay_audio()
		_start_loading_transition(debug_hold_only)
		_start_fade_in(1.0)


func _start_fade_in(duration_sec: float = 0.36) -> void:
	_fade_alpha = 1.0
	_fade_dir = -1
	_fade_speed = 1.0 / maxf(0.05, duration_sec)
	_fade_rect.color = Color(0.0, 0.0, 0.0, 1.0)
	_fade_rect.visible = true


func _begin_fade_to_stage(next_st: String, duration_sec: float = -1.0) -> void:
	if _pending_next_stage != "":
		return
	var eff_dur: float = duration_sec
	if eff_dur <= 0.0:
		if next_st == "loading":
			eff_dur = 0.50
		elif next_st == "gameplay":
			eff_dur = 0.80
		else:
			eff_dur = 0.36
	_pending_next_stage = next_st
	_fade_dir = 1
	_fade_speed = 1.0 / maxf(0.05, eff_dur)
	_fade_rect.visible = true


func _refresh_legal_text() -> void:
	_legal_copy_lbl.text = _tr(
		"© 1986–2026 Klaus Games · Vice City。保留所有权利。\n本作品中的罪恶都市街区、帮派人物、电台节目、商铺品牌与故事剧情纯属艺术虚构，如有雷同，纯属巧合。\nKlaus Games 及 K★ 标志为工作室标识，未经授权严禁非法复制、篡改或用于商业发行。",
		"© 1986–2026 Klaus Games. Vice City. All rights reserved.\nAll locations, characters, radio broadcasts, businesses, and storylines depicted in Vice City are entirely fictional.\nKlaus Games and the K★ mark are studio trademarks. Unauthorized duplication, modification, or distribution is strictly prohibited."
	)


func _open_vcw1_video(bin_res_path: String, ogg_res_path: String) -> bool:
	var abs_bin: String = ProjectSettings.globalize_path(bin_res_path)
	if not FileAccess.file_exists(abs_bin):
		return false
	var f: FileAccess = FileAccess.open(abs_bin, FileAccess.READ)
	if f == null or f.get_length() < 32:
		return false
	var magic: String = f.get_buffer(4).get_string_from_ascii()
	if magic != "VCW1":
		return false
	_video_fps = maxf(f.get_float(), 1.0)
	var _w: int = f.get_32()
	var _h: int = f.get_32()
	_video_frame_count = int(f.get_32())
	var blob_count: int = int(f.get_32())
	if _video_frame_count <= 0 or blob_count <= 0:
		return false

	_video_frame_to_blob.resize(_video_frame_count)
	for i: int in range(_video_frame_count):
		_video_frame_to_blob[i] = int(f.get_32())

	_video_blob_offsets.resize(blob_count)
	_video_blob_lengths.resize(blob_count)
	for j: int in range(blob_count):
		_video_blob_offsets[j] = int(f.get_32())
		_video_blob_lengths[j] = int(f.get_32())

	_video_blob_base = 24 + _video_frame_count * 4 + blob_count * 8
	_video_file = f
	_video_cur_blob = -1
	_video_clock = 0.0
	_video_duration = float(_video_frame_count) / _video_fps
	_video_img = Image.new()
	_video_tex = null
	_decode_vcw1_frame(0)

	var abs_ogg: String = ProjectSettings.globalize_path(ogg_res_path)
	if not AudioManager.muted and AudioManager.music_volume > 0.005 and FileAccess.file_exists(abs_ogg):
		var st: AudioStreamOggVorbis = AudioStreamOggVorbis.load_from_file(abs_ogg)
		if st != null:
			st.loop = false
			_video_audio.stream = st
			_video_audio.volume_db = -3.0 + AudioManager._vol_offset_db(AudioManager.music_volume)
			_video_audio.play()
	return true


func _seek_vcw1_video(sec: float) -> void:
	if _video_file == null or _video_frame_count <= 0:
		return
	_video_clock = clampf(sec, 0.0, maxf(0.0, _video_duration - 0.05))
	var f_idx: int = clampi(int(_video_clock * _video_fps), 0, _video_frame_count - 1)
	_decode_vcw1_frame(f_idx)
	if _video_audio != null and _video_audio.playing:
		_video_audio.stop()


func _decode_vcw1_frame(frame_idx: int) -> void:
	if _video_file == null or frame_idx < 0 or frame_idx >= _video_frame_count:
		return
	var blob_idx: int = _video_frame_to_blob[frame_idx]
	if blob_idx == _video_cur_blob or blob_idx < 0 or blob_idx >= _video_blob_offsets.size():
		return
	var byte_len: int = _video_blob_lengths[blob_idx]
	if byte_len <= 0:
		return
	_video_file.seek(_video_blob_base + _video_blob_offsets[blob_idx])
	var buf: PackedByteArray = _video_file.get_buffer(byte_len)
	if buf.size() != byte_len:
		return
	if _video_img.load_webp_from_buffer(buf) != OK:
		return
	_video_cur_blob = blob_idx
	if _video_tex == null:
		_video_tex = ImageTexture.create_from_image(_video_img)
		_video_rect.texture = _video_tex
	else:
		_video_tex.update(_video_img)


func _close_vcw1_video() -> void:
	if _video_audio != null and _video_audio.playing:
		_video_audio.stop()
	if _video_rect != null:
		_video_rect.texture = null
	_video_tex = null
	_video_img = null
	_video_file = null
	_video_cur_blob = -1


func _process(delta: float) -> void:
	if _cursor_refresh_frames > 0:
		_cursor_refresh_frames -= 1
		_apply_mouse_cursor_state(_cursor_target_stage, _cursor_refresh_frames in [7, 4, 0])
	if _stage == "hidden":
		return
	if not _ui_tex_warm_queue.is_empty():
		_ui_warm_delay_frames += 1
		if _ui_warm_delay_frames >= 10:
			_get_tex(String(_ui_tex_warm_queue.pop_front()))
	var dt: float = clampf(delta, 0.001, 0.08)
	_stage_elapsed += dt

	if _status_toast_timer > 0.0:
		_status_toast_timer = maxf(0.0, _status_toast_timer - dt)
		if _status_toast_timer <= 0.0 and _status_toast_lbl != null:
			_status_toast_lbl.text = ""

	if _fade_dir != 0:
		_fade_alpha = clampf(_fade_alpha + float(_fade_dir) * dt * _fade_speed, 0.0, 1.0)
		_fade_rect.color = Color(0.0, 0.0, 0.0, _fade_alpha)
		_fade_rect.visible = (_fade_alpha > 0.005)
		if _fade_dir < 0 and _fade_alpha <= 0.001:
			_fade_dir = 0
			_fade_rect.visible = false
		elif _fade_dir > 0 and _fade_alpha >= 0.999:
			_fade_dir = 0
			var nxt: String = _pending_next_stage
			_pending_next_stage = ""
			if nxt == "gameplay":
				_finish_loading_into_gameplay()
			elif nxt == "return_main_menu":
				_finish_return_to_main_menu()
			elif nxt == "quit_app":
				_finish_quit_application()
			elif nxt != "":
				_enter_stage(nxt)
			return

	if _stage == "stinger" or _stage == "intro":
		if _video_file != null:
			if _video_audio != null and _video_audio.playing:
				_video_clock = maxf(_video_clock, _video_audio.get_playback_position())
			else:
				_video_clock += dt
			var f_idx: int = clampi(int(_video_clock * _video_fps), 0, maxi(0, _video_frame_count - 1))
			_decode_vcw1_frame(f_idx)
			if _video_clock >= _video_duration - 0.15 and _pending_next_stage == "":
				_begin_fade_to_stage("intro" if _stage == "stinger" else "legal")
	elif _stage == "legal":
		if _stage_elapsed >= 3.2 and _pending_next_stage == "":
			_begin_fade_to_stage("main_menu")
	elif _stage == "loading":
		_tick_loading_transition(dt)


func _cleanup_loading_pipeline() -> void:
	if _load_bundle_task_id >= 0:
		WorkerThreadPool.wait_for_task_completion(_load_bundle_task_id)
		_load_bundle_task_id = -1
	_load_bundle_holder.clear()
	_load_bundle_data.clear()

	for dk: Variant in _load_district_tasks.keys():
		var dt_entry: Dictionary = _load_district_tasks[dk] as Dictionary
		var tid: int = int(dt_entry.get("task_id", -1))
		if tid >= 0:
			WorkerThreadPool.wait_for_task_completion(tid)
		var holder: Dictionary = dt_entry.get("holder", {}) as Dictionary
		if holder.get("res", null) is Dictionary:
			VCAssetLoader.discard_parsed_gltf(holder["res"] as Dictionary)
	_load_district_tasks.clear()

	for hk: Variant in _load_hlod_tasks.keys():
		var ht_entry: Dictionary = _load_hlod_tasks[hk] as Dictionary
		var htid: int = int(ht_entry.get("task_id", -1))
		if htid >= 0:
			WorkerThreadPool.wait_for_task_completion(htid)
		var hholder: Dictionary = ht_entry.get("holder", {}) as Dictionary
		if hholder.get("res", null) is Dictionary:
			VCAssetLoader.discard_parsed_gltf(hholder["res"] as Dictionary)
	_load_hlod_tasks.clear()
	_load_hlod_queue_names.clear()

	for pdk: Variant in _load_parsed_districts.keys():
		if _load_parsed_districts[pdk] is Dictionary:
			VCAssetLoader.discard_parsed_gltf(_load_parsed_districts[pdk] as Dictionary)
	_load_parsed_districts.clear()

	for phk: Variant in _load_parsed_hlods.keys():
		if _load_parsed_hlods[phk] is Dictionary:
			VCAssetLoader.discard_parsed_gltf(_load_parsed_hlods[phk] as Dictionary)
	_load_parsed_hlods.clear()

	_load_tex_upload_queue.clear()
	_load_queued_tex_paths.clear()
	_load_hdri_pending.clear()
	ViceCityWorld.clear_preloaded_bundle()
	GameState.streaming_boot_in_progress = false
	GameState.streaming_boot_holds_physics = false


func _enqueue_predecoded_texture(res_path: String, img: Image) -> void:
	if res_path == "" or img == null:
		return
	if _load_queued_tex_paths.has(res_path) or VCAssetLoader.has_cached_texture(res_path):
		return
	_load_queued_tex_paths[res_path] = true
	_load_tex_upload_queue.append({"path": res_path, "img": img})


func _pump_hlod_worker_pool() -> void:
	while _load_hlod_tasks.size() < 4 and not _load_hlod_queue_names.is_empty():
		var h_nm: String = _load_hlod_queue_names.pop_front()
		var h_path: String = "res://assets/vc/world/hlod/%s_hlod.gltf" % h_nm
		var h_holder: Dictionary = {}
		var h_tid: int = WorkerThreadPool.add_task(func() -> void:
			h_holder["res"] = VCAssetLoader.parse_hlod_async(h_path)
		)
		_load_hlod_tasks[h_nm] = {"task_id": h_tid, "holder": h_holder}


func _poll_hdri_uploads_step() -> void:
	if _load_hdri_pending.is_empty():
		return
	for i: int in range(_load_hdri_pending.size() - 1, -1, -1):
		var hp: String = _load_hdri_pending[i]
		var st: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(hp)
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			var tex: Texture2D = ResourceLoader.load_threaded_get(hp) as Texture2D
			if tex != null:
				AssetLibrary.register_tex(hp, tex)
			_load_hdri_pending.remove_at(i)
			return
		elif st == ResourceLoader.THREAD_LOAD_FAILED or st == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_load_hdri_pending.remove_at(i)


func _start_loading_transition(debug_hold_only: bool = false) -> void:
	_cleanup_loading_pipeline()
	_loading_wait_frames = 0
	_loading_art_idx = 0 if debug_hold_only else (randi() % 5)
	var art_name: String = "loading_%d.png" % ((_loading_art_idx % 5) + 1)
	_loading_art.texture = _get_tex(art_name)
	_loading_art.scale = Vector2.ONE
	if debug_hold_only:
		_loading_phase = 99
		return

	GameState.streaming_boot_in_progress = true
	GameState.streaming_boot_holds_physics = true
	_loading_phase = 0
	ResourceLoader.load_threaded_request(MAIN_SCENE_PATH)
	for hp: String in HDRI_PATHS:
		if not AssetLibrary.has_tex(hp):
			ResourceLoader.load_threaded_request(hp)
			_load_hdri_pending.append(hp)
	AudioManager.poll_banks_ready()

	var target_pos: Vector3 = GameState.get_pending_spawn_position()
	var water_cells: PackedByteArray = GameState.get_water_cells_snapshot()
	_load_bundle_holder = {}
	var b_holder: Dictionary = _load_bundle_holder
	_load_bundle_task_id = WorkerThreadPool.add_task(func() -> void:
		b_holder["res"] = ViceCityWorld.build_startup_world_bundle_worker(target_pos, water_cells)
	)


func _tick_loading_transition(_dt: float) -> void:
	if _loading_phase == 99:
		return

	_poll_hdri_uploads_step()
	AudioManager.poll_banks_ready()

	if _loading_phase == 0:
		if _load_bundle_task_id >= 0 and WorkerThreadPool.is_task_completed(_load_bundle_task_id):
			WorkerThreadPool.wait_for_task_completion(_load_bundle_task_id)
			_load_bundle_task_id = -1
			_load_bundle_data = _load_bundle_holder.get("res", {}) as Dictionary
			_load_bundle_holder.clear()

			var radar_img: Image = _load_bundle_data.get("radar_img") as Image
			_load_bundle_data.erase("radar_img")
			if radar_img != null:
				_enqueue_predecoded_texture("res://assets/vc/hud/vc_radar_map.png", radar_img)

			var atlas_img: Image = _load_bundle_data.get("hlod_atlas_img") as Image
			_load_bundle_data.erase("hlod_atlas_img")
			if atlas_img != null:
				_enqueue_predecoded_texture("res://assets/vc/world/hlod/hlod_atlas.jpg", atlas_img)

			var known_snap: Dictionary = VCAssetLoader.snapshot_known_normal_paths()
			var init_metas: Array = _load_bundle_data.get("initial_metas", []) as Array
			for mv: Variant in init_metas:
				if mv is Dictionary:
					var md: Dictionary = mv as Dictionary
					var d_nm: String = String(md.get("name", ""))
					var d_gltf: String = String(md.get("path", ""))
					if d_nm != "" and d_gltf != "":
						var d_holder: Dictionary = {}
						var local_known: Dictionary = known_snap.duplicate()
						var d_tid: int = WorkerThreadPool.add_task(func() -> void:
							d_holder["res"] = VCAssetLoader.parse_gltf_async(d_gltf, d_nm, local_known)
						)
						_load_district_tasks[d_nm] = {"task_id": d_tid, "holder": d_holder}

			var h_list: Array = _load_bundle_data.get("hlod_names", []) as Array
			for hv: Variant in h_list:
				var hs: String = String(hv)
				if hs != "":
					_load_hlod_queue_names.append(hs)
			_pump_hlod_worker_pool()
			_loading_phase = 1
		return

	if _loading_phase == 1:
		var done_d: Array[String] = []
		for dk_v: Variant in _load_district_tasks.keys():
			var d_key: String = String(dk_v)
			var dt_e: Dictionary = _load_district_tasks[d_key] as Dictionary
			var d_tid2: int = int(dt_e.get("task_id", -1))
			if d_tid2 >= 0 and WorkerThreadPool.is_task_completed(d_tid2):
				WorkerThreadPool.wait_for_task_completion(d_tid2)
				var d_res: Dictionary = (dt_e.get("holder", {}) as Dictionary).get("res", {}) as Dictionary
				var miss_arr: Array = d_res.get("missing_normals", []) as Array
				if not miss_arr.is_empty():
					VCAssetLoader.register_missing_paths(miss_arr)
				var pre_imgs: Dictionary = d_res.get("normals", {}) as Dictionary
				for tp_v: Variant in pre_imgs.keys():
					var tp_s: String = String(tp_v)
					var t_im: Image = pre_imgs[tp_v] as Image
					_enqueue_predecoded_texture(tp_s, t_im)
				pre_imgs.clear()
				_load_parsed_districts[d_key] = d_res
				done_d.append(d_key)
		for fin_d: String in done_d:
			_load_district_tasks.erase(fin_d)

		var done_h: Array[String] = []
		for hk_v: Variant in _load_hlod_tasks.keys():
			var h_key: String = String(hk_v)
			var ht_e: Dictionary = _load_hlod_tasks[h_key] as Dictionary
			var h_tid2: int = int(ht_e.get("task_id", -1))
			if h_tid2 >= 0 and WorkerThreadPool.is_task_completed(h_tid2):
				WorkerThreadPool.wait_for_task_completion(h_tid2)
				var h_res: Dictionary = (ht_e.get("holder", {}) as Dictionary).get("res", {}) as Dictionary
				_load_parsed_hlods[h_key] = h_res
				done_h.append(h_key)
		for fin_h: String in done_h:
			_load_hlod_tasks.erase(fin_h)
		if not _load_hlod_queue_names.is_empty():
			_pump_hlod_worker_pool()

		var upload_budget: int = 14
		var uploaded: int = 0
		while uploaded < upload_budget and not _load_tex_upload_queue.is_empty():
			var up_item: Dictionary = _load_tex_upload_queue.pop_front()
			var up_path: String = String(up_item.get("path", ""))
			var up_img: Image = up_item.get("img") as Image
			if up_path != "" and up_img != null and not VCAssetLoader.has_cached_texture(up_path):
				var cost: int = 12 if up_img.get_width() >= 2048 else 1
				VCAssetLoader.register_predecoded_image(up_path, up_img)
				uploaded += cost

		var scene_st: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(MAIN_SCENE_PATH)
		var scene_done: bool = (
			scene_st == ResourceLoader.THREAD_LOAD_LOADED
			or scene_st == ResourceLoader.THREAD_LOAD_FAILED
			or scene_st == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE
		)
		if (
			_fade_dir == 0
			and scene_done
			and _load_district_tasks.is_empty()
			and _load_hlod_queue_names.is_empty()
			and _load_hlod_tasks.is_empty()
			and _load_tex_upload_queue.is_empty()
			and _load_hdri_pending.is_empty()
		):
			_loading_phase = 2
		return

	if _loading_phase == 2:
		_load_bundle_data["parsed_districts"] = _load_parsed_districts
		_load_bundle_data["parsed_hlods"] = _load_parsed_hlods
		_load_parsed_districts = {}
		_load_parsed_hlods = {}
		ViceCityWorld.set_preloaded_bundle(_load_bundle_data)
		_load_bundle_data = {}
		_load_queued_tex_paths.clear()

		var st_m: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(MAIN_SCENE_PATH)
		if st_m == ResourceLoader.THREAD_LOAD_LOADED:
			var packed: PackedScene = ResourceLoader.load_threaded_get(MAIN_SCENE_PATH) as PackedScene
			if packed != null:
				get_tree().change_scene_to_packed(packed)
			else:
				get_tree().change_scene_to_file(MAIN_SCENE_PATH)
		else:
			get_tree().change_scene_to_file(MAIN_SCENE_PATH)
		_loading_phase = 3
		return

	if _loading_phase == 3:
		var vc_w: ViceCityWorld = GameState.city_root as ViceCityWorld
		if vc_w == null or not is_instance_valid(vc_w):
			return
		vc_w.step_streaming_boot()
		if vc_w.is_initial_collision_ready():
			GameState.streaming_boot_holds_physics = false
			GameState.apply_pending_save_if_any()
			_loading_phase = 4
		return

	if _loading_phase == 4:
		var vc_w2: ViceCityWorld = GameState.city_root as ViceCityWorld
		var sp_w: WorldSpawner = GameState.spawner as WorldSpawner
		if vc_w2 != null and is_instance_valid(vc_w2) and not vc_w2.is_streaming_boot_complete():
			vc_w2.step_streaming_boot()
			return
		if sp_w != null and is_instance_valid(sp_w) and not sp_w.is_streaming_boot_complete():
			sp_w.step_streaming_boot()
			return
		if not AudioManager.poll_banks_ready():
			return
		GameState.streaming_boot_in_progress = false
		_loading_wait_frames = 0
		_loading_phase = 5
		return

	if _loading_phase == 5:
		_loading_wait_frames += 1
		if _loading_wait_frames >= 4 and _stage_elapsed >= 1.85 and _pending_next_stage == "":
			_begin_fade_to_stage("gameplay", 0.80)


func _finish_loading_into_gameplay() -> void:
	GameState.streaming_boot_holds_physics = false
	GameState.streaming_boot_in_progress = false
	AudioManager.ensure_banks_ready()
	hide_all()
	_clear_fade_overlay()
	if get_tree() != null:
		get_tree().paused = false
	GameState.apply_pending_save_if_any()
	GameState.call("_refresh_time_scale")
	_update_mouse_cursor_for_stage("hidden")
	GameState.trigger_screen_fade(0.75, Color(0.0, 0.0, 0.0, 1.0))


func _finish_return_to_main_menu() -> void:
	_initial_boot_completed = true
	_cleanup_loading_pipeline()
	AudioManager.stop_all_gameplay_audio()
	AudioManager.set_gameplay_audio_paused(false)
	GameState.reset_for_main_menu()
	if get_tree() != null:
		get_tree().paused = false
		get_tree().change_scene_to_file(BOOT_SCENE_PATH)
	visible = true
	_root_ctrl.visible = true
	_enter_stage("main_menu")


func _finish_quit_application() -> void:
	_cleanup_loading_pipeline()
	AudioManager.stop_all_gameplay_audio()
	AudioManager.set_gameplay_audio_paused(false)
	if get_tree() != null:
		get_tree().paused = false
	VCAssetLoader.clear_cache()
	get_tree().quit(0)


func _rebuild_left_rail() -> void:
	for ch: Node in _left_btn_box.get_children():
		ch.queue_free()
	_rail_buttons.clear()
	_rail_defs.clear()

	var is_en: bool = (GameState.get_ui_lang() == "en")
	if _stage == "main_menu":
		_left_logo.anchor_bottom = 0.42
		_left_btn_box.anchor_top = 0.45
		var has_sv: bool = GameState.has_any_save_slot()
		var start_lbl: String = ("resume" if has_sv else "start") if is_en else ("继续" if has_sv else "开始")
		_rail_defs = [
			{"id": "start_or_resume", "label": start_lbl, "mask": "btn_slant_resume.png"},
			{"id": "game", "label": "game" if is_en else "游戏", "mask": "btn_slant_game.png"},
			{"id": "options", "label": "options" if is_en else "选项", "mask": "btn_slant_options.png"},
			{"id": "exit", "label": "exit" if is_en else "离开", "mask": "btn_slant_gen.png"}
		]
	else:
		_left_logo.anchor_bottom = 0.30
		_left_btn_box.anchor_top = 0.32
		_rail_defs = [
			{"id": "resume", "label": "resume" if is_en else "继续", "mask": "btn_slant_resume.png"},
			{"id": "map", "label": "map" if is_en else "地图", "mask": "btn_slant_gen.png"},
			{"id": "game", "label": "game" if is_en else "游戏", "mask": "btn_slant_game.png"},
			{"id": "briefs", "label": "briefs" if is_en else "概要", "mask": "btn_slant_briefs.png"},
			{"id": "stats", "label": "stats" if is_en else "统计信息", "mask": "btn_slant_stats.png"},
			{"id": "options", "label": "options" if is_en else "选项", "mask": "btn_slant_options.png"},
			{"id": "exit", "label": "exit" if is_en else "离开", "mask": "btn_slant_gen.png"}
		]

	var count: int = _rail_defs.size()
	var step_a: float = 1.0 / float(maxi(count, 1))
	var f_sz: int = (38 if is_en else 30) if _stage == "main_menu" else (32 if is_en else 25)
	for i: int in range(count):
		var d: Dictionary = _rail_defs[i]
		var btn := FrontendWidgets.SlantButton.new()
		btn.btn_index = i
		btn.title_text = String(d["label"])
		btn.mask_tex = _get_tex(String(d["mask"]))
		btn.display_font = _display_font()
		btn.font_size = f_sz
		btn.anchor_left = 0.0
		btn.anchor_right = 1.0
		btn.anchor_top = float(i) * step_a + 0.01
		btn.anchor_bottom = float(i + 1) * step_a - 0.018
		btn.hovered.connect(_on_rail_hovered)
		btn.activated.connect(_on_rail_activated)
		_left_btn_box.add_child(btn)
		_rail_buttons.append(btn)


func _apply_right_panel_layout() -> void:
	if _left_rail == null or _right_panel == null or _map_canvas == null:
		return
	var full_map: bool = (_stage == "pause" and _map_fullscreen)
	_left_rail.visible = not full_map
	if full_map:
		_right_panel.anchor_left = 0.024
		_right_panel.anchor_top = 0.036
		_right_panel.anchor_right = 0.976
		_right_panel.anchor_bottom = 0.918
	else:
		_right_panel.anchor_left = 0.278
		_right_panel.anchor_top = 0.052
		_right_panel.anchor_right = 0.954
		_right_panel.anchor_bottom = 0.918
	_map_canvas.set_fullscreen_mode(full_map)


func _on_map_expand_requested() -> void:
	if _stage != "pause" or _confirm_overlay.visible:
		return
	for i: int in range(_rail_defs.size()):
		if String(_rail_defs[i].get("id", "")) == "map":
			_rail_idx = i
			break
	_map_fullscreen = true
	_focus_in_panel = true
	AudioManager.play_sfx("ui_select", -5.5, 1.02)
	_sync_rail_selection(false)


func _on_rail_hovered(idx: int) -> void:
	if _confirm_overlay.visible or _pending_next_stage != "" or (_stage == "pause" and _map_fullscreen):
		return
	if idx != _rail_idx:
		AudioManager.play_sfx("ui_highlight", -7.5, 1.0)


func _on_rail_activated(idx: int) -> void:
	if _confirm_overlay.visible or _pending_next_stage != "":
		return
	var clamped_idx: int = clampi(idx, 0, _rail_defs.size() - 1)
	var sid: String = String(_rail_defs[clamped_idx].get("id", ""))
	if sid == "start_or_resume":
		_rail_idx = clamped_idx
		_panel_visible_in_main = false
		_focus_in_panel = false
		_close_tab_confirmation(false)
		_sync_rail_selection(false)
		AudioManager.play_sfx("ui_select", -5.0, 1.0)
		var latest_slot: int = GameState.get_most_recent_save_slot()
		if latest_slot >= 0 and GameState.prepare_load_from_slot(latest_slot):
			_begin_fade_to_stage("loading")
		else:
			GameState.prepare_new_game_state()
			_begin_fade_to_stage("loading")
	elif sid == "resume":
		close_pause_menu()
	elif sid == "map":
		_rail_idx = clamped_idx
		_close_tab_confirmation(false)
		AudioManager.play_sfx("ui_select", -5.5, 1.0)
		_map_fullscreen = true
		_focus_in_panel = true
		_sync_rail_selection(false)
	elif sid == "exit":
		_rail_idx = clamped_idx
		if _stage == "main_menu":
			_panel_visible_in_main = false
			_focus_in_panel = false
		_close_tab_confirmation(false)
		_sync_rail_selection(false)
		AudioManager.play_sfx("ui_select", -5.5, 1.0)
		if _stage == "main_menu":
			_open_full_confirmation("quit_desktop")
		else:
			_open_full_confirmation("pause_exit_choice")
	else:
		_rail_idx = clamped_idx
		_close_tab_confirmation(false)
		AudioManager.play_sfx("ui_select", -5.5, 1.0)
		_panel_visible_in_main = true
		_focus_in_panel = true
		_sync_rail_selection(false)


func _sync_rail_selection(play_sound: bool = true) -> void:
	if play_sound:
		AudioManager.play_sfx("ui_highlight", -7.0, 1.0)
	for i: int in range(_rail_buttons.size()):
		var b: FrontendWidgets.SlantButton = _rail_buttons[i] as FrontendWidgets.SlantButton
		b.is_selected = (i == _rail_idx and not _focus_in_panel)
		b.is_panel_locked = (i == _rail_idx and _focus_in_panel)
		b.display_font = _display_font()
		b.queue_redraw()

	if _rail_defs.is_empty():
		return
	var sec_id: String = String(_rail_defs[_rail_idx].get("id", ""))
	var content_sec: String = sec_id
	if _stage == "pause":
		if sec_id == "resume":
			content_sec = "map"
		elif sec_id == "exit":
			content_sec = _active_section if _active_section != "" else "map"
	if content_sec != "map":
		_map_fullscreen = false
	_apply_right_panel_layout()

	var show_right: bool = false
	if _stage == "main_menu":
		show_right = _panel_visible_in_main and (sec_id in ["game", "options"])
		_bg_character.visible = not show_right
	else:
		show_right = true
		_bg_character.visible = false
	_right_panel.visible = show_right
	GameState.world_map_open = (_stage == "pause" and show_right and content_sec == "map")

	if show_right:
		if _active_section != content_sec:
			_active_section = content_sec
			_populate_section(content_sec, 0)
		else:
			if content_sec == "map":
				_map_canvas.set_fullscreen_mode(_map_fullscreen)
			else:
				_refresh_row_selection_visuals()
	else:
		_active_section = ""
		AudioManager.stop_menu_radio_preview()
	_update_footer_help()


func _populate_section(sec_id: String, initial_tab: int = 0) -> void:
	for ch: Node in _tab_bar_box.get_children():
		ch.queue_free()
	_tab_defs.clear()
	_tab_idx = 0
	_prev_game_tab_idx = 0
	_tab_nav_dir = 0
	_close_tab_confirmation(false)
	_status_toast_timer = 0.0
	if _status_toast_lbl != null:
		_status_toast_lbl.text = ""
	AudioManager.stop_menu_radio_preview()

	var is_en: bool = (GameState.get_ui_lang() == "en")
	if sec_id == "game":
		if _stage == "pause" and _safehouse_save_prompt:
			_tab_defs = [
				{"id": "save", "title": "save" if is_en else "保存"},
				{"id": "load", "title": "load game" if is_en else "加载游戏"},
				{"id": "new", "title": "new game" if is_en else "新游戏"},
				{"id": "delete", "title": "delete game" if is_en else "删除游戏"}
			]
		else:
			_tab_defs = [
				{"id": "load", "title": "load game" if is_en else "加载游戏"},
				{"id": "new", "title": "new game" if is_en else "新游戏"},
				{"id": "delete", "title": "delete game" if is_en else "删除游戏"}
			]
	elif sec_id == "options":
		_tab_defs = [
			{"id": "controls", "title": "controls" if is_en else "控制"},
			{"id": "gameplay", "title": "gameplay" if is_en else "游戏玩法"},
			{"id": "graphics", "title": "graphics" if is_en else "图形"},
			{"id": "audio", "title": "audio" if is_en else "音频"},
			{"id": "accessibility", "title": "display & lang" if is_en else "辅助功能"}
		]

	var is_map: bool = (sec_id == "map")
	var has_tabs: bool = not _tab_defs.is_empty()
	_right_top_bar.visible = not is_map
	_tab_bar_box.visible = has_tabs
	_q_hint_lbl.visible = has_tabs
	_e_hint_lbl.visible = has_tabs
	_section_banner_bg.visible = (not has_tabs and not is_map)
	_section_banner_accent.visible = (not has_tabs and not is_map)
	_section_banner_lbl.visible = (not has_tabs and not is_map)
	_status_toast_lbl.visible = not is_map

	if has_tabs:
		for i: int in range(_tab_defs.size()):
			var chip := FrontendWidgets.TabChipButton.new()
			chip.tab_idx = i
			chip.title_text = String(_tab_defs[i]["title"])
			chip.display_font = _display_font()
			chip.font_size = 24 if is_en else 20
			chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			chip.clicked.connect(func(t_i: int) -> void: _switch_tab(t_i, true, 0))
			_tab_bar_box.add_child(chip)
		_switch_tab(clampi(initial_tab, 0, _tab_defs.size() - 1), false, 0)
	else:
		_map_canvas.visible = is_map
		_list_scroll.visible = not is_map
		if is_map:
			_map_canvas.set_fullscreen_mode(_map_fullscreen)
			_map_canvas.reset_view_to_player()
		elif sec_id == "briefs":
			_section_banner_lbl.text = _tr("故事简报与街头通讯记录", "MISSION BRIEFS & PAGER LOG")
			_build_briefs_rows()
		elif sec_id == "stats":
			var cr: Dictionary = GameState.get_criminal_rating_info()
			_section_banner_lbl.text = _tr(
				"犯罪等级：%s (%d)   ·   总完成度：%.1f%%" % [String(cr["title"]), int(cr["score"]), GameState.get_completion_percentage()],
				"CRIMINAL RATING: %s (%d)   ·   COMPLETION: %.1f%%" % [String(cr["title"]), int(cr["score"]), GameState.get_completion_percentage()]
			)
			_build_stats_rows()
	_update_footer_help()


func _on_map_area_changed(area_title: String) -> void:
	if _active_section == "map" and _section_banner_lbl != null:
		_section_banner_lbl.text = _tr("地图区域：%s" % area_title, "MAP AREA: %s" % area_title)


func _switch_tab(new_idx: int, play_sfx: bool = true, nav_dir: int = 0) -> void:
	if _tab_defs.is_empty() or _pending_next_stage != "":
		return
	if _tab_idx >= 0 and _tab_idx < _tab_defs.size() and String(_tab_defs[_tab_idx]["id"]) != "new":
		_prev_game_tab_idx = _tab_idx
	_tab_nav_dir = nav_dir
	_tab_idx = posmod(new_idx, _tab_defs.size())
	_focus_in_panel = true
	if play_sfx:
		AudioManager.play_sfx("ui_highlight", -6.5, 1.05)
	for i: int in range(_tab_bar_box.get_child_count()):
		var chip: FrontendWidgets.TabChipButton = _tab_bar_box.get_child(i) as FrontendWidgets.TabChipButton
		if chip != null:
			chip.is_active = (i == _tab_idx)
			chip.display_font = _display_font()
			chip.queue_redraw()

	_close_tab_confirmation(false)
	_map_canvas.visible = false
	_list_scroll.visible = true
	var tid: String = String(_tab_defs[_tab_idx]["id"])
	AudioManager.stop_menu_radio_preview()
	if tid in ["save", "load", "delete"]:
		_build_save_slot_rows(tid)
	elif tid == "new":
		_clear_rows()
		_open_tab_confirmation("new_game", -1)
	else:
		_build_options_rows(tid)
		if tid == "audio":
			_sync_audio_tab_radio_preview()
	_update_footer_help()


func _clear_rows() -> void:
	for ch: Node in _list_vbox.get_children():
		ch.queue_free()
	_row_defs.clear()
	_row_widgets.clear()
	_row_idx = 0


func _append_row(def: Dictionary) -> void:
	var idx: int = _row_defs.size()
	_row_defs.append(def)
	var row := FrontendWidgets.MenuListRow.new()
	row.row_idx = idx
	row.row_kind = String(def.get("kind", "action"))
	row.label_text = String(def.get("label", ""))
	row.sub_text = String(def.get("sub", ""))
	row.value_text = String(def.get("value", ""))
	row.right_sub_text = String(def.get("right_sub", ""))
	row.slider_ratio = float(def.get("ratio", 0.5))
	row.accent_color = def.get("accent", FrontendWidgets.COL_PINK) as Color
	row.is_interactive = bool(def.get("interactive", row.row_kind != "header"))
	row.body_font = _font_body
	row.arrow_tex = _get_tex("arrow_select.png")
	row.slider_bar_tex = _get_tex("slider_bar.png")
	row.slider_thumb_tex = _get_tex("slider_thumb.png")
	var row_h: float = 74.0 if row.row_kind == "brief" else (64.0 if row.row_kind == "save_slot" else (44.0 if row.row_kind == "header" else 50.0))
	row.custom_minimum_size = Vector2(0.0, row_h)
	row.row_hovered.connect(_on_row_hovered)
	row.row_activated.connect(_on_row_activated)
	row.row_stepped.connect(_on_row_stepped)
	row.row_scrubbed.connect(_on_row_scrubbed)
	_list_vbox.add_child(row)
	_row_widgets.append(row)


func _finalize_rows() -> void:
	var pad_spacer := Control.new()
	pad_spacer.custom_minimum_size = Vector2(0.0, 14.0)
	pad_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list_vbox.add_child(pad_spacer)
	_row_idx = 0
	for i: int in range(_row_defs.size()):
		if bool(_row_defs[i].get("interactive", true)) and String(_row_defs[i].get("kind", "")) != "header":
			_row_idx = i
			break
	_refresh_row_selection_visuals()


func _refresh_row_selection_visuals() -> void:
	for i: int in range(_row_widgets.size()):
		var w: FrontendWidgets.MenuListRow = _row_widgets[i] as FrontendWidgets.MenuListRow
		w.is_selected = (_focus_in_panel and i == _row_idx)
		w.queue_redraw()
	if _focus_in_panel and _row_idx >= 0 and _row_idx < _row_widgets.size():
		var target_ctrl: Control = _row_widgets[_row_idx] as Control
		_list_scroll.ensure_control_visible.call_deferred(target_ctrl)


func _build_save_slot_rows(mode: String) -> void:
	_clear_rows()
	var slots: Array[Dictionary] = GameState.list_save_slots()
	if mode == "save" and GameState.active_mission_id != "":
		_append_row({
			"kind": "header",
			"label": _tr("执行主线任务期间无法手动保存进度", "Cannot manually save while on an active mission"),
			"value": "",
			"interactive": false
		})
	for meta: Dictionary in slots:
		var s_idx: int = int(meta.get("slot_index", 1))
		var exists: bool = bool(meta.get("exists", false))
		var slot_prefix: String = _tr("存档槽位 %d" % s_idx, "SAVE SLOT %d" % s_idx)
		if exists:
			var raw_title_s: String = String(meta.get("title", ""))
			var disp_title_s: String = _localize_save_text(raw_title_s)
			var raw_dist_s: String = String(meta.get("district", ""))
			var disp_dist_s: String = _localize_save_text(raw_dist_s)
			var title_s: String = "%s  —  %s" % [slot_prefix, disp_title_s]
			var sub_s: String = _tr(
				"%s  ·  第 %d 天 %s" % [raw_dist_s, int(meta.get("day_num", 1)), String(meta.get("clock_text", "22:00"))],
				"%s  ·  Day %d %s" % [disp_dist_s, int(meta.get("day_num", 1)), String(meta.get("clock_text", "22:00"))]
			)
			var val_s: String = "$%d   ·   %.1f%%" % [int(meta.get("cash", 0)), float(meta.get("completion_pct", 0.0))]
			_append_row({
				"kind": "save_slot",
				"id": "slot_action",
				"mode": mode,
				"slot_index": s_idx,
				"exists": true,
				"label": title_s,
				"sub": sub_s,
				"value": val_s,
				"right_sub": String(meta.get("saved_at_text", "")),
				"accent": FrontendWidgets.COL_PINK,
				"interactive": true
			})
		else:
			_append_row({
				"kind": "save_slot",
				"id": "slot_action",
				"mode": mode,
				"slot_index": s_idx,
				"exists": false,
				"label": "%s  —  %s" % [slot_prefix, _tr("空白存档槽位", "Empty Slot")],
				"sub": _tr("按 [Enter] 或点击将当前进度写入此槽位", "Select to save current progress") if mode == "save" else _tr("尚无存档记录", "No save data"),
				"value": "",
				"right_sub": "",
				"accent": Color(0.32, 0.42, 0.48),
				"interactive": true
			})
	_finalize_rows()


func _build_briefs_rows() -> void:
	_clear_rows()
	var is_en: bool = (GameState.get_ui_lang() == "en")
	for entry: Dictionary in GameState.brief_history:
		var col_arr: Array = entry.get("color", [1.0, 0.24, 0.52]) as Array
		var ac := Color(float(col_arr[0]), float(col_arr[1]), float(col_arr[2])) if col_arr.size() >= 3 else FrontendWidgets.COL_PINK
		var cat_raw: String = String(entry.get("category", ""))
		var txt_raw: String = String(entry.get("text", ""))
		var cat_disp: String = cat_raw
		var txt_disp: String = txt_raw
		if is_en:
			if HudEnObjectives.BRIEF_CATEGORY_EN.has(cat_raw.strip_edges()):
				cat_disp = String(HudEnObjectives.BRIEF_CATEGORY_EN[cat_raw.strip_edges()])
			else:
				cat_disp = HudController.translate_text_en(cat_raw)
			txt_disp = HudController.translate_text_en(txt_raw)
		_append_row({
			"kind": "brief",
			"label": cat_disp,
			"sub": txt_disp,
			"value": _tr("第 %d 天 · %s" % [int(entry.get("day", 1)), String(entry.get("time", "22:00"))], "Day %d · %s" % [int(entry.get("day", 1)), String(entry.get("time", "22:00"))]),
			"accent": ac,
			"interactive": true
		})
	_finalize_rows()


func _add_stat_row(zh_txt: String, en_txt: String, val_txt: String) -> void:
	_append_row({
		"kind": "stat",
		"label": _tr(zh_txt, en_txt),
		"value": val_txt,
		"interactive": true
	})


static func _fmt_duration_hms(sec_raw: float) -> String:
	var tot: int = maxi(0, int(roundf(sec_raw)))
	var hh: int = tot / 3600
	var mm: int = (tot % 3600) / 60
	var ss: int = tot % 60
	return "%02d:%02d:%02d" % [hh, mm, ss]


func _build_stats_rows() -> void:
	_clear_rows()
	var owned_props: int = 0
	var daily_rev: int = 0
	for p: Dictionary in GameState.properties:
		if bool(p.get("owned", false)):
			owned_props += 1
			daily_rev += int(p.get("daily_income", 0))
	var crim: Dictionary = GameState.get_criminal_rating_info()
	var media: Dictionary = GameState.get_media_attention_info()
	var fav_radio: String = GameState.get_favorite_radio_station_name()
	var acc_pct: float = (100.0 * float(GameState.bullets_hit) / float(maxi(1, GameState.bullets_fired))) if GameState.bullets_fired > 0 else 0.0
	var assassinations_done: int = 0
	for aid_m: String in ["road_kill", "waste_the_wife", "autocide", "check_out_at_the_check_in", "loose_ends"]:
		if GameState.completed_missions.has(aid_m):
			assassinations_done += 1
	var pilot_rank: String = _tr("见习学员", "Trainee")
	if GameState.flight_hours_sec >= 1800.0:
		pilot_rank = _tr("王牌机长", "Ace Captain")
	elif GameState.flight_hours_sec >= 600.0:
		pilot_rank = _tr("资深飞行员", "Commercial Pilot")
	elif GameState.flight_hours_sec >= 120.0:
		pilot_rank = _tr("初级飞行员", "Private Pilot")

	_add_stat_row("总游戏完成度", "Percentage Completed", "%.1f%%" % GameState.get_completion_percentage())
	_add_stat_row("犯罪评级称号", "Criminal Rating", "%s (%d)" % [String(crim.get("title", "")), int(crim.get("score", 0))])
	_add_stat_row("最高媒体关注度评级", "Highest Media Attention", "%s (%d)" % [String(media.get("title", "")), int(media.get("score", 0))])
	_add_stat_row("累计游玩时长", "Playing Time", _fmt_duration_hms(GameState.play_time_sec))
	_add_stat_row("罪恶都市历时天数", "Days Passed in Game", _tr("%d 天 (%s)" % [GameState.clock_days_passed + 1, GameState.format_clock_text()], "Day %d (%s)" % [GameState.clock_days_passed + 1, GameState.format_clock_text()]))
	var cur_dist_disp: String = GameState.current_district if GameState.current_district != "" else "OCEAN BEACH"
	if GameState.get_ui_lang() == "en":
		cur_dist_disp = HudController.localize_district_name_en(cur_dist_disp)
	_add_stat_row("当前所在街区", "Current District", cur_dist_disp)
	_add_stat_row("安全屋存盘次数", "Safehouse Visits", "%d" % GameState.safehouse_saves_count)
	_add_stat_row("作弊激活次数", "Times Cheated", "%d" % GameState.times_cheated)

	_add_stat_row("随身持有现金", "Cash On Hand", "$%d" % GameState.cash)
	_add_stat_row("已掌控商业资产与安全屋", "Properties Owned", "%d / %d" % [owned_props, GameState.properties.size()])
	_add_stat_row("每日资产分红总额", "Daily Property Revenue", "$%d" % daily_rev)
	_add_stat_row("已完成资产核心主线", "Asset Enterprises Completed", "%d / 9" % GameState.completed_assets.size())
	_add_stat_row("武器与弹药购置总支出", "Weapon Budget", "$%d.00" % GameState.weapon_budget_spent)
	_add_stat_row("服装行头购置总支出", "Fashion Budget", "$%d.00" % GameState.fashion_budget_spent)
	_add_stat_row("商业地产收购总支出", "Property Budget", "$%d.00" % GameState.property_budget_spent)
	_add_stat_row("喷漆与改装总支出", "Auto Painting & Repair Budget", "$%d.00" % GameState.auto_repair_budget_spent)
	_add_stat_row("摧毁公私财产估值总额", "Property Destroyed", "$%d" % GameState.property_destroyed_value)
	_add_stat_row("医疗与警局保释罚没总额", "Hospital & Bail Costs", "$%d" % GameState.hospital_bail_spent)
	_add_stat_row("极点俱乐部贵宾包厢消费", "Pole Position Club Spend", "$%d" % GameState.pole_position_spent)

	_add_stat_row("任务尝试总次数", "Mission Attempts", "%d" % maxi(GameState.mission_attempts, GameState.completed_missions.size()))
	_add_stat_row("已完成主线与支线任务", "Missions Passed", "%d / %d" % [GameState.completed_missions.size(), MissionManager.MISSION_CATALOG.size()])
	_add_stat_row("隐藏包裹收集进度", "Hidden Packages Found", "%d / %d" % [GameState.hidden_packages_collected.size(), GameState.HIDDEN_PACKAGES_TOTAL])
	_add_stat_row("街头暴走通关进度", "Rampages Passed", "%d / %d" % [GameState.rampages_completed.size(), GameState.RAMPAGES_TOTAL])
	_add_stat_row("极限飞车特技完成数", "Unique Jumps Completed", "%d / %d" % [GameState.stunts_completed, GameState.UNIQUE_STUNTS_TOTAL])
	_add_stat_row("商铺劫掠得手数", "Stores Knocked Off", "%d / %d" % [GameState.stores_robbed, GameState.ROBBABLE_STORES_TOTAL])
	_add_stat_row("公用电话暗杀合约完成数", "Assassination Contracts Completed", "%d / 5" % assassinations_done)
	_add_stat_row("阳光车行求购名车交付数", "Sunshine Autos Cars Imported", "%d / 24" % GameState.sunshine_import_delivered.size())

	_add_stat_row("当前通缉星级", "Current Wanted Stars", "%d ★" % GameState.wanted_level)
	_add_stat_row("累计招致通缉星总数", "Total Number of Wanted Stars Attained", "%d" % GameState.wanted_stars_attained)
	_add_stat_row("累计成功摆脱通缉星总数", "Total Number of Wanted Stars Evaded", "%d" % GameState.wanted_stars_evaded)
	_add_stat_row("好市民协助抓捕奖金次数", "Good Citizen Bonuses", "%d" % GameState.good_citizen_bonuses)
	_add_stat_row("累计击倒敌对目标", "People You've Wasted", "%d" % GameState.total_kills)
	_add_stat_row("他人互殴死伤人数", "People Wasted by Others", "%d" % GameState.people_wasted_by_others)
	_add_stat_row("帮派武装分子击毙数", "Gang Members Wasted", "%d" % GameState.gang_members_killed)
	_add_stat_row("最结仇敌对帮派", "Least Favorite Gang", _tr(GameState.get_least_favorite_gang_name(false), GameState.get_least_favorite_gang_name(true)))
	_add_stat_row("街头不法罪犯歼灭数", "Criminals Wasted", "%d" % GameState.criminals_killed)
	_add_stat_row("执法与特勤人员冲突击倒数", "Law Enforcement Wasted", "%d" % GameState.law_killed)
	_add_stat_row("精准爆头击杀数", "Number of Headshots", "%d" % GameState.headshots_count)
	_add_stat_row("炸药与爆破物消耗量", "Kgs of Explosives Used", "%d kg" % GameState.explosives_used_kg)
	_add_stat_row("相机拍摄照片张数", "Photographs Taken", "%d" % GameState.photographs_taken)
	_add_stat_row("子弹发射总数", "Bullets Fired", "%d" % GameState.bullets_fired)
	_add_stat_row("子弹有效命中数", "Bullets That Hit", "%d" % GameState.bullets_hit)
	_add_stat_row("枪械综合命中率", "Shooting Accuracy", "%.1f%%" % acc_pct)
	_add_stat_row("摧毁陆地机动车辆数", "Road Vehicles Destroyed", "%d" % GameState.road_vehicles_destroyed)
	_add_stat_row("摧毁海上船只数", "Boats Destroyed", "%d" % GameState.boats_destroyed)
	_add_stat_row("摧毁直升机与飞机数", "Planes & Helicopters Destroyed", "%d" % GameState.aircraft_destroyed)
	_add_stat_row("击爆载具轮胎总数", "Tires Popped with Gunfire", "%d" % GameState.tires_popped)
	_add_stat_row("狙击海鸥命中数", "Seagulls Sniped", "%d" % GameState.seagulls_sniped)
	_add_stat_row("医院急诊抢救次数", "Hospital Visits", "%d" % GameState.hospital_visits)
	_add_stat_row("被警方逮捕次数", "Times Busted", "%d" % GameState.times_busted)
	_add_stat_row("深水溺亡次数", "Fishes Fed", "%d" % GameState.times_drowned)
	_add_stat_row("喷漆改车行光顾次数", "Pay 'n' Spray Visits", "%d" % GameState.spray_visits_count)

	_add_stat_row("步行累计里程", "Distance Traveled on Foot", "%.2f km" % (GameState.distance_on_foot_m * 0.001))
	_add_stat_row("四轮汽车累计行驶里程", "Distance Traveled by Car", "%.2f km" % (GameState.distance_by_car_m * 0.001))
	_add_stat_row("摩托车累计骑行里程", "Distance Traveled by Bike", "%.2f km" % (GameState.distance_by_bike_m * 0.001))
	_add_stat_row("船只累计航行里程", "Distance Traveled by Boat", "%.2f km" % (GameState.distance_by_boat_m * 0.001))
	_add_stat_row("飞行器累计航程", "Distance Traveled by Helicopter", "%.2f km" % (GameState.distance_by_heli_m * 0.001))
	_add_stat_row("高尔夫球车累计里程", "Distance Traveled by Golf Cart", "%.2f km" % (GameState.distance_by_golf_cart_m * 0.001))
	_add_stat_row("总行程里程合计", "Total Distance Traveled", "%.2f km" % ((GameState.distance_on_foot_m + GameState.distance_by_car_m + GameState.distance_by_bike_m + GameState.distance_by_boat_m + GameState.distance_by_heli_m + GameState.distance_by_golf_cart_m) * 0.001))
	_add_stat_row("飞行执飞累计时长", "Flight Hours", _fmt_duration_hms(GameState.flight_hours_sec))
	_add_stat_row("飞行员资格等级", "Pilot Ranking", pilot_rank)
	_add_stat_row("最高陆地极速纪录", "Top Vehicle Speed", "%.1f km/h" % GameState.top_speed_kmh)
	_add_stat_row("摩托翘头特技最长时间", "Longest Wheelie Time", "%.1f s" % GameState.wheelie_best_sec)
	_add_stat_row("摩托翘头特技最远距离", "Longest Wheelie Distance", "%.1f m" % GameState.wheelie_best_m)
	_add_stat_row("摩托翘尾特技最长时间", "Longest Stoppie Time", "%.1f s" % GameState.stoppie_best_sec)
	_add_stat_row("摩托翘尾特技最远距离", "Longest Stoppie Distance", "%.1f m" % GameState.stoppie_best_m)
	_add_stat_row("四轮车单侧双轮行驶最长时间", "Longest 2 Wheels Time", "%.1f s" % GameState.two_wheels_best_sec)
	_add_stat_row("四轮车单侧双轮行驶最远距离", "Longest 2 Wheels Distance", "%.1f m" % GameState.two_wheels_best_m)
	_add_stat_row("飞车跳跃最远水平距离", "Maximum INSANE Jump Distance", "%.1f m" % GameState.insane_jump_max_dist_m)
	_add_stat_row("飞车跳跃最大腾空高度", "Maximum INSANE Jump Height", "%.1f m" % GameState.insane_jump_max_height_m)
	_add_stat_row("飞车跳跃最多空中翻转", "Maximum INSANE Jump Flips", "%d" % GameState.insane_jump_max_flips)
	_add_stat_row("飞车跳跃最大空中旋转角", "Maximum INSANE Jump Rotation", "%d°" % GameState.insane_jump_max_rotation_deg)
	_add_stat_row("历史最高疯狂特技评级", "Best INSANE Stunt Awarded", _tr(GameState.get_best_insane_stunt_title(false), GameState.get_best_insane_stunt_title(true)))
	_add_stat_row("海滩排球连续顶球最高纪录", "Keepie-Uppy Beach Ball Record", "%d" % GameState.keepie_uppy_best)

	_add_stat_row("警车义警执法最高等级", "Highest Vigilante Mission Level", "%d" % maxi(GameState.highest_vigilante_level, 12 if GameState.max_armor_bonus_unlocked else 0))
	_add_stat_row("义警任务累计击毙逃犯数", "Criminals Killed on Vigilante Mission", "%d" % GameState.vigilante_criminals_killed)
	_add_stat_row("救护车急救最高等级", "Highest Paramedic Mission Level", "%d" % maxi(GameState.highest_paramedic_level, 12 if GameState.infinite_sprint_unlocked else 0))
	_add_stat_row("救护车累计救治伤员人数", "Patients Saved in Ambulance", "%d" % GameState.people_saved_ambulance)
	_add_stat_row("消防车灭火最高等级", "Highest Firefighter Mission Level", "%d" % maxi(GameState.highest_firefighter_level, 12 if GameState.fireproof_player else 0))
	_add_stat_row("消防车累计扑灭火情总数", "Total Fires Extinguished", "%d" % GameState.fires_extinguished_total)
	_add_stat_row("热披萨累计送达份数", "Pizzas Delivered", "%d" % GameState.pizzas_delivered_total)
	_add_stat_row("出租车累计送达乘客数", "Passengers Dropped Off", "%d" % GameState.taxi_fares_completed)
	_add_stat_row("出租车营运累计车费收入", "Cash Made in Taxi", "$%d" % GameState.taxi_cash_earned)
	_add_stat_row("樱桃波普雪糕车累计售出单数", "Cherry Popper Deals Made", "%d" % GameState.ice_cream_deals_total)
	_add_stat_row("市中心靶场最佳射击得分", "Shooting Range Best Score", "%d" % GameState.rifle_range_best_score)
	_add_stat_row("血环竞技累计撞毁战车数", "Bloodring Kills", "%d" % GameState.bloodring_kills)
	_add_stat_row("血环竞技最长存活目标秒数", "Longest Time in Bloodring", "%d s" % GameState.longest_bloodring_sec)
	_add_stat_row("热圈耐力赛最佳完赛名次", "Best Position in Hotring", ("#%d" % GameState.hotring_best_pos) if GameState.hotring_best_pos > 0 else "--")
	_add_stat_row("热圈耐力赛最快完赛用时", "Fastest Time in Hotring", _fmt_duration_hms(float(GameState.hotring_best_time_sec)) if GameState.hotring_best_time_sec > 0 else "--")
	_add_stat_row("热圈耐力赛最快单圈用时", "Fastest Lap Time in Hotring", ("%.2f s" % GameState.hotring_best_lap_sec) if GameState.hotring_best_lap_sec > 0.01 else "--")
	_add_stat_row("泥地摩托障碍赛最快完赛用时", "Fastest Time in Dirtring", _fmt_duration_hms(float(GameState.dirtring_best_sec)) if GameState.dirtring_best_sec > 0 else "--")
	_add_stat_row("立体车库疯狂绕桩最快纪录", "Cone Crazy Best Time", ("%d s" % GameState.cone_crazy_best_sec) if GameState.cone_crazy_best_sec < 999999 else "--")
	_add_stat_row("海地泥地摩托计时赛最快纪录", "Trial By Dirt Best Time", _fmt_duration_hms(float(GameState.trial_by_dirt_best_sec)) if GameState.trial_by_dirt_best_sec < 999999 else "--")
	_add_stat_row("海地越野吉普计时赛最快纪录", "Test Track Best Time", _fmt_duration_hms(float(GameState.test_track_best_sec)) if GameState.test_track_best_sec < 999999 else "--")
	const RACE_ROWS: Array[Array] = [
		["sunshine_race_1", "街头竞速最佳 · 码头冲刺", "Best Time · Terminal Velocity"],
		["sunshine_race_2", "街头竞速最佳 · 海景巡航", "Best Time · Ocean Drive"],
		["sunshine_race_3", "街头竞速最佳 · 边境狂飙", "Best Time · Border Run"],
		["sunshine_race_4", "街头竞速最佳 · 都市突围", "Best Time · Capital Cruise"],
		["sunshine_race_5", "街头竞速最佳 · 环岛拉力", "Best Time · Tour!"],
		["sunshine_street_race", "街头竞速最佳 · 罪城耐力王", "Best Time · V.C. Endurance"],
	]
	for rr: Array in RACE_ROWS:
		var r_sec: int = int(GameState.street_race_best_sec.get(String(rr[0]), 0))
		_add_stat_row(String(rr[1]), String(rr[2]), _fmt_duration_hms(float(r_sec)) if r_sec > 0 else "--")
	const RC_ROWS: Array[Array] = [
		["top_fun_rc_bandit", "遥控赛事最佳 · 海滩沙地赛", "Best Time · RC Bandit Race"],
		["top_fun_rc_baron", "遥控赛事最佳 · 商场天台空战", "Best Time · RC Baron Race"],
		["top_fun_rc_raider", "遥控赛事最佳 · 机场货运穿环", "Best Time · RC Raider Pickup"],
	]
	for rcr: Array in RC_ROWS:
		var rc_sec: int = int(GameState.rc_race_best_sec.get(String(rcr[0]), 0))
		_add_stat_row(String(rcr[1]), String(rcr[2]), _fmt_duration_hms(float(rc_sec)) if rc_sec > 0 else "--")
	const CHOPPER_ROWS: Array[Array] = [
		["chopper_checkpoint_ocean", "直升机穿环最佳 · 海洋海滩", "Best Time · Ocean Beach Chopper"],
		["chopper_checkpoint_vp", "直升机穿环最佳 · 罪恶角", "Best Time · Vice Point Chopper"],
		["chopper_checkpoint_lh", "直升机穿环最佳 · 小海地", "Best Time · Little Haiti Chopper"],
		["chopper_checkpoint_dt", "直升机穿环最佳 · 市中心", "Best Time · Downtown Chopper"],
	]
	for chr_row: Array in CHOPPER_ROWS:
		var ck: String = String(chr_row[0])
		var c_sec: int = int(GameState.chopper_checkpoint_best_sec.get(ck, 0))
		_add_stat_row(String(chr_row[1]), String(chr_row[2]), _fmt_duration_hms(float(c_sec)) if c_sec > 0 else "--")

	_add_stat_row("最喜爱的车载广播电台", "Most Favorite Radio Station", fav_radio)
	_add_stat_row("最冷落的车载广播电台", "Least Favorite Radio Station", GameState.get_least_favorite_radio_station_name())
	for st: Dictionary in GameState.RADIO_STATIONS:
		var sid: String = String(st.get("id", "off"))
		if sid == "off":
			continue
		var sname: String = String(st.get("name", sid)).split(" ·")[0]
		var s_listen: float = float(GameState.radio_listen_seconds.get(sid, 0.0))
		_add_stat_row("电台收听时长 · %s" % sname, "Radio Listening Time · %s" % sname, _fmt_duration_hms(s_listen))

	_finalize_rows()


func _add_choice_setting(key: String, label: String, choices: Array[String]) -> void:
	var raw_v: Variant = GameState.user_settings.get(key, 0)
	var cur_i: int = 0
	if typeof(raw_v) == TYPE_BOOL:
		cur_i = 1 if bool(raw_v) else 0
	elif key == "language":
		cur_i = 1 if String(raw_v) == "en" else 0
	else:
		cur_i = clampi(int(raw_v), 0, choices.size() - 1)
	_append_row({
		"kind": "choice",
		"setting_key": key,
		"is_bool": typeof(raw_v) == TYPE_BOOL,
		"choices": choices,
		"choice_idx": cur_i,
		"label": label,
		"value": choices[cur_i],
		"interactive": true
	})


func _add_slider_setting(key: String, label: String, min_v: float, max_v: float, step_v: float, as_pct: bool = true) -> void:
	var cur_v: float = clampf(float(GameState.user_settings.get(key, min_v)), min_v, max_v)
	var ratio: float = (cur_v - min_v) / maxf(max_v - min_v, 0.0001)
	var txt: String = "%d%%" % int(roundf(cur_v * 100.0)) if as_pct else "%.2f" % cur_v
	_append_row({
		"kind": "slider",
		"setting_key": key,
		"min_v": min_v,
		"max_v": max_v,
		"step_v": step_v,
		"as_pct": as_pct,
		"ratio": ratio,
		"label": label,
		"value": txt,
		"interactive": true
	})


func _build_options_rows(cat_id: String) -> void:
	_clear_rows()
	var off_on: Array[String] = [_tr("关", "Off"), _tr("开", "On")]
	if cat_id == "controls":
		_add_choice_setting("control_scheme", _tr("控制配置方案", "Control Configuration"), [_tr("标准键鼠", "Standard"), _tr("经典 1986", "Classic 1986")])
		_add_slider_setting("mouse_sens_x", _tr("鼠标水平灵敏度", "Mouse Sensitivity X"), 0.25, 2.25, 0.10, false)
		_add_slider_setting("mouse_sens_y", _tr("鼠标垂直灵敏度", "Mouse Sensitivity Y"), 0.25, 2.25, 0.10, false)
		_add_slider_setting("aim_sens", _tr("瞄准缩放灵敏度", "Aiming Sensitivity"), 0.25, 2.00, 0.10, false)
		_add_choice_setting("invert_y", _tr("反转垂直视角", "Invert Look Y-Axis"), off_on)
		_add_slider_setting("steer_sens", _tr("载具转向响应灵敏度", "Steering Sensitivity"), 0.50, 1.80, 0.10, false)
		_append_row({"kind": "header", "label": _tr("键盘与鼠标自定义改键（回车或点击重设 · 按 [R] 恢复默认）", "CUSTOM KEY & MOUSE BINDINGS (ENTER TO REBIND · [R] DEFAULT)"), "value": "", "interactive": false})
		var rebind_defs: Array[Array] = [
			["move_forward", _tr("向前移动 / 载具加速", "Move Forward / Accelerate")],
			["move_back", _tr("向后退步 / 载具刹车倒车", "Move Back / Brake & Reverse")],
			["move_left", _tr("向左横移 / 载具左转", "Strafe Left / Steer Left")],
			["move_right", _tr("向右横移 / 载具右转", "Strafe Right / Steer Right")],
			["fire", _tr("开火 / 挥拳 / 侧视车内开火", "Fire Weapon / Melee / Drive-By Fire")],
			["aim", _tr("步行精确瞄准 / 锁定目标", "On-Foot Aim / Target Lock")],
			["vehicle_look_left", _tr("车内左侧探窗瞄准（配合左键射击）", "Vehicle Look Left (Hold + Fire for Drive-By)")],
			["vehicle_look_right", _tr("车内右侧探窗瞄准（配合左键射击）", "Vehicle Look Right (Hold + Fire for Drive-By)")],
			["interact", _tr("上下载具 / 步入互动", "Enter or Exit Vehicle")],
			["sprint", _tr("冲刺奔跑 / 直升机拉升", "Sprint / Helicopter Climb")],
			["walk_slow", _tr("慢速步行", "Walk Slowly")],
			["jump_handbrake", _tr("跳跃 / 载具手刹漂移", "Jump / Vehicle Handbrake")],
			["crouch_toggle", _tr("原地蹲伏射击姿态", "Crouch Stance")],
			["reload", _tr("装填弹匣", "Reload Weapon")],
			["radio_next", _tr("下一车载电台频道", "Next Radio Station")],
			["radio_prev", _tr("上一车载电台频道", "Previous Radio Station")],
			["sub_mission", _tr("开启/关闭特种车辆支线任务", "Toggle Vehicle Sub-Mission")],
			["shop_buy", _tr("收购商业资产 / 购买项目", "Purchase Property / Store Item")],
			["horn", _tr("鸣喇叭 / 警笛 / 液压弹跳", "Horn / Siren / Hydraulics")],
			["camera_toggle", _tr("切换镜头远近与视角", "Cycle Camera View")],
			["map_toggle", _tr("打开全岛交互大地图", "Open Vice City Map")],
		]
		for rb: Array in rebind_defs:
			var act_nm: String = String(rb[0])
			var val_str: String = _tr("[请按键或点击鼠标...]", "[PRESS KEY OR MOUSE...]") if _capturing_rebind_action == act_nm else GameState.get_action_binding_label(act_nm)
			_append_row({"kind": "keybind", "action_name": act_nm, "label": String(rb[1]), "value": val_str, "interactive": true})
	elif cat_id == "gameplay":
		_add_choice_setting("traffic_density", _tr("街头车流与行人密度", "Traffic & Pedestrian Density"), [_tr("清爽", "Light"), _tr("经典", "Classic"), _tr("繁华", "Dense")])
		_add_choice_setting("targeting_mode", _tr("武器瞄准模式", "Targeting Mode"), [_tr("辅助瞄准", "Assisted"), _tr("经典锁定", "Classic"), _tr("自由准星", "Free Aim")])
		_add_choice_setting("classic_radar", _tr("经典平面正交雷达", "Classic Top-Down Radar"), off_on)
		_add_choice_setting("veh_cam_height", _tr("驾驶追尾镜头高度", "Vehicle Camera Height"), [_tr("低视角", "Low"), _tr("高视野", "High")])
		_add_choice_setting("pause_on_focus_loss", _tr("切换窗口时自动暂停", "Pause Game on Focus Loss"), off_on)
	elif cat_id == "graphics":
		_add_choice_setting("graphics_preset_idx", _tr("总体画质与温控档位", "Graphics Quality Preset"), [_tr("静音省电", "Eco Quiet"), _tr("均衡流畅", "Balanced"), _tr("电影全特效", "Cinema Ultra")])
		_add_choice_setting("display_mode", _tr("屏幕显示模式", "Screen Mode"), [_tr("窗口模式", "Windowed"), _tr("独占全屏", "Fullscreen"), _tr("无边框全屏", "Borderless")])
		_add_choice_setting("fps_limit_idx", _tr("最高帧率上限", "Frame Rate Limit"), ["30 FPS", "60 FPS", "120 FPS", _tr("无限制", "Unlimited")])
		_add_choice_setting("vsync", _tr("垂直同步 (VSync)", "Vertical Sync"), off_on)
		_add_slider_setting("distance_scale", _tr("街区远景加载距离", "Distance Scaling"), 0.65, 1.45, 0.05, true)
		_add_choice_setting("aa_mode", _tr("抗锯齿平滑度", "Anti-Aliasing"), [_tr("关闭", "Off"), "FXAA", "FXAA + 2x MSAA", "FXAA + 4x MSAA"])
		_add_choice_setting("shadow_quality", _tr("太阳动态阴影品质", "Shadow Quality"), [_tr("柔和标准", "Medium"), _tr("高清锐利", "High"), _tr("四级电影级联", "Ultra Cascade")])
		_add_choice_setting("ssao", _tr("环境光遮蔽 (SSAO)", "Ambient Occlusion"), off_on)
		_add_choice_setting("bloom_level", _tr("霓虹光学泛光", "Neon Bloom"), [_tr("关闭", "Off"), _tr("经典克制", "Standard"), _tr("浓郁胶片", "Rich")])
		_add_slider_setting("brightness", _tr("画面亮度", "Brightness"), 0.75, 1.30, 0.05, true)
		_add_slider_setting("contrast", _tr("画面对比度", "Contrast"), 0.80, 1.30, 0.05, true)
	elif cat_id == "audio":
		_add_slider_setting("music_volume", _tr("音乐与电台音量", "Music & Radio Volume"), 0.0, 1.0, 0.05, true)
		_add_slider_setting("sfx_volume", _tr("枪械与引擎音效音量", "SFX Volume"), 0.0, 1.0, 0.05, true)
		_add_slider_setting("dialogue_volume", _tr("人物语音对白音量", "Dialogue Volume"), 0.0, 1.0, 0.05, true)
		_add_choice_setting("auto_tune", _tr("上车自动调频至偏爱电台", "Auto-Tune Radio"), off_on)
		var st_names: Array[String] = []
		for st: Dictionary in GameState.RADIO_STATIONS:
			st_names.append(String(st.get("name", "FLASH FM")).split(" ·")[0])
		_add_choice_setting("default_radio_idx", _tr("电台频道试听与默认电台", "Radio Station Preview"), st_names)
	elif cat_id == "accessibility":
		_add_choice_setting("language", _tr("界面与菜单语言", "Menu Language"), ["简体中文", "English"])
		_add_choice_setting("subtitles", _tr("剧情与电台字幕", "Subtitles"), off_on)
		_add_choice_setting("subtitle_size", _tr("字幕显示字号", "Subtitle Size"), [_tr("紧凑", "Small"), _tr("标准", "Medium"), _tr("醒目大字", "Large")])
		_add_choice_setting("help_text_size", _tr("操作提示字号", "Help Prompt Size"), [_tr("标准", "Normal"), _tr("放大", "Large")])
		_add_choice_setting("screen_shake", _tr("爆炸与碰撞镜头震动", "Camera Shake"), off_on)
	_finalize_rows()


func _sync_audio_tab_radio_preview() -> void:
	var r_idx: int = clampi(int(GameState.user_settings.get("default_radio_idx", 0)), 0, GameState.RADIO_STATIONS.size() - 1)
	var st_info: Dictionary = GameState.RADIO_STATIONS[r_idx]
	var st_id: String = String(st_info.get("id", "off"))
	if st_id != "off":
		AudioManager.preview_menu_radio(st_id)
		_show_panel_toast("%s  ·  %s" % [String(st_info.get("freq", "")), String(st_info.get("genre", ""))])
	else:
		AudioManager.stop_menu_radio_preview()
		_show_panel_toast(_tr("车载收音机已设为默认关闭", "Radio set to OFF"))


func _show_panel_toast(msg: String) -> void:
	if _status_toast_lbl != null:
		_status_toast_lbl.text = msg
		_status_toast_timer = 3.6


func _on_row_hovered(idx: int) -> void:
	if _confirm_overlay.visible or _is_tab_confirm_open() or _pending_next_stage != "" or idx < 0 or idx >= _row_defs.size():
		return
	if not bool(_row_defs[idx].get("interactive", true)):
		return
	if not _focus_in_panel or _row_idx != idx:
		_focus_in_panel = true
		_row_idx = idx
		AudioManager.play_sfx("ui_highlight", -7.5, 1.02)
		_sync_rail_selection(false)


func _on_row_activated(idx: int) -> void:
	if _confirm_overlay.visible or _is_tab_confirm_open() or _pending_next_stage != "" or idx < 0 or idx >= _row_defs.size():
		return
	_focus_in_panel = true
	_row_idx = idx
	var def: Dictionary = _row_defs[idx]
	var kind: String = String(def.get("kind", ""))
	if kind == "choice":
		_on_row_stepped(idx, 1)
		return
	if kind == "keybind":
		var act_to_bind: String = String(def.get("action_name", ""))
		if act_to_bind != "":
			_capturing_rebind_action = act_to_bind
			_capturing_rebind_row_idx = idx
			if idx < _row_widgets.size():
				var kw: FrontendWidgets.MenuListRow = _row_widgets[idx] as FrontendWidgets.MenuListRow
				kw.value_text = _tr("[请按键或点击鼠标...]", "[PRESS KEY OR MOUSE...]")
				kw.queue_redraw()
			AudioManager.play_sfx("ui_select", -5.5, 1.08)
			_show_panel_toast(_tr("请按下新的键盘按键或鼠标按键（按 Esc 取消）", "Press a new key or mouse button (Esc to cancel)"))
		return
	var aid: String = String(def.get("id", ""))
	if aid == "slot_action":
		var mode: String = String(def.get("mode", "load"))
		var s_idx: int = int(def.get("slot_index", 1))
		var exists: bool = bool(def.get("exists", false))
		if mode == "save":
			if GameState.active_mission_id != "":
				AudioManager.play_sfx("ui_error", -4.5, 1.0)
				_show_panel_toast(_tr("执行任务期间无法保存进度！", "Cannot save during an active mission!"))
				return
			if GameState.has_cheated:
				AudioManager.play_sfx("ui_select", -5.5, 1.0)
				_tab_confirm_slot_exists = exists
				_open_tab_confirmation("cheat_save_warning", s_idx)
			elif exists:
				AudioManager.play_sfx("ui_select", -5.5, 1.0)
				_open_tab_confirmation("overwrite_save", s_idx)
			else:
				if _commit_manual_safehouse_save(s_idx):
					AudioManager.play_sfx("ui_select", -4.5, 1.06)
					_finalize_after_safehouse_save()
		elif mode == "load":
			if not exists:
				AudioManager.play_sfx("ui_error", -5.0, 1.0)
				_show_panel_toast(_tr("该槽位尚无存档数据", "Selected slot is empty"))
				return
			AudioManager.play_sfx("ui_select", -5.5, 1.0)
			_open_tab_confirmation("load_slot", s_idx)
		elif mode == "delete":
			if not exists:
				AudioManager.play_sfx("ui_error", -5.0, 1.0)
				return
			AudioManager.play_sfx("ui_select", -5.5, 1.0)
			_open_tab_confirmation("delete_slot", s_idx)


func _on_row_stepped(idx: int, step_dir: int) -> void:
	if idx < 0 or idx >= _row_defs.size():
		return
	var def: Dictionary = _row_defs[idx]
	var kind: String = String(def.get("kind", ""))
	if kind == "slider":
		var cur_r: float = float(def.get("ratio", 0.5))
		var min_v: float = float(def.get("min_v", 0.0))
		var max_v: float = float(def.get("max_v", 1.0))
		var step_v: float = float(def.get("step_v", 0.05))
		var new_v: float = clampf(min_v + cur_r * (max_v - min_v) + float(step_dir) * step_v, min_v, max_v)
		_on_row_scrubbed(idx, (new_v - min_v) / maxf(max_v - min_v, 0.0001))
		return
	if kind != "choice":
		return
	var choices: Array = def.get("choices", []) as Array
	if choices.is_empty():
		return
	var next_i: int = posmod(int(def.get("choice_idx", 0)) + step_dir, choices.size())
	def["choice_idx"] = next_i
	def["value"] = String(choices[next_i])
	_row_defs[idx] = def
	var w: FrontendWidgets.MenuListRow = _row_widgets[idx] as FrontendWidgets.MenuListRow
	w.value_text = String(choices[next_i])
	w.queue_redraw()

	var skey: String = String(def.get("setting_key", ""))
	if skey == "language":
		GameState.user_settings["language"] = "en" if next_i == 1 else "zh"
		GameState.apply_user_settings(true)
		AudioManager.play_sfx("ui_select", -5.5, 1.04)
		var saved_rail: int = _rail_idx
		var saved_tab: int = _tab_idx
		var saved_row: int = _row_idx
		_rebuild_left_rail()
		_rail_idx = saved_rail
		_active_section = ""
		_sync_rail_selection(false)
		_switch_tab(saved_tab, false)
		_row_idx = clampi(saved_row, 0, maxi(0, _row_defs.size() - 1))
		_refresh_row_selection_visuals()
		return
	elif bool(def.get("is_bool", false)):
		GameState.user_settings[skey] = (next_i == 1)
	else:
		GameState.user_settings[skey] = next_i
	GameState.apply_user_settings(true)
	AudioManager.play_sfx("ui_select", -6.0, 1.04)
	if skey == "default_radio_idx":
		_sync_audio_tab_radio_preview()


func _on_row_scrubbed(idx: int, ratio: float) -> void:
	if idx < 0 or idx >= _row_defs.size():
		return
	var def: Dictionary = _row_defs[idx]
	if String(def.get("kind", "")) != "slider":
		return
	var min_v: float = float(def.get("min_v", 0.0))
	var max_v: float = float(def.get("max_v", 1.0))
	var step_v: float = maxf(float(def.get("step_v", 0.05)), 0.01)
	var snapped_v: float = clampf(snappedf(min_v + clampf(ratio, 0.0, 1.0) * (max_v - min_v), step_v), min_v, max_v)
	var clean_r: float = (snapped_v - min_v) / maxf(max_v - min_v, 0.0001)
	var txt: String = "%d%%" % int(roundf(snapped_v * 100.0)) if bool(def.get("as_pct", true)) else "%.2f" % snapped_v
	def["ratio"] = clean_r
	def["value"] = txt
	_row_defs[idx] = def
	var w: FrontendWidgets.MenuListRow = _row_widgets[idx] as FrontendWidgets.MenuListRow
	w.slider_ratio = clean_r
	w.value_text = txt
	w.queue_redraw()
	var skey: String = String(def.get("setting_key", ""))
	GameState.user_settings[skey] = snapped_v
	GameState.apply_user_settings(true)
	if skey == "music_volume" and _active_section == "options" and _tab_idx == 3:
		_sync_audio_tab_radio_preview()


func _is_tab_confirm_open() -> bool:
	return _tab_confirm_box != null and _tab_confirm_box.visible and _right_panel != null and _right_panel.visible


func _close_tab_confirmation(restore_list: bool = true) -> void:
	_tab_confirm_action_id = ""
	_tab_confirm_slot_arg = -1
	if _tab_confirm_box != null:
		_tab_confirm_box.visible = false
	if restore_list and _list_scroll != null and _active_section != "map":
		_list_scroll.visible = true


func _localize_save_text(raw_s: String) -> String:
	if raw_s == "" or GameState.get_ui_lang() != "en":
		return raw_s
	return HudController.translate_text_en(raw_s)


func _format_slot_display_name(slot_idx: int) -> String:
	var slots: Array[Dictionary] = GameState.list_save_slots()
	for meta: Dictionary in slots:
		if int(meta.get("slot_index", -99)) == slot_idx:
			var prefix: String = _tr("存档槽位 %d" % slot_idx, "SAVE SLOT %d" % slot_idx)
			var t_str: String = _localize_save_text(String(meta.get("title", "")).strip_edges())
			if bool(meta.get("exists", false)) and t_str != "":
				return "%s — %s" % [prefix, t_str]
			return prefix
	return _tr("存档槽位 %d" % maxi(1, slot_idx), "SAVE SLOT %d" % maxi(1, slot_idx))


func _open_tab_confirmation(action_id: String, slot_arg: int) -> void:
	_tab_confirm_action_id = action_id
	_tab_confirm_slot_arg = slot_arg
	_tab_confirm_focus_yes = false
	_focus_in_panel = true
	if _list_scroll != null:
		_list_scroll.visible = false
	if _tab_confirm_box != null:
		_tab_confirm_box.visible = true

	var is_en: bool = (GameState.get_ui_lang() == "en")
	var f_sz: int = 28 if is_en else 23
	_tab_confirm_btn_yes.title_text = "confirm" if is_en else "确认"
	_tab_confirm_btn_no.title_text = "cancel" if is_en else "取消"
	_tab_confirm_btn_yes.display_font = _display_font()
	_tab_confirm_btn_no.display_font = _display_font()
	_tab_confirm_btn_yes.font_size = f_sz
	_tab_confirm_btn_no.font_size = f_sz
	if _tab_confirm_btn_yes.mask_tex == null:
		_tab_confirm_btn_yes.mask_tex = _get_tex("btn_conf_left.png")
	if _tab_confirm_btn_no.mask_tex == null:
		_tab_confirm_btn_no.mask_tex = _get_tex("btn_conf_right.png")

	var slot_nm: String = _format_slot_display_name(slot_arg) if slot_arg >= 0 else ""
	match action_id:
		"new_game":
			_tab_confirm_msg_lbl.text = _tr("您是否确定要开始新游戏？", "Are you sure you want to start a new game?")
		"overwrite_save":
			_tab_confirm_msg_lbl.text = _tr("您是否确定要覆写“%s”？" % slot_nm, "Are you sure you want to overwrite \"%s\"?" % slot_nm)
		"cheat_save_warning":
			_tab_confirm_msg_lbl.text = _tr(
				"已激活一项或多项作弊码，这可能会影响您的存档记录。建议不要保存此游戏。您是否确定仍要保存？",
				"One or more cheats have been activated. This may affect your save game. It is recommended that you do not save this game. Are you sure you still want to save?"
			)
		"load_slot":
			_tab_confirm_msg_lbl.text = _tr("您是否确定要加载“%s”？" % slot_nm, "Are you sure you want to load \"%s\"?" % slot_nm)
		"delete_slot":
			_tab_confirm_msg_lbl.text = _tr("您是否确定要删除“%s”？" % slot_nm, "Are you sure you want to delete \"%s\"?" % slot_nm)
	_refresh_tab_confirm_buttons()
	_update_footer_help()


func _refresh_tab_confirm_buttons() -> void:
	if _tab_confirm_btn_yes == null or _tab_confirm_btn_no == null:
		return
	_tab_confirm_btn_yes.is_selected = _tab_confirm_focus_yes
	_tab_confirm_btn_no.is_selected = not _tab_confirm_focus_yes
	_tab_confirm_btn_yes.queue_redraw()
	_tab_confirm_btn_no.queue_redraw()


func _execute_tab_confirmation(confirmed: bool) -> void:
	var act: String = _tab_confirm_action_id
	var s_arg: int = _tab_confirm_slot_arg
	if not confirmed:
		AudioManager.play_sfx("ui_back", -5.5, 1.0)
		if act == "new_game":
			var fallback_tab: int = _prev_game_tab_idx
			if _tab_nav_dir < 0 and not _tab_defs.is_empty():
				fallback_tab = posmod(_tab_idx - 1, _tab_defs.size())
			if fallback_tab < 0 or fallback_tab >= _tab_defs.size() or String(_tab_defs[fallback_tab].get("id", "")) == "new":
				fallback_tab = 0
			_switch_tab(fallback_tab, false, 0)
		else:
			_close_tab_confirmation(true)
			_refresh_row_selection_visuals()
			_update_footer_help()
		return

	AudioManager.play_sfx("ui_select", -4.5, 1.05)
	match act:
		"new_game":
			_close_tab_confirmation(false)
			GameState.prepare_new_game_state()
			_begin_fade_to_stage("loading")
		"overwrite_save":
			_close_tab_confirmation(true)
			if _commit_manual_safehouse_save(s_arg):
				_finalize_after_safehouse_save()
		"cheat_save_warning":
			if _tab_confirm_slot_exists:
				_open_tab_confirmation("overwrite_save", s_arg)
				return
			_close_tab_confirmation(true)
			if _commit_manual_safehouse_save(s_arg):
				_finalize_after_safehouse_save()
		"load_slot":
			_close_tab_confirmation(false)
			if GameState.prepare_load_from_slot(s_arg):
				_begin_fade_to_stage("loading")
		"delete_slot":
			_close_tab_confirmation(true)
			if GameState.delete_save_slot(s_arg):
				var keep_rail: int = _rail_idx
				_build_save_slot_rows("delete")
				_rebuild_left_rail()
				_rail_idx = clampi(keep_rail, 0, maxi(0, _rail_defs.size() - 1))
				_sync_rail_selection(false)
				_show_panel_toast(_tr("已删除存档。", "Save deleted."))
	_update_footer_help()


func _commit_manual_safehouse_save(slot_idx: int) -> bool:
	if GameState.active_mission_id != "":
		return false
	var custom_title: String = _pending_safehouse_title
	if _safehouse_save_prompt:
		GameState.time_of_day = GameState.time_of_day + 6.0
		GameState.clear_wanted(false)
		if GameState.player != null and is_instance_valid(GameState.player):
			var max_h: float = float(GameState.player.get("max_hp"))
			if max_h > 0.0:
				GameState.player.set("hp", maxf(float(GameState.player.get("hp")), max_h))
	var ok: bool = GameState.save_game_to_slot(slot_idx, custom_title)
	return ok


func _finalize_after_safehouse_save() -> void:
	if _safehouse_save_prompt and not GameState.is_direct_gameplay_cli():
		var saved_place: String = _pending_safehouse_title
		close_pause_menu()
		GameState.trigger_screen_fade(0.38, Color.BLACK)
		AudioManager.play_sfx("mission_pass", -4.2, 1.12)
		var msg: String = _tr(
			"%s 进度已保存（时间推进 6 小时，生命值已恢复）。" % (saved_place if saved_place != "" else "安全屋"),
			"Game saved (+6 hours, health restored)."
		)
		GameState.show_help_message(msg, 3.8)
	else:
		_build_save_slot_rows("save")
		_show_panel_toast(_tr("保存成功。", "Save successful."))


func _open_full_confirmation(action_id: String) -> void:
	_confirm_overlay.visible = true
	var is_en: bool = (GameState.get_ui_lang() == "en")
	var f_sz: int = 26 if is_en else 22

	if action_id == "pause_exit_choice":
		_confirm_card.anchor_left = 0.19
		_confirm_card.anchor_right = 0.81
		_confirm_msg_lbl.text = _tr(
			"您是否确定要退出？上次保存后所有未保存的进度将丢失。",
			"Are you sure you want to quit? All progress since the last save game will be lost."
		)
		_confirm_choice_ids = ["return_main_menu", "quit_desktop", "cancel"]
		var titles_p: Array[String] = [
			"quit to main menu" if is_en else "返回主菜单",
			"quit game" if is_en else "退出游戏",
			"cancel" if is_en else "取消"
		]
		var anchors_p: Array[Vector2] = [
			Vector2(0.05, 0.34),
			Vector2(0.36, 0.64),
			Vector2(0.66, 0.95)
		]
		var masks_p: Array[String] = ["btn_conf_left.png", "btn_slant_gen.png", "btn_conf_right.png"]
		for i: int in range(3):
			var b3: FrontendWidgets.SlantButton = _confirm_btns[i] as FrontendWidgets.SlantButton
			b3.visible = true
			b3.title_text = titles_p[i]
			b3.display_font = _display_font()
			b3.font_size = f_sz
			b3.mask_tex = _get_tex(masks_p[i])
			b3.anchor_left = anchors_p[i].x
			b3.anchor_right = anchors_p[i].y
		_confirm_focus_idx = 2
	else:
		_confirm_card.anchor_left = 0.25
		_confirm_card.anchor_right = 0.75
		_confirm_msg_lbl.text = _tr("您是否确定要离开游戏？", "Are you sure you want to exit the game?")
		_confirm_choice_ids = ["quit_desktop", "cancel"]
		var titles_q: Array[String] = [
			"confirm" if is_en else "确认",
			"cancel" if is_en else "取消"
		]
		var anchors_q: Array[Vector2] = [
			Vector2(0.14, 0.46),
			Vector2(0.54, 0.86)
		]
		var masks_q: Array[String] = ["btn_conf_left.png", "btn_conf_right.png"]
		for i: int in range(2):
			var b2: FrontendWidgets.SlantButton = _confirm_btns[i] as FrontendWidgets.SlantButton
			b2.visible = true
			b2.title_text = titles_q[i]
			b2.display_font = _display_font()
			b2.font_size = f_sz
			b2.mask_tex = _get_tex(masks_q[i])
			b2.anchor_left = anchors_q[i].x
			b2.anchor_right = anchors_q[i].y
		(_confirm_btns[2] as Control).visible = false
		_confirm_focus_idx = 1

	_refresh_confirm_buttons()
	_update_footer_help()


func _refresh_confirm_buttons() -> void:
	for i: int in range(_confirm_btns.size()):
		var b: FrontendWidgets.SlantButton = _confirm_btns[i] as FrontendWidgets.SlantButton
		if b != null and b.visible:
			b.is_selected = (i == _confirm_focus_idx)
			b.queue_redraw()


func _cancel_full_confirmation() -> void:
	_confirm_overlay.visible = false
	AudioManager.play_sfx("ui_back", -5.5, 1.0)
	if _stage == "main_menu" and not _panel_visible_in_main:
		_rail_idx = 0
		_sync_rail_selection(false)
	_update_footer_help()


func _execute_full_confirm_choice(choice_idx: int) -> void:
	if choice_idx < 0 or choice_idx >= _confirm_choice_ids.size():
		_cancel_full_confirmation()
		return
	var cid: String = _confirm_choice_ids[choice_idx]
	if cid == "cancel":
		_cancel_full_confirmation()
		return
	_confirm_overlay.visible = false
	AudioManager.play_sfx("ui_select", -4.5, 1.05)
	if cid == "return_main_menu":
		_begin_fade_to_stage("return_main_menu", 0.32)
	elif cid == "quit_desktop":
		_begin_fade_to_stage("quit_app", 0.25)
	_update_footer_help()


func _update_footer_help() -> void:
	if _footer_lbl == null:
		return
	if _confirm_overlay.visible:
		_footer_lbl.text = _tr("[←/→] 选择   [Enter] 确认   [Esc] 取消", "[←/→] Select   [Enter] Confirm   [Esc] Cancel")
		return
	if _is_tab_confirm_open():
		_footer_lbl.text = _tr("[←/→] 选择   [Enter] 确认   [Q/E] 切换分页   [Esc] 取消", "[←/→] Select   [Enter] Confirm   [Q/E] Switch Tab   [Esc] Cancel")
		return
	if _active_section == "map" and _right_panel.visible:
		if _map_fullscreen:
			_footer_lbl.text = _tr(
				"[滚轮/+/-] 缩放   [拖拽/WASD] 移动   [右键/C] 导航点   [Space] 定位汤米   [L] 图例   [Esc/M] 返回",
				"[Wheel/+/-] Zoom   [Drag/WASD] Pan   [Right-Click/C] Waypoint   [Space] Center   [L] Legend   [Esc/M] Back"
			)
		else:
			var enter_lbl: String = _tr(
				"[↑/↓] 选择菜单   [Enter] 返回游戏   [点击地图/M] 展开大地图   [右键] 导航点",
				"[↑/↓] Navigate   [Enter] Resume   [Click Map/M] Full Map   [Right-Click] Waypoint"
			) if (_rail_idx == 0) else _tr(
				"[↑/↓] 选择菜单   [Enter/→] 展开交互大地图   [右键] 导航点   [Esc] 返回游戏",
				"[↑/↓] Navigate   [Enter/→] Open Full Map   [Right-Click] Waypoint   [Esc] Resume"
			)
			_footer_lbl.text = enter_lbl
		return
	if _active_section == "options" and _right_panel.visible:
		_footer_lbl.text = _tr(
			"[↑/↓] 选择   [←/→] 调整参数   [Q/E] 切换分页   [R] 恢复当前页默认设置   [Esc] 返回",
			"[↑/↓] Select   [←/→] Adjust   [Q/E] Switch Tab   [R] Restore Defaults   [Esc] Back"
		)
		return
	if _right_panel.visible and not _tab_defs.is_empty():
		_footer_lbl.text = _tr(
			"[↑/↓] 选择   [Enter] 确认   [Q/E] 切换分页   [Esc] 返回",
			"[↑/↓] Select   [Enter] Confirm   [Q/E] Switch Tab   [Esc] Back"
		)
		return
	_footer_lbl.text = _tr(
		"[↑/↓] 选择菜单   [Enter] 确认   [Esc] 返回游戏" if _stage == "pause" else "[↑/↓] 选择菜单   [Enter] 确认",
		"[↑/↓] Navigate   [Enter] Select   [Esc] Resume" if _stage == "pause" else "[↑/↓] Navigate   [Enter] Select"
	)


func _move_row_focus(delta_step: int) -> void:
	if _row_defs.is_empty():
		return
	var count: int = _row_defs.size()
	var cur: int = _row_idx
	for _attempt: int in range(count):
		cur = posmod(cur + delta_step, count)
		if bool(_row_defs[cur].get("interactive", true)) and String(_row_defs[cur].get("kind", "")) != "header":
			_row_idx = cur
			AudioManager.play_sfx("ui_highlight", -7.0, 1.02)
			_refresh_row_selection_visuals()
			return


func _input(event: InputEvent) -> void:
	if _stage == "hidden" or _pending_next_stage != "":
		return

	# 片头动画与版权页按键/点击跳过
	if _stage in ["stinger", "intro", "legal"]:
		var can_skip: bool = (_stage_elapsed >= 0.15)
		var skip_hit: bool = false
		if event is InputEventKey and event.pressed and not event.echo:
			var kc_s: int = (event as InputEventKey).keycode
			if kc_s in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE]:
				skip_hit = true
		elif event is InputEventMouseButton and event.pressed:
			if (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				skip_hit = true
		if can_skip and skip_hit:
			var next_s: String = "intro" if _stage == "stinger" else ("legal" if _stage == "intro" else "main_menu")
			_begin_fade_to_stage(next_s)
			get_viewport().set_input_as_handled()
		return

	if _stage == "loading":
		return

	# 键鼠交互改键捕获
	if _capturing_rebind_action != "":
		if event is InputEventKey and event.pressed and not event.echo:
			var ek_cap: InputEventKey = event as InputEventKey
			var code_cap: int = int(ek_cap.keycode if ek_cap.keycode != KEY_NONE else ek_cap.physical_keycode)
			if code_cap == KEY_ESCAPE:
				_capturing_rebind_action = ""
				_capturing_rebind_row_idx = -1
				AudioManager.play_sfx("ui_back", -6.0, 1.0)
				_switch_tab(_tab_idx, false, 0)
			elif code_cap > 0:
				var act_done: String = _capturing_rebind_action
				_capturing_rebind_action = ""
				var saved_r: int = _capturing_rebind_row_idx
				_capturing_rebind_row_idx = -1
				var new_ev := InputEventKey.new()
				new_ev.keycode = code_cap as Key
				new_ev.physical_keycode = code_cap as Key
				InputMap.action_erase_events(act_done)
				InputMap.action_add_event(act_done, new_ev)
				GameState.apply_custom_keybind(act_done, "KEY:%d" % code_cap, true)
				AudioManager.play_sfx("ui_select", -5.0, 1.06)
				_switch_tab(_tab_idx, false, 0)
				_row_idx = clampi(saved_r, 0, maxi(0, _row_defs.size() - 1))
				_refresh_row_selection_visuals()
				_show_panel_toast(_tr("已更新按键绑定：%s" % GameState.get_action_binding_label(act_done), "Updated binding: %s" % GameState.get_action_binding_label(act_done)))
			get_viewport().set_input_as_handled()
			return
		elif event is InputEventMouseButton and event.pressed:
			var mb_cap: int = int((event as InputEventMouseButton).button_index)
			if mb_cap in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_XBUTTON1, MOUSE_BUTTON_XBUTTON2]:
				var act_m: String = _capturing_rebind_action
				_capturing_rebind_action = ""
				var saved_rm: int = _capturing_rebind_row_idx
				_capturing_rebind_row_idx = -1
				var m_ev := InputEventMouseButton.new()
				m_ev.button_index = mb_cap as MouseButton
				InputMap.action_erase_events(act_m)
				InputMap.action_add_event(act_m, m_ev)
				GameState.apply_custom_keybind(act_m, "MOUSE:%d" % mb_cap, true)
				AudioManager.play_sfx("ui_select", -5.0, 1.06)
				_switch_tab(_tab_idx, false, 0)
				_row_idx = clampi(saved_rm, 0, maxi(0, _row_defs.size() - 1))
				_refresh_row_selection_visuals()
				_show_panel_toast(_tr("已更新鼠标绑定：%s" % GameState.get_action_binding_label(act_m), "Updated mouse binding: %s" % GameState.get_action_binding_label(act_m)))
				get_viewport().set_input_as_handled()
				return

	# 右键返回上级
	if event is InputEventMouseButton and event.pressed:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			if _confirm_overlay.visible:
				_cancel_full_confirmation()
				get_viewport().set_input_as_handled()
				return
			if _is_tab_confirm_open():
				_execute_tab_confirmation(false)
				get_viewport().set_input_as_handled()
				return
			if _active_section != "map":
				_handle_back_action()
				get_viewport().set_input_as_handled()
				return

	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var kc: int = (event as InputEventKey).keycode

	# 1) 全屏离开确认弹窗输入优先
	if _confirm_overlay.visible:
		if kc in [KEY_LEFT, KEY_A]:
			_confirm_focus_idx = posmod(_confirm_focus_idx - 1, maxi(_confirm_choice_ids.size(), 1))
			AudioManager.play_sfx("ui_highlight", -7.0, 1.0)
			_refresh_confirm_buttons()
		elif kc in [KEY_RIGHT, KEY_D]:
			_confirm_focus_idx = posmod(_confirm_focus_idx + 1, maxi(_confirm_choice_ids.size(), 1))
			AudioManager.play_sfx("ui_highlight", -7.0, 1.0)
			_refresh_confirm_buttons()
		elif kc in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			_execute_full_confirm_choice(_confirm_focus_idx)
		elif kc == KEY_ESCAPE:
			_cancel_full_confirmation()
		get_viewport().set_input_as_handled()
		return

	# 2) 暂停菜单按 M 展开或收起全屏大地图
	if _stage == "pause" and kc == KEY_M:
		if _map_fullscreen:
			close_pause_menu()
		else:
			_on_map_expand_requested()
		get_viewport().set_input_as_handled()
		return

	# 3) Q / E 切换右侧页签，R 恢复当前设置页默认值
	if _right_panel.visible and not _tab_defs.is_empty():
		if kc == KEY_Q:
			_switch_tab(_tab_idx - 1, true, -1)
			get_viewport().set_input_as_handled()
			return
		elif kc == KEY_E:
			_switch_tab(_tab_idx + 1, true, 1)
			get_viewport().set_input_as_handled()
			return

	# 4) 右侧内嵌确认页（新游戏 / 覆写 / 加载 / 删除存档）
	if _is_tab_confirm_open():
		if kc in [KEY_LEFT, KEY_RIGHT, KEY_A, KEY_D]:
			_tab_confirm_focus_yes = not _tab_confirm_focus_yes
			AudioManager.play_sfx("ui_highlight", -7.0, 1.0)
			_refresh_tab_confirm_buttons()
		elif kc in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			_execute_tab_confirmation(_tab_confirm_focus_yes)
		elif kc == KEY_ESCAPE:
			_execute_tab_confirmation(false)
		get_viewport().set_input_as_handled()
		return

	if _right_panel.visible and _active_section == "options" and kc == KEY_R:
		var cat_id: String = String(_tab_defs[_tab_idx]["id"])
		GameState.reset_settings_category(cat_id)
		AudioManager.play_sfx("ui_select", -5.0, 0.96)
		_switch_tab(_tab_idx, false, 0)
		_show_panel_toast(_tr("已恢复当前分页默认设置", "Restored default settings for current tab"))
		get_viewport().set_input_as_handled()
		return

	# 5) 全屏大地图模式下响应地图快捷键
	if _stage == "pause" and _active_section == "map" and _map_fullscreen:
		if kc == KEY_ESCAPE:
			if _map_opened_directly:
				close_pause_menu()
			else:
				_map_fullscreen = false
				_focus_in_panel = false
				AudioManager.play_sfx("ui_back", -6.0, 1.0)
				_sync_rail_selection(false)
			get_viewport().set_input_as_handled()
			return
		if _map_canvas.handle_key_navigation(kc):
			get_viewport().set_input_as_handled()
			return

	# 6) Esc 返回控制
	if kc == KEY_ESCAPE:
		_handle_back_action()
		get_viewport().set_input_as_handled()
		return

	# 7) 右侧面板焦点与左栏焦点键盘导航
	if _focus_in_panel and _right_panel.visible:
		if kc in [KEY_UP, KEY_W]:
			_move_row_focus(-1)
		elif kc in [KEY_DOWN, KEY_S]:
			_move_row_focus(1)
		elif kc in [KEY_LEFT, KEY_A]:
			var k_l: String = String(_row_defs[_row_idx].get("kind", "")) if _row_idx < _row_defs.size() else ""
			if k_l in ["choice", "slider"]:
				_on_row_stepped(_row_idx, -1)
			else:
				_focus_in_panel = false
				AudioManager.play_sfx("ui_back", -6.5, 1.0)
				_sync_rail_selection(false)
		elif kc in [KEY_RIGHT, KEY_D]:
			_on_row_stepped(_row_idx, 1)
		elif kc in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			_on_row_activated(_row_idx)
		get_viewport().set_input_as_handled()
		return

	# 左栏导航
	if kc in [KEY_UP, KEY_W]:
		_rail_idx = posmod(_rail_idx - 1, _rail_defs.size())
		if _stage == "main_menu":
			_panel_visible_in_main = (String(_rail_defs[_rail_idx].get("id", "")) in ["game", "options"])
		_sync_rail_selection(true)
		get_viewport().set_input_as_handled()
	elif kc in [KEY_DOWN, KEY_S]:
		_rail_idx = posmod(_rail_idx + 1, _rail_defs.size())
		if _stage == "main_menu":
			_panel_visible_in_main = (String(_rail_defs[_rail_idx].get("id", "")) in ["game", "options"])
		_sync_rail_selection(true)
		get_viewport().set_input_as_handled()
	elif kc in [KEY_RIGHT, KEY_D]:
		if _stage == "pause" and _active_section == "map":
			_on_map_expand_requested()
			get_viewport().set_input_as_handled()
		elif _right_panel.visible:
			_focus_in_panel = true
			AudioManager.play_sfx("ui_select", -6.0, 1.02)
			_sync_rail_selection(false)
			get_viewport().set_input_as_handled()
	elif kc in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		_on_rail_activated(_rail_idx)
		get_viewport().set_input_as_handled()


func _handle_back_action() -> void:
	if _is_tab_confirm_open():
		_execute_tab_confirmation(false)
		return
	if _stage == "pause" and _map_fullscreen:
		if _map_opened_directly:
			close_pause_menu()
		else:
			_map_fullscreen = false
			_focus_in_panel = false
			AudioManager.play_sfx("ui_back", -6.0, 1.0)
			_sync_rail_selection(false)
		return
	if _stage == "main_menu":
		if _panel_visible_in_main or _focus_in_panel:
			_focus_in_panel = false
			_panel_visible_in_main = false
			_rail_idx = 0
			AudioManager.play_sfx("ui_back", -6.0, 1.0)
			_sync_rail_selection(false)
		return
	if _focus_in_panel:
		_focus_in_panel = false
		AudioManager.play_sfx("ui_back", -6.0, 1.0)
		_sync_rail_selection(false)
	elif _stage == "pause":
		close_pause_menu()

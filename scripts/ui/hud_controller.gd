extends Control
class_name HudController
## 原版《侠盗猎车手：罪恶都市 (1986)》复古霓虹 HUD：
## 右上角天蓝时钟 + 8位补零绿钞 + 粉红血量/浅蓝防弹衣 + 武器方框 + 6星金橙通缉；
## 左下角经典圆形雷达 + 汤米徽章；右侧 1986 摩托罗拉大哥大（8大原版主线 / 9大产业帝国 / 14条经典作弊码与地标传送 / 汤米衣柜与20个隐藏包裹）

var radar: MinimapRadar = null
var focus_bar: ColorRect = null
var car_hp_bar: ColorRect = null
var gps_dist_label: Label = null
var protag_badge_label: Label = null

var clock_label: Label = null
var cash_label: Label = null
var hp_num_label: Label = null
var armor_num_label: Label = null
var stars_label: Label = null
var wanted_status_label: Label = null
var cash_delta_label: Label = null
var weapon_icon_rect: TextureRect = null
var weapon_icon_atlas: AtlasTexture = null
var weapon_title_label: Label = null
var weapon_ammo_label: Label = null
var weapon_slot_labels: Array[Label] = []
var weapon_card_panel: PanelContainer = null
var world_map_overlay: Control = null
var world_map_open: bool = false
var _font_num: Font = null
var _font_script: Font = null
var _font_display: Font = null
const WEAPON_ICON_CELLS: Dictionary = {
	0: Vector2i(0, 0),
	1: Vector2i(2, 0),
	2: Vector2i(3, 0),
	3: Vector2i(0, 1),
	4: Vector2i(1, 1),
	5: Vector2i(3, 1),
	6: Vector2i(1, 0),
	7: Vector2i(2, 1),
}

var objective_panel: PanelContainer = null
var objective_label: Label = null
var prompt_panel: PanelContainer = null
var prompt_label: Label = null

var speedo_panel: PanelContainer = null
var speed_num_label: Label = null
var veh_name_label: Label = null
var speedo_radio_label: Label = null

var radio_panel: PanelContainer = null
var radio_panel_style: StyleBoxFlat = null
var radio_badge: Control = null
var radio_title_label: Label = null
var radio_track_label: Label = null
var radio_dots_label: Label = null

var district_box: VBoxContainer = null
var district_title_label: Label = null
var district_sub_label: Label = null

var banner_box: VBoxContainer = null
var banner_title_label: Label = null
var banner_sub_label: Label = null

var feed_vbox: VBoxContainer = null
var phone_panel: PanelContainer = null
var phone_tab_containers: Array[Control] = []
var phone_tab_buttons: Array[Button] = []
var pager_vbox: VBoxContainer = null
var mission_list_vbox: VBoxContainer = null
var empire_summary_label: Label = null
var empire_list_vbox: VBoxContainer = null
var collect_summary_label: Label = null
var partner_phone_btn: Button = null

var crosshair_node: Control = null
var wheel_node: Control = null
var help_panel: PanelContainer = null
var help_label: Label = null
var stunt_top_bar: ColorRect = null
var stunt_bot_bar: ColorRect = null
var stunt_hud_label: Label = null
var _stunt_bar_blend: float = 0.0

var _cash_delta_timer: float = 0.0
var _district_timer: float = 0.0
var _banner_timer: float = 0.0
var _hitmarker_timer: float = 0.0
var _hitmarker_kill: bool = false
var _headshot_flash_timer: float = 0.0
var _wanted_flash: float = 0.0
var _reticle_alpha: float = 0.0
var _radio_popup_timer: float = 0.0
var _radio_eq_time: float = 0.0
var _phone_tab_idx: int = 0
var screen_fade_rect: ColorRect = null
var _fade_timer: float = 0.0
var _fade_duration: float = 0.42
var _fade_tint: Color = Color(0.03, 0.02, 0.06, 0.92)
var _esc_was_down: bool = false


func _ready() -> void:
	_load_retro_fonts()
	_build_hud_tree()
	_connect_signals()
	_refresh_mission_tab()
	_refresh_empire_tab()
	_refresh_pager_list()


func _load_retro_fonts() -> void:
	var fallback_f: Font = ThemeDB.fallback_font
	if ResourceLoader.exists("res://assets/fonts/DIN_Condensed_Bold.ttf"):
		var f_num := load("res://assets/fonts/DIN_Condensed_Bold.ttf") as FontFile
		if f_num != null:
			var fv := FontVariation.new()
			fv.base_font = f_num
			if fallback_f != null:
				f_num.fallbacks = [fallback_f]
			_font_num = fv
	if ResourceLoader.exists("res://assets/fonts/Brush_Script.ttf"):
		var f_scr := load("res://assets/fonts/Brush_Script.ttf") as FontFile
		if f_scr != null:
			var fv2 := FontVariation.new()
			fv2.base_font = f_scr
			if fallback_f != null:
				f_scr.fallbacks = [fallback_f]
			_font_script = fv2
	if ResourceLoader.exists("res://assets/fonts/Impact.ttf"):
		var f_imp := load("res://assets/fonts/Impact.ttf") as FontFile
		if f_imp != null:
			var fv3 := FontVariation.new()
			fv3.base_font = f_imp
			if fallback_f != null:
				f_imp.fallbacks = [fallback_f]
			_font_display = fv3


func _connect_signals() -> void:
	GameState.cash_changed.connect(_on_cash_changed)
	GameState.district_changed.connect(_on_district_changed)
	GameState.feed_message_pushed.connect(_on_feed_pushed)
	GameState.banner_triggered.connect(_on_banner_triggered)
	GameState.hitmarker_triggered.connect(_on_hitmarker)
	GameState.headshot_triggered.connect(_on_headshot)
	GameState.radio_changed.connect(_on_radio_changed)
	GameState.social_post_pushed.connect(func(_p: Dictionary) -> void: _refresh_pager_list())
	GameState.mission_state_changed.connect(func() -> void: _refresh_mission_tab())
	GameState.property_state_changed.connect(func() -> void: _refresh_empire_tab())
	GameState.hidden_package_collected.connect(func(_c: int, _t: int) -> void: _update_phone_live_labels())
	GameState.screen_fade_requested.connect(_on_screen_fade_requested)


func _on_screen_fade_requested(duration: float, tint: Color) -> void:
	_fade_duration = maxf(0.16, duration)
	_fade_timer = _fade_duration
	_fade_tint = tint
	if screen_fade_rect != null:
		screen_fade_rect.color = tint
		screen_fade_rect.visible = true


func _process(delta: float) -> void:
	var real_dt: float = delta / maxf(Engine.time_scale, 0.05)
	if Input.is_action_just_pressed("mission_menu"):
		if world_map_open:
			toggle_world_map(false)
		_toggle_phone()
	elif Input.is_action_just_pressed("map_toggle"):
		toggle_world_map(not world_map_open)
	var esc_down: bool = Input.is_key_pressed(KEY_ESCAPE)
	if esc_down and not _esc_was_down:
		if world_map_open:
			toggle_world_map(false)
		elif GameState.phone_open:
			_toggle_phone()
	_esc_was_down = esc_down

	if _fade_timer > 0.0 and screen_fade_rect != null:
		_fade_timer = maxf(0.0, _fade_timer - real_dt)
		var f_ratio: float = _fade_timer / maxf(0.16, _fade_duration)
		# 先快速暗场再柔滑亮起，还原经典电梯/安全屋转场质感
		var alpha_f: float = sin(clampf(f_ratio, 0.0, 1.0) * PI)
		screen_fade_rect.color = Color(_fade_tint.r, _fade_tint.g, _fade_tint.b, _fade_tint.a * alpha_f)
		screen_fade_rect.visible = _fade_timer > 0.0

	_wanted_flash += real_dt * 7.5
	_radio_eq_time += real_dt * 9.2
	if _headshot_flash_timer > 0.0:
		_headshot_flash_timer = maxf(0.0, _headshot_flash_timer - real_dt)

	_update_help_overlay()
	_update_status_bars()
	_update_top_right(real_dt)
	_update_prompts_and_objective()
	_update_speedo_and_toasts(real_dt)
	_update_stunt_letterbox(real_dt)
	if GameState.phone_open:
		_update_phone_live_labels()

	var show_reticle: bool = false
	if GameState.player != null and is_instance_valid(GameState.player) and GameState.player.has_method("is_reticle_visible"):
		show_reticle = bool(GameState.player.call("is_reticle_visible"))
	_reticle_alpha = move_toward(_reticle_alpha, 1.0 if show_reticle else 0.0, real_dt * 9.5)
	if crosshair_node != null:
		crosshair_node.queue_redraw()
	if wheel_node != null:
		wheel_node.queue_redraw()


func _toggle_phone() -> void:
	GameState.phone_open = not GameState.phone_open
	if GameState.phone_open:
		GameState.weapon_wheel_open = false
		_refresh_mission_tab()
		_refresh_empire_tab()
		_refresh_pager_list()
		_update_phone_live_labels()
	phone_panel.visible = GameState.phone_open
	GameState.call("_refresh_time_scale")
	AudioManager.play_sfx("phone", -6.0, 1.15 if GameState.phone_open else 0.9)
	if DisplayServer.get_name() != "headless":
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if GameState.phone_open else Input.MOUSE_MODE_CAPTURED)


func toggle_world_map(open_state: bool) -> void:
	world_map_open = open_state
	GameState.world_map_open = world_map_open
	if world_map_open and GameState.phone_open:
		_toggle_phone()
	if world_map_overlay != null:
		world_map_overlay.visible = world_map_open
		if world_map_open:
			world_map_overlay.queue_redraw()
	GameState.call("_refresh_time_scale")
	AudioManager.play_sfx("phone", -7.0, 1.08 if world_map_open else 0.92)
	if DisplayServer.get_name() != "headless":
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if (world_map_open or GameState.phone_open) else Input.MOUSE_MODE_CAPTURED)


func _update_help_overlay() -> void:
	if help_panel == null or help_label == null:
		return
	help_panel.visible = GameState.help_overlay_expanded
	if GameState.help_overlay_expanded:
		help_label.text = (
			"GRAND THEFT AUTO: VICE CITY (1986) 操作与作弊码速查 [按 F1 收起]\n"
			+ "[1-8 / 滚轮] 切换 8 格经典武器（拳 / .357左轮 / Mac-10 / M4 / SPAS-12 / RPG-7 / 武士刀 / 六管加特林） |  [M] 全屏罪恶都市大地图  |  [Tab] 汤米大哥大\n"
			+ "[~ / F2] 切换汤米 5 套经典装束  |  [F] 抢车/骑摩托/开坦克/开直升机  |  [V] 第一人称驾驶舱  |  [B] 收购产业/收租/海景酒店存盘\n"
			+ "[CapsLock] 专注慢动作  |  [C] 潜行蹲伏  |  [Q] 掩体切肩  |  [G] 呼叫 Infernus 超跑  |  [J] 呼叫 Hunter 武装直升机  |  [U / T / F3] 天气/时刻/画质\n"
			+ "盲打经典作弊码：ASPIRINE · PRECIOUSPROTECTION · NUTTERTOOLS · LEAVEMEALONE · PANZER(坦克) · SEAWAYS(水面飙车) · BIGBANG · GETTHEREFAST"
		)


func _build_hud_tree() -> void:
	# 1. 左上角极简折叠操作胶囊 (F1)
	help_panel = _make_glass_panel(Color(0.05, 0.04, 0.10, 0.62), Color(1.0, 0.36, 0.78, 0.48))
	help_panel.position = Vector2(20.0, 14.0)
	add_child(help_panel)
	help_label = Label.new()
	help_label.add_theme_font_size_override("font_size", 11)
	help_label.add_theme_color_override("font_color", Color(0.94, 0.90, 0.98, 0.88))
	help_panel.add_child(help_label)
	_update_help_overlay()

	# 2. 左下角原版《罪恶都市 (1986)》圆形雷达 + 汤米徽章 + 底部状态条
	var radar_container := Control.new()
	radar_container.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	radar_container.position = Vector2(22.0, -270.0)
	radar_container.size = Vector2(228.0, 252.0)
	add_child(radar_container)

	protag_badge_label = Label.new()
	protag_badge_label.position = Vector2(4.0, -20.0)
	protag_badge_label.visible = false
	radar_container.add_child(protag_badge_label)

	radar = MinimapRadar.new()
	radar.position = Vector2(4.0, 2.0)
	radar.size = Vector2(212.0, 212.0)
	radar_container.add_child(radar)

	var bar_bg := ColorRect.new()
	bar_bg.position = Vector2(14.0, 218.0)
	bar_bg.size = Vector2(192.0, 7.0)
	bar_bg.color = Color(0.05, 0.04, 0.09, 0.92)
	radar_container.add_child(bar_bg)

	focus_bar = ColorRect.new()
	focus_bar.position = Vector2(16.0, 220.0)
	focus_bar.size = Vector2(92.0, 3.0)
	focus_bar.color = Color(0.18, 0.94, 0.96)
	radar_container.add_child(focus_bar)

	car_hp_bar = ColorRect.new()
	car_hp_bar.position = Vector2(112.0, 220.0)
	car_hp_bar.size = Vector2(92.0, 3.0)
	car_hp_bar.color = Color(1.0, 0.44, 0.80)
	radar_container.add_child(car_hp_bar)

	gps_dist_label = Label.new()
	gps_dist_label.position = Vector2(4.0, 229.0)
	gps_dist_label.add_theme_font_size_override("font_size", 12)
	gps_dist_label.add_theme_constant_override("outline_size", 4)
	gps_dist_label.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.08, 0.92))
	gps_dist_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.98, 0.95))
	radar_container.add_child(gps_dist_label)

	# 雷达上方 1986 寻呼机/街头动态消息流
	feed_vbox = VBoxContainer.new()
	feed_vbox.anchor_left = 0.0
	feed_vbox.anchor_right = 0.0
	feed_vbox.anchor_top = 1.0
	feed_vbox.anchor_bottom = 1.0
	feed_vbox.offset_left = 24.0
	feed_vbox.offset_right = 404.0
	feed_vbox.offset_top = -530.0
	feed_vbox.offset_bottom = -296.0
	feed_vbox.grow_vertical = Control.GROW_DIRECTION_BEGIN
	feed_vbox.alignment = BoxContainer.ALIGNMENT_END
	feed_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(feed_vbox)

	# 3. 右上角原版 1986《罪恶都市》经典 HUD（左侧：天蓝时钟 / 8位绿钞 / 粉红血量+浅蓝防弹衣；右侧：方形武器盒；下方：6星金橙通缉）
	var tr_vbox := VBoxContainer.new()
	tr_vbox.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	tr_vbox.position = Vector2(-372.0, 14.0)
	tr_vbox.custom_minimum_size = Vector2(352.0, 0.0)
	tr_vbox.add_theme_constant_override("separation", 4)
	add_child(tr_vbox)

	var vc_top_row := HBoxContainer.new()
	vc_top_row.alignment = BoxContainer.ALIGNMENT_END
	vc_top_row.add_theme_constant_override("separation", 12)
	tr_vbox.add_child(vc_top_row)

	var stats_col := VBoxContainer.new()
	stats_col.add_theme_constant_override("separation", 1)
	vc_top_row.add_child(stats_col)

	clock_label = Label.new()
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if _font_num != null:
		clock_label.add_theme_font_override("font", _font_num)
	clock_label.add_theme_font_size_override("font_size", 32)
	clock_label.add_theme_color_override("font_color", Color(0.56, 0.88, 1.0))
	clock_label.add_theme_constant_override("outline_size", 8)
	clock_label.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.07, 0.98))
	clock_label.text = "17:09"
	stats_col.add_child(clock_label)

	cash_label = Label.new()
	cash_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if _font_num != null:
		cash_label.add_theme_font_override("font", _font_num)
	cash_label.add_theme_font_size_override("font_size", 34)
	cash_label.add_theme_color_override("font_color", Color(0.28, 0.90, 0.44))
	cash_label.add_theme_constant_override("outline_size", 8)
	cash_label.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.03, 0.98))
	cash_label.text = "$00001000"
	stats_col.add_child(cash_label)

	var vitals_row := HBoxContainer.new()
	vitals_row.alignment = BoxContainer.ALIGNMENT_END
	vitals_row.add_theme_constant_override("separation", 16)
	stats_col.add_child(vitals_row)

	armor_num_label = Label.new()
	if _font_num != null:
		armor_num_label.add_theme_font_override("font", _font_num)
	armor_num_label.add_theme_font_size_override("font_size", 26)
	armor_num_label.add_theme_color_override("font_color", Color(0.58, 0.88, 1.0))
	armor_num_label.add_theme_constant_override("outline_size", 7)
	armor_num_label.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.07, 0.98))
	armor_num_label.text = "◆ 035"
	vitals_row.add_child(armor_num_label)

	hp_num_label = Label.new()
	if _font_num != null:
		hp_num_label.add_theme_font_override("font", _font_num)
	hp_num_label.add_theme_font_size_override("font_size", 26)
	hp_num_label.add_theme_color_override("font_color", Color(1.0, 0.44, 0.78))
	hp_num_label.add_theme_constant_override("outline_size", 7)
	hp_num_label.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.06, 0.98))
	hp_num_label.text = "♥ 150"
	vitals_row.add_child(hp_num_label)

	# 右侧 1986 原版方形霓虹武器盒（使用专业绘制透明武器图集，零 Emoji！）
	weapon_card_panel = PanelContainer.new()
	var w_sb := StyleBoxFlat.new()
	w_sb.bg_color = Color(0.06, 0.04, 0.12, 0.82)
	w_sb.border_color = Color(1.0, 0.36, 0.80, 0.92)
	w_sb.set_border_width_all(2)
	w_sb.set_corner_radius_all(8)
	w_sb.content_margin_left = 8
	w_sb.content_margin_right = 8
	w_sb.content_margin_top = 4
	w_sb.content_margin_bottom = 4
	weapon_card_panel.add_theme_stylebox_override("panel", w_sb)
	weapon_card_panel.custom_minimum_size = Vector2(106.0, 106.0)
	vc_top_row.add_child(weapon_card_panel)

	var w_vbox := VBoxContainer.new()
	w_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	w_vbox.add_theme_constant_override("separation", 0)
	weapon_card_panel.add_child(w_vbox)

	weapon_icon_rect = TextureRect.new()
	weapon_icon_rect.custom_minimum_size = Vector2(72.0, 68.0)
	weapon_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	weapon_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	weapon_icon_atlas = AtlasTexture.new()
	if ResourceLoader.exists("res://assets/textures/custom/weapon_icons_atlas.png"):
		weapon_icon_atlas.atlas = load("res://assets/textures/custom/weapon_icons_atlas.png") as Texture2D
		weapon_icon_atlas.region = Rect2(0, 0, 256, 256)
	weapon_icon_rect.texture = weapon_icon_atlas
	w_vbox.add_child(weapon_icon_rect)

	weapon_title_label = Label.new()
	weapon_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	weapon_title_label.add_theme_font_size_override("font_size", 11)
	weapon_title_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.98))
	w_vbox.add_child(weapon_title_label)

	weapon_ammo_label = Label.new()
	weapon_ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _font_num != null:
		weapon_ammo_label.add_theme_font_override("font", _font_num)
	weapon_ammo_label.add_theme_font_size_override("font_size", 18)
	weapon_ammo_label.add_theme_color_override("font_color", Color(0.56, 0.90, 1.0))
	weapon_ammo_label.add_theme_constant_override("outline_size", 5)
	weapon_ammo_label.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.06, 0.96))
	w_vbox.add_child(weapon_ammo_label)
	weapon_slot_labels.clear()

	# 6 星罪恶都市金橙通缉星
	stars_label = Label.new()
	stars_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	stars_label.add_theme_font_size_override("font_size", 25)
	stars_label.add_theme_constant_override("outline_size", 7)
	stars_label.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.08, 0.96))
	stars_label.text = "☆ ☆ ☆ ☆ ☆ ☆"
	tr_vbox.add_child(stars_label)

	wanted_status_label = Label.new()
	wanted_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	wanted_status_label.add_theme_font_size_override("font_size", 12)
	wanted_status_label.add_theme_constant_override("outline_size", 5)
	wanted_status_label.add_theme_color_override("font_outline_color", Color(0.03, 0.02, 0.08, 0.94))
	wanted_status_label.visible = false
	tr_vbox.add_child(wanted_status_label)

	cash_delta_label = Label.new()
	cash_delta_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cash_delta_label.add_theme_font_size_override("font_size", 17)
	cash_delta_label.add_theme_constant_override("outline_size", 6)
	cash_delta_label.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.08, 0.92))
	cash_delta_label.visible = false
	tr_vbox.add_child(cash_delta_label)

	# 4. 顶部居中任务目标条 & 底部交互提示条
	objective_panel = _make_glass_panel(Color(0.08, 0.04, 0.14, 0.90), Color(1.0, 0.34, 0.78, 0.88))
	objective_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	objective_panel.position = Vector2(-280.0, 14.0)
	objective_panel.custom_minimum_size = Vector2(560.0, 0.0)
	objective_panel.visible = false
	add_child(objective_panel)
	objective_label = Label.new()
	objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	objective_label.add_theme_font_size_override("font_size", 15)
	objective_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.98))
	objective_panel.add_child(objective_label)

	prompt_panel = _make_glass_panel(Color(0.06, 0.04, 0.12, 0.92), Color(0.14, 0.94, 0.92, 0.88))
	prompt_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	prompt_panel.position = Vector2(-260.0, -74.0)
	prompt_panel.custom_minimum_size = Vector2(520.0, 0.0)
	prompt_panel.visible = false
	add_child(prompt_panel)
	prompt_label = Label.new()
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 15)
	prompt_label.add_theme_color_override("font_color", Color(0.96, 0.99, 1.0))
	prompt_panel.add_child(prompt_label)

	# 4b. 顶部居中 1986 车载调频电台横幅 (Flash FM / Fever 105 / V-Rock / Wave 103 / Emotion 98.3 / Radio Espantoso)
	radio_panel = PanelContainer.new()
	radio_panel_style = StyleBoxFlat.new()
	radio_panel_style.bg_color = Color(0.06, 0.04, 0.12, 0.92)
	radio_panel_style.border_color = Color(1.0, 0.30, 0.80, 0.94)
	radio_panel_style.set_border_width_all(2)
	radio_panel_style.set_corner_radius_all(12)
	radio_panel_style.content_margin_left = 14
	radio_panel_style.content_margin_right = 16
	radio_panel_style.content_margin_top = 10
	radio_panel_style.content_margin_bottom = 10
	radio_panel.add_theme_stylebox_override("panel", radio_panel_style)
	radio_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	radio_panel.position = Vector2(-218.0, 56.0)
	radio_panel.custom_minimum_size = Vector2(436.0, 70.0)
	radio_panel.visible = false
	add_child(radio_panel)

	var r_hbox := HBoxContainer.new()
	r_hbox.add_theme_constant_override("separation", 14)
	radio_panel.add_child(r_hbox)

	radio_badge = RadioDialBadge.new()
	radio_badge.custom_minimum_size = Vector2(54.0, 54.0)
	(radio_badge as RadioDialBadge).hud_owner = self
	r_hbox.add_child(radio_badge)

	var r_vbox := VBoxContainer.new()
	r_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_vbox.add_theme_constant_override("separation", 2)
	r_hbox.add_child(r_vbox)

	var r_top_row := HBoxContainer.new()
	r_vbox.add_child(r_top_row)
	radio_title_label = Label.new()
	radio_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	radio_title_label.add_theme_font_size_override("font_size", 17)
	radio_title_label.add_theme_color_override("font_color", Color(1.0, 0.36, 0.82))
	r_top_row.add_child(radio_title_label)

	radio_dots_label = Label.new()
	radio_dots_label.add_theme_font_size_override("font_size", 13)
	radio_dots_label.add_theme_color_override("font_color", Color(0.88, 0.92, 0.98))
	r_top_row.add_child(radio_dots_label)

	radio_track_label = Label.new()
	radio_track_label.add_theme_font_size_override("font_size", 13)
	radio_track_label.add_theme_color_override("font_color", Color(0.92, 0.95, 1.0, 0.95))
	r_vbox.add_child(radio_track_label)

	# 5. 右下角复古霓虹车速表 & 原版罪恶都市粉红大字街区名（严格锁死右边界，绝不截断！）
	speedo_panel = _make_glass_panel(Color(0.06, 0.04, 0.12, 0.88), Color(1.0, 0.32, 0.78, 0.85))
	speedo_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	speedo_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	speedo_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	speedo_panel.offset_left = -364.0
	speedo_panel.offset_right = -18.0
	speedo_panel.offset_top = -126.0
	speedo_panel.offset_bottom = -18.0
	speedo_panel.custom_minimum_size = Vector2(346.0, 108.0)
	speedo_panel.visible = false
	add_child(speedo_panel)
	var sp_vbox := VBoxContainer.new()
	sp_vbox.add_theme_constant_override("separation", 2)
	speedo_panel.add_child(sp_vbox)
	speed_num_label = Label.new()
	speed_num_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	speed_num_label.add_theme_font_size_override("font_size", 28)
	speed_num_label.add_theme_color_override("font_color", Color(0.14, 0.98, 0.92))
	sp_vbox.add_child(speed_num_label)
	veh_name_label = Label.new()
	veh_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	veh_name_label.clip_text = true
	veh_name_label.add_theme_font_size_override("font_size", 14)
	veh_name_label.add_theme_color_override("font_color", Color(0.36, 0.96, 0.56))
	sp_vbox.add_child(veh_name_label)
	speedo_radio_label = Label.new()
	speedo_radio_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	speedo_radio_label.clip_text = true
	speedo_radio_label.add_theme_font_size_override("font_size", 12)
	speedo_radio_label.add_theme_color_override("font_color", Color(1.0, 0.62, 0.88))
	sp_vbox.add_child(speedo_radio_label)

	district_box = VBoxContainer.new()
	district_box.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	district_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	district_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	district_box.offset_left = -388.0
	district_box.offset_right = -24.0
	district_box.offset_top = -220.0
	district_box.offset_bottom = -146.0
	district_box.custom_minimum_size = Vector2(364.0, 68.0)
	district_box.visible = false
	add_child(district_box)
	district_title_label = Label.new()
	district_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if _font_script != null:
		district_title_label.add_theme_font_override("font", _font_script)
	district_title_label.add_theme_font_size_override("font_size", 42)
	district_title_label.add_theme_color_override("font_color", Color(1.0, 0.36, 0.80))
	district_title_label.add_theme_constant_override("outline_size", 10)
	district_title_label.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.08, 0.98))
	district_box.add_child(district_title_label)
	district_sub_label = Label.new()
	district_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	district_sub_label.add_theme_font_size_override("font_size", 14)
	district_sub_label.add_theme_color_override("font_color", Color(0.76, 0.96, 1.0))
	district_sub_label.add_theme_constant_override("outline_size", 6)
	district_sub_label.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.10, 0.94))
	district_box.add_child(district_sub_label)

	# 6. 屏幕中央大横幅 (MISSION PASSED / PROPERTY ACQUIRED / CHEAT ACTIVATED)
	banner_box = VBoxContainer.new()
	banner_box.set_anchors_preset(Control.PRESET_CENTER)
	banner_box.position = Vector2(-340.0, -155.0)
	banner_box.custom_minimum_size = Vector2(680.0, 110.0)
	banner_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner_box.visible = false
	add_child(banner_box)
	banner_title_label = Label.new()
	banner_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _font_script != null:
		banner_title_label.add_theme_font_override("font", _font_script)
	banner_title_label.add_theme_font_size_override("font_size", 58)
	banner_title_label.add_theme_constant_override("outline_size", 14)
	banner_title_label.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.09, 0.98))
	banner_box.add_child(banner_title_label)
	banner_sub_label = Label.new()
	banner_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_sub_label.add_theme_font_size_override("font_size", 20)
	banner_sub_label.add_theme_color_override("font_color", Color(0.96, 0.97, 1.0))
	banner_sub_label.add_theme_constant_override("outline_size", 8)
	banner_sub_label.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.09, 0.95))
	banner_box.add_child(banner_sub_label)

	# 7. 动态中心准星 & 6格武器轮盘
	crosshair_node = CrosshairCanvas.new()
	crosshair_node.set_anchors_preset(Control.PRESET_FULL_RECT)
	crosshair_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(crosshair_node as CrosshairCanvas).hud_owner = self
	add_child(crosshair_node)

	wheel_node = WeaponWheelCanvas.new()
	wheel_node.set_anchors_preset(Control.PRESET_FULL_RECT)
	wheel_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(wheel_node as WeaponWheelCanvas).hud_owner = self
	add_child(wheel_node)

	# 8. 高架特技飞跃电影黑边
	stunt_top_bar = ColorRect.new()
	stunt_top_bar.size = Vector2(1600.0, 38.0)
	stunt_top_bar.color = Color(0.02, 0.02, 0.05, 0.88)
	stunt_top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stunt_top_bar.visible = false
	add_child(stunt_top_bar)

	stunt_bot_bar = ColorRect.new()
	stunt_bot_bar.position = Vector2(0.0, 862.0)
	stunt_bot_bar.size = Vector2(1600.0, 38.0)
	stunt_bot_bar.color = Color(0.02, 0.02, 0.05, 0.88)
	stunt_bot_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stunt_bot_bar.visible = false
	add_child(stunt_bot_bar)

	stunt_hud_label = Label.new()
	stunt_hud_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	stunt_hud_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stunt_hud_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stunt_hud_label.add_theme_font_size_override("font_size", 15)
	stunt_hud_label.add_theme_color_override("font_color", Color(1.0, 0.44, 0.82))
	stunt_bot_bar.add_child(stunt_hud_label)

	# 9. 右侧弹出式 1986 摩托罗拉大哥大 / 罪恶都市帝国终端
	_build_vice_city_brick_phone()


func _build_vice_city_brick_phone() -> void:
	phone_panel = PanelContainer.new()
	var p_sb := StyleBoxFlat.new()
	p_sb.bg_color = Color(0.07, 0.05, 0.12, 0.96)
	p_sb.border_color = Color(1.0, 0.34, 0.80, 0.95)
	p_sb.set_border_width_all(2)
	p_sb.set_corner_radius_all(10)
	p_sb.content_margin_left = 14
	p_sb.content_margin_right = 14
	p_sb.content_margin_top = 12
	p_sb.content_margin_bottom = 12
	phone_panel.add_theme_stylebox_override("panel", p_sb)
	phone_panel.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	phone_panel.position = Vector2(-456.0, -295.0)
	phone_panel.custom_minimum_size = Vector2(436.0, 590.0)
	phone_panel.visible = false
	add_child(phone_panel)

	# 10. 按 [M] 弹出的 1986 罪恶都市全屏交互大地图（含全 11 大片区、航道、地标、可购产业与左键点击设 GPS 导航）
	world_map_overlay = WorldMapOverlay.new()
	world_map_overlay.hud_owner = self
	world_map_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	world_map_overlay.visible = false
	add_child(world_map_overlay)

	# 11. 电梯/安全屋存盘平滑过渡幕布（纯视觉不拦鼠标）
	screen_fade_rect = ColorRect.new()
	screen_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen_fade_rect.color = Color(0.03, 0.02, 0.06, 0.0)
	screen_fade_rect.visible = false
	add_child(screen_fade_rect)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 8)
	phone_panel.add_child(pv)

	var header := Label.new()
	header.text = "☎ VICE CITY 1986 · 汤米大哥大"
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", 19)
	header.add_theme_color_override("font_color", Color(1.0, 0.42, 0.82))
	pv.add_child(header)

	var tab_bar := HBoxContainer.new()
	tab_bar.add_theme_constant_override("separation", 4)
	pv.add_child(tab_bar)
	var tab_titles: Array[String] = ["★ 剧情任务", "$ 产业帝国", "⚡ 作弊/传送", "◆ 衣柜/收集"]
	phone_tab_buttons.clear()
	for ti: int in range(tab_titles.size()):
		var tb := Button.new()
		tb.text = tab_titles[ti]
		tb.add_theme_font_size_override("font_size", 12)
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var captured_i: int = ti
		tb.pressed.connect(func() -> void: _switch_phone_tab(captured_i))
		tab_bar.add_child(tb)
		phone_tab_buttons.append(tb)

	phone_tab_containers.clear()

	# --- Tab 0: 8大原版罪恶都市主线任务 + 1986 寻呼机 ---
	var tab_missions_scroll := ScrollContainer.new()
	tab_missions_scroll.custom_minimum_size = Vector2(374.0, 466.0)
	pv.add_child(tab_missions_scroll)
	phone_tab_containers.append(tab_missions_scroll)

	var tab_missions := VBoxContainer.new()
	tab_missions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_missions.add_theme_constant_override("separation", 5)
	tab_missions_scroll.add_child(tab_missions)

	mission_list_vbox = VBoxContainer.new()
	mission_list_vbox.add_theme_constant_override("separation", 4)
	tab_missions.add_child(mission_list_vbox)

	var cancel_btn := Button.new()
	cancel_btn.text = "✖ 取消当前主线任务 / 清除雷达导航"
	cancel_btn.pressed.connect(func() -> void:
		if GameState.mission_manager != null:
			GameState.mission_manager.call("abort_mission", true)
		GameState.clear_gps_target()
		_toggle_phone()
	)
	tab_missions.add_child(cancel_btn)

	tab_missions.add_child(HSeparator.new())
	var pg_hdr := Label.new()
	pg_hdr.text = "▸ 1986 罪恶都市寻呼机消息"
	pg_hdr.add_theme_font_size_override("font_size", 13)
	pg_hdr.add_theme_color_override("font_color", Color(0.24, 0.94, 0.96))
	tab_missions.add_child(pg_hdr)

	pager_vbox = VBoxContainer.new()
	pager_vbox.add_theme_constant_override("separation", 4)
	tab_missions.add_child(pager_vbox)

	# --- Tab 1: 9大经典可收购产业帝国 ---
	var tab_empire_scroll := ScrollContainer.new()
	tab_empire_scroll.custom_minimum_size = Vector2(374.0, 466.0)
	tab_empire_scroll.visible = false
	pv.add_child(tab_empire_scroll)
	phone_tab_containers.append(tab_empire_scroll)

	var tab_empire := VBoxContainer.new()
	tab_empire.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_empire.add_theme_constant_override("separation", 6)
	tab_empire_scroll.add_child(tab_empire)

	empire_summary_label = Label.new()
	empire_summary_label.add_theme_font_size_override("font_size", 13)
	empire_summary_label.add_theme_color_override("font_color", Color(0.32, 0.98, 0.62))
	tab_empire.add_child(empire_summary_label)

	var collect_all_btn := Button.new()
	collect_all_btn.text = "$ 一键收取全部已购产业分红现金"
	collect_all_btn.pressed.connect(func() -> void:
		var got: int = GameState.collect_property_income("")
		if got <= 0:
			GameState.push_feed("产业账房", "当前暂无待领分红，请等待产业经营产出或收购更多地标！", Color(1.0, 0.78, 0.28))
		_refresh_empire_tab()
	)
	tab_empire.add_child(collect_all_btn)

	empire_list_vbox = VBoxContainer.new()
	empire_list_vbox.add_theme_constant_override("separation", 5)
	tab_empire.add_child(empire_list_vbox)

	# --- Tab 2: 经典作弊码 & 8大地标一键传送 ---
	var tab_cheat_scroll := ScrollContainer.new()
	tab_cheat_scroll.custom_minimum_size = Vector2(374.0, 466.0)
	tab_cheat_scroll.visible = false
	pv.add_child(tab_cheat_scroll)
	phone_tab_containers.append(tab_cheat_scroll)

	var tab_cheat := VBoxContainer.new()
	tab_cheat.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_cheat.add_theme_constant_override("separation", 6)
	tab_cheat_scroll.add_child(tab_cheat)

	var ch_tip := Label.new()
	ch_tip.text = "🎮 点击即刻触发（也可在游戏中直接盲打英文字母）"
	ch_tip.add_theme_font_size_override("font_size", 12)
	ch_tip.add_theme_color_override("font_color", Color(1.0, 0.78, 0.30))
	tab_cheat.add_child(ch_tip)

	var cheat_grid := GridContainer.new()
	cheat_grid.columns = 2
	cheat_grid.add_theme_constant_override("h_separation", 6)
	cheat_grid.add_theme_constant_override("v_separation", 5)
	tab_cheat.add_child(cheat_grid)

	var cheats: Array[Array] = [
		["ASPIRINE", "♥ 满血修车"],
		["PRECIOUSPROTECTION", "◆ 满防弹衣"],
		["NUTTERTOOLS", "★ 全套重火器"],
		["LEAVEMEALONE", "★ 通缉清零"],
		["YOUWONTTAKEMEALIVE", "★ 通缉 +2星"],
		["GETTHEREFAST", "▸ 刷出超跑"],
		["PANZER", "🚓 刷出重装警车"],
		["BIGBANG", "💥 周边载具全爆"],
		["ALOVELYDAY", "☀ 阳光明媚"],
		["CATSANDDOGS", "⛈ 热带雷暴"],
		["HESOYAM", "💵 满血甲+$2.5万"],
		["SEAWAYS", "▸ 召唤快艇"]
	]
	for ch_item: Array in cheats:
		var cb := Button.new()
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cb.text = "%s\n%s" % [String(ch_item[0]), String(ch_item[1])]
		var c_code: String = String(ch_item[0])
		cb.pressed.connect(func() -> void:
			GameState.trigger_cheat_code(c_code)
			_toggle_phone()
		)
		cheat_grid.add_child(cb)

	tab_cheat.add_child(HSeparator.new())
	var tp_lbl := Label.new()
	tp_lbl.text = "▸ 一键直达 1986 罪恶都市标志性地标"
	tp_lbl.add_theme_font_size_override("font_size", 13)
	tp_lbl.add_theme_color_override("font_color", Color(0.24, 0.94, 0.96))
	tab_cheat.add_child(tp_lbl)

	var tp_grid := GridContainer.new()
	tp_grid.columns = 2
	tp_grid.add_theme_constant_override("h_separation", 6)
	tp_grid.add_theme_constant_override("v_separation", 5)
	tab_cheat.add_child(tp_grid)

	var landmarks: Array[Array] = [
		["🏨 海景酒店安全屋", Vector3(266.0, 0.35, 215.0)],
		["🏛 海星岛维尔切蒂庄园", Vector3(10.0, 0.35, -10.0)],
		["🍸 马里布夜总会", Vector3(190.0, 0.35, -195.0)],
		["🛍 北角大型购物中心", Vector3(232.0, 0.35, -312.0)],
		["✈ 埃斯科巴国际机场", Vector3(-240.0, 0.35, 715.0)],
		["★ 巴克斯特基地 (阿帕奇)", Vector3(-465.0, 0.35, 625.0)],
		["⛳ 绿叶高尔夫俱乐部", Vector3(72.0, 0.35, -172.0)],
		["🎬 虾岛电影制片厂", Vector3(12.0, 0.35, -268.0)]
	]
	for lm: Array in landmarks:
		var tb_lm := Button.new()
		tb_lm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb_lm.text = String(lm[0])
		var target_p: Vector3 = lm[1]
		var lm_name: String = String(lm[0])
		tb_lm.pressed.connect(func() -> void:
			_teleport_tommy_to(target_p, lm_name)
		)
		tp_grid.add_child(tb_lm)

	# --- Tab 3: 汤米衣柜 + 兰斯拍档 + 20隐藏包裹 + 载具空投 ---
	var tab_style_scroll := ScrollContainer.new()
	tab_style_scroll.custom_minimum_size = Vector2(374.0, 466.0)
	tab_style_scroll.visible = false
	pv.add_child(tab_style_scroll)
	phone_tab_containers.append(tab_style_scroll)

	var tab_style := VBoxContainer.new()
	tab_style.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_style.add_theme_constant_override("separation", 6)
	tab_style_scroll.add_child(tab_style)

	var o_hdr := Label.new()
	o_hdr.text = "◆ 汤米·维尔切蒂 1986 经典衣柜"
	o_hdr.add_theme_font_size_override("font_size", 13)
	o_hdr.add_theme_color_override("font_color", Color(1.0, 0.44, 0.82))
	tab_style.add_child(o_hdr)

	for oi: int in range(5):
		var o_btn := Button.new()
		var o_name: String = CharacterVisuals.get_outfit_name("tommy", oi)
		o_btn.text = "换上：%s" % o_name
		var cap_oi: int = oi
		o_btn.pressed.connect(func() -> void:
			var prof: Dictionary = GameState.get_active_profile()
			prof["outfit_idx"] = cap_oi
			if GameState.player != null and is_instance_valid(GameState.player) and GameState.player.has_method("refresh_protagonist_appearance"):
				GameState.player.call("refresh_protagonist_appearance")
			GameState.push_feed("海景酒店衣柜", "汤米换上了「%s」" % CharacterVisuals.get_outfit_name("tommy", cap_oi), Color(1.0, 0.44, 0.82))
			_toggle_phone()
		)
		tab_style.add_child(o_btn)

	tab_style.add_child(HSeparator.new())
	partner_phone_btn = Button.new()
	partner_phone_btn.pressed.connect(func() -> void:
		GameState.partner_follow_enabled = not GameState.partner_follow_enabled
		if GameState.partner_follow_enabled:
			if GameState.partner_actor != null and is_instance_valid(GameState.partner_actor) and GameState.partner_actor.has_method("arrive_near_player"):
				GameState.partner_actor.call("arrive_near_player", "汤米，兰斯·万斯来给你撑腰了！")
			GameState.push_feed("兰斯·万斯", "兰斯已加入自由模式同行（再次点击可解散）。", Color(0.28, 0.94, 1.0))
		else:
			GameState.push_feed("兰斯·万斯", "兰斯已各自行动，主线剧情时会自动归队。", Color(0.80, 0.86, 0.94))
		_update_phone_live_labels()
	)
	tab_style.add_child(partner_phone_btn)

	tab_style.add_child(HSeparator.new())
	collect_summary_label = Label.new()
	collect_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	collect_summary_label.add_theme_font_size_override("font_size", 12)
	collect_summary_label.add_theme_color_override("font_color", Color(0.32, 0.98, 0.62))
	tab_style.add_child(collect_summary_label)

	var nav_pkg_btn := Button.new()
	nav_pkg_btn.text = "🗿 雷达导航至最近的未收集绿色隐藏包裹"
	nav_pkg_btn.pressed.connect(func() -> void:
		_gps_nearest_hidden_package()
		_toggle_phone()
	)
	tab_style.add_child(nav_pkg_btn)

	tab_style.add_child(HSeparator.new())
	var drop_btn := Button.new()
	drop_btn.text = "▸ 呼叫 Infernus 经典超跑 [G]"
	drop_btn.pressed.connect(func() -> void:
		if GameState.spawner != null:
			GameState.spawner.call("spawn_player_supercar_drop")
		_toggle_phone()
	)
	tab_style.add_child(drop_btn)

	var heli_btn := Button.new()
	heli_btn.text = "▸ 呼叫 Hunter 阿帕奇武装直升机 [J]"
	heli_btn.pressed.connect(func() -> void:
		if GameState.spawner != null:
			GameState.spawner.call("spawn_player_heli_drop", "buzzard_heli")
		_toggle_phone()
	)
	tab_style.add_child(heli_btn)

	_switch_phone_tab(0)


func _teleport_tommy_to(pos: Vector3, label_name: String) -> void:
	_toggle_phone()
	if GameState.player != null and is_instance_valid(GameState.player):
		var pl_t: PlayerController = GameState.player as PlayerController
		if pl_t.current_vehicle != null:
			pl_t.exit_current_vehicle()
		pl_t.global_position = pos
		pl_t.velocity = Vector3.ZERO
		if GameState.is_partner_active() and GameState.partner_actor != null and is_instance_valid(GameState.partner_actor):
			GameState.partner_actor.global_position = pos + Vector3(2.2, 0.0, 0.0)
		GameState.push_feed("罪恶都市快线", "汤米已抵达 %s！" % label_name, Color(1.0, 0.44, 0.82))


func _gps_nearest_hidden_package() -> void:
	if GameState.player == null or not is_instance_valid(GameState.player):
		return
	var p_pos: Vector3 = GameState.player.global_position
	var best_spot: Dictionary = {}
	var best_d: float = 1e9
	for s: Dictionary in MissionManager.HIDDEN_PACKAGE_SPOTS:
		var sid: int = int(s["id"])
		if GameState.hidden_packages_collected.has(sid):
			continue
		var d: float = p_pos.distance_to(s["pos"])
		if d < best_d:
			best_d = d
			best_spot = s
	if best_spot.is_empty():
		GameState.push_feed("隐藏包裹", "恭喜！20 个罪恶都市隐藏包裹已全部集齐！", Color(0.32, 1.0, 0.62))
	else:
		GameState.set_gps_target(best_spot["pos"], "隐藏包裹 #%d" % int(best_spot["id"]), Color(0.22, 1.0, 0.56))
		GameState.push_feed("隐藏包裹线索", "已定位 #%d：%s" % [int(best_spot["id"]), String(best_spot["hint"])], Color(0.22, 1.0, 0.56))


func _switch_phone_tab(idx: int) -> void:
	_phone_tab_idx = clampi(idx, 0, phone_tab_containers.size() - 1)
	for i: int in range(phone_tab_containers.size()):
		phone_tab_containers[i].visible = (i == _phone_tab_idx)
		var col: Color = Color(1.0, 0.42, 0.84) if i == _phone_tab_idx else Color(0.76, 0.82, 0.90)
		phone_tab_buttons[i].add_theme_color_override("font_color", col)
	_update_phone_live_labels()


func _refresh_mission_tab() -> void:
	if mission_list_vbox == null:
		return
	for ch: Node in mission_list_vbox.get_children():
		mission_list_vbox.remove_child(ch)
		ch.queue_free()
	for m: Dictionary in MissionManager.MISSION_CATALOG:
		var mid: String = String(m["id"])
		var done: bool = GameState.completed_missions.has(mid)
		var active: bool = (GameState.active_mission_id == mid)
		var tag_s: String = " [进行中]" if active else (" ✓" if done else "")
		var btn := Button.new()
		btn.text = "[%s] %s (+$%d)%s\n%s" % [String(m.get("letter", "V")), String(m["title"]), int(m["reward"]), tag_s, String(m["desc"]).left(22) + "…"]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.clip_text = true
		btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		btn.add_theme_font_size_override("font_size", 12)
		btn.pressed.connect(func() -> void:
			if GameState.mission_manager != null:
				GameState.mission_manager.call("start_mission", mid)
			_toggle_phone()
		)
		mission_list_vbox.add_child(btn)


func _refresh_empire_tab() -> void:
	if empire_list_vbox == null:
		return
	for ch: Node in empire_list_vbox.get_children():
		empire_list_vbox.remove_child(ch)
		ch.queue_free()

	var owned_n: int = 0
	var total_pending: int = 0
	for p: Dictionary in GameState.properties:
		if bool(p["owned"]):
			owned_n += 1
			total_pending += int(p["pending_income"])
	if empire_summary_label != null:
		empire_summary_label.text = "维尔切蒂帝国产业：%d / %d  |  待领分红：$%s" % [owned_n, GameState.properties.size(), _format_thousands(total_pending)]

	for p: Dictionary in GameState.properties:
		var pid: String = String(p["id"])
		var p_owned: bool = bool(p["owned"])
		var p_pos: Vector3 = p["pos"]
		var p_name: String = String(p["name"]).split(" (")[0]
		var card := _make_glass_panel(Color(0.10, 0.07, 0.17, 0.92), Color(1.0, 0.36, 0.80, 0.72) if p_owned else Color(0.24, 0.94, 0.56, 0.52))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		card.add_child(row)

		var info_l := Label.new()
		info_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_l.add_theme_font_size_override("font_size", 12)
		if p_owned:
			info_l.text = "★ %s\n日收 $%d · 待领 $%d" % [p_name, int(p["daily_income"]), int(p["pending_income"])]
			info_l.add_theme_color_override("font_color", Color(1.0, 0.78, 0.92))
		else:
			info_l.text = "⌂ %s (%s)\n售价 $%d · 日收 $%d" % [p_name, String(p["district"]), int(p["price"]), int(p["daily_income"])]
			info_l.add_theme_color_override("font_color", Color(0.76, 1.0, 0.84))
		row.add_child(info_l)

		if not p_owned:
			var buy_b := Button.new()
			buy_b.text = "收购"
			buy_b.pressed.connect(func() -> void:
				if not GameState.buy_property(pid, false):
					GameState.push_feed("房产经纪", "现金不足！需要 $%d 才能收购 %s（可先做任务或打作弊码 HESOYAM）。" % [int(p["price"]), p_name], Color(1.0, 0.42, 0.42))
				_refresh_empire_tab()
			)
			row.add_child(buy_b)

		var go_b := Button.new()
		go_b.text = "直达"
		go_b.pressed.connect(func() -> void:
			_teleport_tommy_to(Vector3(p_pos.x, 0.35, p_pos.z + 4.0), p_name)
		)
		row.add_child(go_b)
		empire_list_vbox.add_child(card)


func _refresh_pager_list() -> void:
	if pager_vbox == null:
		return
	for ch: Node in pager_vbox.get_children():
		pager_vbox.remove_child(ch)
		ch.queue_free()
	var count: int = mini(3, GameState.social_posts.size())
	for i: int in range(count):
		var post: Dictionary = GameState.social_posts[i]
		var card := _make_glass_panel(Color(0.09, 0.06, 0.16, 0.90), Color(0.20, 0.92, 0.94, 0.55))
		var lbl := Label.new()
		lbl.text = "[%s] %s" % [String(post.get("handle", "寻呼机")), String(post.get("text", ""))]
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.custom_minimum_size = Vector2(335.0, 0.0)
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
		card.add_child(lbl)
		pager_vbox.add_child(card)


func _update_phone_live_labels() -> void:
	if partner_phone_btn != null:
		if GameState.partner_follow_enabled:
			partner_phone_btn.text = "👥 兰斯·万斯拍档：自由模式同行中（点击解散）"
		elif GameState.is_partner_active():
			partner_phone_btn.text = "👥 兰斯·万斯拍档：任务并肩作战中"
		else:
			partner_phone_btn.text = "👥 兰斯·万斯拍档：仅主线出场（点击呼叫同行）"
	if collect_summary_label != null:
		var cnt: int = GameState.hidden_packages_collected.size()
		collect_summary_label.text = (
			"🗿 罪恶都市绿色隐藏包裹进度：%d / %d\n" % [cnt, GameState.HIDDEN_PACKAGES_TOTAL]
			+ "5个解锁满甲 · 10个解锁 SPAS-12 · 15个解锁 M4 · 20个奖励 $10,000 与巴克斯特阿帕奇！"
		)


func _update_status_bars() -> void:
	if GameState.player == null or not is_instance_valid(GameState.player):
		return
	var pl: PlayerController = GameState.player as PlayerController
	focus_bar.size.x = 92.0 * clampf(GameState.focus_meter / 100.0, 0.0, 1.0)
	focus_bar.color = Color(0.24, 0.98, 1.0) if GameState.focus_active else Color(1.0, 0.80, 0.24)

	if pl.current_vehicle != null and is_instance_valid(pl.current_vehicle):
		car_hp_bar.size.x = 92.0 * clampf(pl.current_vehicle.hp / pl.current_vehicle.max_hp, 0.0, 1.0)
		car_hp_bar.color = Color(1.0, 0.28, 0.24) if pl.current_vehicle.hp < pl.current_vehicle.max_hp * 0.35 else Color(1.0, 0.44, 0.80)
	else:
		car_hp_bar.size.x = 92.0
		car_hp_bar.color = Color(0.45, 0.42, 0.56, 0.45)

	var prof: Dictionary = GameState.get_active_profile()
	var o_name: String = CharacterVisuals.get_outfit_name("tommy", int(prof["outfit_idx"]))
	var stance_tag: String = " · 蹲伏" if pl.is_crouching else (" · 掩护" if pl.in_cover else "")
	protag_badge_label.text = "◆ 汤米·维尔切蒂 · %s%s" % [o_name, stance_tag]
	protag_badge_label.add_theme_color_override("font_color", Color(1.0, 0.46, 0.84))

	var owned_cnt: int = 0
	for p: Dictionary in GameState.properties:
		if bool(p["owned"]):
			owned_cnt += 1

	if GameState.has_gps_target:
		var dist_m: int = int(pl.global_position.distance_to(GameState.gps_target_pos))
		var clean_lbl: String = GameState.gps_target_label.split(" (")[0]
		gps_dist_label.text = "▸ %s · %d m" % [clean_lbl, dist_m]
	else:
		gps_dist_label.text = "%s · 产业 %d/%d · 包裹 %d/%d" % [GameState.current_district, owned_cnt, GameState.properties.size(), GameState.hidden_packages_collected.size(), GameState.HIDDEN_PACKAGES_TOTAL]


func _update_top_right(delta: float) -> void:
	# 1. 原版天蓝 24 小时游戏时钟
	var h_i: int = int(floorf(GameState.time_of_day)) % 24
	var m_i: int = int(floorf(fmod(GameState.time_of_day, 1.0) * 60.0)) % 60
	clock_label.text = "%02d:%02d" % [h_i, m_i]

	# 2. 原版 8 位补零绿色美钞
	cash_label.text = "$%08d" % maxi(0, GameState.cash)
	if _cash_delta_timer > 0.0:
		_cash_delta_timer -= delta
		if _cash_delta_timer <= 0.0:
			cash_delta_label.visible = false

	# 3. 原版 6 星金橙通缉星
	var stars: int = GameState.wanted_level
	var s_txt: String = ""
	for i: int in range(6):
		s_txt += ("★ " if i < stars else "☆ ")
	stars_label.text = s_txt.strip_edges()

	if stars > 0:
		wanted_status_label.visible = true
		if GameState.wanted_flashing:
			var fade_a: float = 0.35 + 0.65 * absf(sin(_wanted_flash * 0.85))
			stars_label.add_theme_color_override("font_color", Color(0.75, 0.88, 1.0, fade_a))
			wanted_status_label.text = "◌ 已脱离 VCPD 视野 · 隐蔽消星中"
			wanted_status_label.add_theme_color_override("font_color", Color(0.46, 0.94, 1.0))
		else:
			var flash_col: Color = Color(1.0, 0.72, 0.16) if sin(_wanted_flash) > 0.0 else Color(1.0, 0.24, 0.34)
			stars_label.add_theme_color_override("font_color", flash_col)
			var clues: Array[String] = ["VCPD 追缉中"]
			if stars == 1 and not GameState.violent_crime_committed:
				clues.append("[步行按 X 缴罚单]")
			clues.append("[驶入 Pay 'n' Spray 喷漆消星]")
			wanted_status_label.text = " · ".join(clues)
			wanted_status_label.add_theme_color_override("font_color", Color(1.0, 0.62, 0.72))
	else:
		if GameState.active_police_warning_text != "":
			wanted_status_label.visible = true
			wanted_status_label.text = GameState.active_police_warning_text
			wanted_status_label.add_theme_color_override("font_color", Color(1.0, 0.74, 0.26))
		elif GameState.active_witness_text != "":
			wanted_status_label.visible = true
			wanted_status_label.text = GameState.active_witness_text
			wanted_status_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.28))
		else:
			wanted_status_label.visible = false
		stars_label.add_theme_color_override("font_color", Color(0.54, 0.48, 0.62, 0.50))

	if weapon_card_panel != null:
		weapon_card_panel.visible = not GameState.is_ui_blocking_input()
	if district_box != null and GameState.is_ui_blocking_input():
		district_box.visible = false

	# 4. 原版粉红血量 + 浅蓝防弹衣 + 8 格罪恶都市专业武器图集盒
	if GameState.player != null and is_instance_valid(GameState.player):
		var pl: PlayerController = GameState.player as PlayerController
		hp_num_label.text = "♥ %03d" % maxi(0, int(roundf(pl.hp)))
		armor_num_label.text = "◆ %03d" % maxi(0, int(roundf(pl.armor)))

		var wcfg: Dictionary = WeaponSystem.WEAPONS[pl.weapon_index]
		if weapon_icon_atlas != null and weapon_icon_atlas.atlas != null:
			var cell: Vector2i = WEAPON_ICON_CELLS.get(pl.weapon_index, Vector2i(0, 0))
			weapon_icon_atlas.region = Rect2(float(cell.x) * 256.0, float(cell.y) * 256.0, 256.0, 256.0)
		weapon_title_label.text = String(wcfg["short"])
		if String(wcfg.get("category", "")) == "melee":
			weapon_ammo_label.text = "MELEE"
		elif pl.is_reloading:
			weapon_ammo_label.text = "RELOAD"
		else:
			weapon_ammo_label.text = "%d-%d" % [pl.clip_ammo[pl.weapon_index], pl.reserve_ammo[pl.weapon_index]]


func _update_prompts_and_objective() -> void:
	if GameState.active_mission_id != "":
		objective_panel.visible = true
		var t_suffix: String = ""
		if GameState.active_mission_timer > 0.0:
			t_suffix = "  ⏱ %02d:%02d" % [int(GameState.active_mission_timer) / 60, int(GameState.active_mission_timer) % 60]
		objective_label.text = "【%s】%s%s" % [GameState.active_mission_title, GameState.active_mission_objective, t_suffix]
	else:
		objective_panel.visible = false

	if GameState.player == null or not is_instance_valid(GameState.player):
		prompt_panel.visible = false
		return

	var pl: PlayerController = GameState.player as PlayerController
	var p_txt: String = ""

	# 与 PlayerController.get_primary_b_interaction() 共享同一优先级，保证 HUD 所见即所按！
	if GameState.is_ui_blocking_input():
		prompt_panel.visible = false
		return

	var b_act: Dictionary = pl.get_primary_b_interaction()
	if pl.current_vehicle != null and is_instance_valid(pl.current_vehicle) and pl.current_vehicle.is_on_fire:
		p_txt = "! 警告：车辆引擎剧烈起火即将爆炸！立刻按 [F] 跳车逃生！"
	elif GameState.mission_manager != null and GameState.mission_manager.has_method("get_side_job_hud_hint") and String(GameState.mission_manager.call("get_side_job_hud_hint")) != "":
		p_txt = String(GameState.mission_manager.call("get_side_job_hud_hint"))
	elif not b_act.is_empty() and String(b_act.get("text", "")) != "":
		p_txt = String(b_act.get("text", ""))
	elif pl.current_vehicle == null and pl.nearest_vehicle != null:
		var act_verb: String = "登机起飞" if pl.nearest_vehicle.domain == "air" else ("登船掌舵" if pl.nearest_vehicle.domain == "water" else "上车驾驶")
		p_txt = "按 [F] %s %s" % [act_verb, pl.nearest_vehicle.display_name]
	elif GameState.mission_manager != null and GameState.mission_manager.has_method("get_nearby_corona_hint") and String(GameState.mission_manager.call("get_nearby_corona_hint", pl.global_position)) != "":
		p_txt = String(GameState.mission_manager.call("get_nearby_corona_hint", pl.global_position))
	elif pl.current_vehicle == null and not pl.is_on_floor() and not pl.is_parachuting and not pl.is_swimming and pl.global_position.y > 12.0 and pl.velocity.y < -3.0:
		p_txt = "按 [空格 Space] 展开罪恶霓虹滑翔伞！"

	prompt_panel.visible = (p_txt != "")
	if prompt_panel.visible:
		prompt_label.text = p_txt


func _find_nearby_property(p_pos: Vector3) -> Dictionary:
	for p: Dictionary in GameState.properties:
		if String(p["id"]) == "ocean_view_hotel":
			continue
		var pp: Vector3 = p["pos"]
		if Vector2(p_pos.x - pp.x, p_pos.z - pp.z).length() < 6.5:
			if (not bool(p["owned"])) or int(p["pending_income"]) > 0:
				return p
	return {}


func _update_speedo_and_toasts(delta: float) -> void:
	if GameState.player != null and is_instance_valid(GameState.player):
		var pl: PlayerController = GameState.player as PlayerController
		if pl.current_vehicle != null and is_instance_valid(pl.current_vehicle):
			speedo_panel.visible = true
			var veh: VehicleActor = pl.current_vehicle
			var kmh: int = int(veh.get_speed_kmh())
			var fuel_i: int = int(veh.fuel_pct)
			var fp_tag: String = " · 驾驶舱" if pl.is_in_first_person_vehicle() else ""
			if veh.domain == "air":
				var alt_m: int = maxi(0, int(veh.global_position.y))
				speed_num_label.text = "%03d KM/H · ALT %dm" % [kmh, alt_m]
				var arm_txt: String = "机炮 LMB · 火箭 Q" if veh.vehicle_type == "buzzard_heli" else "空格爬升 · Shift/C 下降"
				veh_name_label.text = "%s  ·  [%s%s]" % [veh.display_name, arm_txt, fp_tag]
			elif veh.domain == "water":
				var kts: int = int(float(kmh) * 0.54)
				speed_num_label.text = "%02d KTS · %03d KM/H" % [kts, kmh]
				veh_name_label.text = "%s  ·  [罪恶湾快艇%s]" % [veh.display_name, fp_tag]
			else:
				var gear_num: int = veh.current_gear
				var gear_str: String = "R" if gear_num < 0 else ("N" if gear_num == 0 else ("D%d" % gear_num))
				speed_num_label.text = "%03d KM/H  ·  ⛽%d%%" % [kmh, fuel_i]
				var blown_n: int = veh.get_blown_tire_count()
				if blown_n > 0:
					veh_name_label.text = "⚠ 爆胎 %d/4 [%s]  ·  [%s%s]" % [blown_n, veh.get_blown_tires_summary(), gear_str, fp_tag]
					veh_name_label.add_theme_color_override("font_color", Color(1.0, 0.52, 0.26))
				else:
					veh_name_label.text = "%s  ·  [%s%s]" % [veh.display_name, gear_str, fp_tag]
					veh_name_label.add_theme_color_override("font_color", Color(0.36, 0.96, 0.56))

			var r_info: Dictionary = GameState.get_current_radio()
			var r_col: Color = r_info["color"]
			if String(r_info["id"]) == "off":
				speedo_radio_label.text = "📻 电台已关闭 · [按 R / X 调频 1986 电台]"
				speedo_radio_label.add_theme_color_override("font_color", Color(0.64, 0.68, 0.78))
			else:
				var eq_bars: Array[String] = ["▁▃▆", "▃▆▄", "▆▂▅", "▄▇▃"]
				var eq_s: String = eq_bars[int(_radio_eq_time * 0.85) % eq_bars.size()]
				speedo_radio_label.text = "%s %s · ♪ %s [R切台]" % [eq_s, String(r_info["name"]), String(r_info["track"])]
				speedo_radio_label.add_theme_color_override("font_color", r_col.lightened(0.22))
		else:
			speedo_panel.visible = false
			if radio_panel != null:
				radio_panel.visible = false
			_radio_popup_timer = 0.0

	if _radio_popup_timer > 0.0 and radio_panel != null:
		radio_panel.position.y = 74.0 if (objective_panel != null and objective_panel.visible) else 56.0
		_radio_popup_timer -= delta
		radio_panel.modulate.a = clampf(_radio_popup_timer * 1.6, 0.0, 1.0)
		if radio_badge != null:
			radio_badge.queue_redraw()
		if _radio_popup_timer <= 0.0:
			radio_panel.visible = false

	if _district_timer > 0.0:
		_district_timer -= delta
		district_box.modulate.a = clampf(_district_timer, 0.0, 1.0)
		if _district_timer <= 0.0:
			district_box.visible = false

	if _banner_timer > 0.0:
		_banner_timer -= delta
		banner_box.modulate.a = clampf(_banner_timer * 1.2, 0.0, 1.0)
		if _banner_timer <= 0.0:
			banner_box.visible = false

	if _hitmarker_timer > 0.0:
		_hitmarker_timer -= delta


func _update_stunt_letterbox(real_dt: float) -> void:
	if stunt_top_bar == null or stunt_bot_bar == null:
		return
	var active: bool = GameState.stunt_cam_active
	_stunt_bar_blend = move_toward(_stunt_bar_blend, 1.0 if active else 0.0, real_dt * 6.5)
	var show_bars: bool = _stunt_bar_blend > 0.01
	stunt_top_bar.visible = show_bars
	stunt_bot_bar.visible = show_bars
	if help_panel != null:
		help_panel.modulate.a = clampf(1.0 - _stunt_bar_blend * 1.25, 0.0, 1.0)
	if show_bars:
		var vp_sz: Vector2 = get_viewport_rect().size
		var bar_h: float = 38.0 * _stunt_bar_blend
		stunt_top_bar.position = Vector2(0.0, 0.0)
		stunt_top_bar.size = Vector2(vp_sz.x, bar_h)
		stunt_bot_bar.position = Vector2(0.0, vp_sz.y - bar_h)
		stunt_bot_bar.size = Vector2(vp_sz.x, bar_h)
		stunt_hud_label.modulate.a = clampf((_stunt_bar_blend - 0.35) / 0.65, 0.0, 1.0)
		stunt_hud_label.text = "✦ UNIQUE STUNT BONUS · 特技飞跃 %.2fx   |   %s   |   高度 %.1fm · 距离 %.1fm" % [
			GameState.stunt_time_scale,
			GameState.stunt_ramp_name if GameState.stunt_ramp_name != "" else "罪恶都市特技跳台",
			GameState.stunt_air_height,
			GameState.stunt_air_dist,
		]


func _on_cash_changed(_new_cash: int, delta_amt: int) -> void:
	if delta_amt == 0:
		return
	cash_delta_label.visible = true
	cash_delta_label.text = ("+$%d" % delta_amt) if delta_amt > 0 else ("-$%d" % absi(delta_amt))
	cash_delta_label.add_theme_color_override("font_color", Color(0.30, 1.0, 0.56) if delta_amt > 0 else Color(1.0, 0.34, 0.36))
	_cash_delta_timer = 2.6


func _on_district_changed(d_name: String, subtitle: String) -> void:
	district_title_label.text = d_name
	district_sub_label.text = subtitle
	district_box.visible = true
	district_box.modulate.a = 1.0
	_district_timer = 3.8


func _on_feed_pushed(speaker: String, text: String, accent: Color) -> void:
	while feed_vbox.get_child_count() >= 3:
		var oldest: Node = feed_vbox.get_child(0)
		feed_vbox.remove_child(oldest)
		oldest.queue_free()

	var p: PanelContainer = _make_glass_panel(Color(0.06, 0.04, 0.11, 0.86), accent)
	var lbl := Label.new()
	lbl.text = "[%s] %s" % [speaker, text]
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.custom_minimum_size = Vector2(356.0, 0.0)
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color(0.95, 0.96, 1.0))
	p.add_child(lbl)
	feed_vbox.add_child(p)

	var tw: Tween = create_tween()
	tw.tween_interval(7.5)
	tw.tween_property(p, "modulate:a", 0.0, 0.6)
	tw.tween_callback(p.queue_free)


func _on_banner_triggered(title: String, subtitle: String, accent: Color) -> void:
	banner_title_label.text = title
	banner_title_label.add_theme_color_override("font_color", accent)
	banner_sub_label.text = subtitle
	banner_box.visible = true
	banner_box.modulate.a = 1.0
	_banner_timer = 3.8


func _on_hitmarker(is_kill: bool) -> void:
	_hitmarker_timer = 0.18
	_hitmarker_kill = is_kill


func _on_headshot() -> void:
	_headshot_flash_timer = 0.55


func _on_radio_changed(station_idx: int, station_info: Dictionary) -> void:
	if radio_panel == null:
		return
	var in_veh: bool = false
	if GameState.player != null and is_instance_valid(GameState.player):
		in_veh = (GameState.player.get("current_vehicle") != null)
	if not in_veh:
		return
	var accent: Color = station_info["color"]
	radio_panel_style.border_color = Color(accent.r, accent.g, accent.b, 0.94)
	radio_title_label.text = "📻 %s  |  %s" % [String(station_info["freq"]), String(station_info["name"])]
	radio_title_label.add_theme_color_override("font_color", accent.lightened(0.18))
	if String(station_info["id"]) == "off":
		radio_track_label.text = "电台已静音 · [按 R / X 切换 1986 罪恶都市电台]"
	else:
		radio_track_label.text = "♪ 正在播放：《%s》 · %s  [R / X 切台]" % [String(station_info["track"]), String(station_info["genre"])]
	var dots: String = ""
	for i: int in range(GameState.RADIO_STATIONS.size()):
		dots += ("● " if i == station_idx else "○ ")
	radio_dots_label.text = dots.strip_edges()
	radio_dots_label.add_theme_color_override("font_color", accent.lightened(0.25))
	radio_panel.visible = true
	radio_panel.modulate.a = 1.0
	_radio_popup_timer = 3.6
	if radio_badge != null:
		radio_badge.queue_redraw()


func _make_glass_panel(bg_col: Color, border_col: Color) -> PanelContainer:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(bg_col.r * 0.85, bg_col.g * 0.85, bg_col.b * 0.90, clampf(bg_col.a, 0.58, 0.92))
	sb.border_color = border_col.lerp(Color(0.95, 0.90, 0.98, 0.28), 0.42)
	sb.border_color.a = minf(sb.border_color.a, 0.65)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.38)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0.0, 2.0)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 7
	sb.content_margin_bottom = 7
	pc.add_theme_stylebox_override("panel", sb)
	return pc


func _format_thousands(n: int) -> String:
	var s: String = str(absi(n))
	var out: String = ""
	var cnt: int = 0
	for i: int in range(s.length() - 1, -1, -1):
		if cnt > 0 and cnt % 3 == 0:
			out = "," + out
		out = s[i] + out
		cnt += 1
	return ("-" + out) if n < 0 else out


class CrosshairCanvas extends Control:
	var hud_owner: HudController = null

	func _draw() -> void:
		if hud_owner == null or GameState.is_ui_blocking_input():
			return
		var c: Vector2 = size * 0.5

		if GameState.focus_active:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.78, 0.96, 0.08), true)
			draw_rect(Rect2(Vector2(6.0, 6.0), size - Vector2(12.0, 12.0)), Color(1.0, 0.38, 0.80, 0.42), false, 3.0)

		var alpha: float = hud_owner._reticle_alpha
		if alpha > 0.01:
			var pl: PlayerController = GameState.player as PlayerController
			var locked: bool = pl != null and pl.aim_target_locked
			var wid: String = String(WeaponSystem.WEAPONS[pl.weapon_index]["id"]) if pl != null else "pistol"
			var main_col: Color = Color(1.0, 0.24, 0.30, 0.98 * alpha) if locked else Color(0.96, 0.98, 1.0, 0.94 * alpha)
			var out_col: Color = Color(0.04, 0.04, 0.06, 0.82 * alpha)
			var bloom: float = (pl._crosshair_bloom if pl != null else 0.0) + (clampf(Vector2(pl.velocity.x, pl.velocity.z).length() * 0.75, 0.0, 4.5) if pl != null else 0.0)
			var ads_tight: float = 0.68 if Input.is_action_pressed("aim") else 1.0

			# 中心高对比瞄准点（晴天与霓虹夜均清晰锐利）
			draw_circle(c, 3.0, out_col)
			draw_circle(c, 1.7, main_col)

			if wid == "shotgun":
				var r_sg: float = (17.0 + bloom * 1.1) * ads_tight
				draw_arc(c, r_sg, 0.0, TAU, 32, out_col, 3.2, true)
				draw_arc(c, r_sg, 0.0, TAU, 32, main_col, 1.6, true)
			elif wid == "rpg":
				var r_rp: float = 18.0 * ads_tight
				for sx: float in [-1.0, 1.0]:
					draw_line(c + Vector2(sx * r_rp, -10.0), c + Vector2(sx * r_rp, 10.0), out_col, 3.4)
					draw_line(c + Vector2(sx * r_rp, -10.0), c + Vector2(sx * r_rp, 10.0), main_col, 1.8)
					draw_line(c + Vector2(sx * (r_rp - 6.0), -10.0), c + Vector2(sx * r_rp, -10.0), main_col, 1.8)
					draw_line(c + Vector2(sx * (r_rp - 6.0), 10.0), c + Vector2(sx * r_rp, 10.0), main_col, 1.8)
			else:
				var gap: float = (6.5 + bloom * 0.95) * ads_tight
				var tick_len: float = 7.5
				for dvec: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
					var p0: Vector2 = c + dvec * gap
					var p1: Vector2 = c + dvec * (gap + tick_len)
					draw_line(p0, p1, out_col, 3.4)
					draw_line(p0, p1, main_col, 1.7)

			# 换弹进度环
			if pl != null and pl.is_reloading:
				var r_max: float = maxf(0.05, float(WeaponSystem.WEAPONS[pl.weapon_index]["reload_time"]))
				var r_prog: float = clampf(1.0 - pl.reload_timer / r_max, 0.0, 1.0)
				draw_arc(c, 21.0, -PI * 0.5, -PI * 0.5 + TAU * r_prog, 28, Color(1.0, 0.78, 0.24, 0.92), 2.4, true)

		if hud_owner._hitmarker_timer > 0.0:
			var hcol: Color = Color(1.0, 0.22, 0.30) if hud_owner._hitmarker_kill else Color(1.0, 0.88, 0.36)
			var h_out: Color = Color(0.05, 0.05, 0.06, 0.80)
			for d4: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
				draw_line(c + d4 * 4.0, c + d4 * 10.5, h_out, 3.8)
				draw_line(c + d4 * 4.0, c + d4 * 10.5, hcol, 2.2)

		if hud_owner._headshot_flash_timer > 0.0:
			var font: Font = ThemeDB.fallback_font
			if font != null:
				var hs_a: float = clampf(hud_owner._headshot_flash_timer * 2.2, 0.0, 1.0)
				draw_string(font, c + Vector2(-46.0, -24.0), "★ HEADSHOT", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1.0, 0.86, 0.22, hs_a))


class WeaponWheelCanvas extends Control:
	var hud_owner: HudController = null

	func _draw() -> void:
		if hud_owner == null or GameState.is_ui_blocking_input() or GameState.player == null or not is_instance_valid(GameState.player):
			return
		var pl: PlayerController = GameState.player as PlayerController
		if not GameState.weapon_wheel_open and not pl.trunk_menu_open:
			return

		var c: Vector2 = size * 0.5
		var font: Font = ThemeDB.fallback_font
		if font == null:
			return

		if pl.trunk_menu_open:
			var panel_sz := Vector2(460.0, 232.0)
			var pr := Rect2(c - panel_sz * 0.5, panel_sz)
			draw_rect(pr, Color(0.05, 0.03, 0.11, 0.92), true)
			draw_rect(pr, Color(1.0, 0.36, 0.80, 0.94), false, 2.5)
			var prof_t: Dictionary = GameState.get_active_profile()
			var lg_name: String = String(WeaponSystem.get_by_id(String(prof_t.get("long_gun_id", "carbine"))).get("name", "M4 突击步枪"))
			var sa_name: String = String(WeaponSystem.get_by_id(String(prof_t.get("sidearm_id", "pistol"))).get("name", ".357 左轮"))
			var outfit_n: String = CharacterVisuals.get_outfit_name("tommy", int(prof_t.get("outfit_idx", 0)))
			draw_string(font, pr.position + Vector2(20.0, 32.0), "★ 1986 汽车后备箱军火库 (TRUNK ARMORY)", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1.0, 0.44, 0.82))
			draw_string(font, pr.position + Vector2(20.0, 68.0), "[1] 切换随身主长枪   · 当前：%s" % lg_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.36, 0.96, 1.0))
			draw_string(font, pr.position + Vector2(20.0, 100.0), "[2] 切换腰间副武器   · 当前：%s" % sa_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.66, 0.88))
			draw_string(font, pr.position + Vector2(20.0, 132.0), "[3] 补满防弹衣、全枪弹药与 3 个急救包 (-$160)", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.32, 1.0, 0.64))
			draw_string(font, pr.position + Vector2(20.0, 164.0), "[4] 更换经典装束消除警方目击 · 当前：%s" % outfit_n, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.84, 0.34))
			draw_string(font, pr.position + Vector2(20.0, 206.0), "按 [B] / [F] / [Esc] 盖上后备箱", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.76, 0.82, 0.92))
			return

		draw_circle(c, 184.0, Color(0.05, 0.03, 0.10, 0.88))
		draw_arc(c, 184.0, 0.0, TAU, 48, Color(1.0, 0.36, 0.80, 0.92), 3.0, true)
		draw_circle(c, 58.0, Color(0.08, 0.06, 0.16, 0.96))
		draw_arc(c, 58.0, 0.0, TAU, 36, Color(0.18, 0.94, 0.92, 0.88), 2.0, true)

		draw_string(font, c + Vector2(-48.0, -4.0), "罪恶都市军火库", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.46, 0.84))
		draw_string(font, c + Vector2(-38.0, 16.0), "1-8 自由切枪", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.26, 0.96, 0.94))

		for i: int in range(WeaponSystem.WEAPONS.size()):
			var ang: float = -PI * 0.5 + float(i) * (TAU / float(WeaponSystem.WEAPONS.size()))
			var np: Vector2 = c + Vector2(cos(ang), sin(ang)) * 124.0
			var active_w: bool = (i == pl.weapon_index)
			var wcfg: Dictionary = WeaponSystem.WEAPONS[i]
			draw_circle(np, 40.0, Color(0.18, 0.07, 0.22, 0.95) if active_w else Color(0.09, 0.08, 0.18, 0.92))
			draw_arc(np, 40.0, 0.0, TAU, 28, Color(1.0, 0.38, 0.82, 0.96) if active_w else Color(0.24, 0.90, 0.96, 0.72), 2.2 if active_w else 1.5, true)
			draw_string(font, np + Vector2(-28.0, -6.0), "[%d] %s" % [i + 1, String(wcfg["short"]).left(6)], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.86, 0.34))
			var is_melee_s: bool = String(wcfg.get("category", "")) == "melee"
			var ammo_s: String = "近战" if is_melee_s else ("%d/%d" % [pl.clip_ammo[i], pl.reserve_ammo[i]])
			draw_string(font, np + Vector2(-24.0, 12.0), ammo_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.94, 0.96, 1.0))


class RadioDialBadge extends Control:
	var hud_owner: HudController = null

	func _draw() -> void:
		if hud_owner == null:
			return
		var info: Dictionary = GameState.get_current_radio()
		var col: Color = info["color"]
		var is_off: bool = (String(info["id"]) == "off")
		var center: Vector2 = size * 0.5
		var radius: float = minf(size.x, size.y) * 0.46

		draw_circle(center, radius, Color(0.08, 0.06, 0.14, 0.96))
		draw_arc(center, radius, 0.0, TAU, 36, col.lightened(0.15), 2.4, true)
		draw_arc(center, radius * 0.72, 0.0, TAU, 28, Color(col.r, col.g, col.b, 0.30), 1.2, true)

		if is_off:
			draw_line(center + Vector2(-7.0, -7.0), center + Vector2(7.0, 7.0), col, 2.4, true)
			draw_line(center + Vector2(7.0, -7.0), center + Vector2(-7.0, 7.0), col, 2.4, true)
		else:
			var t: float = hud_owner._radio_eq_time
			for b: int in range(5):
				var bx: float = center.x + float(b - 2) * 5.2
				var wave: float = 0.32 + 0.68 * absf(sin(t * (1.15 + float(b) * 0.24) + float(b) * 0.9))
				var bh: float = lerpf(4.0, radius * 1.12, wave)
				var rect := Rect2(Vector2(bx - 1.7, center.y + radius * 0.48 - bh), Vector2(3.4, bh))
				draw_rect(rect, col.lightened(0.24), true)


class WorldMapOverlay extends Control:
	var hud_owner: HudController = null
	var _map_rect: Rect2 = Rect2()

	func _world_to_screen(wx: float, wz: float) -> Vector2:
		var u: float = clampf((wx + 660.0) / 1160.0, 0.0, 1.0)
		var v: float = clampf((wz + 560.0) / 1520.0, 0.0, 1.0)
		return _map_rect.position + Vector2(u * _map_rect.size.x, v * _map_rect.size.y)

	func _screen_to_world(pt: Vector2) -> Vector3:
		var u: float = clampf((pt.x - _map_rect.position.x) / maxf(_map_rect.size.x, 1.0), 0.0, 1.0)
		var v: float = clampf((pt.y - _map_rect.position.y) / maxf(_map_rect.size.y, 1.0), 0.0, 1.0)
		return Vector3(-660.0 + u * 1160.0, 0.0, -560.0 + v * 1520.0)

	func _gui_input(event: InputEvent) -> void:
		if not visible:
			return
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_RIGHT:
				if hud_owner != null:
					hud_owner.toggle_world_map(false)
			elif mb.button_index == MOUSE_BUTTON_LEFT and _map_rect.has_point(mb.position):
				# 点击已有自定义标点附近时直接取消导航，避免标点清不掉
				if GameState.has_gps_target:
					var cur_gp: Vector2 = _world_to_screen(GameState.gps_target_pos.x, GameState.gps_target_pos.z)
					if mb.position.distance_to(cur_gp) <= 16.0:
						GameState.clear_gps_target()
						AudioManager.play_sfx("ui_click", -5.0, 0.88)
						queue_redraw()
						return
				# 智能吸附附近任务/产业/喷漆行/军火店地标，直接显示地标名称！
				var snap_pos: Vector3 = _screen_to_world(mb.position)
				var snap_label: String = "自定义地图标点"
				var snap_col: Color = Color(1.0, 0.34, 0.80)
				var best_px: float = 16.0
				for m: Dictionary in MissionManager.MISSION_CATALOG:
					if GameState.completed_missions.has(String(m.get("id", ""))):
						continue
					var mpt: Vector2 = _world_to_screen(float(m["start_pos"].x), float(m["start_pos"].z))
					var md: float = mb.position.distance_to(mpt)
					if md < best_px:
						best_px = md
						snap_pos = m["start_pos"]
						snap_label = "[%s] %s" % [String(m.get("letter", "V")), String(m["title"]).split(" (")[0]]
						snap_col = m["color"]
				for prop: Dictionary in GameState.properties:
					var ppt: Vector2 = _world_to_screen(float(prop["pos"].x), float(prop["pos"].z))
					var pd: float = mb.position.distance_to(ppt)
					if pd < best_px:
						best_px = pd
						snap_pos = prop["pos"]
						snap_label = String(prop["name"]).split(" (")[0]
						snap_col = Color(1.0, 0.36, 0.80) if bool(prop["owned"]) else Color(0.24, 0.98, 0.48)
				for shop: Dictionary in GameState.shop_markers:
					var sid_s: String = String(shop["id"])
					if sid_s == "sky_elevator":
						continue
					var spt: Vector2 = _world_to_screen(float(shop["pos"].x), float(shop["pos"].z))
					var sd: float = mb.position.distance_to(spt)
					if sd < best_px:
						best_px = sd
						snap_pos = shop["pos"]
						snap_label = String(shop["name"]).split(" (")[0]
						snap_col = shop["color"]
				GameState.set_gps_target(snap_pos, snap_label, snap_col)
				AudioManager.play_sfx("phone", -5.0, 1.25)
				queue_redraw()

	func _draw() -> void:
		if not visible:
			return
		var sz: Vector2 = size
		draw_rect(Rect2(Vector2.ZERO, sz), Color(0.04, 0.03, 0.08, 0.88), true)

		var mh: float = sz.y - 120.0
		var mw: float = minf(sz.x - 140.0, mh * 0.82)
		_map_rect = Rect2((sz.x - mw) * 0.5, 68.0, mw, mh)

		# 1986 罪恶都市官方风格地图框（深青海域 + 粉红霓虹双描边）
		draw_rect(_map_rect.grow(5.0), Color(1.0, 0.34, 0.78, 0.92), false, 3.0)
		draw_rect(_map_rect, Color(0.09, 0.36, 0.48, 0.98), true)

		var draw_island := func(x0: float, z0: float, x1: float, z1: float, col: Color) -> void:
			var p0: Vector2 = _world_to_screen(x0, z0)
			var p1: Vector2 = _world_to_screen(x1, z1)
			draw_rect(Rect2(p0, p1 - p0), col, true)

		# 全部 5 块陆地 + 黄金沙滩 + 机场跑道 + 3 座跨海大桥
		draw_island.call(-600.0, -520.0, -120.0, 520.0, Color(0.28, 0.27, 0.34))
		draw_island.call(-620.0, 520.0, -118.0, 910.0, Color(0.24, 0.26, 0.32))
		draw_island.call(-55.0, -115.0, 75.0, 115.0, Color(0.32, 0.38, 0.32))
		draw_island.call(26.0, -224.0, 118.0, -132.0, Color(0.22, 0.52, 0.28))
		draw_island.call(-48.0, -364.0, 68.0, -244.0, Color(0.30, 0.30, 0.38))
		draw_island.call(150.0, -520.0, 330.0, 520.0, Color(0.30, 0.29, 0.36))
		draw_island.call(330.0, -520.0, 412.0, 520.0, Color(0.78, 0.70, 0.54))
		# 机场双跑道
		draw_island.call(-575.0, 756.0, -155.0, 788.0, Color(0.46, 0.48, 0.54))
		draw_island.call(-575.0, 838.0, -155.0, 870.0, Color(0.46, 0.48, 0.54))

		# 路网主干道
		for seg: Dictionary in GameState.road_segments:
			var a: Vector2 = seg["a"]
			var b: Vector2 = seg["b"]
			draw_line(_world_to_screen(a.x, a.y), _world_to_screen(b.x, b.y), Color(0.14, 0.14, 0.18, 0.92), 3.0)

		var f_lbl: Font = hud_owner._font_display if (hud_owner != null and hud_owner._font_display != null) else ThemeDB.fallback_font
		var f_sub: Font = ThemeDB.fallback_font
		# 11 大罪恶都市官方分区名称
		var labels: Array[Dictionary] = [
			{"t": "DOWNTOWN", "x": -360.0, "z": -330.0},
			{"t": "LITTLE HAITI", "x": -350.0, "z": -60.0},
			{"t": "LITTLE HAVANA", "x": -350.0, "z": 165.0},
			{"t": "VICEPORT", "x": -350.0, "z": 395.0},
			{"t": "ESCOBAR INT'L", "x": -360.0, "z": 715.0},
			{"t": "FORT BAXTER", "x": -520.0, "z": 605.0},
			{"t": "PRAWN ISLAND", "x": 10.0, "z": -305.0},
			{"t": "LEAF LINKS", "x": 72.0, "z": -178.0},
			{"t": "STARFISH ISLAND", "x": 10.0, "z": 0.0},
			{"t": "VICE POINT", "x": 240.0, "z": -300.0},
			{"t": "WASHINGTON BEACH", "x": 240.0, "z": 0.0},
			{"t": "OCEAN BEACH", "x": 240.0, "z": 280.0},
		]
		for lb: Dictionary in labels:
			var lp: Vector2 = _world_to_screen(float(lb["x"]), float(lb["z"]))
			draw_string(f_lbl, lp + Vector2(-46.0, 4.0), String(lb["t"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.86, 0.96, 0.86))

		# 可收购产业 $ 标记 + 任务图标
		for prop: Dictionary in GameState.properties:
			var pp: Vector2 = _world_to_screen(float(prop["pos"].x), float(prop["pos"].z))
			var pc: Color = Color(1.0, 0.36, 0.80) if bool(prop["owned"]) else Color(0.24, 0.98, 0.48)
			draw_circle(pp, 7.0, Color(0.05, 0.04, 0.08))
			draw_arc(pp, 6.5, 0.0, TAU, 16, pc, 1.8, true)
			draw_string(f_sub, pp + Vector2(-3.5, 4.0), "$", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, pc)

		for m: Dictionary in MissionManager.MISSION_CATALOG:
			if GameState.completed_missions.has(String(m.get("id", ""))):
				continue
			var mp: Vector2 = _world_to_screen(float(m["start_pos"].x), float(m["start_pos"].z))
			var mc: Color = m["color"]
			draw_circle(mp, 8.5, Color(0.05, 0.04, 0.08))
			draw_arc(mp, 8.0, 0.0, TAU, 16, mc, 2.0, true)
			draw_string(f_sub, mp + Vector2(-4.0, 4.2), String(m.get("letter", "V")), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, mc)

		# 喷漆行 (P)、军火店 (A)、安全屋 (H) 服务点图标
		for shop: Dictionary in GameState.shop_markers:
			var sid_m: String = String(shop["id"])
			if sid_m == "sky_elevator" or sid_m == "convenience_247":
				continue
			var sp_sc: Vector2 = _world_to_screen(float(shop["pos"].x), float(shop["pos"].z))
			var s_tag: String = "P" if sid_m == "pay_n_spray" else ("H" if sid_m == "safehouse" else "A")
			var s_col: Color = Color(0.18, 0.96, 0.92) if sid_m == "pay_n_spray" else (Color(1.0, 0.42, 0.82) if sid_m == "safehouse" else Color(1.0, 0.56, 0.24))
			draw_circle(sp_sc, 7.0, Color(0.05, 0.04, 0.08))
			draw_arc(sp_sc, 6.5, 0.0, TAU, 16, s_col, 1.8, true)
			draw_string(f_sub, sp_sc + Vector2(-3.8, 4.0), s_tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, s_col)

		# GPS 导航标点
		if GameState.has_gps_target:
			var gp: Vector2 = _world_to_screen(GameState.gps_target_pos.x, GameState.gps_target_pos.z)
			draw_circle(gp, 9.0, Color(0.06, 0.02, 0.06))
			draw_arc(gp, 8.5, 0.0, TAU, 20, Color(1.0, 0.34, 0.80), 2.5, true)
			draw_circle(gp, 3.2, Color.WHITE)

		# 汤米当前位置高亮箭头
		if GameState.player != null and is_instance_valid(GameState.player):
			var tp: Vector2 = _world_to_screen(GameState.player.global_position.x, GameState.player.global_position.z)
			draw_circle(tp, 8.0, Color(0.04, 0.03, 0.08))
			draw_circle(tp, 5.5, Color(0.18, 0.96, 1.0))

		# 顶部 1986 标题与底部操作说明
		var f_scr: Font = hud_owner._font_script if (hud_owner != null and hud_owner._font_script != null) else f_lbl
		draw_string(f_scr, Vector2(_map_rect.position.x, 48.0), "Vice City Map · 1986", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(1.0, 0.38, 0.80))
		draw_string(f_sub, Vector2(_map_rect.position.x, _map_rect.end.y + 30.0), "左键点击设导航/吸附地标(P喷漆 A军火 H安全屋 $产业) · 点现有标点清除 · 右键/[M]/[ESC] 关闭", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.86, 0.92, 0.98))

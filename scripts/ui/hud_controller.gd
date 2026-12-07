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

var player_info_root: Control = null
var clock_label: Label = null
var cash_label: Label = null
var hp_num_label: Label = null
var hp_icon_rect: TextureRect = null
var armor_group: HBoxContainer = null
var armor_icon_rect: TextureRect = null
var armor_num_label: Label = null
var stars_row: HBoxContainer = null
var star_fill_rects: Array[TextureRect] = []
var stars_label: Label = null
var wanted_status_label: Label = null
var cash_delta_label: Label = null
var mission_timer_row: HBoxContainer = null
var mission_timer_title_label: Label = null
var mission_timer_val_label: Label = null
var weapon_icon_rect: TextureRect = null
var weapon_icon_atlas: AtlasTexture = null
var weapon_title_label: Label = null
var weapon_ammo_label: Label = null
var weapon_slot_labels: Array[Label] = []
var weapon_card_panel: Control = null
var _vc_weapon_icons: Dictionary = {}
var world_map_overlay: Control = null
var world_map_open: bool = false
var _font_num: Font = null
var _font_script: Font = null
var _font_display: Font = null
var _font_help: Font = null
const VC_WEAPON_ICON_FILES: Dictionary = {
	"fists": "T_hud_fist_BC.png",
	"brass_knuckle": "T_hud_Brass-Knuckles_BC.png",
	"screwdriver": "T_hud_screwdriver_BC.png",
	"golf_club": "T_hud_golf_BC.png",
	"nightstick": "T_hud_baton_BC.png",
	"knife": "T_hud_knife_BC.png",
	"baseball_bat": "T_hud_bat_BC.png",
	"hammer": "T_hud_hammer_BC.png",
	"cleaver": "T_hud_cleaver_BC.png",
	"machete": "T_hud_machette_BC.png",
	"katana": "T_hud_katana_BC.png",
	"chainsaw": "T_hud_chainsaw_BC.png",
	"grenade": "T_hud_grenade_BC.png",
	"teargas": "T_hud_teargas_BC.png",
	"molotov": "T_hud_molotov_BC.png",
	"pistol": "T_hud_pistol_BC.png",
	"python": "T_hud_python_BC.png",
	"chromegun": "T_hud_chromedshotgun_BC.png",
	"shotgun": "T_hud_spaz_BC.png",
	"stubby": "T_hud_stubbs_BC.png",
	"tec9": "T_hud_tec9_BC.png",
	"uzi": "T_hud_uzi_BC.png",
	"smg": "T_hud_uzi2_BC.png",
	"mp5": "T_hud_mp5_BC.png",
	"ruger": "T_hud_rugger_BC.png",
	"carbine": "T_hud_m4_BC.png",
	"rpg": "T_hud_rpg_BC.png",
	"flamethrower": "T_hud_flame_BC.png",
	"m60": "T_hud_m60_BC.png",
	"minigun": "T_hud_minigun_BC.png",
	"sniper": "T_hud_sniper_BC.png",
	"laserscope": "T_hud_sniper2_BC.png",
	"camera": "T_hud_camera_BC.png",
}

var objective_panel: PanelContainer = null
var objective_label: Label = null
var prompt_panel: PanelContainer = null
var prompt_rich_label: RichTextLabel = null
var subtitle_label: Label = null
var vehicle_title_label: Label = null

var speedo_panel: PanelContainer = null
var speed_num_label: Label = null
var veh_name_label: Label = null
var speedo_radio_label: Label = null

var radio_panel: PanelContainer = null
var radio_panel_style: StyleBoxFlat = null
var radio_logo_shadow_rect: TextureRect = null
var radio_logo_rect: TextureRect = null
var radio_badge: Control = null
var radio_title_label: Label = null
var radio_track_label: Label = null
var radio_dots_label: Label = null

const VC_RADIO_LOGO_MAP: Dictionary = {
	"flash_fm": "res://assets/vc/hud/radio/T_hud_RFlash_BC.png",
	"fever_105": "res://assets/vc/hud/radio/T_hud_RFever_BC.png",
	"v_rock": "res://assets/vc/hud/radio/T_hud_RVRock_BC.png",
	"wave_103": "res://assets/vc/hud/radio/T_hud_RWave_BC.png",
	"emotion_983": "res://assets/vc/hud/radio/T_hud_REmotion_BC.png",
	"wildstyle": "res://assets/vc/hud/radio/T_hud_RWildstyle_BC.png",
	"radio_espantoso": "res://assets/vc/hud/radio/T_hud_REspantoso_BC.png",
	"k_chat": "res://assets/vc/hud/radio/T_hud_RKchat_BC.png",
	"vcpr": "res://assets/vc/hud/radio/T_hud_RVCPR_BC.png",
	"off": "res://assets/vc/hud/radio/T_radio_none_BC.png",
}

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
var _vehicle_title_timer: float = 0.0
var _timed_help_text: String = ""
var _timed_help_timer: float = 0.0
var _help_box_alpha: float = 0.0
var _displayed_help_bbcode: String = ""
var _banner_timer: float = 0.0
var _hitmarker_timer: float = 0.0
var _hitmarker_kill: bool = false
var _headshot_flash_timer: float = 0.0
var _wanted_flash: float = 0.0
var _wanted_blink_clock: float = 0.0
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
	var f_price: FontFile = VCAssetLoader.load_font("res://assets/vc/hud/fonts/pricedown.ttf")
	if f_price != null:
		if fallback_f != null:
			f_price.fallbacks = [fallback_f]
		_font_num = f_price
	elif ResourceLoader.exists("res://assets/fonts/DIN_Condensed_Bold.ttf"):
		var f_num := load("res://assets/fonts/DIN_Condensed_Bold.ttf") as FontFile
		if f_num != null:
			if fallback_f != null:
				f_num.fallbacks = [fallback_f]
			_font_num = f_num
	var f_rage: FontFile = VCAssetLoader.load_font("res://assets/vc/hud/fonts/rage_italic.ttf")
	if f_rage != null:
		if fallback_f != null:
			f_rage.fallbacks = [fallback_f]
		_font_script = f_rage
	elif ResourceLoader.exists("res://assets/fonts/Brush_Script.ttf"):
		var f_scr := load("res://assets/fonts/Brush_Script.ttf") as FontFile
		if f_scr != null:
			if fallback_f != null:
				f_scr.fallbacks = [fallback_f]
			_font_script = f_scr
	var f_bank: FontFile = VCAssetLoader.load_font("res://assets/vc/hud/fonts/bank_gothic.ttf")
	if f_bank != null:
		if fallback_f != null:
			f_bank.fallbacks = [fallback_f]
		_font_display = f_bank
	elif ResourceLoader.exists("res://assets/fonts/Impact.ttf"):
		var f_imp := load("res://assets/fonts/Impact.ttf") as FontFile
		if f_imp != null:
			if fallback_f != null:
				f_imp.fallbacks = [fallback_f]
			_font_display = f_imp
	var f_twcen: FontFile = VCAssetLoader.load_font("res://assets/vc/hud/fonts/twcen_bold.ttf")
	if f_twcen != null:
		if fallback_f != null:
			f_twcen.fallbacks = [fallback_f]
		_font_help = f_twcen
	else:
		_font_help = fallback_f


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
	GameState.help_message_pushed.connect(_on_help_message_pushed)
	GameState.vehicle_title_pushed.connect(_on_vehicle_title_pushed)


func _on_screen_fade_requested(duration: float, tint: Color) -> void:
	_fade_duration = maxf(0.16, duration)
	_fade_timer = _fade_duration
	_fade_tint = tint
	if screen_fade_rect != null:
		screen_fade_rect.color = tint
		screen_fade_rect.visible = true


func _process(delta: float) -> void:
	if GameState.frontend_active or GameState.pause_menu_open:
		visible = false
		_esc_was_down = Input.is_key_pressed(KEY_ESCAPE)
		return
	if not visible:
		visible = true
	var real_dt: float = delta / maxf(Engine.time_scale, 0.05)
	if Input.is_action_just_pressed("mission_menu"):
		if world_map_open:
			toggle_world_map(false)
		_toggle_phone()
	elif Input.is_action_just_pressed("map_toggle"):
		var fe_map: Node = get_node_or_null("/root/FrontendMenu")
		if fe_map != null and fe_map.has_method("open_pause_menu"):
			if GameState.phone_open:
				_toggle_phone()
			fe_map.call("open_pause_menu", "map")
		else:
			toggle_world_map(not world_map_open)
	var esc_down: bool = Input.is_key_pressed(KEY_ESCAPE)
	if esc_down and not _esc_was_down:
		if world_map_open:
			toggle_world_map(false)
		elif GameState.phone_open:
			_toggle_phone()
		elif GameState.weapon_wheel_open:
			GameState.weapon_wheel_open = false
		else:
			var fe_esc: Node = get_node_or_null("/root/FrontendMenu")
			if fe_esc != null and fe_esc.has_method("open_pause_menu"):
				fe_esc.call("open_pause_menu", "resume")
	_esc_was_down = esc_down

	if _fade_timer > 0.0 and screen_fade_rect != null:
		_fade_timer = maxf(0.0, _fade_timer - real_dt)
		var f_ratio: float = _fade_timer / maxf(0.16, _fade_duration)
		# 先快速暗场再柔滑亮起，还原经典电梯/安全屋转场质感
		var alpha_f: float = sin(clampf(f_ratio, 0.0, 1.0) * PI)
		screen_fade_rect.color = Color(_fade_tint.r, _fade_tint.g, _fade_tint.b, _fade_tint.a * alpha_f)
		screen_fade_rect.visible = _fade_timer > 0.0

	_wanted_flash += real_dt * 7.5
	_wanted_blink_clock += real_dt
	_radio_eq_time += real_dt * 9.2
	if _headshot_flash_timer > 0.0:
		_headshot_flash_timer = maxf(0.0, _headshot_flash_timer - real_dt)

	_update_help_overlay()
	_update_status_bars()
	_update_top_right(real_dt)
	_update_prompts_and_objective(real_dt)
	_update_speedo_and_toasts(real_dt)
	_update_stunt_letterbox(real_dt)
	if GameState.phone_open:
		_update_phone_live_labels()

	var show_reticle: bool = false
	if GameState.player != null and is_instance_valid(GameState.player) and GameState.player.has_method("is_reticle_visible"):
		show_reticle = bool(GameState.player.call("is_reticle_visible"))
	var prev_reticle_alpha: float = _reticle_alpha
	_reticle_alpha = move_toward(_reticle_alpha, 1.0 if show_reticle else 0.0, real_dt * 9.5)
	if crosshair_node != null and (_reticle_alpha > 0.005 or prev_reticle_alpha > 0.005 or _hitmarker_timer > 0.0 or _headshot_flash_timer > 0.0):
		crosshair_node.queue_redraw()
	if wheel_node != null:
		wheel_node.visible = GameState.weapon_wheel_open
		if GameState.weapon_wheel_open:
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
	if open_state:
		var fe: Node = get_node_or_null("/root/FrontendMenu")
		if fe != null and fe.has_method("open_pause_menu"):
			if GameState.phone_open:
				_toggle_phone()
			fe.call("open_pause_menu", "map")
			return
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

	# 2. 左下角 1:1 原版《罪恶都市 (1986)》圆形雷达（纯净无多余底栏遮挡）
	var radar_container := Control.new()
	radar_container.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	radar_container.position = Vector2(44.0, -244.0)
	radar_container.size = Vector2(214.0, 214.0)
	add_child(radar_container)

	protag_badge_label = Label.new()
	protag_badge_label.visible = false
	radar_container.add_child(protag_badge_label)

	radar = MinimapRadar.new()
	radar.position = Vector2.ZERO
	radar.size = Vector2(214.0, 214.0)
	radar_container.add_child(radar)

	focus_bar = ColorRect.new()
	focus_bar.visible = false
	radar_container.add_child(focus_bar)

	car_hp_bar = ColorRect.new()
	car_hp_bar.visible = false
	radar_container.add_child(car_hp_bar)

	gps_dist_label = Label.new()
	gps_dist_label.visible = false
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

	# 3. 右上角经典玩家信息与时间区（天蓝 24h 时钟 / 8 位绿钞 / 银灰护甲+粉红心形血量 / 6 枚右起通缉星 / 蓝粉透明窗武器框）
	player_info_root = Control.new()
	player_info_root.anchor_left = 1.0
	player_info_root.anchor_right = 1.0
	player_info_root.anchor_top = 0.0
	player_info_root.anchor_bottom = 0.0
	player_info_root.offset_left = -382.0
	player_info_root.offset_top = 35.0
	player_info_root.offset_right = -20.5
	player_info_root.offset_bottom = 229.0
	player_info_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(player_info_root)

	clock_label = Label.new()
	clock_label.position = Vector2(2.0, -4.0)
	clock_label.size = Vector2(214.0, 34.0)
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	clock_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_vc_hud_number(clock_label, Color(0.380, 0.757, 0.969, 1.0), 30)
	clock_label.text = "22:00"
	player_info_root.add_child(clock_label)

	cash_label = Label.new()
	cash_label.position = Vector2(-44.0, 27.0)
	cash_label.size = Vector2(260.0, 34.0)
	cash_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cash_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_vc_hud_number(cash_label, Color(0.0, 0.808, 0.518, 1.0), 30)
	cash_label.text = "$00000000"
	player_info_root.add_child(cash_label)

	var vitals_row := HBoxContainer.new()
	vitals_row.position = Vector2(-45.0, 59.0)
	vitals_row.size = Vector2(260.0, 34.0)
	vitals_row.alignment = BoxContainer.ALIGNMENT_END
	vitals_row.add_theme_constant_override("separation", 10)
	vitals_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	player_info_root.add_child(vitals_row)

	var armor_col := Color(0.714, 0.714, 0.714, 1.0)
	armor_group = HBoxContainer.new()
	armor_group.alignment = BoxContainer.ALIGNMENT_END
	armor_group.add_theme_constant_override("separation", 4)
	vitals_row.add_child(armor_group)

	var shield_tex: Texture2D = VCAssetLoader.load_texture("res://assets/vc/hud/icons/T_hud_ShieldIcon_BC.png")
	var armor_icon_box := Control.new()
	armor_icon_box.custom_minimum_size = Vector2(28.0, 28.0)
	armor_icon_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if shield_tex != null:
		var armor_sh := TextureRect.new()
		armor_sh.position = Vector2(2.0, 1.0)
		armor_sh.size = Vector2(28.0, 28.0)
		armor_sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		armor_sh.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		armor_sh.texture = shield_tex
		armor_sh.modulate = Color(0.0, 0.0, 0.0, 1.0)
		armor_icon_box.add_child(armor_sh)
	armor_icon_rect = TextureRect.new()
	armor_icon_rect.position = Vector2.ZERO
	armor_icon_rect.size = Vector2(28.0, 28.0)
	armor_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	armor_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	armor_icon_rect.texture = shield_tex
	armor_icon_rect.modulate = armor_col
	armor_icon_box.add_child(armor_icon_rect)
	armor_group.add_child(armor_icon_box)

	armor_num_label = Label.new()
	armor_num_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_vc_hud_number(armor_num_label, armor_col, 30)
	armor_num_label.text = "000"
	armor_group.add_child(armor_num_label)
	armor_group.visible = false

	var hp_col := Color(1.0, 0.584, 0.878, 1.0)
	var hp_group := HBoxContainer.new()
	hp_group.alignment = BoxContainer.ALIGNMENT_END
	hp_group.add_theme_constant_override("separation", 7)
	vitals_row.add_child(hp_group)

	var heart_tex: Texture2D = VCAssetLoader.load_texture("res://assets/vc/hud/icons/T_hud_HeartIcon_BC.png")
	var hp_icon_box := Control.new()
	hp_icon_box.custom_minimum_size = Vector2(29.0, 29.0)
	hp_icon_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if heart_tex != null:
		var hp_sh := TextureRect.new()
		hp_sh.position = Vector2(2.0, 1.0)
		hp_sh.size = Vector2(29.0, 29.0)
		hp_sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hp_sh.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hp_sh.texture = heart_tex
		hp_sh.modulate = Color(0.0, 0.0, 0.0, 1.0)
		hp_icon_box.add_child(hp_sh)
	hp_icon_rect = TextureRect.new()
	hp_icon_rect.position = Vector2.ZERO
	hp_icon_rect.size = Vector2(29.0, 29.0)
	hp_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hp_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hp_icon_rect.texture = heart_tex
	hp_icon_rect.modulate = hp_col
	hp_icon_box.add_child(hp_icon_rect)
	hp_group.add_child(hp_icon_box)

	hp_num_label = Label.new()
	hp_num_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_vc_hud_number(hp_num_label, hp_col, 30)
	hp_num_label.text = "100"
	hp_group.add_child(hp_num_label)

	# 6 枚通缉星（底边与右侧武器框底边齐平，由右向左依次点亮第 1~6 星）
	stars_row = HBoxContainer.new()
	stars_row.position = Vector2(42.0, 96.5)
	stars_row.size = Vector2(174.0, 29.5)
	stars_row.alignment = BoxContainer.ALIGNMENT_END
	stars_row.add_theme_constant_override("separation", 0)
	stars_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	player_info_root.add_child(stars_row)

	var star_out_tex: Texture2D = VCAssetLoader.load_texture("res://assets/vc/hud/icons/T_hud_StarIcon_Outline_BC.png")
	var star_fallback_tex: Texture2D = VCAssetLoader.load_texture("res://assets/vc/hud/icons/T_hud_StarIcon_BC.png")
	var star_tex: Texture2D = star_out_tex if star_out_tex != null else star_fallback_tex
	star_fill_rects.clear()
	for _si: int in range(6):
		var s_box := Control.new()
		s_box.custom_minimum_size = Vector2(29.0, 29.5)
		s_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sf := TextureRect.new()
		sf.set_anchors_preset(Control.PRESET_FULL_RECT)
		sf.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sf.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sf.texture = star_tex
		sf.modulate = Color(0.129, 0.349, 0.506, 1.0)
		s_box.add_child(sf)
		stars_row.add_child(s_box)
		star_fill_rects.append(sf)

	stars_label = Label.new()
	stars_label.visible = false
	player_info_root.add_child(stars_label)

	# 右侧蓝粉圆角透明窗武器框（顶边与时钟顶边齐平，底边与通缉星底边齐平）
	weapon_card_panel = Control.new()
	weapon_card_panel.position = Vector2(226.5, 3.5)
	weapon_card_panel.size = Vector2(121.0, 121.0)
	weapon_card_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	player_info_root.add_child(weapon_card_panel)

	var frame_rect := TextureRect.new()
	frame_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame_rect.stretch_mode = TextureRect.STRETCH_SCALE
	frame_rect.texture = VCAssetLoader.load_texture("res://assets/vc/hud/icons/T_FRAME_BC.png")
	weapon_card_panel.add_child(frame_rect)

	weapon_icon_rect = TextureRect.new()
	weapon_icon_rect.position = Vector2(4.0, 1.5)
	weapon_icon_rect.size = Vector2(113.0, 96.0)
	weapon_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	weapon_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	weapon_icon_rect.texture = VCAssetLoader.load_texture("res://assets/vc/hud/weapons/T_hud_fist_BC.png")
	weapon_card_panel.add_child(weapon_icon_rect)

	weapon_title_label = Label.new()
	weapon_title_label.visible = false
	weapon_card_panel.add_child(weapon_title_label)

	weapon_ammo_label = Label.new()
	weapon_ammo_label.position = Vector2(5.0, 88.5)
	weapon_ammo_label.size = Vector2(111.0, 26.5)
	weapon_ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	weapon_ammo_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if ThemeDB.fallback_font != null:
		weapon_ammo_label.add_theme_font_override("font", ThemeDB.fallback_font)
	weapon_ammo_label.add_theme_font_size_override("font_size", 15)
	weapon_ammo_label.add_theme_color_override("font_color", Color(0.0, 0.0, 0.0, 1.0))
	weapon_card_panel.add_child(weapon_ammo_label)
	weapon_slot_labels.clear()

	wanted_status_label = Label.new()
	wanted_status_label.visible = false
	player_info_root.add_child(wanted_status_label)

	cash_delta_label = Label.new()
	cash_delta_label.position = Vector2(0.0, 130.0)
	cash_delta_label.size = Vector2(214.0, 26.0)
	cash_delta_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if _font_num != null:
		cash_delta_label.add_theme_font_override("font", _font_num)
	cash_delta_label.add_theme_font_size_override("font_size", 22)
	cash_delta_label.add_theme_constant_override("outline_size", 5)
	cash_delta_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	cash_delta_label.visible = false
	player_info_root.add_child(cash_delta_label)

	# 右侧限时任务/暴走/副业倒计时条（位于玩家信息框下方，对齐经典 TIME 00:00 计时样式）
	mission_timer_row = HBoxContainer.new()
	mission_timer_row.position = Vector2(72.0, 138.0)
	mission_timer_row.size = Vector2(278.0, 34.0)
	mission_timer_row.alignment = BoxContainer.ALIGNMENT_END
	mission_timer_row.add_theme_constant_override("separation", 12)
	mission_timer_row.visible = false
	player_info_root.add_child(mission_timer_row)

	mission_timer_title_label = Label.new()
	mission_timer_title_label.text = "TIME"
	_style_vc_hud_number(mission_timer_title_label, Color(0.380, 0.757, 0.969, 1.0), 26)
	mission_timer_row.add_child(mission_timer_title_label)

	mission_timer_val_label = Label.new()
	mission_timer_val_label.text = "00:00"
	_style_vc_hud_number(mission_timer_val_label, Color(0.380, 0.757, 0.969, 1.0), 28)
	mission_timer_row.add_child(mission_timer_val_label)

	# 4. Top-center active mission objective bar, top-left translucent help box, and bottom-center borderless subtitle.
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

	prompt_panel = PanelContainer.new()
	var help_box_sb := StyleBoxFlat.new()
	help_box_sb.bg_color = Color(0.0, 0.0, 0.0, 0.72)
	help_box_sb.set_border_width_all(0)
	help_box_sb.set_corner_radius_all(0)
	help_box_sb.shadow_size = 0
	help_box_sb.content_margin_left = 16
	help_box_sb.content_margin_right = 16
	help_box_sb.content_margin_top = 12
	help_box_sb.content_margin_bottom = 12
	prompt_panel.add_theme_stylebox_override("panel", help_box_sb)
	prompt_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	prompt_panel.position = Vector2(34.0, 28.0)
	prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_panel.visible = false
	add_child(prompt_panel)

	prompt_rich_label = RichTextLabel.new()
	prompt_rich_label.bbcode_enabled = true
	prompt_rich_label.fit_content = true
	prompt_rich_label.scroll_active = false
	prompt_rich_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt_rich_label.custom_minimum_size = Vector2(348.0, 0.0)
	prompt_rich_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _font_help != null:
		prompt_rich_label.add_theme_font_override("normal_font", _font_help)
		prompt_rich_label.add_theme_font_override("bold_font", _font_help)
	prompt_rich_label.add_theme_font_size_override("normal_font_size", 18)
	prompt_rich_label.add_theme_color_override("default_color", Color(0.906, 0.906, 0.906, 1.0))
	prompt_rich_label.add_theme_constant_override("outline_size", 0)
	prompt_rich_label.add_theme_constant_override("line_separation", 3)
	prompt_panel.add_child(prompt_rich_label)

	subtitle_label = Label.new()
	subtitle_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	subtitle_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	subtitle_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	subtitle_label.offset_left = -460.0
	subtitle_label.offset_right = 460.0
	subtitle_label.offset_top = -70.0
	subtitle_label.offset_bottom = -26.0
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _font_help != null:
		subtitle_label.add_theme_font_override("font", _font_help)
	subtitle_label.add_theme_font_size_override("font_size", 19)
	subtitle_label.add_theme_color_override("font_color", Color(0.96, 0.96, 0.96, 1.0))
	subtitle_label.add_theme_constant_override("outline_size", 4)
	subtitle_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.96))
	subtitle_label.visible = false
	add_child(subtitle_label)

	# 4b. 顶部居中 1986 原版无框车载电台台标与金黄调频字样
	radio_panel = PanelContainer.new()
	radio_panel_style = StyleBoxFlat.new()
	radio_panel_style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	radio_panel_style.border_color = Color(0.0, 0.0, 0.0, 0.0)
	radio_panel.add_theme_stylebox_override("panel", radio_panel_style)
	radio_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	radio_panel.position = Vector2(-180.0, 26.0)
	radio_panel.custom_minimum_size = Vector2(360.0, 126.0)
	radio_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	radio_panel.visible = false
	add_child(radio_panel)

	var r_vbox := VBoxContainer.new()
	r_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	r_vbox.add_theme_constant_override("separation", 4)
	r_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	radio_panel.add_child(r_vbox)

	var logo_wrap := Control.new()
	logo_wrap.custom_minimum_size = Vector2(98.0, 98.0)
	logo_wrap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	logo_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r_vbox.add_child(logo_wrap)

	radio_logo_shadow_rect = TextureRect.new()
	radio_logo_shadow_rect.position = Vector2(3.0, 3.0)
	radio_logo_shadow_rect.size = Vector2(94.0, 94.0)
	radio_logo_shadow_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	radio_logo_shadow_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	radio_logo_shadow_rect.modulate = Color(0.0, 0.0, 0.0, 0.78)
	radio_logo_shadow_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo_wrap.add_child(radio_logo_shadow_rect)

	radio_logo_rect = TextureRect.new()
	radio_logo_rect.position = Vector2.ZERO
	radio_logo_rect.size = Vector2(94.0, 94.0)
	radio_logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	radio_logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	radio_logo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo_wrap.add_child(radio_logo_rect)

	radio_title_label = Label.new()
	radio_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _font_display != null:
		radio_title_label.add_theme_font_override("font", _font_display)
	radio_title_label.add_theme_font_size_override("font_size", 22)
	radio_title_label.add_theme_color_override("font_color", Color(0.94, 0.72, 0.24))
	radio_title_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.96))
	radio_title_label.add_theme_constant_override("outline_size", 6)
	r_vbox.add_child(radio_title_label)

	radio_dots_label = Label.new()
	radio_dots_label.visible = false
	r_vbox.add_child(radio_dots_label)

	radio_track_label = Label.new()
	radio_track_label.visible = false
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
	district_title_label.add_theme_font_size_override("font_size", 46)
	district_title_label.add_theme_color_override("font_color", Color(0.98, 0.54, 0.85))
	district_title_label.add_theme_constant_override("outline_size", 8)
	district_title_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	district_box.add_child(district_title_label)
	district_sub_label = Label.new()
	district_sub_label.visible = false
	district_box.add_child(district_sub_label)

	vehicle_title_label = Label.new()
	vehicle_title_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	vehicle_title_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	vehicle_title_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	vehicle_title_label.offset_left = -460.0
	vehicle_title_label.offset_right = -24.0
	vehicle_title_label.offset_top = -278.0
	vehicle_title_label.offset_bottom = -212.0
	vehicle_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vehicle_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _font_script != null:
		vehicle_title_label.add_theme_font_override("font", _font_script)
	vehicle_title_label.add_theme_font_size_override("font_size", 44)
	vehicle_title_label.add_theme_color_override("font_color", Color(0.42, 0.90, 0.52, 1.0))
	vehicle_title_label.add_theme_constant_override("outline_size", 8)
	vehicle_title_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	vehicle_title_label.visible = false
	add_child(vehicle_title_label)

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
		["🏨 海景酒店安全屋", Vector3(240.0, 4.4, 1272.0), Vector3(266.0, 0.35, 215.0)],
		["🏛 海星岛维尔切蒂庄园", Vector3(-378.0, 10.4, 540.0), Vector3(10.0, 0.35, -10.0)],
		["🍸 马里布夜总会", Vector3(492.0, 4.8, 82.0), Vector3(190.0, 0.35, -195.0)],
		["🛍 北角大型购物中心", Vector3(445.0, 4.8, -1085.0), Vector3(232.0, 0.35, -312.0)],
		["✈ 埃斯科巴国际机场", Vector3(-1355.0, 5.5, 1294.0), Vector3(-240.0, 0.35, 715.0)],
		["★ 巴克斯特基地 (阿帕奇)", Vector3(-1520.0, 5.5, 440.0), Vector3(-465.0, 0.35, 625.0)],
		["⛳ 绿叶高尔夫俱乐部", Vector3(16.7, 4.8, -199.0), Vector3(72.0, 0.35, -172.0)],
		["🎬 虾岛电影制片厂", Vector3(-48.9, 4.8, -950.7), Vector3(12.0, 0.35, -268.0)]
	]
	for lm: Array in landmarks:
		var tb_lm := Button.new()
		tb_lm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb_lm.text = String(lm[0])
		var real_p: Vector3 = lm[1]
		var proc_p: Vector3 = lm[2]
		var lm_name: String = String(lm[0])
		tb_lm.pressed.connect(func() -> void:
			_teleport_tommy_to(real_p if GameState.use_real_vc_world else proc_p, lm_name)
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
		pl_t.teleport_to_world_pos(pos)
		if GameState.is_partner_active() and GameState.partner_actor != null and is_instance_valid(GameState.partner_actor):
			GameState.partner_actor.global_position = pl_t.global_position + Vector3(1.8, 0.15, 0.0)
			GameState.partner_actor.velocity = Vector3.ZERO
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
		var cr: Dictionary = GameState.get_criminal_rating()
		var cs_p: Dictionary = GameState.get_completion_stats()
		empire_summary_label.text = "帝国产业 %d/%d · 待领 $%s · 评级：%s (%d)\n100%% 进度：%.1f%%（主线 %d/16 · 暴走 %d/8 · 副业 %d/5 · 包裹 %d/20）" % [
			owned_n, GameState.properties.size(), _format_thousands(total_pending),
			String(cr["title"]), int(cr["score"]),
			float(cs_p["percent"]), int(cs_p["missions"]), int(cs_p["rampages"]), int(cs_p["side_jobs"]), int(cs_p["packages"])
		]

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


func _style_vc_hud_number(lbl: Label, fill_col: Color, font_sz: int = 30) -> void:
	if _font_num != null:
		lbl.add_theme_font_override("font", _font_num)
	lbl.add_theme_font_size_override("font_size", font_sz)
	lbl.add_theme_color_override("font_color", fill_col)
	lbl.add_theme_constant_override("outline_size", 5)
	lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	lbl.add_theme_constant_override("shadow_offset_x", 2)
	lbl.add_theme_constant_override("shadow_offset_y", 0)
	lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 1.0))
	lbl.add_theme_constant_override("shadow_outline_size", 4)


func _update_top_right(delta: float) -> void:
	var ui_blocked: bool = GameState.is_ui_blocking_input()
	if player_info_root != null:
		player_info_root.visible = not ui_blocked
	if district_box != null and ui_blocked:
		district_box.visible = false
	if ui_blocked:
		return

	# 1. 天蓝 24 小时游戏时钟
	clock_label.text = GameState.format_clock_text()

	# 2. 8 位补零美钞计数
	cash_label.text = "$%08d" % maxi(0, GameState.cash)
	if _cash_delta_timer > 0.0:
		_cash_delta_timer -= delta
		if _cash_delta_timer <= 0.0:
			cash_delta_label.visible = false

	# 3. 6 枚通缉星（右起第 1~6 星；常亮天蓝，脱离视野消星时按 0.10s/0.20s 周期明暗闪烁）
	var stars: int = clampi(GameState.wanted_level, 0, 6)
	var off_col := Color(0.129, 0.349, 0.506, 1.0)
	var on_col := Color(0.380, 0.757, 0.969, 1.0)
	if stars > 0 and GameState.wanted_flashing:
		var blink_on: bool = fmod(_wanted_blink_clock, 0.30) < 0.10
		on_col = Color(0.341, 0.678, 0.878, 1.0) if blink_on else off_col
	var n_slots: int = star_fill_rects.size()
	for i: int in range(n_slots):
		var star_rank: int = n_slots - i
		var is_lit: bool = (star_rank <= stars)
		star_fill_rects[i].modulate = on_col if is_lit else off_col
	if wanted_status_label != null:
		wanted_status_label.visible = false

	# 4. 限时任务 / 街头暴走 / 载具副业倒计时显示
	if mission_timer_row != null:
		if GameState.active_mission_timer >= 0.0:
			mission_timer_row.visible = true
			var rem_sec: int = maxi(0, int(ceilf(GameState.active_mission_timer)))
			mission_timer_val_label.text = "%02d:%02d" % [rem_sec / 60, rem_sec % 60]
			var urgent: bool = (rem_sec <= 10 and fmod(_wanted_blink_clock, 0.50) < 0.25)
			var t_col: Color = Color(1.0, 0.42, 0.74, 1.0) if urgent else Color(0.380, 0.757, 0.969, 1.0)
			mission_timer_title_label.add_theme_color_override("font_color", t_col)
			mission_timer_val_label.add_theme_color_override("font_color", t_col)
		else:
			mission_timer_row.visible = false

	# 5. 粉红心形血量 + 银灰护盾防弹衣 + 33 款经典武器图标盒
	if GameState.player != null and is_instance_valid(GameState.player):
		var pl: PlayerController = GameState.player as PlayerController
		hp_num_label.text = "%03d" % maxi(0, int(roundf(pl.hp)))
		var arm_i: int = maxi(0, int(roundf(pl.armor)))
		if armor_group != null:
			armor_group.visible = arm_i > 0
		armor_num_label.text = "%03d" % arm_i

		var wcfg: Dictionary = WeaponSystem.WEAPONS[pl.weapon_index]
		var wid: String = String(wcfg.get("id", "fists"))
		var icon_file: String = String(VC_WEAPON_ICON_FILES.get(wid, "T_hud_fist_BC.png"))
		var w_tex: Texture2D = VCAssetLoader.load_texture("res://assets/vc/hud/weapons/" + icon_file)
		if w_tex != null and weapon_icon_rect != null:
			weapon_icon_rect.texture = w_tex
		var w_cat: String = String(wcfg.get("category", ""))
		if w_cat == "melee" or wid == "fists":
			weapon_ammo_label.text = ""
		elif w_cat == "utility":
			weapon_ammo_label.text = ""
		elif pl.is_reloading:
			weapon_ammo_label.text = "RELOAD"
		else:
			weapon_ammo_label.text = "%d-%d" % [pl.clip_ammo[pl.weapon_index], pl.reserve_ammo[pl.weapon_index]]


func _format_help_bbcode(raw_text: String) -> String:
	if raw_text.contains("[color="):
		return raw_text
	var out: String = raw_text
	for token: String in ["[B]", "[F]", "[E]", "[Space]", "[空格 Space]", "[空格]"]:
		if out.contains(token):
			out = out.replace(token, "[color=#dbffdb]%s[/color]" % token)
	return out


func _extract_vehicle_script_title(raw_name: String) -> String:
	var cut_idx: int = -1
	for i: int in range(raw_name.length()):
		if raw_name.unicode_at(i) >= 0x2E80:
			cut_idx = i
			break
	if cut_idx > 0:
		var latin_part: String = raw_name.left(cut_idx).strip_edges()
		if latin_part != "":
			return latin_part
	return raw_name.strip_edges()


func _on_help_message_pushed(bbcode_text: String, duration: float) -> void:
	_timed_help_text = bbcode_text
	_timed_help_timer = maxf(0.0, duration) if bbcode_text != "" else 0.0


func _on_vehicle_title_pushed(vehicle_name: String) -> void:
	if vehicle_title_label == null:
		return
	var title_str: String = _extract_vehicle_script_title(vehicle_name)
	if title_str == "":
		return
	vehicle_title_label.text = title_str
	vehicle_title_label.visible = true
	vehicle_title_label.modulate.a = 1.0
	_vehicle_title_timer = 3.2


func _update_prompts_and_objective(real_dt: float = 0.016) -> void:
	if GameState.active_mission_objective != "" and not GameState.is_ui_blocking_input():
		objective_panel.visible = true
		if GameState.active_mission_title != "":
			objective_label.text = "【%s】%s" % [GameState.active_mission_title, GameState.active_mission_objective]
		else:
			objective_label.text = GameState.active_mission_objective
	else:
		objective_panel.visible = false

	if _timed_help_timer > 0.0:
		_timed_help_timer = maxf(0.0, _timed_help_timer - real_dt)
		if _timed_help_timer <= 0.0:
			_timed_help_text = ""

	if GameState.player == null or not is_instance_valid(GameState.player) or GameState.is_ui_blocking_input():
		prompt_panel.visible = false
		_help_box_alpha = 0.0
		if subtitle_label != null:
			subtitle_label.visible = false
		return

	var pl: PlayerController = GameState.player as PlayerController
	if pl.current_vehicle == null and _timed_help_text.contains("任务。"):
		_timed_help_text = ""
		_timed_help_timer = 0.0

	# Contextual top-left help box for pickup zones and timed event notices; bottom-center subtitle for runtime status.
	var help_txt: String = ""
	var sub_txt: String = ""
	var sub_col := Color(0.96, 0.96, 0.96, 1.0)

	var b_act: Dictionary = pl.get_primary_b_interaction()
	if not b_act.is_empty() and String(b_act.get("text", "")) != "":
		help_txt = _format_help_bbcode(String(b_act.get("text", "")))
	elif pl.current_vehicle == null and not pl.is_on_floor() and not pl.is_parachuting and not pl.is_swimming and pl.global_position.y > 12.0 and pl.velocity.y < -3.0:
		help_txt = "按 [color=#dbffdb][空格][/color] 展开滑翔伞。"
	elif _timed_help_timer > 0.0 and _timed_help_text != "":
		help_txt = _format_help_bbcode(_timed_help_text)

	if pl.current_vehicle != null and is_instance_valid(pl.current_vehicle) and pl.current_vehicle.is_on_fire:
		sub_txt = "载具引擎起火即将爆炸，快离开载具！"
		sub_col = Color(1.0, 0.42, 0.36, 1.0)
	elif GameState.mission_manager != null and GameState.mission_manager.has_method("get_side_job_hud_hint"):
		var sj_hint: String = String(GameState.mission_manager.call("get_side_job_hud_hint"))
		if sj_hint != "":
			sub_txt = sj_hint

	if prompt_panel != null and prompt_rich_label != null:
		var top_y: float = 28.0
		if help_panel != null and help_panel.visible:
			top_y = help_panel.position.y + help_panel.size.y + 12.0
		prompt_panel.position = Vector2(34.0, top_y)
		if help_txt != "":
			if _displayed_help_bbcode != help_txt:
				_displayed_help_bbcode = help_txt
				prompt_rich_label.text = help_txt
			_help_box_alpha = move_toward(_help_box_alpha, 1.0, real_dt * 8.0)
		else:
			_help_box_alpha = move_toward(_help_box_alpha, 0.0, real_dt * 6.0)
		prompt_panel.visible = _help_box_alpha > 0.01
		prompt_panel.modulate.a = _help_box_alpha

	if subtitle_label != null:
		subtitle_label.visible = (sub_txt != "")
		if subtitle_label.visible:
			subtitle_label.text = sub_txt
			subtitle_label.add_theme_color_override("font_color", sub_col)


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
			speedo_panel.visible = not GameState.use_real_vc_world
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
				speedo_radio_label.text = "%s %s · %s [R切台]" % [eq_s, String(r_info["freq"]), String(r_info["name"])]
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

	if _vehicle_title_timer > 0.0 and vehicle_title_label != null:
		if GameState.player != null and is_instance_valid(GameState.player) and (GameState.player as PlayerController).current_vehicle == null:
			_vehicle_title_timer = minf(_vehicle_title_timer, 0.22)
		_vehicle_title_timer -= delta
		vehicle_title_label.modulate.a = clampf(_vehicle_title_timer, 0.0, 1.0)
		if _vehicle_title_timer <= 0.0:
			vehicle_title_label.visible = false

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


func _on_radio_changed(_station_idx: int, station_info: Dictionary) -> void:
	if radio_panel == null:
		return
	var in_veh: bool = false
	if GameState.player != null and is_instance_valid(GameState.player):
		in_veh = (GameState.player.get("current_vehicle") != null)
	if not in_veh:
		return
	var sid: String = String(station_info.get("id", "off"))
	if radio_logo_rect != null:
		var logo_p: String = String(VC_RADIO_LOGO_MAP.get(sid, "res://assets/vc/hud/radio/T_radio_none_BC.png"))
		var ltex: Texture2D = VCAssetLoader.load_texture(logo_p)
		radio_logo_rect.texture = ltex
		radio_logo_rect.visible = (ltex != null)
		if radio_logo_shadow_rect != null:
			radio_logo_shadow_rect.texture = ltex
			radio_logo_shadow_rect.visible = (ltex != null)
	var raw_nm: String = String(station_info.get("name", "RADIO OFF")).split("·")[0].strip_edges()
	radio_title_label.text = "RADIO OFF" if sid == "off" else raw_nm
	radio_title_label.add_theme_color_override("font_color", Color(0.62, 0.66, 0.72) if sid == "off" else Color(0.94, 0.72, 0.24))
	radio_panel.visible = true
	radio_panel.modulate.a = 1.0
	_radio_popup_timer = 2.8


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

		if GameState.focus_active or GameState.adrenaline_timer > 0.0:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.78, 0.96, 0.08), true)
			draw_rect(Rect2(Vector2(6.0, 6.0), size - Vector2(12.0, 12.0)), Color(1.0, 0.38, 0.80, 0.42), false, 3.0)

		var pl_sc: PlayerController = GameState.player as PlayerController
		if pl_sc != null and pl_sc.is_sniper_scoped:
			# 1986 罪恶都市狙击镜全屏瞄具遮罩（圆形镜筒 + 密位十字线 + PSG-1 激光瞄准点）
			var r_scope: float = minf(size.x, size.y) * 0.40
			draw_rect(Rect2(0.0, 0.0, size.x, maxf(0.0, c.y - r_scope)), Color(0.0, 0.0, 0.0, 0.94), true)
			draw_rect(Rect2(0.0, c.y + r_scope, size.x, maxf(0.0, size.y - (c.y + r_scope))), Color(0.0, 0.0, 0.0, 0.94), true)
			draw_rect(Rect2(0.0, c.y - r_scope, maxf(0.0, c.x - r_scope), r_scope * 2.0), Color(0.0, 0.0, 0.0, 0.94), true)
			draw_rect(Rect2(c.x + r_scope, c.y - r_scope, maxf(0.0, size.x - (c.x + r_scope)), r_scope * 2.0), Color(0.0, 0.0, 0.0, 0.94), true)
			draw_arc(c, r_scope + 42.0, 0.0, TAU, 64, Color(0.0, 0.0, 0.0, 0.96), 86.0, true)
			draw_arc(c, r_scope, 0.0, TAU, 64, Color(0.16, 0.92, 0.42, 0.75), 2.5, true)
			var is_laser: bool = String(WeaponSystem.WEAPONS[pl_sc.weapon_index]["id"]) == "laserscope"
			var sc_col: Color = Color(0.18, 1.0, 0.44, 0.85) if is_laser else Color(0.06, 0.06, 0.08, 0.92)
			draw_line(Vector2(c.x - r_scope, c.y), Vector2(c.x + r_scope, c.y), sc_col, 1.6)
			draw_line(Vector2(c.x, c.y - r_scope), Vector2(c.x, c.y + r_scope), sc_col, 1.6)
			for t_i: int in [-3, -2, -1, 1, 2, 3]:
				var off_m: float = float(t_i) * (r_scope * 0.22)
				draw_line(Vector2(c.x + off_m, c.y - 6.0), Vector2(c.x + off_m, c.y + 6.0), sc_col, 1.4)
				draw_line(Vector2(c.x - 6.0, c.y + off_m), Vector2(c.x + 6.0, c.y + off_m), sc_col, 1.4)
			if is_laser:
				draw_circle(c, 3.2, Color(0.14, 1.0, 0.36, 0.95))
			var sc_font: Font = ThemeDB.fallback_font
			if sc_font != null:
				var zoom_x: float = clampf(54.0 / maxf(pl_sc.sniper_zoom_fov, 10.0), 1.0, 5.0)
				draw_string(sc_font, c + Vector2(-78.0, r_scope - 24.0), "ZOOM %.1fx  [滚轮调倍]" % zoom_x, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.24, 1.0, 0.52, 0.92))
			return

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
		if not GameState.weapon_wheel_open:
			return

		var c: Vector2 = size * 0.5
		var font: Font = ThemeDB.fallback_font
		if font == null:
			return

		draw_circle(c, 212.0, Color(0.05, 0.03, 0.10, 0.88))
		draw_arc(c, 212.0, 0.0, TAU, 56, Color(1.0, 0.36, 0.80, 0.92), 3.0, true)
		draw_circle(c, 64.0, Color(0.08, 0.06, 0.16, 0.96))
		draw_arc(c, 64.0, 0.0, TAU, 36, Color(0.18, 0.94, 0.92, 0.88), 2.0, true)

		var cur_wcfg: Dictionary = WeaponSystem.WEAPONS[pl.weapon_index]
		draw_string(font, c + Vector2(-48.0, -8.0), "罪恶都市军火库", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.46, 0.84))
		draw_string(font, c + Vector2(-42.0, 12.0), "1-9/0 切10槽", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.26, 0.96, 0.94))
		draw_string(font, c + Vector2(-50.0, 30.0), String(cur_wcfg["short"]).left(10), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.88, 0.36))

		var cur_slot: int = int(cur_wcfg.get("slot", 0))
		for s_i: int in range(10):
			var ang: float = -PI * 0.5 + float(s_i) * (TAU / 10.0)
			var np: Vector2 = c + Vector2(cos(ang), sin(ang)) * 144.0
			var best_idx: int = -1
			if s_i == cur_slot:
				best_idx = pl.weapon_index
			else:
				for wi: int in range(WeaponSystem.WEAPONS.size() - 1, -1, -1):
					if int(WeaponSystem.WEAPONS[wi].get("slot", 0)) == s_i and wi < pl.owned_weapons.size() and pl.owned_weapons[wi]:
						best_idx = wi
						break
			var active_w: bool = (s_i == cur_slot)
			var has_w: bool = best_idx >= 0
			var key_lbl: String = "0" if s_i == 9 else str(s_i + 1)
			draw_circle(np, 38.0, Color(0.20, 0.07, 0.24, 0.96) if active_w else (Color(0.09, 0.08, 0.18, 0.92) if has_w else Color(0.06, 0.06, 0.10, 0.65)))
			draw_arc(np, 38.0, 0.0, TAU, 28, Color(1.0, 0.38, 0.82, 0.98) if active_w else (Color(0.24, 0.90, 0.96, 0.76) if has_w else Color(0.35, 0.38, 0.45, 0.40)), 2.4 if active_w else 1.4, true)
			if has_w:
				var wcfg: Dictionary = WeaponSystem.WEAPONS[best_idx]
				draw_string(font, np + Vector2(-28.0, -5.0), "[%s] %s" % [key_lbl, String(wcfg["short"]).left(6)], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.86, 0.34))
				var is_melee_s: bool = String(wcfg.get("category", "")) in ["melee", "utility"]
				var ammo_s: String = "近战" if is_melee_s else ("%d/%d" % [pl.clip_ammo[best_idx], pl.reserve_ammo[best_idx]])
				draw_string(font, np + Vector2(-22.0, 13.0), ammo_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.94, 0.96, 1.0))
			else:
				draw_string(font, np + Vector2(-18.0, 4.0), "[%s] 空" % key_lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.55, 0.58, 0.65))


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
	var _bounds_loaded: bool = false
	var _ax: float = 0.00025
	var _bx: float = 0.60
	var _az: float = 0.00025
	var _bz: float = 0.50
	var _zoom: float = 1.0
	var _pan_uv: Vector2 = Vector2(0.5, 0.5)
	var _dragging: bool = false
	var _blips: Dictionary = {}

	func _ensure_assets() -> void:
		if _bounds_loaded:
			return
		_bounds_loaded = true
		var b_abs: String = ProjectSettings.globalize_path("res://assets/vc/hud/vc_radar_bounds.json")
		if FileAccess.file_exists(b_abs):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(b_abs))
			if parsed is Dictionary:
				var bd: Dictionary = parsed as Dictionary
				_ax = float(bd.get("ax", _ax))
				_bx = float(bd.get("bx", _bx))
				_az = float(bd.get("az", _az))
				_bz = float(bd.get("bz", _bz))
		var bdir: String = "res://assets/vc/hud/blips/"
		var bmap: Dictionary = {
			"centre": "T_hud_radar_centre_BC.png",
			"waypoint": "T_radar_waypoint_BC.png",
			"save": "T_hud_radar_save_BC.png",
			"spray": "T_hud_spray_BC.png",
			"gun": "T_hud_gun_BC.png",
			"hardware": "T_hud_hardware_BC.png",
			"property": "T_hud_property_BC.png",
			"L": "T_hud_radar_lawyer_BC.png",
			"C": "T_hud_radar_cortez_BC.png",
			"D": "T_hud_radar_diaz_BC.png",
			"A": "T_hud_radar_avery_BC.png",
			"K": "T_hud_radar_kent_BC.png",
			"P": "T_hud_radar_phil_BC.png",
			"V": "T_hud_tommy_BC.png",
			"M": "T_hud_club_BC.png",
		}
		for k: String in bmap.keys():
			var t: Texture2D = VCAssetLoader.load_texture(bdir + String(bmap[k]))
			if t != null:
				_blips[k] = t

	func _uv_to_screen(u: float, v: float) -> Vector2:
		var su: float = (u - _pan_uv.x) * _zoom + 0.5
		var sv: float = (v - _pan_uv.y) * _zoom + 0.5
		return _map_rect.position + Vector2(su * _map_rect.size.x, sv * _map_rect.size.y)

	func _screen_to_uv(pt: Vector2) -> Vector2:
		var su: float = (pt.x - _map_rect.position.x) / maxf(_map_rect.size.x, 1.0)
		var sv: float = (pt.y - _map_rect.position.y) / maxf(_map_rect.size.y, 1.0)
		return Vector2(
			clampf((su - 0.5) / _zoom + _pan_uv.x, 0.0, 1.0),
			clampf((sv - 0.5) / _zoom + _pan_uv.y, 0.0, 1.0)
		)

	func _world_to_screen(wx: float, wz: float) -> Vector2:
		_ensure_assets()
		if GameState.use_real_vc_world:
			return _uv_to_screen(_ax * wx + _bx, _az * wz + _bz)
		var u: float = clampf((wx + 660.0) / 1160.0, 0.0, 1.0)
		var v: float = clampf((wz + 560.0) / 1520.0, 0.0, 1.0)
		return _uv_to_screen(u, v)

	func _screen_to_world(pt: Vector2) -> Vector3:
		_ensure_assets()
		var uv: Vector2 = _screen_to_uv(pt)
		if GameState.use_real_vc_world:
			return Vector3((uv.x - _bx) / _ax, 5.0, (uv.y - _bz) / _az)
		return Vector3(-660.0 + uv.x * 1160.0, 0.0, -560.0 + uv.y * 1520.0)

	func _clamp_pan() -> void:
		var half: float = 0.5 / maxf(_zoom, 1.0)
		_pan_uv.x = clampf(_pan_uv.x, half, 1.0 - half)
		_pan_uv.y = clampf(_pan_uv.y, half, 1.0 - half)

	func _gui_input(event: InputEvent) -> void:
		if not visible:
			return
		if event is InputEventMouseMotion and _dragging:
			var mm := event as InputEventMouseMotion
			_pan_uv -= Vector2(mm.relative.x / maxf(_map_rect.size.x * _zoom, 1.0), mm.relative.y / maxf(_map_rect.size.y * _zoom, 1.0))
			_clamp_pan()
			queue_redraw()
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_MIDDLE:
				_dragging = mb.pressed
				return
			if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP and _map_rect.has_point(mb.position):
				var anchor_uv: Vector2 = _screen_to_uv(mb.position)
				_zoom = clampf(_zoom * 1.25, 1.0, 6.0)
				_pan_uv = _pan_uv.lerp(anchor_uv, 0.22)
				_clamp_pan()
				queue_redraw()
				return
			if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and _map_rect.has_point(mb.position):
				_zoom = clampf(_zoom / 1.25, 1.0, 6.0)
				_clamp_pan()
				queue_redraw()
				return
			if mb.pressed and mb.button_index == MOUSE_BUTTON_RIGHT:
				if hud_owner != null:
					hud_owner.toggle_world_map(false)
			elif mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and _map_rect.has_point(mb.position):
				if GameState.has_gps_target:
					var cur_gp: Vector2 = _world_to_screen(GameState.gps_target_pos.x, GameState.gps_target_pos.z)
					if mb.position.distance_to(cur_gp) <= 16.0:
						GameState.clear_gps_target()
						AudioManager.play_sfx("ui_click", -5.0, 0.88)
						queue_redraw()
						return
				var snap_pos: Vector3 = _screen_to_world(mb.position)
				var snap_label: String = "自定义地图标点"
				var snap_col: Color = Color(1.0, 0.0, 0.90)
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
		_ensure_assets()
		var sz: Vector2 = size
		draw_rect(Rect2(Vector2.ZERO, sz), Color(0.04, 0.03, 0.08, 0.90), true)

		var mh_sq: float = minf(sz.y - 116.0, sz.x - 140.0)
		_map_rect = Rect2((sz.x - mh_sq) * 0.5, 62.0, mh_sq, mh_sq)
		draw_rect(_map_rect.grow(4.0), Color(0.96, 0.56, 0.86, 0.98), false, 3.2)

		var vc_map_tex: Texture2D = VCAssetLoader.load_texture("res://assets/vc/hud/vc_radar_map.png") if GameState.use_real_vc_world else null
		if vc_map_tex != null:
			var tsz: Vector2 = vc_map_tex.get_size()
			var half_uv: float = 0.5 / _zoom
			var src_rect := Rect2(
				Vector2((_pan_uv.x - half_uv) * tsz.x, (_pan_uv.y - half_uv) * tsz.y),
				Vector2(half_uv * 2.0 * tsz.x, half_uv * 2.0 * tsz.y)
			)
			draw_texture_rect_region(vc_map_tex, _map_rect, src_rect, Color.WHITE, false)
		else:
			draw_rect(_map_rect, Color(0.42, 0.54, 0.67, 0.98), true)

		var f_lbl: Font = hud_owner._font_display if (hud_owner != null and hud_owner._font_display != null) else ThemeDB.fallback_font
		var f_sub: Font = ThemeDB.fallback_font
		var labels: Array[Dictionary] = [
			{"t": "DOWNTOWN", "x": -820.0, "z": -1080.0},
			{"t": "LITTLE HAITI", "x": -980.0, "z": -60.0},
			{"t": "LITTLE HAVANA", "x": -980.0, "z": 580.0},
			{"t": "VICEPORT", "x": -720.0, "z": 1260.0},
			{"t": "ESCOBAR INT'L", "x": -1460.0, "z": 1220.0},
			{"t": "FORT BAXTER", "x": -1520.0, "z": 320.0},
			{"t": "PRAWN ISLAND", "x": -20.0, "z": -1020.0},
			{"t": "LEAF LINKS", "x": 16.0, "z": -200.0},
			{"t": "STARFISH ISLAND", "x": -380.0, "z": 430.0},
			{"t": "VICE POINT", "x": 450.0, "z": -520.0},
			{"t": "WASHINGTON BEACH", "x": 310.0, "z": 620.0},
			{"t": "OCEAN BEACH", "x": 240.0, "z": 1290.0},
		]
		for lb: Dictionary in labels:
			var lp: Vector2 = _world_to_screen(float(lb["x"]), float(lb["z"]))
			if _map_rect.grow(-18.0).has_point(lp):
				draw_string_outline(f_lbl, lp + Vector2(-46.0, 4.0), String(lb["t"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color.BLACK)
				draw_string(f_lbl, lp + Vector2(-46.0, 4.0), String(lb["t"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.72, 0.94, 0.95))

		for prop: Dictionary in GameState.properties:
			var pp: Vector2 = _world_to_screen(float(prop["pos"].x), float(prop["pos"].z))
			if not _map_rect.has_point(pp):
				continue
			if _blips.has("property"):
				draw_texture_rect(_blips["property"], Rect2(pp - Vector2(9.0, 9.0), Vector2(18.0, 18.0)), false)
			else:
				draw_circle(pp, 6.0, Color(0.24, 0.98, 0.48))

		for shop: Dictionary in GameState.shop_markers:
			var sid_m: String = String(shop["id"])
			if sid_m == "sky_elevator" or sid_m == "convenience_247":
				continue
			var sp_sc: Vector2 = _world_to_screen(float(shop["pos"].x), float(shop["pos"].z))
			if not _map_rect.has_point(sp_sc):
				continue
			var bkey: String = "spray" if sid_m.begins_with("pay_n_spray") else ("save" if sid_m == "safehouse" else "gun")
			if _blips.has(bkey):
				draw_texture_rect(_blips[bkey], Rect2(sp_sc - Vector2(9.5, 9.5), Vector2(19.0, 19.0)), false)

		var seen_letters_m: Dictionary = {}
		for m: Dictionary in MissionManager.MISSION_CATALOG:
			var mid_m: String = String(m.get("id", ""))
			if GameState.completed_missions.has(mid_m):
				continue
			var ltr: String = String(m.get("letter", "V"))
			if seen_letters_m.has(ltr):
				continue
			if ltr == "D" and not GameState.completed_missions.has("the_party"):
				continue
			if ltr == "V" and not GameState.completed_missions.has("rub_out"):
				continue
			seen_letters_m[ltr] = true
			var mp: Vector2 = _world_to_screen(float(m["start_pos"].x), float(m["start_pos"].z))
			if not _map_rect.has_point(mp):
				continue
			if _blips.has(ltr):
				draw_texture_rect(_blips[ltr], Rect2(mp - Vector2(10.5, 10.5), Vector2(21.0, 21.0)), false)
			else:
				draw_circle(mp, 8.0, m["color"])

		if GameState.has_gps_target and not GameState.gps_target_label.begins_with("["):
			var gp: Vector2 = _world_to_screen(GameState.gps_target_pos.x, GameState.gps_target_pos.z)
			if _map_rect.has_point(gp):
				if _blips.has("waypoint"):
					draw_texture_rect(_blips["waypoint"], Rect2(gp - Vector2(11.0, 11.0), Vector2(22.0, 22.0)), false)
				else:
					draw_circle(gp, 7.0, Color(1.0, 0.0, 0.90))

		if GameState.player != null and is_instance_valid(GameState.player):
			var pl: PlayerController = GameState.player as PlayerController
			var tp: Vector2 = _world_to_screen(pl.global_position.x, pl.global_position.z)
			if _map_rect.has_point(tp):
				var pyaw: float = pl.current_vehicle.rotation.y if (pl.current_vehicle != null and is_instance_valid(pl.current_vehicle)) else pl.rotation.y
				if _blips.has("centre"):
					draw_set_transform(tp, -pyaw, Vector2.ONE)
					draw_texture_rect(_blips["centre"], Rect2(Vector2(-9.5, -11.0), Vector2(19.0, 22.0)), false)
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				else:
					draw_circle(tp, 6.0, Color.WHITE)

		var f_scr: Font = hud_owner._font_script if (hud_owner != null and hud_owner._font_script != null) else f_lbl
		draw_string(f_scr, Vector2(_map_rect.position.x, 44.0), "Map", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color(0.96, 0.56, 0.86))
		draw_string(f_sub, Vector2(_map_rect.position.x, _map_rect.end.y + 28.0), "滚轮缩放 · 中键拖拽平移 · 左键设导航/再点清除 · 右键/[M]/[ESC] 返回", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.88, 0.92, 0.98))

extends Node3D
class_name InteriorBuilding
## 《罪恶都市 (1986)》零黑屏步入式室内建筑：海景酒店 (Ocean View Hotel 安全屋：存盘/衣柜/武器架) 与街头便利店/披萨店（购物/持枪打劫）

var interior_kind: String = "convenience_store" # "convenience_store" | "safehouse_motel"
var display_title: String = "WELL STACKED PIZZA CO."
var accent_color: Color = Color(0.98, 0.34, 0.24)

var clerk_npc: NpcActor = null
var cctv_broken: bool = false
var cctv_lens_mat: StandardMaterial3D = null
var cctv_head: Node3D = null

var robbery_active: bool = false
var robbery_progress: float = 0.0
var robbery_cooldown: float = 0.0
var cash_bag_ready: bool = false
var cash_bag_amount: int = 0
var _cash_bag_mesh: MeshInstance3D = null
var _save_cassette: Node3D = null
var _counter_world_pos: Vector3 = Vector3.ZERO
var _bed_world_pos: Vector3 = Vector3.ZERO
var _wardrobe_world_pos: Vector3 = Vector3.ZERO
var _gun_rack_world_pos: Vector3 = Vector3.ZERO


func setup_interior(kind: String, title_text: String, theme_col: Color) -> void:
	interior_kind = kind
	display_title = title_text
	accent_color = theme_col
	if not GameState.interior_buildings.has(self):
		GameState.interior_buildings.append(self)

	if interior_kind == "convenience_store":
		_build_convenience_store()
	else:
		_build_safehouse_motel()


func _process(delta: float) -> void:
	if robbery_cooldown > 0.0:
		robbery_cooldown = maxf(0.0, robbery_cooldown - delta)

	if interior_kind == "safehouse_motel" and _save_cassette != null and is_instance_valid(_save_cassette):
		_save_cassette.rotation.y += delta * 2.1
		_save_cassette.position.y = 1.32 + sin(Time.get_ticks_msec() * 0.0034) * 0.09

	if interior_kind == "convenience_store":
		if cctv_head != null and not cctv_broken:
			cctv_head.rotation.y = sin(Time.get_ticks_msec() * 0.0015) * 0.45
		if _cash_bag_mesh != null and is_instance_valid(_cash_bag_mesh) and _cash_bag_mesh.visible:
			_cash_bag_mesh.rotation.y += delta * 2.8
			_cash_bag_mesh.position.y = 1.24 + sin(Time.get_ticks_msec() * 0.005) * 0.06
			# 经典罪恶都市体验：靠近发光钞票袋可直接顺手抓走，也可以按 B 拿取
			if cash_bag_ready and GameState.player != null and is_instance_valid(GameState.player):
				var pl_grab: PlayerController = GameState.player as PlayerController
				if pl_grab != null and pl_grab.current_vehicle == null and pl_grab.global_position.distance_to(_cash_bag_mesh.global_position) < 2.05:
					execute_interaction("grab_loot", pl_grab)

		if robbery_active:
			if clerk_npc != null and is_instance_valid(clerk_npc) and clerk_npc.is_dead:
				# 店员被击倒：玩家可直接走近收银台按 B 或靠近抓走一半零钞，但立即触发重罪报警
				robbery_active = false
				cash_bag_ready = true
				cash_bag_amount = randi_range(380, 560)
				if _cash_bag_mesh != null:
					_cash_bag_mesh.visible = true
				GameState.ensure_min_wanted_stars(2 if not cctv_broken else 1, 60.0 if not cctv_broken else 42.0, "便利店持枪伤人抢劫", global_position, true)
				return

			# 玩家离开商店过远时，抢劫中止，店员趁机低头报警，避免隔着两条街凭空装完钱
			if GameState.player == null or not is_instance_valid(GameState.player) or GameState.player.global_position.distance_to(global_position) > 11.5:
				robbery_active = false
				robbery_progress = 0.0
				robbery_cooldown = 18.0
				if clerk_npc != null and is_instance_valid(clerk_npc) and not clerk_npc.is_dead:
					clerk_npc.ai_state = "clerk_idle"
					clerk_npc.say_overhead("人跑了！快打 911 叫 VCPD！！", Color(1.0, 0.42, 0.36), 3.6)
				GameState.push_feed("抢劫中止", "你离开了 %s，店员趁机停止装钱！" % display_title, Color(1.0, 0.72, 0.30))
				return

			# 举枪瞄准时威慑装钱更快，收枪则店员犹豫放慢
			var pl_r: PlayerController = GameState.player as PlayerController
			var aim_rate: float = 0.28 if (pl_r != null and pl_r.is_reticle_visible()) else 0.14
			robbery_progress += delta * aim_rate
			if robbery_progress >= 1.0:
				robbery_active = false
				robbery_cooldown = 55.0
				cash_bag_ready = true
				cash_bag_amount = randi_range(760, 1280)
				if _cash_bag_mesh != null:
					_cash_bag_mesh.visible = true
				if clerk_npc != null and is_instance_valid(clerk_npc) and not clerk_npc.is_dead:
					clerk_npc.say_overhead("钱全放柜台上了！求你别开枪！！", Color(1.0, 0.86, 0.30), 4.5)
				GameState.stores_robbed += 1
				if cctv_broken:
					GameState.ensure_min_wanted_stars(1, 36.0, "%s 抢劫（监控已被提前击毁，仅延时 1 星）" % display_title, global_position, false)
					GameState.push_feed("店员惊恐求饶", "钱全装进绿色钞票袋放柜台上了！监控坏了没人看清你的脸，靠近或按 [B] 抓起撤离！", Color(0.28, 1.0, 0.64))
				else:
					GameState.ensure_min_wanted_stars(2, 108.0, "%s 监控拍下持枪抢劫" % display_title, global_position, true)
					GameState.push_feed("VCPD 联网警报", "墙角监控摄像头已拍下嫌犯体貌！靠近或按 [B] 抓起柜台钞票袋撤离！", Color(1.0, 0.36, 0.42))
				GameState.push_social_post(
					"VCPD 警务频道",
					"Crime Watch",
					"快讯：%s 发生持枪抢劫案，目击者称嫌犯穿着鲜艳夏威夷衬衫！" % display_title,
					"1986"
				)


func on_player_aim_check(player_pos: Vector3, cam_origin: Vector3, cam_fwd: Vector3) -> void:
	if interior_kind != "convenience_store" or robbery_active or robbery_cooldown > 0.0 or cash_bag_ready:
		return
	if clerk_npc == null or not is_instance_valid(clerk_npc) or clerk_npc.is_dead:
		return
	if player_pos.distance_to(clerk_npc.global_position) > 9.5:
		return
	var to_clerk: Vector3 = (clerk_npc.global_position + Vector3(0.0, 1.35, 0.0)) - cam_origin
	if to_clerk.length() < 0.2:
		return
	if cam_fwd.normalized().dot(to_clerk.normalized()) > 0.92:
		robbery_active = true
		robbery_progress = 0.06
		clerk_npc.ai_state = "clerk_hands_up"
		clerk_npc.say_overhead("别开枪！！我马上把钱全装袋子里！！", Color(1.0, 0.86, 0.30), 5.0)
		AudioManager.play_sfx("shout", -5.0, 1.18)
		var cam_hint: String = "（墙角监控已被打爆，隐蔽作案！）" if cctv_broken else "（提示：开枪打爆左墙角红灯监控可降低通缉！）"
		GameState.push_feed("持枪威慑抢劫", "店员高举双手正在往袋子里塞美钞！持续瞄准或鸣枪威慑可加速装钱 %s" % cam_hint, Color(1.0, 0.78, 0.24))


func on_player_gunshot_near(shot_pos: Vector3) -> void:
	if interior_kind != "convenience_store":
		return
	if shot_pos.distance_to(global_position) > 12.0:
		return
	if robbery_active:
		robbery_progress = minf(1.0, robbery_progress + 0.36)
		if clerk_npc != null and is_instance_valid(clerk_npc) and not clerk_npc.is_dead:
			clerk_npc.say_overhead("别开枪！别开枪！我马上装快点！！", Color(1.0, 0.72, 0.26), 3.2)
		GameState.push_feed("店员吓破胆", "别开枪！别开枪！我把保险柜底下的整捆大钞也塞进去了！！", Color(1.0, 0.84, 0.26))


func get_interaction_prompt(player_pos: Vector3) -> Dictionary:
	if interior_kind == "convenience_store":
		var c_pos: Vector3 = to_global(Vector3(-2.0, 0.0, 0.0))
		if player_pos.distance_to(c_pos) < 3.6:
			if cash_bag_ready:
				return {
					"building": self,
					"action": "grab_loot",
					"text": "按 [B] 抓起柜台赃款钞票袋 (+$%d)" % cash_bag_amount
				}
			if robbery_active:
				return {
					"building": self,
					"action": "none",
					"text": "🔫 正在持枪威慑店员装钱 (%d%%)… 鸣枪可加速！" % int(robbery_progress * 100.0)
				}
			if clerk_npc != null and is_instance_valid(clerk_npc) and not clerk_npc.is_dead:
				return {
					"building": self,
					"action": "buy_supplies",
					"text": "按 [B] 在 Well Stacked 买热披萨回血 ($45)  |  拔枪瞄准店员可【持枪抢劫】"
				}
	else:
		var cassette_p: Vector3 = to_global(Vector3(-1.3, 0.0, -1.6))
		var bed_p: Vector3 = to_global(Vector3(-3.4, 0.0, -3.2))
		var ward_p: Vector3 = to_global(Vector3(-2.85, 0.0, 3.2))
		var rack_p: Vector3 = to_global(Vector3(2.1, 0.0, -3.72))
		if player_pos.distance_to(cassette_p) < 2.45 or player_pos.distance_to(bed_p) < 2.35:
			return {
				"building": self,
				"action": "sleep_save",
				"text": "按 [B] 在海景酒店磁带存盘点休息 (+6小时 · 满血满甲 · 低星避风头)"
			}
		if player_pos.distance_to(ward_p) < 2.5:
			var o_idx: int = int(GameState.get_active_profile()["outfit_idx"])
			var cur_outfit: String = CharacterVisuals.get_outfit_name("tommy", o_idx)
			return {
				"building": self,
				"action": "wardrobe",
				"text": "按 [B] 更换汤米 1986 经典服装（当前：%s · 换装可消除警方目击）" % cur_outfit
			}
		if player_pos.distance_to(rack_p) < 2.5:
			return {
				"building": self,
				"action": "gun_locker",
				"text": "按 [B] 领取安全屋武器补给（补满全武器弹药与护甲 · 免费）"
			}
	return {}


func execute_interaction(action: String, player: CharacterBody3D) -> void:
	var pl: PlayerController = player as PlayerController
	if pl == null:
		return
	match action:
		"grab_loot":
			if cash_bag_ready:
				cash_bag_ready = false
				if _cash_bag_mesh != null:
					_cash_bag_mesh.visible = false
				AudioManager.play_sfx("cash", -3.0, 1.12)
				GameState.add_cash(cash_bag_amount, "洗劫 %s 收银机" % display_title)
		"buy_supplies":
			var prof_s: Dictionary = GameState.get_active_profile()
			var cur_kits: int = int(prof_s.get("trauma_kits", 1))
			if pl.hp >= pl.max_hp - 0.5 and cur_kits >= 5:
				AudioManager.play_sfx("buzzer_deny", -6.0, 1.05)
				GameState.push_feed(display_title, "汤米当前满血且随身急救包已满 (5/5)，无需重复购买。", Color(0.56, 0.92, 1.0))
				return
			if GameState.spend_cash(45):
				pl.hp = minf(pl.max_hp, pl.hp + 45.0)
				prof_s["trauma_kits"] = mini(5, cur_kits + 1)
				AudioManager.play_sfx("pickup", -4.0, 1.08)
				GameState.push_feed(display_title, "热腾腾的披萨下肚！生命值 +45，随身急救包 %d/5" % int(prof_s["trauma_kits"]), accent_color)
		"sleep_save":
			GameState.trigger_screen_fade(0.48, Color(0.05, 0.02, 0.09, 0.92))
			pl.hp = pl.max_hp
			pl.armor = maxf(pl.armor, 100.0)
			GameState.protagonist_profiles["tommy"]["hp"] = pl.max_hp
			GameState.protagonist_profiles["tommy"]["armor"] = pl.armor
			GameState.time_of_day = fmod(GameState.time_of_day + 6.0, 24.0)
			GameState.night_factor = GameState.compute_night_factor(GameState.time_of_day)
			if GameState.wanted_level <= 3:
				GameState.clear_wanted(false)
			AudioManager.play_sfx("mission_pass", -4.5, 1.15)
			GameState.show_banner("GAME SAVED · OCEAN VIEW", "已在海景酒店休整 6 小时 · 汤米满血满甲", Color(1.0, 0.42, 0.80))
		"wardrobe":
			GameState.cycle_active_outfit(true)
			AudioManager.play_sfx("pickup", -4.5, 1.15)
		"gun_locker":
			for i: int in range(1, WeaponSystem.WEAPONS.size()):
				pl.clip_ammo[i] = int(WeaponSystem.WEAPONS[i]["clip_size"])
				pl.reserve_ammo[i] = int(WeaponSystem.WEAPONS[i]["reserve_max"])
			pl.armor = 100.0
			AudioManager.play_sfx("reload", -3.0, 1.05)
			GameState.push_feed("海景酒店军火架", "已为汤米补满全套罪恶都市武器弹药与 100 护甲！", Color(1.0, 0.78, 0.24))


func _build_convenience_store() -> void:
	# 局部坐标系：+X 为朝街正门敞开方向，内部净尺寸 11.6m (X: -5.8..+5.8) x 12.0m (Z: -6.0..+6.0)，层高 4.4m
	var body := StaticBody3D.new()
	body.name = "StoreShellStatic"
	body.collision_layer = 1
	add_child(body)

	var wall_mat := AssetLibrary.make_pbr_mat("white_stucco_02", Color(0.92, 0.90, 0.86), Vector3(0.45, 0.45, 0.45), 0.76, 0.02, 0.85, true)
	var plinth_mat := AssetLibrary.make_pbr_mat("brushed_concrete", Color(0.32, 0.34, 0.38), Vector3(0.4, 0.4, 0.4), 0.72, 0.06, 0.9, true)
	var floor_tile := AssetLibrary.make_pbr_mat("concrete_pavers_02", Color(0.84, 0.86, 0.88), Vector3(0.85, 0.85, 0.85), 0.36, 0.06, 0.4, true)
	var roof_dark := AssetLibrary.make_pbr_mat("asphalt_02", Color(0.24, 0.25, 0.28), Vector3(0.3, 0.3, 0.3), 0.88, 0.04, 0.7, true)
	var mullion_mat := _mat(Color(0.14, 0.16, 0.19), 0.32, 0.78)
	var awning_mat := _mat(Color(0.08, 0.42, 0.44), 0.68, 0.05)
	var glass_mat := _mat(Color(0.42, 0.72, 0.82, 0.22), 0.06, 0.28)
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var fascia_mat := _mat(Color(0.12, 0.14, 0.18), 0.42, 0.35)
	var neon_m := _mat(accent_color, 0.18, 0.1, accent_color, 1.35)
	var neon_orange := _mat(Color(0.96, 0.42, 0.14), 0.18, 0.1, Color(0.96, 0.38, 0.12), 1.15)
	var counter_mat := _mat(Color(0.20, 0.24, 0.30), 0.42, 0.25)
	var shelf_mat := _mat(Color(0.28, 0.32, 0.38), 0.50, 0.35)

	# 地板、屋顶与后/左/右三面实墙（确保所有 CollisionShape3D 均直接挂在 StaticBody3D 下！）
	_static_box(body, Vector3(0.0, 0.06, 0.0), Vector3(12.0, 0.12, 12.4), floor_tile)
	_static_box(body, Vector3(0.0, 4.55, 0.0), Vector3(12.4, 0.36, 12.8), roof_dark)
	_static_box(body, Vector3(-5.85, 2.25, 0.0), Vector3(0.32, 4.4, 12.4), wall_mat)
	_static_box(body, Vector3(0.0, 2.25, -6.05), Vector3(12.0, 4.4, 0.32), wall_mat)
	_static_box(body, Vector3(0.0, 2.25, 6.05), Vector3(12.0, 4.4, 0.32), wall_mat)
	# 外墙底部耐候石材勒脚 + 顶部女儿墙檐口 + 屋顶中央空调外机与排风管
	_mesh_box(body, Vector3(0.0, 0.34, 0.0), Vector3(12.14, 0.68, 12.54), plinth_mat)
	_mesh_box(body, Vector3(0.0, 4.84, 0.0), Vector3(12.66, 0.24, 13.06), plinth_mat)
	_mesh_box(body, Vector3(-2.4, 5.18, -2.6), Vector3(2.2, 0.88, 1.6), mullion_mat)
	_mesh_box(body, Vector3(-2.4, 5.18, 1.8), Vector3(1.5, 0.72, 1.4), plinth_mat)
	_mesh_box(body, Vector3(1.8, 5.02, -3.2), Vector3(1.1, 0.52, 1.1), mullion_mat)

	# 朝街正立面 (+X = 5.85)：中央留出 3.2m 宽 x 3.1m 高完全敞开的无加载推门通道！两侧为铝合金框架落地橱窗
	_static_box(body, Vector3(5.85, 3.80, 0.0), Vector3(0.32, 1.30, 12.4), wall_mat)
	for side_z: float in [-1.0, 1.0]:
		_static_box(body, Vector3(5.85, 0.45, side_z * 3.9), Vector3(0.34, 0.88, 4.4), plinth_mat)
		_static_box(body, Vector3(5.85, 1.98, side_z * 3.9), Vector3(0.10, 2.24, 4.3), glass_mat)
		# 铝合金窗框立梃与横梃
		for mz: float in [1.75, 3.85, 5.95]:
			_mesh_box(body, Vector3(5.96, 1.98, side_z * mz), Vector3(0.10, 2.34, 0.09), mullion_mat)
		_mesh_box(body, Vector3(5.96, 3.12, side_z * 3.85), Vector3(0.12, 0.10, 4.35), mullion_mat)
		_mesh_box(body, Vector3(5.96, 0.88, side_z * 3.85), Vector3(0.12, 0.10, 4.35), mullion_mat)
		# 敞开式双扇铝合金玻璃门
		var open_leaf := MeshInstance3D.new()
		var l_bm := BoxMesh.new()
		l_bm.size = Vector3(1.15, 2.85, 0.06)
		open_leaf.mesh = l_bm
		open_leaf.position = Vector3(6.35, 1.52, side_z * 1.55)
		open_leaf.rotation_degrees.y = side_z * -18.0
		open_leaf.material_override = glass_mat
		body.add_child(open_leaf)
	# 倾斜经典红白遮阳篷 + 1986 Well Stacked Pizza 原版发光霓虹招牌箱
	var pizza_awning := _mat(Color(0.84, 0.16, 0.14), 0.64, 0.04)
	var awning := _mesh_box(body, Vector3(6.62, 3.36, 0.0), Vector3(1.45, 0.14, 12.2), pizza_awning)
	awning.rotation_degrees.z = -14.0
	for st_z: float in [-4.5, -2.5, -0.5, 1.5, 3.5, 5.5]:
		var stripe := _mesh_box(body, Vector3(6.64, 3.41, st_z), Vector3(1.42, 0.04, 0.72), _mat(Color(0.96, 0.94, 0.88), 0.72, 0.02))
		stripe.rotation_degrees.z = -14.0
	_mesh_box(body, Vector3(6.08, 4.30, 0.0), Vector3(0.30, 1.42, 12.4), fascia_mat)
	_mesh_box(body, Vector3(6.24, 5.02, 0.0), Vector3(0.10, 0.10, 12.4), neon_orange)
	_mesh_box(body, Vector3(6.24, 3.58, 0.0), Vector3(0.10, 0.08, 12.2), neon_m)
	_mount_neon_atlas_panel(body, Vector3(6.26, 4.30, 0.0), Vector2(6.8, 1.36), 0, 3, false, 90.0, 2.2)

	# 室内收银台 (-X 侧) + 实木台面 + POS 触控收银机 + 咖啡机 + 烟酒背柜 + 抢劫掉落钞票包
	var wood_top := AssetLibrary.make_pbr_mat("wood_planks", Color(0.76, 0.64, 0.48), Vector3(0.7, 0.7, 0.7), 0.45, 0.05, 0.5, true)
	var pos_screen := _mat(Color(0.18, 0.48, 0.66), 0.12, 0.1, Color(0.22, 0.62, 0.84), 0.85)
	_static_box(body, Vector3(-3.3, 0.52, -1.2), Vector3(1.12, 1.04, 4.6), counter_mat)
	_mesh_box(body, Vector3(-3.3, 1.07, -1.2), Vector3(1.22, 0.08, 4.72), wood_top)
	_mesh_box(body, Vector3(-3.1, 1.24, -0.6), Vector3(0.42, 0.26, 0.46), mullion_mat)
	_mesh_box(body, Vector3(-2.88, 1.38, -0.6), Vector3(0.06, 0.26, 0.36), pos_screen)
	_mesh_box(body, Vector3(-3.2, 1.34, -2.6), Vector3(0.55, 0.52, 0.62), _mat(Color(0.74, 0.76, 0.80), 0.28, 0.68))
	_mesh_box(body, Vector3(-5.55, 1.65, -1.2), Vector3(0.32, 2.2, 4.4), shelf_mat)
	_cash_bag_mesh = _mesh_box(body, Vector3(-2.95, 1.24, 0.35), Vector3(0.48, 0.28, 0.34), _mat(Color(0.18, 0.78, 0.38), 0.45, 0.05, Color(0.16, 0.88, 0.38), 1.4))
	_cash_bag_mesh.visible = false

	# 后墙三门玻璃冷饮冰柜 (Z = -5.55，内部冷白背光与分层彩色饮料排面)
	var cooler_frame := _mat(Color(0.16, 0.18, 0.22), 0.32, 0.72)
	var cooler_back := _mat(Color(0.90, 0.96, 1.0), 0.2, 0.0, Color(0.84, 0.94, 1.0), 1.1)
	_static_box(body, Vector3(1.2, 1.22, -5.45), Vector3(4.8, 2.44, 0.82), cooler_frame)
	_mesh_box(body, Vector3(1.2, 1.25, -5.12), Vector3(4.45, 2.05, 0.06), cooler_back)
	for cx_d: float in [-0.35, 1.2, 2.75]:
		_mesh_box(body, Vector3(cx_d, 1.25, -5.02), Vector3(1.36, 2.04, 0.04), glass_mat)
		_mesh_box(body, Vector3(cx_d + 0.56, 1.25, -4.98), Vector3(0.05, 0.52, 0.08), _mat(Color(0.82, 0.85, 0.88), 0.22, 0.86))
	var drink_cols: Array[Color] = [Color(0.84, 0.14, 0.16), Color(0.12, 0.44, 0.84), Color(0.16, 0.68, 0.28), Color(0.94, 0.54, 0.10), Color(0.88, 0.78, 0.20)]
	for dy_i: int in range(4):
		var dy: float = 0.45 + float(dy_i) * 0.48
		_mesh_box(body, Vector3(1.2, dy - 0.12, -5.22), Vector3(4.4, 0.04, 0.36), _mat(Color(0.84, 0.86, 0.88), 0.3, 0.6))
		for bx_i: int in range(9):
			var dcol: Color = drink_cols[(dy_i * 3 + bx_i) % drink_cols.size()]
			_mesh_box(body, Vector3(-0.85 + float(bx_i) * 0.51, dy + 0.06, -5.16), Vector3(0.38, 0.28, 0.24), _mat(dcol, 0.28, 0.08))

	# 两排真实超市金属双面货架 + 错落彩色零食盒/麦片箱/日用品陈列（告别发光纯色条！）
	var prod_cols: Array[Color] = [
		Color(0.82, 0.18, 0.20), Color(0.18, 0.46, 0.78), Color(0.92, 0.66, 0.14),
		Color(0.22, 0.62, 0.34), Color(0.86, 0.38, 0.16), Color(0.90, 0.86, 0.76), Color(0.56, 0.24, 0.64)
	]
	var shelf_white := _mat(Color(0.82, 0.84, 0.86), 0.44, 0.28)
	for sz_shelf: float in [1.9, 4.1]:
		_static_box(body, Vector3(1.0, 0.92, sz_shelf), Vector3(4.4, 1.84, 0.58), shelf_white)
		for row_i: int in range(4):
			var row_y: float = 0.34 + float(row_i) * 0.42
			_mesh_box(body, Vector3(1.0, row_y - 0.06, sz_shelf), Vector3(4.44, 0.04, 0.72), mullion_mat)
			for seg_i: int in range(8):
				var px: float = -0.92 + float(seg_i) * 0.55
				var pcol: Color = prod_cols[(row_i * 5 + seg_i + int(sz_shelf * 2.0)) % prod_cols.size()]
				var ph: float = 0.22 + float((seg_i + row_i) % 3) * 0.05
				var pw: float = 0.40 + float(seg_i % 2) * 0.06
				_mesh_box(body, Vector3(px, row_y + ph * 0.5, sz_shelf + 0.24), Vector3(pw, ph, 0.22), _mat(pcol, 0.52, 0.04))
				var pcol2: Color = prod_cols[(row_i * 3 + seg_i + 2) % prod_cols.size()]
				_mesh_box(body, Vector3(px, row_y + ph * 0.5, sz_shelf - 0.24), Vector3(pw, ph, 0.22), _mat(pcol2, 0.52, 0.04))

	# 顶部格栅荧光灯盘 + 店门口蓝色制冰柜、室外花盆与冷饮机（彻底消除独栋孤零零感）
	var tube_m := _mat(Color(0.95, 0.98, 1.0), 0.14, 0.0, Color(0.92, 0.97, 1.0), 1.8)
	for lx: float in [-2.6, 1.8]:
		for lz: float in [-2.5, 2.5]:
			_mesh_box(body, Vector3(lx, 4.34, lz), Vector3(1.8, 0.06, 0.42), tube_m)
	# 门外右侧蓝色 "ICE" 冰块冰柜 + 左侧真实实景 GLB 自动贩卖机
	_static_box(body, Vector3(6.48, 0.56, 3.6), Vector3(0.92, 1.12, 1.85), _mat(Color(0.14, 0.44, 0.78), 0.34, 0.28))
	_mesh_box(body, Vector3(6.48, 1.14, 3.6), Vector3(0.96, 0.06, 1.90), _mat(Color(0.84, 0.86, 0.89), 0.24, 0.78))
	var ice_lbl := Label3D.new()
	ice_lbl.text = "ICE"
	ice_lbl.font_size = 44
	ice_lbl.modulate = Color(0.95, 0.98, 1.0)
	ice_lbl.outline_size = 8
	ice_lbl.shaded = false
	ice_lbl.position = Vector3(6.96, 0.64, 3.6)
	ice_lbl.rotation_degrees.y = 90.0
	body.add_child(ice_lbl)
	var vend_glb: Node3D = AssetLibrary.instantiate_by_height("res://assets/models/props/vending_machine.glb", 1.95, 90.0, true, 0.02)
	if vend_glb != null:
		vend_glb.position = Vector3(6.52, 0.0, -4.1)
		add_child(vend_glb)
	# 门前两盆实景热带棕榈盆栽
	for p_side: float in [-2.1, 2.1]:
		var pot_p: Node3D = AssetLibrary.instantiate_by_height("res://assets/models/nature/potted_palm.glb", 1.95, p_side * 35.0, true, 0.02)
		if pot_p != null:
			pot_p.position = Vector3(6.65, 0.0, p_side)
			add_child(pot_p)

	# 墙角可开枪打爆的联网监控摄像头 (CCTVStaticBody)
	var cctv_body := CctvTargetBody.new()
	cctv_body.owner_building = self
	cctv_body.position = Vector3(-5.35, 3.75, -5.25)
	add_child(cctv_body)
	cctv_body.build_cctv_nodes()

	# 室内常亮暖白荧光顶灯（穿过玻璃窗从街上就能看清收银员与货架！）
	var store_light := OmniLight3D.new()
	store_light.light_color = Color(0.96, 0.98, 1.0)
	store_light.light_energy = 2.15
	store_light.omni_range = 14.5
	store_light.shadow_enabled = false
	store_light.position = Vector3(0.0, 3.85, 0.0)
	add_child(store_light)

	# 延迟一帧在收银台后方生成真实店员 NPC
	call_deferred("_spawn_store_clerk")


func _spawn_store_clerk() -> void:
	if GameState.spawner != null and GameState.spawner.has_method("spawn_npc"):
		var clerk_pos: Vector3 = to_global(Vector3(-4.55, 0.16, -0.8))
		clerk_npc = GameState.spawner.call("spawn_npc", "clerk", clerk_pos, "store_clerk") as NpcActor
		if clerk_npc != null:
			clerk_npc.rotation.y = rotation.y + PI * 0.5


func on_cctv_shot() -> void:
	if cctv_broken:
		return
	cctv_broken = true
	if cctv_lens_mat != null:
		cctv_lens_mat.emission_enabled = false
		cctv_lens_mat.albedo_color = Color(0.12, 0.12, 0.12)
	if cctv_head != null:
		cctv_head.rotation_degrees.x = 52.0
	AudioManager.play_sfx("impact_flesh", -3.0, 1.55)
	GameState.hitmarker_triggered.emit(true)
	GameState.push_feed("战术潜行", "★ 已击毁便利店联网监控摄像头！现在抢劫收银台不会被拍下体貌特征！", Color(0.28, 1.0, 0.68))


func _build_safehouse_motel() -> void:
	# 1986《罪恶都市》标志性南海滩 Art Deco 海景酒店 (Ocean View Hotel)：外立面四层粉白步阶塔身+百叶眉檐窗+原版霓虹招牌，室内大堂+旋转粉红存盘磁带+汤米套房
	var body := StaticBody3D.new()
	body.name = "SafehouseMotelStatic"
	body.collision_layer = 1
	add_child(body)

	var deco_peach := _stucco_mat(Color(0.98, 0.86, 0.80), 0.72)
	var deco_cream := _stucco_mat(Color(0.98, 0.95, 0.90), 0.68)
	var deco_mint := _mat(Color(0.32, 0.84, 0.80), 0.54, 0.06)
	var deco_coral := _mat(Color(0.95, 0.46, 0.54), 0.60, 0.04)
	var stone_trim := _stucco_mat(Color(0.94, 0.91, 0.86), 0.58)
	var terrazzo_floor := AssetLibrary.make_pbr_mat("concrete_pavers_02", Color(0.96, 0.91, 0.84), Vector3(0.95, 0.95, 0.95), 0.28, 0.08, 0.35, true)
	var roof_mat := AssetLibrary.make_pbr_mat("asphalt_02", Color(0.28, 0.27, 0.31), Vector3(0.3, 0.3, 0.3), 0.88, 0.04, 0.7, true)
	var frame_dark := _mat(Color(0.14, 0.16, 0.20), 0.34, 0.68)
	var teak_wood := AssetLibrary.make_pbr_mat("wood_planks", Color(0.58, 0.36, 0.22), Vector3(0.75, 0.75, 0.75), 0.44, 0.06, 0.55, true)
	var brass_mat := _mat(Color(0.88, 0.72, 0.32), 0.22, 0.88)
	var neon_pink := _mat(Color(1.0, 0.30, 0.74), 0.16, 0.08, Color(1.0, 0.24, 0.70), 2.15)
	var cyan_neon := _mat(Color(0.10, 0.94, 0.96), 0.16, 0.08, Color(0.08, 0.92, 0.98), 2.15)
	var glass_mat := _mat(Color(0.48, 0.78, 0.88, 0.26), 0.06, 0.25)
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var win_atlas_tex: Texture2D = load("res://assets/textures/custom/interior_atlas.png") as Texture2D if ResourceLoader.exists("res://assets/textures/custom/interior_atlas.png") else null
	var warm_win := _make_window_cell_mat(win_atlas_tex, 2, 1)

	# 1. 一层步入式大堂/套房主壳（严格遵守 StaticBody3D 直接挂 CollisionShape3D）
	_static_box(body, Vector3(0.0, 0.06, 0.0), Vector3(11.6, 0.12, 11.6), terrazzo_floor)
	_static_box(body, Vector3(0.0, 4.35, 0.0), Vector3(12.2, 0.36, 12.2), deco_cream)
	_static_box(body, Vector3(-5.65, 2.15, 0.0), Vector3(0.32, 4.2, 11.6), deco_peach)
	_static_box(body, Vector3(0.0, 2.15, -5.65), Vector3(11.6, 4.2, 0.32), deco_peach)
	_static_box(body, Vector3(0.0, 2.15, 5.65), Vector3(11.6, 4.2, 0.32), deco_peach)

	# 室内腰线与天花装饰线脚（彻底消除水泥地堡感）
	_mesh_box(body, Vector3(-5.45, 1.05, 0.0), Vector3(0.08, 0.10, 11.2), deco_mint)
	_mesh_box(body, Vector3(0.0, 1.05, -5.45), Vector3(11.2, 0.10, 0.08), deco_mint)
	_mesh_box(body, Vector3(0.0, 1.05, 5.45), Vector3(11.2, 0.10, 0.08), deco_mint)
	_mesh_box(body, Vector3(0.0, 0.14, 0.0), Vector3(4.6, 0.02, 4.6), _mat(Color(0.24, 0.72, 0.74), 0.42, 0.04))
	_mesh_box(body, Vector3(0.0, 0.15, 0.0), Vector3(4.1, 0.02, 4.1), _mat(Color(0.95, 0.88, 0.82), 0.32, 0.04))
	# 天花中央 Art Deco 跌级灯池 + 暖黄黄铜吸顶灯
	_mesh_box(body, Vector3(0.0, 4.12, 0.0), Vector3(6.4, 0.14, 6.4), deco_cream)
	_mesh_box(body, Vector3(0.0, 4.02, 0.0), Vector3(1.6, 0.08, 1.6), _mat(Color(1.0, 0.94, 0.78), 0.12, 0.1, Color(1.0, 0.88, 0.62), 2.2))

	# 外墙石材基座（仅包覆四面外墙踢脚线，绝不填满室内地面！）与一层门面 (+X = 5.65)
	_mesh_box(body, Vector3(-5.86, 0.32, 0.0), Vector3(0.18, 0.64, 11.86), stone_trim)
	_mesh_box(body, Vector3(0.0, 0.32, -5.86), Vector3(11.86, 0.64, 0.18), stone_trim)
	_mesh_box(body, Vector3(0.0, 0.32, 5.86), Vector3(11.86, 0.64, 0.18), stone_trim)
	for side_s: float in [-1.0, 1.0]:
		_mesh_box(body, Vector3(5.86, 0.32, side_s * 3.70), Vector3(0.18, 0.64, 4.46), stone_trim)
	_static_box(body, Vector3(5.65, 3.65, 0.0), Vector3(0.32, 1.20, 11.6), deco_peach)
	for side_z: float in [-1.0, 1.0]:
		_static_box(body, Vector3(5.65, 1.55, side_z * 3.65), Vector3(0.32, 3.0, 4.2), deco_peach)
		# Art Deco 门厅薄荷绿方柱与黄铜柱头（带实心静态碰撞防止穿柱与穿柱开枪）
		_static_box(body, Vector3(6.85, 1.58, side_z * 1.85), Vector3(0.36, 3.16, 0.36), deco_mint)
		_mesh_box(body, Vector3(6.85, 3.05, side_z * 1.85), Vector3(0.46, 0.14, 0.46), brass_mat)
		_mesh_box(body, Vector3(5.82, 1.55, side_z * 1.55), Vector3(0.14, 3.12, 0.12), brass_mat)
		# 一层大落地橱窗 + 珊瑚红白条纹遮阳篷
		_mesh_box(body, Vector3(5.84, 1.95, side_z * 3.72), Vector3(0.10, 1.64, 2.48), frame_dark)
		_mesh_box(body, Vector3(5.88, 1.95, side_z * 3.72), Vector3(0.06, 1.48, 2.32), warm_win)
		_mesh_box(body, Vector3(5.92, 1.10, side_z * 3.72), Vector3(0.28, 0.12, 2.64), stone_trim)
		var aw_l := _mesh_box(body, Vector3(6.22, 2.86, side_z * 3.72), Vector3(0.85, 0.14, 2.68), deco_coral)
		aw_l.rotation_degrees.z = -16.0
		# 门口一对热带盆栽
		var entry_palm: Node3D = AssetLibrary.instantiate_by_height("res://assets/models/nature/potted_palm.glb", 2.1, side_z * 40.0, true, 0.02)
		if entry_palm != null:
			entry_palm.position = Vector3(6.55, 0.0, side_z * 2.55)
			add_child(entry_palm)

	# Art Deco 挑檐雨篷 + 入口正上方发光原版 OCEAN VIEW HOTEL 霓虹大招牌（直接贴合门廊！）
	_mesh_box(body, Vector3(6.55, 3.24, 0.0), Vector3(2.15, 0.24, 4.6), stone_trim)
	_mesh_box(body, Vector3(7.64, 3.24, 0.0), Vector3(0.08, 0.10, 4.66), cyan_neon)
	_mesh_box(body, Vector3(7.64, 3.36, 0.0), Vector3(0.08, 0.08, 4.66), neon_pink)
	_mesh_box(body, Vector3(5.96, 4.46, 0.0), Vector3(0.32, 1.56, 7.6), frame_dark)
	_mount_neon_atlas_panel(body, Vector3(6.14, 4.46, 0.0), Vector2(7.2, 1.44), 0, 0, false, 90.0, 2.4)

	# 2. 二至四层真正南海滩 Art Deco 建筑立面（告别光秃灰盒子！3 层真实凹窗 + 青蓝眉檐 + 垂直壁柱 + 阶梯山花冠顶）
	_static_box(body, Vector3(-0.2, 10.6, 0.0), Vector3(12.2, 12.2, 12.2), deco_cream)
	# 四个转角装饰艺术垂直凸肋与粉红裙带
	for cz: float in [-5.85, -2.05, 2.05, 5.85]:
		_mesh_box(body, Vector3(5.98, 10.9, cz), Vector3(0.28, 12.4, 0.42), deco_peach)
		_mesh_box(body, Vector3(6.14, 10.9, cz), Vector3(0.08, 11.8, 0.10), cyan_neon if absf(cz) > 3.0 else neon_pink)
	# 三层真实窗户、深色铝框、室内视差/暖光玻璃、标志性 Art Deco 水平眉檐 (Eyebrow Ledges) 与阳台栏杆
	for fl: int in range(3):
		var fy: float = 6.9 + float(fl) * 3.45
		# 通长装饰艺术水平挑檐带
		_mesh_box(body, Vector3(6.22, fy + 1.12, 0.0), Vector3(0.74, 0.16, 12.6), deco_mint)
		_mesh_box(body, Vector3(6.60, fy + 1.12, 0.0), Vector3(0.06, 0.08, 12.64), neon_pink if fl == 1 else cyan_neon)
		# 两侧立面也有真实窗眉与窗户，任何视角都不露破绽
		for side_sign: float in [-1.0, 1.0]:
			_mesh_box(body, Vector3(-0.2, fy + 1.12, side_sign * 6.26), Vector3(12.2, 0.16, 0.46), deco_mint)
			for wx_s: float in [-3.4, 0.0, 3.4]:
				_mesh_box(body, Vector3(wx_s, fy, side_sign * 6.14), Vector3(2.15, 1.72, 0.10), frame_dark)
				_mesh_box(body, Vector3(wx_s, fy, side_sign * 6.18), Vector3(1.94, 1.52, 0.06), warm_win)
		# 正面每层 3 组大窗 + 阳台护栏
		for wz: float in [-3.95, 0.0, 3.95]:
			_mesh_box(body, Vector3(5.96, fy, wz), Vector3(0.12, 1.88, 2.65), frame_dark)
			var wmat: StandardMaterial3D = _make_window_cell_mat(win_atlas_tex, (fl * 3 + int(absf(wz))) % 4, fl % 3)
			_mesh_box(body, Vector3(6.02, fy, wz), Vector3(0.06, 1.68, 2.42), wmat)
			# 白色铝合金中梃与窗台
			_mesh_box(body, Vector3(6.06, fy, wz), Vector3(0.05, 1.72, 0.07), stone_trim)
			_mesh_box(body, Vector3(6.14, fy - 0.96, wz), Vector3(0.42, 0.12, 2.84), stone_trim)
			# 细腻阳台扶手栏杆
			_mesh_box(body, Vector3(6.32, fy - 0.54, wz), Vector3(0.06, 0.06, 2.74), stone_trim)
	# 顶部标志性南海滩阶梯 Art Deco 皇冠塔顶 + 顶部霓虹招牌
	_mesh_box(body, Vector3(0.0, 16.85, 0.0), Vector3(12.6, 0.42, 12.6), stone_trim)
	_mesh_box(body, Vector3(5.6, 17.75, 0.0), Vector3(1.4, 1.55, 8.6), deco_peach)
	_mesh_box(body, Vector3(5.6, 18.85, 0.0), Vector3(1.2, 1.05, 5.2), deco_cream)
	_mesh_box(body, Vector3(5.6, 19.65, 0.0), Vector3(1.0, 0.72, 2.4), deco_mint)
	_mesh_box(body, Vector3(6.34, 17.75, 0.0), Vector3(0.24, 1.48, 7.6), frame_dark)
	_mount_neon_atlas_panel(body, Vector3(6.48, 17.75, 0.0), Vector2(7.2, 1.38), 0, 0, false, 90.0, 2.5)
	_mesh_box(body, Vector3(6.24, 19.65, 0.0), Vector3(0.10, 0.65, 0.14), neon_pink)

	# 3. 室内精装陈设：大堂前台 + 钥匙柜 + 1986 标志性旋转粉红磁带存盘点 + 汤米套房大床/CRT电视/沙发/衣柜/军火库
	# (A) 前台接待柜台 (+2.2, +3.6) + 黄铜按铃 + 钥匙墙
	_static_box(body, Vector3(1.6, 0.54, 3.85), Vector3(3.4, 1.08, 0.88), teak_wood)
	_mesh_box(body, Vector3(1.6, 1.11, 3.85), Vector3(3.52, 0.08, 0.98), stone_trim)
	_mesh_box(body, Vector3(1.6, 1.22, 3.62), Vector3(0.16, 0.10, 0.16), brass_mat)
	_mesh_box(body, Vector3(1.6, 2.25, 5.42), Vector3(3.2, 1.55, 0.14), teak_wood)
	_mesh_box(body, Vector3(1.6, 2.25, 5.34), Vector3(2.9, 1.25, 0.06), _mat(Color(0.22, 0.16, 0.14), 0.5))
	# (B) 标志性罪恶都市旋转粉红存盘磁带 (Save Cassette) 悬浮于房间内侧
	_save_cassette = Node3D.new()
	_save_cassette.position = Vector3(-1.3, 1.32, -1.6)
	var cas_pink := _mat(Color(1.0, 0.34, 0.78), 0.18, 0.18, Color(1.0, 0.24, 0.72), 2.2)
	var cas_white := _mat(Color(0.98, 0.95, 0.98), 0.25, 0.05, Color(1.0, 0.85, 0.95), 0.8)
	_mesh_box(_save_cassette, Vector3.ZERO, Vector3(0.68, 0.44, 0.12), cas_pink)
	_mesh_box(_save_cassette, Vector3(0.0, 0.06, 0.065), Vector3(0.52, 0.18, 0.02), cas_white)
	_mesh_box(_save_cassette, Vector3(0.0, 0.06, -0.065), Vector3(0.52, 0.18, 0.02), cas_white)
	_mesh_box(_save_cassette, Vector3(-0.14, 0.06, 0.078), Vector3(0.10, 0.10, 0.02), frame_dark)
	_mesh_box(_save_cassette, Vector3(0.14, 0.06, 0.078), Vector3(0.10, 0.10, 0.02), frame_dark)
	add_child(_save_cassette)
	# 安全屋三处互动点（存盘磁带 / 衣柜 / 军火架）地面柔光环，一眼看清可互动位置
	var spot_rings: Array[Array] = [
		[Vector3(-1.3, 0.14, -1.6), Color(1.0, 0.34, 0.80)],
		[Vector3(-2.85, 0.14, 3.2), Color(0.22, 0.94, 0.98)],
		[Vector3(2.1, 0.14, -3.72), Color(1.0, 0.78, 0.26)],
	]
	for sr: Array in spot_rings:
		var ring_m := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.62
		tm.outer_radius = 0.74
		ring_m.mesh = tm
		ring_m.position = sr[0]
		ring_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var rcol: Color = sr[1]
		ring_m.material_override = _mat(rcol, 0.25, 0.05, rcol, 1.8)
		add_child(ring_m)

	# (C) 汤米精装四柱雕花柚木双人床 (-3.4, -3.2) + 蓬松圆枕 + 锥形黄铜床头暖灯 + 80年代木壳天线 CRT 电视 + 软包珊瑚沙发
	var bed_sheet := _mat(Color(0.16, 0.64, 0.70), 0.78, 0.02)
	var bed_throw := _mat(Color(0.92, 0.42, 0.50), 0.80, 0.02)
	var pillow_m := _mat(Color(0.97, 0.95, 0.92), 0.82, 0.0)
	var cushion_m := _mat(Color(0.90, 0.38, 0.48), 0.78, 0.02)
	var rug_outer := _mat(Color(0.16, 0.54, 0.58), 0.90, 0.0)
	var rug_inner := _mat(Color(0.92, 0.78, 0.66), 0.88, 0.0)
	# 卧室与会客区复古迈阿密几何编织地毯（暖色系不刺眼，自然压住地面亮斑）
	_mesh_box(body, Vector3(-2.1, 0.135, -0.8), Vector3(5.6, 0.02, 7.6), rug_outer)
	_mesh_box(body, Vector3(-2.1, 0.145, -0.8), Vector3(4.9, 0.02, 6.9), rug_inner)
	_mesh_box(body, Vector3(-2.1, 0.152, -0.8), Vector3(4.3, 0.02, 6.3), _mat(Color(0.95, 0.52, 0.56), 0.86, 0.0))
	_mesh_box(body, Vector3(-2.1, 0.158, -0.8), Vector3(3.8, 0.02, 5.8), rug_inner)

	# 柚木床架 + 四根车削木柱 + 软包床头板 + 厚实床垫 + 垂边珊瑚毯 + 饱满椭球枕头
	_static_box(body, Vector3(-3.4, 0.24, -3.2), Vector3(2.86, 0.36, 2.26), teak_wood)
	_mesh_box(body, Vector3(-4.74, 0.92, -3.2), Vector3(0.14, 1.38, 2.30), teak_wood)
	_mesh_box(body, Vector3(-4.65, 0.95, -3.2), Vector3(0.06, 0.96, 1.98), _mat(Color(0.94, 0.86, 0.76), 0.76, 0.02))
	for px_b: float in [-4.76, -2.02]:
		for pz_b: float in [-4.26, -2.14]:
			var post_h: float = 1.68 if px_b < -3.0 else 0.92
			_mesh_box(body, Vector3(px_b, post_h * 0.5 + 0.10, pz_b), Vector3(0.12, post_h, 0.12), teak_wood)
			_mesh_box(body, Vector3(px_b, post_h + 0.14, pz_b), Vector3(0.14, 0.10, 0.14), brass_mat)
	_mesh_box(body, Vector3(-3.36, 0.56, -3.2), Vector3(2.58, 0.30, 2.06), bed_sheet)
	_mesh_box(body, Vector3(-2.65, 0.59, -3.2), Vector3(1.18, 0.32, 2.12), bed_throw)
	for pz_p: float in [-3.72, -2.68]:
		var pil := MeshInstance3D.new()
		var psp := SphereMesh.new()
		psp.radius = 0.28
		psp.height = 0.56
		pil.mesh = psp
		pil.scale = Vector3(0.92, 0.38, 1.38)
		pil.position = Vector3(-4.24, 0.78, pz_p)
		pil.rotation_degrees.z = -14.0
		pil.material_override = pillow_m
		body.add_child(pil)

	# 雕花床头柜 + 黄铜拉手 + 经典 80 年代锥形布艺台灯
	_mesh_box(body, Vector3(-4.45, 0.38, -1.60), Vector3(0.60, 0.68, 0.60), teak_wood)
	_mesh_box(body, Vector3(-4.13, 0.48, -1.60), Vector3(0.04, 0.04, 0.18), brass_mat)
	_mesh_box(body, Vector3(-4.13, 0.24, -1.60), Vector3(0.04, 0.04, 0.18), brass_mat)
	var lamp_base := MeshInstance3D.new()
	var lb_c := CylinderMesh.new()
	lb_c.top_radius = 0.08
	lb_c.bottom_radius = 0.13
	lb_c.height = 0.26
	lamp_base.mesh = lb_c
	lamp_base.position = Vector3(-4.45, 0.85, -1.60)
	lamp_base.material_override = brass_mat
	body.add_child(lamp_base)
	var lamp_shade := MeshInstance3D.new()
	var ls_c := CylinderMesh.new()
	ls_c.top_radius = 0.11
	ls_c.bottom_radius = 0.23
	ls_c.height = 0.28
	lamp_shade.mesh = ls_c
	lamp_shade.position = Vector3(-4.45, 1.08, -1.60)
	lamp_shade.material_override = _mat(Color(1.0, 0.92, 0.74), 0.45, 0.0, Color(1.0, 0.80, 0.44), 1.65)
	body.add_child(lamp_shade)

	# 1986 迈阿密晚霞原版海报挂画（裁切自 billboards_atlas.png）
	_mesh_box(body, Vector3(-5.42, 2.25, -3.2), Vector3(0.08, 1.28, 1.98), brass_mat)
	var art_m := StandardMaterial3D.new()
	art_m.roughness = 0.34
	if ResourceLoader.exists("res://assets/textures/custom/billboards_atlas.png"):
		art_m.albedo_texture = load("res://assets/textures/custom/billboards_atlas.png") as Texture2D
		art_m.uv1_scale = Vector3(0.5, 0.5, 1.0)
		art_m.uv1_offset = Vector3(0.0, 0.0, 0.0)
	else:
		art_m.albedo_color = Color(0.98, 0.48, 0.68)
	var art_q := MeshInstance3D.new()
	var aqm := QuadMesh.new()
	aqm.size = Vector2(1.80, 1.10)
	art_q.mesh = aqm
	art_q.position = Vector3(-5.36, 2.25, -3.2)
	art_q.rotation_degrees.y = 90.0
	art_q.material_override = art_m
	body.add_child(art_q)

	# 80年代胡桃木壳旋钮 CRT 电视机 + V形镀铬兔耳天线 + 播映中罪恶都市节目画面
	_mesh_box(body, Vector3(-0.35, 0.38, -5.05), Vector3(1.42, 0.72, 0.64), teak_wood)
	_mesh_box(body, Vector3(-0.35, 0.75, -5.05), Vector3(1.48, 0.05, 0.68), stone_trim)
	_mesh_box(body, Vector3(-0.35, 1.08, -5.05), Vector3(0.90, 0.66, 0.56), teak_wood)
	_mesh_box(body, Vector3(-0.35, 1.08, -4.76), Vector3(0.80, 0.56, 0.04), frame_dark)
	var tv_m := StandardMaterial3D.new()
	tv_m.roughness = 0.14
	if ResourceLoader.exists("res://assets/textures/custom/billboards_atlas.png"):
		var tv_tex := load("res://assets/textures/custom/billboards_atlas.png") as Texture2D
		tv_m.albedo_texture = tv_tex
		tv_m.uv1_scale = Vector3(0.5, 0.5, 1.0)
		tv_m.uv1_offset = Vector3(0.5, 0.0, 0.0)
		tv_m.emission_enabled = true
		tv_m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		tv_m.emission_texture = tv_tex
		tv_m.emission = Color(0.95, 0.96, 1.0)
		tv_m.emission_energy_multiplier = 0.95
	else:
		tv_m.albedo_color = Color(0.18, 0.52, 0.68)
	var tv_scr := MeshInstance3D.new()
	var tqm := QuadMesh.new()
	tqm.size = Vector2(0.60, 0.44)
	tv_scr.mesh = tqm
	tv_scr.position = Vector3(-0.42, 1.08, -4.73)
	tv_scr.material_override = tv_m
	body.add_child(tv_scr)
	# 电视右侧镀铬频道旋钮 + 顶部 V 形兔耳天线
	for ky: float in [1.20, 1.06, 0.92]:
		_mesh_box(body, Vector3(-0.02, ky, -4.73), Vector3(0.06, 0.06, 0.04), brass_mat)
	for ant_s: float in [-1.0, 1.0]:
		var ant := _mesh_box(body, Vector3(-0.35 + ant_s * 0.18, 1.62, -5.05), Vector3(0.018, 0.52, 0.018), brass_mat)
		ant.rotation_degrees.z = -ant_s * 34.0

	# 立体软包 Art Deco 珊瑚粉双人沙发（木腿 + 左右扶手 + 独立分体座垫/靠背 + 薄荷抱枕）+ 黄铜玻璃茶几
	_mesh_box(body, Vector3(-2.62, 0.24, 0.45), Vector3(0.92, 0.18, 2.06), teak_wood)
	for arm_z: float in [-0.52, 1.42]:
		_mesh_box(body, Vector3(-2.62, 0.54, arm_z), Vector3(0.94, 0.48, 0.24), cushion_m)
	for cz_s: float in [0.02, 0.88]:
		_mesh_box(body, Vector3(-2.52, 0.42, cz_s), Vector3(0.76, 0.20, 0.80), cushion_m)
		var back_c := _mesh_box(body, Vector3(-2.96, 0.78, cz_s), Vector3(0.24, 0.54, 0.80), cushion_m)
		back_c.rotation_degrees.z = -10.0
	var throw_p := _mesh_box(body, Vector3(-2.74, 0.64, -0.24), Vector3(0.14, 0.34, 0.34), deco_mint)
	throw_p.rotation_degrees = Vector3(12.0, 22.0, -14.0)
	# 黄铜腿玻璃茶几 + 80 年代时尚杂志
	for lx_t: float in [-1.74, -1.14]:
		for lz_t: float in [-0.04, 0.94]:
			_mesh_box(body, Vector3(lx_t, 0.24, lz_t), Vector3(0.05, 0.40, 0.05), brass_mat)
	_mesh_box(body, Vector3(-1.44, 0.44, 0.45), Vector3(0.76, 0.04, 1.18), brass_mat)
	_mesh_box(body, Vector3(-1.44, 0.46, 0.45), Vector3(0.68, 0.03, 1.10), glass_mat)
	_mesh_box(body, Vector3(-1.44, 0.485, 0.32), Vector3(0.24, 0.02, 0.32), _mat(Color(0.96, 0.34, 0.68), 0.45))

	# (D) 换装穿衣镜百叶门大衣柜 (-4.2, +3.2)
	_static_box(body, Vector3(-4.4, 1.25, 3.2), Vector3(1.05, 2.4, 2.4), teak_wood)
	_mesh_box(body, Vector3(-4.4, 2.48, 3.2), Vector3(1.16, 0.12, 2.52), teak_wood)
	_mesh_box(body, Vector3(-3.86, 1.30, 3.2), Vector3(0.06, 1.98, 1.06), brass_mat)
	_mesh_box(body, Vector3(-3.83, 1.30, 3.2), Vector3(0.04, 1.86, 0.94), _mat(Color(0.72, 0.86, 0.94), 0.06, 0.82))
	_mesh_box(body, Vector3(-3.82, 1.30, 2.42), Vector3(0.05, 0.22, 0.04), brass_mat)
	_mesh_box(body, Vector3(-3.82, 1.30, 3.98), Vector3(0.05, 0.22, 0.04), brass_mat)

	# (E) 安全屋军火架 (+2.1, -5.0)
	_static_box(body, Vector3(2.1, 1.10, -5.05), Vector3(2.5, 2.1, 0.62), frame_dark)
	_mesh_box(body, Vector3(2.1, 1.86, -4.70), Vector3(2.2, 0.08, 0.06), cyan_neon)
	for gy: float in [0.75, 1.18, 1.56]:
		_mesh_box(body, Vector3(2.1, gy, -4.72), Vector3(1.45, 0.09, 0.08), _mat(Color(0.32, 0.35, 0.40), 0.26, 0.84))

	# 室内两盆热带龟背竹/棕榈
	for ip: Vector3 in [Vector3(-4.8, 0.12, 0.4), Vector3(4.5, 0.12, -4.6)]:
		var in_palm: Node3D = AssetLibrary.instantiate_by_height("res://assets/models/nature/potted_palm.glb", 1.85, ip.x * 20.0, true, 0.02)
		if in_palm != null:
			in_palm.position = ip
			add_child(in_palm)

	# 温暖 1986 迈阿密酒店大堂主灯 + 柔光补灯
	var room_light := OmniLight3D.new()
	room_light.light_color = Color(1.0, 0.86, 0.72)
	room_light.light_energy = 2.45
	room_light.omni_range = 14.5
	room_light.shadow_enabled = false
	room_light.position = Vector3(0.0, 3.65, 0.0)
	add_child(room_light)


func _mount_neon_atlas_panel(parent: Node3D, pos: Vector3, sz: Vector2, col_idx: int, row_idx: int, use_atlas_2: bool = false, rot_y_deg: float = 90.0, emis_energy: float = 1.45) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = sz
	mi.mesh = qm
	mi.position = pos
	mi.rotation_degrees.y = rot_y_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var alb_path: String = "res://assets/textures/custom/neon_signs_atlas_2.png" if use_atlas_2 else "res://assets/textures/custom/neon_signs_atlas.png"
	var em_path: String = "res://assets/textures/custom/neon_signs_emissive_2.png" if use_atlas_2 else "res://assets/textures/custom/neon_signs_emissive.png"
	var mat := StandardMaterial3D.new()
	mat.roughness = 0.32
	mat.metallic = 0.12
	mat.uv1_scale = Vector3(0.5, 0.25, 1.0)
	mat.uv1_offset = Vector3(float(col_idx) * 0.5, float(row_idx) * 0.25, 0.0)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if ResourceLoader.exists(alb_path):
		mat.albedo_texture = load(alb_path) as Texture2D
	if ResourceLoader.exists(em_path):
		mat.emission_enabled = true
		mat.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		mat.emission_texture = load(em_path) as Texture2D
		mat.emission = Color.WHITE
		mat.emission_energy_multiplier = clampf(emis_energy * 0.62, 0.85, 1.45)
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _stucco_mat(col: Color, rough: float = 0.72) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = 0.02
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(0.32, 0.32, 0.32)
	if ResourceLoader.exists("res://assets/textures/white_stucco_02/nor_gl.png"):
		m.normal_enabled = true
		m.normal_texture = load("res://assets/textures/white_stucco_02/nor_gl.png") as Texture2D
		m.normal_scale = 0.55
	return m


func _make_window_cell_mat(atlas: Texture2D, cx: int, cy: int) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.roughness = 0.14
	mat.metallic = 0.16
	if atlas != null:
		mat.albedo_texture = atlas
		mat.albedo_color = Color(0.92, 0.90, 0.88)
		mat.uv1_scale = Vector3(0.25, 0.25, 1.0)
		mat.uv1_offset = Vector3(float(cx % 4) * 0.25, float(cy % 4) * 0.25, 0.0)
		mat.emission_enabled = true
		mat.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		mat.emission_texture = atlas
		mat.emission = Color(1.0, 0.90, 0.78)
		mat.emission_energy_multiplier = 0.42
	else:
		mat.albedo_color = Color(0.86, 0.78, 0.66)
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.84, 0.56)
		mat.emission_energy_multiplier = 0.35
	return mat


func _static_box(body: StaticBody3D, pos: Vector3, sz: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	mi.material_override = mat
	body.add_child(mi)

	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	cs.position = pos
	body.add_child(cs)


func _mesh_box(parent: Node3D, pos: Vector3, sz: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _mat(col: Color, rough: float = 0.65, metal: float = 0.05, emis: Color = Color.BLACK, emis_e: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if emis_e > 0.0:
		m.emission_enabled = true
		m.emission = emis
		m.emission_energy_multiplier = emis_e
	return m


class CctvTargetBody extends StaticBody3D:
	var owner_building: InteriorBuilding = null

	func build_cctv_nodes() -> void:
		collision_layer = 16
		add_to_group("damageable")
		var cs := CollisionShape3D.new()
		var ss := SphereShape3D.new()
		ss.radius = 0.42
		cs.shape = ss
		add_child(cs)

		var head := Node3D.new()
		add_child(head)
		if owner_building != null:
			owner_building.cctv_head = head

		var cam_box := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.28, 0.18, 0.42)
		cam_box.mesh = bm
		var body_m := StandardMaterial3D.new()
		body_m.albedo_color = Color(0.85, 0.88, 0.92)
		cam_box.material_override = body_m
		head.add_child(cam_box)

		var led := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.065
		sm.height = 0.13
		led.mesh = sm
		led.position = Vector3(0.0, 0.0, 0.22)
		var lmat := StandardMaterial3D.new()
		lmat.albedo_color = Color(1.0, 0.12, 0.16)
		lmat.emission_enabled = true
		lmat.emission = Color(1.0, 0.10, 0.14)
		lmat.emission_energy_multiplier = 4.5
		led.material_override = lmat
		head.add_child(led)
		if owner_building != null:
			owner_building.cctv_lens_mat = lmat

	func apply_damage(_amount: float, _hit_pos: Vector3 = Vector3.ZERO, _attacker: Node = null) -> void:
		if owner_building != null:
			owner_building.on_cctv_shot()

extends CharacterBody3D
class_name NpcActor
## 罪恶都市街头市民、帮派成员、店员与执法单位 AI

var role: String = "civ" # civ, gang, police, swat, clerk
var faction: String = "civ"
var mission_tag: String = ""
var max_hp: float = 100.0
var hp: float = 100.0
var armor: float = 0.0
var is_dead: bool = false
var was_killed_by_headshot: bool = false
var was_killed_by_vehicle: bool = false
var was_killed_by_player: bool = false
var was_killed_by_driveby: bool = false

var visuals: CharacterVisuals = null
var ai_state: String = "wander" # wander, flee, brawl, driver_argue, combat, clerk_idle, clerk_hands_up, club_dance, indoor_stroll
var _indoor_patrol_a: Vector3 = Vector3.ZERO
var _indoor_patrol_b: Vector3 = Vector3.ZERO
var _indoor_patrol_to_b: bool = true
var _dance_base_yaw: float = 0.0
var ped_stat: Dictionary = {}
var ped_type: String = "CIVMALE"
var voice_group: String = "man"
static var _sunbathe_towel_quad: QuadMesh = null


static func clear_cache() -> void:
	_sunbathe_towel_quad = null
var _shopping_bag_node: Node3D = null
var _seed_val: int = 0
var _combat_enemy: Node3D = null
var _provoked_by_player: bool = false
var _turf_stare_timer: float = 0.0

var _wander_yaw: float = 0.0
var _state_timer: float = 2.0
var _fire_timer: float = 0.8
var _strafe_sign: float = 1.0
var _leg_cripple_timer: float = 0.0

var _ped_route_ready: bool = false
var _walk_dir: float = 1.0
var _personal_offset: float = 0.0
var _crossing_active: bool = false
var _waiting_at_light: bool = false
var _wait_facing_yaw: float = 0.0
var _wall_block_timer: float = 0.0

var _bark_timer: float = 0.0
var _voice_cd: float = 0.0
var _melee_cd: float = 0.0
var _pending_melee_timer: float = 0.0
var _pending_melee_target: Node3D = null
var _pending_melee_finisher: bool = false
var _pending_melee_dmg: float = 6.0
var _pending_melee_reach: float = 1.26
var _pending_melee_hit_sfx: String = "fist_hit"

static var _s_foot_spike_cd_msec: int = 0
var _argue_elapsed: float = 0.0
var _police_arrest_timer: float = 0.0
var _last_hit_from_vehicle: bool = false
var _last_hit_zone: String = ""
var _sunbathe_elapsed: float = 0.0
var _in_melee_hit: bool = false
var _force_melee_knockdown: bool = false
var _knockdown_timer: float = 0.0
var _veh_hit_cd: float = 0.0
var _walk_speed_mult: float = 1.0
var _dodge_timer: float = 0.0
var _dodge_vel: Vector3 = Vector3.ZERO
var _evade_stage: String = ""
var _evade_elapsed: float = 0.0
var _evade_dur: float = 0.0
var _evade_facing_yaw: float = 0.0
var _evade_move_dir: Vector3 = Vector3.ZERO
var _burn_timer: float = 0.0
var _cough_timer: float = 0.0
var _cough_bark_cd: float = 0.0
var _burn_dot_cd: float = 0.0
var _burn_fx_cd: float = 0.0
var _burn_attacker: Node = null
var _burn_light: OmniLight3D = null
var _custom_visual_preset: String = ""
var _zone_ped_spec: Dictionary = {}
var ped_code: String = ""
var anim_group: String = ""
var _evade_threat_pos: Vector3 = Vector3.ZERO
var _evade_cd: float = 0.0
var _bump_cd: float = 0.0
var _bump_count: int = 0
var _aim_panic_cd: float = 0.0
var _horn_react_cd: float = 0.0
var _npc_mag_ammo: int = 8
var _npc_mag_max: int = 8
var _npc_reload_timer: float = 0.0
var _npc_reload_max: float = 1.35
var _tactical_crouch: bool = false
var _combat_aim_pitch: float = 0.0
var _npc_melee_combo: int = 0
var _npc_turn_bank: float = 0.0
var _npc_was_on_floor: bool = true
var _npc_prev_vy: float = 0.0
var _ped_cower_timer: float = 0.0
var _flee_origin: Vector3 = Vector3.ZERO
var _combat_bark_cd: float = 0.0
var _combat_los_ok: bool = false
var _combat_los_cd: float = 0.0
var _idle_stop_timer: float = 0.0
var _idle_pause_cd: float = 12.0
var _idle_gesture_kind: String = "idle_time"
var _seat_phase: String = ""
var _seat_phase_timer: float = 0.0
var _roadblock_post: bool = false
var _roadblock_anchor: Vector3 = Vector3.ZERO
var _vc_ped_cur: int = -1
var _vc_ped_next: int = -1
var _vc_ped_cross: int = 0
var _cop_sidearm: String = "pistol"
var carried_cash: int = 0
var in_vehicle: bool = false
var _carried_weapons: Dictionary = {}
var _cheat_granted_weapon: String = ""
var is_street_criminal: bool = false
var _good_citizen_paid: bool = false
var _chased_criminal: NpcActor = null
var _cpr_target: NpcActor = null
var _cpr_timer: float = 0.0
var _cpr_claimed: bool = false
var is_prostitute: bool = false
var _prostitute_car: VehicleActor = null
var _prostitute_wait_timer: float = 0.0
var _prostitute_tick_cd: float = 0.0
var _prostitute_healed: bool = false
var _ride_vehicle: VehicleActor = null
var _ride_seat_idx: int = 1
var _ride_exit_on_player_leave: bool = true
var _hop_in_wait_timer: float = 0.0
var _sunbathe_towel: MeshInstance3D = null


func bind_vc_ped_link(cur_id: int, next_id: int, cross_flag: int = 0) -> void:
	_vc_ped_cur = cur_id
	_vc_ped_next = next_id
	_vc_ped_cross = cross_flag


func preconfigure_zone_ped(spec: Dictionary) -> void:
	_zone_ped_spec = spec
	ped_code = String(spec.get("code", ""))
	anim_group = String(spec.get("anim_group", ""))
	if spec.has("model"):
		_custom_visual_preset = String(spec["model"])


func _play_voice(event_key: String, force: bool = false) -> void:
	if not force and _voice_cd > 0.0:
		return
	var is_fem: bool = visuals != null and is_instance_valid(visuals) and visuals._is_female_rig
	AudioManager.play_npc_voice(role, faction, is_fem, event_key, global_position, force, ped_code)
	_voice_cd = 0.55 if force else randf_range(1.35, 2.45)


func setup_npc(npc_role: String, seed_val: int = 0, tag: String = "") -> void:
	_seed_val = seed_val
	mission_tag = tag
	role = npc_role
	collision_layer = 8
	collision_mask = 1 | 2 | 4 | 8 | 16
	add_to_group("npcs")
	add_to_group("damageable")

	if npc_role in ["fbi", "army"]:
		role = "swat"
		faction = npc_role
	elif npc_role == "vice_squad":
		role = "police"
		faction = "vice_squad"
	elif npc_role in ["medic", "fireman", "skater"]:
		role = "civ"
		faction = npc_role
	elif npc_role == "prostitute":
		role = "civ"
		faction = "civ"
		is_prostitute = true
		_custom_visual_preset = "female_civ"
	elif npc_role == "security":
		role = "gang"
		faction = "security"
	elif npc_role == "vercetti_gang":
		role = "gang"
		faction = "vercetti_gang"
	elif npc_role in [
		"sonny", "cortez", "mercedes", "phil", "hilary", "cam", "umberto", "lance", "ken",
		"ricardo_diaz", "candy", "jezz", "dick", "percy", "mitch_baker", "avery", "auntie_poulet",
		"kent_paul", "steve_scott", "doris", "maude", "ernest_kelly", "gonzalez", "alex_shrub",
		"bj_smith", "pastor_richards", "chef", "psycho", "pizza_worker", "burger_clerk",
		"shopkeeper", "courier", "stripper1", "stripper2"
	]:
		_custom_visual_preset = npc_role
		role = "gang" if npc_role in ["sonny", "ricardo_diaz", "phil", "cam", "umberto", "lance", "mitch_baker", "gonzalez", "psycho"] else "civ"
		faction = "forelli" if npc_role == "sonny" else ("diaz_cartel" if npc_role == "ricardo_diaz" else ("bikers" if npc_role == "mitch_baker" else "civ"))
	elif not _zone_ped_spec.is_empty():
		faction = String(_zone_ped_spec.get("faction", "civ"))
		if tag == "":
			if PedFactionData.is_gang_faction(faction):
				role = "gang"
			elif faction == "army":
				role = "swat"
			elif faction == "police":
				role = "police"
	elif role == "gang":
		faction = PedFactionData.pick_district_faction(GameState.current_district, GameState.is_property_owned("vercetti_estate"))
		if not PedFactionData.is_gang_faction(faction):
			faction = "sharks"
		if tag != "" and faction == "vercetti_gang":
			faction = "forelli"
	elif npc_role == "police_patrol":
		role = "police"
		faction = "police"
	elif npc_role == "vice_squad":
		role = "police"
		faction = "vice_squad"
	elif npc_role == "swat_unit":
		role = "swat"
		faction = "swat"
	elif npc_role == "fbi":
		role = "swat"
		faction = "fbi"
	elif npc_role == "army":
		role = "swat"
		faction = "army"
	elif role == "police":
		faction = "vice_squad" if (GameState.wanted_level == 3 and tag == "undercover") else "police"
	elif role == "swat":
		faction = "army" if GameState.wanted_level >= 6 else ("fbi" if GameState.wanted_level == 5 else "swat")
	elif role == "clerk":
		faction = "civ"
	else:
		faction = PedFactionData.pick_district_faction(GameState.current_district, GameState.is_property_owned("vercetti_estate"))
		if tag == "":
			if PedFactionData.is_gang_faction(faction):
				role = "gang"
			elif faction == "army":
				role = "swat"

	if role in ["police", "swat"]:
		add_to_group("police_units")
	elif role == "gang":
		if faction == "vercetti_gang" and (tag == "" or tag == "mansion_bodyguard" or tag.begins_with("ally_")):
			add_to_group("player_allies")
		else:
			add_to_group("enemies")
			if tag != "":
				_provoked_by_player = true

	if ped_code in ["HFYPRO", "BFYPRO", "WFYPRO"]:
		is_prostitute = true
	var f_spec: Dictionary = PedFactionData.get_faction(faction)
	max_hp = float(f_spec.get("hp", 100.0)) if role != "clerk" else 100.0
	hp = max_hp
	armor = float(f_spec.get("armor", 0.0)) if role != "clerk" else 0.0

	safe_margin = 0.02
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.41
	cap.height = 1.76
	cs.shape = cap
	cs.position = Vector3(0.0, 0.88, 0.0)
	add_child(cs)

	visuals = CharacterVisuals.new()
	add_child(visuals)
	var style_preset: String = _custom_visual_preset if _custom_visual_preset != "" else PedFactionData.faction_to_visual_preset(role, faction)
	visuals.setup_style(style_preset, seed_val)
	if npc_role == "skater" and visuals != null:
		visuals.set_anim_group("skate")
	elif anim_group != "" and visuals.has_method("set_anim_group"):
		visuals.call("set_anim_group", anim_group)
	AssetLibrary.apply_visibility_range(visuals, 108.0)

	if not _zone_ped_spec.is_empty():
		ped_stat = PedFactionData.resolve_ped_stat_from_ide(String(_zone_ped_spec.get("stat", "")), role, faction, visuals._is_female_rig, seed_val)
		ped_type = PedFactionData.resolve_ped_type(String(_zone_ped_spec.get("pedtype", "")), role, faction, visuals._is_female_rig, is_street_criminal)
		voice_group = String(_zone_ped_spec.get("voice_group", "woman" if visuals._is_female_rig else "man"))
	else:
		ped_stat = PedFactionData.resolve_ped_stat_from_ide("", role, faction, visuals._is_female_rig, seed_val)
		ped_type = PedFactionData.resolve_ped_type("", role, faction, visuals._is_female_rig, is_street_criminal)
		voice_group = "woman" if visuals._is_female_rig else "man"
	if is_prostitute:
		ped_type = "PROSTITUTE"
	if bool(ped_stat.get("shopping_bags", false)) and role == "civ":
		_attach_shopping_bags(seed_val)
	_init_carried_cash(seed_val)
	_equip_initial_loadout(seed_val, tag)

	_wander_yaw = randf() * TAU
	_strafe_sign = 1.0 if (seed_val % 2 == 0) else -1.0
	_fire_timer = randf_range(0.45, 1.15)
	_walk_dir = 1.0 if (seed_val % 2 == 0) else -1.0
	_personal_offset = clampf(float((seed_val % 5) - 2) * 0.22, -0.45, 0.45)
	_walk_speed_mult = randf_range(0.86, 1.16) * float(f_spec.get("speed_mult", 1.0))
	_idle_pause_cd = randf_range(8.0, 24.0)
	_combat_bark_cd = randf_range(0.8, 2.8)


func _attach_shopping_bags(seed_val: int) -> void:
	if visuals == null or not is_instance_valid(visuals):
		return
	if _shopping_bag_node != null and is_instance_valid(_shopping_bag_node):
		_shopping_bag_node.queue_free()
	var bag_root := Node3D.new()
	bag_root.name = "ShoppingBagProp"
	var bag_mat := StandardMaterial3D.new()
	var palette: Array[Color] = [
		Color(0.96, 0.42, 0.64),
		Color(0.22, 0.78, 0.86),
		Color(0.94, 0.82, 0.42),
		Color(0.86, 0.80, 0.70),
	]
	bag_mat.albedo_color = palette[absi(seed_val) % palette.size()]
	bag_mat.roughness = 0.72
	var bag_mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.11, 0.28, 0.24)
	bag_mi.mesh = bm
	bag_mi.material_override = bag_mat
	bag_mi.position = Vector3(-0.27, 0.66, 0.04)
	bag_root.add_child(bag_mi)
	visuals.add_child(bag_root)
	_shopping_bag_node = bag_root


func _is_public_service_unit() -> bool:
	return role in ["police", "swat"] or faction in ["police", "vice_squad", "swat", "fbi", "army", "medic", "fireman"]


func _init_carried_cash(seed_val: int) -> void:
	if _is_public_service_unit():
		carried_cash = 0
		return
	var s: int = absi(seed_val)
	var amt: int = randi() % 25
	if amt == 23:
		amt = 400
	var is_affluent: bool = (
		faction == "golfer"
		or role == "clerk"
		or (faction == "beach_tourist" and (s % 3 == 0))
		or (faction in ["diaz_cartel", "forelli"] and (s % 4 == 0))
		or (role == "civ" and faction == "civ" and (s % 8 == 0))
	)
	if is_affluent:
		amt += 20 + (randi() % 50) * 20
	carried_cash = amt


func _equip_initial_loadout(seed_val: int, tag: String) -> void:
	if visuals == null:
		return
	_carried_weapons.clear()
	var s: int = absi(seed_val)
	if role == "gang":
		var f_weps: Array = PedFactionData.get_faction(faction).get("weapons", ["pistol"])
		if faction == "vercetti_gang" and GameState.completed_missions.has("cop_land"):
			f_weps = ["uzi"]
		var g_wep: String = "pistol"
		if tag != "":
			g_wep = String(f_weps[s % f_weps.size()]) if not f_weps.is_empty() else "pistol"
			if not CharacterVisuals._is_firearm_weapon(g_wep):
				g_wep = "pistol"
		else:
			g_wep = String(f_weps[s % f_weps.size()]) if not f_weps.is_empty() else "pistol"
		visuals.set_visible_weapon(g_wep)
		if g_wep != "fists":
			_carried_weapons[g_wep] = WeaponCatalog.get_ped_initial_ammo(g_wep)
		_npc_mag_max = 18 if g_wep in ["smg", "uzi", "tec9", "mp5", "carbine", "ruger"] else 8
		_npc_mag_ammo = _npc_mag_max
		ai_state = "combat" if tag != "" else "wander"
	elif role == "police":
		if faction == "vice_squad":
			_cop_sidearm = "uzi" if (s % 2 == 0) else "mp5"
		else:
			_cop_sidearm = "shotgun" if (s % 4 == 0 and GameState.wanted_level >= 3) else "pistol"
			_carried_weapons["nightstick"] = 1
		_carried_weapons[_cop_sidearm] = WeaponCatalog.get_ped_initial_ammo(_cop_sidearm)
		var init_cop_wep: String = "nightstick" if (faction == "police" and GameState.wanted_level <= 1) else _cop_sidearm
		visuals.set_visible_weapon(init_cop_wep)
		_npc_mag_max = 6 if _cop_sidearm == "shotgun" else (16 if _cop_sidearm in ["uzi", "mp5"] else 9)
		_npc_mag_ammo = _npc_mag_max
		_tactical_crouch = (s % 3 == 0)
		ai_state = "combat" if GameState.wanted_level > 0 else "wander"
	elif role == "swat":
		var sw_wep: String = "carbine" if faction in ["fbi", "army"] else ("shotgun" if (s % 4 == 0) else "mp5")
		visuals.set_visible_weapon(sw_wep)
		_carried_weapons[sw_wep] = WeaponCatalog.get_ped_initial_ammo(sw_wep)
		_npc_mag_max = 30 if faction == "army" else (6 if sw_wep == "shotgun" else 20)
		_npc_mag_ammo = _npc_mag_max
		_tactical_crouch = (s % 2 == 0)
		ai_state = "combat" if (GameState.wanted_level > 0 or tag != "") else "wander"
	elif role == "clerk":
		visuals.set_visible_weapon("fists")
		ai_state = "clerk_idle"
	else:
		var civ_wep: String = "fists"
		if faction == "golfer" and (s % 2 == 0):
			civ_wep = "golf_club"
		elif faction == "dockworker" and (s % 3 == 0):
			civ_wep = "hammer"
		visuals.set_visible_weapon(civ_wep)
		if civ_wep != "fists":
			_carried_weapons[civ_wep] = 1
		ai_state = "wander"
		sync_cheat_ped_state()


func sync_cheat_ped_state() -> void:
	if is_dead or visuals == null or not is_instance_valid(visuals) or role == "clerk":
		return
	if role == "civ":
		var is_fem: bool = visuals._is_female_rig
		var want_gun: String = ""
		if is_fem and GameState.female_peds_armed_cheat:
			want_gun = "carbine"
		elif GameState.peds_armed_cheat:
			var pool: Array[String] = ["pistol", "chromegun", "tec9", "smg", "carbine", "ruger"]
			want_gun = pool[absi(_seed_val) % pool.size()]
		if want_gun != "":
			if _get_active_weapon_id() != want_gun:
				_cheat_granted_weapon = want_gun
				_carried_weapons[want_gun] = WeaponCatalog.get_ped_initial_ammo(want_gun)
				_npc_mag_max = maxi(6, int(WeaponCatalog.get_by_id(want_gun).get("clip_size", 15)))
				_npc_mag_ammo = _npc_mag_max
				visuals.set_visible_weapon(want_gun)
		elif _cheat_granted_weapon != "" and ai_state != "combat":
			_carried_weapons.erase(_cheat_granted_weapon)
			_cheat_granted_weapon = ""
			visuals.set_visible_weapon("fists")
	if role in ["civ", "gang"] and mission_tag == "":
		if GameState.peds_attack_player_cheat and GameState.player != null and is_instance_valid(GameState.player):
			if global_position.distance_to(GameState.player.global_position) < 36.0:
				_combat_enemy = GameState.player
				ai_state = "combat" if _has_active_firearm() else "brawl"
				_state_timer = maxf(_state_timer, 8.0)
		elif GameState.ped_riot_cheat and ai_state not in ["combat", "brawl"]:
			ai_state = "combat" if _has_active_firearm() else "brawl"
			_state_timer = maxf(_state_timer, 10.0)


func configure_driver_profile(vehicle_type: String) -> void:
	var vt: String = vehicle_type.to_lower()
	if visuals != null and is_instance_valid(visuals):
		var force_male: bool = (
			vt.find("taxi") >= 0 or vt.find("cabbie") >= 0 or vt.find("kaufman") >= 0
			or vt.find("zebra") >= 0 or vt.find("truck") >= 0 or vt.find("trash") >= 0
			or vt.find("flatbed") >= 0 or vt.find("yankee") >= 0 or vt.find("mule") >= 0
		)
		if force_male and visuals._is_female_rig:
			visuals.setup_style("male_civ", _seed_val)
			visuals.set_visible_weapon("fists")
		ped_stat = PedFactionData.resolve_ped_stat(role, faction, visuals._is_female_rig, vehicle_type, _seed_val)
	if not _is_public_service_unit() and (vt.find("taxi") >= 0 or vt.find("cabbie") >= 0 or vt.find("kaufman") >= 0 or vt.find("zebra") >= 0):
		carried_cash = maxi(carried_cash, 25 + (randi() % 12) * 15)


func _is_player_holding_gun(player_ref: CharacterBody3D) -> bool:
	if player_ref == null or not is_instance_valid(player_ref):
		return false
	var w_idx: int = int(player_ref.get("weapon_index"))
	var w_cfg: Dictionary = WeaponCatalog.get_by_index(w_idx)
	var cat: String = String(w_cfg.get("category", "melee"))
	return cat != "melee"


func _is_player_aiming_gun(player_ref: CharacterBody3D) -> bool:
	if not _is_player_holding_gun(player_ref):
		return false
	return player_ref.has_method("is_reticle_visible") and bool(player_ref.call("is_reticle_visible"))


func _get_active_weapon_id() -> String:
	return visuals._active_weapon_id if (visuals != null and is_instance_valid(visuals)) else "fists"


func _has_active_firearm() -> bool:
	return CharacterVisuals._is_firearm_weapon(_get_active_weapon_id())


func _get_melee_engage_range() -> float:
	var wid: String = _get_active_weapon_id()
	if wid in ["baseball_bat", "golf_club", "katana", "machete", "chainsaw"]:
		return 1.38
	elif wid in ["nightstick", "hammer", "cleaver", "knife", "screwdriver"]:
		return 1.22
	return 1.02


func _get_melee_hit_reach() -> float:
	var wid: String = _get_active_weapon_id()
	if wid in ["baseball_bat", "golf_club", "katana", "machete", "chainsaw"]:
		return 1.66
	elif wid in ["nightstick", "hammer", "cleaver", "knife", "screwdriver"]:
		return 1.44
	return 1.26


func _get_melee_swing_style(combo_idx: int) -> String:
	var wid: String = _get_active_weapon_id()
	match wid:
		"baseball_bat", "golf_club":
			return "bat"
		"nightstick", "hammer":
			return "club"
		"knife", "screwdriver":
			return "stab"
		"cleaver", "machete":
			return "chop"
		"katana":
			return "katana"
		"chainsaw":
			return "chainsaw"
		_:
			if combo_idx == 2 and bool(ped_stat.get("can_roundhouse", false)):
				return "fight_bkick_l"
			if combo_idx == 2 and bool(ped_stat.get("can_kick", false)):
				return "kick"
			if combo_idx == 1 and bool(ped_stat.get("can_knee_head", false)) and randf() < 0.35:
				return "knee"
			return "jab" if combo_idx == 0 else "hook"


func _start_npc_melee_swing(target_node: Node3D) -> void:
	if visuals == null or not is_instance_valid(visuals) or target_node == null or not is_instance_valid(target_node):
		return
	var st_flags: int = int(ped_stat.get("flags", 0))
	var punch_only: bool = (bool(ped_stat.get("punch_only", false)) or (st_flags & 1) != 0) and _get_active_weapon_id() == "fists"
	var max_combo: int = 2 if punch_only else 3
	var swing_idx: int = _npc_melee_combo % max_combo
	var is_finisher: bool = (not punch_only and swing_idx == 2)
	var style: String = _get_melee_swing_style(swing_idx)
	_npc_melee_combo = (_npc_melee_combo + 1) % max_combo
	var atk_rate_stat: float = clampf(0.82 + float(ped_stat.get("heading_change_rate", 7.5)) * 0.02 + float(ped_stat.get("attack_strength", 1.0)) * 0.10, 0.72, 1.55)
	_melee_cd = (randf_range(0.62, 0.84) if not is_finisher else randf_range(0.92, 1.18)) / atk_rate_stat
	visuals.trigger_melee_swing(swing_idx, style)

	var wid: String = _get_active_weapon_id()
	var atk_mult: float = clampf(float(ped_stat.get("attack_strength", ped_stat.get("attack_mult", 1.0))), 0.25, 3.0)
	var base_dmg: float = 4.6
	var swing_sfx: String = "melee_swing"
	_pending_melee_hit_sfx = "fist_hit"
	if wid == "golf_club":
		base_dmg = 12.0
		swing_sfx = "golf_club"
		_pending_melee_hit_sfx = "golf_hit"
	elif wid == "baseball_bat":
		base_dmg = 12.0
		swing_sfx = "bat_swing"
		_pending_melee_hit_sfx = "bat_hit"
	elif wid in ["nightstick", "hammer"]:
		base_dmg = 10.5
		swing_sfx = "bat_swing"
		_pending_melee_hit_sfx = "bat_hit"
	elif wid in ["knife", "screwdriver", "cleaver", "machete", "katana"]:
		base_dmg = 14.0 if wid != "katana" else 18.0
		swing_sfx = "knife" if wid in ["knife", "screwdriver", "cleaver"] else "katana"
		_pending_melee_hit_sfx = "blade_hit"
	elif wid == "chainsaw":
		base_dmg = 18.0
		swing_sfx = "chainsaw"
		_pending_melee_hit_sfx = "blade_hit"
	elif is_finisher:
		base_dmg = 7.2

	AudioManager.play_sfx_3d(swing_sfx, global_position, -7.0, randf_range(0.95, 1.06), 28.0)
	if randf() < 0.26:
		_play_voice("fight")

	_pending_melee_target = target_node
	_pending_melee_finisher = is_finisher
	_pending_melee_dmg = base_dmg * atk_mult
	_pending_melee_reach = _get_melee_hit_reach()
	_pending_melee_timer = 0.19 if (is_finisher or wid in ["baseball_bat", "golf_club", "katana"]) else 0.15


func _resolve_pending_melee_hit() -> void:
	var tgt: Node3D = _pending_melee_target
	_pending_melee_target = null
	if is_dead or _knockdown_timer > 0.0 or tgt == null or not is_instance_valid(tgt):
		return
	if tgt is NpcActor and (tgt as NpcActor).is_dead:
		return
	if tgt == GameState.player and bool(tgt.get("is_wasted")):
		return

	var p_veh: VehicleActor = null
	if tgt == GameState.player:
		p_veh = tgt.get("current_vehicle") as VehicleActor

	var check_pos: Vector3 = p_veh.global_position if (p_veh != null and is_instance_valid(p_veh)) else tgt.global_position
	var flat_to: Vector3 = check_pos - global_position
	flat_to.y = 0.0
	var flat_d: float = flat_to.length()
	var max_reach: float = _pending_melee_reach + (1.35 if p_veh != null else 0.0)
	if flat_d > max_reach or absf(check_pos.y - global_position.y) > 1.65:
		return
	if flat_d > 0.12 and visuals != null:
		var facing_f: Vector3 = -Basis(Vector3.UP, visuals.rotation.y).z
		if facing_f.dot(flat_to / flat_d) < 0.45:
			return

	var hit_pt: Vector3 = check_pos + Vector3(0.0, 1.0, 0.0)
	AudioManager.play_sfx_3d(_pending_melee_hit_sfx, hit_pt, -3.5, randf_range(0.95, 1.06), 34.0)
	if p_veh is VehicleActor and is_instance_valid(p_veh):
		(p_veh as VehicleActor).apply_melee_vehicle_damage(_pending_melee_dmg * 2.4, hit_pt, self, false)
	elif p_veh != null and is_instance_valid(p_veh) and p_veh.has_method("apply_damage"):
		p_veh.call("apply_damage", _pending_melee_dmg * 2.4, hit_pt, self)
	elif tgt is NpcActor:
		(tgt as NpcActor).apply_melee_damage(_pending_melee_dmg, hit_pt, self, _pending_melee_finisher)
	elif tgt.has_method("apply_damage"):
		tgt.call("apply_damage", _pending_melee_dmg, hit_pt, self)


func _alert_security_pack(enemy: Node3D, radius: float = 34.0) -> void:
	if enemy == null or not is_instance_valid(enemy):
		return
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var r_sq: float = radius * radius
	for n_node: Node in tree.get_nodes_in_group("npcs"):
		var guard: NpcActor = n_node as NpcActor
		if guard == null or not is_instance_valid(guard) or guard.is_dead:
			continue
		if guard.faction == "security" and guard.global_position.distance_squared_to(global_position) <= r_sq:
			guard._combat_enemy = enemy
			if enemy == GameState.player:
				guard._provoked_by_player = true
			guard.ai_state = "combat"
			guard._state_timer = 14.0
			if guard.visuals != null and is_instance_valid(guard.visuals) and guard.visuals._active_weapon_id == "fists":
				guard.visuals.set_visible_weapon("pistol")


func _alert_faction_allies(enemy: Node3D, radius: float = 26.0) -> void:
	if faction == "security":
		_alert_security_pack(enemy, maxf(radius, 34.0))
		return
	if enemy == null or not is_instance_valid(enemy):
		return
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var r_sq: float = radius * radius
	for n_node: Node in tree.get_nodes_in_group("npcs"):
		var ally: NpcActor = n_node as NpcActor
		if ally == null or ally == self or not is_instance_valid(ally) or ally.is_dead:
			continue
		if ally.role == "gang" and ally.faction == faction and ally.global_position.distance_squared_to(global_position) <= r_sq:
			if ally.faction == "vercetti_gang" and enemy == GameState.player:
				continue
			ally._combat_enemy = enemy
			if enemy == GameState.player:
				ally._provoked_by_player = true
			ally.ai_state = "combat"
			ally._state_timer = 12.0


func _physics_process(delta: float) -> void:
	if is_dead:
		var floor_hit: bool = is_on_floor()
		var drag: float = 11.5 if floor_hit else 2.2
		velocity.x = move_toward(velocity.x, 0.0, delta * drag)
		velocity.z = move_toward(velocity.z, 0.0, delta * drag)
		if not floor_hit:
			velocity.y -= 23.0 * delta
		elif velocity.y < -2.2:
			velocity.y = -velocity.y * 0.26
		else:
			velocity.y = -0.3
		_push_prone_npc_from_wall(delta)
		move_and_slide()
		if visuals != null and is_instance_valid(visuals):
			visuals.update_ragdoll(delta, velocity, is_on_floor())
		return

	_state_timer -= delta
	if _voice_cd > 0.0:
		_voice_cd = maxf(0.0, _voice_cd - delta)
	if _veh_hit_cd > 0.0:
		_veh_hit_cd = maxf(0.0, _veh_hit_cd - delta)
	if _bump_cd > 0.0:
		_bump_cd = maxf(0.0, _bump_cd - delta)
	if _aim_panic_cd > 0.0:
		_aim_panic_cd = maxf(0.0, _aim_panic_cd - delta)
	if _horn_react_cd > 0.0:
		_horn_react_cd = maxf(0.0, _horn_react_cd - delta)
	if _dodge_timer > 0.0:
		_dodge_timer = maxf(0.0, _dodge_timer - delta)
	if _evade_cd > 0.0:
		_evade_cd = maxf(0.0, _evade_cd - delta)
	if _ped_cower_timer > 0.0:
		_ped_cower_timer = maxf(0.0, _ped_cower_timer - delta)
	if not in_vehicle and is_on_floor():
		var h_spd_fp: float = Vector2(velocity.x, velocity.z).length()
		if h_spd_fp > 0.45:
			if WorldFxDecalManager.is_pos_in_blood_pool(global_position):
				set_meta("bloody_steps", 8)
			var rem_b: int = int(get_meta("bloody_steps", 0))
			if rem_b > 0:
				var acc_d: float = float(get_meta("bloody_dist", 0.0)) + h_spd_fp * delta
				if acc_d >= 0.68:
					acc_d = fmod(acc_d, 0.68)
					var left_f: bool = not bool(get_meta("bloody_left", false))
					set_meta("bloody_left", left_f)
					set_meta("bloody_steps", rem_b - 1)
					var b_yaw: float = visuals.rotation.y if (visuals != null and is_instance_valid(visuals)) else rotation.y
					WorldFxDecalManager.drop_bloody_footprint(self, global_position, b_yaw, left_f, float(rem_b) / 8.0)
				set_meta("bloody_dist", acc_d)
	if _combat_bark_cd > 0.0:
		_combat_bark_cd = maxf(0.0, _combat_bark_cd - delta)
	if _combat_los_cd > 0.0:
		_combat_los_cd = maxf(0.0, _combat_los_cd - delta)
	if _pending_melee_timer > 0.0:
		_pending_melee_timer -= delta
		if _pending_melee_timer <= 0.0:
			_resolve_pending_melee_hit()
	if _burn_timer > 0.0:
		_tick_burning(delta)
		if is_dead:
			return
	if _cough_bark_cd > 0.0:
		_cough_bark_cd = maxf(0.0, _cough_bark_cd - delta)
	if _cough_timer > 0.0:
		_cough_timer = maxf(0.0, _cough_timer - delta)
		_pending_melee_timer = 0.0
		_fire_timer = maxf(_fire_timer, 0.65)
		velocity.x = move_toward(velocity.x, 0.0, delta * 9.0)
		velocity.z = move_toward(velocity.z, 0.0, delta * 9.0)
		if not is_on_floor():
			velocity.y -= 20.0 * delta
		move_and_slide()
		if visuals != null and is_instance_valid(visuals):
			visuals.rotation.x = sin(float(Time.get_ticks_msec()) * 0.018) * 0.14 + 0.18
		return
	elif visuals != null and is_instance_valid(visuals) and absf(visuals.rotation.x) > 0.001 and _knockdown_timer <= 0.0:
		visuals.rotation.x = move_toward(visuals.rotation.x, 0.0, delta * 1.8)

	if _knockdown_timer > 0.0:
		if _evade_stage != "":
			_evade_stage = ""
			if visuals != null and is_instance_valid(visuals):
				visuals.set_action_clip_state("", 0.0)
		_pending_melee_timer = 0.0
		_pending_melee_target = null
		_knockdown_timer = maxf(0.0, _knockdown_timer - delta)
		var kf: bool = is_on_floor()
		var kdrag: float = 9.2 if kf else 1.4
		velocity.x = move_toward(velocity.x, 0.0, delta * kdrag)
		velocity.z = move_toward(velocity.z, 0.0, delta * kdrag)
		if not kf:
			velocity.y -= 22.0 * delta
		elif velocity.y < -2.0:
			velocity.y = -velocity.y * 0.24
		else:
			velocity.y = -0.3
		_push_prone_npc_from_wall(delta)
		move_and_slide()
		if visuals != null and is_instance_valid(visuals):
			var still_kd: bool = visuals.update_knockdown(delta, velocity, is_on_floor())
			if not still_kd:
				_knockdown_timer = 0.0
		if _knockdown_timer <= 0.0:
			collision_layer = 8
		return

	if _leg_cripple_timer > 0.0:
		_leg_cripple_timer = maxf(0.0, _leg_cripple_timer - delta)
	if _melee_cd > 0.0:
		_melee_cd = maxf(0.0, _melee_cd - delta)

	var player_ref: CharacterBody3D = GameState.player
	var dist_to_player: float = 999.0
	if player_ref != null and is_instance_valid(player_ref):
		dist_to_player = global_position.distance_to(player_ref.global_position)

	if role == "clerk" and ai_state in ["clerk_idle", "clerk_hands_up"]:
		if player_ref != null and is_instance_valid(player_ref) and dist_to_player < 16.0:
			var to_cust: Vector3 = player_ref.global_position - global_position
			to_cust.y = 0.0
			if to_cust.length() > 0.15:
				visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-to_cust.x, -to_cust.z), delta * 8.0)
		var g_mode: String = "hands_up" if ai_state == "clerk_hands_up" else ""
		visuals.animate(delta, 0.0, false, 0.0, 0.0, 0.0, false, g_mode)
		return

	if ai_state == "club_dance":
		velocity = Vector3.ZERO
		var sway_y: float = _dance_base_yaw + sin(float(Time.get_ticks_msec()) * 0.0024 + float(_seed_val % 11)) * 0.28
		visuals.rotation.y = lerp_angle(visuals.rotation.y, sway_y, delta * 5.0)
		visuals.animate(delta, 0.0, false, 0.0, 0.0, 0.0, false, "club_dance")
		return

	if ai_state == "indoor_stroll":
		if mission_tag.begins_with("mall_guard_") and GameState.wanted_level > 0 and player_ref != null and is_instance_valid(player_ref) and dist_to_player < 26.0:
			arm_clerk_for_retaliation(player_ref, "pistol")
		else:
			var tgt_pt: Vector3 = _indoor_patrol_b if _indoor_patrol_to_b else _indoor_patrol_a
			var to_pt: Vector3 = tgt_pt - global_position
			to_pt.y = 0.0
			if to_pt.length() < 0.85:
				_indoor_patrol_to_b = not _indoor_patrol_to_b
				tgt_pt = _indoor_patrol_b if _indoor_patrol_to_b else _indoor_patrol_a
				to_pt = tgt_pt - global_position
				to_pt.y = 0.0
			var stroll_spd: float = 1.32 * _walk_speed_mult
			if to_pt.length() > 0.05:
				var dir_s: Vector3 = to_pt.normalized()
				velocity.x = dir_s.x * stroll_spd
				velocity.z = dir_s.z * stroll_spd
				visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-dir_s.x, -dir_s.z), delta * 7.0)
			else:
				velocity.x = 0.0
				velocity.z = 0.0
			velocity.y = -0.5 if is_on_floor() else velocity.y - 19.6 * delta
			move_and_slide()
			visuals.animate(delta, Vector2(velocity.x, velocity.z).length(), false, 0.0, 0.0, 0.0, false, "")
			return

	if ai_state == "prostitute_ride":
		_tick_prostitute_ride(delta, player_ref)
		return
	if ai_state == "passenger_ride":
		_tick_passenger_ride(delta)
		return

	if role in ["police", "swat"]:
		_sync_police_weapon_for_wanted()
		if GameState.wanted_level > 0:
			ai_state = "combat"
		elif faction == "army" and player_ref != null and is_instance_valid(player_ref) and not bool(player_ref.get("is_wasted")) and not GameState.is_wearing_cop_uniform() and not (player_ref.get("current_vehicle") != null and is_instance_valid(player_ref.get("current_vehicle")) and String(player_ref.get("current_vehicle").get("vehicle_type")) == "hunter") and dist_to_player < 38.0:
			_combat_enemy = player_ref
			ai_state = "combat"
		elif ai_state == "cop_chase_crim" and _chased_criminal != null and is_instance_valid(_chased_criminal) and not _chased_criminal.is_dead:
			pass
		else:
			var active_gang_target: Node3D = _pick_combat_target(player_ref)
			if active_gang_target != null and active_gang_target != player_ref:
				ai_state = "combat"
			else:
				ai_state = "wander"
				_police_arrest_timer = 0.0
				_update_patrol_police_observation(player_ref, dist_to_player)
	elif role == "gang":
		_update_gang_aggression(delta, player_ref, dist_to_player)
	if ((Engine.get_physics_frames() + absi(get_instance_id())) % 12) == 0:
		sync_cheat_ped_state()

	var desired_vel := Vector3.ZERO
	var aiming_now: bool = false
	var gesture_now: String = ""

	if _evade_stage == "" and ai_state in ["wander", "flee"] and role in ["civ", "gang", "police"]:
		_try_trigger_vehicle_evasion(dist_to_player)

	if _evade_stage != "":
		visuals.set_phone_visible(false)
		_evade_elapsed += delta
		if _evade_stage == "dive":
			var dive_spd: float = maxf(0.0, CharacterVisuals.sample_motion_fwd_speed("evade_dive", _evade_elapsed, delta))
			desired_vel = _evade_move_dir * dive_spd
			visuals.set_action_clip_state("evade_dive", clampf(_evade_elapsed / maxf(0.1, _evade_dur), 0.0, 1.0))
			if _evade_elapsed >= _evade_dur:
				_evade_stage = "getup"
				_evade_elapsed = 0.0
				_evade_dur = CharacterVisuals.get_motion_clip_duration("getup_front", 1.533)
				_evade_facing_yaw = wrapf(_evade_facing_yaw - PI * 0.5, -PI, PI)
				visuals.rotation.y = _evade_facing_yaw
				desired_vel = Vector3.ZERO
				visuals.set_action_clip_state("getup_front", 0.0)
		elif _evade_stage == "getup":
			desired_vel = Vector3.ZERO
			visuals.set_action_clip_state("getup_front", clampf(_evade_elapsed / maxf(0.1, _evade_dur), 0.0, 1.0))
			if _evade_elapsed >= _evade_dur:
				_evade_stage = ""
				_evade_cd = 1.15
				visuals.set_action_clip_state("", 0.0)
				_wander_yaw = _evade_facing_yaw
				if role == "civ":
					_flee_origin = _evade_threat_pos
					_ped_cower_timer = 0.0
					ai_state = "flee"
					_state_timer = randf_range(3.0, 5.2)
		elif _evade_stage == "step":
			var step_spd: float = absf(CharacterVisuals.sample_motion_fwd_speed("evade_step", _evade_elapsed, delta))
			desired_vel = _evade_move_dir * step_spd
			visuals.set_action_clip_state("evade_step", clampf(_evade_elapsed / maxf(0.1, _evade_dur), 0.0, 1.0))
			if _evade_elapsed >= _evade_dur:
				_evade_stage = ""
				_evade_cd = 0.75
				visuals.set_action_clip_state("", 0.0)
	else:
		visuals.set_action_clip_state("", 0.0)

	var active_ai_branch: String = "evading" if _evade_stage != "" else ai_state
	match active_ai_branch:
		"evading":
			pass
		"flee":
			visuals.set_phone_visible(false)
			if _ped_cower_timer > 0.0:
				desired_vel = Vector3.ZERO
				gesture_now = "cower"
				if _flee_origin.length_squared() > 0.5:
					var to_th: Vector3 = _flee_origin - global_position
					to_th.y = 0.0
					if to_th.length() > 0.2:
						visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-to_th.x, -to_th.z), delta * 10.0)
			else:
				gesture_now = "panic_flee" if int(ped_stat.get("fear", 55)) >= 45 else ""
				var ref_threat: Vector3 = _flee_origin if _flee_origin.length_squared() > 0.5 else (player_ref.global_position if (player_ref != null and is_instance_valid(player_ref)) else Vector3.ZERO)
				if ref_threat.length_squared() > 0.5:
					var away: Vector3 = global_position - ref_threat
					away.y = 0.0
					if away.length() > 0.1:
						var flee_yaw: float = atan2(-away.x, -away.z)
						_wander_yaw = lerp_angle(_wander_yaw, flee_yaw, delta * 4.2)
				var flee_dir := Vector3(-sin(_wander_yaw), 0.0, -cos(_wander_yaw))
				var space_f: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
				var fq := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 0.9, 0.0), global_position + Vector3(0.0, 0.9, 0.0) + flee_dir * 2.2, 1)
				if not space_f.intersect_ray(fq).is_empty():
					_wander_yaw += (1.15 if (get_instance_id() % 2 == 0) else -1.15) * delta * 6.0
					flee_dir = Vector3(-sin(_wander_yaw), 0.0, -cos(_wander_yaw))
				var flee_mult: float = float(ped_stat.get("flee_mult", 1.0))
				desired_vel = flee_dir * (4.55 + float(absi(get_instance_id()) % 5) * 0.14) * flee_mult
				if _state_timer <= 0.0 and dist_to_player > 36.0:
					ai_state = "wander"
					_flee_origin = Vector3.ZERO
					_ped_route_ready = false

		"driver_argue":
			gesture_now = "argue"
			_argue_elapsed += delta
			_bark_timer -= delta
			if player_ref != null and is_instance_valid(player_ref):
				var to_p_arg: Vector3 = player_ref.global_position - global_position
				to_p_arg.y = 0.0
				if to_p_arg.length() > 0.15:
					visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-to_p_arg.x, -to_p_arg.z), delta * 10.0)
					var dir_arg: Vector3 = to_p_arg.normalized()
					if dist_to_player > 2.8:
						desired_vel = dir_arg * 2.45
					elif dist_to_player < 1.8:
						desired_vel = -dir_arg * 1.25
				if _is_player_holding_gun(player_ref) and bool(ped_stat.get("gun_panic", true)) and dist_to_player < 18.0:
					_play_voice("panic", true)
					_flee_origin = player_ref.global_position
					ai_state = "flee"
					_state_timer = 8.0
				elif int(ped_stat.get("temper", 28)) >= 58 and _argue_elapsed > 1.8 and dist_to_player < 10.0:
					_play_voice("fight", true)
					_combat_enemy = player_ref
					ai_state = "brawl"
					_state_timer = 11.0
				elif _bark_timer <= 0.0:
					_bark_timer = 3.2
					_play_voice("argue")
			if (_state_timer <= 0.0 or dist_to_player > 16.0) and ai_state == "driver_argue":
				ai_state = "wander"
				_ped_route_ready = false

		"brawl", "driver_brawl":
			gesture_now = "melee_guard"
			var brawl_tgt: Node3D = _combat_enemy if (_combat_enemy != null and is_instance_valid(_combat_enemy)) else player_ref
			if brawl_tgt == null or not is_instance_valid(brawl_tgt) or (brawl_tgt is NpcActor and (brawl_tgt as NpcActor).is_dead) or (brawl_tgt == player_ref and bool(player_ref.get("is_wasted"))):
				ai_state = "wander"
				_combat_enemy = null
				_ped_route_ready = false
			elif brawl_tgt == player_ref and bool(ped_stat.get("gun_panic", true)) and _is_player_holding_gun(player_ref) and dist_to_player < 18.0:
				_play_voice("panic", true)
				_flee_origin = player_ref.global_position
				ai_state = "flee"
				_state_timer = 8.5
			else:
				var p_veh_b: VehicleActor = (player_ref.get("current_vehicle") as VehicleActor) if brawl_tgt == player_ref else null
				var tgt_pos_b: Vector3 = p_veh_b.global_position if (p_veh_b != null and is_instance_valid(p_veh_b)) else brawl_tgt.global_position
				var to_b: Vector3 = tgt_pos_b - global_position
				to_b.y = 0.0
				var dist_b: float = to_b.length()
				if dist_b > 0.12:
					var face_b: float = atan2(-to_b.x, -to_b.z)
					visuals.rotation.y = lerp_angle(visuals.rotation.y, face_b, delta * 12.0)
					var engage_r: float = _get_melee_engage_range() + (1.15 if p_veh_b != null else 0.0)
					if dist_b > engage_r:
						desired_vel = (to_b / dist_b) * (3.95 if dist_b > 2.4 else 2.85)
					elif dist_b < 0.72 and p_veh_b == null:
						desired_vel = -(to_b / dist_b) * 1.15
					elif _melee_cd <= 0.0 and _pending_melee_timer <= 0.0:
						var facing_b: Vector3 = -Basis(Vector3.UP, visuals.rotation.y).z
						if facing_b.dot(to_b / dist_b) >= 0.55:
							_start_npc_melee_swing(brawl_tgt)
				if _state_timer <= 0.0 or dist_b > 28.0:
					ai_state = "wander"
					_combat_enemy = null
					_ped_route_ready = false

		"combat":
			var combat_target: Node3D = _pick_combat_target(player_ref)
			if combat_target != null and is_instance_valid(combat_target):
				var is_cop_unit: bool = role in ["police", "swat"]
				var police_searching: bool = is_cop_unit and combat_target == player_ref and GameState.wanted_level > 0 and not GameState.in_police_sight
				var one_star_baton_cop: bool = (role == "police" and faction == "police" and combat_target == player_ref and GameState.wanted_level == 1)
				var has_gun_now: bool = _has_active_firearm() and not one_star_baton_cop

				var p_car_c: VehicleActor = (player_ref.get("current_vehicle") as VehicleActor) if combat_target == player_ref else null
				var target_world_pos: Vector3 = GameState.get_police_search_target() if police_searching else (p_car_c.global_position if (p_car_c != null and is_instance_valid(p_car_c) and not has_gun_now) else combat_target.global_position)
				var to_p: Vector3 = target_world_pos - global_position
				var flat_to_p := Vector3(to_p.x, 0.0, to_p.z)
				var dist_t: float = global_position.distance_to(combat_target.global_position)

				if police_searching:
					_combat_los_ok = false
				elif _combat_los_cd <= 0.0:
					_combat_los_cd = 0.22
					var my_eye_c: Vector3 = global_position + Vector3(0.0, 1.48, 0.0)
					var t_eye_c: Vector3 = combat_target.global_position + Vector3(0.0, 1.15, 0.0)
					_combat_los_ok = (dist_t < 52.0) and GameState.has_clear_world_los(my_eye_c, t_eye_c)

				if flat_to_p.length() > 0.12:
					var face_yaw: float = atan2(-flat_to_p.x, -flat_to_p.z)
					visuals.rotation.y = lerp_angle(visuals.rotation.y, face_yaw, delta * 11.0)
					var dir_p: Vector3 = flat_to_p.normalized()
					var right_p := Vector3(-dir_p.z, 0.0, dir_p.x)

					if police_searching:
						aiming_now = false
						_tactical_crouch = false
						_police_arrest_timer = 0.0
						desired_vel = (dir_p * 3.85 + right_p * _strafe_sign * 0.85) if flat_to_p.length() > 6.5 else (right_p * _strafe_sign * 1.95)
						if _combat_bark_cd <= 0.0 and dist_to_player < 40.0:
							_combat_bark_cd = randf_range(5.5, 9.0)
							_play_voice("chase")
					elif one_star_baton_cop:
						gesture_now = "melee_guard"
						aiming_now = false
						if _is_player_aiming_gun(player_ref) and dist_t < 24.0 and _combat_los_ok:
							GameState.evaluate_crime("aim_at_police", player_ref.global_position)
						else:
							var p_knocked: bool = float(player_ref.get("_player_knockdown_timer")) > 0.0
							var p_foot_spd: float = Vector2(player_ref.velocity.x, player_ref.velocity.z).length()
							var car_stopped: bool = (p_car_c != null and is_instance_valid(p_car_c) and p_car_c.domain == "land" and absf(p_car_c.current_speed) < 2.2)
							var can_bust_1s: bool = (
								(p_car_c == null and p_knocked and dist_t < 1.85)
								or (p_car_c == null and dist_t < 1.28 and p_foot_spd < 1.65)
								or (car_stopped and flat_to_p.length() < 2.35)
							)
							if can_bust_1s:
								desired_vel = Vector3.ZERO
								var prev_a1: float = _police_arrest_timer
								_police_arrest_timer += delta * (1.8 if p_knocked else 1.0)
								if prev_a1 <= 0.05 and _police_arrest_timer > 0.05:
									_play_voice("arrest", true)
								if _police_arrest_timer >= 1.20 and player_ref.has_method("trigger_busted"):
									_police_arrest_timer = 0.0
									player_ref.call("trigger_busted")
							else:
								_police_arrest_timer = maxf(0.0, _police_arrest_timer - delta * 1.6)
								var baton_r: float = _get_melee_engage_range() + (1.15 if p_car_c != null else 0.0)
								if flat_to_p.length() > baton_r:
									desired_vel = dir_p * 4.55
								elif _melee_cd <= 0.0 and _pending_melee_timer <= 0.0:
									var facing_c: Vector3 = -Basis(Vector3.UP, visuals.rotation.y).z
									if facing_c.dot(dir_p) >= 0.55:
										_start_npc_melee_swing(combat_target)
								if _combat_bark_cd <= 0.0 and dist_t < 26.0:
									_combat_bark_cd = randf_range(5.0, 8.5)
									_play_voice("chase")
					elif not has_gun_now:
						gesture_now = "melee_guard"
						aiming_now = false
						var melee_r: float = _get_melee_engage_range() + (1.15 if p_car_c != null else 0.0)
						if flat_to_p.length() > melee_r:
							desired_vel = dir_p * 4.25
						elif flat_to_p.length() < 0.72 and p_car_c == null:
							desired_vel = -dir_p * 1.15
						elif _melee_cd <= 0.0 and _pending_melee_timer <= 0.0:
							var facing_m: Vector3 = -Basis(Vector3.UP, visuals.rotation.y).z
							if facing_m.dot(dir_p) >= 0.55:
								_start_npc_melee_swing(combat_target)
						if _combat_bark_cd <= 0.0 and dist_t < 24.0:
							_combat_bark_cd = randf_range(5.0, 8.5)
							_play_voice("fight")
					else:
						var car_bust_2s: bool = (
							combat_target == player_ref and is_cop_unit and GameState.wanted_level >= 2
							and (
								(p_car_c != null and is_instance_valid(p_car_c) and p_car_c.domain == "land" and absf(p_car_c.current_speed) < 2.0 and dist_t < 2.35)
								or (p_car_c == null and float(player_ref.get("_player_knockdown_timer")) > 0.0 and dist_t < 1.80)
							)
						)
						if car_bust_2s:
							desired_vel = dir_p * 1.8
							aiming_now = true
							var prev_arr: float = _police_arrest_timer
							_police_arrest_timer += delta
							if prev_arr <= 0.05 and _police_arrest_timer > 0.05:
								_play_voice("arrest", true)
							if _police_arrest_timer >= 1.25 and player_ref.has_method("trigger_busted"):
								_police_arrest_timer = 0.0
								player_ref.call("trigger_busted")
						else:
							_police_arrest_timer = maxf(0.0, _police_arrest_timer - delta * 1.4)
							if _combat_bark_cd <= 0.0 and dist_t < 34.0:
								_combat_bark_cd = randf_range(5.2, 9.0)
								_play_voice("fight")

							if role == "police" and not _roadblock_post and GameState.wanted_level >= 3 and p_car_c != null and is_instance_valid(p_car_c) and p_car_c.domain == "land" and not p_car_c.is_tank() and absf(p_car_c.current_speed) >= 10.5 and dist_t >= 10.0 and dist_t <= 28.0:
								_try_deploy_oncoming_foot_spike_strip(p_car_c)

							if _roadblock_post and dist_t > 13.0 and dist_t < 52.0:
								var to_anchor: Vector3 = _roadblock_anchor - global_position
								to_anchor.y = 0.0
								desired_vel = to_anchor.normalized() * 2.6 if to_anchor.length() > 1.2 else Vector3.ZERO
								_tactical_crouch = true
							elif not _combat_los_ok:
								_tactical_crouch = false
								desired_vel = dir_p * 3.1 + right_p * _strafe_sign * 2.85
							elif _npc_reload_timer > 0.0:
								_tactical_crouch = true
								desired_vel = -dir_p * 1.1 + right_p * _strafe_sign * 1.85
							else:
								if dist_t > 18.0:
									desired_vel = dir_p * 3.6 + right_p * _strafe_sign * 1.45
								elif dist_t < 8.0:
									desired_vel = -dir_p * 2.4 + right_p * _strafe_sign * 2.0
								else:
									desired_vel = right_p * _strafe_sign * 2.15
								var ally_grp: String = "police_units" if is_cop_unit else ("player_allies" if is_in_group("player_allies") else "enemies")
								for ally_n: Node in get_tree().get_nodes_in_group(ally_grp):
									if ally_n == self or not is_instance_valid(ally_n):
										continue
									var ally3: Node3D = ally_n as Node3D
									if ally3 == null:
										continue
									var sep: Vector3 = global_position - ally3.global_position
									sep.y = 0.0
									var d_sep: float = sep.length()
									if d_sep > 0.05 and d_sep < 1.65:
										desired_vel += (sep / d_sep) * (1.65 - d_sep) * 2.4

							if _state_timer <= 0.0:
								_state_timer = randf_range(1.4, 2.8)
								_strafe_sign = -_strafe_sign
								if is_cop_unit and not _roadblock_post:
									_tactical_crouch = (_combat_los_ok and dist_t > 9.5 and dist_t < 32.0 and randf() < 0.42)
							aiming_now = dist_t < 48.0 and _combat_los_ok
							if aiming_now:
								var horiz_t: float = maxf(0.8, Vector2(to_p.x, to_p.z).length())
								_combat_aim_pitch = clampf(atan2((combat_target.global_position.y + 1.05) - (global_position.y + 1.38), horiz_t), -0.58, 0.58)
								_try_shoot_target(delta, combat_target)
							else:
								_combat_aim_pitch = 0.0
			else:
				ai_state = "wander"
				_combat_aim_pitch = 0.0

		"cop_chase_crim":
			if _chased_criminal == null or not is_instance_valid(_chased_criminal) or _chased_criminal.is_dead:
				_chased_criminal = null
				ai_state = "wander"
			else:
				gesture_now = "melee_guard"
				var to_cr: Vector3 = _chased_criminal.global_position - global_position
				to_cr.y = 0.0
				var d_cr: float = to_cr.length()
				if d_cr > 0.12:
					var dir_cr: Vector3 = to_cr / d_cr
					visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-dir_cr.x, -dir_cr.z), delta * 11.0)
					if d_cr > 1.38:
						desired_vel = dir_cr * 4.95
					elif _melee_cd <= 0.0 and _pending_melee_timer <= 0.0:
						_start_npc_melee_swing(_chased_criminal)
				if _combat_bark_cd <= 0.0 and dist_to_player < 32.0:
					_combat_bark_cd = randf_range(4.5, 7.5)
					_play_voice("chase")

		"medic_cpr":
			if _cpr_target == null or not is_instance_valid(_cpr_target):
				_cpr_target = null
				ai_state = "wander"
			else:
				var to_pt: Vector3 = _cpr_target.global_position - global_position
				to_pt.y = 0.0
				var d_pt: float = to_pt.length()
				if d_pt > 1.25:
					var dir_pt: Vector3 = to_pt / maxf(d_pt, 0.01)
					visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-dir_pt.x, -dir_pt.z), delta * 10.0)
					desired_vel = dir_pt * 4.15
				else:
					desired_vel = Vector3.ZERO
					gesture_now = "medic_cpr"
					_cpr_timer += delta
					if _cpr_timer >= 3.2:
						_cpr_timer = 0.0
						if _cpr_target.has_method("revive_from_medic_cpr"):
							_cpr_target.call("revive_from_medic_cpr")
						_cpr_target = null
						ai_state = "wander"

		"prostitute_approach":
			if _prostitute_car == null or not is_instance_valid(_prostitute_car) or _prostitute_car.driver_player == null or absf(_prostitute_car.current_speed) > 2.2:
				_prostitute_car = null
				ai_state = "wander"
			else:
				var door_p: Vector3 = _prostitute_car.global_position + _prostitute_car.global_transform.basis.x * (_prostitute_car.get_half_width() + 0.65)
				var to_dp: Vector3 = door_p - global_position
				to_dp.y = 0.0
				var d_dp: float = to_dp.length()
				if d_dp > 1.15:
					var dir_dp: Vector3 = to_dp / d_dp
					visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-dir_dp.x, -dir_dp.z), delta * 9.0)
					desired_vel = dir_dp * 2.15
				else:
					gesture_now = "hookertalk"
					_prostitute_car.pulse_door_open(1, 0.85)
					AudioManager.play_vehicle_door_3d(_prostitute_car.vehicle_type, door_p, false, 20.0)
					in_vehicle = true
					collision_layer = 0
					_prostitute_tick_cd = 1.0
					_prostitute_healed = false
					ai_state = "prostitute_ride"

		"passenger_approach":
			if _ride_vehicle == null or not is_instance_valid(_ride_vehicle) or _ride_vehicle.is_destroyed or (_ride_exit_on_player_leave and _ride_vehicle.driver_player == null) or absf(_ride_vehicle.current_speed) > 4.2:
				_ride_vehicle = null
				ai_state = "wander"
			else:
				var side_s: float = -1.0 if _ride_seat_idx == 2 else 1.0
				var door_z: float = 0.85 if _ride_seat_idx >= 2 else 0.0
				var door_p_r: Vector3 = _ride_vehicle.global_position + _ride_vehicle.global_transform.basis.x * (side_s * (_ride_vehicle.get_half_width() + 0.65)) + _ride_vehicle.global_transform.basis.z * door_z
				var to_dr: Vector3 = door_p_r - global_position
				to_dr.y = 0.0
				var d_dr: float = to_dr.length()
				if d_dr > 1.25:
					var dir_dr: Vector3 = to_dr / d_dr
					visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-dir_dr.x, -dir_dr.z), delta * 9.0)
					desired_vel = dir_dr * 2.55
				else:
					force_board_vehicle_immediately(_ride_vehicle, _ride_seat_idx, _ride_exit_on_player_leave)

		"sunbathe":
			desired_vel = Vector3.ZERO
			_sunbathe_elapsed += delta
			if visuals != null and is_instance_valid(visuals):
				if visuals._can_use_motion_bank():
					visuals.rotation.x = 0.0
					visuals.position.y = 0.0
					gesture_now = "sunbathe"
				else:
					visuals.rotation.x = -1.38
					visuals.position.y = 0.14
			if dist_to_player < 2.2 or GameState.rain_intensity > 0.35:
				_clear_sunbathe_pose(dist_to_player < 2.2)
				ai_state = "wander"

		_:
			if role in ["civ", "police", "gang"]:
				if role in ["civ", "gang"]:
					_check_street_interactions(player_ref, dist_to_player)
				if _dodge_timer > 0.0:
					desired_vel = _dodge_vel
				elif role in ["civ", "gang"] and not _crossing_active and _idle_stop_timer > 0.0:
					_idle_stop_timer = maxf(0.0, _idle_stop_timer - delta)
					desired_vel = Vector3.ZERO
					if GameState.ped_riot_cheat:
						gesture_now = "riot"
					elif (_custom_visual_preset == "lance" or mission_tag == "lance") and hp < 55.0:
						gesture_now = "lance"
					elif _seat_phase != "":
						_seat_phase_timer += delta
						if _seat_phase == "down":
							var sd_clip: String = "seat_rvrs" if (absi(get_instance_id()) % 2 == 1) else "seat_down"
							var sd_dur: float = 1.267 if sd_clip == "seat_rvrs" else 2.00
							gesture_now = sd_clip
							if _seat_phase_timer >= sd_dur:
								_seat_phase = "idle"
								_seat_phase_timer = 0.0
						elif _seat_phase == "idle":
							gesture_now = "seat_idle"
							if _idle_stop_timer <= 1.55:
								_seat_phase = "up"
								_seat_phase_timer = 0.0
						else:
							gesture_now = "seat_up"
							if _seat_phase_timer >= 1.533 or _idle_stop_timer <= 0.05:
								_seat_phase = ""
								_seat_phase_timer = 0.0
					else:
						gesture_now = _idle_gesture_kind
				elif role in ["civ", "gang"] and _crossing_active and desired_vel.length() < 0.25:
					gesture_now = "roadcross"
				else:
					var followed_magnet: bool = false
					if GameState.fanny_magnet_cheat and role == "civ" and visuals._is_female_rig and not GameState.ped_riot_cheat and not GameState.peds_attack_player_cheat:
						if player_ref != null and is_instance_valid(player_ref) and dist_to_player < 28.0:
							followed_magnet = true
							var to_pl_m: Vector3 = player_ref.global_position - global_position
							to_pl_m.y = 0.0
							var d_pl_m: float = to_pl_m.length()
							if d_pl_m > 0.15:
								var dir_m: Vector3 = to_pl_m / d_pl_m
								_wander_yaw = atan2(-dir_m.x, -dir_m.z)
								visuals.rotation.y = lerp_angle(visuals.rotation.y, _wander_yaw, delta * 8.0)
								if d_pl_m > 2.4:
									desired_vel = dir_m * (3.15 if d_pl_m > 6.0 else 1.85)
								elif d_pl_m < 1.55:
									desired_vel = -dir_m * 1.1
								else:
									desired_vel = Vector3.ZERO
					if not followed_magnet:
						if faction == "medic" and ((Engine.get_physics_frames() + absi(get_instance_id())) % 18) == 0:
							_scan_medic_cpr_target()
						if is_prostitute and (GameState.time_of_day >= 20.0 or GameState.time_of_day < 5.0):
							_scan_prostitute_customer(delta, player_ref, dist_to_player)
						elif GameState.hop_in_girl_cheat and role == "civ" and mission_tag == "" and not GameState.ped_riot_cheat and not GameState.peds_attack_player_cheat:
							_scan_hop_in_girl_vehicle(delta, player_ref, dist_to_player)
						if role in ["civ", "gang"] and not _crossing_active and not _waiting_at_light and GameState.rain_intensity < 0.35:
							_idle_pause_cd -= delta
							if _idle_pause_cd <= 0.0:
								_idle_pause_cd = randf_range(16.0, 34.0)
								var snapped_at: bool = false
								if GameState.city_root != null and is_instance_valid(GameState.city_root) and GameState.city_root.has_method("find_nearby_ped_attractor"):
									var at_d: Dictionary = GameState.city_root.call("find_nearby_ped_attractor", global_position, 7.5) as Dictionary
									if not at_d.is_empty():
										var at_p: Vector3 = at_d["pos"] as Vector3
										var d_at: float = global_position.distance_to(at_p)
										if d_at <= 3.6:
											_wander_yaw = float(at_d.get("yaw", _wander_yaw))
											if visuals != null:
												visuals.rotation.y = _wander_yaw
											_idle_stop_timer = randf_range(3.5, 7.5)
											var at_k: int = int(at_d.get("kind", 4))
											if at_k == 0:
												_idle_gesture_kind = "atm"
												_seat_phase = ""
											elif at_k == 1:
												_idle_stop_timer = randf_range(6.0, 10.5)
												_seat_phase = "down"
												_seat_phase_timer = 0.0
												_idle_gesture_kind = "seat_idle"
											elif at_k == 2:
												_idle_gesture_kind = "idle_taxi"
												_seat_phase = ""
											elif at_k == 3:
												_idle_gesture_kind = "scratch"
												_seat_phase = ""
											else:
												_idle_gesture_kind = "idle_cam"
												_seat_phase = ""
											snapped_at = true
								if not snapped_at and randf() < 0.25:
									_idle_stop_timer = randf_range(1.8, 4.0)
									_seat_phase = ""
									var id_pool: Array[String] = ["idle_time", "idle_chat", "idle_hbhb", "idle_cam", "scratch", "idle_taxi"]
									_idle_gesture_kind = id_pool[absi(get_instance_id() + int(Engine.get_physics_frames())) % id_pool.size()]
						desired_vel = _compute_city_pedestrian_velocity()
			else:
				if _state_timer <= 0.0:
					_state_timer = randf_range(2.5, 5.5)
					_wander_yaw += randf_range(-1.2, 1.2)
				desired_vel = Vector3(-sin(_wander_yaw), 0.0, -cos(_wander_yaw)) * 1.55

	if _leg_cripple_timer > 0.0 and _evade_stage == "":
		desired_vel *= 0.45

	if desired_vel.length() > 0.1:
		var step_dir: Vector3 = desired_vel.normalized()
		var check_ahead: Vector3 = global_position + step_dir * (1.5 if _evade_stage != "" else 2.4)
		if GameState.is_water_xz(check_ahead.x, check_ahead.z):
			if _evade_stage != "":
				desired_vel = Vector3.ZERO
			else:
				_wander_yaw += PI * 0.85
				desired_vel = -desired_vel * 0.5
		elif _evade_stage == "" and ((Engine.get_physics_frames() + absi(get_instance_id())) % 6) == 0:
			var space_n: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
			var gq_n := PhysicsRayQueryParameters3D.create(check_ahead + Vector3(0.0, 2.0, 0.0), check_ahead + Vector3(0.0, -1.2, 0.0), 1)
			var ghit_n: Dictionary = space_n.intersect_ray(gq_n)
			if ghit_n.is_empty() or float(ghit_n["position"].y) < -0.18:
				_wander_yaw += PI * 0.85
				desired_vel = Vector3.ZERO
				if _vc_ped_cur >= 0 and _vc_ped_next >= 0:
					var prev_id: int = _vc_ped_cur
					_vc_ped_cur = _vc_ped_next
					_vc_ped_next = prev_id

	var npc_in_water: bool = (global_position.y < -0.95 and GameState.is_water_xz(global_position.x, global_position.z))
	if _evade_stage != "":
		velocity.x = desired_vel.x
		velocity.z = desired_vel.z
		if _evade_stage in ["dive", "getup"] and _evade_elapsed > 0.30:
			_push_prone_npc_from_wall(delta)
	else:
		velocity.x = lerpf(velocity.x, desired_vel.x, clampf(delta * 7.5, 0.0, 1.0))
		velocity.z = lerpf(velocity.z, desired_vel.z, clampf(delta * 7.5, 0.0, 1.0))
	if npc_in_water:
		velocity.y = (-1.20 - global_position.y) * 8.0
		aiming_now = false
		if dist_to_player > 65.0:
			queue_free()
			return
	elif is_on_floor():
		velocity.y = -0.4
	else:
		velocity.y -= 17.5 * delta

	var pre_vy_n: float = velocity.y
	move_and_slide()
	if not npc_in_water and global_position.y < -2.4:
		if mission_tag == "":
			queue_free()
			return
		elif GameState.use_real_vc_world and GameState.city_root is ViceCityWorld:
			global_position = (GameState.city_root as ViceCityWorld).find_safe_surface_pos(global_position, false)
			velocity = Vector3.ZERO
	var on_floor_n: bool = is_on_floor()
	if not _npc_was_on_floor and on_floor_n and not npc_in_water and visuals != null and is_instance_valid(visuals):
		var imp_n: float = maxf(absf(pre_vy_n), absf(_npc_prev_vy))
		if imp_n >= 2.6:
			visuals.trigger_landing(imp_n)
	_npc_was_on_floor = on_floor_n
	_npc_prev_vy = velocity.y
	if get_slide_collision_count() > 0 and ai_state == "wander":
		if role not in ["civ", "gang"]:
			_wander_yaw += PI * 0.65
		elif not _waiting_at_light:
			for ci: int in range(get_slide_collision_count()):
				var sc: KinematicCollision3D = get_slide_collision(ci)
				if sc.get_collider() is StaticBody3D and absf(sc.get_normal().y) < 0.45:
					_wall_block_timer += delta
					if _wall_block_timer > 0.55:
						_wall_block_timer = 0.0
						if not _crossing_active:
							_walk_dir = -_walk_dir
					break
	else:
		_wall_block_timer = 0.0

	var spd: float = Vector2(velocity.x, velocity.z).length()
	var prev_npc_yaw: float = visuals.rotation.y
	if _evade_stage != "":
		visuals.rotation.y = lerp_angle(visuals.rotation.y, _evade_facing_yaw, clampf(delta * 24.0, 0.0, 1.0))
	elif not aiming_now and ai_state not in ["driver_argue", "brawl", "driver_brawl"] and gesture_now != "melee_guard":
		var turn_rate_stat: float = clampf(float(ped_stat.get("heading_change_rate", PedFactionData.get_ped_type_spec(ped_type).get("heading_change_rate", 7.5))), 3.5, 16.0)
		if spd > 0.12:
			visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-velocity.x, -velocity.z), clampf(delta * turn_rate_stat, 0.0, 1.0))
		elif _waiting_at_light:
			visuals.rotation.y = lerp_angle(visuals.rotation.y, _wait_facing_yaw, clampf(delta * turn_rate_stat, 0.0, 1.0))
	var yaw_rate_n: float = wrapf(visuals.rotation.y - prev_npc_yaw, -PI, PI) / maxf(delta, 0.001)
	var wall_touch_n: bool = is_on_wall()
	var tgt_bank_n: float = 0.0 if (aiming_now or wall_touch_n) else clampf(-yaw_rate_n * clampf(spd / 5.5, 0.0, 1.0) * 0.028, -0.12, 0.12)
	_npc_turn_bank = lerpf(_npc_turn_bank, tgt_bank_n, clampf(delta * 9.0, 0.0, 1.0))
	var npc_fwd_lean: float = -0.075 if (spd > 4.4 and not aiming_now) else (-0.025 if (spd > 2.2 and not aiming_now) else 0.0)
	if wall_touch_n:
		npc_fwd_lean *= 0.25
	if dist_to_player <= 96.0:
		var anim_stride: int = 1
		if ai_state == "wander" and not aiming_now:
			var cam_chk: Camera3D = get_viewport().get_camera_3d()
			var in_cam: bool = (cam_chk == null) or cam_chk.is_position_in_frustum(global_position + Vector3(0.0, 1.0, 0.0))
			if not in_cam and dist_to_player > 14.0:
				anim_stride = 6
			elif dist_to_player > 38.0:
				anim_stride = 2
		if anim_stride == 1 or ((Engine.get_physics_frames() + absi(get_instance_id())) % anim_stride) == 0:
			var anim_dt: float = delta * float(anim_stride)
			var npc_reloading: bool = _npc_reload_timer > 0.0
			var npc_rprog: float = clampf(1.0 - _npc_reload_timer / maxf(0.1, _npc_reload_max), 0.0, 1.0) if npc_reloading else 0.0
			var crouch_now: bool = _tactical_crouch and aiming_now and spd < 1.8
			var npc_cover_mode: String = ""
			if _tactical_crouch and role in ["police", "swat"] and spd < 1.2 and (aiming_now or npc_reloading):
				npc_cover_mode = "hug_low" if npc_reloading else ("peek_over" if aiming_now else "")
			var npc_wall_obs: float = 0.0
			if dist_to_player <= 22.0 and visuals._active_weapon_id not in ["", "fists", "brass_knuckle"]:
				var n_orig: Vector3 = global_position + Vector3(0.0, 1.02 if crouch_now else 1.34, 0.0)
				var n_fwd: Vector3 = -Basis(Vector3.UP, visuals.rotation.y).z.normalized()
				var n_wq := PhysicsRayQueryParameters3D.create(n_orig, n_orig + n_fwd * 0.96, 1)
				var n_wh: Dictionary = get_world_3d().direct_space_state.intersect_ray(n_wq)
				if not n_wh.is_empty():
					npc_wall_obs = clampf((0.96 - n_orig.distance_to(n_wh["position"])) / 0.56, 0.0, 1.0)
			visuals.set_wall_obstruct(npc_wall_obs)
			visuals.set_cover_state(npc_cover_mode, 1.0 if (get_instance_id() % 2 == 0) else -1.0)
			visuals.set_limp_factor(1.0 if _leg_cripple_timer > 0.0 else 0.0)
			visuals.set_airborne_state(not on_floor_n and not npc_in_water, velocity.y, false)
			visuals.animate(anim_dt, spd, aiming_now, _combat_aim_pitch if aiming_now else 0.0, _npc_turn_bank, npc_fwd_lean, npc_in_water, gesture_now, crouch_now, npc_cover_mode != "", npc_reloading, npc_rprog)


func _push_prone_npc_from_wall(delta: float) -> void:
	if visuals == null or not is_instance_valid(visuals):
		return
	var space_p: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var orig_p: Vector3 = global_position + Vector3(0.0, 0.36, 0.0)
	var axis_p: Vector3 = Basis(Vector3.UP, visuals.rotation.y).z.normalized()
	for sgn: float in [1.0, -1.0]:
		var dir_p: Vector3 = axis_p * sgn
		var pq := PhysicsRayQueryParameters3D.create(orig_p, orig_p + dir_p * 0.90, 1)
		var ph: Dictionary = space_p.intersect_ray(pq)
		if not ph.is_empty():
			var pen: float = 0.90 - orig_p.distance_to(ph["position"])
			if pen > 0.01:
				velocity -= dir_p * minf(pen * 12.0, 3.2) * clampf(delta * 18.0, 0.15, 1.0)


func _sync_police_weapon_for_wanted() -> void:
	if visuals == null or role != "police" or faction != "police":
		return
	var desired_w: String = "nightstick" if GameState.wanted_level <= 1 else _cop_sidearm
	if GameState.wanted_level == 0:
		var gang_t: Node3D = _pick_combat_target(GameState.player)
		if gang_t != null and gang_t != GameState.player:
			desired_w = _cop_sidearm
	if visuals._active_weapon_id != desired_w:
		visuals.set_visible_weapon(desired_w)


func _update_gang_aggression(delta: float, player_ref: CharacterBody3D, dist_to_player: float) -> void:
	if mission_tag != "":
		if dist_to_player < 42.0:
			_provoked_by_player = true
			ai_state = "combat"
		return

	var rival: Node3D = _find_nearby_rival_gang_or_enemy(21.0)
	if rival != null:
		_combat_enemy = rival
		ai_state = "combat"
		return

	if faction == "vercetti_gang":
		if _combat_enemy == player_ref:
			_combat_enemy = null
		if _combat_enemy == null or not is_instance_valid(_combat_enemy) or (_combat_enemy is NpcActor and (_combat_enemy as NpcActor).is_dead):
			if ai_state == "combat":
				ai_state = "wander"
		return

	if _provoked_by_player:
		if player_ref != null and is_instance_valid(player_ref) and not bool(player_ref.get("is_wasted")) and dist_to_player < 46.0:
			ai_state = "combat"
		else:
			_provoked_by_player = false
			_combat_enemy = null
			ai_state = "wander"
		return

	var hostile_turf: bool = PedFactionData.is_faction_hostile_to_player(faction)
	var engage_dist: float = 18.5 if (faction == "haitians" and hostile_turf) else 9.5
	if hostile_turf and player_ref != null and is_instance_valid(player_ref) and not bool(player_ref.get("is_wasted")) and dist_to_player < engage_dist:
		var on_foot: bool = (player_ref.get("current_vehicle") == null) or (faction == "haitians")
		if on_foot and GameState.has_clear_world_los(global_position + Vector3(0.0, 1.45, 0.0), player_ref.global_position + Vector3(0.0, 1.2, 0.0)):
			_turf_stare_timer += delta * (3.2 if faction == "haitians" else (2.2 if _is_player_holding_gun(player_ref) else 1.0))
			if _turf_stare_timer >= 1.65:
				_turf_stare_timer = 0.0
				_provoked_by_player = true
				_combat_enemy = player_ref
				ai_state = "combat"
				_play_voice("taunt", true)
				_alert_faction_allies(player_ref, 22.0)
				return
	else:
		_turf_stare_timer = maxf(0.0, _turf_stare_timer - delta)


func _find_nearby_rival_gang_or_enemy(max_r: float) -> Node3D:
	if ((Engine.get_physics_frames() + absi(get_instance_id())) % 10) != 0 and _combat_enemy != null and is_instance_valid(_combat_enemy):
		if not (_combat_enemy is NpcActor and (_combat_enemy as NpcActor).is_dead):
			return _combat_enemy
	var tree: SceneTree = get_tree()
	if tree == null:
		return null
	var best: Node3D = null
	var best_d: float = max_r
	for n_node: Node in tree.get_nodes_in_group("npcs"):
		var other: NpcActor = n_node as NpcActor
		if other == null or other == self or not is_instance_valid(other) or other.is_dead:
			continue
		var is_rival: bool = false
		if PedFactionData.is_pedtype_threat(ped_type, other.ped_type):
			is_rival = true
		elif other.role == "gang" and PedFactionData.are_factions_hostile(faction, other.faction):
			is_rival = true
		elif faction == "vercetti_gang" and other._provoked_by_player and other.ai_state == "combat":
			is_rival = true
		if not is_rival:
			continue
		var d: float = global_position.distance_to(other.global_position)
		if d < best_d and GameState.has_clear_world_los(global_position + Vector3(0.0, 1.45, 0.0), other.global_position + Vector3(0.0, 1.25, 0.0)):
			best_d = d
			best = other
	return best


func _pick_combat_target(player_ref: CharacterBody3D) -> Node3D:
	if _combat_enemy != null and is_instance_valid(_combat_enemy):
		if _combat_enemy is NpcActor:
			if not (_combat_enemy as NpcActor).is_dead and global_position.distance_to(_combat_enemy.global_position) < 46.0:
				return _combat_enemy
			_combat_enemy = null
		elif _combat_enemy != player_ref or not bool(player_ref.get("is_wasted")):
			return _combat_enemy

	if GameState.peds_attack_player_cheat and role in ["civ", "gang"] and player_ref != null and is_instance_valid(player_ref) and not bool(player_ref.get("is_wasted")):
		if global_position.distance_to(player_ref.global_position) < 40.0:
			_combat_enemy = player_ref
			return player_ref

	if GameState.ped_riot_cheat and role in ["civ", "gang"]:
		var best_riot: Node3D = null
		var best_rd: float = 30.0
		for np_raw: Variant in GameState.get_cached_npcs():
			if not is_instance_valid(np_raw):
				continue
			var o_npc: NpcActor = np_raw as NpcActor
			if o_npc == null or o_npc == self or not is_instance_valid(o_npc) or o_npc.is_dead or o_npc.role == "clerk":
				continue
			var rd: float = global_position.distance_to(o_npc.global_position)
			if rd < best_rd:
				best_rd = rd
				best_riot = o_npc
		if player_ref != null and is_instance_valid(player_ref) and not bool(player_ref.get("is_wasted")):
			var pd_r: float = global_position.distance_to(player_ref.global_position)
			if pd_r < best_rd and (absi(get_instance_id()) % 3 == 0):
				best_riot = player_ref
		if best_riot != null:
			_combat_enemy = best_riot
			return best_riot

	if role in ["police", "swat"] and GameState.wanted_level <= 0:
		if faction == "army" and player_ref != null and is_instance_valid(player_ref) and not bool(player_ref.get("is_wasted")) and not GameState.is_wearing_cop_uniform():
			if global_position.distance_to(player_ref.global_position) < 42.0:
				return player_ref
		var near_gang: Node3D = null
		var best_gd: float = 28.0
		for en_raw: Variant in GameState.get_cached_enemies():
			if not is_instance_valid(en_raw):
				continue
			var g_npc: NpcActor = en_raw as NpcActor
			if g_npc == null or not is_instance_valid(g_npc) or g_npc.is_dead:
				continue
			if g_npc.ai_state == "combat" and g_npc._has_active_firearm():
				var gd: float = global_position.distance_to(g_npc.global_position)
				if gd < best_gd:
					best_gd = gd
					near_gang = g_npc
		if near_gang != null:
			return near_gang
		return null

	if role == "gang":
		var rival_t: Node3D = _find_nearby_rival_gang_or_enemy(26.0)
		if faction == "vercetti_gang":
			return rival_t
		if not _provoked_by_player and mission_tag == "":
			return rival_t

	return player_ref


func _update_patrol_police_observation(player_ref: CharacterBody3D, dist_to_player: float) -> void:
	if player_ref == null or not is_instance_valid(player_ref) or bool(player_ref.get("is_wasted")):
		return
	if dist_to_player > 20.0 or player_ref.get("current_vehicle") != null:
		return
	if not _is_player_aiming_gun(player_ref):
		return
	var my_eye: Vector3 = global_position + Vector3(0.0, 1.55, 0.0)
	var p_eye: Vector3 = player_ref.global_position + Vector3(0.0, 1.35, 0.0)
	if not GameState.has_clear_world_los(my_eye, p_eye):
		return
	var cam_p: Camera3D = player_ref.get("camera") as Camera3D
	if cam_p != null:
		var cam_f: Vector3 = -cam_p.global_transform.basis.z.normalized()
		var to_cop: Vector3 = (global_position + Vector3(0.0, 1.15, 0.0) - cam_p.global_position).normalized()
		if cam_f.dot(to_cop) > 0.92:
			_play_voice("chase", true)
			GameState.evaluate_crime("aim_at_police", player_ref.global_position)


func start_carjacked_reaction(eject_dir: Vector3, vehicle_type: String = "", right_door: bool = false, is_low: bool = false, is_quick: bool = false) -> void:
	if is_dead:
		return
	if vehicle_type != "":
		configure_driver_profile(vehicle_type)
	velocity = Vector3(eject_dir.x * 3.8, 2.2, eject_dir.z * 3.8)
	_knockdown_timer = 1.35
	collision_layer = 0
	if visuals != null and is_instance_valid(visuals):
		if Vector2(eject_dir.x, eject_dir.z).length() > 0.1:
			visuals.rotation.y = atan2(eject_dir.x, eject_dir.z)
		visuals.start_carjacked_knockdown(velocity, _knockdown_timer, int(get_instance_id()), right_door, is_low, is_quick)
	_play_voice("jacked", true)

	var player_ref: CharacterBody3D = GameState.player
	var player_armed: bool = _is_player_holding_gun(player_ref) and bool(ped_stat.get("gun_panic", true))
	var temper: int = int(ped_stat.get("temper", 28))
	var is_fem: bool = visuals != null and visuals._is_female_rig
	var lawfulness: int = int(ped_stat.get("lawfulness", 50))
	var sexiness: int = int(ped_stat.get("sexiness", 50))
	var avoid_player: bool = PedFactionData.pedtype_avoids(ped_type, "PLAYER1") and sexiness < 80
	if role in ["police", "swat"]:
		ai_state = "combat"
	elif role == "gang" and faction != "vercetti_gang":
		_provoked_by_player = true
		_combat_enemy = player_ref
		ai_state = "combat"
		_alert_faction_allies(player_ref, 24.0)
	elif not is_fem and not player_armed and temper >= 58 and lawfulness < 75 and randf() < clampf(float(temper) / 95.0, 0.35, 0.85):
		_combat_enemy = player_ref
		ai_state = "brawl"
		_state_timer = 10.5
	else:
		if avoid_player or player_armed or is_fem:
			_play_voice("panic", true)
		if player_ref != null and is_instance_valid(player_ref):
			_flee_origin = player_ref.global_position
		ai_state = "flee"
		_state_timer = 8.5


func start_crash_driver_reaction(impact_speed: float, vehicle_type: String = "", from_attack: bool = false) -> void:
	if is_dead:
		return
	if vehicle_type != "":
		configure_driver_profile(vehicle_type)
	var player_ref: CharacterBody3D = GameState.player
	var is_fem: bool = visuals != null and visuals._is_female_rig
	var temper: int = int(ped_stat.get("temper", 28))
	if from_attack or (_is_player_holding_gun(player_ref) and bool(ped_stat.get("gun_panic", true))) or is_fem or int(ped_stat.get("fear", 55)) >= 68:
		_play_voice("panic", true)
		if player_ref != null and is_instance_valid(player_ref):
			_flee_origin = player_ref.global_position
		ai_state = "flee"
		_state_timer = 8.5
	elif temper >= 62 and impact_speed > 7.0:
		_play_voice("fight", true)
		_combat_enemy = player_ref
		ai_state = "brawl"
		_state_timer = 11.0
	else:
		_play_voice("crash", true)
		ai_state = "driver_argue"
		_state_timer = 6.5
		_argue_elapsed = 0.0
		_bark_timer = 2.4


func _init_ped_route() -> void:
	_ped_route_ready = true
	_walk_speed_mult = lerpf(0.84, 1.22, float(absi(get_instance_id()) % 17) / 16.0)


func _compute_vc_real_pedestrian_velocity() -> Vector3:
	var vc_world: ViceCityWorld = GameState.city_root as ViceCityWorld
	if vc_world == null:
		return Vector3.ZERO
	_waiting_at_light = false

	if _vc_ped_cur < 0 or _vc_ped_next < 0:
		var snapped: Dictionary = vc_world.snap_ped_to_graph(global_position)
		if snapped.is_empty():
			return Vector3.ZERO
		bind_vc_ped_link(int(snapped["cur_id"]), int(snapped["next_id"]), int(snapped["cross"]))

	var p_nxt: Vector3 = vc_world.get_ped_node_pos(_vc_ped_next)
	var to_nxt := Vector3(p_nxt.x - global_position.x, 0.0, p_nxt.z - global_position.z)
	var dist_nxt: float = to_nxt.length()

	if dist_nxt < 1.65:
		var nxt_info: Dictionary = vc_world.pick_next_ped_node(_vc_ped_next, _vc_ped_cur)
		if not nxt_info.is_empty():
			bind_vc_ped_link(_vc_ped_next, int(nxt_info["next_id"]), int(nxt_info["cross"]))
			p_nxt = vc_world.get_ped_node_pos(_vc_ped_next)
			to_nxt = Vector3(p_nxt.x - global_position.x, 0.0, p_nxt.z - global_position.z)
			dist_nxt = to_nxt.length()

	if dist_nxt < 0.05:
		return Vector3.ZERO

	var dir_v: Vector3 = to_nxt / dist_nxt
	var lat_v := Vector3(-dir_v.z, 0.0, dir_v.x)

	if _vc_ped_cross > 0 and dist_nxt > 4.5:
		var sig: Dictionary = GameState.get_intersection_light(p_nxt.x, p_nxt.z)
		var cross_ns: bool = absf(dir_v.z) >= absf(dir_v.x)
		var car_sig: String = String(sig["ew" if cross_ns else "ns"])
		if car_sig != "RED":
			_waiting_at_light = true
			_wait_facing_yaw = atan2(-dir_v.x, -dir_v.z)
			return Vector3.ZERO

	var base_spd: float = 2.65 if GameState.rain_intensity > 0.45 else (2.05 if _vc_ped_cross > 0 else 1.52 * _walk_speed_mult)
	return (dir_v + lat_v * (_personal_offset * 0.14)).normalized() * base_spd


func _compute_city_pedestrian_velocity() -> Vector3:
	if not _ped_route_ready:
		_init_ped_route()
	if GameState.city_root is ViceCityWorld:
		return _compute_vc_real_pedestrian_velocity()
	_waiting_at_light = false
	return Vector3.ZERO


func _try_trigger_vehicle_evasion(dist_to_player: float) -> void:
	if _evade_stage != "" or _evade_cd > 0.0 or _dodge_timer > 0.0 or dist_to_player > 56.0:
		return
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var space_e: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	for v_node: Node in tree.get_nodes_in_group("vehicles"):
		var vh: VehicleActor = v_node as VehicleActor
		if vh == null or not is_instance_valid(vh) or vh.is_destroyed or vh.domain != "land":
			continue
		if absf(global_position.y - vh.global_position.y) > 2.4:
			continue
		var v_horiz := Vector3(vh.velocity.x, 0.0, vh.velocity.z)
		var spd_mps: float = v_horiz.length()
		if spd_mps <= 5.0:
			continue
		var v_dir: Vector3 = v_horiz / spd_mps
		var is_bike_vh: bool = vh.visual_class in ["motorcycle", "scooter", "moped", "sport_bike", "chopper", "dirt_bike"]
		var veh_half_len: float = 1.05 if is_bike_vh else 2.35
		var veh_half_wid: float = 0.48 if is_bike_vh else 1.02
		var rel: Vector3 = global_position - vh.global_position
		rel.y = 0.0
		var center_fwd: float = rel.dot(v_dir)
		var dist_from_bumper: float = center_fwd - veh_half_len
		var max_lookahead: float = spd_mps * 1.0 + (2.0 if is_bike_vh else 0.0)
		if dist_from_bumper <= 0.05 or dist_from_bumper > max_lookahead:
			continue
		var veh_fwd_axis: Vector3 = -vh.global_transform.basis.z
		veh_fwd_axis.y = 0.0
		var is_reversing: bool = veh_fwd_axis.length_squared() > 0.01 and veh_fwd_axis.normalized().dot(v_dir) < -0.25
		var right_dir := Vector3(-v_dir.z, 0.0, v_dir.x)
		var signed_lat: float = rel.dot(right_dir)
		var lat_dist: float = absf(signed_lat)
		var corridor_half: float = (veh_half_wid + 0.50) * (1.6 if is_reversing else 1.0)
		if lat_dist > corridor_half:
			continue
		var use_step: bool = false
		if spd_mps <= 15.0:
			use_step = (lat_dist > maxf(0.18, veh_half_wid - 0.50))
		else:
			use_step = (lat_dist > veh_half_wid + 0.10)

		var side_sign: float = 1.0 if signed_lat >= 0.0 else -1.0
		if lat_dist < 0.12:
			side_sign = 1.0 if (absi(get_instance_id()) % 2 == 0) else -1.0
		var cand_a: Vector3 = right_dir * side_sign
		var cand_b: Vector3 = -cand_a
		var orig_e: Vector3 = global_position + Vector3(0.0, 0.65, 0.0)
		var probe_len: float = 1.65 if use_step else 3.30
		var hit_a: Dictionary = space_e.intersect_ray(PhysicsRayQueryParameters3D.create(orig_e, orig_e + cand_a * probe_len, 1))
		var clear_a: float = orig_e.distance_to(hit_a["position"]) if not hit_a.is_empty() else probe_len
		if GameState.is_water_xz(global_position.x + cand_a.x * 2.2, global_position.z + cand_a.z * 2.2):
			clear_a = 0.0
		var escape_dir: Vector3 = cand_a
		if clear_a < 1.65 and lat_dist < 0.52:
			var hit_b: Dictionary = space_e.intersect_ray(PhysicsRayQueryParameters3D.create(orig_e, orig_e + cand_b * probe_len, 1))
			var clear_b: float = orig_e.distance_to(hit_b["position"]) if not hit_b.is_empty() else probe_len
			if not GameState.is_water_xz(global_position.x + cand_b.x * 2.2, global_position.z + cand_b.z * 2.2) and clear_b > clear_a + 0.65:
				escape_dir = cand_b
				clear_a = clear_b
		if bool(ped_stat.get("no_dive", false)):
			use_step = true
		if not use_step and clear_a < 1.45:
			use_step = true
			escape_dir = (escape_dir * 0.55 + v_dir * 0.45).normalized()

		_evade_threat_pos = vh.global_position
		_idle_stop_timer = 0.0
		_waiting_at_light = false
		_evade_elapsed = 0.0
		_evade_move_dir = escape_dir
		if use_step:
			_evade_stage = "step"
			_evade_dur = CharacterVisuals.get_motion_clip_duration("evade_step", 1.033)
			var face_veh: Vector3 = -escape_dir
			_evade_facing_yaw = atan2(-face_veh.x, -face_veh.z)
			if visuals != null and is_instance_valid(visuals):
				visuals.rotation.y = lerp_angle(visuals.rotation.y, _evade_facing_yaw, 0.65)
				visuals.set_action_clip_state("evade_step", 0.0)
		else:
			_evade_stage = "dive"
			_evade_dur = CharacterVisuals.get_motion_clip_duration("evade_dive", 2.367)
			_evade_facing_yaw = atan2(-escape_dir.x, -escape_dir.z)
			if visuals != null and is_instance_valid(visuals):
				visuals.rotation.y = _evade_facing_yaw
				visuals.set_action_clip_state("evade_dive", 0.0)
		if randf() < 0.72:
			_play_voice("dodge")
		return


func _check_street_interactions(player_ref: CharacterBody3D, dist_to_player: float) -> void:
	if player_ref == null or not is_instance_valid(player_ref):
		return

	# B. 被枪口直接瞄准：帮派群体反击，平民惊恐抱头逃散
	if _aim_panic_cd <= 0.0 and dist_to_player < 17.0 and _is_player_aiming_gun(player_ref):
		var cam_p: Camera3D = player_ref.get("camera") as Camera3D
		if cam_p != null:
			var cf: Vector3 = -cam_p.global_transform.basis.z.normalized()
			var to_me: Vector3 = (global_position + Vector3(0.0, 1.15, 0.0) - cam_p.global_position).normalized()
			if cf.dot(to_me) > 0.94 and GameState.has_clear_world_los(global_position + Vector3(0.0, 1.45, 0.0), player_ref.global_position + Vector3(0.0, 1.3, 0.0)):
				_aim_panic_cd = 4.0
				if role == "gang":
					if faction != "vercetti_gang":
						_provoked_by_player = true
						_combat_enemy = player_ref
						ai_state = "combat"
						_play_voice("fight", true)
						_alert_faction_allies(player_ref, 26.0)
				elif not bool(ped_stat.get("gun_panic", true)) and int(ped_stat.get("temper", 28)) >= 75:
					_combat_enemy = player_ref
					ai_state = "brawl"
					_state_timer = 9.0
					_play_voice("fight", true)
				else:
					_play_voice("panic", true)
					_flee_origin = player_ref.global_position
					_ped_cower_timer = randf_range(0.38, 0.75)
					ai_state = "flee"
					_state_timer = 8.5
				return

	# C. 冲刺撞肩：女性或胆小市民绝不会挥拳，仅帮派或极少数硬汉连续被撞才动手
	if _bump_cd <= 0.0 and dist_to_player < 1.06 and player_ref.get("current_vehicle") == null:
		var p_spd: float = Vector2(player_ref.velocity.x, player_ref.velocity.z).length()
		if p_spd > 3.8:
			_bump_cd = 3.0
			_bump_count += 1
			var push_d: Vector3 = (global_position - player_ref.global_position)
			push_d.y = 0.0
			if push_d.length() > 0.05:
				_dodge_vel = push_d.normalized() * 2.8
				_dodge_timer = 0.28
			var is_fem: bool = visuals != null and visuals._is_female_rig
			var temper: int = int(ped_stat.get("temper", 28))
			if role == "gang":
				if faction != "vercetti_gang":
					_play_voice("taunt")
					if _bump_count >= 2 or PedFactionData.is_faction_hostile_to_player(faction):
						_provoked_by_player = true
						_combat_enemy = player_ref
						ai_state = "combat"
						_alert_faction_allies(player_ref, 20.0)
			elif is_fem or int(ped_stat.get("fear", 55)) >= 72:
				_play_voice("bump")
				if _bump_count >= 2:
					_flee_origin = player_ref.global_position
					ai_state = "flee"
					_state_timer = 6.5
			else:
				_play_voice("bump")
				if temper >= 72 and (_bump_count >= 2 or randf() < 0.22) and not _is_player_holding_gun(player_ref):
					_combat_enemy = player_ref
					ai_state = "brawl"
					_state_timer = 8.0


func trigger_street_panic(origin: Vector3) -> void:
	if is_dead or role in ["police", "swat", "gang", "clerk"]:
		return
	if not bool(ped_stat.get("gun_panic", true)):
		return
	_flee_origin = origin
	var away: Vector3 = global_position - origin
	away.y = 0.0
	var d_orig: float = away.length()
	if d_orig > 0.1:
		_wander_yaw = atan2(-away.x, -away.z) + randf_range(-0.35, 0.35)
	if ai_state != "flee":
		if d_orig < 15.0:
			_ped_cower_timer = randf_range(0.30, 0.68)
		if randf() < 0.42:
			_play_voice("panic")
	ai_state = "flee"
	_state_timer = maxf(_state_timer, 9.5)


func react_to_car_horn(veh_pos: Vector3, veh_fwd: Vector3) -> void:
	if is_dead or role not in ["civ", "gang"] or _horn_react_cd > 0.0:
		return
	_horn_react_cd = 3.0
	var rel: Vector3 = global_position - veh_pos
	rel.y = 0.0
	var side_n: Vector3 = Vector3(-veh_fwd.z, 0.0, veh_fwd.x).normalized()
	if rel.dot(side_n) < 0.0:
		side_n = -side_n
	_dodge_vel = side_n * 3.6
	_dodge_timer = 0.58
	if randf() < 0.45:
		_play_voice("bump")


func _try_shoot_target(delta: float, target_actor: Node3D) -> void:
	if _npc_reload_timer > 0.0:
		_npc_reload_timer -= delta
		if _npc_reload_timer <= 0.0:
			_npc_mag_ammo = _npc_mag_max
		return

	_fire_timer -= delta
	if _fire_timer > 0.0:
		return

	var flat_to_t: Vector3 = target_actor.global_position - global_position
	flat_to_t.y = 0.0
	if flat_to_t.length() > 0.3:
		var facing_f: Vector3 = -Basis(Vector3.UP, visuals.rotation.y).z
		if facing_f.dot(flat_to_t.normalized()) < 0.90:
			return

	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var chest_n: Vector3 = global_position + Vector3(0.0, 1.32, 0.0)
	var t_aim_chk: Vector3 = target_actor.global_position + Vector3(0.0, 1.05, 0.0)
	if not GameState.has_clear_world_los(chest_n, t_aim_chk):
		_combat_los_ok = false
		return

	var wid: String = _get_active_weapon_id()
	if _carried_weapons.has(wid):
		var rem_rounds: int = int(_carried_weapons[wid])
		if rem_rounds <= 0:
			var fallback_melee: String = "nightstick" if _carried_weapons.has("nightstick") else "fists"
			if visuals != null and is_instance_valid(visuals):
				visuals.set_visible_weapon(fallback_melee)
			return
		_carried_weapons[wid] = maxi(0, rem_rounds - 1)
	if role == "swat":
		_fire_timer = randf_range(0.18, 0.34)
	elif wid in ["smg", "uzi", "tec9", "mp5"]:
		_fire_timer = randf_range(0.16, 0.30)
	elif wid in ["carbine", "ruger"]:
		_fire_timer = randf_range(0.22, 0.40)
	elif wid in ["shotgun", "chromegun"]:
		_fire_timer = randf_range(0.95, 1.45)
	else:
		_fire_timer = randf_range(0.52, 0.98)

	_npc_mag_ammo -= 1
	if _npc_mag_ammo <= 0:
		_npc_reload_max = 1.45 if wid in ["carbine", "ruger", "shotgun", "chromegun"] else 1.15
		_npc_reload_timer = _npc_reload_max
		AudioManager.play_sfx_3d("reload_rifle" if wid in ["carbine", "ruger", "shotgun", "chromegun"] else "reload_pistol", global_position, -9.5, randf_range(0.95, 1.05), 42.0)

	visuals.trigger_fire_recoil(wid)
	visuals.snap_combat_aim(_combat_aim_pitch, _leg_cripple_timer > 0.0 or _tactical_crouch, false)
	var muzzle: Vector3 = visuals.get_muzzle_global_pos()
	var target: Vector3 = target_actor.global_position + Vector3(randf_range(-0.48, 0.48), randf_range(0.75, 1.42), randf_range(-0.48, 0.48))
	if role in ["police", "swat"] and GameState.wanted_level >= 2 and target_actor == GameState.player and target_actor.get("current_vehicle") != null:
		var p_car: VehicleActor = target_actor.get("current_vehicle") as VehicleActor
		if p_car != null and is_instance_valid(p_car) and p_car.domain == "land" and not p_car.is_destroyed and randf() < 0.32:
			var intact_wheels: Array[int] = []
			for wi: int in range(p_car.get_wheel_count()):
				if not p_car.tire_blown[wi]:
					intact_wheels.append(wi)
			if not intact_wheels.is_empty():
				var pick_w: int = intact_wheels[randi() % intact_wheels.size()]
				target = p_car.get_wheel_world_pos(pick_w) + Vector3(randf_range(-0.18, 0.18), randf_range(-0.08, 0.10), randf_range(-0.18, 0.18))
	var shot_dir: Vector3 = (target - muzzle).normalized() if target.distance_to(muzzle) > 0.25 else visuals.get_muzzle_forward()
	var world_p: Node3D = get_parent() as Node3D
	WeaponSystem.spawn_muzzle_flash(world_p, muzzle, shot_dir, wid)
	WeaponSystem.spawn_shell_casing(world_p, visuals.get_breech_global_pos(), visuals.get_weapon_right_dir(), wid)

	var mw_q := PhysicsRayQueryParameters3D.create(chest_n, muzzle, 1 | 4 | 16)
	mw_q.exclude = [get_rid()]
	mw_q.hit_from_inside = true
	mw_q.hit_back_faces = true
	var mw_hit: Dictionary = space.intersect_ray(mw_q)
	var ray_orig_n: Vector3 = chest_n if not mw_hit.is_empty() else muzzle
	var q := PhysicsRayQueryParameters3D.create(ray_orig_n, ray_orig_n + shot_dir * 65.0, 1 | 2 | 4 | 8 | 16)
	q.exclude = [get_rid()]
	q.hit_from_inside = true
	q.hit_back_faces = true
	var hit: Dictionary = space.intersect_ray(q)
	var end_p: Vector3 = target
	if not hit.is_empty():
		end_p = hit["position"]
		var hit_n: Vector3 = hit.get("normal", -shot_dir)
		var col: Object = hit["collider"]
		var surf_t: String = "concrete"
		if col is CharacterBody3D:
			surf_t = "flesh"
		elif col is VehicleActor:
			surf_t = "metal"
		WeaponSystem.spawn_surface_impact(world_p, end_p, hit_n, surf_t)
		var same_team_ff: bool = false
		if col is NpcActor:
			var other_n: NpcActor = col as NpcActor
			if role in ["police", "swat"] and other_n.role in ["police", "swat"]:
				same_team_ff = true
			elif role == "gang" and other_n.role == "gang" and other_n.faction == faction:
				same_team_ff = true
		elif faction == "vercetti_gang" and col == GameState.player:
			same_team_ff = true
		if col != null and not same_team_ff and col.has_method("apply_damage"):
			var dmg: float = 0.0
			if col is VehicleActor:
				dmg = 42.0 if wid in ["shotgun", "chromegun"] else (28.0 if wid in ["carbine", "ruger"] else (18.0 if wid in ["smg", "uzi", "tec9", "mp5"] else 22.0))
				(col as VehicleActor).apply_ballistic_damage(dmg, end_p, ray_orig_n, self)
			else:
				dmg = 15.0 if wid in ["shotgun", "chromegun"] else (10.5 if role == "swat" else (7.5 if role == "police" else 8.5))
				col.call("apply_damage", dmg, end_p, self)
	WeaponSystem.spawn_tracer(world_p, muzzle + shot_dir * 0.08, end_p, Color(1.0, 0.84, 0.44), 205.0)
	var npc_gun_sfx: String = "shotgun" if wid in ["shotgun", "chromegun"] else ("m4" if wid in ["carbine", "ruger"] else ("mp5" if wid == "mp5" else ("uzi" if wid in ["smg", "uzi", "tec9"] else "pistol")))
	AudioManager.play_sfx_3d(npc_gun_sfx, global_position, -6.5, randf_range(0.95, 1.06), 72.0)


func panic_nearby(origin: Vector3) -> void:
	if is_dead or role == "clerk":
		return
	if ai_state == "sunbathe" and global_position.distance_to(origin) < 32.0:
		_clear_sunbathe_pose(true)
	if faction == "security" and global_position.distance_to(origin) < 28.0 and GameState.player != null and is_instance_valid(GameState.player):
		_alert_security_pack(GameState.player, 34.0)
		return
	if role == "civ" and (bool(ped_stat.get("gun_panic", true)) or (int(ped_stat.get("flags", 0)) & 128) != 0 or PedFactionData.pedtype_has_threat(ped_type, "GUN") or PedFactionData.pedtype_has_threat(ped_type, "EXPLOSION")) and global_position.distance_to(origin) < maxf(17.0, float(ped_stat.get("flee_distance", 17.0)) * 1.6):
		if ai_state != "brawl":
			_flee_origin = origin
			ai_state = "flee"
			_state_timer = 7.5
	elif role == "gang" and mission_tag != "" and global_position.distance_to(origin) < 38.0:
		ai_state = "combat"


func apply_vehicle_hit(from_pos: Vector3, veh_vel: Vector3, attacker: Node) -> void:
	if is_dead or _veh_hit_cd > 0.0:
		return
	var impact_spd: float = veh_vel.length()
	if impact_spd < 1.25:
		return
	var was_down: bool = (_knockdown_timer > 0.0)
	_veh_hit_cd = 0.75 if was_down else 1.15
	_last_hit_from_vehicle = true
	var away: Vector3 = (global_position - from_pos)
	away.y = 0.0
	if away.length() > 0.05:
		away = away.normalized()
	else:
		away = Vector3(1.0, 0.0, 0.0)
	var dmg: float = 0.0
	if was_down:
		velocity = Vector3(veh_vel.x * 0.45 + away.x * 1.6, 1.15, veh_vel.z * 0.45 + away.z * 1.6)
		dmg = clampf(22.0 + impact_spd * 2.5, 24.0, 56.0)
		_knockdown_timer = maxf(_knockdown_timer, 1.45)
	elif impact_spd < 3.8:
		_dodge_vel = away * clampf(impact_spd * 1.15, 2.0, 3.8)
		_dodge_timer = 0.45
		velocity = Vector3(veh_vel.x * 0.42 + away.x * 2.0, 1.1, veh_vel.z * 0.42 + away.z * 2.0)
		dmg = lerpf(4.0, 11.0, clampf((impact_spd - 1.25) / 2.55, 0.0, 1.0))
	else:
		var launch_y: float = clampf(impact_spd * 0.30, 2.0, 7.6)
		velocity = Vector3(veh_vel.x * 0.78 + away.x * 2.2, launch_y, veh_vel.z * 0.78 + away.z * 2.2)
		if impact_spd < 11.5:
			dmg = lerpf(14.0, 36.0, clampf((impact_spd - 3.8) / 7.7, 0.0, 1.0))
			_knockdown_timer = 1.85
		elif impact_spd < 22.0:
			dmg = lerpf(36.0, 88.0, clampf((impact_spd - 11.5) / 10.5, 0.0, 1.0))
			_knockdown_timer = 2.20
		else:
			dmg = 88.0 + (impact_spd - 22.0) * 5.2
			_knockdown_timer = 2.40
		collision_layer = 0
		if visuals != null and is_instance_valid(visuals):
			visuals.start_knockdown(velocity, _knockdown_timer, int(get_instance_id()), false)
	var world_fx: Node = get_parent()
	if world_fx != null and impact_spd >= 4.2:
		WeaponSystem.spawn_impact_sparks(world_fx, global_position + Vector3(0.0, 0.95, 0.0), Color(0.88, 0.08, 0.12))
	AudioManager.play_sfx_3d("ped_hit_car", global_position, -6.5 if impact_spd < 4.0 else -3.5, randf_range(0.94, 1.06), 45.0)
	if randf() < 0.75:
		_play_voice("grunt", true)
	apply_damage(dmg, global_position + Vector3(0.0, 0.9, 0.0), attacker)
	_last_hit_from_vehicle = false


func apply_melee_damage(amount: float, hit_pos: Vector3, attacker: Node = null, force_knockdown: bool = false) -> void:
	_in_melee_hit = true
	_force_melee_knockdown = force_knockdown
	apply_damage(amount, hit_pos, attacker)
	_in_melee_hit = false
	_force_melee_knockdown = false


func apply_damage(amount: float, hit_pos: Vector3, attacker: Node = null) -> void:
	if is_dead:
		return
	visuals.set_phone_visible(false)
	_pending_melee_timer = 0.0
	_pending_melee_target = null

	var rel_y: float = hit_pos.y - global_position.y
	var is_headshot: bool = (not _in_melee_hit and not _last_hit_from_vehicle and rel_y >= 1.44 and amount < 180.0)
	var attacker_wid: String = ""
	if attacker == GameState.player and GameState.player != null and is_instance_valid(GameState.player):
		var atk_wcfg: Dictionary = WeaponCatalog.get_by_index(int(GameState.player.get("weapon_index")))
		attacker_wid = String(atk_wcfg.get("id", ""))
	elif attacker is NpcActor and is_instance_valid(attacker):
		attacker_wid = (attacker as NpcActor)._get_active_weapon_id()
	var gun_can_decap: bool = is_headshot and WeaponCatalog.can_decapitate_head(attacker_wid)
	var weakness_mult: float = clampf(float(ped_stat.get("defend_weakness", 1.0)), 0.4, 3.0) if (_in_melee_hit and mission_tag == "" and amount < 500.0) else 1.0
	var final_dmg: float = maxf(amount * 2.65, hp + 25.0) if gun_can_decap else (amount * weakness_mult * (1.85 if is_headshot else 1.0))
	if rel_y < 0.78 and not is_headshot and not _in_melee_hit:
		_leg_cripple_timer = 3.5

	if not is_headshot and armor > 0.0:
		var absorbed: float = minf(armor, final_dmg)
		armor -= absorbed
		final_dmg -= absorbed
	hp -= final_dmg
	if hp > 0.0 and not _last_hit_from_vehicle:
		_play_voice("grunt", true)

	if visuals != null and is_instance_valid(visuals):
		var hit_zone: String = "torso"
		if is_headshot:
			hit_zone = "head"
		elif rel_y < 0.78 and not _in_melee_hit:
			hit_zone = "legs"
		elif _in_melee_hit or (attacker != null and attacker is Node3D and global_position.distance_to((attacker as Node3D).global_position) < 2.2 and amount < 65.0):
			hit_zone = "gut" if (rel_y < 1.02 and (absi(int(hp * 10.0)) % 3 == 0)) else "melee"
		else:
			var local_hit: Vector3 = visuals.global_transform.basis.orthonormalized().transposed() * (hit_pos - global_position)
			if absf(local_hit.x) > 0.16:
				hit_zone = "left" if local_hit.x < 0.0 else "right"
		_last_hit_zone = hit_zone
		if not _in_melee_hit and not is_headshot:
			var lh_rag: Vector3 = visuals.global_transform.basis.orthonormalized().transposed() * (hit_pos - global_position)
			if rel_y < 0.78:
				_last_hit_zone = "leg_l" if lh_rag.x < 0.0 else "leg_r"
			elif absf(lh_rag.x) > 0.18:
				_last_hit_zone = "arm_l" if lh_rag.x < 0.0 else "arm_r"
		var flinch_origin: Vector3 = (attacker as Node3D).global_position if (attacker is Node3D) else hit_pos
		visuals.trigger_hit_flinch(flinch_origin, 1.45 if is_headshot else clampf(0.85 + amount * 0.012, 0.85, 1.35), hit_zone)
		var one_hit_kd: bool = bool(ped_stat.get("one_hit_knockdown", false)) and (_in_melee_hit or amount >= 8.0)
		if hp > 0.0 and not _last_hit_from_vehicle and _knockdown_timer <= 0.0 and (_force_melee_knockdown or one_hit_kd or amount >= 68.0):
			_knockdown_timer = 1.85
			collision_layer = 0
			var kd_push := Vector3.ZERO
			if attacker is Node3D:
				var pd: Vector3 = global_position - (attacker as Node3D).global_position
				pd.y = 0.0
				if pd.length() > 0.05:
					kd_push = pd.normalized() * 2.6
			visuals.start_knockdown(velocity + kd_push + Vector3(0.0, 2.0, 0.0), _knockdown_timer, int(get_instance_id()), false)

	if attacker is Node3D and velocity.length() < 3.0:
		var push_dir: Vector3 = (global_position - (attacker as Node3D).global_position)
		push_dir.y = 0.0
		if push_dir.length() > 0.05:
			push_dir = push_dir.normalized()
			var knock_scale: float = 5.5 if amount > 90.0 else (3.2 if hp <= 0.0 else 0.95)
			velocity += Vector3(push_dir.x * knock_scale, 2.8 if amount > 90.0 else (1.1 if hp <= 0.0 else 0.25), push_dir.z * knock_scale)

	var used_gun: bool = (not _last_hit_from_vehicle) and (not _in_melee_hit) and (
		(attacker == GameState.player and _is_player_holding_gun(GameState.player))
		or (attacker is NpcActor and (attacker as NpcActor)._has_active_firearm())
	)

	if hp > 0.0:
		if role == "civ":
			var is_fem: bool = visuals != null and visuals._is_female_rig
			var temper: int = int(ped_stat.get("temper", 28))
			var panic_from_gun: bool = used_gun and bool(ped_stat.get("gun_panic", true))
			if is_fem or panic_from_gun or temper < 38:
				if attacker is Node3D:
					_flee_origin = (attacker as Node3D).global_position
				ai_state = "flee"
				_state_timer = 8.5
			elif ai_state in ["brawl", "driver_brawl"] or temper >= 54 or (temper >= 44 and randf() < 0.35):
				if attacker is Node3D:
					_combat_enemy = attacker as Node3D
				ai_state = "brawl"
				_state_timer = 11.0
			else:
				if attacker is Node3D:
					_flee_origin = (attacker as Node3D).global_position
				ai_state = "flee"
				_state_timer = 8.5
		elif role == "gang":
			if attacker is Node3D and not (faction == "vercetti_gang" and attacker == GameState.player):
				_combat_enemy = attacker as Node3D
				if attacker == GameState.player:
					_provoked_by_player = true
				ai_state = "combat"
				_alert_faction_allies(attacker as Node3D, 26.0)
		elif role == "clerk" and mission_tag.begins_with("ammu_"):
			if attacker is Node3D:
				arm_clerk_for_retaliation(attacker as Node3D, "shotgun")
		elif role != "clerk":
			if attacker is Node3D:
				_combat_enemy = attacker as Node3D
			ai_state = "combat"

	if used_gun or amount >= 65.0:
		for n: Node in get_tree().get_nodes_in_group("npcs"):
			if n != self and n.has_method("panic_nearby"):
				n.call("panic_nearby", hit_pos)

	var killed: bool = hp <= 0.0
	if killed:
		if _shopping_bag_node != null and is_instance_valid(_shopping_bag_node):
			_shopping_bag_node.visible = false
		was_killed_by_headshot = is_headshot
		was_killed_by_vehicle = _last_hit_from_vehicle
		var killer_is_pl: bool = (attacker == GameState.player) or (attacker is VehicleActor and (attacker as VehicleActor).driver_player == GameState.player)
		was_killed_by_player = killer_is_pl
		was_killed_by_driveby = killer_is_pl and (not _last_hit_from_vehicle) and (GameState.player != null and is_instance_valid(GameState.player) and GameState.player.get("current_vehicle") != null)
		if not killer_is_pl:
			GameState.people_wasted_by_others += 1
	var blade_decap: bool = false
	var from_player_team: bool = (attacker == GameState.player or (attacker != null and attacker.is_in_group("player_allies") and role != "civ"))
	if attacker == GameState.player or (from_player_team and role != "civ"):
		if attacker == GameState.player:
			GameState.notify_hit(killed, is_headshot)
			if killed:
				if role in ["police", "swat", "fbi", "army", "security"]:
					GameState.law_killed += 1
				elif is_street_criminal:
					GameState.criminals_killed += 1
				elif role == "gang" or PedFactionData.is_gang_faction(faction):
					GameState.record_gang_kill(faction)
			if GameState.player != null and is_instance_valid(GameState.player):
				var p_wcfg: Dictionary = WeaponCatalog.get_by_index(int(GameState.player.get("weapon_index")))
				var p_wid: String = String(p_wcfg.get("id", ""))
				if p_wid in ["chainsaw", "katana", "machete", "cleaver"] and global_position.distance_to(GameState.player.global_position) < 2.6:
					blade_decap = killed
					if not is_headshot:
						GameState.headshot_triggered.emit()
		if role in ["police", "swat"]:
			if killed:
				GameState.evaluate_crime("kill_police", global_position, {"exclude_npc": self})
			elif _last_hit_from_vehicle:
				GameState.evaluate_crime("hit_police_veh", global_position, {"exclude_npc": self})
			elif used_gun:
				GameState.evaluate_crime("shoot_police", global_position, {"exclude_npc": self})
			else:
				GameState.evaluate_crime("assault_police", global_position, {"exclude_npc": self})
		elif role in ["civ", "clerk"] and attacker == GameState.player:
			if is_street_criminal:
				if not used_gun and not _last_hit_from_vehicle and not _good_citizen_paid:
					_good_citizen_paid = true
					GameState.add_cash(50)
					GameState.good_citizen_bonuses += 1
					GameState.show_help_message("好市民奖：协助巡警制服嫌犯，获得奖金 $50！", 3.8)
			elif _last_hit_from_vehicle:
				GameState.evaluate_crime("hit_civ_veh", global_position, {"fatal": killed, "exclude_npc": self})
			elif killed:
				GameState.evaluate_crime("kill_civ_gun" if used_gun else "kill_civ_melee", global_position, {"exclude_npc": self})
			else:
				GameState.evaluate_crime("assault_civ", global_position, {"exclude_npc": self})
		elif role == "gang" and killed and attacker == GameState.player:
			GameState.evaluate_crime("kill_gang", global_position, {"exclude_npc": self})

	if killed:
		_die(gun_can_decap or blade_decap)


func arm_clerk_for_retaliation(target: Node3D, weapon_id: String = "shotgun") -> void:
	if is_dead:
		return
	_carried_weapons[weapon_id] = WeaponCatalog.get_ped_initial_ammo(weapon_id)
	_npc_mag_max = maxi(6, int(WeaponCatalog.get_by_id(weapon_id).get("clip_size", 8)))
	_npc_mag_ammo = _npc_mag_max
	if visuals != null and is_instance_valid(visuals):
		visuals.set_visible_weapon(weapon_id)
	_combat_enemy = target
	ai_state = "combat"


func configure_club_dancer(base_yaw_rad: float) -> void:
	_dance_base_yaw = base_yaw_rad
	ai_state = "club_dance"
	if visuals != null and is_instance_valid(visuals):
		visuals.rotation.y = base_yaw_rad


func configure_indoor_stroll(pt_a: Vector3, pt_b: Vector3) -> void:
	_indoor_patrol_a = pt_a
	_indoor_patrol_b = pt_b
	_indoor_patrol_to_b = true
	ai_state = "indoor_stroll"


func start_sunbathing(towel_color: Color = Color(0.96, 0.34, 0.56)) -> void:
	ai_state = "sunbathe"
	_sunbathe_elapsed = 0.0
	if _sunbathe_towel == null:
		_sunbathe_towel = MeshInstance3D.new()
		if _sunbathe_towel_quad == null:
			_sunbathe_towel_quad = QuadMesh.new()
			_sunbathe_towel_quad.size = Vector2(0.95, 1.92)
		_sunbathe_towel.mesh = _sunbathe_towel_quad
		_sunbathe_towel.rotation.x = -PI * 0.5
		_sunbathe_towel.position = Vector3(0.0, 0.03, 0.15)
		var tm := StandardMaterial3D.new()
		tm.albedo_color = towel_color
		tm.roughness = 0.92
		_sunbathe_towel.material_override = tm
		add_child(_sunbathe_towel)


func _clear_sunbathe_pose(is_escape: bool = false) -> void:
	if visuals != null and is_instance_valid(visuals):
		visuals.rotation.x = 0.0
		visuals.position.y = 0.0
		visuals.trigger_sunbathe_exit(is_escape)


func _scan_medic_cpr_target() -> void:
	if get_tree() == null:
		return
	var best_dead: NpcActor = null
	var best_d: float = 30.0
	for n: Node in get_tree().get_nodes_in_group("npcs"):
		var dead_p: NpcActor = n as NpcActor
		if dead_p == null or dead_p == self or not is_instance_valid(dead_p):
			continue
		if not dead_p.is_dead or dead_p._cpr_claimed:
			continue
		var d: float = global_position.distance_to(dead_p.global_position)
		if d < best_d:
			best_d = d
			best_dead = dead_p
	if best_dead != null:
		best_dead._cpr_claimed = true
		_cpr_target = best_dead
		_cpr_timer = 0.0
		ai_state = "medic_cpr"


func revive_from_medic_cpr() -> void:
	if not is_dead:
		return
	is_dead = false
	_cpr_claimed = false
	hp = maxf(45.0, max_hp * 0.5)
	collision_layer = 8
	ai_state = "wander"
	_state_timer = 4.0
	if visuals != null and is_instance_valid(visuals):
		visuals.rotation = Vector3.ZERO
		visuals.position = Vector3.ZERO
		visuals.setup_style(PedFactionData.faction_to_visual_preset(role, faction), _seed_val)


func _scan_prostitute_customer(delta: float, player_ref: CharacterBody3D, dist_to_player: float) -> void:
	if player_ref == null or not is_instance_valid(player_ref) or dist_to_player > 11.0:
		_prostitute_wait_timer = 0.0
		return
	var p_veh: VehicleActor = player_ref.get("current_vehicle") as VehicleActor
	if p_veh == null or not is_instance_valid(p_veh) or p_veh.domain != "land" or p_veh.is_motorcycle() or p_veh.is_police or p_veh.is_tank():
		_prostitute_wait_timer = 0.0
		return
	if absf(p_veh.current_speed) > 0.85 or GameState.wanted_level > 0:
		_prostitute_wait_timer = 0.0
		return
	_prostitute_wait_timer += delta
	if _prostitute_wait_timer >= 1.1:
		_prostitute_wait_timer = 0.0
		_prostitute_car = p_veh
		ai_state = "prostitute_approach"


func _tick_prostitute_ride(delta: float, player_ref: CharacterBody3D) -> void:
	if _prostitute_car == null or not is_instance_valid(_prostitute_car) or _prostitute_car.is_destroyed or _prostitute_car.driver_player == null or player_ref == null:
		_exit_prostitute_car()
		return
	var seat_p: Dictionary = _prostitute_car.get_seat_local_pose(true)
	var xf: Transform3D = _prostitute_car.visual_root.global_transform if (_prostitute_car.visual_root != null and is_instance_valid(_prostitute_car.visual_root)) else _prostitute_car.global_transform
	global_position = xf * (seat_p["pos"] as Vector3)
	if visuals != null and is_instance_valid(visuals):
		visuals.global_rotation = _prostitute_car.global_rotation
		visuals.set_seated_scale(float(seat_p["scale"]))
		visuals.animate(delta, 0.0, false, 0.0, 0.0, 0.0, false, "sitting_passenger")
	if absf(_prostitute_car.current_speed) > 0.55:
		if _prostitute_healed:
			_exit_prostitute_car()
		return
	var cur_hp: float = float(player_ref.get("hp"))
	if cur_hp >= 125.0 or GameState.cash < 10:
		_exit_prostitute_car()
		return
	_prostitute_tick_cd -= delta
	if _prostitute_tick_cd <= 0.0:
		_prostitute_tick_cd = 1.05
		if GameState.spend_cash(10):
			_prostitute_healed = true
			player_ref.set("hp", minf(125.0, cur_hp + 15.0))
			_prostitute_car._hydraulics_vel = 1.85
			_prostitute_car._impact_roll_vel = 1.45 if (randi() % 2 == 0) else -1.45
			if float(player_ref.get("hp")) >= 125.0:
				_exit_prostitute_car()


func _exit_prostitute_car() -> void:
	var car_ref: VehicleActor = _prostitute_car
	_prostitute_car = null
	in_vehicle = false
	collision_layer = 8
	if visuals != null and is_instance_valid(visuals):
		visuals.set_seated_scale(1.0)
		visuals.rotation.x = 0.0
		visuals.rotation.z = 0.0
	if car_ref != null and is_instance_valid(car_ref):
		car_ref.pulse_door_open(1, 0.85)
		global_position = car_ref.global_position + car_ref.global_transform.basis.x * (car_ref.get_half_width() + 0.85)
	ai_state = "wander"
	_state_timer = 8.0


func _scan_hop_in_girl_vehicle(delta: float, player_ref: CharacterBody3D, dist_to_player: float) -> void:
	if player_ref == null or not is_instance_valid(player_ref) or dist_to_player > 16.0:
		_hop_in_wait_timer = 0.0
		return
	var p_veh: VehicleActor = player_ref.get("current_vehicle") as VehicleActor
	if p_veh == null or not is_instance_valid(p_veh) or p_veh.get_passenger_capacity() <= 0 or absf(p_veh.current_speed) > 3.2:
		_hop_in_wait_timer = 0.0
		return
	if p_veh.get_active_passenger_npc_count() >= p_veh.get_passenger_capacity():
		return
	_hop_in_wait_timer += delta
	if _hop_in_wait_timer >= 0.45:
		_hop_in_wait_timer = 0.0
		board_vehicle_as_passenger(p_veh, p_veh.get_active_passenger_npc_count() + 1, true)


func _try_deploy_oncoming_foot_spike_strip(p_car: VehicleActor) -> void:
	var now_ms: int = Time.get_ticks_msec()
	if now_ms < _s_foot_spike_cd_msec or get_tree() == null:
		return
	if get_tree().get_nodes_in_group("foot_spike_strips").size() >= 2:
		return
	var car_vel_h := Vector3(p_car.velocity.x, 0.0, p_car.velocity.z)
	if car_vel_h.length_squared() < 25.0:
		return
	var car_dir: Vector3 = car_vel_h.normalized()
	var to_cop: Vector3 = global_position - p_car.global_position
	to_cop.y = 0.0
	var d_cop: float = to_cop.length()
	if d_cop < 9.5 or d_cop > 28.5:
		return
	if car_dir.dot(to_cop / d_cop) < 0.56:
		return
	var intercept_pos: Vector3 = p_car.global_position + car_dir * clampf(d_cop - 2.5, 8.0, 22.0)
	intercept_pos.y = global_position.y
	if get_world_3d() != null:
		var rq := PhysicsRayQueryParameters3D.create(intercept_pos + Vector3(0.0, 2.5, 0.0), intercept_pos + Vector3(0.0, -3.5, 0.0), 1)
		var rhit: Dictionary = get_world_3d().direct_space_state.intersect_ray(rq)
		if not rhit.is_empty():
			intercept_pos.y = float(rhit["position"].y)
	_s_foot_spike_cd_msec = now_ms + 14000
	var approach_yaw: float = atan2(-car_dir.x, -car_dir.z)
	deploy_foot_spike_strip_across(intercept_pos, approach_yaw)


func deploy_foot_spike_strip_across(lane_pos: Vector3, approach_yaw: float) -> Node3D:
	var host: Node = get_parent() if get_parent() != null else self
	var strip := FootSpikeStrip.new()
	host.add_child(strip)
	strip.setup_strip(lane_pos, approach_yaw)
	_play_voice("chase", true)
	return strip


class FootSpikeStrip extends Node3D:
	const HALF_WIDTH: float = 2.75
	var ttl: float = 18.0
	var triggered_count: int = 0

	func _ready() -> void:
		add_to_group("foot_spike_strips")

	func setup_strip(world_pos: Vector3, approach_yaw: float) -> void:
		global_position = world_pos + Vector3(0.0, 0.02, 0.0)
		rotation.y = approach_yaw
		for st_off: float in [-2.10, -0.70, 0.70, 2.10]:
			var seg: Node3D = VCAssetLoader.load_gltf_node("res://assets/vc/props/plc_stinger.glb", true)
			if seg != null:
				seg.position = Vector3(st_off, 0.11, 0.0)
				seg.rotation_degrees = Vector3(0.0, 90.0, 0.0)
				add_child(seg)
		AudioManager.play_sfx_3d("spike_deploy", world_pos, -5.5, randf_range(0.96, 1.08), 48.0, 8.0)

	func _physics_process(delta: float) -> void:
		ttl -= delta
		if ttl <= 0.0 or GameState.wanted_level <= 0:
			queue_free()
			return
		for v_node: Node in get_tree().get_nodes_in_group("vehicles"):
			var veh: VehicleActor = v_node as VehicleActor
			if veh == null or not is_instance_valid(veh) or veh.domain != "land" or veh.is_destroyed or veh.is_police:
				continue
			if not veh.is_on_floor() or veh.global_position.distance_to(global_position) > 7.5:
				continue
			var z_half: float = maxf(0.55, absf(veh.current_speed) * delta * 0.72)
			for w_i: int in range(veh.get_wheel_count()):
				if veh.tire_blown[w_i]:
					continue
				var w_loc: Vector3 = to_local(veh.get_wheel_world_pos(w_i))
				if absf(w_loc.x) <= HALF_WIDTH + 0.24 and absf(w_loc.z) <= z_half:
					if veh.blow_tire(w_i, null, true):
						triggered_count += 1


func board_vehicle_as_passenger(veh: VehicleActor, seat_idx: int = 1, exit_on_player_leave: bool = true) -> void:
	if veh == null or not is_instance_valid(veh) or is_dead:
		return
	_ride_vehicle = veh
	_ride_seat_idx = maxi(1, seat_idx)
	_ride_exit_on_player_leave = exit_on_player_leave
	ai_state = "passenger_approach"


func force_board_vehicle_immediately(veh: VehicleActor, seat_idx: int = 1, exit_on_player_leave: bool = true) -> void:
	if veh == null or not is_instance_valid(veh) or is_dead:
		return
	_ride_vehicle = veh
	_ride_exit_on_player_leave = exit_on_player_leave
	in_vehicle = true
	collision_layer = 0
	_ride_seat_idx = veh.register_passenger_npc(self) if seat_idx <= 0 else maxi(1, seat_idx)
	if not veh._passenger_npcs.has(self):
		veh._passenger_npcs.append(self)
	veh.pulse_door_open(1, 0.75)
	AudioManager.play_vehicle_door_3d(veh.vehicle_type, veh.global_position, false, 20.0)
	ai_state = "passenger_ride"


func _tick_passenger_ride(delta: float) -> void:
	if _ride_vehicle == null or not is_instance_valid(_ride_vehicle) or _ride_vehicle.is_destroyed or (_ride_exit_on_player_leave and _ride_vehicle.driver_player == null):
		exit_passenger_vehicle()
		return
	var seat_p: Dictionary = _ride_vehicle.get_passenger_seat_local_pose(_ride_seat_idx)
	var xf: Transform3D = _ride_vehicle.visual_root.global_transform if (_ride_vehicle.visual_root != null and is_instance_valid(_ride_vehicle.visual_root)) else _ride_vehicle.global_transform
	global_position = xf * (seat_p["pos"] as Vector3)
	if visuals != null and is_instance_valid(visuals):
		visuals.global_rotation = _ride_vehicle.global_rotation
		visuals.set_seated_scale(float(seat_p["scale"]))
		visuals.animate(delta, 0.0, false, 0.0, 0.0, 0.0, false, "sitting_passenger")


func exit_passenger_vehicle() -> void:
	var car_ref: VehicleActor = _ride_vehicle
	_ride_vehicle = null
	in_vehicle = false
	collision_layer = 8
	if visuals != null and is_instance_valid(visuals):
		visuals.set_seated_scale(1.0)
		visuals.rotation.x = 0.0
		visuals.rotation.z = 0.0
	if car_ref != null and is_instance_valid(car_ref):
		car_ref.unregister_passenger_npc(self)
		car_ref.pulse_door_open(1, 0.85)
		var side_s: float = -1.0 if _ride_seat_idx == 2 else 1.0
		global_position = car_ref.global_position + car_ref.global_transform.basis.x * (side_s * (car_ref.get_half_width() + 0.88))
	ai_state = "wander"
	_state_timer = 8.0


func apply_teargas_cough(attacker: Node = null) -> void:
	if is_dead:
		return
	_cough_timer = maxf(_cough_timer, 1.35)
	if _cough_bark_cd <= 0.0:
		_cough_bark_cd = 1.6
		_play_voice("hurt", false)
	apply_damage(8.5, global_position + Vector3(0.0, 1.1, 0.0), attacker)


func ignite_fire(attacker: Node = null) -> void:
	if is_dead:
		return
	var first_ignite: bool = (_burn_timer <= 0.05)
	_burn_timer = maxf(_burn_timer, 3.8)
	_burn_attacker = attacker
	if _burn_light == null or not is_instance_valid(_burn_light):
		_burn_light = OmniLight3D.new()
		_burn_light.light_color = Color(1.0, 0.52, 0.12)
		_burn_light.light_energy = 2.4
		_burn_light.omni_range = 5.5
		_burn_light.position = Vector3(0.0, 1.05, 0.0)
		add_child(_burn_light)
	if first_ignite:
		_play_voice("panic", true)
		_wander_yaw = randf() * TAU
		if attacker is Node3D and is_instance_valid(attacker):
			_flee_origin = (attacker as Node3D).global_position
		else:
			_flee_origin = global_position - Vector3(sin(_wander_yaw), 0.0, cos(_wander_yaw)) * 4.0
		ai_state = "flee"
		_state_timer = 5.0


func _tick_burning(delta: float) -> void:
	_burn_timer = maxf(0.0, _burn_timer - delta)
	if _burn_light != null and is_instance_valid(_burn_light):
		_burn_light.light_energy = 1.8 + randf() * 1.3
		if _burn_timer <= 0.0:
			_burn_light.queue_free()
			_burn_light = null
	ai_state = "flee"
	_state_timer = maxf(_state_timer, 1.5)
	_burn_fx_cd -= delta
	if _burn_fx_cd <= 0.0:
		_burn_fx_cd = 0.11
		var world_r: Node3D = get_parent() as Node3D
		if world_r != null:
			var p0: Vector3 = global_position + Vector3(randf_range(-0.22, 0.22), randf_range(0.65, 1.35), randf_range(-0.22, 0.22))
			WeaponSystem._spawn_soft_billboard_puff(
				world_r,
				p0,
				p0 + Vector3(randf_range(-0.28, 0.28), randf_range(0.95, 1.65), randf_range(-0.28, 0.28)),
				0.42,
				0.92,
				Color(1.0, 0.62, 0.14, 0.85),
				Color(0.28, 0.14, 0.08, 0.0),
				0.42
			)
	_burn_dot_cd -= delta
	if _burn_dot_cd <= 0.0:
		_burn_dot_cd = 0.44
		if randf() < 0.45:
			_play_voice("panic", true)
		apply_damage(18.0, global_position + Vector3(0.0, 1.0, 0.0), _burn_attacker)


func _die(decapitated: bool = false) -> void:
	is_dead = true
	_burn_timer = 0.0
	if _burn_light != null and is_instance_valid(_burn_light):
		_burn_light.queue_free()
		_burn_light = null
	_pending_melee_timer = 0.0
	_pending_melee_target = null
	collision_layer = 0
	collision_mask = 1
	if visuals != null and is_instance_valid(visuals):
		var active_w: String = visuals._active_weapon_id
		if active_w != "" and active_w != "fists" and not _carried_weapons.has(active_w):
			_carried_weapons[active_w] = WeaponCatalog.get_ped_initial_ammo(active_w)
		visuals.set_phone_visible(false)
		visuals.set_loadout_visuals("fists", "", "")
		if decapitated and visuals.has_method("sever_head"):
			visuals.sever_head()
			if get_parent() != null:
				WeaponSystem.spawn_neck_blood_fountain(get_parent(), self)
		visuals.start_ragdoll(velocity, get_instance_id(), _last_hit_zone)
	_play_voice("death", true)

	if not in_vehicle:
		WorldFxDecalManager.spawn_blood_pool_near(self, global_position)
	if not in_vehicle and GameState.spawner != null:
		if not _carried_weapons.is_empty() and GameState.spawner.has_method("spawn_dead_ped_weapons"):
			GameState.spawner.call("spawn_dead_ped_weapons", global_position, _carried_weapons.duplicate())
		_carried_weapons.clear()
		if not _is_public_service_unit() and carried_cash >= 10 and GameState.spawner.has_method("spawn_dead_ped_money"):
			GameState.spawner.call("spawn_dead_ped_money", global_position, carried_cash)
		carried_cash = 0

	var tw: Tween = create_tween()
	tw.tween_interval(12.0)
	tw.tween_callback(_despawn_if_still_dead)


func _despawn_if_still_dead() -> void:
	if is_dead:
		queue_free()

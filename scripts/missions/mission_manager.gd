extends Node3D
class_name MissionManager
## 罪恶都市主线剧情导演、分支解锁树、产业标记、隐藏包裹、街头暴走与特种车辆副业系统

const CutsceneDirectorScript = preload("res://scripts/missions/cutscene_director.gd")
const BespokeMissionDirectorScript = preload("res://scripts/missions/bespoke_mission_director.gd")
const VCEndCreditsScript = preload("res://scripts/data/vc_end_credits.gd")

static var _occupant_flame_sphere: SphereMesh = null
static var _pizza_box_mesh: BoxMesh = null


static func clear_cache() -> void:
	_occupant_flame_sphere = null
	_pizza_box_mesh = null

const HOTRING_TOTAL_RACERS: int = 16
const DIRTRING_TOTAL_CHECKPOINTS: int = 32
const MAX_AMBULANCE_SEATS: int = 3
const MAX_PIZZA_BOX_STOCK: int = 6
const WELL_STACKED_PIZZA_SHOPS: Array[Dictionary] = [
	{"name": "罪恶角披萨总店", "pos": Vector3(418.0, 4.5, -78.0)},
	{"name": "市中心披萨分店", "pos": Vector3(-903.0, 4.5, -800.3)},
	{"name": "小海地披萨分店", "pos": Vector3(-1042.0, 5.0, 82.0)},
]
const HOSPITAL_DROPOFFS: Array[Dictionary] = [
	{"name": "海景医院急诊室", "pos": Vector3(-88.1, 4.0, 962.0)},
	{"name": "绿荫棕榈医院急诊室", "pos": Vector3(493.5, 5.1, -703.1)},
	{"name": "舒曼医疗中心急诊室", "pos": Vector3(-871.0, 4.4, -1155.5)},
	{"name": "西港医疗中心急诊室", "pos": Vector3(-885.2, 6.1, 470.4)},
]

const SUNSHINE_RACE_IDS: Array[String] = [
	"sunshine_race_1",
	"sunshine_race_2",
	"sunshine_race_3",
	"sunshine_race_4",
	"sunshine_race_5",
	"sunshine_street_race",
]

const VEHICLE_ENTRY_CHALLENGES: Dictionary = {
	"top_fun_rc_challenge": {"veh": "top_fun", "pos": Vector3(718.465, 6.394, -701.400), "yaw": deg_to_rad(320.8), "color": Color(0.88, 0.90, 0.95)},
	"top_fun_rc_baron": {"veh": "top_fun", "pos": Vector3(307.900, 21.500, -1254.600), "yaw": deg_to_rad(180.5), "color": Color(0.88, 0.90, 0.95)},
	"top_fun_rc_raider": {"veh": "top_fun", "pos": Vector3(-1235.171, 8.770, 1235.171), "yaw": deg_to_rad(337.8), "color": Color(0.88, 0.90, 0.95)},
	"pcj_playground": {"veh": "pcj_600", "pos": Vector3(507.400, 6.800, 308.800), "yaw": deg_to_rad(176.0), "color": Color(0.18, 0.56, 0.94)},
	"cone_crazy": {"veh": "stallion", "pos": Vector3(127.000, 26.000, 1158.000), "yaw": PI, "color": Color(0.94, 0.24, 0.22)},
	"trial_by_dirt": {"veh": "sanchez", "pos": Vector3(-425.800, 3.800, -1407.000), "yaw": deg_to_rad(80.0), "color": Color(0.96, 0.58, 0.14)},
	"test_track": {"veh": "landstalker", "pos": Vector3(-426.000, 4.500, -1412.500), "yaw": deg_to_rad(80.0), "color": Color(0.24, 0.52, 0.34)},
	"checkpoint_charlie": {"veh": "squalo", "pos": Vector3(-576.400, -0.280, 1505.200), "alt_veh": "jetmax", "alt_pos": Vector3(-592.300, -0.280, 1510.300), "yaw": deg_to_rad(250.0), "color": Color(0.24, 0.82, 0.98)},
	"chopper_checkpoint_dt": {"veh": "sparrow", "pos": Vector3(-569.145, 16.840, -851.092), "yaw": deg_to_rad(88.2), "color": Color(0.36, 0.94, 0.78)},
	"chopper_checkpoint_ocean": {"veh": "sparrow", "pos": Vector3(28.446, 10.471, 1311.761), "yaw": 0.0, "color": Color(0.36, 0.94, 0.78)},
	"chopper_checkpoint_vp": {"veh": "sparrow", "pos": Vector3(375.845, 5.516, -332.919), "yaw": 0.0, "color": Color(0.36, 0.94, 0.78)},
	"chopper_checkpoint_lh": {"veh": "sparrow", "pos": Vector3(-886.594, 7.977, -236.569), "yaw": PI, "color": Color(0.36, 0.94, 0.78)},
}

const MISSION_CATALOG: Array[Dictionary] = MissionCatalogData.CATALOG

const MISSION_VOICE_STREAMS: Dictionary = {
	"the_party": "law_1a",
	"back_alley_brawl": "law_2a",
	"jury_fury": "law_3",
	"riot": "law_4",
	"treacherous_swine": "col_1",
	"mall_shootout": "col_2",
	"guardian_angels": "col_3a",
	"sir_yes_sir": "col_4a",
	"all_hands_on_deck": "col_5a",
	"the_chase": "cok_1",
	"phnom_penh_86": "cok_2a",
	"the_fastest_boat": "cok_3",
	"supply_and_demand": "cok_4a",
	"death_row": "resc_1a",
	"rub_out": "ass_1m",
	"shakedown": "bud_1",
	"bar_brawl": "bud_2",
	"cop_land": "bud_3",
	"four_iron": "tex_1m",
	"demolition_man": "tex_3m",
	"two_bit_hit": "tex_2m",
	"no_escape": "bank_1",
	"the_shootist": "bank_2a",
	"the_driver": "bank_3a",
	"the_job": "bank_4",
	"spilling_the_beans": "cnt_1a",
	"hit_the_courier": "cnt_2",
	"cap_the_collector": "cap_1",
	"keep_your_friends_close": "fin",
	"stunt_boat_challenge": "cub_1",
	"cannon_fodder": "cub_2",
	"naval_engagement": "cub_3",
	"trojan_voodoo": "cub_4",
	"juju_scramble": "hat_1",
	"bombs_away": "hat_2",
	"dirty_lickin_s": "hat_3",
	"love_juice": "rok_1",
	"psycho_killer": "rok_2",
	"publicity_tour": "rok_3a",
	"alloy_wheels_of_steel": "bike_1",
	"messing_with_the_man": "bike_3",
	"hog_tied": "bike_2",
	"gun_runner": "phil_1",
	"boomshine_saigon": "phil_2",
	"recruitment_drive": "porn_1",
	"dildo_dodo": "porn_2",
	"martha_s_mug_shot": "porn_3",
	"g_spotlight": "porn_4",
}

const MISSION_CUTSCENE_SCENES: Dictionary = {
	"the_party": "law_1a",
	"back_alley_brawl": "law_2a",
	"jury_fury": "law_3",
	"riot": "law_4",
	"treacherous_swine": "col_1",
	"mall_shootout": "col_2",
	"guardian_angels": "col_3a",
	"sir_yes_sir": "col_4a",
	"all_hands_on_deck": "col_5a",
	"the_chase": "cok_1",
	"phnom_penh_86": "cok_2a",
	"the_fastest_boat": "cok_3",
	"supply_and_demand": "cok_4a",
	"death_row": "resc_1a",
	"rub_out": "ass_1",
	"shakedown": "bud_1",
	"bar_brawl": "bud_2",
	"cop_land": "bud_3",
	"four_iron": "tex_1",
	"two_bit_hit": "tex_2",
	"demolition_man": "tex_3",
	"no_escape": "bank_1",
	"the_shootist": "bank_2a",
	"the_driver": "bank_3a",
	"the_job": "bank_4",
	"spilling_the_beans": "cnt_1a",
	"hit_the_courier": "cnt_2",
	"cap_the_collector": "cap_1",
	"keep_your_friends_close": "fin",
	"stunt_boat_challenge": "cub_1",
	"cannon_fodder": "cub_2",
	"naval_engagement": "cub_3",
	"trojan_voodoo": "cub_4",
	"juju_scramble": "hat_1",
	"bombs_away": "hat_2",
	"dirty_lickin_s": "hat_3",
	"love_juice": "rok_1",
	"psycho_killer": "rok_2",
	"publicity_tour": "rok_3a",
	"alloy_wheels_of_steel": "bike_1",
	"messing_with_the_man": "bike_3",
	"hog_tied": "bike_2",
	"gun_runner": "phil_1",
	"boomshine_saigon": "phil_2",
	"recruitment_drive": "porn_1",
	"dildo_dodo": "porn_2",
	"martha_s_mug_shot": "porn_3",
	"g_spotlight": "porn_4",
}

const MISSION_INTRO_CHAINS: Dictionary = {
	"supply_and_demand": ["cok_4a", "cok_4a2"],
}

const MISSION_OUTRO_SCENES: Dictionary = {
	"jury_fury": "int_m2",
	"the_shootist": "bank_2b",
	"the_driver": "bank_3b",
	"spilling_the_beans": "cnt_1b",
	"all_hands_on_deck": "col_5b",
	"rub_out": "ass_2",
	"supply_and_demand": "cok_4b",
	"g_spotlight": "gspot",
	"publicity_tour": "fist",
	"keep_your_friends_close": "finale",
}

const OUTRO_CHAIN_NEXT: Dictionary = {
	"finale": "fin_2",
	"fist": "rok_4a",
}

const PROPERTY_PURCHASE_CUTSCENES: Dictionary = {
	"sunshine_autos": "car_1",
	"cherry_popper": "ice_1",
	"pole_position": "stripa",
	"boatyard": "drug_1",
	"kaufman_cabs": "tax_1",
}

const RAMPAGE_SPOTS: Array[Dictionary] = PickupCatalog.RAMPAGES
const HIDDEN_PACKAGE_SPOTS: Array[Dictionary] = PickupCatalog.HIDDEN_PACKAGES

const OPENING_ACT1_SUBS: Array = [
	[1.05, "汤米·维尔切蒂……哈！妈的。", "Tommy Vercetti... Huh! Shit."],
	[3.26, "真没想到，他们竟然还会放他出来。", "Didn't think they'd ever let him out."],
	[4.80, "他一直保持低调，让大家忘记了他的事。", "He kept his head down, helps people forget."],
	[7.09, "等他们看到汤米在自己的地盘上", "People will remember soon enough."],
	[8.40, "走来走去的时候，他们很快就会想起来的。", "When they see him walking down the streets of their neighborhoods."],
	[10.76, "这可会影响生意啊。", "It will be bad for business."],
	[12.61, "那我们该怎么办，桑尼？", "Well, what are we gonna do, Sonny?"],
	[14.81, "我们拿他当老朋友，给他在城外多找点事情做。好吧？", "We treat him like an old friend and keep him busy out of town. OK?"],
	[18.74, "我们一直说要往南边发展，不是吗？", "We been talking about expanding down South, right?"],
	[21.29, "罪恶城现在可是 24K 的黄金地带。", "Vice City is twenty-four carat gold these days."],
	[24.40, "不仅有哥伦比亚人和墨西哥人，妈的，", "The Colombians, the Mexicans, hell,"],
	[26.50, "连那群古巴难民都浑水摸鱼，开始从中揩油了。", "even those Cuban refugees are cutting themselves a piece of some nice action."],
	[31.26, "不过那些都是毒品生意啊，桑尼。", "But it's all drugs, Sonny,"],
	[32.90, "各大家族绝对不会碰那玩意的！", "None of the families will touch that shit!"],
	[35.20, "时代变了。", "Times are changing."],
	[36.52, "我们的对头捞尽了油水，各大家族也不能一直视而不见。", "The families can't keep their backs turned while our enemies reap the rewards."],
	[41.20, "所以，我们需要派个人过去，帮我们把脏活累活都搞定……", "So, we send someone down to do the dirty work for us..."],
	[45.23, "然后给我们自己也分上大大的一杯羹。怎么样？", "and cut ourselves a nice quiet slice. OK?"],
	[48.99, "我们在那边的联络人是谁？", "Who's our contact down there?"],
	[50.21, "肯·罗森贝格，一个混蛋律师。", "Ken Rosenberg, schmuck of a lawyer."],
	[52.51, "那他要怎么控制维尔切蒂呢？", "How's he gonna hold Vercetti's leash?"],
	[54.34, "根本没有这个必要。", "We don't need him to."],
	[56.29, "只要把他丢到罪恶城，", "We just set him loose in Vice City,"],
	[57.90, "再给他一点启动资金就是了。懂吧？", "we give him a little cash to get started. OK?"],
	[61.17, "等时间过上几个月，", "Give it a few months."],
	[62.52, "然后我们就南下，", "Then we go down,"],
	[64.17, "去登门拜访他一趟，好吧？", "pay him a little visit, right?"],
	[65.71, "看看他怎么样。", "see how he's doing."],
]

const OPENING_ACT2_SUBS: Array = [
	[4.86, "嘿，你们好啊！我是，嗯，肯·罗森贝格！嘿！哈哈。你好，那个，嗯！", "Hey, hey, guys! It's, uh, Ken Rosenberg here! Hey! Heh, heh, hey, great, hey!"],
	[9.60, "那个，呃，我开车送你们去谈，好吧？", "Well, uh, I'm gonna drive you guys to the meet, okay?"],
	[12.34, "那个，我已经和供货那边谈过了，他们特别的，哈哈，", "Now, I've talked to the suppliers and they are very, huh-ha,"],
	[15.84, "特别想要开展商业合作，所以，呃，", "keen to start a business relationship, so, uh,"],
	[17.56, "如果一切顺利的话，我们应该，嗯，", "if all goes well, we should, uh,"],
	[20.64, "可以获得十分丰厚的利润，就是，你懂的……", "be doing very nicely for ourselves, which is, y'know..."],
	[23.02, "很不错的那种……", "good..."],
	[25.86, "好了，那个，他们是兄弟，嗯，", "Okay, so. They're brothers, okay."],
	[27.62, "其中一个负责，呃，经营生意，", "One operates the uh, the business,"],
	[29.35, "另一个则主要负责出外打点。", "and the other one does the flying."],
]

const OPENING_ACT3_SUBS: Array = [
	[8.74, "好，直升机上面的就是他们了。", "Ok, that's them in the chopper."],
	[10.78, "嗯，是这么回事。", "All right, here's the deal."],
	[12.04, "他们想要在开阔点的地方直接进行交易。", "They want a straight exchange on open ground."],
	[14.49, "好吧？好。打起精神来，我们开始吧。", "All right? Ok. Stay tight, let's go."],
	[35.60, "货呢？", "Got it?"],
	[36.43, "100% 高纯 A 级的哥伦比亚好货啊，朋友。", "100% pure grade-A Colombian, my friend."],
	[39.82, "我来看看。", "Let me see it."],
	[40.90, "票子呢？", "The greens?"],
	[42.52, "都是十块二十块的……旧币。", "Tens and twenties... used."],
	[46.87, "我觉得可以成交了，朋友。哈哈！", "I think we have a deal, my friend. HA HA!"],
	[52.26, "妈的！", "Oh shit!"],
	[58.74, "快，快走！开车！", "Go on, get out of here! Drive!"],
]

const HOTEL_CALL_SUBS: Array = [
	[6.13, "你好啊，桑尼。", "Hello Sonny."],
	[7.18, "汤米！汤米啊，真是好久不见了。", "Tommy! Tommy, it's been too long."],
	[13.17, "我知道，我知道。你现在心情很激动。", "I know, I know. You're just overwhelmed with emotion."],
	[15.93, "十五年啊……简直像是一转眼。", "Fifteen years - seems like only yesterday."],
	[19.10, "各人有各人的感觉吧。", "I guess that's a perspective thing."],
	[20.80, "嗯，为家族蹲大牢确实不是什么轻松的活计，", "Hey, doing time for the family is no piece of cake,"],
	[23.08, "不过家族一定会好好照顾自己人的，懂吧？", "but the family looks after its own, ok?"],
	[25.35, "那么，你们的交易怎么样……有没有拿到白色黄金？", "So, how'd the deal go down - you sitting on some white gold?"],
	[29.05, "那个，桑尼，我们被耍了。那笔交易其实是个陷阱。哈利和李都死了。", "Look Sonny, we were set up. The deal was an ambush. Harry and Lee are dead."],
	[32.88, "你他妈的别逗我了，汤米。钱总还在你手里吧。", "You better be kidding me Tommy. Tell me you still got the money."],
	[36.82, "……桑尼……钱也没了。", "... no Sonny... I don't have the money."],
	[39.96, "那可是我的钱，汤米，我的钱！！", "That was my money, Tommy, MY MONEY!"],
	[46.33, "汤米，你他妈的可别骗我，你知道，老子可不是吃那一套的主！", "You better not be screwing me Tommy because you know I'm not a man to be screwed with!"],
	[49.90, "等一下，桑尼。", "Wait Sonny."],
	[51.48, "我向你保证，我不仅会把钱还给你，连毒品也会一并弄来。", "You have my personal assurance that I'm going to get your money back and the drugs."],
	[54.96, "而且，我还会把那些搞事的人全都阉了，把他们的屌寄给你。", "And I'm gonna mail you the dicks of those responsible."],
	[56.80, "哈，这个我早想到了。汤米啊，你很聪明，不过我要提醒你，我也一样。", "Hey, I already know that. You're not a fool Tommy, but I warn you, neither am I."],
	[61.67, "要是换成别人，现在你已经是一具尸体了。", "If it was anybody else you'd be DEAD already."],
	[64.58, "不过看在你我的老交情份上，这件事就交给你去办吧。", "But because it's you, because we got history, I'm gonna let you handle this."],
	[69.61, "桑尼，我不会让你失望的。", "Look, Sonny, you got my word."],
	[72.10, "回头再联络。", "I'll be in touch."],
]

var active_id: String = ""
var stage: int = 0
var mission_timer: float = -1.0

var _corona_nodes: Array[Dictionary] = []
var _property_nodes: Array[Dictionary] = []
var _package_nodes: Array[Dictionary] = []
var _rampage_nodes: Array[Dictionary] = []
var _active_rampage: Dictionary = {}
var _rampage_enemies: Array = []
var _rampage_vehicles: Array[VehicleActor] = []
var _rampage_counted_vehicles: Dictionary = {}
var _rampage_timer: float = 0.0
var _rampage_saved_weapons: Dictionary = {}
var _corona_gate_msg_cd: float = 0.0
var _mission_entities: Array = []
var _target_vehicle: VehicleActor = null
var _secondary_vehicles: Array[VehicleActor] = []
var _target_enemies: Array = []
var _briefcase_node: Node3D = null
var _objective_beacon: Node3D = null
var _prop_refresh_timer: float = 0.0
var _prop_purchase_cam_timer: float = 0.0
var _prop_purchase_cam_dur: float = 3.6
var _prop_purchase_cam_from: Vector3 = Vector3.ZERO
var _prop_purchase_cam_to: Vector3 = Vector3.ZERO
var _prop_purchase_cam_look: Vector3 = Vector3.ZERO
var _prev_voice_stage: int = 0

var _intro_boot_synced: bool = false
var _cutscene_mode: String = "" # "", "opening", "hotel_call"
var _cutscene_act: int = 0
var _cutscene_elapsed: float = 0.0
var _cutscene_scene_clock: float = 0.0
var _cutscene_scene_dur: float = 0.0
var _cutscene_splash_hold: float = 0.0
var _cutscene_fade_in_dur: float = 1.6
var _cutscene_started_audio: bool = false
var _cutscene_pending_stream: String = ""
var _cutscene_sub_idx: int = 0
var _cutscene_skip_guard: float = 0.0
var _cutscene_director: Node3D = null
var _cutscene_active_subs: Array = []
var _cutscene_resume_mission_id: String = ""
var _cutscene_queued_scenes: Array[String] = []
var _cutscene_roll_credits_after: bool = false
var _end_credits_active: bool = false
var _end_credits_layer: CanvasLayer = null
var _end_credits_scroll_box: VBoxContainer = null
var _end_credits_y: float = 0.0
var _end_credits_total_h: float = 0.0
var _bespoke_director: Node3D = null
var max_ambulance_seats: int = MAX_AMBULANCE_SEATS
var ambulance_passengers: Array[NpcActor] = []
var _paramedic_waiting_patients: Array[NpcActor] = []
var _paramedic_hospital_pos: Vector3 = Vector3.ZERO
var _paramedic_hospital_name: String = ""
var burning_passengers: Array[NpcActor] = []
var _firefighter_burning_cars: Array[VehicleActor] = []
var pizza_box_stock: int = MAX_PIZZA_BOX_STOCK
var _pizza_waiting_customers: Array[NpcActor] = []
var _pizza_throw_cd: float = 0.0
var _retry_taxi: VehicleActor = null
var _retry_taxi_beacon: Node3D = null
var _retry_taxi_prompt_cd: float = 0.0
var _retry_mission_id: String = ""
var _retry_mission_title: String = ""
var _retry_mission_pos: Vector3 = Vector3.ZERO
var _sunshine_rearm_away: bool = true
var _sunshine_input_cd: float = 0.0
var _sunshine_cam: Camera3D = null
var _sunshine_board_root: Node3D = null
var _sunshine_poster_mat: StandardMaterial3D = null
var _sunshine_route_mi: MeshInstance3D = null
var _sunshine_prev_cam: Camera3D = null
var _sunshine_last_drawn_idx: int = -1
var _parked_challenge_vehicles: Dictionary = {}
var _challenge_ignore_vehicle: VehicleActor = null
var _challenge_poll_accum: float = 0.0
var _intro_admiral: VehicleActor = null
var _intro_faggio: VehicleActor = null
var _intro_ken_holder: Node3D = null
var _intro_ken_vis: CharacterVisuals = null
var _pending_story_calls: Array[Dictionary] = []
var _active_phone_call: Dictionary = {}
var _phone_manifest_cache: Dictionary = {}

var _side_job_type: String = "" # "", "taxi", "vigilante", "paramedic", "firefighter", "pizza"
var _side_job_level: int = 0
var _side_job_stage: int = 0
var _side_job_timer: float = 0.0
var _side_job_target_pos: Vector3 = Vector3.ZERO
var _side_job_target_name: String = ""
var _side_job_vehicle: VehicleActor = null
var _side_job_criminals: Array = []
var _side_job_criminal_car: VehicleActor = null
var _side_job_return_timer: float = 0.0
var _side_job_brake_hint: String = ""
var _side_job_criminal_cars: Array[VehicleActor] = []
var _taxi_passenger_npc: NpcActor = null
var _taxi_boarding_timer: float = 0.0
var _escort_ally_npc: NpcActor = null


static var _repeatable_rearm_msec: int = 0

static func is_mission_unlocked(mid: String) -> bool:
	if mid == "" or GameState.intro_stage < 4:
		return false
	for m: Dictionary in MISSION_CATALOG:
		if String(m.get("id", "")) == mid:
			var is_rep: bool = bool(m.get("repeatable", false))
			if GameState.completed_missions.has(mid):
				if not is_rep or Time.get_ticks_msec() < _repeatable_rearm_msec:
					return false
			var req_prop: String = String(m.get("requires_property", ""))
			if req_prop != "" and not GameState.is_property_owned(req_prop):
				return false
			var min_assets: int = int(m.get("requires_min_assets", 0))
			if min_assets > 0 and GameState.completed_assets.size() < min_assets:
				return false
			var reqs: Array = m.get("requires", []) as Array
			for r_raw: Variant in reqs:
				var req_id: String = String(r_raw)
				if req_id != "" and not GameState.completed_missions.has(req_id):
					return false
			return true
	return false


static func is_mission_corona_visible(mid: String) -> bool:
	if mid == "" or GameState.intro_stage < 4:
		return false
	if mid == "trojan_voodoo":
		if GameState.completed_missions.has(mid):
			return false
		return GameState.completed_missions.has("naval_engagement")
	if mid == "publicity_tour":
		if GameState.completed_missions.has(mid):
			return false
		return GameState.completed_missions.has("psycho_killer")
	return is_mission_unlocked(mid)


static func get_mission_corona_gate_message(mid: String) -> String:
	if mid == "trojan_voodoo" and not GameState.completed_missions.has("dirty_lickin_s"):
		return "完成海地帮派任务后回到这里。"
	if mid == "publicity_tour" and not GameState.completed_missions.has("hog_tied"):
		return "完成飞车帮派任务后回到这里。"
	if mid == "keep_your_friends_close" and GameState.cash < 1000:
		return "您没有足够的钱来启动此任务。"
	return ""


var _mission_checkpoints: Array[Vector3] = []
var _publicity_bomb_meter: float = 0.0
var _publicity_defuse_progress: float = 0.0


func _ready() -> void:
	GameState.mission_manager = self
	if not GameState.property_state_changed.is_connected(_on_global_property_changed):
		GameState.property_state_changed.connect(_on_global_property_changed)
	if not GameState.settings_changed.is_connected(_refresh_property_marker_labels):
		GameState.settings_changed.connect(_refresh_property_marker_labels)
	_build_mission_coronas()
	_build_property_markers()
	_build_hidden_packages()
	_build_rampage_pickups()
	_build_objective_beacon()
	_intro_boot_synced = false


func _unhandled_input(event: InputEvent) -> void:
	if _end_credits_active:
		if (event is InputEventKey and event.pressed and not event.echo and (event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE])) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
			get_viewport().set_input_as_handled()
			stop_end_credits()
			return
	if not _active_phone_call.is_empty() and _cutscene_mode == "":
		if event is InputEventKey:
			var ek_p: InputEventKey = event as InputEventKey
			if ek_p.pressed and not ek_p.echo:
				var cur_ph: String = String(_active_phone_call.get("phase", ""))
				if cur_ph == "ring" and (ek_p.keycode in [KEY_TAB, KEY_E, KEY_F, KEY_ENTER, KEY_KP_ENTER]):
					get_viewport().set_input_as_handled()
					_answer_ringing_phone_call()
					return
				elif cur_ph == "talk" and (ek_p.keycode == KEY_BACKSPACE or ek_p.keycode == KEY_TAB):
					get_viewport().set_input_as_handled()
					_end_active_phone_call(true)
					return
	if _cutscene_mode == "" or _cutscene_skip_guard > 0.0:
		return
	var skip_pressed: bool = false
	if event is InputEventKey:
		var ek: InputEventKey = event as InputEventKey
		if ek.pressed and not ek.echo and (ek.keycode == KEY_SPACE or ek.keycode == KEY_ENTER or ek.keycode == KEY_KP_ENTER):
			skip_pressed = true
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			skip_pressed = true
	if skip_pressed:
		get_viewport().set_input_as_handled()
		if _cutscene_mode == "opening":
			_finish_opening_into_alley(true)
		elif _cutscene_mode == "hotel_call":
			_finish_hotel_call_into_morning(true)
		elif _cutscene_mode == "scene_clip":
			_finish_scene_clip(true)


func _process(delta: float) -> void:
	if GameState.frontend_active or GameState.streaming_boot_in_progress:
		return
	if not _intro_boot_synced:
		_intro_boot_synced = true
		_sync_intro_or_story_state()

	if _end_credits_active:
		_tick_end_credits(delta)
		return

	if _cutscene_skip_guard > 0.0:
		_cutscene_skip_guard = maxf(0.0, _cutscene_skip_guard - delta)

	if _cutscene_mode != "":
		_update_story_cutscene(delta)
		_animate_coronas(delta)
		return

	if _prop_purchase_cam_timer > 0.0:
		_prop_purchase_cam_timer = maxf(0.0, _prop_purchase_cam_timer - delta)
		var alpha_p: float = clampf(1.0 - (_prop_purchase_cam_timer / maxf(0.1, _prop_purchase_cam_dur)), 0.0, 1.0)
		var smooth_p: float = alpha_p * alpha_p * (3.0 - 2.0 * alpha_p)
		GameState.cutscene_cam_pos = _prop_purchase_cam_from.lerp(_prop_purchase_cam_to, smooth_p)
		GameState.cutscene_cam_look = _prop_purchase_cam_look
		GameState.cutscene_cam_active = (_prop_purchase_cam_timer > 0.0)

	_animate_coronas(delta)
	_tick_retry_taxi(delta)
	_check_hidden_packages()
	_check_property_revenue_pickups()
	_prop_refresh_timer += delta
	if _prop_refresh_timer >= 0.45:
		_prop_refresh_timer = 0.0
		_refresh_property_marker_labels()
	if GameState.intro_stage < 4:
		_update_intro_playable_stages()
		return

	_tick_pending_story_calls(delta)
	if GameState.sunshine_race_selector_open:
		_tick_sunshine_race_selector(delta)
		return
	if not _active_rampage.is_empty():
		_update_rampage(delta)
	else:
		_check_rampages()
	if active_id == "":
		if _side_job_type != "":
			_update_vehicle_side_job(delta)
		else:
			_check_corona_triggers()
	else:
		_update_active_mission(delta)
		if active_id != "" and stage != _prev_voice_stage:
			var stage_slot: int = maxi(1, stage - 1)
			_prev_voice_stage = stage
			AudioManager.play_mission_stage_dialogue(active_id, "stage_%d" % stage_slot)


func _get_vc_world() -> ViceCityWorld:
	if GameState.city_root is ViceCityWorld:
		return GameState.city_root as ViceCityWorld
	if GameState.city_root != null and is_instance_valid(GameState.city_root):
		var vcw_real: ViceCityWorld = GameState.city_root.get_node_or_null("RealViceCityWorld") as ViceCityWorld
		if vcw_real != null:
			return vcw_real
		var vcw: ViceCityWorld = GameState.city_root.get_node_or_null("ViceCityWorld") as ViceCityWorld
		if vcw != null:
			return vcw
	return null


func _ground_pos(pos: Vector3, y_lift: float = 0.06) -> Vector3:
	var w3d: World3D = get_world_3d()
	if w3d != null and w3d.direct_space_state != null:
		var q_low := PhysicsRayQueryParameters3D.create(
			Vector3(pos.x, pos.y + 2.1, pos.z),
			Vector3(pos.x, pos.y - 4.5, pos.z),
			1
		)
		var hit_low: Dictionary = w3d.direct_space_state.intersect_ray(q_low)
		if not hit_low.is_empty() and Vector3(hit_low["normal"]).y >= 0.55:
			return Vector3(pos.x, float(hit_low["position"].y) + y_lift, pos.z)
		var q := PhysicsRayQueryParameters3D.create(
			Vector3(pos.x, pos.y + 8.5, pos.z),
			Vector3(pos.x, pos.y - 9.5, pos.z),
			1
		)
		var hit: Dictionary = w3d.direct_space_state.intersect_ray(q)
		if not hit.is_empty() and Vector3(hit["normal"]).y >= 0.55:
			return Vector3(pos.x, float(hit["position"].y) + y_lift, pos.z)
	return pos


func _sync_intro_or_story_state() -> void:
	if GameState.completed_missions.has("an_old_friend") and GameState.intro_stage < 4:
		GameState.intro_stage = 4

	if GameState.intro_stage == 0:
		_start_opening_sequence()
	elif GameState.intro_stage == 1:
		_enter_intro_stage_1(false)
	elif GameState.intro_stage == 2:
		_enter_intro_stage_2(false)
	elif GameState.intro_stage == 3:
		_start_hotel_call_sequence()
	else:
		_reset_cutscene_runtime_flags()
		if active_id == "" and _side_job_type == "":
			if _objective_beacon != null:
				_objective_beacon.visible = false
	refresh_corona_visibility()


func _ensure_cutscene_director() -> Node3D:
	if _cutscene_director == null or not is_instance_valid(_cutscene_director):
		_cutscene_director = CutsceneDirectorScript.new()
		_cutscene_director.name = "CutsceneDirector"
		add_child(_cutscene_director)
	return _cutscene_director


func _ensure_bespoke_director() -> Node3D:
	if _bespoke_director == null or not is_instance_valid(_bespoke_director):
		_bespoke_director = BespokeMissionDirectorScript.new()
		_bespoke_director.name = "BespokeMissionDirector"
		_bespoke_director.set("mm", self)
		add_child(_bespoke_director)
	return _bespoke_director


func _ensure_sunshine_race_board_3d() -> void:
	if _sunshine_board_root != null and is_instance_valid(_sunshine_board_root):
		return
	_sunshine_board_root = Node3D.new()
	_sunshine_board_root.name = "SunshineRaceMapBoard3D"
	_sunshine_board_root.position = Vector3(-965.65, 1.35, 827.25)
	_sunshine_board_root.rotation.y = -PI * 0.5
	add_child(_sunshine_board_root)

	var backing := MeshInstance3D.new()
	var back_box := BoxMesh.new()
	back_box.size = Vector3(2.44, 1.84, 0.08)
	backing.mesh = back_box
	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.12, 0.09, 0.11)
	wood_mat.roughness = 0.65
	backing.material_override = wood_mat
	_sunshine_board_root.add_child(backing)

	var poster := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(2.26, 1.68)
	poster.mesh = qm
	poster.position = Vector3(0.0, 0.0, 0.046)
	var p_mat := StandardMaterial3D.new()
	p_mat.albedo_texture = VCAssetLoader.load_texture("res://assets/vc/props/lh_race01.png")
	p_mat.roughness = 0.36
	p_mat.emission_enabled = true
	p_mat.emission_texture = p_mat.albedo_texture
	p_mat.emission_energy_multiplier = 0.52
	poster.material_override = p_mat
	_sunshine_poster_mat = p_mat
	_sunshine_board_root.add_child(poster)

	_sunshine_route_mi = MeshInstance3D.new()
	_sunshine_route_mi.position = Vector3(0.0, 0.0, 0.056)
	var r_mat := StandardMaterial3D.new()
	r_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	r_mat.vertex_color_use_as_albedo = true
	_sunshine_route_mi.material_override = r_mat
	_sunshine_board_root.add_child(_sunshine_route_mi)

	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0.0, 1.05, 1.15)
	lamp.light_color = Color(1.0, 0.88, 0.96)
	lamp.light_energy = 1.65
	lamp.omni_range = 5.5
	_sunshine_board_root.add_child(lamp)

	_sunshine_cam = Camera3D.new()
	_sunshine_cam.fov = 52.0
	_sunshine_board_root.add_child(_sunshine_cam)
	_sunshine_cam.position = Vector3(0.0, -0.06, 2.32)
	_sunshine_cam.look_at(_sunshine_board_root.global_position + Vector3(0.0, -0.10, 0.0), Vector3.UP)


func _refresh_sunshine_board_route(idx: int) -> void:
	_ensure_sunshine_race_board_3d()
	if idx == _sunshine_last_drawn_idx:
		return
	_sunshine_last_drawn_idx = idx
	var clamped_i: int = clampi(idx, 0, 5)
	if _sunshine_poster_mat != null:
		var map_tex: Texture2D = VCAssetLoader.load_texture("res://assets/vc/props/lh_race0%d.png" % (clamped_i + 1))
		if map_tex != null:
			_sunshine_poster_mat.albedo_texture = map_tex
			_sunshine_poster_mat.emission_texture = map_tex
	if _sunshine_route_mi != null:
		_sunshine_route_mi.mesh = null


func _open_sunshine_race_selector() -> void:
	_ensure_sunshine_race_board_3d()
	_sunshine_last_drawn_idx = -1
	_refresh_sunshine_board_route(GameState.sunshine_race_selector_idx)
	var vp: Viewport = get_viewport()
	if vp != null:
		var cur_c: Camera3D = vp.get_camera_3d()
		if cur_c != null and cur_c != _sunshine_cam:
			_sunshine_prev_cam = cur_c
	if _sunshine_cam != null:
		_sunshine_cam.current = true
	if GameState.player != null and is_instance_valid(GameState.player):
		GameState.player.visible = false
	GameState.sunshine_race_selector_open = true
	_sunshine_input_cd = 0.22


func _close_sunshine_race_selector() -> void:
	GameState.sunshine_race_selector_open = false
	if GameState.player != null and is_instance_valid(GameState.player):
		GameState.player.visible = true
	if _sunshine_prev_cam != null and is_instance_valid(_sunshine_prev_cam):
		_sunshine_prev_cam.current = true
	elif GameState.player != null and is_instance_valid(GameState.player) and GameState.player.get("camera") is Camera3D:
		(GameState.player.get("camera") as Camera3D).current = true
	if _sunshine_cam != null:
		_sunshine_cam.current = false


func _tick_sunshine_race_selector(delta: float) -> void:
	_refresh_sunshine_board_route(GameState.sunshine_race_selector_idx)
	if _sunshine_input_cd > 0.0:
		_sunshine_input_cd = maxf(0.0, _sunshine_input_cd - delta)
		return
	if Input.is_action_just_pressed("move_left") or Input.is_key_pressed(KEY_LEFT):
		GameState.sunshine_race_selector_idx = posmod(GameState.sunshine_race_selector_idx - 1, SUNSHINE_RACE_IDS.size())
		_refresh_sunshine_board_route(GameState.sunshine_race_selector_idx)
		AudioManager.play_sfx("ui_move")
		_sunshine_input_cd = 0.18
	elif Input.is_action_just_pressed("move_right") or Input.is_key_pressed(KEY_RIGHT):
		GameState.sunshine_race_selector_idx = posmod(GameState.sunshine_race_selector_idx + 1, SUNSHINE_RACE_IDS.size())
		_refresh_sunshine_board_route(GameState.sunshine_race_selector_idx)
		AudioManager.play_sfx("ui_move")
		_sunshine_input_cd = 0.18
	elif Input.is_key_pressed(KEY_ENTER) or Input.is_key_pressed(KEY_KP_ENTER) or Input.is_key_pressed(KEY_SPACE):
		var chosen_id: String = SUNSHINE_RACE_IDS[clampi(GameState.sunshine_race_selector_idx, 0, SUNSHINE_RACE_IDS.size() - 1)]
		_close_sunshine_race_selector()
		_sunshine_rearm_away = false
		_sunshine_input_cd = 0.25
		start_mission(chosen_id)
	elif Input.is_action_just_pressed("interact") or Input.is_key_pressed(KEY_BACKSPACE) or Input.is_key_pressed(KEY_ESCAPE):
		_close_sunshine_race_selector()
		_sunshine_rearm_away = false
		_sunshine_input_cd = 0.25
		AudioManager.play_sfx("ui_back")


func _cleanup_intro_ken_actor() -> void:
	if _intro_ken_holder != null and is_instance_valid(_intro_ken_holder):
		_intro_ken_holder.queue_free()
	_intro_ken_holder = null
	_intro_ken_vis = null


func _reset_cutscene_runtime_flags() -> void:
	_cutscene_mode = ""
	_cutscene_active_subs = []
	_cutscene_started_audio = false
	_cutscene_pending_stream = ""
	_cleanup_intro_ken_actor()
	if _cutscene_director != null and is_instance_valid(_cutscene_director):
		_cutscene_director.stop_scene(_get_vc_world())
	GameState.cutscene_active = false
	GameState.cutscene_cam_active = false
	GameState.cutscene_cam_roll = 0.0
	GameState.cutscene_stream_focus = Vector3.ZERO
	GameState.cutscene_splash_title = ""
	GameState.cutscene_splash_alpha = 0.0


func _ensure_intro_alley_vehicles() -> void:
	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	if spawner == null:
		return
	var vcw: ViceCityWorld = _get_vc_world()
	if vcw != null:
		vcw.force_load_around(GameState.NEW_GAME_SPAWN_POS, 260.0)
	if _intro_admiral == null or not is_instance_valid(_intro_admiral) or _intro_admiral.is_destroyed:
		var adm_pos: Vector3 = _ground_pos(Vector3(132.40, 3.45, 825.55), 0.14)
		_intro_admiral = spawner.spawn_vehicle("admiral", adm_pos, deg_to_rad(90.0), "PARKED", Color(0.95, 0.95, 0.97), "intro_admiral")
	if _intro_faggio == null or not is_instance_valid(_intro_faggio) or _intro_faggio.is_destroyed:
		var fag_pos: Vector3 = _ground_pos(Vector3(127.40, 3.50, 818.30), 0.14)
		_intro_faggio = spawner.spawn_vehicle("faggio", fag_pos, deg_to_rad(95.0), "PARKED", Color(0.94, 0.94, 0.96), "intro_faggio")


func _start_opening_sequence() -> void:
	_cutscene_mode = "opening"
	_cutscene_skip_guard = 0.35
	GameState.cutscene_active = true
	_enter_opening_act(1)


func _enter_opening_act(act_idx: int) -> void:
	AudioManager.stop_story_stream()
	_cleanup_intro_ken_actor()
	_cutscene_act = act_idx
	_cutscene_elapsed = 0.0
	_cutscene_scene_clock = 0.0
	_cutscene_sub_idx = 0
	_cutscene_started_audio = false
	GameState.clear_subtitle()

	var vcw: ViceCityWorld = _get_vc_world()
	var dir: Node3D = _ensure_cutscene_director()

	if act_idx == 1:
		GameState.cutscene_splash_title = "马可餐厅（自由市，1986 年）"
		GameState.cutscene_splash_alpha = 1.0
		_cutscene_splash_hold = 1.15
		_cutscene_fade_in_dur = 1.85
		_cutscene_pending_stream = "opening_act1"
		_cutscene_scene_dur = maxf(69.75, dir.start_scene("int_a", vcw))
	elif act_idx == 2:
		GameState.cutscene_splash_title = "艾斯可巴国际机场（罪恶城）"
		GameState.cutscene_splash_alpha = 1.0
		_cutscene_splash_hold = 1.15
		_cutscene_fade_in_dur = 2.20
		_cutscene_pending_stream = "opening_act2"
		_cutscene_scene_dur = maxf(31.65, dir.start_scene("int_m", vcw))
	elif act_idx == 3:
		GameState.cutscene_splash_title = "罪恶城码头"
		GameState.cutscene_splash_alpha = 1.0
		_cutscene_splash_hold = 1.15
		_cutscene_fade_in_dur = 1.85
		_cutscene_pending_stream = "opening_act3"
		_cutscene_scene_dur = maxf(66.70, dir.start_scene("int_d", vcw))
	elif act_idx == 4:
		dir.stop_scene(vcw)
		GameState.set_clock_time(21, 0, 0)
		if GameState.has_method("set_weather_mode"):
			GameState.call("set_weather_mode", "SUNNY", false, true)
		else:
			GameState.weather_mode = "SUNNY"
		GameState.cutscene_splash_title = "罪恶海滩（肯的办公室外）"
		GameState.cutscene_splash_alpha = 1.0
		_cutscene_splash_hold = 1.00
		_cutscene_fade_in_dur = 1.10
		_cutscene_pending_stream = ""
		_cutscene_scene_dur = 14.50
		_stage_act4_alley_arrival()


func _stage_act4_alley_arrival() -> void:
	var vcw: ViceCityWorld = _get_vc_world()
	var alley_anchor := Vector3(122.0, 4.0, 820.0)
	GameState.cutscene_stream_focus = alley_anchor
	if vcw != null:
		vcw.visible = true
		vcw.force_load_around(alley_anchor, 320.0)

	# 清理后巷周边随机路人车辆，保留开场专属载具
	var tree: SceneTree = get_tree()
	if tree != null:
		for vn: Node in tree.get_nodes_in_group("vehicles"):
			if vn is VehicleActor and vn != _intro_admiral and vn != _intro_faggio:
				var va := vn as VehicleActor
				if va.mission_tag == "" and va.global_position.distance_squared_to(alley_anchor) < 160.0 * 160.0:
					va.queue_free()
		for pn: Node in tree.get_nodes_in_group("npcs"):
			if pn is NpcActor:
				var na := pn as NpcActor
				if na.mission_tag == "" and na.global_position.distance_squared_to(alley_anchor) < 120.0 * 120.0:
					na.queue_free()

	_ensure_intro_alley_vehicles()
	var start_pos: Vector3 = _ground_pos(Vector3(156.50, 3.50, 826.05), 0.14)
	if _intro_admiral != null and is_instance_valid(_intro_admiral):
		_intro_admiral.velocity = Vector3.ZERO
		_intro_admiral.current_speed = 0.0
		_intro_admiral.global_position = start_pos
		_intro_admiral.rotation = Vector3(0.0, deg_to_rad(90.0), 0.0)

	_cleanup_intro_ken_actor()
	_intro_ken_holder = Node3D.new()
	_intro_ken_holder.name = "IntroKenActor"
	add_child(_intro_ken_holder)
	_intro_ken_vis = CharacterVisuals.new()
	_intro_ken_holder.add_child(_intro_ken_vis)
	_intro_ken_vis.setup_style("ken", 7, 0)

	var pl: PlayerController = GameState.player as PlayerController
	if pl != null and is_instance_valid(pl):
		pl.visible = false
		pl.teleport_to_world_pos(_ground_pos(GameState.NEW_GAME_SPAWN_POS, 0.08), GameState.NEW_GAME_SPAWN_YAW)

	_update_act4_alley_choreography(0.0, 0.016)


func _eval_act4_admiral_pose(t: float) -> Dictionary:
	var p0 := Vector3(156.50, 3.50, 826.05)
	var p1 := Vector3(144.20, 3.48, 825.80)
	var p2 := Vector3(132.40, 3.45, 825.55)
	var u: float = clampf(t / 3.35, 0.0, 1.0)
	# 平滑缓停刹车曲线
	var s: float = 1.0 - pow(1.0 - u, 2.15)
	var omt: float = 1.0 - s
	var pos_xz: Vector3 = p0 * (omt * omt) + p1 * (2.0 * omt * s) + p2 * (s * s)
	var deriv: Vector3 = (p1 - p0) * (2.0 * omt) + (p2 - p1) * (2.0 * s)
	if deriv.length_squared() < 0.0001:
		deriv = Vector3(-1.0, 0.0, 0.0)
	var yaw: float = atan2(-deriv.x, -deriv.z)
	var grounded: Vector3 = _ground_pos(pos_xz, 0.14)
	return {"pos": grounded, "yaw": yaw, "driving": u < 0.995}


func _update_act4_alley_choreography(t: float, delta: float) -> void:
	var adm_pose: Dictionary = _eval_act4_admiral_pose(t)
	var adm_pos: Vector3 = adm_pose["pos"] as Vector3
	var adm_yaw: float = float(adm_pose["yaw"])
	if _intro_admiral != null and is_instance_valid(_intro_admiral):
		_intro_admiral.velocity = Vector3.ZERO
		_intro_admiral.current_speed = 0.0
		_intro_admiral.global_position = adm_pos
		_intro_admiral.rotation = Vector3(0.0, adm_yaw, 0.0)

	var adm_basis := Basis(Vector3.UP, adm_yaw)
	var pl: PlayerController = GameState.player as PlayerController

	if t < 11.45:
		# 肯坐在白色轿车驾驶座，汤米在副驾驶侧
		if _intro_ken_holder != null and is_instance_valid(_intro_ken_holder):
			_intro_ken_holder.visible = true
			_intro_ken_holder.global_position = adm_pos + adm_basis * Vector3(-0.44, 0.08, -0.10)
			_intro_ken_holder.rotation = Vector3(0.0, adm_yaw, 0.0)
			if _intro_ken_vis != null:
				_intro_ken_vis.animate(delta, 0.0, false, 0.0, 0.0, 0.0, false, "sitting_driver")
		if pl != null and is_instance_valid(pl):
			pl.visible = false
	else:
		# 对话结束：汤米下车站在副驾侧，肯推门走出并快步走进律所大门
		if pl != null and is_instance_valid(pl) and not pl.visible:
			pl.visible = true
			pl.teleport_to_world_pos(_ground_pos(GameState.NEW_GAME_SPAWN_POS, 0.08), GameState.NEW_GAME_SPAWN_YAW)
		if _intro_ken_holder != null and is_instance_valid(_intro_ken_holder):
			var wt: float = clampf((t - 11.45) / 2.85, 0.0, 1.0)
			var w0 := Vector3(133.20, 3.55, 822.45)
			var w1 := Vector3(126.20, 3.60, 824.90)
			var w2 := Vector3(119.30, 3.70, 826.85)
			var kpos_raw: Vector3
			var kdir: Vector3
			if wt < 0.48:
				var seg_u: float = wt / 0.48
				kpos_raw = w0.lerp(w1, seg_u)
				kdir = (w1 - w0).normalized()
			else:
				var seg_u2: float = (wt - 0.48) / 0.52
				kpos_raw = w1.lerp(w2, seg_u2)
				kdir = (w2 - w1).normalized()
			_intro_ken_holder.visible = (wt < 0.98)
			_intro_ken_holder.global_position = _ground_pos(kpos_raw, 0.04)
			_intro_ken_holder.rotation = Vector3(0.0, atan2(-kdir.x, -kdir.z), 0.0)
			if _intro_ken_vis != null:
				_intro_ken_vis.animate(delta, 2.35, false)

	# 三机位分镜切换：后巷纵深迎车入巷 -> 车旁近景对白 -> 肯下车步入律所
	GameState.cutscene_cam_active = true
	GameState.cutscene_cam_roll = 0.0
	if t < 3.15:
		GameState.cutscene_cam_pos = Vector3(122.40, 4.95, 827.35)
		GameState.cutscene_cam_look = adm_pos + Vector3(0.0, 0.85, -0.35)
		GameState.cutscene_cam_fov = 44.0
	elif t < 11.45:
		GameState.cutscene_cam_pos = Vector3(141.40, 4.98, 827.55)
		GameState.cutscene_cam_look = adm_pos + Vector3(0.15, 0.92, -0.20)
		GameState.cutscene_cam_fov = 42.0
	else:
		GameState.cutscene_cam_pos = Vector3(129.80, 4.88, 824.85)
		var ken_look: Vector3 = _intro_ken_holder.global_position + Vector3(0.0, 1.15, 0.0) if (_intro_ken_holder != null and is_instance_valid(_intro_ken_holder)) else Vector3(122.0, 4.7, 826.0)
		GameState.cutscene_cam_look = ken_look
		GameState.cutscene_cam_fov = 45.0


func _update_story_cutscene(delta: float) -> void:
	_cutscene_elapsed += delta
	var dir: Node3D = _ensure_cutscene_director()

	# 1. 黑底地点转场卡停留阶段（后台保持第 0 帧 3D 场景预热就绪）
	if _cutscene_elapsed < _cutscene_splash_hold:
		GameState.cutscene_splash_alpha = 1.0
		if _cutscene_mode == "opening" and _cutscene_act in [1, 2, 3]:
			dir.update_scene(0.0)
		elif _cutscene_mode == "opening" and _cutscene_act == 4:
			_update_act4_alley_choreography(0.0, delta)
		elif _cutscene_mode in ["hotel_call", "scene_clip"]:
			dir.update_scene(0.0)
		return

	if not _cutscene_started_audio:
		_cutscene_started_audio = true
		_cutscene_scene_clock = 0.0
		if _cutscene_pending_stream != "":
			AudioManager.play_story_stream(_cutscene_pending_stream, 0.0)

	# 2. 推进平滑场景时钟并与语音流温和锁相（避免音频缓冲块跳变引起的镜头抖动）
	_cutscene_scene_clock += delta
	if _cutscene_pending_stream != "" and AudioManager.is_story_stream_playing():
		var st_pos: float = AudioManager.get_story_stream_position()
		if absf(st_pos - _cutscene_scene_clock) > 0.085:
			_cutscene_scene_clock = lerpf(_cutscene_scene_clock, st_pos, 0.32)

	# 3. 计算转场黑幕淡入与幕尾淡出透明度
	var fade_in_a: float = 1.0 - clampf(_cutscene_scene_clock / maxf(0.15, _cutscene_fade_in_dur), 0.0, 1.0)
	var fade_out_a: float = 0.0
	if _cutscene_scene_dur > 1.5 and _cutscene_scene_clock >= _cutscene_scene_dur - 0.85:
		fade_out_a = clampf((_cutscene_scene_clock - (_cutscene_scene_dur - 0.85)) / 0.85, 0.0, 1.0)
	if fade_in_a <= 0.01 and GameState.cutscene_splash_title != "":
		GameState.cutscene_splash_title = ""
	GameState.cutscene_splash_alpha = maxf(fade_in_a, fade_out_a)

	if _cutscene_mode == "opening":
		if _cutscene_act == 1:
			dir.update_scene(_cutscene_scene_clock)
			_emit_timed_subtitles(OPENING_ACT1_SUBS)
			var done1: bool = _cutscene_scene_clock >= _cutscene_scene_dur or (_cutscene_pending_stream != "" and _cutscene_scene_clock >= _cutscene_scene_dur - 1.5 and not AudioManager.is_story_stream_playing())
			if done1:
				_enter_opening_act(2)
		elif _cutscene_act == 2:
			dir.update_scene(_cutscene_scene_clock)
			_emit_timed_subtitles(OPENING_ACT2_SUBS)
			var done2: bool = _cutscene_scene_clock >= _cutscene_scene_dur or (_cutscene_pending_stream != "" and _cutscene_scene_clock >= _cutscene_scene_dur - 1.5 and not AudioManager.is_story_stream_playing())
			if done2:
				_enter_opening_act(3)
		elif _cutscene_act == 3:
			dir.update_scene(_cutscene_scene_clock)
			_emit_timed_subtitles(OPENING_ACT3_SUBS)
			var done3: bool = _cutscene_scene_clock >= _cutscene_scene_dur or (_cutscene_pending_stream != "" and _cutscene_scene_clock >= _cutscene_scene_dur - 1.5 and not AudioManager.is_story_stream_playing())
			if done3:
				_enter_opening_act(4)
		elif _cutscene_act == 4:
			_update_act4_alley_choreography(_cutscene_scene_clock, delta)
			if _cutscene_sub_idx == 0 and _cutscene_scene_clock >= 0.35:
				_cutscene_sub_idx = 1
				AudioManager.play_story_stream("alley_1", 0.0)
				GameState.show_subtitle("每次我他妈的一露头，就会遇上这种吃屎一样的倒霉事！", 5.3)
			elif _cutscene_sub_idx == 1 and _cutscene_scene_clock >= 6.00:
				_cutscene_sub_idx = 2
				AudioManager.play_story_stream("alley_2", 0.0)
				GameState.show_subtitle("去睡一觉吧。", 1.2)
			elif _cutscene_sub_idx == 2 and _cutscene_scene_clock >= 7.30:
				_cutscene_sub_idx = 3
				AudioManager.play_story_stream("alley_3", 0.0)
				GameState.show_subtitle("你打算怎么办？", 1.0)
			elif _cutscene_sub_idx == 3 and _cutscene_scene_clock >= 8.40:
				_cutscene_sub_idx = 4
				AudioManager.play_story_stream("alley_4", 0.0)
				GameState.show_subtitle("我明天来办公室找你，这个烂摊子等到时候再说。", 3.0)
			elif _cutscene_scene_clock >= _cutscene_scene_dur:
				_finish_opening_into_alley(false)
	elif _cutscene_mode == "hotel_call":
		dir.update_scene(_cutscene_scene_clock)
		_emit_timed_subtitles(HOTEL_CALL_SUBS)
		var done_h: bool = _cutscene_scene_clock >= _cutscene_scene_dur or (_cutscene_pending_stream != "" and _cutscene_scene_clock >= _cutscene_scene_dur - 1.5 and not AudioManager.is_story_stream_playing())
		if done_h:
			_finish_hotel_call_into_morning(false)
	elif _cutscene_mode == "scene_clip":
		dir.update_scene(_cutscene_scene_clock)
		if not _cutscene_active_subs.is_empty():
			_emit_timed_subtitles(_cutscene_active_subs)
		var done_sc: bool = _cutscene_scene_clock >= _cutscene_scene_dur or (_cutscene_pending_stream != "" and _cutscene_scene_clock >= _cutscene_scene_dur - 1.5 and not AudioManager.is_story_stream_playing())
		if done_sc:
			_finish_scene_clip(false)


func _emit_timed_subtitles(subs: Array) -> void:
	var t_ref: float = _cutscene_scene_clock
	while _cutscene_sub_idx < subs.size():
		var item_v: Variant = subs[_cutscene_sub_idx]
		var t_cur: float = 0.0
		var zh_txt: String = ""
		var en_txt: String = ""
		if item_v is Dictionary:
			var itd: Dictionary = item_v as Dictionary
			t_cur = float(itd.get("t", 0.0))
			zh_txt = String(itd.get("text", ""))
			en_txt = String(itd.get("text_en", ""))
		else:
			var item: Array = item_v as Array
			t_cur = float(item[0])
			zh_txt = String(item[1]) if item.size() >= 2 else ""
			en_txt = String(item[2]) if item.size() >= 3 else ""
		if t_ref + 0.05 < t_cur:
			break
		var next_t: float = t_cur + 4.2
		if _cutscene_sub_idx + 1 < subs.size():
			var nxt_v: Variant = subs[_cutscene_sub_idx + 1]
			next_t = float((nxt_v as Dictionary).get("t", t_cur + 4.2)) if nxt_v is Dictionary else float((nxt_v as Array)[0])
		var dur: float = clampf(next_t - t_cur + 0.25, 1.4, 6.2)
		if en_txt != "":
			GameState.show_subtitle_bilingual(zh_txt, en_txt, dur)
		else:
			GameState.show_subtitle(zh_txt, dur)
		_cutscene_sub_idx += 1


func _finish_opening_into_alley(was_skipped: bool) -> void:
	AudioManager.stop_story_stream()
	_reset_cutscene_runtime_flags()
	GameState.set_clock_time(21, 0, 0)
	if was_skipped:
		GameState.trigger_screen_fade(0.45, Color(0.0, 0.0, 0.0, 1.0))
	GameState.intro_stage = 1
	_enter_intro_stage_1(true)


func _enter_intro_stage_1(announce_title: bool) -> void:
	_ensure_intro_alley_vehicles()
	if _intro_admiral != null and is_instance_valid(_intro_admiral):
		_intro_admiral.global_position = _ground_pos(Vector3(132.40, 3.45, 825.55), 0.14)
		_intro_admiral.rotation = Vector3(0.0, deg_to_rad(90.0), 0.0)
	var pl: PlayerController = GameState.player as PlayerController
	if pl != null and is_instance_valid(pl):
		pl.visible = true
		var sp_g: Vector3 = _ground_pos(GameState.NEW_GAME_SPAWN_POS, 0.08)
		if announce_title:
			pl.teleport_to_world_pos(sp_g, GameState.NEW_GAME_SPAWN_YAW)
		elif GameState.active_interior_id == "" and pl.global_position.distance_to(sp_g) < 35.0:
			pl.set_facing_yaw(GameState.NEW_GAME_SPAWN_YAW)
	var pink_col := Color(1.0, 0.38, 0.82)
	var drive_pos: Vector3 = _ground_pos(GameState.HOTEL_DRIVE_POS, 0.04)
	GameState.set_gps_target(drive_pos, "海景酒店", pink_col)
	if _objective_beacon != null:
		_objective_beacon.visible = true
		_objective_beacon.global_position = drive_pos
	if announce_title:
		GameState.show_mission_title("故事的开端……")
		GameState.show_subtitle("上车前往海洋大道的海景酒店。", 5.5)
		GameState.show_help_message("按 [F] 进入面前的白色轿车，跟随雷达上的粉色标记前往海景酒店。", 7.5)


func _enter_intro_stage_2(announce_prompt: bool) -> void:
	GameState.intro_stage = 2
	var pink_col := Color(1.0, 0.38, 0.82)
	var door_pos: Vector3 = _ground_pos(GameState.HOTEL_DOOR_POS, 0.04)
	GameState.set_gps_target(door_pos, "海景酒店正门", pink_col)
	if _objective_beacon != null:
		_objective_beacon.visible = true
		_objective_beacon.global_position = door_pos
	if announce_prompt:
		GameState.show_subtitle("穿过前门进入海景酒店。", 5.0)
		GameState.show_help_message("按 [F] 下车，步行走进海景酒店正门的粉红光圈。", 6.5)


func _start_hotel_call_sequence() -> void:
	GameState.intro_stage = 3
	if _objective_beacon != null:
		_objective_beacon.visible = false
	GameState.clear_gps_target()
	var pl: PlayerController = GameState.player as PlayerController
	if pl != null and is_instance_valid(pl) and pl.current_vehicle != null:
		pl.teleport_to_world_pos(_ground_pos(GameState.HOTEL_DOOR_POS, 0.08), GameState.HOTEL_MORNING_YAW)
	var vcw: ViceCityWorld = _get_vc_world()
	_cutscene_mode = "hotel_call"
	_cutscene_act = 1
	_cutscene_elapsed = 0.0
	_cutscene_scene_clock = 0.0
	_cutscene_sub_idx = 0
	_cutscene_skip_guard = 0.35
	_cutscene_started_audio = false
	_cutscene_splash_hold = 0.75
	_cutscene_fade_in_dur = 1.45
	_cutscene_pending_stream = "hotel_call"
	GameState.cutscene_active = true
	GameState.cutscene_splash_title = "老朋友"
	GameState.cutscene_splash_alpha = 1.0
	var dir: Node3D = _ensure_cutscene_director()
	_cutscene_scene_dur = maxf(82.10, dir.start_scene("int_b", vcw))


func _finish_hotel_call_into_morning(was_skipped: bool) -> void:
	AudioManager.stop_story_stream()
	_reset_cutscene_runtime_flags()
	if not GameState.completed_missions.has("an_old_friend"):
		GameState.completed_missions.append("an_old_friend")
	GameState.intro_stage = 4
	GameState.set_clock_time(8, 0, 0)
	GameState.weather_mode = "SUNNY"
	GameState.show_mission_title("")
	GameState.clear_gps_target()
	if _objective_beacon != null:
		_objective_beacon.visible = false
	var vcw: ViceCityWorld = _get_vc_world()
	if vcw != null:
		vcw.force_load_around(GameState.HOTEL_MORNING_POS, 240.0)
	var pl: PlayerController = GameState.player as PlayerController
	if pl != null and is_instance_valid(pl):
		var step_pos: Vector3 = _ground_pos(GameState.HOTEL_MORNING_POS, 0.08)
		pl.teleport_to_world_pos(step_pos, GameState.HOTEL_MORNING_YAW)
	if was_skipped:
		GameState.trigger_screen_fade(0.55, Color(0.0, 0.0, 0.0, 1.0))
	refresh_corona_visibility()
	GameState.mission_state_changed.emit()
	GameState.show_subtitle("前往肯·罗森伯格的律师事务所。", 5.5)
	GameState.show_help_message("海景酒店套房已可随时存档。跟随左下角雷达边缘的 [L] 图标前往律师事务所。", 8.0)


func _update_intro_playable_stages() -> void:
	var pl: PlayerController = GameState.player as PlayerController
	if pl == null or not is_instance_valid(pl) or pl.is_wasted:
		return
	var ppos: Vector3 = pl.global_position
	if GameState.intro_stage == 1:
		var d1: float = Vector2(ppos.x - GameState.HOTEL_DRIVE_POS.x, ppos.z - GameState.HOTEL_DRIVE_POS.z).length()
		if d1 < 8.5:
			_enter_intro_stage_2(true)
	elif GameState.intro_stage == 2:
		var d2: float = Vector2(ppos.x - GameState.HOTEL_DOOR_POS.x, ppos.z - GameState.HOTEL_DOOR_POS.z).length()
		if d2 < 3.6 and absf(ppos.y - GameState.HOTEL_DOOR_POS.y) < 3.5 and pl.current_vehicle == null:
			_start_hotel_call_sequence()


func debug_preview_cutscene(stage_key: String, seek_sec: float = 0.0) -> void:
	_intro_boot_synced = true
	AudioManager.stop_story_stream()
	var vcw: ViceCityWorld = _get_vc_world()
	var dir: Node3D = _ensure_cutscene_director()
	GameState.cutscene_active = true
	_cutscene_pending_stream = ""
	_cutscene_started_audio = true

	if stage_key == "splash_cntro1":
		_cutscene_mode = "opening"
		_cutscene_act = 1
		_cutscene_splash_hold = 999.0
		_cutscene_elapsed = 0.0
		GameState.cutscene_splash_title = "马可餐厅（自由市，1986 年）"
		GameState.cutscene_splash_alpha = 1.0
		GameState.clear_subtitle()
		dir.start_scene("int_a", vcw)
		return

	_cutscene_splash_hold = 0.0
	_cutscene_fade_in_dur = 0.01
	_cutscene_elapsed = seek_sec + 1.0
	_cutscene_scene_clock = seek_sec
	_cutscene_scene_dur = 999.0
	GameState.cutscene_splash_title = ""
	GameState.cutscene_splash_alpha = 0.0

	if stage_key in ["int_a", "int_m", "int_d", "int_b"]:
		_cutscene_mode = "hotel_call" if stage_key == "int_b" else "opening"
		_cutscene_act = 1 if stage_key == "int_a" else (2 if stage_key == "int_m" else 3)
		dir.start_scene(stage_key, vcw)
		dir.update_scene(seek_sec)
		var subs: Array = OPENING_ACT1_SUBS
		if stage_key == "int_m":
			subs = OPENING_ACT2_SUBS
		elif stage_key == "int_d":
			subs = OPENING_ACT3_SUBS
		elif stage_key == "int_b":
			subs = HOTEL_CALL_SUBS
		_cutscene_sub_idx = 0
		GameState.clear_subtitle()
		for item_v: Variant in subs:
			var it: Array = item_v as Array
			if it.size() >= 2 and float(it[0]) <= seek_sec + 0.35:
				if it.size() >= 3 and String(it[2]) != "":
					GameState.show_subtitle_bilingual(String(it[1]), String(it[2]), 8.0)
				else:
					GameState.show_subtitle(String(it[1]), 8.0)
	elif stage_key == "alley_drive":
		_cutscene_mode = "opening"
		_cutscene_act = 4
		_cutscene_sub_idx = 1
		dir.stop_scene(vcw)
		GameState.set_clock_time(21, 0, 0)
		_stage_act4_alley_arrival()
		_update_act4_alley_choreography(seek_sec, 0.016)
		GameState.show_subtitle("每次我他妈的一露头，就会遇上这种吃屎一样的倒霉事！", 8.0)
	elif CutsceneDirector.has_scene(stage_key):
		var meta_p: Dictionary = CutsceneDirector.get_scene_meta(stage_key)
		_cutscene_mode = "scene_clip"
		_cutscene_active_subs = meta_p.get("subtitles", []) as Array
		_cutscene_resume_mission_id = ""
		dir.start_scene(stage_key, vcw)
		dir.update_scene(seek_sec)
		_cutscene_sub_idx = 0
		GameState.clear_subtitle()
		for item_vp: Variant in _cutscene_active_subs:
			if item_vp is Dictionary:
				var itp_d: Dictionary = item_vp as Dictionary
				if float(itp_d.get("t", 0.0)) <= seek_sec + 0.35:
					var en_p: String = String(itp_d.get("text_en", ""))
					if en_p != "":
						GameState.show_subtitle_bilingual(String(itp_d.get("text", "")), en_p, 8.0)
					else:
						GameState.show_subtitle(String(itp_d.get("text", "")), 8.0)
			else:
				var itp: Array = item_vp as Array
				if itp.size() >= 2 and float(itp[0]) <= seek_sec + 0.35:
					if itp.size() >= 3 and String(itp[2]) != "":
						GameState.show_subtitle_bilingual(String(itp[1]), String(itp[2]), 8.0)
					else:
						GameState.show_subtitle(String(itp[1]), 8.0)


func start_standalone_cutscene(scene_id: String, splash_title: String = "", pending_mission_to_start: String = "") -> bool:
	if not CutsceneDirector.has_scene(scene_id):
		return false
	_end_active_phone_call(false)
	AudioManager.stop_story_stream()
	var meta: Dictionary = CutsceneDirector.get_scene_meta(scene_id)
	var vcw: ViceCityWorld = _get_vc_world()
	var dir: Node3D = _ensure_cutscene_director()
	_cutscene_mode = "scene_clip"
	_cutscene_active_subs = meta.get("subtitles", []) as Array
	_cutscene_resume_mission_id = pending_mission_to_start
	_cutscene_act = 1
	_cutscene_elapsed = 0.0
	_cutscene_scene_clock = 0.0
	_cutscene_sub_idx = 0
	_cutscene_skip_guard = 0.35
	_cutscene_started_audio = false
	_cutscene_splash_hold = 0.65 if splash_title != "" else 0.20
	_cutscene_fade_in_dur = 1.15
	_cutscene_pending_stream = String(meta.get("audio", ""))
	GameState.clear_subtitle()
	GameState.cutscene_active = true
	GameState.cutscene_splash_title = splash_title
	GameState.cutscene_splash_alpha = 1.0
	refresh_corona_visibility()
	var cam_dur: float = dir.start_scene(scene_id, vcw)
	_cutscene_scene_dur = maxf(4.0, cam_dur)
	return true


func _finish_scene_clip(was_skipped: bool) -> void:
	var resume_mid: String = _cutscene_resume_mission_id
	_cutscene_resume_mission_id = ""
	var next_queued_scene: String = ""
	if not _cutscene_queued_scenes.is_empty():
		next_queued_scene = String(_cutscene_queued_scenes.pop_front())
	var should_roll_credits: bool = false
	if next_queued_scene == "" and _cutscene_roll_credits_after:
		should_roll_credits = true
		_cutscene_roll_credits_after = false
	AudioManager.stop_story_stream()
	GameState.clear_subtitle()
	_reset_cutscene_runtime_flags()
	if next_queued_scene != "":
		if start_standalone_cutscene(next_queued_scene, "", resume_mid):
			return
	if was_skipped:
		GameState.trigger_screen_fade(0.45, Color(0.0, 0.0, 0.0, 1.0))
	var pl: PlayerController = GameState.player as PlayerController
	if pl != null and is_instance_valid(pl):
		pl.visible = true
	refresh_corona_visibility()
	if should_roll_credits:
		start_end_credits()
		return
	if resume_mid != "":
		start_mission(resume_mid, true)


func play_mid_mission_cutscene_if_interactive(scene_id: String) -> void:
	if GameState._cli_self_test_path != "" or GameState._cli_screenshot_path != "":
		return
	if _cutscene_mode != "" or not CutsceneDirector.has_scene(scene_id):
		return
	_cutscene_queued_scenes.clear()
	_cutscene_roll_credits_after = false
	start_standalone_cutscene(scene_id, "", "")


func start_end_credits() -> void:
	stop_end_credits()
	_end_credits_active = true
	GameState.cutscene_active = true
	_end_credits_layer = CanvasLayer.new()
	_end_credits_layer.name = "VCEndCreditsLayer"
	_end_credits_layer.layer = 96
	add_child(_end_credits_layer)

	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.02, 0.05, 0.94)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_end_credits_layer.add_child(bg)

	var clip_root := Control.new()
	clip_root.clip_contents = true
	clip_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_end_credits_layer.add_child(clip_root)

	_end_credits_scroll_box = VBoxContainer.new()
	_end_credits_scroll_box.position = Vector2(200.0, 900.0)
	_end_credits_scroll_box.custom_minimum_size = Vector2(1200.0, 0.0)
	_end_credits_scroll_box.add_theme_constant_override("separation", 10)
	clip_root.add_child(_end_credits_scroll_box)

	var est_h: float = 120.0
	for item_raw: Variant in VCEndCreditsScript.ENTRIES:
		var pair: Array = item_raw as Array
		if pair.size() < 2:
			continue
		var kind: String = String(pair[0])
		var text_val: String = String(pair[1])
		if kind == "HEADER" or kind == "TITLE":
			var spacer := Control.new()
			spacer.custom_minimum_size = Vector2(0.0, 26.0 if kind == "HEADER" else 16.0)
			_end_credits_scroll_box.add_child(spacer)
			est_h += 36.0
		var lbl := Label.new()
		lbl.text = text_val
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if kind == "TITLE":
			lbl.add_theme_font_size_override("font_size", 46)
			lbl.add_theme_color_override("font_color", Color(1.0, 0.42, 0.82))
			est_h += 64.0
		elif kind == "HEADER":
			lbl.add_theme_font_size_override("font_size", 26)
			lbl.add_theme_color_override("font_color", Color(0.32, 0.96, 0.88))
			est_h += 42.0
		else:
			lbl.add_theme_font_size_override("font_size", 21)
			lbl.add_theme_color_override("font_color", Color(0.96, 0.95, 0.92))
			est_h += 34.0
		_end_credits_scroll_box.add_child(lbl)

	var hint_lbl := Label.new()
	hint_lbl.text = "Press [Space / Enter / Esc] to skip credits" if GameState.get_ui_lang() == "en" else "按 [空格 / 回车 / Esc] 结束演职员表"
	hint_lbl.position = Vector2(1180.0, 846.0)
	hint_lbl.add_theme_font_size_override("font_size", 18)
	hint_lbl.add_theme_color_override("font_color", Color(0.92, 0.84, 0.94, 0.82))
	_end_credits_layer.add_child(hint_lbl)

	_end_credits_y = 300.0
	if _end_credits_scroll_box != null:
		_end_credits_scroll_box.position.y = _end_credits_y
	_end_credits_total_h = maxf(2400.0, est_h + 240.0)
	AudioManager.play_story_stream("fin_2", 0.0)


func _tick_end_credits(delta: float) -> void:
	if not _end_credits_active or _end_credits_scroll_box == null or not is_instance_valid(_end_credits_scroll_box):
		stop_end_credits()
		return
	var actual_h: float = maxf(_end_credits_total_h, _end_credits_scroll_box.size.y + 180.0)
	_end_credits_y -= 78.0 * delta
	_end_credits_scroll_box.position.y = _end_credits_y
	if _end_credits_y + actual_h < -40.0:
		stop_end_credits()


func stop_end_credits() -> void:
	if not _end_credits_active and _end_credits_layer == null:
		return
	_end_credits_active = false
	AudioManager.stop_story_stream()
	if _end_credits_layer != null and is_instance_valid(_end_credits_layer):
		_end_credits_layer.queue_free()
	_end_credits_layer = null
	_end_credits_scroll_box = null
	GameState.cutscene_active = false
	GameState.trigger_screen_fade(0.55, Color(0.0, 0.0, 0.0, 1.0))


func play_property_purchase_cutscene(prop_id: String) -> void:
	if GameState._cli_self_test_path != "" or GameState._cli_screenshot_path != "":
		return
	if active_id != "" or _cutscene_mode != "":
		return
	if PROPERTY_PURCHASE_CUTSCENES.has(prop_id):
		var sc_id: String = String(PROPERTY_PURCHASE_CUTSCENES[prop_id])
		start_standalone_cutscene(sc_id, "")
		return
	var prop_info: Dictionary = GameState.get_property_by_id(prop_id)
	if prop_info.is_empty():
		return
	var p_pos: Vector3 = prop_info.get("pos", Vector3.ZERO) as Vector3
	var pl_ref: PlayerController = GameState.player as PlayerController
	var view_dir := Vector3(0.72, 0.0, 0.69)
	if pl_ref != null and is_instance_valid(pl_ref):
		var raw_d: Vector3 = pl_ref.global_position - p_pos
		raw_d.y = 0.0
		if raw_d.length_squared() > 0.25:
			view_dir = raw_d.normalized()
	var side_dir := Vector3(-view_dir.z, 0.0, view_dir.x)
	_prop_purchase_cam_look = p_pos + Vector3(0.0, 4.8, 0.0)
	_prop_purchase_cam_from = p_pos + view_dir * 16.5 - side_dir * 6.0 + Vector3(0.0, 4.2, 0.0)
	_prop_purchase_cam_to = p_pos + view_dir * 19.5 + side_dir * 6.0 + Vector3(0.0, 7.6, 0.0)
	_prop_purchase_cam_dur = 3.6
	_prop_purchase_cam_timer = _prop_purchase_cam_dur
	GameState.cutscene_cam_pos = _prop_purchase_cam_from
	GameState.cutscene_cam_look = _prop_purchase_cam_look
	GameState.cutscene_cam_fov = 52.0
	GameState.cutscene_cam_roll = 0.0
	GameState.cutscene_cam_active = true


func debug_enter_story_shot(shot_idx: int) -> void:
	_intro_boot_synced = true
	var pl: PlayerController = GameState.player as PlayerController
	var vcw: ViceCityWorld = _get_vc_world()
	if shot_idx == 0:
		debug_preview_cutscene("alley_drive", 5.2)
		_cutscene_sub_idx = 4
		GameState.show_subtitle("我明天来办公室找你，这个烂摊子等到时候再说。", 6.0)
	elif shot_idx == 1:
		GameState.set_clock_time(21, 0, 0)
		_finish_opening_into_alley(false)
	elif shot_idx == 2:
		GameState.set_clock_time(21, 18, 0)
		_cutscene_mode = ""
		GameState.cutscene_active = false
		GameState.cutscene_cam_active = false
		if vcw != null:
			vcw.force_load_around(GameState.HOTEL_DOOR_POS, 240.0)
		_enter_intro_stage_2(true)
		if pl != null and is_instance_valid(pl):
			var look_pos: Vector3 = _ground_pos(Vector3(240.5, 4.0, 1279.2), 0.08)
			var to_door: Vector3 = GameState.HOTEL_DOOR_POS - look_pos
			var face_yaw: float = atan2(-to_door.x, -to_door.z)
			pl.teleport_to_world_pos(look_pos, face_yaw)
	elif shot_idx == 3:
		GameState.show_mission_title("")
		_finish_hotel_call_into_morning(false)


func _get_phone_manifest() -> Dictionary:
	if not _phone_manifest_cache.is_empty():
		return _phone_manifest_cache
	var p_path: String = "res://scripts/data/vc_phone_calls.json"
	var txt: String = ""
	if FileAccess.file_exists(p_path):
		txt = FileAccess.get_file_as_string(p_path)
	else:
		var abs_p: String = ProjectSettings.globalize_path(p_path)
		if FileAccess.file_exists(abs_p):
			txt = FileAccess.get_file_as_string(abs_p)
	if txt != "":
		var parsed: Variant = JSON.parse_string(txt)
		if parsed is Dictionary:
			_phone_manifest_cache = parsed as Dictionary
	return _phone_manifest_cache


func _is_phone_call_queued_or_answered(call_id: String) -> bool:
	if call_id == "":
		return false
	if GameState.answered_phone_calls.has(call_id):
		return true
	if String(_active_phone_call.get("id", "")) == call_id:
		return true
	for item_d: Dictionary in GameState.pending_story_calls:
		if String(item_d.get("id", "")) == call_id:
			return true
	return false


func _queue_mob_phone_call(mob_key: String, help_text: String = "", delay_sec: float = 3.2) -> void:
	if _is_phone_call_queued_or_answered(mob_key):
		return
	var pman: Dictionary = _get_phone_manifest()
	if pman.has(mob_key):
		var entry: Dictionary = pman[mob_key] as Dictionary
		var lines: Array = entry.get("lines", []) as Array
		if not lines.is_empty():
			GameState.pending_story_calls.append({
				"id": mob_key,
				"delay": delay_sec,
				"lines": lines.duplicate(true),
				"help": help_text,
			})
			return
	if help_text != "":
		GameState.show_help_message(help_text, 7.0)


func _queue_story_phone_call(stream_key: String, subtitle_text: String, help_text: String, delay_sec: float = 3.2) -> void:
	var pman: Dictionary = _get_phone_manifest()
	if pman.has(stream_key):
		_queue_mob_phone_call(stream_key, help_text, delay_sec)
		return
	if _is_phone_call_queued_or_answered(stream_key):
		return
	GameState.pending_story_calls.append({"id": stream_key, "delay": delay_sec, "lines": [{"ogg": stream_key, "dur": 6.5, "text": subtitle_text}], "help": help_text})


func _requeue_unanswered_phone_call(call_dict: Dictionary, delay_sec: float = 9.0) -> void:
	var cid: String = String(call_dict.get("id", ""))
	if cid != "" and GameState.answered_phone_calls.has(cid):
		return
	var lines_copy: Array = (call_dict.get("lines", []) as Array).duplicate(true)
	if lines_copy.is_empty():
		return
	GameState.pending_story_calls.push_front({
		"id": cid,
		"delay": delay_sec,
		"lines": lines_copy,
		"help": String(call_dict.get("help", "")),
	})


func _answer_ringing_phone_call() -> bool:
	if not GameState.cell_phone_unlocked:
		return false
	if _active_phone_call.is_empty() or String(_active_phone_call.get("phase", "")) != "ring":
		return false
	var pl: PlayerController = GameState.player as PlayerController
	var cid: String = String(_active_phone_call.get("id", ""))
	if cid != "" and not GameState.answered_phone_calls.has(cid):
		GameState.answered_phone_calls.append(cid)
	var prev_w: int = 0
	if pl != null and is_instance_valid(pl):
		prev_w = pl.weapon_index
		if prev_w != 0 and pl.has_method("_equip_weapon"):
			pl.call("_equip_weapon", 0)
		if pl.visuals != null:
			pl.visuals.set_phone_visible(true)
	_active_phone_call["prev_weapon_idx"] = prev_w
	_active_phone_call["phase"] = "talk"
	_active_phone_call["line_idx"] = 0
	_active_phone_call["timer"] = 0.0
	return true


func _end_active_phone_call(show_help: bool = true) -> void:
	if _active_phone_call.is_empty():
		return
	var cur_ph: String = String(_active_phone_call.get("phase", ""))
	if cur_ph == "ring":
		var saved_ring: Dictionary = _active_phone_call.duplicate(true)
		_active_phone_call.clear()
		_requeue_unanswered_phone_call(saved_ring, 8.5)
		return
	var help_t: String = String(_active_phone_call.get("help", ""))
	var prev_w: int = int(_active_phone_call.get("prev_weapon_idx", 0))
	var cid_done: String = String(_active_phone_call.get("id", ""))
	if cid_done != "" and not GameState.answered_phone_calls.has(cid_done):
		GameState.answered_phone_calls.append(cid_done)
	_active_phone_call.clear()
	AudioManager.stop_story_stream()
	var pl: PlayerController = GameState.player as PlayerController
	if pl != null and is_instance_valid(pl):
		if pl.visuals != null:
			pl.visuals.set_phone_visible(false)
		if not pl.is_wasted and pl.current_vehicle == null and pl.weapon_index == 0 and prev_w > 0 and prev_w < WeaponSystem.WEAPONS.size() and pl.has_method("_equip_weapon"):
			pl.call("_equip_weapon", prev_w)
	if show_help and help_t != "":
		GameState.show_help_message(help_t, 7.5)


func _tick_pending_story_calls(delta: float) -> void:
	var pl: PlayerController = GameState.player as PlayerController
	if not _active_phone_call.is_empty():
		if pl == null or not is_instance_valid(pl) or pl.is_wasted or pl.current_vehicle != null or active_id != "" or _side_job_type != "" or GameState.cutscene_active:
			_end_active_phone_call(true)
			return
		var phase: String = String(_active_phone_call.get("phase", "ring"))
		var timer_rem: float = float(_active_phone_call.get("timer", 0.0)) - delta
		_active_phone_call["timer"] = timer_rem
		if phase == "ring":
			if GameState._cli_self_test_path != "" or Input.is_key_pressed(KEY_TAB):
				_answer_ringing_phone_call()
				return
			var ring_cd: float = float(_active_phone_call.get("ring_cd", 2.4)) - delta
			if ring_cd <= 0.0:
				ring_cd = 2.6
				AudioManager.play_sfx("phone", -2.8, 1.0)
			_active_phone_call["ring_cd"] = ring_cd
			if timer_rem <= 0.0:
				var expired_call: Dictionary = _active_phone_call.duplicate(true)
				_active_phone_call.clear()
				_requeue_unanswered_phone_call(expired_call, 12.0)
			return
		# 逐句播放 MOB_* 手机语音与简中字幕
		if timer_rem > 0.0:
			if timer_rem < 0.35 and not AudioManager.is_story_stream_playing():
				_active_phone_call["timer"] = 0.0
			else:
				return
		var lines: Array = _active_phone_call.get("lines", []) as Array
		var l_idx: int = int(_active_phone_call.get("line_idx", 0))
		if l_idx >= lines.size():
			_end_active_phone_call(true)
			return
		var line_d: Dictionary = lines[l_idx] as Dictionary
		_active_phone_call["line_idx"] = l_idx + 1
		var ogg_k: String = String(line_d.get("ogg", ""))
		var dur_l: float = maxf(2.2, float(line_d.get("dur", 4.5)))
		if ogg_k != "":
			var played_dur: float = AudioManager.play_story_stream(ogg_k, 0.0)
			if played_dur > 0.4:
				dur_l = played_dur + 0.12
		var sub_txt: String = String(line_d.get("text", ""))
		var sub_en: String = String(line_d.get("text_en", ""))
		if sub_en != "":
			GameState.show_subtitle_bilingual(sub_txt, sub_en, dur_l + 0.25)
		elif sub_txt != "":
			GameState.show_subtitle(sub_txt, dur_l + 0.25)
		_active_phone_call["timer"] = dur_l
		return

	if not _pending_story_calls.is_empty():
		for legacy_c: Dictionary in _pending_story_calls:
			GameState.pending_story_calls.append(legacy_c.duplicate(true))
		_pending_story_calls.clear()
	if GameState.pending_story_calls.is_empty() or active_id != "" or _side_job_type != "" or GameState.cutscene_active:
		return
	if pl == null or not is_instance_valid(pl) or pl.is_wasted or pl.current_vehicle != null:
		return
	var top: Dictionary = GameState.pending_story_calls[0]
	var rem: float = float(top.get("delay", 0.0)) - delta
	top["delay"] = rem
	GameState.pending_story_calls[0] = top
	if rem > 0.0:
		return
	GameState.pending_story_calls.pop_front()
	var top_id: String = String(top.get("id", ""))
	if top_id != "" and GameState.answered_phone_calls.has(top_id):
		return
	if not GameState.cell_phone_unlocked:
		if top_id == "mob_40" or GameState.completed_missions.has("back_alley_brawl"):
			GameState.cell_phone_unlocked = true
		else:
			GameState.pending_story_calls.push_front(top)
			return
	AudioManager.play_sfx("phone", -2.8, 1.0)
	GameState.show_help_message("移动电话来电：按 [Tab] 或 [E] 接听", 5.5)
	_active_phone_call = {
		"id": top_id,
		"phase": "ring",
		"timer": 14.0,
		"ring_cd": 2.6,
		"line_idx": 0,
		"prev_weapon_idx": 0,
		"lines": top.get("lines", []) as Array,
		"help": String(top.get("help", "")),
	}


func _build_mission_coronas() -> void:
	for m: Dictionary in MISSION_CATALOG:
		var holder := Node3D.new()
		holder.position = m["start_pos"]
		holder.visible = false
		add_child(holder)

		var col: Color = m["color"]
		var cyl := CylinderMesh.new()
		cyl.top_radius = 1.85
		cyl.bottom_radius = 1.90
		cyl.height = 1.35
		cyl.cap_top = false
		cyl.cap_bottom = false
		var beam := MeshInstance3D.new()
		beam.mesh = cyl
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		beam.material_override = VCAssetLoader.create_soft_corona_material(Color(col.r, col.g, col.b, 0.56), 0.675)
		beam.position = Vector3(0.0, 0.675, 0.0)
		holder.add_child(beam)

		var ring := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 1.72
		torus.outer_radius = 1.94
		ring.mesh = torus
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var rmat := StandardMaterial3D.new()
		rmat.albedo_color = col
		rmat.emission_enabled = true
		rmat.emission = col
		rmat.emission_energy_multiplier = 1.75
		ring.material_override = rmat
		ring.position = Vector3(0.0, 0.06, 0.0)
		holder.add_child(ring)

		AssetLibrary.apply_visibility_range(holder, 165.0)
		_corona_nodes.append({"data": m, "node": holder, "ring": ring, "ground_snapped": false})


func refresh_corona_visibility() -> void:
	var allow_free_coronas: bool = (active_id == "" and GameState.intro_stage >= 4 and not GameState.cutscene_active)
	var seen_spots: Dictionary = {}
	for entry: Dictionary in _corona_nodes:
		var m: Dictionary = entry["data"]
		var mid: String = String(m.get("id", ""))
		var holder: Node3D = entry["node"] as Node3D
		if holder == null:
			continue
		var req_int: String = String(m.get("interior", ""))
		if not allow_free_coronas or not is_mission_corona_visible(mid) or VEHICLE_ENTRY_CHALLENGES.has(mid) or (req_int != "" and GameState.active_interior_id != req_int) or (req_int == "" and GameState.active_interior_id == "int_range"):
			holder.visible = false
			continue
		var spos: Vector3 = m["start_pos"]
		var key: String = "%s_%d_%d" % [String(m.get("letter", "L")), int(roundf(spos.x * 0.5)), int(roundf(spos.z * 0.5))]
		if seen_spots.has(key):
			holder.visible = false
			continue
		seen_spots[key] = true
		holder.visible = true


func _build_property_markers() -> void:
	for p: Dictionary in GameState.properties:
		var pid: String = String(p["id"])
		var ppos: Vector3 = p["pos"]
		var rpos: Vector3 = p.get("revenue_pos", ppos) as Vector3
		var has_sale_icon: bool = (pid != "ocean_view_hotel" and pid != "vercetti_estate")

		var sale_holder := Node3D.new()
		sale_holder.position = Vector3(ppos.x, ppos.y if GameState.use_real_vc_world else 0.95, ppos.z)
		add_child(sale_holder)

		var sale_icon := Node3D.new()
		sale_holder.add_child(sale_icon)

		var vis_fsale: Node3D = WorldSpawner.build_pickup_prop_visual("property_fsale.glb", Color(0.55, 1.0, 0.62), 1.25, -0.85, 0.50)
		var vis_locked: Node3D = WorldSpawner.build_pickup_prop_visual("property_locked.glb", Color(0.24, 0.96, 1.0), 1.25, -0.85, 0.50)
		sale_icon.add_child(vis_fsale)
		sale_icon.add_child(vis_locked)
		sale_holder.visible = has_sale_icon

		var rev_holder := Node3D.new()
		rev_holder.position = Vector3(rpos.x, rpos.y if GameState.use_real_vc_world else 0.95, rpos.z)
		add_child(rev_holder)

		var rev_icon := Node3D.new()
		rev_holder.add_child(rev_icon)
		var vis_dollar: Node3D = WorldSpawner.build_pickup_prop_visual("bigdollar.glb", Color(1.0, 0.88, 0.36), 1.25, -0.85, 0.55)
		rev_icon.add_child(vis_dollar)
		rev_holder.visible = false

		var lbl := Label3D.new()
		lbl.visible = false
		sale_holder.add_child(lbl)

		AssetLibrary.apply_visibility_range(sale_holder, 145.0)
		AssetLibrary.apply_visibility_range(rev_holder, 145.0)
		_property_nodes.append({
			"id": pid,
			"has_sale_icon": has_sale_icon,
			"node": sale_holder,
			"icon": sale_icon,
			"rev_node": rev_holder,
			"rev_icon": rev_icon,
			"vis_fsale": vis_fsale,
			"vis_owned": vis_locked,
			"vis_dollar": vis_dollar,
			"label": lbl,
			"pos": sale_holder.position,
			"rev_pos": rev_holder.position,
		})
	_refresh_property_marker_labels()


func _refresh_property_marker_labels() -> void:
	var shakedown_done: bool = GameState.completed_missions.has("shakedown")
	for entry: Dictionary in _property_nodes:
		var prop: Dictionary = GameState.get_property_by_id(String(entry["id"]))
		if prop.is_empty():
			continue
		var owned: bool = bool(prop["owned"])
		var has_sale: bool = bool(entry.get("has_sale_icon", true))
		var sale_holder: Node3D = entry["node"] as Node3D
		var rev_holder: Node3D = entry["rev_node"] as Node3D
		var vis_fsale: Node3D = entry["vis_fsale"] as Node3D
		var vis_locked: Node3D = entry["vis_owned"] as Node3D
		var vis_dollar: Node3D = entry["vis_dollar"] as Node3D
		var lbl: Label3D = entry["label"]
		var is_en_prop: bool = (GameState.get_ui_lang() == "en")
		var prop_nm_raw: String = String(prop["name"])
		var prop_nm_disp: String = HudEnObjectives.translate_term(prop_nm_raw) if is_en_prop else prop_nm_raw.split(" (")[0]
		if owned:
			sale_holder.visible = false
			var pending: int = int(prop.get("pending_income", 0))
			var rev_active: bool = GameState.is_property_revenue_active(String(entry["id"]))
			var show_rev: bool = (rev_active and int(prop.get("daily_income", 0)) > 0 and pending >= PickupCatalog.REVENUE_MIN_COLLECT_CASH)
			rev_holder.visible = show_rev
			vis_dollar.visible = show_rev
			lbl.text = ("$ %s · Collect $%d" if is_en_prop else "$ %s · 待领 $%d") % [prop_nm_disp, pending]
		else:
			rev_holder.visible = false
			vis_dollar.visible = false
			sale_holder.visible = has_sale
			var is_locked: bool = (bool(prop.get("requires_shakedown", false)) and not shakedown_done)
			vis_locked.visible = is_locked
			vis_fsale.visible = not is_locked
			lbl.text = "⌂ %s ($%d)" % [prop_nm_disp, int(prop["price"])]


func _check_property_revenue_pickups() -> void:
	if GameState.player == null or not is_instance_valid(GameState.player) or GameState.cutscene_active:
		return
	var pl: PlayerController = GameState.player as PlayerController
	if pl.current_vehicle != null or pl.is_wasted or pl.is_busted:
		return
	var foot_center: Vector3 = pl.global_position + Vector3(0.0, 0.85, 0.0)
	for entry: Dictionary in _property_nodes:
		var rev_holder: Node3D = entry.get("rev_node", null) as Node3D
		if rev_holder == null or not rev_holder.visible:
			continue
		var rpos: Vector3 = entry.get("rev_pos", rev_holder.position) as Vector3
		if absf(foot_center.y - rpos.y) >= PickupCatalog.COLLECT_FOOT_DY:
			continue
		var rdx: float = foot_center.x - rpos.x
		var rdz: float = foot_center.z - rpos.z
		if (rdx * rdx + rdz * rdz) < PickupCatalog.COLLECT_FOOT_D2:
			var pid: String = String(entry.get("id", ""))
			var got_cash: int = GameState.collect_property_income(pid)
			if got_cash > 0:
				rev_holder.visible = false


func force_materialize_collectibles_near(center: Vector3, radius: float = 140.0) -> void:
	var r2: float = radius * radius
	for entry: Dictionary in _package_nodes:
		if bool(entry.get("collected", false)):
			continue
		var sp: Vector3 = entry["pos"]
		var dx: float = sp.x - center.x
		var dz: float = sp.z - center.z
		if dx * dx + dz * dz <= r2:
			var n: Node3D = _ensure_hidden_package_visual(entry)
			n.visible = true
	for r_entry: Dictionary in _rampage_nodes:
		var rid: int = int(r_entry["id"])
		if GameState.rampages_completed.has(rid):
			continue
		var rp: Vector3 = r_entry["pos"]
		var rdx: float = rp.x - center.x
		var rdz: float = rp.z - center.z
		if rdx * rdx + rdz * rdz <= r2:
			var rn: Node3D = _ensure_rampage_visual(r_entry)
			rn.visible = true


func _build_hidden_packages() -> void:
	for spot: Dictionary in HIDDEN_PACKAGE_SPOTS:
		var pkg_id: int = int(spot["id"])
		var base_pos: Vector3 = spot["pos"] if GameState.use_real_vc_world else (spot["pos"] + Vector3(0.0, 0.52, 0.0))
		_package_nodes.append({"id": pkg_id, "node": null, "pos": base_pos, "collected": GameState.hidden_packages_collected.has(pkg_id)})


func _ensure_hidden_package_visual(entry: Dictionary) -> Node3D:
	var existing: Node3D = entry.get("node", null) as Node3D
	if existing != null and is_instance_valid(existing):
		return existing
	var base_pos: Vector3 = entry["pos"]
	var holder := Node3D.new()
	holder.position = base_pos
	add_child(holder)
	var totem: Node3D = WorldSpawner.build_pickup_prop_visual("package1.glb", Color(0.76, 1.0, 0.80), 1.20, -0.68, 0.46)
	holder.add_child(totem)
	AssetLibrary.apply_visibility_range(holder, 95.0)
	entry["node"] = holder
	return holder


func _check_hidden_packages() -> void:
	if GameState.player == null or not is_instance_valid(GameState.player) or GameState.cutscene_active:
		return
	var pl: PlayerController = GameState.player as PlayerController
	var actor_pos: Vector3 = pl.current_vehicle.global_position if (pl.current_vehicle != null and is_instance_valid(pl.current_vehicle)) else pl.global_position
	var can_collect_foot: bool = (pl.current_vehicle == null and not pl.is_wasted and not pl.is_busted)
	var foot_center: Vector3 = pl.global_position + Vector3(0.0, 0.85, 0.0)

	for entry: Dictionary in _package_nodes:
		if bool(entry["collected"]):
			continue
		var pkg_id: int = int(entry["id"])
		if GameState.hidden_packages_collected.has(pkg_id):
			entry["collected"] = true
			var old_n: Node3D = entry.get("node", null) as Node3D
			if old_n != null and is_instance_valid(old_n):
				old_n.visible = false
			continue
		var spos: Vector3 = entry["pos"]
		var dx_h: float = actor_pos.x - spos.x
		var dz_h: float = actor_pos.z - spos.z
		var d2_h: float = dx_h * dx_h + dz_h * dz_h
		if d2_h > 18225.0:
			continue
		var pk_node: Node3D = entry.get("node", null) as Node3D
		if pk_node == null or not is_instance_valid(pk_node):
			pk_node = _ensure_hidden_package_visual(entry)
		if not pk_node.visible:
			pk_node.visible = true
		if not can_collect_foot:
			continue
		if absf(foot_center.y - spos.y) >= PickupCatalog.COLLECT_FOOT_DY:
			continue
		var fdx: float = foot_center.x - spos.x
		var fdz: float = foot_center.z - spos.z
		if (fdx * fdx + fdz * fdz) < PickupCatalog.COLLECT_FOOT_D2:
			entry["collected"] = true
			pk_node.visible = false
			GameState.collect_hidden_package(pkg_id)
			var spawner_ref: WorldSpawner = GameState.spawner as WorldSpawner
			if spawner_ref != null and spawner_ref.has_method("_sync_package_reward_vehicles"):
				spawner_ref.call("_sync_package_reward_vehicles")


func _build_rampage_pickups() -> void:
	for spot: Dictionary in RAMPAGE_SPOTS:
		var base_pos: Vector3 = spot["pos"]
		_rampage_nodes.append({"id": int(spot["id"]), "data": spot, "node": null, "pos": base_pos})


func _ensure_rampage_visual(entry: Dictionary) -> Node3D:
	var existing: Node3D = entry.get("node", null) as Node3D
	if existing != null and is_instance_valid(existing):
		return existing
	var base_pos: Vector3 = entry["pos"]
	var holder := Node3D.new()
	holder.position = base_pos
	add_child(holder)
	var frenzy_vis: Node3D = WorldSpawner.build_pickup_prop_visual("killfrenzy.glb", Color(1.0, 0.54, 0.96), 1.25, -0.78, 0.52)
	holder.add_child(frenzy_vis)
	AssetLibrary.apply_visibility_range(holder, 110.0)
	entry["node"] = holder
	return holder


func _check_rampages() -> void:
	if active_id != "" or _side_job_type != "" or GameState.player == null or not is_instance_valid(GameState.player) or GameState.cutscene_active:
		return
	var pl: PlayerController = GameState.player as PlayerController
	var actor_pos: Vector3 = pl.current_vehicle.global_position if (pl.current_vehicle != null and is_instance_valid(pl.current_vehicle)) else pl.global_position
	var can_trigger_foot: bool = (pl.current_vehicle == null and not pl.is_wasted and not pl.is_busted)
	var foot_center: Vector3 = pl.global_position + Vector3(0.0, 0.85, 0.0)
	for entry: Dictionary in _rampage_nodes:
		var rid: int = int(entry["id"])
		if GameState.rampages_completed.has(rid):
			var done_n: Node3D = entry.get("node", null) as Node3D
			if done_n != null and is_instance_valid(done_n):
				done_n.visible = false
			continue
		var spos: Vector3 = entry["pos"]
		var dx_h: float = actor_pos.x - spos.x
		var dz_h: float = actor_pos.z - spos.z
		if (dx_h * dx_h + dz_h * dz_h) > 18225.0:
			continue
		var r_node: Node3D = entry.get("node", null) as Node3D
		if r_node == null or not is_instance_valid(r_node):
			r_node = _ensure_rampage_visual(entry)
		if not can_trigger_foot:
			continue
		if absf(foot_center.y - spos.y) >= PickupCatalog.COLLECT_FOOT_DY:
			continue
		var fdx: float = foot_center.x - spos.x
		var fdz: float = foot_center.z - spos.z
		if (fdx * fdx + fdz * fdz) < PickupCatalog.COLLECT_FOOT_D2:
			_start_rampage(entry["data"])
			return


func _start_rampage(spot: Dictionary) -> void:
	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	var pl: PlayerController = GameState.player as PlayerController
	if spawner == null or pl == null:
		return
	_active_rampage = spot.duplicate(true)
	_rampage_timer = PickupCatalog.RAMPAGE_DURATION_SEC
	_rampage_enemies.clear()
	_rampage_vehicles.clear()
	_rampage_counted_vehicles.clear()
	_rampage_saved_weapons = {
		"owned": pl.owned_weapons.duplicate(),
		"clip": pl.clip_ammo.duplicate(),
		"reserve": pl.reserve_ammo.duplicate(),
		"weapon_index": pl.weapon_index,
	}
	var wid: String = String(spot.get("weapon", "uzi"))
	var is_runover: bool = bool(spot.get("vehicle_runover", false))
	var is_driveby: bool = bool(spot.get("drive_by", false))
	var is_veh_destroy: bool = bool(spot.get("vehicle_destroy", false))
	var is_headshot_only: bool = bool(spot.get("headshot_only", false))
	var w_idx: int = -1
	if not is_runover and wid != "vehicle_runover":
		w_idx = WeaponCatalog.find_index(wid)
		if w_idx > 0:
			pl.owned_weapons[w_idx] = true
			var cmax: int = int(WeaponCatalog.WEAPONS[w_idx].get("clip_size", 0))
			if cmax > 0:
				pl.clip_ammo[w_idx] = cmax
				pl.reserve_ammo[w_idx] = 9999
			pl._equip_weapon(w_idx)
	_active_rampage["weapon_idx"] = w_idx
	var quota: int = int(spot["quota"])
	var fac: String = String(spot["faction"])
	var base_p: Vector3 = spot["pos"]
	_active_rampage["kills_done"] = 0
	if is_veh_destroy:
		var v_pool: Array[String] = ["sentinel", "admiral", "esperanto", "stallion", "rancher", "washington"]
		for vi: int in range(mini(6, quota)):
			var ang_v: float = float(vi) * (TAU / 6.0)
			var off_v := Vector3(cos(ang_v) * randf_range(18.0, 34.0), 0.0, sin(ang_v) * randf_range(18.0, 34.0))
			var vp: Vector3 = _ground_pos(base_p + off_v, 0.18)
			var rv: VehicleActor = spawner.spawn_vehicle(v_pool[vi % v_pool.size()], vp, ang_v + PI * 0.5, "TRAFFIC", Color.WHITE, "rampage_veh_target")
			if rv != null:
				_rampage_vehicles.append(rv)
	else:
		var spawn_cnt: int = clampi(quota, 8, 18)
		for i: int in range(spawn_cnt):
			var ang: float = float(i) * (TAU / maxf(1.0, float(spawn_cnt)))
			var off := Vector3(cos(ang) * randf_range(10.0, 22.0), 0.0, sin(ang) * randf_range(10.0, 22.0))
			var en_pos: Vector3 = _ground_pos(base_p + off, 0.12)
			var en: NpcActor = _spawn_gang_enemy(spawner, en_pos, fac, "rampage_target")
			_rampage_enemies.append(en)
	var mode_desc: String = "摧毁载具" if is_veh_destroy else ("狙击爆头" if is_headshot_only else ("驾车撞击" if is_runover else ("车载侧窗扫射" if is_driveby else "指定武器")))
	var target_noun: String = "辆载具" if is_veh_destroy else ("次爆头击杀" if is_headshot_only else "名帮派目标")
	GameState.active_mission_title = "RAMPAGE · %s" % String(spot["title"])
	GameState.active_mission_objective = "限时 120 秒以%s达成目标 (0/%d)" % [mode_desc, quota]
	GameState.active_mission_timer = _rampage_timer
	GameState.show_banner("RAMPAGE! 街头暴走开始", "%s · 120 秒内完成 %d %s！" % [String(spot["title"]), quota, target_noun], Color(1.0, 0.18, 0.64))
	AudioManager.play_sfx("mission_start", -3.0, 1.15)


func is_rampage_active() -> bool:
	return not _active_rampage.is_empty()


func is_rampage_weapon_locked() -> bool:
	return not _active_rampage.is_empty()


func notify_rampage_vehicle_destroyed(veh: VehicleActor, attacker: Node) -> void:
	if _active_rampage.is_empty() or not bool(_active_rampage.get("vehicle_destroy", false)):
		return
	if veh == null or not is_instance_valid(veh):
		return
	var vid: int = veh.get_instance_id()
	if _rampage_counted_vehicles.has(vid):
		return
	var valid_attacker: bool = (attacker == GameState.player)
	if not valid_attacker and attacker is VehicleActor:
		var av: VehicleActor = attacker as VehicleActor
		valid_attacker = (av.driver_player == GameState.player) or _rampage_counted_vehicles.has(av.get_instance_id())
	if not valid_attacker:
		return
	_rampage_counted_vehicles[vid] = true
	_active_rampage["kills_done"] = int(_active_rampage.get("kills_done", 0)) + 1


func _update_rampage(delta: float) -> void:
	_rampage_timer -= delta
	GameState.active_mission_timer = _rampage_timer
	var pl: PlayerController = GameState.player as PlayerController
	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	var quota: int = int(_active_rampage.get("quota", 20))
	var is_veh_destroy: bool = bool(_active_rampage.get("vehicle_destroy", false))
	var is_headshot_only: bool = bool(_active_rampage.get("headshot_only", false))
	var is_runover: bool = bool(_active_rampage.get("vehicle_runover", false))
	var is_driveby: bool = bool(_active_rampage.get("drive_by", false))
	var locked_widx: int = int(_active_rampage.get("weapon_idx", -1))
	if pl != null and is_instance_valid(pl) and locked_widx > 0 and not is_runover:
		pl.owned_weapons[locked_widx] = true
		pl.reserve_ammo[locked_widx] = 9999
		var cmax_lock: int = int(WeaponCatalog.WEAPONS[locked_widx].get("clip_size", 0))
		if cmax_lock > 0 and pl.clip_ammo[locked_widx] <= 0:
			pl.clip_ammo[locked_widx] = cmax_lock
		if (pl.current_vehicle == null or is_driveby) and pl.weapon_index != locked_widx:
			pl._equip_weapon(locked_widx)
	var kills_done: int = int(_active_rampage.get("kills_done", 0))
	if is_veh_destroy:
		var alive_v: int = 0
		for iv: int in range(_rampage_vehicles.size() - 1, -1, -1):
			var rv_chk: VehicleActor = _rampage_vehicles[iv]
			if rv_chk == null or not is_instance_valid(rv_chk) or rv_chk.is_destroyed:
				_rampage_vehicles.remove_at(iv)
			elif pl != null and rv_chk.global_position.distance_to(pl.global_position) > 135.0:
				rv_chk.queue_free()
				_rampage_vehicles.remove_at(iv)
			else:
				alive_v += 1
		var rem_v: int = maxi(0, quota - kills_done)
		if rem_v > alive_v and spawner != null and pl != null and alive_v < 6:
			var v_pool_r: Array[String] = ["sentinel", "admiral", "esperanto", "stallion", "rancher", "washington"]
			var ang_vr: float = randf() * TAU
			var off_vr := Vector3(cos(ang_vr) * randf_range(20.0, 38.0), 0.0, sin(ang_vr) * randf_range(20.0, 38.0))
			var vp_r: Vector3 = _ground_pos(pl.global_position + off_vr, 0.18)
			var rv_new: VehicleActor = spawner.spawn_vehicle(v_pool_r[randi() % v_pool_r.size()], vp_r, ang_vr + PI * 0.5, "TRAFFIC", Color.WHITE, "rampage_veh_target")
			if rv_new != null:
				_rampage_vehicles.append(rv_new)
		GameState.active_mission_objective = "暴走挑战进度：已摧毁载具 %d / %d" % [mini(kills_done, quota), quota]
	else:
		var alive: int = 0
		for idx_e: int in range(_rampage_enemies.size() - 1, -1, -1):
			var raw_e: Variant = _rampage_enemies[idx_e]
			if raw_e == null or not is_instance_valid(raw_e):
				_rampage_enemies.remove_at(idx_e)
				continue
			var en: NpcActor = raw_e as NpcActor
			if en == null or en.is_dead:
				var valid_kill: bool = (en != null and en.was_killed_by_player)
				if valid_kill and is_headshot_only:
					valid_kill = en.was_killed_by_headshot
				elif valid_kill and is_runover:
					valid_kill = en.was_killed_by_vehicle
				elif valid_kill and is_driveby:
					valid_kill = en.was_killed_by_driveby
				if valid_kill:
					kills_done += 1
				_rampage_enemies.remove_at(idx_e)
			else:
				alive += 1
		_active_rampage["kills_done"] = kills_done
		var remaining_needed: int = maxi(0, quota - kills_done)
		if remaining_needed > alive and spawner != null and pl != null and alive < 12:
			var fac_r: String = String(_active_rampage.get("faction", "sharks"))
			var ang_r: float = randf() * TAU
			var off_r := Vector3(cos(ang_r) * randf_range(14.0, 26.0), 0.0, sin(ang_r) * randf_range(14.0, 26.0))
			var en_pos_r: Vector3 = _ground_pos(pl.global_position + off_r, 0.12)
			var en_new: NpcActor = _spawn_gang_enemy(spawner, en_pos_r, fac_r, "rampage_target")
			if en_new != null:
				_rampage_enemies.append(en_new)
		var prog_verb: String = "爆头击杀" if is_headshot_only else "已消灭"
		GameState.active_mission_objective = "暴走挑战进度：%s %d / %d" % [prog_verb, mini(kills_done, quota), quota]
	if kills_done >= quota:
		var rid: int = int(_active_rampage["id"])
		if not GameState.rampages_completed.has(rid):
			GameState.rampages_completed.append(rid)
		var done_cnt: int = GameState.rampages_completed.size()
		var reward: int = 1000 if done_cnt >= GameState.RAMPAGES_TOTAL else int(_active_rampage.get("reward", done_cnt * 50))
		GameState.clear_wanted(false)
		GameState.add_cash(reward, "暴走挑战通关奖金")
		AudioManager.play_sfx("mission_pass", -2.5, 1.1)
		GameState.show_banner("RAMPAGE PASSED!", "暴走挑战达成！奖金 +$%d（进度 %d/%d）" % [reward, done_cnt, GameState.RAMPAGES_TOTAL], Color(1.0, 0.34, 0.84))
		_clear_rampage()
	elif _rampage_timer <= 0.0 or (pl != null and (pl.is_wasted or pl.is_busted)):
		GameState.show_banner("RAMPAGE FAILED", "暴走挑战失败，骷髅图标已在原位重新刷新。", Color(1.0, 0.32, 0.32))
		_clear_rampage()


func _clear_rampage() -> void:
	for raw_e: Variant in _rampage_enemies:
		if raw_e != null and is_instance_valid(raw_e):
			(raw_e as Node).queue_free()
	_rampage_enemies.clear()
	for rv_c: VehicleActor in _rampage_vehicles:
		if rv_c != null and is_instance_valid(rv_c) and not rv_c.is_destroyed and rv_c.driver_player == null:
			rv_c.queue_free()
	_rampage_vehicles.clear()
	_rampage_counted_vehicles.clear()
	var pl: PlayerController = GameState.player as PlayerController
	if pl != null and is_instance_valid(pl) and not _rampage_saved_weapons.is_empty() and not pl.is_wasted and not pl.is_busted:
		var sv_owned: Array = _rampage_saved_weapons.get("owned", []) as Array
		var sv_clip: Array = _rampage_saved_weapons.get("clip", []) as Array
		var sv_res: Array = _rampage_saved_weapons.get("reserve", []) as Array
		if sv_owned.size() == pl.owned_weapons.size():
			for wi: int in range(pl.owned_weapons.size()):
				pl.owned_weapons[wi] = bool(sv_owned[wi])
				pl.clip_ammo[wi] = int(sv_clip[wi])
				pl.reserve_ammo[wi] = int(sv_res[wi])
			pl._equip_weapon(clampi(int(_rampage_saved_weapons.get("weapon_index", 0)), 0, pl.owned_weapons.size() - 1))
	_rampage_saved_weapons.clear()
	_active_rampage.clear()
	_rampage_timer = 0.0
	if active_id == "":
		GameState.active_mission_title = ""
		GameState.active_mission_objective = ""
		GameState.active_mission_timer = -1.0


func _build_objective_beacon() -> void:
	_objective_beacon = Node3D.new()
	_objective_beacon.visible = false
	add_child(_objective_beacon)

	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 2.15
	torus.outer_radius = 2.55
	ring.mesh = torus
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.28, 0.78)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.28, 0.78)
	mat.emission_energy_multiplier = 3.2
	ring.material_override = mat
	ring.position = Vector3(0.0, 0.10, 0.0)
	_objective_beacon.add_child(ring)

	var pillar := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 2.05
	cm.bottom_radius = 2.10
	cm.height = 1.85
	cm.cap_top = false
	cm.cap_bottom = false
	pillar.mesh = cm
	pillar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pillar.material_override = VCAssetLoader.create_soft_corona_material(Color(1.0, 0.30, 0.80, 0.54), 0.925)
	pillar.position = Vector3(0.0, 0.94, 0.0)
	_objective_beacon.add_child(pillar)


func _animate_coronas(delta: float) -> void:
	var allow_coronas: bool = (active_id == "" and GameState.intro_stage >= 4 and not GameState.cutscene_active)
	var t_bob: float = Time.get_ticks_msec() * 0.0034
	var seen_spots: Dictionary = {}
	var p_ref: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else GameState.NEW_GAME_SPAWN_POS
	for entry: Dictionary in _corona_nodes:
		var m: Dictionary = entry["data"]
		var mid: String = String(m.get("id", ""))
		var holder: Node3D = entry["node"] as Node3D
		var req_int_a: String = String(m.get("interior", ""))
		if not allow_coronas or not is_mission_corona_visible(mid) or VEHICLE_ENTRY_CHALLENGES.has(mid) or (req_int_a != "" and GameState.active_interior_id != req_int_a) or (req_int_a == "" and GameState.active_interior_id == "int_range"):
			holder.visible = false
			continue
		var spos: Vector3 = m["start_pos"]
		var key: String = "%s_%d_%d" % [String(m.get("letter", "L")), int(roundf(spos.x * 0.5)), int(roundf(spos.z * 0.5))]
		if seen_spots.has(key):
			holder.visible = false
			continue
		seen_spots[key] = true
		if not bool(entry.get("ground_snapped", false)) and p_ref.distance_to(spos) < 125.0:
			if mid in SUNSHINE_RACE_IDS or req_int_a != "":
				entry["ground_snapped"] = true
			else:
				var snapped: Vector3 = _ground_pos(spos, 0.04)
				if absf(snapped.y - spos.y) < 2.6:
					holder.position = snapped
					entry["ground_snapped"] = true
		holder.visible = true
		holder.rotation.y += delta * 1.1
	for p_entry: Dictionary in _property_nodes:
		var sale_n: Node3D = p_entry["node"] as Node3D
		if sale_n != null and sale_n.visible:
			var sp_p: Vector3 = p_entry["pos"]
			var pdx: float = p_ref.x - sp_p.x
			var pdz: float = p_ref.z - sp_p.z
			if (pdx * pdx + pdz * pdz) <= 12100.0:
				var icon: Node3D = p_entry["icon"]
				icon.rotation.y += delta * PI
				icon.position.y = sin(t_bob + float(p_entry["id"].hash() % 17)) * 0.075
		var rev_n: Node3D = p_entry.get("rev_node", null) as Node3D
		if rev_n != null and rev_n.visible:
			var rp_p: Vector3 = p_entry["rev_pos"]
			var rdx_a: float = p_ref.x - rp_p.x
			var rdz_a: float = p_ref.z - rp_p.z
			if (rdx_a * rdx_a + rdz_a * rdz_a) <= 12100.0:
				var r_icon: Node3D = p_entry["rev_icon"]
				r_icon.rotation.y += delta * PI
				r_icon.position.y = sin(t_bob * 1.1 + float(p_entry["id"].hash() % 13)) * 0.075
	for pkg_entry: Dictionary in _package_nodes:
		if not bool(pkg_entry["collected"]):
			var pk_n: Node3D = pkg_entry.get("node", null) as Node3D
			if pk_n != null and is_instance_valid(pk_n) and pk_n.visible:
				var base_pk: Vector3 = pkg_entry["pos"]
				var kdx: float = p_ref.x - base_pk.x
				var kdz: float = p_ref.z - base_pk.z
				if (kdx * kdx + kdz * kdz) <= 9025.0:
					pk_n.rotation.y += delta * PI
					pk_n.position.y = base_pk.y + sin(t_bob * 1.15 + float(int(pkg_entry["id"])) * 0.7) * 0.07
	for r_entry: Dictionary in _rampage_nodes:
		var rn: Node3D = r_entry.get("node", null) as Node3D
		if rn == null or not is_instance_valid(rn):
			continue
		var r_id: int = int(r_entry["id"])
		var done_r: bool = GameState.rampages_completed.has(r_id)
		rn.visible = (not done_r) and active_id == "" and _active_rampage.is_empty() and not GameState.cutscene_active
		if rn.visible:
			var r_base: Vector3 = r_entry["pos"]
			var rdx_m: float = p_ref.x - r_base.x
			var rdz_m: float = p_ref.z - r_base.z
			if (rdx_m * rdx_m + rdz_m * rdz_m) <= 9025.0:
				rn.rotation.y += delta * PI
				rn.position.y = r_base.y + sin(t_bob * 1.3 + float(r_id)) * 0.08
	if _objective_beacon != null and _objective_beacon.visible:
		_objective_beacon.rotation.y += delta * 2.0
	if _briefcase_node != null and is_instance_valid(_briefcase_node):
		_briefcase_node.rotation.y += delta * PI


func get_nearby_corona_hint(p_pos: Vector3) -> String:
	if active_id != "" or _side_job_type != "" or GameState.intro_stage < 4 or GameState.cutscene_active:
		return ""
	for entry: Dictionary in _corona_nodes:
		var m: Dictionary = entry["data"]
		var mid: String = String(m.get("id", ""))
		if not is_mission_corona_visible(mid) or VEHICLE_ENTRY_CHALLENGES.has(mid):
			continue
		var req_int_h: String = String(m.get("interior", ""))
		if req_int_h != "" and GameState.active_interior_id != req_int_h:
			continue
		var holder: Node3D = entry["node"] as Node3D
		var spos: Vector3 = holder.position if holder != null else (m["start_pos"] as Vector3)
		var d: float = Vector2(p_pos.x - spos.x, p_pos.z - spos.z).length()
		if d < 10.5 and absf(p_pos.y - spos.y) < 4.5:
			var gate_hint: String = get_mission_corona_gate_message(mid)
			if gate_hint != "":
				return gate_hint
			return "走进光圈开启任务【%s】· 联络人：%s · 报酬 $%d" % [String(m["title"]), String(m["contact"]), int(m["reward"])]
	return ""


func get_side_job_hud_hint() -> String:
	if _side_job_type == "":
		return ""
	if _side_job_return_timer > 0.0:
		var v_label: String = "考夫曼出租车" if _side_job_type == "taxi" else "执勤特种车辆"
		return "⚠ 请在 %d 秒内返回你的%s以继续副业执勤！" % [ceili(_side_job_return_timer), v_label]
	if _side_job_brake_hint != "":
		return _side_job_brake_hint
	return ""


func _check_corona_triggers() -> void:
	if GameState.intro_stage < 4 or GameState.player == null or not is_instance_valid(GameState.player) or GameState.is_ui_blocking_input():
		return
	var pl_c: PlayerController = GameState.player as PlayerController
	if pl_c != null and pl_c.current_vehicle != null and is_instance_valid(pl_c.current_vehicle):
		if absf(pl_c.current_vehicle.current_speed) > 12.5:
			return
	var p_pos: Vector3 = GameState.player.global_position
	_challenge_poll_accum += get_process_delta_time()
	if (pl_c != null and pl_c.current_vehicle != null) or _challenge_poll_accum >= 0.25:
		_challenge_poll_accum = 0.0
		if _sync_parked_challenge_vehicles(p_pos, pl_c):
			return
	if not _sunshine_rearm_away:
		if Vector2(p_pos.x - (-967.71), p_pos.z - 827.30).length() > 4.6:
			_sunshine_rearm_away = true
	_corona_gate_msg_cd = maxf(0.0, _corona_gate_msg_cd - get_process_delta_time())
	for entry: Dictionary in _corona_nodes:
		var m: Dictionary = entry["data"]
		var mid: String = String(m.get("id", ""))
		if not is_mission_corona_visible(mid) or VEHICLE_ENTRY_CHALLENGES.has(mid):
			continue
		var req_int_t: String = String(m.get("interior", ""))
		if req_int_t != "" and GameState.active_interior_id != req_int_t:
			continue
		var holder: Node3D = entry["node"] as Node3D
		var spos: Vector3 = holder.position if holder != null else (m["start_pos"] as Vector3)
		var is_kaufman_mission: bool = (mid in ["v_i_p", "friendly_rivalry", "cabmaggedon"])
		var trig_rad: float = 4.2 if is_kaufman_mission else 3.2
		if Vector2(p_pos.x - spos.x, p_pos.z - spos.z).length() < trig_rad and absf(p_pos.y - spos.y) < 3.5:
			var gate_msg: String = get_mission_corona_gate_message(mid)
			if gate_msg != "":
				if _corona_gate_msg_cd <= 0.0:
					_corona_gate_msg_cd = 2.6
					GameState.show_help_message(gate_msg, 3.0)
					GameState.show_subtitle(gate_msg, 3.0)
				return
			if is_kaufman_mission:
				if pl_c == null or pl_c.current_vehicle == null or not is_instance_valid(pl_c.current_vehicle) or pl_c.current_vehicle.vehicle_type != "kaufman_cab":
					GameState.show_help_message("请驾驶考夫曼出租车驶入调度光圈接取车行任务。", 2.8)
					continue
			if mid in SUNSHINE_RACE_IDS:
				if _sunshine_rearm_away:
					_open_sunshine_race_selector()
					AudioManager.play_sfx("ui_select")
				return
			start_mission(mid)
			return


func _sync_parked_challenge_vehicles(p_pos: Vector3, pl_c: PlayerController) -> bool:
	if pl_c != null and _challenge_ignore_vehicle != null:
		if not is_instance_valid(_challenge_ignore_vehicle) or pl_c.current_vehicle != _challenge_ignore_vehicle:
			_challenge_ignore_vehicle = null
	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	if spawner == null:
		return false
	for mid_v: Variant in VEHICLE_ENTRY_CHALLENGES.keys():
		var mid: String = String(mid_v)
		var spec: Dictionary = VEHICLE_ENTRY_CHALLENGES[mid]
		var vpos: Vector3 = spec["pos"] as Vector3
		var dist_xz: float = Vector2(p_pos.x - vpos.x, p_pos.z - vpos.z).length()
		if mid == "checkpoint_charlie":
			if not is_mission_unlocked(mid):
				continue
			if pl_c != null and pl_c.current_vehicle != null and is_instance_valid(pl_c.current_vehicle) and pl_c.current_vehicle != _challenge_ignore_vehicle:
				var pv: VehicleActor = pl_c.current_vehicle
				if pv.vehicle_type in ["squalo", "jetmax"] and (pv.global_position.distance_to(vpos) < 18.0 or pv.global_position.distance_to(spec.get("alt_pos", vpos) as Vector3) < 18.0):
					_challenge_ignore_vehicle = pv
					start_mission(mid)
					return true
			continue
		var existing: VehicleActor = _parked_challenge_vehicles.get(mid, null) as VehicleActor
		if not is_mission_unlocked(mid) or dist_xz > 145.0:
			if existing != null and is_instance_valid(existing) and (pl_c == null or pl_c.current_vehicle != existing):
				existing.queue_free()
			_parked_challenge_vehicles.erase(mid)
			continue
		if (existing == null or not is_instance_valid(existing) or existing.is_destroyed) and dist_xz < 95.0:
			var vtype: String = String(spec["veh"])
			var spawn_p: Vector3 = vpos if vtype == "squalo" else _ground_pos(vpos, 0.22)
			var spawned: VehicleActor = spawner.spawn_vehicle(vtype, spawn_p, float(spec.get("yaw", 0.0)), "PARKED", spec["color"] as Color, "challenge_trigger_" + mid)
			if spawned != null:
				spawned.has_ai_driver = false
				spawned._sync_ai_driver_visual()
				_parked_challenge_vehicles[mid] = spawned
				existing = spawned
		if existing != null and is_instance_valid(existing) and pl_c != null and pl_c.current_vehicle == existing and existing != _challenge_ignore_vehicle:
			_challenge_ignore_vehicle = existing
			_parked_challenge_vehicles.erase(mid)
			start_mission(mid)
			return true
	return false


func _spawn_gang_enemy(spawner: WorldSpawner, pos: Vector3, preset: String, tag: String) -> NpcActor:
	var gpos: Vector3 = _ground_pos(pos, 0.10)
	var en: NpcActor = spawner.spawn_npc("gang", gpos, tag)
	if en != null and en.visuals != null:
		en.visuals.setup_style(preset, randi() % 999)
	return en


func _spawn_enemies_ring(spawner: WorldSpawner, center: Vector3, offsets: Array[Vector3], preset: String, tag: String, boss_hp: float = 0.0) -> void:
	var vcw: ViceCityWorld = _get_vc_world()
	if vcw != null:
		vcw.force_load_around(center, 220.0)
	_target_enemies.clear()
	for i: int in range(offsets.size()):
		var en: NpcActor = _spawn_gang_enemy(spawner, center + offsets[i], preset, tag)
		if en != null:
			if boss_hp > 0.0 and i == offsets.size() - 1:
				en.max_hp = boss_hp
				en.hp = boss_hp
				en._play_voice("taunt")
			_target_enemies.append(en)
			_mission_entities.append(en)


func start_mission(mission_id: String, skip_cutscene: bool = false) -> void:
	_end_active_phone_call(false)
	if mission_id != "" and _side_job_type != "":
		stop_vehicle_side_job(false)
	abort_mission(false)
	var chosen: Dictionary = {}
	for m: Dictionary in MISSION_CATALOG:
		if String(m["id"]) == mission_id:
			chosen = m
			break
	if chosen.is_empty():
		return
	var entry_fee: int = int(chosen.get("entry_fee", 0))
	if entry_fee > 0 and not skip_cutscene:
		if GameState.cash < entry_fee:
			AudioManager.play_sfx("ui_error")
			GameState.show_help_message("现金不足！参加【%s】需要缴纳报名费 $%d。" % [String(chosen["title"]).split(" (")[0], entry_fee], 4.5)
			return
	if not skip_cutscene and GameState._cli_self_test_path == "" and MISSION_CUTSCENE_SCENES.has(mission_id):
		_cutscene_queued_scenes.clear()
		_cutscene_roll_credits_after = false
		var sc_intro: String = String(MISSION_CUTSCENE_SCENES[mission_id])
		if MISSION_INTRO_CHAINS.has(mission_id):
			var chain_arr: Array = MISSION_INTRO_CHAINS[mission_id] as Array
			if chain_arr.size() > 0:
				sc_intro = String(chain_arr[0])
				for ci: int in range(1, chain_arr.size()):
					_cutscene_queued_scenes.append(String(chain_arr[ci]))
		if start_standalone_cutscene(sc_intro, String(chosen["title"]).split(" (")[0], mission_id):
			return
	if entry_fee > 0:
		if not GameState.spend_cash(entry_fee):
			AudioManager.play_sfx("ui_error")
			GameState.show_help_message("现金不足！参加【%s】需要缴纳报名费 $%d。" % [String(chosen["title"]).split(" (")[0], entry_fee], 4.5)
			return

	active_id = mission_id
	GameState.mission_attempts += 1
	stage = 1
	_prev_voice_stage = 1
	mission_timer = -1.0
	_publicity_bomb_meter = 0.0
	_publicity_defuse_progress = 0.0
	_secondary_vehicles.clear()
	GameState.active_mission_id = active_id
	GameState.active_mission_title = String(chosen["title"])
	AudioManager.play_sfx("mission_start", -3.2, 1.0)
	var voice_key: String = String(MISSION_VOICE_STREAMS.get(active_id, ""))
	if voice_key != "" and (not MISSION_CUTSCENE_SCENES.has(active_id) or GameState._cli_self_test_path != ""):
		AudioManager.play_story_stream(voice_key)
	AudioManager.play_mission_stage_dialogue(active_id, "start")
	GameState.show_mission_title(String(chosen["title"]).split(" (")[0])
	refresh_corona_visibility()

	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	if spawner == null:
		return

	_clear_retry_taxi()
	var col: Color = chosen["color"]
	if BespokeMissionDirectorScript.handles_mission(active_id):
		_ensure_bespoke_director().call("start_bespoke", active_id, chosen, spawner, col)
		GameState.mission_state_changed.emit()
		return

	_escort_ally_npc = null
	if active_id == "the_party":
		var rafael_pos := Vector3(97.50, 4.40, 1133.60)
		_set_objective("前往海洋海滩的拉斐尔服装店换上晚宴西装", rafael_pos, col, true)
		AudioManager.play_mission_stage_dialogue("the_party", 1, "肯：先去拉斐尔服装店换套体面的行头，再去二号码头见科尔特斯上校。")
	elif active_id == "back_alley_brawl":
		var malibu_pos := Vector3(491.00, 4.40, 77.70)
		_set_objective("前往罪恶角的马里布俱乐部找线人肯特·保罗打听消息", malibu_pos, col, true)
		AudioManager.play_mission_stage_dialogue("back_alley_brawl", 1, "肯：去马里布俱乐部找肯特·保罗，城里所有黑道风声都逃不过他的耳朵。")
	elif active_id == "the_fastest_boat":
		var boatyard_pos := Vector3(-643.20, 5.20, 1495.30)
		var b_offs: Array[Vector3] = [Vector3(-6.0, 0.0, -5.0), Vector3(6.0, 0.0, -5.0), Vector3(-5.0, 0.0, 6.0), Vector3(5.0, 0.0, 6.0)]
		_spawn_enemies_ring(spawner, boatyard_pos, b_offs, "cuban", "boatyard_guard")
		_target_vehicle = spawner.spawn_vehicle("squalo", Vector3(-636.00, 3.85, 1492.00), 0.0, "PARKED", Color(0.96, 0.96, 0.98), "diaz_squalo")
		if _target_vehicle != null:
			_target_vehicle.set_physics_process(false)
			_mission_entities.append(_target_vehicle)
		var hoist_switch := Vector3(-643.20, 5.20, 1488.60)
		_set_objective("杀入罪恶港造船厂船坞，扳动绞盘开关将悬吊快艇放入水面", hoist_switch, col, true)
		AudioManager.play_mission_stage_dialogue("the_fastest_boat", 1, "迪亚兹：罪恶港船坞吊架上正悬着全城最快的双涡轮快艇，去扳下开关把它给我开回豪宅码头！")
	elif active_id == "publicity_tour":
		var limo_pos := Vector3(-860.0, 5.0, -1155.0)
		_target_vehicle = spawner.spawn_vehicle("love_fist", _ground_pos(limo_pos, 0.18), PI, "PARKED", Color(0.18, 0.10, 0.24), "love_fist_bomb_limo")
		if _target_vehicle != null:
			_mission_entities.append(_target_vehicle)
			var band_styles: Array[String] = ["jezz", "dick", "percy"]
			for bi_lf: int in range(band_styles.size()):
				var band_m: NpcActor = spawner.spawn_npc("civ", _ground_pos(limo_pos + Vector3(1.5 + float(bi_lf), 0.0, 0.0), 0.1), "love_fist_member_%d" % bi_lf)
				if band_m != null:
					if band_m.visuals != null:
						band_m.visuals.setup_style(band_styles[bi_lf], 60 + bi_lf)
					band_m.force_board_vehicle_immediately(_target_vehicle, bi_lf)
					_mission_entities.append(band_m)
		_set_objective("登上摇滚乐队加长礼车护送乐队成员前往演唱会场", limo_pos, col, true)
		AudioManager.play_mission_stage_dialogue("publicity_tour", 1, "杰兹：汤米老兄，快开车送我们去会场，今晚全场爆满！")
	elif active_id == "waste_the_wife":
		var comet_p := Vector3(452.00, 4.50, -768.00)
		_target_vehicle = spawner.spawn_vehicle("comet", _ground_pos(comet_p, 0.16), 0.0, "TRAFFIC", Color(0.92, 0.18, 0.26), "mrs_dawson_comet")
		if _target_vehicle != null:
			_target_vehicle.max_hp = 850.0
			_target_vehicle.hp = 850.0
			_mission_entities.append(_target_vehicle)
		_set_objective("赶往罪恶角珠宝行外守候，驾车猛烈撞击目标跑车直至起火报废（禁止开枪射击）", comet_p, col, false)
		AudioManager.play_mission_stage_dialogue("waste_the_wife", 1, "神秘雇主：记住，这必须看起来像一场纯粹的交通事故，绝不能留下弹孔！")
	elif active_id == "martha_s_mug_shot":
		if GameState.player != null and GameState.player.has_method("give_weapon"):
			GameState.player.call("give_weapon", "camera", true)
		var studio_heli: VehicleActor = spawner.spawn_vehicle("sparrow", _ground_pos(Vector3(-42.5, 4.2, -972.0), 0.18), PI, "PARKED", Color(0.94, 0.96, 0.98), "mugshot_sparrow")
		if studio_heli != null:
			_mission_entities.append(studio_heli)
		_secondary_vehicles.clear()
		var candy_limo: VehicleActor = spawner.spawn_vehicle("stretch", _ground_pos(Vector3(-12.0, 4.3, -942.0), 0.16), deg_to_rad(270.0), "PARKED", Color(0.96, 0.96, 0.98), "candy_stretch_limo")
		if candy_limo != null:
			candy_limo.has_ai_driver = true
			candy_limo._sync_ai_driver_visual()
			var candy_pax: NpcActor = spawner.spawn_npc("candy", _ground_pos(Vector3(-10.8, 4.3, -942.0), 0.1), "limo_candy_pax")
			if candy_pax != null:
				candy_pax.force_board_vehicle_immediately(candy_limo, 1)
				_mission_entities.append(candy_pax)
			_secondary_vehicles.append(candy_limo)
			_mission_entities.append(candy_limo)
		_publicity_bomb_meter = 0.0
		_publicity_defuse_progress = 0.0
		_set_objective("驾驶制片厂麻雀直升机或汽车，保持距离秘密跟踪坎蒂的加长礼宾车前往罪恶角海滨酒店", Vector3(-12.0, 4.3, -942.0), col, false)
		AudioManager.play_mission_stage_dialogue("martha_s_mug_shot", 1, "史蒂夫：坎蒂正乘加长礼宾车离开虾岛去见施拉布议员，开院里的麻雀直升机跟上她，别惊动他们！")

	GameState.mission_state_changed.emit()


func _update_active_mission(delta: float) -> void:
	if GameState.player == null or not is_instance_valid(GameState.player):
		return
	var pl: PlayerController = GameState.player as PlayerController
	if pl.is_wasted or pl.is_busted:
		record_failed_mission_for_retry_taxi()
		_fail_mission("汤米失去行动能力，任务失败")
		return

	if mission_timer > 0.0:
		mission_timer -= delta
		GameState.active_mission_timer = mission_timer
		if mission_timer <= 0.0:
			_fail_mission("超出任务时限")
			return
	else:
		GameState.active_mission_timer = -1.0

	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	if BespokeMissionDirectorScript.handles_mission(active_id):
		_ensure_bespoke_director().call("update_bespoke", delta, pl, spawner)
		return

	match active_id:
		"the_party":
			if stage >= 3 and (_escort_ally_npc == null or not is_instance_valid(_escort_ally_npc) or _escort_ally_npc.is_dead):
				_fail_mission("梅赛德斯遇险受伤，护送失败")
				return
			if stage == 1:
				var raf_p := Vector3(97.50, 4.40, 1133.60)
				if Vector2(pl.global_position.x - raf_p.x, pl.global_position.z - raf_p.z).length() < 5.5:
					stage = 2
					if pl.has_method("set_outfit_by_index"):
						pl.call("set_outfit_by_index", 1)
					AudioManager.play_sfx("pickup", -3.8, 1.05)
					var pier_p := Vector3(-246.60, 1.30, 1360.50)
					_set_objective("已换上晚宴西装！前往二号码头登上科尔特斯上校的私人游艇", pier_p, Color(1.0, 0.36, 0.78), true)
					AudioManager.play_mission_stage_dialogue("the_party", 2, "拉斐尔：这身剪裁堪称艺术品，先生！祝您晚宴愉快。")
			elif stage == 2:
				var pier_p2 := Vector3(-246.60, 1.30, 1360.50)
				if Vector2(pl.global_position.x - pier_p2.x, pl.global_position.z - pier_p2.z).length() < 9.5:
					stage = 3
					if spawner != null:
						var merc_car: VehicleActor = spawner.spawn_vehicle("cheetah", _ground_pos(Vector3(-240.0, 4.1, 1344.0), 0.14), 0.0, "PARKED", Color(0.95, 0.22, 0.42), "mercedes_car")
						if merc_car != null:
							_mission_entities.append(merc_car)
						_escort_ally_npc = spawner.spawn_npc("mercedes", _ground_pos(Vector3(-242.5, 4.1, 1346.5), 0.10), "party_mercedes")
						if _escort_ally_npc != null:
							_escort_ally_npc.ai_state = "clerk_idle"
							_mission_entities.append(_escort_ally_npc)
					var pole_p := Vector3(97.20, 4.58, 1469.73)
					_set_objective("让梅赛德斯登上座驾，护送她前往海洋海滩的极点俱乐部", Vector3(-241.5, 4.1, 1345.0), Color(1.0, 0.36, 0.78), true)
					if GameState._cli_self_test_path == "":
						start_standalone_cutscene("law_1b", "")
					else:
						AudioManager.play_mission_stage_dialogue("the_party", 3, "梅赛德斯：维尔切蒂先生，送我去海洋海滩的极点俱乐部吧。")
			elif stage == 3:
				if _escort_ally_npc != null and is_instance_valid(_escort_ally_npc):
					if pl.current_vehicle != null and not _escort_ally_npc.in_vehicle and _escort_ally_npc._boarding_vehicle == null:
						if pl.global_position.distance_to(_escort_ally_npc.global_position) < 14.0:
							_escort_ally_npc.board_vehicle_as_passenger(pl.current_vehicle, 0)
							_set_objective("梅赛德斯已上车！驾车前往海洋海滩的极点俱乐部", Vector3(97.20, 4.58, 1469.73), Color(1.0, 0.36, 0.78), true)
							AudioManager.play_mission_stage_dialogue("the_party", 3, "梅赛德斯：维尔切蒂先生，我喜欢你的驾驶风格。")
				var pole_p2 := Vector3(97.20, 4.58, 1469.73)
				if Vector2(pl.global_position.x - pole_p2.x, pl.global_position.z - pole_p2.z).length() < 8.0 and (_escort_ally_npc == null or _escort_ally_npc.in_vehicle or _escort_ally_npc.global_position.distance_to(pole_p2) < 14.0):
					if _escort_ally_npc != null and is_instance_valid(_escort_ally_npc) and _escort_ally_npc.in_vehicle:
						_escort_ally_npc.exit_passenger_vehicle()
					_complete_mission(100)

		"back_alley_brawl":
			if stage >= 4:
				if _escort_ally_npc != null and is_instance_valid(_escort_ally_npc) and _escort_ally_npc.is_dead:
					_fail_mission("兰斯·万斯在街头火并中阵亡")
					return
				if _target_vehicle != null and is_instance_valid(_target_vehicle) and _target_vehicle.is_destroyed:
					_fail_mission("兰斯的白色地狱火超跑已被摧毁")
					return
			if stage == 1:
				var mal_p := Vector3(491.00, 4.40, 77.70)
				if Vector2(pl.global_position.x - mal_p.x, pl.global_position.z - mal_p.z).length() < 7.0:
					stage = 2
					var leo_pos := Vector3(376.60, 3.00, 631.90)
					if spawner != null:
						_spawn_enemies_ring(spawner, leo_pos, [Vector3(0.0, 0.0, 0.0)], "chef", "chef_leo", 125.0)
					_set_objective("前往华盛顿海滩餐馆后巷找厨师里奥·蒂尔算账", leo_pos, Color(1.0, 0.36, 0.78), false)
					if GameState._cli_self_test_path == "":
						start_standalone_cutscene("law_2b", "")
					else:
						AudioManager.play_mission_stage_dialogue("back_alley_brawl", 2, "肯特·保罗：去海洋大道后面的小巷找大厨里奥，那家伙手头消息灵通得很！")
			elif stage == 2:
				if _count_alive_targets() == 0:
					stage = 3
					var leo_drop := _ground_pos(Vector3(376.60, 3.16, 631.90), 0.12)
					_spawn_cellphone_pickup(leo_drop)
					_set_objective("拾取里奥掉落的大哥大移动电话", leo_drop, Color(0.36, 0.92, 1.0), false)
			elif stage == 3:
				if _briefcase_node != null and is_instance_valid(_briefcase_node) and pl.global_position.distance_to(_briefcase_node.global_position) < 3.6:
					_briefcase_node.queue_free()
					_briefcase_node = null
					GameState.cell_phone_unlocked = true
					if pl.has_method("give_weapon"):
						pl.call("give_weapon", "pistol", true)
					if spawner != null:
						if spawner.has_method("spawn_dropped_weapon_pickup"):
							spawner.call("spawn_dropped_weapon_pickup", "pistol", 34, _ground_pos(Vector3(431.8, 3.65, 577.2), 0.12))
						_target_vehicle = spawner.spawn_vehicle("infernus", _ground_pos(Vector3(431.30, 3.95, 655.40), 0.14), 0.0, "PARKED", Color(0.96, 0.96, 0.98), "lance_infernus")
						if _target_vehicle != null:
							_mission_entities.append(_target_vehicle)
						_escort_ally_npc = spawner.spawn_npc("lance", _ground_pos(Vector3(433.10, 3.65, 575.80), 0.10), "alley_lance")
						if _escort_ally_npc != null:
							if _escort_ally_npc.visuals != null:
								_escort_ally_npc.visuals.set_loadout_visuals("pistol", "", "")
							_escort_ally_npc.ai_state = "clerk_idle"
							_mission_entities.append(_escort_ally_npc)
						var chef_pts: Array[Vector3] = [
							Vector3(439.2, 3.65, 567.9),
							Vector3(438.2, 3.65, 567.8),
							Vector3(437.2, 3.65, 567.4),
						]
						for cp_pos: Vector3 in chef_pts:
							var ch: NpcActor = spawner.spawn_npc("chef", _ground_pos(cp_pos, 0.10), "angry_chef")
							if ch != null:
								ch.max_hp = 100.0
								ch.hp = 100.0
								if ch.visuals != null:
									ch.visuals.set_visible_weapon("cleaver")
								ch._carried_weapons.clear()
								ch._carried_weapons["cleaver"] = 1
								ch.ai_state = "brawl"
								ch._combat_enemy = pl
								_mission_entities.append(ch)
								_target_enemies.append(ch)
					pl.teleport_to_world_pos(_ground_pos(Vector3(433.10, 3.65, 578.80), 0.10), PI)
					if GameState._cli_self_test_path == "":
						start_standalone_cutscene("law_2c", "")
					else:
						AudioManager.play_mission_stage_dialogue("back_alley_brawl", 4, "兰斯：拿着这把枪，冲上我的白色地狱火跑车甩开他们！")
					stage = 4
					var ammu_p := Vector3(-56.50, 4.30, 1481.00)
					_set_objective("冲出后巷登上兰斯的白色地狱火超跑，前往海洋海滩武装国度熟悉军火补给", _target_vehicle.global_position if _target_vehicle != null else ammu_p, Color(1.0, 0.36, 0.78), true)
					GameState.show_help_message("已获得移动电话与 9mm 手枪！今后可接听各路大佬来电。", 6.5)
			elif stage == 4:
				var ammu_p2 := Vector3(-56.50, 4.30, 1481.00)
				if pl.current_vehicle == _target_vehicle:
					if _escort_ally_npc != null and is_instance_valid(_escort_ally_npc) and not _escort_ally_npc.in_vehicle and _escort_ally_npc._boarding_vehicle == null:
						_escort_ally_npc.board_vehicle_as_passenger(_target_vehicle, 0)
					_set_objective("驾驶兰斯的白色地狱火超跑前往海洋海滩武装国度熟悉军火补给", ammu_p2, Color(1.0, 0.36, 0.78), true)
					if Vector2(pl.global_position.x - ammu_p2.x, pl.global_position.z - ammu_p2.z).length() < 10.0:
						stage = 5
						_set_objective("驾驶兰斯的白色地狱火返回海景酒店放兰斯下车", GameState.HOTEL_DRIVE_POS, Color(1.0, 0.36, 0.78), true)
						AudioManager.play_mission_stage_dialogue("back_alley_brawl", 5, "兰斯：想在城里活命就常来武装国度买家伙，现在先送你回海景酒店！")
				elif _target_vehicle != null and is_instance_valid(_target_vehicle):
					if _escort_ally_npc != null and is_instance_valid(_escort_ally_npc) and not _escort_ally_npc.in_vehicle and _escort_ally_npc.global_position.distance_to(_target_vehicle.global_position) > 4.5:
						var step_l: Vector3 = (_target_vehicle.global_position + Vector3(1.8, 0.0, 0.0) - _escort_ally_npc.global_position)
						step_l.y = 0.0
						if step_l.length() > 0.2:
							_escort_ally_npc.global_position += step_l.normalized() * minf(step_l.length(), 6.2 * delta)
							_escort_ally_npc._wander_yaw = atan2(-step_l.x, -step_l.z)
					_set_objective("登上巷口停放的兰斯白色地狱火超跑", _target_vehicle.global_position, Color(1.0, 0.36, 0.78), true)
			elif stage == 5:
				if pl.current_vehicle == _target_vehicle:
					_set_objective("驾驶兰斯的白色地狱火返回海景酒店放兰斯下车", GameState.HOTEL_DRIVE_POS, Color(1.0, 0.36, 0.78), true)
					if Vector2(pl.global_position.x - GameState.HOTEL_DRIVE_POS.x, pl.global_position.z - GameState.HOTEL_DRIVE_POS.z).length() < 10.0:
						if _escort_ally_npc != null and is_instance_valid(_escort_ally_npc) and _escort_ally_npc.in_vehicle:
							_escort_ally_npc.exit_passenger_vehicle()
						_complete_mission(200)
				elif _target_vehicle != null and is_instance_valid(_target_vehicle):
					_set_objective("重新坐回兰斯的白色地狱火超跑返回海景酒店", _target_vehicle.global_position, Color(1.0, 0.36, 0.78), true)

		"the_fastest_boat":
			if _target_vehicle == null or not is_instance_valid(_target_vehicle) or _target_vehicle.is_destroyed:
				_fail_mission("高速快艇已被损毁")
				return
			var hoist_sw := Vector3(-643.20, 5.20, 1488.60)
			if stage == 1:
				var alive_fb: int = _count_alive_targets()
				GameState.active_mission_objective = "突破船厂守卫 (%d/4)，踏入船坞绞盘开关放下悬吊快艇" % (4 - alive_fb)
				if Vector2(pl.global_position.x - hoist_sw.x, pl.global_position.z - hoist_sw.z).length() < 4.5:
					stage = 2
					AudioManager.play_sfx("reload", -2.5, 0.85)
					GameState.ensure_min_wanted_stars(3, 150.0, "盗放罪恶港造船厂快艇", pl.global_position, true)
					if spawner != null:
						_spawn_enemies_ring(spawner, hoist_sw, [Vector3(-7.5, 0.0, 6.0), Vector3(7.5, 0.0, 6.0)], "cuban", "boatyard_hoist_guard")
					_set_objective("吊架正在降落快艇！跃入水中或码头登上 Squalo 双涡轮快艇", _target_vehicle.global_position, Color(0.28, 0.94, 0.88), false)
					AudioManager.play_mission_stage_dialogue("the_fastest_boat", 2, "船厂警报：有人放下了吊架上的快艇！守住水门别让他开走！")
			elif stage == 2:
				var launch_target := Vector3(-632.00, -0.22, 1506.00)
				_target_vehicle.global_position = _target_vehicle.global_position.move_toward(launch_target, delta * 5.2)
				if _target_vehicle.global_position.distance_to(launch_target) < 0.15:
					_target_vehicle.set_physics_process(true)
				GameState.set_gps_target(_target_vehicle.global_position, "Squalo 快艇", Color(0.28, 0.94, 0.88))
				if pl.current_vehicle == _target_vehicle:
					_target_vehicle.set_physics_process(true)
					stage = 3
					var diaz_jetty := Vector3(-378.50, -0.22, 660.00)
					_set_objective("驾驶高速快艇沿内海航道驶回海星岛豪宅南码头", diaz_jetty, Color(0.98, 0.42, 0.22), true)
			elif stage == 3:
				var diaz_jetty2 := Vector3(-378.50, -0.22, 660.00)
				if Vector2(pl.global_position.x - diaz_jetty2.x, pl.global_position.z - diaz_jetty2.z).length() < 16.0:
					_complete_mission(4000)

		"publicity_tour":
			if _target_vehicle == null or not is_instance_valid(_target_vehicle) or _target_vehicle.is_destroyed:
				_fail_mission("摇滚乐队加长礼车已爆炸损毁")
				return
			if stage == 1:
				if pl.current_vehicle == _target_vehicle:
					stage = 2
					_publicity_bomb_meter = 18.0
					_publicity_defuse_progress = 0.0
					AudioManager.play_mission_stage_dialogue("publicity_tour", 2, "杰兹：见鬼！油门踏板底下绑了减速炸弹！别松油门，一慢下来大家全得完蛋！")
			elif stage == 2:
				if pl.current_vehicle != _target_vehicle:
					_publicity_bomb_meter += delta * 42.0
				else:
					var spd_limo: float = absf(_target_vehicle.current_speed)
					if spd_limo < 15.5:
						_publicity_bomb_meter += delta * lerpf(32.0, 12.0, clampf(spd_limo / 15.5, 0.0, 1.0))
					else:
						_publicity_bomb_meter = maxf(0.0, _publicity_bomb_meter - delta * 18.0)
					_publicity_defuse_progress += delta
				var bomb_pct: int = clampi(int(round(_publicity_bomb_meter)), 0, 100)
				var def_left: int = maxi(0, ceili(46.0 - _publicity_defuse_progress))
				GameState.active_mission_meter_label = "DETONATION"
				GameState.active_mission_meter_ratio = clampf(_publicity_bomb_meter / 100.0, 0.0, 1.0)
				GameState.active_mission_meter_color = Color(1.0, 0.34, 0.36) if bomb_pct >= 65 else Color(1.0, 0.56, 0.78)
				GameState.active_mission_objective = "保持礼车高速狂飙防止引爆！炸弹危急度 %d%% · 拆弹剩余 %ds" % [bomb_pct, def_left]
				GameState.set_gps_target(_target_vehicle.global_position + Vector3(0.0, 0.0, 160.0), "保持高速行驶", Color(1.0, 0.32, 0.68))
				if _publicity_bomb_meter >= 100.0:
					WeaponSystem.spawn_explosion(get_parent(), _target_vehicle.global_position + Vector3(0.0, 0.8, 0.0), 9.5, 320.0, null)
					_target_vehicle.apply_damage(9999.0, _target_vehicle.global_position, null)
					_fail_mission("车速过低引爆了礼车减速炸弹")
					return
				if _publicity_defuse_progress >= 46.0:
					stage = 3
					GameState.active_mission_meter_ratio = -1.0
					AudioManager.play_sfx("pickup", -3.0, 1.15)
					var venue_p := Vector3(-764.00, 5.00, -1138.00)
					_set_objective("炸弹引线已成功剪断！将乐队安全护送至市中心演唱会场", venue_p, Color(1.0, 0.32, 0.68), true)
					AudioManager.play_mission_stage_dialogue("publicity_tour", 3, "威利：引线拔掉了！呼……快送我们去会场登台！")
			elif stage == 3:
				var venue_p2 := Vector3(-764.00, 5.00, -1138.00)
				if Vector2(_target_vehicle.global_position.x - venue_p2.x, _target_vehicle.global_position.z - venue_p2.z).length() < 11.5:
					AudioManager.play_mission_stage_dialogue("publicity_tour", 4)
					_complete_mission(8000)

		"waste_the_wife":
			if stage == 1:
				if _target_vehicle == null or not is_instance_valid(_target_vehicle):
					_fail_mission("目标跑车跟丢")
					return
				if pl.fire_cooldown > 0.0 and pl.weapon_index > 0 and pl.global_position.distance_to(_target_vehicle.global_position) < 70.0:
					_fail_mission("开枪留下了弹孔痕迹，未能伪装成意外交通事故！")
					return
				var ratio_w: float = clampf(_target_vehicle.hp / maxf(1.0, _target_vehicle.max_hp), 0.0, 1.0)
				GameState.active_mission_meter_label = "DAMAGE"
				GameState.active_mission_meter_ratio = 1.0 - ratio_w
				GameState.active_mission_meter_color = Color(0.98, 0.38, 0.32)
				if _target_vehicle.is_on_fire or _target_vehicle.is_destroyed:
					stage = 2
					GameState.active_mission_meter_ratio = -1.0
					var clear_from: Vector3 = _target_vehicle.global_position
					_set_objective("目标车辆已起火报废！立即驾车驶离事故现场", clear_from + Vector3(0.0, 0.0, -120.0), Color(0.32, 0.92, 1.0), false)
				else:
					var hp_pct: int = clampi(int(round(ratio_w * 100.0)), 0, 100)
					GameState.active_mission_objective = "驾车撞毁目标跑车（严禁开枪 · 剩余车况 %d%%）" % hp_pct
					GameState.set_gps_target(_target_vehicle.global_position, "目标彗星跑车", Color(0.32, 0.92, 1.0))
			elif stage == 2:
				if _target_vehicle == null or not is_instance_valid(_target_vehicle) or pl.global_position.distance_to(_target_vehicle.global_position) > 75.0:
					_complete_mission(2000)

		"martha_s_mug_shot":
			var vantage_m := Vector3(463.40, 24.10, -29.50)
			var hotel_entry := Vector3(463.40, 4.50, -29.50)
			var hotel_balcony := Vector3(563.40, 23.90, -26.80)
			if stage == 1:
				var limo: VehicleActor = _secondary_vehicles[0] if not _secondary_vehicles.is_empty() else null
				if limo == null or not is_instance_valid(limo) or limo.is_destroyed:
					_fail_mission("坎蒂的加长礼宾车已被惊动损毁，偷拍行动败露")
					return
				var limo_wps: Array[Vector3] = [
					Vector3(185.0, 8.5, -955.0),
					Vector3(420.0, 4.8, -760.0),
					Vector3(512.0, 4.5, -340.0),
					Vector3(568.7, 7.3, -55.2),
				]
				var wp_i: int = clampi(int(_publicity_bomb_meter), 0, limo_wps.size() - 1)
				var dst_wp: Vector3 = limo_wps[wp_i]
				var to_wp: Vector3 = dst_wp - limo.global_position
				if Vector2(to_wp.x, to_wp.z).length() < 16.0:
					if wp_i + 1 < limo_wps.size():
						_publicity_bomb_meter = float(wp_i + 1)
					else:
						limo.current_speed = 0.0
						limo.velocity = Vector3.ZERO
						stage = 2
						_set_objective("坎蒂已步入战车大酒店！潜入马里布旁街对面酒店大门登上顶层偷拍窗口", hotel_entry, Color(0.96, 0.42, 0.92), true)
						AudioManager.play_mission_stage_dialogue("martha_s_mug_shot", 2, "汤米：就是这家海滨酒店！去马路对面酒店顶楼窗口架好长焦相机。")
						return
				else:
					var dist_pl_limo: float = pl.global_position.distance_to(limo.global_position)
					if dist_pl_limo > 320.0:
						_fail_mission("跟丢了坎蒂的加长礼宾车")
						return
					if dist_pl_limo < 12.0 and pl.current_vehicle != null and pl.current_vehicle.domain == "land":
						_fail_mission("跟车距离过近惊动了坎蒂的保镖车队")
						return
					var yaw_l: float = atan2(-to_wp.x, -to_wp.z)
					limo.rotation.y = lerp_angle(limo.rotation.y, yaw_l, clampf(delta * 3.5, 0.0, 1.0))
					var cruise_spd: float = 21.0 if dist_pl_limo < 135.0 else 11.5
					limo.current_speed = move_toward(limo.current_speed, cruise_spd, 12.0 * delta)
					var fwd_l := Vector3(-sin(limo.rotation.y), 0.0, -cos(limo.rotation.y))
					limo.velocity = Vector3(fwd_l.x * limo.current_speed, -0.5 if limo.is_on_floor() else limo.velocity.y - 18.0 * delta, fwd_l.z * limo.current_speed)
					limo.move_and_slide()
					GameState.set_gps_target(limo.global_position, "坎蒂的加长礼宾车", Color(0.96, 0.42, 0.92))
			elif stage == 2:
				if Vector2(pl.global_position.x - hotel_entry.x, pl.global_position.z - hotel_entry.z).length() < 6.5:
					if pl.global_position.y < 14.0:
						if pl.current_vehicle != null:
							pl.exit_current_vehicle()
						pl.teleport_to_world_pos(vantage_m, deg_to_rad(-90.0))
					stage = 3
					_publicity_bomb_meter = 0.0
					_publicity_defuse_progress = 0.0
					GameState.active_mission_counter_label = "PHOTOS"
					GameState.active_mission_counter_text = "0 / 3"
					if spawner != null:
						var shrub_npc: NpcActor = spawner.spawn_npc("alex_shrub", hotel_balcony + Vector3(-0.7, 0.0, 0.0), "balcony_shrub")
						var candy_npc: NpcActor = spawner.spawn_npc("candy", hotel_balcony + Vector3(0.7, 0.0, 0.0), "balcony_candy")
						if shrub_npc != null:
							shrub_npc.ai_state = "clerk_idle"
							_mission_entities.append(shrub_npc)
						if candy_npc != null:
							candy_npc.ai_state = "clerk_idle"
							_mission_entities.append(candy_npc)
					_set_objective("举起长焦相机对准对面战车酒店顶层露台连拍 3 张清晰把柄照片 (0/3)", hotel_balcony, Color(0.96, 0.42, 0.92), false)
					AudioManager.play_mission_stage_dialogue("martha_s_mug_shot", 3, "阿历克斯·施拉布：坎蒂宝贝，没人会知道议员今晚在这儿……")
			elif stage == 3:
				_publicity_defuse_progress = maxf(0.0, _publicity_defuse_progress - delta)
				if pl._camera_shutter_flash > 0.05 and _publicity_defuse_progress <= 0.0:
					var cam_fwd_m: Vector3 = -pl.camera.global_transform.basis.z.normalized() if pl.camera != null else Vector3.FORWARD
					var to_balc: Vector3 = (hotel_balcony - pl.global_position).normalized()
					if cam_fwd_m.dot(to_balc) > 0.72:
						_publicity_defuse_progress = 0.55
						_publicity_bomb_meter += 1.0
						var p_cnt: int = int(round(_publicity_bomb_meter))
						GameState.active_mission_counter_text = "%d / 3" % p_cnt
						AudioManager.play_sfx("pickup", -3.0, 1.15)
						if p_cnt >= 3:
							stage = 4
							GameState.active_mission_counter_label = ""
							GameState.active_mission_counter_text = ""
							GameState.ensure_min_wanted_stars(5, 180.0, "联邦探员封锁偷拍现场", pl.global_position, true)
							if spawner != null:
								var fbi_suv: VehicleActor = spawner.spawn_vehicle("fbi_rancher", _ground_pos(Vector3(454.5, 4.4, -29.5), 0.16), 0.0, "PARKED", Color(0.08, 0.08, 0.10), "mugshot_fbi_blockade")
								if fbi_suv != null:
									_mission_entities.append(fbi_suv)
								_spawn_enemies_ring(spawner, Vector3(458.0, 4.4, -29.5), [Vector3(-2.5, 0.0, -3.0), Vector3(2.5, 0.0, -3.0), Vector3(-2.5, 0.0, 3.0), Vector3(2.5, 0.0, 3.0)], "fbi", "mugshot_fbi_agent", 165.0)
							var film_ret := Vector3(-69.40, 3.90, -932.70)
							_set_objective("3 张关键底片全部到手！突破楼下 FBI 探员封锁将胶卷送回虾岛电影制片厂", film_ret, Color(0.96, 0.42, 0.92), true)
							AudioManager.play_mission_stage_dialogue("martha_s_mug_shot", 4)
						else:
							GameState.active_mission_objective = "继续对准露台抓拍剩余照片 (%d/3)" % p_cnt
			elif stage == 4:
				if Vector2(pl.global_position.x - (-69.40), pl.global_position.z - (-932.70)).length() < 11.0:
					GameState.clear_wanted(false)
					_complete_mission(4000)

		_:
			pass

func _count_alive_targets() -> int:
	var alive: int = 0
	for raw_e: Variant in _target_enemies:
		if raw_e == null or not is_instance_valid(raw_e):
			continue
		var e: NpcActor = raw_e as NpcActor
		if e != null and not e.is_dead:
			alive += 1
	return alive


func _spawn_briefcase(pos: Vector3) -> void:
	if _briefcase_node != null and is_instance_valid(_briefcase_node):
		_briefcase_node.queue_free()
	var box: Node3D = WorldSpawner.build_pickup_prop_visual("briefcase.glb", Color(1.0, 0.86, 0.34), 1.35, -0.55, 0.68)
	add_child(box)
	box.global_position = _ground_pos(pos, 0.58)
	_briefcase_node = box
	_mission_entities.append(box)


func _spawn_cellphone_pickup(pos: Vector3) -> void:
	if _briefcase_node != null and is_instance_valid(_briefcase_node):
		_briefcase_node.queue_free()
	var ph: Node3D = WorldSpawner.build_pickup_prop_visual("cellphone.glb", Color(0.36, 0.92, 1.0), 1.55, -0.45, 0.75)
	add_child(ph)
	ph.global_position = _ground_pos(pos, 0.55)
	_briefcase_node = ph
	_mission_entities.append(ph)


func _set_objective(text: String, pos: Vector3, col: Color, show_beacon: bool) -> void:
	GameState.active_mission_objective = text
	var gpos: Vector3 = _ground_pos(pos, 0.04)
	GameState.set_gps_target(gpos, text, col)
	if _objective_beacon != null:
		_objective_beacon.visible = show_beacon
		_objective_beacon.global_position = gpos


func _complete_mission(reward: int) -> void:
	var finished_id: String = active_id
	var finished_title: String = GameState.active_mission_title
	_cleanup_mission_entities()
	active_id = ""
	stage = 0
	mission_timer = -1.0
	GameState.active_mission_id = ""
	GameState.active_mission_title = ""
	GameState.active_mission_objective = ""
	GameState.active_mission_timer = -1.0
	if not GameState.completed_missions.has(finished_id):
		GameState.completed_missions.append(finished_id)
	_repeatable_rearm_msec = Time.get_ticks_msec() + 14000
	if finished_id != "keep_your_friends_close":
		AudioManager.stop_story_stream()
	if finished_id in ["rub_out", "phnom_penh_86"]:
		GameState.bridges_unlocked = true
	elif finished_id == "rifle_range_challenge" and not GameState.fast_reload_unlocked:
		GameState.fast_reload_unlocked = true
		if not GameState.side_jobs_completed.has("rifle_range_45"):
			GameState.side_jobs_completed.append("rifle_range_45")
		GameState.show_help_message("靶场神射挑战达成！已永久解锁【全枪械极速换弹】特技！", 6.5)
	if reward > 0:
		GameState.add_cash(reward, "完成任务「%s」" % finished_title)
	GameState.clear_gps_target()
	AudioManager.play_sfx("mission_pass", -2.5, 1.0)
	var reward_sub: String = ("%s · 奖金 +$%d" % [finished_title.split(" (")[0], reward]) if reward > 0 else finished_title.split(" (")[0]
	GameState.show_banner("MISSION PASSED!", reward_sub, Color(1.0, 0.52, 0.84))
	_enqueue_post_mission_unlocks(finished_id)
	refresh_corona_visibility()
	GameState.mission_state_changed.emit()
	if GameState._cli_self_test_path == "" and MISSION_OUTRO_SCENES.has(finished_id):
		_cutscene_queued_scenes.clear()
		_cutscene_roll_credits_after = false
		var out_sc: String = String(MISSION_OUTRO_SCENES[finished_id])
		if OUTRO_CHAIN_NEXT.has(out_sc):
			_cutscene_queued_scenes.append(String(OUTRO_CHAIN_NEXT[out_sc]))
		if finished_id == "keep_your_friends_close":
			_cutscene_roll_credits_after = true
		start_standalone_cutscene(out_sc, "")


func _check_asset_milestone_phone_calls() -> void:
	if not GameState.completed_missions.has("shakedown"):
		return
	var num_assets: int = GameState.completed_assets.size()
	if num_assets >= 3:
		_queue_mob_phone_call("mob_42", "桑尼·弗雷利打来电话追讨分成。", 6.0)
	if num_assets >= 5:
		_queue_mob_phone_call("mob_43", "肯·罗森伯格惊慌来电谈及桑尼的催逼。", 9.5)


func _try_queue_finale_collector_call() -> void:
	if GameState.completed_missions.has("cap_the_collector") or _is_phone_call_queued_or_answered("mob_02"):
		return
	if is_mission_unlocked("cap_the_collector"):
		_queue_mob_phone_call("mob_02", "小海地印钞厂紧急求援【干掉收账人】已在雷达上解锁！")


func _enqueue_post_mission_unlocks(finished_id: String) -> void:
	var done: Array[String] = GameState.completed_missions
	if finished_id == "back_alley_brawl":
		_queue_mob_phone_call("mob_40", "桑尼·弗雷利打来催债电话。")
	elif finished_id == "jury_fury":
		_queue_mob_phone_call("mob_09", "华盛顿街区的神秘公用电话暗杀委托 [TEL] 已在雷达上解锁。")
	elif finished_id == "riot":
		_queue_mob_phone_call("mob_24", "二号码头科尔特斯游艇任务线 [C] 与罪恶角地产任务线 [A] 已在雷达上解锁。")
	elif finished_id == "treacherous_swine":
		_queue_mob_phone_call("mob_41", "科尔特斯上校有后续委托，前往二号码头 [C] 查看。")
	elif finished_id in ["road_kill", "mall_shootout"] and done.has("road_kill") and done.has("mall_shootout") and not done.has("waste_the_wife"):
		_queue_mob_phone_call("mob_98", "罪恶角的第二单公用电话暗杀委托 [TEL] 已解锁。")
	elif finished_id == "guardian_angels":
		_queue_mob_phone_call("mob_62", "海星岛迪亚兹豪宅任务线 [D] 已在雷达上解锁。")
	elif finished_id == "phnom_penh_86":
		_queue_mob_phone_call("mob_70", "科尔特斯游艇新任务 [C] 与迪亚兹豪宅任务 [D] 均已解锁。")
	elif finished_id == "two_bit_hit":
		_queue_mob_phone_call("mob_30", "小哈瓦那罗宾娜咖啡屋古巴帮任务线 [U] 已解锁。")
	elif finished_id == "stunt_boat_challenge":
		_queue_mob_phone_call("mob_06", "小海地普莱特阿姨任务线 [P] 已在雷达上解锁。")
	elif finished_id == "dirty_lickin_s":
		_queue_mob_phone_call("mob_66", "古巴帮决战任务【木马巫毒车】现已准备就绪。")
		_queue_mob_phone_call("mob_45", "兰斯打来电话抱怨家族待遇。", 8.0)
	elif finished_id == "trojan_voodoo":
		_queue_mob_phone_call("mob_46", "兰斯来电谈及眼下局势。", 4.5)
	elif finished_id == "rub_out":
		_queue_mob_phone_call("mob_08", "海星岛维尔切蒂庄园任务线 [V] 已开启。")
		_queue_mob_phone_call("mob_68", "市中心摇滚乐队任务线 [LF] 已在雷达上解锁。", 7.0)
	elif finished_id == "shakedown":
		_queue_mob_phone_call("mob_11", "全城商业资产现已开放购置，收购马里布俱乐部或印钞厂即可开启核心产业主线。")
		_queue_mob_phone_call("mob_52", "里奥的手机收到一通神秘来电。", 8.5)
	elif finished_id == "autocide":
		_queue_mob_phone_call("mob_18", "肯特·保罗打来电话闲聊近况。", 5.5)
	elif finished_id == "check_out_at_the_check_in":
		_queue_mob_phone_call("mob_20", "肯特·保罗来电提醒：外头有人放话悬赏你的脑袋，务必小心。", 5.5)
	elif finished_id == "bar_brawl":
		_queue_mob_phone_call("mob_72", "庄园后续任务【警察帝国】已在海星岛 [V] 解锁。")
	elif finished_id == "cop_land":
		GameState.complete_property_asset("vercetti_estate")
		_queue_mob_phone_call("mob_16", "维尔切蒂庄园现已每日最高产出 $5,000 保护费分红！")
	elif finished_id == "love_juice":
		_queue_mob_phone_call("mob_07", "摇滚乐队经理提醒你记得为巡演做准备。", 2.8)
		_queue_mob_phone_call("mob_04", "市中心飞车党酒吧任务线 [B] 已在雷达上解锁。", 7.5)
	elif finished_id == "all_hands_on_deck":
		_queue_mob_phone_call("mob_71", "科尔特斯上校从远洋发来问候电话，询问梅塞迪斯的近况。", 5.5)
	elif finished_id == "hog_tied":
		_queue_mob_phone_call("mob_05", "米奇·贝克飞车党安保委托已全部完成。")
		if done.has("publicity_tour"):
			_queue_mob_phone_call("mob_26", "米奇·贝克来电向你致意。", 7.5)
	elif finished_id == "publicity_tour":
		_queue_mob_phone_call("mob_14", "爱拳乐队巡演大获成功！")
		_queue_mob_phone_call("mob_26", "米奇·贝克来电称赞演唱会安保表现。", 7.5)
	elif finished_id == "the_job":
		GameState.complete_property_asset("malibu_club")
		_queue_mob_phone_call("mob_33", "小海地军火商菲尔·卡西迪任务线 [PH] 已在雷达上解锁。")
	elif finished_id == "gun_runner":
		_queue_mob_phone_call("mob_34", "菲尔的后院私酒坊急需支援 [PH]。")
	elif finished_id == "boomshine_saigon":
		_queue_mob_phone_call("mob_36", "菲尔军火大院现已长期供应 M60、RPG、加特林与遥控手雷！")
	elif finished_id == "hit_the_courier":
		GameState.complete_property_asset("print_works")
	elif finished_id == "cabmaggedon":
		GameState.complete_property_asset("kaufman_cabs")
	elif finished_id == "checkpoint_charlie":
		GameState.complete_property_asset("boatyard")
	elif finished_id == "g_spotlight":
		GameState.complete_property_asset("interglobal_films")
		_queue_mob_phone_call("mob_73", "虾岛电影制片厂现已开始产出每日高额票房分红。")
	elif finished_id == "cap_the_collector":
		_queue_mob_phone_call("mob_47", "家族终局决战任务【看好你的朋友……】已在维尔切蒂庄园 [V] 解锁。")
	elif finished_id == "keep_your_friends_close":
		_queue_mob_phone_call("mob_63", "印钞厂与全城家族产业均已稳固运转。")
		_queue_mob_phone_call("mob_17", "罪恶都市地下帝国现已尽归汤米·维尔切蒂执掌！", 6.0)

	if finished_id in ["sir_yes_sir", "supply_and_demand"] and done.has("sir_yes_sir") and done.has("supply_and_demand") and not done.has("death_row"):
		_queue_mob_phone_call("mob_01", "紧急线报：兰斯被迪亚兹绑往小海地废车场，马里布营救任务 [K] 已解锁！")
	if finished_id in ["sir_yes_sir", "death_row"] and done.has("sir_yes_sir") and done.has("death_row") and not done.has("all_hands_on_deck"):
		_queue_mob_phone_call("mob_25", "科尔特斯上校即将拔锚离港，二号码头护航任务【全体上甲板！】已解锁！")
	if finished_id in ["waste_the_wife", "the_fastest_boat"] and done.has("waste_the_wife") and done.has("the_fastest_boat") and not done.has("autocide"):
		_queue_mob_phone_call("mob_99", "华盛顿海滩的第三单公用电话暗杀委托 [TEL] 已解锁。")
	if finished_id in ["autocide", "shakedown"] and done.has("autocide") and done.has("shakedown") and not done.has("check_out_at_the_check_in"):
		_queue_mob_phone_call("mob_96", "国际机场航站楼的第四单公用电话暗杀委托 [TEL] 已解锁。")
	if finished_id in ["check_out_at_the_check_in", "the_shootist"] and done.has("check_out_at_the_check_in") and done.has("the_shootist") and not done.has("loose_ends"):
		_queue_mob_phone_call("mob_95", "小哈瓦那最终公用电话暗杀委托 [TEL] 已解锁。")
	_check_asset_milestone_phone_calls()
	_try_queue_finale_collector_call()


func refresh_world_markers_from_state() -> void:
	_refresh_property_marker_labels()
	for entry: Dictionary in _package_nodes:
		var pkg_id: int = int(entry.get("id", -1))
		var got: bool = GameState.hidden_packages_collected.has(pkg_id)
		entry["collected"] = got
		var n3: Node3D = entry.get("node", null) as Node3D
		if n3 != null:
			n3.visible = not got
	_intro_boot_synced = false
	refresh_corona_visibility()


func has_pending_retry_taxi() -> bool:
	return _retry_mission_id != "" and _retry_mission_pos != Vector3.ZERO


func record_failed_mission_for_retry_taxi() -> void:
	if active_id == "":
		return
	for m: Dictionary in MISSION_CATALOG:
		if String(m.get("id", "")) == active_id:
			var m_pos: Vector3 = m.get("start_pos", m.get("pos", Vector3.ZERO)) as Vector3
			if m_pos.length_squared() < 1.0:
				return
			_retry_mission_id = active_id
			_retry_mission_title = String(m.get("title", active_id)).split(" (")[0]
			_retry_mission_pos = m_pos
			return


func _clear_retry_taxi() -> void:
	if _retry_taxi_beacon != null and is_instance_valid(_retry_taxi_beacon):
		_retry_taxi_beacon.queue_free()
	_retry_taxi_beacon = null
	if _retry_taxi != null and is_instance_valid(_retry_taxi):
		if _retry_taxi.driver_player == null:
			_retry_taxi.queue_free()
		else:
			_retry_taxi.mission_tag = ""
	_retry_taxi = null
	_retry_mission_id = ""
	_retry_mission_title = ""
	_retry_mission_pos = Vector3.ZERO


func spawn_hospital_retry_taxi(respawn_pos: Vector3, respawn_yaw: float) -> void:
	if _retry_mission_id == "" or _retry_mission_pos == Vector3.ZERO:
		return
	var saved_id: String = _retry_mission_id
	var saved_title: String = _retry_mission_title
	var saved_pos: Vector3 = _retry_mission_pos
	_clear_retry_taxi()
	_retry_mission_id = saved_id
	_retry_mission_title = saved_title
	_retry_mission_pos = saved_pos
	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	if spawner == null:
		return
	var fwd := Vector3(-sin(respawn_yaw), 0.0, -cos(respawn_yaw))
	var right := Vector3(cos(respawn_yaw), 0.0, -sin(respawn_yaw))
	var cab_pos: Vector3 = _ground_pos(respawn_pos + fwd * 7.2 + right * 2.4, 0.16)
	_retry_taxi = spawner.spawn_vehicle("kaufman_cab", cab_pos, respawn_yaw, "PARKED", Color(0.98, 0.80, 0.12), "hospital_retry_taxi")
	if _retry_taxi != null:
		var cone := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.04
		cyl.bottom_radius = 0.48
		cyl.height = 0.95
		cone.mesh = cyl
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(1.0, 0.86, 0.16, 0.86)
		cone.material_override = mat
		add_child(cone)
		cone.global_position = cab_pos + Vector3(0.0, 2.9, 0.0)
		_retry_taxi_beacon = cone
		GameState.show_help_message("门口停有考夫曼复赛专车：登上出租车并按 [喇叭键 H / Shift]（车费 $9）即可直返【%s】起点。" % _retry_mission_title, 7.0)


func trigger_retry_taxi_trip() -> bool:
	var pl: PlayerController = GameState.player as PlayerController
	if pl == null or not is_instance_valid(pl) or _retry_taxi == null or not is_instance_valid(_retry_taxi):
		return false
	var dest_pos: Vector3 = _ground_pos(_retry_mission_pos + Vector3(3.2, 0.0, 3.2), 0.10)
	var dest_title: String = _retry_mission_title
	if GameState.cash >= 9:
		GameState.spend_cash(9)
	if pl.current_vehicle == _retry_taxi:
		pl.exit_current_vehicle()
	_clear_retry_taxi()
	GameState.trigger_screen_fade(0.55, Color(0.0, 0.0, 0.0, 1.0))
	pl.teleport_to_world_pos(dest_pos)
	AudioManager.play_sfx("cash", -4.0, 1.08)
	GameState.show_help_message("已抵达【%s】任务起点（-$9）。" % dest_title, 4.0)
	return true


func _tick_retry_taxi(delta: float) -> void:
	if _retry_taxi == null or not is_instance_valid(_retry_taxi) or _retry_taxi.is_destroyed:
		if _retry_taxi_beacon != null:
			_clear_retry_taxi()
		return
	if _retry_taxi_beacon != null and is_instance_valid(_retry_taxi_beacon):
		_retry_taxi_beacon.global_position = _retry_taxi.global_position + Vector3(0.0, 2.85 + sin(float(Time.get_ticks_msec()) * 0.006) * 0.22, 0.0)
		_retry_taxi_beacon.rotate_y(delta * 2.4)
	var pl: PlayerController = GameState.player as PlayerController
	if pl == null or not is_instance_valid(pl):
		return
	if pl.global_position.distance_to(_retry_taxi.global_position) > 135.0 and pl.current_vehicle != _retry_taxi:
		_clear_retry_taxi()
		return
	if _retry_taxi_prompt_cd > 0.0:
		_retry_taxi_prompt_cd = maxf(0.0, _retry_taxi_prompt_cd - delta)
	if pl.current_vehicle == _retry_taxi:
		if _retry_taxi_prompt_cd <= 0.0:
			_retry_taxi_prompt_cd = 1.6
			GameState.show_help_message("按 [H / 左Shift] 鸣笛支付 $9 车费直返【%s】任务起点" % _retry_mission_title, 2.0)
		if Input.is_action_just_pressed("horn") or Input.is_key_pressed(KEY_H) or Input.is_key_pressed(KEY_SHIFT):
			trigger_retry_taxi_trip()


func _fail_mission(reason: String) -> void:
	var failed_title: String = GameState.active_mission_title
	_cleanup_mission_entities()
	active_id = ""
	stage = 0
	mission_timer = -1.0
	GameState.active_mission_id = ""
	GameState.active_mission_title = ""
	GameState.active_mission_objective = ""
	GameState.active_mission_timer = -1.0
	AudioManager.stop_story_stream()
	GameState.clear_gps_target()
	refresh_corona_visibility()
	GameState.show_banner("MISSION FAILED", "%s：%s" % [failed_title.split(" (")[0], reason], Color(1.0, 0.28, 0.34))
	GameState.mission_state_changed.emit()


func abort_mission(notify: bool = true) -> void:
	if active_id == "":
		return
	AudioManager.stop_story_stream()
	_cleanup_mission_entities()
	active_id = ""
	stage = 0
	mission_timer = -1.0
	GameState.active_mission_id = ""
	GameState.active_mission_title = ""
	GameState.active_mission_objective = ""
	GameState.active_mission_timer = -1.0
	GameState.clear_gps_target()
	refresh_corona_visibility()
	if notify:
		GameState.show_subtitle("已放弃当前任务，可随时返回联系人光圈重新开启。", 4.5)
	GameState.mission_state_changed.emit()


func _cleanup_mission_entities() -> void:
	if _bespoke_director != null and is_instance_valid(_bespoke_director) and _bespoke_director.has_method("cleanup"):
		_bespoke_director.call("cleanup")
	GameState.clear_mission_hud_extras()
	if _objective_beacon != null:
		_objective_beacon.visible = false
	for raw_n: Variant in _mission_entities:
		if raw_n == null or not is_instance_valid(raw_n):
			continue
		var n: Node = raw_n as Node
		if n != null:
			if n is VehicleActor and (n as VehicleActor).driver_player != null:
				(n as VehicleActor).mission_tag = ""
				continue
			n.queue_free()
	_mission_entities.clear()
	_secondary_vehicles.clear()
	_target_enemies.clear()
	_target_vehicle = null
	_briefcase_node = null
	_mission_checkpoints.clear()
	if GameState.active_interior_id == "int_stadint":
		var pl_ex: PlayerController = GameState.player as PlayerController
		if pl_ex != null and pl_ex.current_vehicle != null and is_instance_valid(pl_ex.current_vehicle):
			var st_veh: VehicleActor = pl_ex.current_vehicle
			if pl_ex.has_method("exit_current_vehicle"):
				pl_ex.call("exit_current_vehicle")
			st_veh.queue_free()
		var vcw_ex: ViceCityWorld = _get_vc_world()
		if vcw_ex != null and vcw_ex.has_method("set_active_interior"):
			vcw_ex.call("set_active_interior", "")
		if pl_ex != null:
			pl_ex.teleport_to_world_pos(Vector3(-1102.5, 11.9, -1323.5), 0.0)


const TAXI_DESTINATIONS: Array[Dictionary] = [
	{"name": "海景酒店 (Ocean View Hotel)", "pos": Vector3(240.4, 4.0, 1280.2)},
	{"name": "马里布俱乐部 (The Malibu Club)", "pos": Vector3(491.0, 4.4, 77.7)},
	{"name": "北角购物中心 (North Point Mall)", "pos": Vector3(445.0, 4.8, -1085.0)},
	{"name": "海星岛庄园 (Starfish Island)", "pos": Vector3(-378.5, 10.5, 551.3)},
	{"name": "阳光车行 (Sunshine Autos)", "pos": Vector3(-1012.0, 5.2, 862.0)},
	{"name": "考夫曼出租车公司 (Kaufman Cabs)", "pos": Vector3(-1011.0, 5.0, -195.0)},
	{"name": "海曼纪念体育场 (Downtown)", "pos": Vector3(-1210.0, 5.2, -1350.0)},
	{"name": "埃斯科巴国际机场航站楼", "pos": Vector3(-1515.0, 6.2, 780.0)},
]


func try_toggle_vehicle_side_job(veh: VehicleActor) -> void:
	if veh == null or not is_instance_valid(veh):
		return
	if active_id != "" or GameState.intro_stage < 4:
		GameState.show_subtitle("请先完成当前剧情阶段后再开启特种车辆副业。", 4.0)
		return
	if _side_job_type != "":
		stop_vehicle_side_job(true)
		return
	if veh.is_taxi_vehicle():
		_side_job_type = "taxi"
		_side_job_level = 1
		_side_job_vehicle = veh
		GameState.active_mission_id = "side_taxi"
		GameState.active_mission_title = "考夫曼出租车拉客"
		AudioManager.play_sfx("phone", -4.0, 1.15)
		GameState.show_banner("TAXI DRIVER · 出租车拉客", "按 [CapsLock] 或 [Num+] 可随时收工 · 连续接送乘客奖金递增！", Color(1.0, 0.84, 0.16))
		_start_next_taxi_fare()
	elif (veh.domain == "land" and (veh.is_police or veh.is_tank())) or veh.vehicle_type == "hunter":
		_side_job_type = "vigilante"
		_side_job_level = 1
		_side_job_vehicle = veh
		GameState.active_mission_id = "side_vigilante"
		GameState.active_mission_title = "VCPD 义警追缉"
		AudioManager.play_sfx("phone", -4.0, 1.25)
		GameState.show_banner("VIGILANTE · 义警追缉", "锁定在逃罪犯并截停击毙 · 连胜等级悬赏递增！", Color(0.28, 0.72, 1.0))
		_start_next_vigilante_wave()
	elif veh.is_ambulance():
		_side_job_type = "paramedic"
		_side_job_level = 1
		_side_job_vehicle = veh
		GameState.active_mission_id = "side_paramedic"
		GameState.active_mission_title = "急救医生 (Paramedic)"
		AudioManager.play_sfx("phone", -4.0, 1.20)
		GameState.show_banner("PARAMEDIC · 急救医生", "接送伤员返回就近医院 · 完成第 12 级永久解锁无限冲刺体力！", Color(1.0, 0.36, 0.48))
		_start_next_paramedic_call()
	elif veh.is_firetruck():
		_side_job_type = "firefighter"
		_side_job_level = 1
		_side_job_vehicle = veh
		GameState.active_mission_id = "side_firefighter"
		GameState.active_mission_title = "消防员 (Firefighter)"
		AudioManager.play_sfx("phone", -4.0, 1.10)
		GameState.show_banner("FIREFIGHTER · 消防灭火", "火速驰援起火事故现场 · 按住鼠标左键喷射高压水炮灭火！", Color(1.0, 0.48, 0.18))
		_start_next_firefighter_call()
	elif veh.is_pizza_scooter():
		_side_job_type = "pizza"
		_side_job_level = 1
		pizza_box_stock = MAX_PIZZA_BOX_STOCK
		_pizza_throw_cd = 0.0
		_side_job_vehicle = veh
		GameState.active_mission_id = "side_pizza"
		GameState.active_mission_title = "披萨速递 (Pizza Boy)"
		AudioManager.play_sfx("phone", -4.0, 1.28)
		GameState.show_banner("PIZZA BOY · 热披萨速递", "每次限载 6 份 · 按 [Q/E] 侧视 + 鼠标左键向顾客投递，售罄回披萨店补货！", Color(1.0, 0.74, 0.22))
		_start_next_pizza_delivery()
	elif veh.vehicle_type == "mr_whoopee":
		if veh.has_method("toggle_mr_whoopee_jingle"):
			veh.call("toggle_mr_whoopee_jingle")


func stop_vehicle_side_job(notify: bool = true) -> void:
	var prev_type: String = _side_job_type
	_side_job_type = ""
	_side_job_level = 0
	_side_job_stage = 0
	_side_job_timer = 0.0
	_side_job_return_timer = 0.0
	_side_job_brake_hint = ""
	_side_job_vehicle = null
	for raw_cr: Variant in _side_job_criminals:
		if raw_cr != null and is_instance_valid(raw_cr):
			(raw_cr as Node).queue_free()
	_side_job_criminals.clear()
	_clear_paramedic_entities()
	_clear_firefighter_entities()
	_clear_pizza_entities()
	GameState.mission_blips.clear()
	GameState.active_mission_counter_label = ""
	GameState.active_mission_counter_text = ""
	if _side_job_criminal_car != null and is_instance_valid(_side_job_criminal_car):
		_side_job_criminal_car.queue_free()
	_side_job_criminal_car = null
	for vc_c: VehicleActor in _side_job_criminal_cars:
		if vc_c != null and is_instance_valid(vc_c):
			vc_c.queue_free()
	_side_job_criminal_cars.clear()
	if _taxi_passenger_npc != null and is_instance_valid(_taxi_passenger_npc):
		_taxi_passenger_npc.queue_free()
	_taxi_passenger_npc = null
	_taxi_boarding_timer = 0.0
	if active_id == "":
		GameState.active_mission_id = ""
		GameState.active_mission_title = ""
		GameState.active_mission_objective = ""
		GameState.active_mission_timer = -1.0
		GameState.clear_gps_target()
		if _objective_beacon != null:
			_objective_beacon.visible = false
	if notify and prev_type != "":
		GameState.show_subtitle("已结束当前特种车辆副业执勤。", 3.5)


func _start_next_taxi_fare() -> void:
	if _taxi_passenger_npc != null and is_instance_valid(_taxi_passenger_npc):
		_taxi_passenger_npc.queue_free()
	_taxi_passenger_npc = null
	_taxi_boarding_timer = 0.0
	var pl_pos: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else GameState.HOTEL_DRIVE_POS
	var cands: Array[Dictionary] = []
	for d: Dictionary in TAXI_DESTINATIONS:
		var dist_d: float = (d["pos"] as Vector3).distance_to(pl_pos)
		if dist_d > 75.0:
			cands.append(d)
	var pick: Dictionary = cands[randi() % cands.size()] if not cands.is_empty() else TAXI_DESTINATIONS[0]
	_side_job_stage = 1
	_side_job_target_pos = _ground_pos(pick["pos"], 0.04)
	_side_job_target_name = String(pick["name"])
	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	if spawner != null:
		_taxi_passenger_npc = spawner.spawn_npc("civilian", _ground_pos(_side_job_target_pos + Vector3(1.6, 0.0, 0.8), 0.10), "taxi_fare_ped_%d" % _side_job_level)
		if _taxi_passenger_npc != null:
			_taxi_passenger_npc.ai_state = "clerk_idle"
	_side_job_timer = clampf(45.0 + pl_pos.distance_to(_side_job_target_pos) * 0.14, 55.0, 150.0)
	GameState.active_mission_timer = _side_job_timer
	_set_objective("第 %d 单：前往【%s】接载招手乘客（减速停稳让乘客上车）" % [_side_job_level, _side_job_target_name], _side_job_target_pos, Color(1.0, 0.84, 0.16), true)


func _start_next_vigilante_wave() -> void:
	for raw_cr: Variant in _side_job_criminals:
		if raw_cr != null and is_instance_valid(raw_cr):
			(raw_cr as Node).queue_free()
	_side_job_criminals.clear()
	if _side_job_criminal_car != null and is_instance_valid(_side_job_criminal_car):
		_side_job_criminal_car.queue_free()
		_side_job_criminal_car = null
	for vc_old: VehicleActor in _side_job_criminal_cars:
		if vc_old != null and is_instance_valid(vc_old):
			vc_old.queue_free()
	_side_job_criminal_cars.clear()
	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	if spawner == null:
		stop_vehicle_side_job(false)
		return
	var pl_pos: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else GameState.HOTEL_DRIVE_POS
	var spawn_spots: Array[Vector3] = [
		Vector3(245.0, 4.4, 980.0),
		Vector3(390.0, 4.4, 320.0),
		Vector3(460.0, 4.6, -420.0),
		Vector3(-920.0, 5.0, 480.0),
		Vector3(-820.0, 5.0, -680.0),
	]
	var best_sp: Vector3 = spawn_spots[0]
	for sp: Vector3 in spawn_spots:
		var d: float = sp.distance_to(pl_pos)
		if d > 95.0 and d < 950.0:
			best_sp = sp
			break
	best_sp = _ground_pos(best_sp, 0.10)
	var total_crims: int = mini(12, _side_job_level)
	var car_count: int = clampi(int(ceil(float(total_crims) / 4.0)), 1, 3)
	var crim_models: Array[String] = ["sentinel", "admiral", "washington", "esperanto", "rancher"]
	var spawned_c: int = 0
	for ci_v: int in range(car_count):
		var car_p: Vector3 = _ground_pos(best_sp + Vector3(0.0, 0.0, -float(ci_v) * 9.5), 0.16)
		var c_car: VehicleActor = spawner.spawn_vehicle(crim_models[(ci_v + _side_job_level) % crim_models.size()], car_p, 0.0, "TRAFFIC", Color(0.78, 0.18, 0.22), "vigilante_crim_car_%d" % ci_v)
		if c_car != null:
			c_car.current_speed = 18.0
			_side_job_criminal_cars.append(c_car)
			if ci_v == 0:
				_side_job_criminal_car = c_car
		var seats_this_car: int = mini(4, total_crims - spawned_c)
		for si_c: int in range(seats_this_car):
			var en: NpcActor = spawner.spawn_npc("gang", _ground_pos(car_p + Vector3(1.6 + float(si_c) * 0.8, 0.0, 0.0), 0.10), "vigilante_crim")
			if en != null:
				var wep_v: String = "carbine" if _side_job_level >= 8 else ("uzi" if _side_job_level >= 3 else "pistol")
				if en.visuals != null:
					en.visuals.set_loadout_visuals(wep_v, "", "")
				en._carried_weapons[wep_v] = WeaponCatalog.get_ped_initial_ammo(wep_v)
				if c_car != null:
					en.force_board_vehicle_immediately(c_car, si_c)
				_side_job_criminals.append(en)
				spawned_c += 1
	_side_job_timer = 120.0
	GameState.active_mission_timer = _side_job_timer
	_set_objective("义警第 %d 级：截停在逃匪车并全歼车内武装通缉犯 (0/%d)" % [_side_job_level, _side_job_criminals.size()], best_sp, Color(1.0, 0.24, 0.34), false)


func _is_qualifying_vehicle_for_side_job(veh: VehicleActor, job_type: String) -> bool:
	if veh == null or not is_instance_valid(veh) or veh.is_destroyed:
		return false
	if job_type == "vigilante":
		return (veh.domain == "land" and (veh.is_police or veh.is_tank())) or veh.vehicle_type == "hunter"
	if job_type == "taxi":
		return veh.is_taxi_vehicle()
	if job_type == "paramedic":
		return veh.is_ambulance()
	if job_type == "firefighter":
		return veh.is_firetruck()
	if job_type == "pizza":
		return veh.is_pizza_scooter()
	return false


func _update_vehicle_side_job(delta: float) -> void:
	_side_job_brake_hint = ""
	var pl: PlayerController = GameState.player as PlayerController
	if pl == null or not is_instance_valid(pl) or pl.is_wasted:
		stop_vehicle_side_job(false)
		return
	var allow_any_reentry: bool = (_side_job_type == "vigilante") or (_side_job_type == "taxi" and _side_job_stage == 1)
	if allow_any_reentry and pl.current_vehicle != null and pl.current_vehicle != _side_job_vehicle and _is_qualifying_vehicle_for_side_job(pl.current_vehicle, _side_job_type):
		_side_job_vehicle = pl.current_vehicle
		_side_job_return_timer = 0.0
	if _side_job_vehicle == null or not is_instance_valid(_side_job_vehicle) or _side_job_vehicle.is_destroyed:
		if not allow_any_reentry:
			stop_vehicle_side_job(true)
			return
	if pl.current_vehicle != _side_job_vehicle or _side_job_vehicle == null or not is_instance_valid(_side_job_vehicle) or _side_job_vehicle.is_destroyed:
		if _side_job_return_timer <= 0.0:
			var grace_sec: float = 60.0 if _side_job_type == "vigilante" else 30.0
			_side_job_return_timer = grace_sec
			GameState.show_subtitle("请在 %d 秒内进入执勤车辆驾驶座！" % int(grace_sec), 4.0)
		else:
			_side_job_return_timer -= delta
			if _side_job_return_timer <= 0.0:
				stop_vehicle_side_job(true)
				return
	else:
		_side_job_return_timer = 0.0
	_side_job_timer -= delta
	GameState.active_mission_timer = maxf(0.0, _side_job_timer)
	if _side_job_timer <= 0.0:
		GameState.show_banner("SIDE JOB OVER", "超时结束！本次完成 %d 级副业执勤" % maxi(0, _side_job_level - 1), Color(1.0, 0.42, 0.34))
		stop_vehicle_side_job(false)
		return

	if _side_job_type == "taxi":
		if _taxi_passenger_npc != null and is_instance_valid(_taxi_passenger_npc) and _taxi_passenger_npc.is_dead:
			GameState.show_subtitle("乘客遇袭身亡，正在为您改派下一单叫车点！", 4.0)
			_start_next_taxi_fare()
			return
		var dist_t: float = Vector2(pl.global_position.x - _side_job_target_pos.x, pl.global_position.z - _side_job_target_pos.z).length()
		var slow_enough: bool = absf(_side_job_vehicle.current_speed) < 6.5
		if _side_job_stage == 1:
			if dist_t < 8.5 and not slow_enough:
				_side_job_brake_hint = "踩刹车减速停稳进光圈，让街边乘客拉门上车！"
			if dist_t < 7.5 and slow_enough and pl.current_vehicle == _side_job_vehicle:
				if _taxi_passenger_npc != null and is_instance_valid(_taxi_passenger_npc) and not _taxi_passenger_npc.in_vehicle:
					if _taxi_passenger_npc._boarding_vehicle == null:
						AudioManager.play_sfx("horn", -5.0, 1.1)
						_taxi_passenger_npc.board_vehicle_as_passenger(_side_job_vehicle, 0)
						_taxi_boarding_timer = 0.0
					_taxi_boarding_timer += delta
					if _taxi_boarding_timer >= 1.6 and not _taxi_passenger_npc.in_vehicle:
						_taxi_passenger_npc.force_board_vehicle_immediately(_side_job_vehicle, 0)
					if not _taxi_passenger_npc.in_vehicle:
						return
				var cands: Array[Dictionary] = []
				for d: Dictionary in TAXI_DESTINATIONS:
					if (d["pos"] as Vector3).distance_to(pl.global_position) > 140.0:
						cands.append(d)
				var drop: Dictionary = cands[randi() % cands.size()] if not cands.is_empty() else TAXI_DESTINATIONS[0]
				_side_job_stage = 2
				_side_job_target_pos = _ground_pos(drop["pos"], 0.04)
				_side_job_target_name = String(drop["name"])
				_side_job_timer = clampf(52.0 + pl.global_position.distance_to(_side_job_target_pos) * 0.14, 60.0, 160.0)
				_set_objective("乘客已落座！速送至【%s】" % _side_job_target_name, _side_job_target_pos, Color(0.24, 0.98, 0.56), true)
				GameState.show_subtitle("乘客：师傅麻烦快点去 %s，赶时间有小费！" % _side_job_target_name, 5.0)
		elif _side_job_stage == 2:
			if dist_t < 9.5 and not slow_enough:
				_side_job_brake_hint = "已到目的地！请减速停稳让乘客开门下车结账！"
			if dist_t < 8.5 and slow_enough and pl.current_vehicle == _side_job_vehicle:
				if _taxi_passenger_npc != null and is_instance_valid(_taxi_passenger_npc):
					if _taxi_passenger_npc.in_vehicle:
						_taxi_passenger_npc.exit_passenger_vehicle()
					_taxi_passenger_npc.ai_state = "wander"
					var leaving_ped: NpcActor = _taxi_passenger_npc
					_taxi_passenger_npc = null
					get_tree().create_timer(8.0).timeout.connect(func() -> void:
						if leaving_ped != null and is_instance_valid(leaving_ped):
							leaving_ped.queue_free()
					)
				var fare: int = 120 + _side_job_level * 45 + int(_side_job_timer * 2.0)
				if (_side_job_level % 5) == 0:
					fare += 500 * (_side_job_level / 5)
				GameState.add_cash(fare, "考夫曼出租车第 %d 单车费" % _side_job_level)
				AudioManager.play_sfx("cash", -3.5, 1.1)
				GameState.taxi_fares_completed += 1
				GameState.taxi_cash_earned += fare
				if GameState.taxi_fares_completed >= 100 and not GameState.taxi_boost_jump_unlocked:
					GameState.taxi_boost_unlocked = true
					GameState.taxi_boost_jump_unlocked = true
					GameState.show_banner("100 TAXI FARES!", "累计送达 100 位乘客 · 全城出租车永久解锁【喇叭液压弹跳增压】！", Color(1.0, 0.88, 0.22))
				else:
					GameState.show_banner("FARE DELIVERED!", "第 %d 单送达【%s】· 累计 %d/100 单 · +$%d" % [_side_job_level, _side_job_target_name, GameState.taxi_fares_completed, fare], Color(1.0, 0.84, 0.18))
				if not GameState.side_jobs_completed.has("taxi"):
					GameState.side_jobs_completed.append("taxi")
				_side_job_level += 1
				_start_next_taxi_fare()
	elif _side_job_type == "vigilante":
		var alive_cnt: int = 0
		var focus_pos: Vector3 = pl.global_position
		for vc_chk: VehicleActor in _side_job_criminal_cars:
			if vc_chk != null and is_instance_valid(vc_chk) and not vc_chk.is_destroyed:
				if vc_chk.is_on_fire or vc_chk.hp < vc_chk.max_hp * 0.42:
					vc_chk.current_speed = 0.0
		for raw_cr: Variant in _side_job_criminals:
			if raw_cr == null or not is_instance_valid(raw_cr):
				continue
			var cr: NpcActor = raw_cr as NpcActor
			if cr != null and not cr.is_dead:
				if cr.in_vehicle and cr._passenger_vehicle != null and is_instance_valid(cr._passenger_vehicle):
					var host_car: VehicleActor = cr._passenger_vehicle
					if host_car.is_on_fire or host_car.is_destroyed or (absf(host_car.current_speed) < 2.2 and host_car.global_position.distance_to(pl.global_position) < 24.0):
						cr.exit_passenger_vehicle()
						cr.ai_state = "combat"
						cr._combat_enemy = pl
					else:
						focus_pos = host_car.global_position
						alive_cnt += 1
						continue
				cr.ai_state = "combat"
				cr._combat_enemy = pl
				alive_cnt += 1
				focus_pos = cr.global_position
		var total_c: int = maxi(1, _side_job_criminals.size())
		GameState.active_mission_objective = "义警第 %d 级：截停逃犯车辆并消灭在逃通缉犯 (%d/%d)" % [_side_job_level, total_c - alive_cnt, total_c]
		if alive_cnt > 0:
			GameState.set_gps_target(focus_pos, "在逃罪犯 (第%d级)" % _side_job_level, Color(1.0, 0.24, 0.34))
		else:
			var level: int = _side_job_level
			var bounty: int = 50 * level * level
			GameState.vigilante_criminals_killed += maxi(1, _side_job_criminals.size())
			GameState.highest_vigilante_level = maxi(GameState.highest_vigilante_level, level)
			GameState.add_cash(bounty, "VCPD 义警第 %d 级悬赏" % level)
			AudioManager.play_sfx("mission_pass", -3.5, 1.08)
			if level >= 12 and not GameState.max_armor_bonus_unlocked:
				GameState.max_armor_bonus_unlocked = true
				if not GameState.side_jobs_completed.has("vigilante_12"):
					GameState.side_jobs_completed.append("vigilante_12")
				pl.sync_completion_perks()
				pl.armor = pl.max_armor
				GameState.show_banner("VIGILANTE COMPLETE!", "义警第 12 级达成 · 永久解锁【防弹护甲上限 150】+$%d！" % bounty, Color(0.28, 0.86, 1.0))
			else:
				GameState.show_banner("CRIMINALS ELIMINATED!", "VCPD 义警第 %d 级完成 · 悬赏 +$%d" % [level, bounty], Color(0.28, 0.78, 1.0))
			if not GameState.side_jobs_completed.has("vigilante"):
				GameState.side_jobs_completed.append("vigilante")
			_side_job_level += 1
			_start_next_vigilante_wave()
	elif _side_job_type == "paramedic":
		var slow_pm: bool = absf(_side_job_vehicle.current_speed) < 6.0
		for pi: int in range(_paramedic_waiting_patients.size() - 1, -1, -1):
			var pat: NpcActor = _paramedic_waiting_patients[pi]
			if pat == null or not is_instance_valid(pat) or pat.is_dead:
				GameState.show_banner("PATIENT DIED!", "误伤急救伤员，急救任务立即终止！", Color(1.0, 0.26, 0.32))
				stop_vehicle_side_job(false)
				return
			var d_pat: float = Vector2(pl.global_position.x - pat.global_position.x, pl.global_position.z - pat.global_position.z).length()
			if d_pat < 9.5:
				if ambulance_passengers.size() >= max_ambulance_seats:
					_side_job_brake_hint = "救护车座位已满 (%d/%d)！请先将车内伤员送达【%s】！" % [ambulance_passengers.size(), max_ambulance_seats, _paramedic_hospital_name]
				elif not slow_pm:
					_side_job_brake_hint = "减速停稳在伤员身旁，抬上救护车担架！"
				elif pl.current_vehicle == _side_job_vehicle:
					_paramedic_waiting_patients.remove_at(pi)
					pat.board_vehicle_as_passenger(_side_job_vehicle, mini(2, ambulance_passengers.size()))
					ambulance_passengers.append(pat)
					_side_job_timer = minf(240.0, _side_job_timer + 18.0)
					AudioManager.play_sfx("pickup", -4.0, 1.12)
		var dist_hosp: float = Vector2(pl.global_position.x - _paramedic_hospital_pos.x, pl.global_position.z - _paramedic_hospital_pos.z).length()
		if not ambulance_passengers.is_empty() and dist_hosp < 11.0:
			if not slow_pm:
				_side_job_brake_hint = "抵达急诊室门口！请减速停稳交付车内 %d 名伤员！" % ambulance_passengers.size()
			elif pl.current_vehicle == _side_job_vehicle:
				var batch_cnt: int = ambulance_passengers.size()
				GameState.people_saved_ambulance += batch_cnt
				for p_saved: NpcActor in ambulance_passengers:
					if p_saved != null and is_instance_valid(p_saved):
						p_saved.queue_free()
				ambulance_passengers.clear()
				AudioManager.play_sfx("pickup", -3.5, 1.20)
				if not _paramedic_waiting_patients.is_empty():
					_side_job_timer = minf(240.0, _side_job_timer + 25.0 * float(batch_cnt))
					GameState.show_subtitle("已向【%s】交付 %d 名伤员，继续接回剩余 %d 名伤员！" % [_paramedic_hospital_name, batch_cnt, _paramedic_waiting_patients.size()], 4.0)
		GameState.active_mission_counter_label = "SEATS"
		GameState.active_mission_counter_text = "%d / %d" % [ambulance_passengers.size(), max_ambulance_seats]
		_refresh_paramedic_blips_and_objective(pl)
		if _paramedic_waiting_patients.is_empty() and ambulance_passengers.is_empty():
			GameState.highest_paramedic_level = maxi(GameState.highest_paramedic_level, _side_job_level)
			var med_pay: int = 100 * _side_job_level * _side_job_level
			GameState.add_cash(med_pay, "急救医生第 %d 级奖金" % _side_job_level)
			AudioManager.play_sfx("mission_pass", -3.5, 1.10)
			if _side_job_level >= 12 and not GameState.infinite_sprint_unlocked:
				GameState.infinite_sprint_unlocked = true
				if not GameState.side_jobs_completed.has("paramedic_12"):
					GameState.side_jobs_completed.append("paramedic_12")
				GameState.add_cash(35000, "急救第 12 级满级奖金")
				pl.sync_completion_perks()
				GameState.show_banner("PARAMEDIC COMPLETE!", "急救第 12 级圆满达成 · 永久解锁【无限冲刺体力】+$35,000！", Color(0.32, 1.0, 0.72))
			else:
				GameState.show_banner("PATIENTS SAVED!", "第 %d 级全部 %d 名伤员安全获救 · 奖金 +$%d" % [_side_job_level, _side_job_level, med_pay], Color(1.0, 0.36, 0.48))
			if not GameState.side_jobs_completed.has("paramedic"):
				GameState.side_jobs_completed.append("paramedic")
			_side_job_level += 1
			_start_next_paramedic_call()
	elif _side_job_type == "firefighter":
		var burning_cars_left: int = 0
		var focus_fire_pos: Vector3 = _side_job_target_pos
		for fc: VehicleActor in _firefighter_burning_cars:
			if fc == null or not is_instance_valid(fc):
				continue
			if fc.is_destroyed:
				GameState.show_banner("SIDE JOB OVER", "事故车辆未能及时扑灭已发生爆炸！", Color(1.0, 0.34, 0.24))
				stop_vehicle_side_job(false)
				return
			if fc.is_on_fire:
				burning_cars_left += 1
				focus_fire_pos = fc.global_position
		var burning_peds_left: int = 0
		for bp: NpcActor in burning_passengers:
			if bp == null or not is_instance_valid(bp) or bp.is_dead:
				continue
			if bp.has_meta("burning_firefighter_target") and bool(bp.get_meta("burning_firefighter_target")):
				burning_peds_left += 1
				focus_fire_pos = bp.global_position
				bp.ai_state = "flee"
		_refresh_firefighter_blips()
		if pl.global_position.distance_to(focus_fire_pos) < 25.0 and (burning_cars_left + burning_peds_left) > 0:
			_side_job_brake_hint = "按住鼠标左键喷射高压水炮，扑灭着火车辆与逃窜乘员！"
		GameState.active_mission_objective = "消防第 %d 级：扑灭着火车辆 (%d) 与着火逃窜乘员 (%d)" % [_side_job_level, burning_cars_left, burning_peds_left]
		GameState.set_gps_target(focus_fire_pos, "火情目标 (第%d级)" % _side_job_level, Color(1.0, 0.46, 0.16))
		if burning_cars_left == 0 and burning_peds_left == 0:
			GameState.highest_firefighter_level = maxi(GameState.highest_firefighter_level, _side_job_level)
			GameState.fires_extinguished_total += 1
			var fire_pay: int = 50 * _side_job_level * _side_job_level
			GameState.add_cash(fire_pay, "消防灭火第 %d 级奖金" % _side_job_level)
			AudioManager.play_sfx("mission_pass", -3.5, 1.12)
			if _side_job_level >= 12 and not GameState.fireproof_player:
				GameState.fireproof_player = true
				if not GameState.side_jobs_completed.has("firefighter_12"):
					GameState.side_jobs_completed.append("firefighter_12")
				GameState.show_banner("FIREFIGHTER COMPLETE!", "消防第 12 级达成 · 汤米永久获得【烈焰免疫防火体质】+$%d！" % fire_pay, Color(1.0, 0.62, 0.18))
			else:
				GameState.show_banner("FIRE EXTINGUISHED!", "第 %d 级全部车辆与乘员火情扑灭 · 消防津贴 +$%d" % [_side_job_level, fire_pay], Color(1.0, 0.56, 0.20))
			if not GameState.side_jobs_completed.has("firefighter"):
				GameState.side_jobs_completed.append("firefighter")
			_side_job_level += 1
			_start_next_firefighter_call()
	elif _side_job_type == "pizza":
		_pizza_throw_cd = maxf(0.0, _pizza_throw_cd - delta)
		GameState.active_mission_counter_label = "PIZZAS"
		GameState.active_mission_counter_text = "%d / %d" % [pizza_box_stock, MAX_PIZZA_BOX_STOCK]
		var nearest_shop: Dictionary = _nearest_pizza_shop(pl.global_position)
		var shop_pos: Vector3 = _ground_pos(nearest_shop["pos"] as Vector3, 0.04)
		if pl.current_vehicle == _side_job_vehicle and pizza_box_stock < MAX_PIZZA_BOX_STOCK:
			if Vector2(pl.global_position.x - shop_pos.x, pl.global_position.z - shop_pos.z).length() < 9.5 and absf(_side_job_vehicle.current_speed) < 7.0:
				pizza_box_stock = MAX_PIZZA_BOX_STOCK
				AudioManager.play_sfx("pickup", -3.8, 1.16)
				GameState.show_subtitle("已在【%s】补满 6 份热披萨！" % String(nearest_shop["name"]), 3.5)
		if pizza_box_stock > 0 and pl.current_vehicle == _side_job_vehicle and _pizza_throw_cd <= 0.0:
			var side_look: int = int(pl.get("_vehicle_look_side"))
			var want_throw: bool = (side_look != 0 and Input.is_action_just_pressed("fire"))
			for ci: int in range(_pizza_waiting_customers.size() - 1, -1, -1):
				var cust: NpcActor = _pizza_waiting_customers[ci]
				if cust == null or not is_instance_valid(cust) or cust.is_dead:
					GameState.show_banner("SIDE JOB OVER", "顾客遇袭受伤，披萨外送终止！", Color(1.0, 0.28, 0.32))
					stop_vehicle_side_job(false)
					return
				var to_cust: Vector3 = cust.global_position - pl.global_position
				var flat_d: float = Vector2(to_cust.x, to_cust.z).length()
				if flat_d < 11.5:
					_side_job_brake_hint = "按住 [Q] 左视或 [E] 右视 + 鼠标左键向顾客侧向投出披萨（剩余 %d/6 份）！" % pizza_box_stock
					var right_vec: Vector3 = _side_job_vehicle.global_transform.basis.x
					var side_dot: float = right_vec.dot(to_cust.normalized())
					var side_ok: bool = (side_look < 0 and side_dot < 0.25) or (side_look > 0 and side_dot > -0.25)
					if (want_throw and side_ok) or (flat_d < 6.2 and absf(_side_job_vehicle.current_speed) < 5.0 and Input.is_action_just_pressed("fire")):
						_pizza_throw_cd = 0.38
						pizza_box_stock -= 1
						GameState.pizzas_delivered_total += 1
						_spawn_pizza_throw_visual(pl.global_position + Vector3(0.0, 1.15, 0.0), cust.global_position + Vector3(0.0, 0.95, 0.0))
						cust.queue_free()
						_pizza_waiting_customers.remove_at(ci)
						_side_job_timer = minf(300.0, _side_job_timer + 12.0)
						GameState.add_cash(10, "送达热披萨单份提成")
						AudioManager.play_sfx("cash", -4.0, 1.18)
						AudioManager.play_mission_voice(MissionDialogueCatalog.pick_pizza_bark())
						break
		_refresh_pizza_blips_and_objective(pl, nearest_shop)
		if _pizza_waiting_customers.is_empty():
			AudioManager.play_sfx("mission_pass", -3.5, 1.16)
			if _side_job_level >= 10:
				if not GameState.max_hp_bonus_unlocked:
					GameState.max_hp_bonus_unlocked = true
				if not GameState.side_jobs_completed.has("pizza_10"):
					GameState.side_jobs_completed.append("pizza_10")
				if not GameState.side_jobs_completed.has("pizza"):
					GameState.side_jobs_completed.append("pizza")
				GameState.add_cash(5000, "披萨外卖第 10 级满级奖金")
				pl.sync_completion_perks()
				pl.hp = pl.max_hp
				GameState.show_banner("PIZZA BOY COMPLETE!", "披萨第 10 级圆满达成 · 永久解锁【生命值上限 150】+$5,000！", Color(1.0, 0.82, 0.24))
				stop_vehicle_side_job(false)
				return
			else:
				GameState.show_banner("PIZZA ROUND %d DELIVERED!" % _side_job_level, "第 %d 轮顾客全部送达 · 返回披萨店补货开启下一轮！" % _side_job_level, Color(1.0, 0.78, 0.24))
			if not GameState.side_jobs_completed.has("pizza"):
				GameState.side_jobs_completed.append("pizza")
			_side_job_level += 1
			_start_next_pizza_delivery()

func _clear_paramedic_entities() -> void:
	for pat: NpcActor in _paramedic_waiting_patients:
		if pat != null and is_instance_valid(pat):
			pat.queue_free()
	_paramedic_waiting_patients.clear()
	for pax: NpcActor in ambulance_passengers:
		if pax != null and is_instance_valid(pax):
			pax.queue_free()
	ambulance_passengers.clear()


func _refresh_paramedic_blips_and_objective(pl: PlayerController) -> void:
	GameState.mission_blips.clear()
	var nearest_pat_pos: Vector3 = _paramedic_hospital_pos
	var best_d: float = 999999.0
	for pat: NpcActor in _paramedic_waiting_patients:
		if pat == null or not is_instance_valid(pat) or pat.is_dead:
			continue
		GameState.mission_blips.append({"pos": pat.global_position, "color": Color(0.28, 0.96, 0.68), "label": "急救伤员"})
		var dp: float = pl.global_position.distance_to(pat.global_position)
		if dp < best_d:
			best_d = dp
			nearest_pat_pos = pat.global_position
	if not ambulance_passengers.is_empty():
		GameState.mission_blips.append({"pos": _paramedic_hospital_pos, "color": Color(1.0, 0.88, 0.24), "label": _paramedic_hospital_name})
	var focus_p: Vector3 = _paramedic_hospital_pos if (ambulance_passengers.size() >= max_ambulance_seats or _paramedic_waiting_patients.is_empty()) else nearest_pat_pos
	var show_b: bool = (focus_p == _paramedic_hospital_pos)
	_set_objective(
		"急救第 %d 级：待接伤员 %d 人 · 车内 %d/%d 座 -> 送往【%s】" % [_side_job_level, _paramedic_waiting_patients.size(), ambulance_passengers.size(), max_ambulance_seats, _paramedic_hospital_name],
		focus_p,
		Color(1.0, 0.36, 0.48),
		show_b
	)


func _start_next_paramedic_call() -> void:
	_clear_paramedic_entities()
	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	if spawner == null:
		stop_vehicle_side_job(false)
		return
	var pl_pos: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else GameState.HOTEL_DRIVE_POS
	var best_h: Dictionary = HOSPITAL_DROPOFFS[0]
	var best_hd: float = pl_pos.distance_to(best_h["pos"] as Vector3)
	for h: Dictionary in HOSPITAL_DROPOFFS:
		var dh: float = pl_pos.distance_to(h["pos"] as Vector3)
		if dh < best_hd:
			best_hd = dh
			best_h = h
	_paramedic_hospital_pos = _ground_pos(best_h["pos"] as Vector3, 0.04)
	_paramedic_hospital_name = String(best_h["name"])
	var patient_total: int = clampi(_side_job_level, 1, 12)
	for idx_p: int in range(patient_total):
		var anchor: Dictionary = TAXI_DESTINATIONS[(idx_p + _side_job_level) % TAXI_DESTINATIONS.size()]
		var ang: float = float(idx_p) * 1.9 + float(_side_job_level) * 0.7
		var rad: float = 16.0 + float(idx_p % 4) * 14.0
		var p_pos: Vector3 = _ground_pos((anchor["pos"] as Vector3) + Vector3(cos(ang) * rad, 0.0, sin(ang) * rad), 0.10)
		var pat: NpcActor = spawner.spawn_npc("civilian", p_pos, "paramedic_patient_%d" % idx_p)
		if pat != null:
			pat.ai_state = "clerk_idle"
			_paramedic_waiting_patients.append(pat)
	_side_job_stage = 1
	_side_job_timer = clampf(65.0 + float(patient_total) * 16.0, 75.0, 220.0)
	GameState.active_mission_timer = _side_job_timer
	if GameState.player is PlayerController:
		_refresh_paramedic_blips_and_objective(GameState.player as PlayerController)


func _clear_firefighter_entities() -> void:
	for fc: VehicleActor in _firefighter_burning_cars:
		if fc != null and is_instance_valid(fc):
			fc.queue_free()
	_firefighter_burning_cars.clear()
	for bp: NpcActor in burning_passengers:
		if bp != null and is_instance_valid(bp):
			bp.queue_free()
	burning_passengers.clear()


func _attach_occupant_flame_visual(ped: NpcActor) -> void:
	var holder := Node3D.new()
	holder.name = "FireOccupantFlame"
	var mi := MeshInstance3D.new()
	if _occupant_flame_sphere == null:
		_occupant_flame_sphere = SphereMesh.new()
		_occupant_flame_sphere.radius = 0.36
		_occupant_flame_sphere.height = 0.92
	mi.mesh = _occupant_flame_sphere
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1.0, 0.48, 0.10, 0.78)
	mi.material_override = mat
	mi.position = Vector3(0.0, 1.05, 0.0)
	holder.add_child(mi)
	var fl := OmniLight3D.new()
	fl.light_color = Color(1.0, 0.50, 0.14)
	fl.light_energy = 1.6
	fl.omni_range = 6.5
	fl.position = Vector3(0.0, 1.2, 0.0)
	holder.add_child(fl)
	ped.add_child(holder)


func on_burning_occupant_extinguished(_ped: Node) -> void:
	AudioManager.play_sfx("pickup", -4.5, 1.25)


func _refresh_firefighter_blips() -> void:
	GameState.mission_blips.clear()
	for fc: VehicleActor in _firefighter_burning_cars:
		if fc != null and is_instance_valid(fc) and fc.is_on_fire and not fc.is_destroyed:
			GameState.mission_blips.append({"pos": fc.global_position, "color": Color(1.0, 0.44, 0.14), "label": "着火车辆"})
	for bp: NpcActor in burning_passengers:
		if bp != null and is_instance_valid(bp) and not bp.is_dead and bp.has_meta("burning_firefighter_target") and bool(bp.get_meta("burning_firefighter_target")):
			GameState.mission_blips.append({"pos": bp.global_position, "color": Color(1.0, 0.76, 0.18), "label": "着火乘员"})


func _start_next_firefighter_call() -> void:
	_clear_firefighter_entities()
	if _side_job_criminal_car != null and is_instance_valid(_side_job_criminal_car):
		_side_job_criminal_car.queue_free()
		_side_job_criminal_car = null
	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	if spawner == null:
		stop_vehicle_side_job(false)
		return
	var pl_pos: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else GameState.HOTEL_DRIVE_POS
	var pick: Dictionary = TAXI_DESTINATIONS[(_side_job_level * 3) % TAXI_DESTINATIONS.size()]
	var fire_pos: Vector3 = _ground_pos(pick["pos"] as Vector3, 0.16)
	var car_cnt: int = 1 if _side_job_level <= 4 else (2 if _side_job_level <= 8 else 3)
	var occ_cnt: int = 0 if _side_job_level <= 1 else mini(4, (_side_job_level + 1) / 2)
	for ci: int in range(car_cnt):
		var c_pos: Vector3 = _ground_pos(fire_pos + Vector3(float(ci) * 6.2 - float(car_cnt - 1) * 3.1, 0.0, float(ci % 2) * 3.5), 0.16)
		var burn_car: VehicleActor = spawner.spawn_vehicle("admiral", c_pos, randf() * TAU, "PARKED", Color(0.88, 0.34, 0.22), "firefighter_target_%d" % ci)
		if burn_car != null:
			burn_car.hp = burn_car.max_hp * 0.22
			burn_car.is_on_fire = true
			burn_car._fire_countdown = 220.0
			burn_car._extinguish_accum = 0.0
			_firefighter_burning_cars.append(burn_car)
			if ci == 0:
				_side_job_criminal_car = burn_car
	for oi: int in range(occ_cnt):
		var o_pos: Vector3 = _ground_pos(fire_pos + Vector3(cos(float(oi) * 1.7) * 5.2, 0.0, sin(float(oi) * 1.7) * 5.2), 0.10)
		var occ: NpcActor = spawner.spawn_npc("civilian", o_pos, "burning_occupant_%d" % oi)
		if occ != null:
			occ.max_hp = 500.0
			occ.hp = 500.0
			occ.ai_state = "flee"
			occ.set_meta("burning_firefighter_target", true)
			occ.set_meta("burning_wet_progress", 0.0)
			_attach_occupant_flame_visual(occ)
			burning_passengers.append(occ)
	_side_job_target_pos = fire_pos
	_side_job_target_name = String(pick["name"])
	_side_job_timer = clampf(68.0 + pl_pos.distance_to(fire_pos) * 0.14 + float(car_cnt + occ_cnt) * 10.0, 75.0, 200.0)
	GameState.active_mission_timer = _side_job_timer
	_refresh_firefighter_blips()
	_set_objective("消防第 %d 级：驰援【%s】扑灭着火车辆 (%d) 与着火乘员 (%d)！" % [_side_job_level, _side_job_target_name, car_cnt, occ_cnt], fire_pos, Color(1.0, 0.48, 0.16), false)


func _clear_pizza_entities() -> void:
	for cust: NpcActor in _pizza_waiting_customers:
		if cust != null and is_instance_valid(cust):
			cust.queue_free()
	_pizza_waiting_customers.clear()


func _nearest_pizza_shop(from_pos: Vector3) -> Dictionary:
	var best: Dictionary = WELL_STACKED_PIZZA_SHOPS[0]
	var best_d: float = from_pos.distance_to(best["pos"] as Vector3)
	for s: Dictionary in WELL_STACKED_PIZZA_SHOPS:
		var d: float = from_pos.distance_to(s["pos"] as Vector3)
		if d < best_d:
			best_d = d
			best = s
	return best


func _spawn_pizza_throw_visual(start_p: Vector3, end_p: Vector3) -> void:
	var box := MeshInstance3D.new()
	if _pizza_box_mesh == null:
		_pizza_box_mesh = BoxMesh.new()
		_pizza_box_mesh.size = Vector3(0.42, 0.08, 0.42)
	box.mesh = _pizza_box_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.78, 0.52)
	box.material_override = mat
	add_child(box)
	box.global_position = start_p
	var tw: Tween = create_tween()
	var mid_p: Vector3 = (start_p + end_p) * 0.5 + Vector3(0.0, 1.1, 0.0)
	tw.tween_property(box, "global_position", mid_p, 0.14)
	tw.tween_property(box, "global_position", end_p, 0.14)
	tw.tween_callback(box.queue_free)


func _refresh_pizza_blips_and_objective(pl: PlayerController, nearest_shop: Dictionary) -> void:
	GameState.mission_blips.clear()
	var nearest_c_pos: Vector3 = nearest_shop["pos"] as Vector3
	var best_d: float = 999999.0
	for cust: NpcActor in _pizza_waiting_customers:
		if cust == null or not is_instance_valid(cust) or cust.is_dead:
			continue
		GameState.mission_blips.append({"pos": cust.global_position, "color": Color(1.0, 0.78, 0.22), "label": "披萨顾客"})
		var dc: float = pl.global_position.distance_to(cust.global_position)
		if dc < best_d:
			best_d = dc
			nearest_c_pos = cust.global_position
	var shop_pos: Vector3 = _ground_pos(nearest_shop["pos"] as Vector3, 0.04)
	if pizza_box_stock <= 0 and not _pizza_waiting_customers.is_empty():
		GameState.mission_blips.append({"pos": shop_pos, "color": Color(1.0, 0.34, 0.28), "label": String(nearest_shop["name"])})
		_set_objective(
			"披萨第 %d 级：保温箱已售罄 (0/6)！速回【%s】补满热披萨（余 %d 名顾客）" % [_side_job_level, String(nearest_shop["name"]), _pizza_waiting_customers.size()],
			shop_pos,
			Color(1.0, 0.38, 0.26),
			true
		)
	else:
		_set_objective(
			"披萨第 %d 级：按 [Q/E] 侧视 + 左键向顾客投递披萨（待送 %d 人 · 存量 %d/6）" % [_side_job_level, _pizza_waiting_customers.size(), pizza_box_stock],
			nearest_c_pos,
			Color(1.0, 0.74, 0.22),
			false
		)


func _start_next_pizza_delivery() -> void:
	_clear_pizza_entities()
	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	if spawner == null:
		stop_vehicle_side_job(false)
		return
	var pl_pos: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else GameState.HOTEL_DRIVE_POS
	var cust_total: int = clampi(_side_job_level, 1, 10)
	for ci: int in range(cust_total):
		var anchor: Dictionary = TAXI_DESTINATIONS[(ci * 2 + _side_job_level) % TAXI_DESTINATIONS.size()]
		var ang: float = float(ci) * 1.65 + float(_side_job_level) * 0.5
		var c_pos: Vector3 = _ground_pos((anchor["pos"] as Vector3) + Vector3(cos(ang) * 14.0, 0.0, sin(ang) * 14.0), 0.10)
		var cust: NpcActor = spawner.spawn_npc("civilian", c_pos, "pizza_customer_%d" % ci)
		if cust != null:
			cust.ai_state = "clerk_idle"
			_pizza_waiting_customers.append(cust)
	_side_job_stage = 1
	_side_job_timer = 300.0 if _side_job_level == 1 else clampf(_side_job_timer + 45.0, 95.0, 300.0)
	GameState.active_mission_timer = _side_job_timer
	var shop_near: Dictionary = _nearest_pizza_shop(pl_pos)
	if GameState.player is PlayerController:
		_refresh_pizza_blips_and_objective(GameState.player as PlayerController, shop_near)


func _on_global_property_changed() -> void:
	_refresh_property_marker_labels()
	refresh_corona_visibility()
	_check_asset_milestone_phone_calls()
	_try_queue_finale_collector_call()


func start_stadium_arena_event() -> void:
	if active_id != "" or GameState.intro_stage < 4:
		return
	if _side_job_type != "":
		stop_vehicle_side_job(false)
	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	var pl: PlayerController = GameState.player as PlayerController
	var vcw: ViceCityWorld = _get_vc_world()
	if spawner == null or pl == null or vcw == null:
		return
	var event_idx: int = posmod(GameState.clock_days_passed, 3)
	_cleanup_mission_entities()
	_ensure_bespoke_director().call("start_stadium_event", event_idx, spawner, pl, vcw)


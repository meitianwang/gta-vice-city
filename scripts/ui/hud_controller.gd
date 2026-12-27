extends Control
class_name HudController
## 主界面 HUD 控制器：
## 左上角半透黑底帮助框、顶部居中车载电台台标、右上角时钟/现金/生命护甲/通缉星/武器框与限时计数、左下角圆形雷达、底部居中无框描边字幕、右下角手写体街区与载具名、中央大字横幅

var radar: MinimapRadar = null
var radar_container: Control = null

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
var mission_timer_row: HBoxContainer = null
var mission_timer_title_label: Label = null
var mission_timer_val_label: Label = null
var mission_meter_row: HBoxContainer = null
var mission_meter_title_label: Label = null
var mission_meter_bar_bg: ColorRect = null
var mission_meter_bar_fill: ColorRect = null
var mission_counter_row: HBoxContainer = null
var mission_counter_title_label: Label = null
var mission_counter_val_label: Label = null
var sunshine_race_panel: Control = null
var sunshine_race_title_label: Label = null
var sunshine_race_body_label: Label = null
var media_level_row: HBoxContainer = null
var media_level_title_label: Label = null
var media_level_val_label: Label = null
var weapon_icon_rect: TextureRect = null
var weapon_ammo_label: Label = null
var weapon_card_panel: Control = null
var _sight_textures: Dictionary = {}
var _was_drawing_crosshair: bool = false

const SIGHT_TEXTURE_PATHS: Dictionary = {
	"site_m16": "res://assets/vc/hud/icons/T_hud_siteM16_BC.png",
	"site_sniper": "res://assets/vc/hud/icons/T_hud_sitesniper_BC.png",
	"site_laser": "res://assets/vc/hud/icons/T_hud_sitelaser_BC.png",
	"laser_dot": "res://assets/vc/hud/icons/T_hud_laserdot_BC.png",
	"site_rocket": "res://assets/vc/hud/icons/T_hud_siterocket_BC.png",
	"site_camera": "res://assets/vc/hud/icons/T_cameraCrosshair_BC.png",
}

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
	"remote_grenade": "T_hud_detonator_grenade_BC1.png",
	"detonator": "T_hud_detonator_BC.png",
}

var prompt_panel: PanelContainer = null
var prompt_rich_label: RichTextLabel = null
var subtitle_label: Label = null
var vehicle_title_label: Label = null
var wasted_status_label: Label = null
var respawn_fade_rect: ColorRect = null

var radio_panel: PanelContainer = null
var radio_panel_style: StyleBoxFlat = null
var radio_logo_shadow_rect: TextureRect = null
var radio_logo_rect: TextureRect = null
var radio_title_label: Label = null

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

var banner_box: VBoxContainer = null
var banner_title_label: Label = null
var banner_sub_label: Label = null

var crosshair_node: Control = null
var stunt_top_bar: ColorRect = null
var stunt_bot_bar: ColorRect = null
var _stunt_bar_blend: float = 0.0
var mission_title_label: Label = null
var _mission_title_timer: float = 0.0
var cutscene_splash_rect: ColorRect = null
var cutscene_splash_label: Label = null

var _district_timer: float = 0.0
var _vehicle_title_timer: float = 0.0
var _timed_help_text: String = ""
var _timed_help_timer: float = 0.0
var _timed_subtitle_text: String = ""
var _timed_subtitle_en: String = ""
var _timed_subtitle_timer: float = 0.0
var _last_objective_announced: String = ""
var _help_box_alpha: float = 0.0
var _displayed_help_bbcode: String = ""
var _banner_timer: float = 0.0
var _wanted_blink_clock: float = 0.0
var _reticle_alpha: float = 0.0
var _hud_lang: String = "zh"
var _raw_mission_title: String = ""
var _raw_vehicle_name: String = ""
var _raw_district_name: String = ""
var _raw_banner_title: String = ""
var _raw_banner_sub: String = ""
var _raw_cutscene_splash: String = ""
var _raw_radio_id: String = "off"
var _raw_radio_name: String = "RADIO OFF"
var _radio_popup_timer: float = 0.0

const _HUD_TAG_ZH: Dictionary = {
	"TIME": "时间",
	"MEDIA": "媒体",
	"CHAOS": "混乱",
	"SCORE": "分数",
	"DEALS": "交易",
	"DETONATION": "引爆",
	"DAMAGE": "损毁",
	"PHOTOS": "照片",
	"SEATS": "座位",
	"PIZZAS": "披萨",
	"PANES": "橱窗",
	"POS": "名次",
	"CAR": "车况",
	"GOAL": "目标",
	"RINGS": "环数",
	"CONES": "锥桶",
	"LAP": "圈数",
	"PACKS": "包裹",
	"GATES": "关卡",
	"ALLIES": "友军",
	"CRATES": "货箱",
	"LEFT": "剩余",
	"CABS": "出租",
	"TAXED": "已收",
	"JURORS": "陪审员",
	"TARGETS": "目标",
	"BOATS": "船只",
	"FUEL": "燃油",
	"DROPS": "空投",
	"DIST": "距离",
	"CAM": "镜头",
	"SAFE": "保险",
	"PHIL": "菲尔",
	"ZEBRA": "斑马",
	"CORTEZ": "科特斯",
	"LANCE": "兰斯",
	"DIAZ": "迪亚兹",
	"SONNY": "桑尼",
}

const _HUD_PHRASE_EN: Array = [
	["自定义地图标点", "Custom Waypoint"],
	["任务完成", "MISSION PASSED"],
	["任务失败", "MISSION FAILED"],
	["唯一特技奖励", "UNIQUE STUNT BONUS"],
	["特技飞车奖励", "INSANE STUNT BONUS"],
	["隐藏包裹", "Hidden Package"],
	["已获得移动电话与 9mm 手枪！今后可接听各路大佬来电。", "Mobile Phone & 9mm Pistol acquired! You can now answer incoming calls."],
	["移动电话来电：按 [Tab] 或 [E] 接听", "Incoming call: Press [Tab] or [E] to answer"],
	["请驾驶考夫曼出租车驶入调度光圈接取车行任务。", "Drive a Kaufman Cab into the dispatch marker to start."],
	["您的防弹护甲已满。", "Your body armor is already full."],
	["没有免费午餐！喷漆翻新需要 $100。", "No free rides! A respray costs $100."],
	["哇哦！这烫手山芋我可不碰！", "Whoa! I don't touch hot rides that are too wrecked!"],
	["安检门已暂扣违禁武器，离开时可在门外取回。", "Weapons confiscated at security. Retrieve them outside when leaving."],
	["您没有足够的钱来启动此任务。", "You don't have enough cash to start this mission."],
	["海景酒店套房已可随时存档。跟随左下角雷达边缘的 [L] 图标前往律师事务所。", "Ocean View suite ready for saving. Head to the [L] marker on radar."],
	["按 [F] 进入面前的白色轿车，跟随雷达上的粉色标记前往海景酒店。", "Press [F] to enter the white sedan and follow the pink marker to Ocean View."],
	["按 [F] 下车，步行走进海景酒店正门的粉红光圈。", "Press [F] to exit and walk into the pink marker at Ocean View."],
	["请先驶入喷漆修车行 (Pay 'n' Spray) 消除通缉星级，再返回卡姆铺子！", "Visit Pay 'n' Spray to lose your wanted level first!"],
	["警报拉响！您已闯入银行二楼与金库重地（4 星通缉）！", "Alarm triggered! Trespassing in the bank vault (4 stars)!"],
	["按 [F]", "Press [F]"],
	["按 [B]", "Press [B]"],
	["按 [E]", "Press [E]"],
	["按 [Tab]", "Press [Tab]"],
	["按 [H / 左Shift]", "Press [H / LShift]"],
	["[空格 Space]", "[Space]"],
	["[空格]", "[Space]"],
	["现金不足", "Not enough cash"],
	["需要 $", "Requires $"],
	["通缉星级", "Wanted Level"],
	["星通缉", "-Star Wanted"],
	["已换上 ", "Equipped "],
	["已购入 ", "Purchased "],
	["资产已购置！PROPERTY ACQUIRED", "PROPERTY ACQUIRED!"],
	["资产已掌控！ASSET COMPLETED", "ASSET COMPLETED!"],
	["你好，我是米奇。能把我的老座驾找回来，真的很棒。", "Hey, it's Mitch. Great to get my old ride back."],
	["靶场教官：计时开始！后排远靶每片 3 分，打出 45 分即可解锁快速换弹！", "Instructor: Clock's running! Far targets count 3 pts — score 45 to unlock fast reload!"],
	["埃弗里：钻进那辆 Top Fun 厢式车，用遥控直升机把四颗炸药逐层投进工地油桶！", "Avery: Get in the Top Fun van and fly the RC chopper to plant all four bombs on each floor!"],
	["普莱特阿姨：古巴帮正把快艇停在海星岛岸边，开遥控双翼机去把船和人都炸上天！", "Auntie Poulet: Cubans have boats parked off Starfish Island. Use the RC biplane to blow them all up!"],
	["希拉里·金：跑不过我的涡轮军刀，就别指望我替你们开劫案接应车！", "Hilary: If you can't outrun my Sabre Turbo, forget about me driving your getaway!"],
	["米奇·贝克：只准骑 Angel 或 Freeway 重机！跑赢我们三个弟兄才算有种！", "Mitch Baker: Angel or Freeway hogs only! Beat all three of my boys to prove your guts!"],
	["兰斯：我把直升机稳在豪宅上空盘旋，汤米，用 M60 把天台和院子里的杂碎全扫平！", "Lance: I'll hold the chopper steady over the estate. Tommy, mow down everyone on the roof and grounds!"],
	["兰斯：快上船！比那帮走私客先赶到货船，回程换我开船你来开火！", "Lance: Hop in! Beat the smugglers to the freighter, then I'll steer while you cover us!"],
	["里科：我来掌舵冲向海星岛码头，汤米，端起步枪把岸上的海地杂碎全撂倒！", "Rico: I'll drive for the Starfish Island dock. Tommy, keep your rifle up and drop the Haitians onshore!"],
	["米奇·贝克：给你两分钟！去把外头闹个底朝天，让整座城市知道飞车党的厉害！", "Mitch Baker: You've got two minutes! Raise hell out there and show the city the bikers mean business!"],
	["菲尔·卡西迪：呃啊……烈酒炸药把我的胳膊炸飞了！快……快开车送我去医院！", "Phil Cassidy: Argh! Boomshine took my arm off! Drive me to the hospital, fast!"],
	["史蒂夫：后码头停着水上飞机，穿过蓝色起点开始撒传单，一路飞进红色终点，注意燃油表！", "Steve: The seaplane's behind the dock. Hit the blue start ring to drop flyers, finish at red, watch your fuel!"],
	["史蒂夫：骑 PCJ 冲上写字楼高层天台，把顶楼探照灯投满整座市中心夜空！", "Steve: Take the PCJ across the Downtown rooftops and light up the giant spotlight!"],
	["埃弗里：球场门口有金属安检门，换上球服拎着四号铁杆进去敲碎那老家伙的硬骨头！", "Avery: Metal detectors at the club gate. Suit up in golf gear and take a four-iron to that old man!"],
	["肯：卡姆·琼斯就关在华盛顿警局看守所里，溜进更衣室换身警服再拿钥匙卡救人！", "Ken: Cam Jones is locked up at Washington Beach precinct. Grab a cop uniform and the keycard to break him out!"],
	["埃弗里：先穿上古巴帮的衣服再去大闹海地帮老大的葬礼，让他们两家拼个你死我活！", "Avery: Put on Cuban colors and crash the Haitian boss's funeral to spark a turf war!"],
	["乌贝托：找辆能坐下四个人的车，带上三个古巴好汉杀去小海地窄巷抢货车！", "Umberto: Find a four-seater, load up three Cubans, and hit the Little Haiti alley for the van!"],
	["佩佩：弄一辆海地帮的巫毒轿车，咱们跟兄弟们的车队一块大摇大摆混进他们大院！", "Pepe: Grab a Haitian Voodoo car and roll right into their compound with the convoy!"],
	["普莱特阿姨：有人走漏了风声，条子正守着老太太藏货的地方，快去把三箱药粉抢回来！", "Auntie Poulet: Someone tipped the cops off to my stash. Go recover all three crates!"],
	["普莱特阿姨：站到天台狙击点上，别被他们瞧见，绝不能让我的海地孩子们输掉这场架！", "Auntie Poulet: Take the rooftop sniper post, stay unseen, and make sure my boys win this fight!"],
	["杰兹：那个疯子发信说要在唱片行签售现场宰了我们！快开礼车过去把他引出来！", "Jezz: That psycho sent a note saying he'll hit us at the signing! Drive the limo over and draw him out!"],
	["杰兹：去接头点按喇叭拿货，办完事顺道去把梅赛德斯接来录音棚玩玩！", "Jezz: Honk at the drop spot for the package, then pick up Mercedes and bring her to the studio!"],
	["米奇·贝克：鲨鱼帮把我的宝贝机车锁在街后头大院里了，骑快车从斜坡飞上屋顶杀进去！", "Mitch Baker: Sharks locked my bike behind their compound. Hit the ramp onto the roof and get it back!"],
	["菲尔·卡西迪：军火贩子的两辆皮卡正在西岛送货，撞翻他们把武器全捡回来！", "Phil Cassidy: Two gunrunner trucks are crossing the west island. Ram them and grab the crates!"],
	["神秘雇主：目标叫卡尔·皮尔森，正在华盛顿送披萨。别让他送完今天这趟单。", "Caller: Target is Carl Pearson, delivering pizza in Washington. Don't let him finish his shift."],
	["神秘雇主：狙击步枪藏在候机大厅北侧植物后面，别靠目标太近以免打草惊蛇。", "Caller: Sniper rifle is hidden behind the planters on the north side of the terminal. Keep your distance."],
	["神秘雇主：欧洲劫匪团伙共五组目标，给你九分钟把名单上的人一个接一个抹掉。", "Caller: Five European heist crew targets. Nine minutes to cross every name off the list."],
	["神秘雇主：雪糕厂天台正在做一笔不该做的交易，杀上去拿走货箱，开天台直升机送去机场。", "Caller: Unsanctioned deal on the factory roof. Grab the case and chopper it to the airport."],
	["多丽丝：海星岛来了趟高级专车单！一分半内赶到按喇叭接人，别让对手公司抢了先！", "Doris: VIP fare on Starfish Island! Reach him in ninety seconds and honk before the rivals do!"],
	["多丽丝：对手公司一次派了三辆车抢光了街面客源，去把那三辆破车全给我撞报废！", "Doris: Rival cabs are stealing all our fares. Wreck all three of their cars!"],
	["多丽丝：梅赛德斯小姐在罪恶港仓库区叫了专车，快开考夫曼出租车过去接她！", "Doris: Miss Mercedes needs a Kaufman Cab at the Viceport docks. Pick her up now!"],
	["遥控终端：靠近厢车旁炸药桶自动挂载，飞到工地红圈油桶上方按【左键/空格】投弹！", "RC Link: Fly near the barrel by the van to arm a bomb, then drop over the red target with [LMB/Space]!"],
	["遥控提示：W/S 控制油门，方向键/A/D 控制俯仰横滚，按【鼠标左键】向下方投掷航弹！", "RC Hint: W/S throttle, Arrows/A/D pitch & roll, [LMB] to drop bombs below!"],
	["米奇·贝克：好车！三、二、一——拧满油门冲！", "Mitch Baker: Nice ride! Three, two, one — gun it!"],
	["兰斯：货抢到手了！换我来掌舵冲回豪宅，汤米，把追上来的快艇和直升机全打爆！", "Lance: Got the goods! I'm steering home — Tommy, blast the boats and choppers on our tail!"],
	["汤米：该死，里科连人带船被炸上天了！先把岸上的货抢到手再找车撤！", "Tommy: Damn, Rico's boat is gone! Grab the stash onshore and find a ride out!"],
	["菲尔：别停大医院！里头全是条子和越战宪兵！送我去小海地老军医那儿！", "Phil: Not the hospital! Crawling with cops and MPs! Take me to the ex-army surgeon in Little Haiti!"],
	["巨型探照灯已调校完毕，夜幕下的摩天大楼巨幕投影点亮全城！", "Spotlight aligned! The Downtown skyline lights up across the city!"],
	["巨型探照灯已点亮市中心夜空！", "The giant spotlight illuminates the Downtown sky!"],
	["卡姆·琼斯：谢了老兄！条子全追上来了，先找家喷漆房甩掉他们再去我铺子！", "Cam Jones: Thanks pal! Cops are on us — hit a Pay 'n' Spray first, then head to my shop!"],
	["古巴头目：这车坐不下咱们四兄弟，换辆四门轿车过来！", "Cuban Leader: Not enough room for four of us — grab a four-door car!"],
	["古巴头目：小心厂房屋顶上有狙击手！先把狙击手和路障车干掉！", "Cuban Leader: Snipers on the roof! Take them and the blockade cars out first!"],
	["定时引信已激活！45 秒后全厂起爆，快安完剩下炸药冲出大院！", "Timer armed! 45 seconds to detonation — set the rest and get out!"],
	["普莱特阿姨：小心！古巴帮开面包车运来了拿武士刀的援兵，快用狙击枪点掉他们！", "Auntie Poulet: Watch out! Cuban reinforcements with blades are rolling up — snipe them!"],
	["疯狂跟踪狂：爱拳乐队只能属于我一个人！去死吧！", "Psycho Fan: Love Fist belongs to me alone! Die!"],
	["毒贩：谢啦傻瓜，钱和货老子全笑纳了！", "Dealer: Thanks sucker, I'll take the cash AND the goods!"],
	["梅赛德斯：汤米，踩快点，别让乐队那帮家伙等急了！", "Mercedes: Step on it, Tommy — don't keep the band waiting!"],
	["对手司机：这单机场大活归我们罪恶城出租车公司了，滚一边去！", "Rival Driver: That airport fare belongs to Vice City Cabs — beat it!"],
	["贵宾乘客：那疯子车要炸了！快、快开你的车送我去机场！", "VIP Fare: That maniac's car is going to blow! Get me to the airport!"],
	["对手车队：考夫曼的杂碎，今天让你们连人带车交代在罪恶港！", "Rival Fleet: Kaufman scum, you're finished in Viceport today!"],
	["斑马王牌车手：考夫曼抢不走我的地盘，受死吧！", "Zebra Ace: Kaufman ain't taking my turf — eat dust!"],
	["梅赛德斯：这车太挤啦汤米，换辆至少能坐我们两个女生的车来！", "Mercedes: Way too cramped, Tommy! Get a car big enough for us!"],
	["巡警：站住，不许动——呃啊！！（车库卷帘门落下，一阵闷响）", "Officer: Freeze, don't move — argh! (The garage shutter slams down)"],
	["弗雷利枪手：继续冲上二楼书房，把维尔切蒂保险柜里的钞票全搬空！", "Forelli Hitman: Push upstairs to the office and clean out the Vercetti safe!"],
	["海地帮砍刀追兵：别让那小子再刷赛道纪录，撞翻他！！", "Haitian Chaser: Don't let him set another lap record — ram him!"],
	["每次我他妈的一露头，就会遇上这种吃屎一样的倒霉事！", "Every time I stick my head out, things go straight to hell!"],
	["去睡一觉吧。", "Get some sleep."],
	["你打算怎么办？", "What are you gonna do?"],
	["我明天来办公室找你，这个烂摊子等到时候再说。", "I'll drop by the office tomorrow — we'll sort this mess out then."],
	["上车前往海洋大道的海景酒店。", "Get in the car and head to the Ocean View Hotel on Ocean Drive."],
	["穿过前门进入海景酒店。", "Walk through the front doors of the Ocean View Hotel."],
	["前往肯·罗森伯格的律师事务所。", "Head to Ken Rosenberg's law office."],
	["RAMPAGE! 街头暴走开始", "RAMPAGE! STARTED"],
	["暴走挑战失败，骷髅图标已在原位重新刷新。", "Rampage failed. The icon has respawned where it started."],
	["已放弃当前任务，可随时返回联系人光圈重新开启。", "Mission aborted. Return to the marker anytime to retry."],
	["请先完成当前剧情阶段后再开启特种车辆副业。", "Finish the current story objective before starting vehicle side jobs."],
	["TAXI DRIVER · 出租车拉客", "TAXI DRIVER"],
	["按 [CapsLock] 或 [Num+] 可随时收工 · 连续接送乘客奖金递增！", "Press [CapsLock] or [Num+] to toggle · Consecutive fares raise bonus!"],
	["VIGILANTE · 义警追缉", "VIGILANTE"],
	["锁定在逃罪犯并截停击毙 · 连胜等级悬赏递增！", "Hunt down and stop fleeing suspects · Streak increases payout!"],
	["PARAMEDIC · 急救医生", "PARAMEDIC"],
	["接送伤员返回就近医院 · 完成第 12 级永久解锁无限冲刺体力！", "Deliver patients to the nearest hospital · Level 12 unlocks infinite sprint!"],
	["FIREFIGHTER · 消防灭火", "FIREFIGHTER"],
	["火速驰援起火事故现场 · 按住鼠标左键喷射高压水炮灭火！", "Rush to burning vehicles · Hold [LMB] to spray the water cannon!"],
	["PIZZA BOY · 热披萨速递", "PIZZA BOY"],
	["每次限载 6 份 · 按 [Q/E] 侧视 + 鼠标左键向顾客投递，售罄回披萨店补货！", "Carry up to 6 pizzas · Hold [Q/E] + [LMB] to toss to customers, restock at the shop!"],
	["已结束当前特种车辆副业执勤。", "Vehicle side job ended."],
	["乘客遇袭身亡，正在为您改派下一单叫车点！", "Passenger killed! Reassigning next fare!"],
	["累计送达 100 位乘客 · 全城出租车永久解锁【喇叭液压弹跳增压】！", "100 fares complete · All taxis now have hydraulic horn boost!"],
	["误伤急救伤员，急救任务立即终止！", "You injured a patient — Paramedic mission ended!"],
	["急救第 12 级圆满达成 · 永久解锁【无限冲刺体力】+$35,000！", "Paramedic Level 12 complete · Infinite sprint unlocked +$35,000!"],
	["事故车辆未能及时扑灭已发生爆炸！", "The burning vehicle exploded before you extinguished it!"],
	["顾客遇袭受伤，披萨外送终止！", "Customer injured — Pizza Boy delivery ended!"],
	["披萨第 10 级圆满达成 · 永久解锁【生命值上限 150】+$5,000！", "Pizza Boy Level 10 complete · Max Health 150 unlocked +$5,000!"],
	["已连续达成 50 单街头交易！安全驶离警方追捕并下车即可正式激活樱桃波普雪糕厂资产！", "50 deals completed! Lose the cops and step out to activate the Cherry Popper asset!"],
	["已击落 VCPD 猎鹰探照灯直升机！", "VCPD Chopper shot down!"],
	["求购清单达成！", "Import List Complete!"],
	["海景酒店 (Ocean View Hotel)", "Ocean View Hotel"],
	["马里布俱乐部 (The Malibu Club)", "The Malibu Club"],
	["北角购物中心 (North Point Mall)", "North Point Mall"],
	["海星岛庄园 (Starfish Island)", "Starfish Island"],
	["阳光车行 (Sunshine Autos)", "Sunshine Autos"],
	["考夫曼出租车公司 (Kaufman Cabs)", "Kaufman Cabs"],
	["海曼纪念体育场 (Downtown)", "Hyman Memorial Stadium"],
	["埃斯科巴国际机场航站楼", "Escobar International Terminal"],
	["北角商场枪械店", "North Point Mall Ammu-Nation"],
	["北角商场五金店", "North Point Mall Hardware"],
	["华盛顿五金工具行", "Washington Hardware"],
	["小哈瓦那五金行", "Little Havana Hardware"],
	["市中心枪械店", "Downtown Ammu-Nation"],
	["海滩枪械店", "Ocean Beach Ammu-Nation"],
	["枪械展柜", "Weapon Display"],
	["防弹背心", "Body Armor"],
	["遥控手雷", "Remote Grenade"],
	["M60重机枪", "M60"],
	["M4 步枪", "M4"],
	[".357左轮", "Python"],
	["泵动喷子", "Chrome Shotgun"],
	["短管喷子", "Stubby Shotgun"],
	["栓动狙击", "Sniper Rifle"],
	["螺丝刀", "Screwdriver"],
	["棒球棍", "Baseball Bat"],
	["砍骨刀", "Meat Cleaver"],
	["开山刀", "Machete"],
	["武士刀", "Katana"],
	["催泪弹", "Tear Gas"],
	["燃烧瓶", "Molotov"],
	["喷火器", "Flamethrower"],
	["加特林", "Minigun"],
	["照相机", "Camera"],
	["引爆器", "Detonator"],
	["拳头", "Fists"],
	["指虎", "Brass Knuckles"],
	["球杆", "Golf Club"],
	["警棍", "Nightstick"],
	["短刀", "Knife"],
	["铁锤", "Hammer"],
	["电锯", "Chainsaw"],
	["手雷", "Grenade"],
	[" 发", " rds"],
	["罪恶海湾", "Vice Bay"],
]

const _DISTRICT_EN_MAP: Dictionary = {
	"海洋海滩": "Ocean Beach",
	"大洋海滩": "Ocean Beach",
	"华盛顿海滩": "Washington Beach",
	"罪恶角": "Vice Point",
	"海星岛": "Starfish Island",
	"虾岛": "Prawn Island",
	"市中心": "Downtown",
	"小海地": "Little Haiti",
	"小哈瓦那": "Little Havana",
	"罪恶港": "Viceport",
	"埃斯科巴国际机场": "Escobar International",
	"巴克斯特堡空军基地": "Fort Baxter Air Base",
	"叶影岛": "Leaf Links",
	"北角商场": "North Point Mall",
	"罪恶海湾": "Vice Bay",
	"海景酒店": "Ocean View Hotel",
	"极点俱乐部": "Pole Position Club",
	"3C 公寓": "Apartment 3C",
	"华盛顿警局总部": "Washington Beach Police Station",
	"马里布俱乐部": "The Malibu Club",
	"罗宾娜咖啡馆": "Cafe Robina",
	"北角大型购物中心": "North Point Mall",
	"室内靶场": "Ammu-Nation Shooting Range",
	"维赛迪庄园": "Vercetti Estate",
	"大腐败银行": "El Banco Corrupto Grande",
	"罗森伯格律师事务所": "Ken Rosenberg & Co.",
	"市中心音乐厅": "Downtown Concert Hall",
	"摇滚录音棚": "Love Fist Recording Studio",
	"油腻飞车手酒吧": "The Greasy Chopper",
	"小海地印钞厂办公室": "Print Works",
	"普莱特阿姨木屋": "Auntie Poulet's House",
	"考夫曼出租车调度室": "Kaufman Cabs",
	"电影厂摄影棚": "InterGlobal Films Studio",
	"虾岛制片厂": "InterGlobal Films",
	"海曼豪宅天台停机坪": "Hyman Condo Helipad",
	"VCN 新闻大厦天台": "VCN Building Rooftop",
	"市中心写字楼高层": "Downtown Office Rooftop",
}
var screen_fade_rect: ColorRect = null
var blood_splatter_overlay: BloodSplatterOverlay = null
var water_droplets_overlay: WaterDropletsOverlay = null
var _fade_timer: float = 0.0
var _fade_duration: float = 0.42
var _fade_tint: Color = Color(0.03, 0.02, 0.06, 0.92)
var _esc_was_down: bool = false
var _tab_was_down: bool = false


func _ready() -> void:
	_load_retro_fonts()
	_build_hud_tree()
	_connect_signals()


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
	GameState.district_changed.connect(_on_district_changed)
	GameState.banner_triggered.connect(_on_banner_triggered)
	GameState.radio_changed.connect(_on_radio_changed)
	GameState.screen_fade_requested.connect(_on_screen_fade_requested)
	GameState.help_message_pushed.connect(_on_help_message_pushed)
	GameState.subtitle_message_pushed.connect(_on_subtitle_message_pushed)
	GameState.mission_title_pushed.connect(_on_mission_title_pushed)
	GameState.vehicle_title_pushed.connect(_on_vehicle_title_pushed)
	GameState.settings_changed.connect(_on_settings_changed)
	_hud_lang = GameState.get_ui_lang()
	GameState.headshot_triggered.connect(trigger_screen_blood_splatter)


func trigger_screen_blood_splatter() -> void:
	if blood_splatter_overlay != null and is_instance_valid(blood_splatter_overlay):
		blood_splatter_overlay.spawn_droplets()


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
		_tab_was_down = Input.is_key_pressed(KEY_TAB)
		return
	if not visible:
		visible = true
	var real_dt: float = delta / maxf(Engine.time_scale, 0.05)

	var tab_down: bool = Input.is_key_pressed(KEY_TAB)
	if tab_down and not _tab_was_down:
		var pl_swap: PlayerController = GameState.player as PlayerController if (GameState.player != null and is_instance_valid(GameState.player)) else null
		if pl_swap != null:
			if pl_swap.has_pending_weapon_swap():
				pl_swap.confirm_pending_weapon_swap()
			elif not pl_swap.nearest_property.is_empty() or (not pl_swap.nearest_shop.is_empty() and PickupCatalog.STORE_CATALOGS.has(String(pl_swap.nearest_shop.get("id", "")))):
				pl_swap.execute_primary_b_interaction()
	_tab_was_down = tab_down
	if Input.is_action_just_pressed("map_toggle"):
		var fe_map: Node = get_node_or_null("/root/FrontendMenu")
		if fe_map != null and fe_map.has_method("open_pause_menu"):
			if not fe_map.has_method("can_accept_gameplay_pause") or bool(fe_map.call("can_accept_gameplay_pause")):
				fe_map.call("open_pause_menu", "map_direct")
		else:
			toggle_world_map(not world_map_open)

	var esc_down: bool = Input.is_key_pressed(KEY_ESCAPE)
	if esc_down and not _esc_was_down:
		if world_map_open:
			toggle_world_map(false)
		else:
			var fe_esc: Node = get_node_or_null("/root/FrontendMenu")
			if fe_esc != null and fe_esc.has_method("open_pause_menu"):
				if not fe_esc.has_method("can_accept_gameplay_pause") or bool(fe_esc.call("can_accept_gameplay_pause")):
					fe_esc.call("open_pause_menu", "resume")
	_esc_was_down = esc_down

	if _fade_timer > 0.0 and screen_fade_rect != null:
		_fade_timer = maxf(0.0, _fade_timer - real_dt)
		var f_ratio: float = _fade_timer / maxf(0.16, _fade_duration)
		var alpha_f: float = sin(clampf(f_ratio, 0.0, 1.0) * PI)
		screen_fade_rect.color = Color(_fade_tint.r, _fade_tint.g, _fade_tint.b, _fade_tint.a * alpha_f)
		screen_fade_rect.visible = _fade_timer > 0.0
	if blood_splatter_overlay != null and blood_splatter_overlay.has_active_droplets():
		blood_splatter_overlay.tick_droplets(real_dt)
	if water_droplets_overlay != null:
		water_droplets_overlay.tick_environment_spray(real_dt)

	_wanted_blink_clock += real_dt

	_update_top_right(real_dt)
	_update_prompts_and_objective(real_dt)
	_update_toasts_and_banners(real_dt)
	_update_stunt_letterbox(real_dt)

	var sight_mode: String = ""
	var shutter_flash: float = 0.0
	if GameState.player != null and is_instance_valid(GameState.player):
		if GameState.player.has_method("get_active_sight_mode"):
			sight_mode = String(GameState.player.call("get_active_sight_mode"))
		elif GameState.player.has_method("is_reticle_visible") and bool(GameState.player.call("is_reticle_visible")):
			sight_mode = "ring_sm"
		if GameState.player.has_method("get_camera_shutter_flash"):
			shutter_flash = float(GameState.player.call("get_camera_shutter_flash"))
	_reticle_alpha = move_toward(_reticle_alpha, 1.0 if sight_mode != "" else 0.0, real_dt * 12.0)
	var drawing_now: bool = (_reticle_alpha > 0.01 or shutter_flash > 0.004)
	if crosshair_node != null and (drawing_now or _was_drawing_crosshair):
		crosshair_node.modulate.a = 1.0 if shutter_flash > 0.004 else _reticle_alpha
		crosshair_node.queue_redraw()
	_was_drawing_crosshair = drawing_now


func toggle_world_map(open_state: bool) -> void:
	if open_state:
		var fe: Node = get_node_or_null("/root/FrontendMenu")
		if fe != null and fe.has_method("open_pause_menu"):
			if not fe.has_method("can_accept_gameplay_pause") or bool(fe.call("can_accept_gameplay_pause")):
				fe.call("open_pause_menu", "map_direct")
			return
	world_map_open = open_state
	GameState.world_map_open = world_map_open
	if world_map_overlay != null:
		world_map_overlay.visible = world_map_open
		if world_map_open:
			world_map_overlay.queue_redraw()
	GameState.call("_refresh_time_scale")
	AudioManager.play_sfx("ui_select", -7.0, 1.04 if world_map_open else 0.94)
	if DisplayServer.get_name() != "headless":
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if world_map_open else Input.MOUSE_MODE_CAPTURED)


func _build_hud_tree() -> void:
	# 1. 左下角圆形雷达
	radar_container = Control.new()
	radar_container.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	radar_container.position = Vector2(44.0, -244.0)
	radar_container.size = Vector2(214.0, 214.0)
	radar_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(radar_container)

	radar = MinimapRadar.new()
	radar.position = Vector2.ZERO
	radar.size = Vector2(214.0, 214.0)
	radar_container.add_child(radar)

	# 2. 右上角玩家信息与时间区（天蓝 24h 时钟 / 8 位绿钞 / 银灰护甲+粉红心形血量 / 6 枚右起通缉星 / 蓝粉透明窗武器框）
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

	stars_row = HBoxContainer.new()
	stars_row.position = Vector2(26.0, 95.0)
	stars_row.size = Vector2(190.0, 30.0)
	stars_row.alignment = BoxContainer.ALIGNMENT_END
	stars_row.add_theme_constant_override("separation", 3)
	stars_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stars_row.visible = true
	player_info_root.add_child(stars_row)

	var star_tex: Texture2D = VCAssetLoader.load_texture("res://assets/vc/hud/icons/T_hud_StarIcon_BC.png")
	var star_outline_tex: Texture2D = VCAssetLoader.load_texture("res://assets/vc/hud/icons/T_hud_StarIcon_Outline_BC.png")
	star_fill_rects.clear()
	for _si: int in range(6):
		var s_box := Control.new()
		s_box.custom_minimum_size = Vector2(28.0, 28.0)
		s_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sf := TextureRect.new()
		sf.position = Vector2.ZERO
		sf.size = Vector2(28.0, 28.0)
		sf.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sf.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sf.texture = star_tex
		sf.modulate = Color(0.11, 0.22, 0.34, 0.88)
		s_box.add_child(sf)
		if star_outline_tex != null:
			var so := TextureRect.new()
			so.position = Vector2.ZERO
			so.size = Vector2(28.0, 28.0)
			so.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			so.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			so.texture = star_outline_tex
			so.modulate = Color(0.0, 0.0, 0.0, 1.0)
			s_box.add_child(so)
		stars_row.add_child(s_box)
		star_fill_rects.append(sf)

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

	weapon_ammo_label = Label.new()
	weapon_ammo_label.position = Vector2(4.0, 88.0)
	weapon_ammo_label.size = Vector2(113.0, 28.0)
	weapon_ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	weapon_ammo_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if _font_num != null:
		weapon_ammo_label.add_theme_font_override("font", _font_num)
	weapon_ammo_label.add_theme_font_size_override("font_size", 18)
	weapon_ammo_label.add_theme_color_override("font_color", Color(0.95, 0.78, 0.98, 1.0))
	weapon_ammo_label.add_theme_constant_override("outline_size", 5)
	weapon_ammo_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	weapon_card_panel.add_child(weapon_ammo_label)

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

	media_level_row = HBoxContainer.new()
	media_level_row.position = Vector2(36.0, 174.0)
	media_level_row.size = Vector2(314.0, 32.0)
	media_level_row.alignment = BoxContainer.ALIGNMENT_END
	media_level_row.add_theme_constant_override("separation", 10)
	media_level_row.visible = false
	player_info_root.add_child(media_level_row)

	media_level_title_label = Label.new()
	media_level_title_label.text = "MEDIA"
	_style_vc_hud_number(media_level_title_label, Color(0.980, 0.620, 0.860, 1.0), 22)
	media_level_row.add_child(media_level_title_label)

	media_level_val_label = Label.new()
	media_level_val_label.text = "0"
	_style_vc_hud_number(media_level_val_label, Color(0.980, 0.620, 0.860, 1.0), 24)
	media_level_row.add_child(media_level_val_label)

	mission_meter_row = HBoxContainer.new()
	mission_meter_row.position = Vector2(12.0, 174.0)
	mission_meter_row.size = Vector2(338.0, 30.0)
	mission_meter_row.alignment = BoxContainer.ALIGNMENT_END
	mission_meter_row.add_theme_constant_override("separation", 10)
	mission_meter_row.visible = false
	player_info_root.add_child(mission_meter_row)

	mission_meter_title_label = Label.new()
	mission_meter_title_label.text = "CHAOS"
	_style_vc_hud_number(mission_meter_title_label, Color(0.380, 0.757, 0.969, 1.0), 22)
	mission_meter_row.add_child(mission_meter_title_label)

	var meter_frame := ColorRect.new()
	meter_frame.custom_minimum_size = Vector2(124.0, 18.0)
	meter_frame.color = Color(0.0, 0.0, 0.0, 0.95)
	mission_meter_row.add_child(meter_frame)

	mission_meter_bar_bg = ColorRect.new()
	mission_meter_bar_bg.position = Vector2(2.0, 2.0)
	mission_meter_bar_bg.size = Vector2(120.0, 14.0)
	mission_meter_bar_bg.color = Color(0.14, 0.24, 0.34, 0.92)
	meter_frame.add_child(mission_meter_bar_bg)

	mission_meter_bar_fill = ColorRect.new()
	mission_meter_bar_fill.position = Vector2(2.0, 2.0)
	mission_meter_bar_fill.size = Vector2(60.0, 14.0)
	mission_meter_bar_fill.color = Color(0.380, 0.757, 0.969, 1.0)
	meter_frame.add_child(mission_meter_bar_fill)

	mission_counter_row = HBoxContainer.new()
	mission_counter_row.position = Vector2(12.0, 206.0)
	mission_counter_row.size = Vector2(338.0, 30.0)
	mission_counter_row.alignment = BoxContainer.ALIGNMENT_END
	mission_counter_row.add_theme_constant_override("separation", 10)
	mission_counter_row.visible = false
	player_info_root.add_child(mission_counter_row)

	mission_counter_title_label = Label.new()
	mission_counter_title_label.text = "SCORE"
	_style_vc_hud_number(mission_counter_title_label, Color(0.980, 0.780, 0.320, 1.0), 22)
	mission_counter_row.add_child(mission_counter_title_label)

	mission_counter_val_label = Label.new()
	mission_counter_val_label.text = "0"
	_style_vc_hud_number(mission_counter_val_label, Color(0.980, 0.780, 0.320, 1.0), 24)
	mission_counter_row.add_child(mission_counter_val_label)

	sunshine_race_panel = Control.new()
	sunshine_race_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	sunshine_race_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sunshine_race_panel.visible = false
	add_child(sunshine_race_panel)
	var sr_vb := VBoxContainer.new()
	sr_vb.position = Vector2(360.0, 628.0)
	sr_vb.size = Vector2(880.0, 232.0)
	sr_vb.alignment = BoxContainer.ALIGNMENT_END
	sr_vb.add_theme_constant_override("separation", 6)
	sr_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sunshine_race_panel.add_child(sr_vb)
	sunshine_race_title_label = Label.new()
	if _font_script != null:
		sunshine_race_title_label.add_theme_font_override("font", _font_script)
	sunshine_race_title_label.add_theme_font_size_override("font_size", 42)
	sunshine_race_title_label.add_theme_color_override("font_color", Color(1.0, 0.48, 0.84, 1.0))
	sunshine_race_title_label.add_theme_constant_override("outline_size", 7)
	sunshine_race_title_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	sunshine_race_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sr_vb.add_child(sunshine_race_title_label)
	sunshine_race_body_label = Label.new()
	sunshine_race_body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sunshine_race_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if _font_help != null:
		sunshine_race_body_label.add_theme_font_override("font", _font_help)
	sunshine_race_body_label.add_theme_font_size_override("font_size", 22)
	sunshine_race_body_label.add_theme_color_override("font_color", Color(0.95, 0.96, 0.98, 1.0))
	sunshine_race_body_label.add_theme_constant_override("outline_size", 6)
	sunshine_race_body_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	sr_vb.add_child(sunshine_race_body_label)

	# 3. 左上角半透明纯黑直角帮助框（无圆角、无彩色霓虹边框）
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

	# 4. 底部居中无框黑色描边字幕（对白 / 任务目标提示）
	subtitle_label = Label.new()
	subtitle_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	subtitle_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	subtitle_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	subtitle_label.offset_left = -480.0
	subtitle_label.offset_right = 480.0
	subtitle_label.offset_top = -74.0
	subtitle_label.offset_bottom = -28.0
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _font_help != null:
		subtitle_label.add_theme_font_override("font", _font_help)
	subtitle_label.add_theme_font_size_override("font_size", 20)
	subtitle_label.add_theme_color_override("font_color", Color(0.96, 0.96, 0.96, 1.0))
	subtitle_label.add_theme_constant_override("outline_size", 5)
	subtitle_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.98))
	subtitle_label.visible = false
	add_child(subtitle_label)

	# 5. 顶部居中无框车载电台台标与金黄调频字样
	radio_panel = PanelContainer.new()
	radio_panel_style = StyleBoxFlat.new()
	radio_panel_style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	radio_panel_style.border_color = Color(0.0, 0.0, 0.0, 0.0)
	radio_panel.add_theme_stylebox_override("panel", radio_panel_style)
	radio_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	radio_panel.position = Vector2(-180.0, 32.0)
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
	radio_logo_shadow_rect.size = Vector2(96.0, 96.0)
	radio_logo_shadow_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	radio_logo_shadow_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	radio_logo_shadow_rect.modulate = Color(0.0, 0.0, 0.0, 0.88)
	radio_logo_shadow_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo_wrap.add_child(radio_logo_shadow_rect)

	radio_logo_rect = TextureRect.new()
	radio_logo_rect.position = Vector2.ZERO
	radio_logo_rect.size = Vector2(96.0, 96.0)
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

	# 6. 右下角手写体街区名、载具名与任务名（纯描边斜体书法，无仪表框）
	district_box = VBoxContainer.new()
	district_box.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	district_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	district_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	district_box.offset_left = -460.0
	district_box.offset_right = -36.0
	district_box.offset_top = -104.0
	district_box.offset_bottom = -32.0
	district_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	district_box.visible = false
	add_child(district_box)

	district_title_label = Label.new()
	district_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if _font_script != null:
		district_title_label.add_theme_font_override("font", _font_script)
	district_title_label.add_theme_font_size_override("font_size", 48)
	district_title_label.add_theme_color_override("font_color", Color(0.38, 0.78, 0.96, 1.0))
	district_title_label.add_theme_constant_override("outline_size", 8)
	district_title_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	district_title_label.add_theme_constant_override("shadow_offset_x", 3)
	district_title_label.add_theme_constant_override("shadow_offset_y", 3)
	district_title_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	district_box.add_child(district_title_label)

	vehicle_title_label = Label.new()
	vehicle_title_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	vehicle_title_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	vehicle_title_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	vehicle_title_label.offset_left = -460.0
	vehicle_title_label.offset_right = -36.0
	vehicle_title_label.offset_top = -164.0
	vehicle_title_label.offset_bottom = -96.0
	vehicle_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vehicle_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _font_script != null:
		vehicle_title_label.add_theme_font_override("font", _font_script)
	vehicle_title_label.add_theme_font_size_override("font_size", 46)
	vehicle_title_label.add_theme_color_override("font_color", Color(0.42, 0.90, 0.52, 1.0))
	vehicle_title_label.add_theme_constant_override("outline_size", 8)
	vehicle_title_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	vehicle_title_label.add_theme_constant_override("shadow_offset_x", 3)
	vehicle_title_label.add_theme_constant_override("shadow_offset_y", 3)
	vehicle_title_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	vehicle_title_label.visible = false
	add_child(vehicle_title_label)

	mission_title_label = Label.new()
	mission_title_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	mission_title_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	mission_title_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	mission_title_label.offset_left = -580.0
	mission_title_label.offset_right = -36.0
	mission_title_label.offset_top = -226.0
	mission_title_label.offset_bottom = -152.0
	mission_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	mission_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _font_script != null:
		mission_title_label.add_theme_font_override("font", _font_script)
	mission_title_label.add_theme_font_size_override("font_size", 52)
	mission_title_label.add_theme_color_override("font_color", Color(0.95, 0.72, 0.18, 1.0))
	mission_title_label.add_theme_constant_override("outline_size", 9)
	mission_title_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	mission_title_label.add_theme_constant_override("shadow_offset_x", 3)
	mission_title_label.add_theme_constant_override("shadow_offset_y", 3)
	mission_title_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	mission_title_label.visible = false
	add_child(mission_title_label)

	# 7. 屏幕中央任务结算 / 收集里程碑大字横幅（Pricedown 粗黑描边重投影）
	banner_box = VBoxContainer.new()
	banner_box.set_anchors_preset(Control.PRESET_CENTER)
	banner_box.position = Vector2(-380.0, -140.0)
	banner_box.custom_minimum_size = Vector2(760.0, 120.0)
	banner_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner_box.visible = false
	add_child(banner_box)

	banner_title_label = Label.new()
	banner_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _font_num != null:
		banner_title_label.add_theme_font_override("font", _font_num)
	banner_title_label.add_theme_font_size_override("font_size", 54)
	banner_title_label.add_theme_constant_override("outline_size", 10)
	banner_title_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.98))
	banner_title_label.add_theme_constant_override("shadow_offset_x", 4)
	banner_title_label.add_theme_constant_override("shadow_offset_y", 4)
	banner_title_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	banner_box.add_child(banner_title_label)

	banner_sub_label = Label.new()
	banner_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _font_num != null:
		banner_sub_label.add_theme_font_override("font", _font_num)
	banner_sub_label.add_theme_font_size_override("font_size", 30)
	banner_sub_label.add_theme_color_override("font_color", Color(0.95, 0.76, 0.24, 1.0))
	banner_sub_label.add_theme_constant_override("outline_size", 7)
	banner_sub_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.96))
	banner_box.add_child(banner_sub_label)

	wasted_status_label = Label.new()
	wasted_status_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	wasted_status_label.offset_left = -420.0
	wasted_status_label.offset_top = -132.0
	wasted_status_label.offset_right = -56.0
	wasted_status_label.offset_bottom = -42.0
	wasted_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	wasted_status_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	wasted_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _font_num != null:
		wasted_status_label.add_theme_font_override("font", _font_num)
	wasted_status_label.add_theme_font_size_override("font_size", 62)
	wasted_status_label.add_theme_color_override("font_color", Color(0.56, 0.72, 0.88, 1.0))
	wasted_status_label.add_theme_constant_override("outline_size", 8)
	wasted_status_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.96))
	wasted_status_label.add_theme_constant_override("shadow_offset_x", 4)
	wasted_status_label.add_theme_constant_override("shadow_offset_y", 4)
	wasted_status_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	wasted_status_label.z_index = 46
	wasted_status_label.visible = false
	add_child(wasted_status_label)

	respawn_fade_rect = ColorRect.new()
	respawn_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	respawn_fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	respawn_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	respawn_fade_rect.z_index = 48
	respawn_fade_rect.visible = false
	add_child(respawn_fade_rect)

	# 8. 武器准星与瞄具画布
	crosshair_node = CrosshairCanvas.new()
	crosshair_node.set_anchors_preset(Control.PRESET_FULL_RECT)
	crosshair_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crosshair_node.z_index = 45
	(crosshair_node as CrosshairCanvas).hud_owner = self
	add_child(crosshair_node)

	# 9. 过场与特技飞跃电影纯黑遮幅黑边
	stunt_top_bar = ColorRect.new()
	stunt_top_bar.size = Vector2(1600.0, 38.0)
	stunt_top_bar.color = Color(0.0, 0.0, 0.0, 1.0)
	stunt_top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stunt_top_bar.visible = false
	add_child(stunt_top_bar)

	stunt_bot_bar = ColorRect.new()
	stunt_bot_bar.position = Vector2(0.0, 862.0)
	stunt_bot_bar.size = Vector2(1600.0, 38.0)
	stunt_bot_bar.color = Color(0.0, 0.0, 0.0, 1.0)
	stunt_bot_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stunt_bot_bar.visible = false
	add_child(stunt_bot_bar)

	if subtitle_label != null:
		move_child(subtitle_label, get_child_count() - 1)

	cutscene_splash_rect = ColorRect.new()
	cutscene_splash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	cutscene_splash_rect.color = Color(0.0, 0.0, 0.0, 1.0)
	cutscene_splash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cutscene_splash_rect.z_index = 44
	cutscene_splash_rect.visible = false
	add_child(cutscene_splash_rect)

	cutscene_splash_label = Label.new()
	cutscene_splash_label.anchor_left = 0.03
	cutscene_splash_label.anchor_right = 0.93
	cutscene_splash_label.anchor_top = 0.75
	cutscene_splash_label.anchor_bottom = 0.82
	cutscene_splash_label.offset_left = 0.0
	cutscene_splash_label.offset_right = 0.0
	cutscene_splash_label.offset_top = 0.0
	cutscene_splash_label.offset_bottom = 0.0
	cutscene_splash_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cutscene_splash_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cutscene_splash_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _font_script != null:
		cutscene_splash_label.add_theme_font_override("font", _font_script)
	cutscene_splash_label.add_theme_font_size_override("font_size", 38)
	cutscene_splash_label.add_theme_color_override("font_color", Color(0.96, 0.96, 0.96, 1.0))
	cutscene_splash_label.add_theme_constant_override("shadow_offset_x", 2)
	cutscene_splash_label.add_theme_constant_override("shadow_offset_y", 2)
	cutscene_splash_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	cutscene_splash_rect.add_child(cutscene_splash_label)

	# 10. 全屏地图覆盖层与转场黑幕
	world_map_overlay = WorldMapOverlay.new()
	world_map_overlay.hud_owner = self
	world_map_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	world_map_overlay.visible = false
	add_child(world_map_overlay)

	blood_splatter_overlay = BloodSplatterOverlay.new()
	blood_splatter_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	blood_splatter_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	blood_splatter_overlay.visible = false
	add_child(blood_splatter_overlay)

	water_droplets_overlay = WaterDropletsOverlay.new()
	water_droplets_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	water_droplets_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	water_droplets_overlay.visible = false
	add_child(water_droplets_overlay)

	screen_fade_rect = ColorRect.new()
	screen_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen_fade_rect.color = Color(0.03, 0.02, 0.06, 0.0)
	screen_fade_rect.visible = false
	add_child(screen_fade_rect)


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


func _update_top_right(_delta: float) -> void:
	var ui_blocked: bool = GameState.is_ui_blocking_input()
	if player_info_root != null:
		player_info_root.visible = not ui_blocked
	if radar_container != null:
		radar_container.visible = (not ui_blocked) and (GameState.active_interior_id == "")
	if district_box != null and ui_blocked:
		district_box.visible = false
	if ui_blocked:
		return

	clock_label.text = GameState.format_clock_text()
	cash_label.text = "$%08d" % maxi(0, GameState.cash)

	var stars: int = clampi(GameState.wanted_level, 0, 6)
	var prob_mode: bool = (stars == 0 and GameState.wanted_probation_timer > 0.0 and GameState.wanted_probation_stars > 0)
	var disp_stars: int = clampi(GameState.wanted_probation_stars, 0, 6) if prob_mode else stars
	stars_row.visible = true
	var unlit_col := Color(0.11, 0.22, 0.34, 0.88)
	var blink_dim: bool = (disp_stars > 0) and (GameState.wanted_flashing or prob_mode) and (fmod(_wanted_blink_clock, 0.44) >= 0.24)
	var lit_col := (Color(0.11, 0.22, 0.34, 0.65) if prob_mode else Color(0.24, 0.48, 0.70, 1.0)) if blink_dim else Color(0.455, 0.808, 1.0, 0.90 if prob_mode else 1.0)
	for idx_s: int in range(6):
		var star_rank_from_right: int = 6 - idx_s
		star_fill_rects[idx_s].modulate = lit_col if (star_rank_from_right <= disp_stars) else unlit_col

	if mission_timer_row != null:
		var m_sec: float = GameState.active_mission_timer
		mission_timer_row.visible = (m_sec >= 0.0)
		if m_sec >= 0.0:
			mission_timer_title_label.text = _localize_hud_tag("TIME")
			var tot_s: int = maxi(0, int(ceilf(m_sec)))
			var mm_i: int = tot_s / 60
			var ss_i: int = tot_s % 60
			mission_timer_val_label.text = "%02d:%02d" % [mm_i, ss_i]
			var urgent: bool = (tot_s <= 10 and (int(_wanted_blink_clock * 4.0) % 2 == 0))
			var t_col := Color(1.0, 0.34, 0.36, 1.0) if urgent else Color(0.380, 0.757, 0.969, 1.0)
			mission_timer_val_label.add_theme_color_override("font_color", t_col)

	if media_level_row != null:
		var show_media: bool = GameState.show_chase_stat_cheat and stars >= 2 and GameState.active_mission_meter_ratio < 0.0
		media_level_row.visible = show_media
		if show_media:
			media_level_title_label.text = _localize_hud_tag("MEDIA")
			var media_pts: int = int(roundf(GameState.wanted_heat * 2.4))
			media_level_val_label.text = str(media_pts)

	if mission_meter_row != null:
		var show_meter: bool = (GameState.active_mission_meter_ratio >= 0.0 and GameState.active_mission_meter_label != "")
		mission_meter_row.visible = show_meter
		if show_meter:
			var m_col: Color = GameState.active_mission_meter_color
			var m_rat: float = clampf(GameState.active_mission_meter_ratio, 0.0, 1.0)
			mission_meter_title_label.text = _localize_hud_tag(GameState.active_mission_meter_label)
			mission_meter_title_label.add_theme_color_override("font_color", m_col)
			mission_meter_bar_bg.color = Color(m_col.r * 0.28, m_col.g * 0.28, m_col.b * 0.28, 0.92)
			mission_meter_bar_fill.color = m_col
			mission_meter_bar_fill.size.x = roundf(120.0 * m_rat)

	if mission_counter_row != null:
		var show_cnt: bool = (GameState.active_mission_counter_label != "" and GameState.active_mission_counter_text != "")
		mission_counter_row.visible = show_cnt
		if show_cnt:
			mission_counter_row.position.y = 206.0 if (mission_meter_row != null and mission_meter_row.visible) else 174.0
			mission_counter_title_label.text = _localize_hud_tag(GameState.active_mission_counter_label)
			mission_counter_val_label.text = GameState.active_mission_counter_text

	if sunshine_race_panel != null:
		sunshine_race_panel.visible = GameState.sunshine_race_selector_open
		if GameState.sunshine_race_selector_open:
			var sr_ids: Array[String] = [
				"sunshine_race_1", "sunshine_race_2", "sunshine_race_3",
				"sunshine_race_4", "sunshine_race_5", "sunshine_street_race",
			]
			var sr_titles_zh: Array[String] = [
				"1/6 · 极限终端 (TERMINAL VELOCITY)",
				"2/6 · 海洋大道 (OCEAN DRIVE)",
				"3/6 · 边界狂飙 (BORDER RUN)",
				"4/6 · 首府巡游 (CAPITAL CRUISE)",
				"5/6 · 全岛巡回 (TOUR!)",
				"6/6 · 罪城耐力赛 (V.C. ENDURANCE)",
			]
			var sr_titles_en: Array[String] = [
				"1/6 · TERMINAL VELOCITY",
				"2/6 · OCEAN DRIVE",
				"3/6 · BORDER RUN",
				"4/6 · CAPITAL CRUISE",
				"5/6 · TOUR!",
				"6/6 · V.C. ENDURANCE",
			]
			var sr_meta: Array[Dictionary] = [
				{"km": "1.748", "mi": "1.100", "fee": 100, "reward": 400, "cps": 24},
				{"km": "2.659", "mi": "1.652", "fee": 500, "reward": 2000, "cps": 26},
				{"km": "3.001", "mi": "1.926", "fee": 1000, "reward": 4000, "cps": 30},
				{"km": "3.924", "mi": "2.438", "fee": 2000, "reward": 8000, "cps": 48},
				{"km": "4.603", "mi": "2.860", "fee": 5000, "reward": 20000, "cps": 50},
				{"km": "9.721", "mi": "6.100", "fee": 10000, "reward": 40000, "cps": 113},
			]
			var s_idx: int = clampi(GameState.sunshine_race_selector_idx, 0, 5)
			var m_d: Dictionary = sr_meta[s_idx]
			var best_s: int = int(GameState.street_race_best_sec.get(sr_ids[s_idx], 0))
			if _hud_lang == "en":
				var best_en: String = ("%02d:%02d" % [best_s / 60, best_s % 60]) if best_s > 0 else "No Record"
				sunshine_race_title_label.text = "SUNSHINE AUTOS STREET RACES\n" + sr_titles_en[s_idx]
				sunshine_race_body_label.text = (
					"Distance: %s km (%s mi) · Checkpoints: %d\nEntry Fee: $%d    Prize: $%d    Best Time: %s\n\n[A / D] or [← / →] Switch Track\n[Enter / Space] Pay Entry & Start    [F / Backspace] Exit"
					% [String(m_d["km"]), String(m_d["mi"]), int(m_d["cps"]), int(m_d["fee"]), int(m_d["reward"]), best_en]
				)
			else:
				var best_txt: String = ("%02d:%02d" % [best_s / 60, best_s % 60]) if best_s > 0 else "暂无纪录"
				sunshine_race_title_label.text = "SUNSHINE AUTOS 地下赛事路线板\n" + sr_titles_zh[s_idx]
				sunshine_race_body_label.text = (
					"赛道里程：%s km (%s mi) · 检查点：%d 处\n报名费：$%d　　冠军奖金：$%d　　个人最快：%s\n\n[A / D] 或 [← / →] 切换赛道地图\n[Enter / 空格] 缴纳报名费立即发车　　[F / Backspace] 离开展板"
					% [String(m_d["km"]), String(m_d["mi"]), int(m_d["cps"]), int(m_d["fee"]), int(m_d["reward"]), best_txt]
				)

	if GameState.player != null and is_instance_valid(GameState.player):
		var pl: PlayerController = GameState.player as PlayerController
		var hp_i: int = clampi(int(ceilf(pl.hp)), 0, 999)
		var low_hp_hide: bool = (hp_i > 0 and hp_i < 10 and (int(_wanted_blink_clock * 5.0) % 2 == 1))
		hp_num_label.text = "%03d" % hp_i
		hp_num_label.modulate.a = 0.15 if low_hp_hide else 1.0
		if hp_icon_rect != null:
			hp_icon_rect.modulate.a = 0.15 if low_hp_hide else 1.0

		var arm_i: int = clampi(int(ceilf(pl.armor)), 0, 999)
		armor_group.visible = (arm_i > 0)
		if arm_i > 0:
			armor_num_label.text = "%03d" % arm_i

		var wcfg: Dictionary = WeaponSystem.WEAPONS[pl.weapon_index]
		var wid: String = String(wcfg.get("id", "fists"))
		var icon_file: String = String(VC_WEAPON_ICON_FILES.get(wid, "T_hud_fist_BC.png"))
		var w_tex: Texture2D = VCAssetLoader.load_texture("res://assets/vc/hud/weapons/" + icon_file)
		if w_tex != null and weapon_icon_rect != null:
			weapon_icon_rect.texture = w_tex
		var w_cat: String = String(wcfg.get("category", ""))
		var clip_sz: int = int(wcfg.get("clip_size", 1))
		if w_cat in ["melee", "utility"] or wid in ["fists", "detonator"]:
			weapon_ammo_label.text = ""
		elif pl.is_reloading:
			weapon_ammo_label.text = "RELOAD" if _hud_lang == "en" else "装填"
		elif clip_sz <= 1:
			weapon_ammo_label.text = "%d" % (pl.clip_ammo[pl.weapon_index] + pl.reserve_ammo[pl.weapon_index])
		else:
			weapon_ammo_label.text = "%d-%d" % [pl.reserve_ammo[pl.weapon_index], pl.clip_ammo[pl.weapon_index]]


func _format_help_bbcode(raw_text: String) -> String:
	if raw_text.contains("[color="):
		return raw_text
	var out: String = raw_text
	for token: String in ["[B]", "[F]", "[E]", "[Tab]", "[CapsLock]", "[Space]", "[空格 Space]", "[空格]"]:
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
	if _timed_help_timer > 0.0:
		_help_box_alpha = 1.0


func _on_subtitle_message_pushed(text: String, duration: float) -> void:
	_timed_subtitle_text = text
	var has_any: bool = (text != "" or GameState.active_subtitle_en_text != "")
	_timed_subtitle_en = GameState.active_subtitle_en_text if has_any else ""
	_timed_subtitle_timer = maxf(0.0, duration) if has_any else 0.0


func _resolve_timed_subtitle_text() -> String:
	if _hud_lang == "en":
		if _timed_subtitle_en != "":
			return _localize_hud_text(_timed_subtitle_en)
		return _localize_hud_text(_timed_subtitle_text)
	return _timed_subtitle_text


func _localize_hud_tag(raw_tag: String) -> String:
	var key: String = raw_tag.strip_edges().to_upper()
	if _hud_lang == "en":
		return raw_tag
	if _HUD_TAG_ZH.has(key):
		return String(_HUD_TAG_ZH[key])
	return raw_tag


const _HUD_REGEX_EN: Array = [
	["^独特特技飞跃奖励！(\\$\\d+)$", "UNIQUE STUNT BONUS! $1"],
	["^已完成\\s*(\\d+)\\s*/\\s*(\\d+)\\s*处独特特技飞跃$", "Completed $1 / $2 Unique Stunt Jumps"],
	["^此处独特特技飞跃点此前已完成\\s*\\((\\d+)\\s*/\\s*(\\d+)\\)。$", "Unique Stunt Jump already completed ($1 / $2)."],
	["^已换上装束：(.+)$", "Outfit changed: $1"],
	["^该商业资产当前尚未对外挂牌出售。$", "This property is not currently for sale."],
	["^双轮平衡行驶奖：(\\$\\d+)\\s+距离：([0-9.]+)m\\s+时间：([0-9.]+)s$", "Two-Wheels Bonus: $1  Distance: $2m  Time: $3s"],
	["^好市民奖：协助巡警制服嫌犯，获得奖金 \\$50！$", "Good Citizen Bonus: Assisted police, earned __USD__50!"],
	["^现金不足！参加【(.+?)】需要缴纳报名费 (\\$\\d+)。$", "Not enough cash! Entering [$1] requires $2."],
	["^靶场神射挑战达成！已永久解锁【全枪械极速换弹】特技！$", "Shooting Range passed! Fast Reload unlocked permanently!"],
	["^门口停有考夫曼复赛专车：登上出租车并按 \\[喇叭键 H / Shift\\]（车费 \\$9）即可直返【(.+?)】起点。$", "Kaufman replay cab outside: enter and press [H / LShift] (__USD__9) to return to [$1]."],
	["^已抵达【(.+?)】任务起点（-\\$9）。$", "Arrived at [$1] mission start (-__USD__9)."],
	["^按 \\[H / 左Shift\\] 鸣笛支付 \\$9 车费直返【(.+?)】任务起点$", "Press [H / LShift] to honk (__USD__9) and return to [$1] start"],
	["^车门已上锁！$", "Door locked!"],
	["^按 \\[color=#dbffdb\\]\\[CapsLock\\]\\[/color\\] 或 \\[color=#dbffdb\\]\\[Num\\+\\]\\[/color\\] 开启或关闭出租车任务。$", "Press [color=#dbffdb][CapsLock][/color] or [color=#dbffdb][Num+][/color] to toggle Taxi Driver missions."],
	["^按 \\[color=#dbffdb\\]\\[CapsLock\\]\\[/color\\] 或 \\[color=#dbffdb\\]\\[Num\\+\\]\\[/color\\] 开启或关闭义警任务。$", "Press [color=#dbffdb][CapsLock][/color] or [color=#dbffdb][Num+][/color] to toggle Vigilante missions."],
	["^按 \\[color=#dbffdb\\]\\[CapsLock\\]\\[/color\\] 或 \\[color=#dbffdb\\]\\[Num\\+\\]\\[/color\\] 开启或关闭医护任务。$", "Press [color=#dbffdb][CapsLock][/color] or [color=#dbffdb][Num+][/color] to toggle Paramedic missions."],
	["^按 \\[color=#dbffdb\\]\\[CapsLock\\]\\[/color\\] 或 \\[color=#dbffdb\\]\\[Num\\+\\]\\[/color\\] 开启或关闭消防车任务。$", "Press [color=#dbffdb][CapsLock][/color] or [color=#dbffdb][Num+][/color] to toggle Firefighter missions."],
	["^按 \\[color=#dbffdb\\]\\[CapsLock\\]\\[/color\\] 或 \\[color=#dbffdb\\]\\[Num\\+\\]\\[/color\\] 开启或关闭披萨派送任务。$", "Press [color=#dbffdb][CapsLock][/color] or [color=#dbffdb][Num+][/color] to toggle Pizza Boy missions."],
	["^按 \\[CapsLock\\] 或 \\[Num\\+\\] 开启或关闭出租车任务。$", "Press [CapsLock] or [Num+] to toggle Taxi Driver missions."],
	["^按 \\[CapsLock\\] 或 \\[Num\\+\\] 开启或关闭义警任务。$", "Press [CapsLock] or [Num+] to toggle Vigilante missions."],
	["^按 \\[CapsLock\\] 或 \\[Num\\+\\] 开启或关闭医护任务。$", "Press [CapsLock] or [Num+] to toggle Paramedic missions."],
	["^按 \\[CapsLock\\] 或 \\[Num\\+\\] 开启或关闭消防车任务。$", "Press [CapsLock] or [Num+] to toggle Firefighter missions."],
	["^按 \\[CapsLock\\] 或 \\[Num\\+\\] 开启或关闭披萨派送任务。$", "Press [CapsLock] or [Num+] to toggle Pizza Boy missions."],
	["^当前防弹护甲已满，无需重复购买。$", "Body armor is already full."],
	["^您已拥有此款冷兵器。$", "You already own this melee weapon."],
	["^任务中无法保存游戏。$", "Cannot save during a mission."],
	["^游戏进度已保存，生命值已恢复。$", "Game saved. Health restored."],
	["^摩托翘头特技：(\\d+)\\s*秒\\s*\\(([0-9.]+)\\s*米\\)\\s*奖金\\s*(\\$\\d+)$", "Wheelie Stunt: $1s ($2m)  Bonus $3"],
	["^前轮滑行特技：(\\d+)\\s*秒\\s*\\(([0-9.]+)\\s*米\\)\\s*奖金\\s*(\\$\\d+)$", "Stoppie Stunt: $1s ($2m)  Bonus $3"],
	["^(.+?)：(\\$\\d+)\\s+距离：([0-9.]+)m\\s+高度：([0-9.]+)m\\s+空翻：(\\d+)\\s+旋转：(\\d+)°$", "$1: $2  Dist: $3m  Height: $4m  Flips: $5  Rotation: $6°"],
	["^车载点火炸弹已上膛！请下车撤离，下次有人拉开车门启动引擎即刻引爆。$", "Car bomb armed! Exit the vehicle; it will detonate on next ignition."],
	["^长途巴士站乘客登车：车费 \\+\\$5（当前载客 (\\d+) 人）$", "Coach passenger boarded: +__USD__5 fare ($1 onboard)"],
	["^雪糕车售卖音乐 \\(icecream_tune\\) 已开启：在街边停稳即可招揽路人上前交易，满 50 单后安全下车即可激活雪糕厂资产。$", "Ice cream jingle ON: stop curbside to sell to customers (50 deals unlocks the asset)."],
	["^雪糕车售卖音乐已关闭。$", "Ice cream jingle OFF."],
	["^需先购置该处公寓资产方可使用私人天台升降梯。$", "Purchase this apartment first to use the private rooftop elevator."],
	["^私人包厢演出进行中（资产目标消费 (\\$\\d+) / \\$300，按 \\[F\\] 离开包厢）。$", "Private dance in progress (asset goal $1 / __USD__300, press [F] to leave)."],
	["^私人包厢演出进行中（每 5 秒打赏 \\$5，按 \\[F\\] 离开包厢）。$", "Private dance in progress (__USD__5 per 5s, press [F] to leave)."],
	["^私人包厢演出进行中（后排老板专属贵宾室已开放，按 \\[F\\] 离开包厢）。$", "Private dance in progress (back-room VIP lounge unlocked, press [F] to leave)."],
	["^进入私人包厢观看演出至少需要 \\$5。$", "At least __USD__5 required for a private dance."],
	["^后排深处贵宾室仅对完成极点俱乐部资产收益目标的老板开放。$", "The back-room VIP lounge is only open after completing Pole Position's asset goal."],
	["^已雇佣维尔切蒂家族贴身保镖 \\(-\\$2,000，当前 (\\d+)/3 名\\)。$", "Hired Vercetti bodyguard (-__USD__2,000, $1/3 active)."],
	["^享用 (.+?) 招牌套餐（-(\\$\\d+)），生命值已恢复。$", "Enjoyed $1 special (-$2). Health restored."],
	["^该枪械店当前暂无已到货的枪械库存。$", "This gun shop is currently out of stock."],
	["^您的现金不足（需要 (\\$\\d+)）。$", "Not enough cash (requires $1)."],
	["^(.+?) 已存入并自动修复您的载具（(\\d+) / (\\d+)）。$", "$1 stored and repaired your vehicle ($2 / $3)."],
	["^抱歉，炸弹改装工坊仅承接四轮陆地汽车。$", "Sorry, the bomb shop only services four-wheel land cars."],
	["^该载具已加装点火引爆炸弹。$", "This vehicle is already fitted with an ignition bomb."],
	["^加装车载炸弹需要 \\$500。$", "Installing a car bomb costs __USD__500."],
	["^需先购置阳光车行资产方可交付求购清单车辆。$", "Purchase Sunshine Autos first to deliver import list vehicles."],
	["^当前第 (\\d+) 份求购清单尚需：(.+?)。$", "Import list #$1 still needs: $2."],
	["^求购车辆已停入库内，请下车并走出车库门外完成交付结算。$", "Import vehicle parked inside. Exit the car and step outside the garage to complete delivery."],
	["^新引擎与新漆面！警方暂时认不出你了，低调驾驶切勿再惹事！$", "New engine and paint! Cops won't recognize you—stay out of trouble!"],
	["^车况完好无损，免费为您换上一身新漆面！$", "Vehicle is undamaged. Fresh paint job on the house!"],
	["^新引擎与新漆面（-\\$100）！载具已完全翻新。$", "New engine and paint (-__USD__100)! Vehicle restored."],
	["^已加装点火引爆炸弹（-\\$500）：车内按【开火键】上膛后下车，下次有人发动即刻引爆。$", "Ignition bomb installed (-__USD__500): press [Fire] inside to arm, then exit."],
	["^武装国度店主：敢在我的枪店拔枪？！尝尝霰弹的厉害！$", "Ammu-Nation Clerk: Pulling a gun in my shop?! Eat buckshot!"],
	["^持续用枪瞄准店员迫使其交出全部收银现金！$", "Keep aiming at the clerk to force them to hand over the register cash!"],
	["^准星移开店员，店员已蹲下按响警报！$", "You looked away—the clerk ducked and triggered the alarm!"],
	["^收银机已被搬空！（已突袭 (\\d+) / (\\d+) 家商铺）$", "Register emptied! ($1 / $2 stores robbed)"],
	["^气象预警：飓风赫敏正在逼近，跨海大桥暂时封闭，待风暴警报解除后恢复通行。$", "Storm warning: Hurricane Hermione approaching. Bridges closed until it passes."],
	["^全新展厅奖品车 (.+?) 已停入阳光车行玻璃展厅！$", "New showroom bonus car $1 is now parked at Sunshine Autos!"],
	["^求购车辆交付成功（\\+(\\$\\d+)）！本轮进度：(\\d+) / 6。$", "Import vehicle delivered (+$1)! List progress: $2 / 6."],
	["^老板专属深层贵宾室演出已开始（免单畅享，按 \\[F\\] 离开）。$", "VIP back-room dance started (complimentary, press [F] to leave)."],
	["^私人包厢演出已开始（每 5 秒打赏 \\$5，资产目标 (\\$\\d+) / \\$300，按 \\[F\\] 离开）。$", "Private dance started (__USD__5 per 5s, goal $1 / __USD__300, press [F] to leave)."],
	["^私人包厢演出已开始（每 5 秒打赏 \\$5，按 \\[F\\] 离开）。$", "Private dance started (__USD__5 per 5s, press [F] to leave)."],
	["^海滩排球顶球：(\\d+) 连击（最高纪录：(\\d+)）$", "Beach Ball Keepy-Uppy: $1 streak (Best: $2)"],
	["^(.+?) 休息并保存进度完成（时间推进 6 小时）。$", "$1: Rested and saved (+6 hours)."],
	["^已在菲尔军火库购入 (.+?)（\\+(\\d+) 发，-(\\$\\d+)）。$", "Purchased $1 at Phil's Place (+$2 rounds, -$3)."],
	["^菲尔军火库：(.+?) 售价 (\\$\\d+)（现金不足）。$", "Phil's Place: $1 costs $2 (not enough cash)."],
	["^(.+?)\\s*·\\s*120\\s*秒内完成\\s*(\\d+)\\s*(.+?)！$", "$1 · Score $2 $3 in 120s!"],
	["^暴走挑战达成！奖金\\s*\\+(\\$\\d+)（进度\\s*(\\d+)/(\\d+)）$", "Rampage Passed! +$1 ($2/$3)"],
	["^请在\\s*(\\d+)\\s*秒内进入执勤车辆驾驶座！$", "Return to your service vehicle within $1 seconds!"],
	["^超时结束！本次完成\\s*(\\d+)\\s*级副业执勤$", "Time up! Completed Level $1."],
	["^乘客：师傅麻烦快点去\\s*(.+?)，赶时间有小费！$", "Passenger: Hurry to $1, I'll tip extra!"],
	["^第\\s*(\\d+)\\s*单送达【(.+?)】·\\s*累计\\s*(\\d+)/100\\s*单\\s*·\\s*\\+(\\$\\d+)$", "Fare #$1 delivered to [$2] · Total $3/100 · +$4"],
	["^义警第\\s*12\\s*级达成\\s*·\\s*永久解锁【防弹护甲上限 150】\\+(\\$\\d+)！$", "Vigilante Level 12 complete · Max Armor 150 unlocked +$1!"],
	["^VCPD\\s*义警第\\s*(\\d+)\\s*级完成\\s*·\\s*悬赏\\s*\\+(\\$\\d+)$", "VCPD Vigilante Level $1 complete · Bonus +$2"],
	["^已向【(.+?)】交付\\s*(\\d+)\\s*名伤员，继续接回剩余\\s*(\\d+)\\s*名伤员！$", "Delivered $2 patient(s) to [$1], $3 remaining!"],
	["^第\\s*(\\d+)\\s*级全部\\s*(\\d+)\\s*名伤员安全获救\\s*·\\s*奖金\\s*\\+(\\$\\d+)$", "Level $1 complete: all $2 patient(s) saved · +$3"],
	["^消防第\\s*12\\s*级达成\\s*·\\s*汤米永久获得【烈焰免疫防火体质】\\+(\\$\\d+)！$", "Firefighter Level 12 complete · Fireproof unlocked +$1!"],
	["^第\\s*(\\d+)\\s*级全部车辆与乘员火情扑灭\\s*·\\s*消防津贴\\s*\\+(\\$\\d+)$", "Level $1 fires extinguished · Bonus +$2"],
	["^已在【(.+?)】补满\\s*6\\s*份热披萨！$", "Restocked 6 hot pizzas at [$1]!"],
	["^第\\s*(\\d+)\\s*轮顾客全部送达\\s*·\\s*返回披萨店补货开启下一轮！$", "Round $1 delivered · Return to the shop to restock!"],
	["^故事的开端……$", "The Story Begins..."],
	["^(.+?)\\s*—\\s*\\[(\\d+)/(\\d+)\\]\\s*(.+?)\\s+售价:\\s*(\\$\\d+)\\n按\\s*\\[A\\]/\\[D\\]\\s*浏览展柜，按\\s*\\[Enter\\]\\s*或\\s*\\[B\\]\\s*购买，按\\s*\\[Backspace\\]\\s*或\\s*\\[F\\]\\s*离开柜台。$", "$1 — [$2/$3] $4  Price: $5\nPress [A]/[D] to browse, [Enter] or [B] to buy, [Backspace] or [F] to exit."],
	["^阳光车行每日分红提升至\\s*(\\$\\d+)$", "Sunshine Autos daily revenue raised to $1"],
]

static var _hud_regex_compiled: Array = []
static var _hud_obj_regex_compiled: Array = []
static var _term_en_sorted_keys: Array[String] = []
static var _translate_en_cache: Dictionary = {}
const _SHORT_EXACT_ONLY_EN: Dictionary = {
	"距离": "DIST",
	"高度": "HT",
	"连击": "Streak",
	"最高纪录": "Best",
}


static func has_cjk(s: String) -> bool:
	for i: int in range(s.length()):
		var code: int = s.unicode_at(i)
		if code >= 0x4E00 and code <= 0x9FFF:
			return true
	return false


static func _replace_known_terms_en(s: String) -> String:
	if _term_en_sorted_keys.is_empty():
		for k_raw: Variant in HudEnObjectives.TERM_EN.keys():
			_term_en_sorted_keys.append(String(k_raw))
		_term_en_sorted_keys.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())
	var out: String = s
	for k: String in _term_en_sorted_keys:
		if out.contains(k):
			out = out.replace(k, String(HudEnObjectives.TERM_EN[k]))
	return out


static func _compile_obj_regexes() -> void:
	if not _hud_obj_regex_compiled.is_empty():
		return
	for rp: Variant in HudEnObjectives.PATTERNS:
		var rpa: Array = rp as Array
		var rx := RegEx.new()
		if rx.compile(String(rpa[0])) == OK:
			_hud_obj_regex_compiled.append([rx, String(rpa[1])])


static func translate_text_en(raw_text: String) -> String:
	if raw_text == "":
		return raw_text
	if _translate_en_cache.has(raw_text):
		return String(_translate_en_cache[raw_text])
	var result: String = _translate_text_en_uncached(raw_text)
	if _translate_en_cache.size() >= 1024:
		_translate_en_cache.clear()
	_translate_en_cache[raw_text] = result
	return result


static func _translate_text_en_uncached(raw_text: String) -> String:
	if not has_cjk(raw_text):
		return raw_text
	var stripped: String = raw_text.strip_edges()
	if _SHORT_EXACT_ONLY_EN.has(stripped):
		return String(_SHORT_EXACT_ONLY_EN[stripped])
	if HudEnObjectives.EXACT.has(raw_text):
		return String(HudEnObjectives.EXACT[raw_text])
	if HudEnObjectives.EXACT.has(stripped):
		return String(HudEnObjectives.EXACT[stripped])
	if HudEnObjectives.TERM_EN.has(stripped):
		return String(HudEnObjectives.TERM_EN[stripped])
	_compile_obj_regexes()
	var first_partial: String = ""
	for crp_o: Variant in _hud_obj_regex_compiled:
		var cra_o: Array = crp_o as Array
		var rx_o: RegEx = cra_o[0] as RegEx
		if rx_o.search(raw_text) != null:
			var rx_o_out: String = rx_o.sub(raw_text, String(cra_o[1]), false).replace("__USD__", "$")
			if has_cjk(rx_o_out):
				rx_o_out = _replace_known_terms_en(rx_o_out)
			if has_cjk(rx_o_out):
				for pair_o: Variant in _HUD_PHRASE_EN:
					var arr_o: Array = pair_o as Array
					if arr_o.size() >= 2 and rx_o_out.contains(String(arr_o[0])):
						rx_o_out = rx_o_out.replace(String(arr_o[0]), String(arr_o[1]))
			if not has_cjk(rx_o_out):
				return rx_o_out.replace("、", ", ")
			if first_partial == "":
				first_partial = rx_o_out
	if _hud_regex_compiled.is_empty():
		for rp: Variant in _HUD_REGEX_EN:
			var rpa: Array = rp as Array
			var rx := RegEx.new()
			if rx.compile(String(rpa[0])) == OK:
				_hud_regex_compiled.append([rx, String(rpa[1])])
	for crp: Variant in _hud_regex_compiled:
		var cra: Array = crp as Array
		var rx2: RegEx = cra[0] as RegEx
		if rx2.search(raw_text) != null:
			var rx_out: String = rx2.sub(raw_text, String(cra[1]), false).replace("__USD__", "$")
			if has_cjk(rx_out):
				rx_out = _replace_known_terms_en(rx_out)
			if has_cjk(rx_out):
				for pair2: Variant in _HUD_PHRASE_EN:
					var arr2: Array = pair2 as Array
					if arr2.size() >= 2 and rx_out.contains(String(arr2[0])):
						rx_out = rx_out.replace(String(arr2[0]), String(arr2[1]))
			if not has_cjk(rx_out):
				return rx_out.replace("、", ", ")
			if first_partial == "":
				first_partial = rx_out
	var colon_idx: int = raw_text.find("：")
	if colon_idx > 0 and colon_idx < raw_text.length() - 1:
		var lhs: String = raw_text.substr(0, colon_idx).strip_edges()
		var rhs: String = raw_text.substr(colon_idx + 1).strip_edges()
		if lhs != "" and rhs != "" and (HudEnObjectives.TERM_EN.has(lhs) or HudEnObjectives.EXACT.has(lhs)):
			var lhs_en: String = _translate_text_en_uncached(lhs)
			var rhs_en: String = _translate_text_en_uncached(rhs)
			if not has_cjk(lhs_en) and not has_cjk(rhs_en):
				return "%s: %s" % [lhs_en, rhs_en]
	if first_partial != "":
		return first_partial
	var out: String = raw_text
	for pair: Variant in _HUD_PHRASE_EN:
		var arr: Array = pair as Array
		if arr.size() >= 2:
			var src_s: String = String(arr[0])
			if out.contains(src_s):
				out = out.replace(src_s, String(arr[1]))
	if not has_cjk(out):
		out = out.replace("，", ", ").replace("。", ".").replace("！", "!").replace("：", ": ").replace("（", " (").replace("）", ")")
	return out


func _localize_hud_text(raw_text: String) -> String:
	if _hud_lang != "en" or raw_text == "":
		return raw_text
	return translate_text_en(raw_text)


static func localize_district_name_en(raw_name: String) -> String:
	var k: String = raw_name.strip_edges()
	if k == "":
		return k
	if _DISTRICT_EN_MAP.has(k):
		return String(_DISTRICT_EN_MAP[k])
	if has_cjk(k):
		return translate_text_en(k)
	return k


func _localize_district_name(raw_name: String) -> String:
	if _hud_lang != "en":
		return raw_name
	return localize_district_name_en(raw_name)


func _refresh_localized_labels() -> void:
	if mission_timer_title_label != null:
		mission_timer_title_label.text = _localize_hud_tag("TIME")
	if media_level_title_label != null:
		media_level_title_label.text = _localize_hud_tag("MEDIA")
	if mission_meter_title_label != null and GameState.active_mission_meter_label != "":
		mission_meter_title_label.text = _localize_hud_tag(GameState.active_mission_meter_label)
	if mission_counter_title_label != null and GameState.active_mission_counter_label != "":
		mission_counter_title_label.text = _localize_hud_tag(GameState.active_mission_counter_label)
	if mission_title_label != null and _raw_mission_title != "":
		mission_title_label.text = _localize_hud_text(_raw_mission_title)
	if vehicle_title_label != null and _raw_vehicle_name != "":
		vehicle_title_label.text = _extract_vehicle_script_title(_raw_vehicle_name) if _hud_lang == "en" else _raw_vehicle_name.strip_edges()
	if district_title_label != null and _raw_district_name != "":
		district_title_label.text = _localize_district_name(_raw_district_name)
	if banner_title_label != null and _raw_banner_title != "":
		banner_title_label.text = _localize_hud_text(_raw_banner_title)
	if banner_sub_label != null and _raw_banner_sub != "":
		banner_sub_label.text = _localize_hud_text(_raw_banner_sub)
	if cutscene_splash_label != null and _raw_cutscene_splash != "":
		cutscene_splash_label.text = _localize_hud_text(_raw_cutscene_splash)
	if radio_title_label != null:
		radio_title_label.text = ("RADIO OFF" if _hud_lang == "en" else "电台关闭") if _raw_radio_id == "off" else _raw_radio_name
	if wasted_status_label != null and GameState.player != null and is_instance_valid(GameState.player):
		var pl_loc: PlayerController = GameState.player as PlayerController
		if pl_loc.is_wasted:
			if _hud_lang == "en":
				wasted_status_label.text = "Busted" if pl_loc.is_busted else "Wasted"
			else:
				wasted_status_label.text = "被逮捕" if pl_loc.is_busted else "已阵亡"


func _on_mission_title_pushed(title_text: String) -> void:
	if mission_title_label == null:
		return
	_raw_mission_title = title_text
	if title_text == "":
		mission_title_label.text = ""
		mission_title_label.visible = false
		mission_title_label.modulate.a = 0.0
		_mission_title_timer = 0.0
		return
	mission_title_label.text = _localize_hud_text(title_text)
	mission_title_label.visible = true
	mission_title_label.modulate.a = 1.0
	_mission_title_timer = 3.8


func _on_settings_changed() -> void:
	_hud_lang = GameState.get_ui_lang()
	_displayed_help_bbcode = ""
	_refresh_localized_labels()
	if world_map_overlay != null and world_map_overlay.visible:
		world_map_overlay.queue_redraw()
	if crosshair_node != null:
		crosshair_node.queue_redraw()
	_update_prompts_and_objective(0.0)


func _on_vehicle_title_pushed(vehicle_name: String) -> void:
	if vehicle_title_label == null:
		return
	_raw_vehicle_name = vehicle_name
	var title_str: String = _extract_vehicle_script_title(vehicle_name) if _hud_lang == "en" else vehicle_name.strip_edges()
	if title_str == "":
		return
	vehicle_title_label.text = title_str
	vehicle_title_label.visible = true
	vehicle_title_label.modulate.a = 1.0
	_vehicle_title_timer = 3.2


func _update_prompts_and_objective(real_dt: float = 0.016) -> void:
	var cur_obj: String = GameState.active_mission_objective.strip_edges()
	if cur_obj != _last_objective_announced:
		_last_objective_announced = cur_obj
		if cur_obj != "" and (_timed_subtitle_timer <= 0.15 or _timed_subtitle_text == ""):
			_timed_subtitle_text = cur_obj
			_timed_subtitle_en = ""
			_timed_subtitle_timer = 4.6

	if _timed_help_timer > 0.0:
		_timed_help_timer = maxf(0.0, _timed_help_timer - real_dt)
		if _timed_help_timer <= 0.0:
			_timed_help_text = ""
	if _timed_subtitle_timer > 0.0:
		_timed_subtitle_timer = maxf(0.0, _timed_subtitle_timer - real_dt)
		if _timed_subtitle_timer <= 0.0:
			_timed_subtitle_text = ""
			_timed_subtitle_en = ""

	if GameState.player == null or not is_instance_valid(GameState.player) or GameState.is_ui_blocking_input():
		prompt_panel.visible = false
		_help_box_alpha = 0.0
		if subtitle_label != null:
			var show_cut_sub: bool = (
				GameState.cutscene_active
				and not GameState.frontend_active
				and not GameState.pause_menu_open
				and GameState.cutscene_splash_alpha < 0.55
				and bool(GameState.user_settings.get("subtitles", true))
				and _timed_subtitle_timer > 0.0
				and (_timed_subtitle_text != "" or _timed_subtitle_en != "")
				)
			subtitle_label.visible = show_cut_sub
			if show_cut_sub:
				subtitle_label.offset_top = -142.0
				subtitle_label.offset_bottom = -76.0
				subtitle_label.text = _resolve_timed_subtitle_text()
				subtitle_label.add_theme_color_override("font_color", Color(0.97, 0.97, 0.95, 1.0))
		return

	if subtitle_label != null:
		subtitle_label.offset_top = -74.0
		subtitle_label.offset_bottom = -28.0

	var pl: PlayerController = GameState.player as PlayerController
	if pl.current_vehicle == null and _timed_help_text.contains("任务。"):
		_timed_help_text = ""
		_timed_help_timer = 0.0

	var help_txt: String = ""
	var sub_txt: String = ""
	var sub_col := Color(0.96, 0.96, 0.96, 1.0)

	var b_act: Dictionary = pl.get_primary_b_interaction()
	if _timed_help_timer > 0.0 and _timed_help_text != "":
		help_txt = _format_help_bbcode(_localize_hud_text(_timed_help_text))
	elif not b_act.is_empty() and String(b_act.get("text", "")) != "":
		help_txt = _format_help_bbcode(_localize_hud_text(String(b_act.get("text", ""))))
	elif GameState.wanted_level > 0 and GameState.active_police_warning_text != "":
		help_txt = _format_help_bbcode(_localize_hud_text(GameState.active_police_warning_text))

	if _timed_subtitle_timer > 0.0 and (_timed_subtitle_text != "" or _timed_subtitle_en != ""):
		sub_txt = _resolve_timed_subtitle_text()
		sub_col = Color(0.96, 0.96, 0.96, 1.0)
	elif GameState.stunt_cam_active and GameState.stunt_ramp_name != "":
		if _hud_lang == "en":
			sub_txt = "%s  DIST %.1fm  HT %.1fm" % [_localize_hud_text(GameState.stunt_ramp_name), GameState.stunt_air_dist, GameState.stunt_air_height]
		else:
			sub_txt = "%s  距离 %.1fm  高度 %.1fm" % [GameState.stunt_ramp_name, GameState.stunt_air_dist, GameState.stunt_air_height]
		sub_col = Color(0.98, 0.88, 0.36, 1.0)
	elif GameState.mission_manager != null and GameState.mission_manager.has_method("get_side_job_hud_hint"):
		var sj_hint: String = String(GameState.mission_manager.call("get_side_job_hud_hint"))
		if sj_hint != "":
			sub_txt = _localize_hud_text(sj_hint)

	if prompt_panel != null and prompt_rich_label != null:
		prompt_panel.position = Vector2(34.0, 28.0)
		var help_sz_idx: int = clampi(int(GameState.user_settings.get("help_text_size", 1)), 0, 1)
		prompt_rich_label.add_theme_font_size_override("normal_font_size", 16 if help_sz_idx == 0 else 20)
		prompt_rich_label.add_theme_font_size_override("bold_font_size", 16 if help_sz_idx == 0 else 20)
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
		var subs_enabled: bool = bool(GameState.user_settings.get("subtitles", true))
		var sub_sz_idx: int = clampi(int(GameState.user_settings.get("subtitle_size", 1)), 0, 2)
		var sub_px: int = [16, 20, 25][sub_sz_idx]
		subtitle_label.add_theme_font_size_override("font_size", sub_px)
		subtitle_label.visible = (subs_enabled and sub_txt != "")
		if subtitle_label.visible:
			subtitle_label.text = sub_txt
			subtitle_label.add_theme_color_override("font_color", sub_col)


func _update_toasts_and_banners(delta: float) -> void:
	if GameState.player != null and is_instance_valid(GameState.player):
		var pl: PlayerController = GameState.player as PlayerController
		if pl.current_vehicle == null:
			if radio_panel != null:
				radio_panel.visible = false
			_radio_popup_timer = 0.0

	if _radio_popup_timer > 0.0 and radio_panel != null:
		radio_panel.position.y = 36.0
		_radio_popup_timer -= delta
		radio_panel.modulate.a = clampf(_radio_popup_timer * 1.6, 0.0, 1.0)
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
		var v_bottom: float = -158.0 if (district_box != null and district_box.visible) else -96.0
		vehicle_title_label.offset_bottom = v_bottom
		vehicle_title_label.offset_top = v_bottom - 68.0
		vehicle_title_label.modulate.a = clampf(_vehicle_title_timer, 0.0, 1.0)
		if _vehicle_title_timer <= 0.0:
			vehicle_title_label.visible = false

	if _mission_title_timer > 0.0 and mission_title_label != null:
		_mission_title_timer -= delta
		mission_title_label.modulate.a = clampf(_mission_title_timer * 1.15, 0.0, 1.0)
		if _mission_title_timer <= 0.0:
			mission_title_label.visible = false

	if _banner_timer > 0.0:
		_banner_timer -= delta
		banner_box.modulate.a = clampf(_banner_timer * 1.2, 0.0, 1.0)
		if _banner_timer <= 0.0:
			banner_box.visible = false

	if GameState.player != null and is_instance_valid(GameState.player):
		var pl_hud: PlayerController = GameState.player as PlayerController
		if wasted_status_label != null:
			if pl_hud.is_wasted:
				if _hud_lang == "en":
					wasted_status_label.text = "Busted" if pl_hud.is_busted else "Wasted"
				else:
					wasted_status_label.text = "被逮捕" if pl_hud.is_busted else "已阵亡"
				var elapsed_w: float = maxf(0.0, pl_hud._wasted_duration - pl_hud._wasted_timer)
				wasted_status_label.modulate.a = clampf(elapsed_w / 0.35, 0.0, 1.0)
				wasted_status_label.visible = true
			else:
				wasted_status_label.visible = false
		if respawn_fade_rect != null:
			var fade_a: float = pl_hud.get_screen_blackout_alpha()
			respawn_fade_rect.visible = (fade_a > 0.004)
			if respawn_fade_rect.visible:
				respawn_fade_rect.color = Color(0.0, 0.0, 0.0, fade_a)


func _update_stunt_letterbox(real_dt: float) -> void:
	if stunt_top_bar == null or stunt_bot_bar == null:
		return
	var cut_on: bool = GameState.cutscene_active and not GameState.frontend_active and not GameState.pause_menu_open
	var stunt_on: bool = GameState.stunt_cam_active and not cut_on
	var active: bool = cut_on or stunt_on
	_stunt_bar_blend = 1.0 if cut_on else move_toward(_stunt_bar_blend, 1.0 if active else 0.0, real_dt * 6.5)
	var show_bars: bool = _stunt_bar_blend > 0.01
	stunt_top_bar.visible = show_bars
	stunt_bot_bar.visible = show_bars
	if cutscene_splash_rect != null:
		var sp_a: float = clampf(GameState.cutscene_splash_alpha, 0.0, 1.0) if cut_on else 0.0
		cutscene_splash_rect.visible = sp_a > 0.004
		if cutscene_splash_rect.visible:
			cutscene_splash_rect.modulate.a = sp_a
			if cutscene_splash_label != null:
				_raw_cutscene_splash = GameState.cutscene_splash_title
				cutscene_splash_label.text = _localize_hud_text(_raw_cutscene_splash)
				cutscene_splash_label.visible = GameState.cutscene_splash_title != ""
	if show_bars:
		var vp_sz: Vector2 = get_viewport_rect().size
		var target_h: float = 64.0 if cut_on else 44.0
		var bar_h: float = target_h * _stunt_bar_blend
		stunt_top_bar.position = Vector2(0.0, 0.0)
		stunt_top_bar.size = Vector2(vp_sz.x, bar_h)
		stunt_bot_bar.position = Vector2(0.0, vp_sz.y - bar_h)
		stunt_bot_bar.size = Vector2(vp_sz.x, bar_h)


func _on_district_changed(d_name: String, _subtitle: String) -> void:
	_raw_district_name = d_name
	district_title_label.text = _localize_district_name(d_name)
	district_box.visible = true
	district_box.modulate.a = 1.0
	_district_timer = 3.6


func _on_banner_triggered(title: String, subtitle: String, accent: Color) -> void:
	_raw_banner_title = title
	_raw_banner_sub = subtitle
	if title.strip_edges() == "" and subtitle.strip_edges() == "":
		_banner_timer = 0.0
		if banner_box != null:
			banner_box.visible = false
			banner_box.modulate.a = 0.0
		return
	banner_title_label.text = _localize_hud_text(title)
	banner_title_label.add_theme_color_override("font_color", accent)
	banner_sub_label.text = _localize_hud_text(subtitle)
	banner_sub_label.visible = (subtitle.strip_edges() != "")
	banner_box.visible = true
	banner_box.modulate.a = 1.0
	_banner_timer = 3.8


func get_sight_texture(key: String) -> Texture2D:
	if _sight_textures.has(key):
		return _sight_textures[key] as Texture2D
	var res_path: String = String(SIGHT_TEXTURE_PATHS.get(key, ""))
	if res_path == "":
		return null
	var tex: Texture2D = VCAssetLoader.load_texture(res_path)
	if tex != null:
		_sight_textures[key] = tex
	return tex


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
	_raw_radio_id = sid
	_raw_radio_name = raw_nm
	radio_title_label.text = ("RADIO OFF" if _hud_lang == "en" else "电台关闭") if sid == "off" else raw_nm
	radio_title_label.add_theme_color_override("font_color", Color(0.62, 0.66, 0.72) if sid == "off" else Color(0.94, 0.72, 0.24))
	radio_panel.visible = true
	radio_panel.modulate.a = 1.0
	_radio_popup_timer = 2.8


class CrosshairCanvas extends Control:
	var hud_owner: HudController = null

	func _draw_mirrored_quadrants(tex: Texture2D, center: Vector2, quad_size: float, tint: Color = Color.WHITE) -> void:
		if tex == null or quad_size <= 1.0:
			return
		var q_rect := Rect2(Vector2(-quad_size, -quad_size), Vector2(quad_size + 0.5, quad_size + 0.5))
		for sy: float in [1.0, -1.0]:
			for sx: float in [1.0, -1.0]:
				draw_set_transform(center, 0.0, Vector2(sx, sy))
				draw_texture_rect(tex, q_rect, false, tint)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_outer_black_mask(center: Vector2, half_extent: float) -> void:
		var top_h: float = maxf(0.0, center.y - half_extent)
		var bot_y: float = center.y + half_extent
		var bot_h: float = maxf(0.0, size.y - bot_y)
		var left_w: float = maxf(0.0, center.x - half_extent)
		var right_x: float = center.x + half_extent
		var right_w: float = maxf(0.0, size.x - right_x)
		var mid_h: float = half_extent * 2.0
		if top_h > 0.0:
			draw_rect(Rect2(0.0, 0.0, size.x, top_h + 0.5), Color.BLACK, true)
		if bot_h > 0.0:
			draw_rect(Rect2(0.0, bot_y - 0.5, size.x, bot_h + 0.5), Color.BLACK, true)
		if left_w > 0.0:
			draw_rect(Rect2(0.0, center.y - half_extent, left_w + 0.5, mid_h), Color.BLACK, true)
		if right_w > 0.0:
			draw_rect(Rect2(right_x - 0.5, center.y - half_extent, right_w + 0.5, mid_h), Color.BLACK, true)

	func _draw() -> void:
		if hud_owner == null or GameState.is_ui_blocking_input():
			return
		var c: Vector2 = size * 0.5
		var h: float = maxf(1.0, size.y)
		var pl: PlayerController = GameState.player as PlayerController if (GameState.player != null and is_instance_valid(GameState.player)) else null

		if pl != null:
			var sight_mode: String = pl.get_active_sight_mode() if pl.has_method("get_active_sight_mode") else ""
			match sight_mode:
				"ring_sm", "ring_lg_3p", "ring_fp":
					var ring_tex: Texture2D = hud_owner.get_sight_texture("site_m16")
					if ring_tex != null:
						var ring_c: Vector2 = pl.get_reticle_screen_pos(size)
						var base_q: float = (18.0 if sight_mode == "ring_sm" else (24.0 if sight_mode == "ring_lg_3p" else 30.0)) * (h / 700.0)
						var bloom_px: float = clampf(pl._crosshair_bloom, 0.0, 14.0) * 0.55
						var t_mode_hud: int = int(GameState.user_settings.get("targeting_mode", 0))
						var lock_tint: Color = Color(1.0, 0.32, 0.26, 0.96) if (pl.aim_target_locked and t_mode_hud != 2) else Color.WHITE
						var q_lock: float = (base_q + bloom_px) * (0.90 if (pl.aim_target_locked and t_mode_hud != 2) else 1.0)
						_draw_mirrored_quadrants(ring_tex, ring_c, q_lock, lock_tint)
				"rocket":
					var rkt_tex: Texture2D = hud_owner.get_sight_texture("site_rocket")
					if rkt_tex != null:
						var rkt_blend: float = pl.get_first_person_aim_blend() if pl.has_method("get_first_person_aim_blend") else 1.0
						var q_rkt: float = lerpf(40.0, 120.0, rkt_blend) * (h / 700.0)
						_draw_mirrored_quadrants(rkt_tex, c, q_rkt, Color(0.55, 0.96, 0.55, 0.88))
				"sniper":
					var snp_tex: Texture2D = hud_owner.get_sight_texture("site_sniper")
					if snp_tex != null:
						var q_snp: float = (210.0 / 448.0) * h
						_draw_outer_black_mask(c, q_snp)
						_draw_mirrored_quadrants(snp_tex, c, q_snp)
				"laserscope":
					var lsr_tex: Texture2D = hud_owner.get_sight_texture("site_laser")
					if lsr_tex != null:
						var q_lsr: float = (210.0 / 448.0) * h
						_draw_outer_black_mask(c, q_lsr)
						_draw_mirrored_quadrants(lsr_tex, c, q_lsr)
						var dot_tex: Texture2D = hud_owner.get_sight_texture("laser_dot")
						if dot_tex != null:
							var dsz := Vector2(18.0, 14.0) * (h / 448.0)
							draw_texture_rect(dot_tex, Rect2(c - dsz * 0.5, dsz), false)
				"camera":
					var cam_tex: Texture2D = hud_owner.get_sight_texture("site_camera")
					if cam_tex != null:
						var q_cam: float = (240.0 / 700.0) * h
						_draw_mirrored_quadrants(cam_tex, c, q_cam)

			var flash_a: float = pl.get_camera_shutter_flash() if pl.has_method("get_camera_shutter_flash") else 0.0
			if flash_a > 0.004:
				draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 1.0, 1.0, clampf(flash_a, 0.0, 0.92)), true)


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
			"PR": "T_hud_printworks_BC.png",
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
				var snap_label: String = "Custom Waypoint" if (hud_owner != null and hud_owner._hud_lang == "en") else "自定义地图标点"
				var snap_col: Color = Color(1.0, 0.0, 0.90)
				var best_px: float = 16.0
				for m: Dictionary in MissionManager.MISSION_CATALOG:
					var mid_w: String = String(m.get("id", ""))
					if not MissionManager.is_mission_unlocked(mid_w):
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
			var sp_sc: Vector2 = _world_to_screen(float(shop["pos"].x), float(shop["pos"].z))
			if not _map_rect.has_point(sp_sc):
				continue
			var bkey: String = "spray" if sid_m.begins_with("pay_n_spray") else ("save" if sid_m == "safehouse" else ("hardware" if sid_m.begins_with("hardware") else "gun"))
			if _blips.has(bkey):
				draw_texture_rect(_blips[bkey], Rect2(sp_sc - Vector2(9.5, 9.5), Vector2(19.0, 19.0)), false)
		for gar_h: Dictionary in WorldGameplayCatalog.GARAGES:
			var gkind_h: String = String(gar_h.get("kind", ""))
			if gkind_h != "pay_n_spray" and gkind_h != "bomb_shop":
				continue
			var gc_h: Vector3 = gar_h["center"] as Vector3
			var gp_sc: Vector2 = _world_to_screen(gc_h.x, gc_h.z)
			if not _map_rect.has_point(gp_sc):
				continue
			var gb_h: String = "spray" if gkind_h == "pay_n_spray" else "bomb"
			if _blips.has(gb_h):
				draw_texture_rect(_blips[gb_h], Rect2(gp_sc - Vector2(9.5, 9.5), Vector2(19.0, 19.0)), false)

		var seen_letters_m: Dictionary = {}
		for m: Dictionary in MissionManager.MISSION_CATALOG:
			var mid_m: String = String(m.get("id", ""))
			if not MissionManager.is_mission_unlocked(mid_m):
				continue
			var ltr: String = String(m.get("letter", "L"))
			var spos_m: Vector3 = m.get("start_pos", Vector3.ZERO)
			var mkey: String = "%s_%d_%d" % [ltr, int(roundf(spos_m.x * 0.2)), int(roundf(spos_m.z * 0.2))]
			if seen_letters_m.has(mkey):
				continue
			seen_letters_m[mkey] = true
			var mp: Vector2 = _world_to_screen(spos_m.x, spos_m.z)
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
				var pyaw: float = pl.get_facing_yaw()
				if _blips.has("centre"):
					draw_set_transform(tp, -pyaw, Vector2.ONE)
					draw_texture_rect(_blips["centre"], Rect2(Vector2(-9.5, -11.0), Vector2(19.0, 22.0)), false)
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				else:
					draw_circle(tp, 6.0, Color.WHITE)

		var f_scr: Font = hud_owner._font_script if (hud_owner != null and hud_owner._font_script != null) else f_lbl
		draw_string(f_scr, Vector2(_map_rect.position.x, 44.0), "Map", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color(0.96, 0.56, 0.86))
		var map_hint: String = "Scroll Zoom · Mid-Drag Pan · Left-Click Waypoint / Clear · Right-Click / [M] / [ESC] Back" if (hud_owner != null and hud_owner._hud_lang == "en") else "滚轮缩放 · 中键拖拽平移 · 左键设导航/再点清除 · 右键/[M]/[ESC] 返回"
		draw_string(f_sub, Vector2(_map_rect.position.x, _map_rect.end.y + 28.0), map_hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.88, 0.92, 0.98))


class WaterDropletsOverlay extends Control:
	var _drops: Array[Dictionary] = []
	var _spawn_accum: float = 0.0

	func _compute_spray_rate() -> float:
		if GameState.active_interior_id != "" or GameState.cutscene_active or GameState.frontend_active:
			return 0.0
		var pl: PlayerController = GameState.player as PlayerController if (GameState.player != null and is_instance_valid(GameState.player)) else null
		if pl == null:
			return 0.0
		var rate: float = 0.0
		var rain_i: float = GameState.rain_intensity
		var cv: VehicleActor = pl.current_vehicle
		if rain_i > 0.12:
			if cv == null:
				if pl.cam_pitch > 0.06:
					rate += rain_i * clampf((pl.cam_pitch - 0.04) * 28.0, 2.5, 16.0)
			else:
				var vt: String = cv.vehicle_type
				var exposed: bool = cv.is_motorcycle() or cv.domain == "water" or VehicleCatalog.is_open_top(vt)
				if exposed and absf(cv.current_speed) > 3.5:
					rate += rain_i * clampf(absf(cv.current_speed) * 0.72, 3.0, 18.0)
		if cv != null and cv.domain == "water" and absf(cv.current_speed) > 8.5:
			rate += clampf((absf(cv.current_speed) - 8.5) * 0.85, 1.5, 14.0)
		var cam_p: Vector3 = pl.global_position
		for vn: Variant in GameState.get_cached_vehicles():
			if vn == null or not (vn is Object) or not is_instance_valid(vn) or not (vn is VehicleActor):
				continue
			var hv: VehicleActor = vn as VehicleActor
			if hv.domain != "air" or hv.is_destroyed:
				continue
			if hv.global_position.y < 14.5 and GameState.is_water_xz(hv.global_position.x, hv.global_position.z):
				var d_h: float = hv.global_position.distance_to(cam_p)
				if d_h < 28.0:
					rate += lerpf(16.0, 3.0, clampf(d_h / 28.0, 0.0, 1.0))
		return minf(rate, 24.0)

	func tick_environment_spray(dt: float) -> void:
		var rate: float = _compute_spray_rate()
		if rate > 0.05:
			_spawn_accum += rate * dt
			while _spawn_accum >= 1.0:
				_spawn_accum -= 1.0
				if _drops.size() < 36:
					_drops.append({
						"uv": Vector2(randf_range(0.04, 0.96), randf_range(0.04, 0.92)),
						"rad": randf_range(5.5, 14.5),
						"slide": randf_range(18.0, 52.0),
						"age": 0.0,
						"life": randf_range(1.15, 2.05),
					})
		else:
			_spawn_accum = 0.0
		if _drops.is_empty():
			if visible:
				visible = false
			return
		var next_d: Array[Dictionary] = []
		for d: Dictionary in _drops:
			var age: float = float(d["age"]) + dt
			if age < float(d["life"]):
				d["age"] = age
				next_d.append(d)
		_drops = next_d
		visible = not _drops.is_empty()
		queue_redraw()

	func _draw() -> void:
		if _drops.is_empty():
			return
		var vp: Vector2 = size
		for d: Dictionary in _drops:
			var t: float = clampf(float(d["age"]) / maxf(0.1, float(d["life"])), 0.0, 1.0)
			var fade: float = sin(clampf(t * 1.15, 0.0, 1.0) * PI)
			if t < 0.25:
				fade = clampf(t / 0.16, 0.0, 1.0)
			else:
				fade = 1.0 - pow((t - 0.25) / 0.75, 1.5)
			var uv: Vector2 = d["uv"] as Vector2
			var p := Vector2(uv.x * vp.x, uv.y * vp.y + float(d["slide"]) * t * t)
			var r: float = float(d["rad"]) * lerpf(0.92, 1.06, t)
			draw_circle(p - Vector2(0.0, r * 0.14), r * 1.04, Color(0.10, 0.18, 0.24, 0.11 * fade))
			draw_circle(p, r, Color(0.84, 0.93, 1.0, 0.16 * fade))
			draw_circle(p + Vector2(r * 0.28, r * 0.30), r * 0.34, Color(1.0, 1.0, 1.0, 0.42 * fade))


class BloodSplatterOverlay extends Control:
	var _drops: Array[Dictionary] = []

	func has_active_droplets() -> bool:
		return not _drops.is_empty()

	func spawn_droplets() -> void:
		visible = true
		var count: int = randi_range(7, 11)
		for _i: int in range(count):
			var edge_pick: int = randi() % 4
			var uv := Vector2(randf(), randf())
			if edge_pick == 0:
				uv = Vector2(randf_range(0.04, 0.24), randf_range(0.08, 0.92))
			elif edge_pick == 1:
				uv = Vector2(randf_range(0.76, 0.96), randf_range(0.08, 0.92))
			elif edge_pick == 2:
				uv = Vector2(randf_range(0.14, 0.86), randf_range(0.05, 0.24))
			else:
				uv = Vector2(randf_range(0.14, 0.86), randf_range(0.74, 0.95))
			_drops.append({
				"uv": uv,
				"rad": randf_range(9.0, 24.0),
				"drip": randf_range(12.0, 34.0),
				"age": 0.0,
				"life": randf_range(1.35, 1.95),
				"sub_x": randf_range(-10.0, 10.0),
				"sub_y": randf_range(10.0, 22.0),
			})
		if _drops.size() > 28:
			_drops = _drops.slice(_drops.size() - 28)
		queue_redraw()

	func tick_droplets(dt: float) -> void:
		var next_arr: Array[Dictionary] = []
		for d: Dictionary in _drops:
			var age: float = float(d["age"]) + dt
			var life: float = float(d["life"])
			if age < life:
				d["age"] = age
				next_arr.append(d)
		_drops = next_arr
		visible = not _drops.is_empty()
		queue_redraw()

	func _draw() -> void:
		if _drops.is_empty():
			return
		var vp: Vector2 = size
		for d: Dictionary in _drops:
			var t: float = clampf(float(d["age"]) / maxf(0.1, float(d["life"])), 0.0, 1.0)
			var alpha: float = (1.0 - t * t) * 0.62
			var uv: Vector2 = d["uv"] as Vector2
			var p := Vector2(uv.x * vp.x, uv.y * vp.y + float(d["drip"]) * t)
			var r: float = float(d["rad"]) * lerpf(1.0, 0.86, t)
			draw_circle(p, r, Color(0.56, 0.02, 0.04, alpha))
			draw_circle(p + Vector2(-r * 0.22, -r * 0.22), r * 0.48, Color(0.78, 0.05, 0.08, alpha * 0.55))
			draw_circle(p + Vector2(float(d["sub_x"]), float(d["sub_y"]) * (0.5 + 0.5 * t)), r * 0.34, Color(0.50, 0.02, 0.04, alpha * 0.82))


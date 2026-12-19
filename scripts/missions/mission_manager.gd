extends Node3D
class_name MissionManager
## 罪恶都市主线剧情导演、分支解锁树、产业标记、隐藏包裹、街头暴走与特种车辆副业系统

const CutsceneDirectorScript = preload("res://scripts/missions/cutscene_director.gd")
const BespokeMissionDirectorScript = preload("res://scripts/missions/bespoke_mission_director.gd")
const VCEndCreditsScript = preload("res://scripts/data/vc_end_credits.gd")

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
	"top_fun_rc_challenge": {"veh": "top_fun", "pos": Vector3(558.0, 4.2, -165.0), "yaw": 0.0, "color": Color(0.88, 0.90, 0.95)},
	"top_fun_rc_baron": {"veh": "top_fun", "pos": Vector3(518.0, 21.6, -1108.0), "yaw": PI, "color": Color(0.88, 0.90, 0.95)},
	"top_fun_rc_raider": {"veh": "top_fun", "pos": Vector3(-1312.0, 5.5, 1084.0), "yaw": 0.0, "color": Color(0.88, 0.90, 0.95)},
	"pcj_playground": {"veh": "pcj600", "pos": Vector3(268.0, 4.5, 488.0), "yaw": 0.0, "color": Color(0.18, 0.56, 0.94)},
	"cone_crazy": {"veh": "stallion", "pos": Vector3(156.0, 19.3, 1192.0), "yaw": 0.0, "color": Color(0.94, 0.24, 0.22)},
	"trial_by_dirt": {"veh": "sanchez", "pos": Vector3(-924.0, 5.5, -518.0), "yaw": 0.0, "color": Color(0.96, 0.58, 0.14)},
	"test_track": {"veh": "landstalker", "pos": Vector3(-938.0, 5.5, -532.0), "yaw": PI, "color": Color(0.24, 0.52, 0.34)},
	"checkpoint_charlie": {"veh": "squalo", "pos": Vector3(-632.0, -0.22, 1506.0), "yaw": 0.0, "color": Color(0.24, 0.82, 0.98)},
	"chopper_checkpoint_ocean": {"veh": "sparrow", "pos": Vector3(92.0, 15.0, 1118.0), "yaw": 0.0, "color": Color(0.36, 0.94, 0.78)},
	"chopper_checkpoint_vp": {"veh": "sparrow", "pos": Vector3(424.0, 5.4, -498.0), "yaw": 0.0, "color": Color(0.36, 0.94, 0.78)},
	"chopper_checkpoint_lh": {"veh": "sparrow", "pos": Vector3(-928.0, 14.8, -142.0), "yaw": 0.0, "color": Color(0.36, 0.94, 0.78)},
	"chopper_checkpoint_dt": {"veh": "sparrow", "pos": Vector3(-638.0, 18.7, -906.0), "yaw": 0.0, "color": Color(0.36, 0.94, 0.78)},
}

const MISSION_CATALOG: Array[Dictionary] = [
	{
		"id": "the_party",
		"letter": "L",
		"title": "派对 (The Party)",
		"contact": "肯·罗森伯格 · 律所 [L]",
		"reward": 100,
		"requires": ["an_old_friend"],
		"start_pos": Vector3(119.20, 3.70, 826.90),
		"color": Color(1.0, 0.36, 0.78),
		"desc": "先去拉斐尔服装店换上晚宴西装，再前往二号码头登上科尔特斯上校的私人游艇打探交易内幕，随后护送梅赛德斯前往极点俱乐部。"
	},
	{
		"id": "back_alley_brawl",
		"letter": "L",
		"title": "后巷斗殴 (Back Alley Brawl)",
		"contact": "肯·罗森伯格 · 律所 [L]",
		"reward": 200,
		"requires": ["the_party"],
		"start_pos": Vector3(119.20, 3.70, 826.90),
		"color": Color(1.0, 0.36, 0.78),
		"desc": "前往马里布俱乐部找线人肯特·保罗问话，在华盛顿海滩后巷教训厨师里奥并夺取大哥大，与兰斯·万斯汇合后突围前往武装国度并撤回海景酒店。"
	},
	{
		"id": "jury_fury",
		"letter": "L",
		"title": "陪审团之怒 (Jury Fury)",
		"contact": "肯·罗森伯格 · 律所 [L]",
		"reward": 400,
		"requires": ["back_alley_brawl"],
		"start_pos": Vector3(119.20, 3.70, 826.90),
		"color": Color(1.0, 0.36, 0.78),
		"desc": "抄起铁锤分别前往海洋海滩与罪恶角公寓楼下，砸毁两名陪审员的座驾向其施压，替乔治·弗雷利摆平官司。"
	},
	{
		"id": "riot",
		"letter": "L",
		"title": "暴乱 (Riot)",
		"contact": "埃弗里·卡林顿 / 律所 [L]",
		"reward": 1000,
		"requires": ["jury_fury"],
		"start_pos": Vector3(119.20, 3.70, 826.90),
		"color": Color(1.0, 0.36, 0.78),
		"desc": "前往拉斐尔服装店换上工装服，潜入斯潘德货运场站制造混乱，击退保安并炸毁院内全部 3 辆货运厢式车。"
	},
	{
		"id": "treacherous_swine",
		"letter": "C",
		"title": "背信弃义的猪猡 (Treacherous Swine)",
		"contact": "科尔特斯上校 · 二号码头游艇 [C]",
		"reward": 250,
		"requires": ["jury_fury"],
		"start_pos": Vector3(-246.60, 1.30, 1360.50),
		"color": Color(1.0, 0.72, 0.18),
		"desc": "科尔特斯怀疑副手冈萨雷斯走漏了码头交易风声。带上电锯冲入罪恶角顶层公寓解决冈萨雷斯，随后前往喷漆房消除通缉。"
	},
	{
		"id": "mall_shootout",
		"letter": "C",
		"title": "商场枪战 (Mall Shootout)",
		"contact": "科尔特斯上校 · 二号码头游艇 [C]",
		"reward": 500,
		"requires": ["treacherous_swine"],
		"start_pos": Vector3(-246.60, 1.30, 1360.50),
		"color": Color(1.0, 0.72, 0.18),
		"desc": "前往华盛顿购物中心与信使接头拿取制导芯片，遭遇特工伏击后追歼信使夺回手提箱，安全送返二号码头游艇。"
	},
	{
		"id": "guardian_angels",
		"letter": "C",
		"title": "守护天使 (Guardian Angels)",
		"contact": "科尔特斯上校 · 二号码头游艇 [C]",
		"reward": 1000,
		"requires": ["mall_shootout"],
		"start_pos": Vector3(-246.60, 1.30, 1360.50),
		"color": Color(1.0, 0.72, 0.18),
		"desc": "前往多层停车场取走科尔特斯预留的自动步枪，与兰斯一同在华盛顿后巷掩护毒枭里卡多·迪亚兹交易，击退海地帮袭击并夺回赃款。"
	},
	{
		"id": "the_chase",
		"letter": "D",
		"title": "追赃拿贼 (The Chase)",
		"contact": "里卡多·迪亚兹 · 海星岛豪宅 [D]",
		"reward": 1000,
		"requires": ["guardian_angels"],
		"start_pos": Vector3(-378.50, 12.20, 551.30),
		"color": Color(0.98, 0.42, 0.22),
		"desc": "潜往罪恶角公寓查明抽水小偷的落脚点，一路追踪逃窜贼车直至虾岛黑帮据点。"
	},
	{
		"id": "phnom_penh_86",
		"letter": "D",
		"title": "金边 1986 (Phnom Penh '86)",
		"contact": "里卡多·迪亚兹 · 海星岛豪宅 [D]",
		"reward": 2000,
		"requires": ["the_chase"],
		"start_pos": Vector3(-378.50, 12.20, 551.30),
		"color": Color(0.98, 0.42, 0.22),
		"desc": "手持 M60 重机枪与兰斯突袭虾岛废弃豪宅，肃清负隅顽抗的街头鲨鱼帮枪手并夺回货款手提箱。"
	},
	{
		"id": "sir_yes_sir",
		"letter": "C",
		"title": "是，长官！ (Sir, Yes Sir!)",
		"contact": "科尔特斯上校 · 二号码头游艇 [C]",
		"reward": 2000,
		"requires": ["phnom_penh_86"],
		"start_pos": Vector3(-246.60, 1.30, 1360.50),
		"color": Color(1.0, 0.72, 0.18),
		"desc": "在小海地主干道拦截军方护送车队，抢夺犀牛主战坦克并在自毁倒计时结束前驶入罪恶港秘密车库。"
	},
	{
		"id": "the_fastest_boat",
		"letter": "D",
		"title": "最快的船 (The Fastest Boat)",
		"contact": "里卡多·迪亚兹 · 海星岛豪宅 [D]",
		"reward": 4000,
		"requires": ["phnom_penh_86"],
		"start_pos": Vector3(-378.50, 12.20, 551.30),
		"color": Color(0.98, 0.42, 0.22),
		"desc": "杀入罪恶港造船厂清除守卫，将双涡轮快艇放下船坞滑道并全速驶回海星岛豪宅南码头。"
	},
	{
		"id": "supply_and_demand",
		"letter": "D",
		"title": "供需关系 (Supply & Demand)",
		"contact": "里卡多·迪亚兹 · 海星岛豪宅 [D]",
		"reward": 10000,
		"requires": ["the_fastest_boat"],
		"start_pos": Vector3(-378.50, 12.20, 551.30),
		"color": Color(0.98, 0.42, 0.22),
		"desc": "与兰斯驾驶快艇从海星岛南码头出发，抢先抵达海湾公海货船截胡货物，击溃竞争走私艇队后凯旋返航。"
	},
	{
		"id": "all_hands_on_deck",
		"letter": "C",
		"title": "全体上甲板！ (All Hands On Deck!)",
		"contact": "科尔特斯上校 · 二号码头游艇 [C]",
		"reward": 5000,
		"requires": ["sir_yes_sir"],
		"start_pos": Vector3(-246.60, 1.30, 1360.50),
		"color": Color(1.0, 0.72, 0.18),
		"desc": "特工部队全面围剿科尔特斯上校的游艇。坚守甲板与内海航道，粉碎追兵封锁线，护送上校安全驶离罪恶海湾。"
	},
	{
		"id": "death_row",
		"letter": "K",
		"title": "死囚牢 (Death Row)",
		"contact": "肯特·保罗 · 马里布俱乐部 [K]",
		"reward": 0,
		"requires": ["supply_and_demand"],
		"start_pos": Vector3(491.00, 4.40, 77.70),
		"color": Color(0.96, 0.34, 0.88),
		"desc": "兰斯单枪匹马找迪亚兹报仇失手被擒！必须在兰斯重伤毙命前飞车杀入小海地废车场救出兰斯，并送往市中心医院急诊室。"
	},
	{
		"id": "rub_out",
		"letter": "D",
		"title": "斩草除根 (Rub Out)",
		"contact": "兰斯·万斯 · 海星岛大桥东侧 [D]",
		"reward": 50000,
		"requires": ["death_row"],
		"start_pos": Vector3(-288.20, 3.80, 487.50),
		"color": Color(1.0, 0.26, 0.42),
		"desc": "在海星岛大桥与兰斯领取重火力步枪，正面攻入迪亚兹豪宅中庭，彻底铲除里卡多·迪亚兹并夺取整座庄园控制权！"
	},
	{
		"id": "shakedown",
		"letter": "V",
		"title": "敲诈 (Shakedown)",
		"contact": "维尔切蒂庄园 · 汤米办公室 [V]",
		"reward": 2000,
		"requires": ["rub_out"],
		"start_pos": Vector3(-378.30, 18.50, 579.80),
		"color": Color(0.24, 0.94, 0.86),
		"desc": "迪亚兹死后城北商户拒绝交纳保护费。限时 5 分钟横扫北角大型购物中心顽固打手，重树维尔切蒂家族威信！"
	},
	{
		"id": "bar_brawl",
		"letter": "V",
		"title": "大闹酒吧 (Bar Brawl)",
		"contact": "维尔切蒂庄园 · 前厅吧台 [V]",
		"reward": 4000,
		"requires": ["shakedown"],
		"start_pos": Vector3(-397.40, 12.70, 561.30),
		"color": Color(0.24, 0.94, 0.86),
		"desc": "海洋大道咖啡馆老板谎称改由 DBP 安保公司罩场。带队前往海滨咖啡馆问罪，并追杀逃往华盛顿街区的安保头目。"
	},
	{
		"id": "cop_land",
		"letter": "V",
		"title": "警察帝国 (Cop Land)",
		"contact": "维尔切蒂庄园 · 东侧车库 [V]",
		"reward": 10000,
		"requires": ["bar_brawl"],
		"start_pos": Vector3(-348.50, 10.40, 541.80),
		"color": Color(0.24, 0.94, 0.86),
		"desc": "前往海滩车库换上警服伪装潜入北角购物中心咖啡厅引爆炸弹，顶着四星全城搜捕与兰斯杀回海星岛庄园。"
	},
	{
		"id": "no_escape",
		"letter": "M",
		"title": "插翅难逃？ (No Escape?)",
		"contact": "马里布俱乐部 · 贵宾策划室 [M]",
		"reward": 1000,
		"requires": ["cop_land"],
		"requires_property": "malibu_club",
		"start_pos": Vector3(463.90, 4.50, 58.50),
		"color": Color(0.96, 0.24, 0.68),
		"desc": "潜入华盛顿海滩警署换上警服夺取牢房钥匙卡，救出保险箱开锁专家卡姆·琼斯并甩掉四星追捕返回小海地安全屋。"
	},
	{
		"id": "the_shootist",
		"letter": "M",
		"title": "神枪手 (The Shootist)",
		"contact": "马里布俱乐部 · 贵宾策划室 [M]",
		"reward": 2000,
		"requires": ["no_escape"],
		"requires_property": "malibu_club",
		"start_pos": Vector3(463.90, 4.50, 58.50),
		"color": Color(0.96, 0.24, 0.68),
		"desc": "前往市中心武装国度地下靶场会见军火老手菲尔·卡西迪，在三轮移动靶试炼中打出高分赢得菲尔加盟劫案。"
	},
	{
		"id": "the_driver",
		"letter": "M",
		"title": "王牌车手 (The Driver)",
		"contact": "马里布俱乐部 · 贵宾策划室 [M]",
		"reward": 3000,
		"requires": ["the_shootist"],
		"requires_property": "malibu_club",
		"start_pos": Vector3(463.90, 4.50, 58.50),
		"color": Color(0.96, 0.24, 0.68),
		"desc": "驾驶卫士轿车顶着警方两星追缉在东岛环线跑赢逃逸车手希拉里·金的改装军刀涡轮跑车。"
	},
	{
		"id": "the_job",
		"letter": "M",
		"title": "大差事 (The Job)",
		"contact": "马里布俱乐部 · 贵宾策划室 [M]",
		"reward": 50000,
		"requires": ["the_driver"],
		"requires_property": "malibu_club",
		"start_pos": Vector3(463.90, 4.50, 58.50),
		"color": Color(0.96, 0.24, 0.68),
		"desc": "集结劫案团队攻入小哈瓦那腐败大银行金库，击溃特警突击队夺走巨额现钞，甩开追捕安全撤回藏身安全屋。"
	},
	{
		"id": "spilling_the_beans",
		"letter": "PR",
		"title": "和盘托出 (Spilling the Beans)",
		"contact": "欧内斯特·凯利 · 小海地印钞厂 [PR]",
		"reward": 2000,
		"requires": ["cop_land"],
		"requires_property": "print_works",
		"start_pos": Vector3(-1062.60, 5.00, 278.80),
		"color": Color(0.42, 0.96, 0.48),
		"desc": "先去马里布找肯特·保罗打听假钞雕版下落，再强攻罪恶港停泊远洋货轮审讯船长，将情报带回小海地印钞厂。"
	},
	{
		"id": "hit_the_courier",
		"letter": "PR",
		"title": "截杀信使 (Hit the Courier)",
		"contact": "小海地印钞厂 · 印刷车间 [PR]",
		"reward": 5000,
		"requires": ["spilling_the_beans"],
		"requires_property": "print_works",
		"start_pos": Vector3(-1062.60, 5.00, 278.80),
		"color": Color(0.42, 0.96, 0.48),
		"desc": "假钞印版信使即将乘直升机降落罪恶港停机坪。火速设伏击毙护卫队，夺取印版手提箱送回小海地印钞厂。"
	},
	{
		"id": "cap_the_collector",
		"letter": "PR",
		"title": "干掉收账人 (Cap the Collector)",
		"contact": "小海地印钞厂 · 紧急求援 [PR]",
		"reward": 30000,
		"requires": ["hit_the_courier"],
		"requires_property": "print_works",
		"start_pos": Vector3(-1062.60, 5.00, 278.80),
		"color": Color(0.42, 0.96, 0.48),
		"desc": "弗雷利家族派出武装收账摩托队沿造船厂、阳光车行与马里布强征抽成！逐一猎杀三处收账小队捍卫家族产业！"
	},
	{
		"id": "keep_your_friends_close",
		"letter": "V",
		"title": "看好你的朋友…… (Keep Your Friends Close...)",
		"contact": "维尔切蒂庄园 · 家族总决战 [V]",
		"reward": 30000,
		"requires": ["cap_the_collector"],
		"start_pos": Vector3(-378.30, 18.50, 579.80),
		"color": Color(1.0, 0.20, 0.34),
		"desc": "桑尼·弗雷利亲率家族枪手杀入维尔切蒂庄园，兰斯更在关头背叛倒戈！死守庄园办公室与大厅楼梯，彻底清算兰斯与桑尼！"
	},
	{
		"id": "four_iron",
		"letter": "A",
		"title": "四号铁杆 (Four Iron)",
		"contact": "埃弗里·卡林顿 · 罪恶角工地 [A]",
		"reward": 500,
		"requires": ["riot"],
		"start_pos": Vector3(244.50, 4.80, -214.60),
		"color": Color(0.96, 0.76, 0.22),
		"desc": "换上绿叶高尔夫装潜入乡村俱乐部球场，用高尔夫球杆解决拒不出售地皮的地产商及其保镖。"
	},
	{
		"id": "demolition_man",
		"letter": "A",
		"title": "爆破专家 (Demolition Man)",
		"contact": "埃弗里·卡林顿 · 罪恶角工地 [A]",
		"reward": 1000,
		"requires": ["four_iron"],
		"start_pos": Vector3(244.50, 4.80, -214.60),
		"color": Color(0.96, 0.76, 0.22),
		"desc": "登上工地 Top Fun 厢式工程车，限时突入对手在建高楼逐层安放 4 枚定时炸药炸毁承重柱。"
	},
	{
		"id": "two_bit_hit",
		"letter": "A",
		"title": "挑拨离间 (Two Bit Hit)",
		"contact": "埃弗里·卡林顿 · 罪恶角工地 [A]",
		"reward": 2500,
		"requires": ["demolition_man", "shakedown"],
		"start_pos": Vector3(244.50, 4.80, -214.60),
		"color": Color(0.96, 0.76, 0.22),
		"desc": "换上小哈瓦那古巴衫闯入小海地海地帮头目葬礼车队，击毙海地帮首领以彻底挑起两派地盘火并。"
	},
	{
		"id": "stunt_boat_challenge",
		"letter": "U",
		"title": "快艇试炼 (Stunt Boat Challenge)",
		"contact": "乌贝托·罗宾娜 · 罗宾娜咖啡屋 [U]",
		"reward": 1000,
		"requires": ["two_bit_hit"],
		"start_pos": Vector3(-1168.50, 4.90, 616.20),
		"color": Color(0.98, 0.48, 0.18),
		"desc": "前往高尔夫岛北码头驾驶古巴帮高速快艇，限时穿越内海湾航道检查点证明你的胆识。"
	},
	{
		"id": "cannon_fodder",
		"letter": "U",
		"title": "炮灰突击 (Cannon Fodder)",
		"contact": "乌贝托·罗宾娜 · 罗宾娜咖啡屋 [U]",
		"reward": 2000,
		"requires": ["stunt_boat_challenge"],
		"start_pos": Vector3(-1168.50, 4.90, 616.20),
		"color": Color(0.98, 0.48, 0.18),
		"desc": "率古巴帮弟兄强攻小海地制毒工厂大院，肃清狙击手与海地帮守卫，夺走装满白粉的厢式货车送回咖啡屋。"
	},
	{
		"id": "naval_engagement",
		"letter": "U",
		"title": "海湾交锋 (Naval Engagement)",
		"contact": "乌贝托·罗宾娜 · 罗宾娜咖啡屋 [U]",
		"reward": 4000,
		"requires": ["cannon_fodder"],
		"start_pos": Vector3(-1168.50, 4.90, 616.20),
		"color": Color(0.98, 0.48, 0.18),
		"desc": "乘里科的快艇突袭海星岛南岸码头毒品交易，全歼海地帮与鲨鱼帮武装，夺走货箱顶着四星追捕撤回咖啡屋。"
	},
	{
		"id": "trojan_voodoo",
		"letter": "U",
		"title": "木马巫毒车 (Trojan Voodoo)",
		"contact": "乌贝托·罗宾娜 · 罗宾娜咖啡屋 [U]",
		"reward": 10000,
		"requires": ["naval_engagement"],
		"start_pos": Vector3(-1168.50, 4.90, 616.20),
		"color": Color(0.98, 0.48, 0.18),
		"desc": "抢夺一辆海地帮巫毒座驾混入小海地制药主厂区，安放烈性炸弹将海地帮制毒工厂彻底夷为平地！"
	},
	{
		"id": "juju_scramble",
		"letter": "P",
		"title": "巫毒争夺战 (Juju Scramble)",
		"contact": "普莱特阿姨 · 小海地木屋 [P]",
		"reward": 1000,
		"requires": ["stunt_boat_challenge"],
		"start_pos": Vector3(-962.80, 5.10, -104.20),
		"color": Color(0.58, 0.36, 0.96),
		"desc": "警方即将搜查小海地藏货点！限时顶着特警围捕依次取回 3 处巫毒药粉手提箱并撤回木屋。"
	},
	{
		"id": "bombs_away",
		"letter": "P",
		"title": "空投轰炸！ (Bombs Away!)",
		"contact": "普莱特阿姨 · 小海地木屋 [P]",
		"reward": 2000,
		"requires": ["juju_scramble"],
		"start_pos": Vector3(-962.80, 5.10, -104.20),
		"color": Color(0.58, 0.36, 0.96),
		"desc": "操控遥控双翼轰炸机飞临海星岛泊位，投弹炸毁古巴帮走私快艇队与岸上留守人员。"
	},
	{
		"id": "dirty_lickin_s",
		"letter": "P",
		"title": "暗箭难防 (Dirty Lickin's)",
		"contact": "普莱特阿姨 · 小海地木屋 [P]",
		"reward": 5000,
		"requires": ["bombs_away"],
		"start_pos": Vector3(-962.80, 5.10, -104.20),
		"color": Color(0.58, 0.36, 0.96),
		"desc": "登上小海地街对面天台狙击点，使用狙击步枪暗中射杀巷战中的古巴帮援军，助海地帮赢得街头斗殴。"
	},
	{
		"id": "love_juice",
		"letter": "LF",
		"title": "迷情特饮 (Love Juice)",
		"contact": "爱拳乐队 · 市中心摇滚录音棚 [LF]",
		"reward": 2000,
		"requires": ["rub_out"],
		"start_pos": Vector3(-866.50, 5.00, -1161.20),
		"color": Color(1.0, 0.32, 0.68),
		"desc": "替摇滚乐队前往市中心接头交易配方原料，追击卷款私逃的毒贩夺回手提箱，并接梅赛德斯赶赴录音棚。"
	},
	{
		"id": "psycho_killer",
		"letter": "LF",
		"title": "狂热杀手 (Psycho Killer)",
		"contact": "爱拳乐队 · 市中心摇滚录音棚 [LF]",
		"reward": 4000,
		"requires": ["love_juice"],
		"start_pos": Vector3(-866.50, 5.00, -1161.20),
		"color": Color(1.0, 0.32, 0.68),
		"desc": "驾驶乐队豪华礼车前往唱片行签售现场引出连环跟踪狂杀手，在市中心街道将其彻底截杀！"
	},
	{
		"id": "alloy_wheels_of_steel",
		"letter": "B",
		"title": "钢铁轮毂 (Alloy Wheels of Steel)",
		"contact": "米奇·贝克 · 市中心机车酒吧 [B]",
		"reward": 1000,
		"requires": ["psycho_killer"],
		"start_pos": Vector3(-597.20, 5.00, -646.50),
		"color": Color(0.88, 0.44, 0.24),
		"desc": "跨上重型巡航机车沿市中心环线飞驰冲过全部赛段检查点，向飞车党老大米奇·贝克证明车技。"
	},
	{
		"id": "messing_with_the_man",
		"letter": "B",
		"title": "大闹街头 (Messing with the Man)",
		"contact": "米奇·贝克 · 市中心机车酒吧 [B]",
		"reward": 2000,
		"requires": ["alloy_wheels_of_steel"],
		"start_pos": Vector3(-597.20, 5.00, -646.50),
		"color": Color(0.88, 0.44, 0.24),
		"desc": "限时 2 分钟在市中心街头痛击敌对帮派与巡逻力量打满混乱槽，向飞车党展示无所畏惧的狠劲！"
	},
	{
		"id": "hog_tied",
		"letter": "B",
		"title": "夺回爱车 (Hog Tied)",
		"contact": "米奇·贝克 · 市中心机车酒吧 [B]",
		"reward": 4000,
		"requires": ["messing_with_the_man"],
		"start_pos": Vector3(-597.20, 5.00, -646.50),
		"color": Color(0.88, 0.44, 0.24),
		"desc": "飞车冲上阿莫科大楼天台杀入街头鲨鱼帮老巢，夺回米奇·贝克被盗的专属机车送回酒吧，赢得演出安保承诺。"
	},
	{
		"id": "publicity_tour",
		"letter": "LF",
		"title": "巡回造势 (Publicity Tour)",
		"contact": "爱拳乐队 · 市中心摇滚录音棚 [LF]",
		"reward": 8000,
		"requires": ["psycho_killer", "hog_tied"],
		"start_pos": Vector3(-866.50, 5.00, -1161.20),
		"color": Color(1.0, 0.32, 0.68),
		"desc": "疯狂粉丝在乐队豪华加长礼车上安装了减速炸弹！保持高速狂飙直至乐手拆弹完毕，随后安全护送至演唱会场！"
	},
	{
		"id": "gun_runner",
		"letter": "PH",
		"title": "军火劫道 (Gun Runner)",
		"contact": "菲尔·卡西迪 · 小海地军火大院 [PH]",
		"reward": 2000,
		"requires": ["the_job"],
		"start_pos": Vector3(-1104.50, 5.20, -334.00),
		"color": Color(0.56, 0.84, 0.32),
		"desc": "在小海地与小哈瓦那干道追击墨西哥走私军火商车队，撞毁货车夺取散落重武器箱并歼灭残党。"
	},
	{
		"id": "boomshine_saigon",
		"letter": "PH",
		"title": "烈酒惊魂 (Boomshine Saigon)",
		"contact": "菲尔·卡西迪 · 小海地军火大院 [PH]",
		"reward": 4000,
		"requires": ["gun_runner"],
		"start_pos": Vector3(-1104.50, 5.20, -334.00),
		"color": Color(0.56, 0.84, 0.32),
		"desc": "菲尔试爆自制烈酒炸弹时炸伤右臂！顶着眩晕视线火速驾车将失血不止的菲尔送往退休军医诊所抢救！"
	},
	{
		"id": "road_kill",
		"letter": "TEL",
		"title": "街头截杀 (Road Kill)",
		"contact": "神秘雇主 · 华盛顿公用电话 [TEL]",
		"reward": 500,
		"requires": ["back_alley_brawl"],
		"start_pos": Vector3(-37.80, 4.40, 934.20),
		"color": Color(0.32, 0.92, 1.0),
		"desc": "接听街边公用电话暗杀委托：在披萨外卖员送完单前将其拦截铲除。"
	},
	{
		"id": "waste_the_wife",
		"letter": "TEL",
		"title": "制造车祸 (Waste the Wife)",
		"contact": "神秘雇主 · 罪恶角公用电话 [TEL]",
		"reward": 2000,
		"requires": ["road_kill", "jury_fury"],
		"start_pos": Vector3(312.40, 4.50, -342.80),
		"color": Color(0.32, 0.92, 1.0),
		"desc": "伪装成意外交通事故：驾车猛烈撞击离开珠宝店的目标跑车直至起火报废，并在车毁前迅速撤离现场。"
	},
	{
		"id": "autocide",
		"letter": "TEL",
		"title": "连环追猎 (Autocide)",
		"contact": "神秘雇主 · 华盛顿海滩公用电话 [TEL]",
		"reward": 4000,
		"requires": ["waste_the_wife", "mall_shootout"],
		"start_pos": Vector3(28.40, 4.50, 1026.50),
		"color": Color(0.32, 0.92, 1.0),
		"desc": "限时按雇主留下的武器补给，逐一猎杀潜伏在华盛顿与罪恶角的欧洲抢劫团伙成员。"
	},
	{
		"id": "check_out_at_the_check_in",
		"letter": "TEL",
		"title": "登机口送行 (Check Out at the Check-In)",
		"contact": "神秘雇主 · 国际机场公用电话 [TEL]",
		"reward": 8000,
		"requires": ["autocide", "phnom_penh_86"],
		"start_pos": Vector3(-1432.50, 8.20, 822.40),
		"color": Color(0.32, 0.92, 1.0),
		"desc": "在国际机场航站楼取走狙击步枪远距离击毙目标与保镖，夺取手提箱顶着追兵送达市中心武装国度。"
	},
	{
		"id": "loose_ends",
		"letter": "TEL",
		"title": "斩断后患 (Loose Ends)",
		"contact": "神秘雇主 · 小哈瓦那公用电话 [TEL]",
		"reward": 16000,
		"requires": ["check_out_at_the_check_in", "rub_out"],
		"start_pos": Vector3(-1042.50, 5.10, 294.00),
		"color": Color(0.32, 0.92, 1.0),
		"desc": "杀穿雪糕厂后院与天台重兵防线，夺取交易手提箱并驾驶天台直升机送往机场停机坪完成终极委托。"
	},
	{
		"id": "v_i_p",
		"letter": "KC",
		"title": "贵宾专车 (V.I.P.)",
		"contact": "多丽丝 · 考夫曼出租车行 [KC]",
		"reward": 1000,
		"requires": ["shakedown"],
		"requires_property": "kaufman_cabs",
		"start_pos": Vector3(-1008.20, 5.20, -198.50),
		"color": Color(1.0, 0.84, 0.18),
		"desc": "赶往海星岛豪宅抢回被死对头出租车公司截胡的贵宾乘客，撞毁对手出租车并将贵宾准时送达机场。"
	},
	{
		"id": "friendly_rivalry",
		"letter": "KC",
		"title": "同行恶斗 (Friendly Rivalry)",
		"contact": "多丽丝 · 考夫曼出租车行 [KC]",
		"reward": 2000,
		"requires": ["v_i_p"],
		"requires_property": "kaufman_cabs",
		"start_pos": Vector3(-1008.20, 5.20, -198.50),
		"color": Color(1.0, 0.84, 0.18),
		"desc": "敌对车队全城恶意抢客！前往西岛各主干道逐一截停并彻底摧毁 3 辆竞争对手出租车。"
	},
	{
		"id": "cabmaggedon",
		"letter": "KC",
		"title": "出租车决战 (Cabmaggedon)",
		"contact": "多丽丝 · 考夫曼出租车行 [KC]",
		"reward": 5000,
		"requires": ["friendly_rivalry"],
		"requires_property": "kaufman_cabs",
		"start_pos": Vector3(-1008.20, 5.20, -198.50),
		"color": Color(1.0, 0.84, 0.18),
		"desc": "在罪恶港空地迎战对手公司的疯狂出租车围攻并击毁斑马王牌首领车，彻底掌控考夫曼车行每日分红！"
	},
	{
		"id": "checkpoint_charlie",
		"letter": "BY",
		"title": "乘风破浪 (Checkpoint Charlie)",
		"contact": "罪恶港造船厂 · 快艇泊位 [BY]",
		"reward": 5000,
		"requires": ["shakedown"],
		"requires_property": "boatyard",
		"start_pos": Vector3(-646.50, 1.20, 1502.40),
		"color": Color(0.24, 0.86, 1.0),
		"desc": "驾驶船坞走私快艇限时冲过海湾全部水上包裹检查点，解锁罪恶港造船厂每日 $2,000 走私分红！"
	},
	{
		"id": "recruitment_drive",
		"letter": "FS",
		"title": "星探招募 (Recruitment Drive)",
		"contact": "史蒂夫·斯科特 · 虾岛电影制片厂 [FS]",
		"reward": 1000,
		"requires": ["shakedown"],
		"requires_property": "interglobal_films",
		"start_pos": Vector3(-8.40, 4.90, -958.50),
		"color": Color(0.96, 0.42, 0.92),
		"desc": "前往市中心击毙恶霸经纪人解救女主演坎蒂·苏克斯，再赴披萨店邀约梅赛德斯一同返回虾岛摄影棚。"
	},
	{
		"id": "dildo_dodo",
		"letter": "FS",
		"title": "水上飞机传单 (Dildo Dodo)",
		"contact": "史蒂夫·斯科特 · 虾岛电影制片厂 [FS]",
		"reward": 2000,
		"requires": ["recruitment_drive"],
		"requires_property": "interglobal_films",
		"start_pos": Vector3(-8.40, 4.90, -958.50),
		"color": Color(0.96, 0.42, 0.92),
		"desc": "驾驶制片厂后码头的水上飞机升空，在燃油耗尽前穿过全城各大街区上空播撒新片宣传单！"
	},
	{
		"id": "martha_s_mug_shot",
		"letter": "FS",
		"title": "偷拍风云 (Martha's Mug Shot)",
		"contact": "史蒂夫·斯科特 · 虾岛电影制片厂 [FS]",
		"reward": 4000,
		"requires": ["dildo_dodo"],
		"requires_property": "interglobal_films",
		"start_pos": Vector3(-8.40, 4.90, -958.50),
		"color": Color(0.96, 0.42, 0.92),
		"desc": "追踪坎蒂的礼车潜入海滨酒店对面套房，用长焦相机拍下政客阿历克斯·施拉布的把柄照片并突围送回电影厂！"
	},
	{
		"id": "g_spotlight",
		"letter": "FS",
		"title": "摩天探照灯 (G-Spotlight)",
		"contact": "史蒂夫·斯科特 · 虾岛电影制片厂 [FS]",
		"reward": 8000,
		"requires": ["martha_s_mug_shot"],
		"requires_property": "interglobal_films",
		"start_pos": Vector3(-8.40, 4.90, -958.50),
		"color": Color(0.96, 0.42, 0.92),
		"desc": "骑越野摩托飞跃市中心摩天楼天台，将顶楼巨型探照灯改装为新片宣传光束，解锁制片厂每日 $7,000 分红！"
	},
	{
		"id": "sunshine_race_1",
		"letter": "SA",
		"title": "极速航站楼 (Terminal Velocity)",
		"contact": "阳光名车展厅 · 街头赛事第 1 站 [SA]",
		"reward": 400,
		"entry_fee": 100,
		"repeatable": true,
		"requires": ["shakedown"],
		"requires_property": "sunshine_autos",
		"start_pos": Vector3(-1003.50, 2.50, 836.00),
		"color": Color(1.0, 0.56, 0.20),
		"desc": "报名费 $100：围绕国际机场与罪恶港高速直道展开短程街头冲刺赛，夺冠赢取 $400！"
	},
	{
		"id": "sunshine_race_2",
		"letter": "SA",
		"title": "海洋大道狂飙 (Ocean Drive)",
		"contact": "阳光名车展厅 · 街头赛事第 2 站 [SA]",
		"reward": 2000,
		"entry_fee": 500,
		"repeatable": true,
		"requires": ["shakedown"],
		"requires_property": "sunshine_autos",
		"start_pos": Vector3(-1003.50, 2.50, 836.00),
		"color": Color(1.0, 0.56, 0.20),
		"desc": "报名费 $500：纵贯海洋海滩与华盛顿海滨霓虹大道的高速竞速，夺冠赢取 $2,000！"
	},
	{
		"id": "sunshine_race_3",
		"letter": "SA",
		"title": "西岛边界冲刺 (Border Run)",
		"contact": "阳光名车展厅 · 街头赛事第 3 站 [SA]",
		"reward": 4000,
		"entry_fee": 1000,
		"repeatable": true,
		"requires": ["shakedown"],
		"requires_property": "sunshine_autos",
		"start_pos": Vector3(-1003.50, 2.50, 836.00),
		"color": Color(1.0, 0.56, 0.20),
		"desc": "报名费 $1,000：穿梭小哈瓦那与小海地街巷急弯的技术型赛道，夺冠赢取 $4,000！"
	},
	{
		"id": "sunshine_race_4",
		"letter": "SA",
		"title": "金融城巡航 (Capital Cruise)",
		"contact": "阳光名车展厅 · 街头赛事第 4 站 [SA]",
		"reward": 8000,
		"entry_fee": 2000,
		"repeatable": true,
		"requires": ["shakedown"],
		"requires_property": "sunshine_autos",
		"start_pos": Vector3(-1003.50, 2.50, 836.00),
		"color": Color(1.0, 0.56, 0.20),
		"desc": "报名费 $2,000：横跨市中心摩天楼大道与北大桥的高速巡航赛，夺冠赢取 $8,000！"
	},
	{
		"id": "sunshine_race_5",
		"letter": "SA",
		"title": "东岛环游赛 (Tour!)",
		"contact": "阳光名车展厅 · 街头赛事第 5 站 [SA]",
		"reward": 20000,
		"entry_fee": 5000,
		"repeatable": true,
		"requires": ["shakedown"],
		"requires_property": "sunshine_autos",
		"start_pos": Vector3(-1003.50, 2.50, 836.00),
		"color": Color(1.0, 0.56, 0.20),
		"desc": "报名费 $5,000：环绕罪恶角、北角商场与华盛顿海滩的全程超跑对抗赛，夺冠赢取 $20,000！"
	},
	{
		"id": "sunshine_street_race",
		"letter": "SA",
		"title": "罪恶城耐力总决赛 (V.C. Endurance)",
		"contact": "阳光名车展厅 · 街头赛事第 6 站 [SA]",
		"reward": 40000,
		"entry_fee": 10000,
		"repeatable": true,
		"requires": ["shakedown"],
		"requires_property": "sunshine_autos",
		"start_pos": Vector3(-1003.50, 2.50, 836.00),
		"color": Color(1.0, 0.56, 0.20),
		"desc": "报名费 $10,000：横跨东西双岛全境的最长距离街头耐力总决赛，夺冠赢取 $40,000 头奖！"
	},
	{
		"id": "chopper_checkpoint_ocean",
		"letter": "HC",
		"title": "海洋海滩直升机赛 (Ocean Beach Chopper)",
		"contact": "海洋海滩楼顶停机坪 [HC]",
		"reward": 100,
		"requires": ["rub_out"],
		"start_pos": Vector3(92.00, 14.80, 1118.00),
		"color": Color(0.38, 0.96, 0.78),
		"desc": "驾驶麻雀轻型直升机限时穿越海洋海滩高空航线光环检查点。"
	},
	{
		"id": "chopper_checkpoint_vp",
		"letter": "HC",
		"title": "罪恶角直升机赛 (Vice Point Chopper)",
		"contact": "罪恶角公寓草坪停机坪 [HC]",
		"reward": 100,
		"requires": ["rub_out"],
		"start_pos": Vector3(424.00, 5.20, -498.00),
		"color": Color(0.38, 0.96, 0.78),
		"desc": "驾驶麻雀轻型直升机限时穿越罪恶角与北角上空航线检查点。"
	},
	{
		"id": "chopper_checkpoint_lh",
		"letter": "HC",
		"title": "小海地直升机赛 (Little Haiti Chopper)",
		"contact": "小海地天台停机坪 [HC]",
		"reward": 100,
		"requires": ["rub_out"],
		"start_pos": Vector3(-928.00, 14.60, -142.00),
		"color": Color(0.38, 0.96, 0.78),
		"desc": "驾驶麻雀轻型直升机限时穿越小海地与小哈瓦那低空走廊检查点。"
	},
	{
		"id": "chopper_checkpoint_dt",
		"letter": "HC",
		"title": "市中心直升机赛 (Downtown Chopper)",
		"contact": "市中心写字楼停机坪 [HC]",
		"reward": 100,
		"requires": ["rub_out"],
		"start_pos": Vector3(-638.00, 18.50, -906.00),
		"color": Color(0.38, 0.96, 0.78),
		"desc": "驾驶麻雀轻型直升机穿梭市中心摩天大楼峡谷光环检查点。"
	},
	{
		"id": "top_fun_rc_challenge",
		"letter": "RC",
		"title": "沙滩遥控赛车 (RC Bandit Race)",
		"contact": "北角沙滩 Top Fun 竞技车 [RC]",
		"reward": 100,
		"requires": ["the_party"],
		"start_pos": Vector3(558.00, 4.20, -165.00),
		"color": Color(0.96, 0.88, 0.26),
		"desc": "操控 RC Bandit 遥控越野车在北角海滩沙丘赛道限时冲过全部检查点。"
	},
	{
		"id": "top_fun_rc_baron",
		"letter": "RC",
		"title": "商场天台遥控飞机赛 (RC Baron Race)",
		"contact": "北角商场立体车库顶层 Top Fun [RC]",
		"reward": 100,
		"requires": ["the_party"],
		"start_pos": Vector3(518.00, 21.50, -1108.00),
		"color": Color(0.96, 0.88, 0.26),
		"desc": "操控 RC Baron 遥控双翼飞机从北角商场楼顶起飞，沿东岛海岸线冲过空中检查点。"
	},
	{
		"id": "top_fun_rc_raider",
		"letter": "RC",
		"title": "机场遥控直升机挑战 (RC Raider Pickup)",
		"contact": "国际机场货运区 Top Fun [RC]",
		"reward": 100,
		"requires": ["phnom_penh_86"],
		"start_pos": Vector3(-1312.00, 5.40, 1084.00),
		"color": Color(0.96, 0.88, 0.26),
		"desc": "操控 RC Raider 遥控直升机限时穿越国际机场机库与货场全部高难度检查点。"
	},
	{
		"id": "pcj_playground",
		"letter": "OR",
		"title": "街车游乐场 (PCJ Playground)",
		"contact": "华盛顿海滩街车挑战 [OR]",
		"reward": 1000,
		"requires": ["the_party"],
		"start_pos": Vector3(268.00, 4.50, 492.00),
		"color": Color(0.36, 0.92, 0.44),
		"desc": "跨上 PCJ-600 高转速街车，限时飞跃华盛顿后巷阶梯与天台斜坡收集全部检查点。"
	},
	{
		"id": "cone_crazy",
		"letter": "OR",
		"title": "疯狂桩桶 (Cone Crazy)",
		"contact": "海洋海滩多层车库顶楼 [OR]",
		"reward": 200,
		"requires": ["the_party"],
		"start_pos": Vector3(156.00, 19.20, 1196.00),
		"color": Color(0.36, 0.92, 0.44),
		"desc": "驾驶敞篷跑车在多层停车场天台精准穿桩冲过全部检查点。"
	},
	{
		"id": "trial_by_dirt",
		"letter": "OR",
		"title": "泥地越野试炼 (Trial By Dirt)",
		"contact": "小海地北侧泥地越野场 [OR]",
		"reward": 100,
		"requires": ["phnom_penh_86"],
		"start_pos": Vector3(-924.00, 5.40, -522.00),
		"color": Color(0.36, 0.92, 0.44),
		"desc": "骑乘桑切斯越野摩托在泥地坡道赛场完成两圈极限计时挑战。"
	},
	{
		"id": "test_track",
		"letter": "OR",
		"title": "四驱测试赛道 (Test Track)",
		"contact": "小海地北侧越野测试场 [OR]",
		"reward": 100,
		"requires": ["phnom_penh_86"],
		"start_pos": Vector3(-938.00, 5.40, -536.00),
		"color": Color(0.36, 0.92, 0.44),
		"desc": "驾驶陆地巡洋越野车征服小海地泥泞陡坡测试环线。"
	},
	{
		"id": "rifle_range_challenge",
		"letter": "AR",
		"title": "武装国度射击靶场挑战 (Rifle Range)",
		"contact": "市中心武装国度靶场 [AR]",
		"reward": 500,
		"repeatable": true,
		"requires": ["the_shootist"],
		"start_pos": Vector3(-667.80, 4.30, -1219.50),
		"color": Color(1.0, 0.44, 0.28),
		"desc": "限时击碎靶场全部 45 积分目标！达成挑战即可赢取 $500 奖金并永久解锁【极速换弹】特技！"
	}
]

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
	"messing_with_the_man": "bike_2",
	"hog_tied": "bike_3",
	"gun_runner": "phil_1",
	"boomshine_saigon": "phil_2",
	"v_i_p": "tax_1",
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
	"messing_with_the_man": "bike_2",
	"hog_tied": "bike_3",
	"gun_runner": "phil_1",
	"boomshine_saigon": "phil_2",
	"v_i_p": "tax_1",
	"recruitment_drive": "porn_1",
	"dildo_dodo": "porn_2",
	"martha_s_mug_shot": "porn_3",
	"g_spotlight": "porn_4",
}

const MISSION_INTRO_CHAINS: Dictionary = {
	"supply_and_demand": ["cok_4a", "cok_4a2"],
}

const MISSION_OUTRO_SCENES: Dictionary = {
	"back_alley_brawl": "law_2c",
	"the_shootist": "bank_2b",
	"the_driver": "bank_3b",
	"spilling_the_beans": "cnt_1b",
	"all_hands_on_deck": "col_5b",
	"rub_out": "ass_2",
	"keep_your_friends_close": "finale",
}

const OUTRO_CHAIN_NEXT: Dictionary = {
	"finale": "fin_2",
}

const PROPERTY_PURCHASE_CUTSCENES: Dictionary = {
	"sunshine_autos": "car_1",
	"cherry_popper": "ice_1",
	"pole_position": "stripa",
	"boatyard": "drug_1",
}

const RAMPAGE_SPOTS: Array[Dictionary] = PickupCatalog.RAMPAGES
const HIDDEN_PACKAGE_SPOTS: Array[Dictionary] = PickupCatalog.HIDDEN_PACKAGES

const OPENING_ACT1_SUBS: Array = [
	[1.05, "汤米·维尔切蒂……哈！妈的。"],
	[3.26, "真没想到，他们竟然还会放他出来。"],
	[4.80, "他一直保持低调，让大家忘记了他的事。"],
	[7.09, "等他们看到汤米在自己的地盘上走来走去的时候，"],
	[8.40, "他们很快就会想起来的。"],
	[10.76, "这可会影响生意啊。"],
	[12.61, "那我们该怎么办，桑尼？"],
	[14.81, "我们拿他当老朋友，给他在城外多找点事情做。好吧？"],
	[18.74, "我们一直说要往南边发展，不是吗？"],
	[21.29, "罪恶城现在可是 24K 的黄金地带。"],
	[24.40, "不仅有哥伦比亚人和墨西哥人，妈的，"],
	[26.50, "连那群古巴难民都浑水摸鱼，开始从中揩油了。"],
	[31.26, "不过那些都是毒品生意啊，桑尼。"],
	[32.90, "各大家族绝对不会碰那玩意的！"],
	[35.20, "时代变了。"],
	[36.52, "我们的对头捞尽了油水，各大家族也不能一直视而不见。"],
	[41.20, "所以，我们需要派个人过去，帮我们把脏活累活都搞定……"],
	[45.23, "然后给我们自己也分上大大的一杯羹。怎么样？"],
	[48.99, "我们在那边的联络人是谁？"],
	[50.21, "肯·罗森贝格，一个混蛋律师。"],
	[52.51, "那他要怎么控制维尔切蒂呢？"],
	[54.34, "根本没有这个必要。"],
	[56.29, "只要把他丢到罪恶城，"],
	[57.90, "再给他一点启动资金就是了。懂吧？"],
	[61.17, "等时间过上几个月，"],
	[62.52, "然后我们就南下，"],
	[64.17, "去登门拜访他一趟，好吧？"],
	[65.71, "看看他怎么样。"],
]

const OPENING_ACT2_SUBS: Array = [
	[4.86, "嘿，你们好啊！我是，嗯，肯·罗森贝格！"],
	[9.60, "那个，呃，我开车送你们去谈，好吧？"],
	[12.34, "我已经和供货那边谈过了，他们特别想要开展合作，"],
	[15.84, "如果一切顺利的话，我们应该可以获得十分丰厚的利润……"],
	[20.64, "他们是兄弟，其中一个负责经营生意，另一个主要负责出外打点。"],
	[25.86, "我们到的时候，我是该留在车里，还是和你们一起进去？"],
	[27.62, "不用，你就待在车里。"],
	[29.35, "说起来，我考虑了一下，我还是留下来看车吧。"],
]

const OPENING_ACT3_SUBS: Array = [
	[8.74, "好，直升机上面的就是他们了。"],
	[10.78, "嗯，是这么回事。"],
	[12.04, "他们想要在开阔点的地方直接进行交易。"],
	[14.49, "好吧？好。打起精神来，我们开始吧。"],
	[17.07, "我就在这里。车还没熄火呢，宝贝！"],
	[35.60, "货呢？"],
	[36.43, "100% 高纯 A 级的哥伦比亚好货啊，朋友。"],
	[39.82, "我来看看。"],
	[40.90, "票子呢？"],
	[42.52, "都是十块二十块的……旧币。"],
	[46.87, "我觉得可以成交了，朋友。哈哈！"],
	[52.26, "妈的！"],
	[58.74, "快，快走！开车！"],
]

const HOTEL_CALL_SUBS: Array = [
	[6.13, "你好啊，桑尼。"],
	[7.18, "汤米！汤米啊，真是好久不见了。"],
	[13.17, "我知道，我知道。你现在心情很激动。"],
	[15.93, "十五年啊……简直像是一转眼。"],
	[19.10, "各人有各人的感觉吧。"],
	[20.80, "嗯，为家族蹲大牢确实不是什么轻松的活计，"],
	[23.08, "不过家族一定会好好照顾自己人的，懂吧？"],
	[25.35, "那么，你们的交易怎么样……有没有拿到白色黄金？"],
	[29.05, "那个，桑尼，我们被耍了。那笔交易其实是个陷阱。哈利和李都死了。"],
	[32.88, "你他妈的别逗我了，汤米。钱总还在你手里吧。"],
	[36.82, "……桑尼……钱也没了。"],
	[39.96, "那可是我的钱，汤米，我的钱！！"],
	[46.33, "汤米，你他妈的可别骗我，你知道，老子可不是吃那一套的主！"],
	[49.90, "等一下，桑尼。"],
	[51.48, "我向你保证，我不仅会把钱还给你，连毒品也会一并弄来。"],
	[54.96, "而且，我还会把那些搞事的人全都阉了，把他们的屌寄给你。"],
	[56.80, "哈，这个我早想到了。汤米啊，你很聪明，不过我要提醒你，我也一样。"],
	[61.67, "要是换成别人，现在你已经是一具尸体了。"],
	[64.58, "不过看在你我的老交情份上，这件事就交给你去办吧。"],
	[69.61, "桑尼，我不会让你失望的。"],
	[72.10, "回头再联络。"],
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
var _rampage_timer: float = 0.0
var _rampage_saved_weapons: Dictionary = {}
var _mission_entities: Array = []
var _target_vehicle: VehicleActor = null
var _secondary_vehicles: Array[VehicleActor] = []
var _target_enemies: Array = []
var _briefcase_node: Node3D = null
var _objective_beacon: Node3D = null
var _prop_refresh_timer: float = 0.0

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
var _cutscene_active_scene_id: String = ""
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
var hotring_racers: int = HOTRING_TOTAL_RACERS
var dirtring_checkpoints: int = DIRTRING_TOTAL_CHECKPOINTS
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
var _retry_mission_id: String = ""
var _retry_mission_title: String = ""
var _retry_mission_pos: Vector3 = Vector3.ZERO
var _sunshine_rearm_away: bool = true
var _sunshine_input_cd: float = 0.0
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
			var reqs: Array = m.get("requires", []) as Array
			for r_raw: Variant in reqs:
				var req_id: String = String(r_raw)
				if req_id != "" and not GameState.completed_missions.has(req_id):
					return false
			return true
	return false


var _mission_checkpoints: Array[Vector3] = []
var _icecream_deal_accum: float = 0.0
var _publicity_bomb_meter: float = 0.0
var _publicity_defuse_progress: float = 0.0


func _ready() -> void:
	GameState.mission_manager = self
	if not GameState.property_state_changed.is_connected(_on_global_property_changed):
		GameState.property_state_changed.connect(_on_global_property_changed)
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
			if ek_p.pressed and not ek_p.echo and (ek_p.keycode == KEY_BACKSPACE or ek_p.keycode == KEY_TAB):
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


func _tick_sunshine_race_selector(delta: float) -> void:
	if _sunshine_input_cd > 0.0:
		_sunshine_input_cd = maxf(0.0, _sunshine_input_cd - delta)
		return
	if Input.is_action_just_pressed("move_left") or Input.is_key_pressed(KEY_LEFT):
		GameState.sunshine_race_selector_idx = posmod(GameState.sunshine_race_selector_idx - 1, SUNSHINE_RACE_IDS.size())
		AudioManager.play_ui_sfx("ui_move")
		_sunshine_input_cd = 0.18
	elif Input.is_action_just_pressed("move_right") or Input.is_key_pressed(KEY_RIGHT):
		GameState.sunshine_race_selector_idx = posmod(GameState.sunshine_race_selector_idx + 1, SUNSHINE_RACE_IDS.size())
		AudioManager.play_ui_sfx("ui_move")
		_sunshine_input_cd = 0.18
	elif Input.is_key_pressed(KEY_ENTER) or Input.is_key_pressed(KEY_KP_ENTER) or Input.is_key_pressed(KEY_SPACE):
		var chosen_id: String = SUNSHINE_RACE_IDS[clampi(GameState.sunshine_race_selector_idx, 0, SUNSHINE_RACE_IDS.size() - 1)]
		GameState.sunshine_race_selector_open = false
		_sunshine_rearm_away = false
		_sunshine_input_cd = 0.25
		start_mission(chosen_id)
	elif Input.is_action_just_pressed("interact") or Input.is_key_pressed(KEY_BACKSPACE):
		GameState.sunshine_race_selector_open = false
		_sunshine_rearm_away = false
		_sunshine_input_cd = 0.25
		AudioManager.play_ui_sfx("ui_back")


func _cleanup_intro_ken_actor() -> void:
	if _intro_ken_holder != null and is_instance_valid(_intro_ken_holder):
		_intro_ken_holder.queue_free()
	_intro_ken_holder = null
	_intro_ken_vis = null


func _reset_cutscene_runtime_flags() -> void:
	_cutscene_mode = ""
	_cutscene_active_scene_id = ""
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
	GameState.cutscene_bistro_backdrop = false
	GameState.cutscene_card_title = ""
	GameState.cutscene_skip_hint = ""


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
	GameState.cutscene_bistro_backdrop = false
	GameState.cutscene_card_title = ""
	GameState.cutscene_skip_hint = ""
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
	GameState.cutscene_bistro_backdrop = false
	GameState.cutscene_card_title = ""
	GameState.cutscene_skip_hint = ""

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
		var item: Array = subs[_cutscene_sub_idx] as Array
		if t_ref + 0.05 < float(item[0]):
			break
		var next_t: float = float(subs[_cutscene_sub_idx + 1][0]) if (_cutscene_sub_idx + 1 < subs.size()) else (float(item[0]) + 4.2)
		var dur: float = clampf(next_t - float(item[0]) + 0.25, 1.4, 6.2)
		GameState.show_subtitle(String(item[1]), dur)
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
		if pl.global_position.distance_to(sp_g) > 2.5 or announce_title:
			pl.teleport_to_world_pos(sp_g, GameState.NEW_GAME_SPAWN_YAW)
		else:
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
	GameState.cutscene_bistro_backdrop = false
	GameState.cutscene_card_title = ""
	GameState.cutscene_skip_hint = ""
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
	GameState.cutscene_bistro_backdrop = false
	GameState.cutscene_card_title = ""
	GameState.cutscene_skip_hint = ""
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
			if float(it[0]) <= seek_sec + 0.35:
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
		_cutscene_active_scene_id = stage_key
		_cutscene_active_subs = meta_p.get("subtitles", []) as Array
		_cutscene_resume_mission_id = ""
		dir.start_scene(stage_key, vcw)
		dir.update_scene(seek_sec)
		_cutscene_sub_idx = 0
		GameState.clear_subtitle()
		for item_vp: Variant in _cutscene_active_subs:
			var itp: Array = item_vp as Array
			if itp.size() >= 2 and float(itp[0]) <= seek_sec + 0.35:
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
	_cutscene_active_scene_id = scene_id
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
	GameState.cutscene_bistro_backdrop = false
	GameState.cutscene_card_title = ""
	GameState.cutscene_skip_hint = "按 [空格 / 回车] 跳过剧情过场"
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
	hint_lbl.text = "按 [空格 / 回车 / Esc] 结束演职员表"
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
		GameState.cutscene_bistro_backdrop = false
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


func _queue_mob_phone_call(mob_key: String, help_text: String = "", delay_sec: float = 3.2) -> void:
	var pman: Dictionary = _get_phone_manifest()
	if pman.has(mob_key):
		var entry: Dictionary = pman[mob_key] as Dictionary
		var lines: Array = entry.get("lines", []) as Array
		if not lines.is_empty():
			_pending_story_calls.append({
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
	_pending_story_calls.append({
		"delay": delay_sec,
		"lines": [{"ogg": stream_key, "dur": 6.5, "text": subtitle_text}],
		"help": help_text,
	})


func _end_active_phone_call(show_help: bool = true) -> void:
	if _active_phone_call.is_empty():
		return
	var help_t: String = String(_active_phone_call.get("help", ""))
	_active_phone_call.clear()
	AudioManager.stop_story_stream()
	var pl: PlayerController = GameState.player as PlayerController
	if pl != null and is_instance_valid(pl) and pl.visuals != null:
		pl.visuals.set_phone_visible(false)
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
			if timer_rem <= 0.0:
				_active_phone_call["phase"] = "talk"
				_active_phone_call["line_idx"] = 0
				_active_phone_call["timer"] = 0.0
				if pl.visuals != null:
					pl.visuals.set_phone_visible(true)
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
		if sub_txt != "":
			GameState.show_subtitle(sub_txt, dur_l + 0.25)
		_active_phone_call["timer"] = dur_l
		return

	if _pending_story_calls.is_empty() or active_id != "" or _side_job_type != "" or GameState.cutscene_active:
		return
	if pl == null or not is_instance_valid(pl) or pl.is_wasted or pl.current_vehicle != null:
		return
	var top: Dictionary = _pending_story_calls[0]
	var rem: float = float(top.get("delay", 0.0)) - delta
	top["delay"] = rem
	_pending_story_calls[0] = top
	if rem > 0.0:
		return
	_pending_story_calls.pop_front()
	GameState.cell_phone_unlocked = true
	AudioManager.play_sfx("phone", -2.8, 1.0)
	_active_phone_call = {
		"phase": "ring",
		"timer": 1.15,
		"line_idx": 0,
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
		cyl.height = 0.72
		cyl.cap_top = false
		cyl.cap_bottom = false
		var beam := MeshInstance3D.new()
		beam.mesh = cyl
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var bmat := StandardMaterial3D.new()
		bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		bmat.cull_mode = BaseMaterial3D.CULL_DISABLED
		bmat.albedo_color = Color(col.r, col.g, col.b, 0.24)
		beam.material_override = bmat
		beam.position = Vector3(0.0, 0.36, 0.0)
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
		if not allow_free_coronas or not is_mission_unlocked(mid) or VEHICLE_ENTRY_CHALLENGES.has(mid):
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
		if owned:
			sale_holder.visible = false
			var pending: int = int(prop.get("pending_income", 0))
			var rev_active: bool = GameState.is_property_revenue_active(String(entry["id"]))
			var show_rev: bool = (rev_active and int(prop.get("daily_income", 0)) > 0 and pending >= PickupCatalog.REVENUE_MIN_COLLECT_CASH)
			rev_holder.visible = show_rev
			vis_dollar.visible = show_rev
			lbl.text = "$ %s · 待领 $%d" % [String(prop["name"]).split(" (")[0], pending]
		else:
			rev_holder.visible = false
			vis_dollar.visible = false
			sale_holder.visible = has_sale
			var is_locked: bool = (bool(prop.get("requires_shakedown", false)) and not shakedown_done)
			vis_locked.visible = is_locked
			vis_fsale.visible = not is_locked
			lbl.text = "⌂ %s ($%d)" % [String(prop["name"]).split(" (")[0], int(prop["price"])]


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
				var prop_d: Dictionary = GameState.get_property_by_id(pid)
				var pname: String = String(prop_d.get("name", pid)).split(" (")[0]
				GameState.push_feed("$ 营业分红入账", "%s 已收取现金收益 +$%d！" % [pname, got_cash], Color(0.32, 1.0, 0.68))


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
			var collected_n: int = GameState.hidden_packages_collected.size()
			var spawner_ref: WorldSpawner = GameState.spawner as WorldSpawner
			if spawner_ref != null:
				if collected_n == 80 and GameState.is_property_owned("vercetti_estate"):
					spawner_ref.spawn_vehicle("maverick", Vector3(-378.0, 22.4, 575.0), 0.0, "PARKED", Color(0.92, 0.96, 1.0))
				elif collected_n == 90:
					spawner_ref.spawn_vehicle("rhino", Vector3(-1695.0, 5.6, -238.0), 0.0, "PARKED", Color(0.38, 0.44, 0.34))
				elif collected_n == 100:
					spawner_ref.spawn_vehicle("hunter", Vector3(-1642.0, 6.2, -296.0), 0.0, "PARKED", Color(0.28, 0.34, 0.26))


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
	_rampage_saved_weapons = {
		"owned": pl.owned_weapons.duplicate(),
		"clip": pl.clip_ammo.duplicate(),
		"reserve": pl.reserve_ammo.duplicate(),
		"weapon_index": pl.weapon_index,
	}
	var wid: String = String(spot.get("weapon", "uzi"))
	var is_runover: bool = bool(spot.get("vehicle_runover", false))
	var is_driveby: bool = bool(spot.get("drive_by", false))
	if not is_runover and wid != "vehicle_runover":
		var w_idx: int = WeaponCatalog.find_index(wid)
		if w_idx > 0:
			pl.owned_weapons[w_idx] = true
			var cmax: int = int(WeaponCatalog.WEAPONS[w_idx].get("clip_size", 0))
			if cmax > 0:
				pl.clip_ammo[w_idx] = cmax
				pl.reserve_ammo[w_idx] = 9999
			pl._equip_weapon(w_idx)
	var quota: int = int(spot["quota"])
	var fac: String = String(spot["faction"])
	var base_p: Vector3 = spot["pos"]
	var spawn_cnt: int = clampi(quota, 8, 18)
	_active_rampage["kills_done"] = 0
	for i: int in range(spawn_cnt):
		var ang: float = float(i) * (TAU / maxf(1.0, float(spawn_cnt)))
		var off := Vector3(cos(ang) * randf_range(10.0, 22.0), 0.0, sin(ang) * randf_range(10.0, 22.0))
		var en_pos: Vector3 = _ground_pos(base_p + off, 0.12)
		var en: NpcActor = _spawn_gang_enemy(spawner, en_pos, fac, "rampage_target")
		_rampage_enemies.append(en)
	var mode_desc: String = "驾车撞击" if is_runover else ("车载侧窗扫射" if is_driveby else "指定武器")
	GameState.active_mission_title = "RAMPAGE · %s" % String(spot["title"])
	GameState.active_mission_objective = "限时 120 秒以%s消灭帮派目标 (0/%d)" % [mode_desc, quota]
	GameState.active_mission_timer = _rampage_timer
	GameState.show_banner("RAMPAGE! 街头暴走开始", "%s · 120 秒内消灭 %d 名帮派目标！" % [String(spot["title"]), quota], Color(1.0, 0.18, 0.64))
	AudioManager.play_sfx("mission_start", -3.0, 1.15)


func _update_rampage(delta: float) -> void:
	_rampage_timer -= delta
	GameState.active_mission_timer = _rampage_timer
	var pl: PlayerController = GameState.player as PlayerController
	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	var quota: int = int(_active_rampage.get("quota", 20))
	var kills_done: int = int(_active_rampage.get("kills_done", 0))
	var alive: int = 0
	for idx_e: int in range(_rampage_enemies.size() - 1, -1, -1):
		var raw_e: Variant = _rampage_enemies[idx_e]
		if raw_e == null or not is_instance_valid(raw_e):
			_rampage_enemies.remove_at(idx_e)
			continue
		var en: NpcActor = raw_e as NpcActor
		if en == null or en.is_dead:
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
	GameState.active_mission_objective = "暴走挑战进度：已消灭 %d / %d" % [mini(kills_done, quota), quota]
	if kills_done >= quota:
		var rid: int = int(_active_rampage["id"])
		if not GameState.rampages_completed.has(rid):
			GameState.rampages_completed.append(rid)
		var done_cnt: int = GameState.rampages_completed.size()
		var reward: int = int(_active_rampage.get("reward", done_cnt * 50))
		if done_cnt >= GameState.RAMPAGES_TOTAL:
			reward += 1000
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
	var pmat := StandardMaterial3D.new()
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	pmat.albedo_color = Color(1.0, 0.30, 0.80, 0.20)
	pillar.material_override = pmat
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
		if not allow_coronas or not is_mission_unlocked(mid):
			holder.visible = false
			continue
		var spos: Vector3 = m["start_pos"]
		var key: String = "%s_%d_%d" % [String(m.get("letter", "L")), int(roundf(spos.x * 0.5)), int(roundf(spos.z * 0.5))]
		if seen_spots.has(key):
			holder.visible = false
			continue
		seen_spots[key] = true
		if not bool(entry.get("ground_snapped", false)) and p_ref.distance_to(spos) < 125.0:
			var snapped: Vector3 = _ground_pos(spos, 0.04)
			if absf(snapped.y - spos.y) < 5.0:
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
		if not is_mission_unlocked(mid):
			continue
		var holder: Node3D = entry["node"] as Node3D
		var spos: Vector3 = holder.position if holder != null else (m["start_pos"] as Vector3)
		var d: float = Vector2(p_pos.x - spos.x, p_pos.z - spos.z).length()
		if d < 10.5 and absf(p_pos.y - spos.y) < 4.5:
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
		if Vector2(p_pos.x - (-1003.50), p_pos.z - 836.00).length() > 4.6:
			_sunshine_rearm_away = true
	for entry: Dictionary in _corona_nodes:
		var m: Dictionary = entry["data"]
		var mid: String = String(m.get("id", ""))
		if not is_mission_unlocked(mid) or VEHICLE_ENTRY_CHALLENGES.has(mid):
			continue
		var holder: Node3D = entry["node"] as Node3D
		var spos: Vector3 = holder.position if holder != null else (m["start_pos"] as Vector3)
		if Vector2(p_pos.x - spos.x, p_pos.z - spos.z).length() < 3.2 and absf(p_pos.y - spos.y) < 3.5:
			if mid in SUNSHINE_RACE_IDS:
				if _sunshine_rearm_away:
					GameState.sunshine_race_selector_open = true
					_sunshine_input_cd = 0.22
					AudioManager.play_ui_sfx("ui_select")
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
			AudioManager.play_ui_sfx("ui_error")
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
			AudioManager.play_ui_sfx("ui_error")
			GameState.show_help_message("现金不足！参加【%s】需要缴纳报名费 $%d。" % [String(chosen["title"]).split(" (")[0], entry_fee], 4.5)
			return

	active_id = mission_id
	stage = 1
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
	GameState.show_mission_title(String(chosen["title"]).split(" (")[0])
	refresh_corona_visibility()

	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	if spawner == null:
		return

	if active_id in ["guardian_angels", "phnom_penh_86", "supply_and_demand", "rub_out", "cop_land"]:
		if GameState.partner_actor != null and is_instance_valid(GameState.partner_actor) and GameState.partner_actor.has_method("arrive_near_player"):
			GameState.partner_actor.call("arrive_near_player", "汤米，兰斯·万斯就位，咱们动手吧！")

	_clear_retry_taxi()
	var col: Color = chosen["color"]
	if BespokeMissionDirectorScript.handles_mission(active_id):
		_ensure_bespoke_director().call("start_bespoke", active_id, chosen, spawner, col)
		GameState.mission_state_changed.emit()
		return

	match active_id:
		"the_party":
			var rafael_pos := Vector3(97.50, 4.40, 1133.60)
			_set_objective("前往海洋海滩的拉斐尔服装店换上晚宴西装", rafael_pos, col, true)
			GameState.show_subtitle("肯：先去拉斐尔服装店换套体面的行头，再去二号码头见科尔特斯上校。", 6.0)

		"back_alley_brawl":
			var malibu_pos := Vector3(491.00, 4.40, 77.70)
			_set_objective("前往罪恶角的马里布俱乐部找线人肯特·保罗打听消息", malibu_pos, col, true)
			GameState.show_subtitle("肯：去马里布俱乐部找肯特·保罗，城里所有黑道风声都逃不过他的耳朵。", 6.0)

		"jury_fury":
			if GameState.player != null and GameState.player.has_method("give_weapon"):
				GameState.player.call("give_weapon", "hammer", true)
			var j1_pos := Vector3(191.40, 3.40, 1026.70)
			var j2_pos := Vector3(536.40, 7.60, -217.40)
			var car1: VehicleActor = spawner.spawn_vehicle("sentinel", _ground_pos(j1_pos, 0.14), 0.0, "PARKED", Color(0.76, 0.16, 0.22), "juror_car_1")
			var car2: VehicleActor = spawner.spawn_vehicle("admiral", _ground_pos(j2_pos, 0.14), PI * 0.5, "PARKED", Color(0.18, 0.36, 0.68), "juror_car_2")
			if car1 != null:
				_secondary_vehicles.append(car1)
				_mission_entities.append(car1)
			if car2 != null:
				_secondary_vehicles.append(car2)
				_mission_entities.append(car2)
			_set_objective("前往海洋海滩与罪恶角砸毁两名陪审员的座驾向其施压 (0/2)", j1_pos, col, false)
			GameState.show_subtitle("肯：吓唬那两个陪审员就行，拿铁锤把他们的爱车砸个稀巴烂！", 6.0)

		"riot":
			var raf_r := Vector3(97.50, 4.40, 1133.60)
			_set_objective("前往拉斐尔服装店换上货运工装服", raf_r, col, true)
			GameState.show_subtitle("埃弗里：先去拉斐尔店里换身工装，再去斯潘德货运场站挑起罢工暴乱！", 6.0)

		"treacherous_swine":
			if GameState.player != null and GameState.player.has_method("give_weapon"):
				GameState.player.call("give_weapon", "chainsaw", true)
			var gonz_pos := Vector3(476.80, 5.00, -30.40)
			_spawn_enemies_ring(spawner, gonz_pos, [Vector3(-3.5, 0.0, -3.0), Vector3(3.5, 0.0, -3.0)], "diaz", "gonzalez_guard", 170.0)
			var gonz_npc: NpcActor = _spawn_gang_enemy(spawner, gonz_pos + Vector3(0.0, 0.0, 2.5), "gonzalez", "gonzalez_target")
			if gonz_npc != null:
				gonz_npc.max_hp = 195.0
				gonz_npc.hp = 195.0
				_target_enemies.append(gonz_npc)
				_mission_entities.append(gonz_npc)
			_set_objective("带上电锯前往罪恶角顶层公寓解决叛徒冈萨雷斯与保镖 (0/3)", gonz_pos, col, false)
			GameState.show_subtitle("科尔特斯：冈萨雷斯出卖了你的码头交易，拿上这把电锯去处理掉他。", 6.0)

		"mall_shootout":
			var mall_meet := Vector3(6.10, 9.10, 937.10)
			_set_objective("前往华盛顿购物中心二层与法国信使接头", mall_meet, col, true)
			GameState.show_subtitle("科尔特斯：去华盛顿购物中心与信使会合，把制导芯片安全带回游艇。", 6.0)

		"guardian_angels":
			var garage_gun := Vector3(154.80, 4.20, 1193.60)
			_set_objective("前往海洋海滩多层停车场取走科尔特斯预留的自动步枪", garage_gun, col, true)
			GameState.show_subtitle("科尔特斯：我把一把重火力步枪留在了多层停车场，拿上它去保护迪亚兹交易。", 6.0)

		"the_chase":
			var apt_pos := Vector3(380.30, 4.00, -247.40)
			_set_objective("前往罪恶角公寓搜查偷钱贼的藏身处", apt_pos, col, true)
			GameState.show_subtitle("迪亚兹：有个混蛋敢偷我的货款！去罪恶角他的公寓盯住他，看他把钱藏哪了！", 6.0)

		"phnom_penh_86":
			_ensure_bespoke_director().call("start_bespoke", active_id, chosen, spawner, col)

		"sir_yes_sir":
			mission_timer = 210.0
			var convoy_pos := Vector3(-760.40, 4.30, -101.90)
			var vcw_t: ViceCityWorld = _get_vc_world()
			if vcw_t != null:
				vcw_t.force_load_around(convoy_pos, 220.0)
			_target_vehicle = spawner.spawn_vehicle("rhino", _ground_pos(convoy_pos, 0.22), PI, "PARKED", Color(0.28, 0.34, 0.22), "convoy_rhino")
			if _target_vehicle != null:
				_mission_entities.append(_target_vehicle)
			var t_offs: Array[Vector3] = [Vector3(-5.0, 0.0, -6.0), Vector3(5.0, 0.0, -6.0), Vector3(-5.0, 0.0, 6.0), Vector3(5.0, 0.0, 6.0)]
			_spawn_enemies_ring(spawner, convoy_pos, t_offs, "forelli", "army_escort")
			_set_objective("在小海地主干道夺取军方犀牛主战坦克", convoy_pos, col, false)
			GameState.show_subtitle("科尔特斯：军方正在押运一辆犀牛主战坦克穿过西岛，替我把它抢进罪恶港车库！", 6.0)

		"the_fastest_boat":
			var boatyard_pos := Vector3(-643.20, 6.00, 1495.30)
			var b_offs: Array[Vector3] = [Vector3(-6.0, 0.0, -5.0), Vector3(6.0, 0.0, -5.0), Vector3(-5.0, 0.0, 6.0), Vector3(5.0, 0.0, 6.0)]
			_spawn_enemies_ring(spawner, boatyard_pos, b_offs, "cuban", "boatyard_guard")
			_target_vehicle = spawner.spawn_vehicle("squalo", Vector3(-597.60, -0.22, 1507.70), 0.0, "PARKED", Color(0.96, 0.96, 0.98), "diaz_squalo")
			if _target_vehicle != null:
				_mission_entities.append(_target_vehicle)
			_set_objective("杀入罪恶港造船厂肃清守卫，夺取码头上的高速快艇 (0/4)", boatyard_pos, col, false)
			GameState.show_subtitle("迪亚兹：罪恶港船坞刚造好全城最快的双涡轮快艇，去把它给我开回豪宅码头！", 6.0)

		"supply_and_demand":
			_ensure_bespoke_director().call("start_bespoke", active_id, chosen, spawner, col)

		"all_hands_on_deck":
			var bay_def := Vector3(-332.60, 1.50, 1233.00)
			var a_offs: Array[Vector3] = [
				Vector3(-8.0, 0.0, -6.0), Vector3(8.0, 0.0, -6.0),
				Vector3(-7.0, 0.0, 6.0), Vector3(7.0, 0.0, 6.0),
				Vector3(0.0, 0.0, -10.0), Vector3(0.0, 0.0, 10.0),
			]
			_spawn_enemies_ring(spawner, Vector3(-246.60, 1.50, 1360.50), a_offs, "forelli", "french_boarder", 190.0)
			_set_objective("守卫二号码头与游艇甲板，歼灭围剿科尔特斯上校的特工部队 (0/6)", bay_def, col, false)
			GameState.show_subtitle("科尔特斯：特工舰队封锁了海湾，维尔切蒂先生，帮我杀出重围！", 6.0)

		"death_row":
			mission_timer = 195.0
			var junkyard_pos := Vector3(-1240.30, 4.50, -7.50)
			var d_offs: Array[Vector3] = [
				Vector3(-8.0, 0.0, -6.0), Vector3(8.0, 0.0, -6.0),
				Vector3(-6.0, 0.0, 6.0), Vector3(6.0, 0.0, 6.0),
				Vector3(0.0, 0.0, 10.0),
			]
			_spawn_enemies_ring(spawner, junkyard_pos, d_offs, "diaz", "junkyard_guard", 175.0)
			_target_vehicle = spawner.spawn_vehicle("sentinel", _ground_pos(junkyard_pos + Vector3(8.0, 0.0, -10.0), 0.16), 0.0, "PARKED", Color(0.92, 0.92, 0.96), "lance_escape_car")
			if _target_vehicle != null:
				_mission_entities.append(_target_vehicle)
			_set_objective("赶在兰斯伤重毙命前杀入小海地废车场歼灭看守 (0/5)", junkyard_pos, col, false)
			GameState.show_subtitle("肯特·保罗：迪亚兹的手下把兰斯关在小海地废车场严刑拷打，快去救他！", 6.0)

		"rub_out":
			if GameState.player != null and GameState.player.has_method("give_weapon"):
				GameState.player.call("give_weapon", "carbine", true)
			var mansion_pos := Vector3(-378.50, 12.50, 552.70)
			var r_offs: Array[Vector3] = [
				Vector3(-12.0, 0.0, -14.0), Vector3(12.0, 0.0, -14.0),
				Vector3(-8.0, 0.0, -6.0), Vector3(8.0, 0.0, -6.0),
				Vector3(-4.0, 0.0, 2.0), Vector3(4.0, 0.0, 2.0),
				Vector3(0.0, 0.0, 7.0),
			]
			_spawn_enemies_ring(spawner, mansion_pos, r_offs, "diaz", "diaz_boss", 280.0)
			_set_objective("与兰斯攻入海星岛迪亚兹豪宅，铲除迪亚兹与全部贴身护卫 (0/7)", mansion_pos, col, false)
			GameState.show_subtitle("兰斯：拿好步枪，汤米！今晚咱们彻底拿下里卡多·迪亚兹和这座庄园！", 6.0)

		"shakedown":
			mission_timer = 300.0
			var npm_pos := Vector3(425.10, 12.10, -1085.00)
			var sh_offs: Array[Vector3] = [
				Vector3(-10.0, 0.0, -6.0), Vector3(10.0, 0.0, -6.0),
				Vector3(-8.0, 0.0, 8.0), Vector3(8.0, 0.0, 8.0),
				Vector3(0.0, 0.0, 14.0),
			]
			_spawn_enemies_ring(spawner, npm_pos, sh_offs, "sharks", "mall_enforcer")
			_set_objective("限时 5 分钟前往北角大型购物中心扫平拒交保护费的打手 (0/5)", npm_pos, col, false)
			GameState.show_subtitle("汤米：必须让全城商铺立刻明白，现在海星岛庄园换谁当家了！", 6.0)

		"bar_brawl":
			var cafe_p := Vector3(240.90, 4.80, 1241.80)
			_set_objective("前往海洋大道街角咖啡馆找店主算账", cafe_p, col, true)
			GameState.show_subtitle("汤米：海滨咖啡馆敢拒交保护费？带人去问问是谁在背后撑腰！", 6.0)

		"cop_land":
			var lockup_p := Vector3(157.40, 3.40, 1277.00)
			_set_objective("前往海洋海滩秘密车库换上警服并驾驶执勤警车", lockup_p, col, true)
			GameState.show_subtitle("汤米：先去海滩车库把那两个巡警骗进来换上警服，再潜入北角商场引爆炸药。", 6.0)

		"the_job":
			if GameState.player != null and GameState.player.has_method("set_outfit_by_index"):
				GameState.player.call("set_outfit_by_index", 8)
			var bank_p := Vector3(-912.50, 6.50, 328.60)
			var vcw_b: ViceCityWorld = _get_vc_world()
			if vcw_b != null:
				vcw_b.force_load_around(bank_p, 220.0)
			_target_enemies.clear()
			for b_off: Vector3 in [Vector3(6.0, 0.0, -6.0), Vector3(6.0, 0.0, 6.0), Vector3(12.0, 0.0, -8.0), Vector3(12.0, 0.0, 8.0)]:
				var swat: NpcActor = spawner.spawn_npc("swat", _ground_pos(bank_p + b_off, 0.10), "bank_swat")
				if swat != null:
					_target_enemies.append(swat)
					_mission_entities.append(swat)
			var getaway: VehicleActor = spawner.spawn_vehicle("taxi", _ground_pos(bank_p + Vector3(16.0, 0.0, 0.0), 0.16), 0.0, "PARKED", Color(0.98, 0.82, 0.16), "heist_getaway")
			if getaway != null:
				_mission_entities.append(getaway)
			_set_objective("攻入小哈瓦那腐败大银行，击退金库外的特警突击队 (0/4)", bank_p, col, false)
			GameState.show_subtitle("菲尔：金库大门就绪！干掉围上来的特警，抢走金库现钞袋撤往安全屋！", 6.0)

		"spilling_the_beans":
			var malibu_info := Vector3(491.00, 4.40, 77.70)
			_set_objective("前往马里布俱乐部向肯特·保罗打听假钞雕版情报", malibu_info, col, true)
			GameState.show_subtitle("欧内斯特：听说三合会印钞集团把雕版运到了港口，先去马里布问问肯特·保罗。", 6.0)

		"hit_the_courier":
			var helipad_p := Vector3(-683.10, 5.40, 1567.00)
			var c_offs: Array[Vector3] = [
				Vector3(-7.0, 0.0, -6.0), Vector3(7.0, 0.0, -6.0),
				Vector3(-6.0, 0.0, 6.0), Vector3(6.0, 0.0, 6.0),
				Vector3(0.0, 0.0, 2.0),
			]
			_spawn_enemies_ring(spawner, helipad_p, c_offs, "sharks", "plates_courier", 180.0)
			_set_objective("赶往罪恶港直升机停机坪截杀假钞印版信使与护卫队 (0/5)", helipad_p, col, false)
			GameState.show_subtitle("欧内斯特：携带假钞雕版的女信使刚刚降落在罪恶港停机坪，快去截下印版箱！", 6.0)

		"cap_the_collector":
			var c1 := Vector3(-640.90, 6.80, 1491.80)
			var c2 := Vector3(-1014.50, 6.00, 833.30)
			var c3 := Vector3(499.80, 4.50, 63.80)
			_target_enemies.clear()
			for spot_c: Vector3 in [c1, c2, c3]:
				for sub_off: Vector3 in [Vector3(-2.2, 0.0, 0.0), Vector3(2.2, 0.0, 0.0)]:
					var mob_c: NpcActor = _spawn_gang_enemy(spawner, spot_c + sub_off, "forelli", "tax_collector")
					if mob_c != null:
						_target_enemies.append(mob_c)
						_mission_entities.append(mob_c)
			_set_objective("猎杀洗劫造船厂、阳光车行与马里布的弗雷利家族收账小队 (0/6)", c1, col, false)
			GameState.show_subtitle("欧内斯特：桑尼派来的黑手党收账人打伤了我，正在挨个洗劫你的产业！宰了他们！", 6.5)

		"keep_your_friends_close":
			var estate_pos := Vector3(-378.50, 12.50, 552.70)
			var f_offs: Array[Vector3] = [
				Vector3(-12.0, 0.0, -12.0), Vector3(12.0, 0.0, -12.0),
				Vector3(-9.0, 0.0, -4.0), Vector3(9.0, 0.0, -4.0),
				Vector3(-14.0, 0.0, 6.0), Vector3(14.0, 0.0, 6.0),
				Vector3(-4.0, 0.0, 8.0), Vector3(0.0, 0.0, 12.0),
			]
			_spawn_enemies_ring(spawner, estate_pos, f_offs, "forelli", "sonny_finale", 340.0)
			if _target_enemies.size() >= 2:
				var lance_boss: NpcActor = _target_enemies[_target_enemies.size() - 2] as NpcActor
				var sonny_boss: NpcActor = _target_enemies[_target_enemies.size() - 1] as NpcActor
				if lance_boss != null and lance_boss.visuals != null:
					lance_boss.visuals.setup_style("lance", 77)
					lance_boss.max_hp = 280.0
					lance_boss.hp = 280.0
				if sonny_boss != null and sonny_boss.visuals != null:
					sonny_boss.visuals.setup_style("sonny", 88)
			_set_objective("死守维尔切蒂庄园大厅，彻底消灭叛徒兰斯与桑尼·弗雷利 (0/8)", estate_pos, col, false)
			GameState.show_subtitle("桑尼：汤米，你欠我的钱该连本带利拿命来抵了！", 6.5)

		"publicity_tour":
			var limo_pos := Vector3(-860.0, 5.0, -1155.0)
			_target_vehicle = spawner.spawn_vehicle("love_fist", _ground_pos(limo_pos, 0.18), PI, "PARKED", Color(0.18, 0.10, 0.24), "love_fist_bomb_limo")
			if _target_vehicle != null:
				_mission_entities.append(_target_vehicle)
			_set_objective("登上摇滚乐队加长礼车准备前往演唱会场", limo_pos, col, true)
			GameState.show_subtitle("杰兹：汤米老兄，快开车送我们去会场，今晚全场爆满！", 6.0)

		"waste_the_wife":
			var comet_p := Vector3(328.50, 4.50, -328.00)
			_target_vehicle = spawner.spawn_vehicle("comet", _ground_pos(comet_p, 0.16), 0.0, "TRAFFIC", Color(0.92, 0.18, 0.26), "mrs_dawson_comet")
			if _target_vehicle != null:
				_target_vehicle.max_hp = 850.0
				_target_vehicle.hp = 850.0
				_mission_entities.append(_target_vehicle)
			_set_objective("驾车猛烈撞击目标跑车直至起火报废（禁止开枪射击）", comet_p, col, false)
			GameState.show_subtitle("神秘雇主：记住，这必须看起来像一场纯粹的交通事故，绝不能留下弹孔！", 6.0)

		"martha_s_mug_shot":
			if GameState.player != null and GameState.player.has_method("give_weapon"):
				GameState.player.call("give_weapon", "camera", true)
			var vantage_p := Vector3(246.80, 11.40, 818.50)
			_set_objective("携带相机潜入华盛顿海滨观景阳台锁定偷拍机位", vantage_p, col, true)
			GameState.show_subtitle("史蒂夫：拿好这台长焦相机，去海滨酒店对面阳台把施拉布议员的丑态全拍下来！", 6.0)

		_:
			_start_extended_mission(active_id, chosen, spawner, col)

	GameState.mission_state_changed.emit()


func _update_active_mission(delta: float) -> void:
	if GameState.player == null or not is_instance_valid(GameState.player):
		return
	var pl: PlayerController = GameState.player as PlayerController
	if pl.is_wasted or pl.is_busted:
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
			if stage == 1:
				var raf_p := Vector3(97.50, 4.40, 1133.60)
				if Vector2(pl.global_position.x - raf_p.x, pl.global_position.z - raf_p.z).length() < 5.5:
					stage = 2
					if pl.has_method("set_outfit_by_index"):
						pl.call("set_outfit_by_index", 1)
					AudioManager.play_sfx("pickup", -3.8, 1.05)
					var pier_p := Vector3(-246.60, 1.30, 1360.50)
					_set_objective("已换上晚宴西装！前往二号码头登上科尔特斯上校的私人游艇", pier_p, Color(1.0, 0.36, 0.78), true)
					GameState.show_subtitle("拉斐尔：这身剪裁堪称艺术品，先生！祝您晚宴愉快。", 4.5)
			elif stage == 2:
				var pier_p2 := Vector3(-246.60, 1.30, 1360.50)
				if Vector2(pl.global_position.x - pier_p2.x, pl.global_position.z - pier_p2.z).length() < 9.5:
					stage = 3
					if spawner != null:
						var merc_car: VehicleActor = spawner.spawn_vehicle("cheetah", _ground_pos(Vector3(-240.0, 4.1, 1344.0), 0.14), 0.0, "PARKED", Color(0.95, 0.22, 0.42), "mercedes_car")
						if merc_car != null:
							_mission_entities.append(merc_car)
					var pole_p := Vector3(97.20, 4.58, 1469.73)
					_set_objective("驾车护送梅赛德斯前往海洋海滩的极点俱乐部", pole_p, Color(1.0, 0.36, 0.78), true)
					if GameState._cli_self_test_path == "":
						start_standalone_cutscene("law_1b", "")
					else:
						GameState.show_subtitle("梅赛德斯：维尔切蒂先生，送我去海洋海滩的极点俱乐部吧。", 5.5)
			elif stage == 3:
				var pole_p2 := Vector3(97.20, 4.58, 1469.73)
				if Vector2(pl.global_position.x - pole_p2.x, pl.global_position.z - pole_p2.z).length() < 8.0:
					_complete_mission(100)

		"back_alley_brawl":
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
						GameState.show_subtitle("肯特·保罗：去海洋大道后面的小巷找大厨里奥，那家伙手头消息灵通得很！", 5.5)
			elif stage == 2:
				if _count_alive_targets() == 0:
					stage = 3
					var leo_drop := _ground_pos(Vector3(376.60, 3.00, 631.90), 0.12)
					_spawn_briefcase(leo_drop)
					_set_objective("拾取里奥掉落的大哥大移动电话", leo_drop, Color(1.0, 0.78, 0.24), false)
			elif stage == 3:
				if _briefcase_node != null and is_instance_valid(_briefcase_node) and pl.global_position.distance_to(_briefcase_node.global_position) < 3.6:
					_briefcase_node.queue_free()
					_briefcase_node = null
					GameState.cell_phone_unlocked = true
					if pl.has_method("give_weapon"):
						pl.call("give_weapon", "pistol", true)
					if GameState.partner_actor != null and is_instance_valid(GameState.partner_actor) and GameState.partner_actor.has_method("arrive_near_player"):
						GameState.partner_actor.call("arrive_near_player", "拿着这把枪，跟我冲上我的白色跑车！")
					if spawner != null:
						var lance_car: VehicleActor = spawner.spawn_vehicle("infernus", _ground_pos(Vector3(382.5, 3.5, 636.0), 0.14), PI * 0.5, "PARKED", Color(0.96, 0.96, 0.98), "lance_infernus")
						if lance_car != null:
							_mission_entities.append(lance_car)
						_spawn_enemies_ring(spawner, Vector3(374.0, 3.1, 626.0), [Vector3(-2.5, 0.0, 0.0), Vector3(2.5, 0.0, 0.0), Vector3(0.0, 0.0, -3.0)], "chef", "angry_chef")
					stage = 4
					var ammu_p := Vector3(-56.50, 4.30, 1481.00)
					_set_objective("登上兰斯的白色超跑，前往海洋海滩武装国度熟悉军火补给", ammu_p, Color(1.0, 0.36, 0.78), true)
					GameState.show_help_message("已获得移动电话与 9mm 手枪！今后可接听各路大佬来电。", 6.5)
			elif stage == 4:
				var ammu_p2 := Vector3(-56.50, 4.30, 1481.00)
				if Vector2(pl.global_position.x - ammu_p2.x, pl.global_position.z - ammu_p2.z).length() < 9.0:
					stage = 5
					_set_objective("驾车返回海景酒店甩开尾巴", GameState.HOTEL_DRIVE_POS, Color(1.0, 0.36, 0.78), true)
					GameState.show_subtitle("兰斯：想在城里活命就常来武装国度买家伙，现在先送你回海景酒店！", 5.5)
			elif stage == 5:
				if Vector2(pl.global_position.x - GameState.HOTEL_DRIVE_POS.x, pl.global_position.z - GameState.HOTEL_DRIVE_POS.z).length() < 9.0:
					_complete_mission(200)

		"jury_fury":
			var smashed: int = 0
			var next_car_pos: Vector3 = Vector3(191.40, 3.40, 1026.70)
			for vc: VehicleActor in _secondary_vehicles:
				if vc == null or not is_instance_valid(vc) or vc.is_destroyed or vc.hp < vc.max_hp * 0.45:
					smashed += 1
				else:
					next_car_pos = vc.global_position
			GameState.active_mission_objective = "砸毁两名陪审员的座驾向其施压 (%d/2)" % mini(smashed, 2)
			if smashed < 2:
				GameState.set_gps_target(next_car_pos, "陪审员座驾", Color(1.0, 0.36, 0.78))
			else:
				_complete_mission(400)

		"riot":
			if stage == 1:
				var raf_r2 := Vector3(97.50, 4.40, 1133.60)
				if Vector2(pl.global_position.x - raf_r2.x, pl.global_position.z - raf_r2.z).length() < 5.5:
					stage = 2
					if pl.has_method("set_outfit_by_index"):
						pl.call("set_outfit_by_index", 2)
					var depot_p := Vector3(299.00, 5.40, 314.60)
					if spawner != null:
						_spawn_enemies_ring(spawner, depot_p, [Vector3(-6.0, 0.0, -4.0), Vector3(6.0, 0.0, -4.0), Vector3(-5.0, 0.0, 5.0), Vector3(5.0, 0.0, 5.0)], "cuban", "spand_guard")
						_secondary_vehicles.clear()
						for v_off: Vector3 in [Vector3(-8.5, 0.0, 0.0), Vector3(0.0, 0.0, 8.5), Vector3(8.5, 0.0, 0.0)]:
							var van: VehicleActor = spawner.spawn_vehicle("boxville", _ground_pos(depot_p + v_off, 0.18), 0.0, "PARKED", Color(0.94, 0.94, 0.92), "spand_van")
							if van != null:
								_secondary_vehicles.append(van)
								_mission_entities.append(van)
					_set_objective("前往斯潘德货运场站击退保安并炸毁全部 3 辆货运厢车", depot_p, Color(1.0, 0.36, 0.78), false)
					GameState.show_subtitle("工装已换好！去斯潘德货运场站煽动混战，把院子里的货车全部炸上天！", 5.5)
			elif stage == 2:
				var vans_left: int = 0
				for van_chk: VehicleActor in _secondary_vehicles:
					if van_chk != null and is_instance_valid(van_chk) and not van_chk.is_destroyed:
						vans_left += 1
				var guards_left: int = _count_alive_targets()
				GameState.active_mission_objective = "清除货运场保安 (%d/4) · 摧毁货运厢车 (%d/3)" % [4 - guards_left, 3 - vans_left]
				if vans_left == 0 and guards_left == 0:
					_complete_mission(1000)

		"treacherous_swine":
			if stage == 1:
				var alive_g: int = _count_alive_targets()
				GameState.active_mission_objective = "解决叛徒冈萨雷斯与贴身保镖 (%d/3)" % (3 - alive_g)
				if alive_g == 0:
					stage = 2
					GameState.ensure_min_wanted_stars(2, 120.0, "罪恶角顶层公寓血案", pl.global_position, true)
					var spray_vp := Vector3(327.20, 4.30, -429.90)
					_set_objective("前往罪恶角喷漆房或设法消除警星通缉", spray_vp, Color(1.0, 0.72, 0.18), true)
					GameState.show_subtitle("冈萨雷斯已除！快驾车冲进喷漆房洗掉通缉！", 5.0)
			elif stage == 2:
				var near_vp_spray: bool = Vector2(pl.global_position.x - 327.20, pl.global_position.z - (-429.90)).length() < 9.5
				if GameState.wanted_level == 0 or near_vp_spray:
					GameState.clear_wanted(false)
					_complete_mission(250)

		"mall_shootout":
			if stage == 1:
				var meet_p := Vector3(6.10, 9.10, 937.10)
				if Vector2(pl.global_position.x - meet_p.x, pl.global_position.z - meet_p.z).length() < 9.0:
					stage = 2
					var ambush_p := Vector3(-10.30, 3.40, 938.00)
					if spawner != null:
						_spawn_enemies_ring(spawner, ambush_p, [Vector3(-5.0, 0.0, -5.0), Vector3(5.0, 0.0, -5.0), Vector3(-5.0, 0.0, 5.0), Vector3(5.0, 0.0, 5.0)], "forelli", "french_agent", 150.0)
						var cour_npc: NpcActor = _spawn_gang_enemy(spawner, ambush_p + Vector3(0.0, 0.0, -8.0), "courier", "french_courier")
						if cour_npc != null:
							cour_npc.max_hp = 160.0
							cour_npc.hp = 160.0
							_target_enemies.append(cour_npc)
							_mission_entities.append(cour_npc)
					_set_objective("遭遇特工伏击！全歼伏击者夺回制导芯片 (0/5)", ambush_p, Color(1.0, 0.72, 0.18), false)
					GameState.show_subtitle("信使：糟了，是特工埋伏！快拦住他们夺回芯片！", 5.0)
			elif stage == 2:
				var alive_ms: int = _count_alive_targets()
				GameState.active_mission_objective = "歼灭华盛顿购物中心伏击特工 (%d/5)" % (5 - alive_ms)
				if alive_ms == 0:
					stage = 3
					var chip_pos := _ground_pos(Vector3(-10.30, 3.40, 938.00), 0.12)
					_spawn_briefcase(chip_pos)
					_set_objective("拾取掉落的导弹制导芯片手提箱", chip_pos, Color(1.0, 0.72, 0.18), false)
			elif stage == 3:
				if _briefcase_node != null and is_instance_valid(_briefcase_node) and pl.global_position.distance_to(_briefcase_node.global_position) < 3.8:
					_briefcase_node.queue_free()
					_briefcase_node = null
					stage = 4
					var pier_ret := Vector3(-246.60, 1.30, 1360.50)
					_set_objective("将制导芯片安全送回二号码头科尔特斯游艇", pier_ret, Color(1.0, 0.72, 0.18), true)
			elif stage == 4:
				if Vector2(pl.global_position.x - (-246.60), pl.global_position.z - 1360.50).length() < 9.5:
					_complete_mission(500)

		"guardian_angels":
			if stage == 1:
				var gun_p := Vector3(154.80, 4.20, 1193.60)
				if Vector2(pl.global_position.x - gun_p.x, pl.global_position.z - gun_p.z).length() < 7.5:
					stage = 2
					if pl.has_method("give_weapon"):
						pl.call("give_weapon", "carbine", true)
					var deal_alley := Vector3(458.10, 3.80, 518.70)
					if spawner != null:
						_spawn_enemies_ring(spawner, deal_alley, [Vector3(-7.0, 0.0, -5.0), Vector3(7.0, 0.0, -5.0), Vector3(-6.0, 0.0, 5.5), Vector3(6.0, 0.0, 5.5), Vector3(0.0, 0.0, 8.5)], "haitian", "haitian_raider")
					_set_objective("已拿到自动步枪！前往华盛顿海滩交易后巷掩护里卡多·迪亚兹 (0/5)", deal_alley, Color(1.0, 0.72, 0.18), false)
					GameState.show_subtitle("兰斯：好枪！迪亚兹已经在后巷等着跟古巴帮交易了，快过去架枪！", 5.5)
			elif stage == 2:
				var alive_h: int = _count_alive_targets()
				GameState.active_mission_objective = "击退偷袭交易现场的海地帮枪手 (%d/5)" % (5 - alive_h)
				if alive_h == 0:
					stage = 3
					var case_p := _ground_pos(Vector3(458.10, 3.80, 518.70), 0.12)
					_spawn_briefcase(case_p)
					_set_objective("拾取夺回的交易货款手提箱交给迪亚兹", case_p, Color(1.0, 0.78, 0.24), false)
			elif stage == 3:
				if _briefcase_node != null and is_instance_valid(_briefcase_node) and pl.global_position.distance_to(_briefcase_node.global_position) < 4.0:
					_complete_mission(1000)

		"the_chase":
			if stage == 1:
				var apt_c := Vector3(380.30, 4.00, -247.40)
				if Vector2(pl.global_position.x - apt_c.x, pl.global_position.z - apt_c.z).length() < 9.0:
					stage = 2
					var prawn_hide := Vector3(17.90, 4.50, -1035.50)
					if spawner != null:
						_spawn_enemies_ring(spawner, prawn_hide, [Vector3(-4.0, 0.0, 0.0), Vector3(4.0, 0.0, 0.0)], "sharks", "chase_thief")
					_set_objective("小偷正逃往虾岛豪宅据点！火速追往虾岛查清老巢位置", prawn_hide, Color(0.98, 0.42, 0.22), true)
					GameState.show_subtitle("小偷翻上车顶往北逃向虾岛了，追上去摸清他们的据点！", 5.5)
			elif stage == 2:
				var prawn_h2 := Vector3(17.90, 4.50, -1035.50)
				if Vector2(pl.global_position.x - prawn_h2.x, pl.global_position.z - prawn_h2.z).length() < 18.0:
					_complete_mission(1000)

		"phnom_penh_86":
			_ensure_bespoke_director().call("update_bespoke", delta, pl, spawner)

		"sir_yes_sir":
			if _target_vehicle == null or not is_instance_valid(_target_vehicle) or _target_vehicle.is_destroyed:
				_fail_mission("犀牛主战坦克已被摧毁")
				return
			if stage == 1:
				if pl.current_vehicle == _target_vehicle:
					stage = 2
					GameState.ensure_min_wanted_stars(3, 160.0, "劫持军方主战坦克", pl.global_position, true)
					var lockup_vp := Vector3(-835.00, 4.30, 1315.00)
					_set_objective("已夺取犀牛坦克！在自毁前驶入罪恶港秘密车库", lockup_vp, Color(1.0, 0.72, 0.18), true)
					GameState.show_subtitle("车载警报：自毁程序已启动！全速开往罪恶港秘密车库！", 5.5)
				else:
					GameState.set_gps_target(_target_vehicle.global_position, "犀牛主战坦克", Color(1.0, 0.72, 0.18))
			elif stage == 2:
				var lockup_vp2 := Vector3(-835.00, 4.30, 1315.00)
				if Vector2(_target_vehicle.global_position.x - lockup_vp2.x, _target_vehicle.global_position.z - lockup_vp2.z).length() < 11.0:
					GameState.clear_wanted(false)
					_complete_mission(2000)

		"the_fastest_boat":
			if _target_vehicle == null or not is_instance_valid(_target_vehicle) or _target_vehicle.is_destroyed:
				_fail_mission("高速快艇已被损毁")
				return
			if stage == 1:
				var alive_fb: int = _count_alive_targets()
				GameState.active_mission_objective = "清除罪恶港造船厂守卫 (%d/4) 并登上码头快艇" % (4 - alive_fb)
				if pl.current_vehicle == _target_vehicle or (alive_fb == 0 and pl.global_position.distance_to(_target_vehicle.global_position) < 12.0):
					stage = 2
					var diaz_jetty := Vector3(-378.50, -0.22, 660.00)
					_set_objective("驾驶高速快艇沿内海航道驶回海星岛豪宅南码头", diaz_jetty, Color(0.98, 0.42, 0.22), true)
			elif stage == 2:
				var diaz_jetty2 := Vector3(-378.50, -0.22, 660.00)
				if Vector2(pl.global_position.x - diaz_jetty2.x, pl.global_position.z - diaz_jetty2.z).length() < 16.0:
					_complete_mission(4000)

		"supply_and_demand":
			_ensure_bespoke_director().call("update_bespoke", delta, pl, spawner)

		"all_hands_on_deck":
			var alive_ah: int = _count_alive_targets()
			GameState.active_mission_objective = "击退围攻科尔特斯上校游艇的特工追兵 (%d/6)" % (6 - alive_ah)
			if alive_ah == 0:
				_complete_mission(5000)

		"death_row":
			if stage == 1:
				var alive_dr: int = _count_alive_targets()
				GameState.active_mission_objective = "杀入小海地废车场歼灭看守救出兰斯 (%d/5)" % (5 - alive_dr)
				if alive_dr == 0:
					stage = 2
					mission_timer = 150.0
					if GameState.partner_actor != null and is_instance_valid(GameState.partner_actor) and GameState.partner_actor.has_method("arrive_near_player"):
						GameState.partner_actor.call("arrive_near_player", "汤米……我就知道你会来救我！快送我去市中心医院！")
					var hosp_dt := Vector3(-871.00, 4.40, -1155.50)
					_set_objective("已救出重伤的兰斯！火速驾车送往市中心医院急诊室", hosp_dt, Color(0.96, 0.34, 0.88), true)
			elif stage == 2:
				var hosp_dt2 := Vector3(-871.00, 4.40, -1155.50)
				if Vector2(pl.global_position.x - hosp_dt2.x, pl.global_position.z - hosp_dt2.z).length() < 10.5:
					_complete_mission(0)

		"rub_out":
			var alive_ro: int = _count_alive_targets()
			GameState.active_mission_objective = "攻占海星岛豪宅：铲除里卡多·迪亚兹与护卫 (%d/7)" % (7 - alive_ro)
			if alive_ro == 0:
				GameState.buy_property("vercetti_estate", true)
				_complete_mission(50000)

		"shakedown":
			var alive_sh: int = _count_alive_targets()
			GameState.active_mission_objective = "横扫北角购物中心顽固打手重树家族威信 (%d/5)" % (5 - alive_sh)
			if alive_sh == 0:
				_complete_mission(2000)
				_refresh_property_marker_labels()
				GameState.property_state_changed.emit()

		"bar_brawl":
			if stage == 1:
				var cafe_b := Vector3(240.90, 4.80, 1241.80)
				if Vector2(pl.global_position.x - cafe_b.x, pl.global_position.z - cafe_b.z).length() < 8.5:
					stage = 2
					var dbp_hq := Vector3(346.80, 3.50, 727.10)
					if spawner != null:
						_spawn_enemies_ring(spawner, dbp_hq, [Vector3(-5.0, 0.0, -5.0), Vector3(5.0, 0.0, -5.0), Vector3(-5.0, 0.0, 5.0), Vector3(5.0, 0.0, 5.0), Vector3(0.0, 0.0, 8.0)], "forelli", "dbp_security", 160.0)
					_set_objective("前往华盛顿街区全歼抢地盘的 DBP 安保公司打手 (0/5)", dbp_hq, Color(0.24, 0.94, 0.86), false)
					GameState.show_subtitle("咖啡店主：是华盛顿街区的 DBP 安保公司逼我们交钱的！", 5.0)
			elif stage == 2:
				var alive_bb: int = _count_alive_targets()
				GameState.active_mission_objective = "歼灭华盛顿街区 DBP 安保武装 (%d/5)" % (5 - alive_bb)
				if alive_bb == 0:
					_complete_mission(4000)

		"cop_land":
			if stage == 1:
				var lock_c := Vector3(157.40, 3.40, 1277.00)
				if Vector2(pl.global_position.x - lock_c.x, pl.global_position.z - lock_c.z).length() < 8.0:
					stage = 2
					if pl.has_method("set_outfit_by_index"):
						pl.call("set_outfit_by_index", 5)
					if spawner != null:
						var cruiser: VehicleActor = spawner.spawn_vehicle("vcpd_cruiser", _ground_pos(lock_c + Vector3(5.5, 0.0, 0.0), 0.16), 0.0, "PARKED", Color(0.10, 0.42, 0.22), "copland_car")
						if cruiser != null:
							_target_vehicle = cruiser
							_mission_entities.append(cruiser)
					var tarbrush := Vector3(464.30, 11.20, -1010.90)
					_set_objective("已换上警服！驾驶警车潜入北角购物中心咖啡厅安放定时炸药", tarbrush, Color(0.24, 0.94, 0.86), true)
					GameState.show_subtitle("兰斯：警服很合身，汤米警官！开警车去北角商场咖啡厅埋炸弹！", 5.5)
			elif stage == 2:
				var tarbrush2 := Vector3(464.30, 11.20, -1010.90)
				if Vector2(pl.global_position.x - tarbrush2.x, pl.global_position.z - tarbrush2.z).length() < 9.5:
					stage = 3
					WeaponSystem.spawn_explosion(get_parent(), tarbrush2 + Vector3(0.0, 1.0, 0.0), 10.0, 120.0, pl)
					GameState.ensure_min_wanted_stars(4, 160.0, "北角购物中心爆破案", tarbrush2, true)
					var estate_ret := Vector3(-378.50, 12.50, 552.70)
					_set_objective("咖啡厅已引爆！顶着四星搜捕杀回海星岛维尔切蒂庄园", estate_ret, Color(0.24, 0.94, 0.86), true)
			elif stage == 3:
				if Vector2(pl.global_position.x - (-378.50), pl.global_position.z - 552.70).length() < 14.0:
					GameState.clear_wanted(false)
					_complete_mission(10000)

		"the_job":
			if stage == 1:
				var alive_tj: int = _count_alive_targets()
				GameState.active_mission_objective = "突破腐败大银行特警封锁线 (%d/4)" % (4 - alive_tj)
				if alive_tj == 0:
					stage = 2
					var vault_p := _ground_pos(Vector3(-912.50, 6.50, 328.60), 0.12)
					_spawn_briefcase(vault_p)
					GameState.ensure_min_wanted_stars(4, 180.0, "抢劫小哈瓦那大银行金库", vault_p, true)
					_set_objective("夺取银行金库巨额现钞袋", vault_p, Color(0.96, 0.24, 0.68), false)
			elif stage == 2:
				if _briefcase_node != null and is_instance_valid(_briefcase_node) and pl.global_position.distance_to(_briefcase_node.global_position) < 4.2:
					_briefcase_node.queue_free()
					_briefcase_node = null
					stage = 3
					var cam_hideout := Vector3(-833.00, 5.00, 348.00)
					_set_objective("携款突围前往卡姆的藏身安全屋或冲进喷漆房洗掉通缉", cam_hideout, Color(0.96, 0.24, 0.68), true)
			elif stage == 3:
				var at_cam: bool = Vector2(pl.global_position.x - (-833.00), pl.global_position.z - 348.00).length() < 10.0
				if at_cam or GameState.wanted_level == 0:
					GameState.clear_wanted(false)
					_complete_mission(50000)

		"spilling_the_beans":
			if stage == 1:
				var mal_s := Vector3(491.00, 4.40, 77.70)
				if Vector2(pl.global_position.x - mal_s.x, pl.global_position.z - mal_s.z).length() < 7.5:
					stage = 2
					var ship_p := Vector3(-662.10, 9.30, 1326.80)
					if spawner != null:
						_spawn_enemies_ring(spawner, ship_p, [Vector3(-6.0, 0.0, -5.0), Vector3(6.0, 0.0, -5.0), Vector3(-4.0, 0.0, 5.0), Vector3(4.0, 0.0, 5.0)], "sharks", "ship_security", 150.0)
					_set_objective("前往罪恶港远洋货轮甲板击溃守卫逼问雕版下落 (0/4)", ship_p, Color(0.42, 0.96, 0.48), false)
					GameState.show_subtitle("肯特·保罗：印钞集团的头子就在罪恶港那艘大货轮甲板上！", 5.5)
			elif stage == 2:
				var alive_sb: int = _count_alive_targets()
				GameState.active_mission_objective = "清除远洋货轮甲板武装护卫 (%d/4)" % (4 - alive_sb)
				if alive_sb == 0:
					stage = 3
					var pw_ret := Vector3(-1062.60, 5.00, 278.80)
					_set_objective("已获知印版交接时间！返回小海地印钞厂向欧内斯特部署伏击", pw_ret, Color(0.42, 0.96, 0.48), true)
			elif stage == 3:
				if Vector2(pl.global_position.x - (-1062.60), pl.global_position.z - 278.80).length() < 9.5:
					_complete_mission(2000)

		"hit_the_courier":
			if stage == 1:
				var alive_hc: int = _count_alive_targets()
				GameState.active_mission_objective = "截杀罪恶港停机坪假钞印版信使与护卫 (%d/5)" % (5 - alive_hc)
				if alive_hc == 0:
					stage = 2
					var plate_p := _ground_pos(Vector3(-683.10, 5.40, 1567.00), 0.12)
					_spawn_briefcase(plate_p)
					_set_objective("拾取美钞精雕印版手提箱", plate_p, Color(0.42, 0.96, 0.48), false)
			elif stage == 2:
				if _briefcase_node != null and is_instance_valid(_briefcase_node) and pl.global_position.distance_to(_briefcase_node.global_position) < 4.0:
					_briefcase_node.queue_free()
					_briefcase_node = null
					stage = 3
					var pw_ret2 := Vector3(-1062.60, 5.00, 278.80)
					_set_objective("将假钞雕版安全送回小海地印钞厂", pw_ret2, Color(0.42, 0.96, 0.48), true)
			elif stage == 3:
				if Vector2(pl.global_position.x - (-1062.60), pl.global_position.z - 278.80).length() < 9.5:
					GameState.buy_property("print_works", true)
					_complete_mission(5000)

		"cap_the_collector":
			var alive_cc: int = _count_alive_targets()
			var focus_cc: Vector3 = pl.global_position
			for raw_cc: Variant in _target_enemies:
				if raw_cc != null and is_instance_valid(raw_cc):
					var en_cc: NpcActor = raw_cc as NpcActor
					if en_cc != null and not en_cc.is_dead:
						focus_cc = en_cc.global_position
						break
			GameState.active_mission_objective = "猎杀弗雷利家族武装收账小队 (%d/6)" % (6 - alive_cc)
			if alive_cc > 0:
				GameState.set_gps_target(focus_cc, "弗雷利收账人", Color(0.42, 0.96, 0.48))
			else:
				_complete_mission(30000)

		"keep_your_friends_close":
			var alive_kf: int = _count_alive_targets()
			GameState.active_mission_objective = "终局决战：肃清叛徒兰斯与桑尼·弗雷利黑手党 (%d/8)" % (8 - alive_kf)
			if alive_kf == 0:
				_complete_mission(30000)
				AudioManager.play_story_stream("finale")
				GameState.show_banner("MISSION PASSED · 罪恶都市之王", "桑尼·弗雷利已覆灭！汤米·维尔切蒂正式掌控整座罪恶都市！", Color(1.0, 0.42, 0.84))

		"publicity_tour":
			if _target_vehicle == null or not is_instance_valid(_target_vehicle) or _target_vehicle.is_destroyed:
				_fail_mission("摇滚乐队加长礼车已爆炸损毁")
				return
			if stage == 1:
				if pl.current_vehicle == _target_vehicle:
					stage = 2
					_publicity_bomb_meter = 18.0
					_publicity_defuse_progress = 0.0
					GameState.show_subtitle("杰兹：见鬼！油门踏板底下绑了减速炸弹！别松油门，一慢下来大家全得完蛋！", 6.0)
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
				var def_left: int = maxi(0, ceili(38.0 - _publicity_defuse_progress))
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
				if _publicity_defuse_progress >= 38.0:
					stage = 3
					GameState.active_mission_meter_ratio = -1.0
					AudioManager.play_sfx("pickup", -3.0, 1.15)
					var venue_p := Vector3(-764.00, 5.00, -1138.00)
					_set_objective("炸弹引线已成功剪断！将乐队安全护送至市中心演唱会场", venue_p, Color(1.0, 0.32, 0.68), true)
					GameState.show_subtitle("威利：引线拔掉了！呼……快送我们去会场登台！", 5.5)
			elif stage == 3:
				var venue_p2 := Vector3(-764.00, 5.00, -1138.00)
				if Vector2(_target_vehicle.global_position.x - venue_p2.x, _target_vehicle.global_position.z - venue_p2.z).length() < 11.5:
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
			var vantage_m := Vector3(246.80, 11.40, 818.50)
			if stage == 1:
				if pl.global_position.distance_to(vantage_m) < 7.5:
					stage = 2
					_publicity_bomb_meter = 0.0
					_publicity_defuse_progress = 0.0
					GameState.active_mission_counter_label = "PHOTOS"
					GameState.active_mission_counter_text = "0 / 3"
					var hotel_balcony := Vector3(282.00, 12.20, 818.50)
					if spawner != null:
						var shrub_npc: NpcActor = spawner.spawn_npc("alex_shrub", hotel_balcony + Vector3(-0.7, 0.0, 0.0), "balcony_shrub")
						var candy_npc: NpcActor = spawner.spawn_npc("candy", hotel_balcony + Vector3(0.7, 0.0, 0.0), "balcony_candy")
						if shrub_npc != null:
							shrub_npc.ai_state = "clerk_idle"
							_mission_entities.append(shrub_npc)
						if candy_npc != null:
							candy_npc.ai_state = "clerk_idle"
							_mission_entities.append(candy_npc)
					_set_objective("举起长焦相机对准对面酒店露台连拍 3 张清晰把柄照片 (0/3)", hotel_balcony, Color(0.96, 0.42, 0.92), false)
					GameState.show_subtitle("阿历克斯·施拉布：坎蒂宝贝，没人会知道议员今晚在这儿……", 5.5)
			elif stage == 2:
				_publicity_defuse_progress = maxf(0.0, _publicity_defuse_progress - delta)
				if pl._camera_shutter_flash > 0.05 and _publicity_defuse_progress <= 0.0:
					var cam_fwd_m: Vector3 = -pl.camera.global_transform.basis.z.normalized() if pl.camera != null else Vector3.FORWARD
					var to_balc: Vector3 = (Vector3(282.00, 12.20, 818.50) - pl.global_position).normalized()
					if cam_fwd_m.dot(to_balc) > 0.72:
						_publicity_defuse_progress = 0.55
						_publicity_bomb_meter += 1.0
						var p_cnt: int = int(round(_publicity_bomb_meter))
						GameState.active_mission_counter_text = "%d / 3" % p_cnt
						AudioManager.play_sfx("pickup", -3.0, 1.15)
						if p_cnt >= 3:
							stage = 3
							GameState.active_mission_counter_label = ""
							GameState.active_mission_counter_text = ""
							GameState.ensure_min_wanted_stars(5, 180.0, "联邦探员封锁偷拍现场", pl.global_position, true)
							var film_ret := Vector3(-8.40, 4.90, -958.50)
							_set_objective("3 张关键底片全部到手！突破五星联邦封锁将胶卷送回虾岛电影制片厂", film_ret, Color(0.96, 0.42, 0.92), true)
						else:
							GameState.active_mission_objective = "继续对准露台抓拍剩余照片 (%d/3)" % p_cnt
			elif stage == 3:
				if Vector2(pl.global_position.x - (-8.40), pl.global_position.z - (-958.50)).length() < 11.0:
					GameState.clear_wanted(false)
					_complete_mission(4000)

		_:
			_update_extended_mission(delta, pl, spawner)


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
	if finished_id == "rub_out":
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
	GameState.trigger_autosave(finished_title.split(" (")[0])
	if GameState._cli_self_test_path == "" and MISSION_OUTRO_SCENES.has(finished_id):
		_cutscene_queued_scenes.clear()
		_cutscene_roll_credits_after = false
		var out_sc: String = String(MISSION_OUTRO_SCENES[finished_id])
		if OUTRO_CHAIN_NEXT.has(out_sc):
			_cutscene_queued_scenes.append(String(OUTRO_CHAIN_NEXT[out_sc]))
		if finished_id == "keep_your_friends_close":
			_cutscene_roll_credits_after = true
		start_standalone_cutscene(out_sc, "")


func _enqueue_post_mission_unlocks(finished_id: String) -> void:
	match finished_id:
		"the_party":
			_queue_mob_phone_call("mob_01", "肯特·保罗在马里布俱乐部有新线报。")
		"back_alley_brawl":
			_queue_mob_phone_call("mob_40", "桑尼·弗雷利打来催债电话。")
			_queue_mob_phone_call("mob_99", "华盛顿商场旁的神秘公用电话暗杀委托 [☏] 已在雷达上解锁。", 6.0)
		"road_kill":
			_queue_mob_phone_call("mob_98", "罪恶角的第二单公用电话暗杀委托 [☏] 已解锁。")
		"waste_the_wife":
			_queue_mob_phone_call("mob_95", "小哈瓦那的第三单公用电话暗杀委托 [☏] 已解锁。")
		"autocide":
			_queue_mob_phone_call("mob_96", "国际机场航站楼的第四单公用电话暗杀委托 [☏] 已解锁。")
		"check_out_at_the_check_in":
			_queue_mob_phone_call("mob_24", "小海地最终公用电话暗杀委托 [☏] 已解锁。")
		"jury_fury":
			_queue_mob_phone_call("mob_70", "二号码头科尔特斯游艇任务线 [C] 已在雷达上解锁。")
		"riot":
			_queue_mob_phone_call("mob_09", "埃弗里·卡林顿的地产开发任务线 [A] 已在罪恶角解锁。")
		"treacherous_swine":
			_queue_mob_phone_call("mob_25", "科尔特斯上校有后续委托，前往二号码头 [C] 查看。")
		"guardian_angels":
			_queue_mob_phone_call("mob_62", "海星岛迪亚兹豪宅任务线 [D] 已在雷达上解锁。")
		"sir_yes_sir":
			_queue_mob_phone_call("mob_41", "兰斯·万斯来电跟进海星岛动向。")
		"phnom_penh_86":
			_queue_mob_phone_call("mob_42", "科尔特斯游艇新任务 [C] 与迪亚兹豪宅任务 [D] 均已解锁。")
		"the_fastest_boat":
			_queue_mob_phone_call("mob_30", "小哈瓦那罗宾那咖啡馆古巴帮任务线 [U] 已解锁。")
		"supply_and_demand":
			_queue_mob_phone_call("mob_68", "马里布俱乐部紧急营救任务 [K] 已在雷达上解锁。")
		"rub_out":
			_queue_mob_phone_call("mob_08", "海星岛维尔切蒂庄园任务线 [V] 已开启。")
			_queue_mob_phone_call("mob_43", "", 7.5)
		"shakedown":
			GameState.complete_property_asset("vercetti_estate")
			_queue_mob_phone_call("mob_11", "维尔切蒂庄园已开始产出每日资产分红，全城商业地产现已开放购置。")
			_queue_mob_phone_call("mob_18", "市中心摇滚乐队任务线 [LF] 已解锁。", 7.0)
		"bar_brawl":
			_queue_mob_phone_call("mob_72", "庄园后续任务【警界之地】已在海星岛 [V] 解锁。")
		"cop_land":
			_queue_mob_phone_call("mob_16", "购置商业资产即可开启各产业专属主线并解锁每日现金分红。")
		"trojan_voodoo":
			_queue_mob_phone_call("mob_06", "小海地波莱特阿姨任务线 [H] 已在雷达上解锁。")
		"dirty_lickin_s":
			_queue_mob_phone_call("mob_66", "古巴帮与海地帮街区火并愈演愈烈。")
		"love_juice":
			_queue_mob_phone_call("mob_05", "市中心飞车党酒吧任务线 [B] 已在雷达上解锁。")
		"publicity_tour":
			_queue_mob_phone_call("mob_14", "爱拳乐队巡演大获成功！")
		"hog_tied":
			_queue_mob_phone_call("mob_04", "大米奇飞车党委托已全部完成。")
		"the_job":
			GameState.complete_property_asset("malibu_club")
			_queue_mob_phone_call("mob_33", "小海地军火商菲尔·卡西迪任务线 [P] 已在雷达上解锁。")
		"gun_runner":
			_queue_mob_phone_call("mob_34", "菲尔的后院私酒坊急需支援 [P]。")
		"boomshine_saigon":
			_queue_mob_phone_call("mob_36", "菲尔军火库现已长期供应重型军火。")
		"hit_the_courier":
			GameState.complete_property_asset("print_works")
			_queue_mob_phone_call("mob_02", "小海地印钞厂反击任务【截杀收账人】已在雷达上解锁。")
		"cabmaggedon":
			GameState.complete_property_asset("kaufman_cabs")
		"checkpoint_charlie":
			GameState.complete_property_asset("boatyard")
		"g_spotlight":
			GameState.complete_property_asset("interglobal_films")
			_queue_mob_phone_call("mob_73", "明虾岛电影制片厂现已开始产出每日高额票房分红。")
		"cap_the_collector":
			_queue_mob_phone_call("mob_47", "家族终局决战任务【枪下留人】已在维尔切蒂庄园 [V] 解锁。")
		"keep_your_friends_close":
			_queue_mob_phone_call("mob_63", "印钞厂与全城家族产业均已稳固运转。")
			_queue_mob_phone_call("mob_17", "罪恶都市地下帝国现已尽归汤米·维尔切蒂执掌！", 6.0)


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


func record_failed_mission_for_retry_taxi() -> void:
	if active_id == "":
		return
	for m: Dictionary in MISSION_CATALOG:
		if String(m.get("id", "")) == active_id:
			var m_pos: Vector3 = m.get("pos", Vector3.ZERO) as Vector3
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
		GameState.show_help_message("门口停有考夫曼复赛专车：登上出租车（车费 $9）即可直返【%s】起点。" % _retry_mission_title, 7.0)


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
	if pl.current_vehicle == _retry_taxi:
		var dest_pos: Vector3 = _ground_pos(_retry_mission_pos + Vector3(3.2, 0.0, 3.2), 0.10)
		var dest_title: String = _retry_mission_title
		if GameState.cash >= 9:
			GameState.spend_cash(9)
		pl.exit_current_vehicle()
		_clear_retry_taxi()
		GameState.trigger_screen_fade(0.55, Color(0.0, 0.0, 0.0, 1.0))
		pl.teleport_to_world_pos(dest_pos)
		AudioManager.play_sfx("cash", -4.0, 1.08)
		GameState.show_subtitle("考夫曼复赛专车已送达【%s】（车费 $9）。" % dest_title, 4.5)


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
		GameState.show_banner("TAXI DRIVER · 出租车拉客", "按 [B] 可随时收工 · 连续接送乘客奖金递增！", Color(1.0, 0.84, 0.16))
		_start_next_taxi_fare()
	elif veh.is_police or veh.is_tank() or veh.vehicle_type in ["hunter", "police_maverick"]:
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
		_side_job_type = "icecream"
		_side_job_level = 0
		_icecream_deal_accum = 0.0
		_side_job_vehicle = veh
		_side_job_timer = 9999.0
		GameState.active_mission_id = "side_icecream"
		GameState.active_mission_title = "雪糕车街头配送 (Distribution)"
		GameState.active_mission_objective = "在街区慢速停靠吸引路人交易 (0 / 50 单)"
		AudioManager.play_sfx("phone", -4.0, 1.32)
		GameState.show_banner("DISTRIBUTION · 雪糕车配送", "停稳吸引街边顾客交易 · 连续完成 50 单解锁雪糕厂每日 $3,000 分红！", Color(1.0, 0.62, 0.86))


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
	_side_job_timer = clampf(45.0 + pl_pos.distance_to(_side_job_target_pos) * 0.14, 55.0, 150.0)
	GameState.active_mission_timer = _side_job_timer
	_set_objective("第 %d 单：前往【%s】接载乘客（减速停进光圈）" % [_side_job_level, _side_job_target_name], _side_job_target_pos, Color(1.0, 0.84, 0.16), true)


func _start_next_vigilante_wave() -> void:
	for raw_cr: Variant in _side_job_criminals:
		if raw_cr != null and is_instance_valid(raw_cr):
			(raw_cr as Node).queue_free()
	_side_job_criminals.clear()
	if _side_job_criminal_car != null and is_instance_valid(_side_job_criminal_car):
		_side_job_criminal_car.queue_free()
		_side_job_criminal_car = null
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
	var count_c: int = mini(4, 1 + _side_job_level)
	for i: int in range(count_c):
		var en: NpcActor = spawner.spawn_npc("gang", _ground_pos(best_sp + Vector3(float(i) * 2.4, 0.0, float(i % 2) * 2.0), 0.10), "vigilante_crim")
		if en != null:
			_side_job_criminals.append(en)
	_side_job_criminal_car = spawner.spawn_vehicle("sabre_muscle", _ground_pos(best_sp + Vector3(0.0, 0.0, -4.5), 0.16), 0.0, "PARKED", Color(0.95, 0.16, 0.24), "vigilante_crim")
	_side_job_timer = 115.0
	GameState.active_mission_timer = _side_job_timer
	_set_objective("义警第 %d 级：全歼在逃武装通缉犯 (0/%d)" % [_side_job_level, count_c], best_sp, Color(1.0, 0.24, 0.34), false)


func _update_vehicle_side_job(delta: float) -> void:
	_side_job_brake_hint = ""
	var pl: PlayerController = GameState.player as PlayerController
	if pl == null or not is_instance_valid(pl) or pl.is_wasted:
		stop_vehicle_side_job(false)
		return
	if _side_job_vehicle == null or not is_instance_valid(_side_job_vehicle) or _side_job_vehicle.is_destroyed:
		stop_vehicle_side_job(true)
		return
	if pl.current_vehicle != _side_job_vehicle:
		if _side_job_return_timer <= 0.0:
			_side_job_return_timer = 20.0
			GameState.show_subtitle("请在 20 秒内返回执勤车辆驾驶座！", 4.0)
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
		var dist_t: float = Vector2(pl.global_position.x - _side_job_target_pos.x, pl.global_position.z - _side_job_target_pos.z).length()
		var slow_enough: bool = absf(_side_job_vehicle.current_speed) < 6.5
		if _side_job_stage == 1:
			if dist_t < 8.5 and not slow_enough:
				_side_job_brake_hint = "踩刹车减速停稳进光圈，让乘客上车！"
			if dist_t < 7.5 and slow_enough and pl.current_vehicle == _side_job_vehicle:
				AudioManager.play_sfx("horn", -5.0, 1.1)
				var cands: Array[Dictionary] = []
				for d: Dictionary in TAXI_DESTINATIONS:
					if (d["pos"] as Vector3).distance_to(pl.global_position) > 140.0:
						cands.append(d)
				var drop: Dictionary = cands[randi() % cands.size()] if not cands.is_empty() else TAXI_DESTINATIONS[0]
				_side_job_stage = 2
				_side_job_target_pos = _ground_pos(drop["pos"], 0.04)
				_side_job_target_name = String(drop["name"])
				_side_job_timer = clampf(52.0 + pl.global_position.distance_to(_side_job_target_pos) * 0.14, 60.0, 160.0)
				_set_objective("乘客已上车！速送至【%s】" % _side_job_target_name, _side_job_target_pos, Color(0.24, 0.98, 0.56), true)
				GameState.show_subtitle("乘客：师傅麻烦快点去 %s，到了重重有赏！" % _side_job_target_name, 5.0)
		elif _side_job_stage == 2:
			if dist_t < 9.5 and not slow_enough:
				_side_job_brake_hint = "已到目的地！请减速停稳让乘客下车结账！"
			if dist_t < 8.5 and slow_enough and pl.current_vehicle == _side_job_vehicle:
				var fare: int = 160 + _side_job_level * 65 + int(_side_job_timer * 2.0)
				GameState.add_cash(fare, "考夫曼出租车第 %d 单车费" % _side_job_level)
				AudioManager.play_sfx("cash", -3.5, 1.1)
				GameState.taxi_fares_completed += 1
				GameState.taxi_cash_earned += fare
				if GameState.taxi_fares_completed >= 100 and not GameState.taxi_boost_unlocked:
					GameState.taxi_boost_unlocked = true
					GameState.show_banner("100 TAXI FARES!", "累计送达 100 位乘客 · 所有出租车永久解锁【液压弹跳氮气增压】！", Color(1.0, 0.88, 0.22))
				else:
					GameState.show_banner("FARE DELIVERED!", "第 %d 单送达【%s】· 累计 %d/100 单 · +$%d" % [_side_job_level, _side_job_target_name, GameState.taxi_fares_completed, fare], Color(1.0, 0.84, 0.18))
				if not GameState.side_jobs_completed.has("taxi"):
					GameState.side_jobs_completed.append("taxi")
				_side_job_level += 1
				_start_next_taxi_fare()
	elif _side_job_type == "vigilante":
		var alive_cnt: int = 0
		var focus_pos: Vector3 = pl.global_position
		for raw_cr: Variant in _side_job_criminals:
			if raw_cr == null or not is_instance_valid(raw_cr):
				continue
			var cr: NpcActor = raw_cr as NpcActor
			if cr != null and not cr.is_dead:
				alive_cnt += 1
				focus_pos = cr.global_position
		var total_c: int = maxi(1, _side_job_criminals.size())
		GameState.active_mission_objective = "义警第 %d 级：消灭在逃武装通缉犯 (%d/%d)" % [_side_job_level, total_c - alive_cnt, total_c]
		if alive_cnt > 0:
			GameState.set_gps_target(focus_pos, "在逃罪犯 (第%d级)" % _side_job_level, Color(1.0, 0.24, 0.34))
		else:
			var bounty: int = 250 * _side_job_level
			GameState.highest_vigilante_level = maxi(GameState.highest_vigilante_level, _side_job_level)
			GameState.add_cash(bounty, "VCPD 义警第 %d 级悬赏" % _side_job_level)
			AudioManager.play_sfx("mission_pass", -3.5, 1.08)
			if _side_job_level >= 12 and not GameState.max_armor_bonus_unlocked:
				GameState.max_armor_bonus_unlocked = true
				if not GameState.side_jobs_completed.has("vigilante_12"):
					GameState.side_jobs_completed.append("vigilante_12")
				GameState.add_cash(15000, "义警第 12 级满级奖金")
				pl.sync_completion_perks()
				pl.armor = pl.max_armor
				GameState.show_banner("VIGILANTE COMPLETE!", "义警第 12 级达成 · 永久解锁【防弹护甲上限 150】+$15,000！", Color(0.28, 0.86, 1.0))
			else:
				GameState.show_banner("CRIMINALS ELIMINATED!", "VCPD 义警第 %d 级完成 · 悬赏 +$%d" % [_side_job_level, bounty], Color(0.28, 0.78, 1.0))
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
					pat.visible = false
					pat.collision_layer = 0
					pat.collision_mask = 0
					pat.set_physics_process(false)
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
			var fire_pay: int = 50 * (_side_job_level + 1) * (_side_job_level + 1)
			GameState.add_cash(fire_pay, "消防灭火第 %d 级奖金" % _side_job_level)
			AudioManager.play_sfx("mission_pass", -3.5, 1.12)
			if _side_job_level >= 12 and not GameState.fireproof_player:
				GameState.fireproof_player = true
				if not GameState.side_jobs_completed.has("firefighter_12"):
					GameState.side_jobs_completed.append("firefighter_12")
				GameState.add_cash(45000, "消防第 12 级满级奖金")
				GameState.show_banner("FIREFIGHTER COMPLETE!", "消防第 12 级达成 · 汤米永久获得【烈焰免疫防火体质】+$45,000！", Color(1.0, 0.62, 0.18))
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
						break
		_refresh_pizza_blips_and_objective(pl, nearest_shop)
		if _pizza_waiting_customers.is_empty():
			var pz_pay: int = 100 * _side_job_level
			GameState.add_cash(pz_pay, "披萨外卖第 %d 级完成奖" % _side_job_level)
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
				GameState.show_banner("PIZZA ROUND %d DELIVERED!" % _side_job_level, "第 %d 轮顾客全部送达 · 奖金 +$%d" % [_side_job_level, pz_pay], Color(1.0, 0.78, 0.24))
			if not GameState.side_jobs_completed.has("pizza"):
				GameState.side_jobs_completed.append("pizza")
			_side_job_level += 1
			_start_next_pizza_delivery()
	elif _side_job_type == "icecream":
		_side_job_timer = 9999.0
		GameState.active_mission_timer = -1.0
		if absf(_side_job_vehicle.current_speed) < 2.2:
			_icecream_deal_accum += delta
			if _icecream_deal_accum >= 2.2:
				_icecream_deal_accum = 0.0
				_side_job_level += 1
				GameState.add_cash(20, "雪糕车配送第 %d 单" % _side_job_level)
				AudioManager.play_sfx("cash", -5.0, 1.16)
				GameState.active_mission_objective = "雪糕车街头交易进度：%d / 50 单" % _side_job_level
				if (_side_job_level % 5) == 0:
					GameState.ensure_min_wanted_stars(mini(3, 1 + _side_job_level / 18), 45.0, "可疑雪糕车街头交易", pl.global_position, false)
				if _side_job_level == 50:
					if not GameState.side_jobs_completed.has("icecream"):
						GameState.side_jobs_completed.append("icecream")
					if GameState.is_property_owned("cherry_popper"):
						GameState.complete_property_asset("cherry_popper")
		else:
			_side_job_brake_hint = "在人行道旁慢速停稳即可吸引顾客上前购买。"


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
	var sm := SphereMesh.new()
	sm.radius = 0.36
	sm.height = 0.92
	mi.mesh = sm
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
	var bm := BoxMesh.new()
	bm.size = Vector3(0.42, 0.08, 0.42)
	box.mesh = bm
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


const EXTENDED_MISSION_CONFIGS: Dictionary = {
	"four_iron": {
		"mode": "combat", "faction": "forelli", "hp": 150.0, "timer": 0.0, "weapon": "golf_club",
		"pos": Vector3(95.0, 5.2, -262.0), "count": 4,
		"line": "埃弗里：去绿叶乡村俱乐部换上球场行头，用高尔夫球杆教那个顽固的地产商做人！",
		"obj": "前往绿叶高尔夫球场铲除地产商及其贴身保镖"
	},
	"demolition_man": {
		"mode": "checkpoints", "veh": "rcgoblin", "timer": 240.0,
		"veh_pos": Vector3(236.5, 4.8, -206.0),
		"pts": [Vector3(176.0, 5.2, -218.0), Vector3(178.0, 11.4, -226.0), Vector3(172.0, 17.6, -214.0), Vector3(180.0, 23.8, -222.0)],
		"line": "埃弗里：操控 RC Goblin 遥控直升机把隔壁工地那栋违建大楼逐层炸塌！",
		"obj": "操控遥控直升机依次在建高楼 4 处承重柱安放定时炸药"
	},
	"no_escape": {
		"mode": "combat_return", "faction": "forelli", "hp": 150.0, "timer": 0.0, "wanted": 4,
		"pos": Vector3(394.0, 4.7, 476.0), "count": 4, "ret": Vector3(-833.0, 5.0, 348.0),
		"line": "肯：保险箱开锁专家卡姆·琼斯正关在华盛顿警局看守所里，去把他捞出来！",
		"obj": "突入华盛顿海滩警署救出卡姆·琼斯并撤往小海地藏身屋"
	},
	"the_shootist": {
		"mode": "combat", "faction": "forelli", "hp": 95.0, "timer": 120.0, "weapon": "pistol",
		"pos": Vector3(-675.5, 5.0, -1212.0), "count": 8,
		"line": "菲尔·卡西迪：想拉我入伙抢银行？先在武装国度靶场让我见识一下你的准头！",
		"obj": "在市中心武装国度靶场限时击破全部移动标靶"
	},
	"the_driver": {
		"mode": "checkpoints", "veh": "sentinel", "timer": 165.0, "wanted": 2,
		"veh_pos": Vector3(482.0, 4.4, 72.0),
		"pts": [Vector3(410.0, 4.6, 360.0), Vector3(235.0, 4.6, 780.0), Vector3(88.0, 4.4, 985.0), Vector3(165.0, 4.5, 420.0), Vector3(468.0, 4.4, 65.0)],
		"line": "希拉里·金：我只替开得比我还快的老大卖命！有本事在东岛环线跑赢我的涡轮军刀！",
		"obj": "顶着警车追堵跑完东岛街头环线击败希拉里·金"
	},
	"naval_engagement": {
		"mode": "combat_return", "faction": "haitian", "hp": 175.0, "timer": 0.0, "wanted": 3, "veh": "speeder",
		"veh_pos": Vector3(-612.0, -0.22, 1485.0),
		"pos": Vector3(-378.5, 2.2, 652.0), "count": 6, "ret": Vector3(-1168.5, 4.9, 616.2),
		"line": "乌贝托：里科会开快艇载你杀去海星岛码头，把那批货和海地帮杂碎一块儿办了！",
		"obj": "突袭海星岛码头交易现场歼灭敌帮并携货返回咖啡屋"
	},
	"bombs_away": {
		"mode": "checkpoints", "veh": "rcbaron", "timer": 180.0,
		"veh_pos": Vector3(-768.0, 5.5, -142.0),
		"pts": [Vector3(-485.0, 14.0, 420.0), Vector3(-455.0, 12.0, 465.0), Vector3(-425.0, 12.0, 495.0)],
		"line": "普莱特阿姨：古巴小子把快艇停在海星岛岸边，开遥控轰炸机把他们的船全炸沉！",
		"obj": "操控 RC Baron 遥控飞机飞抵海星岛泊位投弹摧毁古巴快艇队"
	},
	"psycho_killer": {
		"mode": "combat", "faction": "forelli", "hp": 220.0, "timer": 180.0, "veh": "love_fist",
		"veh_pos": Vector3(-860.0, 5.0, -1155.0),
		"pos": Vector3(-712.0, 5.0, -1042.0), "count": 2,
		"line": "杰兹：有个疯子扬言要在签售会上干掉爱拳乐队！开我们的礼车去把他引出来宰了！",
		"obj": "驾驶乐队礼车赶赴唱片行签售现场追歼疯狂连环杀手"
	},
	"messing_with_the_man": {
		"mode": "combat", "faction": "sharks", "hp": 140.0, "timer": 120.0, "wanted": 2,
		"pos": Vector3(-625.0, 5.0, -760.0), "count": 6,
		"line": "米奇·贝克：整座城市都快忘了谁才是街霸！给你两分钟去把市中心闹个天翻地覆！",
		"obj": "限时 2 分钟横扫市中心街头武装打满混乱槽"
	},
	"check_out_at_the_check_in": {
		"mode": "combat_return", "faction": "forelli", "hp": 175.0, "timer": 0.0, "wanted": 3, "weapon": "sniper",
		"pos": Vector3(-1418.0, 8.2, 845.0), "count": 3, "ret": Vector3(-675.5, 5.0, -1206.0),
		"line": "神秘雇主：狙击枪藏在航站楼植物后面，等女人在大厅问完路，把目标连保镖一并干掉并把手提箱送到市中心枪店。",
		"obj": "在航站楼狙杀目标夺取手提箱并突破追捕送达市中心武装国度"
	},
	"friendly_rivalry": {
		"mode": "combat", "faction": "sharks", "hp": 165.0, "timer": 210.0, "veh": "kaufman_cab",
		"veh_pos": Vector3(-1002.0, 5.1, -192.0),
		"pos": Vector3(-925.0, 5.1, 165.0), "count": 3,
		"line": "多丽丝：对手车队一次派了三辆车抢我们的客源！去把那三辆黑心出租车全给我废了！",
		"obj": "在西岛街区拦截并彻底摧毁 3 股恶意抢客的对手车组"
	},
	"dildo_dodo": {
		"mode": "checkpoints", "veh": "skimmer", "timer": 240.0,
		"veh_pos": Vector3(-48.0, -0.18, -942.0),
		"pts": [Vector3(-420.0, 36.0, -880.0), Vector3(-760.0, 42.0, -980.0), Vector3(-880.0, 38.0, -180.0), Vector3(-860.0, 36.0, 420.0), Vector3(220.0, 36.0, 620.0), Vector3(380.0, 38.0, -320.0)],
		"line": "史蒂夫·斯科特：后码头停着水上飞机，在油箱见底前把新片宣传单撒遍全城上空！",
		"obj": "驾驶水上飞机穿过全城高空宣传单投放点"
	},
	"two_bit_hit": {
		"mode": "combat", "faction": "haitian", "hp": 170.0, "timer": 0.0,
		"pos": Vector3(-962.0, 5.2, -168.0), "count": 5,
		"line": "埃弗里：混进小海地的帮派葬礼把海地帮老大干掉，让古巴帮和海地帮狗咬狗！",
		"obj": "突袭小海地葬礼车队，击毙海地帮首领与护卫"
	},
	"stunt_boat_challenge": {
		"mode": "checkpoints", "veh": "speeder", "timer": 180.0,
		"veh_pos": Vector3(168.0, -0.22, -296.0),
		"pts": [Vector3(65.0, 0.2, -420.0), Vector3(-110.0, 0.2, -520.0), Vector3(-245.0, 0.2, -210.0), Vector3(-165.0, 0.2, 185.0), Vector3(45.0, 0.2, 340.0)],
		"line": "乌贝托：想替古巴人办事？先开快艇冲过内海湾全部浪头让我看看你的种！",
		"obj": "驾驶古巴帮高速快艇限时冲过内海航道检查点"
	},
	"cannon_fodder": {
		"mode": "combat_return", "faction": "haitian", "hp": 165.0, "timer": 0.0,
		"pos": Vector3(-1118.0, 5.1, 72.0), "count": 6, "ret": Vector3(-1166.0, 4.9, 614.0),
		"line": "乌贝托：跟古巴弟兄们杀进小海地大院，把海地帮那车白粉给我抢回来！",
		"obj": "强攻小海地仓库肃清海地帮枪手"
	},
	"trojan_voodoo": {
		"mode": "combat_return", "faction": "haitian", "hp": 185.0, "timer": 210.0,
		"pos": Vector3(-1135.0, 5.2, 65.0), "count": 7, "ret": Vector3(-1065.0, 5.1, 145.0),
		"line": "乌贝托：今天就是决战！杀进海地帮制毒总厂安放炸药，把整座厂房炸上天！",
		"obj": "攻入海地帮制毒总厂肃清守卫并引爆炸药"
	},
	"juju_scramble": {
		"mode": "checkpoints", "veh": "", "timer": 165.0, "wanted": 2,
		"pts": [Vector3(-925.0, 5.2, -62.0), Vector3(-864.0, 5.2, -148.0), Vector3(-988.0, 5.2, -195.0), Vector3(-962.8, 5.1, -104.2)],
		"line": "普莱特阿姨：条子收到风声来搜街了，快替老太太把三包草药粉收回来！",
		"obj": "顶着警方搜捕依次取回小海地巫毒药粉箱并撤回木屋"
	},
	"dirty_lickin_s": {
		"mode": "combat", "faction": "cuban", "hp": 145.0, "timer": 0.0, "weapon": "sniper",
		"pos": Vector3(-932.0, 5.1, -48.0), "count": 6,
		"line": "普莱特阿姨：拿好这把狙击步枪，别让街对面那群古巴小伙赢了这场架。",
		"obj": "使用狙击步枪远程肃清巷战中的古巴帮援军"
	},
	"love_juice": {
		"mode": "combat_return", "faction": "sharks", "hp": 150.0, "timer": 180.0,
		"pos": Vector3(-745.0, 5.0, -1020.0), "count": 3, "ret": Vector3(-866.5, 5.0, -1161.2),
		"line": "杰兹：汤米老兄！快帮乐队弄到今晚演出的特调原料，再顺路把梅赛德斯接过来！",
		"obj": "追截黑吃黑的毒贩夺回原料箱并返回摇滚录音棚"
	},
	"alloy_wheels_of_steel": {
		"mode": "checkpoints", "veh": "angel", "timer": 150.0,
		"veh_pos": Vector3(-590.0, 5.0, -642.0),
		"pts": [Vector3(-585.0, 5.0, -890.0), Vector3(-760.0, 5.0, -1140.0), Vector3(-895.0, 5.0, -910.0), Vector3(-740.0, 5.0, -650.0), Vector3(-595.0, 5.0, -645.0)],
		"line": "米奇·贝克：想让飞车党替演唱会看场子？先跨上重机跑赢我们兄弟再说！",
		"obj": "驾驶重型机车限时冲过市中心环线全部赛段检查点"
	},
	"hog_tied": {
		"mode": "combat_return", "faction": "sharks", "hp": 175.0, "timer": 0.0,
		"pos": Vector3(-518.0, 5.2, -812.0), "count": 6, "ret": Vector3(-597.2, 5.0, -646.5),
		"line": "米奇·贝克：街头鲨鱼帮那帮杂碎偷走了我的爱车！帮我夺回来，演出安保包在我身上！",
		"obj": "杀入鲨鱼帮据点夺回米奇的专属机车并送回酒吧"
	},
	"publicity_tour": {
		"mode": "checkpoints", "veh": "love_fist", "timer": 170.0,
		"veh_pos": Vector3(-860.0, 5.0, -1155.0),
		"pts": [Vector3(-862.0, 5.2, -620.0), Vector3(-875.0, 5.2, 120.0), Vector3(-888.0, 5.2, 680.0), Vector3(-865.0, 5.0, -1120.0)],
		"line": "杰兹：车上有炸弹！一减速就会爆炸！踩死油门往南大道狂飙直到我们剪断引线！",
		"obj": "驾驶摇滚乐队豪华礼车高速狂飙完成拆弹并护送抵达会场"
	},
	"gun_runner": {
		"mode": "combat", "faction": "sharks", "hp": 180.0, "timer": 0.0,
		"pos": Vector3(-1035.0, 5.2, -52.0), "count": 6,
		"line": "菲尔·卡西迪：墨西哥军火贩子的车队正经过西岛干道，把他们的货车和重火器全截下来！",
		"obj": "拦截走私军火商车队并歼灭全部武装押运员"
	},
	"boomshine_saigon": {
		"mode": "checkpoints", "veh": "patriot", "timer": 135.0,
		"veh_pos": Vector3(-1096.0, 5.2, -328.0),
		"pts": [Vector3(-871.0, 4.6, -1155.5), Vector3(-956.0, 5.1, -412.0)],
		"line": "菲尔·卡西迪：呃啊……我的胳膊！别去大医院，送我去小海地老军医的私人诊所！",
		"obj": "限时驾车将重伤失血的菲尔护送至医院与老军医诊所"
	},
	"road_kill": {
		"mode": "combat", "faction": "forelli", "hp": 135.0, "timer": 150.0,
		"pos": Vector3(112.0, 4.5, 985.0), "count": 1,
		"line": "神秘雇主：目标是一名叫卡尔的披萨外送员，在他送完这一趟货前让他永远闭嘴。",
		"obj": "在华盛顿街区截杀目标外卖员卡尔"
	},
	"autocide": {
		"mode": "combat", "faction": "forelli", "hp": 175.0, "timer": 300.0, "weapon": "sniper",
		"pos": Vector3(186.0, 4.6, 512.0), "count": 5,
		"line": "神秘雇主：一支欧洲职业劫匪团伙刚潜入华盛顿海滩，限时五分钟把名单上的人逐一抹除。",
		"obj": "限时 5 分钟猎杀潜伏在东岛的欧洲劫匪团伙全员"
	},
	"loose_ends": {
		"mode": "combat_return", "faction": "forelli", "hp": 210.0, "timer": 0.0, "weapon": "carbine",
		"pos": Vector3(-892.0, 5.2, 565.0), "count": 7, "ret": Vector3(-1412.0, 8.5, 835.0),
		"line": "神秘雇主：雪糕厂天台正在进行一笔危险交易，杀进去夺走货箱并送往机场停机坪。",
		"obj": "攻克雪糕厂重兵防线夺取手提箱并撤往机场停机坪"
	},
	"v_i_p": {
		"mode": "combat_return", "faction": "sharks", "hp": 140.0, "timer": 180.0, "veh": "kaufman_cab",
		"veh_pos": Vector3(-1002.0, 5.1, -192.0),
		"pos": Vector3(-542.0, 8.5, 534.0), "count": 2, "ret": Vector3(-1512.0, 6.2, 782.0),
		"line": "多丽丝：去海星岛接一位贵宾去机场！要是死对头公司的车敢抢客，直接撞烂它！",
		"obj": "前往海星岛击败抢客对手并将贵宾安全送达国际机场"
	},
	"cabmaggedon": {
		"mode": "combat", "faction": "sharks", "hp": 220.0, "timer": 0.0, "veh": "kaufman_cab",
		"veh_pos": Vector3(-1002.0, 5.1, -192.0),
		"pos": Vector3(-738.0, 5.2, 1285.0), "count": 6,
		"line": "多丽丝：大单子在罪恶港仓库区……小心！那是对手出租车公司设下的鸿门宴！",
		"obj": "在罪恶港迎战并全歼对手出租车公司的围攻车队"
	},
	"checkpoint_charlie": {
		"mode": "checkpoints", "veh": "squalo", "timer": 165.0,
		"veh_pos": Vector3(-632.0, -0.22, 1506.0),
		"pts": [Vector3(-420.0, 0.2, 1420.0), Vector3(-215.0, 0.2, 1180.0), Vector3(-125.0, 0.2, 760.0), Vector3(-285.0, 0.2, 320.0), Vector3(-560.0, 0.2, 1120.0), Vector3(-632.0, 0.2, 1506.0)],
		"line": "船工杰斯罗：想在这片码头立威，就开这艘双引擎走私艇限时捞完海湾里所有空投货包！",
		"obj": "驾驶走私快艇限时冲过海湾全部水上货包检查点"
	},
	"recruitment_drive": {
		"mode": "combat_return", "faction": "forelli", "hp": 160.0, "timer": 0.0,
		"pos": Vector3(-695.0, 5.0, -965.0), "count": 4, "ret": Vector3(-8.4, 4.9, -958.5),
		"line": "史蒂夫·斯科特：我的新大片急需女主角！去市中心帮坎蒂摆平那个凶神恶煞的经纪人！",
		"obj": "前往市中心铲除恶霸经纪人护卫并接女主演返回电影厂"
	},
	"g_spotlight": {
		"mode": "checkpoints", "veh": "pcj_600", "timer": 195.0,
		"veh_pos": Vector3(-16.0, 4.9, -952.0),
		"pts": [Vector3(-492.0, 5.2, -918.0), Vector3(-565.0, 5.2, -1085.0), Vector3(-685.0, 5.2, -1195.0), Vector3(-795.0, 5.2, -1245.0)],
		"line": "史蒂夫·斯科特：骑上这辆高转速街车冲向市中心高楼区，把顶楼巨型探照灯打满整片夜空！",
		"obj": "驾驶街车限时冲过市中心大楼街区点亮巨型电影探照灯"
	},
	"sunshine_race_1": {
		"mode": "checkpoints", "veh": "infernus", "timer": 115.0,
		"veh_pos": Vector3(-996.0, 5.2, 832.0),
		"pts": [Vector3(-1210.0, 5.2, 920.0), Vector3(-1380.0, 5.4, 820.0), Vector3(-1185.0, 5.2, 680.0), Vector3(-996.0, 5.2, 832.0)],
		"line": "街头赛事发令员：第一站【极速航站楼】正式发车！拿下头名赢走四倍彩池！",
		"obj": "驾驶超级跑车限时冲过机场高速环线检查点"
	},
	"sunshine_race_2": {
		"mode": "checkpoints", "veh": "cheetah", "timer": 140.0,
		"veh_pos": Vector3(212.0, 4.5, 1180.0),
		"pts": [Vector3(265.0, 4.5, 760.0), Vector3(355.0, 4.5, 220.0), Vector3(445.0, 4.5, -340.0), Vector3(245.0, 4.5, 420.0), Vector3(212.0, 4.5, 1180.0)],
		"line": "街头赛事发令员：第二站【海洋大道狂飙】发车！踩死油门横扫东海岸霓虹长街！",
		"obj": "沿海洋大道与罪恶角海滨赛道限时冲线"
	},
	"sunshine_race_3": {
		"mode": "checkpoints", "veh": "banshee", "timer": 150.0,
		"veh_pos": Vector3(-996.0, 5.2, 832.0),
		"pts": [Vector3(-1120.0, 5.1, 480.0), Vector3(-1085.0, 5.1, -120.0), Vector3(-885.0, 5.1, -240.0), Vector3(-885.0, 5.1, 360.0), Vector3(-996.0, 5.2, 832.0)],
		"line": "街头赛事发令员：第三站【西岛边界冲刺】发车！征服小哈瓦那与小海地连续急弯！",
		"obj": "限时跑完西岛街巷边界环线全部检查点"
	},
	"sunshine_race_4": {
		"mode": "checkpoints", "veh": "comet", "timer": 165.0,
		"veh_pos": Vector3(-865.0, 5.0, -620.0),
		"pts": [Vector3(-865.0, 5.0, -1160.0), Vector3(-565.0, 5.0, -1120.0), Vector3(-590.0, 5.0, -640.0), Vector3(-865.0, 5.0, -620.0)],
		"line": "街头赛事发令员：第四站【金融城巡航】发车！在摩天大楼长街拉爆最高转速！",
		"obj": "限时冲过市中心金融大道全部赛段检查点"
	},
	"sunshine_race_5": {
		"mode": "checkpoints", "veh": "stinger", "timer": 185.0,
		"veh_pos": Vector3(465.0, 4.5, 45.0),
		"pts": [Vector3(485.0, 4.8, -680.0), Vector3(365.0, 4.8, -1080.0), Vector3(165.0, 4.6, -420.0), Vector3(185.0, 4.5, 520.0), Vector3(465.0, 4.5, 45.0)],
		"line": "街头赛事发令员：第五站【东岛环游赛】发车！跑赢全程赢取 $20,000 巨额奖金！",
		"obj": "限时跑完东岛全境高速环线检查点"
	},
	"sunshine_street_race": {
		"mode": "checkpoints", "veh": "hotring_racer", "timer": 240.0,
		"veh_pos": Vector3(-996.0, 5.2, 832.0),
		"pts": [Vector3(-885.0, 5.2, 220.0), Vector3(-865.0, 5.2, -620.0), Vector3(-310.0, 5.2, -960.0), Vector3(385.0, 5.2, -620.0), Vector3(245.0, 4.8, 720.0), Vector3(-385.0, 8.2, 545.0), Vector3(-996.0, 5.2, 832.0)],
		"line": "地下赛事主办人：全城最疯的环岛耐力总决赛发车！冲过全部检查点拿走 $40,000 总冠军头奖！",
		"obj": "驾驶总决赛赛车限时跑完双岛高速环线全部赛段检查点"
	},
	"chopper_checkpoint_ocean": {
		"mode": "checkpoints", "veh": "sparrow", "timer": 195.0,
		"veh_pos": Vector3(92.0, 15.2, 1112.0),
		"pts": [Vector3(215.0, 34.0, 1280.0), Vector3(310.0, 38.0, 860.0), Vector3(380.0, 42.0, 320.0), Vector3(185.0, 36.0, 520.0), Vector3(92.0, 22.0, 1112.0)],
		"line": "飞行教官：拉起总距杆！沿海洋海滩高空光环航线完成低空特技巡航！",
		"obj": "驾驶麻雀直升机限时穿过海洋海滩高空检查点"
	},
	"chopper_checkpoint_vp": {
		"mode": "checkpoints", "veh": "sparrow", "timer": 195.0,
		"veh_pos": Vector3(424.0, 5.6, -498.0),
		"pts": [Vector3(495.0, 34.0, -780.0), Vector3(395.0, 38.0, -1120.0), Vector3(215.0, 34.0, -760.0), Vector3(315.0, 32.0, -260.0), Vector3(424.0, 18.0, -498.0)],
		"line": "飞行教官：沿罪恶角与北角海岸高空航线精准穿过全部检查点！",
		"obj": "驾驶麻雀直升机限时穿过罪恶角高空检查点"
	},
	"chopper_checkpoint_lh": {
		"mode": "checkpoints", "veh": "sparrow", "timer": 195.0,
		"veh_pos": Vector3(-928.0, 15.0, -142.0),
		"pts": [Vector3(-1080.0, 34.0, 120.0), Vector3(-1060.0, 36.0, 520.0), Vector3(-860.0, 34.0, 380.0), Vector3(-880.0, 32.0, -320.0), Vector3(-928.0, 22.0, -142.0)],
		"line": "飞行教官：贴紧西岛屋脊高度，限时穿过小海地与小哈瓦那空中走廊！",
		"obj": "驾驶麻雀直升机限时穿过小海地空中检查点"
	},
	"chopper_checkpoint_dt": {
		"mode": "checkpoints", "veh": "sparrow", "timer": 210.0,
		"veh_pos": Vector3(-638.0, 19.0, -906.0),
		"pts": [Vector3(-585.0, 44.0, -1140.0), Vector3(-785.0, 48.0, -1210.0), Vector3(-890.0, 42.0, -880.0), Vector3(-720.0, 38.0, -660.0), Vector3(-638.0, 26.0, -906.0)],
		"line": "飞行教官：注意高楼侧风！在市中心摩天大楼峡谷间完成特技穿环！",
		"obj": "驾驶麻雀直升机限时穿过市中心摩天楼检查点"
	},
	"top_fun_rc_challenge": {
		"mode": "checkpoints", "veh": "rcbandit", "timer": 150.0,
		"veh_pos": Vector3(564.0, 4.2, -158.0),
		"pts": [Vector3(585.0, 4.0, -320.0), Vector3(602.0, 4.0, -540.0), Vector3(545.0, 4.2, -460.0), Vector3(564.0, 4.2, -158.0)],
		"line": "Top Fun 遥控频道：RC Bandit 沙滩越野赛正式发车，全速冲过全部沙丘弯道！",
		"obj": "操控 RC Bandit 遥控赛车限时冲过北角沙滩赛道检查点"
	},
	"top_fun_rc_baron": {
		"mode": "checkpoints", "veh": "rcbaron", "timer": 180.0,
		"veh_pos": Vector3(518.0, 22.0, -1104.0),
		"pts": [Vector3(495.0, 32.0, -760.0), Vector3(465.0, 30.0, -320.0), Vector3(385.0, 28.0, 180.0), Vector3(245.0, 26.0, 680.0)],
		"line": "Top Fun 遥控频道：RC Baron 双翼遥控飞机起飞，沿东海岸空中走廊冲向终点！",
		"obj": "操控 RC Baron 遥控飞机限时冲过东岛空中航线检查点"
	},
	"top_fun_rc_raider": {
		"mode": "checkpoints", "veh": "rcraider", "timer": 210.0,
		"veh_pos": Vector3(-1308.0, 5.8, 1084.0),
		"pts": [Vector3(-1385.0, 12.0, 1180.0), Vector3(-1490.0, 14.0, 980.0), Vector3(-1360.0, 12.0, 820.0), Vector3(-1245.0, 12.0, 960.0)],
		"line": "Top Fun 遥控频道：RC Raider 遥控直升机升空，精准掠过国际机场货场全部检查点！",
		"obj": "操控 RC Raider 遥控直升机限时穿过机场停机坪检查点"
	},
	"pcj_playground": {
		"mode": "checkpoints", "veh": "pcj_600", "timer": 135.0,
		"veh_pos": Vector3(268.0, 4.5, 488.0),
		"pts": [Vector3(248.0, 4.6, 620.0), Vector3(218.0, 4.6, 780.0), Vector3(185.0, 4.6, 960.0), Vector3(145.0, 4.6, 1140.0)],
		"line": "越野计时赛：跨上 PCJ-600 飞跃华盛顿后巷全部检查点，用速度刷新纪录！",
		"obj": "骑乘 PCJ-600 限时冲过华盛顿街巷特技检查点"
	},
	"cone_crazy": {
		"mode": "checkpoints", "veh": "stallion", "timer": 120.0,
		"veh_pos": Vector3(156.0, 19.3, 1192.0),
		"pts": [Vector3(172.0, 19.3, 1212.0), Vector3(138.0, 19.3, 1216.0), Vector3(140.0, 19.3, 1176.0), Vector3(174.0, 19.3, 1174.0)],
		"line": "天台穿桩挑战：在不坠落天台的前提下精准吃满顶层全部桩桶检查点！",
		"obj": "驾驶敞篷跑车限时通过多层车库天台全部穿桩点"
	},
	"trial_by_dirt": {
		"mode": "checkpoints", "veh": "sanchez", "timer": 140.0,
		"veh_pos": Vector3(-924.0, 5.5, -518.0),
		"pts": [Vector3(-965.0, 5.8, -555.0), Vector3(-992.0, 6.0, -512.0), Vector3(-952.0, 5.6, -478.0), Vector3(-916.0, 5.5, -512.0)],
		"line": "泥地摩托计时赛：拧满桑切斯油门，征服小海地泥泞土坡赛道！",
		"obj": "骑乘桑切斯越野摩托限时跑完泥地坡道检查点"
	},
	"test_track": {
		"mode": "checkpoints", "veh": "landstalker", "timer": 150.0,
		"veh_pos": Vector3(-938.0, 5.5, -532.0),
		"pts": [Vector3(-916.0, 5.5, -512.0), Vector3(-952.0, 5.6, -478.0), Vector3(-992.0, 6.0, -512.0), Vector3(-965.0, 5.8, -555.0)],
		"line": "四驱越野测试赛：挂上四驱挡位翻越小海地北侧全部陡坡检查点！",
		"obj": "驾驶四驱越野车限时征服泥地测试环线检查点"
	},
	"rifle_range_challenge": {
		"mode": "combat", "faction": "forelli", "hp": 80.0, "timer": 90.0, "weapon": "carbine",
		"pos": Vector3(-675.5, 5.0, -1214.0), "count": 9,
		"line": "武装国度靶场教官：预备——开火！限时清空全部高分标靶即可解锁极速换弹绝技！",
		"obj": "在武装国度靶场限时击破全部 45 分标靶组"
	},
}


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


func _start_extended_mission(mid: String, chosen: Dictionary, spawner: WorldSpawner, col: Color) -> void:
	if BespokeMissionDirectorScript.handles_mission(mid):
		_ensure_bespoke_director().call("start_bespoke", mid, chosen, spawner, col)
		return
	if not EXTENDED_MISSION_CONFIGS.has(mid):
		_complete_mission(int(chosen.get("reward", 1000)))
		return
	var cfg: Dictionary = EXTENDED_MISSION_CONFIGS[mid] as Dictionary
	var t_lim: float = float(cfg.get("timer", 0.0))
	mission_timer = t_lim if t_lim > 0.0 else -1.0
	var w_give: String = String(cfg.get("weapon", ""))
	if w_give != "" and GameState.player != null and GameState.player.has_method("give_weapon"):
		GameState.player.call("give_weapon", w_give, true)
	var min_w: int = int(cfg.get("wanted", 0))
	if min_w > 0 and GameState.player != null:
		GameState.ensure_min_wanted_stars(min_w, 85.0, "警方布控拦截", GameState.player.global_position, true)
	var veh_t: String = String(cfg.get("veh", ""))
	if veh_t != "" and spawner != null:
		if VehicleCatalog.LEGACY_ALIASES.has(veh_t):
			veh_t = String(VehicleCatalog.LEGACY_ALIASES[veh_t])
		if not VehicleCatalog.VEHICLES.has(veh_t):
			veh_t = "sentinel"
		var vp: Vector3 = cfg.get("veh_pos", chosen.get("start_pos", Vector3.ZERO)) as Vector3
		var v_spawn_p: Vector3 = vp if vp.y < 0.2 or vp.y > 12.0 else _ground_pos(vp, 0.18)
		_target_vehicle = spawner.spawn_vehicle(veh_t, v_spawn_p, 0.0, "PARKED", col, "ext_veh_" + mid)
		if _target_vehicle != null:
			_mission_entities.append(_target_vehicle)

	var mode: String = String(cfg.get("mode", "combat"))
	if mode == "checkpoints":
		_mission_checkpoints.clear()
		for raw_pt: Variant in (cfg.get("pts", []) as Array):
			_mission_checkpoints.append(raw_pt as Vector3)
		var first_pt: Vector3 = _mission_checkpoints[0] if not _mission_checkpoints.is_empty() else (chosen["start_pos"] as Vector3)
		_set_objective("%s (0/%d)" % [String(cfg.get("obj", "")), _mission_checkpoints.size()], first_pt, col, true)
	else:
		var cpos: Vector3 = cfg.get("pos", Vector3.ZERO) as Vector3
		var cnt: int = maxi(1, int(cfg.get("count", 4)))
		var offs: Array[Vector3] = []
		for i_e: int in range(cnt):
			var ang: float = TAU * float(i_e) / float(cnt)
			offs.append(Vector3(cos(ang) * 5.8, 0.0, sin(ang) * 5.8))
		if spawner != null:
			_spawn_enemies_ring(spawner, cpos, offs, String(cfg.get("faction", "forelli")), "ext_foe_" + mid, float(cfg.get("hp", 160.0)))
		_set_objective("%s (0/%d)" % [String(cfg.get("obj", "")), cnt], cpos, col, false)
	GameState.show_subtitle(String(cfg.get("line", "")), 6.0)


func _update_extended_mission(_delta: float, pl: PlayerController, _spawner: WorldSpawner) -> void:
	if BespokeMissionDirectorScript.handles_mission(active_id):
		_ensure_bespoke_director().call("update_bespoke", _delta, pl, _spawner)
		return
	if active_id.begins_with("stadium_"):
		if _mission_checkpoints.is_empty():
			if not GameState.side_jobs_completed.has(active_id):
				GameState.side_jobs_completed.append(active_id)
			if not GameState.completed_missions.has("hyman_memorial_arena"):
				GameState.completed_missions.append("hyman_memorial_arena")
			_complete_mission(5000)
			return
		var cur_st_pt: Vector3 = _mission_checkpoints[0]
		if pl.global_position.distance_to(cur_st_pt) < 13.5:
			AudioManager.play_sfx("pickup", -3.0, 1.18)
			_mission_checkpoints.remove_at(0)
			if _mission_checkpoints.is_empty():
				if not GameState.side_jobs_completed.has(active_id):
					GameState.side_jobs_completed.append(active_id)
				if not GameState.completed_missions.has("hyman_memorial_arena"):
					GameState.completed_missions.append("hyman_memorial_arena")
				_complete_mission(5000)
			else:
				_set_objective("竞技场挑战：冲向下个检查点（剩余 %d 处）" % _mission_checkpoints.size(), _mission_checkpoints[0], Color(1.0, 0.42, 0.82), true)
		return

	if not EXTENDED_MISSION_CONFIGS.has(active_id):
		return
	var cfg: Dictionary = EXTENDED_MISSION_CONFIGS[active_id] as Dictionary
	var reward: int = 2000
	for m_row: Dictionary in MISSION_CATALOG:
		if String(m_row.get("id", "")) == active_id:
			reward = int(m_row.get("reward", 2000))
			break
	var mode: String = String(cfg.get("mode", "combat"))
	if mode == "checkpoints":
		if _mission_checkpoints.is_empty():
			_complete_mission(reward)
			return
		var nxt_p: Vector3 = _mission_checkpoints[0]
		var rad_chk: float = 16.5 if nxt_p.y > 16.0 or nxt_p.y < 0.8 else 11.5
		if pl.global_position.distance_to(nxt_p) < rad_chk:
			AudioManager.play_sfx("pickup", -3.2, 1.15)
			_mission_checkpoints.remove_at(0)
			if _mission_checkpoints.is_empty():
				_complete_mission(reward)
			else:
				_set_objective("%s（剩余 %d 处检查点）" % [String(cfg.get("obj", "")), _mission_checkpoints.size()], _mission_checkpoints[0], Color(0.98, 0.76, 0.24), true)
	elif mode == "combat":
		var total_c: int = maxi(1, int(cfg.get("count", 4)))
		var alive_c: int = _count_alive_targets()
		GameState.active_mission_objective = "%s (%d/%d)" % [String(cfg.get("obj", "")), total_c - alive_c, total_c]
		if alive_c == 0:
			_complete_mission(reward)
	elif mode == "combat_return":
		if stage == 1:
			var total_cr: int = maxi(1, int(cfg.get("count", 4)))
			var alive_cr: int = _count_alive_targets()
			GameState.active_mission_objective = "%s (%d/%d)" % [String(cfg.get("obj", "")), total_cr - alive_cr, total_cr]
			if alive_cr == 0:
				stage = 2
				var ret_p: Vector3 = cfg.get("ret", Vector3.ZERO) as Vector3
				_set_objective("目标已肃清！立即撤往交付地点完成任务", ret_p, Color(0.38, 0.96, 0.56), true)
		elif stage == 2:
			var ret_p2: Vector3 = cfg.get("ret", Vector3.ZERO) as Vector3
			if Vector2(pl.global_position.x - ret_p2.x, pl.global_position.z - ret_p2.z).length() < 11.0:
				_complete_mission(reward)

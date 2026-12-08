extends Node3D
class_name MissionManager
## 罪恶都市主线剧情导演、分支解锁树、产业标记、隐藏包裹、街头暴走与特种车辆副业系统

const CutsceneDirectorScript = preload("res://scripts/missions/cutscene_director.gd")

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
		"id": "the_job",
		"letter": "M",
		"title": "大差事 (The Job)",
		"contact": "马里布俱乐部 · 贵宾策划室 [M]",
		"reward": 50000,
		"requires": ["cop_land"],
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
	}
]

const RAMPAGE_SPOTS: Array[Dictionary] = [
	{"id": 1, "pos": Vector3(282.0, 4.6, 1295.0),   "weapon": "chainsaw",     "faction": "sharks",  "quota": 5, "reward": 1000, "title": "海滩电锯狂欢 (Ocean Beach · Chainsaw)"},
	{"id": 2, "pos": Vector3(245.0, 4.6, 680.0),    "weapon": "molotov",      "faction": "forelli", "quota": 5, "reward": 1500, "title": "华盛顿火海 (Washington Beach · Molotov)"},
	{"id": 3, "pos": Vector3(425.0, 4.8, -420.0),   "weapon": "shotgun",      "faction": "sharks",  "quota": 6, "reward": 2000, "title": "罪恶角霰弹风暴 (Vice Point · SPAS-12)"},
	{"id": 4, "pos": Vector3(-985.0, 5.2, 680.0),   "weapon": "flamethrower", "faction": "haitian", "quota": 6, "reward": 2500, "title": "小哈瓦那烈焰清场 (Little Havana · Flamethrower)"},
	{"id": 5, "pos": Vector3(-1025.0, 5.2, 110.0),  "weapon": "katana",       "faction": "haitian", "quota": 5, "reward": 2500, "title": "小海地武士刀风暴 (Little Haiti · Katana)"},
	{"id": 6, "pos": Vector3(-760.0, 5.2, -1080.0), "weapon": "minigun",      "faction": "bikers",  "quota": 7, "reward": 3000, "title": "市中心加特林扫射 (Downtown · Minigun)"},
	{"id": 7, "pos": Vector3(-720.0, 5.0, 1265.0),  "weapon": "rpg",          "faction": "cuban",   "quota": 5, "reward": 3500, "title": "罪恶港火箭筒轰炸 (Viceport · RPG)"},
	{"id": 8, "pos": Vector3(-1520.0, 5.5, 420.0),  "weapon": "m60",          "faction": "forelli", "quota": 8, "reward": 4000, "title": "空军基地 M60 终极暴走 (Fort Baxter · M60)"},
]

const HIDDEN_PACKAGE_SPOTS: Array[Dictionary] = [
	{"id": 1,  "pos": Vector3(206.5, 5.2, 1252.0),   "hint": "Ocean Beach · 海景酒店北侧棕榈小径"},
	{"id": 2,  "pos": Vector3(475.0, 4.6, 1740.0),   "hint": "Ocean Beach · 海洋海滩白红灯塔基座"},
	{"id": 3,  "pos": Vector3(95.0, 4.6, 1466.0),    "hint": "Ocean Beach · 极点俱乐部后巷"},
	{"id": 4,  "pos": Vector3(-15.0, 4.6, 1340.0),   "hint": "Ocean Beach · 二号码头栈桥"},
	{"id": 5,  "pos": Vector3(119.2, 4.0, 822.0),    "hint": "Washington Beach · 罗森伯格律所门口"},
	{"id": 6,  "pos": Vector3(310.0, 4.6, 720.0),    "hint": "Washington Beach · 建筑工地塔吊脚下"},
	{"id": 7,  "pos": Vector3(395.4, 3.3, 465.0),    "hint": "Washington Beach · VCPD 警局门口"},
	{"id": 8,  "pos": Vector3(492.0, 4.8, 82.0),     "hint": "Vice Point · 马里布夜总会侧廊"},
	{"id": 9,  "pos": Vector3(445.0, 4.8, -1085.0),  "hint": "Vice Point · 北角大型购物中心入口"},
	{"id": 10, "pos": Vector3(545.0, 4.6, -260.0),   "hint": "Vice Point · 黄金海滩救生塔旁"},
	{"id": 11, "pos": Vector3(-378.0, 6.2, 575.0),   "hint": "Starfish Island · 维尔切蒂庄园后院泳池"},
	{"id": 12, "pos": Vector3(16.7, 4.8, -199.0),    "hint": "Leaf Links · 高尔夫球场果岭沙坑"},
	{"id": 13, "pos": Vector3(-48.9, 4.8, -950.7),   "hint": "Prawn Island · 星际环球制片厂水塔下"},
	{"id": 14, "pos": Vector3(-1210.0, 5.2, -1350.0),"hint": "Downtown · 海曼纪念体育场广场"},
	{"id": 15, "pos": Vector3(-680.0, 5.2, -1180.0), "hint": "Downtown · VCN 新闻大厦入口"},
	{"id": 16, "pos": Vector3(-1089.9, 5.2, 229.7),  "hint": "Little Haiti · 小海地印钞厂院墙"},
	{"id": 17, "pos": Vector3(-1012.0, 5.2, 862.0),  "hint": "Little Havana · 阳光车行展厅前"},
	{"id": 18, "pos": Vector3(-865.0, 5.2, 585.0),   "hint": "Little Havana · 樱桃冰淇淋工厂门口"},
	{"id": 19, "pos": Vector3(-638.0, 4.8, 1482.0),  "hint": "Viceport · 罪恶港造船厂码头"},
	{"id": 20, "pos": Vector3(-1520.0, 5.5, 440.0),  "hint": "Fort Baxter Air Base · 空军基地停机坪"}
]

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
var _intro_admiral: VehicleActor = null
var _intro_faggio: VehicleActor = null
var _intro_ken_holder: Node3D = null
var _intro_ken_vis: CharacterVisuals = null
var _pending_story_calls: Array[Dictionary] = []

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


static func is_mission_unlocked(mid: String) -> bool:
	if mid == "" or GameState.intro_stage < 4 or GameState.completed_missions.has(mid):
		return false
	for m: Dictionary in MISSION_CATALOG:
		if String(m.get("id", "")) == mid:
			var reqs: Array = m.get("requires", []) as Array
			for r_raw: Variant in reqs:
				var req_id: String = String(r_raw)
				if req_id != "" and not GameState.completed_missions.has(req_id):
					return false
			return true
	return false


func _ready() -> void:
	GameState.mission_manager = self
	_build_mission_coronas()
	_build_property_markers()
	_build_hidden_packages()
	_build_rampage_pickups()
	_build_objective_beacon()
	_intro_boot_synced = false


func _unhandled_input(event: InputEvent) -> void:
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


func _process(delta: float) -> void:
	if GameState.frontend_active or GameState.streaming_boot_in_progress:
		return
	if not _intro_boot_synced:
		_intro_boot_synced = true
		_sync_intro_or_story_state()

	if _cutscene_skip_guard > 0.0:
		_cutscene_skip_guard = maxf(0.0, _cutscene_skip_guard - delta)

	if _cutscene_mode != "":
		_update_story_cutscene(delta)
		_animate_coronas(delta)
		return

	_animate_coronas(delta)
	if GameState.intro_stage < 4:
		_update_intro_playable_stages()
		return

	_tick_pending_story_calls(delta)
	_check_hidden_packages()
	if not _active_rampage.is_empty():
		_update_rampage(delta)
	else:
		_check_rampages()
	_prop_refresh_timer += delta
	if _prop_refresh_timer >= 0.45:
		_prop_refresh_timer = 0.0
		_refresh_property_marker_labels()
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


func _cleanup_intro_ken_actor() -> void:
	if _intro_ken_holder != null and is_instance_valid(_intro_ken_holder):
		_intro_ken_holder.queue_free()
	_intro_ken_holder = null
	_intro_ken_vis = null


func _reset_cutscene_runtime_flags() -> void:
	_cutscene_mode = ""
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
		elif _cutscene_mode == "hotel_call":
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


func _queue_story_phone_call(stream_key: String, subtitle_text: String, help_text: String, delay_sec: float = 3.2) -> void:
	_pending_story_calls.append({
		"delay": delay_sec,
		"stream": stream_key,
		"subtitle": subtitle_text,
		"help": help_text,
	})


func _tick_pending_story_calls(delta: float) -> void:
	if _pending_story_calls.is_empty() or active_id != "" or _side_job_type != "" or GameState.cutscene_active:
		return
	var pl: PlayerController = GameState.player as PlayerController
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
	AudioManager.play_sfx("phone", -3.2, 1.0)
	var skey: String = String(top.get("stream", ""))
	var dur: float = 7.5
	if skey != "":
		var sdur: float = AudioManager.play_story_stream(skey, 0.0)
		if sdur > 1.0:
			dur = clampf(sdur, 4.0, 14.0)
	var sub_t: String = String(top.get("subtitle", ""))
	if sub_t != "":
		GameState.show_subtitle(sub_t, dur)
	var help_t: String = String(top.get("help", ""))
	if help_t != "":
		GameState.show_help_message(help_t, 7.5)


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
		if not allow_free_coronas or not is_mission_unlocked(mid):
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
		if String(p["id"]) == "ocean_view_hotel":
			continue
		var holder := Node3D.new()
		var ppos: Vector3 = p["pos"]
		holder.position = Vector3(ppos.x, ppos.y if GameState.use_real_vc_world else 0.0, ppos.z)
		add_child(holder)

		var icon := Node3D.new()
		icon.position = Vector3(0.0, 0.95, 0.0)
		holder.add_child(icon)

		var vis_fsale: Node3D = WorldSpawner.build_pickup_prop_visual("property_fsale.glb", Color(0.55, 1.0, 0.62), 1.25, -0.90, 0.50)
		var vis_owned: Node3D = WorldSpawner.build_pickup_prop_visual("property_locked.glb", Color(0.24, 0.96, 1.0), 1.25, -0.90, 0.50)
		var vis_dollar: Node3D = WorldSpawner.build_pickup_prop_visual("bigdollar.glb", Color(1.0, 0.88, 0.36), 1.25, -0.90, 0.55)
		icon.add_child(vis_fsale)
		icon.add_child(vis_owned)
		icon.add_child(vis_dollar)

		var lbl := Label3D.new()
		lbl.visible = false
		holder.add_child(lbl)

		AssetLibrary.apply_visibility_range(holder, 145.0)
		_property_nodes.append({
			"id": String(p["id"]),
			"node": holder,
			"icon": icon,
			"vis_fsale": vis_fsale,
			"vis_owned": vis_owned,
			"vis_dollar": vis_dollar,
			"label": lbl,
		})
	_refresh_property_marker_labels()


func _refresh_property_marker_labels() -> void:
	for entry: Dictionary in _property_nodes:
		var prop: Dictionary = GameState.get_property_by_id(String(entry["id"]))
		if prop.is_empty():
			continue
		var owned: bool = bool(prop["owned"])
		var vis_fsale: Node3D = entry["vis_fsale"] as Node3D
		var vis_owned: Node3D = entry["vis_owned"] as Node3D
		var vis_dollar: Node3D = entry["vis_dollar"] as Node3D
		var lbl: Label3D = entry["label"]
		if owned:
			var pending: int = int(prop["pending_income"])
			vis_fsale.visible = false
			vis_dollar.visible = pending > 0
			vis_owned.visible = pending <= 0
			if pending > 0:
				lbl.text = "$ %s\n待领分红 $%d · 靠近按 [B] 收租" % [String(prop["name"]).split(" (")[0], pending]
				lbl.modulate = Color(1.0, 0.72, 0.90)
			else:
				lbl.text = "★ 维尔切蒂产业 · %s\n每日分红 $%d" % [String(prop["name"]).split(" (")[0], int(prop["daily_income"])]
				lbl.modulate = Color(0.66, 0.96, 1.0)
		else:
			vis_fsale.visible = true
			vis_owned.visible = false
			vis_dollar.visible = false
			lbl.text = "⌂ 待售产业：%s\n收购价 $%d · 靠近按 [B] 收购" % [String(prop["name"]).split(" (")[0], int(prop["price"])]
			lbl.modulate = Color(0.60, 1.0, 0.72)


func _build_hidden_packages() -> void:
	for spot: Dictionary in HIDDEN_PACKAGE_SPOTS:
		var pkg_id: int = int(spot["id"])
		var base_pos: Vector3 = spot["pos"] + Vector3(0.0, 0.52, 0.0)
		var holder := Node3D.new()
		holder.position = base_pos
		add_child(holder)

		var totem: Node3D = WorldSpawner.build_pickup_prop_visual("package1.glb", Color(0.76, 1.0, 0.80), 1.20, -0.48, 0.46)
		holder.add_child(totem)

		AssetLibrary.apply_visibility_range(holder, 88.0)
		_package_nodes.append({"id": pkg_id, "node": holder, "pos": base_pos, "collected": false})


func _check_hidden_packages() -> void:
	if GameState.player == null or not is_instance_valid(GameState.player):
		return
	var p_pos: Vector3 = GameState.player.global_position
	for entry: Dictionary in _package_nodes:
		if bool(entry["collected"]):
			continue
		var pkg_id: int = int(entry["id"])
		if GameState.hidden_packages_collected.has(pkg_id):
			entry["collected"] = true
			(entry["node"] as Node3D).visible = false
			continue
		var spos: Vector3 = entry["pos"]
		if Vector2(p_pos.x - spos.x, p_pos.z - spos.z).length() < 2.8 and absf(p_pos.y - spos.y) < 3.5:
			entry["collected"] = true
			(entry["node"] as Node3D).visible = false
			GameState.collect_hidden_package(pkg_id)
			var collected_n: int = GameState.hidden_packages_collected.size()
			for u_entry: Dictionary in WeaponCatalog.HIDDEN_PACKAGE_UNLOCKS:
				if int(u_entry.get("count", -1)) == collected_n:
					var unlock_wid: String = String(u_entry.get("reward_id", ""))
					if WeaponCatalog.index_of(unlock_wid) > 0 and GameState.player != null and GameState.player.has_method("give_weapon"):
						GameState.player.call("give_weapon", unlock_wid, false)
					elif unlock_wid == "armor" and GameState.player != null:
						GameState.player.set("armor", 100.0)
					elif collected_n >= 20:
						GameState.add_cash(100000, "集齐 20 个隐藏包裹终极悬赏")
					GameState.show_banner("HIDDEN PACKAGE MILESTONE!", "收集 %d 个隐藏包裹 · 已解锁：%s！" % [collected_n, String(u_entry.get("label", unlock_wid))], Color(0.24, 1.0, 0.72))
					break


func _build_rampage_pickups() -> void:
	for spot: Dictionary in RAMPAGE_SPOTS:
		var base_pos: Vector3 = spot["pos"]
		var holder := Node3D.new()
		holder.position = base_pos
		add_child(holder)

		var frenzy_vis: Node3D = WorldSpawner.build_pickup_prop_visual("killfrenzy.glb", Color(1.0, 0.54, 0.96), 1.25, -0.78, 0.52)
		holder.add_child(frenzy_vis)

		AssetLibrary.apply_visibility_range(holder, 110.0)
		_rampage_nodes.append({"id": int(spot["id"]), "data": spot, "node": holder, "pos": base_pos})


func _check_rampages() -> void:
	if active_id != "" or _side_job_type != "" or GameState.player == null or not is_instance_valid(GameState.player):
		return
	var ppos: Vector3 = GameState.player.global_position
	for entry: Dictionary in _rampage_nodes:
		var rid: int = int(entry["id"])
		if GameState.rampages_completed.has(rid):
			continue
		if ppos.distance_to(entry["pos"]) < 2.2:
			_start_rampage(entry["data"])
			return


func _start_rampage(spot: Dictionary) -> void:
	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	var pl: PlayerController = GameState.player as PlayerController
	if spawner == null or pl == null:
		return
	_active_rampage = spot.duplicate(true)
	_rampage_timer = 65.0
	_rampage_enemies.clear()
	var wid: String = String(spot["weapon"])
	if pl.has_method("give_weapon"):
		pl.call("give_weapon", wid, true)
	var quota: int = int(spot["quota"])
	var fac: String = String(spot["faction"])
	var base_p: Vector3 = spot["pos"]
	for i: int in range(quota):
		var ang: float = float(i) * (TAU / maxf(1.0, float(quota)))
		var off := Vector3(cos(ang) * randf_range(9.0, 16.0), 0.0, sin(ang) * randf_range(9.0, 16.0))
		var en_pos: Vector3 = _ground_pos(base_p + off, 0.12)
		var en: NpcActor = _spawn_gang_enemy(spawner, en_pos, fac, "rampage_target")
		_rampage_enemies.append(en)
	GameState.active_mission_title = "RAMPAGE · %s" % String(spot["title"])
	GameState.active_mission_objective = "限时 65 秒消灭目标帮派成员 (0/%d)" % quota
	GameState.active_mission_timer = _rampage_timer
	GameState.show_banner("RAMPAGE! 街头暴走开始", "%s · 65秒内清除 %d 名目标！" % [String(spot["title"]), quota], Color(1.0, 0.18, 0.64))
	AudioManager.play_sfx("mission_start", -3.0, 1.15)


func _update_rampage(delta: float) -> void:
	_rampage_timer -= delta
	GameState.active_mission_timer = _rampage_timer
	var alive: int = 0
	for raw_e: Variant in _rampage_enemies:
		if raw_e != null and is_instance_valid(raw_e):
			var en: NpcActor = raw_e as NpcActor
			if en != null and not en.is_dead:
				alive += 1
	var quota: int = int(_active_rampage.get("quota", 5))
	GameState.active_mission_objective = "暴走挑战进度：已消灭 %d / %d" % [quota - alive, quota]
	if alive == 0:
		var rid: int = int(_active_rampage["id"])
		var reward: int = int(_active_rampage["reward"])
		if not GameState.rampages_completed.has(rid):
			GameState.rampages_completed.append(rid)
		GameState.add_cash(reward, "暴走挑战通关奖金")
		AudioManager.play_sfx("mission_pass", -2.5, 1.1)
		GameState.show_banner("RAMPAGE PASSED!", "暴走挑战达成！奖金 +$%d（进度 %d/8）" % [reward, GameState.rampages_completed.size()], Color(1.0, 0.34, 0.84))
		_clear_rampage()
	elif _rampage_timer <= 0.0 or (GameState.player != null and bool(GameState.player.get("is_wasted"))):
		GameState.show_banner("RAMPAGE FAILED", "暴走挑战超时，街头骷髅图标已重新刷新。", Color(1.0, 0.32, 0.32))
		_clear_rampage()


func _clear_rampage() -> void:
	for raw_e: Variant in _rampage_enemies:
		if raw_e != null and is_instance_valid(raw_e):
			(raw_e as Node).queue_free()
	_rampage_enemies.clear()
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
		var icon: Node3D = p_entry["icon"]
		icon.rotation.y += delta * PI
		icon.position.y = 0.95 + sin(t_bob + float(p_entry["id"].hash() % 17)) * 0.08
	for pkg_entry: Dictionary in _package_nodes:
		if not bool(pkg_entry["collected"]):
			var pk_n: Node3D = pkg_entry["node"] as Node3D
			pk_n.rotation.y += delta * PI
			var base_pk: Vector3 = pkg_entry["pos"]
			pk_n.position.y = base_pk.y + sin(t_bob * 1.15 + float(int(pkg_entry["id"])) * 0.7) * 0.07
	for r_entry: Dictionary in _rampage_nodes:
		var rn: Node3D = r_entry["node"] as Node3D
		var r_id: int = int(r_entry["id"])
		var done_r: bool = GameState.rampages_completed.has(r_id)
		rn.visible = (not done_r) and active_id == "" and _active_rampage.is_empty() and not GameState.cutscene_active
		if rn.visible:
			rn.rotation.y += delta * PI
			var r_base: Vector3 = r_entry["pos"]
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
	for entry: Dictionary in _corona_nodes:
		var m: Dictionary = entry["data"]
		var mid: String = String(m.get("id", ""))
		if not is_mission_unlocked(mid):
			continue
		var holder: Node3D = entry["node"] as Node3D
		var spos: Vector3 = holder.position if holder != null else (m["start_pos"] as Vector3)
		if Vector2(p_pos.x - spos.x, p_pos.z - spos.z).length() < 3.2 and absf(p_pos.y - spos.y) < 3.5:
			start_mission(mid)
			return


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


func start_mission(mission_id: String) -> void:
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

	active_id = mission_id
	stage = 1
	mission_timer = -1.0
	_secondary_vehicles.clear()
	GameState.active_mission_id = active_id
	GameState.active_mission_title = String(chosen["title"])
	AudioManager.play_sfx("mission_start", -3.2, 1.0)
	GameState.show_mission_title(String(chosen["title"]).split(" (")[0])
	refresh_corona_visibility()

	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	if spawner == null:
		return

	if active_id in ["guardian_angels", "phnom_penh_86", "supply_and_demand", "rub_out", "cop_land"]:
		if GameState.partner_actor != null and is_instance_valid(GameState.partner_actor) and GameState.partner_actor.has_method("arrive_near_player"):
			GameState.partner_actor.call("arrive_near_player", "汤米，兰斯·万斯就位，咱们动手吧！")

	var col: Color = chosen["color"]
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
			var g_offs: Array[Vector3] = [Vector3(-3.5, 0.0, -3.0), Vector3(3.5, 0.0, -3.0), Vector3(0.0, 0.0, 2.5)]
			_spawn_enemies_ring(spawner, gonz_pos, g_offs, "diaz", "gonzalez_target", 185.0)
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
			if GameState.player != null and GameState.player.has_method("give_weapon"):
				GameState.player.call("give_weapon", "m60", true)
			var prawn_pos := Vector3(17.90, 4.50, -1035.50)
			var p_offs: Array[Vector3] = [
				Vector3(-9.0, 0.0, -7.0), Vector3(9.0, 0.0, -7.0),
				Vector3(-7.0, 0.0, 6.0), Vector3(7.0, 0.0, 6.0),
				Vector3(-3.5, 0.0, 12.0), Vector3(3.5, 0.0, 12.0),
			]
			_spawn_enemies_ring(spawner, prawn_pos, p_offs, "sharks", "prawn_shark", 160.0)
			_set_objective("手持 M60 重机枪与兰斯肃清虾岛豪宅内的街头鲨鱼帮 (0/6)", prawn_pos, col, false)
			GameState.show_subtitle("兰斯：端稳 M60，汤米！今天把虾岛这帮鲨鱼帮杂碎彻底扫平！", 6.0)

		"sir_yes_sir":
			mission_timer = 210.0
			var convoy_pos := Vector3(-760.40, 4.30, -101.90)
			var vcw_t: ViceCityWorld = _get_vc_world()
			if vcw_t != null:
				vcw_t.force_load_around(convoy_pos, 220.0)
			_target_vehicle = spawner.spawn_vehicle("rhino_tank", _ground_pos(convoy_pos, 0.22), PI, "PARKED", Color(0.28, 0.34, 0.22), "convoy_rhino")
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
			var jetty_pos := Vector3(-378.50, -0.22, 660.00)
			_target_vehicle = spawner.spawn_vehicle("squalo", jetty_pos, PI, "PARKED", Color(1.0, 0.28, 0.72), "supply_squalo")
			if _target_vehicle != null:
				_mission_entities.append(_target_vehicle)
			var bay_cargo := Vector3(16.50, 0.40, -11.50)
			var s_offs: Array[Vector3] = [Vector3(-4.0, 0.0, -4.0), Vector3(4.0, 0.0, -4.0), Vector3(0.0, 0.0, 4.0)]
			_spawn_enemies_ring(spawner, bay_cargo, s_offs, "haitian", "rival_smuggler")
			_set_objective("前往海星岛豪宅南码头登上高速快艇出发截货", Vector3(-378.50, 1.80, 652.00), col, true)
			GameState.show_subtitle("兰斯：快艇已经在豪宅南码头发动了，抢在走私客前冲向内海接货点！", 6.0)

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
			_set_objective("死守维尔切蒂庄园大厅，彻底消灭叛徒兰斯与桑尼·弗雷利 (0/8)", estate_pos, col, false)
			GameState.show_subtitle("桑尼：汤米，你欠我的钱该连本带利拿命来抵了！", 6.5)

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
						_spawn_enemies_ring(spawner, leo_pos, [Vector3(0.0, 0.0, 0.0)], "forelli", "chef_leo", 125.0)
					_set_objective("前往华盛顿海滩餐馆后巷找厨师里奥·蒂尔算账", leo_pos, Color(1.0, 0.36, 0.78), false)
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
						_spawn_enemies_ring(spawner, Vector3(374.0, 3.1, 626.0), [Vector3(-2.5, 0.0, 0.0), Vector3(2.5, 0.0, 0.0), Vector3(0.0, 0.0, -3.0)], "forelli", "angry_chef")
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
						_spawn_enemies_ring(spawner, ambush_p, [Vector3(-5.0, 0.0, -5.0), Vector3(5.0, 0.0, -5.0), Vector3(-5.0, 0.0, 5.0), Vector3(5.0, 0.0, 5.0), Vector3(0.0, 0.0, -8.0)], "forelli", "french_agent", 150.0)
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
			if stage == 1:
				var alive_pp: int = _count_alive_targets()
				GameState.active_mission_objective = "肃清虾岛豪宅街头鲨鱼帮枪手 (%d/6)" % (6 - alive_pp)
				if alive_pp == 0:
					stage = 2
					var loot_p := _ground_pos(Vector3(17.90, 4.50, -1035.50), 0.12)
					_spawn_briefcase(loot_p)
					_set_objective("冲入豪宅院落夺回迪亚兹的货款手提箱", loot_p, Color(0.98, 0.42, 0.22), false)
			elif stage == 2:
				if _briefcase_node != null and is_instance_valid(_briefcase_node) and pl.global_position.distance_to(_briefcase_node.global_position) < 4.2:
					_complete_mission(2000)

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
			if stage == 1:
				var on_boat: bool = (pl.current_vehicle != null and is_instance_valid(pl.current_vehicle) and pl.current_vehicle.domain == "water")
				if on_boat:
					stage = 2
					var cargo_bay := Vector3(16.50, 0.0, -11.50)
					_set_objective("全速驶向内海接货水域，击溃竞争走私私枭 (0/3)", cargo_bay, Color(0.98, 0.42, 0.22), false)
			elif stage == 2:
				var alive_sd2: int = _count_alive_targets()
				GameState.active_mission_objective = "击溃内海竞争走私私枭 (%d/3)" % (3 - alive_sd2)
				if alive_sd2 == 0:
					stage = 3
					var ret_jetty := Vector3(-378.50, -0.22, 660.00)
					_set_objective("货物已到手！驾驶快艇返航海星岛豪宅南码头", ret_jetty, Color(0.98, 0.42, 0.22), true)
			elif stage == 3:
				if Vector2(pl.global_position.x - (-378.50), pl.global_position.z - 660.00).length() < 16.0:
					_complete_mission(10000)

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
				GameState.show_banner("MISSION PASSED · 罪恶都市之王", "桑尼·弗雷利已覆灭！汤米·维尔切蒂正式掌控整座罪恶都市！", Color(1.0, 0.42, 0.84))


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
	GameState.respect += 40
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


func _enqueue_post_mission_unlocks(finished_id: String) -> void:
	match finished_id:
		"jury_fury":
			_queue_story_phone_call(
				"phone_cortez_1a",
				"科尔特斯上校：我是科尔特斯。来二号码头我的游艇上见我，维尔切蒂先生，我们谈谈正事。",
				"二号码头科尔特斯游艇任务线 [C] 已在雷达上解锁。"
			)
		"guardian_angels":
			_queue_story_phone_call(
				"phone_diaz_1a",
				"里卡多·迪亚兹：汤米！你在后巷干得真漂亮！来海星岛我的豪宅见我，我有大买卖交给你！",
				"海星岛迪亚兹豪宅任务线 [D] 已在雷达上解锁。"
			)
		"phnom_penh_86":
			_queue_story_phone_call(
				"phone_cortez_2a",
				"科尔特斯上校：汤米，来二号码头一趟，我有一笔军火大单需要你的身手。",
				"科尔特斯游艇新任务 [C] 与迪亚兹豪宅任务 [D] 均已解锁。"
			)
		"supply_and_demand":
			_queue_story_phone_call(
				"phone_kent_1a",
				"肯特·保罗：汤米老兄！大事不好，迪亚兹的人把兰斯绑去小海地废车场了！快过来马里布找我！",
				"马里布俱乐部紧急营救任务 [K] 已在雷达上解锁。"
			)
		"cop_land":
			GameState.show_help_message("维尔切蒂家族威望大振！马里布银行劫案 [M] 与小海地印钞厂主线 [PR] 已解锁。", 7.5)
		"hit_the_courier":
			_queue_story_phone_call(
				"phone_print_1",
				"欧内斯特：汤米！桑尼·弗雷利派来的黑手党收账人正在洗劫我们的产业！快回印钞厂！",
				"小海地印钞厂反击任务 [PR] 已在雷达上解锁。"
			)
		"cap_the_collector":
			_queue_story_phone_call(
				"phone_estate_finale",
				"兰斯：汤米！桑尼·弗雷利已经亲自带人杀到海星岛庄园来了！快赶回庄园办公室！",
				"家族终局决战任务 [V] 已在维尔切蒂庄园解锁。"
			)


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
	GameState.clear_gps_target()
	refresh_corona_visibility()
	GameState.show_banner("MISSION FAILED", "%s：%s" % [failed_title.split(" (")[0], reason], Color(1.0, 0.28, 0.34))
	GameState.mission_state_changed.emit()


func abort_mission(notify: bool = true) -> void:
	if active_id == "":
		return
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
		_side_job_vehicle = veh
		GameState.active_mission_id = "side_pizza"
		GameState.active_mission_title = "披萨速递 (Pizza Boy)"
		AudioManager.play_sfx("phone", -4.0, 1.28)
		GameState.show_banner("PIZZA BOY · 热披萨速递", "将热腾腾的披萨准时送达顾客手中！", Color(1.0, 0.74, 0.22))
		_start_next_pizza_delivery()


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
				GameState.show_banner("FARE DELIVERED!", "第 %d 单送达【%s】· 车费与小费 +$%d" % [_side_job_level, _side_job_target_name, fare], Color(1.0, 0.84, 0.18))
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
			GameState.add_cash(bounty, "VCPD 义警第 %d 级悬赏" % _side_job_level)
			AudioManager.play_sfx("mission_pass", -3.5, 1.08)
			GameState.show_banner("CRIMINALS ELIMINATED!", "VCPD 义警第 %d 级完成 · 悬赏 +$%d" % [_side_job_level, bounty], Color(0.28, 0.78, 1.0))
			if not GameState.side_jobs_completed.has("vigilante"):
				GameState.side_jobs_completed.append("vigilante")
			_side_job_level += 1
			_start_next_vigilante_wave()
	elif _side_job_type == "paramedic":
		var dist_pm: float = Vector2(pl.global_position.x - _side_job_target_pos.x, pl.global_position.z - _side_job_target_pos.z).length()
		var slow_pm: bool = absf(_side_job_vehicle.current_speed) < 6.5
		if _side_job_stage == 1:
			if dist_pm < 9.0 and not slow_pm:
				_side_job_brake_hint = "减速停稳在伤员身旁，抬上救护车担架！"
			if dist_pm < 8.5 and slow_pm and pl.current_vehicle == _side_job_vehicle:
				AudioManager.play_sfx("pickup", -4.0, 1.12)
				_side_job_stage = 2
				var hosp_pos: Vector3 = Vector3(-88.1, 4.0, 962.0) if pl.global_position.x > -320.0 else Vector3(-871.0, 4.4, -1155.5)
				_side_job_target_pos = _ground_pos(hosp_pos, 0.04)
				_side_job_target_name = "海景医院急诊室" if pl.global_position.x > -320.0 else "市中心医院急诊室"
				_side_job_timer = clampf(55.0 + pl.global_position.distance_to(_side_job_target_pos) * 0.14, 60.0, 160.0)
				_set_objective("伤员已上车！全速送往【%s】" % _side_job_target_name, _side_job_target_pos, Color(0.26, 0.98, 0.62), true)
		elif _side_job_stage == 2:
			if dist_pm < 10.0 and not slow_pm:
				_side_job_brake_hint = "抵达急诊室门口！请减速停稳交付伤员！"
			if dist_pm < 9.5 and slow_pm and pl.current_vehicle == _side_job_vehicle:
				var med_pay: int = 180 * _side_job_level
				GameState.add_cash(med_pay, "急救医生第 %d 级奖金" % _side_job_level)
				AudioManager.play_sfx("mission_pass", -3.5, 1.10)
				if _side_job_level >= 12 and not pl.infinite_sprint:
					pl.infinite_sprint = true
					GameState.show_banner("PARAMEDIC COMPLETE!", "急救第 12 级圆满达成 · 永久解锁【无限冲刺体力】！", Color(0.32, 1.0, 0.72))
				else:
					GameState.show_banner("PATIENT SAVED!", "伤员安全送达【%s】· 奖金 +$%d" % [_side_job_target_name, med_pay], Color(1.0, 0.36, 0.48))
				if not GameState.side_jobs_completed.has("paramedic"):
					GameState.side_jobs_completed.append("paramedic")
				_side_job_level += 1
				_start_next_paramedic_call()
	elif _side_job_type == "firefighter":
		if _side_job_criminal_car == null or not is_instance_valid(_side_job_criminal_car):
			_start_next_firefighter_call()
		else:
			var dist_f: float = pl.global_position.distance_to(_side_job_criminal_car.global_position)
			if dist_f < 22.0 and _side_job_criminal_car.is_on_fire:
				_side_job_brake_hint = "按住鼠标左键喷射高压水炮，扑灭事故车辆大火！"
			GameState.set_gps_target(_side_job_criminal_car.global_position, "着火事故车辆 (第%d级)" % _side_job_level, Color(1.0, 0.46, 0.16))
			if not _side_job_criminal_car.is_on_fire:
				var fire_pay: int = 220 * _side_job_level
				GameState.add_cash(fire_pay, "消防灭火第 %d 级奖金" % _side_job_level)
				AudioManager.play_sfx("mission_pass", -3.5, 1.12)
				GameState.show_banner("FIRE EXTINGUISHED!", "第 %d 级火情成功扑灭 · 消防津贴 +$%d" % [_side_job_level, fire_pay], Color(1.0, 0.56, 0.20))
				if not GameState.side_jobs_completed.has("firefighter"):
					GameState.side_jobs_completed.append("firefighter")
				_side_job_level += 1
				_start_next_firefighter_call()
	elif _side_job_type == "pizza":
		var dist_pz: float = Vector2(pl.global_position.x - _side_job_target_pos.x, pl.global_position.z - _side_job_target_pos.z).length()
		if dist_pz < 10.0:
			var pz_pay: int = 120 + _side_job_level * 45
			GameState.add_cash(pz_pay, "披萨外卖第 %d 单" % _side_job_level)
			AudioManager.play_sfx("cash", -4.0, 1.18)
			GameState.show_banner("PIZZA DELIVERED!", "第 %d 单热披萨送达【%s】· 收入 +$%d" % [_side_job_level, _side_job_target_name, pz_pay], Color(1.0, 0.78, 0.24))
			if not GameState.side_jobs_completed.has("pizza"):
				GameState.side_jobs_completed.append("pizza")
			_side_job_level += 1
			_start_next_pizza_delivery()


func _start_next_paramedic_call() -> void:
	var pl_pos: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else GameState.HOTEL_DRIVE_POS
	var cands: Array[Dictionary] = []
	for d: Dictionary in TAXI_DESTINATIONS:
		if (d["pos"] as Vector3).distance_to(pl_pos) > 70.0:
			cands.append(d)
	var pick: Dictionary = cands[randi() % cands.size()] if not cands.is_empty() else TAXI_DESTINATIONS[0]
	_side_job_stage = 1
	_side_job_target_pos = _ground_pos(pick["pos"], 0.04)
	_side_job_target_name = String(pick["name"])
	_side_job_timer = clampf(55.0 + pl_pos.distance_to(_side_job_target_pos) * 0.15, 62.0, 155.0)
	GameState.active_mission_timer = _side_job_timer
	_set_objective("急救第 %d 级：前往【%s】接载伤员（停稳入圈）" % [_side_job_level, _side_job_target_name], _side_job_target_pos, Color(1.0, 0.36, 0.48), true)


func _start_next_firefighter_call() -> void:
	if _side_job_criminal_car != null and is_instance_valid(_side_job_criminal_car):
		_side_job_criminal_car.queue_free()
		_side_job_criminal_car = null
	var spawner: WorldSpawner = GameState.spawner as WorldSpawner
	if spawner == null:
		stop_vehicle_side_job(false)
		return
	var pl_pos: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else GameState.HOTEL_DRIVE_POS
	var pick: Dictionary = TAXI_DESTINATIONS[randi() % TAXI_DESTINATIONS.size()]
	var fire_pos: Vector3 = _ground_pos(pick["pos"], 0.16)
	var burn_car: VehicleActor = spawner.spawn_vehicle("admiral", fire_pos, randf() * TAU, "PARKED", Color(0.88, 0.34, 0.22), "firefighter_target")
	if burn_car != null:
		burn_car.hp = burn_car.max_hp * 0.14
		burn_car.is_on_fire = true
		burn_car.fire_countdown = 90.0
		_side_job_criminal_car = burn_car
	_side_job_target_pos = fire_pos
	_side_job_target_name = String(pick["name"])
	_side_job_timer = clampf(68.0 + pl_pos.distance_to(fire_pos) * 0.15, 75.0, 165.0)
	GameState.active_mission_timer = _side_job_timer
	_set_objective("消防第 %d 级：驰援【%s】用水炮扑灭着火车辆！" % [_side_job_level, _side_job_target_name], fire_pos, Color(1.0, 0.48, 0.16), true)


func _start_next_pizza_delivery() -> void:
	var pl_pos: Vector3 = GameState.player.global_position if (GameState.player != null and is_instance_valid(GameState.player)) else GameState.HOTEL_DRIVE_POS
	var cands: Array[Dictionary] = []
	for d: Dictionary in TAXI_DESTINATIONS:
		var dist_d: float = (d["pos"] as Vector3).distance_to(pl_pos)
		if dist_d > 55.0 and dist_d < 850.0:
			cands.append(d)
	var pick: Dictionary = cands[randi() % cands.size()] if not cands.is_empty() else TAXI_DESTINATIONS[0]
	_side_job_stage = 1
	_side_job_target_pos = _ground_pos(pick["pos"], 0.04)
	_side_job_target_name = String(pick["name"])
	_side_job_timer = clampf(48.0 + pl_pos.distance_to(_side_job_target_pos) * 0.14, 55.0, 150.0)
	GameState.active_mission_timer = _side_job_timer
	_set_objective("披萨第 %d 单：将热披萨送往【%s】顾客手中！" % [_side_job_level, _side_job_target_name], _side_job_target_pos, Color(1.0, 0.74, 0.22), true)

# V0.1 工程架构
## 目标
Godot 4.x/GDScript，本地单机。逻辑视口 640×360，像素近邻缩放，Windows x86_64 兼容渲染。
## 模块
- Main：标题、新游戏/继续、游戏世界和界面实例生命周期、暂停、保存读档。
- Game autoload：唯一权威状态。时钟属性、24格库存/快捷引用、田地阶段和浇水、交易、首卖奖励、枯木、睡眠/午夜结算、版本化存档。
- World：TileMapLayer 地表，独立 Sprite2D 场景对象，Y 排序与碰撞，CharacterBody2D/AnimatedSprite2D 人物，交互距离、宠物和环境动画，灯光。
- HUD：信号驱动刷新数据与提示、选择快捷栏、冻结世界输入，背包、交易及休息确认；菜单由 Main 管理。
- assets：world 场景和物件，actors 角色与动物，ui 图标；fonts 中文字体。原始视觉参考只存 design-reference。
- data：稳定物品/价格 ID 和规则数据；tests 自动化回归，与正式游戏档案隔离。
## 通信
Game.changed、field_changed、notice、day_started、loaded、saved 通知界面和场景。World 发 request_trade / request_sleep；Main 将其接到 HUD。角色位置逐帧同步到 Game；存档加载后重建/同步地图和 UI。
## 边界
本版仅实现家园首日经营闭环；健康预留，后续扩展村庄/NPC/探索/战斗/建设，不在 V0.1 承诺范围。

## 具体扩展点（V0.1）
- `data/items.json` 管理物品名称、说明、堆叠、类型和买卖单价；`data/crops.json` 管理成长阶段。后续用稳定 ID 增加物种、配方和任务配置。
- `world.gd` 目前以单张家园的静态场景定义与规则化地形生成实现地图布置；后续可将对象坐标、交互属性、区域连通和 NPC 实例进一步抽成独立地图配置，而不是改动 Game 库存和时间。
- 当前 Game autoload 内部将规则和存档功能按函数区段组织，文件集中以保持原型可调试。扩大规模后可拆成独立 Resource/服务，维持公开信号及事务接口。
- 游戏内使用 Camera2D 跟随玩家并限制在 640×360 家园视口（当前地图小于或等于固定视野，因此不发生大范围平移）。
- 导出为 Windows x64 内嵌 PCK 的单 EXE；JSON 非资源显式加入 export preset、参考图/测试/截图/生成脚本明确排除。

## V0.2 扩展
- data/forage.json 记录采集节点产物、消耗和工具门槛，data/recipes.json 配置工坊/灶台配方、材料、产物及体力；data/items.json 配置可使用物品的属性效果。
- Game 维护唯一库存、saturation/hunger、thirst、health、gathered 状态；craft_error/can_craft 预演副本库存，craft 在完整验证后一次提交，零失败损失。
- World 将采集/工艺点与 UI 通过稳定 ID、request_craft(station) 信号连接。井F饮水在世界层校验距离；耗尽节点切透明独立变体。新增装饰不阻挡旧存档已有合法位置。
- HUD 通过 recipe_list 获取配方、根据 can_craft/craft_error 决定确认可用；通用背包 consume 走相同状态入口。
- save format v2 支持读 v1：新增字段默认初始化，读档不落盘，正常保存才写 v2 并保留旧版有效备份。
- Main 初始化时加载内嵌字体到默认主题，解决初次干净导入字体缓存提示。

## V0.3 两地图与数据化居民
- Game 增加 current_map、travel_to、npc_relations/每日谈话和赠礼、quest_states、shop/quest/npc稳定ID和事务接口；npcs.json、quests.json、shops.json 配置化。
- Main 统一接收 World.request_travel，延迟安全切换家园 world.gd / village_world.gd，保留 Game 状态，仅重新创建视图和HUD。标题仅预览家园；读档按 current_map 和 player_position 重建。未来新地图应扩展路由表而非复制状态。
- World、VillageWorld 暴露统一 request_npc/旅行等信号并各自构建 TileMapLayer 与角色碰撞；NPC固定站点，为未来日程、村庄扩展留出稳定 ID。
- HUD 负责对话、好感、赠礼、委托、独立村庄商店、J任务簿，对话关闭和返回采用分层冻结。
- v3 存档兼容 v1/v2，旧档 map=home，新增关系、任务默认。只正常保存时进行升级，保留原有效备份。

## V0.4 三地图与轻战斗
- 统一由 Main 处理 home/village/forest 路由，Game.travel_to 校验相邻路由与目标出生。Game.respawn_requested 触发延迟安全重建家园，旧节点立即停止更新坐标。
- data/enemies.json 独立敌人规则，物品和配方以稳定ID追加。World 保持物理位置、寻路、近身距离、攻/受击冷却；Game 保存 enemy_hp、pending_loot、equipment，计算攻击/减伤、唯一装备、掉落与安全昏倒。
- v4 保存 map/位置、装备、敌血、待取战利品及以前字段；v1/v2/v3旧档读入合法默认字段、不落盘、正常下次保存才升级。

## V0.5 网格建造和养殖
- data/buildings.json 管理稳定设施ID、成本、占格、实体/旋转和素材字段。Game使用唯一 buildings 字典、next_build_id、原子材料/退款检查和建筑/鸡舍状态。World 不自行扣资源。
- Main 统一 home↔yard 路由；yard_world 接 begin_build/cancel_build、request_coop；HUD K目录退出后World进入放置，Esc先关闭modal再取消建造。
- World动态重建独立节点/实体碰撞/鸡只显示，坐标通过视口变换；空地/地砖/地毯允许通行。固定保护通路，防玩家脚位/设施重叠；真实Game每日结算喂养/成长/产蛋。
- v5新档字段建筑及动物信息默认为空；兼容 v1–v4 正常读入旧档不写盘，保存才升级。

## V0.6 商铺产业系统
- Game新增唯一 business 状态（owned/open/stock/prices/cash/total_sales/ledger/employees/production/warehouse）和 business_cfg 配置；事务入口验证资金、可交易ID、库存/容量、订单队列与工资状态。
- 整点 advance_minutes 内处理一次营业和加工；销售看营业状态/时间/售价及当前地图或已付薪销售员工，生产由当前店内/已付薪生产员工推进；翌日工资按配置结算，未付停工，补交当日一次。
- Main 第五图 shop_world.gd；World 发 request_business(tab)，独立家具和视觉员工/顾客取真实经营状态。HUD四页经营（店铺库存/生产/员工/账本）全部冻结及事件防穿透。
- schema6向前兼容v1–v5，默认初始化business，新正常保存升级且保留旧有效备份。

## V0.7 日历季相与社交系统
- calendar.json定义季节/天气规则，Game.day仍绝对日，更改日历后同步决定天气，现存与新播作物雨天按配置湿润；维持既有day_started和全部农业/养殖/装备/员工日结顺序。
- festivals.json/social.json使用稳定ID、接取/领奖/交情奖励的原子验证及持久claim状态。NPC社交在原每日talk/gift事务扩充关系阶段、生日。
- Main 每次实际World初始化挂通用季节天气模块；户外世界显示季相资产/雨雪粒子，室内不下雨雪，独立渲染层在HUD下方；不改变原碰撞和视野。
- v7新增天气/节庆和社交领取状态，旧v1–v6读取按绝对日推导默认，不改写原字节。正常另次保存才写入新版并保留旧有效备份。

## V0.8
- data/estate.json 集中设施成本、等级、产出、容量、管事薪资；Game.estate 独立持久模型与 estate_summary 快照接口。只允许在山庄管理。Game.sleep_day 自动触发产业结算，last_day 幂等保护；先付当地管事工资再分设施处理，原料检查与产出接收原子化。与既有 business.stock/ledger 真正集成，并保持原手工上架行为。
- 六图 Main 生命周期新增 estate；林地与山庄双向链接，地图恢复、移动、冻结、季相复用现有结构。
- HUD 山庄五页管理实际 Game API，不直接更改模型（地契/管事、设施、原料仓、成品仓/发货、日结簿）。schema8向前读取v1–7，保留旧档字节和备份。

## V0.9
data/story.json 独立配置章节、真实条件、分支奖励与奇遇时段；Game.story schema9持久模型，Game.story_status / encounter_status只读快照；choose_story/resolve_encounter严格地点、条件、一次性、容量/材料原子性。实际地图旅行时标记古渡祠已发现。七图通用Main生命周期及季相；World E信号打开真实HUD。N日记跨图只读引导，章节对话与奇遇须真实地点才能领奖。旧v1–8加载时不写原档。

## V1.0 综合优化
- 继续使用 schema9，不人为增加游戏存档新版本；读档仍不写源字节，旧版本真实迁移与同schema9旧版完整状态续玩。新增钱包/经营上限、异常位置与极端时长等数值/存档边界保护。
- Settings 独立配置在 user://fusheng_settings.cfg，支持安全默认值、缩放/全屏、AudioServer Music/SFX 总线音量/静音。Soundscape独立持久Autoload，唯一循环播放器和单声音效播放器接收真实事件反馈，场景切换不会创建额外声音节点。
- HUD山河图按 Game.MAP_SPAWNS 实时路线，F1手册读取现有游戏状态、不写状态；新局非模态提示，不阻塞原玩法。Main标题/暂停带设置和帮助。SeasonVisual冬季仅将实际地砖图层替换同尺寸霜雪纹理，退出/换季恢复原图，保持碰撞与坐标数据独立。
- 对照V0.1–V0.9历史可玩验收、真正旧档迁移直至最新、多地图实际渲染基准、112日全年持续经营、完整零注资剧情链；Windows官方模板本地发行候选，原生Windows真机未测。

## V1.1 增量结构
- data/progression.json：起始参数、房屋等级、消耗、修缮、产业锁、新景点、24目标。Game 保存 progression {legacy,home_level,meal_day,metrics,claimed,discovered}；schema10 读取原schema1–9并在首次正常写入升级。旧玩家保持原规则、不强制新手门槛。
- Game.progression_status/repair_home/emergency_meal/claim_goal/discover 是统一规则和事务入口。HUD 起居簿及屋旁互动只调用接口，不伪造物品和完成字段。
- world_expansion.gd：独立的真实地块、Camera2D、扩图碰撞和景观编排；旧地图物理/坐标及主要互动保留。季节视觉覆盖扩展地形，不重写物理。
- canvas_items 整数缩放保持像素图最近邻，文字在原生显示输出更清晰。Noto Serif SC 用于国风标题，Noto Sans SC 用于正文。设置完全独立于存档。
- Soundscape 从现有 Game 时间、地点、季节、天气/真实动作获取事件，双环境播放器淡入淡出，加 Ambient 总线，保留原独立 Music/SFX。

## V1.2
MarketV12 独立RefCounted模块无文件IO或直接Game状态；Game是权威保存与事务边界，market_v12.json参数驱动供需、今日交易、14日历史、每周18类旋转契约和信誉。市场支付、库存扣发、一次交付原子。农田白菜隐含兼容，新作物记录稳定作物ID、成长日、季节与水量等信息；schema11验证和旧档1–10迁移。商铺新增stock/prices/warehouse默认零/基础价，旧值保持。UI按真实配置列表分页，Game田地、世界坐标及历史保存保持兼容。原版测试原件不修改；V1.2适配副本仅更新实际新目录数目与schema11预期。

## V1.3
life_v13.json / sidequests_v13.json 与 LifeV13 维护确定性日期作息和严格life state，Game统一NPC交互、地域节点、日结、探索和分支事务，schema12持久新life/homestead。HomesteadV13纯政策模块+配置，Game实际能量与水的计算、材料及费用扣除。region_world及两个独立场景脚本共享安全路线/TileMap2D/碰撞、真实NPC移动和物产，新增地图须完整Main/存档/天气/HUD路线/PCK。老关系原有键完整，扩展新角色零默认，原村庄故事关系奖励只给原居民。UI只查询真实刷新与调用对应地点操作，禁止直接写Game状态。

## V1.4
GardenV14纯规则模块+garden_v14.json，Game拥有schema13 garden state（扩建、已领奖、真实访客预约/状态），对现有buildings真实footprint进行相对距离、连通成分和路径方向验证；旧区域保存坐标与规则不变，扩建才开放额外格位并动态重建yard场景与Camera2D（保留HUD及玩家状态语义）。访客通过对应实际日程切换显示在庭院，原地点隐藏，奖励资格读取布局实时状态。全Game状态事务原子，UI不能直接写奖励。旧存档正常保存前不修改文件。增量刷新保持未改变的设施节点与真碰撞。最终完整候选资源/测试/证据源码可复现。

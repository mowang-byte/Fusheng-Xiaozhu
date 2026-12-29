# V1.4 园林原创独立美术
本项目原创 Python/Pillow 手工原生像素绘制，不采样 A.png、没有第三方或整张场景背景。生成源 `python assets/v14_world/generate_v14.py`，manifest.json 记录实际文件、尺寸、alpha、锚和来源；source/（含 .gdignore）保存7张精修前原始项目自有素材。旧版本工程完全不改。

## 十件实际可建景观
每个 sprite 对应核心数据 stable ID：
- tea_table 64×48，2×1，茶席木作、青瓷壶/杯、托盘。
- viewing_pavilion 64×84，2×2，双层灰瓦曲檐、镂空立柱、栏杆、石阶和小灯。
- bamboo_lattice 32×48，1×1，菱形竹编镂空屏。
- garden_rock 32×40，1×1，文石孔洞、青苔和分层石面。
- willow_planter 32×64，1×1，碧釉盆、曲干垂柳。
- pebble_path 32×32，1×1，石卵路可通行。
- flower_bed 64×32，2×1，石栏和三色不规则花丛。
- hanging_lantern 32×52，1×1，红灯笼柱，night 版原 alpha 完全一致、不同亮度。
- garden_arch 64×72，2×1，镂空可通行木门楼。
- stepping_stone 32×32，1×1，自然踏石，非实体。

实体全部 bottom-center 脚锚；pebble_path 和 stepping_stone 是 top-left 地块覆盖（以完整32×32居中对齐格）。四季附加：flower_bed_summer/autumn/winter，willow_planter_winter，保留尺寸锚点。夜灯及季相必须按实际时间/季节呈现，未建设的物件不渲染。
扩地环境辅助 yard_fern（40×32）、yard_flower_cluster（42×32）、yard_boulder_cluster（48×36），不是新的可建造ID。真实匿名访客可用 v14_actors/garden_visitor 128×64 idle 两格、64×64肖像；实际既有 NPC 访客应优先使用其独立形象。

## UI 和旧资产高影响精修
v14_ui 10张 build_<id> 图标、10张 item_<id>同图别名、garden_theme_seal，均32×32。旧家园4张 path_edge、2张 bank、flowers 共7张同路径精修，保持原32×32及 alpha **逐字节一致**。草木过渡增草芽亮暗及岸石局部色面，不改变原地图结构或季相算法。

## 素材评审
48 张实际 PNG（18 v14_world、21 v14_ui、2 v14_actors、7 world 同名精修）以 Pillow 实际核验 RGBA、尺寸、alpha；7张替换图与原 alpha 字节完全一致；昼夜灯 alpha 字节完全一致；访客两格逐字节不同；四季替换尺寸不改变。素材人工目检：art-review/v14_garden_contact.png、v14_season_contact.png、v14_visitor_contact.png、v14_transition_compare.png。联排是素材图，不是实机截图。实际造园评估、访客、碰撞和所有挂接由引擎验收。不声称完全达到 A 概念图的细密绘画光照。

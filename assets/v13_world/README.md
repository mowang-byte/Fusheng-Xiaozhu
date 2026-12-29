# V1.3 原创茶山与溪谷
用 Pillow 原生像素绘制；A.png 仅用于整体色彩、国风结构和像素尺度参考，没有使用任何外部素材/参考图裁片。执行 `python assets/v13_world/generate_v13.py` 可完整生成新增 PNG。manifest.json 为每张图实际路径、大小、alpha、锚点及来源。旧文件保持不变。

## 地域
- 茶山：tea_ground/path/terrace_0..3（32px，top-left）。梯田石坎、茶园铁绿与浅灰石、茶树三种轮廓 tea_bush_0..2（48×40）、tea_rock（64×48）、tea_steps（64×40）、tea_fence（64×32）、tea_drying（64×52）、tea_kiln（72×64）、tea_pavilion（112×100）。各透明物件 bottom-center。
- 溪谷：valley_ground/path/water_0..3（32px，top-left），溪水四帧流动高光；valley_bank_left/right（32px 透明岸边覆盖）；valley_rock（72×56）、valley_boat（100×50）、valley_pier（96×64）、valley_bridge（128×64 竹制拱桥）、valley_reed（40×48）、valley_lily（32×32）、valley_willow（112×124）独立透明 bottom-center。柳树和岸边、渡船与竹桥区别于原家园。
- 可采资源独立图 resource_wild_tea（36×34）、resource_river_reed（34×40）、resource_mountain_medicine（36×36）。由真实采集状态控制；不画虚构库存。
- 家园 tier1 木框大水缸 48×56、tier2 檐下集雨槽 80×64。只有对应升级完成后才挂接，按脚底中心摆放。这些是视觉资产，不更改经济或容量。

## 角色
assets/v13_actors 8套 384×256 图集；64×64格，方向下/左/右/上，列0、1待机，列2–5步态（两过渡姿态及双脚交替）。阴影至y61，脚底(32,59)。茶匠深苔绿短袍/竹托盘、舟翁宽斗笠/蓝衣赭坎肩/船桨、药者紫衣长辫簪花/草药篓，具有独立服装、道具和头部轮廓。林婶、陆木匠、阿月、老周、说书人采用原项目自主制作的 front idle 和肖像；走路 front 的衣帽脸相同、脚部独立姿态，其余方向按其原色彩与道具重新画。保留原生素材和路径，不直接覆盖旧图集。
每个角色另有对应64×64圆框肖像。assets/v13_ui 六件新的32×32独立图标 item_wild_tea/river_reed/mountain_medicine/wild_tea_brew/reed_basket/mountain_tonic。

## 实际素材检查
71 张 PNG（47 world、16 actors、8 UI）通过 Pillow 的 RGBA、尺寸、alpha 检查；8×4方向每行四个步态均为逐字节不同，所有格非空；目检 art-review/v13_npc_contact.png 与 v13_world_contact.png。原创生成器和清单随项目，按原游戏授权；无外部素材或第三方图像授权依赖。联排为独立素材检查，不是引擎真实截图，实际路线、作息、升级状态由主程序与世界模块验收。

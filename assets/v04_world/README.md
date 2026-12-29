# 《浮生小筑》V0.4 林地独立像素素材

25 张 RGBA PNG，新增于 assets/v04_world，并保留旧版 assets/world、v02_world 与 v03_world。

- 32×32 不透明地砖：forest_ground（+1/2/3）、forest_path（+1/2/3）、forest_water（+1/2/3）。
- 32×32 透明地砖过渡：forest_path_edge_n/e/s/w、forest_bank_left/right。
- forest_pine 104×132：扇状层叠松针、曲干与外露树根。
- forest_bamboo 96×112：深青竹节和放射尖叶。
- forest_rock 64×52：灰绿断面、裂缝、矿纹、苔藓。
- forest_shrub 48×36：深绿蕨叶与花簇。
- forest_gate 80×64：木构林地牌楼，方向箭头、可通过中央。
- loot_bag 28×30：暖棕束绳布袋，亮色用于保持战利品可辨。
- forest_log 60×40：倒木剖面年轮、苔藓、折枝、小菌群。

所有物件透明背景，bottom-center 脚底锚点；地砖/过渡 top-left。碰撞建议见 manifest.json，仅阻挡树根、岩石与朽木底部、牌楼左右柱脚；树冠和中央不阻挡。实际移动和碰撞由世界脚本控制。

来源与编辑：原创程序化像素绘制（generate_v04_world.py，Python 3 + Pillow），参照 A.png 的风格与透视，未重采样、裁剪或直接合成概念图；不含第三方场景图片，无外部图片署名要求。游戏运行不依赖生成脚本。

实际静态素材检查：逐 PNG 读出 RGBA、尺寸与透明/不透明通道；用独立图叠合草地、土路和溪水并整数倍放大目检。松针层次、岩苔、森林深色与战利品暖色可分辨。画质为原创简化国风像素原型，不声称复刻 A 图，实际场景截图仍须引擎运行验证。

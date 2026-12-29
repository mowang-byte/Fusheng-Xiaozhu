# 《浮生小筑》V0.3 村庄场景独立素材

13 张 RGBA PNG，使用原生整数像素网格，独立新增在 assets/v03_world；旧版 assets/world 与 assets/v02_world 保持不变。

| 文件 | 像素尺寸 | 用途 |
| --- | --- | --- |
| village_ground.png | 32×32 | 村庄草地图砖 |
| ground_stone.png / ground_stone_1.png / ground_stone_2.png | 32×32 | 青石板路面三变体 |
| stone_moss.png | 32×32 | 石路边苔草透明层 |
| village_shop.png | 170×126 | 林婶杂货铺，朱红米色布篷、商品筐 |
| village_carpenter.png | 170×126 | 陆木匠工坊，木料、榔头和手锯 |
| village_house.png | 126×108 | 灰瓦白墙民居，木格窗石阶 |
| village_gate.png | 80×64 | 村口木构牌楼，中央通行、双柱基座 |
| village_notice.png | 36×48 | 木制公告栏、方向牌，文字由游戏 UI 显示 |
| village_lantern.png | 20×32 | 独立红灯笼 |
| village_goods.png | 44×36 | 商店外独立商品箱 |
| village_flowerbed.png | 48×30 | 石边粉黄花坛 |

地砖不透明、top-left 锚点；其余物件透明、bottom-center 锚点（stone_moss 作为地砖叠加 top-left），脚底排序及碰撞建议见 manifest.json；牌楼只有左右柱脚碰撞，中央保持通道，建筑仅基底碰撞。

**来源及可编辑性**：原创程序化像素绘制，参考 A.png 色板、国风透视和场景细节，未裁剪、重采样或合成参考图。generate_v03_world.py 是完整生成源，Python 3 + Pillow；没有第三方图片素材或额外外部图片署名要求。资产随工程交付。游戏运行不依赖 Python/Pillow。

**实际验证**：逐张检查原始 PNG 大小、RGBA、透明边区或不透明地砖，并在原生像素网格上合成并放大目检。三种建筑通过彩篷 / 木工作坊工具与木料 / 民居门窗区分；青石变体减少重复；门楼与方向牌保留独立通行和交互能力。仍是原型级简化国风像素画，不声称完整复刻 A 图。静态素材目检并非实机截图，需随场景集成重新验收。

# 《浮生小筑》V0.7 四季、天气、节庆独立像素素材

25 张 RGBA PNG；独立新增，不覆盖旧版素材。原 A.png 仅用于风格参考，从未裁剪、重采样或合成作背景。

## 同尺寸季节替换

| 替换组 | 原图 | 原生尺寸 |
| --- | --- | --- |
| peach_summer / autumn / winter | world/peach_tree.png | 104×120 |
| bamboo_summer / autumn / winter | world/bamboo.png | 96×112 |
| forest_pine_summer / autumn / winter | v04_world/forest_pine.png | 104×132 |
| forest_bamboo_summer / autumn / winter | v04_world/forest_bamboo.png | 96×112 |
| forest_shrub_summer / autumn / winter | v04_world/forest_shrub.png | 48×36 |

春季恢复原图；夏浓绿，秋季暖金/深绿常青植被，冬季裸桃树、常青针叶和竹叶积雪。各替换组保持底部中心脚锚、画布、世界碰撞/摆放参数不变；冬桃树独立绘制裸桠、分枝及枝上小雪簇，其余以本工程既有原创 PNG 重新配色并在原叶簇上逐像素绘制季相细节。

## 天气与节庆

- spring_petal、autumn_leaf、snowflake：12×12 RGBA，center 锚点。
- rain_drop：8×16，center 锚点，半透明雨丝（alpha 0..200）。
- snow_patch、snow_patch_1..3：32×32，top-left，透明地面散雪簇。
- festival_banner：80×28，top-center 顶绳锚，红金青彩旗及吊结。
- festival_lantern：20×32，bottom-center，朱红灯笼与金纹流苏。

粒子/雪簇保持独立，不烘焙完整背景。四季资产由实际日历与天气决定显示，节庆装饰由活动日决定显示；非活动日隐藏。生成工具不在运行时使用。

## 来源及验收

generate_v07_world.py 为确定性生成源，依赖 Python 3 + Pillow 和项目既有原创树图；manifest.json 明确原图替换关系、尺寸与锚点。不含第三方场景图或额外外部图片署名要求。

逐张读取 25 张 PNG，实际验证 RGBA、透明边缘、标注尺寸和所有 15 张替换树图与原始尺寸完全相同；整数倍放大四季拼图和效果小样目检，夏桃绿、秋桃金橙、冬桃裸枝白雪明显区分，松竹保持常青植物特点且冬季积雪清晰。静态拼图并非游戏实机截图；日期、粒子运动、世界冻结及节庆视觉仍需整合后用 Godot 真实窗口验证。原素材未修改。

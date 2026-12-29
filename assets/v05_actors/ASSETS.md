# V0.5 雏鸡、养殖、建造图标来源与切帧
- 雏鸡 chick.png 64×32 RGBA，横排32×32两帧（0睁眼/1眨眼），脚底 (16,29)，有柔和地面阴影，默认朝右可镜像。温暖羽黄、深棕描边、橙短喙，采用 tools/make_v05_icons.py 原生像素绘制。
- assets/ui/chick.png 同第一帧，feed.png 为谷料木斗及颗粒，egg.png 两颗米白鸡蛋，build_hammer.png 木槌图标，全部独立 32×32 RGBA。
- 建造目录 build_fence/build_stone_path/build_lamp/build_bench/build_flower_pot/build_rug/build_coop 图标由本项目原创独立 assets/v05_world 对应设施 PNG，裁切透明边后等比例最近邻缩至 28px 内、居中放入 32×32 独立透明 PNG；不使用截图、概念图或者外部下载。保留场景物件设计的一致性。
- V0.5 新增资产均原创，用户提供 A.png 仅为像素国风构图与色板参考。旧版 PNG 未覆盖；生成源脚本 tools/make_v05_icons.py 可重跑生成，建筑来源参考世界模块的绘图源与来源清单。
- 验证已执行：11张 UI PNG 的 32×32 RGBA 尺寸、透明四边与 alpha 范围；64×32 雏鸡图集两个 distinct idle 帧及脚底 y29；放大审查图标（木框底色）辨识度及设施与世界源一致性均通过。实际引擎导入、交互和动物成长由集成验收。

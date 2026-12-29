# 《浮生小筑》V0.2 新增图标
由 tools/make_v02_icons.py 使用 Pillow 独立原创像素绘制，参考用户给出的 A.png 和 V0.1 物品图标的棕色描边、绿植/木材/青瓷/熟食色板；没有下载、裁剪或复用第三方图案。源脚本可离线重新生成全部 15 张新图标，旧有 V0.1 图标不修改。
图标全部为 32×32 RGBA PNG；透明外边至少 1px，使用最近邻缩放。thirst.png 与 water_drop.png 为同图别名，分别适配 HUD 及通用水分标识。
稳定名称：herb，fiber，berry，stone，firewood，rope，fishing_rod，herbal_wrap，grilled_fish，veggie_soup，berry_dish，water_drop，thirst，craft，cook。
已检查所有 PNG 模式、像素尺寸、alpha 外边（四周均透明），以及放大预览辨识度。实机 Godot 导入/界面由 UI 模块验收。

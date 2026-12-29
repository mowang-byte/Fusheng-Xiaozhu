# 《浮生小筑》V0.2 新场景独立素材

11 张 RGBA PNG，仅新增 V0.2 采集、制作、烹饪、钓鱼资源，不覆盖 V0.1 图片。

- herb.png 36×38：紫花草药丛，已采变体 depleted_herb.png。
- fiber.png 40×48：青绿竹纤维、嫩笋；已采变体 depleted_fiber.png。
- berry.png 44×42：深绿灌木和红浆果；已采变体 depleted_berry.png。
- stone.png 44×36：灰绿岩石断面；已采变体 depleted_stone.png。
- fishing.png 48×36：小木钓位、系绳木桩和独立水纹。
- workbench.png 64×50：木桌、木槌、手锯、木屑。
- stove.png 60×58：砖石灶炉、铸铁锅、炉火。

每张图片全透明背景、脚底锚点 bottom-center，保持 32 像素地图格和最近邻采样；耗尽状态原尺寸替换，日间/夜间颜色由世界照明控制。manifest.json 保存尺寸和说明。

来源：原创程序化像素绘制，Python/Pillow 生成源为 generate_v02_world.py。参考 A.png 的色彩、透视、国风氛围，但没有裁切、合成、重采样该参考图；无第三方图片素材。素材随本工程交付，无额外外部图片署名要求。

验证：逐张打开测试尺寸和 RGBA/alpha 0..255；以原草地图砖进行放大叠合检查，草药加强深色叶簇和紫花以区别草坪。此静态检查不是 Godot 实机截图。

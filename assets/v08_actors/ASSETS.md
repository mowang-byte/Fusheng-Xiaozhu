# V0.8 山庄管事原创立绘与图标
所有新增图像由 tools/make_v08_estate.py 使用 Pillow 原生像素绘制，参考项目 A 版深棕轮廓、暖木色和青绿布衣，不裁切概念图或下载第三方图案；旧 PNG 未覆盖。
- zhou.png 老周：灰发髻、银须、棕色长袍、青灰束带、手持地契卷轴；128×256，2列4行，每64×64，行 down/left/right/up，列 idle0/idle1（眨眼或袖带微动），脚底 (32,59)，阴影至 y61。
- zhou_portrait.png：64×64 铜木圆头像，使用同一原创角色像素放大并裁入圆框。
- assets/v08_ui/：estate_deed（地契）/farm（耕地）/lumber（林场）/coop（鸡舍）/mill（水磨）/steward（管事）/supply（原料）/warehouse（仓库）/autoship（转运）/upgrade（升级）均独立 32×32 RGBA，颜色和轮廓适合木框 UI。
- 已验证 8 张方向帧、1肖像、10图标的 RGBA/像素尺寸/透明边/稳定脚底/待机帧差异，并在 art-review/v08_asset_contact.png 逐件放大审查。该图是素材联排，不是真实游戏运行截图。

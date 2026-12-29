# V0.9 剧情 NPC 与日志原创像素资产
由 tools/make_v09_story_assets.py 使用 Pillow 原生独立像素绘制。依据用户 A 图与前版原创角色的国风暖棕/青绿/深描边色板；未裁概念图、下载第三方图或修改旧素材。
- storyteller.png 说书人：靛青文士帽和长衫、银须、金杏折扇。traveler.png 落日旅者：宽斗笠、玉青外衣、赭红围巾、背囊及手杖。
- 每张角色图集 128×256 RGBA，横2列×纵4行，每64×64格，方向行0下/1左/2右/3上，列0/1待机（眨眼或服饰/道具微动）。脚底 (32,59)，阴影 y61。
- storyteller_portrait.png、traveler_portrait.png 均64×64，独立铜木圆形头像。
- assets/v09_ui 7张独立 RGBA 32×32 PNG：storybook（剧情书）、journal（浮生日记）、chapters（叠章）、choices（双分支）、spring_water（山泉）、forgotten_letter（旧信）、traveler（落日行旅）。
- 已执行16角色帧/2肖像/7图标的尺寸、RGBA、透明边、脚底 y59 和帧差异检查，人工放大联排审查见 art-review/v09_asset_contact.png（素材联排非真实游戏运行截图）。

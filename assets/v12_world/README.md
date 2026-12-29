# V1.2 原创独立国风经营素材
使用 Python/Pillow 原生像素绘制，全部原创，未读取或采样 A.png 或其他第三方素材；随游戏项目许可。执行 `python assets/v12_world/generate_v12.py` 可确定性生成 assets/v12_world 28张及 assets/v12_ui 25张（含4张建设图标的 item_ 同图别名）。manifest.json 记录实际每张文件名、尺寸、alpha 和锚点、来源。

## 作物阶段
全部32×32独立透明底、bottom-center。五类 crop_radish / crop_rice / crop_lotus_root / crop_sweet_potato / crop_tea_leaf 各有 _seed、_seedling、_mature 三张。萝卜露白肩，水稻金穗，莲藕浮叶花苞和藕根，红薯匍匐叶与露薯，茶嫩绿较立体枝叶，阶段均实际不同。水稻、莲藕带少量垄间水面表现，与真实状态由引擎选择画面，不替换整个地图。两张可选 farm_rice_water / farm_lotus_water 是 32px 半透明水田覆盖图、top-left锚。

## 庭院景观
- build_moon_gate 64×72、2×1地面占位，透明通门、白墙灰瓦及径向石砖，foot底部中心。
- build_bamboo_screen 32×44、1×1，暖竹编格和节纹。
- build_stone_lantern 24×46、1×1，石柱与黄灯心。
- build_lotus_basin 64×56、2×2，青石盆、水面和莲花。
- 另外独立 market_rice_sack 32×36、market_basket 32×30、market_tea_crate 40×30，底部中心锚；可作市场摊位的小物，不表示库存数量。

## UI
五作物产物及五种子、七种加工品均独立32px RGBA图标：五种袋标签不同，七种工艺做成不同碗/盘/坛/茶包/杯以及切开的烤红薯。建设图标由各自产物原图以最近邻缩到28px内，居中摆放。底部锚只对世界素材，图标中心锚。

## 真实素材 QA
53文件以 Pillow 全部实际打开检查 RGBA、尺寸、alpha 范围（标准物件0..255，水田覆盖0..170）及非空内容；作物每类三个阶段逐字节不同。实际用旧湿耕地做底叠加 PNG 目检，见 art-review/v12_crop_stages.png；独立景观/市集及图标表见同目录另外两张。PNG 对比非游戏运行截图。实际挂接按世界和UI智能体验收。

## 第二轮实像素评审
实际32×32旧湿耕地单元叠图以及实际32×32独立种袋/产物图标对照，查看 art-review/v12_native_32px_check.png。逐类均可区分种、幼苗、成熟，且种袋图与实际收获图外形不重叠；茶、萝卜和红薯成熟叶色相近但白根、紫薯、独立茶梢的剪影清楚。新增四张独立市场静态展示：market_tea_drying 48×36、market_grain_mill 48×42、market_pickle_crate 42×36、market_bamboo_sign 32×46，bottom-center，原有资源不变。市集固定装饰不展示实际库存或加工进度。art-review/v12_market_processing_props.png 为原尺寸对照，非引擎截图。

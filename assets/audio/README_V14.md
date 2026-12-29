# V1.4 · 园林声景
独立原创新增 `amb_garden_basin.wav` 与 `visitor_bell.wav`。沿用本工程确定性程序合成流程，数学滤波噪声与单次陶铃非和声共鸣，无外部录音、引用旋律或样本，旧音乐与音效没有改动。

- Garden basin：24kHz / 16bit PCM / stereo / 20s。约 -18.00dBFS peak、-32.69dBFS RMS，首尾PCM逐声道完全相同。微风和极轻的水纹声，而非夸张机械喷泉。只在晴／阴、暖季、白日且真实后院至少有一个莲花水缸建筑时进入 Ambient 声景，拆除最后一个即淡回普通环境。
- Visitor bell：24kHz / 16bit PCM / mono / 0.82s。约 -18.00dBFS peak、-32.29dBFS RMS，单响陶铃，不构成曲调。仅在 Game 实际判定当天来客已到且未领回礼、玩家位于后院时轻响一次；同一来访ID重复进入不再响，刚邀请/未到/过期不会假装来客。回礼和主题奖使用既有成功音效。
- 跨声景继续使用1.25秒双声道层有界交叉淡变，暂停/独立 Ambient、SFX设置与旧音乐持续播放保持。新音量较轻，不抢主旋律。
- 可重建源：`tools/make_v14_audio.py`（依赖原 `make_v11_audio.py` 帮助函数和 NumPy、SciPy，随机种子固定140711，脚本只生成两份新资产）。

独立真实 Godot 音频验收见 `tests/test_v14_garden_audio.gd`。Dummy 驱动只证明音频流播放、切换和释放行为，不声称真实声卡、Windows和人的实际听感已验证。

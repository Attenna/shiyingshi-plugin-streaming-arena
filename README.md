# 演播室2 插件：streaming_arena（比赛场）

参考直播场景：180 秒倒计时、开局藏品 / 分队 / 干员、左侧 ID 栏、解说栏。
素材 / 字体 / 着色器全部自携带（约 24 MB）。

安装：把本仓库内容放到 `{exe}/mods/streaming_arena/`。

## CI

`.github/workflows/smoke.yml` 在 core `main` 与 `core-v2.0.0` 上各跑一次冒烟，断言
`[PluginManager] 插件已加载并启用: streaming_arena`。

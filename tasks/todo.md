# TODO

- [x] R1 建立 `work/game-run` 副本、BepInEx x86 运行环境与构建脚手架
- [x] R1 编译最小探针插件，实现 T01 加载判据（正例 + 禁用插件负例）
- [x] R1 验证 `MessageSystem.CodeProc_02` 可捕获三行文本，实现 T02 判据
- [x] R2 实现历史数据捕获与去重（含当前页补抓）
- [x] R2 实现独立历史 UI（F1 开关、滚动、字体）
- [x] R2 实现历史打开时的输入/主循环隔离与恢复（含关闭键防穿透）
- [x] R2 实现说话人名称映射（修复 GS2 speaker 0 语义）
- [x] R3 实测 GS2 中文对话、UI 开关、输入暂停/恢复与发布包安装/卸载
- [x] R3 生成便携 zip 发布包与 `.bat` 安装/卸载/卸载自删并实测（空格中文路径、共享 BepInEx、冲突、8062 文件树还原）
- [x] R3 更新 as-built SPEC / facts / plan
- [x] R3 按游戏默认键位避让：默认 F1 开关历史，Tab/Esc 保留游戏默认功能并复测
- [x] R4 预注册 F06/T06 并实现 InControl 手柄适配（Xbox 360 L3 开关、B 关闭、右摇杆/十字键滚动、LB/RB 翻页、关闭键抑制）
- [x] R4 手柄真机 renthuman 验收与 `tools/verify-gamepad.ps1`（F06：7/7 通过，日志 PASS）
- [x] R4 更新 as-built SPEC / facts / plan 并打包 v0.2.0
- [x] R5 修复 `???` 名牌发言在历史中缺少姓名行（F07/T07，`verify-speaker-names.ps1` PASS + renthuman 2/2）
- [x] R5 核对测试副本旧 `ToggleKey=Tab` 配置并重置为默认 F1（F1 renthuman 2/2）
- [x] R5 打包 v0.2.1（含 LICENSE）并提交/推送修复
- [ ] R3 后续 unmeasured：滚轮实测、GS1/GS3、英文/其他语言、skip/auto、部分页去重、跨存档 sidecar/选项（见 SPEC 第 4 节）

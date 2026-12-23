# Plan: PWAAT Dialogue History

gate: passed | mode=改造后做 | oracle=原版游戏只读目录（`Assembly-CSharp.dll` sha256 `8c419d19c86812497cabf9e29b2c87651156a2d705176dadbfec9b066747d15f`）+ `work/game-run` 副本 | criteria=tools/verify-loader.ps1; tools/verify-dialogue.ps1; tools/verify-history.ps1; tools/verify-gamepad.ps1; tools/verify-speaker-names.ps1; tools/verify-page-captures.ps1 | round=5 | status=done | date=2026-12-23

## 目标

实现《逆转裁判123：成步堂精选集》游戏内对话历史 MOD：BepInEx 5 x86 + HarmonyX 插件，捕获已完成的对话页（含当前页），按 `Tab` 打开独立历史覆盖层，滚轮/键盘滚动，历史打开时隔离游戏输入/主循环，关闭后恢复。发布形态按 `docs/distribution.md`：普通 zip + 纯文本自删 `.bat`，不写注册表、不做 setup。

## 可测性门

| test id | 覆盖 | 机器判据命令 | 正例 | 必 FAIL 负例 |
|---|---|---|---|---|
| T01 | F01 BepInEx 加载插件 | `powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-loader.ps1` | 游戏副本含正常插件，日志含 `[PWAATDialogueHistory] LOADED` 且进程存活 ≥8s | 同一副本将插件改名为 `.disabled` 后运行，日志不含 `LOADED`，脚本必须返回 FAIL |
| T02 | F02 对话页快照 | `powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-dialogue.ps1` | 驱动副本进入对话，日志含 `CAPTURE` 且 `captured_lines >= 1` | 使用禁用捕获的探针（或空 `line_list` 路径）运行，日志无有效 `CAPTURE`，脚本必须返回 FAIL |
| T03 | F03 历史覆盖层 | `powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-history.ps1` | renthuman 人工进对话并 Tab 打开/滚动/关闭，日志含 `UI_OPEN`、`UI_CLOSE` 且 `history_entries>=1` | 不按 Tab 的标题画面运行，日志无 `UI_OPEN`/`UI_CLOSE`，脚本必须返回 FAIL |
| T04 | F04 输入暂停/恢复 | 同 T03（人工 checklist + 日志顺序） | 历史打开时按推进键/点鼠标不翻页，关闭后对话可正常推进 | 不打开历史或禁用 input patch 时，按键/点击导致翻页，人工 checklist 必须不通过 |
| T05 | F05 默认键位避让 | `tools/verify-history.ps1` + renthuman checklist | F1 打开/关闭历史；F1/Esc 关闭无游戏菜单；关闭历史后 Tab 打开游戏法庭记录 | 未按 F1 时无 UI_OPEN；或关闭历史后 Tab 被模组拦截，人工 checklist 必须不通过 |
| T06 | F06 手柄适配 | `powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-gamepad.ps1` + renthuman checklist | Xbox 360 手柄 L3 开关历史（日志含 `UI_OPEN/UI_CLOSE source=gamepad`），B 关闭，右摇杆/十字键/LB/RB 滚动，A 不推进且关闭后 A 继续推进 | 未用手柄操作时无 `source=gamepad` 日志，脚本必须 FAIL；或人工 checklist 不通过 |
| T07 | F07 `???` 名牌发言姓名 | `powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-speaker-names.ps1` + renthuman checklist | 5 个 `???` 条目四语言 Lookup 均为 `???`，隐藏名牌仍为空，普通姓名不变；游戏历史显示金色 `???` 姓名行 | 修复前表为空，脚本 FAIL（实测 20 项）；或人工 checklist 不通过 |
| T08 | F08 页尾命令 46/21/69 对话捕获 | `powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-page-captures.ps1 -LogPath <log>` + renthuman checklist | 日志出现 `GS2/...\|267\|46547 lines=1 chars=16 speaker=汤米` 且后接 `\|267\|46565`；GS1 开场 code46 自动页捕获；人工历史正常 | 修复前原版日志缺 46547，脚本 FAIL（实测）；或人工 checklist 不通过 |

负例在实现正确后仍保持长期可区分（测试通过“禁用/替换插件”而非依赖未实现功能制造失败）。验证命令和产物放在 `work/`（gitignored），最终实现后再决定是否将发布打包脚本入库。

## 范围（MVP）

1. 构建项目：`src/PWAATDialogueHistory/` C# 插件工程，引用游戏 `PWAAT_Data\Managed\` 程序集与 BepInEx x86 核心（不把游戏 DLL 提交进仓库）。
2. 捕获：Harmony Prefix `MessageSystem.CodeProc_02`，在页面等待态快照 `messageBoardCtrl.line_list` 的非空行、speaker sprite 状态、`mdt_path`/`now_no`/`mdt_index` 用于去重；打开历史时补抓当前进行中的尾页。
3. 历史数据：内存环形缓冲（上限可配置，默认约 200 页/15000 字符级），按页面/场景边界清理；不写存档格式。
4. UI：独立 Canvas + CanvasScaler（1920×1080 参考）、半透明底、`ScrollRect`/`RectMask2D`、单 `Text` 渲染，复用游戏字体；显示说话人名称文本（按 sprite 索引映射，遵循 `in_name_no==0` 隐藏规则）。
5. 输入：键盘默认 F1、手柄 L3 开关历史，Esc/手柄 B 关闭；历史打开时通过 Harmony 拦截 `GSMain.MainLoop` 与 `padCtrl.GetKey/GetKeyDown/GetKeyUp`，禁用/屏蔽鼠标触摸/手柄输入查询，关闭时 `TouchReset()` 恢复；滚轮按像素滚动，方向键/PageUp/PageDown 滚动，手柄右摇杆/十字键/LB/RB 滚动翻页。
6. 发布打包：按 `docs/distribution.md` 生成 `PWAAT-DialogueHistory-vX.Y.Z.zip`、`PWAAT-DialogueHistory.bat`、`README.txt`、`SHA256SUMS.txt`；不修改游戏原文件与存档。
7. 手柄适配：复用游戏 InControl `InputManager.ActiveDevice`，Xbox 360 `L3` 开关历史、`B` 关闭、右摇杆/十字键滚动、`LB`/`RB` 翻页；手柄输入同样受历史覆盖层隔离，关闭键抑制延续至控件释放并覆盖至少 2 帧/0.1 秒。

## 非目标（本阶段）

- 不改 `Assembly-CSharp.dll`，不跟随 DONOKO 直接替换 DLL 的路线。
- 不做注册表/setup/系统安装项。
- 不先做跨存档 sidecar 持久化与未选选项记录（留作后续 phase，回流条件：MVP 验证通过且用户要求）。

## 变更记录

- 2026-12-21：建立 MVP 计划与 T01/T02 可测性门；依据 F01/F02 预注册。
- 2026-12-21：F01（BepInEx 加载）与 F02（CodeProc_02 捕获）已证（行为），进入 R2 实现；`work/game-run` 实测存档被游戏启动改写，测试后须从 `work/backup/systemdata.orig` 恢复并核对 sha256。
- 2026-12-21：预注册 F03/F04（历史 UI 与输入暂停），新增 T03/T04 人工 lane 判据；开始编写生产插件。
- 2026-12-21：R2/R3 完成 MVP：实现 BepInEx 插件、历史 UI、输入隔离（修复 Tab/Esc 关闭后穿透打开法庭记录/暂停菜单：关闭后抑制至按键释放并覆盖 0.1s/至少 2 帧，同时补 `suppressKey`）、便携 zip + 自删 `.bat`；真实副本安装/卸载后 8062 文件树完全还原，存档已从备份恢复；未测项（滚动实测、GS1/GS3、英文、skip/auto、部分页去重）登记在 `docs/SPEC-8c419d19-dialogue-history.md`。
- 2026-12-21：用户指出 README 未核对游戏默认键位。查证默认 `Tab`=`法庭记录`（KeyType.R）、`Escape`=`设置/暂停菜单`（KeyType.Start）、`F1` 未绑定；预注册 F05/T05，准备将 MOD 默认 `ToggleKey` 从 `Tab` 改为 `F1` 并复测。
- 2026-12-21：将默认 `ToggleKey` 改为 `F1`，同步覆盖层提示、安装器提示、README/打包 README；重新打包（zip 614351 bytes，sha256 `19145cab...`）；renthuman 在打包安装副本验收 F05 5/5 通过，`verify-history.ps1` 4/4 PASS；卸载后 8062 文件树与原版一致，存档已恢复。
- 2026-12-21：用户要求增加手柄适配；预注册 F06/T06，引用 `Assembly-CSharp-firstpass.dll` 的 InControl 实现 L3 开关、B 关闭、右摇杆/十字键/LB/RB 滚动及手柄输入抑制；版本升到 v0.2.0；待 Xbox 360 手柄真机 renthuman 验收。
- 2026-12-21：Xbox 360 手柄真机 renthuman 验收 7/7 通过（L3 开关、B 关闭无穿透、A 不推进、右摇杆/十字键/LB/RB 滚动、关闭后 A 推进）；`verify-gamepad.ps1`：`gamepad_open=6 gamepad_close=6 history_entries=9 ordered=True PASS`；`verify-history.ps1`/`verify-dialogue.ps1` PASS；负例纯键盘日志 FAIL；F06 升为已证（行为）；打包 v0.2.0（602337 bytes，sha256 `5a4739f941da6f0b7a7b55ca0b4cf50399b5f36145b59740bab3fff42248a9e2`），SHA256SUMS 全部 OK；存档保持基线。
- 2026-12-21：用户截图报告 `???` 名牌发言在 HISTORY 缺少姓名行；预注册 F07/T07；发现 `SpeakerNameTable` 将 5 个 `???` 条目转为空字符串；新增 `tools/verify-speaker-names.ps1`（修复前 FAIL 20 项），恢复 5 个条目为 `"???"` 后 PASS；在 `work/game-run` renthuman 人工验收 2/2（GS1 中文流程）确认历史显示金色 `???` 且其他姓名正常；重置测试副本旧 `ToggleKey=Tab` 配置为默认 F1，复测 F1 开关 2/2；版本升至 v0.2.1，待重新打包。
- 2026-12-23：用户截图报告 HISTORY 缺失“汤米：如果老兄你能说出什么有趣的话……”一段；预注册 F08/T08；解密 `sc2_0_text_s.mdt` 定位 46547 opcode=46（`CodeProc_2e`），确认 `CodeProc_02` 唯一捕获点漏掉 `CodeProc_2e`/`CodeProc_15`；新增共享 `PageCapture` Prefix 并补丁 `CodeProc_2e`/`CodeProc_15`；`verify-page-captures.ps1` 修复前 FAIL、修复后 PASS；`work/game-run` renthuman GS1 开场 code46 捕获 6 页且 2/2 通过，回放 GS2 场景日志补出 `267|46547` 并人工 2/2 通过；存档已恢复且哈希不变；打包 v0.2.2（604876 bytes，sha256 `354d7156a5f29d9828fc41bb405590c8045e23c368cecea7ebe3895b78c07d5a`）。

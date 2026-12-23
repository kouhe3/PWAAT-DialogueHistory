# As-built SPEC：游戏内对话历史 MOD

> 基座：仓库尚无 commit；按 oracle 指纹取 `Assembly-CSharp.dll` sha256 前 9 位 `8c419d19`（完整 `8c419d19c86812497cabf9e29b2c87651156a2d705176dadbfec9b066747d15f`）。
> 本文件只记录已证事实与不可判项；实现目标见 `tasks/plan.md`，分发方案见 `docs/distribution.md`。

## 1. 定义域

- 插件源码：`src/PWAATDialogueHistory/Plugin.cs`、`DialogueHistoryStore.cs`、`HistoryOverlay.cs`、`Patches.cs`、`SpeakerNameTable.cs`、`GamepadInput.cs`。
- 构建/验证：`tools/build.ps1`、`tools/verify-loader.ps1`、`tools/verify-dialogue.ps1`、`tools/verify-history.ps1`、`tools/verify-gamepad.ps1`、`tools/verify-speaker-names.ps1`、`tools/verify-page-captures.ps1`、`tools/pack.ps1`。
- 分发：`packaging/PWAAT-DialogueHistory.bat`、`packaging/README.txt`。
- Oracle：原版游戏目录 `C:\GEIMU\Phoenix Wright - Ace Attorney Trilogy`（只读，`Assembly-CSharp.dll` = `8c419d19...`、`version.dll` = `5945185a...`）；测试副本 `work/game-run`、`work/game-package-test`。
- 游戏运行环境：Unity 2017.4.8f1 x86 + BepInEx 5.4.23.5 x86 + HarmonyX。
- 默认键位：MOD 键盘 `ToggleKey = F1`、手柄 `L3` 开关，`Esc`/手柄 `B` 在历史打开时关闭；原版 `Tab = 法庭记录`（`KeyType.R`/`ITEM_RECORD`）、`Escape = 设置/暂停菜单`（`KeyType.Start`/`ITEM_OPTION`）、`Return = 决定`、`Backspace = 取消`。历史关闭时 Tab/Esc 仍归游戏；F1 未被原版默认绑定，手柄 `LeftStickButton` 对应原版 `KeyType.StickL`（默认表为空）。

## 2. 可复现现状

| 项目 | 命令 | 实测结果 |
|---|---|---|
| 插件加载 | `tools/verify-loader.ps1 -GameDir work/game-run` | `log_exists=True chainloader_started=True loaded=True patched=True process_alive_after_8s=True` → PASS（exit 0） |
| 加载负例 | `tools/verify-loader.ps1 -GameDir work/game-run -DisablePlugin` | `loaded=False patched=False` → FAIL（exit 1） |
| 对话页捕获 | `tools/verify-dialogue.ps1 -GameDir work/game-package-test` | `captures=2 valid_captures=2` → PASS；探针 run 曾捕获 GS2 5 页（含 1–2 行中文、说话人成步堂/真宵）；2 行/25 字为最大实测页 |
| 捕获负例（标题画面） | `tools/verify-dialogue.ps1 -GameDir work/game-run` | `captures=0 valid_captures=0` → FAIL（exit 1） |
| 历史覆盖层 | `tools/verify-history.ps1 -GameDir work/game-package-test` | F1 默认键验收：`ui_open=4 ui_close=4 history_entries=11 ordered=True` → PASS；renthuman `checked_all=1 checklist="1,1,1,1,1"` |
| 历史负例（标题画面） | `tools/verify-history.ps1 -GameDir work/game-run` | `ui_open=0 ui_close=0` → FAIL（exit 1） |
| 输入隔离/恢复 | renthuman 最终验收（打包安装副本） | `status=done checked_all=1 checklist="1,1,1,1,1"`：打开时回车/点击不推进；F1/Esc 关闭不打开法庭记录/暂停菜单；关闭后回车可推进 |
| 默认键位避让 | renthuman（打包安装副本，配置 `ToggleKey = F1`） | `checked_all=1 checklist="1,1,1,1,1"`：F1 开/关历史无游戏菜单；历史中 Esc 关闭无菜单；历史关闭后 Tab 打开法庭记录、Esc 打开游戏设置/暂停菜单 |
| 手柄适配（Xbox 360） | renthuman（`work/game-run`，v0.2.0 源码构建）+ `tools/verify-gamepad.ps1` | `state=done status=done checked_all=1 checklist="1,1,1,1,1,1,1"`：L3 打开、A 不推进底层、右摇杆/十字键滚动、LB/RB 翻页、B 关闭无菜单、L3 再开/关、关闭后 A 推进；日志 `gamepad_open=6 gamepad_close=6 history_entries=9 ordered=True` → PASS |
| 手柄负例（无手柄手势） | `tools/verify-gamepad.ps1 -LogPath work\logs\package-f1-positive.log` | `gamepad_open=0 gamepad_close=0 history_entries=0 ordered=False` → FAIL（exit 1） |
| `???` 名牌发言姓名 | `tools/verify-speaker-names.ps1` + renthuman（`work/game-run`，GS1 中文） | 修复前 FAIL 20 项；修复后 `PASS=sprite_table_has_question_names&&hidden_name_still_empty&&known_names_preserved`；renthuman `status=done checked_all=1 checklist="1,1"`，历史显示金色 `???` 行且其他姓名正常；日志 `speaker=???` 捕获 16 次 |
| 页尾命令 46/21/69 对话页捕获 | `tools/verify-page-captures.ps1 -LogPath work\logs\f08-loop-human.log` + renthuman（`work/game-run`） | 修复前原版日志 `expected_key_present=False` FAIL；修复后 `expected_key_present=True next_key_present=True ordered=True` PASS：新增 `GS2/scenario/sc2_0_text_s.mdt\|267\|46547 lines=1 chars=16 speaker=汤米` 且紧接 `\|267\|46565 lines=1 chars=6`；renthuman GS1 开场 `checklist="1,1"`，日志含 6 个 code46 页 `GS1/scenario/sc0_text_s.mdt\|128\|73/151/203/257/304/350`；测试后存档保持 `4d36454e...` |
| 打包 | `tools/pack.ps1 -Version 0.1.0` | `PWAAT-DialogueHistory-v0.1.0.zip` 614351 bytes，sha256 `19145cab1544a6d6256abb8dda5a57c35ce213efb6e30e4e4db48fefb843c71e`；stage `sha256sum -c SHA256SUMS.txt` 全部 OK |
| 打包（v0.2.0 手柄版） | `tools/pack.ps1 -Version 0.2.0` | `PWAAT-DialogueHistory-v0.2.0.zip` 602337 bytes，sha256 `5a4739f941da6f0b7a7b55ca0b4cf50399b5f36145b59740bab3fff42248a9e2`；stage `sha256sum -c SHA256SUMS.txt` 全部 OK |
| 打包（v0.2.1 姓名修复版） | `tools/pack.ps1 -Version 0.2.1` | `PWAAT-DialogueHistory-v0.2.1.zip` 604727 bytes，sha256 `d76736c977d35bfab963a6e24db17fdc7505a7a457097dafda8f81f087a69b35`；stage `sha256sum -c SHA256SUMS.txt` 全部 OK |
| 打包（v0.2.2 页面捕获修复版） | `tools/pack.ps1 -Version 0.2.2` | `PWAAT-DialogueHistory-v0.2.2.zip` 604876 bytes，sha256 `354d7156a5f29d9828fc41bb405590c8045e23c368cecea7ebe3895b78c07d5a`；stage `sha256sum -c SHA256SUMS.txt` 全部 OK |
| 安装/卸载（真实副本） | 解压 zip → `call PWAAT-DialogueHistory.bat` → 测试 → `call PWAAT-DialogueHistory.bat --uninstall` | 安装后 `payload/` 删除、插件加载 LOADED；卸载后副本与原版游戏目录 8062 个文件路径/大小/sha256 完全一致；`.bat` 自删 |
| 安装/卸载边界（dummy 目录） | 空格/中文路径、已有共享 BepInEx + 其他插件、winhttp 冲突 | 空格/中文路径成功；共享安装只复制插件且卸载保留其他插件/核心/winhttp；冲突时零改动并报错 |
| 原始资源不变 | 对比 `work/backup/systemdata.orig` 与原始 DLL | 测试后恢复存档 sha256 `7622fcd75d44d448cee0c2f1be0a5db7d77aaa20e7fb5ad662d46cd465c8e48d`；原版 `Assembly-CSharp.dll` `8c419d19...`、`version.dll` `5945185a...` 未变 |

## 3. 判据

| lane | 判据形态 | 规模 | fact id |
|---|---|---|---|
| T01 加载 | 判定（日志标记 + 进程存活） | 正例 1 / 负例 1（禁用插件） | F01 |
| T02 对话捕获 | 判定（固定人工输入 + 日志 `CAPTURE lines>=1`） | 正例 1（多页捕获）/ 负例 1（标题画面 0 捕获） | F02 |
| T03 历史覆盖层 | 判定（固定人工输入 + 日志 `UI_OPEN/UI_CLOSE` + 截图/ checklist） | 正例 1 / 负例 1（标题画面无标记） | F03 |
| T04 输入暂停/恢复 | 人工 checklist 5 项 + 日志事件顺序 | 正例 1（5/5 勾选）/ 未见失败负例（缺 input patch 时 checklist 应不通过） | F04 |
| T05 默认键位避让 | 人工 checklist 5 项 + 日志 `UI_OPEN/UI_CLOSE` | 正例 1（5/5 勾选，F1 开关/Esc 关闭/Tab 归游戏） | F05 |
| T06 手柄适配 | 判定（日志 `UI_OPEN/UI_CLOSE source=gamepad` + 顺序）+ renthuman checklist 7 项 | 正例 1（7/7 勾选，gamepad_open=6/gamepad_close=6）；负例 1（无 gamepad 日志，FAIL） | F06 |
| T07 `???` 姓名修复 | 判定（`SpeakerNameTable.Lookup` 断言）+ renthuman checklist 2 项 | 正例 1（修复后 PASS，renthuman 2/2）；负例 1（修复前表为空，FAIL 20 项） | F07 |
| T08 页面命令 46/21/69 捕获 | 判定（日志含指定 CAPTURE key + 顺序）+ renthuman checklist 2 项 | 正例 1（修复后日志 PASS，GS1 开场 code46 捕获 6 页，人工 2/2）；负例 1（修复前原版日志缺 46547，FAIL） | F08 |

## 4. 不可判项与回流条件

| 未判项 | 当前状态 | 回流条件 |
|---|---|---|
| 滚轮/方向键滚动在游戏内实际位移 | `unmeasured`（代码实现；最终 renthuman checklist 未单独勾选滚动） | 增加固定人工 lane：历史条目溢出屏幕，滚动后用截图/人工确认首尾内容；或注入合成输入测试 `HandleScrollInput` |
| GS3 运行时捕获与名称映射 | `unmeasured`（GS1/GS2 中文已实测；GS3 映射表按 `sprite_no_` 逻辑实现） | 用 renthuman 在 GS3 进入对话并检查 `CAPTURE speaker=` 与画面 |
| 英文/日文/其他语言、skip/auto、选项记录、跨存档 sidecar | `unmeasured` / 非 MVP | 每项固定输入 + 日志/截图判据后再入台账 |
| 部分页去重（`IsPartial` 在慢速逐字/循环脚本下） | `unmeasured` | 构造逐字显示中打开历史再关闭的固定序列 + 日志唯一性断言 |
| `CodeProc_15`（opcode 21/69）调查描述/证言页专项实机捕获 | `unmeasured`（Prefix 已随 `PATCHED` 装载；解密脚本确认场景内有 95 个 code21 页；本轮实机日志只命中 opcode 46 页） | 在调查描述或法庭证言 code21 页触发后检查日志出现对应 `CAPTURE key=...\|mdt_index` 且历史显示该行 |
| 安装器在非 Windows/受限 PATH/无 PowerShell 的场景 | 未判 | 目标环境说明或补兼容性测试 |

## 5. 失效条件

- 游戏更新导致 `PWAAT_Data\Managed\Assembly-CSharp.dll` sha256 变化，或 `MessageSystem.CodeProc_02`、`GSMain.MainLoop`、`padCtrl.GetKey*`、`InputCtrl.GetKey*`、`messageBoardCtrl.line_list` / `sprite_name` 签名/字段变化；`Assembly-CSharp-firstpass.dll` 的 InControl `InputManager.ActiveDevice`/`InputControlType`/`InputDevice` 控键接口变化。
- BepInEx x86 包版本或 sha256 改变（当前固定 `37651c79e40d6f909572a4f461ac25350bb3ef8fe7fbd29f1aa8791a33b84c82`）。
- 游戏 UI 字体/Canvas 缩放行为、或 Windows `cmd.exe` 批处理/自删行为变化。

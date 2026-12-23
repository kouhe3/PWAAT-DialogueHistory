# PWAAT Dialogue History

《逆转裁判123：成步堂精选集》（Phoenix Wright: Ace Attorney Trilogy，PC 版）的游戏内对话历史 MOD。

不替换 `Assembly-CSharp.dll`，不写注册表，不需要管理员权限；以普通 zip + 纯文本 `.bat` 安装/卸载。

> 当前为 v0.2.2。已在 GS1/GS2 中文流程上完成键鼠与 Xbox 360 手柄运行期验收；v0.2.2 修复页尾命令 46（自动翻页）等对白页在历史中缺失的问题，并补抓 21/69 循环页。未判项（GS3、英文、skip/auto、鼠标滚轮位移实测、opcode 21/69 专项实机捕获等）见 [`docs/SPEC-8c419d19-dialogue-history.md`](docs/SPEC-8c419d19-dialogue-history.md)。

## 截图

![游戏内对话历史覆盖层](docs/images/history-overlay.png)

## 功能

- 按 `F1` 打开/关闭对话历史覆盖层，`Esc` 在历史打开时关闭。
- 支持手柄（复用游戏 InControl）：`L3` 打开/关闭历史，`B` 在历史打开时关闭；右摇杆/十字键、`LB`/`RB` 滚动与翻页。
- 自动捕获已完成的对话页；打开历史时补抓当前进行中的页面。
- 显示说话人名称（复用原游戏 `sprite_name` 映射，遵循隐藏名牌规则）。
- 支持滚轮、方向键、`W`/`S`、`PageUp`/`PageDown`、`Home`/`End` 滚动，以及手柄右摇杆/十字键和 `LB`/`RB` 翻页。
- 历史打开时暂停 `GSMain.MainLoop` 并拦截键盘/鼠标/触摸/手柄输入，关闭后恢复；关闭键 `F1`/`Esc`/手柄 `L3`/`B` 不会穿透打开法庭记录、暂停菜单或触发游戏取消。
- 历史仅保存在内存中，切换到新章节时清空；不修改游戏存档。

## 键位

原版游戏的默认键盘键位（`padCtrl.default_key_type_` / `optionKeyConfigButton.RetunText()`）：

| 键 | 游戏默认动作 |
|---|---|
| `Return` | 决定 / 推进对话 |
| `Backspace` | 取消 |
| `Tab` | 法庭记录（`KeyType.R` → `ITEM_RECORD`） |
| `Escape` | 设置 / 暂停菜单（`KeyType.Start` → `ITEM_OPTION`） |

MOD 默认使用未被原版默认绑定的 `F1` 开关历史，避免抢占 `Tab` 的法庭记录和 `Escape` 的设置菜单：

- `F1`：打开 / 关闭对话历史。
- `Esc`：历史打开时关闭历史；历史关闭时仍打开游戏原本的设置/暂停菜单。
- 历史关闭时，`Tab` / `Esc` 仍按游戏默认行为工作。
- 可通过配置 `General.ToggleKey` 改成其他 `KeyCode` 名称。

手柄（Xbox 360 / XInput，沿用游戏 InControl `InputManager.ActiveDevice`）：

| 手柄输入 | 行为 |
|---|---|
| `L3`（左摇杆按下，`LeftStickButton`） | 打开 / 关闭对话历史（原版手柄剧情默认动作未绑定 `KeyType.StickL`） |
| `B`（`Action2`） | 历史打开时关闭历史 |
| 右摇杆上下 | 连续滚动历史 |
| 十字键上 / 下 | 单步滚动（按住连发） |
| `LB` / `RB` | 上 / 下翻页 |

历史打开时按手柄 `A`、十字键或摇杆不会推进底层对话；用 `B` 或 `L3` 关闭后，抑制会持续到关闭键释放并覆盖至少 2 帧/0.1 秒，再恢复游戏手柄输入。

## 安装

1. 退出游戏。
2. 下载发布 zip 并解压到游戏根目录，使 `PWAAT-DialogueHistory.bat` 与 `PWAAT.exe` 位于同一目录。
3. 双击 `PWAAT-DialogueHistory.bat`，看到 `Installed PWAAT Dialogue History.` 即可启动游戏。

安装器是普通可读批处理脚本，payload 为 BepInEx 5.4.23.5 x86 核心与本插件 DLL。如果游戏已存在可用的 BepInEx，安装器只复制 `BepInEx\plugins\PWAATDialogueHistory.dll`，不覆盖已有核心和其他插件。

## 卸载

- 双击游戏根目录的 `PWAAT-DialogueHistory.bat`，按提示输入 `Y` 确认。
- 或运行：`PWAAT-DialogueHistory.bat --uninstall`。

卸载器按安装清单删除本 MOD 创建的文件；存在其他插件或共享 BepInEx 时保留 loader/核心；不触碰游戏原文件与存档。完成后 `.bat` 会延迟自删。

分发细节见 [`docs/distribution.md`](docs/distribution.md)。

## 配置

首次运行后生成 `BepInEx\config\com.pwaat.dialoguehistory.cfg`：

| 配置项 | 默认值 | 说明 |
|---|---|---|
| `General.ToggleKey` | `F1` | 键盘打开/关闭历史的 `KeyCode` 名称（原版默认 Tab/Esc 已被占用；手柄映射固定） |
| `History.MaxEntries` | `200` | 内存中最多保留的对话页数 |
| `History.MaxChars` | `30000` | 历史正文最大字符数 |
| `UI.FontSize` | `34` | 历史正文字号 |
| `UI.BackgroundOpacity` | `0.88` | 覆盖层背景不透明度（0–1） |

## 构建

依赖本机 Windows、.NET Framework `csc.exe`、原版游戏 Managed 程序集（只读引用）与 BepInEx 5.4.23.5 x86 核心目录。

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/build.ps1 `
  -GameDir 'C:\GEIMU\Phoenix Wright - Ace Attorney Trilogy' `
  -BepInExCoreDir 'work\game-run\BepInEx\core'
```

输出：`work\build\PWAATDialogueHistory.dll`。

打包发布 zip（会校验 BepInEx zip 的固定 sha256）：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pack.ps1 -Version 0.2.2
```

输出：`work\dist\PWAAT-DialogueHistory-v0.2.2.zip`（`work/` 被 gitignore）。

## 验证

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-loader.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-dialogue.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-history.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-gamepad.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-speaker-names.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify-page-captures.ps1
```

- `verify-loader.ps1`：启动 `work/game-run` 副本，检查 BepInEx 日志中插件 `LOADED` 标记与进程存活；`-DisablePlugin` 为必 FAIL 负例。
- `verify-dialogue.ps1`：检查日志中 `CAPTURE` 记录及非空行数。
- `verify-history.ps1`：检查日志中 `UI_OPEN`/`UI_CLOSE` 与历史条目数。
- `verify-gamepad.ps1`：检查日志中手柄来源的 `UI_OPEN`/`UI_CLOSE`（`source=gamepad`）与顺序。
- `verify-speaker-names.ps1`：编译并运行 `SpeakerNameTable` 断言，检查 `???` 名牌映射、隐藏名牌和普通姓名未被破坏。
- `verify-page-captures.ps1`：检查日志中是否捕获截图缺失的 `GS2/scenario/sc2_0_text_s.mdt|267|46547` 页面及紧随其后的页面。

历史界面显示、输入隔离与关闭键修复另由人工 lane（renthuman）在打包安装副本上验收，记录见 [`docs/facts.md`](docs/facts.md) 与 [`docs/SPEC-8c419d19-dialogue-history.md`](docs/SPEC-8c419d19-dialogue-history.md)。

## 仓库结构

```text
src/PWAATDialogueHistory/   插件源码（C# / HarmonyX）
packaging/                  用户侧 zip 内容：.bat 安装/卸载器、README.txt
tools/                      构建、打包、日志验证脚本
docs/                       分发方案、台账 facts、as-built SPEC、face-spaghetti 配置
tasks/                      MVP 计划与 todo
LICENSE                     混合许可证（原创代码 MIT + 游戏资产 CAPCOM 版权声明）
work/                       一次性测试副本/构建产物（gitignored）
```

## 安全与测试隔离

- 原版游戏安装目录只作为只读 oracle；运行测试使用 `work/game-run`、`work/game-package-test` 副本。
- 游戏存档位于 `%APPDATA%\GSE Saves\787480\remote\systemdata`；测试前备份，测试后恢复并核对 sha256。
- 不修改原版 `version.dll`（Goldberg）、`PWAAT.exe` 或 `Assembly-CSharp.dll`。

## 第三方组件与致谢

- [BepInEx](https://github.com/BepInEx/BepInEx) 5.4.23.5 x86（含 HarmonyX），LGPL-2.1。
- 说话人名称映射参考社区 MOD DONOKO 的 `name.csv`，并修正了隐藏名牌规则（`in_name_no == 0`）。

## 许可证

本项目采用混合许可证，完整条款见 [`LICENSE`](LICENSE)：

- **原创代码**（`src/PWAATDialogueHistory/`、`tools/`、`packaging/` 中的自有源码与脚本）：MIT License，Copyright (c) 2026 kouhe3。
- **游戏资产与游戏内容**（角色、姓名、对话、图像、音频、商标等）：继承游戏版权声明 `©CAPCOM CO., LTD. 2014, 2019 ALL RIGHTS RESERVED.`，不适用 MIT License；本项目为非官方 MOD，与 CAPCOM CO., LTD. 无关联。
- **第三方组件**：BepInEx 5.4.23.5 x86 等遵循各自许可证（BepInEx 为 LGPL-2.1），不在本项目 MIT 授权范围内。

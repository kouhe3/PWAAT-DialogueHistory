PWAAT Dialogue History v0.2.2
《逆转裁判123：成步堂精选集》游戏内对话历史 MOD

功能
- 游戏中按 F1 或手柄 L3 打开/关闭对话历史覆盖层；Esc 或手柄 B 在历史打开时关闭历史。
- 滚轮、方向键、W/S、PageUp/PageDown、Home/End 滚动历史；手柄右摇杆/十字键滚动，LB/RB 翻页。
- 历史打开期间暂停游戏主循环并隔离键盘/鼠标/触摸/手柄输入，关闭后恢复。
- 当前章节内自动记录对话页（含说话人名称文本）；打开历史时补抓当前页。
- 修复页尾命令 46（自动翻页）与 21/69（调查描述/证言循环页）对白页的漏记。
- 历史数据仅保存在内存中，不写入游戏存档；切换到新章节时清空。

安装（不需要管理员权限，不写注册表）
1. 退出游戏。
2. 把压缩包里的全部文件解压到游戏根目录。
   PWAAT-DialogueHistory.bat 和 PWAAT.exe 必须在同一目录。
3. 双击 PWAAT-DialogueHistory.bat。
4. 看到 "Installed PWAAT Dialogue History." 后启动游戏。

如果游戏里已经有其他 BepInEx 插件，安装器只复制
BepInEx\plugins\PWAATDialogueHistory.dll，不覆盖已有核心和其他插件。

卸载
- 双击 PWAAT-DialogueHistory.bat，按提示输入 Y 确认。
- 或运行 PWAAT-DialogueHistory.bat --uninstall。
- 卸载器只删除安装清单中本 MOD 创建的文件；若存在其他插件或共享 BepInEx，
  会保留共享 loader/核心。最后自动删除 PWAAT-DialogueHistory.bat 自身。
- 不会修改或删除游戏存档。
  （存档位置：%APPDATA%\GSE Saves\787480\remote\systemdata）

配置
首次运行后生成：BepInEx\config\com.pwaat.dialoguehistory.cfg
可调整 ToggleKey（键盘）、MaxEntries、MaxChars、FontSize、BackgroundOpacity；手柄映射固定。

默认键位说明
- 游戏默认：Tab = 法庭记录，Esc = 设置/暂停菜单，Return = 决定/推进，Backspace = 取消。
- 本 MOD 默认：F1 = 打开/关闭对话历史；Esc = 历史打开时关闭历史。
- 历史关闭时，Tab/Esc 仍由游戏处理。需要改键请修改 ToggleKey（KeyCode 名称）。
- 手柄（Xbox 360/XInput）：L3 = 打开/关闭历史；B = 历史打开时关闭；右摇杆上下 = 连续滚动；
  十字键上/下 = 单步滚动；LB/RB = 上/下翻页。

文件审计
- 本包是普通 zip，包含纯文本批处理脚本和可逐个检查的 payload 文件。
- SHA256SUMS.txt 列出除自身外所有文件的 SHA256（sha256sum 格式）。
- 无内嵌 base64、无编码 PowerShell 命令、无注册表写入、无 MSI/setup。

第三方组件与致谢
- BepInEx 5.4.23.5 x86（含 HarmonyX），LGPL-2.1：
  https://github.com/BepInEx/BepInEx
- 说话人名称映射参考社区 MOD DONOKO 的 name.csv 并做了隐藏名牌规则修正。

许可证
- 本项目采用混合许可证（完整条款见包内 LICENSE）：
  - 原创代码使用 MIT License，Copyright (c) 2026 kouhe3。
  - 游戏资产与游戏内容继承游戏版权声明：
    ©CAPCOM CO., LTD. 2014, 2019 ALL RIGHTS RESERVED.
    不适用 MIT License；本项目为非官方 MOD，与 CAPCOM CO., LTD. 无关联。
  - 第三方组件（如 BepInEx 5.4.23.5 x86，LGPL-2.1）遵循各自许可证。

限制（MVP）
- 历史按章节保存在内存中，不跨存档/重启持久化。
- 手柄映射固定为 L3 开关、B 关闭、右摇杆/十字键滚动、LB/RB 翻页（不抢占原版剧情手柄默认键）。

# 分发方案：便携 zip + 自删批处理

状态：已批准（2026-12-21），待实现。

游戏本身是 portable 的，MOD 也保持 portable：不写注册表、不做 setup、不生成 Windows“已安装的应用”条目或开始菜单快捷方式，不要求管理员权限。

## 不变量

- 不修改游戏原有的 `PWAAT.exe`、`PWAAT_Data\Managed\Assembly-CSharp.dll`、`version.dll`（Goldberg）。
- 不触碰存档目录 `%APPDATA%\GSE Saves\787480\remote\systemdata`。
- 脚本和负载全部在普通 zip 中可见、可审计；脚本内不嵌入 base64 或编码负载。
- 不覆盖未知文件；发现已有 BepInEx 或冲突文件时只做明确允许的共享安装，否则中止并提示。
- 所有路径操作相对游戏根目录（`PWAAT.exe` 所在目录），不依赖当前工作目录。

## 发布包结构

发布物：`PWAAT-DialogueHistory-vX.Y.Z.zip`，内容直接放在 zip 根目录，玩家解压到游戏根目录（与 `PWAAT.exe` 同级）。

```text
PWAAT-DialogueHistory-vX.Y.Z.zip
├─ README.txt
├─ LICENSE
├─ SHA256SUMS.txt
├─ PWAAT-DialogueHistory.bat
└─ payload/
   ├─ winhttp.dll
   ├─ doorstop_config.ini
   └─ BepInEx/
      ├─ core/...
      └─ plugins/PWAATDialogueHistory.dll
```

- `SHA256SUMS.txt` 覆盖 `payload/` 内的文件、`PWAAT-DialogueHistory.bat`、`README.txt` 和 `LICENSE`，发布页同时给出 zip 本身的 sha256。
- `PWAAT-DialogueHistory.bat` 是纯文本批处理，安装和卸载共用；使用 `xcopy`/`robocopy`、`del`、`certutil` 等系统自带命令，不使用 base64、`-EncodedCommand` 或内嵌二进制。
- `payload/` 只作为解压后的临时暂存目录，安装成功后删除。

## 安装流程

1. 玩家把 zip 解压到游戏根目录，双击 `PWAAT-DialogueHistory.bat`。
2. 校验当前目录存在 `PWAAT.exe` 和 `payload/` 必需文件；缺少 `PWAAT.exe` 时停止并提示把压缩包解压到游戏目录，不猜测路径。
3. 检查现有 BepInEx 环境：
   - 没有 `winhttp.dll`、`doorstop_config.ini`、`BepInEx\`：复制完整 payload，清单标记 `loader_owned=1`。
   - 已存在可用的 BepInEx（`winhttp.dll` + `BepInEx\core\`）：不覆盖 loader、核心或配置，只复制 `BepInEx\plugins\PWAATDialogueHistory.dll`，清单标记 `loader_owned=0`。
   - 只有部分 loader 文件、架构/版本不明，或已存在 `BepInEx\plugins\PWAATDialogueHistory.dll` 但无清单：中止并给出明确提示，不覆盖未知文件。
4. 复制文件并把本次创建的文件、创建的目录、loader 归属写入 `.pwaat-dialogue-history\manifest.txt`。
5. 删除暂存的 `payload/` 目录；`PWAAT-DialogueHistory.bat` 留在游戏根目录作为卸载入口。`README.txt`、`LICENSE` 和 `SHA256SUMS.txt` 留在根目录，卸载时若哈希仍与发布包一致则一并删除。

## 安装清单

路径：`<游戏根目录>\.pwaat-dialogue-history\manifest.txt`，纯文本，路径一律相对游戏根目录。

```text
format=1
mod_version=0.2.0
loader_owned=1
owned_file=winhttp.dll
owned_file=doorstop_config.ini
owned_file=BepInEx\core\...
owned_file=BepInEx\plugins\PWAATDialogueHistory.dll
created_dir=BepInEx
created_dir=BepInEx\core
```

- `owned_file` 是本次安装创建的文件；仓库运行时生成的 `BepInEx\config\PWAATDialogueHistory*` 和本 MOD 的历史缓存按本 MOD 已知路径/前缀清理，不删除整个 `BepInEx\config\`。
- 清单路径必须校验为游戏根目录内的相对路径，拒绝含盘符、UNC 或 `..` 的条目。

## 卸载流程

1. 再次双击 `PWAAT-DialogueHistory.bat`，提示确认；支持 `PWAAT-DialogueHistory.bat --uninstall` 跳过确认。
2. 读取清单：
   - 删除 `owned_file`；
   - 只删除清单中列出且已经为空的 `created_dir`；
   - `loader_owned=0` 时绝不删除 `winhttp.dll`、`doorstop_config.ini` 或 `BepInEx\core\`，只移除本 MOD 自有文件；
   - `loader_owned=1` 时，如果 `BepInEx\plugins\` 或 `BepInEx\config\` 中还有第三方文件，保留共享 loader 并提示；否则连 loader 和核心一起清理。
3. 删除 `.pwaat-dialogue-history\` 清单目录；`README.txt`、`LICENSE`、`SHA256SUMS.txt` 仅在其哈希与发布包一致时删除，避免误删玩家文件。
4. 删除本 MOD 的配置和历史缓存；不触碰存档目录和游戏原文件。
5. 最后延迟自删 `PWAAT-DialogueHistory.bat`（已用 `ping` 避免 PATH 上的 GNU `timeout` 冲突）：
   ```bat
   start "" /b cmd /c "%SystemRoot%\System32\ping.exe -n 3 127.0.0.1 >nul & del /f /q "%~f0""
   ```

清单缺失时的兜底：只删除 `BepInEx\plugins\PWAATDialogueHistory.dll` 和本 MOD 已知配置/历史文件，不删除共享 loader/核心，删除自身并报告清理结果。

## 脚本与构建约束

- `.bat` 保持纯文本、可读，不包含编码负载；由 `.gitattributes` 固定为 CRLF。
- 所有路径变量加引号，兼容含空格和中文的安装目录。
- 游戏目录不可写时直接报错退出，不自动请求管理员权限。
- 发布 zip 由仓库内打包脚本生成；payload 中第三方 BepInEx 的版本和来源写入 `README.txt`，本 MOD 插件的源码随仓库提供。
- 不在仓库中提交解压后的游戏副本或发布 zip；测试在 `work/` 下进行（见 `docs/agents/face-spaghetti.md`）。

## 验收标准

- 干净游戏副本：解压 zip 后双击 `.bat` 安装成功，`payload/` 被删除，清单完整，游戏能加载插件。
- 卸载后：本 MOD 创建的文件、清单和 `.bat` 自身均被删除，游戏根目录与安装前一致；`version.dll`、`Assembly-CSharp.dll` 和存档 sha256 不变。
- 已有其他 BepInEx 插件：安装只增加 `PWAATDialogueHistory.dll`，卸载后其他插件、核心和配置保持不变。
- 清单缺失：兜底卸载只移除插件和已知配置，不误删共享 loader。
- 路径含空格/中文、目录只读、冲突文件、安装中断后重跑均有明确提示且不破坏未知文件。
- 静态检查确认脚本无 base64/编码命令，无注册表写入，发布包与 `SHA256SUMS.txt` 一致。

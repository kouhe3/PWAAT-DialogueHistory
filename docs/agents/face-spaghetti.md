# Face Spaghetti 落点

本仓库的 face-spaghetti 配置。`SKILL.md` §9 读它；手改优先于重跑 setup。

## 落点

| 项 | 路径 / 命令 | 覆盖开关 |
|---|---|---|
| 台账 | `docs/facts.md`（未建） | `FACTS_FILE` |
| 计划 / todo | `tasks/plan.md`、`tasks/todo.md`（未建） | `PLAN_GLOBS` |
| 判据定义域表 | `docs/coverage-domain.md`（未建） | — |
| 进度 / surface 表 | `surface.csv`、`surface-history.csv`（未建；目录未约定） | — |
| 领域语言 | `GLOSSARY.md`、`docs/adr/`（未建） | — |
| 一次性探测目录 | `work/`（gitignored） | — |
| 仪器目录 | `tools/`（未建） | — |
| 只读 oracle | 原版游戏 `C:\GEIMU\Phoenix Wright - Ace Attorney Trilogy`；运行副本放 `work/game-run/` 并记 sha256 | — |
| backlog 发布 | `docs/agents/issue-tracker.md`（未建） | — |
| 配套文件 | `docs/agents/issue-tracker.md` / `triage-labels.md` / `domain.md`（未装，`/setup-matt-pocock-skills` 产物） | — |
| 门禁 | `"C:/Program Files/Git/bin/bash.exe" "C:/Users/K/.omp/agent/skills/face-spaghetti/scripts/append-only-check.sh" --worktree`；本仓库暂无 verify/check 脚本 | — |

配套分工（原型 / 研究 / 访谈、四本账）见 skill 的 `references/pairing.md`；本文件只记落点。

## 本机事实

- 游戏：`C:\GEIMU\Phoenix Wright - Ace Attorney Trilogy\PWAAT.exe`，Unity 2017.4.8f1，32 位 x86 Mono。
- 反编译：`C:\Users\K\.dotnet\tools\ilspycmd.exe`；`C:\TOOL\dnSpy-net-win64`。
- 门禁 shell：`C:\Program Files\Git\bin\bash.exe`（不要裸 `bash`，会命中 WSL stub）。
- face-spaghetti 脚本：`C:\Users\K\.omp\agent\skills\face-spaghetti\scripts\append-only-check.sh`。
- 2026-12-20 基线 sha256：`PWAAT_Data\Managed\Assembly-CSharp.dll` = `8c419d19c86812497cabf9e29b2c87651156a2d705176dadbfec9b066747d15f`；`%APPDATA%\GSE Saves\787480\remote\systemdata` = `7622fcd75d44d448cee0c2f1be0a5db7d77aaa20e7fb5ad662d46cd465c8e48d`。

## 共享资源

游戏 MOD 没有测试与文档，直接试装可能改坏游戏文件或覆盖存档；所有会改动游戏安装或存档的试验必须先备份，并在 `work/` 下留副本。

| 资源 | 隔离方式 | 恢复命令 |
|---|---|---|
| 游戏安装 `C:\GEIMU\Phoenix Wright - Ace Attorney Trilogy` | 只读 oracle；不在原目录做试验。装 loader/替换 DLL 前复制到 `work/game-run/`；如必须动原目录，先 `Copy-Item -LiteralPath 'C:\GEIMU\Phoenix Wright - Ace Attorney Trilogy\PWAAT_Data\Managed\Assembly-CSharp.dll' -Destination work\backup\Assembly-CSharp.dll.orig` 并核对上面的 sha256 | `Copy-Item -LiteralPath work\backup\Assembly-CSharp.dll.orig -Destination 'C:\GEIMU\Phoenix Wright - Ace Attorney Trilogy\PWAAT_Data\Managed\Assembly-CSharp.dll' -Force`；移除注入文件：`Remove-Item -Recurse -Force 'C:\GEIMU\Phoenix Wright - Ace Attorney Trilogy\BepInEx','C:\GEIMU\Phoenix Wright - Ace Attorney Trilogy\winhttp.dll','C:\GEIMU\Phoenix Wright - Ace Attorney Trilogy\doorstop_config.ini' -ErrorAction SilentlyContinue` |
| 存档 `C:\Users\K\AppData\Roaming\GSE Saves\787480\remote\systemdata` | 试验前备份到 `work/backup/systemdata.orig`；探测不得使用主存档，测试后核对 sha256 或恢复 | `Copy-Item -LiteralPath work\backup\systemdata.orig -Destination "$env:APPDATA\GSE Saves\787480\remote\systemdata" -Force` |

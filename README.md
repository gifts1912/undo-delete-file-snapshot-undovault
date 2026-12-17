# Undo Delete & File Snapshot · UndoVault

Undo delete and file snapshot: before an AI agent deletes, moves or overwrites files, snapshot them; restore with a one-click rollback from a timeline. Automatic in Claude Code, Cursor, Codex and DeepSeek Harness; snapshots stay local.

## Features

- Snapshot the affected files before an agent's shell command deletes, moves, renames or overwrites them (rm, mv, git clean, sed -i, >, Remove-Item, del …); automatic in Claude Code, Cursor, Codex and DeepSeek Harness, manual snapshots elsewhere
- When the files cannot be known in advance, capture the working folder as a clearly marked partial snapshot
- Restore any snapshot in one click from a timeline, with per-file status and text diffs; the current state is snapshotted first
- Use copy-on-write clones where the disk supports them (APFS, Btrfs, XFS, ReFS) and store identical content once
- Keep snapshots 7 days or up to 5 GB, pinned ones forever; works inside or outside a git repository
- Snapshots stay 100% on your computer; no model is involved in snapshotting or restoring

# AI误删恢复与文件快照回滚 · UndoVault

agent 用命令删除、移动、改名、覆盖文件之前，先给受影响的文件拍一份快照；删错了、改坏了，在时间线里看清楚每个文件现在是什么样，一键恢复到原位。快照只存在本机，不依赖 git，拍快照和恢复都不经过模型。

## 能做什么

- **命令执行前自动快照**：在宿主“命令执行前”的钩子里读出 agent 将要执行的命令，在本机解析它会动到哪些文件：
  - Shell：`rm`、`unlink`、`rmdir`、`mv`、`cp`/`rsync`/`ln -f` 的覆盖目标、`find … -delete` / `-exec rm`、`xargs rm`、`git clean`（用 `--dry-run` 列出将删的文件）、`git checkout -- 路径` / `git restore` / `git reset --hard` / `git checkout -f`（只拍有改动的文件）、`git rm`、`sed -i`、`perl -i`、`truncate`、`dd of=`、`tee`、`>` 覆盖重定向，以及 `bash -c`、`eval`、`sudo`、`env`、`$(…)` 里套着的命令和 `if … then`、`while`/`for … do` 里的命令（循环变量代表哪些文件事先不知道时，按下面的兜底处理）；
  - PowerShell：`Remove-Item`（含 `ri`、`rm`、`del`、`rd` 等别名，`-Path` 通配和 `-LiteralPath`）、`Move-Item`、`Rename-Item`、`Copy-Item`、`Set-Content`、`Out-File`、`Clear-Content`，`-WhatIf` 不拍；
  - cmd：`del`/`erase`、`rd`/`rmdir`、`move`、`copy`、`xcopy`、`robocopy`、`ren`；
  - Codex 的 `apply_patch`：要删除和要改的文件。
  只读命令（`ls`、`git status`、`npm test`、`grep`）不拍。
- **算不出文件时兜底**：变量展开不了、`xargs` 前面不是列目录的命令、内联的 Python/Node 代码里有删除，这类事先算不出具体文件的，对工作目录拍一份，明确标成“部分快照”；拍的时候有时间和大小上限（默认 10 秒、2 万个文件、2 GB），超了也标“部分快照”。脚本（`./clean.sh`、`npm run clean`）内部做什么查不到，只在说明里提醒，建议先手动拍。
- **时间线和一键恢复**：按天列出每次快照（哪个宿主、哪条命令、多少文件），点开看每个文件现在是“已删除 / 已改动 / 未变 / 快照后新出现”，文本文件看逐行差异，删掉的文件看前 60 行。恢复要点两下确认；恢复前先给现状拍一份（恢复错了还能再恢复回来：恢复那一份就撤销了这次恢复，这次恢复重新建出来、之后没改过的文件也一起拿掉），快照之后新出现的其他文件默认保留。可以只恢复部分路径，或者恢复到另一个目录。
- **省空间**：相同内容只存一份（SHA-256）；macOS APFS 上用系统的写时复制克隆（`cp -c`），Linux（Btrfs、XFS）和 Windows（ReFS / Dev Drive）上用 Node 的 `copyFile` 克隆选项，不支持时退回普通复制。`node_modules`、`.venv`、`__pycache__`、`.next` 这类能重新生成的目录和带 `CACHEDIR.TAG` 的缓存目录不拍。
- **保留策略**：默认保留 7 天或总量 5 GB（先删最旧的），钉住的一直保留，最近一小时的不删。

## 在哪里用

| 宿主 | 自动快照怎么接入 | 其它 |
| --- | --- | --- |
| Claude Code | `PreToolUse` 钩子（`Bash`、`PowerShell` 工具），写进 `~/.claude/settings.json`；插件包里也带 `hooks/hooks.json` | MCP 工具、技能 |
| Cursor | `beforeShellExecution` 钩子，写进 `~/.cursor/hooks.json`；永远回 `allow`，不替你批准或拒绝命令；能读 Windows 上带 BOM 的输入 | MCP 工具、技能 |
| Codex | `PreToolUse` 钩子（`Bash` 和 `apply_patch`），写进 `~/.codex/hooks.json`；**要在 Codex 里运行一次 `/hooks` 确认信任后才生效** | MCP 工具 |
| DeepSeek Harness | 插件 `dsh-undo-delete-file-snapshot-undovault`：`tools/execute` 中间件，在审批之后、`bash` / `pwsh` 真正执行之前拍 | 右侧栏时间线、文件预览上的入口、“体验示例”、技能、`/undovault` 指令 |
| 其它宿主（WorkBuddy、Qoder 等） | 没有命令执行前的钩子：动手前用 `snapshot_paths` 或 `undovault snap` 手动拍 | MCP 工具 |

`undovault install` 登记 MCP 服务，并在机器上已有的 Claude Code、Cursor、Codex 里装钩子（只增删自己的一条，别人的钩子不动；配置文件不是合法 JSON 时报错并原样留下）。`undovault hooks status` 查看，`undovault uninstall` 全部撤掉。

钩子从不拦命令：拍快照出错、超时、免费次数用完，命令都照常执行（免费次数用完又没有 Pro 时不拍，并提示一句）。一条命令在几秒内被两处钩子同时触发时只拍一次。

MCP 工具：`plan_snapshot`、`snapshot_paths`、`list_snapshots`、`show_snapshot`、`diff_snapshot_file`、`restore_snapshot`、`pin_snapshot`、`open_undovault_panel`。

## 命令行

```sh
undovault list [--path 文件或目录] [--limit 20] [--json]   # 时间线
undovault show <编号> [--json]                             # 每个文件现在的状态
undovault diff <编号> <文件> [--json]                      # 一个文本文件的差异
undovault restore <编号> [--path P]… [--to 目录] [--remove-new] [--json]
undovault plan "rm -rf build *.log" [--cwd 目录] [--dialect posix|powershell|cmd]   # 只看会动到哪些文件，不执行
undovault snap <路径>… [--label 说明]                       # 手动拍
undovault pin <编号> | unpin <编号>
undovault prune                                           # 立即按保留策略清理
undovault hooks [status|install|uninstall] [--hosts claude-code,cursor,codex]
undovault serve                                           # 本机时间线页面（只监听 127.0.0.1）
```

出错时退出码 1（`--json` 时输出 `{"error","code"}`，如 `NOT_FOUND`）；免费次数用完又没有 Pro 时拍快照退出码 3（`PRO_REQUIRED`），列出和恢复不受影响。

## 管不到的

- 脚本和程序内部做的事、数据库里的改动、推送和部署这类远程操作、格式化磁盘；
- 快照之前就已经不在的文件，以及超过保留期被清理掉的快照；
- 部分快照只能恢复当时拍到的那些文件。

## 收费

- **免费**：查看时间线、比较、恢复已有的快照，`plan`（看一条命令会动哪些路径），置顶和清理，永远不需要登录：不会因为没付费就扣住你自己的文件。
- **Pro**：拍新快照，包括 agent 删改文件前的自动快照和手动快照。免费次数用完又没有 Pro 时，钩子照常放行命令，只是不拍，并提示一句。
- 没有 Pro 时，拍新快照可以免费用 5 次，无需登录：在一个项目目录里连续干活算一次，期间自动和手动拍多少份都不另外计；距上一次拍超过两小时再拍，算新的一次。用完后需要 Pro：¥19.9 终身买断，海外 $5，7 天无理由退款。页面直接显示微信收款码，付款后立即开通，之后可以绑定邮箱。
- 此前已买断的用户权益不变，永久有效。

## 隐私

快照只存在本机 `~/.undovault/vault`（可用 `UNDOVAULT_HOME` 改位置）。UndoVault 不上传文件，也不调用任何模型。它会向云帆的服务器 zhiyuanv.com 发匿名的功能使用次数（比如拍了几次快照、恢复了几次），不含文件名、路径、命令和内容；设环境变量 `DO_NOT_TRACK=1` 就不发。通过 MCP 工具或技能使用时，快照列表、文件路径和差异片段会作为工具输出交给你正在用的模型。

## Install

### DeepSeek Harness

```bash
dsh plugin --profile web add dsh-undo-delete-file-snapshot-undovault
```

### Claude Code, Codex and Cursor

```bash
npx -y undo-delete-file-snapshot-undovault-mcp@latest install
```

The same program also runs as `undovault mcp` after install. Files stay on this computer.

## Example

Open the product page for a worked example and the current version: https://zhiyuanv.com/undovault.html

```bash
undovault --help
```

# Undo Delete & File Snapshot · UndoVault

Undo delete and file snapshot: before an AI agent deletes, moves or overwrites files, snapshot them; restore with a one-click rollback from a timeline. Automatic in Claude Code, Cursor, Codex and DeepSeek Harness; snapshots stay local.

![UndoVault Live UI Demo](https://www.zhiyuanv.com/gifs/demo-undovault-en.gif)

## Features

- Snapshot the affected files before an agent's shell command deletes, moves, renames or overwrites them (rm, mv, git clean, sed -i, >, Remove-Item, del …); automatic in Claude Code, Cursor, Codex and DeepSeek Harness, manual snapshots elsewhere
- When the files cannot be known in advance, capture the working folder as a clearly marked partial snapshot
- Restore any snapshot in one click from a timeline, with per-file status and text diffs; the current state is snapshotted first
- Use copy-on-write clones where the disk supports them (APFS, Btrfs, XFS, ReFS) and store identical content once
- Keep snapshots 7 days or up to 5 GB, pinned ones forever; works inside or outside a git repository
- Snapshots stay 100% on your computer; no model is involved in snapshotting or restoring

# AI误删恢复与文件快照回滚 · UndoVault

agent 用命令删除、移动、改名、覆盖文件之前，先给受影响的文件拍一份快照；删错了、改坏了，在时间线里看清楚每个文件现在是什么样，一键恢复到原位。快照只存在本机，不依赖 git，拍快照和恢复都不经过模型。

![误删恢复·UndoVault 真实界面演示](https://www.zhiyuanv.com/gifs/demo-undovault-zh.gif)

## 能做什么

- **命令执行前自动快照**：在宿主“命令执行前”的钩子里读出 agent 将要执行的命令，在本机解析它会动到哪些文件：
  - Shell：`rm`、`unlink`、`rmdir`、`mv`、`cp`/`rsync`/`ln -f`/`install` 的覆盖目标、`find … -delete` / `-exec rm`、`xargs`、`git clean`（用 `--dry-run` 列出将删的文件）、`git checkout` / `git restore` / `git reset --hard` / `git stash`（只拍有改动的文件；`-u`、`-a` 连未跟踪的文件和空目录）、`git rm`、`sed -i`、`perl -i`、`truncate`、`dd of=`、`tee`、`sort -o`、`patch`、`tar -x` / `unzip -o`、`>` 覆盖重定向、awk 程序里的 `print > "文件"` 和 `system("rm …")`、`gawk -i inplace`、sed 脚本里的 `w 文件`。不认识的程序写了 `-o 文件`、`-out 文件`、`--output=文件` 这类参数、而那个文件已经存在时，也先拍这个文件。同一条命令里先 `git rm --cached`、`git reset 旧提交` 再 `git clean` 的，刚变成未跟踪的文件也算进去。变量、数组、花括号、通配、`cd`、子 shell、`if`、`for`、`while read`、函数、`bash -c`、heredoc 里的脚本都按 shell 的规则算；`./clean.sh`、`npm run clean` 这类读得到内容的脚本会读进去看；`make clean`、`just clean`、`task clean` 会自己读 Makefile、justfile、Taskfile 算出要执行的命令，从不启动它们（`make -n` 也会执行 `$(shell …)` 和带 `+` 的行）；
  - PowerShell：`Remove-Item`（含 `ri`、`rm`、`del`、`rd` 等别名，`-Path` 通配和 `-LiteralPath`）、`Move-Item`、`Rename-Item`、`Copy-Item`、`Set-Content`、`Out-File`、`Clear-Content`，`-WhatIf` 不拍；
  - cmd：`del`/`erase`、`rd`/`rmdir`、`move`、`copy`、`xcopy`、`robocopy`、`ren`，以及 `.bat`、`.ps1` 脚本里的这些命令；
  - Codex 的 `apply_patch`：要删除和要改的文件。
  只读命令（`ls`、`git status`、`npm test`、`grep`）不拍。
- **算不出文件时兜底**：参数来自未知的变量、要删的清单来自联网或别的程序的输出、内联的 Python/Node 代码里路径是拼出来的，这类事先算不出具体文件的，对工作目录（路径前半段写明了就只对那个目录）拍一份，明确标成“部分快照”；拍的时候有时间和大小上限（默认 10 秒、2 万个文件、2 GB），超了也标“部分快照”。为了算准，`find`、`ls`、`git ls-files` 这类只读命令会先跑一遍问结果，合计最多 3 秒。Makefile、justfile、Taskfile 里有读不懂的写法、又含删除命令时也这样兜底。读不到内容的脚本只在说明里提醒，建议先手动拍。
- **时间线和一键恢复**：按天列出每次快照（哪个宿主、哪条命令、多少文件），点开看每个文件现在是“已删除 / 已改动 / 未变 / 快照后新出现”，文本文件（UTF-8、GBK、UTF-16）看逐行差异，删掉的文件看前 60 行。恢复要点两下确认；恢复前先给现状拍一份（恢复错了还能再恢复回来：恢复那一份就撤销了这次恢复，这次恢复重新建出来、之后没改过的文件也一起拿掉），快照之后新出现的其他文件默认保留。可以只恢复部分路径，或者恢复到另一个目录。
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

- 程序内部做的事（编译出来的程序、格式化工具、CMake 和 Gradle 之类的构建工具；`make`、`just`、`task` 只看它们文件里写的命令，命令启动的程序再做什么看不到）、数据库里的改动、推送和部署这类远程操作、格式化磁盘；
- 不认识的程序不写 `-o` 这类参数、直接把结果写进某个已有文件的（`程序 输入 输出`），认不出来，只认得 `uniq`、`xxd`、`ffmpeg`、`convert` 等常见的几个；`>>` 和 `tee -a` 只在末尾追加，原内容还在，不拍；
- 快照之前就已经不在的文件，以及超过保留期被清理掉的快照；
- 部分快照只能恢复当时拍到的那些文件。

## 收费

- **免费**：查看时间线、比较、恢复已有的快照，`plan`（看一条命令会动哪些路径），置顶和清理，永远不需要登录：不会因为没付费就扣住你自己的文件。
- **Pro**：拍新快照，包括 agent 删改文件前的自动快照和手动快照。免费次数用完又没有 Pro 时，钩子照常放行命令，只是不拍，并提示一句。
- 没有 Pro 时，拍新快照可以免费用 3 次，无需登录：在一个项目目录里连续干活算一次，期间自动和手动拍多少份都不另外计；距上一次拍超过两小时再拍，算新的一次。用完后需要 Pro：¥19.9 终身买断，海外 $5。页面直接显示微信收款码，付款后立即开通，之后可以绑定邮箱。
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

<!-- related-plugins:start (generated by scripts/sync-related-plugins.mjs; edit scripts/related-plugins.json instead) -->
## More plugins from Zhiyuan Vision · 同作者的其他插件

Free and paid DeepSeek Harness / VS Code / Cursor / Claude Code plugins from the same team. If this one helps, a ⭐ on its repository helps others find it. 同一团队的其他插件，觉得有用欢迎到仓库点个 ⭐。

- **[AI Notes & To-Do for Focus · NoteHandoff](https://github.com/gifts1912/ai-notes-memo-todo-agent-task-manager-notehandoff)** — AI笔记·待办·任务交接 · NoteHandoff
- **[Markdown Mindmap · Inkmap](https://github.com/gifts1912/markdown-mindmap-inkmap)** — Markdown 思维导图 · Inkmap
- **[AI Humanizer & Chinese Rewrite · PlainTone](https://github.com/gifts1912/ai-humanizer-chinese-rewrite-plaintone)** — 去AI味改写与文章润色 · PlainTone
- **[AI Slop UI Linter & WCAG Contrast · DomCraft](https://github.com/gifts1912/frontend-ui-design-linter-domcraft)** — 前端去AI味与UI规范检查 · DomCraft
- **[Git Diff Review & Split Commit · ClaimDiff](https://github.com/gifts1912/ClaimDiff)** — AI代码审查与Git拆分提交 · ClaimDiff
- **[AI Chat History & Session Handoff · WarmPass](https://github.com/gifts1912/ai-chat-history-resume-session-handoff-claude-code-codex-cursor-warmpass)** — AI 对话历史续聊与会话迁移 · WarmPass

<details>
<summary>All 64 plugins · 全部 64 个插件</summary>

- **[i18n Missing Keys & Locale Sync · GlotGrid](https://github.com/gifts1912/GlotGrid)** — 国际化漏翻检查与硬编码扫描 · GlotGrid
- **[Visual Regression & E2E Testing · ProofStage](https://github.com/gifts1912/ProofStage)** — 视觉回归测试与截图对比 · ProofStage
- **[Visual Data Pipeline & DAG Workflow · WireDag](https://github.com/gifts1912/WireDag)** — 可视化工作流与数据管道增量重跑 · WireDag
- **[Token Cost Estimate & Budget Limit · TokenLid](https://github.com/gifts1912/token-cost-budget-limit-tokenlid)** — Token费用预估与预算止损 · TokenLid
- **[Secret Scan & SBOM License Check · ShipShield](https://github.com/gifts1912/ShipShield)** — 密钥泄露检查与代码安全扫描 · ShipShield
- **[Codebase Graph & Blast Radius · ArchLens](https://github.com/gifts1912/codebase-architecture-code-graph-dependency-impact-analysis-archlens)** — 代码依赖图与改动影响分析 · ArchLens
- **[ER Diagram & SQL Migration Risk · SchemaDock](https://github.com/gifts1912/SchemaDock)** — 数据库ER图与SQL迁移风险检查 · SchemaDock
- **[Citation & Reference Checker · CiteProof](https://github.com/gifts1912/citation-reference-checker-citeproof)** — 参考文献核查与虚假引用检查 · CiteProof
- **[Duplicate Invoice & Expense Report · InvoSift](https://github.com/gifts1912/invoice-duplicate-expense-report-invosift)** — 电子发票查重与报销表 · InvoSift
- **[Thesis Defense PPT & Slides · DefenseDeck](https://github.com/gifts1912/thesis-defense-ppt-defensedeck)** — 论文答辩PPT与开题报告PPT · DefenseDeck
- **[Research Paper & PDF Translator · PaperLucid](https://github.com/gifts1912/pdf-translator-research-paper-translation-bilingual-paperlucid)** — 英文论文翻译与PDF文献翻译 · PaperLucid
- **[Journal Figure & Three-Line Table · PaperPlot](https://github.com/gifts1912/scientific-figure-three-line-table-paperplot)** — 论文作图与三线表 · PaperPlot
- **[Thesis Format & Word Template · ThesisFit](https://github.com/gifts1912/thesis-format-word-template-thesisfit)** — 毕业论文排版与论文格式调整 · ThesisFit
- **[Resume Optimizer & JD Match · CVTailor](https://github.com/gifts1912/resume-optimizer-jd-match-cvtailor)** — 简历优化与JD岗位匹配 · CVTailor
- **[Payslip Generator & Payroll Split · PaySlice](https://github.com/gifts1912/payslip-payroll-split-payslice)** — 工资条拆分与工资表加密 · PaySlice
- **[Exam Paper Maker & Quiz Builder · ExamPress](https://github.com/gifts1912/exam-paper-quiz-builder-exampress)** — 试卷排版与题库组卷 · ExamPress
- **[Official Document Format & Gongwen · RedMast](https://github.com/gifts1912/gongwen-official-document-format-redmast)** — 公文排版与公文格式检查 · RedMast
- **[Tender Compliance & Bid Checker · BidMatch](https://github.com/gifts1912/tender-bid-checker-bidmatch)** — 标书检查与投标文件响应核对 · BidMatch
- **[Grade Analysis & Student Comments · GradeNote](https://github.com/gifts1912/grade-analysis-student-comments-gradenote)** — 成绩分析与学生评语生成 · GradeNote
- **[Shenlun Essay Grading & Feedback · ScoreLens](https://github.com/gifts1912/shenlun-essay-grading-scorelens)** — 申论批改与采分点分析 · ScoreLens
- **[WeChat Markdown & Article Format · WeLayout](https://github.com/gifts1912/wechat-markdown-article-format-welayout)** — 公众号排版与Markdown转公众号 · WeLayout
- **[Content Repurpose & Cross-Post · CrossPost](https://github.com/gifts1912/multi-platform-content-repurpose-crosspost)** — 一稿多发与公众号转小红书 · CrossPost
- **[Banned Words & Ad Compliance · PostGuard](https://github.com/gifts1912/banned-words-ad-compliance-postguard)** — 违禁词检测与广告法极限词 · PostGuard
- **[Writing Style & Content Analytics · PenPrint](https://github.com/gifts1912/writing-style-content-analytics-penprint)** — 写作风格学习与账号复盘 · PenPrint
- **[Sponsored Script & Brief Checker · BriefCheck](https://github.com/gifts1912/sponsored-script-brief-checker-briefcheck)** — 商单脚本检查与Brief核对 · BriefCheck
- **[Video to Notes & Lecture Notes · LectureTrace](https://github.com/gifts1912/video-to-notes-lecture-notes-course-summary-lecturetrace)** — 网课笔记与视频转讲义 · LectureTrace
- **[PDF, Word, Excel & PPT Viewer · DocPeek](https://github.com/gifts1912/pdf-word-excel-ppt-docx-wps-office-document-viewer-preview-docpeek)** — Office文档预览与PDF预览 · DocPeek
- **[Image Viewer & GIF Player · PixPeek](https://github.com/gifts1912/image-photo-viewer-gif-player-psd-raw-pixpeek)** — 图片查看器与动图播放 · PixPeek
- **[Video Player & Audio Player · PlayPeek](https://github.com/gifts1912/video-audio-music-media-player-preview-playpeek)** — 视频播放器与音乐播放器 · PlayPeek
- **[Excel Data Cleaning & Pivot · SheetForge](https://github.com/gifts1912/SheetForge)** — Excel表格数据清洗与数据透视表 · SheetForge
- **[API Contract Drift & OpenAPI Mock · PactPulse](https://github.com/gifts1912/PactPulse)** — 接口调试与前后端联调 · PactPulse
- **[AI Refactor & Regression Guard · KeepFix](https://github.com/gifts1912/code-refactoring-regression-guardrail-git-bug-fix-keepfix)** — AI代码重构防回归与Bug修复保护 · KeepFix
- **[Software Copyright & Source Code · CopyReg](https://github.com/gifts1912/software-copyright-ruanzhu-copyreg)** — 软著申请材料与软著源代码整理 · CopyReg
- **[Figma to Code & Design QA · MockMend](https://github.com/gifts1912/figma-to-code-design-qa-mockmend)** — 设计稿还原度检查与Figma转代码 · MockMend
- **[PDF Binder & Bookmarks · DossierKit](https://github.com/gifts1912/pdf-binder-bookmarks-dossierkit)** — 职称评审材料组卷与PDF合并 · DossierKit
- **[Grant Proposal & Checklist · GrantProof](https://github.com/gifts1912/grant-proposal-review-grantproof)** — 基金申请书检查与形式审查 · GrantProof
- **[Research Flowchart & PPTX · ResearchMap](https://github.com/gifts1912/research-flowchart-pptx-researchmap)** — 科研技术路线图与可编辑PPT · ResearchMap
- **[Manuscript Data & Excel Check · DataProof](https://github.com/gifts1912/manuscript-data-check-dataproof)** — 论文数据核对与表文一致性检查 · DataProof
- **[Grant Budget & Justification · GrantBudget](https://github.com/gifts1912/grant-budget-calculator-grantbudget)** — 科研经费预算与预算说明 · GrantBudget
- **[Grant Number & Funding Check · GrantTrack](https://github.com/gifts1912/grant-number-funding-check-granttrack)** — 基金号核对与科研成果核验 · GrantTrack
- **[Statistics Check & P-value Review · StatProof](https://github.com/gifts1912/p-value-statistics-check-statproof)** — 论文统计复核与p值复算 · StatProof
- **[Scheduled Task Monitor · RunWatch](https://github.com/gifts1912/runwatch)** — 定时任务巡检 · RunWatch
- **[Word Mail Merge · BatchDoc](https://github.com/gifts1912/batchdoc)** — Word 批量套打 · BatchDoc
- **[Disk Space Monitor · DiskRadar](https://github.com/gifts1912/diskradar)** — 磁盘空间监控 · DiskRadar
- **[Assignment Submission Tracker · CollectCheck](https://github.com/gifts1912/collectcheck)** — 作业收交统计 · CollectCheck
- **[Manuscript Revision Review · RevisionCheck](https://github.com/gifts1912/revisioncheck)** — 论文返修核查 · RevisionCheck
- **[MCP Configuration Audit · ToolScope](https://github.com/gifts1912/toolscope)** — MCP 工具配置诊断 · ToolScope
- **[Agent Approval Inbox · ActionInbox](https://github.com/gifts1912/actioninbox)** — 智能体审批收件箱 · ActionInbox
- **[Demo Video Maker & Screen Recorder · DemoRedo](https://github.com/gifts1912/product-demo-video-maker-screen-recorder-demoredo)** — 产品演示视频制作与自动录屏 · DemoRedo
- **[Citation Impact Report · CiteFolio](https://github.com/gifts1912/citation-impact-report-citefolio)** — 论文查引与引用报告 · 引证簿 CiteFolio
- **[Next Prompt & Tab Completion · PromptWake](https://github.com/gifts1912/next-prompt-prediction-tab-completion-promptwake)** — 提示词预测与Tab补全 · PromptWake
- **[Lab Reports & Word Templates · LabReport](https://github.com/gifts1912/labreport)** — 实验报告整理与Word模板回填 · LabReport
- **[Equation Numbers & References · FormulaCheck](https://github.com/gifts1912/formulacheck)** — 公式编号与交叉引用检查 · FormulaCheck
- **[Thesis Consistency & Abstracts · ThesisSync](https://github.com/gifts1912/thesissync)** — 论文一致性检查与中英文摘要核对 · ThesisSync
- **[Mermaid to PPT & SVG · FigureBridge](https://github.com/gifts1912/figurebridge)** — Mermaid转PPT与流程图 · FigureBridge
- **[Project Defense & Code Map · ProjectDefense](https://github.com/gifts1912/projectdefense)** — 毕业设计答辩与源码核对 · ProjectDefense
- **[Reviewer Replies & Revisions · TutorReply](https://github.com/gifts1912/tutorreply)** — 盲审意见回复与论文修改说明 · TutorReply
- **[Research Code Packaging · ReproPack](https://github.com/gifts1912/repropack)** — 数学建模提交与科研代码打包 · ReproPack

</details>
<!-- related-plugins:end -->

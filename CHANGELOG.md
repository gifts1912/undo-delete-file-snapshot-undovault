# Changelog

## 0.1.26 — 2026-12-31

DeepSeek Harness 自动快照因额度不足而跳过时显示提醒，并提供查看快照和账号的入口。

## 0.1.25 — 2026-12-30

改进推荐反馈统计，区分卡片展示位置与实际可见时长，并遵循推荐偏好设置。

Improve recommendation feedback measurement, including which suggestions were visible and for how long. Respect the selected recommendation preference.

## 0.1.24 — 2026-12-30

按当前工作场景推荐相关工具，支持服务端更新推荐内容。菜单卡片实际可见后才记录曝光，独立于任务提示的展示频率。

Improve related tool suggestions with workflow context and remotely managed recommendations. Keep menu impressions separate from task prompts.

## 0.1.23 (2026-12-30)

- Show the product catalog once in the paid account panel. Keep the product website available before purchase and refresh the offer when the purchase dialog opens.

## 0.1.22 (2026-12-29)

- Upgrade bilingual ASO display name, search keywords, real-UI documentation, and DeepSeek Harness integration metadata.

## 0.1.21 (2026-12-28)

- Fixed WeChat Pay QR codes getting cut off in short sidebars. A checkout view is counted only after the code loads and is visible.

## 0.1.20 (2026-12-26)

- Billing & Account UI: Remove legacy 7-day refund copy and in-plugin refund button across web panels, paywall banners, and skill guides.

## 0.1.19 (2026-12-25)

- DeepSeek Harness desktop app: syncing a purchase made on the website now opens the browser with one click, instead of showing a link to click again.

## 0.1.18 (2026-12-25)

- DeepSeek Harness: the "+" page in the right sidebar now has a card for this plugin that says what it does; a click opens the plugin.
- Fixed: in DeepSeek Harness, after a session moved into a Git worktree, snapshots were taken of the main folder's files instead of the ones being changed.
- DeepSeek Harness: introductions from several Yunfan plugins now share one card that leaves by itself and shows in at most two starts, instead of a strip per plugin.
- Pro purchases made on the website can be synced into the plugin with one click, and members are counted correctly.

## 0.1.17 (2026-12-23)

- Fixed: when an AI agent ran this tool from a conversation, the anonymous usage count was not sent. Nothing is sent from Claude, as before.

## 0.1.16 (2026-12-23)

- Recommendations of our other tools look the same everywhere: one card with an icon, a title and a line of text. A click anywhere on the card opens the product's page.
- If signing in cannot be finished after the code was accepted, the message now says to ask for a new code instead of blaming the mail service.
- NoteHandoff is described as a notes app for everyone, not only developers.

## 0.1.15 (2026-12-22)

- The Pro window is shorter: it no longer links to the page of the plugin you already have.
- New users see one recommendation of NoteHandoff, our free AI notes app, the first time they open the panel. It appears once per computer, and "don't recommend this" turns it off.
- Recommendations of NoteHandoff share one card design.

## 0.1.14 (2026-12-22)

- Signing in to Pro now works where the home folder cannot be written, such as inside a sandboxed agent. The sign-in is kept in a temporary folder or in memory instead, and the panel says that you may need to sign in again later.

## 0.1.13 (2026-12-22)

- Fixed: the link that switches the payment window between WeChat Pay and a bank card did nothing.
- Easier to read: stronger contrast for the example strip and the payment status, and the price note always matches the amount charged.

## 0.1.12 (2026-12-22)

- Viewing, comparing and restoring snapshots stay free. New snapshots are free for 3 work sessions; after that Pro is needed.
- The upgrade window says what is free and what the step needs.
- The payment window can switch between WeChat Pay and a bank card.

## 0.1.11 (2026-12-21)

- On a slow or dead network the page no longer waits for the account answer: its buttons work at once, instead of after up to 8 seconds.
- Fixed: a file changed to the same size within milliseconds of its snapshot could be shown as unchanged; files written just before a snapshot are now compared by content.
- Fixed: on Windows, filtering the timeline by a file or folder always said that no snapshot covers it.
- Shell commands are now read with a real bash parser (unbash) and followed the way the shell would run them: variables, arrays, loops, `while read`, functions, subshells, `cd` chains, `xargs`, heredoc scripts, and readable scripts such as `./clean.sh` or `npm run clean`. In our test of 369 destructive commands, each actually run in a sandbox, missed files went from 77 commands to 0, and whole-folder fallbacks from 81 to 2.
- Newly covered commands: `sort -o`, `install`, `patch`, `git apply`, `git stash`, `tar -x`, `unzip -o`, `curl -o`, `ruby -i`, `ed`, `sqlite3`, and writing through symbolic links. On Windows: `.ps1` and `.bat` scripts, `robocopy /MIR`, `del /s`, `Export-Csv`, `Start-Process`, here-strings.
- `make`, `just` and `task`: the Makefile, justfile or Taskfile is read to find the files a target deletes or overwrites. These tools are never started, because even `make -n` runs `$(shell …)` and lines marked `+`. A build file that cannot be fully read and contains delete commands falls back to a folder snapshot.
- awk programs: `print > "file"`, `>>`, `system("rm …")`, commands piped to `sh`, and `gawk -i inplace`.
- git: combined short options in any order (`git stash -uq`, `git clean -qfd`, `git checkout -fq`) and shortened long options; `git stash -u` also keeps empty folders; new files added by `git add` earlier in the same command; ignored files overwritten when switching branches; `git diff --output`, `git archive -o`.
- Any program given an output option (`-o file`, `-out file`, `--output=file` and similar) that points at an existing file: that file is captured first. Also `w file` in sed scripts, the second file of `uniq`, and folders merged by `ditto`.
- git: files that become untracked earlier in the same command (`git rm --cached`, `git reset <older commit>`, `git update-index --force-remove`) are included when `git clean` or `git stash -u` follows.
- Fixed: on Windows, two files with the same size and time could be mixed up, so restoring one brought back the content of the other.
- Fixed: a file replaced by another of the same size and time (`mv a b`) was reported as unchanged and not restored; the same for a symbolic link pointing somewhere else.
- Fixed: files in a read-only folder could not be restored; one very large file stopped the rest of its folder from being captured; restoring an expired snapshot could fail because it was pruned first; a damaged stored copy is no longer written over your file.
- Fixed: in Claude Code on Windows, commands of the Bash tool were read as PowerShell.
- Fixed: a command that creates a symbolic link and then deletes through it now snapshots the real files.
- Fixed: asking for the snapshots of a path that has none no longer answers that there are no snapshots at all.
- A command whose files do not exist takes no snapshot and no free use.
- The store folder is readable only by you (macOS, Linux).
- Panel: changes open right under the file you choose, also from the keyboard; copy buttons; GBK and UTF-16 text is shown; opening from a file says that the timeline is filtered; in DeepSeek Harness the panel shows that auto-snapshot is on; narrow panels are easier to use; the command check uses plain words; readable colors in dark mode; the English panel, example and hook messages no longer contain Chinese.

## 0.1.10 (2026-12-21)

- Recommendations: the panel offers other Yunfan tools at the same three moments as every Yunfan plugin: right after a task finishes, after a result has been on screen for a few seconds, and in the account panel's "More tools" list. One card at a time, dismissable with one click, never while you are typing or while a problem needs your attention.
- The card's slot now docks to the bottom of the window so a counted recommendation was really on screen.

## 0.1.9 (2026-12-21)

- VS Code: the card payment page opens beside the panel instead of over it, so paying no longer hides the panel (with two or more editor groups open it takes a tab as before).
- Narrow panels: the refund confirmation and error messages are no longer cut off.

## 0.1.8 (2026-12-20)

- Buying by card (outside mainland China): the card form starts loading as soon as the Pro window or the account panel appears, comes back into the panel by itself when it was slow to load, and is drawn dark in a dark panel.
- VS Code: the card payment page opens in the editor's own browser tab (VS Code 1.109 or later) instead of sending you to the system browser.
- An account that already has Pro is no longer handed an unpaid order.

## 0.1.7 (2026-12-17)

- The DeepSeek Harness package now names its source repository, so the Harness plugin list can show its version and downloads.

## 0.1.6 (2026-12-17)

- Fixed: in VS Code, links in the panel (the website, buying, other tools) did nothing. They now open in your browser after VS Code asks once.

## 0.1.5 (2026-12-17)

- Fixed: the UndoVault panel did not open in newer DeepSeek Harness versions (0.3.0 and its previews).
- Inside Claude, UndoVault no longer sends any usage counts.

## 0.1.4 (2026-12-17)

- Update public repository and issue tracker links to `https://github.com/gifts1912`.

- New snapshots are free for the first 5 uses, without sign-in. All snapshots taken while working in one project are one use, until two hours pass without one. Listing and restoring stay free.
- Buying shows the WeChat Pay code at once, also inside Claude and Antigravity. Pro unlocks on payment; linking an email comes afterwards.
- Fixed: `undovault install cursor` installs into Cursor only, the same as `--hosts cursor`; an unknown host name is an error (exit code 2) instead of installing everywhere. The same goes for `uninstall`.
- Fixed: `undovault hooks install cursor` and `hooks uninstall cursor` change only that host.

## 0.1.2 (2026-12-14)

- Pro (automatic and manual snapshots) is now a subscription: ¥3.9 / month in mainland China or $19.9 / year elsewhere, with a 7-day free trial for new subscribers after signing up (nothing is charged for the first 7 days; cancel any time). The trial without an account is gone: without Pro no new snapshot is taken and the hook, CLI (exit code 3, `PRO_REQUIRED`, was `TRIAL_ENDED`) and tools say so; commands are never blocked, and listing, comparing and restoring existing snapshots stay free. Earlier one-time purchases remain valid forever.

- Migrate Official MCP Registry namespace to `com.zhiyuanv/undovault` and mirror public repo on GitLab.

## 0.1.1

- Counts which features are used (automatic and manual snapshots, compare, restore) as anonymous numbers: no file names, paths, commands or contents are sent. `DO_NOT_TRACK=1` turns it off.

## 0.1.0

- First public release. Undo delete and file snapshot: before an AI agent deletes, moves or overwrites files, snapshot them; restore with a one-click rollback from a timeline. Automatic in Claude Code, Cursor, Codex and DeepSeek Harness; snapshots stay local.

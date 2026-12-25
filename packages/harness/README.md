# Undo Delete & File Snapshot · UndoVault (`dsh-undo-delete-file-snapshot-undovault`)

Before an agent in DeepSeek Harness deletes, moves, renames or overwrites files with `bash` / `pwsh`, UndoVault snapshots the affected files; restore them from a timeline in one click.

- **Automatic snapshots** via the Harness `tools/execute` middleware (after approval, right before the command runs). Commands are parsed locally: `rm`, `mv`, `find -delete`, `git clean`, `sed -i`, `>` redirection, `Remove-Item`, `Move-Item`, `del` and more give exact paths; variables, loops, `xargs`, functions and readable scripts (`./clean.sh`, `npm run clean`) are followed too; for `make`, `just` and `task` it reads the Makefile, justfile or Taskfile itself and never starts them. When the files cannot be known in advance (unknown variables, lists produced by other programs, build files it cannot fully read) the working folder is captured as a *partial* snapshot. Read-only commands are skipped. Snapshots run in a child process with a time limit; the command always runs afterwards — UndoVault never blocks commands.
- **Sidebar timeline**: grouped by day, per-file state (deleted / modified / unchanged), text diffs, two-click restore. The current state is snapshotted before every restore. "Try demo" uses fictional files in a temporary folder.
- **Model skill**: "I deleted X by mistake, get it back" or "back up Downloads before you start".
- `/undovault`, `/undovault restore=<id>`, `/undovault snap=<path>`.

Snapshots stay on this computer in `~/.undovault/vault` (deduplicated; copy-on-write clones on APFS), kept 7 days or up to 5 GB unless pinned. Files are never uploaded. The plugin sends anonymous feature counts to zhiyuanv.com (no file names, paths, commands or contents; set `DO_NOT_TRACK=1` to turn them off) and goes online to check Pro and to pay; snapshotting, comparing and restoring involve no model. When the skill is used, timeline entries and diff excerpts are tool output seen by the model you use.

Not covered: what programs do internally (compiled tools, formatters, CMake or Gradle), databases and remote side effects, disk formatting.

Listing, comparing and restoring existing snapshots are free. Taking new snapshots (automatic and manual) is free for the first 3 uses, without sign-in; one work session in a project is one use. After that it needs Pro: ¥19.9 lifetime (7-day full refund) in mainland China or $5 lifetime (7-day full refund) elsewhere. Without Pro the command still runs; no snapshot is taken and a note says so.

https://zhiyuanv.com/undovault.html

To open it without a file, click “+” in the right sidebar and pick the **UndoVault** card.

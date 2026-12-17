# Undo Delete & File Snapshot · UndoVault (`dsh-undo-delete-file-snapshot-undovault`)

Before an agent in DeepSeek Harness deletes, moves, renames or overwrites files with `bash` / `pwsh`, UndoVault snapshots the affected files; restore them from a timeline in one click.

- **Automatic snapshots** via the Harness `tools/execute` middleware (after approval, right before the command runs). Commands are parsed locally: `rm`, `mv`, `find -delete`, `git clean`, `sed -i`, `>` redirection, `Remove-Item`, `Move-Item`, `del` and more give exact paths; when the files cannot be known in advance (`xargs`, variables, inline code that deletes) the working folder is captured as a *partial* snapshot. Read-only commands are skipped. Snapshots run in a child process with a time limit; the command always runs afterwards — UndoVault never blocks commands.
- **Sidebar timeline**: grouped by day, per-file state (deleted / modified / unchanged), text diffs, two-click restore. The current state is snapshotted before every restore. "Try demo" uses fictional files in a temporary folder.
- **Model skill**: "I deleted X by mistake, get it back" or "back up Downloads before you start".
- `/undovault`, `/undovault restore=<id>`, `/undovault snap=<path>`.

Snapshots stay on this computer in `~/.undovault/vault` (deduplicated; copy-on-write clones on APFS), kept 7 days or up to 5 GB unless pinned. The plugin makes no network requests; snapshotting, comparing and restoring involve no model. When the skill is used, timeline entries and diff excerpts are tool output seen by the model you use.

Not covered: what scripts do internally, databases and remote side effects, disk formatting.

Listing, comparing and restoring existing snapshots are free. Taking new snapshots (automatic and manual) is free for the first 5 uses, without sign-in; one work session in a project is one use. After that it needs Pro: ¥19.9 lifetime (7-day full refund) in mainland China or $5 lifetime (7-day full refund) elsewhere. Without Pro the command still runs; no snapshot is taken and a note says so.

https://zhiyuanv.com/undovault.html

---
name: undovault
description: Undo accidental deletes and restore file snapshots (误删恢复、撤销删除、文件回滚). Use when the user lost files to rm, mv, git clean, sed -i, Remove-Item or an overwrite, asks to get deleted files back, or wants a safety snapshot before deleting, moving or bulk-editing files.
---

# UndoVault — undo deletes and restore file snapshots

UndoVault snapshots files **before** shell commands delete, move, rename or overwrite them. In Claude Code, Cursor and Codex this happens automatically through a pre-command hook (installed by `undovault install`; Codex users must trust it once in `/hooks`); in DeepSeek Harness the plugin does it for every `bash` / `pwsh` call. Snapshots stay on this computer. Nothing here needs your judgment of file contents: parsing, snapshotting, comparing and restoring are deterministic local operations.

Tools of the `undovault` MCP server:

| Tool | Use it to |
| --- | --- |
| `list_snapshots` | find the snapshot (newest first; `path` filters to snapshots covering a file or folder) |
| `show_snapshot` | see what each file is now: deleted / modified / created after / unchanged |
| `diff_snapshot_file` | text diff of one file, or the first lines of a deleted file |
| `restore_snapshot` | put files back (all, or `paths`; `to` restores into another folder) |
| `snapshot_paths` | snapshot files or folders right now |
| `plan_snapshot` | preview which paths a command would touch, without running it |
| `pin_snapshot` | keep a snapshot beyond the retention policy |
| `open_undovault_panel` | give the user the local timeline page |

## When the user lost something

1. `list_snapshots` (with `path` if they named the file or folder). Pick the snapshot taken just before the damaging command — its `command` field shows what ran.
2. `show_snapshot` to confirm the files are in it and what changed since. Use `diff_snapshot_file` for text files if it helps.
3. Tell the user what will be restored. If files were edited after the snapshot, say that restoring overwrites those edits, and ask before continuing.
4. `restore_snapshot`. Report `restored`, `failed` and `preRestoreId` (the state just before the restore — restoring that id undoes the restore, including removing files that restore re-created and that were not changed since). Other files created after the snapshot are kept unless `removeNew` is set; never set it without asking.

## Before risky work

- If automatic hooks are not installed (WorkBuddy, Qoder, Antigravity, or `show`/`hooks status` says so), call `plan_snapshot` with the exact command, then `snapshot_paths` with the listed paths (for "fallback" results, snapshot the working folder) **before** running it.
- Readable scripts (`./clean.sh`, `npm run clean`) and `make`, `just`, `task` targets are read to find the files they delete. What compiled programs, formatters, CMake or Gradle do is not visible: snapshot the folder first if it matters.

## Rules

- `restore_snapshot` reports every path it put back (`restored`) or could not (`failed`), and `show_snapshot` afterwards lists the restored files as unchanged; that is the whole check. Restored files do not need to be unpacked, previewed or opened in Finder, Office or any other application.
- Never say a file is recoverable without checking `show_snapshot`. A **partial** snapshot (time or size limit hit, or a whole-folder fallback) restores only what was captured.
- Snapshots are kept 7 days or up to 5 GB, oldest first, unless pinned.
- UndoVault cannot undo database changes, remote side effects (pushes, deployments, emails), disk formatting, or anything that was never snapshotted. Do not promise otherwise.
- New snapshots (automatic and manual) are free for the first 5 uses, without sign-in; all snapshots of one work session in the same project are one use. If a tool says the free uses are used up, no snapshot was taken: tell the user that new snapshots need UndoVault Pro and give them the price and the address from its answer (the page to buy or sign in). Listing and restoring existing snapshots keep working without Pro.

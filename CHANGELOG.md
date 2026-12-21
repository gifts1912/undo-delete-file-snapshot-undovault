# Changelog

## Unreleased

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

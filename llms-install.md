# Undo Delete & File Snapshot · UndoVault

Undo delete and file snapshot: before an AI agent deletes, moves or overwrites files, snapshot them; restore with a one-click rollback from a timeline. Automatic in Claude Code, Cursor, Codex and DeepSeek Harness; snapshots stay local.

## MCP configuration

```json
{
  "mcpServers": {
    "undovault": {
      "command": "npx",
      "args": ["-y", "undo-delete-file-snapshot-undovault-mcp@latest", "mcp"]
    }
  }
}
```

Node.js 24 or newer is required. The server runs on this computer and does not upload the files it reads.

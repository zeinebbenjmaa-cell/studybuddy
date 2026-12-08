# MCP servers for StudyBuddy

MCP servers give the agent **tools and live data**: analyze code, run tests, read Firebase, search official docs. They are configured **per tool** (the only per-tool setup in this kit).

## The servers

| Server | What it gives the agent | Command | Needs |
|---|---|---|---|
| **Dart and Flutter** (official) | analyze & fix, run tests, format, pub.dev search, manage dependencies, hot reload, inspect the running app | `dart mcp-server` | Dart 3.9+ (ships with recent Flutter) |
| **Firebase** (official) | Auth users, Firestore data, security rules, project config, Firebase docs | `npx -y firebase-tools@latest mcp` | Node.js, `npx -y firebase-tools@latest login` |
| **Stitch** (Google) | read the StudyBuddy UI designs (projects, screens, images, code) so the agent can match the app to them | `npx -y @_davideast/stitch-mcp@0.9.0 proxy` (Claude Code: HTTP `https://stitch.googleapis.com/mcp`) | Stitch API key in the `STITCH_API_KEY` environment variable |
| **Google Developer Knowledge** (optional) | search current Google developer docs (Flutter, Firebase, Android) | see the course setup slide / official docs | Google account + API key |

> The Dart server is marked experimental by the Flutter team, and both servers change often. If a command fails, check the official pages: docs.flutter.dev/ai/mcp-server and firebase.google.com/docs/ai-assistance/mcp-server.

## The same JSON, in each tool's place

Most tools accept this block (only the file location changes):

```json
{
  "mcpServers": {
    "dart": { "command": "dart", "args": ["mcp-server"] },
    "firebase": { "command": "npx", "args": ["-y", "firebase-tools@latest", "mcp"] }
  }
}
```

| Tool | Where to put it |
|---|---|
| Antigravity | `.agents/mcp_config.json` (project) or `~/.gemini/config/mcp_config.json` (global), or the MCP panel in Settings |
| Claude Code | `claude mcp add dart -- dart mcp-server` and `claude mcp add firebase npx -- -y firebase-tools@latest mcp` (or a `.mcp.json` file at the project root with the JSON above) |
| Cursor | `.cursor/mcp.json` (project) or `~/.cursor/mcp.json` (global) |
| GitHub Copilot (VS Code) | `.vscode/mcp.json`, top key `"servers"` and add `"type": "stdio"` to each server |
| Cline | MCP Servers icon → *Configure MCP Servers* (`cline_mcp_settings.json`) |
| OpenCode | `opencode.json`, key `"mcp"`, e.g. `"dart": { "type": "local", "command": ["dart", "mcp-server"] }` |
| Kilo | MCP settings panel in Kilo (it follows OpenCode-style config in recent versions) |
| Codex | `~/.codex/config.toml`: `[mcp_servers.dart]` with `command = "dart"` and `args = ["mcp-server"]` |

Some tools also offer a **plugin** that installs skills + MCP in one step (for example the official Firebase and Flutter plugins for Claude Code and Codex). That's fine, but it's tool-specific. The JSON above works everywhere.

## Stitch (UI designs)

The StudyBuddy screens are designed in Google Stitch. The project already wires the Stitch MCP for two tools:

- **Antigravity**: `.agents/mcp_config.json` (workspace config) runs the Stitch proxy, which reads the key from the `STITCH_API_KEY` environment variable. On macOS/Linux, change `npx.cmd` to `npx`.
- **Claude Code**: `.mcp.json` connects to `https://stitch.googleapis.com/mcp` with the header `X-Goog-Api-Key: ${STITCH_API_KEY}`.

Setup, once per computer:

1. In Stitch: profile picture → **Stitch settings** → **API key** → **Create key**. Copy it.
2. Save it as a user environment variable named `STITCH_API_KEY` (Windows: "Edit environment variables for your account"; macOS/Linux: `export STITCH_API_KEY=...` in your shell profile).
3. Restart the IDE, then ask the agent: *"List my Stitch projects and screens."*

The key never goes in a committed file. Designs pulled from Stitch are saved in `docs/design/`.

## Check that it works

Ask the agent:

```text
List the MCP tools you can use right now, grouped by server.
Then use the Dart server to run analyze on this project and tell me the result.
```

## Safety

- The Firebase server acts with **your** Firebase login: it can read and change real data. Prefer a dev project.
- Don't paste API keys into files that get committed. Use the tool's settings or environment variables.

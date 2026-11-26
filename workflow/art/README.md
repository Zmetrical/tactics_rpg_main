# Art workflow

Turns a character sheet into a Blockbench model for the game. Everything here is for making
models; only the finished `.gltf` goes into the game, at `art/models/<name>/`. Godot ignores
this folder (`.gdignore`).

| Path | What |
|---|---|
| `concepts/<name>/` | Your sheet (`sheet.png`) and optional `notes.md` |
| `sources/<name>/` | The editable Blockbench project (`.bbmodel`) |
| `sources/_templates/` | Starting bodies to build new creatures from (`creature_body.bbmodel`) |
| `style_direction.md` | Style rules for every model |
| `house_palette.json` | The only colours a model may use ("Soft earth") |
| `.claude/skills/` | `sheet-to-model` (this workflow) and `blockbench-mcp-modeling` (the tools) |
| `.mcp.json` | The Blockbench MCP server (`D:/Programs/blockbench-mcp`) |

## Use

1. Open Blockbench (with the MCP plugin loaded) and run **Tools ▸ Start MCP Server**.
2. Open Claude in this folder (`workflow/art`), so the Blockbench server and skills load.
3. Put the sheet in `concepts/<name>/sheet.png` and say "build <name>".

ComfyUI is not part of the workflow yet. It could later fill in a view a sheet is missing.

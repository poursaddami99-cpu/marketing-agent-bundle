# Hermes Agent — bootstrap helper

This folder holds a few additional helpers for installing the Hermes agent itself on the Mac mini, plus optional MCP server configs.

## Files

- `install-hermes.sh` — installs the Hermes CLI on macOS via curl
- `mcp-servers.json` — MCP server configurations for Postiz, listmonk, Twenty, browser-use (drop into `~/AppData/Local/hermes/mcp-servers.json` or wherever Hermes expects)

After running `install-hermes.sh`, you can start Hermes from any terminal:

```bash
hermes                    # interactive REPL
hermes --profile marketing  # use the marketing profile
```

The marketing profile should be created with:

```bash
hermes profiles create marketing --model minimax-m3
hermes profiles set-token marketing --token <your-plus-token>
```

Then drop the kit at `~/marketing-agent-kit/` and hand Hermes the `BOOTSTRAP_PROMPT.md`.

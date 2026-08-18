# Hermes Agent — bootstrap helper (Free Tier)

This folder holds helpers for installing the Hermes agent on the Mac mini.

## Files

- `install-hermes.sh` — installs the Hermes CLI on macOS via curl
- `mcp-servers.json` — MCP server configs for Postiz + Ollama (drop into Hermes's mcp config)

After running `install-hermes.sh`:

```bash
hermes                    # interactive REPL
hermes --profile marketing  # use the marketing profile
```

Create the marketing profile:

```bash
hermes profiles create marketing --model minimax-m3
hermes profiles set-token marketing --token <your-plus-token>
```

Then drop the kit at `~/marketing-agent-kit-free/` and hand Hermes the `FREE_BOOTSTRAP_PROMPT.md`.

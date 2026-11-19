# Pi

Apply the tracked Pi configuration with `just stow-pi`, or only the MCP
configuration with `just stow-pi-mcp`.

## Rex community MCP

The `superlogical` MCP server provides read-only access to Rex documentation,
release notes, and Rex Beta Discord discussions:
https://www.superlogical.com/rex/docs/beta/community-mcp

After linking the configuration, authenticate with:

```sh
pi mcp login superlogical
pi mcp list
```

Sign in through Discord using an account that belongs to the Rex Beta server.
OAuth credentials stay in `~/.pi/agent/mcp-auth.json`, outside the tracked
configuration. Run `/reload` in an existing Pi session, then use `/mcp` to inspect
or reconnect the server.

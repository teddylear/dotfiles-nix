# Pi

Apply the tracked Pi configuration with `just stow-pi`, or only the MCP
configuration with `just stow-pi-mcp`.

## Hunk review skill

Run `just stow-pi-skills` (also included in `just stow-pi`) to link the tracked
`hunk-review` skill into `~/.pi/agent/skills/`. It loads Hunk's bundled,
version-matched instructions with `hunk skill show` and adds the feedback handoff
workflow: read human notes, address them, and reply inline without clearing notes.

In Pi, run `/reload`, then:

```text
/skill:hunk-review Read my notes in the open Hunk session and address them.
```

Keep Hunk open in another Rex pane in the same workspace. Switch back after Pi
finishes, press `a` to show agent replies and `r` to refresh if needed. Close Hunk
only when the review is done; notes disappear when the window closes. If several
Hunk sessions match, specify which one you intend. There is no automatic routing
to a particular Pi conversation.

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

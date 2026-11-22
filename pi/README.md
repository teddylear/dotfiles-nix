# Pi

Apply the tracked Pi configuration with `just stow-pi`, or only the MCP
configuration with `just stow-pi-mcp`.

## Upstream extensions

Run `just ansible-final-touches-pi-extensions`, or `just stow-pi-extensions`
(also included in `just stow-pi`), then `/reload`. The full Ansible playbook and
its `pi` tag include this installation on personal machines.

Both commands run `ansible/tasks/pi_extensions.yml`. It requires Ansible (with
`community.general`), Git, Node.js 24+, and npm. `pi/extensions.json` pins the
repository, full commit SHA, and extension names. A one-time shell task performs
Git's sparse-checkout bootstrap; subsequent tasks use Ansible's file and npm
modules, plus read-only commands for validation. Sparse checkout fetches into
`~/.local/share/pi-extension-sources/dmmulroy/<commit>/` (or under
`$XDG_DATA_HOME`), outside this repo. The installer installs mpl's runtime
dependency and links each extension individually into `~/.pi/agent/extensions/`.
The pinned mpl dependency runs its npm `prepare` script to build the JavaScript
exports; Ansible verifies those imports before linking the extensions.
Unrelated extensions and real directories are never overwritten. Existing links
to this repo's former copies are migrated automatically.

Repeat runs reuse the checkout and dependencies; they do not track upstream HEAD.
To update, review upstream changes, change the pinned SHA, and rerun the installer.
Modified upstream files in the cached checkout cause an error rather than being
silently discarded. Old checkouts remain available for rollback.

- `/save-md name`: save the latest assistant response to `name.md` without overwriting.
- `mpl`: exposes the codemode charting tool `mpl_render` for PNG/SVG charts.
- `/toggle-skills`: switch skills between agent-invocable and manual-only.
  Applying changes edits the skills' frontmatter and reloads Pi.

All credit for the extensions goes to
**Dillon Mulroy ([dmmulroy](https://github.com/dmmulroy))**.
Source: [his dotfiles](https://github.com/dmmulroy/.dotfiles), pinned at
[`312c6554f07771cc6431b7777b0bdaaec8ec54cb`](https://github.com/dmmulroy/.dotfiles/commit/312c6554f07771cc6431b7777b0bdaaec8ec54cb).
The source is downloaded directly, not vendored or relicensed by this repository.
Installation does not grant additional rights to redistribute upstream code.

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

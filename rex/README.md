# Rex

Rex.app must already be installed in `/Applications`.

- `just ansible-final-touches-rex` exposes the bundled CLI as `~/.local/bin/rex`
  and sets the local terminal startup command to `/run/current-system/sw/bin/fish`,
  matching Ghostty. Quit and reopen Rex to pick up a changed app preference;
  existing terminals are not changed.
- `just personal-stow` links `rex/.config/rex/init.lua` into `~/.config/rex/`
  alongside the other personal configurations. To deploy only Rex, run
  `stow -R rex` from the repository root.
- Rebuild your Home Manager configuration through the usual Darwin rebuild
  recipe to apply the Fish `REX_BIN_DIR` PATH guard. This preserves the CLI
  version selected by Rex inside its terminals, even when Nix resets PATH.

After editing Lua configuration, run:

```sh
rex config check
rex config reload
```

## Ctrl+W prefix

Command-key defaults remain available. Press **Ctrl+W**, release, then one of
these keys. **Escape** cancels a pending sequence. Symbols below assume a US
keyboard layout.

| Key after Ctrl+W | Action |
| --- | --- |
| `h/j/k/l` or arrows | Focus pane left/down/up/right |
| `H/J/K/L` | Resize pane left/down/up/right by 5% |
| `Alt+h/j/k/l` | Move pane left/down/up/right |
| `Tab` / `Shift+Tab` | Next / previous pane |
| `v`, `\`, `%` | Split right |
| `Enter`, `"` | Split down |
| `x` | Close pane |
| `m`, `z` | Toggle pane zoom |
| `=` | Balance splits |
| `!` | Move pane to a new tab |
| `M` | Move pane to another tab (picker) |
| `<` | Rename pane |
| `R` | Enter persistent resize mode |
| `c` | New tab |
| `n` / `p` | Next / previous tab |
| `1`–`9` / `0` | Go to tab 1–9 / last tab |
| `,` | Rename tab |
| `X` | Close tab |
| `Alt+Left` / `Alt+Right` | Reorder tab backward / forward |
| `s`, `w` | Session picker |
| `t`, `g` | Go to Anything (panes/tabs/sessions) |
| `N` | New session |
| `W` | Rename session |
| `D` | Close session |
| `(` / `)` | Previous / next session |
| `[` | Enter copy mode (Rex's built-in vi movement, `v` select, `y` yank) |
| `]` / `y` | Paste clipboard / copy terminal selection |
| `/` | Find in terminal |
| `PageUp` / `PageDown` | Scroll history |
| `b` | Toggle sidebar |
| `a` | View activity |
| `:`, `?` | Command palette (access other commands) |
| `S` | Settings |
| `r` | Reload config |
| `+` / `-` / `Ctrl+0` | Increase / decrease / reset font size |
| `Ctrl+W` | Send a literal Ctrl+W to the terminal |

In resize mode, press `h/j/k/l` or arrows repeatedly, and `=` to balance.
**Escape**, **Enter**, or **q** exits; other keys are blocked to avoid typing
into the shell accidentally.

Conflicts between existing configs are resolved deliberately: `s` opens the
session picker like Herdr (not tmux's split-down), and `v` splits right like
tmux (not Herdr's copy mode). Use **Enter** for split-down and **[** for copy
mode. Direct Ctrl+H/J/K/L are left alone for terminal programs.

Ctrl+W alone no longer deletes a word in the shell. Press it twice to send one
literal Ctrl+W. With nested tmux using the same prefix, press Ctrl+W twice and
then the tmux command; twice more sends tmux's literal prefix to its program.
Close bindings invoke Rex's normal close actions, including any confirmations.
Shortcuts set inside the app override the Lua config if a binding conflicts.

## Font

The stowed `init.lua` defines **Apply Dotfiles Font** (`apply_dotfiles_font`):
**IosevkaTerm Nerd Font at 14 pt**. This matches Ghostty's font family, but
Ghostty remains at 16 pt. The font must already be installed on the Mac.

Font settings are persistent app preferences, not load-time Lua options.
Stowing and reloading makes the action available; run it once to apply them:

```sh
# From this repository's root:
stow -R rex
rex config check
rex config reload
rex do apply_dotfiles_font
```

Keep Rex open when running the action. CLI-triggered client actions require
Remote Control to be enabled in Rex's settings. Alternatively, after reload,
run **Apply Dotfiles Font** from Rex's command palette without enabling Remote
Control. If multiple Rex apps are connected, select one with
`rex -C CLIENT do apply_dotfiles_font` (see `rex client ls`).

Run the action again after changing its font values in `init.lua` and reloading
the configuration. No app restart is needed. Temporary font zoom is separate:
if needed, focus a terminal pane and press Cmd+0 to reset it. The action does not
queue a zoom reset because Rex can report it unavailable in the current context.

Only configuration belongs here, not Rex's session data or full app preferences.

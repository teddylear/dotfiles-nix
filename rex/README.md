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

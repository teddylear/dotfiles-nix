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

Only configuration belongs here, not Rex's session data or full app preferences.

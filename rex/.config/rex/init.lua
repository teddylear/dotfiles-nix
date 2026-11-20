-- Rex configuration: https://www.superlogical.com/rex/docs/customize/config
-- Keep Rex's default bindings alongside tmux/Herdr-style Ctrl+W sequences.
-- The Fish startup command is an app preference managed by Ansible, not Lua.

-- Press Ctrl+W, release, then the key. Escape cancels a pending sequence.
-- Keys use unshifted characters: e.g. shift+9 is "(" on a US layout.
local function prefix(key, action, args)
  rex.bind("ctrl+w>" .. key, action, args)
end

-- Sessions (Herdr workspaces) and tabs (tmux windows).
prefix("s", "session.switch")
prefix("w", "session.switch")
prefix("t", "pane.go_to")
prefix("g", "pane.go_to")
prefix("shift+n", "session.new")
prefix("shift+w", "session.rename")
prefix("shift+d", "session.close")
prefix("shift+9", "session.previous")
prefix("shift+0", "session.next")
prefix("c", "client.tab.new")
prefix("n", "client.tab.next")
prefix("p", "client.tab.previous")
prefix(",", "client.tab.rename")
prefix("shift+x", "client.tab.close")
prefix("alt+left", "client.tab.move.backward")
prefix("alt+right", "client.tab.move.forward")
for index = 1, 9 do
  prefix(tostring(index), "client.tab.goto", { index = index })
end
prefix("0", "client.tab.goto", { index = -1 })

-- Splits: tmux's v, Herdr's backslash/Enter, and standard tmux %/double quote.
-- s stays the session picker; v stays split-right, so use [ for copy mode.
prefix("v", "pane.split", { direction = "right" })
prefix("\\", "pane.split", { direction = "right" })
prefix("shift+5", "pane.split", { direction = "right" })
prefix("enter", "pane.split", { direction = "down" })
prefix("shift+'", "pane.split", { direction = "down" })
prefix("x", "pane.close")
prefix("m", "pane.zoom")
prefix("z", "pane.zoom")
prefix("=", "pane.balance")
prefix("tab", "pane.focus_next")
prefix("shift+tab", "pane.focus_previous")
prefix("shift+1", "pane.move_to_new_tab")
prefix("shift+m", "pane.move_to_tab")
prefix("shift+,", "pane.rename")

-- Prefix movement doesn't steal Ctrl+H/J/K/L from terminal applications.
for _, movement in ipairs({
  { key = "h", direction = "left" },
  { key = "j", direction = "down" },
  { key = "k", direction = "up" },
  { key = "l", direction = "right" },
}) do
  local key, direction = movement.key, movement.direction
  prefix(key, "pane.focus", { direction = direction })
  prefix(direction, "pane.focus", { direction = direction })
  prefix("shift+" .. key, "pane.resize", { direction = direction, amount = 5 })
  prefix("alt+" .. key, "pane.move", { direction = direction })
  rex.bind("resize/" .. key, "pane.resize", { direction = direction, amount = 5 })
  rex.bind("resize/" .. direction, "pane.resize", { direction = direction, amount = 5 })
end

-- Stay in resize mode for repeated adjustments; Escape/Enter/q leaves it.
rex.mode("resize", { exclusive = true })
prefix("shift+r", "client.mode.enter", { name = "resize" })
rex.bind("resize/=", "pane.balance")
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/q", "client.mode.exit")

-- Terminal history/clipboard and app commands. Copy mode keeps Rex's vi keys.
prefix("[", "pane.copy_mode.enter")
prefix("]", "pane.paste")
prefix("y", "pane.copy")
prefix("/", "client.find.open")
prefix("pageup", "client.scroll.page_up")
prefix("pagedown", "client.scroll.page_down")
prefix("b", "client.sidebar.toggle")
prefix("a", "pane.view_activity")
prefix("shift+;", "client.palette.toggle")
prefix("shift+/", "client.palette.toggle")
prefix("shift+s", "client.settings")
prefix("r", "client.config.reload")
prefix("shift+=", "client.font.increase")
prefix("-", "client.font.decrease")
prefix("ctrl+0", "client.font.reset")

-- Send a literal Ctrl+W (delete word, or the prefix of a nested tmux).
prefix("ctrl+w", "pane.send_key", { key = "ctrl+w" })

-- Based on Rex docs retrieved through the superlogical community MCP:
-- https://www.superlogical.com/rex/docs/customize/config#execution-model
-- https://www.superlogical.com/rex/docs/customize/actions#calling-other-actions
-- https://www.superlogical.com/rex/docs/reference/mac-actions#action-client-setting-terminal-typography-size
-- App preferences cannot be changed at config load time. Run this action
-- from the command palette or with `rex do apply_dotfiles_font` after reload.
rex.action{
  name = "apply_dotfiles_font",
  title = "Apply Dotfiles Font",
  description = "Use Ghostty's IosevkaTerm Nerd Font at 14 pt.",
  run = function(ctx, args)
    rex.client.queue("client.setting.terminal.typography.font", {
      value = "IosevkaTerm Nerd Font",
    })
    rex.client.queue("client.setting.terminal.typography.size", { value = 14 })
  end,
}

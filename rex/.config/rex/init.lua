-- Rex configuration: https://www.superlogical.com/rex/docs/customize/config
-- Keep Rex's default bindings.
-- The Fish startup command is an app preference managed by Ansible, not Lua.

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

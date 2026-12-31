hl.bind(mod .. " + Return", hl.dsp.exec_cmd(emulator))

-- default app per workspace
function default_app(workspace)
  local personal_apps = {
    [1] = "code",
    [2] = "chromium",
    [3] = emulator,
    [4] = "obsidian",
    [5] = "nautilus",
    [6] = "discord",
    [7] = "steam",
    [8] = "spotify",
    [9] = "google-chrome-stable",
  }

  local work_apps = {
    [1] = "code",
    [2] = "firefox",
    [3] = emulator,
    -- default terminal running the default editor in the worknotes dir
    [4] = emulator .. " --working-directory=$HOME/personal/worknotes -e " .. editor,
    [5] = "nautilus",
    [6] = "slack",
    [7] = "calculator",
    [8] = "spotify",
    [9] = "chromium",
  }

  local apps = work_enabled and work_apps or personal_apps

  workspace = workspace or hl.get_active_workspace().id
  local cmd = apps[workspace]

  if cmd then
    return hl.dsp.exec_cmd(cmd, { workspace = (tostring(workspace) .. " silent") })
  end
end

hl.bind(mod .. " + equal", function()
  local d = default_app()
  if d then
    hl.dispatch(d)
  end
end)

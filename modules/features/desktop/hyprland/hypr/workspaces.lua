function workspace_binds(key, focus, workspace)
  hl.bind(mod .. " + " .. key, focus)
  hl.bind(mod .. " + ALT + " .. key, hl.dsp.window.move({ workspace = workspace, follow = false }))
end
for i = 1, 9 do
  workspace_binds(i, hl.dsp.focus({ workspace = i, on_current_monitor = workspaces_on_current_monitor }), i)
end

-- urgent windows get moved to currently used monitor, keeping a more qtile workspace style of handling this
hl.on("window.urgent", function(window)
  if not window then
    return
  end

  local workspace = window.workspace
  if workspace and not workspace.special and workspace.id then
    hl.dispatch(hl.dsp.focus({ workspace = workspace.id, on_current_monitor = true }))
  end

  hl.dispatch(hl.dsp.focus({ window = window }))
end)

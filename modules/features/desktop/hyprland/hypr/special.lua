hl.config({
  binds = {
    hide_special_on_workspace_change = true,
  },
})

hl.workspace_rule({ workspace = "s[true]", gaps_out = { top = 108, right = 192, bottom = 108, left = 192 } })

workspace_binds("A", hl.dsp.workspace.toggle_special(), "special")

-- returning this from a bind callback lets the input through, returning nothing consumes it
local pass = { pass_event = true }

-- runs on every left click press while enabled, so it's only enabled while a special is open
local hide_special = hl.bind("mouse:272", function()
  -- enabled while any special is open, not necessarily the one under the cursor
  local monitor = hl.get_monitor_at_cursor()
  local special = monitor.active_special_workspace
  if not special then
    return pass
  end

  -- a left click outside the windows of the special workspace hides it
  local function point_in(p, x, y, w, h, margin)
    return p.x >= x - margin and p.x < x + w + margin and p.y >= y - margin and p.y < y + h + margin
  end

  local cursor = hl.get_cursor_pos()

  -- the border, drawn outside the window, counts as the window
  for _, w in ipairs(special:get_windows()) do
    if point_in(cursor, w.at.x, w.at.y, w.size.x, w.size.y, window_border) then
      return pass
    end
  end

  -- quickshell menus and popups drawn over it (top and overlay layers)
  for _, l in ipairs(hl.get_layers({ monitor = monitor.name })) do
    if l.mapped and l.layer >= 2 and point_in(cursor, l.x, l.y, l.w, l.h, 0) then
      return pass
    end
  end

  -- toggle_special acts on the focused monitor, focusing the one already focused does nothing
  hl.dispatch(hl.dsp.focus({ monitor = monitor.name }))
  hl.dispatch(hl.dsp.workspace.toggle_special())
end)

-- fires on every monitor when its special opens or closes (with a nil workspace). the bind
-- starts enabled and a stale enabled state only costs the check above
hl.on("workspace.special_active", function()
  local open = false
  for _, m in ipairs(hl.get_monitors()) do
    open = open or m.active_special_workspace ~= nil
  end
  hide_special:set_enabled(open)
end)

hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 6, bezier = "overshot", style = "slidevert" })

-- reverse the horizontal order of the monitors at runtime
function swap_monitors()
  local monitors = hl.get_monitors()
  if #monitors < 2 then
    return
  end

  table.sort(monitors, function(a, b)
    return a.x > b.x
  end)

  local x = 0
  for _, m in ipairs(monitors) do
    hl.monitor({
      output = m.name,
      mode = string.format("%dx%d@%.3f", m.width, m.height, m.refresh_rate),
      position = string.format("%dx%d", x, m.y),
      scale = m.scale,
    })
    x = x + math.floor(m.width / m.scale)
  end
end

-- rotate focus between monitors
hl.bind(mod .. " + period", hl.dsp.focus({ monitor = "+1" }))
hl.bind(mod .. " + SHIFT + period", swap_monitors)

-- use gaps to easily and visually detect which monitor has the focus
-- focused -> one window takes all space, or various windows with little gap
-- unfocused -> use this gap multiplier with one or more windows
local unfocused_gaps = 7

local monitor_rules = {}

local function rules_of(name)
  if not monitor_rules[name] then
    local lone = "w[tv1]s[false]m[" .. name .. "]"
    monitor_rules[name] = {
      lone_gaps = hl.workspace_rule({ workspace = lone, gaps_in = 0, gaps_out = 0 }),
      lone_window = hl.window_rule({
        match = { float = false, workspace = lone },
        border_size = 0,
        rounding = 0,
        no_shadow = true,
      }),

      -- every window adds its own gaps_in, so 2/3 of it keeps them close to gaps_out
      unfocused = hl.workspace_rule({
        workspace = "s[false]m[" .. name .. "]",
        gaps_in = math.floor(window_gaps * unfocused_gaps / 1.5),
        gaps_out = window_gaps * unfocused_gaps,
      }),
    }
  end
  return monitor_rules[name]
end

-- inside monitor.focused the active monitor is still the previous one, so it comes as argument
local function update_monitor_rules(focused)
  focused = focused or hl.get_active_monitor()
  local monitors = hl.get_monitors()

  for _, m in ipairs(monitors) do
    local is_focused = #monitors == 1 or (focused and m.name == focused.name)
    local rules = rules_of(m.name)
    rules.lone_gaps:set_enabled(is_focused)
    rules.lone_window:set_enabled(is_focused)
    rules.unfocused:set_enabled(not is_focused)
  end
end

hl.on("monitor.focused", update_monitor_rules)
hl.on("workspace.move_to_monitor", function()
  update_monitor_rules()
  local _, rules = next(monitor_rules)
  local enabled = rules.lone_window:is_enabled()
  rules.lone_window:set_enabled(not enabled)
  rules.lone_window:set_enabled(enabled)
end)

-- these pass the added or removed monitor, not the focused one
hl.on("monitor.added", function()
  update_monitor_rules()
end)
hl.on("monitor.removed", function()
  update_monitor_rules()
end)
update_monitor_rules()

hl.env("HYPRCURSOR_THEME", cursorName)
hl.env("HYPRCURSOR_SIZE", cursorSize)
hl.env("HYPRSHOT_DIR", screenshotDir)
hl.env("NIXOS_OZONE_WL", "1")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

hl.on("hyprland.start", function()
  hl.exec_cmd("hyprctl setcursor " .. cursorName .. " " .. cursorSize)
  hl.exec_cmd("wl-paste --type text --watch cliphist store")
  hl.exec_cmd("wl-paste --type image --watch cliphist store")

  -- nuclear option
  hl.timer(function()
    hl.exec_cmd("kill $(pidof xdg-desktop-portal-gnome)")
  end, { timeout = 2000, type = "oneshot" })

  hl.timer(function()
    hl.exec_cmd(gnomePortal)
  end, { timeout = 3000, type = "oneshot" })
end)

hl.config({
  general = {
    gaps_in = window_gaps,
    gaps_out = window_gaps,
    border_size = window_border,

    col = {
      active_border = { colors = { primary, secondary, tertiary }, angle = 10 },
      inactive_border = surface_bright,
    },

    layout = "dwindle",

    allow_tearing = true,

    snap = {
      enabled = true,
      window_gap = 15,
      monitor_gap = 25,
      border_overlap = true,
    },
  },

  decoration = {
    rounding = window_rounding,
    rounding_power = 2,

    blur = {
      enabled = true,
      size = 2,
      passes = 1,
      vibrancy = 0.1696,
      brightness = 0.5,
      special = true,
    },

    shadow = {
      enabled = true,
      range = 4,
      render_power = 3,
      color = shadow,
    },
  },

  input = {
    kb_layout = kb_layout,
    kb_variant = kb_variant,
    follow_mouse = 1,
    focus_on_close = 1,

    -- -1.0 - 1.0, 0 means no modification.
    sensitivity = -0.6,

    touchpad = {
      natural_scroll = true,
      disable_while_typing = false,
      scroll_factor = 1.4,
    },
  },

  dwindle = {
    force_split = 0,
    split_width_multiplier = 1.0,
    use_active_for_splits = true,
    preserve_split = true,
  },

  binds = {
    window_direction_monitor_fallback = false,
    hide_special_on_workspace_change = true,
  },

  misc = {
    disable_splash_rendering = true,
    disable_hyprland_logo = true,
    always_follow_on_dnd = false,
    animate_manual_resizes = false,
    enable_swallow = true,
  },
})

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

hl.workspace_rule({ workspace = "s[true]", gaps_out = { top = 108, right = 192, bottom = 108, left = 192 } })
-- hyprland has no sensitivity setting under input.touchpad, and device rules
-- need an exact device name, so every touchpad is read from the kernel and
-- named the way hyprland does it internally: deviceNameToInternalString
-- lowercases and turns spaces, commas and newlines into dashes
local function to_internal_name(name)
  return (name:lower():gsub("[ ,\n]", "-"))
end

local devices = io.open("/proc/bus/input/devices")

if devices then
  for line in devices:lines() do
    local name = line:match('^N: Name="(.*)"$')

    if name and name:lower():find("touchpad", 1, true) then
      hl.device({
        name = to_internal_name(name),
        sensitivity = touchpad_sensitivity,
      })
    end
  end

  devices:close()
end

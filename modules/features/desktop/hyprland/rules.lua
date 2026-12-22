local small = "(monitor_w*0.4) (monitor_h*0.5)"
local big = "(monitor_w*0.75) (monitor_h*0.85)"

local function floatCentered(match, size)
  hl.window_rule({ match = match, float = true, center = true, size = size })
end

local function centeredBig(class)
  hl.window_rule({ match = { class = class }, center = true, size = big })
end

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

-- decoration tweaks
hl.window_rule({ match = { class = "^(com.mitchellh.ghostty)$" }, no_blur = true })
hl.window_rule({ match = { focus = 0 }, no_shadow = true })
-- a bit rounder than the tiled ones
hl.window_rule({ match = { float = true }, rounding = window_rounding + 2 })

-- floating + centered dialogs
floatCentered({ class = "^(pavucontrol)$" }, small)
floatCentered({ title = "^(Enter name of file to save to…)$" }, small)
floatCentered({ class = "^(blueman-manager)$" }, small)
floatCentered({ class = "^(nm-applet)$" }, small)
floatCentered({ class = "^(nm-connection-editor)$" }, small)
floatCentered({ class = "^(blueman)$" }, small)
floatCentered({ class = "^(kitty)$" }, "(monitor_w*0.5) (monitor_h*0.6)")
floatCentered({ title = "^(Lista de amigos)$" }, "(monitor_w*0.4) (monitor_h*0.55)")

-- centered, not floating
centeredBig("^(discord)$")
centeredBig("^(Spotify)$")

-- don't let windows force maximize
hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })

-- fullscreen and vsync for games (false to tear, true to cap)
local games = {
  { game = "^(Stardew Valley)$", vsync = true },
  { game = "^(cs2)$", vsync = false },
  { game = "^(steam_app_22380)$", vsync = true },
  { game = "^(steam_app_1145360)$", vsync = true },
  { game = "^(steam_app_3241660)$", vsync = true },
  { game = "^(steam_app_553420)$", vsync = true },
  { game = "^(steam_app_367520)$", vsync = true }, -- hollow knight (proton)
  { game = "^(Hollow Knight Silksong)$", vsync = false },
  { game = "^(steam_app_499170)$", vsync = false }, -- order of the sinking star (proton)
  { game = "^(com\\.mojang\\.minecraft)$", vsync = false },
}
for _, g in ipairs(games) do
  hl.window_rule({ match = { class = g.game }, fullscreen = true, immediate = not g.vsync })
end

-- the quickshell menu pops in and out at once, it animates its own page switches
hl.layer_rule({ match = { namespace = "^(quickshell:menu)$" }, no_anim = true })

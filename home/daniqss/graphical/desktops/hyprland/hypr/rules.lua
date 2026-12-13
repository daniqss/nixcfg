local small = "(monitor_w*0.4) (monitor_h*0.5)"
local big = "(monitor_w*0.75) (monitor_h*0.85)"

local function floatCentered(match, size)
  hl.window_rule({ match = match, float = true, center = true, size = size })
end

local function centeredBig(class)
  hl.window_rule({ match = { class = class }, center = true, size = big })
end

hl.workspace_rule({ workspace = "w[tv1]s[false]", gaps_in = 0, gaps_out = 0 })
hl.window_rule({
  match = { float = false, workspace = "w[tv1]s[false]" },
  border_size = 0,
  rounding = 0,
  no_shadow = true,
})

-- decoration tweaks
hl.window_rule({ match = { class = "^(com.mitchellh.ghostty)$" }, no_blur = true })
hl.window_rule({ match = { focus = 0 }, no_shadow = true })
hl.window_rule({ match = { float = true }, rounding = 12 })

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
  { game = "^(Minecraft [0-9]+(\\.[0-9]+)*$)", vsync = false },
}
for _, g in ipairs(games) do
  hl.window_rule({ match = { class = g.game }, fullscreen = true, immediate = not g.vsync })
end

-- the quickshell menu pops in and out at once, it animates its own page switches
hl.layer_rule({ match = { namespace = "^(quickshell:menu)$" }, no_anim = true })

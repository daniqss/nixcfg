hl.config({
  general = {
    snap = {
      enabled = true,
      window_gap = 15,
      monitor_gap = 25,
      border_overlap = true,
    },
  },

  misc = {
    enable_swallow = true,
  },
})

hl.bind(mod .. " + W", hl.dsp.window.close())
hl.bind(mod .. " + Q", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + F", hl.dsp.window.fullscreen())

local small = "(monitor_w*0.4) (monitor_h*0.5)"
local big = "(monitor_w*0.75) (monitor_h*0.85)"

local function floatCentered(match, size)
  hl.window_rule({ match = match, float = true, center = true, size = size })
end

local function centeredBig(class)
  hl.window_rule({ match = { class = class }, center = true, size = big })
end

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

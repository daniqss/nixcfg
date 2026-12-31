hl.config({
  input = {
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

  misc = {
    always_follow_on_dnd = false,
  },
})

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

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- cycle workspaces with the mouse wheel
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e+1" }))

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

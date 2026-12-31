hl.env("HYPRSHOT_DIR", screenshotDir)

local screenshot = 'flock -n -o "$XDG_RUNTIME_DIR/hyprshot.lock" hyprshot -m region'
hl.bind("Print", hl.dsp.exec_cmd(screenshot), { locked = true })
hl.bind(mod .. " + M", hl.dsp.exec_cmd(screenshot), { locked = true })

-- mandra menus accessed through global shortcuts
-- using ipc add latency related to creating the qs ipc processes
if quickshell_enabled then
  local menu_binds = {
    { "TAB", "launcher" },
    { "C", "clipboard" },
    { "E", "emoji" },
    { "S", "sound" },
    { "B", "bluetooth" },
    { "P", "power" },
  }
  for _, b in ipairs(menu_binds) do
    hl.bind(mod .. " + " .. b[1], hl.dsp.global("quickshell:menu-toggle-" .. b[2]))
  end

  hl.bind(mod .. " + Z", hl.dsp.global("quickshell:bar-toggle"))
end

-- the quickshell menu pops in and out at once, it animates its own page switches
hl.layer_rule({ match = { namespace = "^(quickshell:menu)$" }, no_anim = true })

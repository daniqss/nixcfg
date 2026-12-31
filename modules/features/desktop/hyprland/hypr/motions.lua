hl.config({
  binds = {
    window_direction_monitor_fallback = false,
  },
})

local directions = {
  { key = "H", dir = "l", x = -30, y = 0 },
  { key = "J", dir = "d", x = 0, y = 30 },
  { key = "K", dir = "u", x = 0, y = -30 },
  { key = "L", dir = "r", x = 30, y = 0 },
}
for _, d in ipairs(directions) do
  hl.bind(mod .. " + " .. d.key, hl.dsp.focus({ direction = d.dir }))
  hl.bind(mod .. " + SHIFT + " .. d.key, hl.dsp.window.swap({ direction = d.dir }), { repeating = true })
  hl.bind(
    mod .. " + CTRL + " .. d.key,
    hl.dsp.window.resize({ x = d.x, y = d.y, relative = true }),
    { repeating = true }
  )
end

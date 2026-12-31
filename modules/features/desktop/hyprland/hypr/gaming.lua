hl.config({
  general = {
    allow_tearing = true,
  },
})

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

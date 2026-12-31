hl.config({
  general = {
    border_size = window_border,

    col = {
      active_border = { colors = { primary, secondary, tertiary }, angle = 10 },
      inactive_border = surface_bright,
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

  misc = {
    disable_splash_rendering = true,
    disable_hyprland_logo = true,
  },
})

hl.window_rule({ match = { class = "^(com.mitchellh.ghostty)$" }, no_blur = true })
hl.window_rule({ match = { focus = 0 }, no_shadow = true })
-- a bit rounder than the tiled ones
hl.window_rule({ match = { float = true }, rounding = window_rounding + 2 })

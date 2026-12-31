hl.config({
  general = {
    gaps_in = window_gaps,
    gaps_out = window_gaps,

    layout = "dwindle",
  },

  dwindle = {
    force_split = 0,
    split_width_multiplier = 1.0,
    use_active_for_splits = true,
    preserve_split = true,
  },
})

hl.bind(mod .. " + O", hl.dsp.window.pseudo())
hl.bind(mod .. " + I", hl.dsp.layout("togglesplit"))

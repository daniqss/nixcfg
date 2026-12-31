hl.config({
  input = {
    kb_layout = kb_layout,
    kb_variant = kb_variant,
  },
})

-- toggle keyboard layout (swaps which of es/us is active)
hl.bind(mod .. " + SPACE", function()
  -- kb_variant is positional, so it has to be swapped along with kb_layout
  if hl.get_config("input.kb_layout"):find("^es") then
    hl.config({ input = { kb_layout = "us,es", kb_variant = "altgr-intl," } })
  else
    hl.config({ input = { kb_layout = "es,us", kb_variant = ",altgr-intl" } })
  end
end)

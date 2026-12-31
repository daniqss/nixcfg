hl.env("HYPRCURSOR_THEME", cursorName)
hl.env("HYPRCURSOR_SIZE", cursorSize)
hl.env("NIXOS_OZONE_WL", "1")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

hl.on("hyprland.start", function()
  hl.exec_cmd("hyprctl setcursor " .. cursorName .. " " .. cursorSize)
  hl.exec_cmd("wl-paste --type text --watch cliphist store")
  hl.exec_cmd("wl-paste --type image --watch cliphist store")

  -- nuclear option
  hl.timer(function()
    hl.exec_cmd("kill $(pidof xdg-desktop-portal-gnome)")
  end, { timeout = 2000, type = "oneshot" })

  hl.timer(function()
    hl.exec_cmd(gnomePortal)
  end, { timeout = 3000, type = "oneshot" })
end)

_: {
  flake.modules.homeManager.default = {config, ...}: {
    services.polkit-gnome.enable = config.graphical.enable;
  };
}

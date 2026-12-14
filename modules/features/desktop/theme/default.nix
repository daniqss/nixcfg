_: {
  flake.modules.nixos.default = {
    outputs,
    username,
    lib,
    config,
    ...
  }: let
    cfg = config.theme;
  in {
    options.theme = outputs.lib.mkThemeOptions cfg;

    # the home-manager user follows the host theme unless its home.nix sets another one
    config.home-manager.users.${username}.theme = {
      name = lib.mkDefault cfg.name;
      wallpaper = lib.mkDefault cfg.wallpaper;
    };
  };

  flake.modules.homeManager.default = {
    outputs,
    config,
    ...
  }: {
    options.theme = outputs.lib.mkThemeOptions config.theme;
  };
}

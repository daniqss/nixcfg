_: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: {
    config = lib.mkIf config.graphical.desktops.hyprland.enable {
      services.hyprsunset = {
        enable = true;
        package = pkgs.hyprsunset;

        settings = {
          profile = [
            {
              time = "7:30";
              temperature = 6500;
              identity = true;
            }
            {
              time = "21:00";
              temperature = 3000;
            }
          ];
        };
      };
    };
  };
}

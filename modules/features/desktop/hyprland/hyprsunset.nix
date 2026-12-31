{inputs, ...}: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    hyprlandPkgs = inputs.nixpkgs-hyprland.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  in {
    config = lib.mkIf config.graphical.enable {
      services.hyprsunset = {
        enable = true;
        package = hyprlandPkgs.hyprsunset;

        settings = {
          profile = [
            {
              time = "7:30";
              temperature = 6500;
              identity = true;
            }
            {
              time = "19:00";
              temperature = 3000;
            }
          ];
        };
      };
    };
  };
}

{
  pkgs,
  lib,
  config,
  ...
}: let
  inherit (lib) mkIf mkEnableOption mkDefault;
in {
  imports = [
    ./minecraft.nix
    ./hollowknight.nix
  ];

  options.graphical.gaming.enable = mkEnableOption "enable gaming packages session";

  config = mkIf config.graphical.gaming.enable {
    graphical.gaming = {
      minecraft.enable = mkDefault true;
      hollowknight.enable = mkDefault false;
    };

    programs.mangohud = {
      enable = true;

      settings = {
        fps = true;
        frametime = true;
        frame_timing = true;
        cpu_stats = true;
        cpu_temp = true;
        gpu_stats = true;
        gpu_temp = true;
        ram = true;
        vram = true;

        position = "top-right";
        toggle_hud = "Shift_R+F12";
      };
    };

    home.packages = with pkgs; [
      # tetris clon
      apotris
    ];
  };
}

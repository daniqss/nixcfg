{self, ...}: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    inherit (pkgs) ghostty alacritty;
    cfg = config.graphical.emulators;
  in {
    options.graphical.emulators =
      self.lib.mkProgramGroupOptions {
        description = "available terminal emulators";
        packages = [ghostty alacritty];
        default = ghostty;
      }
      // {
        font = self.lib.mkFontOptions {
          family = "CaskaydiaCove Nerd Font Mono";
          size = 13;
        };
      };

    config.xdg.terminal-exec = lib.mkIf cfg.enable {
      enable = true;
      settings.default = [cfg.${lib.getName cfg.default}.desktopId];
    };
  };
}

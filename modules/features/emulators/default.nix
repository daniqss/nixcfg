{self, ...}: {
  flake.modules.homeManager.default = {pkgs, ...}: {
    options.graphical.emulators =
      self.lib.mkProgramGroupOptions {
        description = "available terminal emulators";
        packages = with pkgs; [ghostty alacritty];
        default = pkgs.ghostty;
      }
      // {
        font = self.lib.mkFontOptions {
          family = "CaskaydiaCove Nerd Font Mono";
          size = 13;
        };
      };
  };
}

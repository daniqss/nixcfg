{self, ...}: {
  flake.modules.homeManager.default = {
    config,
    pkgs,
    lib,
    ...
  }: let
    inherit (pkgs) chromium google-chrome;
    inherit (lib) mkIf;
    cfg = config.graphical.browsers;
    availableBrowsers = [chromium google-chrome];
  in {
    options.graphical.browsers = lib.mkOption {
      type = lib.types.submodule {
        options = {
          enable = lib.mkEnableOption "use browsers from home manager";

          dev = self.lib.mkEnumPackageOption {
            packages = availableBrowsers;
            default = chromium;
            description = "dev browser";
          };

          media = self.lib.mkEnumPackageOption {
            packages = availableBrowsers;
            default = google-chrome;
            description = "multimedia browser";
          };
        };
      };

      description = "used browsers";
    };

    config = mkIf (cfg.enable && !config.platform.isNixOS) {
      home.packages = [pkgs.firefox];
    };
  };
}

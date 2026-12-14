{
  config,
  outputs,
  pkgs,
  lib,
  ...
}: let
  inherit (pkgs) chromium google-chrome;
  inherit (lib) mkIf;
  inherit (outputs.lib) mkEnumPackageOption;
  cfg = config.graphical.browsers;
  availableBrowsers = [chromium google-chrome];
in {
  imports = [
    ./chromium.nix
    ./chrome.nix
    ./homelab.nix
  ];

  options.graphical.browsers = lib.mkOption {
    type = lib.types.submodule {
      options = {
        enable = lib.mkEnableOption "use browsers from home manager";

        dev = mkEnumPackageOption {
          packages = availableBrowsers;
          default = chromium;
          description = "dev browser";
        };

        media = mkEnumPackageOption {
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
}

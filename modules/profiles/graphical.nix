_: {
  flake.modules.homeManager.default = {
    lib,
    config,
    ...
  }: let
    inherit (lib) mkDefault mkIf mkEnableOption;
  in {
    options.graphical.enable = mkEnableOption "Enable graphical session";

    config = mkIf config.graphical.enable {
      graphical = {
        desktops.enable = mkDefault true;
        browsers = {
          enable = mkDefault true;
        };

        emulators.enable = mkDefault true;

        misc = {
          enable = mkDefault true;
          personal.enable = mkDefault true;
          work.enable = mkDefault false;
        };

        gaming.enable = mkDefault true;
      };

      home.sessionVariables = {
        XDG_DESKTOP_DIR = "$HOME";
        XDG_DOCUMENTS_DIR = "$HOME/Documents";
        XDG_DOWNLOAD_DIR = "$HOME/Downloads";
        XDG_PICTURES_DIR = "$HOME/Pictures";
        XDG_SCREENSHOTS_DIR = "$HOME/Pictures/screenshots";
        XDG_VIDEOS_DIR = "$HOME/Videos";
      };
    };
  };
}

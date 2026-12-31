# mandra lives in its own repo, this only feeds it the desktop's settings
{inputs, ...}: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    cfg = config.graphical.quickshell;
  in {
    imports = [inputs.mandra.homeManagerModules.default];

    options.graphical.quickshell.enable = lib.mkEnableOption "mandra, the quickshell bar" // {default = config.graphical.enable;};

    config = lib.mkIf cfg.enable {
      programs.mandra = {
        enable = true;

        # the one gtk and qt use, with the folders in the wallpaper color
        iconTheme = {inherit (config.theme.icons) name package;};

        # applied live, the shell watches the file
        settings = {
          window = {
            inherit (config.graphical.hyprland.windows) gaps border rounding;
          };

          # mandra draws the wallpaper itself, on the background layer
          wallpaper = "${config.theme.wallpaper}";
          colorsFile = "${config.theme.generated}/mandra-colors.json";
        };
      };

      # qmlls for the editor, see dev/editors/settings.json
      home.packages = [pkgs.kdePackages.qtdeclarative];
    };
  };
}

# color theme and wallpaper, set on the host and followed by its users unless they pick another one
_: let
  themes = import ./_themes.nix;

  themeOptions = {
    lib,
    config,
    ...
  }: let
    inherit (lib) mkOption types;
  in {
    options.theme = {
      name = mkOption {
        type = types.enum (builtins.attrNames themes);
        default = "monokai-pro-spectrum";
        description = "color theme from ./_themes.nix used by the editors, limine...";
      };

      wallpaper = mkOption {
        type = types.path;
        default = ../../../../assets/wallpapers/rhythmofwar-wallpaper-1920x1080.jpg;
        description = "wallpaper shown by awww and hyprlock, matugen generates the desktop colors from it";
      };

      colors = mkOption {
        type = types.attrs;
        readOnly = true;
        default = themes.${config.theme.name};
        defaultText = lib.literalMD "the theme named by `theme.name`";
        description = "the selected theme, see ./_themes.nix";
      };
    };
  };
in {
  flake.modules.nixos.default = {
    lib,
    config,
    ...
  }: {
    imports = [themeOptions];

    config.home-manager.sharedModules = [
      {
        theme = {
          name = lib.mkDefault config.theme.name;
          wallpaper = lib.mkDefault config.theme.wallpaper;
        };
      }
    ];
  };

  flake.modules.homeManager.default = themeOptions;
}

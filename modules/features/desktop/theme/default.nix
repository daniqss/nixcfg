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
        description = "wallpaper shown by mandra and hyprlock, matugen generates the desktop colors from it";
      };

      # not under theme.colors, that one is the editor theme
      matugen = {
        hue = mkOption {
          type = types.ints.between 0 359;
          default = 280;
          description = "hue in degrees, of the wallpaper's candidate source colors the nearest to it is used";
        };

        minChroma = mkOption {
          type = types.numbers.between 0 1;
          default = 0.05;
          description = "candidates grayer than this (max - min of rgb, 0 to 1) only win when every candidate is";
        };

        source = mkOption {
          type = types.nullOr (types.strMatching "#[0-9a-fA-F]{6}");
          default = null;
          example = "#3f2247";
          description = "source color for the generated colors, skips picking one from the wallpaper";
        };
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
          matugen = lib.mapAttrs (_: lib.mkDefault) config.theme.matugen;
        };
      }
    ];
  };

  flake.modules.homeManager.default = themeOptions;
}

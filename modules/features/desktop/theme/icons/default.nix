_: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    package = pkgs.morewaita-matugen.override {
      colorFile = "${config.theme.generated}/folder-color";
    };
  in {
    options.theme.icons = {
      name = lib.mkOption {
        type = lib.types.str;
        readOnly = true;
        default = package.themeName;
        description = "name of the icon theme gtk, qt and mandra use";
      };

      package = lib.mkOption {
        type = lib.types.package;
        readOnly = true;
        default = package;
        defaultText = lib.literalMD "`pkgs.morewaita-matugen` with the folder color from `theme.generated`";
        description = "icon theme with the recolored folders, it needs theme.icons.inherited installed too";
      };

      inherited = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        readOnly = true;
        default = package.inherited;
        description = "the icon themes theme.icons.package inherits from";
      };
    };
  };
}

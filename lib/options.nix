# option generators for groups of interchangeable programs (shells, terminal emulators...)
# the group picks a default package and each program module declares its own enable,
# which defaults to whether it's the group default
{
  inputs,
  outputs,
}: let
  inherit (inputs.nixpkgs) lib;
  inherit (outputs.lib) themes;

  inherit (lib) mkOption mkEnableOption types;

  # enum of packages, compared by name so overridden packages are still accepted
  packageEnum = packages: let
    names = map lib.getName packages;
  in
    lib.mkOptionType {
      name = "packageEnum";
      description = "one of ${lib.concatMapStringsSep ", " (n: "pkgs.${n}") names}";
      descriptionClass = "conjunction";
      check = p: lib.isDerivation p && builtins.elem (lib.getName p) names;
      merge = lib.mergeEqualOption;
    };

  # option holding one of `packages`
  mkEnumPackageOption = {
    packages,
    default,
    description,
  }:
    mkOption {
      type = packageEnum packages;
      inherit default description;
    };
in {
  inherit packageEnum mkEnumPackageOption;

  # option holding "native", for a program's built-in feature, or one of `packages` replacing it
  mkNativeOrPackageOption = {
    packages,
    default ? "native",
    description,
  }:
    mkOption {
      type = types.either (types.enum ["native"]) (packageEnum packages);
      inherit default description;
    };

  # `enable` and `default` options of a program group, `packages` being the available programs
  mkProgramGroupOptions = {
    description,
    packages,
    default,
  }: {
    enable = mkEnableOption "the default program of the group";
    default = mkEnumPackageOption {inherit packages default description;};
  };

  # enable option of a program inside a group, `group` being its config
  mkProgramEnableOption = group: name:
    mkOption {
      type = types.bool;
      default = group.enable && lib.getName group.default == name;
      defaultText = lib.literalMD "whether `${name}` is the group default";
      description = "Whether to enable ${name}.";
    };

  # `theme` options, declared both in nixos and home-manager
  mkThemeOptions = cfg: {
    name = mkOption {
      type = types.enum (builtins.attrNames themes);
      default = "monokai-pro-spectrum";
      description = "color theme from lib/themes.nix used by the editors, limine...";
    };

    wallpaper = mkOption {
      type = types.path;
      default = ../assets/wallpapers/rhythmofwar-wallpaper-1920x1080.jpg;
      description = "wallpaper shown by awww and hyprlock, matugen generates the desktop colors from it";
    };

    colors = mkOption {
      type = types.attrs;
      readOnly = true;
      default = themes.${cfg.name};
      defaultText = lib.literalExpression "outputs.lib.themes.\${config.theme.name}";
      description = "the selected theme, see lib/themes.nix";
    };
  };

  mkFontOptions = {
    family,
    size,
  }: {
    family = mkOption {
      type = types.str;
      default = family;
      description = "font family";
    };

    size = mkOption {
      type = types.ints.positive;
      default = size;
      description = "font size";
    };
  };
}

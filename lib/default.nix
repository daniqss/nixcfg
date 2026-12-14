{
  mkOption,
  mkEnableOption,
  types,
  concatMapStringsSep,
  getName,
  mergeEqualOption,
  isDerivation,
  mkOptionType,
  literalMD,
}: let
  # enum of packages, compared by name so overridden packages are still accepted
  packageEnum = packages: let
    names = map getName packages;
  in
    mkOptionType {
      name = "packageEnum";
      description = "one of ${concatMapStringsSep ", " (n: "pkgs.${n}") names}";
      descriptionClass = "conjunction";
      check = p: isDerivation p && builtins.elem (getName p) names;
      merge = mergeEqualOption;
    };
in {
  inherit packageEnum;

  # `enable` and `default` options of a program group, `packages` being the available programs
  mkProgramGroupOptions = {
    description,
    packages,
    default,
  }: {
    enable = mkEnableOption "the default program of the group";

    default = mkOption {
      type = packageEnum packages;
      inherit default description;
    };
  };

  # enable option of a program inside a group, `group` being its config
  mkProgramEnableOption = group: name:
    mkOption {
      type = types.bool;
      default = group.enable && getName group.default == name;
      defaultText = literalMD "whether `${name}` is the group default";
      description = "Whether to enable ${name}.";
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

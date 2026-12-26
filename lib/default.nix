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
      default = group.enable && getName group.default == name;
      defaultText = literalMD "whether `${name}` is the group default";
      description = "Whether to enable ${name}.";
    };

  # lib.mkOrder priority that puts the group default first in a merged list
  terminalExecPriority = group: name:
    if getName group.default == name
    then 500
    else 1000;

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

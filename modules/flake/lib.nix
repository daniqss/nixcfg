{lib, ...}: {
  flake.lib = import ../../lib {
    inherit (lib) mkOption mkEnableOption mkOptionType types getName isDerivation mergeEqualOption concatMapStringsSep literalMD;
  };
}

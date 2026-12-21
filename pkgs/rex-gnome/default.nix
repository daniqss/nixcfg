# releases only ship an x86_64 binary, other platforms build it, zig and rust included
# bump the version in both bin.nix and source.nix
{
  stdenv,
  callPackage,
}: let
  fromSource = callPackage ./source.nix {};
  prebuilt = callPackage ./bin.nix {};
  package =
    if stdenv.hostPlatform.system == "x86_64-linux"
    then prebuilt
    else fromSource;
in
  package.overrideAttrs (old: {
    passthru = (old.passthru or {}) // {inherit fromSource;};
  })

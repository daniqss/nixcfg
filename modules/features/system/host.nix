_: let
  host = {lib, ...}: {
    options.host.isLaptop = lib.mkEnableOption "laptop specific config, like battery friendly defaults";
  };
in {
  flake.modules.nixos.default = host;
  flake.modules.homeManager.default = host;
}

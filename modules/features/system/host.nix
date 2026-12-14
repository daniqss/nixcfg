# facts about the machine, declared on both sides, nixos hands its values down to every user
_: let
  host = {lib, ...}: {
    options.host.isLaptop = lib.mkEnableOption "laptop specific config, like battery friendly defaults";
  };
in {
  flake.modules.nixos.default = host;
  flake.modules.homeManager.default = host;
}

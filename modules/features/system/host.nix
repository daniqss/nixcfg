_: let
  shared = {lib, ...}: {
    options.host = {
      name = lib.mkOption {
        type = lib.types.str;
        description = "hostname";
      };

      isLaptop = lib.mkEnableOption "laptop specific config, like battery friendly defaults";

      flakeDir = lib.mkOption {
        type = lib.types.str;
        description = "where this repo is cloned, nh and the out of store symlinks point into it";
      };
    };
  };
in {
  flake.modules.nixos.default = {
    config,
    lib,
    ...
  }: {
    imports = [shared];

    networking.hostName = config.host.name;
    host.flakeDir = lib.mkDefault "${config.users.users.${config.host.admin}.home}/nixcfg";

    home-manager.sharedModules = [
      {host = {inherit (config.host) name isLaptop flakeDir;};}
    ];
  };

  flake.modules.homeManager.default = {
    lib,
    config,
    ...
  }: {
    imports = [shared];

    host.flakeDir = lib.mkDefault "${config.home.homeDirectory}/nixcfg";
  };
}

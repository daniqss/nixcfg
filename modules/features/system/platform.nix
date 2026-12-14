_: {
  flake.modules.homeManager.default = {
    lib,
    config,
    ...
  }: {
    options = {
      platform = {
        isNixOS = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = ''
            whether this home configuration is evaluated as a nixos module or as a
            standalone home-manager configuration on a foreign distro, set by modules/core/users.nix
          '';
        };

        autoCloneFlake = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "clone the nixcfg repo into nixcfg.flakeDir during activation if missing";
        };
      };

      nixcfg.flakeDir = lib.mkOption {
        type = lib.types.str;
        default = "${config.home.homeDirectory}/nixcfg";
        defaultText = lib.literalExpression ''"''${config.home.homeDirectory}/nixcfg"'';
        description = "where this repo is cloned, out of store symlinks point into it";
      };
    };
  };
}

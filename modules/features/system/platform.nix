_: {
  flake.modules.homeManager.default = {lib, ...}: {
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
          description = "clone the nixcfg repo into host.flakeDir during activation if missing";
        };
      };
    };
  };
}

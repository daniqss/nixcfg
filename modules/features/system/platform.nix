_: {
  flake.modules.homeManager.default = {
    isNixOS,
    lib,
    ...
  }: {
    options.platform = {
      isNixOS = lib.mkOption {
        type = lib.types.bool;
        default = isNixOS;
        description = ''
          whether this home configuration is evaluated as a nixos module or as a
          standalone home-manager configuration on a foreign distro
        '';
      };

      autoCloneFlake = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "clone the nixcfg repo into flakeDir during activation if missing";
      };
    };
  };
}

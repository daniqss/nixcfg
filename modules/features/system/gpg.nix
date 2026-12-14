_: {
  flake.modules.nixos.default = {
    lib,
    config,
    ...
  }: let
    ttlCache =
      if config.host.isLaptop
      then 3600
      else 43200;
  in {
    options.common.gpg.enable = lib.mkEnableOption "enable gpg agent with ssh support";

    config = lib.mkIf config.common.gpg.enable {
      home-manager.users.${config.nixcfg.admin}.terminal.git.signing.enable = true;

      programs.gnupg = {
        agent = {
          enable = true;
          enableSSHSupport = true;

          settings = {
            default-cache-ttl = ttlCache;
            max-cache-ttl = ttlCache;
          };
        };
      };
    };
  };
}

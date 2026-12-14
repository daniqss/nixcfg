_: {
  flake.modules.nixos.default = {
    lib,
    config,
    ...
  }: let
    cfg = config.common.ssh;
  in {
    options.common.ssh = {
      enable = lib.mkEnableOption "enable the openssh server";

      passwordAuthentication = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "allow password logins, disable once authorizedKeys are set";
      };

      permitRootLogin = lib.mkOption {
        type = lib.types.enum ["yes" "no" "prohibit-password" "forced-commands-only"];
        default = "no";
        description = "whether root can log in over ssh";
      };

      authorizedKeys = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        description = "public keys allowed to log in as the admin user";
      };
    };

    config = lib.mkIf cfg.enable {
      services.openssh = {
        enable = true;
        openFirewall = true;
        settings = {
          PasswordAuthentication = cfg.passwordAuthentication;
          KbdInteractiveAuthentication = cfg.passwordAuthentication;
          PermitRootLogin = cfg.permitRootLogin;
        };
      };

      users.users.${config.nixcfg.admin}.openssh.authorizedKeys.keys = cfg.authorizedKeys;
    };
  };
}

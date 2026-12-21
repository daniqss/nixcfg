# rex login server, reachable from the tailnet through tailscale serve
# auth using tailscale
{inputs, ...}: {
  flake.modules.nixos.default = {
    config,
    lib,
    ...
  }: let
    inherit (lib) mkEnableOption mkIf mkOption types;
    cfg = config.server.rex;
    serve = config.services.rex.loginServer.tailscaleServe;
  in {
    imports = [inputs.rex.nixosModules.default];

    options.server.rex = {
      enable = mkEnableOption "rex login server, through tailscale serve";

      principals = mkOption {
        type = types.listOf types.str;
        example = ["tailscale:alice@example.com"];
        description = "principals allowed to act as the admin of the host, usually its tailscale login";
      };

      url = mkOption {
        type = types.str;
        readOnly = true;
        default = "https://${config.nixcfg.admin}@${config.server.caddy.domain}:${toString serve.httpsPort}";
        description = "address the clients reach the admin's rex server at";
      };
    };

    config = mkIf cfg.enable {
      assertions = [
        {
          assertion = config.common.tailscale.enable;
          message = "server.rex needs common.tailscale, the login server is only reachable through tailscale serve";
        }
      ];

      services.rex.loginServer = {
        enable = true;
        # starts on the first connection instead of at boot
        socketActivation = true;
        accounts.${config.nixcfg.admin}.principals = cfg.principals;
        tailscaleServe.enable = true;
      };
    };
  };
}

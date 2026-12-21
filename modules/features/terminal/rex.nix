# rex cli, its terminfo and the ssh guard for hosts without it
# graphical sessions also get rex-gnome, with every rex server of the flake, see ../services/rex.nix
{
  inputs,
  self,
  lib,
  ...
}: let
  servers =
    self.nixosConfigurations
    |> lib.filterAttrs (_: host: host.config.server.rex.enable)
    |> lib.mapAttrsToList (hostname: host: {
      label = hostname;
      address = host.config.server.rex.url;
    });
in {
  flake.modules.homeManager.default = {
    config,
    lib,
    ...
  }: let
    inherit (lib) mkEnableOption mkIf;
  in {
    imports = [inputs.rex.homeManagerModules.default];

    options.terminal.rex.enable = mkEnableOption "rex, the terminal multiplexer, as a client of the tailnet servers";

    config = mkIf config.terminal.rex.enable {
      programs.rex.enable = true;

      programs.rex-gnome = mkIf config.graphical.enable {
        enable = true;
        hosts = servers;
      };
    };
  };
}

# rex cli, its terminfo and the ssh guard for hosts without it
# graphical sessions also get rex-rune, a native client, its hosts are added from the app
# the servers of the flake are the hosts with server.rex, see ../services/rex.nix
{inputs, ...}: {
  flake.modules.homeManager.default = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit (lib) mkEnableOption mkIf;
  in {
    imports = [inputs.rex.homeManagerModules.default];

    options.terminal.rex.enable = mkEnableOption "rex, the terminal multiplexer, as a client of the tailnet servers";

    config = mkIf config.terminal.rex.enable {
      programs.rex.enable = true;

      home.packages = mkIf config.graphical.enable [
        inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    };
  };
}

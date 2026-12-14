{
  lib,
  pkgs,
  config,
  ...
}: let
  inherit (lib) mkDefault mkEnableOption;
  cfg = config.dev;
in {
  imports = [
    ./langs
    ./editors
    ./agents
  ];

  options.dev.enable = mkEnableOption "enable editors and langs";

  config = lib.mkIf cfg.enable {
    dev = {
      editors = {
        vscode.enable = mkDefault config.graphical.enable;

        mitos.enable = lib.mkDefault true;
        # nvim.enable = lib.mkDefault false;
        helix.enable = lib.mkDefault false;
        # emacs.enable = lib.mkDefault false;
      };

      agents.claude.enable = mkDefault true;
    };
  };
}

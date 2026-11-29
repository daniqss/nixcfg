{
  lib,
  config,
  ...
}: let
  cfg = config.dev;
in {
  imports = [
    ./langs
    ./editors
    ./agents
  ];

  options.dev.enable = lib.mkEnableOption "enable editors and langs";

  config = lib.mkIf cfg.enable {
    dev.editors.vscode.enable = lib.mkDefault config.graphical.enable;
    dev.editors.nvim.enable = lib.mkDefault true;
    # dev.editors.emacs.enable = lib.mkDefault true;
    dev.editors.helix.enable = lib.mkDefault true;
    dev.editors.mitos.enable = lib.mkDefault true;

    dev.agents.claude.enable = lib.mkDefault true;
  };
}

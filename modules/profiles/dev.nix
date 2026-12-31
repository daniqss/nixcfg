_: {
  flake.modules.homeManager.default = {
    lib,
    config,
    ...
  }: let
    cfg = config.dev;
  in {
    options.dev.enable = lib.mkEnableOption "enable editors and langs";

    config = lib.mkIf cfg.enable {
      dev = {
        editors = {
          vscode.enable = lib.mkDefault config.graphical.enable;

          mitos.enable = lib.mkDefault true;
          # nvim.enable = lib.mkDefault false;
          helix.enable = lib.mkDefault false;
          # emacs.enable = lib.mkDefault false;
        };

        agents.claude.enable = lib.mkDefault true;
      };

      home.sessionVariables = {
        EDITOR = lib.mkDefault "ms";
        VISUAL = lib.mkDefault config.home.sessionVariables.EDITOR;
      };
    };
  };
}

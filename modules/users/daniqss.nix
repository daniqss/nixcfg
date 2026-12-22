_: {
  flake.modules.homeManager.daniqss = {
    lib,
    pkgs,
    config,
    ...
  }: let
    inherit (config.nixcfg) flakeDir;
  in {
    terminal.rex.enable = lib.mkDefault true;

    home = {
      stateVersion = "26.11";

      # some parts of the configuration are symlinked to the nixcfg repo
      # so to achieve actual reproducibility we need to make sure it's cloned before any of those parts are evaluated
      activation.cloneNixcfg = lib.mkIf config.platform.autoCloneFlake (lib.hm.dag.entryBefore ["checkLinkTargets"] ''
        if [ ! -d "${flakeDir}" ]; then
          ${lib.getExe' pkgs.git "git"} clone https://github.com/daniqss/nixcfg "${flakeDir}"
        fi
      '');
    };
  };
}

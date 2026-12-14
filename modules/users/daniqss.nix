_: {
  flake.modules.homeManager.daniqss = {
    username,
    flakeDir,
    lib,
    pkgs,
    config,
    ...
  }: {
    home = {
      inherit username;
      homeDirectory = "/home/${username}";

      stateVersion = "26.11";

      # some parts of the configuration are symlinked to the nixcfg repo
      # so to achieve actual reproducibility we need to make sure it's cloned before any of those parts are evaluated
      activation.cloneNixcfg = lib.mkIf config.platform.autoCloneFlake (lib.hm.dag.entryBefore ["checkLinkTargets"] ''
        if [ ! -d "${flakeDir}" ]; then
          ${lib.getExe' pkgs.git "git"} clone https://github.com/${username}/nixcfg "${flakeDir}"
        fi
      '');
    };
  };
}

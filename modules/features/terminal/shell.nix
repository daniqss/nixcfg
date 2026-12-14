# login shell of the user, picked in home-manager and set up system wide by nixos
_: {
  flake.modules.homeManager.default = {
    outputs,
    pkgs,
    ...
  }: {
    options.terminal.shell = outputs.lib.mkProgramGroupOptions {
      description = ''
        Which shell to use. The package will be installed in NixOS config from this selection
      '';
      packages = with pkgs; [zsh nushell];
      default = pkgs.zsh;
    };
  };

  flake.modules.nixos.default = {
    username,
    config,
    lib,
    ...
  }: let
    inherit (lib) mkIf;
    cfg' = config.home-manager.users.${username};
    shell = cfg'.terminal.shell.default;
  in {
    config = mkIf cfg'.terminal.shell.enable {
      users.users.${username}.shell = shell;
      environment.shells = [shell];

      programs.zsh.enable = cfg'.terminal.shell.zsh.enable;
      # home-manager runs compinit itself, avoid doing it twice
      programs.zsh.enableGlobalCompInit = false;
      environment.pathsToLink = mkIf cfg'.terminal.shell.zsh.enable ["/share/zsh"];
      programs.direnv.enableZshIntegration = cfg'.terminal.shell.zsh.enable;
    };
  };
}

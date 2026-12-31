{self, ...}: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    cfg = config.terminal.shell;
  in {
    options.terminal.shell = self.lib.mkProgramGroupOptions {
      description = "Which shell to use. The package will be installed in NixOS config from this selection";
      packages = with pkgs; [zsh nushell];
      # a foreign distro keeps a posix login shell from its own packages
      default =
        if config.platform.isNixOS
        then pkgs.nushell
        else pkgs.zsh;
    };

    # zsh stays configured as a fallback when it isn't the default
    config.terminal.shell.zsh.enable = lib.mkIf cfg.enable (lib.mkDefault true);
  };

  flake.modules.nixos.default = {
    config,
    lib,
    ...
  }: let
    # keyed by nixcfg.users so users.users doesn't depend on home-manager values for its names
    users =
      config.nixcfg.users
      |> lib.mapAttrs (name: _: config.home-manager.users.${name}.terminal.shell);
    enabled = users |> lib.attrValues |> lib.filter (shell: shell.enable);
    zsh = lib.any (shell: shell.zsh.enable) enabled;
    nushell = lib.any (shell: shell.nushell.enable) enabled;
  in {
    users.users = users |> lib.mapAttrs (_: shell: lib.mkIf shell.enable {shell = shell.default;});
    environment.shells = enabled |> map (shell: shell.default) |> lib.unique;

    programs.zsh.enable = zsh;
    # home-manager runs compinit itself, avoid doing it twice
    programs.zsh.enableGlobalCompInit = false;
    environment.pathsToLink = lib.mkIf zsh ["/share/zsh"];

    # links /share/nushell, so vendor autoload scripts of system packages are found
    programs.nushell.enable = nushell;
  };
}

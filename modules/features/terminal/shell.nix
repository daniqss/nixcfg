{self, ...}: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: {
    options.terminal.shell = self.lib.mkProgramGroupOptions {
      description = "Which shell to use. The package will be installed in NixOS config from this selection";
      packages = with pkgs; [zsh nushell];
      default =
        if config.platform.isNixOS
        then pkgs.nushell
        else pkgs.zsh;
    };

    config.terminal.shell.zsh.enable = lib.mkIf config.terminal.shell.enable (lib.mkDefault true);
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

    programs.nushell.enable = nushell;
  };
}

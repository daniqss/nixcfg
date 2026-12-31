_: {
  flake.modules.nixos.default = {
    config,
    lib,
    pkgs,
    ...
  }: let
    users = config.nixcfg.users |> lib.mapAttrs (name: _: config.home-manager.users.${name}.terminal);
    zsh = users |> lib.filterAttrs (_: terminal: terminal.zsh.enable);
    nushell = users |> lib.filterAttrs (_: terminal: terminal.nushell.enable);
  in {
    users.users = (zsh |> lib.mapAttrs (_: _: {shell = pkgs.zsh;})) // (nushell |> lib.mapAttrs (_: _: {shell = pkgs.nushell;}));
    environment.shells = lib.optional (zsh != {}) pkgs.zsh ++ lib.optional (nushell != {}) pkgs.nushell;

    programs.zsh.enable = zsh != {};
    # home-manager runs compinit itself, avoid doing it twice
    programs.zsh.enableGlobalCompInit = false;
    environment.pathsToLink = lib.mkIf (zsh != {}) ["/share/zsh"];

    programs.nushell.enable = nushell != {};
  };
}

# login shell of each user, picked in home-manager and set up system wide by nixos
_: let
  shells = ["zsh" "nushell"];
in {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    cfg = config.terminal.shell;
  in {
    options.terminal.shell = {
      enable = lib.mkEnableOption "the default shell";

      default = lib.mkOption {
        type = lib.types.package;
        default = pkgs.zsh;
        description = ''
          Which shell to use, one of ${toString shells}. The package will be installed in NixOS config from this selection
        '';
      };
    };

    config.assertions = [
      {
        # compared by name so overridden packages are still accepted
        assertion = lib.elem (lib.getName cfg.default) shells;
        message = "terminal.shell.default must be one of ${toString shells}, got ${lib.getName cfg.default}";
      }
    ];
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
  in {
    users.users = users |> lib.mapAttrs (_: shell: lib.mkIf shell.enable {shell = shell.default;});
    environment.shells = enabled |> map (shell: shell.default) |> lib.unique;

    programs.zsh.enable = zsh;
    # home-manager runs compinit itself, avoid doing it twice
    programs.zsh.enableGlobalCompInit = false;
    environment.pathsToLink = lib.mkIf zsh ["/share/zsh"];
    programs.direnv.enableZshIntegration = zsh;
  };
}

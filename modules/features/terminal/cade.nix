# cade, layered per directory environments from `.cade` files, replacing direnv
{inputs, ...}: let
  # the flake package, built against its own nixpkgs pin, so it hits cache.manic.systems
  cadeFor = pkgs: inputs.cade.packages.${pkgs.stdenv.hostPlatform.system}.default;
in {
  flake.modules.nixos.default = {pkgs, ...}: {
    imports = [inputs.cade.nixosModules.default];

    programs.cade.package = cadeFor pkgs;

    # installs cade and hooks it into bash and zsh, nushell is hooked from home-manager.
    # its config lives in home-manager too, generating one here would pass `--config`
    # to the hooks only, and plain `cade` commands would ignore it
    programs.cade.enable = true;
  };

  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    cade = cadeFor pkgs;

    # the hook only embeds cade's store path, so it can be generated at build time
    hook = shell:
      pkgs.runCommand "cade-hook-${shell}" {} ''
        ${lib.getExe cade} hook ${shell} > $out
      '';
  in {
    config = lib.mkIf config.terminal.shell.enable {
      xdg.configFile."cade/config.toml".source = (pkgs.formats.toml {}).generate "cade-config.toml" {
        # silent, like direnv was
        verbosity = "quiet";

        # only `.cade` files, a bare `.envrc` is ignored (`load envrc` still reads one explicitly).
        # no direnv shim either, it only maps `direnv export json`
        # and editor extensions like mkhl.direnv run `direnv version` first
        direnv = "none";
      };

      # on a foreign distro there is no nixos module installing it and hooking zsh
      home.packages = lib.mkIf (!config.platform.isNixOS) [cade];
      programs.zsh.initContent = lib.mkIf (!config.platform.isNixOS) "source ${hook "zsh"}";

      # appends to the pre_prompt and pre_execution hooks, keep it after the rest of config.nu
      programs.nushell.extraConfig = lib.mkAfter "source ${hook "nushell"}";
    };
  };
}

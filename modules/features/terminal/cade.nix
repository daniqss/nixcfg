# cade, layered per directory environments from `.cade` files, replacing direnv
{inputs, ...}: let
  # the flake package, built against its own nixpkgs pin, so it hits cache.manic.systems
  cadeFor = pkgs: inputs.cade.packages.${pkgs.stdenv.hostPlatform.system}.default;

  # upstream's nushell snippet saves the hook to ~/.cache and sources it, but `source` is
  # resolved at parse time, so the first shell fails. run it at build time instead
  nushellHook = pkgs: snippet:
    pkgs.runCommand "cade-hook.nu" {nativeBuildInputs = [pkgs.nushell];} ''
      export HOME=$PWD
      nu --no-config-file -c ${pkgs.lib.escapeShellArg (pkgs.lib.replaceStrings ["source ~/.cache/cade/hook.nu"] [""] snippet)}
      cp .cache/cade/hook.nu $out
    '';
in {
  flake.modules.nixos.default = {
    pkgs,
    config,
    lib,
    ...
  }: {
    imports = [inputs.cade.nixosModules.default];

    programs.cade = {
      enable = true;
      package = cadeFor pkgs;

      # silent, like direnv was
      verbosity = "quiet";
      # only `.cade` files, `load envrc` still reads an `.envrc` explicitly
      direnvCompat = "none";
    };

    # the module hooks bash and zsh, nushell gets it as a vendor autoload, after config.nu
    programs.nushell.interactiveShellInit = lib.mkIf config.programs.nushell.enable "source ${nushellHook pkgs config.programs.cade.shellSnippets.nushell}";
  };

  # a foreign distro has no nixos module installing and hooking it
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    cade = cadeFor pkgs;
  in {
    config = lib.mkIf (config.terminal.shell.enable && !config.platform.isNixOS) {
      home.packages = [cade];
      programs.zsh.initContent = ''eval "$(${lib.getExe cade} hook zsh)"'';
      programs.nushell.extraConfig = lib.mkAfter "source ${nushellHook pkgs inputs.cade.lib.shellSnippets.nushell}";
    };
  };
}

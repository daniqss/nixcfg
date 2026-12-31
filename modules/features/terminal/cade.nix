{inputs, ...}: let
  cadeFor = pkgs: inputs.cade.packages.${pkgs.stdenv.hostPlatform.system}.default;

  # upstream's snippet saves the hook to ~/.cache and sources it in the same file, but nushell
  # resolves `source` at parse time, so the first shell fails. it's generated at build time instead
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
      verbosity = "quiet";
      direnvCompat = "none";
    };

    programs.nushell.interactiveShellInit = lib.mkIf config.programs.nushell.enable "source ${nushellHook pkgs config.programs.cade.shellSnippets.nushell}";
  };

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

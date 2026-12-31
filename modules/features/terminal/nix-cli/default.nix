# nix cli tooling next to nh (../../system/nix.nix):
#   nh   switch / boot / build / clean of the configs, monitored by rom and diffed by dix
#        (nh links both as libraries, nothing to set up)
#   rom  the same build monitor for the rest of nix, `rom build|shell|develop|run|eval`
#        or `rom flake check`. interactive shells route those `nix` subcommands to it
#   dix  standalone closure diffs, `dix /run/current-system ./result`. rom has none
#   tack the pins of this repo, `just update`
{inputs, ...}: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    inherit (lib) mkIf mkEnableOption;
    inherit (pkgs.stdenv.hostPlatform) system;
    cfg = config.terminal.rom;
    toml = pkgs.formats.toml {};

    # both ship bash, zsh, fish and nushell completions
    rom = inputs.rom.packages.${system}.default;
    tack = inputs.tack.packages.${system}.default;
  in {
    options.terminal.rom.enable = mkEnableOption "rom as the build monitor of interactive nix commands";

    config = lib.mkMerge [
      (mkIf config.terminal.enable {
        home.packages = [tack pkgs.dix];
      })

      (mkIf cfg.enable {
        home.packages = [rom];

        # flags on the command line win over these
        xdg.configFile."rom/config.toml".source = toml.generate "rom-config.toml" {
          format = "tree";
          legend = "compact";
          summary = "table";
          icons = "auto";
          log-lines = 20;
        };

        # `command nix` / `^nix` skip it
        programs.zsh.initContent = ''
          # build, shell, develop, run, eval and flake check go through rom
          nix() {
            case "$1" in
              build | shell | develop)
                local sub=$1
                shift
                command rom "$sub" -- "$@"
                ;;
              run | eval) command rom "$@" ;;
              flake)
                if [[ $2 == check ]]; then
                  command rom "$@"
                else
                  command nix "$@"
                fi
                ;;
              *) command nix "$@" ;;
            esac
          }
        '';

        programs.nushell.extraConfig = builtins.readFile ./rom.nu;
      })
    ];
  };
}

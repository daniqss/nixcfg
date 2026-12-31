# rex cli, its terminfo and the ssh guard for hosts without it
# graphical sessions also get rex-rune, a native client, its hosts are added from the app
# the servers of the flake are the hosts with server.rex, see ../services/rex.nix
{inputs, ...}: {
  flake.modules.homeManager.default = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit (lib) mkEnableOption mkIf;
    ghostty = config.programs.ghostty;

    ghosttySetting = name: default: lib.toList (ghostty.settings.${name} or default) |> lib.last;
    settings =
      {
        font_family = ghosttySetting "font-family" "monospace";
        font_size = ghosttySetting "font-size" 13;
        font_size_unit = "pt";
        pane_padding = 8;
      }
      // lib.optionalAttrs ghostty.enable {
        interface.background_opacity = ghosttySetting "background-opacity" 1.0;
      }
      // lib.optionalAttrs (ghostty.enable && ghostty.settings ? theme) {
        # chrome derived from the theme's colours, panes declare the same theme to the server
        chrome_theme = "ghostty:${ghosttySetting "theme" null}";
        terminal_theme = "named:${ghosttySetting "theme" null}";
        terminal_theme_chosen = true;
      };
  in {
    imports = [inputs.rex.homeManagerModules.default];

    options.terminal.rex.enable = mkEnableOption "rex, the terminal multiplexer, as a client of the tailnet servers";

    config = mkIf config.terminal.rex.enable {
      programs.rex.enable = true;

      services.rex.enable = config.graphical.enable;

      home.packages = mkIf config.graphical.enable [
        inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];

      # TODO: horrorific piece of shit
      # just remove and refactor all this when rex client release for linux
      # vamos mitchell un pixel de beta
      home.activation.rexRuneSettings = mkIf config.graphical.enable (
        lib.hm.dag.entryAfter ["linkGeneration"] ''
          rexRuneSettings="${config.xdg.configHome}/rex-rune/workspace.json"
          # an unreadable file is an empty object, as for the app itself
          if ! rexRuneCurrent=$(${lib.getExe pkgs.jq} -e 'objects' "$rexRuneSettings" 2>/dev/null); then
            rexRuneCurrent='{}'
          fi
          rexRuneMerged=$(${lib.getExe pkgs.jq} \
            --argjson declared ${lib.escapeShellArg (builtins.toJSON settings)} \
            '. * $declared' <<<"$rexRuneCurrent")
          if [ "$rexRuneMerged" != "$rexRuneCurrent" ]; then
            run mkdir -p "$(dirname "$rexRuneSettings")"
            if [[ -v DRY_RUN ]]; then
              verboseEcho "would merge the declared settings into $rexRuneSettings"
            else
              printf '%s\n' "$rexRuneMerged" > "$rexRuneSettings"
            fi
          fi
        ''
      );
    };
  };
}

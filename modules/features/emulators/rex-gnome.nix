# rex-gnome, an unofficial gtk client for rex, exported as homeManagerModules.rex-gnome
{self, ...}: {
  flake = {
    modules.homeManager = {
      rex-gnome = {
        pkgs,
        lib,
        config,
        ...
      }: let
        inherit (lib) mkEnableOption mkIf mkOption types;
        cfg = config.programs.rex-gnome;

        hostModule = {
          options = {
            label = mkOption {
              type = types.str;
              example = "bondsmith";
              description = "name the app shows for the host";
            };

            address = mkOption {
              type = types.str;
              example = "ssh://bondsmith";
              description = ''
                address of the host's rex server: `ssh://`, `https://`, `http://`, or a bare host name,
                which tries https on 443, then https and http on 7297
                put the account before the host to log in to a login server, `https://user@host`
              '';
            };
          };
        };
      in {
        options.programs.rex-gnome = {
          enable = mkEnableOption "rex-gnome, a gtk client for the rex terminal multiplexer";

          package = mkOption {
            type = types.package;
            default = pkgs.callPackage ../../../pkgs/rex-gnome {};
            defaultText = lib.literalMD "rex-gnome built with the configuration's `pkgs`";
            description = "rex-gnome package to install";
          };

          hosts = mkOption {
            type = types.listOf (types.submodule hostModule);
            default = [];
            example = [
              {
                label = "bondsmith";
                address = "ssh://bondsmith";
              }
            ];
            description = ''
              hosts the app keeps itself in rex-gnome/hosts.json, for a machine with no local rex server
              the app edits that file too, so activation only adds the missing ones and never removes any
            '';
          };

          themes = mkOption {
            type = types.attrsOf (types.either types.lines types.path);
            default = {};
            example = {
              kinda-onedark = ''
                background = #0A0A0A
                foreground = #bdb9ae
              '';
            };
            description = "themes in ghostty's format, written to rex-gnome/themes/<name>";
          };
        };

        config = mkIf cfg.enable {
          home.packages = [cfg.package];

          xdg.configFile =
            cfg.themes
            |> lib.mapAttrs' (name: theme:
              lib.nameValuePair "rex-gnome/themes/${name}" (
                if lib.isPath theme || lib.isStorePath theme
                then {source = theme;}
                else {text = theme;}
              ));

          home.activation.rexGnomeHosts = mkIf (cfg.hosts != []) (
            lib.hm.dag.entryAfter ["writeBoundary"] ''
              rexGnomeHosts="${config.xdg.configHome}/rex-gnome/hosts.json"
              # an unreadable file is an empty list, as for the app itself
              if ! rexGnomeCurrent=$(${lib.getExe pkgs.jq} -e 'arrays' "$rexGnomeHosts" 2>/dev/null); then
                rexGnomeCurrent='[]'
              fi
              rexGnomeMerged=$(${lib.getExe pkgs.jq} \
                --argjson declared ${lib.escapeShellArg (builtins.toJSON cfg.hosts)} \
                '. as $current | $current + [$declared[] | select(.address as $a | $current | all(.address != $a))]' \
                <<<"$rexGnomeCurrent")
              if [ "$rexGnomeMerged" != "$rexGnomeCurrent" ]; then
                run mkdir -p "$(dirname "$rexGnomeHosts")"
                if [[ -v DRY_RUN ]]; then
                  verboseEcho "would add the declared hosts to $rexGnomeHosts"
                else
                  printf '%s\n' "$rexGnomeMerged" > "$rexGnomeHosts"
                fi
              fi
            ''
          );
        };
      };

      default.imports = [self.modules.homeManager.rex-gnome];
    };

    # the name home-manager users look for
    homeManagerModules.rex-gnome = self.modules.homeManager.rex-gnome;
  };
}

{inputs, ...}: let
  # nixcraft's nixos module reads instance.openFirewall but never declares it,
  # drop this once upstream does
  openFirewallFix = {lib, ...}: {
    options.nixcraft.server.instances = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submoduleWith {
        modules = [
          {
            options.openFirewall = lib.mkOption {
              type = lib.types.bool;
              default = false;
            };
          }
        ];
      });
    };
  };
in {
  flake.modules.nixos.default = {
    lib,
    config,
    pkgs,
    ...
  }: let
    instances = import ./_instances.nix {inherit pkgs;};
    container = config.server.containers.instances.minecraft;

    # the ids nixcraft already had on the host (bondsmith), owners of the bind mounted data,
    # so the data needs no chown
    uid = 991;
    gid = 985;

    # the console of each server is a tmux session, see the container config below
    tmux = name: "${lib.getExe pkgs.tmux} -S /run/nixcraft-${name}/console.sock";
  in {
    options.server.minecraft.enable = lib.mkEnableOption "enable minecraft server profile";

    config = lib.mkIf config.server.minecraft.enable {
      # <slug>.<domain> needs the caddy root ca on the other hosts, see caddy.nix
      server.caddy.proxies =
        instances
        |> lib.mapAttrs' (_: minecraft:
          lib.nameValuePair minecraft.slug {
            upstream = "http://${container.localAddress}:${toString minecraft.port}";
          });

      # attach to the live server console, detach with ctrl-b d (ctrl-c stops the server)
      #   minecraft-console [instance]
      environment.systemPackages = [
        (pkgs.writeShellScriptBin "minecraft-console" ''
          instance="''${1:-${lib.head (lib.attrNames instances)}}"
          case "$instance" in
            ${lib.concatStringsSep "|" (lib.attrNames instances)}) ;;
            *) echo "unknown instance $instance, one of: ${toString (lib.attrNames instances)}" >&2; exit 1 ;;
          esac
          exec sudo ${lib.getExe' config.systemd.package "machinectl"} shell root@minecraft \
            ${lib.getExe pkgs.tmux} -S "/run/nixcraft-$instance/console.sock" attach -t "$instance"
        '')
      ];

      # every server in one container with nixcraft, see containers.nix
      server.containers.instances.minecraft = {
        id = 3;
        persist = ["/var/lib/nixcraft"];

        # the heaps of every server plus the jvm overhead, and the cpu before immich's jobs
        memoryMax = "${toString (instances |> lib.attrValues |> map (minecraft: minecraft.server.java.memory or 2048) |> lib.foldl' lib.add 768)}M";
        cpuWeight = 400;
        # each server saves its world on stop for up to 2 minutes, see TimeoutStopSec below
        stopTimeout = "4min";

        # nixcraft brings no openFirewall of its own
        forwardPorts = instances |> lib.attrValues |> map (minecraft: minecraft.port);

        config = {config, ...}: {
          imports = [inputs.nixcraft.nixosModules.default openFirewallFix];

          # instance dir is /var/lib/nixcraft/server/instances/<slug>, logs with
          # `journalctl -M minecraft -u nixcraft-server-<slug>`
          nixcraft = {
            enable = true;

            server.instances = lib.mapAttrs (_: minecraft: minecraft.server) instances;
          };

          users.users.nixcraft.uid = uid;
          users.groups.nixcraft = {inherit gid;};

          networking.firewall.allowedTCPPorts = container.forwardPorts;

          # the server runs inside a detached tmux session, so its console can be attached
          # and detached at will, and its output is piped to the journal
          systemd.services =
            instances
            |> lib.mapAttrs' (name: _: let
              bin = lib.getExe config.nixcraft.server.instances.${name}.binEntry.finalBin;
            in
              lib.nameValuePair "nixcraft-server-${name}" {
                serviceConfig = {
                  Type = "forking";
                  PIDFile = "/run/nixcraft-${name}/tmux.pid";
                  RuntimeDirectory = "nixcraft-${name}";
                  RuntimeDirectoryMode = "0750";
                  # the world save, kept under the stopTimeout of the container (4min) so
                  # stopping container@minecraft never kills a server mid save
                  TimeoutStopSec = 120;

                  # tmux would run the server through the nologin shell of the nixcraft user
                  Environment = "SHELL=${pkgs.runtimeShell}";

                  # pipe-pane is chained to new-session in the same tmux command, so it's attached
                  # before the server prints anything. the console keeps its colors, the journal
                  # gets the lines without the ansi sequences nor the \r of the tty
                  ExecStart = lib.mkForce (pkgs.writeShellScript "nixcraft-server-${name}-start" ''
                    ${tmux name} new-session -d -s ${name} ${bin} \; \
                      pipe-pane -o -t ${name} ${pkgs.writeShellScript "nixcraft-server-${name}-journal" ''
                      ${lib.getExe pkgs.gnused} -u \
                        -e 's/\x1b\[[0-9;?]*[A-Za-z]//g' \
                        -e 's/\x1b\][^\x07]*\x07//g' \
                        -e 's/\r//g' \
                        | exec ${lib.getExe' config.systemd.package "systemd-cat"} -t nixcraft-server-${name}
                    ''}
                    ${tmux name} display-message -p -t ${name} '#{pid}' > /run/nixcraft-${name}/tmux.pid
                  '');

                  # save the world and wait for the server to exit, the session closes with it
                  ExecStop = pkgs.writeShellScript "nixcraft-server-${name}-stop" ''
                    ${tmux name} send-keys -t ${name} stop Enter 2>/dev/null || exit 0
                    while ${tmux name} has-session -t ${name} 2>/dev/null; do
                      sleep 1
                    done
                  '';
                };
              });
        };
      };
    };
  };

  flake.modules.homeManager.default = {
    config,
    pkgs,
    lib,
    ...
  }: let
    inherit (lib) mkIf mkEnableOption mkOption types;
    cfg = config.graphical.gaming.minecraft;

    # nixcraft only prints the microsoft device code to stderr,
    # so the game is opened in a terminal only when the cached session can't be refreshed silently
    launcher = name: let
      instance = config.nixcraft.client.instances.${name};
      auth = lib.getExe inputs.nixcraft.packages.${pkgs.stdenv.hostPlatform.system}.client-auth;
      bin = lib.getExe instance.binEntry.finalBin;
    in
      pkgs.writeShellScript "nixcraft-${name}-launcher" ''
        if ${auth} --auth-dir ${instance.account.authDir} refresh --uuid ${instance.account.uuid} >/dev/null 2>&1; then
          exec ${bin}
        fi
        exec ${lib.getExe config.graphical.emulators.default} -e ${bin}
      '';
  in {
    imports = [inputs.nixcraft.homeModules.default];

    options.graphical.gaming.minecraft = {
      enable = mkEnableOption "enable declarative minecraft client";

      lowEnd = mkOption {
        type = types.bool;
        default = config.host.isLaptop;
        description = "cheaper graphics defaults, for hosts that can't take the desktop settings";
      };

      shaders = mkOption {
        type = types.bool;
        default = !cfg.lowEnd;
        description = "turn the instance shader pack on in iris, iris stays installed either way";
      };

      memory = mkOption {
        type = types.int;
        default =
          if cfg.lowEnd
          then 4096
          else 8192;
        description = "client heap in MiB";
      };

      options = mkOption {
        type = types.attrsOf types.anything;
        default = {};
        example = {"key_key.hotbar.1" = "key.keyboard.1";};
        description = "host specific options.txt entries, applied over the shared ones";
      };

      extraMods = mkOption {
        type = types.attrsOf types.package;
        default = {};
        description = "host specific client mods, added to every instance";
      };
    };

    config = mkIf cfg.enable {
      nixcraft = {
        enable = true;

        client = {
          shared = {
            files."screenshots".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Pictures/screenshots";

            # username is verified against the authenticated profile,
            # uuid picks which cached account to use.
            # the first launch prints a device code for microsoft.com/link and caches the tokens under ~/.local/share/nixcraft/client/auth,
            # `nixcraft-client-auth login` does the same by hand
            account = {
              username = "ranicocs";
              uuid = "adce2a00-a1de-4904-a8d6-4474668a0a15";
              offline = false;
            };

            optionsTxt =
              {
                fullscreen = false;
                guiScale = 2;
                narrator = 0;

                # pov of 100 degrees, calculated to fov with `degrees = 40 * value + 70`
                fov = 0.75;
                gamma = 1.0;

                # values are written verbatim and minecraft wants this one quoted
                graphicsPreset = ''"fancy"'';
                preferredGraphicsBackend = ''"vulkan"'';

                advancedItemTooltips = true;

                "key_key.hotbar.1" = "key.mouse.5";
                "key_key.hotbar.2" = "key.mouse.4";
                "key_key.hotbar.3" = "key.keyboard.3";
                "key_key.hotbar.4" = "key.keyboard.4";
                "key_key.hotbar.5" = "key.keyboard.r";
                "key_key.hotbar.6" = "key.keyboard.f";
                "key_key.hotbar.7" = "key.keyboard.c";
                "key_key.hotbar.8" = "key.keyboard.x";
                "key_key.hotbar.9" = "key.keyboard.z";

                "key_key.togglePerspective" = "key.keyboard.tab";
                "key_key.swapOffhand" = "key.keyboard.g";

                "key_key.playerlist" = "key.keyboard.f5";
              }
              // lib.optionalAttrs cfg.lowEnd {
                graphicsPreset = ''"fast"'';
                renderDistance = 8;
                simulationDistance = 6;
                entityShadows = false;
                biomeBlendRadius = 0;
                mipmapLevels = 2;
                # decreased
                particles = 1;
              }
              // cfg.options;
          };

          instances =
            import ./_instances.nix {inherit pkgs;}
            |> lib.mapAttrs (name: minecraft:
              lib.recursiveUpdate minecraft.client {
                desktopEntry.extraConfig.exec = "${launcher name}";
                java.memory = cfg.memory;
                mods = minecraft.client.mods ++ lib.attrValues cfg.extraMods;
                # merged at launch, so this flips shaders without losing the rest of the iris settings
                files."config/iris.properties".value.enableShaders = cfg.shaders;
              });
        };
      };
    };
  };
}

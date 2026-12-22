_: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    inherit (config.theme) wallpaper;
    awww = lib.getExe config.services.awww.package;

    matugen = "${lib.getExe pkgs.matugen} image ${wallpaper} --source-color-index 0";

    # wallpaper the colors were last generated from
    stamp = "${config.xdg.stateHome}/matugen/wallpaper";
  in {
    config = lib.mkIf config.graphical.enable {
      home.packages = [
        pkgs.matugen
      ];

      services.awww.enable = true;

      # the daemon restores its cached image on start
      systemd.user.services.awww-wallpaper = {
        Unit = {
          Description = "set the awww wallpaper";
          After = ["awww.service"];
          BindsTo = ["awww.service"];
        };

        Service = {
          Type = "oneshot";
          RemainAfterExit = true;
          TimeoutStartSec = 30;

          ExecStart = pkgs.writeShellScript "awww-wallpaper" ''
            until ${awww} query >/dev/null 2>&1; do sleep 0.2; done
            exec ${awww} img ${wallpaper}
          '';
        };

        Install.WantedBy = ["awww.service"];
      };

      home.file."${config.xdg.configHome}/matugen/templates".source = ./templates;
      home.file."${config.xdg.configHome}/matugen/config.toml".source = ./config.toml;

      # regenerates the colors when the wallpaper changes
      home.activation.matugen = lib.hm.dag.entryAfter ["linkGeneration"] ''
        if [ "$(cat ${stamp} 2>/dev/null)" != "${wallpaper}" ]; then
          run ${matugen} --quiet
          run mkdir -p "$(dirname ${stamp})"
          run sh -c 'echo "${wallpaper}" > ${stamp}'
        fi
      '';
    };
  };
}

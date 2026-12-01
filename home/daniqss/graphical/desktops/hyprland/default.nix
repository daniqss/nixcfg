{
  outputs,
  lib,
  config,
  ...
}: let
  inherit (lib) mkIf mkDefault;
  cfg = config.graphical.desktops;
in {
  imports = [
    ./hypr
  ];

  options.graphical.desktops.hyprland.enable = outputs.lib.mkProgramEnableOption cfg "hyprland";

  config = mkIf cfg.hyprland.enable {
    graphical.desktops.monitorToDesktopConfig = monitors:
      monitors
      |> map (
        monitor: let
          r = monitor.resolution;
          p = monitor.position;
          scale =
            if monitor.scale == "auto"
            then ''"auto"''
            else monitor.scale;
          mirror = lib.optionalString (monitor.mirror != "") "\n\tmirror = \"${monitor.mirror}\",";
          mode =
            if monitor.refresh == null
            then "${toString r.x}x${toString r.y}"
            else "${toString r.x}x${toString r.y}@${monitor.refresh}";
          vrr = lib.optionalString (monitor.vrr != null) "\n\tvrr = ${toString monitor.vrr},";
        in ''
          hl.monitor({
          	output = "${monitor.name}",
          	mode = "${mode}",
          	position = "${toString p.x}x${toString p.y}",
          	scale = ${scale},${mirror}${vrr}
          })''
      )
      |> builtins.concatStringsSep "\n";

    graphical.desktops.layoutsToDesktopConfig = layouts:
      builtins.concatStringsSep ", " layouts;

    # kb_variant is positional: one entry per layout, empty means default
    graphical.desktops.variantsToDesktopConfig = layouts:
      layouts
      |> map (layout: config.graphical.desktops.variants.${layout} or "")
      |> builtins.concatStringsSep ",";

    graphical.shells.quickshell.enable = mkDefault true;
    # graphical.shells.vicinae.enable = mkDefault false;
  };
}

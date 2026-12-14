_: {
  flake.modules.nixos.default = {
    config,
    pkgs,
    lib,
    ...
  }: let
    inherit (lib) mkIf;
    users = config.nixcfg.users |> lib.attrNames |> map (name: config.home-manager.users.${name});
  in {
    config = mkIf (lib.any (user: user.graphical.desktops.hyprland.enable) users) {
      environment.variables.NIXOS_OZONE_WL = "1";

      # hyprlock falls back to /etc/pam.d/su without its own pam service
      security.pam.services.hyprlock = {};

      programs.hyprland = {
        enable = true;

        # package = inputs.hyprnix.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
        # portalPackage = inputs.hyprnix.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
        package = pkgs.hyprland;
        portalPackage = pkgs.xdg-desktop-portal-hyprland;
      };

      # gnome portal for the file chooser, the standalone home-manager equivalent is in ./hypr.nix
      xdg.portal = {
        enable = true;
        config.hyprland = {
          default = ["hyprland"];
          "org.freedesktop.impl.portal.FileChooser" = ["gnome"];
        };
        extraPortals = with pkgs; [
          xdg-desktop-portal-gnome
        ];
      };
    };
  };

  flake.modules.homeManager.default = {
    lib,
    config,
    ...
  }: let
    inherit (lib) mkIf mkDefault;
    cfg = config.graphical.desktops;
  in {
    options.graphical.desktops.hyprland.enable =
      lib.mkEnableOption "hyprland"
      // {
        default = cfg.enable && lib.getName cfg.default == "hyprland";
        defaultText = lib.literalMD "whether hyprland is the group default";
      };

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
  };
}

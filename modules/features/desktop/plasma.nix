# kde plasma with only the everyday apps
_: {
  flake.modules.nixos.default = {
    pkgs,
    lib,
    config,
    ...
  }: {
    options.desktop.plasma.enable = lib.mkEnableOption "kde plasma with the basic apps";

    config = lib.mkIf config.desktop.plasma.enable {
      services.displayManager.plasma-login-manager.enable = true;
      services.desktopManager.plasma6.enable = true;

      # dolphin, ark, gwenview, okular and spectacle stay
      environment.plasma6.excludePackages = with pkgs.kdePackages; [
        konsole
        kate
        ktexteditor
        elisa
        khelpcenter
        krdp
        plasma-browser-integration
        plasma-keyboard
        qtvirtualkeyboard
        union
      ];

      environment.systemPackages = [pkgs.kdePackages.kcalc];
      programs.partition-manager.enable = true;
    };
  };
}

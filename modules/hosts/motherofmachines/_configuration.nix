{
  config,
  pkgs,
  ...
}: {
  config = {
    boot.loader.timeout = 0;
    boot.plymouth.enable = true;
    boot.kernelParams = ["quiet" "splash"];

    hardware.graphics.enable = true;
    hardware.bluetooth.enable = true;

    networking.networkmanager.enable = true;

    time.timeZone = "Europe/Madrid";
    language = "es";
    console.useXkbConfig = true;
    services.xserver.xkb.layout = "es";

    desktop.plasma.enable = true;

    services.pipewire = {
      enable = true;
      pulse.enable = true;
      alsa.enable = true;
    };

    services.printing.enable = true;
    services.avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };

    services.flatpak.enable = true;
    systemd.services.flatpak-repo = {
      wantedBy = ["multi-user.target"];
      wants = ["network-online.target"];
      after = ["network-online.target"];
      path = [pkgs.flatpak];
      script = "flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo";
    };

    security.polkit.extraConfig = ''
      polkit.addRule(function(action, subject) {
        if (action.id.indexOf("org.freedesktop.Flatpak.") == 0 &&
            action.id != "org.freedesktop.Flatpak.override-parental-controls" &&
            subject.local && subject.active && subject.isInGroup("users")) {
          return polkit.Result.YES;
        }
      });
    '';

    users.users.romina = {
      description = "Romina";
      extraGroups = ["lpadmin"];
    };

    home-manager.useUserPackages = true;

    nix.optimise.automatic = true;

    # not a test bed, it keeps the stock activation scripts
    common.nixos-core.enable = false;

    system.stateVersion = config.system.nixos.release;
  };
}

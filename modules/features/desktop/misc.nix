_: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    inherit (lib) mkIf mkEnableOption mkMerge;
    cfg = config.graphical.misc;
  in {
    options.graphical.misc.enable = mkEnableOption "enable misc packages";
    options.graphical.misc.personal.enable = mkEnableOption "enable misc packages";
    options.graphical.misc.work.enable = mkEnableOption "enable misc packages";

    config = lib.mkIf cfg.enable {
      home.packages = mkMerge [
        # common
        (with pkgs; [
          gnome-calculator
          gnome-disk-utility

          pwvucontrol

          nautilus
          nautilus-open-any-terminal

          libreoffice

          alsa-utils
          playerctl
          brightnessctl
          cliphist
          wl-clipboard

          spotify
          # spotifast
        ])

        (mkIf cfg.personal.enable (with pkgs; [
          # TODO: remove this shi when possible
          # Discord 1.0.171 dropped the legacy module loader on Linux, so the
          # modules nixpkgs stages in ~/.config/discord/<ver>/modules are never
          # found ("Cannot find module 'discord_desktop_core'"). Point
          # localModulesRoot at the modules shipped in the store instead.
          (let
            base = discord.override {withVencord = true;};
          in
            discord.override {
              withVencord = true;
              unwrappedDiscord = base.unwrappedDiscord.overrideAttrs (old: {
                nativeBuildInputs = (old.nativeBuildInputs or []) ++ [jq];
                postInstall =
                  (old.postInstall or "")
                  + ''
                    bi=$out/opt/Discord/resources/build_info.json
                    jq --arg root "$out/opt/Discord/modules" '. + {localModulesRoot: $root}' "$bi" > bi.tmp
                    mv bi.tmp "$bi"
                  '';
              });
            })
          dirlock
          qbittorrent
          obsidian
          loupe
        ]))

        (mkIf cfg.work.enable (with pkgs; [
          iio-oscilloscope
          tio
          slack
          inspectrum
        ]))
      ];
    };
  };
}

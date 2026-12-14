_: {
  flake.modules.nixos.default = {
    config,
    lib,
    ...
  }: let
    home = config.users.users.${config.nixcfg.admin}.home;
  in {
    options.common.syncthing.enable = lib.mkEnableOption "enable Syncthing";

    config = lib.mkIf config.common.syncthing.enable {
      services.syncthing = {
        enable = true;
        user = config.nixcfg.admin;
        dataDir = home;
        configDir = "${home}/.config/syncthing";
        overrideDevices = true;
        overrideFolders = true;

        settings = {
          devices = {
            "bondsmith" = {id = "REPLACE-WITH-BONDSMITH-ID";};
            "skybreaker" = {id = "REPLACE-WITH-SKYBREAKER-ID";};
            "windrunner" = {id = "REPLACE-WITH-WINDRUNNER-ID";};
            "stoneward" = {id = "REPLACE-WITH-STONEWARD-ID";};
            "phone1" = {id = "REPLACE-WITH-MOBILE-ID";};
          };
          folders = {
            "sync" = {
              path = "${home}/sync";
              devices = ["skybreaker" "windrunner" "stoneward" "phone1"];
            };
          };
        };
      };

      networking.firewall.allowedTCPPorts = [22000];
      networking.firewall.allowedUDPPorts = [22000 21027];
    };
  };
}

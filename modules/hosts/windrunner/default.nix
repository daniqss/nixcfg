# amd laptop
_: {
  configurations.nixos.windrunner = {
    system = "x86_64-linux";

    module = {
      imports = [
        ./_configuration.nix
        ./_hardware-configuration.nix
      ];

      host.isLaptop = true;

      nixcfg.users.daniqss = {
        admin = true;
        homeModules = [./_home.nix];
      };
    };
  };
}

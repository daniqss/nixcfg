# mother's laptop
_: {
  configurations.nixos.motherofmachines = {
    system = "x86_64-linux";

    module = {
      imports = [
        ./_configuration.nix
        ./_hardware-configuration.nix
        ./_disko.nix
      ];

      host.isLaptop = true;

      nixcfg.users = {
        daniqss = {
          admin = true;
          homeModules = [./_home.nix];
        };
        romina = {};
      };
    };
  };
}

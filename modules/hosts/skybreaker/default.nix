# i5 slimbook laptop
_: {
  configurations.nixos.skybreaker = {
    system = "x86_64-linux";

    module = {
      imports = [
        ./_configuration.nix
        ./_hardware-configuration.nix
        ./_disko.nix
      ];

      host.isLaptop = true;

      nixcfg.users.daniqss = {
        admin = true;
        homeModules = [./_home.nix];
      };
    };
  };
}

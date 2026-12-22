# desktop intel+nvidia pc
_: {
  configurations.nixos.stoneward = {
    system = "x86_64-linux";

    module = {
      imports = [
        ./_configuration.nix
        ./_hardware-configuration.nix
      ];

      nixcfg.users.daniqss = {
        admin = true;
        homeModules = [./_home.nix];
      };
    };
  };
}

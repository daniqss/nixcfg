# ubuntu work laptop
{self, ...}: {
  configurations.home."daniel@dustbringer" = {
    system = "x86_64-linux";

    module = {
      imports = [
        ./_home.nix
        self.modules.homeManager.daniqss
      ];

      host.isLaptop = true;
      nixcfg.flakeDir = "/home/daniel/personal/nixcfg";
    };
  };
}

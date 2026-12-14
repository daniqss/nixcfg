# ubuntu work laptop
{self, ...}: {
  configurations.home."daniel@dustbringer" = {
    system = "x86_64-linux";

    module = {
      imports = [
        ./_home.nix
        self.modules.homeManager.daniqss
      ];

      # IT picked the username, the config is still daniqss's
      host.isLaptop = true;
      nixcfg.flakeDir = "/home/daniel/personal/nixcfg";
    };
  };
}

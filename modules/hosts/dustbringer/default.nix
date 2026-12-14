# ubuntu work laptop
{self, ...}: {
  configurations.home."daniel@dustbringer" = {
    system = "x86_64-linux";

    module = {
      imports = [
        ./_home.nix
        self.modules.homeManager.default
        self.modules.homeManager.daniqss
      ];

      # IT picked the username, the config is still daniqss's
      _module.args = {
        isLaptop = true;
        hmDir = "daniqss";
        flakeDir = "/home/daniel/personal/nixcfg/";
      };
    };
  };
}

_: {
  flake.modules.homeManager.daniqss = {lib, ...}: {
    terminal.rex.enable = lib.mkDefault true;

    home.stateVersion = "26.11";
  };
}

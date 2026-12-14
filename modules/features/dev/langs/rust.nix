_: {
  flake.modules.homeManager.default = {pkgs, ...}: {
    home.packages = with pkgs; [
      rust-analyzer
    ];
  };
}

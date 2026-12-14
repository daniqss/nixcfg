_: {
  flake.modules.homeManager.default = {pkgs, ...}: {
    home.packages = with pkgs; [
      alejandra
      nixd
      statix
      deadnix
    ];
  };
}

_: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: {
    home.packages = lib.mkIf config.dev.langs.enable (with pkgs; [
      alejandra
      nixd
      statix
      deadnix
    ]);
  };
}

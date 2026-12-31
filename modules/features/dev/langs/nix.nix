{inputs, ...}: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: {
    home.packages = lib.mkIf config.dev.langs.enable (with pkgs; [
      inputs.nib.packages.${stdenv.hostPlatform.system}.default
      alejandra
      statix
      deadnix
    ]);
  };
}

{
  inputs,
  config,
  ...
}: let
  settings = {
    extra-experimental-features = ["nix-command" "flakes" "pipe-operators"];

    # see caches.nix, on nixos ncro.nix routes them through ncro instead
    extra-substituters = map (cache: cache.url) config.caches;
    extra-trusted-public-keys = map (cache: cache.key) config.caches;

    download-buffer-size = 524288000;
  };
in {
  flake.modules.nixos.default = {config, ...}: {
    nix = {
      nixPath = ["nixpkgs=${inputs.nixpkgs}"];

      settings =
        settings
        // {
          trusted-users = ["root" "@wheel" config.nixcfg.admin];
        };
    };

    programs.nix-ld.enable = true;

    programs.nh = {
      enable = true;
      clean.enable = true;
      clean.extraArgs = "--keep-since 25d --keep 10";
      flake = config.home-manager.users.${config.nixcfg.admin}.nixcfg.flakeDir;
    };
  };

  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: {
    config = lib.mkIf (!config.platform.isNixOS) {
      programs.home-manager.enable = true;

      targets.genericLinux.enable = true;

      nix = {
        package = pkgs.nix;
        nixPath = ["nixpkgs=${inputs.nixpkgs}"];
        inherit settings;
      };

      home.packages = [pkgs.nh];

      home.sessionVariables = {
        NH_FLAKE = config.nixcfg.flakeDir;
      };
    };
  };
}

# nix itself and the tooling around it, from nixos or from home-manager on a foreign distro
{inputs, ...}: let
  settings = {
    extra-experimental-features = ["nix-command" "flakes" "pipe-operators"];

    extra-substituters = [
      "https://nixos-raspberrypi.cachix.org"
      # "https://nvf.cachix.org"
      # "https://doom-emacs-unstraightened.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI="
      # "nvf.cachix.org-1:GMQWiUhZ6ux9D5CvFFMwnc2nFrUHTeGaXRlVBXo+naI="
      # "doom-emacs-unstraightened.cachix.org-1:O5oOlRPnmQEvVaFyuMTmthCEooHbrg54WgSLR07tmg4="
    ];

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

    programs.direnv = {
      enable = true;
      silent = true;
      nix-direnv.enable = true;
    };
  };

  # what the nixos side provides at system level and the work distro won't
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

      programs.direnv = {
        enable = true;
        silent = true;
        enableZshIntegration = true;
        nix-direnv.enable = true;
      };

      home.packages = [pkgs.nh];

      home.sessionVariables = {
        NH_FLAKE = config.nixcfg.flakeDir;
      };
    };
  };
}

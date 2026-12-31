{lib, ...}: {
  options.caches = lib.mkOption {
    type = lib.types.listOf (lib.types.submodule {
      options = {
        url = lib.mkOption {type = lib.types.str;};
        key = lib.mkOption {type = lib.types.str;};
      };
    });
    readOnly = true;
    description = "binary caches on top of cache.nixos.org";
    default = [
      {
        url = "https://cache.manic.systems";
        key = "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s=";
      }
      {
        url = "https://hyprland.cachix.org";
        key = "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=";
      }
      {
        url = "https://nixos-raspberrypi.cachix.org";
        key = "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI=";
      }
      {
        url = "https://rex-rune.cachix.org";
        key = "rex-rune.cachix.org-1:a4YAUumUdnqntmKL5x1x7tg5v6JQ7Th2S8oBIZlO71E=";
      }
      # {
      #   url = "https://nvf.cachix.org";
      #   key = "nvf.cachix.org-1:GMQWiUhZ6ux9D5CvFFMwnc2nFrUHTeGaXRlVBXo+naI=";
      # }
      # {
      #   url = "https://doom-emacs-unstraightened.cachix.org";
      #   key = "doom-emacs-unstraightened.cachix.org-1:O5oOlRPnmQEvVaFyuMTmthCEooHbrg54WgSLR07tmg4=";
      # }
    ];
  };
}

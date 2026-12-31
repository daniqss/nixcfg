# extra binary caches on top of cache.nixos.org
# nix.nix adds them as substituters, ncro.nix routes them through ncro on nixos
{lib, ...}: {
  options.caches = lib.mkOption {
    type = lib.types.listOf (lib.types.submodule {
      options = {
        url = lib.mkOption {
          type = lib.types.str;
          description = "cache url";
        };

        key = lib.mkOption {
          type = lib.types.str;
          description = "public key its narinfos are signed with";
        };
      };
    });
    readOnly = true;
    description = "extra binary caches, cache.nixos.org is always used";
    default = [
      {
        url = "https://cache.manic.systems";
        key = "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s=";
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

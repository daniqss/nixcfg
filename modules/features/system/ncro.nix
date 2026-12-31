# ncro races every binary cache in parallel and routes nix to the fastest one
# https://github.com/manic-systems/ncro
{
  inputs,
  config,
  ...
}: let
  inherit (config) caches;

  nixos = {
    url = "https://cache.nixos.org";
    key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
  };
in {
  flake.modules.nixos.default = {
    pkgs,
    config,
    lib,
    ...
  }: let
    cfg = config.common.ncro;
  in {
    imports = [inputs.ncro.nixosModules.default];

    options.common.ncro.enable =
      lib.mkEnableOption "ncro, a local proxy in front of every binary cache"
      // {default = true;};

    config = lib.mkIf cfg.enable {
      services.ncro = {
        enable = true;
        # the flake package, built against its own nixpkgs pin, so it hits cache.manic.systems
        package = inputs.ncro.packages.${pkgs.stdenv.hostPlatform.system}.default;
        # 8080 is any dev server's port, which would then answer nix
        port = lib.mkDefault 28080;
        # nix.nix already trusts caches.nix keys, cache.nixos.org's is the default
        addUpstreamPublicKeys = false;

        settings = {
          upstreams =
            [
              # required, a miss while it's unreachable is a 502 instead of a 404
              {
                inherit (nixos) url;
                priority = 10;
                public_key = nixos.key;
              }
            ]
            # optional, a miss is decided by the rest while one is down
            ++ map (cache: {
              inherit (cache) url;
              priority = 20;
              public_key = cache.key;
              on_unavailable = "skip";
            })
            caches;

          # last resort if the router itself misbehaves
          fallback_cache = {
            enabled = true;
            inherit (nixos) url;
            public_key = nixos.key;
          };

          # info logs every narinfo, and journald already timestamps
          logging = {
            level = "warn";
            format = "text";
            timestamps = false;
          };
        };
      };

      nix.settings = {
        # ncro has to be the only cache to race them all, but cache.nixos.org stays behind it
        # (priority 40 against ncro's 30), so a dead ncro means going direct, not building everything
        substituters = lib.mkForce [
          "http://localhost:${toString config.services.ncro.port}"
          nixos.url
        ];
        # caches.nix and nixos-raspberrypi's trusted-nix-caches add them directly, ncro has them
        extra-substituters = lib.mkForce [];

        # try the next substituter instead of failing when ncro answers 502
        fallback = true;
        # don't hang on a stuck ncro, the default waits on curl's timeout
        connect-timeout = lib.mkDefault 5;
      };
    };
  };
}

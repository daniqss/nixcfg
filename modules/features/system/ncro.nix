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

  upstream = priority: cache: {
    inherit (cache) url;
    inherit priority;
    public_key = cache.key;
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

    options.common.ncro.enable = lib.mkEnableOption "ncro in front of every binary cache" // {default = true;};

    config = lib.mkIf cfg.enable {
      services.ncro = {
        enable = true;
        package = inputs.ncro.packages.${pkgs.stdenv.hostPlatform.system}.default;
        port = lib.mkDefault 28080;
        addUpstreamPublicKeys = false;

        settings = {
          upstreams = [(upstream 10 nixos)] ++ map (cache: upstream 20 cache // {on_unavailable = "skip";}) caches;
          fallback_cache = {
            enabled = true;
            inherit (nixos) url;
            public_key = nixos.key;
          };

          logging = {
            level = "warn";
            format = "text";
            timestamps = false;
          };
        };
      };

      nix.settings = {
        # cache.nixos.org stays behind ncro, so a dead ncro means going direct instead of building everything
        substituters = lib.mkForce ["http://localhost:${toString config.services.ncro.port}" nixos.url];
        extra-substituters = lib.mkForce [];
        fallback = true;
        connect-timeout = lib.mkDefault 5;
      };
    };
  };
}

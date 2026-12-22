_: {
  flake.modules.nixos.default = {
    config,
    pkgs,
    lib,
    ...
  }: let
    domain = "git.${config.server.caddy.domain}";
    stateDir = "/var/lib/forgejo";
    httpPort = 3000;

    # the host sshd already owns port 22, so git over ssh uses forgejo's builtin server
    # clone urls are ssh://git@${domain}:2222/<owner>/<repo>
    sshPort = 2222;
  in {
    options.server.forgejo.enable = lib.mkEnableOption "enable Forgejo git server";

    config = lib.mkIf config.server.forgejo.enable {
      # after the first switch, once caddy is set up (see caddy.nix), create the admin with
      # forgejo-admin user create --admin --username <user> --email <email> --random-password
      environment.systemPackages = let
        cfg = config.containers.forgejo.config.services.forgejo;
      in [
        (pkgs.writeShellScriptBin "forgejo-admin" ''
          exec sudo ${lib.getExe' pkgs.nixos-container "nixos-container"} run forgejo -- \
            runuser -u ${cfg.user} -- ${lib.getExe cfg.package} \
            --work-path ${cfg.stateDir} --config ${cfg.customDir}/conf/app.ini admin "$@"
        '')
      ];

      # forgejo with its own postgresql, see containers.nix
      server.containers.instances.forgejo = {
        id = 2;
        persist = [stateDir];
        ingress.git.port = httpPort;
        forwardPorts = [sshPort];

        config = {
          # the forgejo module only creates its user when it's named forgejo
          # with the ids git already had on the host (bondsmith), owners of the bind mounted
          # data, so the data needs no chown
          users.users.git = {
            uid = 990;
            home = stateDir;
            group = "git";
            isSystemUser = true;
          };
          users.groups.git.gid = 984;

          networking.firewall.allowedTCPPorts = [httpPort sshPort];

          services.forgejo = {
            enable = true;
            user = "git";
            group = "git";
            inherit stateDir;

            database = {
              type = "postgres";
              # nixos creates the database only if the db user, db name and forgejo user match
              user = "git";
              name = "git";
            };

            lfs.enable = true;

            settings = {
              server = {
                HTTP_PORT = httpPort;
                DOMAIN = domain;
                ROOT_URL = "https://${domain}/";

                # SSH_DOMAIN and SSH_LISTEN_PORT default to DOMAIN and SSH_PORT
                START_SSH_SERVER = true;
                SSH_PORT = sshPort;
              };

              session.COOKIE_SECURE = true;
              service.DISABLE_REGISTRATION = true;

              actions = {
                ENABLED = true;
                DEFAULT_ACTIONS_URL = "github";
              };
            };
          };
        };
      };
    };
  };
}

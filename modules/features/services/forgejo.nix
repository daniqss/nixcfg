_: {
  flake.modules.nixos.default = {
    config,
    pkgs,
    lib,
    ...
  }: let
    container = config.server.containers.instances.forgejo;
    domain = "git.${config.server.caddy.domain}";
    stateDir = "/var/lib/forgejo";
    httpPort = 3000;

    # the host sshd already owns port 22, so git over ssh uses forgejo's builtin server
    # clone urls are ssh://git@${domain}:2222/<owner>/<repo>
    sshPort = 2222;

    # the ids git already had on the host (bondsmith), owners of the bind mounted data,
    # so the data needs no chown
    uid = 990;
    gid = 984;
  in {
    options.server.forgejo.enable = lib.mkEnableOption "enable Forgejo git server";

    config = lib.mkIf config.server.forgejo.enable {
      server.caddy.proxies.git.upstream = "http://${container.localAddress}:${toString httpPort}";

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
        forwardPorts = [sshPort];

        config = {
          # the forgejo module only creates its user when it's named forgejo
          users.users.git = {
            inherit uid;
            home = stateDir;
            useDefaultShell = true;
            group = "git";
            isSystemUser = true;
          };
          users.groups.git = {inherit gid;};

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
                PROTOCOL = "http";
                HTTP_ADDR = "0.0.0.0";
                HTTP_PORT = httpPort;
                DOMAIN = domain;
                ROOT_URL = "https://${domain}/";

                START_SSH_SERVER = true;
                SSH_DOMAIN = domain;
                SSH_PORT = sshPort;
                SSH_LISTEN_PORT = sshPort;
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

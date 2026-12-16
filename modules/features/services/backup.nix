# off-pi backups of the service containers with restic
#
# what gets copied, every night after the 03:00 postgresql dumps
#   /var/backup/postgresql   the dumps of every container cluster, see ./containers.nix
#   persist of every container  media, repos and worlds (/var/lib/immich, /var/lib/forgejo, /var/lib/nixcraft)
# the live clusters under /var/lib/postgresql-containers are left out, the dumps are the
# consistent copy of them
#
# TODO: there's no backup target yet, set it in the host config, eg
#   server.backup = {
#     repository = "sftp:backup@<machine>:/srv/restic/bondsmith";  # or s3:, rest:, b2:...
#     passwordFile = "/var/lib/restic/password";                     # created by hand, never in the repo
#     environmentFile = "/var/lib/restic/env";                       # credentials of s3/b2 if any
#   };
# then `sudo restic-containers snapshots` lists what's there and
# `sudo restic-containers restore latest --target /` brings it back
_: {
  flake.modules.nixos.default = {
    config,
    lib,
    ...
  }: let
    cfg = config.server.backup;
    configured = (cfg.repository != null || cfg.repositoryFile != null) && cfg.passwordFile != null;
  in {
    options.server.backup = {
      enable = lib.mkEnableOption "off-machine restic backups of the service containers";

      repository = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "sftp:backup@windrunner:/srv/restic/bondsmith";
        description = "restic repository, somewhere off this machine";
      };

      repositoryFile = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "file holding the restic repository, instead of repository";
      };

      passwordFile = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "/var/lib/restic/password";
        description = "file with the repository password, kept out of the nix store";
      };

      environmentFile = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "environment of restic, for the credentials of the repository backend";
      };

      paths = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default =
          ["/var/backup/postgresql"]
          ++ lib.concatMap (c: c.persist) (lib.attrValues config.server.containers.instances);
        defaultText = lib.literalExpression ''["/var/backup/postgresql"] ++ persist of every container'';
        description = "host paths backed up";
      };

      exclude = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        # immich regenerates them from the originals
        default = ["/var/lib/immich/thumbs" "/var/lib/immich/encoded-video"];
        description = "paths left out of the backup";
      };
    };

    config = lib.mkIf cfg.enable {
      warnings = lib.optional (!configured) ''
        server.backup: no restic repository or password file set, nothing is backed up off ${config.networking.hostName}.
        see modules/features/services/backup.nix
      '';

      services.restic.backups.containers = lib.mkIf configured {
        inherit (cfg) repository repositoryFile passwordFile environmentFile paths exclude;
        initialize = true;
        # the wrapper restic-containers runs restic against this repository
        createWrapper = true;

        timerConfig = {
          OnCalendar = "*-*-* 04:00:00";
          Persistent = true;
          RandomizedDelaySec = "15min";
        };

        pruneOpts = [
          "--keep-daily 7"
          "--keep-weekly 4"
          "--keep-monthly 6"
        ];
      };
    };
  };
}

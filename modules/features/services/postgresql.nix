# legacy host postgresql cluster, kept only to move its data into the service containers
#
# before ./containers.nix immich and forgejo ran on the host and shared this cluster
# (databases immich and git). every container now has its own cluster, which starts empty,
# so the databases are copied once with `containers-migrate` (installed while this is enabled)
#
# while server.postgresql.enable is set
#   - the old cluster keeps running on the host, with its nightly pg_dumpall to
#     /var/backup/postgresql/all.sql.zst
#   - the containers listed in `legacy` below don't autostart, so no app runs on an empty
#     database until its data is restored
#
# the media, repos and worlds need no copy nor chown, the containers bind mount the same
# host directories and pin the uids/gids the services already had on the host
#
# runbook, on bondsmith
#   1. before switching, with the old generation still running, stop the apps and take a
#      fresh dump (a full backup from 2026-12-16 already lives in ~daniqss/backup/20261216-0111:
#      immich.pgdump and forgejo-git.pgdump made with pg_dump -Fc, pg-globals.sql, an rsync
#      of /var/lib/{immich,forgejo,nixcraft} and the uid/gid maps)
#        sudo systemctl stop immich-server immich-machine-learning forgejo
#        b=~/backup/$(date +%Y%m%d-%H%M) && mkdir -p $b
#        sudo -u postgres pg_dump -Fc immich > $b/immich.pgdump
#        sudo -u postgres pg_dump -Fc git > $b/forgejo-git.pgdump
#   2. switch to this generation (server.postgresql.enable = true in the host config), the old
#      host services are gone, the host cluster stays and the containers stay stopped
#   3. sudo containers-migrate --from $b
#      for every container below it converts its dumps to
#      /var/backup/postgresql/<container>/migration-<db>.sql (without --from it dumps the
#      host cluster instead), starts the container, stops its apps, recreates each database
#      from the dump and starts the apps again
#      `--dump` only writes the sql files, `containers-migrate [flags] <container>...` migrates
#      only those
#   4. check the services (photos, git) work and hold the old data
#   5. drop server.postgresql.enable from the host config and switch, the containers autostart
#      again and the host cluster stops
#   6. once happy, delete this file (nothing else uses it) and the old cluster
#        sudo rm -rf /var/lib/postgresql/17
#      the migration-*.sql files under /var/backup/postgresql/<container> can go too
_: {
  flake.modules.nixos.default = {
    config,
    pkgs,
    lib,
    ...
  }: let
    cfg = config.server.postgresql;
    instances = config.server.containers.instances;
    pg = config.services.postgresql.package;

    # what each container takes from the host
    #   databases.<db>.owner       role owning it, created inside the container by the nixos module
    #   databases.<db>.immich      apply immich's restore fix, its vectorchord functions need
    #                              public in the search_path,
    #                              see https://docs.immich.app/administration/backup-and-restore
    #   databases.<db>.backupFile  its pg_dump -Fc inside a --from backup dir
    #   units                      apps stopped inside the container while their databases are replaced
    legacy = lib.filterAttrs (name: _: instances ? ${name}) {
      immich = {
        databases.immich = {
          owner = "immich";
          immich = true;
          backupFile = "immich.pgdump";
        };
        units = ["immich-server.service" "immich-machine-learning.service"];
      };

      forgejo = {
        databases.git = {
          owner = "git";
          immich = false;
          backupFile = "forgejo-git.pgdump";
        };
        units = ["forgejo.service"];
      };
    };

    # runs as root on the host, the in-container commands go through nixos-container run
    migrate = pkgs.writeShellApplication {
      name = "containers-migrate";
      runtimeInputs = [pkgs.coreutils pkgs.gnused pkgs.util-linux pkgs.nixos-container config.systemd.package];
      text = ''
        backup=/var/backup/postgresql
        sw=/run/current-system/sw/bin
        all=(${lib.escapeShellArgs (lib.attrNames legacy)})

        die() { echo "containers-migrate: $*" >&2; exit 1; }
        inside() { local c=$1; shift; nixos-container run "$c" -- "$@"; }
        psql_in() { local c=$1; shift; inside "$c" "$sw/runuser" -u postgres -- "$sw/psql" -v ON_ERROR_STOP=1 "$@"; }

        [[ $EUID -eq 0 ]] || die "run it as root"

        ${lib.concatStrings (lib.mapAttrsToList (name: l: ''
            dump_${name}() {
              [[ -n $from ]] || systemctl is-active --quiet postgresql.service \
                || die "the host postgresql is not running, use --from <backup dir>"
              install -d -m 0700 -o postgres -g postgres "$backup/${name}"
              ${lib.concatStrings (lib.mapAttrsToList (db: d: ''
                out="$backup/${name}/migration-${db}.sql"
                if [[ -n $from ]]; then
                  echo "converting $from/${d.backupFile} for ${name}"
                  ${pg}/bin/pg_restore --file=- "$from/${d.backupFile}" > "$out.tmp"
                else
                  echo "dumping ${db} for ${name} from the host cluster"
                  runuser -u postgres -- ${pg}/bin/pg_dump --dbname=${db} > "$out.tmp"
                fi
                ${lib.optionalString d.immich ''
                  sed -i "s/SELECT pg_catalog.set_config('search_path', ''', false);/SELECT pg_catalog.set_config('search_path', 'public, pg_catalog', true);/g" "$out.tmp"
                ''}
                mv "$out.tmp" "$out"
                chown postgres:postgres "$out"
              '')
              l.databases)}
            }

            restore_${name}() {
              systemctl start container@${name}.service
              ${lib.optionalString (l.units != []) ''
              inside ${name} "$sw/systemctl" stop ${lib.escapeShellArgs l.units}
            ''}
              inside ${name} "$sw/systemctl" start postgresql.target
              ${lib.concatStrings (lib.mapAttrsToList (db: d: ''
                echo "restoring ${db} in ${name}"
                psql_in ${name} -d postgres \
                  -c 'DROP DATABASE IF EXISTS "${db}" WITH (FORCE)' \
                  -c 'CREATE DATABASE "${db}" OWNER "${d.owner}"'
                # the backup dir of the host is bind mounted at /var/backup/postgresql
                psql_in ${name} --single-transaction -q -d ${db} -f /var/backup/postgresql/migration-${db}.sql
              '')
              l.databases)}
              # extensions, grants and ownership the nixos modules expect
              inside ${name} "$sw/systemctl" restart postgresql-setup.service
              ${lib.optionalString (l.units != []) ''
              inside ${name} "$sw/systemctl" start ${lib.escapeShellArgs l.units}
            ''}
            }
          '')
          legacy)}

        only_dump=0
        from=
        while [[ $# -gt 0 ]]; do
          case $1 in
            --dump) only_dump=1; shift ;;
            --from) from=''${2:?--from needs a directory}; shift 2 ;;
            -*) die "unknown flag $1" ;;
            *) break ;;
          esac
        done
        targets=("$@")
        [[ ''${#targets[@]} -gt 0 ]] || targets=("''${all[@]}")

        for c in "''${targets[@]}"; do
          case " ''${all[*]} " in
            *" $c "*) ;;
            *) die "unknown container $c, one of: ''${all[*]}" ;;
          esac
        done

        for c in "''${targets[@]}"; do
          "dump_$c"
          if [[ $only_dump -eq 0 ]]; then
            "restore_$c"
            echo "$c migrated"
          fi
        done
      '';
    };
  in {
    options.server.postgresql.enable = lib.mkEnableOption "the legacy host postgresql cluster, only until its databases are migrated into the containers";
    options.server.postgresql.backup.enable = lib.mkEnableOption "enable postgresql backup";

    config = lib.mkIf cfg.enable {
      server.postgresql.backup.enable = lib.mkDefault true;

      services.postgresql = {
        enable = true;

        # fixed postgresql version to avoid cluster changes
        package = pkgs.postgresql_17;
      };

      services.postgresqlBackup = lib.mkIf cfg.backup.enable {
        enable = true;
        startAt = "*-*-* 03:00:00";
        location = "/var/backup/postgresql";
        compression = "zstd";
      };

      environment.systemPackages = [migrate];

      # the apps would start on empty databases, containers-migrate starts them instead
      containers = lib.mapAttrs (_: _: {autoStart = lib.mkForce false;}) legacy;
    };
  };
}

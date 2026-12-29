_: {
  flake.modules.nixos.default = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit (lib) mkEnableOption mkIf;
    cfg = config.desktop.bench;

    bench-cpu = pkgs.writers.writeNuBin "bench-cpu" ./bench-cpu.nu;
  in {
    options.desktop.bench.enable = mkEnableOption "tools and permissions for reproducible benchmarks";

    config = mkIf cfg.enable {
      environment.systemPackages = [
        bench-cpu
        config.boot.kernelPackages.perf
      ];

      # 1 lets users profile their own processes, kernel side included, without root
      boot.kernel.sysctl."kernel.perf_event_paranoid" = 1;

      # rapl energy counters are root only by default (CVE-2020-8694), open them to the bench group
      users.groups.bench.members = [config.nixcfg.admin];
      services.udev.extraRules = ''
        ACTION=="add", SUBSYSTEM=="powercap", KERNEL=="intel-rapl:*", RUN+="${pkgs.coreutils}/bin/chgrp bench /sys%p/energy_uj", RUN+="${pkgs.coreutils}/bin/chmod g+r /sys%p/energy_uj"
      '';
    };
  };
}

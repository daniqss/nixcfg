_: {
  flake.modules.nixos.default = {
    config,
    pkgs,
    lib,
    ...
  }: let
    port = 2283;
    mediaLocation = "/var/lib/immich";

    # the ids immich already had on the host (bondsmith), owners of the bind mounted data,
    # so the data needs no chown
    uid = 994;
    gid = 989;
    webgpu = config.server.immich.ml.webgpu;

    # registers the plugin EP and puts it right before the cpu in immich's provider list,
    # kept fp32 since v3dv's 16-bit float support is still a work in progress
    immichMlWebgpu = ml:
      ml.overridePythonAttrs (old: {
        dependencies = old.dependencies ++ [pkgs.python3Packages.onnxruntime-ep-webgpu];
        postPatch =
          old.postPatch
          + ''
            substituteInPlace immich_ml/models/constants.py \
              --replace-fail '    "CPUExecutionProvider",' '    "WebGpuExecutionProvider",
                "CPUExecutionProvider",'

            substituteInPlace immich_ml/sessions/ort.py \
              --replace-fail 'self.provider == "CPUExecutionProvider")' \
                'self.provider in ("CPUExecutionProvider", "WebGpuExecutionProvider"))' \
              --replace-fail 'def _label(pins: Mapping[str, int]) -> str:' 'try:
                import onnxruntime_ep_webgpu as webgpu
            except ImportError:
                pass
            else:
                try:
                    ort.register_execution_provider_library(webgpu.get_ep_name(), webgpu.get_library_path())
                except Fail as e:
                    log.info(f"WebGPU is unavailable: {e}")


            def _label(pins: Mapping[str, int]) -> str:'
          '';
      });
  in {
    options.server.immich = {
      enable = lib.mkEnableOption "enable Immich server";

      # experimental, made for the rpi5 (v3dv): mesa >= 26.x exposes enough for dawn/webgpu
      # behind V3D_WEBGPU_OVERRIDE=1 (igalia's work for LiteRT), and onnxruntime takes it
      # through the WebGPU plugin EP, which immich doesn't know about, so it's patched in
      ml.webgpu = {
        enable = lib.mkEnableOption "the onnxruntime WebGPU (Vulkan) execution provider for immich machine learning";
        vulkanIcd = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          example = "/run/opengl-driver/share/vulkan/icd.d/broadcom_icd.aarch64.json";
          description = "Only load this Vulkan ICD, so dawn can't pick another one like lavapipe.";
        };
      };
    };

    config = lib.mkIf config.server.immich.enable {
      environment.systemPackages = [
        pkgs.immich-cli
        (pkgs.writeShellScriptBin "immich-admin" ''
          exec sudo ${lib.getExe' pkgs.nixos-container "nixos-container"} run immich -- \
            runuser -u immich -- immich-admin "$@"
        '')
      ];

      # immich with its own postgresql (vectorchord) and redis, see containers.nix
      server.containers.instances.immich = {
        id = 1;
        persist = [mediaLocation];

        # photos.<domain> needs the caddy root ca on the other hosts, see caddy.nix
        # the phone can't resolve nor trust photos.<domain>,
        # so the immich app uses the bare domain with the tailscale certificate
        ingress.photos = {
          inherit port;
          root = true;
        };

        # server, machine learning, postgresql and redis on a 4 GB pi, the background jobs
        # (thumbnails, ml) shouldn't starve minecraft nor the host
        memoryMax = "2G";
        memoryHigh = "1536M";
        cpuWeight = 50;
        cpuQuota = "300%";

        config = {
          environment.systemPackages = [pkgs.immich];

          services.immich = {
            enable = true;
            package =
              if webgpu.enable
              then
                pkgs.immich.overrideAttrs (old: {
                  passthru = old.passthru // {machine-learning = immichMlWebgpu old.passthru.machine-learning;};
                })
              else pkgs.immich;
            host = "0.0.0.0";
            inherit port mediaLocation;
            openFirewall = true;

            # the gpu is only bound into the container for the webgpu ml (see below)
            accelerationDevices =
              if webgpu.enable
              then null
              else [];

            machine-learning.environment = lib.mkIf webgpu.enable ({
                V3D_WEBGPU_OVERRIDE = "1";
              }
              // lib.optionalAttrs (webgpu.vulkanIcd != null) {
                VK_DRIVER_FILES = webgpu.vulkanIcd;
              });
          };

          # mesa (v3dv) in the container's /run/opengl-driver, for dawn's vulkan
          hardware.graphics.enable = lib.mkIf webgpu.enable true;

          # the models take most of the memory, past this they get pushed to swap
          # rather than the whole container being oom killed
          systemd.services.immich-machine-learning.serviceConfig = {
            MemoryHigh = "1G";
            MemoryMax = "1536M";
            CPUWeight = 20;
          };

          users.users.immich = {
            inherit uid;
            # video and render have the same static gids on the host and in the container
            extraGroups = lib.mkIf webgpu.enable ["video" "render"];
          };
          users.groups.immich = {inherit gid;};
        };
      };

      # the gpu render nodes for the experimental webgpu ml, merged into the
      # container that server.containers.instances.immich defines
      containers.immich = lib.mkIf webgpu.enable {
        allowedDevices = [
          {
            node = "/dev/dri/renderD128";
            modifier = "rw";
          }
          {
            node = "/dev/dri/card0";
            modifier = "rw";
          }
          {
            node = "/dev/dri/card1";
            modifier = "rw";
          }
        ];
        bindMounts."/dev/dri" = {
          hostPath = "/dev/dri";
          isReadOnly = false;
        };
      };
    };
  };
}

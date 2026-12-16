_: {
  flake.modules.nixos.default = {
    config,
    pkgs,
    lib,
    ...
  }: let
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
      server.postgresql.enable = lib.mkDefault true;

      # for immich-admin
      environment.systemPackages = [
        pkgs.immich-cli
        pkgs.immich
      ];

      # photos.<domain> needs the caddy root ca on the other hosts, see caddy.nix
      server.caddy = let
        upstream = "http://${config.services.immich.host}:${toString config.services.immich.port}";
      in {
        proxies.photos = {inherit upstream;};

        # the phone can't resolve nor trust photos.<domain>,
        # so the immich app uses the bare domain with the tailscale certificate
        root = lib.mkDefault upstream;
      };

      services.immich = {
        enable = true;
        package =
          if webgpu.enable
          then
            pkgs.immich.overrideAttrs (old: {
              passthru = old.passthru // {machine-learning = immichMlWebgpu old.passthru.machine-learning;};
            })
          else pkgs.immich;
        host = "127.0.0.1";
        port = 2283;
        openFirewall = false;

        accelerationDevices = null;

        machine-learning.environment = lib.mkIf webgpu.enable ({
            V3D_WEBGPU_OVERRIDE = "1";
          }
          // lib.optionalAttrs (webgpu.vulkanIcd != null) {
            VK_DRIVER_FILES = webgpu.vulkanIcd;
          });
      };

      users.users.immich.extraGroups = ["video" "render"];
    };
  };
}

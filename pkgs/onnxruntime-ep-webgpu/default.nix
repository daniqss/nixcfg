# onnxruntime's WebGPU execution provider as a plugin EP (needs onnxruntime >= 1.24.4),
# dawn is linked in and talks to the gpu through vulkan, which it dlopens at runtime
{
  lib,
  stdenv,
  buildPythonPackage,
  fetchurl,
  autoPatchelfHook,
  vulkan-loader,
}: let
  version = "0.6.0";
  wheels = {
    aarch64-linux = {
      url = "https://files.pythonhosted.org/packages/0b/03/9386f307447c5805774f8a870bd1eb0e853db0848a3213d419e17f6f113c/onnxruntime_ep_webgpu-${version}-py3-none-manylinux_2_28_aarch64.whl";
      hash = "sha256-l02NLNwoC9uWLvGaMG5b2Y7Re/39QMj1QAEPtIKDdAo=";
    };
    x86_64-linux = {
      url = "https://files.pythonhosted.org/packages/98/57/656e7b4071d754674fc9f749bcd9dc0229efc685b084ca71932a34d7cad4/onnxruntime_ep_webgpu-${version}-py3-none-manylinux_2_28_x86_64.whl";
      hash = "sha256-eR2ZHyd5riPN0nPUaJQT55gIDPpLc2AS7FPajNFKfHk=";
    };
  };
  system = stdenv.hostPlatform.system;
in
  buildPythonPackage {
    pname = "onnxruntime-ep-webgpu";
    inherit version;
    format = "wheel";

    src = fetchurl (wheels.${system} or (throw "onnxruntime-ep-webgpu: unsupported system ${system}"));

    nativeBuildInputs = [autoPatchelfHook];
    buildInputs = [(lib.getLib stdenv.cc.cc)];
    # dawn dlopens libvulkan.so.1 (the icds come from /run/opengl-driver), runtimeDependencies
    # only reaches executables, so it goes in the runpath of the library itself
    appendRunpaths = ["${lib.getLib vulkan-loader}/lib"];

    pythonImportsCheck = ["onnxruntime_ep_webgpu"];

    meta = {
      description = "ONNX Runtime WebGPU plugin execution provider (Dawn over Vulkan on Linux)";
      homepage = "https://pypi.org/project/onnxruntime-ep-webgpu/";
      license = lib.licenses.mit;
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
      platforms = lib.attrNames wheels;
    };
  }

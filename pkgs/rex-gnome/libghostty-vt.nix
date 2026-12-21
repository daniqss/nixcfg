# the release rex-gnome binds to, nixpkgs only has a pre 1.0 snapshot built with zig 0.16
# follows PACKAGING-LIBGHOSTTY.md and nix/libghostty-vt.nix of the source tarball
{
  lib,
  stdenv,
  fetchurl,
  fetchzip,
  gitMinimal,
  pkg-config,
  zig_0_17,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "libghostty-vt";
  version = "1.0.2";

  src = fetchurl {
    url = "https://release.files.ghostty.org/libghostty-vt/${finalAttrs.version}/libghostty-vt-${finalAttrs.version}.tar.gz";
    hash = "sha256-Hcr6ijNX86a79PJpbmHeYRQAxUaVGHFnk9//018Aiz4=";
  };

  # every zig package of the build already unpacked by its hash, the layout `--system` reads
  deps = fetchzip {
    url = "https://release.files.ghostty.org/libghostty-vt/${finalAttrs.version}/libghostty-vt-${finalAttrs.version}-deps.tar.gz";
    hash = "sha256-bqi6TjqxfMtLYyStfHeqZBPsapfdJHVT3ILxL7u+kEQ=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    gitMinimal
    pkg-config
    zig_0_17
  ];

  dontSetZigDefaultFlags = true;

  zigBuildFlags = [
    "--system"
    "${finalAttrs.deps}"
    "-Dlib-version-string=${finalAttrs.version}"
    "-Dcpu=baseline"
    "-Doptimize=ReleaseFast"
    "-Dapp-runtime=none"
    "-Demit-lib-vt=true"
  ];

  doCheck = false;

  outputs = [
    "out"
    "dev"
  ];

  postInstall = ''
    mkdir -p "$dev/lib"
    mv "$out/lib/libghostty-vt.a" "$dev/lib/"
  '';

  postFixup = ''
    substituteInPlace "$dev/lib/pkgconfig/libghostty-vt-static.pc" \
      --replace-fail "$out" "$dev"
  '';

  meta = {
    description = "Ghostty's terminal emulation library";
    homepage = "https://ghostty.org/";
    license = lib.licenses.mit;
    pkgConfigModules = [
      "libghostty-vt"
      "libghostty-vt-static"
    ];
    platforms = zig_0_17.meta.platforms;
  };
})

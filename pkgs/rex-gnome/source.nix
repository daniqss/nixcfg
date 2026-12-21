# built from source, for the platforms the releases have no binary for
{
  lib,
  rustPlatform,
  fetchFromGitHub,
  callPackage,
  pkg-config,
  glib,
  wrapGAppsHook4,
  desktop-file-utils,
  gtk4,
  libadwaita,
  openssh,
}: let
  libghostty-vt = callPackage ./libghostty-vt.nix {};
in
  rustPlatform.buildRustPackage (finalAttrs: {
    pname = "rex-gnome";
    version = "0.1.1";

    src = fetchFromGitHub {
      owner = "grikomsn";
      repo = "rex-gnome";
      tag = "v${finalAttrs.version}";
      hash = "sha256-uQIIJiE9jIVZjm3gD45KT0ke5r8OBu60nBylUzU69Fo=";
    };

    cargoHash = "sha256-QywxwgHMo9A8KWcqHpX2AlO5tiAUFynSj/BibDsiHbU=";

    cargoBuildFlags = ["-p" "rex-gnome"];

    # the build script links the static library of this prefix, see crates/ghostty-vt/build.rs
    env.GHOSTTY_VT_PREFIX = "${libghostty-vt.dev}";

    nativeBuildInputs = [
      pkg-config
      glib # glib-compile-resources, for the gresource the build script compiles
      wrapGAppsHook4
      desktop-file-utils
    ];

    buildInputs = [
      gtk4
      libadwaita
    ];

    # the tests start servers and windows
    doCheck = false;

    # ssh hosts go through the ssh of PATH, keep one for sessions without it
    # `rex` is looked up in PATH too, but it comes from the rex flake
    preFixup = ''
      gappsWrapperArgs+=(--suffix PATH : ${lib.makeBinPath [openssh]})
    '';

    postInstall = ''
      id=io.github.grikomsn.RexGnome
      data=crates/rex-gnome/data
      install -Dm644 $data/$id.desktop -t $out/share/applications
      install -Dm644 $data/$id.metainfo.xml -t $out/share/metainfo
      install -Dm644 $data/icons/hicolor/scalable/apps/$id.svg -t $out/share/icons/hicolor/scalable/apps
      desktop-file-validate $out/share/applications/$id.desktop
    '';

    passthru = {inherit libghostty-vt;};

    meta = {
      description = "Unofficial GNOME client for the Rex terminal multiplexer";
      homepage = "https://github.com/grikomsn/rex-gnome";
      changelog = "https://github.com/grikomsn/rex-gnome/blob/v${finalAttrs.version}/CHANGELOG.md";
      license = lib.licenses.mit;
      maintainers = with lib.maintainers; [daniqss];
      platforms = ["x86_64-linux" "aarch64-linux"];
      mainProgram = "rex-gnome";
    };
  })

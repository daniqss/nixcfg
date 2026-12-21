# the release binary, patched to the store libraries, libghostty-vt is linked into it
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  wrapGAppsHook4,
  gtk4,
  libadwaita,
  pango,
  cairo,
  graphene,
  glib,
  openssh,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "rex-gnome";
  version = "0.1.1";

  src = fetchurl {
    url = "https://github.com/grikomsn/rex-gnome/releases/download/v${finalAttrs.version}/rex-gnome-${finalAttrs.version}-x86_64-linux-gnu.tar.gz";
    hash = "sha256-HF84cVx0onRK4r4Y/2+Hlmz4VLpJh6aqBdfUlwM6Fn4=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    wrapGAppsHook4
  ];

  # every library the binary needs, gtk4 propagates most of them anyway
  buildInputs = [
    gtk4
    libadwaita
    pango
    cairo
    graphene
    glib
    stdenv.cc.cc.lib # libgcc_s
  ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 bin/rex-gnome -t $out/bin
    cp -r share $out/share
    install -Dm644 LICENSE THIRD-PARTY.md -t $out/share/doc/rex-gnome

    runHook postInstall
  '';

  # ssh hosts go through the ssh of PATH, keep one for sessions without it
  # `rex` is looked up in PATH too, but it comes from the rex flake
  preFixup = ''
    gappsWrapperArgs+=(--suffix PATH : ${lib.makeBinPath [openssh]})
  '';

  meta = {
    description = "Unofficial GNOME client for the Rex terminal multiplexer";
    homepage = "https://github.com/grikomsn/rex-gnome";
    changelog = "https://github.com/grikomsn/rex-gnome/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    sourceProvenance = [lib.sourceTypes.binaryNativeCode];
    maintainers = with lib.maintainers; [daniqss];
    platforms = ["x86_64-linux"];
    mainProgram = "rex-gnome";
  };
})

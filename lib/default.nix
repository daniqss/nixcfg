{
  inputs,
  outputs,
}: {
  inherit (import ./mk-configs.nix {inherit inputs outputs;}) mkNixos mkHome;

  inherit (import ./options.nix {inherit inputs outputs;}) packageEnum mkEnumPackageOption mkNativeOrPackageOption mkProgramGroupOptions mkProgramEnableOption mkFontOptions mkThemeOptions;

  themes = import ./themes.nix;

  mkMinecraft = import ./mk-minecraft.nix;
  minecraft = import ./minecraft.nix;

  nixSettings = import ./nix-settings.nix;

  homelab = import ./homelab.nix {inherit inputs outputs;};
}

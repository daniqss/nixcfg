# nib is the nix language server and linter (`nib check .`, `nib lsp`), in place of nixd.
# the repo rules live in /.nib.toml, the formatter here, since a project file can't pick one
{inputs, ...}: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    toml = pkgs.formats.toml {};
  in {
    config = lib.mkIf config.dev.langs.enable {
      home.packages = with pkgs; [
        inputs.nib.packages.${stdenv.hostPlatform.system}.default
        alejandra
        # nib covers most of their rules, kept for treefmt and `nix flake check`
        statix
        deadnix
      ];

      xdg.configFile."nib/nib.toml".source = toml.generate "nib.toml" {
        format.command = [(lib.getExe pkgs.alejandra) "--quiet"];
      };
    };
  };
}

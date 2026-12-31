{
  pkgs,
  inputs',
  ...
}: {
  default = pkgs.mkShell {
    buildInputs = with pkgs; [
      just
      nh
      dix
      inputs'.tack.packages.default
      inputs'.rom.packages.default
      inputs'.nib.packages.default

      alejandra
      statix
      deadnix

      stylua

      shfmt
      shellcheck

      taplo
      yamlfmt
      just-formatter
    ];
  };

  python = pkgs.mkShell {
    buildInputs = with pkgs; [
      python314
      uv
      ruff
      ty
    ];
  };

  c = pkgs.mkShell {
    buildInputs = with pkgs; [
      gnumake
      clang-tools
    ];
  };

  eduroam = import ./eduroam.nix {inherit pkgs;};
}

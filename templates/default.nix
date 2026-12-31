# `nix flake init -t github:daniqss/nixcfg#<name>`
# every template pins its inputs with tack (./.tack) and loads its dev shell with cade (./.cade)
_: let
  template = path: description: {
    inherit path description;
    welcomeText = ''
      # ${description}

      - `cade allow` to load the dev shell, or `nix develop`
      - `tack update` relocks the pins in .tack/pins.toml, `tack look` shows upstream drift
      - `nix fmt` formats everything, see README.md for the rest
    '';
  };
in {
  rust = template ./rust "basic rust: lib + bin, thiserror error module and prelude";
  rust-cli = template ./rust-cli "rust cli: clap derive subcommands and typed errors";
  rust-zero = template ./rust-zero "zero dependency rust: std only, hand rolled args and errors";
  rust-web = template ./rust-web "rust web backend: axum, tokio, tracing, env config";
  zig = template ./zig "basic zig: build.zig with run and test steps, zls";
  python-fastapi = template ./python-fastapi "python fastapi with the astral toolkit: uv, ruff, ty";
}

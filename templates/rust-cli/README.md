# rust cli template

a clap derive cli with subcommands and typed `thiserror` errors.

## run

```sh
cade allow        # or `nix develop`
cargo run -- greet ferris --times 2
cargo run -- count Cargo.toml
cargo run -- --help
cargo test
nix build         # ./result/bin/rust_cli
nix fmt           # rustfmt, alejandra and taplo
```

## layout

- `src/cli.rs` the clap `Cli` and its `Command`s, `-v` is global
- `src/commands.rs` one function per subcommand, returning `Result`
- `src/error.rs` the `Error` enum, variants carry context like the path that failed
- `src/main.rs` parses, dispatches and prints the error with its source chain,
  exiting with 1 (clap exits with 2 on usage errors)

## toolchain

rustc, cargo, clippy and rust-analyzer come from nixpkgs, rustfmt is nightly
from fenix for the unstable options in `rustfmt.toml`.

## pins

inputs are pinned by [tack](https://github.com/manic-systems/tack) in
`.tack/pins.toml`, `tack update` relocks them and `tack look` shows drift.
there's no `flake.lock`. after renaming the crate run `cargo generate-lockfile`.

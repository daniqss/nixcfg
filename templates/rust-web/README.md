# rust web template

a small batteries included backend: axum, tokio, tracing and config from the
environment, with typed errors that turn into json responses.

## run

```sh
cade allow        # or `nix develop`, cade also sets APP_ADDR and RUST_LOG
cargo run
curl localhost:3000/health
curl localhost:3000/api/hello/ferris
cargo test        # drives the router in memory, no socket
nix build         # ./result/bin/rust_web
nix fmt           # rustfmt, alejandra and taplo
```

## layout

- `src/main.rs` tracing setup, binds `APP_ADDR`, graceful shutdown on ctrl-c and SIGTERM
- `src/lib.rs` `AppState` (shared by every handler) and `app()`, the router with its layers
- `src/routes.rs` handlers and their tests
- `src/config.rs` `Config::from_env`, add settings here
- `src/error.rs` `Error` and its `IntoResponse`, 5xx details are logged, not sent

## config

| variable   | default          |
|------------|------------------|
| `APP_ADDR` | `127.0.0.1:3000` |
| `APP_NAME` | `rust_web`       |
| `RUST_LOG` | `info`           |

dev values live in `.cade`. secrets go in an untracked `.env`, uncomment
`load env .env` in `.cade` once it exists.

## next steps

- a database: add `sqlx` with the `postgres` and `runtime-tokio` features, put
  the pool in `AppState`, and `pkgs.postgresql` in the dev shell
- more middleware from `tower-http`: `cors`, `compression-gzip`, `timeout`

## toolchain

rustc, cargo, clippy and rust-analyzer come from nixpkgs, rustfmt is nightly
from fenix for the unstable options in `rustfmt.toml`.

## pins

inputs are pinned by [tack](https://github.com/manic-systems/tack) in
`.tack/pins.toml`, `tack update` relocks them and `tack look` shows drift.
there's no `flake.lock`. after renaming the crate run `cargo generate-lockfile`.

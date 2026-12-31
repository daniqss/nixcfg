{
  description = "rust web backend template, axum, tokio and tracing";

  # inputs are pinned by tack in ./.tack/pins.toml
  # `tack update` relocks them, `tack look` shows upstream drift
  outputs = {self, ...} @ args: let
    inputs =
      (import ./.tack {
        overrides = args.tackOverrides or {};
        flakeInputs = args;
      })
      // {inherit self;};

    inherit (inputs.nixpkgs) lib;
    cargoToml = lib.importTOML ./Cargo.toml;

    eachSystem = f:
      lib.genAttrs ["x86_64-linux" "aarch64-linux"] (system:
        f {
          inherit system;
          pkgs = inputs.nixpkgs.legacyPackages.${system};
          # nightly rustfmt, for the unstable options in rustfmt.toml
          rustfmt = inputs.fenix.packages.${system}.latest.rustfmt;
        });
  in {
    packages = eachSystem ({pkgs, ...}: {
      default = pkgs.rustPlatform.buildRustPackage {
        pname = cargoToml.package.name;
        inherit (cargoToml.package) version;

        src = lib.fileset.toSource {
          root = ./.;
          fileset = lib.fileset.unions [./Cargo.toml ./Cargo.lock ./src];
        };
        cargoLock.lockFile = ./Cargo.lock;

        meta.mainProgram = cargoToml.package.name;
      };
    });

    devShells = eachSystem ({
      pkgs,
      rustfmt,
      ...
    }: {
      default = pkgs.mkShell {
        packages = [
          pkgs.cargo
          pkgs.rustc
          pkgs.clippy
          pkgs.rust-analyzer
          pkgs.cargo-expand
          rustfmt
        ];

        RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
      };
    });

    formatter = eachSystem ({
      pkgs,
      rustfmt,
      ...
    }:
      pkgs.treefmt.withConfig {
        runtimeInputs = [pkgs.alejandra pkgs.taplo rustfmt];
        settings = {
          tree-root-file = "flake.nix";
          on-unmatched = "info";
          formatter = {
            alejandra = {
              command = "alejandra";
              includes = ["*.nix"];
              # tack generates the resolver
              excludes = [".tack/default.nix"];
            };
            rustfmt = {
              command = "rustfmt";
              includes = ["*.rs"];
            };
            taplo = {
              command = "taplo";
              options = ["format"];
              includes = ["*.toml"];
            };
          };
        };
      });
  };
}

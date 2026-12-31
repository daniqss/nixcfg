{
  description = "fastapi template with astral toolkit";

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
    eachSystem = f: lib.genAttrs ["x86_64-linux" "aarch64-linux"] (system: f inputs.nixpkgs.legacyPackages.${system});
  in {
    devShells = eachSystem (pkgs: {
      default = pkgs.mkShell {
        packages = [
          pkgs.python314
          pkgs.uv
          pkgs.ruff
          pkgs.ty
        ];

        # uv uses the nix python instead of downloading its own
        UV_PYTHON = "${pkgs.python314}/bin/python3";
        UV_PYTHON_DOWNLOADS = "never";
      };
    });

    formatter = eachSystem (pkgs:
      pkgs.treefmt.withConfig {
        runtimeInputs = [pkgs.alejandra pkgs.ruff pkgs.taplo];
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
            ruff-check = {
              command = "ruff";
              options = ["check" "--fix"];
              includes = ["*.py"];
            };
            ruff-format = {
              command = "ruff";
              options = ["format"];
              includes = ["*.py"];
              priority = 1;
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

{
  description = "basic zig template";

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
    packages = eachSystem (pkgs: {
      # zig.hook runs `zig build install` with ReleaseSafe, and `zig build test` as the check phase
      default = pkgs.stdenv.mkDerivation {
        pname = "zig_template";
        version = "0.1.0";

        src = lib.fileset.toSource {
          root = ./.;
          fileset = lib.fileset.unions [./build.zig ./build.zig.zon ./src];
        };

        nativeBuildInputs = [pkgs.zig.hook];
        doCheck = true;

        meta.mainProgram = "zig_template";
      };
    });

    devShells = eachSystem (pkgs: {
      default = pkgs.mkShell {
        # zls has to match the zig version, nixpkgs keeps both in lockstep
        packages = [pkgs.zig pkgs.zls];
      };
    });

    formatter = eachSystem (pkgs:
      pkgs.treefmt.withConfig {
        runtimeInputs = [pkgs.alejandra pkgs.zig];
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
            zig = {
              command = "zig";
              options = ["fmt"];
              includes = ["*.zig" "*.zon"];
            };
          };
        };
      });
  };
}

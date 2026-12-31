{
  description = "basic zig template";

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

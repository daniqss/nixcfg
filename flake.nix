{
  description = "one configuration to rule them all";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    nixpkgs-unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # nix-doom-emacs-unstraightened = {
    # url = "github:marienz/nix-doom-emacs-unstraightened";
    # inputs.nixpkgs.follows = "";
    # };

    # nvf.url = "github:NotAShelf/nvf";

    mitos = {
      url = "github:mitos-editor/mitos";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixcraft = {
      url = "github:loystonpais/nixcraft";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-raspberrypi.url = "github:nvmd/nixos-raspberrypi/main";

    treefmt-nix.url = "github:numtide/treefmt-nix";
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    ...
  }: let
    inherit (self) outputs;

    eachSystem = f:
      nixpkgs.lib.genAttrs ["x86_64-linux" "aarch64-linux"]
      (system: f system (import nixpkgs {inherit system;}));

    treefmtEval = eachSystem (_system: pkgs: inputs.treefmt-nix.lib.evalModule pkgs ./treefmt.nix);
  in {
    packages = eachSystem (_system: pkgs: import ./pkgs {inherit pkgs;});
    devShells = eachSystem (_system: pkgs: import ./devshells {inherit pkgs;});

    formatter = eachSystem (system: _pkgs: treefmtEval.${system}.config.build.wrapper);
    checks = eachSystem (system: _pkgs: {formatting = treefmtEval.${system}.config.build.check self;});

    lib = import ./lib {inherit inputs outputs;};

    overlays = import ./overlays {inherit inputs outputs;};
    templates = import ./templates {inherit inputs outputs;};
    nixosConfigurations = import ./hosts {inherit inputs outputs;};
    homeConfigurations = import ./home {inherit outputs;};
  };
}

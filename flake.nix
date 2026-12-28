{
  description = "one configuration to rule them all";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    nixpkgs-unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    home-manager = {
      url = "https://github.com/nix-community/home-manager/archive/release-26.11.tar.gz";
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
      url = "github:mitos-editor/mitos/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixcraft = {
      url = "github:loystonpais/nixcraft";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # no nixpkgs follows, the cachix cache only hits with its own pin
    rex-rune.url = "github:shuv1337/rex-rune";

    mandra = {
      url = "github:daniqss/mandra";
      # url = "path:/home/daniqss/mandra";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-raspberrypi.url = "github:nvmd/nixos-raspberrypi/develop";

    treefmt-nix.url = "github:numtide/treefmt-nix";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    import-tree.url = "github:vic/import-tree";
  };

  outputs = inputs: inputs.flake-parts.lib.mkFlake {inherit inputs;} (inputs.import-tree ./modules);
}

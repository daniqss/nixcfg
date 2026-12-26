{pkgs, ...}: {
  bibata-hyprcursor = pkgs.callPackage ./bibata-hyprcursor {};
  adwaita-colors = pkgs.callPackage ./adwaita-colors {};
  dirlock = pkgs.callPackage ./dirlock {};
  hitcountermanager = pkgs.callPackage ./hitcountermanager {};
  libsocketcan = pkgs.callPackage ./libsocketcan.nix {};
  morewaita-matugen = pkgs.callPackage ./morewaita-matugen {};
  worktree = pkgs.callPackage ./worktree {};
  spotifast = pkgs.callPackage ./spotifast {};
}

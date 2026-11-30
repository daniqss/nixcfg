{...}: {
  imports = [
    ./network.nix
    ./nix.nix
    ./tailscale.nix
    ./binfmt.nix
    ./gpg.nix
    ./syncthing.nix
    ./sudo.nix
    ./shell.nix
    ./boot.nix
    ./dns.nix
    ./theme.nix
    ./ssh.nix
  ];
}

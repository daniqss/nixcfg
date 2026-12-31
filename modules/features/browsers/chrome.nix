_: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: {
    home.packages = lib.mkIf config.graphical.browsers.enable [
      (pkgs.google-chrome.override {
        commandLineArgs = [
          "--no-default-browser-check"
          "--hide-crash-restore-bubble"
          # widevine renders black with gpu compositing in nvidia with wayland (netflix with audio + subs, no image)
          "--disable-gpu-compositing"
        ];
      })
    ];
  };
}

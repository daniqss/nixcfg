_: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    chrome = pkgs.google-chrome;
  in {
    home.packages = lib.mkIf (config.graphical.browsers.enable && lib.getName config.graphical.browsers.media == lib.getName chrome) [
      (chrome.override {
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

_: {
  flake.modules.homeManager.default = {
    pkgs,
    lib,
    config,
    ...
  }: let
    chrome = pkgs.google-chrome;
  in {
    home.packages = lib.mkIf (config.graphical.browsers.enable && config.graphical.browsers.media == chrome) [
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

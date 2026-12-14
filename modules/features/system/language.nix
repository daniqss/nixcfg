_: let
  languages = {
    en = {
      locale = "en_US.UTF-8";
      fallback = "en_US";
    };
    es = {
      locale = "es_ES.UTF-8";
      fallback = "es_ES:es";
    };
    gl = {
      locale = "gl_ES.UTF-8";
      fallback = "gl_ES:gl:es_ES:es";
    };
  };

  languageOption = {lib, ...}: {
    options.language = lib.mkOption {
      type = lib.types.enum (lib.attrNames languages);
      default = "en";
      description = "language of the system, set on the host and followed by its users unless they pick another one";
    };
  };
in {
  flake.modules.nixos.default = {
    lib,
    config,
    ...
  }: let
    userLanguages = config.home-manager.users |> lib.attrValues |> map (user: languages.${user.language}.locale);
  in {
    imports = [languageOption];

    i18n.defaultLocale = languages.${config.language}.locale;
    i18n.extraLocales = userLanguages |> lib.unique |> map (locale: "${locale}/UTF-8");

    home-manager.sharedModules =
      [{language = lib.mkDefault config.language;}]
      ++ lib.optional config.desktop.plasma.enable ({config, ...}: let
        inherit (languages.${config.language}) locale fallback;
      in {
        xdg.configFile."plasma-localerc".text = lib.generators.toINI {} {
          Formats.LANG = locale;
          Translations.LANGUAGE = fallback;
        };
      });
  };

  flake.modules.homeManager.default = {config, ...}: let
    inherit (languages.${config.language}) locale fallback;
  in {
    imports = [languageOption];

    home.language.base = locale;
    home.sessionVariables.LANGUAGE = fallback;
  };
}

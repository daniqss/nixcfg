{pkgs}: let
  mkMinecraft = import ./mk-minecraft.nix {inherit pkgs;};

  players = {
    ranicocs = "adce2a00-a1de-4904-a8d6-4474668a0a15";
  };
in {
  # TODO: this must be refactor
  # maybe flake parts and dendritic pattern could help
  ferreiros = mkMinecraft {
    name = "es herida q duele y no se siente";
    slug = "ferreiros";

    version = "26.4";

    loaderVersion = "0.20.1";

    icon = ../assets/icons/ferreiros.png;

    mods = {
      fabric-api = pkgs.fetchurl {
        name = "fabric-api.jar";
        url = "https://cdn.modrinth.com/data/P7dR8mSH/versions/7GNp109z/fabric-api-0.169.4%2B26.4.jar";
        hash = "sha512-L+3wpz+c7kRw/YTD5rOUE/CgTYTXpJDqR2cHR/sCbULVj64E3UURPOhuT28i+lK/hQ2ZmvaOQmDT34vebdx9uw==";
      };
      carpet = pkgs.fetchurl {
        name = "carpet.jar";
        url = "https://cdn.modrinth.com/data/TQTTVgYE/versions/njLz4gX0/fabric-carpet-26.4%2Bv261209.jar";
        hash = "sha512-Unky+AK8xTmKS5FjEJ9R1rCaREHbrXN6nsI/yjgbwpqGNyEo+0+kIWkTPQ0AJvCNXheEwPW9L3LLNRHVgeD0yQ==";
      };
      lithium = pkgs.fetchurl {
        name = "lithium.jar";
        url = "https://cdn.modrinth.com/data/gvQqBUqZ/versions/TeGISspc/lithium-fabric-0.27.0%2Bmc26.4.jar";
        hash = "sha512-HQkTq9gdcYQQECCPgT6cZBowcu6Foo8v7cEBOKyD1KOVJwtiT3FXQx0x9zv+IgfDZ6yCqkNpY6YsDmntQO3g1g==";
      };
    };

    clientMods = {
      sodium = pkgs.fetchurl {
        name = "sodium.jar";
        url = "https://cdn.modrinth.com/data/AANobbMI/versions/Q5eO2uNw/sodium-fabric-0.9.4%2Bmc26.4.jar";
        hash = "sha512-5N6ohAr1OXWE8LZltqzFUc4BcOQfR0KLEfGHVSaSA8erMTPYnhceoorxTf2tJ54yglIkbn0dE3MV4ljfbLPzkQ==";
      };
      iris = pkgs.fetchurl {
        name = "iris.jar";
        url = "https://cdn.modrinth.com/data/YL57xq9U/versions/ZPKMScvh/iris-fabric-1.12.4%2Bmc26.4.jar";
        hash = "sha512-+m1XDqIzROGK6UEfptFaa9UnHerRokbqamUWBVWzmdBdpETU7kSj8usaCK9PMn44xiHFckeylt7aPtNv92Gcrg==";
      };
      modmenu = pkgs.fetchurl {
        name = "modmenu.jar";
        url = "https://cdn.modrinth.com/data/mOgUt4GM/versions/hlDwy5VJ/modmenu-22.0.0-rc.1.jar";
        hash = "sha512-si8RUzhoYk4p4tUSfmg7jwvIXxaStAoYx4MPIwu55a5Pu28lM57vXOVfFWKP0l91+vRcRiDq00y13GZtV5hHYw==";
      };
      shulkerboxtooltip = pkgs.fetchurl {
        name = "shulkerboxtooltip.jar";
        url = "https://cdn.modrinth.com/data/2M01OLQq/versions/KdyofmCJ/shulkerboxtooltip-fabric-5.4.4%2B26.4.jar";
        hash = "sha512-9wAOJ5ttvyFmk/VDgHmyV4Arp8wDTJlR6kAh8bjj1plVB7GGYW7Zyn1VbGtWfsMIlXyknGEQbvxM0iNfn3QsXg==";
      };
    };

    shaderPack = pkgs.fetchurl {
      name = "complementary-reimagined.zip";
      url = "https://cdn.modrinth.com/data/HVnmMxH1/versions/fokAwHpM/ComplementaryReimagined_r5.10.1.zip";
      hash = "sha512-DdhksF52grcyERH/zmZ7dZm/YfjpmlN5Cl/WkRzRaAnkuPOBtdazFukw4U6vr+Hri25pqZxRRZ+TEHjtsiQyHg==";
    };

    whitelist = players;
    ops = players;

    server.java.memory = 2048;
    server.serverProperties = {
      view-distance = 16;
      simulation-distance = 10;
    };
    client.java.memory = 8192;

    client.files = {
      "shaderpacks/complementary-reimagined.zip".source = pkgs.fetchurl {
        name = "complementary-reimagined.zip";
        url = "https://cdn.modrinth.com/data/HVnmMxH1/versions/fokAwHpM/ComplementaryReimagined_r5.10.1.zip";
        hash = "sha512-DdhksF52grcyERH/zmZ7dZm/YfjpmlN5Cl/WkRzRaAnkuPOBtdazFukw4U6vr+Hri25pqZxRRZ+TEHjtsiQyHg==";
      };

      # merged at launch so the settings iris writes from its menu survive
      "config/iris.properties" = {
        method = "merge";
        type = "properties";
        value = {
          enableShaders = true;
          shaderPack = "complementary-reimagined.zip";
        };
      };
    };
  };
}

{inputs, ...}: {
  flake.nixosModules.mc = {pkgs, ...}: {
    imports = [inputs.nix-minecraft.nixosModules.minecraft-servers];
    nixpkgs.overlays = [inputs.nix-minecraft.overlay];

    services.minecraft-servers = {
      enable = true;
      eula = true;
      dataDir = "/var/lib/minecraft";

      servers.vanilla = {
        enable = true;
        autoStart = false;
        package = pkgs.fabricServers.fabric-26_3.override {
          jre_headless = pkgs.openjdk25_headless;
        };
        serverProperties = {
          difficulty = "hard";
          motd = "Bebiland";
        };

        symlinks = {
          "mods" = pkgs.linkFarmFromDrvs "mods" (builtins.attrValues {
            BadPackets = pkgs.fetchurl {
              url = "https://cdn.modrinth.com/data/ftdbN0KK/versions/1Gg68vyY/badpackets-fabric-0.12.3.jar";
              sha512 = "b838a763c04cee043a3d0844186fa27e6c67dd1b7e4f9bdcdb7d32823784056c357813ef3351e1436faf703ac3b2abb007b34e80b86b44accd50d18828bdd339";
            };
            C2ME = pkgs.fetchurl {
              url = "https://cdn.modrinth.com/data/VSNURh3q/versions/uJXIGMNg/c2me-fabric-mc26.3-0.4.2-alpha.0.126.jar";
              sha512 = "7667ed154f2115ea8076e0a25c5850f8224c4cbe0e899f236f1cc0528a772fdb9bd0c870f065af973fcfe39ddcb1f90464cdf1ad9e2c84a30e7e5e08e730fec5";
            };
            Collective = pkgs.fetchurl {
              url = "https://cdn.modrinth.com/data/e0M1UDsY/versions/mef3AzjQ/collective-26.3.0-8.90.jar";
              sha512 = "51bb4c48749f3db1d1f8ffd722c2534915da0b0906bd520f8037d328cb46a31c14f2b6736b01c9d7a51dc173a517a8f8541a3ea141ddf2441b01d4a67d7023d4";
            };
            FabricApi = pkgs.fetchurl {
              url = "https://cdn.modrinth.com/data/P7dR8mSH/versions/nhe4QKNC/fabric-api-0.169.0%2B26.3.jar";
              sha512 = "de3cf06d71059aeaf57f8e24ef32ca32316ef0d97b499998797807c30d87509868dad221d752658d50f0a4940342cd4dbe11ded3aa7a04b8c9c3c2c2c86b6772";
            };
            FabricLanguageKotlin = pkgs.fetchurl {
              url = "https://cdn.modrinth.com/data/Ha28R6CL/versions/5gm6MHc3/fabric-language-kotlin-1.14.4%2Bkotlin.2.5.0.jar";
              sha512 = "abba59557a24f1a8d01d5d34106bea4ab3af5e20a3329ca09ec838247105eacdcadf8c6bbf8c94a7849623df6b28efab17dd6fbe3729a57c83af982db6e9aac7";
            };
            Ferritecore = pkgs.fetchurl {
              url = "https://cdn.modrinth.com/data/uXXizFIs/versions/d5ddUdiB/ferritecore-9.0.0-fabric.jar";
              sha512 = "d81fa97e11784c19d42f89c2f433831d007603dd7193cee45fa177e4a6a9c52b384b198586e04a0f7f63cd996fed713322578bde9a8db57e1188854ae5cbe584";
            };
            Geyser = pkgs.fetchurl {
              url = "https://cdn.modrinth.com/data/wKkoqHrH/versions/2HjLhBzo/Geyser-Fabric-2.12.2-b1329.jar";
              sha512 = "68b148ad950c0f85343a61b05835a4d47ad0acd99a9b0febf7a060c80194671ba4efeb2f3ad970fc35bd490b358f7a5020384da054da8444dff8d8f7594fcf56";
            };
            NoChatReports = pkgs.fetchurl {
              url = "https://cdn.modrinth.com/data/qQyHxfxd/versions/e3GIS0Ep/NoChatReports-FABRIC-MC26.3-v2.21.3.jar";
              sha512 = "bf0730ff3a9119c4addc97ac09aeda6f14a4c69d477a4f8fcec6cda178bdd1c438b2b165d064e1d0dc1a97ed2de6d1cf791f67446b66bd24544b95acdbf5d0b8";
            };
            # ProxyProtocolSupport = pkgs.fetchurl {
            #   url = "https://cdn.modrinth.com/data/mfONdVnp/versions/YfPneWFy/proxy-protocol-support-1.2.2-fabric.jar";
            #   sha512 = "30f4880a09cdb2ce2716f99995ea84c6384e364cf30e012af4176c208482bbb462eb2d764bd2b03486637278f675ffe1ba5c805bf021f336b2fe5f29f20bffa5";
            # };
            Lithium = pkgs.fetchurl {
              url = "https://cdn.modrinth.com/data/gvQqBUqZ/versions/W9og9eYF/lithium-fabric-0.26.6%2Bmc26.3.jar";
              sha512 = "4c607a6088867b424d3b1ada329dc073090c617f85ca4eb8311bf415e57a499d4c0b02d6fbe3a54cadbe57b36cca6e16871371982dc4316bf37075fa95558403";
            };
            ShulkerBoxTooltip = pkgs.fetchurl {
              url = "https://cdn.modrinth.com/data/2M01OLQq/versions/60krd8u8/shulkerboxtooltip-fabric-5.4.3%2B26.3.jar";
              sha512 = "e5c5dc22e1a7eb386a3e3499ad1ea0571f9992554d4bb023dc12b3a989e2389b65d4be337199ca842b6d194801f2340bcd976007eb4ab7440a3bdec4a0fbabf3";
            };
            SilkierTouch = pkgs.fetchurl {
              url = "https://cdn.modrinth.com/data/dUaXeoyM/versions/PXWYKVsw/silkiertouch-26.3.0-1.4.jar";
              sha512 = "37f2071e7684af69746449452f78344708d2d04421175fc4e080d36cd18d644d714ee0bcb17ebe9a51ebc3aea93d0032625fb174e7a48200c8e0241893991557";
            };
            WTHIT = pkgs.fetchurl {
              url = "https://cdn.modrinth.com/data/6AQIaxuO/versions/egNmrjRn/wthit-26.3-fabric-21.1.0.jar";
              sha512 = "2369ebf86d23735f4ea5a85a2170a4f8729ddd296bbabb0ced9193b2b2fdb876666adb5d29d6b856092d35d1610f1bc3614a26faed981bb6c53532621a7b175d";
            };
            XaeroMinimap = pkgs.fetchurl {
              url = "https://cdn.modrinth.com/data/1bokaNcj/versions/nlWMQvIZ/xaerominimap-fabric-26.3-26.6.3.jar";
              sha512 = "e1d2c59576032afb0dbff284d5af99d2641964430f8540e7f49dfb393cad18769546e38d6a7d5e3387cd54e81a6a4b405a0837affceb06cb9e883481f6899710";
            };
            XaeroWorldMap = pkgs.fetchurl {
              url = "https://cdn.modrinth.com/data/NcUtCpym/versions/WcnIWnOg/xaeroworldmap-fabric-26.3-1.47.3.jar";
              sha512 = "2ee42557b724817008e82161cc91ea103e7900301b7065ecd39d01e9c68f5726d0c7a58d7feec1170e39e4d3e0c617170c5c8232bb0c49d7c0bfae771d6a4815";
            };
          });
        };
      };
    };
  };
}

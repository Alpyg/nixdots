{...}: {
  flake.nixosModules.zenithConfiguration = {lib, ...}: {
    networking.hostName = "zenith";

    sops.age.keyFile = "/home/zenith/.config/sops/age/keys.txt";
    nix.settings.trusted-users = ["zenith"];

    networking.useNetworkd = true;
    systemd.network.networks."40-lan" = {
      matchConfig.MACAddress = "00:16:3e:18:fc:ce";
      address = ["23.94.206.117/26"];
      routes = [
        {
          Gateway = "23.94.206.65";
          GatewayOnLink = true;
        }
      ];
      linkConfig.RequiredForOnline = "routable";
    };
    networking.nameservers = [
      "1.1.1.1"
      "9.9.9.9"
    ];

    services.openssh.enable = lib.mkForce false;
    services.tailscale.extraSetFlags = ["--ssh"];

    documentation = {
      doc.enable = false;
      man.enable = false;
      info.enable = false;
    };

    services.mc-proxy = {
      enable = true;
      servers.vanilla = {
        javaPort = 25565;
        bedrockPort = 19132;
      };
    };
  };
}

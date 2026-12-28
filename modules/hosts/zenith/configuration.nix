{...}: {
  # Zenith-specific NixOS settings. Everything generic (tailscale, firewall base,
  # openssh, fish, nix settings, tz/locale, stateVersion) comes from the slim base.
  flake.nixosModules.zenithConfiguration = {
    lib,
    ...
  }: {
    networking.hostName = "zenith";

    nix.settings.trusted-users = ["zenith"];

    # Static IP via systemd-networkd (no NetworkManager on this VPS)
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

    # SSH via Tailscale only: no public port 22, openssh disabled, tailscaled
    # serves SSH on the tailnet IP (see docs/hardening-plan.md). The root ACL
    # rule from yutu keeps `nixos-rebuild --target-host root@zenith` working.
    services.openssh.enable = lib.mkForce false;
    services.tailscale.extraSetFlags = ["--ssh"];

    documentation = {
      doc.enable = false;
      man.enable = false;
      info.enable = false;
    };

    zramSwap = {
      enable = true;
      memoryPercent = 50;
    };
  };
}
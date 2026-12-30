{...}: {
  flake.nixosModules.nexusConfiguration = {
    pkgs,
    config,
    lib,
    ...
  }: {
    sops.age.keyFile = "/home/nexus/.config/sops/age/keys.txt";
    nix.settings.trusted-users = ["nexus"];
    networking.hostName = "nexus";

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;
    networking.networkmanager.enable = true;
  };
}

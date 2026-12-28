{
  self,
  inputs,
  ...
}: {
  flake.nixosConfigurations.nexus = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.base
      self.nixosModules.nexusConfiguration
      self.nixosModules.nexusHardware
      self.nixosModules.nexusUsers

      inputs.home-manager.nixosModules.default
      inputs.sops.nixosModules.sops

      self.nixosModules.traefik
      self.nixosModules.cloudflared
      self.nixosModules.adguard
      self.nixosModules.vaultwarden
      self.nixosModules.kavita
      # self.nixosModules.obsidian
      # self.nixosModules.ferrofin

      self.nixosModules.mc
    ];
  };

  flake.nixosModules.nexusUsers = {pkgs, ...}: {
    users.users.nexus = {
      isNormalUser = true;
      extraGroups = [
        "networkmanager"
        "wheel"
        "storage"
      ];
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBJ22l6WkCClRwfL1PyqxnrX4xbAHN99rMNhMBffwR4w alpyg@yutu"
      ];
    };
    home-manager.users.nexus = self.homeModules.nexus;
  };
}

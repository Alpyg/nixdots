{
  self,
  inputs,
  ...
}: {
  flake.nixosConfigurations.yutu = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.base
      self.nixosModules.yutuConfiguration
      self.nixosModules.yutuHardware
      self.nixosModules.yutuUsers

      inputs.nur.modules.nixos.default
      inputs.home-manager.nixosModules.default
      inputs.sops.nixosModules.sops
      inputs.nixpkgs-xr.nixosModules.nixpkgs-xr
      inputs.droidloom.nixosModules.default

      self.nixosModules.noctalia
      self.nixosModules.sunshine
      self.nixosModules.pipewire
    ];
  };

  flake.nixosModules.yutuUsers = {pkgs, ...}: {
    users.users.alpyg = {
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
    home-manager.users.alpyg = self.homeModules.alpyg;
  };
}

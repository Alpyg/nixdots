{
  self,
  inputs,
  ...
}: {
  flake.nixosConfigurations.t470 = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.base
      self.nixosModules.t470Configuration
      self.nixosModules.t470Hardware
      self.nixosModules.t470Users

      inputs.nur.modules.nixos.default
      inputs.home-manager.nixosModules.default
      inputs.sops.nixosModules.sops

      self.nixosModules.noctalia
    ];
  };

  flake.nixosModules.t470Users = {pkgs, ...}: {
    users.users.t470 = {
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
    home-manager.users.t470 = self.homeModules.t470;
  };
}

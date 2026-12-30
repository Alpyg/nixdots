{
  self,
  inputs,
  ...
}: {
  flake.nixosConfigurations.zenith = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      inputs.disko.nixosModules.default
      self.nixosModules.base
      self.nixosModules.zenithConfiguration
      self.nixosModules.zenithHardware
      self.nixosModules.zenithUsers

      inputs.home-manager.nixosModules.default
      inputs.sops.nixosModules.sops

      self.nixosModules.traefik
      self.nixosModules.cloudflared
      self.nixosModules.mc-proxy
      self.nixosModules.bami
    ];
  };

  flake.nixosModules.zenithUsers = {...}: {
    users.users.zenith = {
      isNormalUser = true;
      extraGroups = ["wheel"];
    };
    home-manager.users.zenith = self.homeModules.zenith;
  };
}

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
    ];
  };

  flake.nixosModules.zenithUsers = {...}: {
    # No SSH authorizedKeys: zenith uses Tailscale SSH only (tailnet identity,
    # not authorized_keys). See docs/hardening-plan.md.
    users.users.zenith = {
      isNormalUser = true;
      extraGroups = ["wheel"];
    };
    home-manager.users.zenith = self.homeModules.zenith;
  };
}

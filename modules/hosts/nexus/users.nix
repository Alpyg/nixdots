{
  self,
  inputs,
  ...
}: {
  flake.homeConfigurations.nexus = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = import inputs.nixpkgs {system = "x86_64-linux";};
    modules = [
      # homeModules.base comes in via homeModules.nexus (which imports it)
      self.homeModules.nexus
    ];
  };

  flake.homeModules.nexus = {pkgs, ...}: {
    imports = [
      self.homeModules.base
    ];

    home = {
      username = "nexus";
      homeDirectory = "/home/nexus";
    };

    programs.home-manager.enable = true;
    programs.zoxide = {
      enable = true;
      enableFishIntegration = true;
    };

    home.packages = with pkgs; [
      p7zip
      unzip
      sops
      self.packages.${pkgs.stdenv.hostPlatform.system}.nvim
    ];
  };
}

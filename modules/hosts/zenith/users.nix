{
  self,
  inputs,
  ...
}: {
  flake.homeConfigurations.zenith = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = import inputs.nixpkgs {system = "x86_64-linux";};
    modules = [
      self.homeModules.zenith
    ];
  };

  flake.homeModules.zenith = {pkgs, ...}: {
    imports = [
      self.homeModules.base
      self.homeModules.stylix
    ];

    home = {
      username = "zenith";
      homeDirectory = "/home/zenith";
    };

    programs.home-manager.enable = true;
    programs.fish.enable = true;
    programs.zoxide = {
      enable = true;
      enableFishIntegration = true;
    };

    home.packages = with pkgs; [
      p7zip
      unzip

      # self.packages.${pkgs.stdenv.hostPlatform.system}.nvim
    ];
  };
}

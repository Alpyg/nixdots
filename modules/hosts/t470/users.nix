{
  self,
  inputs,
  ...
}: {
  flake.homeConfigurations.t470 = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = import inputs.nixpkgs {system = "x86_64-linux";};
    modules = [
      self.homeModules.t470
    ];
  };

  flake.homeModules.t470 = {pkgs, ...}: {
    imports = [
      self.homeModules.desktop
      self.homeModules.dev
    ];

    nixpkgs = {
      overlays = [
        inputs.nur.overlays.default
      ];
      config = {
        allowUnfree = true;
        allowUnfreePredicate = _: true;
        permittedInsecurePackages = [
          "electron-40.10.5"
        ];
      };
    };

    home = {
      username = "t470";
      homeDirectory = "/home/t470";
    };

    programs.home-manager.enable = true;
    programs.fish.enable = true;
    programs.zoxide = {
      enable = true;
      enableFishIntegration = true;
    };

    services.kdeconnect.enable = true;

    # Host-specific extras; shared desktop apps come from homeModules.desktop
    home.packages = with pkgs; [
      self.packages.${pkgs.stdenv.hostPlatform.system}.nvim
    ];
  };
}

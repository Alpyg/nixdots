{
  self,
  inputs,
  ...
}: {
  flake.homeConfigurations.alpyg = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = import inputs.nixpkgs {system = "x86_64-linux";};
    modules = [
      self.homeModules.alpyg
    ];
  };

  flake.homeModules.alpyg = {pkgs, ...}: {
    imports = [
      self.homeModules.desktop
      self.homeModules.dev
      self.homeModules.gaming
      self.homeModules.llm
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
      username = "alpyg";
      homeDirectory = "/home/alpyg";
    };

    programs.home-manager.enable = true;
    programs.obs-studio.enable = true;
    programs.zoxide = {
      enable = true;
      enableFishIntegration = true;
    };

    services.kdeconnect.enable = true;

    # Host-specific extras; shared desktop apps come from homeModules.desktop
    home.packages = with pkgs; [
      libnotify
      vlc
      calibre
      unityhub
      alcom
      goverlay
      osu-lazer
      prusa-slicer
      stremio-linux-shell
      kicad
      blender
      openscad
      # freecad
      gimp
      r2modman
      blockbench
      self.packages.${pkgs.stdenv.hostPlatform.system}.nvim
    ];

    xdg.mimeApps.defaultApplications = {
      "x-scheme-handler/nxm" = "/home/alpyg/.nix-profile/bin/vortex-nxm";
    };
  };
}

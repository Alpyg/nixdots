{inputs, ...}: {
  flake.nixosModules.stylix = {pkgs, ...}: {
    imports = [
      inputs.stylix.nixosModules.stylix
    ];
    stylix = {
      enable = true;
      enableReleaseChecks = false;
      base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";

      targets = {
        chromium.enable = true;
      };
    };
  };

  flake.homeModules.stylix = {pkgs, ...}: {
    # NOTE: inputs.stylix.homeModules.stylix is NOT imported here. In the NixOS
    # context stylix's homeManagerIntegration already supplies it to HM users;
    # importing it here would double-define stylix.base16. Standalone
    # homeConfigurations lack that integration (pre-existing limitation).
    stylix = {
      fonts.sizes = {
        applications = 9;
        desktop = 9;
      };

      targets = {
        zellij.enable = true;
        nixcord.enable = false;
        # nixpkgs renamed river -> river-classic; stylix not updated yet (stylix#2582).
        # No host uses river, so disable to silence the rename warning.
        river.enable = false;
        firefox.profileNames = ["Alpyg"];
        zen-browser.profileNames = ["Alpyg"];
      };
    };
  };
}

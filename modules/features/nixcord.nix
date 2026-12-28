{inputs, ...}: {
  flake.homeModules.nixcord = {pkgs, ...}: {
    imports = [
      inputs.nixcord.homeModules.nixcord
    ];

    nixpkgs.overlays = [
      (final: _prev: {
        pnpm_11_27_0 = final.pnpm_11;
      })
    ];

    programs.nixcord = {
      enable = true;
      discord.phoenix = {
        enable = true;
        clientMod = "sunbird";
        sunbird.package = let
          sunbird = pkgs.callPackage "${inputs.nixcord.outPath}/pkgs/sunbird" {};
        in
          sunbird.overrideAttrs (_: {
            patchFlags = ["-p1" "--fuzz=2"];
          });
      };
      config = {
        frameless = true;
        plugins.sunbird = {
          better-folders.enable = true;
          # betterRoleContext.enable = true;
          # betterRoleDot.enable = true;
          call-timer.enable = true;
          clear-urls.enable = true;
          # crashHandler.enable = true;
          fakenitro.enable = true;
          image-zoom = {
            enable = true;
            zoom = 3.0;
            size = 700.0;
          };
          member-count.enable = true;
          message-logger = {
            enable = true;
            ignoreSelf = true;
            ignoreBots = true;
          };
          pin-dms.enable = true;
          silent-typing.enable = true;
          # typingIndicator.enable = true;
        };
      };
    };
  };
}

{...}: {
  flake.nixosModules.sunshine = {...}: {
    services.sunshine = {
      enable = true;
      openFirewall = true;

      settings = {
        sunshine_name = "yutu";
        output_name = "tablet";
        stream_audio = "disabled";
        encoder = "vaapi";
        vaapi_quality = "balanced";
      };
    };
  };
}

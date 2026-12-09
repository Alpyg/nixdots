{...}: {
  flake.nixosModules.ferrofin = {
    config,
    pkgs,
    ...
  }: let
    port = 60004;
  in {
    services.traefik.routes = [
      {
        name = "ferrofin";
        domain = "ferrofin.alpyg.dev";
        port = port;
      }
    ];

    virtualisation.oci-containers.backend = "podman";
    virtualisation.oci-containers.containers.ferrofin = {
      image = "ghcr.io/mangoleaf/ferrofin:latest";
      ports = ["0.0.0.0:${toString port}:8096"];
      volumes = [
        "ferrofin-data:/data"
        "/home/nexus/ferrofin:/media:ro"
      ];
    };
  };
}

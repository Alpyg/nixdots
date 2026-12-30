{...}: {
  flake.nixosModules.traefik = {
    pkgs,
    config,
    lib,
    ...
  }: let
    inherit (lib) mkOption types;

    cfg = config.services.traefik;

    mkRoutes = routes: let
      toRouter = name: r: let
        resolver = r.certResolver or "letsencrypt";
      in
        {
          rule = "Host(`${r.domain}`)";
          entryPoints = [
            (
              if resolver != null
              then "websecure"
              else "web"
            )
          ];
          service = name;
        }
        // lib.optionalAttrs (resolver != null) {tls.certResolver = resolver;};

      toService = _: r: {
        loadBalancer.servers = [
          {
            url =
              if r.address != null
              then r.address
              else "http://127.0.0.1:${toString r.port}";
          }
        ];
      };
    in {
      http.routers = lib.mapAttrs toRouter routes;
      http.services = lib.mapAttrs toService routes;
    };
  in {
    options.services.traefik.routes = mkOption {
      type = types.attrsOf (types.submodule {
        options = {
          domain = mkOption {type = types.str;};
          port = mkOption {
            type = types.port;
            default = null;
          };
          address = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "http://ip:port";
          };
          certResolver = mkOption {
            type = types.nullOr (types.enum ["letsencrypt"]);
            default = null;
            description = "'letsencrypt' or null";
          };
        };
      });
      default = {};
      description = "Traefik routers/services to generate. Attribute names become router/service names.";
    };

    config = {
      _module.args.mkRoutes = mkRoutes;

      sops.secrets."traefik/env".owner = "traefik";
      services.traefik = {
        enable = true;

        routes = {
          adguard = {
            domain = "adguard.alpyg.dev";
            address = "http://nexus:60000";
            certResolver = "letsencrypt";
          };
          vaultwarden = {
            domain = "vaultwarden.alpyg.dev";
            address = "http://nexus:60001";
            certResolver = "letsencrypt";
          };
          kavita = {
            domain = "kavita.alpyg.dev";
            address = "http://nexus:60003";
          };

          bami = {
            domain = "vermilio.alpyg.dev";
            address = "http://zenith:60000";
          };
        };

        environmentFiles = [config.sops.secrets."traefik/env".path];

        staticConfigOptions = {
          entryPoints = {
            web = {
              address = ":80";
              asDefault = true;
            };

            websecure = {
              address = ":443";
              asDefault = true;
              http.tls.certResolver = "letsencrypt";
            };
          };

          api = {
            dashboard = false;
            insecure = false;
          };

          log = {
            level = "INFO";
            filePath = "${config.services.traefik.dataDir}/traefik.log";
            format = "json";
          };

          certificatesResolvers.letsencrypt.acme = {
            email = "postmaster@alpyg.dev";
            storage = "${config.services.traefik.dataDir}/acme.json";
            dnsChallenge = {
              provider = "cloudflare";
              resolvers = ["1.1.1.1:53" "8.8.8.8:53"];
            };
          };
        };

        dynamicConfigOptions = mkRoutes cfg.routes;
      };
    };
  };
}

{...}: {
  flake.nixosModules.mc-proxy = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.services.mc-proxy;

    inherit (lib) concatStringsSep mapAttrsToList;

    listeners = concatStringsSep "\n\n" (
      mapAttrsToList (
        name: server: ''
          # ${name}
          tcp/:${toString server.javaPort} {
            route {
              proxy tcp/${cfg.upstreamHost}:${toString server.javaPort}
            }
          }

          dp/:${toString server.bedrockPort} {
            route {
              proxy udp/${cfg.upstreamHost}:${toString server.bedrockPort}
            }
          }''
      )
      cfg.servers
    );

    caddyfile = pkgs.writeText "Caddyfile" (concatStringsSep "\n" [
      "{"
      "\tlayer4 {"
      listeners
      "\t}"
      "}"
      ""
    ]);
  in {
    options.services.mc-proxy = {
      enable = lib.mkEnableOption "Minecraft L4 reverse proxy";

      upstreamHost = lib.mkOption {
        type = lib.types.str;
        default = "nexus";
        description = ''
          Tailscale hostname the Minecraft servers run on. Reachable by name
          through Tailscale MagicDNS.
        '';
      };

      baseDomain = lib.mkOption {
        type = lib.types.str;
        default = "mc.alpyg.dev";
        description = ''
          Base domain the Minecraft server subdomains live under. DNS records are
          maintained by hand in Cloudflare and are not managed here.
        '';
      };

      servers = lib.mkOption {
        type = lib.types.attrsOf (lib.types.submodule {
          options = {
            javaPort = lib.mkOption {
              type = lib.types.port;
              default = 25565;
              description = "TCP port the Java Edition server listens on.";
            };
            bedrockPort = lib.mkOption {
              type = lib.types.port;
              default = 19132;
              description = "UDP port the Bedrock Edition server listens on.";
            };
          };
        });
        default = {};
        description = ''
          Servers to L4-proxy. Each attribute name doubles as the Cloudflare
          subdomain of the server.
        '';
      };
    };

    config = lib.mkIf cfg.enable {
      services.caddy = {
        enable = true;
        package = pkgs.caddy.withPlugins {
          plugins = ["github.com/mholt/caddy-l4@v0.1.3"];
          hash = "sha256-kQXG/LLA+PDQTq25U/h+aG02xvqRt/j+F1nNny7CRu8=";
        };
        configFile = caddyfile;
      };

      networking.firewall.allowedTCPPorts = mapAttrsToList (_: s: s.javaPort) cfg.servers;
      networking.firewall.allowedUDPPorts = mapAttrsToList (_: s: s.bedrockPort) cfg.servers;
    };
  };
}

{inputs, ...}: {
  flake.nixosModules.bami = {
    config,
    lib,
    pkgs,
    ...
  }: {
    imports = [inputs.bami.nixosModules.default];

    sops.secrets."bami/backend" = {owner = "vermilio";};
    sops.secrets."bami/bot" = {owner = "vermilio";};
    sops.secrets."bami/dbPassword" = {owner = "postgres";};

    services.postgresql = {
      enable = true;
      enableTCPIP = true;
      ensureDatabases = ["vermilio"];
      ensureUsers = [
        {
          name = "vermilio";
          ensureDBOwnership = true;
        }
      ];
      authentication = lib.mkBefore ''
        host vermilio vermilio 100.97.93.8/32 scram-sha-256
      '';
    };

    services.vermilio = {
      backend = {
        enable = true;
        package = inputs.bami.packages.${pkgs.stdenv.hostPlatform.system}.vermilio-backend;
        environmentFile = config.sops.secrets."bami/backend".path;
        port = 60000;
      };
      bot = {
        enable = true;
        package = inputs.bami.packages.${pkgs.stdenv.hostPlatform.system}.vermilio-bot;
        environmentFile = config.sops.secrets."bami/bot".path;
      };
    };

    systemd.services.vermilio-db-password = {
      description = "Set the Vermilio database role password";
      wantedBy = ["multi-user.target"];
      after = ["postgresql.service" "postgresql-setup.service"];
      requires = ["postgresql.service" "postgresql-setup.service"];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        User = "postgres";
        Group = "postgres";
        ExecStart = pkgs.writeShellScript "vermilio-db-password" ''
          exec ${config.services.postgresql.package}/bin/psql -U postgres -d postgres -v ON_ERROR_STOP=1 \
            -c "ALTER ROLE vermilio PASSWORD '$(cat ${config.sops.secrets."bami/dbPassword".path})'"
        '';
        NoNewPrivileges = true;
        ProtectSystem = "full";
        ProtectHome = true;
      };
    };
  };
}

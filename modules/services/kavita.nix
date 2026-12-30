{...}: {
  flake.nixosModules.kavita = {
    config,
    pkgs,
    ...
  }: let
    port = 60003;
  in {
    sops.secrets."kavita/token".owner = "kavita";
    services.kavita = {
      enable = true;
      settings = {
        IpAddresses = "0.0.0.0";
        Port = port;
        TokenKey = "@token_key@";
      };
      credentials.token_key = config.sops.secrets."kavita/token".path;
    };
  };
}

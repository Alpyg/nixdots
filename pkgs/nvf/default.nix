{inputs, ...}: let
  lib = inputs.nixpkgs.lib;
  systems = ["x86_64-linux"];
  forAllSystems = f: lib.genAttrs systems f;
in {
  packages = forAllSystems (system: let
    pkgs = inputs.nixpkgs.legacyPackages.${system};
    wlib = inputs.wrapper-modules.lib;

    nvimConfig = inputs.nvf.lib.neovimConfiguration {
      inherit pkgs;
      modules = [./config];
    };

    neovim = wlib.evalPackage [
      {inherit pkgs;}
      ({
        pkgs,
        wlib,
        ...
      }: {
        imports = [wlib.wrapperModules.neovim];
        package = nvimConfig.neovim;
      })
    ];
  in {
    default = neovim;
    nvim = neovim;
    inherit nvimConfig;
  });
}

{inputs, ...}: let
  strata = import ../../pkgs/strata.nix {inherit inputs;};
in {
  flake.packages = strata.packages;

  flake.homeModules.llm = {pkgs, ...}: let
    llama-cpp = pkgs.llama-cpp.override {
      cudaSupport = true;
    };
  in {
    imports = [
      inputs.pi.homeModules.default
      strata.homeModule
    ];

    programs.strata = {
      enable = true;
    };

    programs.pi.coding-agent = {
      enable = true;
    };

    home.packages = [
      llama-cpp
      pkgs.unsloth-desktop
    ];
  };
}

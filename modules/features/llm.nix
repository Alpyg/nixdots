{inputs, ...}: {
  flake.homeModules.llm = {pkgs, ...}: let
    llama-cpp = pkgs.llama-cpp.override {
      cudaSupport = true;
    };
  in {
    imports = [
      inputs.pi.homeModules.default
    ];

    home.packages = [
      llama-cpp
      pkgs.unsloth-desktop
    ];

    programs.pi.coding-agent = {
      enable = true;
    };
  };
}

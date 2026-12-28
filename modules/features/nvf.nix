{inputs, ...}: let
  nvf = import ../../pkgs/nvf/default.nix {inherit inputs;};
in {
  flake.packages.x86_64-linux.nvim = nvf.packages.x86_64-linux.default;
}

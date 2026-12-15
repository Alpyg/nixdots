{...}: {
  flake.homeModules.dev = {pkgs, ...}: {
    programs.git = {
      enable = true;
      lfs.enable = true;

      settings = {
        user.name = "Alpyg";
        user.email = "alpyg@pm.me";
        init.defaultBranch = "main";
      };
    };
    programs.gh.enable = true;
    programs.lazygit.enable = true;
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    programs.tmux.enable = true;
    programs.tmux.mouse = true;
    programs.tmux.baseIndex = 1;

    programs.devenv = {
      enable = true;
      enableFishIntegration = true;
    };

    home.packages = with pkgs; [
      bun
      dbeaver-bin
      lazydocker
      zellij
      libnotify
      mask
      tokei
      jq
      zig
      zls
      watchexec
      typst

      opencode
      claude-code
    ];
  };
}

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
    programs.lazydocker.enable = true;
    programs.lazysql.enable = true;

    programs.zellij.enable = true;

    programs.tmux.enable = true;
    programs.tmux.mouse = true;
    programs.tmux.baseIndex = 1;

    programs.devenv = {
      enable = true;
      enableFishIntegration = true;
    };

    programs.bun.enable = true;
    programs.jq.enable = true;

    home.packages = with pkgs; [
      mask
      tokei
      zig
      zls
      watchexec
      typst

      libnotify
      dbeaver-bin
    ];
  };
}

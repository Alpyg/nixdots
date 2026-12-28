{
  self,
  lib,
  ...
}: {
  flake.homeModules.base = {pkgs, ...}: {
    imports = [
      self.homeModules.stylix
    ];

    programs.fish = {
      enable = true;
      shellAliases = {
        l = "ls -lah";
      };
    };

    programs.foot = {
      enable = true;
      server.enable = true;
      settings = lib.mkForce {
        main = {
          "dpi-aware" = "yes";
          font = "DejaVu Sans Mono:size=8";
          term = "xterm-256color";
        };
        mouse = {
          hide-when-typing = "yes";
        };
        scrollback = {
          lines = 100000;
        };
      };
    };

    programs.btop = {
      enable = true;
      package = pkgs.btop-cuda;
      settings = {
        update_ms = 100;
        use_fstab = false;
        disks_filter = "/ /mnt/x /mnt/y /mnt/z";
      };
    };

    home.packages = with pkgs; [
      sops
      dust
      dua
      eza
      fd
      lldb
      ripgrep-all
      xh
    ];

    home.shellAliases = {
      ls = "eza";
    };

    xdg.configFile."menus/applications.menu".text =
      builtins.readFile "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";

    systemd.user.startServices = "sd-switch";
    home.stateVersion = "26.11";
  };
}

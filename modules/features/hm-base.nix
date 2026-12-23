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
      mangohud
      dust
      dua
      eza
      fd
      lldb
      ripgrep-all
      # uutils-coreutils-noprefix
      xh
    ];

    home.shellAliases = {
      ls = "eza";
    };

    programs.bat = {
      enable = true;
      extraPackages = with pkgs.bat-extras; [
        batdiff
        batgrep
        batman
        batpipe
        batwatch
        prettybat
      ];
    };

    programs.yazi = {
      enable = true;
      settings.manager.show_hidden = true;
    };

    programs.helix = {
      enable = true;
      settings = {
        editor.cursor-shape = {
          normal = "block";
          insert = "bar";
          select = "underline";
        };
      };
    };

    # programs.bat = {
    #   enable = true;
    #   extraPackages = with pkgs.bat-extras; [
    #     batdiff
    #     batgrep
    #     batman
    #     batpipe
    #     batwatch
    #     prettybat
    #   ];
    # };

    # programs.yazi = {
    #   enable = true;
    #   settings.manager.show_hidden = true;
    # };

    # programs.helix = {
    #   enable = true;
    #   settings = {
    #     editor.cursor-shape = {
    #       normal = "block";
    #       insert = "bar";
    #       select = "underline";
    #     };
    #   };
    # };

    xdg.configFile."menus/applications.menu".text =
      builtins.readFile "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";

    systemd.user.startServices = "sd-switch";
    home.stateVersion = "26.11";
  };
}

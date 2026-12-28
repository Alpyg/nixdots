{self, ...}: {
  flake.homeModules.desktop = {pkgs, ...}: {
    imports = [
      self.homeModules.base
      self.homeModules.noctalia
      self.homeModules.browser
      self.homeModules.nixcord
    ];

    home.packages = with pkgs; [
      libsForQt5.qt5ct
      kdePackages.qt6ct
      kdePackages.breeze-gtk
      kdePackages.breeze-icons
      kdePackages.qtstyleplugin-kvantum
      kdePackages.kdegraphics-thumbnailers
      kdePackages.ffmpegthumbs
      kdePackages.qtimageformats
      kdePackages.qtsvg
      kdePackages.dolphin
      kdePackages.gwenview
      kdePackages.ark
      kdePackages.ktorrent
      kdePackages.filelight
      kdePackages.kate
      kdePackages.kio
      kdePackages.kio-fuse
      kdePackages.kservice
      kdePackages.polkit-kde-agent-1

      mpv
      syncplay
      playerctl
      flameshot

      xclip
      catppuccin-fcitx5
      p7zip
      unzip
      unrar
      thunderbird
      brave
      obsidian
      prismlauncher
      anki
    ];

    services.gnome-keyring.enable = true;
  };
}

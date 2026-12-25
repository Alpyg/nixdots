{...}: {
  flake.nixosModules.yutuConfiguration = {
    pkgs,
    config,
    lib,
    ...
  }: {
    sops.age.keyFile = "/home/alpyg/.config/sops/age/keys.txt";
    nix.settings.trusted-users = ["alpyg"];
    networking.hostName = "yutu";

    nix.settings = {
      cores = 12;
      max-jobs = 8;
    };

    # Run aarch64 binaries via qemu (needed to build mobile-nixos device images
    # on this x86_64 host; see /mnt/x/Dev/mobile-nixos/docs/build.md).
    boot.binfmt.emulatedSystems = ["aarch64-linux"];

    hardware.graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [
        intel-media-driver
        vulkan-loader
        vulkan-tools
      ];
    };
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings = {
        General = {
          Experimental = true;
          FastConnectable = true;
        };
      };
    };
    hardware.opentabletdriver.enable = true;
    hardware.nvidia = {
      modesetting.enable = true;
      powerManagement.enable = false;
      powerManagement.finegrained = false;
      open = false;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;
      prime = {
        offload.enable = true;
        offload.enableOffloadCmd = true;
        reverseSync.enable = true;
        intelBusId = "PCI:0:2:0";
        nvidiaBusId = "PCI:1:0:0";
      };
    };
    services.xserver.videoDrivers = ["nvidia"];
    hardware.nvidia-container-toolkit.enable = true;

    programs.mosh.enable = true;
    programs.partition-manager.enable = true;

    programs.gamemode.enable = true;
    programs.gamescope.enable = true;
    programs.steam = {
      enable = true;
      package = pkgs.steam.override {
        extraProfile = ''
          export PRESSURE_VESSEL_FILESYSTEMS_RW=$XDG_RUNTIME_DIR/wivrn/comp_ipc
          export PRESSURE_VESSEL_IMPORT_OPENXR_1_RUNTIMES=1
          unset TZ
        '';
      };
      protontricks.enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      extraCompatPackages = with pkgs; [
        proton-ge-bin
      ];
    };

    programs.obs-studio = {
      enable = true;
      enableVirtualCamera = true;

      plugins = with pkgs.obs-studio-plugins; [
        obs-backgroundremoval
        obs-pipewire-audio-capture
        obs-vaapi
        obs-gstreamer
        obs-vkcapture
      ];
    };

    services.wivrn = {
      enable = true;
      openFirewall = true;
      autoStart = true;

      package = pkgs.wivrn.override {config.cudaSupport = true;};

      config = {
        enable = true;
        json = {
          scale = 0.5;
          bitrate = 100000000;
          encoders = [
            {
              encoder = "nvenc";
              codec = "h264";
              width = 1.0;
              height = 1.0;
              offset_x = 0.0;
              offset_y = 0.0;
            }
          ];
          application = with pkgs; [wayvr];
        };
      };
    };
    systemd.user.services.wivrn.environment.DBUS_SESSION_BUS_ADDRESS = "unix:path=%t/bus";

    virtualisation.waydroid = {
      enable = true;
      package = pkgs.waydroid-nftables;
    };

    programs.droidloom = {
      enable = true;
      gapps = true;
    };

    environment = {
      sessionVariables = {
        XDG_CACHE_HOME = "$HOME/.cache";
        XDG_CONFIG_HOME = "$HOME/.config";
        XDG_DATA_HOME = "$HOME/.local/share";
        XDG_STATE_HOME = "$HOME/.local/state";
        # QT_QPA_PLATFORMTHEME = "qt6ct";
        MOZ_ENABLE_WAYLAND = "1";
        NIXOS_OZONE_WL = "1";
        T_QPA_PLATFORM = "wayland";
        GDK_BACKEND = "wayland";
        WLR_NO_HARDWARE_CURSORS = "1";
        LIBVA_DRIVER_NAME = "iHD";
      };
    };

    fonts.packages = with pkgs; [nerd-fonts.noto];

    services.samba = {
      enable = true;
      openFirewall = true;

      settings = {
        global = {
          "workgroup" = "WORKGROUP";
          "server string" = "smbnix";
          "netbios name" = "smbnix";
          "disable netbios" = "yes";

          "interfaces" = "lo eno1";
          "bind interfaces only" = "yes";

          "security" = "user";
          "use sendfile" = "yes";
          "max protocol" = "smb3";
          "min protocol" = "smb2";
          "guest account" = "alpyg";
          "map to guest" = "bad user";
        };
        "Anime" = {
          "path" = "/mnt/y/.torrents/Anime";
          "browsable" = "yes";
          "read only" = "yes";
          "guest ok" = "yes";
          "create mask" = "0644";
          "directory mask" = "0755";
          "force user" = "alpyg";
          "valid users" = "alpyg";
        };
      };
    };

    services.samba-wsdd = {
      enable = true;
      openFirewall = true;
    };
  };
}

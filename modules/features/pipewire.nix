{...}: {
  flake.nixosModules.pipewire = {
    pkgs,
    config,
    lib,
    ...
  }: let
    renameNode = name: label: {
      matches = [{"node.name" = name;}];
      actions = {
        "update-props" = {
          "node.nick" = label;
          "node.description" = label;
        };
      };
    };
  in {
    services.pipewire = {
      extraLadspaPackages = with pkgs; [rnnoise-plugin];
      extraConfig.pipewire = {
        "99-input-denoising" = {
          "context.modules" = [
            {
              name = "libpipewire-module-filter-chain";
              args = {
                "node.description" = "Noise Canceling source";
                "media.name" = "Noise Canceling source";
                "filter.graph" = {
                  nodes = [
                    {
                      type = "ladspa";
                      name = "rnnoise";
                      plugin = "${pkgs.rnnoise-plugin}/lib/ladspa/librnnoise_ladspa.so";
                      label = "noise_suppressor_mono";
                      control = {
                        "VAD Threshold (%)" = 50.0;
                        "VAD Grace Period (ms)" = 200;
                        "Retroactive VAD Grace (ms)" = 0;
                      };
                    }
                  ];
                };
                "capture.props" = {
                  "node.name" = "capture.rnnoise_source";
                  "node.passive" = true;
                  "audio.rate" = 48000;
                };
                "playback.props" = {
                  "node.name" = "rnnoise_source";
                  "media.class" = "Audio/Source";
                  "audio.rate" = 48000;
                };
              };
            }
          ];
        };
        "51-sunshine-rename" = {
          "monitor.alsa.rules" = [
            (renameNode "sink-sunshine-stereo" "Sunshine Virtual Sink")
            (renameNode "alsa_output.pci-0000_00_1f.3.analog-stereo" "System Sink")
          ];
        };
      };
    };
  };
}

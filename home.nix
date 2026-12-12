{
  config,
  inputs,
  pkgs,
  ...
}: let
  record-region = pkgs.writeShellApplication {
    name = "record-region";
    runtimeInputs = with pkgs; [wf-recorder slurp libnotify procps coreutils pulseaudio];
    text = ''
      # Toggle: stop if already recording
      if pgrep -x wf-recorder > /dev/null; then
        pkill -SIGINT -x wf-recorder
        notify-send "Recording stopped" "Saved to ~/Videos"
        exit 0
      fi

      mkdir -p "$HOME/Videos"
      file="$HOME/Videos/rec_$(date +%Y-%m-%d_%H-%M-%S).mp4"

      # Select region; exit quietly if cancelled with Escape
      region=$(slurp) || exit 0

      # Desktop audio = monitor of the current default output
      sink=$(pactl get-default-sink)

      notify-send "Recording started" "Press Shift+Print to stop"
      wf-recorder --audio="$sink.monitor" -g "$region" -f "$file"
    '';
  };

  recording-status = pkgs.writeShellApplication {
    name = "recording-status";
    runtimeInputs = [pkgs.procps];
    text = ''
      if pgrep -x wf-recorder > /dev/null; then
        echo '{"text": "  REC", "class": "recording", "tooltip": "Click to stop recording"}'
      else
        echo '{"text": ""}'
      fi
    '';
  };
in {
  imports = [
    inputs.zen-browser.homeModules.default
    inputs.omp.homeManagerModules.default
    inputs.utatte.homeManagerModules.default
    ./theme.nix
  ];

  home.username = "lymei";
  home.homeDirectory = "/home/lymei";

  # user-specific software only — anything the *session* needs to come up
  # (git, neovim, kitty, waybar, mako, wofi, hyprpaper, …) is declared in
  # environment.systemPackages in configuration.nix instead
  home.packages = with pkgs; [
    record-region
    recording-status

    fastfetch

    zed-editor
    inputs.deadlock-mod-manager.packages.${pkgs.stdenv.hostPlatform.system}.nightly
    spotify
    playerctl
    aseprite
    discord

    nil
    dotnetCorePackages.sdk_11_0
    nixd
    alejandra
    nodejs
    gcc
    python3
    uv
    rustup
    ripgrep
    fd
    lazygit
    unzip
    wget
    trash-cli
    fzf
  ];

  utatte = {
    enable = true;
    # dev mode: symlink the scripts from the checkout, edits take effect on
    # a waybar restart with no rebuild; dropping this line silently falls
    # back to the frozen github input revision
    # srcDir = "/home/lymei/projects/utatte";

    pollInterval = 0.2;
  };

  # programs.vesktop = {
  #   enable = true;

  #   vencord.settings = {
  #     autoUpdate = true;
  #     autoUpdateNotification = true;
  #     notifyAboutUpdates = true;

  #     plugins = {
  #       ClearURLs.enabled = true;
  #       FixYoutubeEmbeds.enabled = true;
  #     };
  #   };
  # };

  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
  };

  programs.omp = {
    enable = true;
    settings.startup.quiet = true;
  };

  programs.kitty = {
    enable = true;
    settings.background_opacity = "0.75";
  };

  programs.bash = {
    enable = true;
    shellAliases = {
      ff = "clear && fastfetch";
      nixs = "sudo nixos-rebuild switch --flake ~/nixos-dotfiles#nixos";
      nixt = "sudo nixos-rebuild test --flake ~/nixos-dotfiles#nixos";
      nixu = ''
        nix flake update --flake ~/nixos-dotfiles/ \
        && sudo nixos-rebuild switch --flake ~/nixos-dotfiles#nixos
      '';
      nixc = "nix-collect-garbage --delete-older-than 1d";
    };
    initExtra = ''
      export PATH="/home/lymei/.local/bin:$PATH"
      ff
    '';
  };

  home.sessionPath = [
    "$HOME/.local/bin/"
    "$HOME/.dotnet/tools"
    "$HOME/.config/godotenv/godot/bin"
  ];

  programs.git = {
    enable = true;
    settings = {
      core.editor = "nvim";
    };
  };

  gtk.enable = true;

  programs.wofi = {
    enable = true;

    settings = {
      width = 500;
      height = 350;
      location = "center";
      show = "drun";
      prompt = "Search...";
      filter_rate = 100;
      allow_markup = true;
      no_actions = true;
      halign = "fill";
      orientation = "vertical";
      content_halign = "fill";
      insensitive = true;
      allow_images = true;
      image_size = 20;
    };
  };

  programs.waybar = {
    enable = true;

    settings.main = {
      layer = "top";
      position = "top";
      height = 30;
      spacing = 0;

      modules-left = ["hyprland/workspaces"];
      modules-center = [
        "custom/utatte-author"
        "custom/utatte-lyrics"
        "custom/utatte-song"
      ];
      modules-right = [
        "custom/recording"
        "tray"
        "custom/separator"
        "pulseaudio"
        "memory"
        "custom/gpu"
        "custom/separator"
        "idle_inhibitor"
        "network"
        "clock"
      ];

      "hyprland/workspaces" = {
        all-outputs = false; # each bar shows only its own monitor's workspaces
        on-click = "activate";
      };

      "hyprland/window".max-length = 30;

      clock = {
        format = "{:%H:%M}";
        format-alt = "{:%A, %d %B %Y}";
        tooltip-format = "<tt>{calendar}</tt>";
      };

      pulseaudio = {
        format = "{icon} {volume}%";
        format-muted = "󰝟 muted";
        format-icons = {
          default = ["󰕿" "󰖀" "󰕾"];
        };
        on-click = "pavucontrol";
      };

      idle_inhibitor = {
        format = "{icon}";
        format-icons = {
          activated = "󰅶";
          deactivated = "󰾪";
        };
        tooltip-format-activated = "Caffeine on";
        tooltip-format-deactivated = "Caffeine off";
      };

      network = {
        format-wifi = "online (WIFI)";
        format-ethernet = "online";
        format-disconnected = "offline";
        tooltip-format = "{ifname}: {ipaddr}";
      };

      cpu = {
        format = "cpu {usage}%";
        min-length = 8;
      };

      memory = {
        format = "mem {percentage}%";
        min-length = 8;
      };

      "custom/recording" = {
        exec = "${recording-status}/bin/recording-status";
        return-type = "json";
        interval = 1;
        on-click = "${record-region}/bin/record-region";
      };

      "custom/gpu" = {
        exec = "nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits";
        format = "GPU {}%";
        interval = 2;
        min-length = 8;
      };

      "custom/separator" = {
        format = "│";
        tooltip = false;
      };
    };
  };

  home.file.".config/nvim".source =
    config.lib.file.mkOutOfStoreSymlink "/home/lymei/nixos-dotfiles/config/nvim";
  services.mako = {
    enable = true;
    settings = {
      max-visible = 5;
      layer = "overlay";
      anchor = "bottom-right";
      font = "JetBrainsMono Nerd Font 10";
      width = 320;
      border-size = 2;
      border-radius = 10;
      padding = 10;
      margin = 10;
    };
  };

  # whole-directory symlinks: every file lives in the repo's config/,
  # ~/.config only holds links
  home.file.".config/hypr".source =
    config.lib.file.mkOutOfStoreSymlink "/home/lymei/nixos-dotfiles/config/hypr";
  home.file.".config/fastfetch".source =
    config.lib.file.mkOutOfStoreSymlink "/home/lymei/nixos-dotfiles/config/fastfetch";

  wayland.windowManager.hyprland.settings.cursor.no_hardware_cursors = true;

  home.stateVersion = "26.05";
}

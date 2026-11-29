{
  config,
  inputs,
  pkgs,
  ...
}: {
  imports = [
    inputs.zen-browser.homeModules.default
    inputs.omp.homeManagerModules.default
    inputs.utatte.homeManagerModules.default
    ./theme.nix
  ];

  utatte = {
    enable = true;
    # dev mode: symlink the scripts from the checkout, edits take effect on
    # a waybar restart with no rebuild; dropping this line silently falls
    # back to the frozen github input revision
    # srcDir = "/home/lymei/projects/utatte";
  };

  home.username = "lymei";
  home.homeDirectory = "/home/lymei";

  home.packages = with pkgs; [
    neovim
    git
    fastfetch

    zed-editor
    discord
    steam
    deadlock-mod-manager
    spotify
    playerctl

    #nvim
    nil
    nixd
    alejandra
    nodejs
    gcc
    python3
    uv
    ripgrep
    fd
    lazygit
    unzip
    wget
    trash-cli
    fzf
  ];

  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
  };

  programs.omp = {
    enable = true;
    settings.startup.quiet = true;
  };

  programs.bash = {
    enable = true;
    shellAliases = {
      ff = "clear && fastfetch";
      nixs = "sudo nixos-rebuild switch --flake ~/nixos-dotfiles#nixos";
      nixt = "sudo nixos-rebuild test --flake ~/nixos-dotfiles#nixos";
      nixu = "sudo nixos-rebuild switch --flake ~/nixos-dotfiles#nixos --upgrade";
    };
    profileExtra = ''
      if [ -z "$WAYLAND_DISPLAY" ] && [ "$XDG_VTNR" = 1 ]; then
        exec start-hyprland
      fi
    '';
    initExtra = ''
      export PATH="/home/lymei/.local/bin:$PATH"
      ff
    '';
  };

  home.sessionPath = ["$HOME/.local/bin/"];

  programs.kitty = {
    enable = true;
    settings = {
      background_opacity = "0.5";
    };
  };

  programs.git = {
    enable = true;
    settings = {
      core.editor = "nvim";
    };
  };

  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
  };

  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
  };

  wayland.windowManager.hyprland.settings = {
    cursor = {
      no_hardware_cursors = true;
    };
  };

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
      gtk_dark = true;
    };

    style = ''
      * {
        font-family: "JetBrainsMono Nerd Font", sans-serif;
        font-size: 13px;
        border: none;
        border-radius: 0;
      }

      window {
        margin: 0px;
        background-color: rgba(20, 20, 25, 0.9);
        border: 1px solid rgba(255, 255, 255, 0.1);
      }

      #input {
        margin: 8px;
        padding: 6px 10px;
        color: #e0e0e0;
        background-color: rgba(255, 255, 255, 0.05);
      }

      #input:focus {
        outline: none;
        background-color: rgba(255, 255, 255, 0.08);
      }

      #inner-box {
        margin: 0px 8px 8px 8px;
        background-color: transparent;
      }

      #outer-box {
        margin: 0px;
        background-color: transparent;
      }

      #scroll {
        margin: 0px;
      }

      #text {
        margin: 0px 8px;
        color: #888888;
      }

      #entry {
        padding: 6px 10px;
        background-color: transparent;
      }

      #entry:selected {
        background-color: rgba(255, 255, 255, 0.1);
      }

      #entry:selected #text {
        color: #ffffff;
        font-weight: normal;
      }
    '';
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
        "tray"
        "custom/separator"
        "pulseaudio"
        "memory"
        "custom/gpu"
        "custom/separator"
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

    style = ''
      * {
        font-family: "JetBrainsMono Nerd Font", sans-serif;
        font-size: 12px;
        border: none;
        border-radius: 0;
      }

      window#waybar {
        background: rgba(45, 38, 31, 0.8);
        color: rgb(175, 142, 91);
        border-bottom: 1px solid rgba(175, 142, 91, 0.3);;
      }

      tooltip {
        background: rgba(45, 38, 31, 0.95);
        color: rgb(175, 142, 91);
        border: 1px solid rgba(175, 142, 91, 0.3);
        border-radius: 4px;
      }

      tooltip label {
        color: rgb(175, 142, 91);
      }

      #workspaces button {
        padding: 0 10px;
        color: #888;
        background: transparent;
      }

      #workspaces button.active {
        color: #fff;
        background: rgba(255, 255, 255, 0.1);
        box-shadow: inset 0 -3px rgba(175, 142, 91, 0.3);
      }

      #workspaces button.urgent {
        color: #ff5555;
      }

      #clock, #pulseaudio, #network, #cpu, #memory, #tray {
        padding: 0 10px;
      }
    '';
  };

  home.file.".config/nvim".source =
    config.lib.file.mkOutOfStoreSymlink "/home/lymei/nixos-dotfiles/config/nvim";
  home.file.".config/hypr".source =
    config.lib.file.mkOutOfStoreSymlink "/home/lymei/nixos-dotfiles/config/hypr";
  home.file.".config/fastfetch".source =
    config.lib.file.mkOutOfStoreSymlink "/home/lymei/nixos-dotfiles/config/fastfetch/";

  home.stateVersion = "26.05";
}

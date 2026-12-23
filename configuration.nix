{
  config,
  lib,
  inputs,
  pkgs,
  ...
}: {
  imports = [
    ./hardware-configuration.nix
  ];

  boot.initrd.kernelModules = [
    "nvidia"
    "nvidia_modeset"
    "nvidia_uvm"
    "nvidia_drm"
    "ntsync"
  ];
  boot.kernelParams = [
    "nvidia-drm.modeset=1"
    "nvidia-drm.fbdev=1"
  ];
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  powerManagement.cpuFreqGovernor = "performance";

  nix.settings.experimental-features = ["nix-command" "flakes"];
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = [
    config.hardware.nvidia.package
    pkgs.fontconfig
    pkgs.freetype
    pkgs.libGL
    pkgs.vulkan-loader
    pkgs.libX11
    pkgs.libXcursor
    pkgs.libXext
    pkgs.libXi
    pkgs.libXinerama
    pkgs.libXrandr
    pkgs.libXrender
    pkgs.libxkbcommon
    pkgs.wayland
    pkgs.alsa-lib
    pkgs.pulseaudio
    pkgs.udev
    pkgs.dbus
    pkgs.zlib
    pkgs.openssl
    pkgs.icu
  ];

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  services.pulseaudio.enable = false;

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.gvfs.enable = true;
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
    ];
  };
  services.tumbler.enable = true;

  virtualisation.docker = {
    enable = true;
  };

  time.timeZone = "America/Sao_Paulo";

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  services.xserver.videoDrivers = ["nvidia"];
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.latest;
  };
  programs.gamemode = {
    enable = true;
    settings.gpu = {
      apply_gpu_optimisations = "accept-responsibility";
      gpu_device = 1;
      nv_powermizer_mode = 1;
    };
  };

  services.greetd = {
    enable = true;
    settings.default_session.command = let
      greeterHyprConf = pkgs.writeText "greetd-hyprland.lua" ''
        hl.monitor({ output = "DP-1", disabled = true})
        hl.monitor({ output = "DP-2", mode = "preferred", position = "auto", scale = 1})

        hl.config({
          misc = {
            disable_hyprland_logo = true
          }
        })

        hl.on("hyprland.start", function()
          hl.exec_cmd("${pkgs.regreet}/bin/regreet; ${pkgs.hyprland}/bin/hyprctl dispatch exit")
        end)
      '';
    in
      lib.mkForce "${pkgs.hyprland}/bin/start-hyprland -- --config ${greeterHyprConf}";
  };
  services.displayManager.regreet = {
    enable = true;

    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
    cursorTheme = {
      name = "Bibata-Modern-Classic";
      package = pkgs.bibata-cursors;
    };
    font = {
      name = "JetBrainsMono Nerd Font";
      size = 13;
      package = pkgs.nerd-fonts.jetbrains-mono;
    };

    extraCss = ''
      window {
        background-color: #1d2021;
        color: #ebdbb2;
      }

      entry {
        background-color: #3c3836;
        color: #ebdbb2;
        border: 1px solid #504945;
        border-radius: 6px;
      }

      entry:focus {
        border-color: #fe8019;
      }

      button {
        background-color: #3c3836;
        color: #ebdbb2;
        border: 1px solid #504945;
        border-radius: 6px;
      }

      button:hover {
        background-color: #504945;
      }

      button.suggested-action {
        background-color: #fe8019;
        color: #1d2021;
      }
    '';

    settings = {
      background = {
        path = "${./config/hypr/WallpaperTwo.png}";
        fit = "Cover";
      };
      GTK.application_prefer_dark_theme = true;
    };
  };

  nixpkgs.config.allowUnfree = true;

  # session-critical workflow: everything the desktop itself needs to come
  # up and be usable (terminal, bar, launcher, notifications, wallpaper,
  # clipboard/screenshots, editor, vcs). user-only apps/tools live in the
  # home.packages list in home.nix.
  environment.systemPackages = with pkgs; [
    git
    neovim
    kitty
    waybar
    hyprpaper
    hypridle
    wofi
    mako
    mpv
    playerctl
    firefox
    pavucontrol
    pamixer
    grim
    slurp
    wl-clipboard
    tree-sitter
    btop
  ];

  xdg.mime = {
    enable = true;
    defaultApplications = {
      "inode/directory" = "thunar.desktop";

      # Video
      "video/mp4" = "mpv.desktop";
      "video/x-matroska" = "mpv.desktop";
      "video/webm" = "mpv.desktop";
      "video/avi" = "mpv.desktop";
      "video/x-msvideo" = "mpv.desktop";
      "video/quicktime" = "mpv.desktop";
      "video/x-flv" = "mpv.desktop";
      "video/mpeg" = "mpv.desktop";
      "video/ogg" = "mpv.desktop";

      # Audio
      "audio/mpeg" = "mpv.desktop";
      "audio/mp4" = "mpv.desktop";
      "audio/flac" = "mpv.desktop";
      "audio/ogg" = "mpv.desktop";
      "audio/x-vorbis+ogg" = "mpv.desktop";
      "audio/wav" = "mpv.desktop";
      "audio/x-wav" = "mpv.desktop";
      "audio/webm" = "mpv.desktop";

      # Images
      "image/jpeg" = "mpv.desktop";
      "image/png" = "mpv.desktop";
      "image/webp" = "mpv.desktop";
      "image/gif" = "mpv.desktop";
      "image/avif" = "mpv.desktop";
    };
  };

  environment.sessionVariables.DOTNET_ROOT = "${pkgs.dotnetCorePackages.sdk_11_0}/share/dotnet";
  environment.sessionVariables.GODOT = "$HOME/.config/godotenv/godot/bin/godot";

  environment.etc."mpv/mpv.conf".text = ''
    # Fast startup defaults
    profile=fast

    [image]
    profile-cond=p["current-tracks/video/image"] == true
    profile-restore=copy
    image-display-duration=inf
    audio=no
    osc=no
    video-sync=desync
  '';

  programs.steam = {
    enable = true;
    package = pkgs.steamWithMillennium;
  };

  programs.thunar = {
    enable = true;

    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
    ];
  };

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  programs.hyprlock.enable = true;
  programs.dconf.enable = true;

  nix.settings = {
    substituters = ["https://deadlock-mod-manager.cachix.org"];
    trusted-public-keys = [
      "deadlock-mod-manager.cachix.org-1:wUjtzL6yN2i9zTq1YrXHBr0mx3LP7tBGsosk3N+/A/M="
    ];
  };

  users.users.lymei = {
    isNormalUser = true;
    extraGroups = ["networkmanager" "wheel" "docker"];
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  # NixOS base version - DO NOT CHANGE
  system.stateVersion = "26.05";
}

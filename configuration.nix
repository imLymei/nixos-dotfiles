{
  config,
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
  ];
  boot.kernelParams = [
    "nvidia-drm.modeset=1"
    "nvidia-drm.fbdev=1"
  ];
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  nix.settings.experimental-features = ["nix-command" "flakes"];
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = [config.hardware.nvidia.package];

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
  services.tumbler.enable = true;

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

  services.getty.autologinUser = "lymei";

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
    wofi
    mako
    mpv
    firefox
    pavucontrol
    pamixer
    thunar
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

      "video/*" = "mvp.desktop";
      "audio/*" = "mvp.desktop";
      "image/*" = "mvp.desktop";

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

  environment.etc."mpv/mpv.conf".text = ''
    # Fast startup defaults
    profile=fast

    # Auto-profile triggered whenever opening a static image

    profile-cond=p["current-tracks/video/image"] == true
    image-display-duration=inf
    audio=no
    osc=no
    video-sync=desync
  '';

  programs.thunar = {
    plugins = with pkgs.xfce; [
      thunar-archive-plugin
      thunar-volman
    ];
  };

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  users.users.lymei = {
    isNormalUser = true;
    extraGroups = ["networkmanager" "wheel"];
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  # NixOS base version - DO NOT CHANGE
  system.stateVersion = "26.05";
}

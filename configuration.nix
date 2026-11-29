{
  config,
  pkgs,
  ...
}: {
  imports = [
    ./hardware-configuration.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  nix.settings.experimental-features = ["nix-command" "flakes"];
  programs.nix-ld.enable = true;

  networking.hostName = "nixos"; # Define your hostname.
  networking.networkmanager.enable = true;

  services.pulseaudio.enable = false;

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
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

  services.getty.autologinUser = "lymei";

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  users.users.lymei = {
    isNormalUser = true;
    extraGroups = ["networkmanager" "wheel"];
  };

  nixpkgs.config.allowUnfree = true;

  services.strata = {
    enable = true;
    family = "qwen";
    model = "IQ3_S";
    context = 131072;
    host = "127.0.0.1";
    port = 8080;
    sampling = {
      temperature = 1.0;
      top_p = 0.95;
      top_k = 20;
    };
  };

  systemd.services.stop-strata-on-boot = {
    description = "Stop Strata automatically on boot";

    after = ["strata.service"];
    wantedBy = ["multi-user.target"];

    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.systemd}/bin/systemctl stop strata.service";
    };
  };

  environment.systemPackages = with pkgs; [
    git
    neovim
    kitty
    waybar
    hyprpaper
    hyprlauncher
    firefox
    pavucontrol
    pamixer
    kdePackages.dolphin
    grim
    slurp
    wl-clipboard
    tree-sitter
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  # NixOS base version - DO NOT CHANGE
  system.stateVersion = "26.05";
}

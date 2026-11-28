{ config, inputs, pkgs, ... }:

{
  imports = [
    inputs.zen-browser.homeModules.default # (or .twilight / .beta depending on your flake)
  ];
  home.username = "lymei";
  home.homeDirectory = "/home/lymei";

  home.packages = with pkgs; [
    neovim
    git
    fastfetch

    #nvim
    nil
    nixpkgs-fmt
    nodejs
    gcc
  ];

  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
  };

  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
  };

  programs.bash = {
    enable = true;
    shellAliases = {
      ff = "clear && fastfetch";
      nixs = "sudo nixos-rebuild switch --flake ~/nixos-dotfiles#nixos";
      nixt = "sudo nixos-rebuild test --flake ~/nixos-dotfiles#nixos";
    };
    profileExtra = ''
      if [ -z "$WAYLAND_DISPLAY" ] && [ "$XDG_VTNR" = 1 ]; then
        exec start-hyprland
      fi
    '';
  };

  wayland.windowManager.hyprland.settings = {
    cursor = {
      no_hardware_cursors = true;
    };
  };

  home.file.".config/nvim".source =
    config.lib.file.mkOutOfStoreSymlink "/home/lymei/nixos-dotfiles/config/nvim";
  home.file.".config/hypr".source =
    config.lib.file.mkOutOfStoreSymlink "/home/lymei/nixos-dotfiles/config/hypr";

  home.stateVersion = "26.05";
}

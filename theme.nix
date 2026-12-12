{
  config,
  lib,
  pkgs,
  ...
}: let
  # ---------------------------------------------------------------------------
  # Gruvbox dark (hard) — the canonical gruvbox ladder, with orange (#fe8019)
  # as the primary accent instead of gruvbox's default yellow. Matches the
  # warm fresco wallpapers. This is the single source of truth for every
  # color on the desktop.
  # ---------------------------------------------------------------------------
  c = {
    # surfaces and text — gruvbox hard background ladder
    bg = "#1d2021"; # bg0 hard, near-black olive
    surface = "#282828"; # bg0 (medium) as raised panel
    surfaceAlt = "#3c3836"; # bg1
    border = "#504945"; # bg2
    fg = "#ebdbb2"; # fg, warm cream — text stays neutral, color is for accents
    fgBright = "#fbf1c7"; # fg0
    muted = "#a89984"; # fg4, secondary text

    # orange is the primary accent; accentDim is gruvbox's visual/selection
    # background, used for filled/selected areas
    accent = "#fe8019"; # orange, frames, active things
    accentDim = "#665c54"; # bg3 visual, selections, filled areas

    # semantic colors — gruvbox dark (neutral) / bright pairs
    red = "#cc241d";
    redBright = "#fb4934";
    green = "#98971a";
    greenBright = "#b8bb26";
    yellow = "#d79921";
    yellowBright = "#fabd2f";
    blue = "#458588";
    blueBright = "#83a598";
    purple = "#b16286";
    purpleBright = "#d3869b";
    cyan = "#689d6a"; # gruvbox aqua
    cyanBright = "#8ec07c";
  };

  # hex -> rgba()/truecolor helpers so nothing else hardcodes rgb triples
  hexDigit = {
    "0" = 0;
    "1" = 1;
    "2" = 2;
    "3" = 3;
    "4" = 4;
    "5" = 5;
    "6" = 6;
    "7" = 7;
    "8" = 8;
    "9" = 9;
    "a" = 10;
    "b" = 11;
    "c" = 12;
    "d" = 13;
    "e" = 14;
    "f" = 15;
  };
  hexInt = hex:
    builtins.foldl'
    (acc: i: acc * 16 + builtins.getAttr (builtins.substring i 1 hex) hexDigit)
    0
    [1 2 3 4 5 6];
  # nix has no % operator; keep the remainder arithmetic explicit
  rOf = hex: let n = hexInt hex; in n / 65536;
  gOf = hex: let n = hexInt hex; in n / 256 - (n / 65536) * 256;
  bOf = hex: let n = hexInt hex; in n - (n / 256) * 256;
  rgba = hex: alpha: "rgba(${
    toString (rOf hex)
  }, ${toString (gOf hex)}, ${toString (bOf hex)}, ${toString alpha})";
  palette =
    c
    // {
      # css alpha variants for the bar and the launcher
      barBg = rgba c.bg 0.8;
      barBgSolid = rgba c.bg 0.95;
      barBorder = rgba c.fg 0.3;
      wsHover = rgba c.fg 0.08;
      wsActive = rgba c.accent 0.12;
      wofiBg = rgba c.bg 0.95;
      wofiBorder = rgba c.accent 0.95;
      wofiInput = rgba c.fg 0.06;
      wofiInputFocus = rgba c.fg 0.1;
    };

  fontDecl = "font-family: \"JetBrainsMono Nerd Font\", sans-serif;";
  hl = hex: "rgb(${lib.removePrefix "#" hex})";

  hyprlockConf = pkgs.writeText "hyprlock.conf" ''
    general {
      hide_cursor = true
    }

    background {
      monitor =
      path = ${./config/hypr/WallpaperTwo.png}
      blur_passes = 2
      blur_size = 4
      brightness = 0.6
    }

    label {
      monitor =
      text = $TIME
      color = ${hl c.fg}
      font_size = 90
      font_family = JetBrainsMono Nerd Font
      position = 0, 140
      halign = center
      valign = center
    }

    input-field {
      monitor =
      size = 320, 50
      outline_thickness = 2
      dots_size = 0.25
      dots_spacing = 0.3
      rounding = 10
      outer_color = ${hl c.accent}
      inner_color = ${hl c.surface}
      font_color = ${hl c.fg}
      check_color = ${hl c.yellowBright}
      fail_color = ${hl c.redBright}
      fade_on_empty = false
      placeholder_text = Password
      position = 0, -40
      halign = center
      valign = center
    }
  '';

  lockScreen = pkgs.writeShellApplication {
    name = "lock-screen";
    runtimeInputs = [pkgs.hyprlock];
    text = ''
      exec hyprlock --config ${hyprlockConf}
    '';
  };

  gtkColors = ''
    @define-color accent_bg_color ${c.accent};
    @define-color accent_fg_color ${c.bg};
    @define-color accent_color ${c.accent};

    @define-color window_bg_color ${c.bg};
    @define-color window_fg_color ${c.fg};
    @define-color view_bg_color ${c.surface};
    @define-color view_fg_color ${c.fg};
    @define-color headerbar_bg_color ${c.surface};
    @define-color headerbar_fg_color ${c.fg};
    @define-color headerbar_border_color ${c.border};
    @define-color card_bg_color ${c.surface};
    @define-color card_fg_color ${c.fg};
    @define-color popover_bg_color ${c.surfaceAlt};
    @define-color popover_fg_color ${c.fg};
    @define-color dialog_bg_color ${c.bg};
    @define-color dialog_fg_color ${c.fg};
    @define-color sidebar_bg_color ${c.surface};
    @define-color sidebar_fg_color ${c.fg};
  '';

  gtkSelectionRules = ''
    selection,
    *:selected,
    row:selected,
    button:checked,
    button:active,
    switch:checked {
      background-color: ${c.accentDim};
      color: ${c.fg};
    }

    button:hover {
      background-color: ${c.surfaceAlt};
    }
  '';
in {
  # the palette is exported so home.nix and the generated configs read it
  # from here and nowhere else
  options.theme.colors = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    internal = true;
    description = "Global desktop palette.";
  };

  config = {
    theme.colors = palette;

    # ---------------------------------------------------------------------------
    # GTK
    # ---------------------------------------------------------------------------
    gtk = {
      theme = {
        name = "adw-gtk3-dark";
        package = pkgs.adw-gtk3;
      };
      iconTheme = {
        name = "Papirus-Dark";
        package = pkgs.papirus-icon-theme;
      };
      gtk3.extraCss = gtkColors;
      gtk4.extraCss = gtkColors + gtkSelectionRules;
    };

    dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

    # ---------------------------------------------------------------------------
    # kitty
    #
    # !!! BACKGROUND OPACITY IS IN home.nix !!!
    # ---------------------------------------------------------------------------
    programs.kitty.settings = {
      foreground = c.fg;
      background = c.bg;
      selection_foreground = c.fg;
      selection_background = c.accentDim;
      cursor = c.accent;
      cursor_text_color = c.bg;
      url_color = c.blue;
      active_border_color = c.accent;
      inactive_border_color = c.border;

      # ANSI colors, warm tones built around the palette
      color0 = c.bg;
      color8 = c.border;
      color1 = c.red;
      color9 = c.redBright;
      color2 = c.green;
      color10 = c.greenBright;
      color3 = c.yellow;
      color11 = c.yellowBright;
      color4 = c.blue;
      color12 = c.blueBright;
      color5 = c.purple;
      color13 = c.purpleBright;
      color6 = c.cyan;
      color14 = c.cyanBright;
      color7 = c.muted;
      color15 = c.fgBright;
    };

    # ---------------------------------------------------------------------------
    # waybar (layout/modules stay in home.nix, colors live here)
    # ---------------------------------------------------------------------------
    programs.waybar.style = ''
      * {
        ${fontDecl}
        font-size: 12px;
        border: none;
        border-radius: 0;
      }

      window#waybar {
        background: ${palette.barBg};
        color: ${c.fg};
        border-bottom: 1px solid ${palette.barBorder};
      }

      tooltip {
        background: ${palette.barBgSolid};
        color: ${c.fg};
        border: 1px solid ${palette.barBorder};
        border-radius: 4px;
      }

      tooltip label {
        color: ${c.fg};
      }

      #idle_inhibitor {
       padding: 0 10px;
      }

      #idle_inhibitor.activated {
       color: #f9e2af;
      }

      #workspaces button {
        padding: 0 10px;
        color: ${c.muted};
        background: transparent;
      }

      #workspaces button:hover {
        background: ${palette.wsHover};
      }

      #workspaces button.active {
        color: ${c.accent};
        background: ${palette.wsActive};
        box-shadow: inset 0 -3px ${c.accent};
      }

      #workspaces button.urgent {
        color: ${c.red};
      }

      #custom-recording {
        color: ${c.red};
      }

      #custom-separator {
        color: ${c.border};
      }

      #clock, #pulseaudio, #network, #cpu, #memory, #tray {
        padding: 0 10px;
      }
    '';

    # ---------------------------------------------------------------------------
    # wofi
    # ---------------------------------------------------------------------------
    programs.wofi.settings.gtk_dark = true;
    programs.wofi.style = ''
      * {
        ${fontDecl}
        font-size: 13px;
        border: none;
        border-radius: 0;
      }

      window {
        margin: 0px;
        background-color: ${palette.wofiBg};
        border: 2px solid ${palette.wofiBorder};
        border-radius: 16px;
      }

      #input {
        margin: 8px;
        padding: 6px 10px;
        color: ${c.fg};
        background-color: ${palette.wofiInput};
      }

      #input:focus {
        outline: none;
        background-color: ${palette.wofiInputFocus};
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
        color: ${c.muted};
      }

      #entry {
        padding: 6px 10px;
        background-color: transparent;
      }

      #entry:selected {
        background-color: ${c.accentDim};
      }

      #entry:selected #text {
        color: ${c.fgBright};
        font-weight: normal;
      }
    '';

    # ---------------------------------------------------------------------------
    # hyprloock command and configurations
    # ---------------------------------------------------------------------------
    home.packages = [lockScreen];

    # ---------------------------------------------------------------------------
    # mako (notification daemon) — colors; behavior lives in home.nix
    # ---------------------------------------------------------------------------
    services.mako.settings = {
      background-color = c.bg;
      text-color = c.fg;
      border-color = c.accent;
      progress-color = c.accent;
      "urgency=low".border-color = c.border;
      "urgency=critical" = {
        background-color = c.accentDim;
        border-color = c.red;
      };
    };

    # ---------------------------------------------------------------------------
    # cursor
    # ---------------------------------------------------------------------------
    home.pointerCursor = {
      enable = true;
      gtk.enable = true;
      x11.enable = true;
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 24;
    };
  };
}

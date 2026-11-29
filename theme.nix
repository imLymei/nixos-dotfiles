{pkgs, ...}: let
  colors = {
    bg = "#2D261F";
    surface = "#393027";
    surface-alt = "#46392D";
    fg = "#AF8E5B";
    muted = "#92764F";
    accent = "#5E4125";
    border = "#665039";
    selection = "#705B3D";
  };

  gtkCss = ''
    * {
      color: ${colors.fg};
    }

    window,
    dialog,
    popover,
    menu {
      background-color: ${colors.bg};
      color: ${colors.fg};
    }

    entry,
    textview,
    spinbutton,
    combobox,
    .view {
      background-color: ${colors.surface};
      color: ${colors.fg};
      border-color: ${colors.border};
      caret-color: ${colors.fg};
    }

    button {
      background-color: ${colors.surface};
      color: ${colors.fg};
      border-color: ${colors.border};
    }

    button:hover {
      background-color: ${colors.surface-alt};
    }

    button:checked,
    button:active {
      background-color: ${colors.accent};
      color: ${colors.fg};
    }

    selection {
      background-color: ${colors.selection};
      color: #FFFFFF;
    }

    scrollbar slider {
      background-color: ${colors.muted};
    }

    tooltip {
      background-color: ${colors.surface-alt};
      color: ${colors.fg};
      border: 1px solid ${colors.border};
    }
  '';
in {
  gtk = {
    enable = true;
    colorScheme = "dark";

    gtk3.extraCss = gtkCss;
    gtk4.extraCss = gtkCss;

    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = true;
    };
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };
}

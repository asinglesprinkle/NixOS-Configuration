{ ... }: {
  flake.homeModules.theme = { ... }: {
    dconf.settings."org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      # GTK apps on Wayland read the cursor from here, not XCURSOR_*.
      cursor-theme = "Nordzy-cursors";
      cursor-size = 24;
    };
  };
}

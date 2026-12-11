{config, ...}: {
  stylix.targets.gtk.enable = true;
  gtk.gtk2.configLocation = "${config.xdg.configHome}/gtk-2.0/gtkrc";
  # Stylix sets this only in its gnome target, which also installs a GNOME Shell
  # extension. Force dark theme for libadwaita apps without installing anything.
  dconf.settings."org/gnome/desktop/interface".color-scheme =
    if config.stylix.polarity == "dark"
    then "prefer-dark"
    else "default";
}

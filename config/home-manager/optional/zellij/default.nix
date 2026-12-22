{
  pkgs,
  config,
  ...
}: let
  # TODO: drop the patch once upstream stops its URL detection from replacing the OSC 8
  # links an application sets. It cuts long links that nvim wraps in a split
  zellij = pkgs.unstable.zellij.override {
    zellij-unwrapped = pkgs.unstable.zellij-unwrapped.overrideAttrs (old: {
      patches = (old.patches or []) ++ [./osc8-link-detection.patch];
    });
  };
  tab-switcher = pkgs.writeShellApplication {
    name = "zellij_tab_switcher";
    runtimeInputs = [zellij pkgs.fzf pkgs.jq];
    text = builtins.readFile ./tab-switcher.sh;
  };
in {
  # Same font as the other terminals, which config.kdl cannot read from stylix
  xdg.configFile."zellij/config.kdl".text =
    builtins.readFile ./config.kdl
    + ''

      terminal {
          font "${config.stylix.fonts.monospace.name}"
          font_size ${toString config.stylix.fonts.sizes.terminal}
          // The theme's text_unselected background is mantle. Ghostty draws base
          theme {
              background "#1e1e2e"
          }
      }
    '';
  xdg.configFile."zellij/themes/custom-catppuccin-mocha-peach.kdl".source = ./theme.kdl;
  # Disable stylix and use my own fixed theme for now
  stylix.targets.zellij.enable = false;
  programs.zellij = {
    enable = true;
    package = zellij;
  };

  home.packages = [
    tab-switcher
  ];
}

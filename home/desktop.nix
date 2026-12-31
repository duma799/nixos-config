{
  config,
  lib,
  pkgs,
  ...
}:
let
  dot = ./dotfiles;

  linkDir = name: {
    source = dot + "/${name}";
    recursive = true;
  };

  seeds = [
    "hypr/colors.lua"
    "hypr/hyprlock.conf"
    "waybar/colors.css"
    "waybar/notch-left.svg"
    "waybar/notch-right.svg"
    "kitty/theme.conf"
    "mako/config"
    "fuzzel/fuzzel.ini"
    "btop/btop.conf"
    "quickshell/menus/colors.json"
  ];
in
{
  xdg.configFile = {
    "hypr" = linkDir "hypr";
    "waybar" = linkDir "waybar";
    "quickshell" = linkDir "quickshell";
    "matugen" = linkDir "matugen";
    "kitty" = linkDir "kitty";
    "ghostty" = linkDir "ghostty";
    "foot" = linkDir "foot";
    "fuzzel/launcher.ini".source = dot + "/fuzzel/launcher.ini";

    "hypr/nix-env.lua".text = ''
      hl.env("QML_IMPORT_PATH", "${pkgs.qt6.qt5compat}/lib/qt-6/qml")
      hl.env("NIXOS_OZONE_WL", "1")
    '';

    "uwsm/env".text = ''
      export QT_WAYLAND_DISABLE_WINDOWDECORATION=1
      export NIXOS_OZONE_WL=1
      export QML_IMPORT_PATH="${pkgs.qt6.qt5compat}/lib/qt-6/qml''${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"
    '';
  };

  home = {
    activation.seedGeneratedConfigs = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      cfg=${config.xdg.configHome}
      for f in ${lib.concatStringsSep " " seeds}; do
        if [ ! -e "$cfg/$f" ]; then
          run mkdir -p "$(dirname "$cfg/$f")"
          run cp -rT --no-preserve=mode ${dot}/seed/$f "$cfg/$f"
        fi
      done
      if [ ! -f "$cfg/waybar/workspaces.jsonc" ] || [ -L "$cfg/waybar/workspaces.jsonc" ]; then
        run rm -f "$cfg/waybar/workspaces.jsonc"
        run sh -c 'echo "{}" > "$1"' _ "$cfg/waybar/workspaces.jsonc"
      fi
    '';

    file =
      lib.genAttrs
        (map (n: ".local/bin/${n}") [
          "wallpaper-apply"
          "wallpaper-picker"
          "thermal-cap"
          "lyra-4k"
          "lyra-fix-launcher"
        ])
        (path: {
          source = ./bin + "/${baseNameOf path}";
          executable = true;
        });

    pointerCursor = {
      enable = true;
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 24;
      gtk.enable = true;
      hyprcursor.enable = true;
    };

    packages = with pkgs; [
      waybar
      mako
      fuzzel
      hypridle
      hyprpicker
      hyprpolkitagent
      quickshell
      matugen
      swaybg
      xdg-terminal-exec

      grim
      slurp
      wl-clipboard
      wf-recorder
      libnotify

      brightnessctl
      playerctl
      pavucontrol

      kitty
      ghostty
      foot
      nautilus

      python3
      ffmpeg
      imagemagick
    ];
  };

  # Pin GNOME's icons: a Plasma session otherwise rewrites them to breeze-dark.
  # The font is chosen in the control center, see hypr/scripts/theme.
  gtk = {
    enable = true;
    iconTheme = {
      package = pkgs.adwaita-icon-theme;
      name = "Adwaita";
    };
  };

  dconf.settings."org/gnome/desktop/interface".icon-theme = "Adwaita";

  # The bar asks for admin passwords itself. This is for when it does not run:
  # systemctl --user start hyprpolkitagent
  systemd.user.services.hyprpolkitagent = {
    Unit = {
      Description = "Hyprland polkit agent";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.hyprpolkitagent}/libexec/hyprpolkitagent";
      Restart = "on-failure";
    };
  };
}

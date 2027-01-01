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
    "hypr/own/idle.conf"
    "kitty/theme.conf"
    "fuzzel/fuzzel.ini"
    "btop/btop.conf"
    "quickshell/bar/colors.json"
    "quickshell/bar/workspaces.json"
  ];
in
{
  xdg.configFile = {
    "hypr" = linkDir "hypr";
    "quickshell" = linkDir "quickshell";
    "matugen" = linkDir "matugen";
    "kitty" = linkDir "kitty";
    "ghostty" = linkDir "ghostty";
    "foot" = linkDir "foot";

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
    '';

    file = {
      # For the launcher
      ".local/share/emoji.json".source = pkgs.callPackage ../pkgs/emoji.nix { };
      # For the settings
      ".local/share/keyboard-layouts".source = "${pkgs.xkeyboard_config}/share/X11/xkb/rules/base.lst";
    }
    //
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
      fuzzel
      hypridle
      hyprpicker
      hyprpolkitagent
      hyprsunset
      quickshell
      matugen
      swaybg
      xdg-terminal-exec

      grim
      slurp
      satty
      (tesseract.override {
        enableLanguages = [
          "eng"
          "rus"
        ];
      })
      wl-clipboard
      cliphist
      libqalculate
      wf-recorder
      libnotify
      glib # gio, for the default apps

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

  # Started by hypr/modules/autostart.lua. It starts again after a crash, and
  # after a rebuild that changed it.
  systemd.user.services.bar = {
    Unit = {
      Description = "Quickshell bar";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      StartLimitIntervalSec = 60;
      StartLimitBurst = 6;
      X-Restart-Triggers = [ "${./dotfiles/quickshell/bar}" ];
    };
    Service = {
      ExecStart = "${pkgs.quickshell}/bin/qs -c bar";
      Restart = "on-failure";
      RestartSec = 1;
      Slice = "app-graphical.slice";
    };
  };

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

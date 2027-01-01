{
  config,
  lib,
  pkgs,
  user,
  ...
}:
let
  rebuild = pkgs.writeShellScriptBin "rebuild" ''
    set -euo pipefail
    action="''${1:-switch}"
    case "$action" in
      switch|boot|test|dry-activate) ;;
      *) echo "usage: rebuild [switch|boot|test|dry-activate]" >&2; exit 2 ;;
    esac
    if [ "$(id -u)" -ne 0 ]; then
      exec /run/wrappers/bin/sudo -n "$(readlink -f "$0")" "$action"
    fi
    exec ${config.system.build.nixos-rebuild}/bin/nixos-rebuild "$action" --flake /etc/nixos#aurora
  '';
in
{
  networking.hostName = user.hostName;
  time.timeZone = user.timeZone;
  i18n.defaultLocale = "en_US.UTF-8";

  nixpkgs.config.allowUnfree = true;

  users = {
    users.${user.name} = {
      isNormalUser = true;
      group = user.name;
      uid = 1000;
      description = user.name;
      extraGroups = [
        "wheel"
        "networkmanager"
        "video"
        "audio"
        "input"
        "docker"
      ];
      shell = pkgs.zsh;
    };
    groups.${user.name}.gid = 1000;
  };

  programs = {
    hyprland = {
      enable = true;
      withUWSM = true;
    };
    hyprlock = {
      enable = true;
      # Touch ID after the lid was closed, see the patch.
      package = pkgs.hyprlock.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ./pkgs/hyprlock-reader.patch ];
      });
    };
    zsh.enable = true;
    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        stdenv.cc.cc.lib
        icu
        openssl
        zlib
        krb5
        curl
        libuuid
        libGL
        fontconfig
        freetype
        glib
        nss
        nspr
        expat
        libxkbcommon
        wayland
      ];
    };
  };

  services = {
    xserver.xkb.layout = "us,ru";
    displayManager.defaultSession = "hyprland-uwsm";
    keyd = {
      enable = true;
      # keyd leaves out keys it does not know, such as Do Not Disturb (F6). It
      # comes through as F19, which Hyprland binds.
      package = pkgs.keyd.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace src/device.c --replace-fail \
            "case KEY_FN:  " "case 0x24f: ev.code = KEYD_F19; break; case KEY_FN:  "
        '';
      });
      keyboards.default = {
        ids = [ "*" ];
        settings = {
          main = {
            capslock = "overload(nav, esc)";
            # Tapping fn sends F18, which Hyprland binds to the next keyboard
            # layout. The empty layer keeps fn combinations from counting as a tap.
            fn = "overload(globe, f18)";
          };
          globe = { };
          nav = {
            h = "left";
            j = "down";
            k = "up";
            l = "right";
            u = "home";
            o = "end";
            y = "pageup";
            p = "pagedown";
          };
        };
      };
    };
    blueman.enable = true;
    gvfs.enable = true;
    # Browsers, gh and Electron apps keep their logins here. KDE Wallet does
    # not provide the service they look for.
    gnome.gnome-keyring.enable = true;
  };

  systemd = {
    services.aurora-kbd-light.environment.AURORA_KBD_LIGHT_IDLE_SECONDS = "31536000";
    user.services.hypridle = lib.mkIf config.services.hypridle.enable {
      unitConfig.ConditionEnvironment = "HYPRLAND_INSTANCE_SIGNATURE";
    };
  };

  aurora.kbdLight.settings = {
    minPercent = 1;
    maxPercent = 1;
    fullLux = 1000000;
    onLux = 10000000;
    offLux = 10000000;
  };

  virtualisation.docker.enable = true;

  security = {
    pam.services.login.enableGnomeKeyring = true;
    sudo.extraRules = [
      {
        users = [ user.name ];
        commands = [
          {
            command = "${rebuild}/bin/rebuild";
            options = [ "NOPASSWD" ];
          }
        ];
      }
    ];
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    jetbrains-mono
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    inter
    (callPackage ./pkgs/google-sans.nix { })
  ];
  # Interface text. Noto Sans has the scripts that Google Sans lacks.
  fonts.fontconfig.defaultFonts.sansSerif = lib.mkBefore [
    "Google Sans"
    "Noto Sans"
  ];

  # The look of the login screen, written by hypr/scripts/login-look. Without it
  # the login screen looks as it does by default.
  systemd.tmpfiles.rules = [
    "d /var/lib/login-screen 0755 ${user.name} ${user.name}"
    "d /var/lib/plasmalogin/.config 0700 plasmalogin plasmalogin"
    "L+ /var/lib/plasmalogin/.config/kdeglobals - - - - /var/lib/login-screen/colors"
  ];

  environment.etc = {
    # The login screen starts on this session. It has to be in this file: the
    # Plasma default in the package overrides plasma-login-manager.settings.
    "plasmalogin.conf".text = ''
      [Greeter]
      PreselectedSession=${config.services.displayManager.defaultSession}.desktop

      [Greeter][Wallpaper][org.kde.image][General]
      Image=file:///var/lib/login-screen/wallpaper.jpg
    '';

    # keyd replaces the laptop keyboard with a virtual one. Mark it as built in,
    # or the touchpad stays active while typing.
    "libinput/local-overrides.quirks".text = ''
      [keyd virtual keyboard]
      MatchUdevType=keyboard
      MatchName=keyd virtual keyboard
      AttrKeyboardIntegration=internal
    '';
  };

  environment.systemPackages = with pkgs; [
    rebuild
    git
    vim
    wget
    curl
    unzip
    file
    binutils
    pciutils
    usbutils
  ];

  nix = {
    settings = {
      trusted-users = [
        "root"
        user.name
      ];
      auto-optimise-store = true;
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };
}

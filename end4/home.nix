{
  config,
  fprintd,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  dots = inputs.end4-dots;
  mine = ../home/dotfiles;
  python = pkgs.callPackage ./python.nix { };
  shell = pkgs.callPackage ./shell { inherit dots fprintd; };

  # On NixOS the plain command does not find the settings it should change.
  gsettings = pkgs.writeShellScriptBin "gsettings" ''
    export XDG_DATA_DIRS="${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}:$XDG_DATA_DIRS"
    exec ${lib.getExe' pkgs.glib "gsettings"} "$@"
  '';

  # My config with end-4's hyprland/ folder added and ./hypr on top.
  hypr = pkgs.runCommand "end4-hypr" { } ''
    cp -r ${mine}/hypr $out
    chmod -R u+w $out
    cp -r ${dots}/dots/.config/hypr/hyprland $out/
    chmod -R u+w $out
    # Rewritten at runtime, so these are seeds.
    rm $out/hyprland/colors.lua $out/hyprland/shellOverrides/main.lua

    mv $out/scripts/power-menu $out/scripts/power-menu-fuzzel
    cp -rf ${./hypr}/. $out/

    # Remember the look apart from the one picked for the other desktop.
    chmod -R u+w $out
    substituteInPlace $out/scripts/preset \
      --replace-fail 'file="$dir/preset"' 'file="$dir/preset-end4"' \
      --replace-fail 'echo minimal' 'echo end4'
    substituteInPlace $out/modules/preset.lua \
      --replace-fail '"/preset"' '"/preset-end4"' \
      --replace-fail minimal end4
  '';

  matugen = pkgs.runCommand "end4-matugen" { } ''
    cp -r ${mine}/matugen $out
    chmod -R u+w $out
    cp -r ${dots}/dots/.config/matugen/templates/. $out/templates/
    chmod -R u+w $out
    cp ${./matugen.toml} $out/config.toml
  '';

  link = source: {
    source = lib.mkForce source;
    recursive = true;
  };

  # Copied once and then left to the shell.
  seeds = {
    "hypr/hyprland/colors.lua" = "${dots}/dots/.config/hypr/hyprland/colors.lua";
    "hypr/hyprland/shellOverrides/main.lua" =
      "${dots}/dots/.config/hypr/hyprland/shellOverrides/main.lua";
    "illogical-impulse/config.json" = ./config.json;
  };

  terminalColors = "${config.xdg.stateHome}/quickshell/user/generated/terminal";
in
{
  xdg.configFile = {
    "hypr" = link hypr;
    "matugen" = link matugen;
    "quickshell" = lib.mkForce { enable = false; };
    "quickshell/ii" = {
      source = shell;
      recursive = true;
    };
    "hypr/nix-env.lua".text = ''
      hl.env("ILLOGICAL_IMPULSE_VIRTUAL_ENV", "${python}")
      hl.env("YDOTOOL_SOCKET", "/run/ydotoold/socket")
    '';
    "kitty/theme.conf".source = config.lib.file.mkOutOfStoreSymlink "${terminalColors}/kitty-theme.conf";
  };

  # Other terminals get the colors as escape sequences.
  programs.zsh.initContent = ''
    if [[ -z $KITTY_WINDOW_ID && -z $TMUX && -t 1 && -r ${terminalColors}/sequences.txt ]]; then
      cat ${terminalColors}/sequences.txt
    fi
  '';

  home = {
    activation.seedEnd4 = lib.hm.dag.entryAfter [ "linkGeneration" ] (
      ''
        run mkdir -p ${config.xdg.configHome}/hypr/custom/scripts
      ''
      + lib.concatStrings (
        lib.mapAttrsToList (path: source: ''
          if [ ! -e "${config.xdg.configHome}/${path}" ]; then
            run mkdir -p "$(dirname "${config.xdg.configHome}/${path}")"
            run cp --no-preserve=mode ${source} "${config.xdg.configHome}/${path}"
          fi
        '') seeds
      )
    );

    pointerCursor = {
      package = lib.mkForce pkgs.bibata-cursors;
      name = lib.mkForce "Bibata-Modern-Classic";
    };

    packages = with pkgs; [
      (lib.hiPrio (callPackage ./quickshell.nix { }))

      # Theming
      adw-gtk3
      gsettings
      kde-material-you-colors
      mpvpaper

      # Called by the shell
      bc
      cava
      cliphist
      ddcutil
      fish
      hyprshot
      hyprsunset
      kdePackages.kdialog
      libqalculate
      libsecret
      psmisc
      songrec
      swappy
      tesseract
      translate-shell
      wtype
      xdg-user-dirs
    ];
  };
}

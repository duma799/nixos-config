{
  config,
  pkgs,
  inputs,
  ...
}:
let
  dotnet = pkgs.dotnetCorePackages.combinePackages [
    pkgs.dotnetCorePackages.sdk_11_0-bin
    pkgs.dotnetCorePackages.sdk_10_0-bin
  ];

  webapp = name: url: extra: {
    inherit name;
    exec = "chromium --app=${url} ${extra}";
    icon = pkgs.lib.toLower (builtins.replaceStrings [ " " ] [ "-" ] name); # from pkgs/app-icons.nix
    terminal = false;
    categories = [ "Network" ];
  };
in
{
  home.packages = with pkgs; [
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    chromium
    google-chrome

    vscode
    code-cursor
    zed-editor
    neovim
    gcc
    gnumake
    tree-sitter
    nodejs
    bun
    go
    uv
    rustup
    mise
    lazydocker
    shellcheck
    nixd
    nixfmt
    dotnet
    postman

    claude-code
    cursor-cli
    codex
    opencode
    antigravity-cli
    pi-coding-agent
    (callPackage ../pkgs/grok-cli.nix { })

    (callPackage ../pkgs/claude-desktop.nix { })
    (callPackage ../pkgs/app-icons.nix { })
    obsidian
    telegram-desktop
    vesktop
    localsend
    libreoffice
    psst
    mpv
    fex
    imv
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
    DOTNET_ROOT = "${dotnet}/share/dotnet";
  };

  xdg.desktopEntries = {
    qs-settings = {
      name = "Settings";
      comment = "Bar, theme, windows, sound, network and more";
      exec = "qs -c bar ipc call settings toggle";
      icon = "${./dotfiles/quickshell/bar/icons/settings.svg}";
      categories = [ "Settings" ];
      settings.Keywords = "preferences;options;control;";
    };
    WhatsApp =
      webapp "WhatsApp" "https://web.whatsapp.com"
        "--user-data-dir=${config.xdg.dataHome}/whatsapp-web --no-first-run --no-default-browser-check";
    ChatGPT = webapp "ChatGPT" "https://chatgpt.com" "";
    YouTube = webapp "YouTube" "https://youtube.com" "";
    X = webapp "X" "https://x.com" "";
    Netflix = webapp "Netflix" "https://www.netflix.com" "";
    "Google Maps" = webapp "Google Maps" "https://maps.google.com" "";
    "Google Photos" = webapp "Google Photos" "https://photos.google.com" "";
    "Google Messages" = webapp "Google Messages" "https://messages.google.com/web/conversations" "";
    "Google Contacts" = webapp "Google Contacts" "https://contacts.google.com" "";
    # Shadows the package's zen-beta.desktop to drop "(Beta)" from the name.
    zen-beta = {
      name = "Zen Browser";
      genericName = "Web Browser";
      exec = "zen-beta --name zen-beta %U";
      icon = "zen-browser";
      categories = [
        "Network"
        "WebBrowser"
      ];
      mimeType = [
        "text/html"
        "text/xml"
        "application/xhtml+xml"
        "application/vnd.mozilla.xul+xml"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
      ];
      startupNotify = true;
      settings.StartupWMClass = "zen-beta";
      actions = {
        new-window = {
          name = "New Window";
          exec = "zen-beta --new-window %U";
        };
        new-private-window = {
          name = "New Private Window";
          exec = "zen-beta --private-window %U";
        };
        profile-manager-window = {
          name = "Profile Manager";
          exec = "zen-beta --ProfileManager";
        };
      };
    };
    Spotify = {
      name = "Spotify";
      exec = "psst-gui %U";
      icon = "spotify";
      categories = [
        "Audio"
        "Music"
      ];
    };
  };

  systemd.user.services = {
    puls = {
      Unit.Description = "puls: history, events and alerts";
      Service = {
        ExecStart = "%h/.local/bin/puls daemon";
        Restart = "on-failure";
        RestartSec = 10;
        Nice = 10;
        NoNewPrivileges = true;
      };
      Install.WantedBy = [ "default.target" ];
    };
  };
}

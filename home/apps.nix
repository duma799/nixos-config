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
    icon = "chromium";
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

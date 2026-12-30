{ ... }:
{
  imports = [
    ./shell.nix
    ./desktop.nix
    ./apps.nix
  ];

  home = {
    username = "duma";
    homeDirectory = "/home/duma";
    stateVersion = "26.05";
    sessionPath = [
      "$HOME/.local/bin"
      "$HOME/go/bin"
      "$HOME/.cargo/bin"
    ];
  };

  xdg = {
    enable = true;
    userDirs = {
      enable = true;
      createDirectories = true;
    };
  };

  programs.home-manager.enable = true;
}

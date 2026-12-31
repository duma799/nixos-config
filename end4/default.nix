# end-4's desktop (illogical-impulse) with the shortcuts, displays and input
# settings from home/dotfiles/hypr. Remove ./end4 from flake.nix to go back to
# the bar in home/dotfiles/quickshell.
{ config, pkgs, ... }:
{
  home-manager = {
    extraSpecialArgs.fprintd = config.services.fprintd.package;
    users.duma.imports = [ ./home.nix ];
  };

  fonts.packages = [
    (pkgs.callPackage ./fonts.nix { })
    pkgs.material-symbols
    pkgs.readexpro
    pkgs.rubik
    pkgs.twemoji-color-font
  ];

  # Types for the on-screen keyboard.
  programs.ydotool.enable = true;
  # Brightness of external monitors.
  hardware.i2c.enable = true;
  users.users.duma.extraGroups = [
    "ydotool"
    "i2c"
  ];
}

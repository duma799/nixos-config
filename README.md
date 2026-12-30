# nixos-config

NixOS configuration for my MacBook Air (M4). It runs
[Aurora NixOS](https://github.com/aurora-silicon/nixos-aurora) with Hyprland and
Home Manager, and the whole desktop takes its colors from the wallpaper.

| | |
|---|---|
| Compositor | Hyprland (Lua config), started through uwsm |
| Bar and menus | Waybar, Quickshell |
| Launcher, notifications | fuzzel, mako |
| Lock and idle | hyprlock, hypridle |
| Terminals | kitty, Ghostty, foot |
| Shell | zsh, starship, tmux |
| Theming | matugen |
| Editor | [Neovim](https://github.com/duma799/neovim-config) (separate repo) |

## Layout

```
flake.nix          inputs and the system definition
machine.nix        disk UUIDs, state version
owner.nix          user, session, services, fonts, Nix settings
pkgs/              packages missing from nixpkgs
home/
  shell.nix        zsh, git, command-line tools
  desktop.nix      Hyprland and everything around it
  apps.nix         browsers, editors, dev tools, web apps
  bin/             scripts installed to ~/.local/bin
  dotfiles/        configs linked into ~/.config
  dotfiles/seed/   first version of the files matugen rewrites
```

## Hyprland

Everything you would normally change is in `home/dotfiles/hypr/settings/`:

| File | What is in it |
|---|---|
| `monitors.lua` | outputs, resolution, position, scale, workspaces per monitor |
| `hardware.lua` | keyboard layouts, mouse, touchpad, per-device overrides, lid switch |
| `keybinds.lua` | all shortcuts, grouped by purpose |

`hyprland.lua` loads those together with `modules/` (displays, input,
appearance, animations, window rules, autostart). `lib/` has the shared helpers,
and `presets/` the looks you can switch between with Super+Shift+P.

With an external monitor connected, it gets workspaces 1-5 and the laptop screen
gets 6-10. On its own, the laptop screen has 1-5.

Some shortcuts to start with:

| Keys | Action |
|---|---|
| Super+Space | launcher |
| Alt+Q | terminal |
| Alt+C | close window |
| Alt+H/J/K/L or arrows | move focus |
| Alt+Shift+H/J/K/L or arrows | move window |
| Super+1...0 | go to workspace |
| Super+Shift+1...0 | move window to workspace |
| Super+Shift+W | pick a wallpaper |
| Super+Return | power menu |
| Caps Lock (hold) | H/J/K/L become arrows, tap for Escape |
| fn (tap) | next keyboard layout |

## Using it on another machine

This is built for one laptop, so expect to edit a few things first:

1. `machine.nix`: replace the disk UUIDs with your own (`lsblk -f`).
2. `owner.nix`: user name, host name, time zone.
3. `flake.nix` and `home/default.nix`: user name and home directory.
4. `home/shell.nix`: git name and email.
5. `home/dotfiles/hypr/settings/`: monitors and devices
   (`hyprctl monitors`, `hyprctl devices`).
6. `home/dotfiles/matugen/config.toml`: the Obsidian and VS Code outputs point
   at my own vault and theme extension. Remove them if you don't need them.

Move any existing `/etc/nixos` out of the way, then link the repo and build it:

```bash
sudo ln -s ~/nixos /etc/nixos
sudo nixos-rebuild switch --flake /etc/nixos#aurora
```

To use only the Hyprland part on another distribution, copy
`home/dotfiles/hypr` to `~/.config/hypr` and install the programs listed in
`home/desktop.nix`.

## Daily use

```bash
rebuild                # apply changes
rebuild test           # apply until the next reboot
sudo aurora-update     # update Aurora and nixpkgs, then switch
nix flake update home-manager zen-browser
```

`rebuild` is a small wrapper around `nixos-rebuild` that runs without a password.
Flakes only see files tracked by git, so `git add` new ones first. To go back,
run `sudo nixos-rebuild switch --rollback` or pick an older generation in the
boot menu.

## Touch ID

Aurora supports the fingerprint reader. Enrol a finger once:

```bash
fprintd-enroll -f right-index-finger
```

It then works for the lock screen, `sudo` and admin prompts. The first login
after a restart still needs the password.

## Not managed here

- [hyprquickpaper](https://github.com/ujjalsigdel/hyprquickpaper), the wallpaper
  picker, is cloned to `~/.local/opt/hyprquickpaper`.
- Lyra (Apple Music) and the x86 system it runs on under FEX are installed by
  hand. `home/bin/lyra-4k` starts it.
- `puls`, the program behind the user service in `apps.nix`, lives in
  `~/.local/bin`.

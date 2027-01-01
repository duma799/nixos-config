# nixos-config

NixOS configuration for my MacBook Air (M4). It runs
[Aurora NixOS](https://github.com/aurora-silicon/nixos-aurora) with Hyprland and
Home Manager, and the whole desktop takes its colors from the wallpaper.

![The desktop with the control center](.github/screenshots/desktop.webp)

| Launcher | Settings | Claude, ChatGPT and Grok |
|---|---|---|
| ![Launcher](.github/screenshots/launcher.webp) | ![Settings](.github/screenshots/settings.webp) | ![AI sidebar](.github/screenshots/assistant.webp) |

| | |
|---|---|
| Compositor | Hyprland (Lua config), started through uwsm |
| Bar and menus | Quickshell |
| Launcher, notifications, power menu, window overview, password prompt | Quickshell |
| Picker for the look | fuzzel |
| Lock and idle | hyprlock, hypridle |
| Terminals | kitty, Ghostty, foot |
| Shell | zsh, starship, tmux |
| Theming | matugen |
| Editor | [Neovim](https://github.com/duma799/neovim-config) (separate repo) |

## Layout

```
flake.nix          inputs and the system definition
machine.nix        disk UUIDs, state version
user.nix           user name, host name, time zone, git
owner.nix          session, services, fonts, Nix settings
pkgs/              packages missing from nixpkgs
home/
  shell.nix        zsh, git, command-line tools
  desktop.nix      Hyprland and everything around it
  apps.nix         browsers, editors, dev tools, web apps
  bin/             scripts installed to ~/.local/bin
  dotfiles/        configs linked into ~/.config
  dotfiles/seed/   first version of the files matugen rewrites
```

## Bar

The bar is `home/dotfiles/quickshell/bar`. The left end starts with the
NixOS logo, which opens the control center (also Super+I): session, switches,
brightness, volume, media and tools. After it come the workspaces, with the logo of
each app that is open on them. How large they are and how far apart is in
`config/Metrics.qml`.

Next to the logo are the pinned apps (`pins/`). Drag an app there from the launcher, or
right click it to pin it or take it off again. Resting on one shows its windows
(`panels/WindowsPanel.qml`), and dragging moves it. On the bar, a click opens the app or goes to its
window, and to the next one with each further click. A middle click opens another window
and a right click the menu, which also moves it. A mark shows that the app is open. They are
kept in `~/.local/state/pins.json`; `qs -c bar ipc call pins toggle firefox` does it from
a script. With the full bar at the bottom, the workspaces are in the middle and the clock is
in the corner.

The lower card of the control center changes how everything looks, in sections that
unfold with a click:

- **Bar**: its shape (split, full, floating, center or bubbles), the edge of the screen
  it is on, how solid it is, and which items it has, such as the sound, the weather
  or the processor (`items/`, `extras/`). The Bar page of the settings puts them in order.
- **Theme**: dark, light or auto (light from sunrise to sunset, see
  `services/Daylight.qml`), the style of the colors, a fixed accent color instead of the
  one from the wallpaper (or, in mono, how black or white it is), and the font. A font
  file of your own is copied to `~/.local/share/fonts`.
- **Borders**: width, corners, space and color. Each look of the windows keeps its own,
  in `~/.config/hypr/borders`.
- **Windows**: their look.

The other choices are kept in `~/.local/state/appearance.json`. The same from a
script or shortcut (`bar`, `nextBar`, `edge` and `opacity` act on the display in use):

```bash
qs -c bar ipc call appearance bar bubbles      # or nextBar
qs -c bar ipc call appearance edge left        # or top, bottom, right
qs -c bar ipc call appearance displays each    # or same
qs -c bar ipc call appearance mode auto        # or dark, light, and toggleMode
qs -c bar ipc call appearance colors soft      # or vivid, mono
qs -c bar ipc call appearance shade 20         # for mono, 0 is black and 100 white
qs -c bar ipc call appearance accent "#8e5cf5" # or wallpaper
qs -c bar ipc call appearance opacity 80
qs -c bar ipc call appearance item Weather     # adds it, or takes it away
qs -c bar ipc call appearance font Inter
```

With two or more displays the card also asks whether they are the same or each its
own. On its own means the shape and edge of the bar, how solid it is and the wallpaper, set from
the control center and the picker on that display. Colors and windows are the same
everywhere, with the colors taken from the wallpaper that was chosen last. Displays are
told apart by model and serial number, not by the port. `config/DisplayLook.qml` has what
one display shows, `~/.config/hypr/wallpaper-on` its wallpaper.

Everything is also in one window, the settings: Super+Shift+I, the gear in the control
center, or Settings in the launcher (`settings/`, one file for each page). It has more
than the control center: the clock and date format, Celsius or Fahrenheit, how long
pop-ups stay, how warm the night light is, the pinned apps and what this computer is.
Keyboard, touchpad, layouts, shortcuts, displays, default apps and when the screen locks are
there as well. `qs -c bar ipc call settings page Sound` opens a page.

What is chosen there for Hyprland is in `~/.config/hypr/own` (`input`, `displays`,
`shortcuts`, `idle.conf`) and goes before what the files in this repository say. Delete a
file there to be back at those. A change of a display is undone after 15 seconds unless it
is confirmed.

The launcher (Super+Space) finds more than apps: open windows, pages of the settings and
files, and it works out sums and units (`15% of 80`, `5 km to miles`). `:` in front
searches emoji. Super+Shift+V has what was copied, texts and pictures, and Enter
pastes one. A pinned one stays. What a password manager marks as secret is not kept.

A screenshot shows up in the corner for a moment (`osd/Screenshot.qml`), to draw on it with
satty, copy the text in it, save it, or delete it.

Alt+Space opens a sidebar to ask Claude, ChatGPT or Grok (`assistant/`). It goes through
their command line tools (`claude`, `codex`, `grok`), so it uses the subscription those are
signed in to and needs no API key. They can search the web but not run commands or
see files, see `hypr/scripts/assistant`.

Super+/ shows all shortcuts. The list comes from the texts in `keybinds.lua`.

The bar runs as `bar.service`, which starts it again after a crash.

Super+Shift+W, or Wallpaper in the control center, opens the wallpaper picker. It
shows the pictures in the folders of `~/Pictures/Wallpapers` and in `~/Pictures/Wallpaper
Engine Stills`: type to search, click to try one, Enter to choose and close. The
thumbnails are kept in `~/.cache/wallpaper-thumbs`. `qs -c bar ipc call wallpapers
shuffle` shows a random one.

The volume, microphone and brightness keys show a small pill at the bottom
(`osd/Osd.qml`), and so does switching Do Not Disturb.

Super+Alt+W, F3 or four fingers down show the workspaces of each display with their
windows (`overview/`). Click a window or workspace to go there, drag a window to
another workspace, or close it with a middle click. The arrows with Enter, the number
keys and Escape work too.

The power menu and the password prompt for admin rights are in `dialogs/`. Log Out,
Restart and Shut Down have to be chosen twice. The prompt takes a finger on Touch ID or
the password. Should the bar not run, `systemctl --user start hyprpolkitagent` brings
another prompt.

Pointing at the date opens the calendar with the weather for the next days. It is for
the city of the time zone until you click its name and type another one. The weather
comes from [Open-Meteo](https://open-meteo.com), which is told the name you type and
where the city is. Sunrise and sunset for the theme are worked out for the same city.

The lock screen is hyprlock, made from `matugen/templates/hyprlock.conf` so that it has
the colors of the theme. It shows the time, the keyboard layout (click for the next
one), what is playing with its controls, how many notifications there are, the battery
and a button for sleep. A picture in `~/.face` appears there and in the control center.
`hypr/scripts/lock-info` looks these things up. The login screen is Plasma's, with the
wallpaper, colors and font of the theme: `hypr/scripts/login-look` puts them into
`/var/lib/login-screen`, where it can read them.

The bar is laid out once, as if it hung from the top edge. `config/EdgeTransform.qml`
turns it to the other edges and `items/Upright.qml` turns icons and texts back, so
sizes in the parts of the bar are along it and away from it, not across the screen.
While the bar is not at the top, the row beside the camera of the laptop stays free.

On the right end, pointing at an item opens its panel, a card that grows out of
the item, and clicking pins it open. Clicking the time opens the notification
center. Apps running in the background have an icon there too, with their menu on
a right click.

| Folder | What is in it |
|---|---|
| `config/` | `Motion.qml` durations and curves, `Metrics.qml` sizes, `Theme.qml` colors and fonts, `Appearance.qml` what was chosen |
| `BarWindow.qml` | where the parts of the bar are in each shape, `BarBackground.qml` what is behind them |
| `workspaces/` | the workspaces |
| `items/` | the clock, tray and status icons |
| `extras/` | more items, and `Extra.qml`, which loads any of them |
| `panels/` | what opens, and `Panel.qml`, the card that holds it |
| `control/` | the control center |
| `settings/` | the settings window |
| `notifications/` | the pop-ups and the notification center |
| `pins/` | the pinned apps |
| `launcher/` | the launcher, the clipboard history and the wallpaper picker |
| `overview/` | all workspaces with their windows |
| `dialogs/` | the power menu, the password prompt and the list of shortcuts |
| `assistant/` | the sidebar for Claude, ChatGPT and Grok |
| `osd/` | the pill for the volume and brightness keys, the last screenshot |
| `services/` | what the parts share: sound, notifications, workspaces, weather and more |
| `controls/` | buttons, sliders and list rows used in all of them |

Try changes without rebuilding with
`qs -p ~/nixos/home/dotfiles/quickshell/bar`; it reloads when a file is saved.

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
| Super+I or Super+Alt+C | control center |
| Super+Shift+I | settings |
| Super+/ | all shortcuts |
| Super+Shift+V | what was copied |
| Alt+Space | ask Claude, ChatGPT or Grok |
| Super+Alt+W, F3 or four fingers down | all windows |
| Alt+Q | terminal |
| Alt+C | close window |
| Alt+H/J/K/L or arrows | move focus |
| Alt+Shift+H/J/K/L or arrows | move window |
| Super+1...0 | go to workspace |
| Super+Shift+1...0 | move window to workspace |
| Super+Alt+Z | lift the window out as a small one in the middle, or put it back |
| Super+Shift+W | pick a wallpaper |
| Super+Return | power menu |
| Caps Lock (hold) | H/J/K/L become arrows, tap for Escape |
| fn (tap) | next keyboard layout |

## Using it on another machine

This is built for one laptop, so expect to edit a few things first:

1. `machine.nix`: replace the disk UUIDs with your own (`lsblk -f`).
2. `user.nix`: user name, host name, time zone, git name and email.
3. `home/dotfiles/starship.toml`: the name in the prompt.
4. `home/dotfiles/hypr/settings/`: monitors and devices
   (`hyprctl monitors`, `hyprctl devices`).
5. `home/dotfiles/matugen/config.toml`: the Obsidian and VS Code outputs point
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
  picker for when the bar is not running, is cloned to `~/.local/opt/hyprquickpaper`.
- Lyra (Apple Music) and the x86 system it runs on under FEX are installed by
  hand. `home/bin/lyra-4k` starts it.
- `puls`, the program behind the user service in `apps.nix`, lives in
  `~/.local/bin`.

## License

[MIT](LICENSE)

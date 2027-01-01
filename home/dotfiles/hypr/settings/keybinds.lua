-- Keys given as code:N are positions, so they work in every keyboard layout:
-- code:10 to code:19 are 1 to 0, code:20 is minus, code:21 is equal,
-- code:49 is the key above Tab, code:59 is comma.
-- With bind_directions, H/J/K/L work as well as the arrow keys.

local helpers = require("lib.helpers")
local app_keys = require("lib.app-keys")
local close_application = require("lib.close-application")
local displays = require("modules.displays")
local hardware = require("settings.hardware")

local bind = helpers.bind
local section = helpers.section
local bind_directions = helpers.bind_directions
local app = helpers.app
local tui = helpers.tui
local scripts = helpers.scripts

local LOCKED = { locked = true }
local LOCKED_REPEAT = { locked = true, repeating = true }

section("Apps")

bind("ALT + Q", app("kitty"), "Terminal")
bind("SUPER + ALT + RETURN", app("kitty -e tmux new -A -s main"), "Terminal with tmux")
bind("SUPER + SHIFT + N", app("kitty nvim"), "Neovim")
bind("SUPER + ALT + B", app("zen-beta"), "Browser")
bind("SUPER + SHIFT + ALT + B", app("zen-beta --private-window"), "Private browser window")
bind("SUPER + SHIFT + O", app("obsidian"), "Obsidian")
bind("SUPER + SHIFT + A", "gtk-launch ChatGPT.desktop", "ChatGPT")
bind("SUPER + SHIFT + ALT + G", "gtk-launch WhatsApp.desktop", "WhatsApp")
bind("SUPER + ALT + SHIFT + S", "gtk-launch Spotify.desktop", "Spotify")
bind("CTRL + SHIFT + ESCAPE", tui("btop"), "System monitor")
bind("SUPER + ALT + SHIFT + T", tui("btop"), "System monitor")

bind("SUPER + CTRL + SHIFT + F", app("nautilus"), "Files")
-- Nautilus in the directory of the focused terminal.
bind("SUPER + ALT + SHIFT + F", function()
  local window = hl.get_active_window()
  local dir = helpers.home
  if window and window.pid then
    local shell = "$(pgrep -P " .. window.pid .. " | tail -1)"
    local handle = io.popen("readlink /proc/" .. shell .. "/cwd 2>/dev/null")
    if handle then
      dir = handle:read("*l") or dir
      handle:close()
    end
  end
  hl.exec_cmd(app("nautilus " .. helpers.shell_quote(dir)))
end, "Files, in the folder of the terminal")

section("Launcher and menus")

bind("SUPER + SPACE", scripts .. "app-launcher", "Launcher")
bind("SUPER + ALT + R", scripts .. "app-launcher", "Launcher")
bind("SUPER + SHIFT + code:201", scripts .. "app-launcher")
bind("SUPER + I", "qs -c bar ipc call control toggle", "Control center")
bind("SUPER + ALT + C", "qs -c bar ipc call control toggle", "Control center")
bind("ALT + SPACE", "qs -c bar ipc call assistant toggle", "Ask Claude, ChatGPT or Grok")
bind("SUPER + SHIFT + V", "qs -c bar ipc call clipboard toggle", "Clipboard history")
bind("SUPER + code:61", "qs -c bar ipc call shortcuts toggle", "These shortcuts")   -- slash
bind("SUPER + SHIFT + I", "qs -c bar ipc call settings toggle", "Settings")
bind("SUPER + ALT + W", "qs -c bar ipc call overview toggle", "All windows")
bind("XF86LaunchA", "qs -c bar ipc call overview toggle", "All windows")   -- F3 on a Mac keyboard
bind("SUPER + RETURN", scripts .. "power-menu", "Power menu")
bind("SUPER + ESCAPE", scripts .. "power-menu", "Power menu")
bind("XF86PowerOff", scripts .. "power-menu", LOCKED)
bind("SUPER + SHIFT + P", scripts .. "preset", "Pick the look of the windows")
bind("SUPER + SHIFT + W", scripts .. "pick-wallpaper", "Wallpapers")

section("Session")

bind("SUPER + L", "loginctl lock-session", "Lock")
bind("SUPER + M", hl.dsp.exit(), "Log out at once")
bind("SUPER + ALT + P", "systemctl poweroff", "Shut down at once")
bind("SUPER + CTRL + I", scripts .. "toggle-idle", "Keep awake")
-- Docked, closing the lid leaves the session open on the external monitor.
bind("switch:on:" .. hardware.lid_switch, function()
  if not displays.external_monitor() then
    hl.exec_cmd(scripts .. "lock --grace 0 --immediate-render")
  end
end, LOCKED)

section("Windows")

bind("ALT + C", close_application, "Close")
bind("CTRL + ALT + DELETE", function()
  for _, window in ipairs(hl.get_windows()) do
    hl.dispatch(hl.dsp.window.close({ window = "address:" .. window.address }))
  end
end, "Close all windows")

bind("SUPER + ALT + X", hl.dsp.window.fullscreen({ mode = "fullscreen" }), "Fullscreen")
bind("SUPER + CTRL + F", hl.dsp.window.fullscreen({ mode = "maximized" }), "Maximize")
bind("SUPER + ALT + F", hl.dsp.window.fullscreen({ mode = "maximized" }), "Maximize")
bind("SUPER + ALT + O", hl.dsp.layout("togglesplit"), "Turn the split")
bind("SUPER + ALT + Z", require("lib.toggle-float"), "Float, small and in the middle")

bind("ALT + TAB", hl.dsp.window.cycle_next(), "Next window")
bind("SUPER + TAB", hl.dsp.window.cycle_next({ next = false }), "Previous window")
bind_directions("ALT", function(d) return hl.dsp.focus({ direction = d.dir }) end, "Move the focus")
bind_directions("ALT + SHIFT", function(d) return hl.dsp.window.move({ direction = d.dir }) end, "Move the window")
bind_directions("ALT + CTRL", function(d) return hl.dsp.window.resize({ x = d.x, y = d.y, relative = true }) end, "Resize the window")

helpers.list("SUPER + drag", "Move a window")
helpers.list("SUPER + right drag", "Resize a window")
bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

local function resize(x, y)
  return hl.dsp.window.resize({ x = x, y = y, relative = true })
end
bind("SUPER + ALT + code:20", resize(-25, 0))
bind("SUPER + ALT + code:21", resize(25, 0))
bind("SUPER + CTRL + code:20", resize(-300, 0))
bind("SUPER + CTRL + code:21", resize(300, 0))
bind("SUPER + SHIFT + ALT + code:20", resize(0, -25))
bind("SUPER + SHIFT + ALT + code:21", resize(0, 25))
bind("SUPER + CTRL + SHIFT + code:20", resize(0, -300))
bind("SUPER + CTRL + SHIFT + code:21", resize(0, 300))

section("Groups")

bind("SUPER + SHIFT + CTRL + G", hl.dsp.group.toggle(), "Group windows")
bind("SUPER + ALT + G", hl.dsp.window.move({ out_of_group = true }), "Take out of the group")
bind("SUPER + ALT + LEFT", hl.dsp.window.move({ into_group = "l" }))
bind("SUPER + ALT + RIGHT", hl.dsp.window.move({ into_group = "r" }))
bind("SUPER + ALT + UP", hl.dsp.window.move({ into_group = "u" }))
bind("SUPER + ALT + DOWN", hl.dsp.window.move({ into_group = "d" }))
bind("SUPER + ALT + TAB", hl.dsp.group.next(), "Next in the group")
bind("SUPER + ALT + SHIFT + TAB", hl.dsp.group.prev(), "Previous in the group")
bind("SUPER + ALT + mouse_down", hl.dsp.group.next())
bind("SUPER + ALT + mouse_up", hl.dsp.group.prev())
for index = 1, 5 do
  bind("SUPER + ALT + code:" .. (index + 9), hl.dsp.group.active({ index = index }))
end

section("Workspaces and displays")

helpers.list("SUPER + 1…0", "Go to a workspace")
helpers.list("SUPER + SHIFT + 1…0", "Take the window there")
helpers.list("SUPER + CTRL + 1…0", "Send the window there")
for id = 1, 10 do
  local key = "code:" .. (id + 9)
  local workspace = tostring(id)
  bind("SUPER + " .. key, hl.dsp.focus({ workspace = workspace }))
  bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace, follow = true }))
  bind("SUPER + CTRL + " .. key, hl.dsp.window.move({ workspace = workspace, follow = false }))
  bind("SUPER + SHIFT + ALT + " .. key, hl.dsp.window.move({ workspace = workspace, follow = false }))
end

bind("CTRL + LEFT", hl.dsp.focus({ workspace = "r-1" }), "Workspace on the left")
bind("CTRL + RIGHT", hl.dsp.focus({ workspace = "r+1" }), "Workspace on the right")
bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
bind("SUPER + SHIFT + TAB", hl.dsp.focus({ workspace = "m-1" }))
bind("SUPER + CTRL + TAB", hl.dsp.focus({ workspace = "previous_per_monitor" }), "Workspace used before")

-- Left and right carry the window to the next workspace, up and down swap it.
bind_directions("SUPER + SHIFT", function(d)
  if d.step then
    return hl.dsp.window.move({ workspace = d.step, follow = true })
  end
  return hl.dsp.window.swap({ direction = d.dir })
end, "Take the window along, or swap it")
bind_directions("SUPER + CTRL", function(d)
  return d.step and hl.dsp.window.move({ workspace = d.step, follow = false })
end, "Send the window to the next workspace")

bind("CTRL + ALT + TAB", hl.dsp.focus({ monitor = "+1" }), "Next display")
bind("CTRL + ALT + SHIFT + TAB", hl.dsp.focus({ monitor = "-1" }), "Previous display")
bind_directions("SUPER + SHIFT + CTRL", function(d)
  return function()
    local monitor = hl.get_monitor(d.dir)
    if monitor then hl.dispatch(hl.dsp.window.move({ monitor = monitor.name })) end
  end
end, "Move the window to another display")
bind_directions("SUPER + SHIFT + ALT", function(d)
  return function()
    local monitor = hl.get_monitor(d.dir)
    if monitor then hl.dispatch(hl.dsp.workspace.move({ monitor = monitor.name })) end
  end
end, "Move the workspace to another display")

bind("SUPER + ALT + S", hl.dsp.workspace.toggle_special("scratchpad"), "Scratchpad")
bind("SUPER + CTRL + S", hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }), "Move to the scratchpad")
bind("SUPER + U", hl.dsp.workspace.toggle_special("agent"), "Agent workspace")
bind("SUPER + code:49", hl.dsp.workspace.toggle_special("qconsole"), "Console workspace")
bind("SUPER + SHIFT + code:49", hl.dsp.window.move({ workspace = "special:qconsole", follow = false }), "Move to the console workspace")

section("Appearance")

bind("SUPER + ALT + L", function()
  local layout = hl.get_config("general.layout")
  hl.config({ general = { layout = layout == "dwindle" and "scrolling" or "dwindle" } })
end, "Scrolling layout on or off")
bind("SUPER + SHIFT + BACKSPACE", function()
  local has_gaps = (hl.get_config("general.gaps_out") or 0) ~= 0
  hl.config({ general = { gaps_in = has_gaps and 0 or 5, gaps_out = has_gaps and 0 or 10 } })
end, "Gaps on or off")
bind("SUPER + SHIFT + B", function()
  hl.config({ decoration = { blur = { enabled = not hl.get_config("decoration.blur.enabled") } } })
end, "Blur on or off")
bind("SUPER + CTRL + Z", function()
  local zoom = hl.get_config("cursor.zoom_factor") or 1
  hl.config({ cursor = { zoom_factor = zoom + 1 } })
end, "Zoom in")
bind("SUPER + CTRL + ALT + Z", function()
  hl.config({ cursor = { zoom_factor = 1 } })
end, "Zoom out again")

section("Notifications")

local function notifications(action)
  return scripts .. "notifications " .. action
end

bind("SUPER + comma", notifications("invoke"), "Act on the newest")
bind("SUPER + ALT + comma", notifications("dismiss"), "Dismiss the newest")
bind("SUPER + SHIFT + code:59", notifications("dismissAll"), "Dismiss all")
bind("SUPER + ALT + N", notifications("restore"), "Bring back the last")
bind("SUPER + SHIFT + ALT + comma", notifications("restore"))
bind("SUPER + CTRL + ALT + comma", notifications("toggleQuiet"), "Do Not Disturb")
-- F19, sent by keyd for the Do Not Disturb key (F6).
bind("code:197", notifications("toggleQuiet"), "Do Not Disturb")

section("Screenshots")

bind("PRINT", scripts .. "screenshot region", "Region, saved and copied")
bind("SUPER + SHIFT + S", scripts .. "screenshot region-copy", "Region, only copied")
bind("SUPER + CTRL + ALT + C", scripts .. "screenshot full", "Whole screen")
bind("SUPER + CTRL + R", scripts .. "screenrecord", "Record the screen")
bind("ALT + PRINT", scripts .. "screenrecord --region", "Record a region")
bind("SUPER + SHIFT + CTRL + ALT + C", scripts .. "screenrecord --no-audio", "Record without sound")
bind("SUPER + PRINT", "hyprpicker -a", "Pick a color")

section("Keyboard")

local next_layout = "hyprctl switchxkblayout all next"
bind("CTRL + SPACE", next_layout, "Next layout")
-- F18, sent by keyd when fn (Globe) is tapped.
bind("code:196", next_layout, "Next layout")

section("Sound and light")

bind("XF86AudioRaiseVolume", scripts .. "volume up", LOCKED_REPEAT)
bind("XF86AudioLowerVolume", scripts .. "volume down", LOCKED_REPEAT)
bind("ALT + XF86AudioRaiseVolume", scripts .. "volume up 1", LOCKED_REPEAT)
bind("ALT + XF86AudioLowerVolume", scripts .. "volume down 1", LOCKED_REPEAT)
bind("XF86AudioMute", scripts .. "volume mute", LOCKED)
bind("XF86AudioMicMute", scripts .. "volume mic", LOCKED)

bind("XF86MonBrightnessUp", scripts .. "brightness -e4 -n2 set 5%+", LOCKED_REPEAT)
bind("XF86MonBrightnessDown", scripts .. "brightness -e4 -n2 set 5%-", LOCKED_REPEAT)
bind("ALT + XF86MonBrightnessUp", scripts .. "brightness set 1%+", LOCKED_REPEAT)
bind("ALT + XF86MonBrightnessDown", scripts .. "brightness set 1%-", LOCKED_REPEAT)
bind("SHIFT + XF86MonBrightnessUp", scripts .. "brightness set 100%", LOCKED)
bind("SHIFT + XF86MonBrightnessDown", scripts .. "brightness set 1%", LOCKED)

local backlight = "brightnessctl -d '" .. hardware.keyboard_backlight .. "' set "
bind("XF86KbdBrightnessUp", backlight .. "10%+", LOCKED_REPEAT)
bind("XF86KbdBrightnessDown", backlight .. "10%-", LOCKED_REPEAT)
bind("CTRL + XF86MonBrightnessUp", backlight .. "10%+", LOCKED_REPEAT)
bind("CTRL + XF86MonBrightnessDown", backlight .. "10%-", LOCKED_REPEAT)

bind("XF86AudioPlay", "playerctl play-pause", LOCKED)
bind("XF86AudioPause", "playerctl play-pause", LOCKED)
bind("XF86AudioNext", "playerctl next", LOCKED)
bind("ALT + XF86AudioPlay", "playerctl next", LOCKED)
bind("XF86AudioPrev", "playerctl previous", LOCKED)
bind("ALT + SHIFT + XF86AudioPlay", "playerctl previous", LOCKED)
bind("XF86Eject", "eject", LOCKED)

section("In apps")

-- macOS-style shortcuts: Super+C sends Ctrl+C to the focused app, or
-- Ctrl+Shift+C to a terminal.

helpers.list("SUPER + letter", "Ctrl and the letter, as on a Mac: copy, paste, undo…")
helpers.list("SUPER + [ ]", "Back and forward, or the tabs of a terminal")
helpers.list("SUPER + - =", "Smaller and larger text")
for _, key in ipairs({ "A", "B", "C", "D", "F", "G", "H", "K", "N", "O", "P", "R", "S", "T", "V", "X", "Y", "Z" }) do
  bind("SUPER + " .. key, app_keys.shortcut("CTRL", key))
end
bind("SUPER + SHIFT + R", app_keys.shortcut("CTRL SHIFT", "R"))
bind("SUPER + SHIFT + T", app_keys.shortcut("CTRL SHIFT", "T"))
bind("SUPER + SHIFT + Z", app_keys.shortcut("CTRL SHIFT", "Z"))
bind("SUPER + W", app_keys.close_tab)
bind("SUPER + bracketleft", app_keys.back)
bind("SUPER + bracketright", app_keys.forward)
bind("SUPER + code:20", app_keys.text_zoom("minus"))
bind("SUPER + code:21", app_keys.text_zoom("equal"))
bind("SUPER + SHIFT + code:20", app_keys.text_zoom("minus"))
bind("SUPER + SHIFT + code:21", app_keys.text_zoom("equal"))
bind("SUPER + BACKSPACE", app_keys.press("CTRL", "BackSpace", 15), { repeating = true })
bind("SUPER + LEFT", app_keys.press("", "Home"))
bind("SUPER + RIGHT", app_keys.press("", "End"))

-- The settings listen for new keys in here, where no shortcut gets in the way.
hl.define_submap("listen", function() hl.bind("code:255", hl.dsp.no_op()) end)
helpers.write_list()

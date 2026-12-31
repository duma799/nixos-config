-- Shortcuts for parts of the shell that my own keybinds have no key for. Only
-- keys that settings/keybinds.lua leaves free.

local helpers = require("lib.helpers")

local function shell(name)
  return hl.dsp.global("quickshell:" .. name)
end

helpers.bind("SUPER + slash", shell("cheatsheetToggle"))
helpers.bind("SUPER + period", shell("overviewEmojiToggle"))
helpers.bind("SUPER + SHIFT + V", shell("overviewClipboardToggle"))
helpers.bind("SUPER + SHIFT + X", shell("regionOcr"))
helpers.bind("SUPER + ALT + W", shell("overviewWorkspacesToggle"))
helpers.bind("SUPER + ALT + A", shell("sidebarLeftToggle"))
helpers.bind("SUPER + ALT + D", shell("sidebarRightToggle"))
helpers.bind("SUPER + ALT + M", shell("mediaControlsToggle"))
helpers.bind("SUPER + J", shell("barToggle"))
helpers.bind("SUPER + CTRL + SHIFT + D", shell("toggleLightDark"))
helpers.bind("SUPER + ALT + I", helpers.app("qs -p " .. helpers.home .. "/.config/quickshell/ii/settings.qml"))

for _, direction in ipairs({ "up", "down" }) do
  hl.gesture({
    fingers = 4,
    direction = direction,
    action = function() hl.dispatch(shell("overviewWorkspacesToggle")) end,
  })
end

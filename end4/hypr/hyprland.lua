-- end-4's look (hyprland/), with my displays, input, rules and shortcuts.

local helpers = require("lib.helpers")

require("modules.environment")
hl.env("qsConfig", "ii")
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("XDG_MENU_PREFIX", "plasma-")

-- general.lua also sets monitors and gestures. Those stay mine.
local monitor, gesture = hl.monitor, hl.gesture
hl.monitor = function() end
hl.gesture = function() end
require("hyprland.general")
hl.monitor, hl.gesture = monitor, gesture

require("hyprland.rules")
pcall(dofile, helpers.config .. "/hyprland/colors.lua")

require("modules.displays")
require("modules.input")
require("modules.rules")
require("settings.look")
require("modules.preset")
-- Written by the shell's settings window.
pcall(dofile, helpers.config .. "/hyprland/shellOverrides/main.lua")

hl.on("hyprland.start", function()
  hl.exec_cmd(helpers.scripts .. "start-shell")
  for _, type in ipairs({ "text", "image" }) do
    hl.exec_cmd("wl-paste --type " .. type
      .. " --watch bash -c 'cliphist store && qs -c ii ipc call cliphistService update'")
  end
end)

-- The cheatsheet (Super+/) shows the shortcuts that have a description.
local bind = helpers.bind
local descriptions = require("settings.cheatsheet")
helpers.bind = function(keys, action, opts)
  local described = { description = descriptions[keys] }
  for option, value in pairs(opts or {}) do
    described[option] = value
  end
  bind(keys, action, described)
end

require("settings.keybinds")
require("settings.shell-keys")

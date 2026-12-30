local helpers = require("lib.helpers")
local hardware = require("settings.hardware")

local cursor_size = tostring(hardware.cursor_size)

hl.env("XCURSOR_SIZE", cursor_size)
hl.env("HYPRCURSOR_SIZE", cursor_size)
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("OZONE_PLATFORM", "wayland")

-- Written by Home Manager, absent on other distributions.
pcall(dofile, helpers.config .. "/nix-env.lua")

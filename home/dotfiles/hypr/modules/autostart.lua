local helpers = require("lib.helpers")

hl.on("hyprland.start", function()
  hl.exec_cmd(helpers.app(helpers.scripts .. "wallpaper"))
  -- A service, so it starts again after a crash. See home/desktop.nix.
  hl.exec_cmd("systemctl --user start bar || " .. helpers.app("qs -c bar"))
end)

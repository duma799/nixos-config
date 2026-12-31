local helpers = require("lib.helpers")

hl.on("hyprland.start", function()
  hl.exec_cmd(helpers.app(helpers.scripts .. "wallpaper"))
  hl.exec_cmd(helpers.app("qs -c bar"))
end)

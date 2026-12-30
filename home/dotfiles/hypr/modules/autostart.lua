local helpers = require("lib.helpers")

hl.on("hyprland.start", function()
  hl.exec_cmd(helpers.app(helpers.scripts .. "wallpaper"))
  hl.exec_cmd(helpers.app("mako"))
  hl.exec_cmd(helpers.app("waybar"))
  hl.exec_cmd(helpers.app("qs -c menus"))
  hl.exec_cmd("systemctl --user start hyprpolkitagent.service")
end)

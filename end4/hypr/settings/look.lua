-- What end-4's look leaves open.

local config = require("lib.helpers").config

-- Used by the looks in presets/.
hl.curve("standard", { type = "bezier", points = { { 0.2, 0 }, { 0, 1 } } })

hl.config({
  dwindle = { force_split = 2 },
  scrolling = { column_width = 0.49 },
  cursor = { hide_on_key_press = true, warp_on_change_workspace = 1 },
})

local ok, theme = pcall(dofile, config .. "/colors.lua")
if ok and type(theme) == "table" then
  hl.config({
    group = {
      col = { border_active = theme.active_border, border_inactive = theme.inactive_border },
      groupbar = {
        font_family = "Google Sans Flex",
        font_size = 12,
        height = 22,
        indicator_height = 0,
        gradients = true,
        gradient_rounding = 10,
        rounding = 10,
        text_color = "rgb(ffffff)",
        col = { active = theme.active_border, inactive = theme.inactive_border },
      },
    },
  })
end

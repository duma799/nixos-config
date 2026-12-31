local config = require("lib.helpers").config

-- matugen writes colors.lua from the current wallpaper.
local ok, theme = pcall(dofile, config .. "/colors.lua")
if not ok or type(theme) ~= "table" then
  theme = { active_border = "rgb(bbccab)", inactive_border = "rgb(444840)", background = "rgb(131411)" }
end

hl.config({
  general = {
    gaps_in = 5,
    gaps_out = 10,
    border_size = 2,
    col = { active_border = theme.active_border, inactive_border = theme.inactive_border },
    resize_on_border = true,
    extend_border_grab_area = 8,
    hover_icon_on_border = true,
    allow_tearing = false,
    layout = "dwindle",
  },
  decoration = {
    rounding = 4,
    shadow = { enabled = false },
    blur = { enabled = false },
  },
  group = {
    col = { border_active = theme.active_border, border_inactive = theme.inactive_border },
    groupbar = {
      font_size = 12,
      font_family = theme.font or "Google Sans",
      font_weight_active = "ultraheavy",
      font_weight_inactive = "normal",
      indicator_height = 1,
      indicator_gap = 5,
      height = 22,
      gaps_in = 5,
      gaps_out = 0,
      text_color = "rgb(ffffff)",
      text_color_inactive = "rgba(ffffff90)",
      col = { active = "rgba(00000040)", inactive = "rgba(00000020)" },
      gradients = true,
      gradient_rounding = 0,
      gradient_round_only_edges = false,
    },
  },
  animations = { enabled = true },
  dwindle = { preserve_split = true, force_split = 2 },
  scrolling = { column_width = 0.49 },
  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    background_color = theme.background,
    disable_scale_notification = true,
    focus_on_activate = true,
    anr_missed_pings = 3,
    on_focus_under_fullscreen = 1,
    initial_workspace_tracking = 0,
    vrr = 0,
    allow_session_lock_restore = true,
  },
  cursor = {
    hide_on_key_press = true,
    warp_on_change_workspace = 1,
  },
})

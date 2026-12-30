-- `hyprctl devices` lists device names.

return {
  keyboard = {
    kb_layout = "us,ru",
    kb_variant = "",
    repeat_rate = 28,
    repeat_delay = 350,
  },

  pointer = {
    sensitivity = 0.15,
  },

  touchpad = {
    natural_scroll = false,
    clickfinger_behavior = true,
    scroll_factor = 0.15,
    drag_3fg = 1,
  },

  -- Overrides for single devices.
  devices = {
    { name = "lxddz-2.4g-wireless-device-2", sensitivity = 0 },
    { name = "shinetek-technology-2.4-wireless-device-1", sensitivity = 0 },
  },

  cursor_size = 24,

  builtin_keyboard = "apple-mtp-keyboard",
  keyboard_backlight = "*kbd_backlight*",
  lid_switch = "Apple SMC power/lid events",
}

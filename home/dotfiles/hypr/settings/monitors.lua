-- `hyprctl monitors` lists output names and supported modes.
-- mode: "preferred" or "1920x1080@165"
-- position: "0x0", "auto-left", "auto-right", "auto-up", "auto-down"

return {
  -- The laptop's own screen. Any other monitor becomes the main one.
  builtin = "eDP-1",

  outputs = {
    { output = "eDP-1", mode = "preferred", position = "auto-right", scale = 1.6 },
    { output = "DP-1", mode = "preferred", position = "0x0", scale = 1 },
    { output = "DP-2", mode = "preferred", position = "0x0", scale = 1 },
    { output = "DP-3", mode = "preferred", position = "0x0", scale = 1 },
    { output = "DP-4", mode = "preferred", position = "0x0", scale = 1 },
    -- Anything not listed above.
    { output = "", mode = "preferred", position = "auto-left", scale = "auto" },
  },

  -- With an external monitor, the laptop screen moves to the second set.
  workspaces = {
    main = { first = 1, last = 5 },
    builtin = { first = 6, last = 10 },
  },
}

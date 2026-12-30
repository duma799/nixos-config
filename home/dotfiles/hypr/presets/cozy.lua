hl.config({
  general = { gaps_in = 10, gaps_out = 20, border_size = 3 },
  decoration = {
    rounding = 14,
    shadow = { enabled = true, range = 24, render_power = 2, color = "rgba(00000055)" },
  },
})
hl.curve("cozy", { type = "bezier", points = { { 0.25, 0.9 }, { 0.3, 1 } } })
for _, leaf in ipairs({ "windowsMove", "workspaces", "fade", "border" }) do
  hl.animation({ leaf = leaf, enabled = true, speed = 5, bezier = "cozy" })
end

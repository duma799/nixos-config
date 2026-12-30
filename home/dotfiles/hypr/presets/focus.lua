hl.config({
  general = { gaps_in = 3, gaps_out = 6, border_size = 2 },
  decoration = { rounding = 4, dim_inactive = true, dim_strength = 0.25 },
})
for _, leaf in ipairs({ "windowsMove", "workspaces", "fade", "border" }) do
  hl.animation({ leaf = leaf, enabled = true, speed = 2, bezier = "standard" })
end

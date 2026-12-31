<* if {{ mono }} *>
return {
  font = "{{font}}",
  active_border = "rgb({{gray_primary}})",
  inactive_border = "rgb({{gray_highest}})",
  background = "rgb({{gray_bar}})",
}
<* else *>
<* if {{ soft }} *>
return {
  font = "{{font}}",
  active_border = "rgb({{colors.secondary.default.hex_stripped}})",
  inactive_border = "rgb({{colors.outline_variant.default.hex_stripped}})",
  background = "rgb({{colors.surface.default.hex_stripped}})",
}
<* else *>
<* if {{ is_dark_mode }} *>
return {
  font = "{{font}}",
  active_border = "rgb({{colors.primary.default.hex_stripped | set_lightness: 72.0}})",
  inactive_border = "rgb({{colors.primary_container.default.hex_stripped | set_lightness: 23.0}})",
  background = "rgb({{colors.surface.default.hex_stripped}})",
}
<* else *>
return {
  font = "{{font}}",
  active_border = "rgb({{colors.primary.default.hex_stripped | set_lightness: 42.0}})",
  inactive_border = "rgb({{colors.primary_container.default.hex_stripped | set_lightness: 79.0}})",
  background = "rgb({{colors.surface.default.hex_stripped}})",
}
<* endif *>
<* endif *>
<* endif *>

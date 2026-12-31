import qs.services

GlyphItem {
  panel: "Brightness"
  glyph: Brightness.value > 0.75 ? "󰃠" : Brightness.value > 0.5 ? "󰃟" : "󰃞"
  text: Math.round(Brightness.value * 100) + "%"
  onScrolled: steps => Brightness.set(Brightness.value + steps * 0.05)
}

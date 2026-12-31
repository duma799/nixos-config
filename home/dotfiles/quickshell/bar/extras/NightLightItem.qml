import qs.config
import qs.services

GlyphItem {
  glyph: "󰖔"
  tint: Controls.nightLight ? Theme.primary : Theme.fgDim
  onLeftClicked: Controls.toggleNightLight()
}

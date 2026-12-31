import QtQuick
import qs.config
import qs.services

GlyphItem {
  glyph: "󰅶"
  tint: Controls.awake ? Theme.primary : Theme.fgDim
  onLeftClicked: Controls.toggleAwake()
  Component.onCompleted: Controls.refreshAwake()
}

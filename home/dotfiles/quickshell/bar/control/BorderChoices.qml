import QtQuick
import QtQuick.Layouts
import qs.config
import qs.controls
import qs.services

// The borders of the windows, for the look in use
ColumnLayout {
  id: root
  spacing: 6

  Amount { label: "Width"; most: 8; value: Borders.width; onMoved: value => Borders.set("width", value) }
  Amount { label: "Round corners"; most: 30; value: Borders.corners; onMoved: value => Borders.set("corners", value) }
  Amount { label: "Space between windows"; most: 40; value: Borders.gaps; onMoved: value => Borders.set("gaps", value) }
  SectionLabel { text: "Color" }
  Swatches {
    Layout.fillWidth: true
    glyph: "󰏘"
    current: Borders.color
    onChosen: color => Borders.set("color", color)
  }
  PillButton {
    Layout.alignment: Qt.AlignHCenter
    visible: Borders.changed
    text: `Back to those of ${Appearance.title(Appearance.look)}`
    onClicked: Borders.reset()
  }
}

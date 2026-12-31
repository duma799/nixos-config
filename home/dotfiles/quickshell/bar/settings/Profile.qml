import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.controls
import qs.services

// Who uses this computer, above the list of pages
RowLayout {
  spacing: 12
  Portrait { size: 46 }
  ColumnLayout {
    Layout.fillWidth: true
    spacing: 1
    Text {
      Layout.fillWidth: true
      text: Quickshell.env("USER") ?? ""
      elide: Text.ElideRight
      color: Theme.fg
      font.family: Theme.font
      font.weight: Theme.strong
      font.pixelSize: 15
    }
    Text {
      Layout.fillWidth: true
      text: Machine.system
      elide: Text.ElideRight
      color: Theme.fgDim
      font.family: Theme.font
      font.weight: Theme.regular
      font.pixelSize: 11
    }
  }
}

import QtQuick
import qs.config
import qs.services

// The keys of a shortcut, each on its cap
Row {
  id: root
  property string keys
  property int size: 11
  spacing: 3
  Repeater {
    model: Shortcuts.labels(root.keys)
    Rectangle {
      required property string modelData
      implicitWidth: Math.max(height, name.implicitWidth + 12)
      implicitHeight: root.size + 11
      radius: 6
      color: Theme.highest
      border.color: Theme.outline
      Text {
        id: name
        anchors.centerIn: parent
        text: parent.modelData
        color: Theme.fg
        font.family: Theme.font
        font.weight: Theme.strong
        font.pixelSize: root.size
      }
    }
  }
}

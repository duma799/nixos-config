import QtQuick
import QtQuick.Layouts
import qs.config

// A group of settings that belong together, with its name above them
Rectangle {
  id: root
  property string title: ""
  property int gap: 10
  default property alias content: column.data

  Layout.fillWidth: true
  implicitHeight: column.implicitHeight + 32
  radius: 16
  color: Qt.tint(Theme.bar, Qt.alpha(Theme.highest, 0.38))
  border.color: Qt.alpha(Theme.outline, 0.5)

  ColumnLayout {
    id: column
    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
    spacing: root.gap
    Text {
      visible: root.title !== ""
      text: root.title
      color: Theme.fg
      font.family: Theme.font
      font.weight: Theme.strong
      font.pixelSize: 13
    }
  }
}

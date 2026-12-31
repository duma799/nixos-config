import QtQuick
import QtQuick.Layouts
import qs.config

// A symbol above its name, for something that happens once.
Item {
  id: root
  property string glyph
  property string label
  property color color: Theme.primary
  signal clicked()

  Layout.fillWidth: true
  Layout.preferredWidth: 1     // all of the same width
  implicitHeight: 54

  Rectangle {
    anchors.fill: parent
    radius: 12
    color: root.color
    opacity: area.pressed ? 0.30 : area.containsMouse ? 0.18 : 0
    Behavior on opacity { Ease { duration: Motion.control } }
  }
  Column {
    anchors.centerIn: parent
    spacing: 3
    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: root.glyph
      color: root.color
      font.family: Theme.iconFont
      font.pixelSize: 19
    }
    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: root.label
      color: Theme.fg
      font.family: Theme.font
      font.weight: Theme.regular
      font.pixelSize: 11
    }
  }
  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}

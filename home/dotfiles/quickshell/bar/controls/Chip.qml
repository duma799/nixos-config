import QtQuick
import qs.config

// A small switch with a symbol and a name, filled while it is on.
Rectangle {
  id: root
  property string glyph
  property string label
  property bool on: false
  signal clicked()

  readonly property color ink: on ? Theme.inkOnPrimary : Theme.fg
  implicitWidth: row.implicitWidth + 18
  implicitHeight: 26
  radius: 13
  color: on ? Theme.primary : Qt.tint(Theme.highest, Qt.alpha(Theme.primary, area.containsMouse ? 0.2 : 0))
  scale: area.pressed ? 0.95 : 1
  Behavior on color { ColorAnimation { duration: Motion.control } }
  Behavior on scale { Ease { duration: Motion.press } }

  Row {
    id: row
    anchors.centerIn: parent
    spacing: 7
    Text {
      anchors.verticalCenter: parent.verticalCenter
      width: 13
      horizontalAlignment: Text.AlignHCenter
      text: root.glyph
      color: root.on ? root.ink : Theme.primary
      font.family: Theme.iconFont
      font.pixelSize: 13
    }
    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: root.label
      color: root.ink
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

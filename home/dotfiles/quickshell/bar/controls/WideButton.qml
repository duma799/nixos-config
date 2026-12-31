import QtQuick
import qs.config

// A button of a dialog. The filled one is the answer that is suggested.
Rectangle {
  id: root
  property string text
  property bool filled: false
  signal clicked()

  implicitHeight: 38
  radius: 12
  color: filled ? Theme.primary : Theme.highest
  opacity: enabled ? 1 : 0.45
  scale: area.pressed ? 0.97 : 1
  Behavior on scale { Ease { duration: Motion.press } }
  Behavior on opacity { Ease { duration: Motion.control } }

  Rectangle {
    anchors.fill: parent
    radius: parent.radius
    color: root.filled ? Theme.inkOnPrimary : Theme.primary
    opacity: area.containsMouse ? 0.12 : 0
    Behavior on opacity { Ease { duration: Motion.control } }
  }
  Text {
    anchors.centerIn: parent
    text: root.text
    color: root.filled ? Theme.inkOnPrimary : Theme.fg
    font.family: Theme.font
    font.weight: Theme.strong
    font.pixelSize: 13
  }
  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}

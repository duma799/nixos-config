import QtQuick
import qs.config

Rectangle {
  id: root
  property string text
  signal clicked()

  implicitWidth: label.implicitWidth + 20
  implicitHeight: 24
  radius: 12
  color: Qt.tint(Theme.highest, Qt.alpha(Theme.primary, area.pressed ? 0.35 : area.containsMouse ? 0.20 : 0))
  Behavior on color { ColorAnimation { duration: Motion.control } }

  Text {
    id: label
    anchors.centerIn: parent
    text: root.text
    textFormat: Text.PlainText
    color: Theme.fg
    font.family: Theme.font
    font.weight: Theme.regular
    font.pixelSize: 11
  }
  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}

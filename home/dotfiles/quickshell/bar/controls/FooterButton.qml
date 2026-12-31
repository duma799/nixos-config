import QtQuick
import QtQuick.Layouts
import qs.config

Item {
  id: root
  property string text
  signal clicked()

  Layout.fillWidth: true
  implicitHeight: 26

  Rectangle {
    anchors.fill: parent
    radius: 8
    color: Theme.primary
    opacity: area.pressed ? 0.24 : area.containsMouse ? 0.14 : 0
  }
  Text {
    anchors.verticalCenter: parent.verticalCenter
    x: 8
    text: root.text
    color: Theme.fg
    font.family: Theme.font
    font.weight: Theme.regular
    font.pixelSize: 12
  }
  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}

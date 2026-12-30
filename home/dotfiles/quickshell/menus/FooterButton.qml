import QtQuick
import QtQuick.Layouts

Item {
  id: root
  property string text
  signal clicked()

  Layout.fillWidth: true
  implicitHeight: 32

  Rectangle {
    anchors.fill: parent
    radius: 8
    color: Theme.fg
    opacity: area.pressed ? 0.10 : area.containsMouse ? 0.06 : 0
  }
  Text {
    anchors.verticalCenter: parent.verticalCenter
    x: 8
    text: root.text
    color: Theme.fg
    font.family: Theme.font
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

import QtQuick
import qs.config

Item {
  id: root
  property string glyph
  property int size: 14
  property color color: Theme.fg
  signal clicked()

  implicitWidth: 24
  implicitHeight: 24

  Rectangle {
    anchors.fill: parent
    radius: 8
    color: Theme.primary
    opacity: area.pressed ? 0.30 : area.containsMouse ? 0.18 : 0
    Behavior on opacity { Ease { duration: Motion.control } }
  }
  Text {
    anchors.centerIn: parent
    text: root.glyph
    color: root.color
    font.family: Theme.iconFont
    font.pixelSize: root.size
  }
  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}

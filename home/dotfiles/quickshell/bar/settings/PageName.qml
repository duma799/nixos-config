import QtQuick
import qs.config

// One line of the list of pages
Item {
  id: root
  property string glyph
  property string label
  property bool current: false
  signal clicked()
  implicitHeight: 38

  Rectangle {
    anchors.fill: parent
    radius: 11
    color: Theme.primary
    opacity: root.current ? 1 : area.pressed ? 0.24 : area.containsMouse ? 0.14 : 0
    Behavior on opacity { Ease { duration: Motion.control } }
  }
  Text {
    id: symbol
    anchors { left: parent.left; leftMargin: 13; verticalCenter: parent.verticalCenter }
    width: 18
    horizontalAlignment: Text.AlignHCenter
    text: root.glyph
    color: root.current ? Theme.inkOnPrimary : Theme.primary
    font.family: Theme.iconFont
    font.pixelSize: 16
  }
  Text {
    anchors { left: symbol.right; leftMargin: 12; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
    text: root.label
    elide: Text.ElideRight
    color: root.current ? Theme.inkOnPrimary : Theme.fg
    font.family: Theme.font
    font.weight: root.current ? Theme.strong : Theme.regular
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

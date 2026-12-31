import QtQuick
import qs.config

Item {
  id: root
  property bool checked: false
  signal toggled()

  implicitWidth: 32
  implicitHeight: 18

  Rectangle {
    anchors.fill: parent
    radius: height / 2
    color: root.checked ? Theme.primary : Theme.highest
    Behavior on color { ColorAnimation { duration: Motion.control } }

    Rectangle {
      width: parent.height - 6
      height: width
      radius: width / 2
      y: 3
      x: root.checked ? parent.width - width - 3 : 3
      color: root.checked ? Theme.inkOnPrimary : Theme.fgDim
      Behavior on x { Ease { duration: Motion.control } }
      Behavior on color { ColorAnimation { duration: Motion.control } }
    }
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: root.toggled()
  }
}

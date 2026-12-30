import QtQuick

Item {
  id: root
  property bool checked: false
  signal toggled()

  implicitWidth: 38
  implicitHeight: 22

  Rectangle {
    anchors.fill: parent
    radius: height / 2
    color: root.checked ? Theme.primary : Theme.highest
    Behavior on color { ColorAnimation { duration: 160 } }

    Rectangle {
      width: parent.height - 6
      height: width
      radius: width / 2
      y: 3
      x: root.checked ? parent.width - width - 3 : 3
      color: root.checked ? Theme.onPrimary : Theme.fgDim
      Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
      Behavior on color { ColorAnimation { duration: 160 } }
    }
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: root.toggled()
  }
}

import QtQuick
import QtQuick.Layouts
import qs.config

// Chooses a gray between black and white.
Item {
  id: root
  property real value: 0       // 0 is black, 1 is white
  signal moved(real v)

  Layout.fillWidth: true
  implicitHeight: 26

  Rectangle {
    anchors.fill: parent
    radius: height / 2
    border.color: Theme.outline
    gradient: Gradient {
      orientation: Gradient.Horizontal
      GradientStop { position: 0; color: "black" }
      GradientStop { position: 1; color: "white" }
    }
  }
  Rectangle {
    readonly property real room: root.width - width - 6
    x: 3 + room * Math.max(0, Math.min(1, root.value))
    anchors.verticalCenter: parent.verticalCenter
    width: 20
    height: 20
    radius: 10
    color: Qt.hsla(0, 0, root.value, 1)
    border.width: 3
    border.color: root.value < 0.5 ? "white" : "black"
    scale: area.pressed ? 1.15 : 1
    Behavior on x { enabled: !area.pressed; Ease { duration: Motion.control } }
    Behavior on scale { Ease { duration: Motion.press } }
  }
  MouseArea {
    id: area
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    preventStealing: true      // or the card would scroll along
    function set(x) { root.moved(Math.max(0, Math.min(1, (x - 13) / (width - 26)))) }
    onPressed: mouse => set(mouse.x)
    onPositionChanged: mouse => { if (pressed) set(mouse.x) }
    onWheel: wheel => root.moved(Math.max(0, Math.min(1, root.value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))))
  }
}

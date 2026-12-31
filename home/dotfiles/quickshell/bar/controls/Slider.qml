import QtQuick
import QtQuick.Layouts
import qs.config

Item {
  id: root
  property real value: 0
  property string glyph: ""
  property bool muted: false
  property int barHeight: 22
  property real step: 0.05     // of the mouse wheel
  signal moved(real v)
  signal glyphClicked()

  Layout.fillWidth: true
  implicitHeight: barHeight

  readonly property real shown: Math.max(0, Math.min(1, value))

  Rectangle {
    id: track
    anchors.fill: parent
    radius: height / 2
    color: Theme.highest
    clip: true

    Rectangle {
      height: parent.height
      radius: parent.radius
      width: Math.max(parent.height, parent.width * root.shown)
      color: root.muted ? Theme.fgDim : Theme.primary
      opacity: root.muted ? 0.5 : 1
      Behavior on width { enabled: !drag.pressed; Ease { duration: Motion.control } }
    }
  }

  MouseArea {
    id: drag
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    preventStealing: true      // or the card would scroll along
    function set(mx) { root.moved(Math.max(0, Math.min(1, mx / width))) }
    onPressed: (m) => set(m.x)
    onPositionChanged: (m) => { if (pressed) set(m.x) }
    onWheel: (w) => root.moved(Math.max(0, Math.min(1, root.value + (w.angleDelta.y > 0 ? root.step : -root.step))))
  }

  Item {
    width: root.barHeight
    height: root.barHeight
    visible: root.glyph !== ""
    Text {
      anchors.centerIn: parent
      text: root.glyph
      color: root.muted ? Theme.fg : Theme.inkOnPrimary
      font.family: Theme.iconFont
      font.pixelSize: 12
    }
    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: root.glyphClicked()
    }
  }
}

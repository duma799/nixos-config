import QtQuick
import QtQuick.Layouts

Item {
  id: root
  property real value: 0
  property string glyph: ""
  property bool muted: false
  property int barHeight: 28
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
      Behavior on width { enabled: !drag.pressed; NumberAnimation { duration: 120 } }
    }
  }

  MouseArea {
    id: drag
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    function set(mx) { root.moved(Math.max(0, Math.min(1, mx / width))) }
    onPressed: (m) => set(m.x)
    onPositionChanged: (m) => { if (pressed) set(m.x) }
    onWheel: (w) => root.moved(Math.max(0, Math.min(1, root.value + (w.angleDelta.y > 0 ? 0.05 : -0.05))))
  }

  Item {
    width: root.barHeight
    height: root.barHeight
    visible: root.glyph !== ""
    Text {
      anchors.centerIn: parent
      text: root.glyph
      color: root.muted ? Theme.fg : Theme.onPrimary
      font.family: Theme.iconFont
      font.pixelSize: 15
    }
    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: root.glyphClicked()
    }
  }
}

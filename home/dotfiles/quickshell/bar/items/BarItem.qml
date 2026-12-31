import QtQuick
import qs.config

// A clickable part of the bar with hover and press feedback. The click area is
// the full height of the bar, the highlight only surrounds the content. On the
// left and right edge, along the bar means downwards.
MouseArea {
  id: root

  default property alias content: holder.content
  readonly property alias vertical: holder.vertical   // on the left or right edge
  property real leading: 6     // empty space around the content, part of the click area
  property real trailing: 6
  property real glow: 5        // how far the highlight reaches past the content
  property bool highlight: true   // lights up under the pointer
  property int lift: 1         // icons sit half of this above the middle
  property string panel: ""    // the panel in panels/ that belongs to it
  property bool opensOnHover: panel !== ""
  property int patience: 0      // ms the pointer has to rest on it before that
  property bool active: false  // its panel is open
  readonly property real centerX: x + holder.x + holder.width / 2

  signal leftClicked()
  signal rightClicked()
  signal middleClicked()
  signal scrolled(int steps)

  property int wheelRest: 0

  implicitWidth: Math.ceil(leading + holder.width + trailing)
  implicitHeight: Metrics.barHeight
  hoverEnabled: true
  acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

  onClicked: mouse => {
    if (mouse.button === Qt.RightButton) rightClicked()
    else if (mouse.button === Qt.MiddleButton) middleClicked()
    else leftClicked()
  }
  // Touchpads send many small steps, so add them up to whole wheel clicks.
  onWheel: wheel => {
    wheelRest += wheel.angleDelta.y
    const steps = Math.trunc(wheelRest / 120)
    wheelRest -= steps * 120
    if (steps) scrolled(steps)
  }

  Rectangle {
    visible: root.highlight
    anchors.fill: holder
    anchors.margins: -root.glow
    anchors.topMargin: 5 - holder.y
    anchors.bottomMargin: 5 - (root.height - holder.y - holder.height)
    radius: 8
    color: Theme.primary
    opacity: root.pressed ? 0.36 : root.containsMouse || root.active ? 0.24 : 0
    Behavior on opacity { Ease { duration: Motion.hover } }
  }

  Upright {
    id: holder
    readonly property int lift: vertical ? 0 : edge === "bottom" ? -root.lift : root.lift
    x: root.leading
    y: (root.height - lift - height) / 2
    scale: root.pressed ? 0.88 : 1
    Behavior on scale { Ease { duration: Motion.press } }
  }
}

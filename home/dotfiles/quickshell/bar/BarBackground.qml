import QtQuick
import qs.config

// What the bar is drawn on, in the shape that was chosen. The places of the
// contents come from BarWindow.
Item {
  id: root
  required property DisplayLook look
  required property Item logoPart
  required property Item workspacesPart
  required property Item pinsPart
  required property Item clockPart
  required property Item controlsPart
  required property real leftEdge      // of the whole bar
  required property real rightEdge
  required property int padding        // around the contents of a bubble

  readonly property string style: look.bar

  component Bubble: Rectangle {
    property Item around
    property int room: 0
    x: (around?.x ?? 0) - room
    width: (around?.width ?? 0) + room * 2
    height: Metrics.barHeight
    radius: Metrics.barRadius
    color: root.look.strip
    border.color: Theme.outline
    visible: root.style === "bubbles"
  }

  // Two pieces in the corners
  BarShape {
    fill: root.look.strip
    visible: root.style === "split"
    width: Math.ceil(root.workspacesPart.x + root.workspacesPart.width) + Metrics.endWidth
    rightEnd: true
  }
  BarShape {
    fill: root.look.strip
    visible: root.style === "split"
    x: Math.floor(root.controlsPart.x) - Metrics.endWidth
    width: root.width - x
    leftEnd: true
  }
  // One piece, from side to side or around the middle
  BarShape {
    fill: root.look.strip
    visible: root.style === "full" || root.style === "center"
    x: root.leftEdge
    width: root.rightEdge - root.leftEdge
    leftEnd: root.style === "center"
    rightEnd: root.style === "center"
  }
  Bubble {
    visible: root.style === "floating"
    x: root.leftEdge
    width: root.rightEdge - root.leftEdge
  }

  Bubble { around: root.logoPart }
  Bubble { around: root.workspacesPart; room: root.padding }
  Bubble { around: root.pinsPart; room: root.padding; visible: root.style === "bubbles" && root.pinsPart.width > 0 }
  Bubble { around: root.clockPart }
  Bubble { around: root.controlsPart; room: root.padding }
}

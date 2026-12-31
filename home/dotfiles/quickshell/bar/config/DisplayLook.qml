import QtQuick
import Quickshell

// What the bar looks like on one display: its shape, the edge of the screen it
// is on, how solid it is and how much room that takes.
Scope {
  id: root
  required property ShellScreen screen

  readonly property string display: Appearance.keyOf(screen)
  readonly property string wantedBar: Appearance.barOn(display)
  readonly property string wantedEdge: Appearance.edgeOn(display)
  readonly property color strip: Qt.alpha(Theme.bar, Appearance.opacityOn(display))   // the bar itself, not its panels

  // The bar leaves in its old shape and comes back in the new one.
  property string bar: wantedBar
  property string edge: wantedEdge
  property real away: 0
  property bool moving: false                                // to another edge
  readonly property real elsewhere: moving ? away : 0        // for what moves along with it
  readonly property bool vertical: edge === "left" || edge === "right"
  readonly property bool floats: gap > 0
  readonly property int gap: Appearance.gapOf(bar)           // between the edge and the bar
  readonly property int reach: gap + Metrics.barHeight       // from the edge to the other side of the bar

  // The camera of the laptop is in the middle of the top edge. Only a screen with
  // the row beside it in use is this tall.
  readonly property bool notched: screen.name.startsWith("eDP") && screen.height / screen.width > 0.63

  function arrive() { bar = wantedBar; edge = wantedEdge }
  SequentialAnimation {
    id: changing
    Ease { target: root; property: "away"; to: 1; duration: Motion.barLeave }
    ScriptAction { script: root.arrive() }
    Spring { target: root; property: "away"; to: 0; duration: Motion.barReturn }
    onFinished: root.moving = false
  }
  // Which display this is only becomes known a moment after the start.
  Timer { id: starting; running: true; interval: 1000; onTriggered: root.arrive() }
  onWantedBarChanged: if (!starting.running) changing.restart()
  onWantedEdgeChanged: if (!starting.running) { moving = true; changing.restart() }
}

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config

// A card that rises from the bottom edge. A small pill comes up in the middle,
// stretches to the full width and unfolds upwards. The app launcher and the
// wallpaper picker are made of it.
PanelWindow {
  id: root
  property bool open: false
  required property int fullWidth
  required property real fullHeight    // for what is in it now
  required property real tallest       // that it can get
  required property int pillHeight
  default property alias content: card.data
  property alias above: above.data     // drawn over the card, anywhere in the window
  readonly property point origin: Qt.point((screen.width - width) / 2, screen.height - height)   // on the screen
  signal opening()

  // One clock runs from 0 to 1 and back, and every part of the motion is a
  // stretch of it. So all parts stay together, also when turning around midway.
  property real clock: open ? 1 : 0
  Behavior on clock {
    id: ticking
    NumberAnimation { duration: ticking.targetValue ? Motion.launcherOpen : Motion.launcherClose }
  }
  function phase(from, to) { return Math.max(0, Math.min(1, (clock - from) / (to - from))) }
  function bounced(part) { return bounce.valueAt(part) }
  readonly property bool settled: clock === 1
  readonly property alias shownHeight: card.target   // on its way to fullHeight
  readonly property real rise: soft.valueAt(phase(0, 0.35))
  readonly property real widen: swell.valueAt(phase(0.08, 0.62))
  readonly property real unfold: swell.valueAt(phase(0.22, 0.85))

  EasingCurve { id: soft; curve.type: Easing.BezierSpline; curve.bezierCurve: Motion.softCurve }
  EasingCurve { id: swell; curve.type: Easing.BezierSpline; curve.bezierCurve: Motion.launcherCurve }
  EasingCurve { id: bounce; curve.type: Easing.BezierSpline; curve.bezierCurve: Motion.iconCurve }

  function toggle() {
    if (!open) {
      if (!visible) screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
      opening()
    }
    if (!open && visible) regrab.restart()
    open = !open
  }

  visible: open || clock > 0
  anchors.bottom: true
  implicitWidth: fullWidth * 1.08   // room for the swell while opening
  readonly property int below: Appearance.roomBelow(screen) + Metrics.screenMargin   // above a bar at the bottom
  implicitHeight: tallest * 1.08 + below
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  mask: Region { item: open ? card : null }
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "qs-launcher"
  WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

  HyprlandFocusGrab {
    windows: [root]
    active: root.open && !regrab.running
    onCleared: root.open = false
  }
  // Opened again while it was closing: the end of the old grab may still be on
  // its way and would count for the new one.
  Timer { id: regrab; interval: 150 }

  Rectangle {
    id: card
    readonly property int pillWidth: 120
    property real target: root.fullHeight
    Behavior on target { enabled: root.settled; Ease { duration: Motion.flow } }

    anchors.horizontalCenter: parent.horizontalCenter
    width: pillWidth + (root.fullWidth - pillWidth) * root.widen
    height: root.pillHeight + (target - root.pillHeight) * root.unfold
    y: parent.height - (height + root.below) * root.rise
    radius: Metrics.launcherRadius
    color: Theme.bar
    border.color: Theme.outline

    MouseArea { anchors.fill: parent }
  }

  Item { id: above; anchors.fill: parent }
}

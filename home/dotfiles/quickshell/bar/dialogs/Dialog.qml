import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config

// A card in the middle of the screen that wants an answer. Everything else is
// dimmed, and the card has the keyboard.
PanelWindow {
  id: root
  property bool open: false
  property int cardWidth: 360
  default property alias content: holder.data
  readonly property alias card: card
  signal dismissed()      // Escape, or a click beside the card
  signal opening()

  function show() {
    if (open) return
    if (visible) regrab.restart()
    else screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    open = true
    card.forceActiveFocus()
    opening()
  }
  function close() { open = false }

  property real shown: open ? 1 : 0
  Behavior on shown {
    id: change
    NumberAnimation {
      duration: change.targetValue ? Motion.dialogOpen : Motion.dialogClose
      easing.type: Easing.BezierSpline
      easing.bezierCurve: change.targetValue ? Motion.openCurve : Motion.closeCurve
    }
  }

  visible: open || shown > 0
  anchors { top: true; bottom: true; left: true; right: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  mask: Region { item: root.open ? shade : null }
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "qs-dialog"
  WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

  HyprlandFocusGrab {
    windows: [root]
    active: root.open && !regrab.running
    onCleared: if (root.open) root.dismissed()
  }
  // The end of the last grab may still be on its way, as in launcher/Sheet.qml.
  Timer { id: regrab; interval: 150 }

  Rectangle {
    id: shade
    anchors.fill: parent
    color: "black"
    opacity: 0.5 * Math.max(0, Math.min(1, root.shown))
  }
  MouseArea { anchors.fill: parent; onClicked: root.dismissed() }

  FocusScope {
    id: card
    anchors.centerIn: parent
    anchors.horizontalCenterOffset: shake
    property real shake: 0
    width: root.cardWidth
    height: holder.childrenRect.height + Metrics.dialogPadding * 2
    opacity: Math.max(0, Math.min(1, root.shown * 1.5))
    scale: 0.88 + 0.12 * root.shown
    focus: true
    Keys.onEscapePressed: root.dismissed()

    Rectangle {
      anchors.fill: parent
      radius: Metrics.launcherRadius
      color: Theme.bar
      border.color: Theme.outline
    }
    MouseArea { anchors.fill: parent }
    Item {
      id: holder
      anchors { fill: parent; margins: Metrics.dialogPadding }
    }
  }
  // The answer was wrong
  function refuse() { refusing.restart() }
  SequentialAnimation {
    id: refusing
    NumberAnimation { target: card; property: "shake"; to: -10; duration: 50 }
    NumberAnimation { target: card; property: "shake"; to: 9; duration: 70 }
    NumberAnimation { target: card; property: "shake"; to: -6; duration: 70 }
    NumberAnimation { target: card; property: "shake"; to: 0; duration: 80 }
  }
}

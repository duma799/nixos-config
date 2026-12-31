import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.config
import qs.services

// The pill that comes up from the bottom edge for a moment after a key changed
// the volume or the brightness, and when Do Not Disturb is switched. Clicks go
// through it.
PanelWindow {
  id: root

  property string kind: "volume"   // volume, brightness, microphone or quiet
  property bool open: false
  property real shown: open ? 1 : 0
  Behavior on shown {
    id: change
    NumberAnimation {
      duration: change.targetValue ? Motion.osdOpen : Motion.osdClose
      easing.type: Easing.BezierSpline
      easing.bezierCurve: change.targetValue ? Motion.iconCurve : Motion.closeCurve
    }
  }

  readonly property bool leveled: kind === "volume" || kind === "brightness"
  readonly property real level: kind === "volume" ? Audio.volume : Brightness.value
  readonly property bool micOn: !(Audio.source?.audio?.muted ?? true)
  readonly property bool lit: kind === "volume" ? !Audio.muted : kind === "microphone" ? micOn : kind === "quiet" ? Notifications.quiet : true
  readonly property string glyph: {
    if (kind === "volume") return Audio.muted ? "󰝟" : level < 0.01 ? "󰕿" : level < 0.5 ? "󰖀" : "󰕾"
    if (kind === "brightness") return level < 0.5 ? "󰃞" : level < 0.8 ? "󰃟" : "󰃠"
    if (kind === "microphone") return micOn ? "󰍬" : "󰍭"
    return Notifications.quiet ? "󰂛" : "󰂚"
  }

  function show(what) {
    if (!visible) screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    kind = what
    open = true
    leaving.restart()
  }
  Timer { id: leaving; interval: Motion.osdStay; onTriggered: root.open = false }

  // From the scripts behind the keys: qs -c bar ipc call osd display volume
  IpcHandler {
    target: "osd"
    function display(kind: string): void { if (["volume", "brightness", "microphone"].includes(kind)) root.show(kind) }
  }
  Connections {
    target: Notifications
    function onQuietChanged() { root.show("quiet") }
  }

  visible: open || shown > 0
  anchors.bottom: true
  implicitWidth: Metrics.osdWidth + 40
  readonly property int below: Math.max(Metrics.osdMargin, Appearance.roomBelow(screen) + 20)   // above a bar at the bottom
  implicitHeight: Metrics.osdHeight + below + 20   // room to swing past its place
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  mask: Region {}
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "qs-osd"

  Rectangle {
    anchors.horizontalCenter: parent.horizontalCenter
    y: parent.height - (height + root.below) * root.shown
    width: Metrics.osdWidth
    height: Metrics.osdHeight
    radius: height / 2
    color: Theme.bar
    border.color: Theme.outline
    opacity: Math.min(1, root.shown * 2)

    Text {
      id: icon
      anchors { left: parent.left; leftMargin: 18; verticalCenter: parent.verticalCenter }
      width: 20
      horizontalAlignment: Text.AlignHCenter
      text: root.glyph
      color: root.lit ? Theme.primary : Theme.fgDim
      font.family: Theme.iconFont
      font.pixelSize: 20
    }
    Rectangle {
      visible: root.leveled
      anchors { left: icon.right; leftMargin: 14; right: value.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
      height: 8
      radius: 4
      color: Theme.highest
      Rectangle {
        height: parent.height
        radius: parent.radius
        width: root.level < 0.005 ? 0 : Math.max(height, parent.width * Math.min(1, root.level))
        color: root.lit ? Theme.primary : Theme.fgDim
        Behavior on width { enabled: root.shown > 0; Ease { duration: Motion.control } }
      }
    }
    Text {
      visible: !root.leveled
      anchors { left: icon.right; leftMargin: 14; verticalCenter: parent.verticalCenter }
      text: root.kind === "quiet" ? "Do Not Disturb" : "Microphone"
      color: Theme.fg
      font.family: Theme.font
      font.weight: Theme.strong
      font.pixelSize: 14
    }
    Text {
      id: value
      anchors { right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter }
      width: 36
      horizontalAlignment: Text.AlignRight
      text: root.leveled ? Math.round(root.level * 100) + "%" : root.lit ? "On" : "Off"
      color: root.leveled ? Theme.fg : root.lit ? Theme.primary : Theme.fgDim
      font.family: Theme.font
      font.weight: Theme.strong
      font.pixelSize: 13
    }
  }
}

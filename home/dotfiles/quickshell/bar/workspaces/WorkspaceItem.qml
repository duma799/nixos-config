import QtQuick
import qs.config
import qs.services

// One workspace: a pill with the logo of each app on it, or a dot while it is
// empty. Both keep their distance to the next one, and the bar grows with the
// pills. A dot takes the same room whether it is active or not. A click goes there.
MouseArea {
  id: root
  required property int workspace
  property bool active: false
  property alias here: presence.here
  signal gone()

  // Where the pill is, for the mark of the active workspace
  readonly property real pillX: x + pill.x
  readonly property alias pillWidth: pill.width
  readonly property alias pillHeight: pill.height
  property real filled: icons.current.length ? 1 : 0   // from dot to pill
  Behavior on filled { Ease { duration: Motion.flow } }

  readonly property real pillRoom: row.width + Metrics.workspacePadding * 2
  width: Math.max(0, presence.shown) * (Metrics.workspaceDot * (1 - filled) + pillRoom * filled + Metrics.workspaceSpace * 2)
  height: Metrics.barHeight
  hoverEnabled: true
  onClicked: Workspaces.focus(workspace)

  Presence { id: presence; onGone: root.gone() }

  Rectangle {
    id: pill
    property real dot: Metrics.workspaceDot * (root.active ? 2 : 1)
    Behavior on dot { Spring {} }

    anchors.centerIn: parent
    width: dot * (1 - root.filled) + root.pillRoom * root.filled
    height: Metrics.workspaceDot + (Metrics.workspaceHeight - Metrics.workspaceDot) * root.filled
    radius: Math.min(Metrics.workspaceRadius, height / 2)
    scale: Math.max(0, presence.shown)
    color: Qt.alpha(Theme.fg, (root.containsMouse ? 0.9 : 0.35) * (1 - root.filled) + (root.containsMouse ? 0.13 : 0.07) * root.filled)
    Behavior on color { ColorAnimation { duration: Motion.hover } }
  }

  Row {
    id: row
    anchors.centerIn: parent
    height: Metrics.workspaceHeight
    opacity: root.active ? 1 : root.containsMouse ? 0.85 : 0.6
    scale: root.pressed ? 0.88 : 1
    Behavior on opacity { Ease { duration: Motion.hover } }
    Behavior on scale { Ease { duration: Motion.press } }

    Repeater {
      model: Lingering { id: icons; current: Workspaces.appsOn(root.workspace) }
      AppIcon {
        required property string modelData
        app: modelData
        here: icons.has(modelData)
        onGone: icons.drop(modelData)
      }
    }
  }
}

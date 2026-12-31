import QtQuick
import qs.config

// The highlight on the active workspace. It flows over to the next one: the
// front edge leads and the back edge catches up.
Rectangle {
  id: root
  property WorkspaceItem target: null
  property var from: ({ start: 0, end: 0, height: 0, filled: 0 })
  property real startAt: 1           // 0 at `from`, 1 at the target
  property real endAt: 1

  // The target can still change its own size, so it is followed all the way.
  readonly property real shape: Math.max(startAt, endAt)
  readonly property real start: mix(from.start, target?.pillX ?? 0, startAt)
  readonly property real end: mix(from.end, target ? target.pillX + target.pillWidth : 0, endAt)
  readonly property real filled: mix(from.filled, target?.filled ?? 0, shape)

  function mix(a, b, part) { return a + (b - a) * part }

  function moveTo(item) {
    if (item === target) return
    const first = !target
    const forward = item.workspace > (target?.workspace ?? 0)   // a new one has no place yet
    from = { start, end, height, filled }
    target = item
    if (first) return
    startMotion.duration = forward ? Motion.markBack : Motion.markFront
    endMotion.duration = forward ? Motion.markFront : Motion.markBack
    startMotion.restart()
    endMotion.restart()
  }

  Ease { id: startMotion; target: root; property: "startAt"; from: 0; to: 1 }
  Ease { id: endMotion; target: root; property: "endAt"; from: 0; to: 1 }

  transform: Translate { x: root.start }
  anchors.verticalCenter: parent.verticalCenter
  width: Math.max(0, end - start)
  height: mix(from.height, target?.pillHeight ?? 0, shape)
  radius: Math.min(Metrics.workspaceRadius, height / 2)
  color: Theme.primary
  opacity: mix(1, 0.32, filled)     // solid on a dot, a tint on a pill
}

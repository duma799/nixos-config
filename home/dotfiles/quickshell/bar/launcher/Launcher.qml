import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.controls
import qs.pins
import qs.services

// The app launcher: a search field and the grid of apps above it, which arrive
// in a wave that spreads from where the pill was.
Sheet {
  id: root
  readonly property int padding: Metrics.launcherPadding
  function heightFor(rows) { return pillHeight + (rows ? rows * Metrics.launcherCell + padding : 0) }

  fullWidth: Metrics.launcherColumns * Metrics.launcherCell + padding * 2
  pillHeight: field.height + padding * 2
  tallest: heightFor(Metrics.launcherRows)
  // Follows the number of rows while searching
  fullHeight: heightFor(Math.min(Metrics.launcherRows, Math.ceil(grid.count / Metrics.launcherColumns)))

  onOpening: {
    field.clear()
    grid.currentIndex = 0
    grid.positionViewAtBeginning()
  }
  function launch(app) {
    if (!app) return
    open = false
    Apps.launch(app)
  }

  // For the keyboard shortcuts: qs -c bar ipc call launcher toggle
  IpcHandler {
    target: "launcher"
    function toggle(): void { root.toggle() }
  }

  above: DragGhost { monitor: root.screen?.name ?? ""; origin: root.origin }
  onOpenChanged: if (!open) Pins.dragged = ""

  // The grid keeps its size and place, and the card uncovers it.
  Item {
    anchors { fill: parent; margins: root.padding; bottomMargin: root.padding * 2 + field.height }
    clip: true

    GridView {
      id: grid
      anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
      width: Metrics.launcherColumns * cellWidth
      height: root.shownHeight - root.pillHeight - root.padding
      visible: count > 0
      cellWidth: Metrics.launcherCell
      cellHeight: Metrics.launcherCell
      boundsBehavior: Flickable.StopAtBounds
      keyNavigationWraps: true
      model: ScriptModel {
        values: Apps.search(field.text)
        onValuesChanged: grid.currentIndex = 0
      }

      // Scrolls just far enough to show the selected app.
      onCurrentItemChanged: {
        if (!currentItem || !root.settled) return
        const top = Math.max(currentItem.y + cellHeight - height, Math.min(contentY, currentItem.y))
        if (top !== contentY) { scrolling.to = top; scrolling.restart() }
      }
      Ease on contentY { id: scrolling; running: false; duration: Motion.flow }
      Scroll { view: grid }

      highlightFollowsCurrentItem: false
      highlight: Rectangle {
        x: grid.currentItem?.x ?? 0
        y: grid.currentItem?.y ?? 0
        width: grid.cellWidth
        height: grid.cellHeight
        radius: 18
        color: Qt.alpha(Theme.primary, 0.28)
        opacity: grid.currentItem?.shown ?? 0
        Behavior on x { enabled: root.settled; Spring {} }
        Behavior on y { enabled: root.settled; Spring {} }
      }

      delegate: LauncherItem {
        // Its place in the wave: how far it is from the middle of the bottom
        readonly property real distance: Math.hypot(x + width / 2 - grid.width / 2, grid.height + grid.contentY - y) / grid.width
        shown: root.bounced(root.phase(0.28 + distance * 0.3, 0.68 + distance * 0.3))
        onLaunched: root.launch(modelData)
        onDragged: at => Pins.drag(modelData.id, root.screen.name, Qt.point(at.x + root.origin.x, at.y + root.origin.y))
        onDropped: Pins.drop()
      }

      // While searching, apps glide to their new places.
      move: Glide { enabled: root.settled }
      displaced: Glide { enabled: root.settled }
      add: Transition {
        enabled: root.settled
        Spring { property: "scale"; from: 0.5; to: 1 }
        Ease { property: "opacity"; from: 0; to: 1; duration: Motion.control }
      }
    }
  }

  LauncherField {
    id: field
    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: root.padding }
    onAccepted: root.launch(grid.currentItem?.modelData)
    onCancelled: root.open = false
    onNext: grid.currentIndex = (grid.currentIndex + 1) % Math.max(1, grid.count)
    onPrevious: grid.currentIndex = (grid.currentIndex + grid.count - 1) % Math.max(1, grid.count)
    onUp: grid.moveCurrentIndexUp()
    onDown: grid.moveCurrentIndexDown()
  }
}

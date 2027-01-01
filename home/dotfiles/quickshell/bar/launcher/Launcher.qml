import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.controls
import qs.pins
import qs.services

// The app launcher: a search field and the grid of apps above it, which arrive
// in a wave that spreads from where the pill was. What else was found is in rows
// between them, see services/Finder.qml.
Sheet {
  id: root
  readonly property int padding: Metrics.launcherPadding
  function heightFor(rows) { return pillHeight + (rows ? rows * Metrics.launcherCell + padding : 0) }
  readonly property int found: Finder.results.length
  readonly property int foundHeight: found * Metrics.launcherRow
  property int row: -1             // the selected result, or -1 while it is in the grid
  onFoundChanged: row = Math.min(row, found - 1)

  fullWidth: Metrics.launcherColumns * Metrics.launcherCell + padding * 2
  pillHeight: field.height + padding * 2
  tallest: heightFor(Metrics.launcherRows)
  // Follows the number of rows while searching
  fullHeight: {
    if (Finder.emoji) return Finder.foundEmoji.length ? Math.min(tallest, pillHeight + padding + Math.ceil(emoji.count / emoji.columns) * emoji.cellHeight) : pillHeight
    const rows = Math.min(found ? 2 : Metrics.launcherRows, Math.ceil(grid.count / Metrics.launcherColumns))
    return heightFor(rows) + (found ? foundHeight + (rows ? 0 : padding) : 0)
  }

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
  function insert(emoji) {
    if (!emoji) return
    open = false
    Clipboard.copyText(emoji)
    Clipboard.paste()
  }
  function use(result) {
    if (!result) return
    open = false
    result.use()
  }
  function accept() {
    if (Finder.emoji) insert(emoji.currentItem?.modelData[0])
    else if (row >= 0 || !grid.count) use(Finder.results[Math.max(0, row)])
    else launch(grid.currentItem?.modelData)
  }
  // Up and down go through the grid and then the rows below it.
  function down() {
    if (Finder.emoji) return emoji.moveCurrentIndexDown()
    if (row >= 0) row = Math.min(row + 1, found - 1)
    else if (found && Math.floor(grid.currentIndex / Metrics.launcherColumns) >= Math.floor((grid.count - 1) / Metrics.launcherColumns)) row = 0
    else grid.moveCurrentIndexDown()
  }
  function up() {
    if (Finder.emoji) return emoji.moveCurrentIndexUp()
    if (row > 0 || (row === 0 && grid.count)) row -= 1
    else if (row < 0) grid.moveCurrentIndexUp()
  }
  function step(by) {
    const view = Finder.emoji ? emoji : grid
    row = -1
    view.currentIndex = (view.currentIndex + by + view.count) % Math.max(1, view.count)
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
      anchors.bottomMargin: root.foundHeight
      height: root.shownHeight - root.pillHeight - root.padding - root.foundHeight
      visible: count > 0 && !Finder.emoji
      cellWidth: Metrics.launcherCell
      cellHeight: Metrics.launcherCell
      boundsBehavior: Flickable.StopAtBounds
      keyNavigationWraps: true
      model: ScriptModel {
        values: Finder.emoji ? [] : Apps.search(field.text)
        onValuesChanged: { grid.currentIndex = 0; root.row = -1 }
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
        opacity: root.row < 0 ? grid.currentItem?.shown ?? 0 : 0
        Behavior on opacity { enabled: root.settled; Ease { duration: Motion.control } }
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
    Column {
      anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
      Repeater {
        model: Finder.results
        ResultRow {
          width: parent.width
          current: root.row === index || (index === 0 && !grid.count && root.row < 0)
          onClicked: root.use(modelData)
        }
      }
    }
    EmojiGrid {
      id: emoji
      anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
      height: root.shownHeight - root.pillHeight - root.padding
      visible: Finder.emoji
      onChosen: symbol => root.insert(symbol)
    }
  }
  Binding { target: Finder; property: "text"; value: root.open ? field.text : "" }

  LauncherField {
    id: field
    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: root.padding }
    hint: "Search apps, windows, files and settings, do sums, or type : for emoji"
    onAccepted: root.accept()
    onCancelled: root.open = false
    onNext: root.step(1)
    onPrevious: root.step(-1)
    onUp: root.up()
    onDown: root.down()
  }
}

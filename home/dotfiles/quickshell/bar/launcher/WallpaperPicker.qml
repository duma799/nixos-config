import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.controls
import qs.services

// The wallpaper picker. A click shows a picture and leaves the picker open to
// try another one, Enter shows the selected one and closes it. If the displays
// have their own wallpapers, it is for the one the picker is on.
Sheet {
  id: root
  readonly property int padding: Metrics.launcherPadding
  readonly property int below: pillHeight + folders.height + padding   // the field and the folders
  property string folder: ""                                           // empty for all of them
  function heightFor(rows) { return below + (rows ? rows * Metrics.wallpaperCellHeight + padding : 0) }

  fullWidth: Metrics.wallpaperColumns * Metrics.wallpaperCell + padding * 2
  pillHeight: field.height + padding * 2
  tallest: heightFor(Metrics.wallpaperRows)
  fullHeight: heightFor(Math.min(Metrics.wallpaperRows, Math.ceil(grid.count / Metrics.wallpaperColumns)))

  onOpening: {
    shuffling = false
    field.clear()
    Wallpapers.display = Appearance.keyOf(screen)
    Wallpapers.refresh()
    showCurrent()
  }
  function showCurrent() {
    grid.currentIndex = Math.max(0, grid.model.values.findIndex(image => image.path === Wallpapers.current))
    // In the second row, with only whole rows in view
    grid.positionViewAtIndex(Math.max(0, grid.currentIndex - Metrics.wallpaperColumns), GridView.Beginning)
  }
  // Any of those in the grid, or of all while the picker is closed
  function shuffle() {
    const images = open ? grid.model.values : Wallpapers.all
    if (!images.length) {
      shuffling = !open
      if (shuffling) Wallpapers.refresh()
      return
    }
    if (!open) Wallpapers.display = Appearance.focusedKey()
    const index = Math.floor(Math.random() * images.length)
    if (open) grid.currentIndex = index
    Wallpapers.apply(images[index])
  }
  property bool shuffling: false     // waits for the list, which is only read when it is needed
  Connections {
    target: Wallpapers
    enabled: root.shuffling
    function onAllChanged() { root.shuffling = false; root.shuffle() }
  }

  // For the keyboard shortcut: qs -c bar ipc call wallpapers toggle
  IpcHandler {
    target: "wallpapers"
    function toggle(): void { root.toggle() }
    function shuffle(): void { root.shuffle() }
  }

  // The grid keeps its size and place, and the card uncovers it.
  Item {
    anchors { fill: parent; margins: root.padding; bottomMargin: root.below }
    clip: true

    GridView {
      id: grid
      anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
      width: Metrics.wallpaperColumns * cellWidth
      height: root.shownHeight - root.below - root.padding
      visible: count > 0
      cellWidth: Metrics.wallpaperCell
      cellHeight: Metrics.wallpaperCellHeight
      cacheBuffer: cellHeight * 4
      boundsBehavior: Flickable.StopAtBounds
      keyNavigationWraps: true
      highlightFollowsCurrentItem: false
      model: ScriptModel {
        objectProp: "path"
        values: Wallpapers.search(field.text, root.folder)
        onValuesChanged: Qt.callLater(field.text ? () => grid.currentIndex = 0 : root.showCurrent)
      }

      // Scrolls just far enough to show the selected one.
      onCurrentItemChanged: {
        if (!currentItem || !root.settled) return
        const top = Math.max(currentItem.y + cellHeight - height, Math.min(contentY, currentItem.y))
        if (top !== contentY) { scrolling.to = top; scrolling.restart() }
      }
      Ease on contentY { id: scrolling; running: false; duration: Motion.flow }
      Scroll { view: grid }

      delegate: WallpaperItem {
        required property int index
        // Its place in the wave: how far it is from the middle of the bottom
        readonly property real distance: Math.min(1.2, Math.hypot(x + width / 2 - grid.width / 2, grid.height + grid.contentY - y) / grid.width)
        shown: root.bounced(root.phase(0.28 + distance * 0.3, 0.64 + distance * 0.3))
        onClicked: { grid.currentIndex = index; Wallpapers.apply(modelData) }
      }
    }
  }
  Text {
    anchors { horizontalCenter: parent.horizontalCenter; bottom: folders.top; bottomMargin: 8 }
    visible: root.settled && grid.count === 0 && Wallpapers.all.length > 0
    text: "No wallpaper with that name"
    color: Theme.fgDim
    font.family: Theme.font
    font.pixelSize: 13
  }

  Segments {
    id: folders
    anchors { left: parent.left; right: parent.right; bottom: field.top; leftMargin: root.padding; rightMargin: root.padding; bottomMargin: root.padding }
    opacity: root.phase(0.4, 0.8)
    height: 32
    names: ["All", ...Wallpapers.folders.map(name => name.charAt(0).toUpperCase() + name.slice(1).replace(/-/g, " "))]
    current: root.folder ? Wallpapers.folders.indexOf(root.folder) + 1 : 0
    onChosen: index => root.folder = index ? Wallpapers.folders[index - 1] : ""
  }

  LauncherField {
    id: field
    anchors { left: parent.left; right: random.left; bottom: parent.bottom; margins: root.padding; rightMargin: 10 }
    hint: Wallpapers.all.length ? `Search ${grid.count} wallpapers${Appearance.several && Appearance.separate ? " for this display" : ""}` : "Looking for wallpapers…"
    onAccepted: { Wallpapers.apply(grid.currentItem?.modelData); root.open = false }
    onCancelled: root.open = false
    onNext: grid.currentIndex = (grid.currentIndex + 1) % Math.max(1, grid.count)
    onPrevious: grid.currentIndex = (grid.currentIndex + grid.count - 1) % Math.max(1, grid.count)
    onUp: grid.moveCurrentIndexUp()
    onDown: grid.moveCurrentIndexDown()
  }
  Rectangle {
    id: random
    anchors { right: parent.right; bottom: parent.bottom; margins: root.padding }
    width: field.height * Math.min(1, root.widen)
    height: field.height
    radius: field.radius
    color: Theme.highest
    IconButton {
      anchors.fill: parent
      glyph: "󰒟"
      size: 20
      color: Theme.primary
      onClicked: root.shuffle()
    }
  }
}

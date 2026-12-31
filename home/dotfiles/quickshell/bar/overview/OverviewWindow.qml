import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.services

// All workspaces of one monitor side by side, with their windows as they look
// now. A click goes to a window or workspace, dragging moves a window to
// another workspace, and a middle click closes it.
PanelWindow {
  id: root
  readonly property string monitor: screen.name
  readonly property bool focused: Hyprland.focusedMonitor?.name === monitor
  readonly property int activeId: Hyprland.monitorFor(screen)?.activeWorkspace?.id ?? 0

  // Those of the bar, and an empty one to move windows to.
  readonly property var ids: {
    const all = Workspaces.idsOn(monitor)
    if (all.some(id => !windowsOn(id).length)) return all
    const taken = [...all, ...Hyprland.workspaces.values.map(w => w.id), ...[].concat(...Object.values(Workspaces.fixed))]
    return [...all, Math.max(0, ...taken) + 1]
  }
  function windowsOn(id) { return Hyprland.toplevels.values.filter(w => w.workspace?.id === id && !w.lastIpcObject.hidden) }

  readonly property int columns: ids.length <= 3 ? ids.length : Math.ceil(Math.sqrt(ids.length))
  readonly property int rows: Math.ceil(ids.length / Math.max(1, columns))
  readonly property int gap: 24
  // As large as fits, with a line of text below each
  readonly property real tileWidth: Math.floor(Math.min(
    (width * 0.88 - gap * (columns - 1)) / columns,
    ((height * 0.84 - gap * (rows - 1)) / rows - 26) * width / height,
    width * 0.42))
  readonly property real tileHeight: Math.round(tileWidth * height / width)

  property int selected: 0         // by its place, for the keyboard
  Connections {
    target: Overview
    function onOpenChanged() {
      if (!Overview.open) return
      root.selected = Math.max(0, root.ids.indexOf(root.activeId))
      grid.forceActiveFocus()
    }
  }
  function go(id) { Overview.open = false; Workspaces.focus(id) }

  property real shown: Overview.open ? 1 : 0
  Behavior on shown {
    id: change
    NumberAnimation {
      duration: change.targetValue ? Motion.overviewOpen : Motion.overviewClose
      easing.type: Easing.BezierSpline
      easing.bezierCurve: change.targetValue ? Motion.softCurve : Motion.closeCurve
    }
  }

  visible: Overview.open || shown > 0
  anchors { top: true; bottom: true; left: true; right: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  mask: Region { item: Overview.open ? backdrop : null }
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "qs-overview"
  WlrLayershell.keyboardFocus: Overview.open && focused ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

  Rectangle {
    id: backdrop
    anchors.fill: parent
    color: Theme.bar
    opacity: 0.88 * root.shown
  }
  MouseArea { anchors.fill: parent; onClicked: Overview.open = false }

  Grid {
    id: grid
    anchors.centerIn: parent
    columns: Math.max(1, root.columns)
    spacing: root.gap
    opacity: root.shown
    scale: 1.12 - 0.12 * root.shown
    focus: true

    Keys.onPressed: event => {
      const count = root.ids.length
      const steps = { [Qt.Key_Left]: -1, [Qt.Key_Right]: 1, [Qt.Key_Up]: -root.columns, [Qt.Key_Down]: root.columns,
        [Qt.Key_H]: -1, [Qt.Key_L]: 1, [Qt.Key_K]: -root.columns, [Qt.Key_J]: root.columns, [Qt.Key_Tab]: 1, [Qt.Key_Backtab]: -1 }
      if (event.key === Qt.Key_Escape) Overview.open = false
      else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.go(root.ids[root.selected])
      else if (event.key >= Qt.Key_0 && event.key <= Qt.Key_9) root.go(event.key - Qt.Key_0 || 10)
      else if (steps[event.key]) root.selected = (root.selected + steps[event.key] + count) % count
      else return
      event.accepted = true
    }

    Repeater {
      id: tiles
      model: ScriptModel { values: root.ids }
      WorkspaceTile {
        required property int modelData
        required property int index
        workspace: modelData
        windows: root.windowsOn(modelData)
        view: root
        width: root.tileWidth
        height: root.tileHeight
        active: root.activeId === modelData
        selected: root.selected === index
        target: root.over === modelData
        onChosen: root.go(modelData)
      }
    }
  }

  // The workspace below a window that is being dragged
  property int over: 0
  function idAt(point) {
    for (let i = 0; i < tiles.count; i++) {
      const tile = tiles.itemAt(i)
      const at = tile.mapFromItem(null, point.x, point.y)
      if (at.x >= 0 && at.y >= 0 && at.x < tile.width && at.y < tile.height) return tile.workspace
    }
    return 0
  }
}

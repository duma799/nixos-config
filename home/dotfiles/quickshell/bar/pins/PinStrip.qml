import QtQuick
import qs.config
import qs.items
import qs.services

// The pinned apps, with a thin line between them and the workspaces.
Item {
  id: root
  property bool line: true
  required property bool markInside    // the marks are on the side away from the screen edge
  property BarItem opened: null        // its menu is open
  property int dropAt: -1              // the place that is free for one being dragged
  readonly property alias items: row.children
  readonly property int cell: Metrics.pinIcon + 10
  signal menuRequested(BarItem item)
  signal windowsRequested(BarItem item)
  signal used()                        // one was clicked or taken
  signal dragged(string app, point at)
  signal unpinned(BarItem item)          // it is not pinned any more

  readonly property real there: Math.min(1, row.width / 20)   // so the line comes and goes with them
  width: row.width + (line ? 9 * there : 0)
  height: Metrics.barHeight

  Rectangle {
    visible: root.line
    x: row.width + 4
    anchors.verticalCenter: parent.verticalCenter
    width: 1
    height: 14
    color: Qt.alpha(Theme.fg, 0.25)
    opacity: root.there
  }
  Row {
    id: row
    Repeater {
      model: Lingering { id: list; current: Pins.ids }
      PinItem {
        id: item
        required property string modelData
        required property int index
        app: modelData
        here: list.has(modelData)
        onHereChanged: if (!here) root.unpinned(item)
        onGone: list.drop(modelData)
        active: root.opened === item
        target: root.dropAt === index
        onMenuRequested: root.menuRequested(item)
        onWindowsRequested: root.windowsRequested(item)
        onOpened: root.used()
        onDragged: at => { root.used(); root.dragged(modelData, at) }

        Rectangle {
          parent: item
          x: Math.round(item.centerX - item.x - width / 2)
          y: root.markInside ? item.height - height - 2 : 2
          width: item.front ? 12 : 4
          height: 3
          radius: 1.5
          color: item.front ? Theme.primary : Qt.alpha(Theme.fg, 0.6)
          opacity: item.windows.length ? 1 : 0
          Behavior on width { Spring {} }
          Behavior on opacity { Ease { duration: Motion.hover } }
        }
      }
    }
    // Behind the last one
    Item {
      width: root.dropAt >= Pins.ids.length ? root.cell : 0
      height: 1
      Behavior on width { Ease { duration: Motion.hover } }
    }
  }
}

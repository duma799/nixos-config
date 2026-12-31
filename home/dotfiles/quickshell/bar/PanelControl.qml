import QtQuick
import Quickshell
import qs.config
import qs.items

// Decides which panel is open. Pointing at an item opens its panel, mostly at once,
// and leaving both closes it again. A click pins the panel: it then stays open
// and has the keyboard until Escape, a click outside or a second click. Panels
// that wait for typing or a search pin themselves.
//
// The notification center only opens and closes on a click. While it is there,
// pointing at items does nothing.
Scope {
  id: root

  property BarItem hovered: null       // the bar item under the pointer
  property bool overPanel: false       // pointer on the panel, or still dragging from it

  property BarItem item: null          // the item whose panel is open
  readonly property string open: item?.panel ?? ""
  property bool pinned: false
  property bool center: false          // the notification center is open
  readonly property bool grabbing: pinned || center

  readonly property bool away: open !== "" && !pinned && !overPanel && hovered !== item

  function click(target: BarItem): void {
    if (item === target && pinned) { close(); return }
    center = false
    item = target
    pinned = true
  }
  function toggleCenter(): void {
    const open = !center
    close()
    center = open
  }
  function close(): void {
    pinned = false
    item = null
    center = false
  }

  onHoveredChanged: {
    resting.stop()
    if (!hovered?.opensOnHover || grabbing || settling.running) return
    if (hovered.patience && !item) resting.restart()
    else item = hovered
  }
  Timer {
    id: resting
    interval: root.hovered?.patience ?? 0
    onTriggered: if (root.hovered?.opensOnHover && !root.grabbing) root.item = root.hovered
  }
  onCenterChanged: if (!center) settling.restart()
  onItemChanged: if (!item) pinned = false   // a tray app can quit while its menu is open
  onAwayChanged: away ? closeDelay.restart() : closeDelay.stop()

  // The items slide when the seconds of the clock fold away, so another one can
  // end up under a pointer that did not move.
  Timer { id: settling; interval: Motion.flow }

  Timer {
    id: closeDelay
    interval: Motion.closeDelay
    onTriggered: root.close()
  }
}

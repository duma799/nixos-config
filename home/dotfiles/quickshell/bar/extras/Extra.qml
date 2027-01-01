import QtQuick
import qs.config
import qs.items

// Loads one of the items at the end of the bar, which are here or in items/.
Loader {
  id: root
  required property string name
  property alias here: presence.here
  property BarItem opened: null      // the item in the bar whose panel is open
  readonly property bool many: name === "Tray"
  readonly property var parts: many ? item?.parts ?? [] : [item]
  signal clicked(BarItem item)       // one with a panel
  signal leaving(BarItem item)          // it will go away
  signal gone()

  source: Qt.resolvedUrl(many ? "../items/TrayItems.qml" : `${Appearance.itemInfo(name)?.basic ? "../items/" : ""}${name}Item.qml`)
  Presence { id: presence; onGone: root.gone() }
  onHereChanged: if (!here) for (const part of Array.from(parts)) root.leaving(part)
  width: implicitWidth * Math.max(0, presence.shown)
  opacity: Math.min(1, presence.shown)
  enabled: here

  Binding { target: root.many ? null : root.item; property: "active"; value: root.opened !== null && root.opened === root.item }
  Binding { target: root.many ? root.item : null; property: "opened"; value: root.opened }
  Connections {
    target: root.many ? null : root.item
    function onLeftClicked() { if (root.item.panel) root.clicked(root.item) }
  }
  Connections {
    target: root.many ? root.item : null
    function onMenuRequested(item) { root.clicked(item) }
    function onLeaving(item) { root.leaving(item) }
  }
}

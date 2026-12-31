import QtQuick
import qs.config
import qs.items

// Loads one of the items here that can be added in the control center.
Loader {
  id: root
  required property string name
  property alias here: presence.here
  property bool shows: false     // its panel is open
  signal clicked(BarItem item)     // of one with a panel
  signal gone()

  source: Qt.resolvedUrl(`${name}Item.qml`)
  Presence { id: presence; onGone: root.gone() }
  width: implicitWidth * Math.max(0, presence.shown)
  opacity: Math.min(1, presence.shown)
  enabled: here

  Binding { target: root.item; property: "active"; value: root.shows }
  Connections {
    target: root.item
    function onLeftClicked() { if (root.item.panel) root.clicked(root.item) }
  }
}

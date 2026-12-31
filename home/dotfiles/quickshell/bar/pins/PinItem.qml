import QtQuick
import Quickshell
import qs.config
import qs.items
import qs.services

// One pinned app. A click opens it or goes to its window, a middle click opens
// another window and a right click its menu. Resting on it, or holding it, shows
// its windows. It can be dragged to another place. The mark shows that it is open.
BarItem {
  id: root
  required property string app
  property alias here: presence.here
  signal menuRequested()
  signal windowsRequested()
  signal opened()
  signal dragged(point at)         // in the window
  signal gone()

  readonly property DesktopEntry entry: Pins.entry(app)
  readonly property var windows: Pins.windowsOf(app)
  readonly property bool front: windows.some(window => window.address === Pins.front)

  property bool menu: false        // which of its two panels
  panel: menu ? "Pin" : "Windows"
  opensOnHover: windows.length > 0
  patience: Motion.rest
  onActiveChanged: if (!active) menu = false

  property bool target: false      // another one would be put before it
  property real room: target ? implicitHeight * 0.8 : 0
  Behavior on room { Ease { duration: Motion.hover } }
  leading: 5 + room
  trailing: 5
  glow: 4
  Presence { id: presence; onGone: root.gone() }
  width: implicitWidth * Math.max(0, presence.shown)
  opacity: Math.min(1, presence.shown) * (Pins.dragged === app ? 0.35 : 1)
  enabled: here

  onLeftClicked: { if (moving) return; opened(); Pins.open(app) }
  onMiddleClicked: { opened(); Apps.launch(entry) }
  onRightClicked: { menu = true; menuRequested() }
  pressAndHoldInterval: 300
  onPressAndHold: mouse => {
    mouse.accepted = windows.length > 0 && !moving && mouse.button === Qt.LeftButton
    if (mouse.accepted) windowsRequested()
  }

  property bool moving: false
  property point start
  onPressed: mouse => { moving = false; start = Qt.point(mouse.x, mouse.y) }
  onPositionChanged: mouse => {
    if (!(pressedButtons & Qt.LeftButton)) return
    if (!moving && Math.hypot(mouse.x - start.x, mouse.y - start.y) < 10) return
    moving = true
    dragged(mapToItem(null, mouse.x, mouse.y))
  }
  onReleased: if (moving) Pins.drop()
  onCanceled: if (moving) Pins.drop()

  Item {
    width: Metrics.pinIcon
    height: Metrics.pinIcon
    scale: 0.2 + 0.8 * presence.shown
    Image {
      id: logo
      property string icon: ""     // kept when the app was removed
      Component.onCompleted: icon = Qt.binding(() => root.entry ? Apps.iconSource(root.entry.icon) : icon)
      anchors.fill: parent
      source: icon
      sourceSize: Qt.size(64, 64)
      fillMode: Image.PreserveAspectFit
      mipmap: true
    }
    BarText {
      anchors.centerIn: parent
      visible: logo.icon === ""
      text: root.entry?.name.charAt(0).toUpperCase() ?? ""
      color: Theme.primary
    }
  }
}

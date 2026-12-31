import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs.config

// The icon of an app running in the background. A click does what the app
// chose, mostly showing its window; a right click opens its menu.
BarItem {
  id: root
  required property string key            // which one it is, see BarWindow.qml
  property alias here: presence.here
  readonly property SystemTrayItem app: SystemTray.items.values.find(item => String(item) === key) ?? null
  signal menuRequested()
  signal gone()

  panel: "Tray"
  opensOnHover: false

  Presence { id: presence; onGone: root.gone() }
  width: implicitWidth * Math.max(0, presence.shown)
  opacity: Math.min(1, presence.shown)
  enabled: here

  onLeftClicked: app.onlyMenu ? menuRequested() : app.activate()
  onMiddleClicked: app.secondaryActivate()
  onRightClicked: if (app.hasMenu) menuRequested()
  onScrolled: steps => app.scroll(steps * 120, false)

  // Empty if the app names an icon that is not installed. Kept after the app quit.
  property string icon: ""
  onAppChanged: find()
  Connections { target: root.app; function onIconChanged() { root.find() } }
  function find() {
    if (!app) return
    const name = app.icon.match(/^image:\/\/icon\/([^?]+)$/)?.[1]
    icon = name ? Quickshell.iconPath(name, true) : app.icon
  }

  Item {
    width: 16
    height: 16
    scale: 0.2 + 0.8 * presence.shown
    BarText { anchors.centerIn: parent; visible: root.icon === ""; text: "󰘔"; font.family: Theme.iconFont; font.pixelSize: 15 }
    Image {
      anchors.fill: parent
      source: root.icon
      sourceSize: Qt.size(32, 32)
      fillMode: Image.PreserveAspectFit
    }
  }
}

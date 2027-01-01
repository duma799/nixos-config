import QtQuick
import Quickshell.Services.SystemTray
import qs.config

// The icons of all apps that run in the background
Row {
  id: root
  property BarItem opened: null        // its menu is open
  readonly property alias parts: root.children
  signal menuRequested(BarItem item)
  signal leaving(BarItem item)

  Repeater {
    // By name, since the apps themselves are gone before their icons are.
    // Not Blueman, which runs for pairing, as the bar has its own Bluetooth item.
    model: Lingering { id: tray; current: SystemTray.items.values.filter(item => item.id !== "blueman").map(String) }
    TrayItem {
      id: app
      required property string modelData
      key: modelData
      here: tray.has(modelData)
      onHereChanged: if (!here) root.leaving(app)
      onGone: tray.drop(modelData)
      active: root.opened === app
      onMenuRequested: root.menuRequested(app)
    }
  }
}

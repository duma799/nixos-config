pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// The settings window: whether it is there, and which page it shows.
Singleton {
  id: root
  readonly property string appId: "qs-settings"     // also in shell.qml and hypr/
  property bool open: false
  property string page: "Appearance"
  readonly property var window: Hyprland.toplevels.values.find(window => window.wayland?.appId === appId) ?? null

  function show(name) {
    if (name) page = name
    if (open && window) Workspaces.focusWindow(window)
    open = true
  }
  // Closes it only when it is in front, else it comes there.
  function toggle() {
    if (open && window?.wayland?.activated) open = false
    else show("")
  }

  // qs -c bar ipc call settings toggle, or: settings page Bar
  IpcHandler {
    target: "settings"
    function toggle(): void { root.toggle() }
    function page(name: string): void { root.show(name) }
  }
}

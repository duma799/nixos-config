pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// Whether the window overview is open, on all monitors at once, and what can be
// done with the windows in it.
Singleton {
  id: root
  property bool open: false

  // Where the windows are is only known after asking.
  onOpenChanged: if (open) refresh()
  function refresh() { Hyprland.refreshToplevels(); Hyprland.refreshWorkspaces() }
  Timer { id: later; interval: 120; onTriggered: root.refresh() }

  function address(window) { return "address:0x" + window.address }
  function focus(window) {
    open = false
    Workspaces.focusWindow(window)
  }
  function closeWindow(window) {
    Hyprland.dispatch(`hl.dsp.window.close({ window = "${address(window)}" })`)
    later.restart()
  }
  function move(window, workspace) {
    Hyprland.dispatch(`hl.dsp.window.move({ window = "${address(window)}", workspace = "${workspace}", follow = false })`)
    later.restart()
  }

  // For the shortcuts: qs -c bar ipc call overview toggle
  IpcHandler {
    target: "overview"
    function toggle(): void { root.open = !root.open }
    function close(): void { root.open = false }
  }
}

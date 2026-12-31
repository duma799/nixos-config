import QtQuick
import Quickshell.Wayland

// What a window shows right now, also on a workspace that is not in view.
ScreencopyView {
  id: root
  required property var window     // a HyprlandToplevel
  property bool needed: true
  captureSource: needed && !again.running ? window?.wayland ?? null : null
  live: needed
  onStopped: again.restart()
  // The picture ends when the window changes its size.
  readonly property Timer again: Timer { interval: 100 }
}

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.services

// The overview on every monitor. Together they have the keyboard and the mouse.
Scope {
  Variants {
    id: all
    model: Quickshell.screens
    OverviewWindow {
      required property var modelData
      screen: modelData
    }
  }
  HyprlandFocusGrab {
    windows: all.instances
    active: Overview.open && !regrab.running
    onCleared: Overview.open = false
  }
  // The end of the last grab may still be on its way, as in launcher/Sheet.qml.
  Timer { id: regrab; interval: 150 }
  Connections {
    target: Overview
    function onOpenChanged() { if (!Overview.open) regrab.restart() }
  }
}

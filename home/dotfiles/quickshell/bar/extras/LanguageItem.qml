import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.items

// The keyboard layout. A click goes on to the next one.
TextItem {
  id: root
  text: "··"
  glow: 5
  onLeftClicked: Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", "next"])

  Connections {
    target: Hyprland
    function onRawEvent(event) { if (event.name === "activelayout") asking.running = true }
  }
  Process {
    id: asking
    running: true
    command: ["hyprctl", "devices", "-j"]
    stdout: StdioCollector {
      onStreamFinished: {
        const keyboards = JSON.parse(text).keyboards
        const keyboard = keyboards.find(keyboard => keyboard.main) ?? keyboards[0]
        const code = keyboard?.layout.split(",")[keyboard.active_layout_index] ?? ""
        root.text = (["us", "gb"].includes(code) ? "en" : code).slice(0, 2).toUpperCase() || "··"
      }
    }
  }
}

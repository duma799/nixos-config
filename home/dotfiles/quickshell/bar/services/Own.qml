import QtQuick
import Quickshell
import Quickshell.Io

// Settings that Hyprland reads from ~/.config/hypr/own/<name>, see hypr/lib/own.lua
Scope {
  id: root
  required property string name
  property var values: ({})

  function set(changes) {
    const next = Object.assign({}, values, changes)
    for (const key of Object.keys(next)) if (next[key] === null) delete next[key]
    values = next
    saving.restart()
  }
  Timer { id: saving; interval: 150; onTriggered: file.setText(Object.keys(root.values).map(key => `${key} ${root.values[key]}\n`).join("")) }
  FileView {
    id: file
    path: Quickshell.env("HOME") + "/.config/hypr/own/" + root.name
    blockLoading: true
    printErrors: false      // it does not exist before the first change
    onLoaded: {
      const found = {}
      for (const line of text().split("\n")) if (line.includes(" ")) found[line.slice(0, line.indexOf(" "))] = line.slice(line.indexOf(" ") + 1)
      root.values = found
    }
  }
}

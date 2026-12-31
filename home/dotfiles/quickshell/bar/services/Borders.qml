pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.config

// The borders of the windows. Each look has its own, and what is changed here is
// kept for that look in ~/.config/hypr/borders, as lines like "glass width 3".
// hypr/modules/preset.lua reads them.
Singleton {
  id: root
  readonly property string hypr: Appearance.home + "/.config/hypr"
  property var own: ({})
  property var inUse: ({ width: 0, corners: 0, gaps: 0 })   // as Hyprland has them

  readonly property int width: Number(of("width") ?? inUse.width)
  readonly property int corners: Number(of("corners") ?? inUse.corners)
  readonly property int gaps: Number(of("gaps") ?? inUse.gaps)
  readonly property string color: of("color") ?? ""         // empty for that of the theme
  readonly property bool changed: Object.keys(own).some(key => key.startsWith(Appearance.look + " "))

  function of(name) { return own[`${Appearance.look} ${name}`] }
  function set(name, value) {
    if (!Appearance.look || String(of(name) ?? "") === String(value)) return
    const next = Object.assign({}, own, { [`${Appearance.look} ${name}`]: String(value) })
    if (value === "") delete next[`${Appearance.look} ${name}`]
    own = next
    saving.restart()
  }
  function reset() {
    const next = Object.assign({}, own)
    for (const key in next) if (key.startsWith(Appearance.look + " ")) delete next[key]
    own = next
    saving.restart()
  }

  Timer { id: saving; interval: 60; onTriggered: file.setText(Object.entries(root.own).map(line => line.join(" ") + "\n").join("")) }
  FileView {
    id: file
    path: root.hypr + "/borders"
    blockLoading: true
    printErrors: false   // it does not exist before the first change
    onLoaded: {
      const next = {}
      for (const line of text().split("\n").filter(Boolean)) {
        const [look, name, value] = line.split(" ")
        if (value) next[`${look} ${name}`] = value
      }
      root.own = next
    }
    onSaved: { applying.again = applying.running; applying.running = true }
  }
  // Only the two files that have to do with it, as reloading all takes longer.
  Process {
    id: applying
    property bool again: false
    command: ["hyprctl", "eval", `dofile("${root.hypr}/modules/appearance.lua") dofile("${root.hypr}/modules/preset.lua")`]
    onExited: { if (again) { again = false; running = true } else root.measure() }
  }

  function measure() { measuring.running = true }
  Connections {
    target: Hyprland
    function onRawEvent(event) { if (event.name === "configreloaded") root.measure() }
  }
  Process {
    id: measuring
    running: true
    command: ["hyprctl", "--batch", "getoption general:border_size ; getoption decoration:rounding ; getoption general:gaps_out"]
    stdout: StdioCollector {
      onStreamFinished: {
        const found = text.split("\n").filter(line => /^(int|css)/.test(line)).map(line => Number(line.match(/\d+/)[0]))
        if (found.length === 3) root.inUse = { width: found[0], corners: found[1], gaps: found[2] }
      }
    }
  }
}

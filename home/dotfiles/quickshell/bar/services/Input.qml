pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Keyboard, mouse and touchpad. A change is in effect at once and also kept in
// ~/.config/hypr/own/input. The names are those of hyprctl getoption.
Singleton {
  id: root
  readonly property list<string> names: ["kb_layout", "repeat_rate", "repeat_delay", "sensitivity", "natural_scroll", "touchpad:natural_scroll", "touchpad:scroll_factor", "touchpad:tap-to-click", "touchpad:clickfinger_behavior", "touchpad:disable_while_typing"]
  property var now: ({})
  function refresh() { asking.running = true }

  Own { id: own; name: "input" }
  function set(name, value) {
    if (now[name] === value) return
    now = Object.assign({}, now, { [name]: value })
    own.set({ [name]: value })
    applying.due = Object.assign({}, applying.due, { [name]: value })
    applying.restart()
  }
  Timer {
    id: applying
    property var due: ({})
    interval: 40
    onTriggered: {
      const lines = Object.keys(due).map(name => {
        const value = typeof due[name] === "string" ? JSON.stringify(due[name]) : due[name]
        const parts = name.replace(/-/g, "_").split(":")
        return `hl.config({ input = { ${parts.length > 1 ? `${parts[0]} = { ${parts[1]} = ${value} }` : `${parts[0]} = ${value}`} } })`
      })
      due = {}
      Quickshell.execDetached(["hyprctl", "eval", lines.join(" ")])
    }
  }
  Process {
    id: asking
    command: ["sh", "-c", 'for name; do hyprctl getoption "input:$name" -j; done | jq -s "$0"',
      'map({ (.option[6:]): (to_entries | map(select(.key != "option" and .key != "set")) | .[0].value) }) | add', ...root.names]
    stdout: StdioCollector { onStreamFinished: if (text.trim()) root.now = JSON.parse(text) }
  }

  readonly property list<string> layouts: (now.kb_layout ?? "").split(",").filter(code => code)
  // All there are: { code, name }
  property var allLayouts: []
  function layoutName(code) { return allLayouts.find(layout => layout.code === code)?.name ?? code }
  FileView {
    path: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share") + "/keyboard-layouts"
    printErrors: false
    onLoaded: root.allLayouts = text().split("! layout")[1].split("\n!")[0].split("\n").filter(line => line.trim()).map(line => {
      const [code, ...name] = line.trim().split(/\s+/)
      return { code, name: name.join(" ") }
    })
  }
}

pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Which app opens what
Singleton {
  id: root
  property var all: ({})      // { browser: { now: id, apps: [id] } }
  readonly property string script: Quickshell.env("HOME") + "/.config/hypr/scripts/default-apps"
  function refresh() { listing.running = true }
  function set(kind, id) {
    all = Object.assign({}, all, { [kind]: Object.assign({}, all[kind], { now: id }) })
    changing.command = [script, "set", kind, id]
    changing.running = true
  }
  function entry(id) { return DesktopEntries.applications.values.find(app => app.id + ".desktop" === id) ?? null }
  Process { id: changing; onExited: root.refresh() }
  Process {
    id: listing
    command: [root.script, "list"]
    stdout: StdioCollector {
      onStreamFinished: {
        const found = {}
        for (const line of text.split("\n").filter(line => line)) {
          const [kind, now, apps] = line.split("\t")
          found[kind] = { now, apps: apps.split(",").filter(id => root.entry(id)) }
        }
        root.all = found
      }
    }
  }
}

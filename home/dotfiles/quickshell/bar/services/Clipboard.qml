pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// What was copied, kept by cliphist. What a password manager marks as secret is
// left out. Those that were pinned are files of their own, see hypr/scripts/clipboard.
Singleton {
  id: root
  property var all: []      // { id, picture, text, pinned }

  function search(text) {
    const words = text.toLowerCase().split(/\s+/).filter(word => word)
    return all.filter(entry => words.every(word => entry.text.toLowerCase().includes(word)))
  }
  function refresh() { listing.running = true }

  readonly property string script: Quickshell.env("HOME") + "/.config/hypr/scripts/clipboard"
  function copy(entry) { Quickshell.execDetached([script, "copy", entry.id]) }
  function copyText(text) { Quickshell.execDetached(["systemd-run", "--user", "--scope", "--quiet", "wl-copy", "--", text]) }
  // Into the window that has the keyboard once the launcher is gone
  function paste() { pasting.restart() }
  Timer { id: pasting; interval: 220; onTriggered: Quickshell.execDetached(["hyprctl", "eval", 'require("lib.app-keys").shortcut("CTRL", "V")()']) }

  function pin(entry) { change(entry.pinned ? "remove" : "pin", entry.id) }
  function remove(entry) { change("remove", entry.id) }
  function wipe() { change("wipe", "") }
  function change(...what) { changing.command = [script, ...what]; changing.running = true }
  Process { id: changing; onExited: root.refresh() }

  Process {
    id: listing
    command: [root.script, "list"]
    stdout: StdioCollector {
      onStreamFinished: root.all = text.split("\n").filter(line => line).map(line => {
        const [id, picture, text] = line.split("\t")
        return { id, picture, text: text.trim(), pinned: id.includes(".") }
      })
    }
  }

  component Watch: Process {
    required property string kind
    running: true
    // Ends with the bar, even if that is killed
    command: ["setpriv", "--pdeathsig", "TERM", "wl-paste", "--type", kind, "--watch", "cliphist", "-max-items", "300", "store"]
  }
  readonly property list<QtObject> watching: [Watch { kind: "text" }, Watch { kind: "image" }]
}

pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The backlight of the built-in screen, on the same curve as the brightness
// keys: equal steps look equally large.
Singleton {
  id: root

  readonly property int curve: 4
  readonly property real lowest: 0.25   // still readable, and as far as the keys go
  property string device: ""
  property int max: 1
  property real value: 0
  property bool changed: false          // moved again while the last value is being written

  function set(wanted) {
    value = Math.max(lowest, Math.min(1, wanted))
    if (writing.running) changed = true
    else write()
  }
  function write() {
    changed = false
    writing.command = ["brightnessctl", "-q", "-d", device, `-e${curve}`, "-n2", "set", Math.round(value * 100) + "%"]
    writing.running = true
  }

  Process { id: writing; onExited: if (root.changed) root.write() }
  Process {
    running: true
    command: ["brightnessctl", "-m", "-c", "backlight"]
    stdout: StdioCollector {
      onStreamFinished: {
        const fields = text.split("\n")[0].split(",")   // name, class, value, percent, max
        if (fields.length < 5) return
        root.max = parseInt(fields[4])
        root.device = fields[0]
      }
    }
  }
  FileView {
    path: root.device ? `/sys/class/backlight/${root.device}/brightness` : ""
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: if (!writing.running) root.value = Math.pow(parseInt(text()) / root.max, 1 / root.curve)
  }
}

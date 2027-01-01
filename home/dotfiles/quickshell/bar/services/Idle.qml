pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// After how many seconds without input the screen locks and turns off, and the
// computer sleeps. hypr/hypridle.conf has the ones to start with.
Singleton {
  id: root
  readonly property int never: 100000000
  property var times: ({ lock: 750, off: 780, sleep: never })
  function words(seconds) {
    if (seconds >= never) return "Never"
    return seconds < 60 ? `After ${seconds} seconds` : `After ${Math.round(seconds / 6) / 10} minutes`
  }
  function set(name, seconds) {
    times = Object.assign({}, times, { [name]: seconds })
    file.setText("# Written by the settings of the bar\n" + Object.keys(times).map(name => `$${name} = ${times[name]}\n`).join(""))
  }
  FileView {
    id: file
    path: Quickshell.env("HOME") + "/.config/hypr/own/idle.conf"
    printErrors: false
    onSaved: Quickshell.execDetached(["systemctl", "--user", "try-restart", "hypridle"])
    onLoaded: {
      const found = {}
      for (const line of text().split("\n")) {
        const [, name, seconds] = line.match(/^\$(\w+) = (\d+)$/) ?? []
        if (name) found[name] = Number(seconds)
      }
      root.times = Object.assign({}, root.times, found)
    }
  }
}

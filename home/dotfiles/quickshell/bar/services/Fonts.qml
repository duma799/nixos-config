pragma Singleton
import QtQuick
import QtQuick.Dialogs
import Quickshell
import Quickshell.Io
import qs.config

// Adds a font of the user: it is chosen in a file dialog, installed for all apps
// and used at once.
Singleton {
  id: root
  readonly property list<string> kinds: [".ttf", ".otf", ".ttc"]
  function choose() { Controls.close(); dialog.open() }
  function add(path) { adding.command = [Appearance.home + "/.config/hypr/scripts/add-font", path]; adding.running = true }

  // From the desktop portal, see the platform theme in shell.qml
  FileDialog {
    id: dialog
    title: "Add your font"
    nameFilters: [`Fonts (${root.kinds.map(kind => "*" + kind).join(" ")})`]
    onAccepted: root.add(decodeURIComponent(String(selectedFile).replace(/^file:\/\//, "")))
  }
  Process {
    id: adding
    stdout: StdioCollector {
      onStreamFinished: {
        const [family, path] = text.trim().split("\n")
        if (path) Appearance.addFont(family, path)
      }
    }
  }
}

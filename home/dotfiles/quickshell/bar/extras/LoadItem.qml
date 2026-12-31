import QtQuick
import Quickshell
import Quickshell.Io

// How much of something is in use, read from a file every few seconds. A click
// opens the list of what is running.
GlyphItem {
  id: root
  property alias path: file.path
  property var read: text => 0      // from the text of the file to a share of 1
  onLeftClicked: Quickshell.execDetached(["uwsm", "app", "--", "kitty", "--class", "TUI.float", "-e", "btop"])

  FileView {
    id: file
    onLoaded: {
      const share = root.read(text())
      if (share >= 0) root.text = Math.round(share * 100) + "%"
    }
  }
  Timer { interval: 3000; running: true; repeat: true; onTriggered: file.reload() }
}

pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  property var c: ({})

  readonly property color bg: c.bg ?? "#191d17"
  readonly property color raised: c.raised ?? "#272b25"
  readonly property color highest: c.highest ?? "#32362f"
  readonly property color fg: c.fg ?? "#e1e4da"
  readonly property color fgDim: c.fgDim ?? "#c3c8bc"
  readonly property color outline: c.outline ?? "#43483f"
  readonly property color primary: c.primary ?? "#a5d395"
  readonly property color onPrimary: c.onPrimary ?? "#11380b"
  readonly property color warn: c.warn ?? "#a0cfd2"
  readonly property color error: c.error ?? "#ffb4ab"

  readonly property string font: "Noto Sans"
  readonly property string iconFont: "JetBrainsMono Nerd Font"

  readonly property int radius: 16
  readonly property int pad: 14
  readonly property int width: 320

  FileView {
    path: Quickshell.shellPath("colors.json")
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      try { root.c = JSON.parse(text()) } catch (e) { console.warn("colors.json:", e) }
    }
  }
}

pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  // Material surfaces are close to gray, so the template for matugen takes the
  // accent color at a low lightness for the backgrounds instead.
  property var c: ({})

  readonly property color bar: pick("bar", "#0c2236")
  readonly property color highest: pick("highest", "#163c5f")
  readonly property color fg: pick("fg", "#dcecfe")
  readonly property color fgDim: pick("fgDim", "#9fc3e5")
  readonly property color outline: pick("outline", "#1f5384")
  readonly property color primary: pick("primary", "#73affc")
  readonly property color inkOnPrimary: pick("onPrimary", "#091725")   // QML takes names like onPrimary for signals
  readonly property color warn: pick("warn", "#ddbce0")
  readonly property color error: pick("error", "#ffb4ab")

  // New colors fade in over the ones before them.
  property var before: ({})
  property real turned: 1
  Ease { id: turning; target: root; property: "turned"; from: 0; to: 1; duration: Motion.recolor }
  function pick(name, fallback) {
    const to = Qt.color(c[name] ?? fallback)
    if (turned === 1) return to
    const from = Qt.color(before[name] ?? fallback)
    const mix = part => from[part] + (to[part] - from[part]) * turned
    return Qt.rgba(mix("r"), mix("g"), mix("b"), 1)
  }

  // One that was added is loaded from its file, as fonts that are installed while
  // the bar runs are not found by their name.
  readonly property string font: Appearance.font === Appearance.ownFont ? addedFont : Appearance.font
  readonly property string addedFont: added.status === FontLoader.Ready ? added.name : Appearance.ownFont
  FontLoader { id: added; source: Appearance.ownFontFile ? "file://" + Appearance.ownFontFile.split("/").map(encodeURIComponent).join("/") : "" }
  readonly property string iconFont: "JetBrainsMono Nerd Font"   // only for symbols
  readonly property int regular: Font.Normal
  readonly property int strong: Font.DemiBold
  readonly property int heavy: Font.Bold

  FileView {
    // Not relative to the shell, so `qs -p` from the repo gets the real colors too.
    path: Quickshell.env("HOME") + "/.config/quickshell/bar/colors.json"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      try {
        const next = JSON.parse(text())
        const first = !root.c.bar
        root.before = root.c
        if (!first) root.turned = 0
        root.c = next
        if (!first) turning.restart()
      } catch (e) { console.warn("colors.json:", e) }
    }
  }
}

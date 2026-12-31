pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// The pictures that can be chosen as wallpaper, see hypr/scripts/wallpapers.
Singleton {
  id: root
  readonly property string scripts: Quickshell.env("HOME") + "/.config/hypr/scripts/"

  property var all: []            // { path, folder, name, thumb }
  property string shared: ""      // the path of the one in use
  property var own: ({})          // and of the ones that displays have for themselves
  property string display: ""     // for which one is chosen
  readonly property string current: (Appearance.separate ? own[nameOn(display)] : "") || shared
  property var ready: ({})        // the paths that have a thumbnail
  readonly property list<string> folders: [...new Set(all.map(image => image.folder))]

  function refresh() { listing.running = true }
  function apply(image) {
    if (!image) return
    shared = image.path
    if (Appearance.separate) own = Object.assign({}, own, { [nameOn(display)]: image.path })
    Quickshell.execDetached(["uwsm", "app", "--", scripts + "wallpaper", image.path, ...(Appearance.separate ? [display] : [])])
  }
  function nameOn(display) { return display.replace(/\//g, "_") }   // as a file

  // Images matching every word, in the folder if one is given
  function search(text, folder) {
    const words = text.toLowerCase().split(/\s+/).filter(word => word)
    return all.filter(image => (!folder || image.folder === folder) && words.every(word => image.name.toLowerCase().includes(word)))
  }

  // File names carry the number of the download and the resolution.
  function nameOf(path) {
    const name = path.split("/").pop().replace(/\.[^.]+$/, "").replace(/\s*\[\d+\]/g, "").replace(/-\d+x\d+$/, "")
    return name.charAt(0).toUpperCase() + name.slice(1)
  }
  function url(path) { return "file://" + path.split("/").map(encodeURIComponent).join("/") }

  Process {
    id: listing
    property var found: []
    property var made: []
    command: [root.scripts + "wallpapers"]
    onStarted: { found = []; made = [] }
    stdout: SplitParser {
      onRead: line => {
        const [kind, path, folder, thumb] = line.split("\t")
        if (kind === "current") root.shared = path
        else if (kind === "own") root.own = Object.assign({}, root.own, { [folder]: path })
        else if (kind === "image") listing.found.push({ path, folder, name: root.nameOf(path), thumb: root.url(thumb) })
        else if (kind === "ready") { listing.made.push(path); collecting.start() }
        else if (kind === "listed" && JSON.stringify(root.all) !== JSON.stringify(listing.found)) root.all = listing.found
      }
    }
  }
  // Many come at once, so they are handed on together.
  Timer {
    id: collecting
    interval: 80
    onTriggered: {
      const next = Object.assign({}, root.ready)
      for (const path of listing.made) next[path] = true
      listing.made = []
      root.ready = next
    }
  }
}

pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// The installed apps: for the launcher, the most used ones first, and by window.
Singleton {
  id: root

  readonly property var all: Array.from(DesktopEntries.applications.values).filter(app => !app.noDisplay)

  // Apps that match every word of the text, best match first.
  function search(text) {
    const words = text.toLowerCase().split(/\s+/).filter(word => word)
    return all
      .map(app => ({ app, score: Math.min(...words.map(word => score(app, word)), 9), uses: usage.counts[app.id] ?? 0 }))
      .filter(match => match.score > 0)
      .sort((a, b) => b.score - a.score || b.uses - a.uses || a.app.name.localeCompare(b.app.name))
      .map(match => match.app)
  }

  function score(app, word) {
    const name = app.name.toLowerCase()
    if (name.startsWith(word)) return 5
    if (name.split(/[\s\-_.]+/).some(part => part.startsWith(word))) return 4
    if (name.includes(word)) return 3
    const others = [app.genericName, app.id, ...app.keywords].join(" ").toLowerCase()
    if (others.includes(word)) return 2
    // The letters in this order, with others in between
    let at = -1
    return Array.from(word).every(letter => (at = name.indexOf(letter, at + 1)) >= 0) ? 1 : 0
  }

  // Where to load an icon from that is given by its name or path, empty if there is none.
  // Not with `asynchronous`: Qt crashes when two threads look up icons at once.
  function iconSource(icon) {
    if (!icon) return ""
    return icon.startsWith("/") ? "file://" + icon : icon.includes("://") ? icon : Quickshell.iconPath(icon, true)
  }

  // The app that a window belongs to, by the class of the window. Web apps in
  // Chrome are called chrome-<site>__<path>-<profile>.
  function siteOf(name) { return name.match(/^chrome-([^_]+)_/)?.[1] }
  function ofWindow(name) {
    const site = siteOf(name)
    return site ? DesktopEntries.applications.values.find(app => app.command.some(part => part.includes("//" + site)))
      : DesktopEntries.heuristicLookup(name)
  }
  function iconOfWindow(name) {
    const site = siteOf(name)
    const app = ofWindow(name)
    const last = name.split(".").pop()
    return [app?.icon, site ? "chromium" : name.startsWith("TUI.") ? "utilities-terminal" : "", name, name.toLowerCase(), last, last.toLowerCase()]
      .find(icon => iconSource(icon)) ?? ""
  }

  // Hyprland starts the app, so it gets the same environment as from a shortcut.
  function launch(app) {
    usage.counts = Object.assign({}, usage.counts, { [app.id]: (usage.counts[app.id] ?? 0) + 1 })
    file.writeAdapter()
    run(app, app.command)
  }
  // The app, or something else that its entry offers
  function run(app, line) {
    const quote = argument => `'${argument.replace(/'/g, "'\\''")}'`
    const command = ["uwsm", "app", "--", ...(app.runInTerminal ? ["kitty"] : []), ...line].map(quote).join(" ")
    const folder = app.workingDirectory ? `cd ${quote(app.workingDirectory)} && ` : ""
    Hyprland.dispatch(`hl.dsp.exec_cmd([==[${folder}${command}]==])`)
  }

  FileView {
    id: file
    path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/launcher.json"
    printErrors: false   // it does not exist before the first launch
    JsonAdapter {
      id: usage
      property var counts: ({})
    }
  }
}

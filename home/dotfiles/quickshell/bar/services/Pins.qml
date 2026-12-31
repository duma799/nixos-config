pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// The apps that are pinned to the bar, by the names of their desktop entries.
Singleton {
  id: root
  // Without those that are not installed any more
  readonly property var ids: Array.from(saved.apps).filter(id => entry(id))

  function entry(id) { return DesktopEntries.applications.values.find(app => app.id === id) ?? null }
  function has(id) { return saved.apps.includes(id) }
  function toggle(id) { keep(has(id) ? saved.apps.filter(other => other !== id) : [...saved.apps, id]) }
  // By one place, past the ones that can be seen
  function move(id, step) {
    const other = ids[ids.indexOf(id) + step]
    if (other) keep(saved.apps.map(app => app === id ? other : app === other ? id : app))
  }
  // Before the one that has this place now
  function place(id, index) {
    const next = ids[index]
    if (next === id) return
    const apps = Array.from(saved.apps).filter(app => app !== id)
    apps.splice(next ? apps.indexOf(next) : apps.length, 0, id)
    keep(apps)
  }
  function keep(apps) { saved.apps = apps; file.writeAdapter() }

  // An app on its way to a place in the bar, from the launcher or the bar itself
  property string dragged: ""
  property string monitor: ""      // on which it is
  property point at: Qt.point(0, 0)
  property int dropAt: -1          // set by the bar while it is above it
  function drag(id, screen, point) { monitor = screen; at = point; dragged = id }
  function drop() {
    const index = dropAt
    const id = dragged
    dragged = ""
    if (id && index >= 0) place(id, index)
  }

  // The address of the window in use, empty on an empty workspace
  readonly property string front: Hyprland.toplevels.values.find(window => window.wayland?.activated)?.address ?? ""

  // The windows of an app, the one used last at the front
  property var recent: []
  onFrontChanged: if (front) recent = [front, ...recent.filter(address => address !== front)].slice(0, 50)
  function windowsOf(id) {
    const age = window => (recent.indexOf(window.address) + 1) || 99
    return Hyprland.toplevels.values
      .filter(window => { const name = Workspaces.classOf(window); return name && Apps.ofWindow(name)?.id === id })
      .sort((a, b) => age(a) - age(b))
  }
  // Goes to the app, and on to its next window if it is already in front.
  function open(id) {
    const windows = windowsOf(id)
    if (!windows.length) Apps.launch(entry(id))
    else if (windows[0].address !== front) Workspaces.focusWindow(windows[0])
    else if (windows.length > 1) Workspaces.focusWindow(windows[windows.length - 1])
  }

  FileView {
    id: file
    path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/pins.json"
    blockLoading: true
    printErrors: false   // it does not exist before the first one
    JsonAdapter {
      id: saved
      property list<string> apps: []
    }
  }

  // For scripts: qs -c bar ipc call pins toggle firefox
  IpcHandler {
    target: "pins"
    function toggle(id: string): void { if (root.has(id) || root.entry(id)) root.toggle(id) }
    function list(): string { return root.ids.join("\n") }
  }
}

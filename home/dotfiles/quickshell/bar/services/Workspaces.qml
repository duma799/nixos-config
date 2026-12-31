pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// What the workspaces piece of the bar shows.
Singleton {
  id: root

  // Monitor name to the workspaces that are always shown on it. Written by
  // hypr/modules/displays.lua when a monitor comes or goes.
  property var fixed: ({})

  function idsOn(monitor) {
    const used = Hyprland.workspaces.values.filter(w => w.id > 0 && w.monitor?.name === monitor).map(w => w.id)
    return [...new Set([...fixed[monitor] ?? [], ...used])].sort((a, b) => a - b)
  }
  function classOf(window) { return window.wayland?.appId || window.lastIpcObject.class || "" }
  // The icons of the apps with a window there, each only once.
  function appsOn(id) {
    return [...new Set(Hyprland.toplevels.values
      .filter(window => window.workspace?.id === id)
      .map(classOf)
      .filter(name => name)
      .map(Apps.iconOfWindow))]
  }

  // For clicks: the pointer stays where it is instead of jumping to the window.
  function focusWindow(window) {
    Hyprland.dispatch(`(function()
      local before = hl.get_config("cursor.no_warps")
      hl.config({ cursor = { no_warps = true } })
      hl.dispatch(hl.dsp.focus({ window = "address:0x${window.address}" }))
      hl.config({ cursor = { no_warps = before } })
      return hl.dsp.no_op()
    end)()`.replace(/\s+/g, " "))
  }
  function focus(workspace) { Hyprland.dispatch(`hl.dsp.focus({ workspace = "${workspace}" })`) }

  FileView {
    path: Quickshell.env("HOME") + "/.config/quickshell/bar/workspaces.json"
    watchChanges: true
    printErrors: false   // Hyprland writes it a moment after the start
    onFileChanged: reload()
    onLoaded: {
      try { root.fixed = JSON.parse(text()) } catch (e) { /* half written, the rest follows */ }
    }
  }
}

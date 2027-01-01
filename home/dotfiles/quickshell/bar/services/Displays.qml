pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// Size, resolution and place of the displays. A change is only kept when it is
// confirmed, since a wrong one could leave a screen that shows nothing.
Singleton {
  id: root
  property var all: []           // from hyprctl
  property var before: null      // how the changed display was, until that is decided
  property int left: 0           // seconds to decide

  function refresh() { asking.running = true }
  function ruleOf(display) { return { output: display.name, mode: modeOf(display), position: `${display.x}x${display.y}`, scale: display.scale } }
  function modeOf(display) { return `${display.width}x${display.height}@${display.refreshRate.toFixed(2)}` }
  // Only those that leave whole pixels
  function scalesFor(width, height) {
    return [1, 1.25, 4 / 3, 1.5, 1.6, 5 / 3, 2, 2.5, 3].filter(scale => {
      const near = value => Math.abs(value - Math.round(value)) < 0.001
      return near(width / scale) && near(height / scale) && width / scale >= 960 && height / scale >= 600
    })
  }

  function change(display, changes) {
    if (!before) before = ruleOf(display)
    pending = Object.assign(ruleOf(display), pending ?? {}, changes)
    chosen = Object.assign({}, chosen, changes)
    left = 15
    apply(pending)
  }
  property var pending: null
  property var chosen: ({})
  function apply(rule) {
    Quickshell.execDetached(["hyprctl", "eval", `hl.monitor({ output = "${rule.output}", mode = "${rule.mode}", position = "${rule.position}", scale = ${rule.scale} })`])
    looking.restart()
  }
  function keep() {
    const kept = {}
    for (const key of Object.keys(chosen)) kept[`${before.output}:${key}`] = chosen[key]
    own.set(kept)
    done()
  }
  function revert() { if (before) { apply(before); done() } }
  function done() { before = null; pending = null; chosen = {}; left = 0 }
  Timer { running: root.before !== null; interval: 1000; repeat: true; onTriggered: if (--root.left <= 0) root.revert() }
  Timer {
    id: looking
    interval: 700
    onTriggered: {
      root.refresh()
      Hyprland.refreshMonitors()
      // The window with the question stays in sight.
      Quickshell.execDetached(["hyprctl", "eval", 'hl.dispatch(hl.dsp.window.center({ window = "class:qs-settings" }))'])
    }
  }

  Own { id: own; name: "displays" }
  Process {
    id: asking
    command: ["hyprctl", "monitors", "-j"]
    stdout: StdioCollector { onStreamFinished: root.all = JSON.parse(text) }
  }
}

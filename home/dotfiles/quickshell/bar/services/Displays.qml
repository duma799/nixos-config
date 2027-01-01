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
  property var before: null      // how the changed displays were, by name, until that is decided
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
    const name = display.name
    if (!before?.[name]) before = Object.assign({}, before, { [name]: ruleOf(display) })
    pending = Object.assign({}, pending, { [name]: Object.assign(ruleOf(display), pending[name], changes) })
    chosen = Object.assign({}, chosen)
    for (const key of Object.keys(changes)) chosen[`${name}:${key}`] = changes[key]
    left = 15
    apply(pending[name])
  }
  property var pending: ({})     // the rules in use meanwhile, by name
  property var chosen: ({})      // what to keep, as it is written: "eDP-1:scale"
  function apply(rule) {
    Quickshell.execDetached(["hyprctl", "eval", `hl.monitor({ output = "${rule.output}", mode = "${rule.mode}", position = "${rule.position}", scale = ${rule.scale} })`])
    looking.restart()
  }
  function keep() {
    own.set(chosen)
    done()
  }
  function revert() { if (before) { Object.values(before).forEach(apply); done() } }
  function done() { before = null; pending = {}; chosen = {}; left = 0 }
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

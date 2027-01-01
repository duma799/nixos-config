pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.config

// What the control center shows and switches that has no service of its own.
Singleton {
  id: root

  property string openOn: ""          // the monitor on which it is open, empty for none
  property bool awake: false          // the screen neither locks nor turns off by itself
  property bool recording: false
  property int uptime: 0              // seconds
  readonly property alias nightLight: saved.nightLight
  readonly property alias warmth: saved.warmth      // of the night light in kelvin, less is warmer

  function toggle(monitor) { openOn = openOn === monitor ? "" : monitor }
  function close() { openOn = "" }

  // These can also change through a shortcut, so they are looked up again.
  onOpenOnChanged: {
    if (!openOn) return
    refreshAwake()
    recorder.running = true
    booted.running = true
    Appearance.refresh()
  }

  function refreshAwake() { idle.running = true }
  function toggleAwake() {
    awake = !awake
    Quickshell.execDetached([Quickshell.env("HOME") + "/.config/hypr/scripts/toggle-idle", awake ? "on" : "off"])
  }
  function toggleNightLight() {
    saved.nightLight = !saved.nightLight
    file.writeAdapter()
  }

  function setWarmth(kelvin) {
    if (saved.warmth === kelvin) return
    saved.warmth = kelvin
    warming.restart()
  }
  Timer {
    id: warming
    interval: 60
    onTriggered: {
      file.writeAdapter()
      if (saved.nightLight) Quickshell.execDetached(["hyprctl", "hyprsunset", "temperature", String(saved.warmth)])
    }
  }

  // Closes the control center first, so it is not in the picture.
  function run(command) {
    close()
    later.command = command
    later.restart()
  }
  function script(name, ...options) { run(["uwsm", "app", "--", Quickshell.env("HOME") + "/.config/hypr/scripts/" + name, ...options]) }
  Timer {
    id: later
    property list<string> command
    interval: Motion.controlClose + 100
    onTriggered: Quickshell.execDetached(command)
  }

  Process {
    id: idle
    command: ["systemctl", "--user", "is-active", "keep-awake.service"]   // see hypr/scripts/toggle-idle
    stdout: StdioCollector { onStreamFinished: root.awake = text.trim() === "active" }
  }
  Process {
    id: recorder
    command: ["pgrep", "-x", "wf-recorder"]
    onExited: code => root.recording = code === 0
  }
  Process {
    id: booted
    command: ["cut", "-d.", "-f1", "/proc/uptime"]
    stdout: StdioCollector { onStreamFinished: root.uptime = parseInt(text) || 0 }
  }

  // Runs for as long as the light is on and resets the screen when it ends.
  // setpriv ends it together with the bar, even if that is killed.
  Process {
    command: ["setpriv", "--pdeathsig", "TERM", "hyprsunset", "-t", String(saved.warmth)]
    running: saved.nightLight
    onExited: if (saved.nightLight) saved.nightLight = false
  }
  FileView {
    id: file
    path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/control-center.json"
    printErrors: false   // it does not exist before the first change
    JsonAdapter {
      id: saved
      property bool nightLight: false
      property int warmth: 4000
    }
  }

  // For the keyboard shortcut: qs -c bar ipc call control toggle
  IpcHandler {
    target: "control"
    function toggle(): void { root.toggle(Hyprland.focusedMonitor?.name ?? "") }
  }
}

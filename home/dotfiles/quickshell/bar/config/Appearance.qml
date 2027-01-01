pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// What can be chosen in the lower card of the control center. It is kept in
// ~/.local/state/appearance.json, where hypr/scripts/theme reads the colors.
Singleton {
  id: root

  readonly property list<string> styles: ["soft", "vivid", "mono"]
  readonly property list<string> bars: ["split", "full", "floating", "center", "bubbles"]
  readonly property list<string> edges: ["top", "bottom", "left", "right"]
  readonly property list<string> fonts: ["Google Sans", "Inter", "JetBrains Mono"]
  readonly property string home: Quickshell.env("HOME")

  readonly property alias mode: values.mode         // dark or light
  readonly property alias auto: values.auto         // it changes with the sun, see services/Daylight.qml
  readonly property alias colors: values.colors     // soft, vivid or mono
  readonly property alias shade: values.shade       // the background in mono, 0 is black and 100 white
  readonly property alias accent: values.accent     // a color, empty to take it from the wallpaper

  // The items at the end of the bar, from the left. Those that are always there at
  // first are in items/, the others in extras/.
  readonly property var catalog: [
    { name: "Tray", label: "Background Apps", glyph: "󰀻", basic: true },
    { name: "Bluetooth", label: "Bluetooth", glyph: "󰂯", basic: true },
    { name: "Volume", label: "Sound", glyph: "󰕾", basic: true },
    { name: "Network", label: "Network", glyph: "󰖩", basic: true },
    { name: "Battery", label: "Battery", glyph: "󰁹", basic: true },
    { name: "Brightness", label: "Brightness", glyph: "󰃠" },
    { name: "Weather", label: "Weather", glyph: "󰖕" },
    { name: "Microphone", label: "Microphone", glyph: "󰍬" },
    { name: "Language", label: "Keyboard Layout", glyph: "󰌌" },
    { name: "Processor", label: "Processor", glyph: "󰻠" },
    { name: "Memory", label: "Memory", glyph: "󰍛" },
    { name: "NightLight", label: "Night Light", glyph: "󰖔" },
    { name: "Awake", label: "Keep Awake", glyph: "󰅶" },
    { name: "Quiet", label: "Do Not Disturb", glyph: "󰂚" },
  ]
  function itemInfo(name) { return catalog.find(item => item.name === name) }
  readonly property list<string> items: values.modules.length ? values.modules.filter(name => itemInfo(name))
    : ["Tray", ...Array.from(values.items).reverse().filter(name => itemInfo(name)), "Bluetooth", "Volume", "Network", "Battery"]
  function toggleItem(name) {
    if (!itemInfo(name)) return
    if (items.includes(name)) { if (items.length > 1) set("modules", items.filter(other => other !== name)) }
    else if (itemInfo(name).basic) set("modules", [...items, name])
    else set("modules", items[0] === "Tray" ? ["Tray", name, ...items.slice(1)] : [name, ...items])
  }

  // A family. The one that was added, see services/Fonts.qml, has its file too.
  readonly property alias font: values.font
  readonly property alias ownFont: values.ownFont
  readonly property alias ownFontFile: values.ownFontFile
  function addFont(family, path) {
    set("ownFontFile", path)
    set("ownFont", family)
    set("font", family)
  }

  // The bar and the wallpaper are the same on all displays, or each display has
  // its own. The colors are always the same, as apps know only one theme.
  readonly property alias separate: values.separate
  readonly property bool several: Quickshell.screens.length > 1

  function title(word) { return word.charAt(0).toUpperCase() + word.slice(1) }

  readonly property alias assistant: values.assistant

  // How the time, the date and temperatures are written
  readonly property alias clock24: values.clock24
  readonly property alias seconds: values.seconds         // always in the bar, not only while the center is open
  readonly property alias dateFormat: values.dateFormat
  readonly property alias fahrenheit: values.fahrenheit
  function time(date) { return Qt.formatTime(date, clock24 ? "HH:mm" : "h:mm AP") }
  function degrees(celsius) { return Math.round(fahrenheit ? celsius * 1.8 + 32 : celsius) + "°" }

  // Displays go by their description, which stays the same on another port.
  function keyOf(screen) { return Hyprland.monitorFor(screen)?.description || screen?.name || "" }
  function focusedKey() { return Hyprland.focusedMonitor?.description || Hyprland.focusedMonitor?.name || "" }

  function barOn(display) {
    const own = separate ? values.own[display]?.bar : ""
    return bars.includes(own) ? own : values.bar
  }
  function edgeOn(display) {
    const own = separate ? values.own[display]?.edge : ""
    return edges.includes(own) ? own : values.edge
  }
  // Between the screen edge and the bar
  function gapOf(bar) { return bar === "floating" || bar === "bubbles" ? 8 : 0 }
  // What a bar at the bottom takes from things that come up from there
  function roomBelow(screen) {
    const display = keyOf(screen)
    return edgeOn(display) === "bottom" ? gapOf(barOn(display)) + Metrics.barHeight : 0
  }
  function opacityOn(display) { return (separate ? values.own[display]?.opacity : 0) || values.opacity }
  function setOn(display, name, value) {
    if (!separate) return set(name, value)
    if (values.own[display]?.[name] === value) return
    values.own = Object.assign({}, values.own, { [display]: Object.assign({}, values.own[display], { [name]: value }) })
    saving.restart()
  }
  // Back to the same for all: they take over what this display has.
  function setSeparate(on, display) {
    if (on === separate) return
    if (on) {
      // Each one starts with what it had before, or with what all have now.
      const next = Object.assign({}, values.own)
      for (const screen of Quickshell.screens) next[keyOf(screen)] = Object.assign({ bar: values.bar, edge: values.edge, opacity: values.opacity }, next[keyOf(screen)])
      values.own = next
    } else {
      set("bar", barOn(display))
      set("edge", edgeOn(display))
      set("opacity", opacityOn(display))
    }
    values.separate = on
    file.repaint = on ? [wallpaper] : [wallpaper, "--like", display]
    saving.restart()
  }
  readonly property string wallpaper: home + "/.config/hypr/scripts/wallpaper"
  // A display with its own wallpaper was plugged in.
  Connections {
    target: Quickshell
    function onScreensChanged() { if (root.separate) plugged.restart() }
  }
  Timer { id: plugged; interval: 800; onTriggered: Quickshell.execDetached(["uwsm", "app", "--", root.wallpaper]) }

  function set(name, value) {
    if (values[name] === value) return
    values[name] = value
    if (!["bar", "edge", "opacity", "auto", "modules", "assistant", "ownFont", "ownFontFile", "seconds", "dateFormat", "fahrenheit"].includes(name)) file.recolor = true
    saving.restart()
  }
  // In mono, dark and light are the two ends of the same scale. The text changes
  // sides where black and white are equally easy to read.
  readonly property int middle: 45
  function setMode(mode) {
    set("auto", mode === "auto")
    if (mode !== "auto") followSun(mode)
  }
  function followSun(mode) {
    if (colors === "mono") matchShade(mode)
    set("mode", mode)
  }
  function setColors(style) {
    if (style === "mono") matchShade(mode)
    set("colors", style)
  }
  function setShade(shade) {
    const mode = shade < middle ? "dark" : "light"
    set("shade", shade)
    if (mode !== root.mode) setMode(mode)
  }
  function matchShade(mode) {
    const fits = shade => (shade < middle) === (mode === "dark")
    if (!fits(shade)) set("shade", fits(100 - shade) ? 100 - shade : mode === "dark" ? 13 : 88)   // as far from the other end
  }
  function setBar(name, display) { if (bars.includes(name)) setOn(display, "bar", name) }
  function setEdge(name, display) { if (edges.includes(name)) setOn(display, "edge", name) }

  // Dragging a slider should not write the file on every step.
  Timer { id: saving; interval: 120; onTriggered: file.writeAdapter() }
  FileView {
    id: file
    property bool recolor: false
    property list<string> repaint: []   // the command for the wallpapers, which reads the file too
    path: (Quickshell.env("XDG_STATE_HOME") || root.home + "/.local/state") + "/appearance.json"
    blockLoading: true
    printErrors: false   // it does not exist before the first change
    onLoaded: {
      if (!root.bars.includes(values.bar)) values.bar = "split"
      if (!root.edges.includes(values.edge)) values.edge = "top"
      if (!root.styles.includes(values.colors)) values.colors = "vivid"
    }
    onSaved: {
      if (repaint.length) {
        // It takes the colors from the wallpaper as well.
        Quickshell.execDetached(["uwsm", "app", "--", ...repaint])
        repaint = []
        recolor = false
      }
      if (!recolor) return
      recolor = false
      if (theming.running) theming.again = true
      else theming.running = true
    }
    JsonAdapter {
      id: values
      property string bar: "split"
      property string edge: "top"   // of the screen, where the bar is
      property real opacity: 1
      property string mode: "dark"
      property bool auto: false
      property string colors: "vivid"
      property int shade: 13
      property string accent: ""
      property string font: "Google Sans"
      property string ownFont: ""
      property string ownFontFile: ""
      property list<string> items: []      // from before they had an order
      property string assistant: "claude"  // who is asked in the sidebar
      property list<string> modules: []    // empty until something is changed
      property bool clock24: true
      property bool seconds: false
      property string dateFormat: "MMM dd"
      property bool fahrenheit: false
      property bool separate: false
      property var own: ({})      // bar, edge and opacity by display
    }
  }
  Process {
    id: theming
    property bool again: false
    command: [root.home + "/.config/hypr/scripts/theme"]
    onExited: if (again) { again = false; running = true }
  }

  // The looks of the windows in hypr/presets
  property list<string> looks: []
  property string look: ""
  function setLook(name) {
    look = name
    Quickshell.execDetached([home + "/.config/hypr/scripts/preset", name])
  }
  function refresh() { looking.running = true }
  Process {
    id: looking
    command: ["sh", "-c", 'cat "$HOME/.config/hypr/preset" 2>/dev/null || echo minimal; ls "$HOME/.config/hypr/presets"']
    stdout: StdioCollector {
      onStreamFinished: {
        const lines = text.trim().split("\n")
        root.look = lines[0]
        root.looks = lines.slice(1).filter(name => name.endsWith(".lua")).map(name => name.slice(0, -4))
      }
    }
  }

  // For scripts and shortcuts: qs -c bar ipc call appearance bar floating
  IpcHandler {
    target: "appearance"
    function bar(name: string): void { root.setBar(name, root.focusedKey()) }
    function edge(name: string): void { root.setEdge(name, root.focusedKey()) }
    function displays(kind: string): void { if (["same", "each"].includes(kind)) root.setSeparate(kind === "each", root.focusedKey()) }
    function nextBar(): void {
      const display = root.focusedKey()
      root.setBar(root.bars[(root.bars.indexOf(root.barOn(display)) + 1) % root.bars.length], display)
    }
    function mode(name: string): void { if (["dark", "light", "auto"].includes(name)) root.setMode(name) }
    function toggleMode(): void { root.setMode(root.mode === "dark" ? "light" : "dark") }
    function colors(style: string): void { if (root.styles.includes(style)) root.setColors(style) }
    function shade(percent: int): void { root.setShade(Math.max(0, Math.min(100, percent))) }
    function accent(color: string): void { root.set("accent", color === "wallpaper" ? "" : color) }
    function item(name: string): void { root.toggleItem(name) }
    function font(family: string): void { root.set("font", family) }
    function opacity(percent: int): void { root.setOn(root.focusedKey(), "opacity", Math.max(30, Math.min(100, percent)) / 100) }
  }
}

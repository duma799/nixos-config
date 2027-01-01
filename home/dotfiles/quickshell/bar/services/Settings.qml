pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// The settings window: whether it is there, and which page it shows.
Singleton {
  id: root
  readonly property string appId: "qs-settings"     // also in shell.qml and hypr/
  property bool open: false
  readonly property var pages: [
    { name: "Appearance", glyph: "󰏘", words: "theme dark light colors accent font wallpaper" },
    { name: "Bar", glyph: "󱂩", words: "edge position items pinned opacity shape" },
    { name: "Windows", glyph: "󰖲", words: "borders gaps corners look blur" },
    { name: "Time", label: "Time & Weather", glyph: "󰅐", words: "clock date seconds city temperature fahrenheit" },
    { name: "Input", label: "Keyboard & Pointer", glyph: "󰌌", words: "mouse touchpad scroll natural layout language repeat speed tap" },
    { name: "Shortcuts", glyph: "󰘳", words: "keys keybinds hotkeys" },
    { name: "Apps", label: "Default Apps", glyph: "󰣆", words: "browser open with pdf files" },
    { name: "Notifications", glyph: "󰂚", words: "do not disturb quiet pop-ups" },
    { name: "Displays", glyph: "󰍹", words: "monitor brightness night light screen scale resolution arrangement" },
    { name: "Sound", glyph: "󰕾", words: "volume audio speaker microphone output" },
    { name: "Network", glyph: "󰖩", words: "wifi wi-fi internet ethernet" },
    { name: "Bluetooth", glyph: "󰂯", words: "headphones pair devices" },
    { name: "Power", glyph: "󰁹", words: "battery saver awake lock sleep idle screen off" },
    { name: "About", glyph: "󰋽", words: "system version kernel memory disk" },
  ]
  property string page: "Appearance"
  readonly property var window: Hyprland.toplevels.values.find(window => window.wayland?.appId === appId) ?? null

  function show(name) {
    if (name) page = name
    if (open && window) Workspaces.focusWindow(window)
    open = true
  }
  // Closes it only when it is in front, else it comes there.
  function toggle() {
    if (open && window?.wayland?.activated) open = false
    else show("")
  }

  // qs -c bar ipc call settings toggle, or: settings page Bar
  IpcHandler {
    target: "settings"
    function toggle(): void { root.toggle() }
    function page(name: string): void { root.show(name) }
  }
}

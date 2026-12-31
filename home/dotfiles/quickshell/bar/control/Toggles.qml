import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.UPower
import qs.config
import qs.controls
import qs.services

// Everything that is either on or off. Choosing a network or a device is left
// to the panels at the other end of the bar.
GridLayout {
  id: root
  columns: 2
  rowSpacing: 8
  columnSpacing: 8

  readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
  readonly property bool wifiOn: !!wifi && Networking.wifiEnabled
  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property bool bluetoothOn: adapter?.enabled ?? false
  readonly property var devices: bluetoothOn ? adapter.devices.values.filter(d => d.connected) : []

  Tile {
    glyph: root.wifiOn ? "󰖩" : "󰖪"
    label: "Wi-Fi"
    status: !root.wifi ? "No device" : !root.wifiOn ? "Off" : root.wifi.networks.values.find(n => n.connected)?.name ?? "Not connected"
    on: root.wifiOn
    enabled: !!root.wifi
    onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
  }
  Tile {
    glyph: root.bluetoothOn ? "󰂯" : "󰂲"
    label: "Bluetooth"
    status: !root.adapter ? "No adapter" : !root.bluetoothOn ? "Off"
      : root.devices.length > 1 ? `${root.devices.length} devices` : root.devices[0]?.name ?? "On"
    on: root.bluetoothOn
    enabled: !!root.adapter
    onClicked: root.adapter.enabled = !root.adapter.enabled
  }
  Tile {
    glyph: Notifications.quiet ? "󰂛" : "󰂚"
    label: "Do Not Disturb"
    status: Notifications.quiet ? "No pop-ups" : "Off"
    on: Notifications.quiet
    onClicked: Notifications.quiet = !Notifications.quiet
  }
  Tile {
    glyph: "󰖔"
    label: "Night Light"
    status: Controls.nightLight ? "Warm colors" : "Off"
    on: Controls.nightLight
    onClicked: Controls.toggleNightLight()
  }
  Tile {
    glyph: "󰅶"
    label: "Keep Awake"
    status: Controls.awake ? "Screen stays on" : "Off"
    on: Controls.awake
    onClicked: Controls.toggleAwake()
  }
  // Goes through the modes, and is filled in all but the usual one.
  Tile {
    readonly property list<int> modes: PowerProfiles.hasPerformanceProfile
      ? [PowerProfile.Balanced, PowerProfile.Performance, PowerProfile.PowerSaver] : [PowerProfile.Balanced, PowerProfile.PowerSaver]
    readonly property int mode: PowerProfiles.profile
    glyph: mode === PowerProfile.PowerSaver ? "󰌪" : mode === PowerProfile.Performance ? "󰓅" : "󰗑"
    label: "Power Mode"
    status: mode === PowerProfile.PowerSaver ? "Saver" : mode === PowerProfile.Performance ? "Performance" : "Balanced"
    on: mode !== PowerProfile.Balanced
    onClicked: PowerProfiles.profile = modes[(modes.indexOf(mode) + 1) % modes.length]
  }
}

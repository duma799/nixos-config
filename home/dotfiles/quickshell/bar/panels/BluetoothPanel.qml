import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import qs.controls

ColumnLayout {
  id: root
  signal closeRequested()
  spacing: 2

  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property bool on: adapter?.enabled ?? false
  readonly property bool searching: on && adapter.discovering
  readonly property var devices: on ? adapter.devices.values : []
  readonly property var paired: devices.filter(d => d.paired)
    .sort((a, b) => (b.connected - a.connected) || a.name.localeCompare(b.name))
  // Devices without a name only report their address, which helps nobody.
  readonly property var others: devices.filter(d => !d.paired && d.deviceName && d.deviceName.replace(/-/g, ":") !== d.address)

  // Searching takes a while and stops when the panel closes.
  property bool started: false
  readonly property bool keepOpen: started && searching
  Component.onDestruction: if (started && adapter?.discovering) adapter.discovering = false

  function glyphFor(device) {
    const kinds = [["headset", "󰋋"], ["headphone", "󰋋"], ["mouse", "󰍽"], ["keyboard", "󰌌"], ["phone", "󰏲"],
      ["computer", "󰇄"], ["gaming", "󰊴"], ["audio", "󰓃"], ["speaker", "󰓃"]]
    return kinds.find(([kind]) => (device.icon ?? "").includes(kind))?.[1] ?? "󰂯"
  }
  function status(device) {
    switch (device.state) {
      case BluetoothDeviceState.Connecting: return "Connecting…"
      case BluetoothDeviceState.Disconnecting: return "Disconnecting…"
      case BluetoothDeviceState.Connected: return "Connected"
    }
    return device.pairing ? "Pairing…" : ""
  }

  component Device: ListItem {
    required property var modelData
    glyph: root.glyphFor(modelData)
    label: modelData.name
    sublabel: root.status(modelData)
    active: modelData.connected
    busy: modelData.pairing || modelData.state === BluetoothDeviceState.Connecting
      || modelData.state === BluetoothDeviceState.Disconnecting
  }

  Header {
    title: "Bluetooth"
    hasSwitch: !!root.adapter
    checked: root.on
    onToggled: root.adapter.enabled = !root.adapter.enabled
  }

  Note {
    visible: !root.on
    text: root.adapter ? "Bluetooth is off" : "No Bluetooth adapter"
  }

  Repeater {
    model: ScriptModel { values: root.paired }
    Device {
      trailing: modelData.connected && modelData.batteryAvailable ? `${Math.round(modelData.battery * 100)}%` : ""
      onClicked: modelData.connected ? modelData.disconnect() : modelData.connect()
    }
  }

  SectionLabel {
    visible: root.searching
    text: root.others.length ? "Other Devices" : "Searching…"
  }
  Repeater {
    model: ScriptModel { values: root.searching ? root.others : [] }
    Device {
      id: found
      onClicked: modelData.pair()
      Connections {
        target: found.modelData
        function onPairedChanged() {
          if (!found.modelData.paired) return
          found.modelData.trusted = true
          found.modelData.connect()
        }
      }
    }
  }

  Separator {}
  FooterButton {
    visible: root.on
    text: root.searching ? "Stop Searching" : "Add Device…"
    onClicked: {
      root.started = !root.searching
      root.adapter.discovering = !root.adapter.discovering
    }
  }
  FooterButton {
    text: "Bluetooth Settings…"
    onClicked: { Quickshell.execDetached(["uwsm", "app", "--", "blueman-manager"]); root.closeRequested() }
  }
}

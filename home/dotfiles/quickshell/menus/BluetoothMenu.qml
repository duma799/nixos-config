import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth

ColumnLayout {
  id: root
  signal closeRequested()
  spacing: 2

  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property bool on: adapter?.enabled ?? false
  readonly property var devices: adapter?.devices.values ?? []
  readonly property var paired: devices.filter(d => d.paired)
    .sort((a, b) => (b.connected - a.connected) || a.name.localeCompare(b.name))
  readonly property var others: devices.filter(d => !d.paired && d.deviceName && d.deviceName.replace(/-/g, ":") !== d.address)

  Component.onDestruction: if (adapter && adapter.discovering) adapter.discovering = false

  function glyphFor(d) {
    const i = d.icon ?? ""
    if (i.includes("headset") || i.includes("headphone")) return "󰋋"
    if (i.includes("mouse")) return "󰍽"
    if (i.includes("keyboard")) return "󰌌"
    if (i.includes("phone")) return "󰏲"
    if (i.includes("computer")) return "󰇄"
    if (i.includes("gaming")) return "󰊴"
    if (i.includes("audio") || i.includes("speaker")) return "󰓃"
    return "󰂯"
  }
  function status(d) {
    switch (d.state) {
      case BluetoothDeviceState.Connecting: return "Connecting…"
      case BluetoothDeviceState.Disconnecting: return "Disconnecting…"
      case BluetoothDeviceState.Connected: return "Connected"
    }
    return d.pairing ? "Pairing…" : ""
  }
  function busy(d) {
    return d.pairing || d.state === BluetoothDeviceState.Connecting || d.state === BluetoothDeviceState.Disconnecting
  }

  Header {
    title: "Bluetooth"
    hasSwitch: !!root.adapter
    checked: root.on
    onToggled: root.adapter.enabled = !root.adapter.enabled
  }

  Text {
    visible: !root.on
    Layout.fillWidth: true
    Layout.margins: 6
    text: root.adapter ? "Bluetooth is off." : "No Bluetooth adapter."
    color: Theme.fgDim
    font.family: Theme.font
    font.pixelSize: 12
  }

  SectionLabel { text: "Devices"; visible: root.on && root.paired.length > 0 }
  Repeater {
    model: root.on ? root.paired : []
    ListItem {
      required property var modelData
      glyph: root.glyphFor(modelData)
      label: modelData.name
      sublabel: root.status(modelData)
      active: modelData.connected
      busy: root.busy(modelData)
      trailing: modelData.connected && modelData.batteryAvailable ? "󰁹 " + Math.round(modelData.battery * 100) + "%" : ""
      onClicked: modelData.connected ? modelData.disconnect() : modelData.connect()
    }
  }

  SectionLabel {
    visible: root.on && root.adapter.discovering
    text: root.others.length ? "Other Devices" : "Searching…"
  }
  Repeater {
    model: root.on && root.adapter.discovering ? root.others : []
    ListItem {
      required property var modelData
      glyph: root.glyphFor(modelData)
      label: modelData.name
      sublabel: root.status(modelData)
      busy: root.busy(modelData)
      onClicked: modelData.pair()
      Connections {
        target: modelData
        function onPairedChanged() {
          if (modelData.paired) { modelData.trusted = true; modelData.connect() }
        }
      }
    }
  }

  Separator { visible: root.on }
  FooterButton {
    visible: root.on
    text: root.adapter?.discovering ? "Stop Searching" : "Add Device…"
    onClicked: root.adapter.discovering = !root.adapter.discovering
  }
  FooterButton {
    text: "Bluetooth Settings…"
    onClicked: { Quickshell.execDetached(["uwsm", "app", "--", "blueman-manager"]); root.closeRequested() }
  }
}
